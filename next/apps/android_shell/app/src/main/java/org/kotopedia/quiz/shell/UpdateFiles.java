package org.kotopedia.quiz.shell;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

final class UpdateFiles {
    interface Download {
        void read(InputStream input) throws IOException;
    }

    static void request(URI uri, Download body) throws IOException {
        if (!"https".equals(uri.getScheme())) throw new IOException("HTTPS is required");
        HttpURLConnection connection = (HttpURLConnection) uri.toURL().openConnection();
        connection.setInstanceFollowRedirects(false);
        connection.setConnectTimeout(12000);
        connection.setReadTimeout(20000);
        connection.setUseCaches(false);
        connection.setRequestProperty("Cache-Control", "no-cache");
        try {
            int status = connection.getResponseCode();
            if (status != 200) throw new IOException("HTTP " + status);
            try (InputStream input = connection.getInputStream()) {
                body.read(input);
            }
        } finally {
            connection.disconnect();
        }
    }

    static String json(URI uri, int limit) throws IOException {
        ByteArrayOutputStream data = new ByteArrayOutputStream();
        request(uri, input -> copy(input, data, limit, null));
        return new String(data.toByteArray(), StandardCharsets.UTF_8);
    }

    static String localJson(Path file, int limit) throws IOException {
        ByteArrayOutputStream data = new ByteArrayOutputStream();
        try (InputStream input = Files.newInputStream(file)) {
            copy(input, data, limit, null);
        }
        return new String(data.toByteArray(), StandardCharsets.UTF_8);
    }

    static void writeVerified(InputStream input, Path target, long size, String sha)
            throws IOException {
        Files.createDirectories(target.getParent());
        Path temporary = Files.createTempFile(target.getParent(), ".part-", null);
        try {
            MessageDigest digest = sha256();
            long actual;
            try (OutputStream output = Files.newOutputStream(temporary)) {
                actual = copy(input, output, size, digest);
            }
            if (actual != size || !sha.equals(hex(digest.digest()))) {
                throw new IOException("Download length or checksum does not match");
            }
            Files.move(temporary, target, StandardCopyOption.ATOMIC_MOVE,
                    StandardCopyOption.REPLACE_EXISTING);
        } finally {
            Files.deleteIfExists(temporary);
        }
    }

    static boolean matches(Path file, long size, String sha) throws IOException {
        if (!Files.isRegularFile(file) || Files.size(file) != size) return false;
        MessageDigest digest = sha256();
        try (InputStream input = Files.newInputStream(file)) {
            copy(input, null, size, digest);
        }
        return sha.equals(hex(digest.digest()));
    }

    private static long copy(InputStream input, OutputStream output, long limit, MessageDigest digest)
            throws IOException {
        byte[] buffer = new byte[32 * 1024];
        long size = 0;
        for (int n; (n = input.read(buffer)) != -1;) {
            size += n;
            if (size > limit) throw new IOException("Download exceeds limit");
            if (digest != null) digest.update(buffer, 0, n);
            if (output != null) output.write(buffer, 0, n);
        }
        return size;
    }

    static MessageDigest sha256() {
        try {
            return MessageDigest.getInstance("SHA-256");
        } catch (NoSuchAlgorithmException unavailable) {
            throw new IllegalStateException(unavailable);
        }
    }

    static String hex(byte[] bytes) {
        StringBuilder text = new StringBuilder(bytes.length * 2);
        for (byte value : bytes) {
            text.append(Character.forDigit((value & 255) >>> 4, 16));
            text.append(Character.forDigit(value & 15, 16));
        }
        return text.toString();
    }
}
