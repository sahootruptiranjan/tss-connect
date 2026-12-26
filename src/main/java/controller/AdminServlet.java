package controller;

import dao.AdminDAO;
import dao.CategoryDAO;
import dao.ReportDAO;
import dao.ReviewDAO;
import dao.StudentDAO;
import dao.TaskDAO;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Locale;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Admin;
import model.Category;
import model.Student;
import util.PasswordUtil;
import util.ValidationUtil;

/**
 * Separate Administrator authentication and management controller.
 */
@WebServlet(urlPatterns = {"/admin-login", "/admin"})
public class AdminServlet extends HttpServlet {

    private final AdminDAO adminDAO = new AdminDAO();
    private final StudentDAO studentDAO = new StudentDAO();
    private final TaskDAO taskDAO = new TaskDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final ReportDAO reportDAO = new ReportDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!ValidationUtil.isValidCsrf(request)) {
            ValidationUtil.setError(request, "Security token expired. Please try again.");
            response.sendRedirect(request.getContextPath() + "/admin-login.jsp");
            return;
        }

        if ("/admin-login".equals(request.getServletPath())) {
            handleAdminLogin(request, response);
            return;
        }

        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("adminUser") instanceof Admin)) {
            ValidationUtil.setError(request, "Administrator access required.");
            response.sendRedirect(request.getContextPath() + "/admin-login.jsp");
            return;
        }

        Admin admin = (Admin) session.getAttribute("adminUser");
        String action = ValidationUtil.trim(request.getParameter("action"));

        try {
            switch (action) {
                case "toggle_student":
                    int sid = ValidationUtil.parseInt(request.getParameter("studentId"), 0);
                    boolean activate = "1".equals(request.getParameter("active"));
                    studentDAO.setActive(sid, activate);
                    ValidationUtil.setSuccess(request, "Student account " + (activate ? "activated." : "deactivated."));
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp?tab=students");
                    break;

                case "edit_student":
                    Student st = new Student();
                    st.setStudentId(ValidationUtil.parseInt(request.getParameter("studentId"), 0));
                    st.setFullName(ValidationUtil.truncate(request.getParameter("fullName"), 100));
                    st.setPhone(ValidationUtil.truncate(request.getParameter("phone"), 25));
                    st.setCollegeName(ValidationUtil.truncate(request.getParameter("collegeName"), 160));
                    st.setDepartment(ValidationUtil.truncate(request.getParameter("department"), 100));
                    st.setCourse(ValidationUtil.truncate(request.getParameter("course"), 100));
                    st.setYearOfStudy(ValidationUtil.truncate(request.getParameter("yearOfStudy"), 30));
                    st.setActive("on".equals(request.getParameter("isActive")) || "1".equals(request.getParameter("isActive")));
                    studentDAO.adminUpdateStudent(st);
                    ValidationUtil.setSuccess(request, "Student record updated.");
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp?tab=students");
                    break;

                case "delete_student":
                    studentDAO.delete(ValidationUtil.parseInt(request.getParameter("studentId"), 0));
                    ValidationUtil.setInfo(request, "Student account deleted.");
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp?tab=students");
                    break;

                case "update_task_status":
                    int tid = ValidationUtil.parseInt(request.getParameter("taskId"), 0);
                    String status = ValidationUtil.trim(request.getParameter("status"));
                    if ("OPEN".equals(status) || "PROPOSAL_RECEIVED".equals(status) || "ASSIGNED".equals(status)
                            || "IN_PROGRESS".equals(status) || "COMPLETED".equals(status) || "CANCELLED".equals(status)) {
                        taskDAO.updateStatusAdmin(tid, status);
                        ValidationUtil.setSuccess(request, "Task #" + tid + " status updated to " + status + ".");
                    }
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp?tab=tasks");
                    break;

                case "delete_task":
                    taskDAO.deleteTask(ValidationUtil.parseInt(request.getParameter("taskId"), 0), 0, true);
                    ValidationUtil.setInfo(request, "Task removed.");
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp?tab=tasks");
                    break;

                case "resolve_report":
                    int reportId = ValidationUtil.parseInt(request.getParameter("reportId"), 0);
                    String rStatus = ValidationUtil.trim(request.getParameter("status"));
                    String notes = ValidationUtil.truncate(request.getParameter("adminNotes"), 1000);
                    reportDAO.updateStatus(reportId, rStatus, notes, admin.getAdminId());
                    ValidationUtil.setSuccess(request, "Report #" + reportId + " updated to " + rStatus + ".");
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp?tab=reports");
                    break;

                case "delete_review":
                    reviewDAO.deleteAndRecompute(ValidationUtil.parseInt(request.getParameter("reviewId"), 0));
                    ValidationUtil.setInfo(request, "Review removed and provider rating recomputed.");
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp?tab=reviews");
                    break;

                case "save_category":
                    saveCategory(request);
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp?tab=categories");
                    break;

                case "delete_category":
                    categoryDAO.delete(ValidationUtil.parseInt(request.getParameter("categoryId"), 0));
                    ValidationUtil.setInfo(request, "Category deleted.");
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp?tab=categories");
                    break;

                default:
                    ValidationUtil.setError(request, "Unknown admin action.");
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp");
            }
        } catch (SQLException ex) {
            log("AdminServlet error (" + action + ")", ex);
            ValidationUtil.setError(request, "Action could not be completed: " + ex.getMessage());
            response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp");
        }
    }

    private void handleAdminLogin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String email = ValidationUtil.trim(request.getParameter("email"));
        String password = request.getParameter("password");

        try {
            Admin admin = adminDAO.findByEmail(email);
            if (admin == null || !admin.isActive() || !PasswordUtil.verifyPassword(password, admin.getPasswordHash())) {
                ValidationUtil.setError(request, "Invalid administrator credentials.");
                response.sendRedirect(request.getContextPath() + "/admin-login.jsp");
                return;
            }
            adminDAO.updateLastLogin(admin.getAdminId());

            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) oldSession.invalidate();

            HttpSession session = request.getSession(true);
            session.setAttribute("adminUser", admin);
            session.setAttribute("userRole", "ADMIN");
            ValidationUtil.ensureCsrfToken(session);

            ValidationUtil.setSuccess(request, "Signed in to TSS Connect Administration.");
            response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp");
        } catch (SQLException ex) {
            log("Admin login error", ex);
            ValidationUtil.setError(request, "Database error during admin login. Verify MySQL connectivity.");
            response.sendRedirect(request.getContextPath() + "/admin-login.jsp");
        }
    }

    private void saveCategory(HttpServletRequest request) throws SQLException {
        int id = ValidationUtil.parseInt(request.getParameter("categoryId"), 0);
        String name = ValidationUtil.truncate(request.getParameter("name"), 80);
        String desc = ValidationUtil.truncate(request.getParameter("description"), 255);
        String icon = ValidationUtil.truncate(request.getParameter("iconClass"), 80);
        String color = ValidationUtil.truncate(request.getParameter("colorAccent"), 20);
        boolean active = "1".equals(request.getParameter("isActive")) || "on".equals(request.getParameter("isActive"));
        if (ValidationUtil.isBlank(name)) {
            ValidationUtil.setError(request, "Category name is required.");
            return;
        }
        String slug = name.toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]+", "-").replaceAll("^-|-$", "");
        Category c = new Category();
        c.setCategoryId(id);
        c.setName(name);
        c.setSlug(slug);
        c.setDescription(desc);
        c.setIconClass(ValidationUtil.isBlank(icon) ? "fa-solid fa-briefcase" : icon);
        c.setColorAccent(ValidationUtil.isBlank(color) ? "#4F46E5" : color);
        c.setActive(active);
        if (id > 0) {
            categoryDAO.update(c);
            ValidationUtil.setSuccess(request, "Category updated.");
        } else {
            categoryDAO.create(c);
            ValidationUtil.setSuccess(request, "New category added.");
        }
    }
}
