package org.kotopedia.quiz.shell;

import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;
import org.json.JSONException;
import org.json.JSONObject;

final class BundleManifest {
    static final long MAX_FILE = 64L * 1024 * 1024;
    static final int MAX_JSON = 8 * 1024 * 1024;
    static final List<String> CORE = Collections.unmodifiableList(Arrays.asList(
            "index.html", "main.dart.js", "flutter_bootstrap.js",
            "canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm",
            "canvaskit/chromium/canvaskit.js", "canvaskit/chromium/canvaskit.wasm",
            "assets/AssetManifest.bin.json", "assets/FontManifest.json"));
    private static final List<String> ROOT_FILES = Arrays.asList(
            "index.html", "main.dart.js", "flutter.js", "flutter_bootstrap.js",
            "startup.js", "startup.css", "favicon.png", "manifest.json",
            "atlas-overview.webp", "version.json", "vr.html", "vr.js");
    private static final List<String> PREFIXES = Arrays.asList(
            "assets", "canvaskit", "icons", "flags", "maplibre");
    private static final Pattern ID = Pattern.compile("[A-Za-z0-9][A-Za-z0-9_-]{0,79}");
    private static final Pattern SEGMENT = Pattern.compile("[A-Za-z0-9_@.-]+");
    private static final Pattern SHA = Pattern.compile("[0-9a-f]{64}");

    record Entry(long size, String sha256, boolean startup) {}

    final String id, raw;
    final long generation;
    final Map<String, Entry> files;

    BundleManifest(String raw) throws JSONException {
        JSONObject json = new JSONObject(raw);
        id = json.getString("build_id");
        generation = json.getLong("generation");
        if (json.getInt("schema") != 1 || !validId(id) || generation < 0) {
            throw new JSONException("Invalid bundle identity");
        }
        JSONObject paths = json.getJSONObject("files");
        Map<String, Entry> parsed = new LinkedHashMap<>();
        long startupBytes = 0;
        for (java.util.Iterator<String> names = paths.keys(); names.hasNext();) {
            String path = names.next();
            JSONObject file = paths.getJSONObject(path);
            Entry entry = new Entry(file.getLong("size"), file.getString("sha256"),
                    file.getBoolean("startup"));
            if (!allowedPath(path) || entry.size() < 0 || entry.size() > MAX_FILE
                    || !validHash(entry.sha256())) {
                throw new JSONException("Invalid web file declaration");
            }
            if (entry.startup()) startupBytes += entry.size();
            parsed.put(path, entry);
        }
        if (startupBytes > MAX_FILE) throw new JSONException("Startup bundle is too large");
        for (String path : CORE) {
            Entry entry = parsed.get(path);
            if (entry == null || !entry.startup() || entry.size() == 0) {
                throw new JSONException("Missing startup file: " + path);
            }
        }
        files = Collections.unmodifiableMap(parsed);
        this.raw = raw;
    }

    static boolean validId(String id) {
        return id != null && !id.equals("android") && ID.matcher(id).matches();
    }

    static boolean validHash(String digest) {
        return digest != null && SHA.matcher(digest).matches();
    }

    static boolean allowedPath(String path) {
        if (path == null || path.length() > 350) return false;
        if (ROOT_FILES.contains(path)) return true;
        String[] parts = path.split("/", -1);
        if (parts.length < 2 || !PREFIXES.contains(parts[0])) return false;
        for (String part : parts) {
            if (".".equals(part) || "..".equals(part) || !SEGMENT.matcher(part).matches()) {
                return false;
            }
        }
        return true;
    }
}
