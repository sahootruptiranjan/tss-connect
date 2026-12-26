package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Review;
import util.DBConnection;

/**
 * JDBC Data Access Object for ratings and reviews on completed tasks.
 */
public class ReviewDAO {

    /**
     * Submits a review for a completed task and atomically recomputes the reviewee's rating stats.
     */
    public boolean submitReview(int taskId, int reviewerId, int rating, String comment) throws SQLException {
        if (rating < 1 || rating > 5) {
            throw new SQLException("Rating must be between 1 and 5 stars.");
        }
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String checkSql = "SELECT t.status, ta.client_id, ta.provider_id "
                    + "FROM tasks t JOIN task_assignments ta ON ta.task_id = t.task_id "
                    + "WHERE t.task_id = ?";
            int revieweeId;
            try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
                ps.setInt(1, taskId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new SQLException("Task assignment not found.");
                    }
                    if (!"COMPLETED".equals(rs.getString("status"))) {
                        throw new SQLException("Only completed tasks can be reviewed.");
                    }
                    int clientId = rs.getInt("client_id");
                    int providerId = rs.getInt("provider_id");
                    if (reviewerId == clientId) {
                        revieweeId = providerId;
                    } else if (reviewerId == providerId) {
                        revieweeId = clientId;
                    } else {
                        throw new SQLException("Only participants of this task can submit a review.");
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO reviews (task_id, reviewer_id, reviewee_id, rating, comment, is_sample) "
                    + "VALUES (?, ?, ?, ?, ?, 0)")) {
                ps.setInt(1, taskId);
                ps.setInt(2, reviewerId);
                ps.setInt(3, revieweeId);
                ps.setInt(4, rating);
                ps.setString(5, comment);
                ps.executeUpdate();
            }

            // Recompute average rating & review count on reviewee
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE students SET "
                    + "avg_rating = (SELECT COALESCE(ROUND(AVG(rating), 2), 0.00) FROM reviews WHERE reviewee_id = ?), "
                    + "total_reviews = (SELECT COUNT(*) FROM reviews WHERE reviewee_id = ?) "
                    + "WHERE student_id = ?")) {
                ps.setInt(1, revieweeId);
                ps.setInt(2, revieweeId);
                ps.setInt(3, revieweeId);
                ps.executeUpdate();
            }

            conn.commit();
            return true;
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

    public boolean hasReviewed(int taskId, int reviewerId) throws SQLException {
        String sql = "SELECT 1 FROM reviews WHERE task_id = ? AND reviewer_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            ps.setInt(2, reviewerId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public List<Review> findForReviewee(int revieweeId) throws SQLException {
        String sql = "SELECT r.*, t.title AS task_title, sr.full_name AS reviewer_name, "
                + "sr.department AS reviewer_department, se.full_name AS reviewee_name "
                + "FROM reviews r "
                + "JOIN tasks t ON t.task_id = r.task_id "
                + "JOIN students sr ON sr.student_id = r.reviewer_id "
                + "JOIN students se ON se.student_id = r.reviewee_id "
                + "WHERE r.reviewee_id = ? ORDER BY r.created_at DESC";
        List<Review> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, revieweeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Review> findByReviewer(int reviewerId) throws SQLException {
        String sql = "SELECT r.*, t.title AS task_title, sr.full_name AS reviewer_name, "
                + "sr.department AS reviewer_department, se.full_name AS reviewee_name "
                + "FROM reviews r "
                + "JOIN tasks t ON t.task_id = r.task_id "
                + "JOIN students sr ON sr.student_id = r.reviewer_id "
                + "JOIN students se ON se.student_id = r.reviewee_id "
                + "WHERE r.reviewer_id = ? ORDER BY r.created_at DESC";
        List<Review> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reviewerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Review> findAllAdmin() throws SQLException {
        String sql = "SELECT r.*, t.title AS task_title, sr.full_name AS reviewer_name, "
                + "sr.department AS reviewer_department, se.full_name AS reviewee_name "
                + "FROM reviews r "
                + "JOIN tasks t ON t.task_id = r.task_id "
                + "JOIN students sr ON sr.student_id = r.reviewer_id "
                + "JOIN students se ON se.student_id = r.reviewee_id "
                + "ORDER BY r.created_at DESC";
        List<Review> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public boolean deleteAndRecompute(int reviewId) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            Integer revieweeId = null;
            try (PreparedStatement ps = conn.prepareStatement("SELECT reviewee_id FROM reviews WHERE review_id = ?")) {
                ps.setInt(1, reviewId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) revieweeId = rs.getInt("reviewee_id");
                }
            }
            if (revieweeId == null) {
                conn.rollback();
                return false;
            }
            try (PreparedStatement ps = conn.prepareStatement("DELETE FROM reviews WHERE review_id = ?")) {
                ps.setInt(1, reviewId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE students SET "
                    + "avg_rating = (SELECT COALESCE(ROUND(AVG(rating), 2), 0.00) FROM reviews WHERE reviewee_id = ?), "
                    + "total_reviews = (SELECT COUNT(*) FROM reviews WHERE reviewee_id = ?) "
                    + "WHERE student_id = ?")) {
                ps.setInt(1, revieweeId);
                ps.setInt(2, revieweeId);
                ps.setInt(3, revieweeId);
                ps.executeUpdate();
            }
            conn.commit();
            return true;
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

    private Review mapRow(ResultSet rs) throws SQLException {
        Review r = new Review();
        r.setReviewId(rs.getInt("review_id"));
        r.setTaskId(rs.getInt("task_id"));
        r.setReviewerId(rs.getInt("reviewer_id"));
        r.setRevieweeId(rs.getInt("reviewee_id"));
        r.setRating(rs.getInt("rating"));
        r.setComment(rs.getString("comment"));
        r.setSample(rs.getBoolean("is_sample"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        r.setTaskTitle(rs.getString("task_title"));
        r.setReviewerName(rs.getString("reviewer_name"));
        r.setReviewerDepartment(rs.getString("reviewer_department"));
        r.setRevieweeName(rs.getString("reviewee_name"));
        return r;
    }
}
