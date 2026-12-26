package controller;

import dao.NotificationDAO;
import dao.StudentDAO;
import java.io.IOException;
import java.math.BigDecimal;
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
 * Handles new student account registration with validation, PBKDF2 password hashing,
 * optional profile photo upload, and automatic demo wallet initialization.
 */
@WebServlet("/register")
@MultipartConfig(
        fileSizeThreshold = 512 * 1024,
        maxFileSize = 2 * 1024 * 1024,
        maxRequestSize = 5 * 1024 * 1024
)
public class RegisterServlet extends HttpServlet {

    private static final BigDecimal WELCOME_DEMO_BONUS = new BigDecimal("1000.00");
    private final StudentDAO studentDAO = new StudentDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!ValidationUtil.isValidCsrf(request)) {
            ValidationUtil.setError(request, "Your session expired. Please refresh and submit again.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        String fullName = ValidationUtil.truncate(request.getParameter("fullName"), 100);
        String email = ValidationUtil.trim(request.getParameter("email")).toLowerCase();
        String phone = ValidationUtil.truncate(request.getParameter("phone"), 25);
        String college = ValidationUtil.truncate(request.getParameter("collegeName"), 160);
        String department = ValidationUtil.truncate(request.getParameter("department"), 100);
        String course = ValidationUtil.truncate(request.getParameter("course"), 100);
        String yearOfStudy = ValidationUtil.truncate(request.getParameter("yearOfStudy"), 30);
        String skills = ValidationUtil.truncate(request.getParameter("skills"), 500);
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        // Server-side validation
        if (fullName.length() < 2) {
            ValidationUtil.setError(request, "Please enter your full name (at least 2 characters).");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }
        if (!ValidationUtil.isValidEmail(email)) {
            ValidationUtil.setError(request, "Please enter a valid student email address.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }
        if (!ValidationUtil.isValidPhone(phone)) {
            ValidationUtil.setError(request, "Please enter a valid phone number.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }
        if (ValidationUtil.isBlank(college) || ValidationUtil.isBlank(department) || ValidationUtil.isBlank(course)) {
            ValidationUtil.setError(request, "College name, department, and course are required.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }
        if (!ValidationUtil.isValidPassword(password)) {
            ValidationUtil.setError(request, "Password must be at least 8 characters long.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }
        if (!password.equals(confirmPassword)) {
            ValidationUtil.setError(request, "Password and confirm password do not match.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        try {
            if (studentDAO.emailExists(email)) {
                ValidationUtil.setError(request, "An account with this email already exists. Try logging in instead.");
                response.sendRedirect(request.getContextPath() + "/register.jsp");
                return;
            }

            String avatarPath = null;
            try {
                Part avatarPart = request.getPart("profileImage");
                if (avatarPart != null && avatarPart.getSize() > 0) {
                    avatarPath = FileUploadUtil.saveProfileImage(avatarPart);
                }
            } catch (IOException ex) {
                ValidationUtil.setError(request, "Profile image error: " + ex.getMessage());
                response.sendRedirect(request.getContextPath() + "/register.jsp");
                return;
            }

            Student student = new Student();
            student.setFullName(fullName);
            student.setEmail(email);
            student.setPhone(phone);
            student.setCollegeName(college);
            student.setDepartment(department);
            student.setCourse(course);
            student.setYearOfStudy(yearOfStudy.isEmpty() ? "1st Year" : yearOfStudy);
            student.setSkills(skills);
            student.setProfileImage(avatarPath);
            student.setPasswordHash(PasswordUtil.hashPassword(password));

            int newId = studentDAO.register(student, WELCOME_DEMO_BONUS);
            Student saved = studentDAO.findById(newId);

            notificationDAO.create(newId,
                    "Welcome to TSS Connect!",
                    "Your account is active with ₹1,000.00 welcome demo wallet credits to explore task workflows.",
                    "dashboard.jsp");

            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) oldSession.invalidate();

            HttpSession session = request.getSession(true);
            session.setAttribute("studentUser", saved);
            session.setAttribute("userRole", "STUDENT");
            ValidationUtil.ensureCsrfToken(session);

            ValidationUtil.setSuccess(request,
                    "Account created successfully! ₹1,000.00 demo credits have been added to your wallet.");
            response.sendRedirect(request.getContextPath() + "/dashboard.jsp");
        } catch (SQLException ex) {
            log("Database error during registration", ex);
            ValidationUtil.setError(request, "Registration failed due to a database error. Please verify MySQL connectivity.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
        }
    }
}
