package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Notification;
import util.DBConnection;

/**
 * JDBC Data Access Object for in-app student notifications.
 */
public class NotificationDAO {

    public void create(int studentId, String title, String message, String linkUrl) {
        String sql = "INSERT INTO notifications (student_id, title, message, link_url, is_read) VALUES (?, ?, ?, ?, 0)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setString(2, title);
            ps.setString(3, message);
            ps.setString(4, linkUrl);
            ps.executeUpdate();
        } catch (SQLException ignored) {
            // Non-critical notification failures should not abort primary workflow
        }
    }

    public List<Notification> findRecent(int studentId, int limit) throws SQLException {
        String sql = "SELECT * FROM notifications WHERE student_id = ? ORDER BY created_at DESC LIMIT ?";
        List<Notification> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Notification n = new Notification();
                    n.setNotificationId(rs.getInt("notification_id"));
                    n.setStudentId(rs.getInt("student_id"));
                    n.setTitle(rs.getString("title"));
                    n.setMessage(rs.getString("message"));
                    n.setLinkUrl(rs.getString("link_url"));
                    n.setRead(rs.getBoolean("is_read"));
                    n.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(n);
                }
            }
        }
        return list;
    }

    public int countUnread(int studentId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM notifications WHERE student_id = ? AND is_read = 0";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public void markAllRead(int studentId) throws SQLException {
        String sql = "UPDATE notifications SET is_read = 1 WHERE student_id = ? AND is_read = 0";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.executeUpdate();
        }
    }
}
