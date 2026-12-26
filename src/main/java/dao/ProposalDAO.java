package dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Proposal;
import util.DBConnection;

/**
 * JDBC Data Access Object for task proposals and atomic proposal acceptance.
 */
public class ProposalDAO {

    /**
     * Submits a proposal and advances task status from OPEN -> PROPOSAL_RECEIVED.
     */
    public int submitProposal(Proposal p) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // Prevent applying to own task or duplicate applications
            String checkTask = "SELECT student_id, status FROM tasks WHERE task_id = ? FOR UPDATE";
            try (PreparedStatement ps = conn.prepareStatement(checkTask)) {
                ps.setInt(1, p.getTaskId());
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new SQLException("Task not found.");
                    }
                    if (rs.getInt("student_id") == p.getStudentId()) {
                        throw new SQLException("You cannot submit a proposal to your own task.");
                    }
                    String status = rs.getString("status");
                    if (!"OPEN".equals(status) && !"PROPOSAL_RECEIVED".equals(status)) {
                        throw new SQLException("This task is no longer accepting proposals.");
                    }
                }
            }

            String insert = "INSERT INTO proposals (task_id, student_id, bid_amount, delivery_days, cover_letter, status) "
                    + "VALUES (?, ?, ?, ?, ?, 'PENDING')";
            int proposalId;
            try (PreparedStatement ps = conn.prepareStatement(insert, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, p.getTaskId());
                ps.setInt(2, p.getStudentId());
                ps.setBigDecimal(3, p.getBidAmount());
                ps.setInt(4, p.getDeliveryDays());
                ps.setString(5, p.getCoverLetter());
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) throw new SQLException("Could not save proposal.");
                    proposalId = keys.getInt(1);
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE tasks SET status = 'PROPOSAL_RECEIVED' WHERE task_id = ? AND status = 'OPEN'")) {
                ps.setInt(1, p.getTaskId());
                ps.executeUpdate();
            }

            conn.commit();
            return proposalId;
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
     * Atomically accepts one proposal, rejects all competing proposals, creates the task assignment,
     * and sets the task status to ASSIGNED.
     */
    public int acceptProposal(int proposalId, int taskOwnerId) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String fetch = "SELECT p.proposal_id, p.task_id, p.student_id AS provider_id, p.bid_amount, p.status AS p_status, "
                    + "t.student_id AS client_id, t.status AS t_status "
                    + "FROM proposals p JOIN tasks t ON t.task_id = p.task_id "
                    + "WHERE p.proposal_id = ? FOR UPDATE";

            int taskId;
            int providerId;
            int clientId;
            BigDecimal bidAmount;

            try (PreparedStatement ps = conn.prepareStatement(fetch)) {
                ps.setInt(1, proposalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new SQLException("Proposal not found.");
                    }
                    taskId = rs.getInt("task_id");
                    providerId = rs.getInt("provider_id");
                    clientId = rs.getInt("client_id");
                    bidAmount = rs.getBigDecimal("bid_amount");
                    if (clientId != taskOwnerId) {
                        throw new SQLException("Only the task owner can accept proposals.");
                    }
                    if (!"PENDING".equals(rs.getString("p_status"))) {
                        throw new SQLException("This proposal is no longer pending.");
                    }
                    String tStatus = rs.getString("t_status");
                    if (!"OPEN".equals(tStatus) && !"PROPOSAL_RECEIVED".equals(tStatus)) {
                        throw new SQLException("This task has already been assigned or closed.");
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE proposals SET status = 'ACCEPTED' WHERE proposal_id = ?")) {
                ps.setInt(1, proposalId);
                ps.executeUpdate();
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE proposals SET status = 'REJECTED' WHERE task_id = ? AND proposal_id != ? AND status = 'PENDING'")) {
                ps.setInt(1, taskId);
                ps.setInt(2, proposalId);
                ps.executeUpdate();
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO task_assignments (task_id, proposal_id, client_id, provider_id, agreed_amount, status) "
                    + "VALUES (?, ?, ?, ?, ?, 'ASSIGNED')")) {
                ps.setInt(1, taskId);
                ps.setInt(2, proposalId);
                ps.setInt(3, clientId);
                ps.setInt(4, providerId);
                ps.setBigDecimal(5, bidAmount);
                ps.executeUpdate();
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE tasks SET status = 'ASSIGNED' WHERE task_id = ?")) {
                ps.setInt(1, taskId);
                ps.executeUpdate();
            }

            conn.commit();
            return providerId;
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

    public boolean rejectProposal(int proposalId, int taskOwnerId) throws SQLException {
        String sql = "UPDATE proposals p JOIN tasks t ON t.task_id = p.task_id "
                + "SET p.status = 'REJECTED' "
                + "WHERE p.proposal_id = ? AND t.student_id = ? AND p.status = 'PENDING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, proposalId);
            ps.setInt(2, taskOwnerId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean hasAlreadyApplied(int taskId, int studentId) throws SQLException {
        String sql = "SELECT 1 FROM proposals WHERE task_id = ? AND student_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            ps.setInt(2, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public List<Proposal> findByTask(int taskId) throws SQLException {
        String sql = "SELECT p.*, s.full_name AS student_name, s.department AS student_department, "
                + "s.college_name AS student_college, s.profile_image AS student_image, "
                + "s.avg_rating AS student_rating, s.total_reviews AS student_review_count, "
                + "t.title AS task_title, t.status AS task_status "
                + "FROM proposals p "
                + "JOIN students s ON s.student_id = p.student_id "
                + "JOIN tasks t ON t.task_id = p.task_id "
                + "WHERE p.task_id = ? ORDER BY (p.status = 'ACCEPTED') DESC, p.created_at DESC";
        List<Proposal> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Proposal> findByStudent(int studentId) throws SQLException {
        String sql = "SELECT p.*, s.full_name AS student_name, s.department AS student_department, "
                + "s.college_name AS student_college, s.profile_image AS student_image, "
                + "s.avg_rating AS student_rating, s.total_reviews AS student_review_count, "
                + "t.title AS task_title, t.status AS task_status "
                + "FROM proposals p "
                + "JOIN students s ON s.student_id = p.student_id "
                + "JOIN tasks t ON t.task_id = p.task_id "
                + "WHERE p.student_id = ? ORDER BY p.created_at DESC";
        List<Proposal> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    private Proposal mapRow(ResultSet rs) throws SQLException {
        Proposal p = new Proposal();
        p.setProposalId(rs.getInt("proposal_id"));
        p.setTaskId(rs.getInt("task_id"));
        p.setStudentId(rs.getInt("student_id"));
        p.setBidAmount(rs.getBigDecimal("bid_amount"));
        p.setDeliveryDays(rs.getInt("delivery_days"));
        p.setCoverLetter(rs.getString("cover_letter"));
        p.setStatus(rs.getString("status"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setUpdatedAt(rs.getTimestamp("updated_at"));
        p.setStudentName(rs.getString("student_name"));
        p.setStudentDepartment(rs.getString("student_department"));
        p.setStudentCollege(rs.getString("student_college"));
        p.setStudentImage(rs.getString("student_image"));
        p.setStudentRating(rs.getBigDecimal("student_rating"));
        p.setStudentReviewCount(rs.getInt("student_review_count"));
        p.setTaskTitle(rs.getString("task_title"));
        p.setTaskStatus(rs.getString("task_status"));
        return p;
    }
}
