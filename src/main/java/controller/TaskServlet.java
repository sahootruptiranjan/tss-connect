package controller;

import dao.NotificationDAO;
import dao.ReportDAO;
import dao.TaskDAO;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import model.Student;
import model.Task;
import util.FileUploadUtil;
import util.ValidationUtil;

/**
 * Handles creating tasks/services, lifecycle transitions, cancellations, deletions, and issue reporting.
 */
@WebServlet("/tasks")
@MultipartConfig(
        fileSizeThreshold = 512 * 1024,
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 10 * 1024 * 1024
)
public class TaskServlet extends HttpServlet {

    private final TaskDAO taskDAO = new TaskDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();
    private final ReportDAO reportDAO = new ReportDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("studentUser") instanceof Student)) {
            ValidationUtil.setInfo(request, "Please sign in to perform this action.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        if (!ValidationUtil.isValidCsrf(request)) {
            ValidationUtil.setError(request, "Security token expired. Please refresh and try again.");
            response.sendRedirect(request.getContextPath() + "/dashboard.jsp");
            return;
        }

        Student student = (Student) session.getAttribute("studentUser");
        String action = ValidationUtil.trim(request.getParameter("action"));

        try {
            switch (action) {
                case "create":
                    handleCreate(request, response, student);
                    break;
                case "start":
                    handleStartWork(request, response, student);
                    break;
                case "provider_complete":
                    handleProviderComplete(request, response, student);
                    break;
                case "cancel":
                    handleCancel(request, response, student);
                    break;
                case "delete":
                    handleDelete(request, response, student);
                    break;
                case "report":
                    handleReport(request, response, student);
                    break;
                default:
                    ValidationUtil.setError(request, "Unknown task action.");
                    response.sendRedirect(request.getContextPath() + "/my-tasks.jsp");
            }
        } catch (SQLException ex) {
            log("Database error in TaskServlet (" + action + ")", ex);
            ValidationUtil.setError(request, "Operation failed: " + ex.getMessage());
            response.sendRedirect(request.getContextPath() + "/my-tasks.jsp");
        }
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response, Student student)
            throws IOException, ServletException, SQLException {
        String title = ValidationUtil.truncate(request.getParameter("title"), 160);
        int categoryId = ValidationUtil.parseInt(request.getParameter("categoryId"), 0);
        String description = ValidationUtil.trim(request.getParameter("description"));
        String skills = ValidationUtil.truncate(request.getParameter("requiredSkills"), 300);
        BigDecimal budget = ValidationUtil.parseBigDecimal(request.getParameter("budget"));
        Date deadline = ValidationUtil.parseDate(request.getParameter("deadline"));
        String taskType = "SERVICE_OFFERING".equals(request.getParameter("taskType"))
                ? "SERVICE_OFFERING" : "REQUEST";

        String redirectBack = "SERVICE_OFFERING".equals(taskType) ? "/post-task.jsp?type=service" : "/post-task.jsp";

        if (title.length() < 5 || categoryId <= 0 || description.length() < 20) {
            ValidationUtil.setError(request, "Please provide a clear title (5+ chars), category, and description (20+ chars).");
            response.sendRedirect(request.getContextPath() + redirectBack);
            return;
        }
        if (budget == null || budget.compareTo(new BigDecimal("50")) < 0 || budget.compareTo(new BigDecimal("100000")) > 0) {
            ValidationUtil.setError(request, "Budget must be between ₹50 and ₹1,00,000.");
            response.sendRedirect(request.getContextPath() + redirectBack);
            return;
        }
        if (deadline == null) {
            ValidationUtil.setError(request, "Please select a valid deadline date.");
            response.sendRedirect(request.getContextPath() + redirectBack);
            return;
        }

        String attachmentPath = null;
        String attachmentName = null;
        try {
            Part part = request.getPart("attachment");
            if (part != null && part.getSize() > 0) {
                attachmentName = FileUploadUtil.extractOriginalFileName(part);
                attachmentPath = FileUploadUtil.saveTaskAttachment(part);
            }
        } catch (IOException ex) {
            ValidationUtil.setError(request, "Attachment error: " + ex.getMessage());
            response.sendRedirect(request.getContextPath() + redirectBack);
            return;
        }

        Task task = new Task();
        task.setStudentId(student.getStudentId());
        task.setCategoryId(categoryId);
        task.setTitle(title);
        task.setDescription(description);
        task.setRequiredSkills(skills);
        task.setBudget(budget);
        task.setDeadline(deadline);
        task.setAttachmentPath(attachmentPath);
        task.setAttachmentName(attachmentName);
        task.setTaskType(taskType);

        int taskId = taskDAO.create(task);
        ValidationUtil.setSuccess(request,
                ("SERVICE_OFFERING".equals(taskType) ? "Service listing" : "Task request")
                + " published successfully!");
        response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
    }

    private void handleStartWork(HttpServletRequest request, HttpServletResponse response, Student student)
            throws IOException, SQLException {
        int taskId = ValidationUtil.parseInt(request.getParameter("taskId"), 0);
        if (taskDAO.startWork(taskId, student.getStudentId())) {
            Task task = taskDAO.findById(taskId);
            if (task != null) {
                notificationDAO.create(task.getStudentId(),
                        "Work Started",
                        student.getFullName() + " started working on \"" + task.getTitle() + "\".",
                        "task-details.jsp?id=" + taskId);
            }
            ValidationUtil.setSuccess(request, "Task status updated to In Progress.");
        } else {
            ValidationUtil.setError(request, "Unable to start work on this task.");
        }
        response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
    }

    private void handleProviderComplete(HttpServletRequest request, HttpServletResponse response, Student student)
            throws IOException, SQLException {
        int taskId = ValidationUtil.parseInt(request.getParameter("taskId"), 0);
        if (taskDAO.markProviderCompleted(taskId, student.getStudentId())) {
            Task task = taskDAO.findById(taskId);
            if (task != null) {
                notificationDAO.create(task.getStudentId(),
                        "Task Ready for Review",
                        student.getFullName() + " marked \"" + task.getTitle() + "\" as completed. Please review and confirm demo payment.",
                        "task-details.jsp?id=" + taskId);
            }
            ValidationUtil.setSuccess(request, "Task submitted as completed! Waiting for client confirmation.");
        } else {
            ValidationUtil.setError(request, "Unable to mark this task as completed.");
        }
        response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
    }

    private void handleCancel(HttpServletRequest request, HttpServletResponse response, Student student)
            throws IOException, SQLException {
        int taskId = ValidationUtil.parseInt(request.getParameter("taskId"), 0);
        if (taskDAO.cancelTask(taskId, student.getStudentId(), false)) {
            ValidationUtil.setInfo(request, "Task has been cancelled.");
        } else {
            ValidationUtil.setError(request, "Only open tasks owned by you can be cancelled.");
        }
        response.sendRedirect(request.getContextPath() + "/my-tasks.jsp");
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response, Student student)
            throws IOException, SQLException {
        int taskId = ValidationUtil.parseInt(request.getParameter("taskId"), 0);
        if (taskDAO.deleteTask(taskId, student.getStudentId(), false)) {
            ValidationUtil.setInfo(request, "Task deleted successfully.");
        } else {
            ValidationUtil.setError(request, "Only open or cancelled tasks owned by you can be deleted.");
        }
        response.sendRedirect(request.getContextPath() + "/my-tasks.jsp");
    }

    private void handleReport(HttpServletRequest request, HttpServletResponse response, Student student)
            throws IOException, SQLException {
        int taskId = ValidationUtil.parseInt(request.getParameter("taskId"), 0);
        Integer reportedStudentId = ValidationUtil.parseOptionalInt(request.getParameter("reportedStudentId"));
        String reason = ValidationUtil.truncate(request.getParameter("reason"), 120);
        String description = ValidationUtil.truncate(request.getParameter("description"), 1000);
        if (ValidationUtil.isBlank(reason) || ValidationUtil.isBlank(description)) {
            ValidationUtil.setError(request, "Please select a reason and describe the issue.");
        } else {
            reportDAO.create(student.getStudentId(), reportedStudentId, taskId > 0 ? taskId : null, reason, description);
            ValidationUtil.setSuccess(request, "Issue report submitted to platform administrators.");
        }
        response.sendRedirect(request.getContextPath() + (taskId > 0 ? "/task-details.jsp?id=" + taskId : "/my-tasks.jsp"));
    }
}
