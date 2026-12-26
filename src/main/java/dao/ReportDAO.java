package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import model.Report;
import util.DBConnection;

/**
 * JDBC Data Access Object for issue reports and moderation.
 */
public class ReportDAO {

    public boolean create(int reporterId, Integer reportedStudentId, Integer taskId,
                          String reason, String description) throws SQLException {
        String sql = "INSERT INTO reports (reporter_id, reported_student_id, task_id, reason, description, status) "
                + "VALUES (?, ?, ?, ?, ?, 'OPEN')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reporterId);
            if (reportedStudentId != null && reportedStudentId > 0) ps.setInt(2, reportedStudentId);
            else ps.setNull(2, Types.INTEGER);
            if (taskId != null && taskId > 0) ps.setInt(3, taskId);
            else ps.setNull(3, Types.INTEGER);
            ps.setString(4, reason);
            ps.setString(5, description);
            return ps.executeUpdate() > 0;
        }
    }

    public List<Report> findAll() throws SQLException {
        String sql = "SELECT r.*, sr.full_name AS reporter_name, ss.full_name AS reported_student_name, "
                + "t.title AS task_title "
                + "FROM reports r "
                + "JOIN students sr ON sr.student_id = r.reporter_id "
                + "LEFT JOIN students ss ON ss.student_id = r.reported_student_id "
                + "LEFT JOIN tasks t ON t.task_id = r.task_id "
                + "ORDER BY FIELD(r.status,'OPEN','INVESTIGATING','RESOLVED','DISMISSED'), r.created_at DESC";
        List<Report> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Report r = new Report();
                r.setReportId(rs.getInt("report_id"));
                r.setReporterId(rs.getInt("reporter_id"));
                int rsid = rs.getInt("reported_student_id");
                if (!rs.wasNull()) r.setReportedStudentId(rsid);
                int tid = rs.getInt("task_id");
                if (!rs.wasNull()) r.setTaskId(tid);
                r.setReason(rs.getString("reason"));
                r.setDescription(rs.getString("description"));
                r.setStatus(rs.getString("status"));
                r.setAdminNotes(rs.getString("admin_notes"));
                int aid = rs.getInt("resolved_by");
                if (!rs.wasNull()) r.setResolvedBy(aid);
                r.setCreatedAt(rs.getTimestamp("created_at"));
                r.setUpdatedAt(rs.getTimestamp("updated_at"));
                r.setReporterName(rs.getString("reporter_name"));
                r.setReportedStudentName(rs.getString("reported_student_name"));
                r.setTaskTitle(rs.getString("task_title"));
                list.add(r);
            }
        }
        return list;
    }

    public boolean updateStatus(int reportId, String status, String adminNotes, int adminId) throws SQLException {
        String sql = "UPDATE reports SET status = ?, admin_notes = ?, resolved_by = ? WHERE report_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, adminNotes);
            ps.setInt(3, adminId);
            ps.setInt(4, reportId);
            return ps.executeUpdate() > 0;
        }
    }
}
