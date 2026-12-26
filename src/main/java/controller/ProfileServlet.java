package controller;

import dao.StudentDAO;
import java.io.IOException;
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
import util.FileUploadUtil;
import util.PasswordUtil;
import util.ValidationUtil;

/**
 * Handles student profile editing, avatar upload, and password updates.
 */
@WebServlet("/profile")
@MultipartConfig(
        fileSizeThreshold = 512 * 1024,
        maxFileSize = 2 * 1024 * 1024,
        maxRequestSize = 5 * 1024 * 1024
)
public class ProfileServlet extends HttpServlet {

    private final StudentDAO studentDAO = new StudentDAO();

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
            response.sendRedirect(request.getContextPath() + "/profile.jsp");
            return;
        }

        Student current = (Student) session.getAttribute("studentUser");
        String action = ValidationUtil.trim(request.getParameter("action"));

        try {
            if ("change_password".equals(action)) {
                String currentPwd = request.getParameter("currentPassword");
                String newPwd = request.getParameter("newPassword");
                String confirmPwd = request.getParameter("confirmPassword");

                Student fresh = studentDAO.findById(current.getStudentId());
                if (fresh == null || !PasswordUtil.verifyPassword(currentPwd, fresh.getPasswordHash())) {
                    ValidationUtil.setError(request, "Current password is incorrect.");
                } else if (!ValidationUtil.isValidPassword(newPwd)) {
                    ValidationUtil.setError(request, "New password must be at least 8 characters long.");
                } else if (!newPwd.equals(confirmPwd)) {
                    ValidationUtil.setError(request, "New password and confirmation do not match.");
                } else {
                    studentDAO.updatePassword(current.getStudentId(), PasswordUtil.hashPassword(newPwd));
                    ValidationUtil.setSuccess(request, "Password updated securely.");
                }
                response.sendRedirect(request.getContextPath() + "/profile.jsp#security");
                return;
            }

            String fullName = ValidationUtil.truncate(request.getParameter("fullName"), 100);
            String phone = ValidationUtil.truncate(request.getParameter("phone"), 25);
            String college = ValidationUtil.truncate(request.getParameter("collegeName"), 160);
            String department = ValidationUtil.truncate(request.getParameter("department"), 100);
            String course = ValidationUtil.truncate(request.getParameter("course"), 100);
            String year = ValidationUtil.truncate(request.getParameter("yearOfStudy"), 30);
            String bio = ValidationUtil.truncate(request.getParameter("bio"), 1000);
            String skills = ValidationUtil.truncate(request.getParameter("skills"), 500);

            if (fullName.length() < 2 || !ValidationUtil.isValidPhone(phone)
                    || ValidationUtil.isBlank(college) || ValidationUtil.isBlank(department) || ValidationUtil.isBlank(course)) {
                ValidationUtil.setError(request, "Please fill all required profile fields with valid values.");
                response.sendRedirect(request.getContextPath() + "/profile.jsp");
                return;
            }

            String newAvatar = null;
            try {
                Part avatarPart = request.getPart("profileImage");
                if (avatarPart != null && avatarPart.getSize() > 0) {
                    newAvatar = FileUploadUtil.saveProfileImage(avatarPart);
                }
            } catch (IOException ex) {
                ValidationUtil.setError(request, "Profile image error: " + ex.getMessage());
                response.sendRedirect(request.getContextPath() + "/profile.jsp");
                return;
            }

            Student update = new Student();
            update.setStudentId(current.getStudentId());
            update.setFullName(fullName);
            update.setPhone(phone);
            update.setCollegeName(college);
            update.setDepartment(department);
            update.setCourse(course);
            update.setYearOfStudy(year);
            update.setBio(bio);
            update.setSkills(skills);
            update.setProfileImage(newAvatar);

            studentDAO.updateProfile(update);
            session.setAttribute("studentUser", studentDAO.findById(current.getStudentId()));
            ValidationUtil.setSuccess(request, "Your profile has been updated!");
            response.sendRedirect(request.getContextPath() + "/profile.jsp");
        } catch (SQLException ex) {
            log("Profile update error", ex);
            ValidationUtil.setError(request, "Could not update profile: " + ex.getMessage());
            response.sendRedirect(request.getContextPath() + "/profile.jsp");
        }
    }
}
