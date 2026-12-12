package org.kotopedia.quiz.shell;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.database.MatrixCursor;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.provider.OpenableColumns;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;

/** Grants Android's installer read access to one already verified APK. */
public final class ApkFileProvider extends ContentProvider {
    @Override public boolean onCreate() { return true; }

    private File verifiedFile(Uri uri) throws FileNotFoundException {
        String name = uri.getEncodedPath();
        if (!"content".equals(uri.getScheme())
                || !(getContext().getPackageName() + ".updates").equals(uri.getAuthority())
                || name == null || !name.matches("/verified-[1-9][0-9]{0,9}\\.apk")) {
            throw new FileNotFoundException("Unrecognized update");
        }
        try {
            File directory = new File(getContext().getCacheDir(), "apk").getCanonicalFile();
            File file = new File(directory, name.substring(1));
            if (file.isFile() && file.equals(file.getCanonicalFile())) return file;
        } catch (IOException ignored) {
            // Treat an unreadable update as a missing file.
        }
        throw new FileNotFoundException("Verified update is unavailable");
    }

    @Override public ParcelFileDescriptor openFile(Uri uri, String mode) throws FileNotFoundException {
        if (!"r".equals(mode)) throw new FileNotFoundException("Read-only");
        return ParcelFileDescriptor.open(verifiedFile(uri), ParcelFileDescriptor.MODE_READ_ONLY);
    }

    @Override public String getType(Uri uri) {
        return "application/vnd.android.package-archive";
    }

    @Override public Cursor query(Uri uri, String[] projection, String selection,
                                  String[] selectionArgs, String sortOrder) {
        final File file;
        try {
            file = verifiedFile(uri);
        } catch (FileNotFoundException unavailable) {
            return null;
        }
        String[] columns = projection == null
                ? new String[]{OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE} : projection;
        MatrixCursor cursor = new MatrixCursor(columns, 1);
        MatrixCursor.RowBuilder row = cursor.newRow();
        for (String column : columns) {
            if (OpenableColumns.DISPLAY_NAME.equals(column)) row.add(file.getName());
            else if (OpenableColumns.SIZE.equals(column)) row.add(file.length());
            else row.add(null);
        }
        return cursor;
    }

    @Override public Uri insert(Uri uri, ContentValues values) { throw new UnsupportedOperationException(); }
    @Override public int update(Uri uri, ContentValues values, String selection, String[] selectionArgs) {
        throw new UnsupportedOperationException();
    }
    @Override public int delete(Uri uri, String selection, String[] selectionArgs) {
        throw new UnsupportedOperationException();
    }
}
