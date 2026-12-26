package controller;

import dao.NotificationDAO;
import dao.ProposalDAO;
import dao.TaskDAO;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Proposal;
import model.Student;
import model.Task;
import util.ValidationUtil;

/**
 * Handles submitting, accepting, and rejecting task proposals.
 */
@WebServlet("/proposals")
public class ProposalServlet extends HttpServlet {

    private final ProposalDAO proposalDAO = new ProposalDAO();
    private final TaskDAO taskDAO = new TaskDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("studentUser") instanceof Student)) {
            ValidationUtil.setInfo(request, "Please sign in to submit or manage proposals.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        if (!ValidationUtil.isValidCsrf(request)) {
            ValidationUtil.setError(request, "Security token expired. Please try again.");
            response.sendRedirect(request.getContextPath() + "/browse-tasks.jsp");
            return;
        }

        Student student = (Student) session.getAttribute("studentUser");
        String action = ValidationUtil.trim(request.getParameter("action"));
        int taskId = ValidationUtil.parseInt(request.getParameter("taskId"), 0);

        try {
            switch (action) {
                case "submit":
                    handleSubmit(request, response, student, taskId);
                    break;
                case "accept":
                    handleAccept(request, response, student, taskId);
                    break;
                case "reject":
                    handleReject(request, response, student, taskId);
                    break;
                default:
                    ValidationUtil.setError(request, "Invalid proposal action.");
                    response.sendRedirect(request.getContextPath() + "/browse-tasks.jsp");
            }
        } catch (SQLIntegrityConstraintViolationException ex) {
            ValidationUtil.setError(request, "You have already submitted a proposal for this task.");
            response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
        } catch (SQLException ex) {
            log("Proposal error", ex);
            ValidationUtil.setError(request, ex.getMessage());
            response.sendRedirect(request.getContextPath() + (taskId > 0 ? "/task-details.jsp?id=" + taskId : "/browse-tasks.jsp"));
        }
    }

    private void handleSubmit(HttpServletRequest request, HttpServletResponse response, Student student, int taskId)
            throws IOException, SQLException {
        BigDecimal bidAmount = ValidationUtil.parseBigDecimal(request.getParameter("bidAmount"));
        int deliveryDays = ValidationUtil.parseInt(request.getParameter("deliveryDays"), 3);
        String coverLetter = ValidationUtil.truncate(request.getParameter("coverLetter"), 2000);

        if (taskId <= 0 || bidAmount == null || bidAmount.compareTo(new BigDecimal("50")) < 0) {
            ValidationUtil.setError(request, "Please enter a valid proposal amount of at least ₹50.");
            response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
            return;
        }
        if (deliveryDays < 1 || deliveryDays > 90) {
            ValidationUtil.setError(request, "Delivery days must be between 1 and 90.");
            response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
            return;
        }
        if (coverLetter.length() < 15) {
            ValidationUtil.setError(request, "Please include a short proposal message (at least 15 characters).");
            response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
            return;
        }

        if (proposalDAO.hasAlreadyApplied(taskId, student.getStudentId())) {
            ValidationUtil.setError(request, "You have already submitted a proposal for this task.");
            response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
            return;
        }

        Proposal proposal = new Proposal();
        proposal.setTaskId(taskId);
        proposal.setStudentId(student.getStudentId());
        proposal.setBidAmount(bidAmount);
        proposal.setDeliveryDays(deliveryDays);
        proposal.setCoverLetter(coverLetter);

        proposalDAO.submitProposal(proposal);

        Task task = taskDAO.findById(taskId);
        if (task != null) {
            notificationDAO.create(task.getStudentId(),
                    "New Proposal Received",
                    student.getFullName() + " submitted a ₹" + bidAmount + " proposal on \"" + task.getTitle() + "\".",
                    "task-details.jsp?id=" + taskId);
        }

        ValidationUtil.setSuccess(request, "Your proposal has been submitted!");
        response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
    }

    private void handleAccept(HttpServletRequest request, HttpServletResponse response, Student student, int taskId)
            throws IOException, SQLException {
        int proposalId = ValidationUtil.parseInt(request.getParameter("proposalId"), 0);
        int providerId = proposalDAO.acceptProposal(proposalId, student.getStudentId());
        Task task = taskDAO.findById(taskId);
        if (task != null) {
            notificationDAO.create(providerId,
                    "Proposal Accepted!",
                    "Your proposal on \"" + task.getTitle() + "\" was accepted. You can now start working.",
                    "task-details.jsp?id=" + taskId);
        }
        ValidationUtil.setSuccess(request, "Proposal accepted! The task has been assigned.");
        response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
    }

    private void handleReject(HttpServletRequest request, HttpServletResponse response, Student student, int taskId)
            throws IOException, SQLException {
        int proposalId = ValidationUtil.parseInt(request.getParameter("proposalId"), 0);
        if (proposalDAO.rejectProposal(proposalId, student.getStudentId())) {
            ValidationUtil.setInfo(request, "Proposal declined.");
        } else {
            ValidationUtil.setError(request, "Could not decline proposal.");
        }
        response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
    }
}
