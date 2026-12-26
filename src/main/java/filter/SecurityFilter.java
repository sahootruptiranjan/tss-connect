package filter;

import dao.MessageDAO;
import dao.NotificationDAO;
import dao.StudentDAO;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Student;
import util.PasswordUtil;
import util.ValidationUtil;

/**
 * Global security filter:
 *  - Forces UTF-8 request/response encoding
 *  - Adds baseline HTTP security headers
 *  - Ensures CSRF token in session
 *  - Restores remember-me student session if valid
 *  - Enforces student and admin page authorization
 */
@WebFilter("/*")
public class SecurityFilter implements Filter {

    public static final String REMEMBER_COOKIE = "TSS_REMEMBER";
    private static final Set<String> STUDENT_PAGES = new HashSet<>(Arrays.asList(
            "/dashboard.jsp", "/post-task.jsp", "/my-tasks.jsp",
            "/profile.jsp", "/messages.jsp", "/reviews.jsp"));
    private static final Set<String> ADMIN_PAGES = new HashSet<>(Arrays.asList(
            "/admin-dashboard.jsp"));

    private final StudentDAO studentDAO = new StudentDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();
    private final MessageDAO messageDAO = new MessageDAO();

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // no-op
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String path = request.getServletPath();
        // Skip heavy processing for static assets
        if (path != null && path.startsWith("/assets/")) {
            chain.doFilter(req, res);
            return;
        }

        // Security headers
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("X-Frame-Options", "SAMEORIGIN");
        response.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");

        HttpSession session = request.getSession(true);
        ValidationUtil.ensureCsrfToken(session);

        // Remember-me auto-login for students
        if (session.getAttribute("studentUser") == null && session.getAttribute("adminUser") == null) {
            restoreRememberMe(request, session);
        }

        // Refresh unread counts lightly for logged-in students on JSP views
        if (path != null && path.endsWith(".jsp") && session.getAttribute("studentUser") instanceof Student) {
            Student current = (Student) session.getAttribute("studentUser");
            try {
                request.setAttribute("unreadNotifications", notificationDAO.countUnread(current.getStudentId()));
                request.setAttribute("unreadMessages", messageDAO.countUnread(current.getStudentId()));
            } catch (SQLException ignored) {
                request.setAttribute("unreadNotifications", 0);
                request.setAttribute("unreadMessages", 0);
            }
        }

        // Enforce student authentication
        if (path != null && STUDENT_PAGES.contains(path)) {
            if (!(session.getAttribute("studentUser") instanceof Student)) {
                String qs = request.getQueryString();
                String target = path + (qs != null && !qs.isEmpty() ? "?" + qs : "");
                session.setAttribute("redirectAfterLogin", target);
                ValidationUtil.setInfo(request, "Please sign in to access your student workspace.");
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }
            response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        }

        // Enforce separate admin authorization
        if (path != null && ADMIN_PAGES.contains(path)) {
            if (session.getAttribute("adminUser") == null) {
                ValidationUtil.setInfo(request, "Administrator authentication is required.");
                response.sendRedirect(request.getContextPath() + "/admin-login.jsp");
                return;
            }
            response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        }

        chain.doFilter(req, res);
    }

    private void restoreRememberMe(HttpServletRequest request, HttpSession session) {
        Cookie[] cookies = request.getCookies();
        if (cookies == null) return;
        for (Cookie c : cookies) {
            if (REMEMBER_COOKIE.equals(c.getName()) && !ValidationUtil.isBlank(c.getValue())) {
                try {
                    String hash = PasswordUtil.sha256Hex(c.getValue());
                    Student s = studentDAO.findByRememberTokenHash(hash);
                    if (s != null && s.isActive()) {
                        session.setAttribute("studentUser", s);
                        session.setAttribute("userRole", "STUDENT");
                    }
                } catch (SQLException ignored) {
                    // fail closed
                }
                break;
            }
        }
    }

    @Override
    public void destroy() {
        // no-op
    }
}
