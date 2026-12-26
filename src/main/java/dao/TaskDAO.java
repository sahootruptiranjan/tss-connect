package dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Task;
import util.DBConnection;

/**
 * JDBC Data Access Object for Tasks and Student Service Listings.
 */
public class TaskDAO {

    private static final String BASE_SELECT =
            "SELECT t.*, "
            + "s.full_name AS student_name, s.department AS student_department, s.college_name AS student_college, "
            + "s.profile_image AS student_image, s.avg_rating AS student_rating, s.total_reviews AS student_review_count, "
            + "c.name AS category_name, c.slug AS category_slug, c.icon_class AS category_icon, c.color_accent AS category_color, "
            + "(SELECT COUNT(*) FROM proposals p WHERE p.task_id = t.task_id AND p.status != 'WITHDRAWN') AS proposal_count, "
            + "ta.provider_id AS assigned_provider_id, sp.full_name AS assigned_provider_name, "
            + "ta.agreed_amount, ta.status AS assignment_status "
            + "FROM tasks t "
            + "JOIN students s ON s.student_id = t.student_id "
            + "JOIN categories c ON c.category_id = t.category_id "
            + "LEFT JOIN task_assignments ta ON ta.task_id = t.task_id "
            + "LEFT JOIN students sp ON sp.student_id = ta.provider_id ";

