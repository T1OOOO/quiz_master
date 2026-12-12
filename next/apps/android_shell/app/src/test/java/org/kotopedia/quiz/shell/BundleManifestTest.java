package org.kotopedia.quiz.shell;

import static org.junit.Assert.*;

import org.json.JSONException;
import org.junit.Test;

public class BundleManifestTest {
    private static final String SHA = "0".repeat(64);

    @Test public void refusesEscapingPathsAndServerRoutes() {
        for (String path : new String[] {"../index.html", "assets/../b", "/index.html",
                "assets/%2f", "assets//file", "v1/guests", "assets\\file"}) {
            assertFalse(path, BundleManifest.allowedPath(path));
        }
        assertTrue(BundleManifest.allowedPath("canvaskit/chromium/canvaskit.wasm"));
        assertTrue(BundleManifest.allowedPath("assets/assets/quizipedia/atlas-home-preview.webp"));
    }

    @Test public void acceptsCompleteManifestAndRejectsInvalidMetadata() throws Exception {
        BundleManifest manifest = new BundleManifest(json("one", SHA, 4));
        assertEquals("one", manifest.id);
        assertEquals(2, manifest.generation);
        assertEquals(4, manifest.files.get("index.html").size());
        assertThrows(JSONException.class, () -> new BundleManifest(json("..", SHA, 4)));
        assertThrows(JSONException.class, () -> new BundleManifest(json("one", "bad", 4)));
        assertThrows(JSONException.class, () -> new BundleManifest(json("one", SHA, -1)));
        assertThrows(JSONException.class, () -> new BundleManifest(
                "{\"schema\":1,\"build_id\":\"one\",\"generation\":2,\"files\":{}}"));
    }

    private static String json(String id, String sha, int size) {
        String entry = "{\"size\":" + size + ",\"sha256\":\"" + sha + "\",\"startup\":true}";
        return "{\"schema\":1,\"build_id\":\"" + id + "\",\"generation\":2,\"files\":{"
                + String.join(",", BundleManifest.CORE.stream().map(p -> "\"" + p + "\":" + entry).toList())
                + "}}";
    }
}
