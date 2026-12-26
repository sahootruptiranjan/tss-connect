package controller;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import util.FileUploadUtil;

/**
 * Safely serves user-uploaded avatars and task attachments from the persistent upload folder.
 */
@WebServlet("/uploads/*")
public class UploadServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        Path file = FileUploadUtil.resolveSafeFile(pathInfo);
        if (file == null || !Files.exists(file) || !Files.isRegularFile(file)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String mime = getServletContext().getMimeType(file.getFileName().toString());
        if (mime == null) {
            mime = "application/octet-stream";
        }
        response.setContentType(mime);
        response.setHeader("X-Content-Type-Options", "nosniff");
        // Force download for non-image attachments to reduce XSS risk
        if (!mime.startsWith("image/")) {
            response.setHeader("Content-Disposition", "attachment; filename=\"" + file.getFileName().toString() + "\"");
        }
        response.setContentLengthLong(Files.size(file));
        Files.copy(file, response.getOutputStream());
    }
}
