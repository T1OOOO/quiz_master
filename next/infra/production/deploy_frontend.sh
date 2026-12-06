#!/bin/bash
set -euo pipefail
umask 077
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml

mode=$1
tag=$2
archive_sha=$3
js_sha=$4
api_sha=$5
revision=$6
base_tag=$7
base_digest=$8
base_js=$9
apk_code=${10}
apk_sha=${11}
[[ $mode == stage || $mode == rollout ]]
[[ $tag =~ ^quiz-[0-9a-f]{12}$ && $base_tag =~ ^[A-Za-z0-9][A-Za-z0-9_-]{0,79}$ && $tag != "$base_tag" ]]
[[ $revision =~ ^[1-9][0-9]*$ && $base_digest =~ ^sha256:[0-9a-f]{64}$ ]]
[[ $archive_sha =~ ^[0-9a-f]{64}$ && $js_sha =~ ^[0-9a-f]{64}$ && $api_sha =~ ^[0-9a-f]{64}$ && $base_js =~ ^[0-9a-f]{64}$ ]]
[[ $apk_code =~ ^[1-9][0-9]*$ && $apk_sha =~ ^[0-9a-f]{64}$ ]]
generation=$((revision + 1))
(( apk_code <= generation ))
home=/opt/quiz-master/atlas-20261119
chart=/opt/quiz-master/migration-20261119/runtime/chart
namespace=quiz-master
repo=docker.io/library/quiz-master
base="$repo@$base_digest"
base_docker="$repo:$base_tag"
pvc_uid=9378c187-f7f9-4e3f-830a-38e1060a22c9
pv_path="/var/lib/rancher/k3s/storage/pvc-${pvc_uid}_quiz-master_quiz-data"
receipt="$home/$tag.receipt"
site=https://quiz.kotopedia.org

[[ $(hostname) == racknerd-98b38e0 ]]
exec 9>"$home/.atlas-release.lock"
flock -n 9
guard() {
  kubectl get node racknerd-98b38e0 -o json | python3 -c '
import json, os, sys
n = json.load(sys.stdin)
c = {item["type"]: item["status"] for item in n["status"]["conditions"]}
assert c["Ready"] == "True" and c["DiskPressure"] == "False", c
assert not n["spec"].get("unschedulable")
assert not any(t["effect"] in ("NoSchedule", "NoExecute") for t in n["spec"].get("taints", []))
fs = os.statvfs("/var/lib/rancher/k3s")
assert fs.f_bavail * 5 >= fs.f_blocks
print("k3s disk available percent", round(fs.f_bavail * 100 / fs.f_blocks, 1))'
  helm history quiz-master -n "$namespace" --max 1 -o json | python3 -c 'import json,sys; x=json.load(sys.stdin)[0]; assert x["revision"]==int(sys.argv[1]) and x["status"]=="deployed", x' "$revision"
  kubectl get deploy quiz-master -n "$namespace" -o json | python3 -c 'import json,sys; x=json.load(sys.stdin); assert {c["name"]:c["image"] for c in x["spec"]["template"]["spec"]["containers"]}==dict(api=sys.argv[1],web=sys.argv[1]); assert x["status"]["availableReplicas"]==1' "$base"
  kubectl get pods -n "$namespace" -l app=quiz-master -o json | python3 -c 'import json,sys; pods=json.load(sys.stdin)["items"]; assert len(pods)==1; c=pods[0]["status"]["containerStatuses"]; assert len(c)==2 and all(x["ready"] and x["imageID"]==sys.argv[1] for x in c)' "$base"
  [[ $(kubectl get pvc quiz-data -n "$namespace" -o jsonpath='{.metadata.uid}:{.status.phase}') == "$pvc_uid:Bound" ]]
  pv=$(kubectl get pvc quiz-data -n "$namespace" -o jsonpath='{.spec.volumeName}')
  [[ $(kubectl get pv "$pv" -o jsonpath='{.spec.local.path}{.spec.hostPath.path}') == "$pv_path" ]]
  curl -fsS --max-time 12 "$site/health/ready" -o /dev/null
  curl -fsS --max-time 12 "$site/version.json" | python3 -c 'import json,sys; x=json.load(sys.stdin); assert x["build_id"]==sys.argv[1] and x["api_sha256"]==sys.argv[2] and x["js_sha256"]==sys.argv[3]' "$base_tag" "$api_sha" "$base_js"
}

