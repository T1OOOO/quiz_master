import hashlib
import io
import tarfile
import tempfile
import unittest
from pathlib import Path

from pack_frontend import add_android_files


class AndroidArchiveTest(unittest.TestCase):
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
