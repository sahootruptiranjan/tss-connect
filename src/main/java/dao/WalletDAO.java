package dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.UUID;
import model.Wallet;
import util.DBConnection;

/**
 * JDBC Data Access Object for student demo wallets with atomic transaction handling.
 * Prevents incorrect balances and duplicate payments via SELECT ... FOR UPDATE and unique payment keys.
 */
public class WalletDAO {

    public Wallet findByStudentId(int studentId) throws SQLException {
        String sql = "SELECT * FROM wallets WHERE student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        // Auto-create wallet if missing for any reason
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "INSERT IGNORE INTO wallets (student_id, available_balance, total_earned, total_spent, total_topped_up) "
                     + "VALUES (?, 0.00, 0.00, 0.00, 0.00)")) {
            ps.setInt(1, studentId);
            ps.executeUpdate();
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : new Wallet();
            }
        }
    }

    /**
     * Adds simulated demo funds to a student's internal wallet (clearly labeled as demo credit).
     */
    public String addDemoFunds(int studentId, BigDecimal amount) throws SQLException {
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0 || amount.compareTo(new BigDecimal("50000")) > 0) {
            throw new SQLException("Demo top-up amount must be between ₹1 and ₹50,000.");
        }
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            int walletId;
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT wallet_id FROM wallets WHERE student_id = ? FOR UPDATE")) {
                ps.setInt(1, studentId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) throw new SQLException("Wallet not found.");
                    walletId = rs.getInt("wallet_id");
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE wallets SET available_balance = available_balance + ?, total_topped_up = total_topped_up + ? "
                    + "WHERE wallet_id = ?")) {
                ps.setBigDecimal(1, amount);
                ps.setBigDecimal(2, amount);
                ps.setInt(3, walletId);
                ps.executeUpdate();
            }

            String txnRef = generateTxnRef("TOP");
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO transactions (txn_ref, payee_id, wallet_id, amount, txn_type, payment_status, "
                    + "description, is_demo, is_sample) VALUES (?, ?, ?, ?, 'TOPUP_DEMO', 'COMPLETED', ?, 1, 0)")) {
                ps.setString(1, txnRef);
                ps.setInt(2, studentId);
                ps.setInt(3, walletId);
                ps.setBigDecimal(4, amount);
                ps.setString(5, "Simulated demo wallet top-up (No real payment processed)");
                ps.executeUpdate();
            }

            conn.commit();
            return txnRef;
        } catch (SQLException ex) {
            if (conn != null) try { conn.rollback(); } catch (SQLException ignored) {}
            throw ex;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); } catch (SQLException ignored) {}
                DBConnection.closeQuietly(conn);
            }
        }
    }

    /**
     * Atomically confirms task completion, transfers the agreed amount from the client wallet to the
     * provider wallet, logs both debit & credit demo transactions, and prevents duplicate payments.
     */
    public String confirmCompletionAndPay(int taskId, int clientId) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String taskSql = "SELECT t.title, t.student_id, t.status, t.client_confirmed, "
                    + "ta.provider_id, ta.agreed_amount, ta.status AS assign_status "
                    + "FROM tasks t JOIN task_assignments ta ON ta.task_id = t.task_id "
                    + "WHERE t.task_id = ? FOR UPDATE";

            String taskTitle;
            int providerId;
            BigDecimal agreedAmount;

            try (PreparedStatement ps = conn.prepareStatement(taskSql)) {
                ps.setInt(1, taskId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new SQLException("No active assignment found for this task.");
                    }
                    if (rs.getInt("student_id") != clientId) {
                        throw new SQLException("Only the task owner can confirm completion and release payment.");
                    }
                    if ("COMPLETED".equals(rs.getString("status")) || rs.getBoolean("client_confirmed")) {
                        throw new SQLException("This task is already completed and paid.");
                    }
                    taskTitle = rs.getString("title");
                    providerId = rs.getInt("provider_id");
                    agreedAmount = rs.getBigDecimal("agreed_amount");
                }
            }

            String debitKey = "TASK_PAY_" + taskId + "_DEBIT";
            String creditKey = "TASK_PAY_" + taskId + "_CREDIT";
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT 1 FROM transactions WHERE payment_key IN (?, ?) LIMIT 1")) {
                ps.setString(1, debitKey);
                ps.setString(2, creditKey);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        throw new SQLException("Payment has already been processed for this task.");
                    }
                }
            }

            // Lock both wallets in deterministic student_id order to avoid deadlocks
            int firstId = Math.min(clientId, providerId);
            int secondId = Math.max(clientId, providerId);
            int clientWalletId = 0;
            int providerWalletId = 0;
            BigDecimal clientBalance = BigDecimal.ZERO;

            String lockWallets = "SELECT wallet_id, student_id, available_balance FROM wallets "
                    + "WHERE student_id IN (?, ?) ORDER BY student_id ASC FOR UPDATE";
            try (PreparedStatement ps = conn.prepareStatement(lockWallets)) {
                ps.setInt(1, firstId);
                ps.setInt(2, secondId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int sid = rs.getInt("student_id");
                        if (sid == clientId) {
                            clientWalletId = rs.getInt("wallet_id");
                            clientBalance = rs.getBigDecimal("available_balance");
                        }
                        if (sid == providerId) {
                            providerWalletId = rs.getInt("wallet_id");
                        }
                    }
                }
            }

            if (clientWalletId == 0 || providerWalletId == 0) {
                throw new SQLException("Wallet accounts could not be found.");
            }
            if (clientBalance.compareTo(agreedAmount) < 0) {
                throw new SQLException("Insufficient demo wallet balance (₹" + clientBalance
                        + "). Required: ₹" + agreedAmount + ". Please add demo funds in My Tasks & Wallet.");
            }

            // Debit client wallet
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE wallets SET available_balance = available_balance - ?, total_spent = total_spent + ? "
                    + "WHERE wallet_id = ?")) {
                ps.setBigDecimal(1, agreedAmount);
                ps.setBigDecimal(2, agreedAmount);
                ps.setInt(3, clientWalletId);
                ps.executeUpdate();
            }

            // Credit provider wallet
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE wallets SET available_balance = available_balance + ?, total_earned = total_earned + ? "
                    + "WHERE wallet_id = ?")) {
                ps.setBigDecimal(1, agreedAmount);
                ps.setBigDecimal(2, agreedAmount);
                ps.setInt(3, providerWalletId);
                ps.executeUpdate();
            }

            String debitRef = generateTxnRef("PAY");
            String creditRef = generateTxnRef("ERN");
            String shortTitle = taskTitle.length() > 80 ? taskTitle.substring(0, 80) : taskTitle;

            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO transactions (txn_ref, payment_key, task_id, payer_id, payee_id, wallet_id, "
                    + "amount, txn_type, payment_status, description, is_demo, is_sample) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, 'DEBIT', 'COMPLETED', ?, 1, 0)")) {
                ps.setString(1, debitRef);
                ps.setString(2, debitKey);
                ps.setInt(3, taskId);
                ps.setInt(4, clientId);
                ps.setInt(5, providerId);
                ps.setInt(6, clientWalletId);
                ps.setBigDecimal(7, agreedAmount);
                ps.setString(8, "Demo payment for task #" + taskId + ": " + shortTitle);
                ps.executeUpdate();
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO transactions (txn_ref, payment_key, task_id, payer_id, payee_id, wallet_id, "
                    + "amount, txn_type, payment_status, description, is_demo, is_sample) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, 'CREDIT', 'COMPLETED', ?, 1, 0)")) {
                ps.setString(1, creditRef);
                ps.setString(2, creditKey);
                ps.setInt(3, taskId);
                ps.setInt(4, clientId);
                ps.setInt(5, providerId);
                ps.setInt(6, providerWalletId);
                ps.setBigDecimal(7, agreedAmount);
                ps.setString(8, "Demo earnings from task #" + taskId + ": " + shortTitle);
                ps.executeUpdate();
            }

            // Finalize task & assignment
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE task_assignments SET status = 'COMPLETED', completed_at = NOW(), "
                    + "submitted_at = COALESCE(submitted_at, NOW()) WHERE task_id = ?")) {
                ps.setInt(1, taskId);
                ps.executeUpdate();
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE tasks SET status = 'COMPLETED', provider_completed = 1, client_confirmed = 1 "
                    + "WHERE task_id = ?")) {
                ps.setInt(1, taskId);
                ps.executeUpdate();
            }

            // Notify both participants
            String insertNotif = "INSERT INTO notifications (student_id, title, message, link_url) VALUES (?, ?, ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(insertNotif)) {
                ps.setInt(1, providerId);
                ps.setString(2, "Demo Earnings Credited");
                ps.setString(3, "₹" + agreedAmount + " (Demo) credited for \"" + shortTitle + "\". Ref: " + creditRef);
                ps.setString(4, "my-tasks.jsp#wallet");
                ps.executeUpdate();

                ps.setInt(1, clientId);
                ps.setString(2, "Task Completed & Paid (Demo)");
                ps.setString(3, "Payment of ₹" + agreedAmount + " (Demo) confirmed for \"" + shortTitle + "\". Ref: " + debitRef);
                ps.setString(4, "reviews.jsp");
                ps.executeUpdate();
            }

            conn.commit();
            return debitRef;
        } catch (SQLException ex) {
            if (conn != null) try { conn.rollback(); } catch (SQLException ignored) {}
            throw ex;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); } catch (SQLException ignored) {}
                DBConnection.closeQuietly(conn);
            }
        }
    }

    private String generateTxnRef(String prefix) {
        return "TSS-" + prefix + "-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
    }

    private Wallet mapRow(ResultSet rs) throws SQLException {
        Wallet w = new Wallet();
        w.setWalletId(rs.getInt("wallet_id"));
        w.setStudentId(rs.getInt("student_id"));
        w.setAvailableBalance(rs.getBigDecimal("available_balance"));
        w.setTotalEarned(rs.getBigDecimal("total_earned"));
        w.setTotalSpent(rs.getBigDecimal("total_spent"));
        w.setTotalToppedUp(rs.getBigDecimal("total_topped_up"));
        w.setUpdatedAt(rs.getTimestamp("updated_at"));
        return w;
    }
}