snapshot() {
  python3 - "$pv_path/quiz.db" "$1" "$2" <<'PY'
import hashlib, json, sqlite3, sys
from contextlib import closing
from pathlib import Path

source, saved, restored = map(Path, sys.argv[1:])
assert source.is_file() and not saved.exists() and not restored.exists()

def copy(path, dest):
    with closing(sqlite3.connect(path.as_uri() + '?mode=ro', uri=True, timeout=15)) as src:
        with closing(sqlite3.connect(dest)) as dst:
            src.backup(dst, pages=512, sleep=.05)

def counts(path):
    with closing(sqlite3.connect(path.as_uri() + '?mode=ro&immutable=1', uri=True)) as db:
        assert db.execute('PRAGMA integrity_check').fetchall() == [('ok',)]
        names = db.execute("SELECT name FROM sqlite_schema WHERE type='table' AND name NOT LIKE 'sqlite_%'").fetchall()
        return {name: db.execute('SELECT count(*) FROM "' + name.replace('"', '""') + '"').fetchone()[0] for (name,) in names}

copy(source, saved)
copy(saved, restored)
before = counts(saved)
assert counts(restored) == before and before, 'Restored database counts differ'
print('SQLite snapshot and restore verified', saved, hashlib.sha256(saved.read_bytes()).hexdigest(), json.dumps(before, sort_keys=True))
PY
}


verify_channel() {
  python3 - "$1" "$2" "$tag" "$generation" "$apk_code" "$apk_sha" <<'PY'
import hashlib, json, sys
from urllib.error import HTTPError
from urllib.request import urlopen

origin, depth, tag, generation, apk_code, apk_sha = sys.argv[1:]
channel = origin + "/app-bundle/"
def get(path):
    with urlopen(channel + path, timeout=25) as response:
        return response.read()

def verify(path, record):
    data = get(path)
    assert len(data) == record["size"] and hashlib.sha256(data).hexdigest() == record["sha256"], path

manifest = json.loads(get("manifest.json"))
assert (manifest["schema"], manifest["build_id"], manifest["generation"], manifest["object_store"]) == (1, tag, int(generation), 1)
startup = [path for path, entry in manifest["files"].items() if entry["startup"]]
assert set(("index.html", "main.dart.js", "flutter_bootstrap.js")) <= set(startup)
assert {
    "assets/assets/quizipedia/atlas-home-preview.webp",
    "assets/assets/quizipedia/preview-cinema.webp",
    "assets/assets/quizipedia/preview-anatomy-orientation.webp",
} <= set(startup), "The Android startup bundle needs all three home card images"
if depth == "quick":
    startup = ["index.html", "main.dart.js", "version.json"]
    for path in startup:
        verify(f"{tag}/{path}", manifest["files"][path])
else:
    for path in startup + ["assets/assets/quizipedia/map_v2/countries.geojson"]:
        verify(f"{tag}/{path}", manifest["files"][path])
version = json.loads(get(tag + "/version.json"))
assert version["build_id"] == tag
apk = json.loads(get("android/latest.json"))
assert apk["file"] == f"quizipedia-{apk_code}.apk" and apk["versionCode"] == int(apk_code)
assert apk["sha256"] == apk_sha
verify("android/" + apk["file"], apk)
try:
    get(tag + "/not-a-release-file")
except HTTPError as error:
    assert error.code == 404
else:
    raise AssertionError("Missing Android assets must return 404")
print(f"Web and Light resources are on generation {generation}; verified Light APK {apk_code}")
PY
}


