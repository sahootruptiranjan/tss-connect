package controller;

import dao.WalletDAO;
import java.io.IOException;
import java.math.BigDecimal;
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
 * Handles simulated demo wallet top-ups and atomic task completion payments.
 */
@WebServlet("/wallet")
public class WalletServlet extends HttpServlet {

    private final WalletDAO walletDAO = new WalletDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("studentUser") instanceof Student)) {
            ValidationUtil.setInfo(request, "Please sign in to manage your wallet.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        if (!ValidationUtil.isValidCsrf(request)) {
            ValidationUtil.setError(request, "Security token expired. Please try again.");
            response.sendRedirect(request.getContextPath() + "/my-tasks.jsp#wallet");
            return;
        }

        Student student = (Student) session.getAttribute("studentUser");
        String action = ValidationUtil.trim(request.getParameter("action"));

        try {
            if ("topup_demo".equals(action)) {
                BigDecimal amount = ValidationUtil.parseBigDecimal(request.getParameter("amount"));
                if (amount == null || amount.compareTo(BigDecimal.ONE) < 0 || amount.compareTo(new BigDecimal("50000")) > 0) {
                    ValidationUtil.setError(request, "Enter a demo top-up amount between ₹1 and ₹50,000.");
                } else {
                    String ref = walletDAO.addDemoFunds(student.getStudentId(), amount);
                    ValidationUtil.setSuccess(request,
                            "Simulated demo top-up of ₹" + amount + " added (Ref: " + ref + "). No real money was charged.");
                }
                response.sendRedirect(request.getContextPath() + "/my-tasks.jsp#wallet");
            } else if ("confirm_pay".equals(action)) {
                int taskId = ValidationUtil.parseInt(request.getParameter("taskId"), 0);
                String ref = walletDAO.confirmCompletionAndPay(taskId, student.getStudentId());
                ValidationUtil.setSuccess(request,
                        "Task completed and demo payment released! Transaction Ref: " + ref + ". You can now submit a review.");
                response.sendRedirect(request.getContextPath() + "/task-details.jsp?id=" + taskId);
            } else {
                ValidationUtil.setError(request, "Unknown wallet action.");
                response.sendRedirect(request.getContextPath() + "/my-tasks.jsp#wallet");
            }
        } catch (SQLException ex) {
            log("Wallet error", ex);
            ValidationUtil.setError(request, ex.getMessage());
            String returnTo = "confirm_pay".equals(action)
                    ? "/task-details.jsp?id=" + ValidationUtil.parseInt(request.getParameter("taskId"), 0)
                    : "/my-tasks.jsp#wallet";
            response.sendRedirect(request.getContextPath() + returnTo);
        }
    }
}
