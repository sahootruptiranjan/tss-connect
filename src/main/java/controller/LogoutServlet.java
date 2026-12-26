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
import util.ValidationUtil;

/**
 * Secure session and remember-me cookie logout servlet for both students and admins.
 */
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    private final StudentDAO studentDAO = new StudentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        performLogout(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        performLogout(request, response);
    }

    private void performLogout(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        boolean wasAdmin = false;
        if (session != null) {
            Object studentObj = session.getAttribute("studentUser");
            if (studentObj instanceof Student) {
                try {
                    studentDAO.updateRememberToken(((Student) studentObj).getStudentId(), null);
                } catch (SQLException ignored) {
                    // continue logout
                }
            }
            wasAdmin = session.getAttribute("adminUser") != null;
            session.invalidate();
        }

        Cookie cookie = new Cookie(SecurityFilter.REMEMBER_COOKIE, "");
        cookie.setHttpOnly(true);
        cookie.setMaxAge(0);
        cookie.setPath(request.getContextPath().isEmpty() ? "/" : request.getContextPath());
        response.addCookie(cookie);

        ValidationUtil.setInfo(request, "You have been signed out safely.");
        response.sendRedirect(request.getContextPath() + (wasAdmin ? "/admin-login.jsp" : "/index.jsp"));
    }
}
