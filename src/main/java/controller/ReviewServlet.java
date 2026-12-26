package controller;

import dao.ReviewDAO;
import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Student;
import util.ValidationUtil;

/**
 * Handles submitting ratings and written reviews on completed tasks.
 */
@WebServlet("/reviews")
public class ReviewServlet extends HttpServlet {

    private final ReviewDAO reviewDAO = new ReviewDAO();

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
            response.sendRedirect(request.getContextPath() + "/reviews.jsp");
            return;
        }

        Student student = (Student) session.getAttribute("studentUser");
        int taskId = ValidationUtil.parseInt(request.getParameter("taskId"), 0);
        int rating = ValidationUtil.parseInt(request.getParameter("rating"), 0);
        String comment = ValidationUtil.truncate(request.getParameter("comment"), 1000);

        if (taskId <= 0 || rating < 1 || rating > 5 || comment.length() < 8) {
            ValidationUtil.setError(request, "Please select a 1–5 star rating and write a brief review (8+ characters).");
            response.sendRedirect(request.getContextPath() + "/reviews.jsp");
            return;
        }

        try {
            reviewDAO.submitReview(taskId, student.getStudentId(), rating, comment);
            ValidationUtil.setSuccess(request, "Thank you! Your review has been published.");
        } catch (SQLIntegrityConstraintViolationException ex) {
            ValidationUtil.setInfo(request, "You have already submitted a review for this task.");
        } catch (SQLException ex) {
            log("Review error", ex);
            ValidationUtil.setError(request, ex.getMessage());
        }
        response.sendRedirect(request.getContextPath() + "/reviews.jsp");
    }
}
