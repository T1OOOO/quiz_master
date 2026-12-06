import hashlib
import io
import json
import tarfile
import tempfile
import unittest
from pathlib import Path

from pack_frontend import add_android_files, pack, sha


class AndroidArchiveTest(unittest.TestCase):
    def test_frontend_only_release_does_not_publish_an_apk(self):
        import bundle

        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            web, base_web = root / "web", root / "base"
            web.mkdir()
            base_web.mkdir()
            (base_web / "main.dart.js").write_bytes(b"old")
            (web / "main.dart.js").write_bytes(b"quiz-new")
            base = {"build_id": "quiz-old", "api_sha256": "safe", "js_sha256": sha(b"old")}
            (web / "version.json").write_text(json.dumps({
                **base, "build_id": "quiz-new", "js_sha256": sha(b"quiz-new"),
            }))
            channel = root / "channel"
            first = bundle.publish(channel, "quiz-old", 53, {"index.html": b"old"})
            bundle.publish(channel, "quiz-new", 54, {"index.html": b"new"})
            apk = {
                "file": "quizipedia-53.apk", "versionCode": 53, "size": 123,
                "sha256": "b" * 64, "certificate_sha256": "a" * 64,
            }
            nginx = root / "nginx.conf"
            nginx.write_text("test config")
            pack(web, base_web, base, channel, {**first, "object_store": 1},
                 nginx, root, existing_apk=apk)
            split = {**first, "build_id": "quiz-old-light", "object_store": 1}
            with self.assertRaisesRegex(ValueError, "Previous Android channel"):
                pack(web, base_web, base, channel, split, nginx, root, existing_apk=apk)
            with self.assertRaisesRegex(ValueError, "Previous Android channel"):
                pack(web, base_web, base, channel, split, nginx, root,
                     existing_apk=apk, previous_light_build="quiz-other-light")
            pack(web, base_web, base, channel, split, nginx, root,
                 existing_apk=apk, previous_light_build="quiz-old-light")
            with tarfile.open(root / "quiz-new.tar.gz") as archive:
                self.assertFalse(any("/app-bundle/android/" in name for name in archive.getnames()))
                manifest = json.load(archive.extractfile("web/app-bundle/manifest.json"))
                self.assertEqual(manifest["generation"], 54)
            metadata = json.loads((root / "candidate.json").read_text())
            self.assertEqual(metadata["apk"], apk)
            self.assertFalse(metadata["apk_updated"])

    def test_new_version_reuses_unchanged_bytes_and_keeps_old_paths(self):
        import bundle

        with tempfile.TemporaryDirectory() as temp:
            channel = Path(temp) / "channel"
            first = bundle.publish(channel, "quiz-old", 1, {
                "index.html": b"old", "assets/unchanged": b"same",
            })
            second = bundle.publish(channel, "quiz-new", 2, {
                "index.html": b"new", "assets/unchanged": b"same",
            })
            old_digest = hashlib.sha256(b"same").hexdigest()
            payload = io.BytesIO()
            with tarfile.open(fileobj=payload, mode="w") as archive:
                add_android_files(archive, channel, second, first)
            payload.seek(0)
            with tarfile.open(fileobj=payload) as archive:
                path = "web/app-bundle/quiz-new/assets/unchanged"
                self.assertEqual(archive.getmember(path).linkname, "../../objects/" + old_digest)
                self.assertNotIn("web/app-bundle/objects/" + old_digest, archive.getnames())
                self.assertNotIn("web/app-bundle/quiz-old/index.html", archive.getnames())
                changed = hashlib.sha256(b"new").hexdigest()
                self.assertEqual(
                    archive.extractfile("web/app-bundle/objects/" + changed).read(), b"new",
                )


if __name__ == "__main__":
    unittest.main()
