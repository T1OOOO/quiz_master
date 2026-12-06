"""Package a Quizipedia Web release and an immutable Android update channel."""

import argparse
import hashlib
import io
import json
import posixpath
import re
import sys
import tarfile
from pathlib import Path
from zipfile import ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "apps/android_shell"))
from bundle import allowed, json_bytes  # noqa: E402

TAG = r"[A-Za-z0-9][A-Za-z0-9_-]{0,79}"
DIGEST = r"[0-9a-f]{64}"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read_json(path):
    return json.loads(path.read_bytes())


def put(archive, name, data):
    entry = tarfile.TarInfo(name)
    entry.size = len(data)
    entry.mode = 0o644
    archive.addfile(entry, io.BytesIO(data))


def add_android_files(archive, channel, manifest, previous):
    build = manifest["build_id"]
    if not re.fullmatch(TAG, build) or build in {"android", "objects"}:
        raise ValueError("Invalid Android build ID")
    if previous and (manifest["generation"] <= previous["generation"]
                     or build == previous["build_id"]):
        raise ValueError("Android release must advance its version")
    shared = {entry["sha256"] for entry in previous["files"].values()} if previous else set()
    root = "web/app-bundle"
    for name, entry in manifest["files"].items():
        digest = entry["sha256"]
        if not allowed(name) or not re.fullmatch(DIGEST, digest):
            raise ValueError(f"Invalid Android asset: {name}")
        data = (channel / build / name).read_bytes()
        if len(data) != entry["size"] or sha(data) != digest:
            raise ValueError(f"Android asset does not match manifest: {name}")
        target = f"{root}/objects/{digest}"
        if digest not in shared:
            put(archive, target, data)
            shared.add(digest)
        link = tarfile.TarInfo(f"{root}/{build}/{name}")
        link.type = tarfile.SYMTYPE
        link.mode = 0o777
        link.linkname = posixpath.relpath(target, posixpath.dirname(link.name))
        archive.addfile(link)
    put(archive, f"{root}/manifest.json", json_bytes({**manifest, "object_store": 1}))


def pack(web, base_web, base_version, channel, previous, nginx, output, *,
         existing_apk=None, previous_light_build=None):
    version = read_json(web / "version.json")
    manifest = read_json(channel / "manifest.json")
    tag = version["build_id"]
    base_tag = base_version["build_id"]
    if (not re.fullmatch(TAG, tag) or not re.fullmatch(TAG, base_tag) or tag == base_tag
            or manifest["build_id"] != tag
            or version["api_sha256"] != base_version["api_sha256"]):
        raise ValueError("Web and Android release identifiers differ")
    if sha((base_web / "main.dart.js").read_bytes()) != base_version["js_sha256"]:
        raise ValueError("Retained build does not match production")
    javascript = (web / "main.dart.js").read_bytes()
    if sha(javascript) != version["js_sha256"] or tag.encode() not in javascript:
        raise ValueError("New Web JavaScript does not match its build ID or digest")
    expected_light = previous_light_build or base_tag
    if not re.fullmatch(TAG, expected_light) or (previous_light_build and not previous):
        raise ValueError("Missing or invalid previous Android channel")
    if previous and (previous.get("object_store") != 1 or previous["build_id"] != expected_light):
        raise ValueError("Previous Android channel does not match production")

    android = channel / "android"
    apk_updated = existing_apk is None
    apk = read_json(android / "latest.json") if apk_updated else existing_apk
    if (not 0 < apk["versionCode"] <= manifest["generation"]
            or apk["file"] != f"quizipedia-{apk['versionCode']}.apk"
            or not 0 < apk["size"] <= 100 * 1024 * 1024
            or not re.fullmatch(DIGEST, apk["sha256"])
            or not re.fullmatch(DIGEST, apk.get("certificate_sha256", ""))):
        raise ValueError("Invalid Light APK metadata")
    if apk_updated:
        if apk["versionCode"] != manifest["generation"]:
            raise ValueError("New Light APK must embed the current resource release")
        apk_bytes = (android / apk["file"]).read_bytes()
        if len(apk_bytes) != apk["size"] or sha(apk_bytes) != apk["sha256"]:
            raise ValueError("APK does not match its release metadata")
        with ZipFile(io.BytesIO(apk_bytes)) as package:
            root = "assets/web/"
            if json.loads(package.read(root + "bundle-manifest.json")) != manifest:
                raise ValueError("APK embeds a different resource release")
            for path, entry in manifest["files"].items():
                if entry["startup"] and sha(package.read(root + path)) != entry["sha256"]:
                    raise ValueError(f"APK startup asset differs: {path}")
    elif not previous or apk["versionCode"] > previous["generation"] or (android / "latest.json").exists():
        raise ValueError("The retained Light APK must already be part of the previous release")

    output.mkdir(parents=True, exist_ok=True)
    destination = output / f"{tag}.tar.gz"
    changed = []
    with tarfile.open(destination, "w:gz", compresslevel=4) as archive:
        for path in sorted(web.rglob("*")):
            if not path.is_file():
                continue
            name = path.relative_to(web).as_posix()
            if name == ".last_build_id" or name.startswith("app-bundle/"):
                continue
            data = path.read_bytes()
            old = base_web / name
            if name != "main.dart.js" and old.is_file() and old.read_bytes() == data:
                continue
            changed.append(name)
            put(archive, f"web/{name}", data)
        add_android_files(archive, channel, manifest, previous)
        if apk_updated:
            put(archive, f"web/app-bundle/android/{apk['file']}", apk_bytes)
            put(archive, "web/app-bundle/android/latest.json", json_bytes(apk))
        put(archive, "nginx.conf", nginx.read_bytes())
        put(archive, "Dockerfile", (
            f"FROM docker.io/library/quiz-master:{base_tag}\n"
            "COPY web/ /usr/share/nginx/html/\nCOPY nginx.conf /etc/nginx/nginx.conf\n"
        ).encode())
    metadata = {
        "build": version, "archive": destination.name, "archive_sha256": sha(destination.read_bytes()),
        "apk": apk, "apk_updated": apk_updated, "changed_web_files": changed,
    }
    (output / "candidate.json").write_bytes(json_bytes(metadata))
    print(json.dumps(metadata))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for option in ("web", "base-web", "base-version", "channel", "nginx", "output"):
        parser.add_argument("--" + option, type=Path, required=True)
    parser.add_argument("--previous", type=Path)
    parser.add_argument("--previous-light-build")
    parser.add_argument("--existing-apk", type=Path)
    args = parser.parse_args()
    pack(args.web, args.base_web, read_json(args.base_version), args.channel,
         read_json(args.previous) if args.previous else None, args.nginx, args.output,
         existing_apk=read_json(args.existing_apk) if args.existing_apk else None,
         previous_light_build=args.previous_light_build)