guard
if [[ $mode == stage ]]; then
  cd "$home"
  printf '%s  %s\n' "$archive_sha" "$tag.tar.gz" | sha256sum -c -
  candidate=$(mktemp -d "$home/$tag-stage.XXXXXX")
  tar -xzf "$tag.tar.gz" -C "$candidate"
  cd "$candidate"
  # Tar creates implicit directories under the private process umask.
  find web -type d -exec chmod 755 -- {} +
  [[ $(docker image inspect --format '{{.Id}}' "$base_docker") == "$base_digest" ]]
  python3 -c 'import json,sys; x=json.load(open("web/version.json")); assert (x["build_id"],x["js_sha256"],x["api_sha256"])==tuple(sys.argv[1:])' "$tag" "$js_sha" "$api_sha"
  printf '%s  web/main.dart.js\n' "$js_sha" | sha256sum -c -
  guard
  docker build --pull=false -t "$repo:$tag" .
  [[ $(docker run --rm --entrypoint sha256sum "$repo:$tag" /app/api) == "$api_sha  /app/api" ]]
  [[ $(docker run --rm --entrypoint sha256sum "$repo:$tag" /etc/nginx/nginx.conf) == $(sha256sum nginx.conf | cut -d' ' -f1)"  /etc/nginx/nginx.conf" ]]
  docker run --rm --entrypoint nginx "$repo:$tag" -t
  [[ -z $(docker run --rm --entrypoint find "$repo:$tag" -L /usr/share/nginx/html/app-bundle -type l -print) ]]

  restore="$candidate/restore"
  mkdir "$restore"
  snapshot "$candidate/quiz.backup.db" "$restore/quiz.db"
  chown -R 10001:10001 "$restore"
  api_container=''
  web_container=''
  cleanup() {
    if [[ -n $web_container ]]; then docker stop "$web_container" >/dev/null || true; fi
    if [[ -n $api_container ]]; then docker stop "$api_container" >/dev/null || true; fi
  }
  trap cleanup EXIT
  api_container=$(docker run --rm -d --user 10001:10001 -p 127.0.0.1::8080 \
    --read-only --entrypoint /app/api -w /app \
    -e QM_LISTEN_ADDR=127.0.0.1:8088 -e QM_DATABASE_URL=sqlite:../data/quiz.db \
    -e QM_CONTENT_BUNDLE_PATH=/app/quizzes \
    -e QM_CONTENT_MANIFEST_PATH=/app/next/content/home-alone-1-part-1/manifest.json \
    --mount "type=bind,src=$restore,dst=/data" "$repo:$tag")
  web_container=$(docker run --rm -d --network "container:$api_container" --user 10001:10001 \
    --read-only --tmpfs /tmp:uid=10001,gid=10001,mode=1777 --entrypoint nginx "$repo:$tag" -g 'daemon off;')
  origin="http://$(docker port "$api_container" 8080/tcp)"
  curl --retry 8 --retry-all-errors --connect-timeout 3 --max-time 10 -fsS "$origin/health/ready" -o /dev/null
  [[ $(curl -fsS "$origin/main.dart.js" | sha256sum | cut -d' ' -f1) == "$js_sha" ]]
  curl -fsS "$origin/v1/catalog" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert d; print("candidate catalog response parsed")'
  verify_channel "$origin" full
  python3 - "$origin" "$tag" "$restore/quiz.db" <<'PY'
import base64, json, sqlite3, sys, uuid
from datetime import datetime, timezone
from urllib.request import Request, urlopen

route = '/atlas/map-preview'
request = dict(request_id='frq_' + uuid.uuid4().hex, type='ui', item_ids=['screen:' + route, 'atlas:world', 'projection:2d', 'country:TM', 'zoom:4.00', 'center:39.00,58.00', 'data:none', 'layers:countries,neighbors'],
    comment='Atlas rollout rehearsal on a restored database.',
    context=dict(route=route, viewport=dict(width=320, height=640, dpr=1), locale='ru',
        theme='light', platform='web', app_version=sys.argv[2],
        timestamp=datetime.now(timezone.utc).isoformat()))

with urlopen(sys.argv[1] + '/favicon.png', timeout=15) as response:
    attachment = response.read()
request['screenshot'] = base64.b64encode(attachment).decode()

def post(path, body, token=None):
    headers = {'Content-Type': 'application/json'}
    if token is not None:
        headers['Authorization'] = 'Bearer ' + token
    return urlopen(Request(sys.argv[1] + path, data=json.dumps(body).encode(), headers=headers), timeout=15)

with post('/v1/guests', {'display_name': 'Atlas rehearsal'}) as response:
    assert response.status == 201
    token = json.load(response)['token']
with post('/v1/reports', request, token) as response:
    assert response.status in (200, 201), response.status
    report_id = json.load(response)['id']
    print('Candidate feedback with PNG accepted on the restored database:', response.status)
with sqlite3.connect('file:' + sys.argv[3] + '?mode=ro', uri=True) as db:
    saved, = db.execute('select screenshot from feedback_reports where id = ?', (report_id,)).fetchone()
    assert saved == attachment
    print('Rehearsal attachment matches the submitted PNG')
