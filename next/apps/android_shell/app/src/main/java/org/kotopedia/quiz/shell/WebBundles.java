package org.kotopedia.quiz.shell;

import android.content.Context;
import android.content.SharedPreferences;
import android.net.Uri;
import android.util.Log;
import android.webkit.MimeTypeMap;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Collections;
import java.util.Comparator;
import java.util.Map;
import java.util.stream.Stream;
import org.json.JSONException;

final class WebBundles {
    static final URI ORIGIN = URI.create("https://quiz.kotopedia.org");
    private static final String RECEIPT = "bundle-manifest.json";
    private static final Object STORE = new Object();

    private record Snapshot(BundleManifest manifest, Path directory) {}

    private final Context context;
    private final SharedPreferences preferences;
    private final Path installed, downloads;
    private final Snapshot embedded;
    private volatile Snapshot active, ready;

    WebBundles(Context context) throws IOException, JSONException {
        this.context = context.getApplicationContext();
        preferences = this.context.getSharedPreferences("quiz-web-bundles", Context.MODE_PRIVATE);
        installed = this.context.getFilesDir().toPath().resolve("web-bundles");
        downloads = this.context.getCacheDir().toPath().resolve("web-files");
        try (InputStream input = this.context.getAssets().open("web/" + RECEIPT)) {
            ByteArrayOutputStream bytes = new ByteArrayOutputStream();
            byte[] buffer = new byte[16384];
            for (int n; (n = input.read(buffer)) != -1;) {
                if (bytes.size() + n > BundleManifest.MAX_JSON) throw new IOException("Seed manifest too large");
                bytes.write(buffer, 0, n);
            }
            embedded = new Snapshot(new BundleManifest(new String(bytes.toByteArray(),
                    StandardCharsets.UTF_8)), null);
        }
        synchronized (STORE) {
            Snapshot saved = stored(preferences.getString("active", null));
            if (saved == null) saved = stored(preferences.getString("previous", null));
            active = saved != null && saved.manifest.generation > embedded.manifest.generation
                    ? saved : embedded;
            Snapshot pending = stored(preferences.getString("pending", null));
            if (pending != null && pending.manifest.generation > active.manifest.generation) {
                ready = pending;
                applyReady();
            }
            prune(active.manifest.id, readyId(), preferences.getString("previous", null));
        }
    }

    String activeId() { return active.manifest.id; }

    String readyId() { return ready == null ? null : ready.manifest.id; }

    boolean applyReady() {
        synchronized (STORE) {
            Snapshot next = ready;
            if (next == null) return false;
            String previous = active.manifest.id;
            if (!preferences.edit().putString("active", next.manifest.id)
                    .putString("previous", previous).remove("pending").commit()) return false;
            active = next;
            ready = null;
            return true;
        }
    }

    BundleManifest available() throws IOException, JSONException {
        BundleManifest manifest = new BundleManifest(UpdateFiles.json(
                ORIGIN.resolve("/app-bundle/manifest.json"), BundleManifest.MAX_JSON));
        Snapshot from = active;
        return manifest.id.equals(from.manifest.id) || manifest.generation <= from.manifest.generation
                ? null : manifest;
    }

    void prepare(BundleManifest manifest) throws IOException, JSONException {
        synchronized (STORE) {
            Snapshot from = active;
            if (manifest.id.equals(from.manifest.id)
                    || manifest.generation <= from.manifest.generation) return;
            Snapshot pending = ready;
            if (pending != null) {
                if (manifest.id.equals(pending.manifest.id)
                        && !manifest.raw.equals(pending.manifest.raw)) {
                    throw new IOException("Published bundle ID was reused");
                }
                if (manifest.generation <= pending.manifest.generation) return;
            }
            Files.createDirectories(installed);
            Path target = installed.resolve(manifest.id);
            if (Files.exists(target)) {
                Snapshot verified = stored(manifest.id);
                if (verified == null) {
                    removeTree(target);
                } else if (!verified.manifest.raw.equals(manifest.raw)) {
                    throw new IOException("Published bundle ID was reused");
                } else {
                    setPending(verified);
                    return;
                }
            }
            Path staging = Files.createTempDirectory(installed, ".incoming-");
            try {
                for (Map.Entry<String, BundleManifest.Entry> resource : manifest.files.entrySet()) {
                    String path = resource.getKey();
                    BundleManifest.Entry file = resource.getValue();
                    if (!file.startup()) continue;
                    Path destination = staging.resolve(path);
                    BundleManifest.Entry old = from.manifest.files.get(path);
                    boolean unchanged = old != null && old.startup() && old.size() == file.size()
                            && old.sha256().equals(file.sha256());
                    if (unchanged) {
                        try (InputStream input = openStartup(from, path)) {
                            UpdateFiles.writeVerified(input, destination, file.size(), file.sha256());
                            continue;
                        } catch (IOException corrupt) {
                            Log.w("QuizBundles", "Refreshing a damaged local file");
                        }
                    }
                    UpdateFiles.request(assetUri(manifest, path), input ->
                            UpdateFiles.writeVerified(input, destination, file.size(), file.sha256()));
                }
                Files.write(staging.resolve(RECEIPT), manifest.raw.getBytes(StandardCharsets.UTF_8));
                Files.move(staging, target, StandardCopyOption.ATOMIC_MOVE);
                setPending(new Snapshot(manifest, target));
            } finally {
                removeTree(staging);
            }
        }
    }

