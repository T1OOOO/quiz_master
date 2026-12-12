package org.kotopedia.quiz.shell;

import android.content.Context;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.Signature;
import android.os.Build;
import java.io.IOException;
import java.net.URI;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.HashSet;
import java.util.Set;
import org.json.JSONException;
import org.json.JSONObject;

final class ApkUpdates {
    private static final String CHANNEL = "/app-bundle/android/";

    record Release(long code, String name, String file, long size, String sha256) {}

    static Release check(Context context) throws IOException, JSONException, PackageManager.NameNotFoundException {
        JSONObject json = new JSONObject(UpdateFiles.json(
                WebBundles.ORIGIN.resolve(CHANNEL + "latest.json"), 16 * 1024));
        Release release = new Release(json.getLong("versionCode"), json.getString("versionName"),
                json.getString("file"), json.getLong("size"), json.getString("sha256"));
        if (!release.file.matches("[A-Za-z0-9][A-Za-z0-9_.-]{0,100}\\.apk")
                || release.name.isEmpty() || release.name.length() > 64
                || release.size <= 0 || release.size > 100L * 1024 * 1024
                || !BundleManifest.validHash(release.sha256)) {
            throw new JSONException("Invalid APK release");
        }
        return release.code > version(installed(context)) ? release : null;
    }

    static Path download(Context context, Release release)
            throws IOException, PackageManager.NameNotFoundException {
        URI uri = WebBundles.ORIGIN.resolve(CHANNEL + release.file);
        Path directory = context.getCacheDir().toPath().resolve("apk");
        Files.createDirectories(directory);
        Path candidate = Files.createTempFile(directory, ".verify-", ".apk");
        try {
            UpdateFiles.request(uri, input ->
                    UpdateFiles.writeVerified(input, candidate, release.size, release.sha256));
            PackageInfo current = installed(context);
            PackageInfo archive = context.getPackageManager().getPackageArchiveInfo(candidate.toString(),
                    signatureFlags());
            Set<String> trusted = signers(current);
            if (archive == null || !context.getPackageName().equals(archive.packageName)
                    || version(archive) != release.code || version(archive) <= version(current)
                    || trusted.isEmpty() || !trusted.equals(signers(archive))) {
                throw new IOException("APK package, version or signing certificate does not match");
            }
            Path file = directory.resolve("verified-" + release.code + ".apk");
            return Files.move(candidate, file, StandardCopyOption.ATOMIC_MOVE,
                    StandardCopyOption.REPLACE_EXISTING);
        } finally {
            Files.deleteIfExists(candidate);
        }
    }

    @SuppressWarnings("deprecation")
    private static PackageInfo installed(Context context) throws PackageManager.NameNotFoundException {
        return context.getPackageManager().getPackageInfo(context.getPackageName(), signatureFlags());
    }

    @SuppressWarnings("deprecation")
    private static int signatureFlags() {
        return Build.VERSION.SDK_INT >= 28 ? PackageManager.GET_SIGNING_CERTIFICATES
                : PackageManager.GET_SIGNATURES;
    }

    @SuppressWarnings("deprecation")
    private static long version(PackageInfo info) {
        return Build.VERSION.SDK_INT >= 28 ? info.getLongVersionCode() : info.versionCode;
    }

    @SuppressWarnings("deprecation")
    private static Set<String> signers(PackageInfo info) {
        Signature[] signatures = Build.VERSION.SDK_INT >= 28
                ? (info.signingInfo == null ? null : info.signingInfo.getApkContentsSigners())
                : info.signatures;
        Set<String> checksums = new HashSet<>();
        if (signatures != null) {
            for (Signature signature : signatures) {
                checksums.add(UpdateFiles.hex(UpdateFiles.sha256().digest(signature.toByteArray())));
            }
        }
        return checksums;
    }
}