PY
  docker stop "$web_container" >/dev/null
  web_container=''
  web_container=$(docker run --rm -d --network "container:$api_container" --user 10001:10001 \
    --read-only --tmpfs /tmp:uid=10001,gid=10001,mode=1777 --entrypoint nginx "$base_docker" -g 'daemon off;')
  curl --retry 8 --retry-all-errors --connect-timeout 3 --max-time 10 -fsS "$origin/health/ready" -o /dev/null
  curl -fsS "$origin/version.json" | python3 -c 'import json,sys; assert json.load(sys.stdin)["build_id"]==sys.argv[1]; print("Previous Web image started successfully with the restored database")' "$base_tag"
  [[ $(curl -fsS "$origin/main.dart.js" | sha256sum | cut -d' ' -f1) == "$base_js" ]]
  cleanup
  trap - EXIT

  guard
  docker save "$repo:$tag" | k3s ctr images import - >/dev/null
  manifest=$(k3s ctr images ls | awk -v image="$repo:$tag" '$1 == image {print $3}')
  [[ $manifest =~ ^sha256:[0-9a-f]{64}$ ]]
  image="$repo@$manifest"
  if ! k3s ctr images ls -q | grep -Fx "$image" >/dev/null; then
    k3s ctr images tag "$repo:$tag" "$image"
  fi
  [[ $(k3s ctr images ls | awk -v image="$image" '$1 == image {print $3}') == "$manifest" ]]
  candidate_id=$(python3 - "$manifest" <<'PY'
import json, subprocess, sys

def blob(digest):
    return json.loads(subprocess.check_output(['k3s', 'ctr', 'content', 'get', digest]))

manifest = blob(sys.argv[1])
if 'manifests' in manifest:
    digest, = [m['digest'] for m in manifest['manifests']
               if m.get('platform', {}).get('os') == 'linux'
               and m.get('platform', {}).get('architecture') == 'amd64']
    manifest = blob(digest)
print(manifest['config']['digest'])
PY
)
  [[ $candidate_id =~ ^sha256:[0-9a-f]{64}$ ]]
  helm lint "$chart" --namespace "$namespace" --set-string image="$image" --set-string buildId="$tag"
  helm upgrade --reuse-values -n "$namespace" quiz-master "$chart" --set-string image="$image" --set-string buildId="$tag" --dry-run=server >/dev/null
  printf '%s %s %s\n' "$image" "$archive_sha" "$candidate_id" > "$receipt"
  printf 'Staged %s with immutable image %s\n' "$tag" "$image"
else
  read -r image packed candidate_id < "$receipt"
  [[ $packed == "$archive_sha" && $image =~ ^docker\.io/library/quiz-master@sha256:[0-9a-f]{64}$ ]]
  k3s ctr images ls -q | grep -Fx "$image"
  k3s ctr images ls -q | grep -Fx "$base"
  helm history quiz-master -n "$namespace" -o json | python3 -c 'import json,sys; assert any(x["revision"]==int(sys.argv[1]) for x in json.load(sys.stdin))' "$revision"
  backup=$(mktemp -d /opt/quiz-master/backups/$tag.XXXXXX)
  snapshot "$backup/quiz.db" "$backup/restored.db"
  guard
  helm upgrade --atomic --timeout 3m --reuse-values -n "$namespace" quiz-master "$chart" --set-string image="$image" --set-string buildId="$tag"
  revert_failed_publication() {
    result=$?
    trap - EXIT
    if (( result != 0 )); then
      if helm history quiz-master -n "$namespace" --max 1 -o json | python3 -c 'import json,sys; x=json.load(sys.stdin)[0]; assert x["revision"]==int(sys.argv[1]) and x["status"]=="deployed"' "$generation" &&
        kubectl get deploy quiz-master -n "$namespace" -o json | python3 -c 'import json,sys; x=json.load(sys.stdin); assert {c["image"] for c in x["spec"]["template"]["spec"]["containers"]}=={sys.argv[1]}' "$image"; then
        echo 'Publication check failed. Restoring the verified previous image.'
        helm rollback quiz-master "$revision" -n "$namespace" --wait --timeout 3m &&
          curl -fsS --retry 4 --retry-all-errors "$site/version.json" |
            python3 -c 'import json,sys; assert json.load(sys.stdin)["build_id"]==sys.argv[1]; print("Previous version restored")' "$base_tag" ||
          echo 'Rollback verification failed and requires inspection' >&2
      else
        echo 'Release changed concurrently, inspect the current revision before recovery' >&2
      fi
    fi
    exit "$result"
  }
  trap revert_failed_publication EXIT
  kubectl rollout status deploy/quiz-master -n "$namespace" --timeout=90s
  [[ $(kubectl get pvc quiz-data -n "$namespace" -o jsonpath='{.metadata.uid}:{.status.phase}') == "$pvc_uid:Bound" ]]
  kubectl get pods -n "$namespace" -l app=quiz-master -o json | python3 -c 'import json,sys; x=json.load(sys.stdin)["items"]; assert len(x)==1; s=x[0]["status"]["containerStatuses"]; assert len(s)==2 and all(c["ready"] and c["imageID"] in sys.argv[1:] for c in s); print("Both containers ready with the approved image")' "$candidate_id" "$image" "${image#*@}"
  curl -fsS --retry 4 --retry-all-errors "$site/version.json" | python3 -c 'import json,sys; x=json.load(sys.stdin); assert (x["build_id"],x["js_sha256"],x["api_sha256"])==tuple(sys.argv[1:]); print(json.dumps(x))' "$tag" "$js_sha" "$api_sha"
  curl -fsS "$site/health/ready" -o /dev/null
  [[ $(curl -fsS "$site/main.dart.js" | sha256sum | cut -d' ' -f1) == "$js_sha" ]]
  verify_channel "$site" quick
  trap - EXIT
fi
