package controller;

import dao.StudentDAO;
import filter.SecurityFilter;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Student;
import util.PasswordUtil;
import util.ValidationUtil;

/**
 * Handles student login and simulated forgot-password notification flow.
 */
@WebServlet(urlPatterns = {"/login", "/forgot-password"})
public class LoginServlet extends HttpServlet {

    private final StudentDAO studentDAO = new StudentDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!ValidationUtil.isValidCsrf(request)) {
            ValidationUtil.setError(request, "Your session expired. Please try again.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String path = request.getServletPath();
        if ("/forgot-password".equals(path)) {
            handleForgotPassword(request, response);
            return;
        }

        String email = ValidationUtil.trim(request.getParameter("email"));
        String password = request.getParameter("password");
        boolean rememberMe = "on".equals(request.getParameter("rememberMe"));

        if (!ValidationUtil.isValidEmail(email) || ValidationUtil.isBlank(password)) {
            ValidationUtil.setError(request, "Please enter a valid email address and password.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            Student student = studentDAO.findByEmail(email);
            if (student == null || !PasswordUtil.verifyPassword(password, student.getPasswordHash())) {
                ValidationUtil.setError(request, "Invalid email or password. Please check your credentials and try again.");
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }
            if (!student.isActive()) {
                ValidationUtil.setError(request, "Your account has been deactivated by an administrator.");
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }

            // Regenerate session to mitigate session fixation
            HttpSession oldSession = request.getSession(false);
            String redirectTarget = null;
            if (oldSession != null) {
                Object target = oldSession.getAttribute("redirectAfterLogin");
                if (target instanceof String) {
                    redirectTarget = (String) target;
                }
                oldSession.invalidate();
            }

            HttpSession session = request.getSession(true);
            session.setAttribute("studentUser", student);
            session.setAttribute("userRole", "STUDENT");
            ValidationUtil.ensureCsrfToken(session);

            if (rememberMe) {
                String rawToken = PasswordUtil.generateToken(32);
                studentDAO.updateRememberToken(student.getStudentId(), PasswordUtil.sha256Hex(rawToken));
                Cookie cookie = new Cookie(SecurityFilter.REMEMBER_COOKIE, rawToken);
                cookie.setHttpOnly(true);
                cookie.setMaxAge(7 * 24 * 60 * 60);
                cookie.setPath(request.getContextPath().isEmpty() ? "/" : request.getContextPath());
                response.addCookie(cookie);
            }

            ValidationUtil.setSuccess(request, "Welcome back, " + student.getFullName() + "!");
            String safePath = ValidationUtil.safeRedirect(redirectTarget, "/dashboard.jsp");
            response.sendRedirect(request.getContextPath() + safePath);
        } catch (SQLException ex) {
            log("Database error during student login", ex);
            ValidationUtil.setError(request, "Could not connect to the database. Please verify MySQL is running and configured in db.properties.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
        }
    }

    private void handleForgotPassword(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String email = ValidationUtil.trim(request.getParameter("resetEmail"));
        if (!ValidationUtil.isValidEmail(email)) {
            ValidationUtil.setError(request, "Please enter a valid registered email address.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        // Academic demo notice: no outbound SMTP server configured by default
        ValidationUtil.setInfo(request,
                "Password reset request recorded for " + email
                + ". In this local academic setup, no email server is configured — please contact the TSS Connect admin to reset a password.");
        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }
}
