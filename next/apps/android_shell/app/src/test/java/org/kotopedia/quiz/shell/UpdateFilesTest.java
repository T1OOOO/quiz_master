package org.kotopedia.quiz.shell;

import static java.nio.charset.StandardCharsets.UTF_8;
import static org.junit.Assert.*;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.Rule;
import org.junit.Test;
import org.junit.rules.TemporaryFolder;

public class UpdateFilesTest {
    @Rule public TemporaryFolder temp = new TemporaryFolder();

    @Test public void rejectsBadDownloadWithoutOverwritingWorkingFile() throws Exception {
        Path path = temp.getRoot().toPath().resolve("startup.js");
        Files.write(path, "working".getBytes(UTF_8));
        byte[] verified = "new".getBytes(UTF_8);
        String hash = UpdateFiles.hex(UpdateFiles.sha256().digest(verified));
        assertThrows(IOException.class, () -> UpdateFiles.writeVerified(
                new ByteArrayInputStream("bad".getBytes(UTF_8)), path, verified.length, hash));
        assertThrows(IOException.class, () -> UpdateFiles.writeVerified(
                new ByteArrayInputStream("newextra".getBytes(UTF_8)), path, verified.length, hash));
        assertEquals("working", new String(Files.readAllBytes(path), UTF_8));
        try (var files = Files.list(path.getParent())) {
            assertEquals(1, files.count());
        }
        UpdateFiles.writeVerified(new ByteArrayInputStream(verified), path, verified.length, hash);
        assertTrue(UpdateFiles.matches(path, verified.length, hash));
        assertEquals("new", new String(Files.readAllBytes(path), UTF_8));
    }
}
