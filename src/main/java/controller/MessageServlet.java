package controller;

import dao.MessageDAO;
import dao.NotificationDAO;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Student;
import util.ValidationUtil;

/**
 * Handles student-to-student messaging and notification read state.
 */
@WebServlet("/messages")
public class MessageServlet extends HttpServlet {

    private final MessageDAO messageDAO = new MessageDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("studentUser") instanceof Student)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        if (!ValidationUtil.isValidCsrf(request)) {
            ValidationUtil.setError(request, "Security token expired. Please try again.");
            response.sendRedirect(request.getContextPath() + "/messages.jsp");
            return;
        }

        Student sender = (Student) session.getAttribute("studentUser");
        String action = ValidationUtil.trim(request.getParameter("action"));

        try {
            if ("mark_notifications_read".equals(action)) {
                notificationDAO.markAllRead(sender.getStudentId());
                ValidationUtil.setInfo(request, "All notifications marked as read.");
                response.sendRedirect(request.getContextPath() + "/dashboard.jsp");
                return;
            }

            int receiverId = ValidationUtil.parseInt(request.getParameter("receiverId"), 0);
            Integer taskId = ValidationUtil.parseOptionalInt(request.getParameter("taskId"));
            String body = ValidationUtil.truncate(request.getParameter("body"), 2000);

            if (receiverId <= 0 || ValidationUtil.isBlank(body)) {
                ValidationUtil.setError(request, "Please choose a recipient and enter a message.");
                response.sendRedirect(request.getContextPath() + "/messages.jsp");
                return;
            }

            messageDAO.send(sender.getStudentId(), receiverId, taskId, body);
            notificationDAO.create(receiverId,
                    "New Message from " + sender.getFullName(),
                    body.length() > 90 ? body.substring(0, 90) + "..." : body,
                    "messages.jsp?partner=" + sender.getStudentId());

            response.sendRedirect(request.getContextPath() + "/messages.jsp?partner=" + receiverId);
        } catch (SQLException ex) {
            log("Message send error", ex);
            ValidationUtil.setError(request, ex.getMessage());
            response.sendRedirect(request.getContextPath() + "/messages.jsp");
        }
    }
}