    private void setPending(Snapshot verified) throws IOException {
        if (!preferences.edit().putString("pending", verified.manifest.id).commit()) {
            throw new IOException("Unable to save pending update");
        }
        ready = verified;
        prune(active.manifest.id, verified.manifest.id, null);
    }

    private Snapshot stored(String id) {
        if (!BundleManifest.validId(id)) return null;
        Path directory = installed.resolve(id);
        if (!Files.isRegularFile(directory.resolve(RECEIPT))) return null;
        try {
            BundleManifest manifest = new BundleManifest(
                    UpdateFiles.localJson(directory.resolve(RECEIPT), BundleManifest.MAX_JSON));
            if (!id.equals(manifest.id)) return null;
            for (Map.Entry<String, BundleManifest.Entry> file : manifest.files.entrySet()) {
                BundleManifest.Entry entry = file.getValue();
                if (entry.startup() && !UpdateFiles.matches(
                        directory.resolve(file.getKey()), entry.size(), entry.sha256())) return null;
            }
            return new Snapshot(manifest, directory);
        } catch (IOException | JSONException invalid) {
            return null;
        }
    }

    static boolean onOrigin(Uri uri) {
        return "https".equals(uri.getScheme()) && ORIGIN.getHost().equalsIgnoreCase(uri.getHost())
                && uri.getUserInfo() == null && (uri.getPort() == -1 || uri.getPort() == 443);
    }

    WebResourceResponse response(WebResourceRequest request) {
        if (!"GET".equals(request.getMethod()) || !onOrigin(request.getUrl())) return null;
        String encoded = request.getUrl().getEncodedPath();
        String path = encoded == null || encoded.length() <= 1 ? "index.html" : encoded.substring(1);
        if (path.startsWith("v1/") || path.startsWith("health/") || path.startsWith("app-bundle/")
                || path.startsWith(".well-known/")) return null;
        Snapshot snapshot = active;
        if (!BundleManifest.allowedPath(path)) {
            if (!request.isForMainFrame() || path.contains(".") || path.contains("%")) return null;
            path = "index.html";
        }
        BundleManifest.Entry entry = snapshot.manifest.files.get(path);
        if (entry == null) return failure(404, "Not Found");
        try {
            InputStream input = entry.startup() ? openStartup(snapshot, path) : openLazy(snapshot, path, entry);
            String mime = mime(path);
            String encoding = mime.startsWith("text/") || mime.equals("application/json") ? "utf-8" : null;
            return new WebResourceResponse(mime, encoding, 200, "OK",
                    Collections.singletonMap("Cache-Control", "no-store"), input);
        } catch (IOException unavailable) {
            return failure(503, "Service Unavailable");
        }
    }

    private InputStream openStartup(Snapshot snapshot, String path) throws IOException {
        return snapshot.directory == null ? context.getAssets().open("web/" + path)
                : Files.newInputStream(snapshot.directory.resolve(path));
    }

    private InputStream openLazy(Snapshot snapshot, String path, BundleManifest.Entry entry)
            throws IOException {
        Path cached = downloads.resolve(snapshot.manifest.id).resolve(path);
        if (!Files.isRegularFile(cached) || Files.size(cached) != entry.size()) {
            try {
                UpdateFiles.request(assetUri(snapshot.manifest, path), input ->
                        UpdateFiles.writeVerified(input, cached, entry.size(), entry.sha256()));
            } catch (IOException unavailable) {
                if (snapshot.directory != null) throw unavailable;
                // The first APK can use the matching site assets before an update channel is published.
                UpdateFiles.request(ORIGIN.resolve("/" + path), input ->
                        UpdateFiles.writeVerified(input, cached, entry.size(), entry.sha256()));
            }
        }
        return Files.newInputStream(cached);
    }

    private static URI assetUri(BundleManifest manifest, String path) {
        return ORIGIN.resolve("/app-bundle/" + manifest.id + "/" + path);
    }

    private void prune(String keep, String other, String previous) {
        for (Path root : new Path[]{installed, downloads}) {
            if (!Files.isDirectory(root)) continue;
            try (Stream<Path> paths = Files.list(root)) {
                paths.filter(path -> {
                    String name = path.getFileName().toString();
                    return !name.equals(keep) && !name.equals(other) && !name.equals(previous);
                }).forEach(WebBundles::removeTree);
            } catch (IOException ignored) {
                Log.w("QuizBundles", "Could not clear old bundles");
            }
        }
    }

    private static void removeTree(Path directory) {
        if (!Files.exists(directory)) return;
        try (Stream<Path> files = Files.walk(directory)) {
            for (Path path : (Iterable<Path>) files.sorted(Comparator.reverseOrder())::iterator) {
                Files.deleteIfExists(path);
            }
        } catch (IOException ignored) {
            Log.w("QuizBundles", "Could not clear a staging directory");
        }
    }

    private static String mime(String file) {
        String extension = file.substring(file.lastIndexOf('.') + 1);
        return switch (extension) {
            case "mjs", "js" -> "text/javascript";
            case "wasm" -> "application/wasm";
            case "json", "geojson" -> "application/json";
            case "woff2" -> "font/woff2";
            case "webp" -> "image/webp";
            default -> {
                String type = MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension);
                yield type == null ? "application/octet-stream" : type;
            }
        };
    }

    private static WebResourceResponse failure(int status, String reason) {
        return new WebResourceResponse("text/plain", "utf-8", status, reason,
                Collections.singletonMap("Cache-Control", "no-store"),
                new ByteArrayInputStream(reason.getBytes(StandardCharsets.UTF_8)));
    }
}
