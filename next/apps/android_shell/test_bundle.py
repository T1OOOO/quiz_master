import json
import tempfile
import unittest
from pathlib import Path

import bundle
import apk_release


class BundleTest(unittest.TestCase):
    def test_publish_preserves_previous_version_and_updates_pointer_last(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            releases = root / "app-bundle"
            first = bundle.publish(releases, "one", 1, {"index.html": b"old"})
            second = bundle.publish(releases, "two", 2, {"index.html": b"new"})
            self.assertEqual((releases / "one/index.html").read_bytes(), b"old")
            self.assertEqual((releases / "two/index.html").read_bytes(), b"new")
            self.assertEqual(json.loads((releases / "manifest.json").read_text()), second)
            self.assertNotEqual(first["files"]["index.html"], second["files"]["index.html"])
            with self.assertRaises(ValueError):
                bundle.publish(releases, "two", 2, {"index.html": b"replaced"})
            with self.assertRaises(ValueError):
                bundle.publish(releases, "stale", 1, {"index.html": b"stale"})
            self.assertEqual((releases / "two/index.html").read_bytes(), b"new")

    def test_update_paths_cannot_shadow_api_or_escape_bundle(self):
        for name in ("../index.html", "assets/../index.html", "/index.html",
                     "v1/guests", "assets/%2F", "assets\\x", "assets//x"):
            self.assertFalse(bundle.allowed(name))
        self.assertTrue(bundle.allowed("assets/assets/quizipedia/atlas-home-preview.webp"))
        self.assertTrue(bundle.allowed("maplibre/maplibre-gl.js"))
        self.assertTrue(bundle.allowed("vr.html"))

    def test_rules_match_the_installed_app(self):
        java = (Path(__file__).parent / "app/src/main/java/org/kotopedia/quiz/shell/BundleManifest.java").read_text("utf-8")
        for name in bundle.ROOT_FILES | bundle.PREFIXES:
            self.assertIn(f'"{name}"', java)
        self.assertIn("MAX_JSON = 8 * 1024 * 1024", java)
        self.assertLess(bundle.MAX_JSON + 100, 8 * 1024 * 1024)

    def test_seed_contains_startup_and_keeps_large_content_lazy(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            releases = root / "app-bundle"
            manifest = bundle.publish(releases, "test", 1, {
                "index.html": b"home", "assets/AssetManifest.bin.json": b"manifest",
                "assets/assets/quizipedia/preview-cinema.webp": b"quiz cover",
                "assets/assets/quizipedia/preview-anatomy-orientation.webp": b"body cover",
                "assets/assets/quizipedia/map_v2/countries.geojson": b"map",
            })
            seed = root / "seed"
            bundle.seed(seed, releases, manifest)
            self.assertTrue((seed / "index.html").is_file())
            self.assertTrue((seed / "assets/assets/quizipedia/preview-cinema.webp").is_file())
            self.assertTrue((seed / "assets/assets/quizipedia/preview-anatomy-orientation.webp").is_file())
            self.assertFalse((seed / "assets/assets/quizipedia/map_v2/countries.geojson").exists())
            self.assertIn("assets/assets/quizipedia/map_v2/countries.geojson", manifest["files"])

    def test_apk_pointer_updates_without_overwriting_previous_package(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            source = root / "input.apk"
            source.write_bytes(b"first")
            apk_release.publish(root, source, 1, "1.0")
            source.write_bytes(b"second")
            current = apk_release.publish(root, source, 2, "2.0")
            with self.assertRaises(ValueError):
                apk_release.publish(root, source, 1, "1.0")
            self.assertEqual((root / "android/quizipedia-1.apk").read_bytes(), b"first")
            self.assertEqual(json.loads((root / "android/latest.json").read_text()), current)


if __name__ == "__main__":
    unittest.main()
