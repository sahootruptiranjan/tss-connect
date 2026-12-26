package util;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import javax.servlet.http.Part;

/**
 * Safe file upload helper storing avatars and task attachments outside the WAR directory
 * so uploaded files persist across redeployments and cannot execute as JSPs.
 */
public final class FileUploadUtil {

    public static final long MAX_IMAGE_BYTES = 2L * 1024L * 1024L;       // 2 MB
    public static final long MAX_ATTACHMENT_BYTES = 5L * 1024L * 1024L;  // 5 MB

    private static final Set<String> IMAGE_EXTS = new HashSet<>(Arrays.asList(
            ".png", ".jpg", ".jpeg", ".webp", ".gif"));
    private static final Set<String> ATTACHMENT_EXTS = new HashSet<>(Arrays.asList(
            ".png", ".jpg", ".jpeg", ".webp", ".pdf", ".doc", ".docx", ".ppt", ".pptx", ".xls", ".xlsx", ".txt", ".zip"));

    private FileUploadUtil() {
        // Utility class
    }

    public static Path getBaseUploadDir() {
        String custom = System.getProperty("tss.upload.dir");
        if (custom == null || custom.trim().isEmpty()) {
            custom = System.getenv("TSS_UPLOAD_DIR");
        }
        if (custom != null && !custom.trim().isEmpty()) {
            return Paths.get(custom.trim());
        }
        return Paths.get(System.getProperty("user.home"), "tss_connect_uploads");
    }

    /**
     * Validates and saves an uploaded profile image. Returns the relative path (e.g. "avatars/uuid.png")
     * or null if no file was supplied.
     */
    public static String saveProfileImage(Part part) throws IOException {
        return savePart(part, "avatars", IMAGE_EXTS, MAX_IMAGE_BYTES);
    }

    /**
     * Validates and saves a task attachment. Returns the relative path (e.g. "attachments/uuid.pdf")
     * or null if no file was supplied.
     */
    public static String saveTaskAttachment(Part part) throws IOException {
        return savePart(part, "attachments", ATTACHMENT_EXTS, MAX_ATTACHMENT_BYTES);
    }

    public static String extractOriginalFileName(Part part) {
        if (part == null) {
            return null;
        }
        String submitted = part.getSubmittedFileName();
        if (submitted == null || submitted.trim().isEmpty()) {
            return null;
        }
        String name = new File(submitted).getName();
        return ValidationUtil.truncate(name.replaceAll("[^A-Za-z0-9._\\- ]", "_"), 120);
    }

    private static String savePart(Part part, String folder, Set<String> allowedExts, long maxBytes) throws IOException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        String original = extractOriginalFileName(part);
        if (original == null || original.isEmpty()) {
            return null;
        }
        if (part.getSize() > maxBytes) {
            throw new IOException("Uploaded file exceeds the maximum allowed size (" + (maxBytes / (1024 * 1024)) + " MB).");
        }
        String ext = getExtension(original);
        if (!allowedExts.contains(ext)) {
            throw new IOException("File type " + ext + " is not allowed.");
        }

        Path dir = getBaseUploadDir().resolve(folder);
        Files.createDirectories(dir);

        String storedName = UUID.randomUUID().toString().replace("-", "") + ext;
        Path target = dir.resolve(storedName).normalize();
        if (!target.startsWith(dir.normalize())) {
            throw new IOException("Invalid upload path.");
        }

        try (InputStream is = part.getInputStream()) {
            Files.copy(is, target, StandardCopyOption.REPLACE_EXISTING);
        }
        return folder + "/" + storedName;
    }

    public static Path resolveSafeFile(String relativePath) {
        if (ValidationUtil.isBlank(relativePath)) {
            return null;
        }
        String clean = relativePath.replace("\\", "/");
        if (clean.startsWith("/")) {
            clean = clean.substring(1);
        }
        if (clean.contains("..")) {
            return null;
        }
        Path base = getBaseUploadDir().normalize();
        Path resolved = base.resolve(clean).normalize();
        return resolved.startsWith(base) ? resolved : null;
    }

    private static String getExtension(String fileName) {
        int idx = fileName.lastIndexOf('.');
        if (idx < 0 || idx == fileName.length() - 1) {
            return "";
        }
        return fileName.substring(idx).toLowerCase(Locale.ROOT);
    }
}
