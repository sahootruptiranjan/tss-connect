package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import model.Message;
import util.DBConnection;

/**
 * JDBC Data Access Object for student-to-student messaging.
 */
public class MessageDAO {

    public boolean send(int senderId, int receiverId, Integer taskId, String body) throws SQLException {
        if (senderId == receiverId) {
            throw new SQLException("You cannot send a message to yourself.");
        }
        String sql = "INSERT INTO messages (sender_id, receiver_id, task_id, body, is_read) VALUES (?, ?, ?, ?, 0)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, senderId);
            ps.setInt(2, receiverId);
            if (taskId != null && taskId > 0) {
                ps.setInt(3, taskId);
            } else {
                ps.setNull(3, Types.INTEGER);
            }
            ps.setString(4, body);
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Lists unique conversation partners for a student with the latest message and unread badge count.
     */
    public List<Message> findConversations(int studentId) throws SQLException {
        String sql = "SELECT m.*, s.full_name AS partner_name, s.department AS partner_department, "
                + "CASE WHEN m.sender_id = ? THEN m.receiver_id ELSE m.sender_id END AS partner_id, "
                + "(SELECT COUNT(*) FROM messages um WHERE um.sender_id = s.student_id "
                + "  AND um.receiver_id = ? AND um.is_read = 0) AS unread_count "
                + "FROM messages m "
                + "JOIN ( "
                + "  SELECT CASE WHEN sender_id = ? THEN receiver_id ELSE sender_id END AS pid, "
                + "         MAX(message_id) AS last_id "
                + "  FROM messages WHERE sender_id = ? OR receiver_id = ? GROUP BY pid "
                + ") latest ON latest.last_id = m.message_id "
                + "JOIN students s ON s.student_id = latest.pid "
                + "ORDER BY m.created_at DESC";
        List<Message> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 1; i <= 5; i++) ps.setInt(i, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Message m = new Message();
                    m.setMessageId(rs.getInt("message_id"));
                    m.setSenderId(rs.getInt("sender_id"));
                    m.setReceiverId(rs.getInt("receiver_id"));
                    int tid = rs.getInt("task_id");
                    if (!rs.wasNull()) m.setTaskId(tid);
                    m.setBody(rs.getString("body"));
                    m.setRead(rs.getBoolean("is_read"));
                    m.setCreatedAt(rs.getTimestamp("created_at"));
                    m.setPartnerId(rs.getInt("partner_id"));
                    m.setPartnerName(rs.getString("partner_name"));
                    m.setPartnerDepartment(rs.getString("partner_department"));
                    m.setUnreadCount(rs.getInt("unread_count"));
                    list.add(m);
                }
            }
        }
        return list;
    }

    public List<Message> findThread(int studentId, int partnerId) throws SQLException {
        String sql = "SELECT m.*, ss.full_name AS sender_name, sr.full_name AS receiver_name, t.title AS task_title "
                + "FROM messages m "
                + "JOIN students ss ON ss.student_id = m.sender_id "
                + "JOIN students sr ON sr.student_id = m.receiver_id "
                + "LEFT JOIN tasks t ON t.task_id = m.task_id "
                + "WHERE (m.sender_id = ? AND m.receiver_id = ?) OR (m.sender_id = ? AND m.receiver_id = ?) "
                + "ORDER BY m.created_at ASC, m.message_id ASC";
        List<Message> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setInt(2, partnerId);
            ps.setInt(3, partnerId);
            ps.setInt(4, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Message m = new Message();
                    m.setMessageId(rs.getInt("message_id"));
                    m.setSenderId(rs.getInt("sender_id"));
                    m.setReceiverId(rs.getInt("receiver_id"));
                    int tid = rs.getInt("task_id");
                    if (!rs.wasNull()) m.setTaskId(tid);
                    m.setBody(rs.getString("body"));
                    m.setRead(rs.getBoolean("is_read"));
                    m.setCreatedAt(rs.getTimestamp("created_at"));
                    m.setSenderName(rs.getString("sender_name"));
                    m.setReceiverName(rs.getString("receiver_name"));
                    m.setTaskTitle(rs.getString("task_title"));
                    list.add(m);
                }
            }
        }
        return list;
    }

    public void markRead(int studentId, int partnerId) throws SQLException {
        String sql = "UPDATE messages SET is_read = 1 WHERE receiver_id = ? AND sender_id = ? AND is_read = 0";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setInt(2, partnerId);
            ps.executeUpdate();
        }
    }

    public int countUnread(int studentId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM messages WHERE receiver_id = ? AND is_read = 0";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }
}