    public int create(Task t) throws SQLException {
        String sql = "INSERT INTO tasks (student_id, category_id, title, description, required_skills, budget, "
                + "deadline, attachment_path, attachment_name, task_type, status, is_sample) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'OPEN', 0)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, t.getStudentId());
            ps.setInt(2, t.getCategoryId());
            ps.setString(3, t.getTitle());
            ps.setString(4, t.getDescription());
            ps.setString(5, t.getRequiredSkills());
            ps.setBigDecimal(6, t.getBudget());
            ps.setDate(7, t.getDeadline());
            ps.setString(8, t.getAttachmentPath());
            ps.setString(9, t.getAttachmentName());
            ps.setString(10, t.getTaskType() == null ? "REQUEST" : t.getTaskType());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                return keys.next() ? keys.getInt(1) : 0;
            }
        }
    }

    public Task findById(int taskId) throws SQLException {
        String sql = BASE_SELECT + "WHERE t.task_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public List<Task> search(String taskType, String query, Integer categoryId,
                             BigDecimal minBudget, BigDecimal maxBudget,
                             String statusFilter, String sortBy, int limit) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT + "WHERE 1=1 ");
        List<Object> params = new ArrayList<>();

        if (taskType != null && !taskType.isEmpty()) {
            sql.append("AND t.task_type = ? ");
            params.add(taskType);
        }
        if (query != null && !query.trim().isEmpty()) {
            sql.append("AND (t.title LIKE ? OR t.description LIKE ? OR t.required_skills LIKE ? OR c.name LIKE ?) ");
            String p = "%" + query.trim() + "%";
            params.add(p);
            params.add(p);
            params.add(p);
            params.add(p);
        }
        if (categoryId != null && categoryId > 0) {
            sql.append("AND t.category_id = ? ");
            params.add(categoryId);
        }
        if (minBudget != null) {
            sql.append("AND t.budget >= ? ");
            params.add(minBudget);
        }
        if (maxBudget != null) {
            sql.append("AND t.budget <= ? ");
            params.add(maxBudget);
        }
        if (statusFilter != null && !statusFilter.isEmpty()) {
            sql.append("AND t.status = ? ");
            params.add(statusFilter);
        } else if ("REQUEST".equals(taskType)) {
            sql.append("AND t.status != 'CANCELLED' ");
        }

        if ("budget_asc".equals(sortBy)) {
            sql.append("ORDER BY t.budget ASC, t.created_at DESC ");
        } else if ("budget_desc".equals(sortBy)) {
            sql.append("ORDER BY t.budget DESC, t.created_at DESC ");
        } else if ("deadline".equals(sortBy)) {
            sql.append("ORDER BY t.deadline ASC, t.created_at DESC ");
        } else if ("rating".equals(sortBy)) {
            sql.append("ORDER BY s.avg_rating DESC, t.created_at DESC ");
        } else {
            sql.append("ORDER BY t.created_at DESC ");
        }

        if (limit > 0) {
            sql.append("LIMIT ? ");
            params.add(limit);
        }

        List<Task> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Task> findByStudentPosted(int studentId, String taskType) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT + "WHERE t.student_id = ? ");
        if (taskType != null && !taskType.isEmpty()) {
            sql.append("AND t.task_type = ? ");
        }
        sql.append("ORDER BY t.created_at DESC");
        List<Task> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setInt(1, studentId);
            if (taskType != null && !taskType.isEmpty()) {
                ps.setString(2, taskType);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Task> findAssignedToProvider(int providerId) throws SQLException {
        String sql = BASE_SELECT + "WHERE ta.provider_id = ? ORDER BY ta.updated_at DESC";
        List<Task> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, providerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Task> findCompletedForReview(int studentId) throws SQLException {
        String sql = BASE_SELECT + "WHERE t.status = 'COMPLETED' "
                + "AND (t.student_id = ? OR ta.provider_id = ?) "
                + "ORDER BY t.updated_at DESC";
        List<Task> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setInt(2, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Task> findAllAdmin(String statusFilter, String query) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT + "WHERE 1=1 ");
        List<Object> params = new ArrayList<>();
        if (statusFilter != null && !statusFilter.isEmpty()) {
            sql.append("AND t.status = ? ");
            params.add(statusFilter);
        }
        if (query != null && !query.trim().isEmpty()) {
            sql.append("AND (t.title LIKE ? OR s.full_name LIKE ? OR c.name LIKE ?) ");
            String p = "%" + query.trim() + "%";
            params.add(p);
            params.add(p);
            params.add(p);
        }
        sql.append("ORDER BY t.created_at DESC");
        List<Task> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    /**
     * Marks a task IN_PROGRESS by the assigned provider.
     */
    public boolean startWork(int taskId, int providerId) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            int updated;
            String sqlAssign = "UPDATE task_assignments SET status = 'IN_PROGRESS', started_at = NOW() "
                    + "WHERE task_id = ? AND provider_id = ? AND status = 'ASSIGNED'";
            try (PreparedStatement ps = conn.prepareStatement(sqlAssign)) {
                ps.setInt(1, taskId);
                ps.setInt(2, providerId);
                updated = ps.executeUpdate();
            }
            if (updated == 0) {
                conn.rollback();
                return false;
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE tasks SET status = 'IN_PROGRESS' WHERE task_id = ? AND status = 'ASSIGNED'")) {
                ps.setInt(1, taskId);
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

    /**
     * Marks a task as submitted/completed by the assigned provider (awaiting client confirmation & demo payment).
     */
    public boolean markProviderCompleted(int taskId, int providerId) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            int updated;
            String sqlAssign = "UPDATE task_assignments SET status = 'SUBMITTED', submitted_at = NOW() "
                    + "WHERE task_id = ? AND provider_id = ? AND status IN ('ASSIGNED','IN_PROGRESS')";
            try (PreparedStatement ps = conn.prepareStatement(sqlAssign)) {
                ps.setInt(1, taskId);
                ps.setInt(2, providerId);
                updated = ps.executeUpdate();
            }
            if (updated == 0) {
                conn.rollback();
                return false;
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE tasks SET status = 'IN_PROGRESS', provider_completed = 1 WHERE task_id = ?")) {
                ps.setInt(1, taskId);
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

    /**
     * Cancels a task owned by the student (only when not completed or already cancelled).
     */
    public boolean cancelTask(int taskId, int ownerId, boolean isAdmin) throws SQLException {
        String sql = isAdmin
                ? "UPDATE tasks SET status = 'CANCELLED' WHERE task_id = ? AND status != 'COMPLETED'"
                : "UPDATE tasks SET status = 'CANCELLED' WHERE task_id = ? AND student_id = ? AND status IN ('OPEN','PROPOSAL_RECEIVED')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            if (!isAdmin) ps.setInt(2, ownerId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateStatusAdmin(int taskId, String status) throws SQLException {
        String sql = "UPDATE tasks SET status = ? WHERE task_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, taskId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteTask(int taskId, int ownerId, boolean isAdmin) throws SQLException {
        String sql = isAdmin
                ? "DELETE FROM tasks WHERE task_id = ?"
                : "DELETE FROM tasks WHERE task_id = ? AND student_id = ? AND status IN ('OPEN','CANCELLED')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            if (!isAdmin) ps.setInt(2, ownerId);
            return ps.executeUpdate() > 0;
        }
    }

    public Map<String, Integer> getStudentDashboardStats(int studentId) throws SQLException {
        Map<String, Integer> stats = new HashMap<>();
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM tasks WHERE student_id = ? AND task_type = 'REQUEST') AS posted, "
                + "(SELECT COUNT(*) FROM tasks t LEFT JOIN task_assignments ta ON ta.task_id = t.task_id "
                + "  WHERE (t.student_id = ? OR ta.provider_id = ?) AND t.status IN ('ASSIGNED','IN_PROGRESS','PROPOSAL_RECEIVED','OPEN') AND t.task_type = 'REQUEST') AS active, "
                + "(SELECT COUNT(*) FROM tasks t LEFT JOIN task_assignments ta ON ta.task_id = t.task_id "
                + "  WHERE (t.student_id = ? OR ta.provider_id = ?) AND t.status = 'COMPLETED') AS completed, "
                + "(SELECT COUNT(*) FROM proposals WHERE student_id = ? AND status = 'PENDING') AS pending_proposals";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setInt(2, studentId);
            ps.setInt(3, studentId);
            ps.setInt(4, studentId);
            ps.setInt(5, studentId);
            ps.setInt(6, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stats.put("posted", rs.getInt("posted"));
                    stats.put("active", rs.getInt("active"));
                    stats.put("completed", rs.getInt("completed"));
                    stats.put("pendingProposals", rs.getInt("pending_proposals"));
                }
            }
        }
        return stats;
    }

    public Map<String, Integer> getPlatformStats() throws SQLException {
        Map<String, Integer> stats = new HashMap<>();
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM students) AS total_students, "
                + "(SELECT COUNT(*) FROM tasks WHERE task_type = 'REQUEST') AS total_requests, "
                + "(SELECT COUNT(*) FROM tasks WHERE task_type = 'SERVICE_OFFERING') AS total_services, "
                + "(SELECT COUNT(*) FROM tasks WHERE status = 'COMPLETED') AS completed_tasks, "
                + "(SELECT COUNT(*) FROM tasks WHERE status IN ('OPEN','PROPOSAL_RECEIVED','ASSIGNED','IN_PROGRESS') AND task_type = 'REQUEST') AS active_tasks, "
                + "(SELECT COUNT(*) FROM transactions) AS total_transactions, "
                + "(SELECT COUNT(*) FROM reports WHERE status IN ('OPEN','INVESTIGATING')) AS open_reports";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                stats.put("totalStudents", rs.getInt("total_students"));
                stats.put("totalRequests", rs.getInt("total_requests"));
                stats.put("totalServices", rs.getInt("total_services"));
                stats.put("completedTasks", rs.getInt("completed_tasks"));
                stats.put("activeTasks", rs.getInt("active_tasks"));
                stats.put("totalTransactions", rs.getInt("total_transactions"));
                stats.put("openReports", rs.getInt("open_reports"));
            }
        }
        return stats;
    }

    private Task mapRow(ResultSet rs) throws SQLException {
        Task t = new Task();
        t.setTaskId(rs.getInt("task_id"));
        t.setStudentId(rs.getInt("student_id"));
        t.setCategoryId(rs.getInt("category_id"));
        t.setTitle(rs.getString("title"));
        t.setDescription(rs.getString("description"));
        t.setRequiredSkills(rs.getString("required_skills"));
        t.setBudget(rs.getBigDecimal("budget"));
        t.setDeadline(rs.getDate("deadline"));
        t.setAttachmentPath(rs.getString("attachment_path"));
        t.setAttachmentName(rs.getString("attachment_name"));
        t.setTaskType(rs.getString("task_type"));
        t.setStatus(rs.getString("status"));
        t.setProviderCompleted(rs.getBoolean("provider_completed"));
        t.setClientConfirmed(rs.getBoolean("client_confirmed"));
        t.setSample(rs.getBoolean("is_sample"));
        t.setCreatedAt(rs.getTimestamp("created_at"));
        t.setUpdatedAt(rs.getTimestamp("updated_at"));

        t.setStudentName(rs.getString("student_name"));
        t.setStudentDepartment(rs.getString("student_department"));
        t.setStudentCollege(rs.getString("student_college"));
        t.setStudentImage(rs.getString("student_image"));
        t.setStudentRating(rs.getBigDecimal("student_rating"));
        t.setStudentReviewCount(rs.getInt("student_review_count"));
        t.setCategoryName(rs.getString("category_name"));
        t.setCategorySlug(rs.getString("category_slug"));
        t.setCategoryIcon(rs.getString("category_icon"));
        t.setCategoryColor(rs.getString("category_color"));
        t.setProposalCount(rs.getInt("proposal_count"));

        int pid = rs.getInt("assigned_provider_id");
        if (!rs.wasNull()) {
            t.setAssignedProviderId(pid);
            t.setAssignedProviderName(rs.getString("assigned_provider_name"));
            t.setAgreedAmount(rs.getBigDecimal("agreed_amount"));
            t.setAssignmentStatus(rs.getString("assignment_status"));
        }
        return t;
    }
}
