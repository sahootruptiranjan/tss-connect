package dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Student;
import util.DBConnection;

/**
 * JDBC Data Access Object for Student records.
 */
public class StudentDAO {

    /**
     * Registers a new student and atomically creates their demo wallet with a starter balance.
     */
    public int register(Student s, BigDecimal starterDemoBonus) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String insertStudent = "INSERT INTO students (full_name, email, phone, college_name, department, course, "
                    + "year_of_study, bio, skills, profile_image, password_hash, is_active, is_sample) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, 0)";
            int studentId;
            try (PreparedStatement ps = conn.prepareStatement(insertStudent, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, s.getFullName());
                ps.setString(2, s.getEmail().toLowerCase());
                ps.setString(3, s.getPhone());
                ps.setString(4, s.getCollegeName());
                ps.setString(5, s.getDepartment());
                ps.setString(6, s.getCourse());
                ps.setString(7, s.getYearOfStudy());
                ps.setString(8, s.getBio());
                ps.setString(9, s.getSkills());
                ps.setString(10, s.getProfileImage());
                ps.setString(11, s.getPasswordHash());
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Failed to create student record.");
                    }
                    studentId = keys.getInt(1);
                }
            }

            BigDecimal bonus = starterDemoBonus == null ? BigDecimal.ZERO : starterDemoBonus;
            int walletId;
            String insertWallet = "INSERT INTO wallets (student_id, available_balance, total_earned, total_spent, total_topped_up) "
                    + "VALUES (?, ?, 0.00, 0.00, ?)";
            try (PreparedStatement ps = conn.prepareStatement(insertWallet, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, studentId);
                ps.setBigDecimal(2, bonus);
                ps.setBigDecimal(3, bonus);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Failed to create wallet record.");
                    }
                    walletId = keys.getInt(1);
                }
            }

            if (bonus.compareTo(BigDecimal.ZERO) > 0) {
                String insertTxn = "INSERT INTO transactions (txn_ref, payee_id, wallet_id, amount, txn_type, "
                        + "payment_status, description, is_demo, is_sample) VALUES (?, ?, ?, ?, 'BONUS_DEMO', 'COMPLETED', ?, 1, 0)";
                try (PreparedStatement ps = conn.prepareStatement(insertTxn)) {
                    ps.setString(1, "TSS-WELCOME-" + studentId + "-" + System.currentTimeMillis() % 10000);
                    ps.setInt(2, studentId);
                    ps.setInt(3, walletId);
                    ps.setBigDecimal(4, bonus);
                    ps.setString(5, "Welcome demo wallet bonus (Academic simulation — not real money)");
                    ps.executeUpdate();
                }
            }

            conn.commit();
            return studentId;
        } catch (SQLException ex) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            throw ex;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); } catch (SQLException ignored) {}
                DBConnection.closeQuietly(conn);
            }
        }
    }

    public Student findByEmail(String email) throws SQLException {
        String sql = "SELECT s.*, (SELECT COUNT(*) FROM task_assignments ta WHERE ta.provider_id = s.student_id "
                + "AND ta.status = 'COMPLETED') AS completed_tasks FROM students s WHERE LOWER(s.email) = LOWER(?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public Student findById(int studentId) throws SQLException {
        String sql = "SELECT s.*, (SELECT COUNT(*) FROM task_assignments ta WHERE ta.provider_id = s.student_id "
                + "AND ta.status = 'COMPLETED') AS completed_tasks FROM students s WHERE s.student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public Student findByRememberTokenHash(String tokenHash) throws SQLException {
        if (tokenHash == null || tokenHash.isEmpty()) {
            return null;
        }
        String sql = "SELECT s.*, (SELECT COUNT(*) FROM task_assignments ta WHERE ta.provider_id = s.student_id "
                + "AND ta.status = 'COMPLETED') AS completed_tasks FROM students s "
                + "WHERE s.remember_token_hash = ? AND s.is_active = 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tokenHash);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public boolean emailExists(String email) throws SQLException {
        String sql = "SELECT 1 FROM students WHERE LOWER(email) = LOWER(?) LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public void updateRememberToken(int studentId, String tokenHash) throws SQLException {
        String sql = "UPDATE students SET remember_token_hash = ? WHERE student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tokenHash);
            ps.setInt(2, studentId);
            ps.executeUpdate();
        }
    }

    public boolean updateProfile(Student s) throws SQLException {
        String sql = "UPDATE students SET full_name = ?, phone = ?, college_name = ?, department = ?, "
                + "course = ?, year_of_study = ?, bio = ?, skills = ?, "
                + "profile_image = COALESCE(?, profile_image) WHERE student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, s.getFullName());
            ps.setString(2, s.getPhone());
            ps.setString(3, s.getCollegeName());
            ps.setString(4, s.getDepartment());
            ps.setString(5, s.getCourse());
            ps.setString(6, s.getYearOfStudy());
            ps.setString(7, s.getBio());
            ps.setString(8, s.getSkills());
            ps.setString(9, s.getProfileImage());
            ps.setInt(10, s.getStudentId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean adminUpdateStudent(Student s) throws SQLException {
        String sql = "UPDATE students SET full_name = ?, phone = ?, college_name = ?, department = ?, "
                + "course = ?, year_of_study = ?, is_active = ? WHERE student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, s.getFullName());
            ps.setString(2, s.getPhone());
            ps.setString(3, s.getCollegeName());
            ps.setString(4, s.getDepartment());
            ps.setString(5, s.getCourse());
            ps.setString(6, s.getYearOfStudy());
            ps.setBoolean(7, s.isActive());
            ps.setInt(8, s.getStudentId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean setActive(int studentId, boolean active) throws SQLException {
        String sql = "UPDATE students SET is_active = ? WHERE student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, active);
            ps.setInt(2, studentId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updatePassword(int studentId, String newHash) throws SQLException {
        String sql = "UPDATE students SET password_hash = ?, remember_token_hash = NULL WHERE student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newHash);
            ps.setInt(2, studentId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int studentId) throws SQLException {
        String sql = "DELETE FROM students WHERE student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            return ps.executeUpdate() > 0;
        }
    }

    public List<Student> findTopProviders(int limit) throws SQLException {
        String sql = "SELECT s.*, (SELECT COUNT(*) FROM task_assignments ta WHERE ta.provider_id = s.student_id "
                + "AND ta.status = 'COMPLETED') AS completed_tasks FROM students s "
                + "WHERE s.is_active = 1 ORDER BY s.avg_rating DESC, completed_tasks DESC, s.total_reviews DESC LIMIT ?";
        List<Student> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Student> findAll(String search) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT s.*, (SELECT COUNT(*) FROM task_assignments ta WHERE ta.provider_id = s.student_id "
                + "AND ta.status = 'COMPLETED') AS completed_tasks FROM students s ");
        boolean hasSearch = search != null && !search.trim().isEmpty();
        if (hasSearch) {
            sql.append("WHERE (s.full_name LIKE ? OR s.email LIKE ? OR s.department LIKE ? OR s.college_name LIKE ? OR s.skills LIKE ?) ");
        }
        sql.append("ORDER BY s.created_at DESC");

        List<Student> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (hasSearch) {
                String pattern = "%" + search.trim() + "%";
                for (int i = 1; i <= 5; i++) {
                    ps.setString(i, pattern);
                }
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public int countAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM students";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private Student mapRow(ResultSet rs) throws SQLException {
        Student s = new Student();
        s.setStudentId(rs.getInt("student_id"));
        s.setFullName(rs.getString("full_name"));
        s.setEmail(rs.getString("email"));
        s.setPhone(rs.getString("phone"));
        s.setCollegeName(rs.getString("college_name"));
        s.setDepartment(rs.getString("department"));
        s.setCourse(rs.getString("course"));
        s.setYearOfStudy(rs.getString("year_of_study"));
        s.setBio(rs.getString("bio"));
        s.setSkills(rs.getString("skills"));
        s.setProfileImage(rs.getString("profile_image"));
        s.setPasswordHash(rs.getString("password_hash"));
        s.setActive(rs.getBoolean("is_active"));
        s.setSample(rs.getBoolean("is_sample"));
        s.setAvgRating(rs.getBigDecimal("avg_rating"));
        s.setTotalReviews(rs.getInt("total_reviews"));
        s.setCompletedTasks(rs.getInt("completed_tasks"));
        s.setCreatedAt(rs.getTimestamp("created_at"));
        s.setUpdatedAt(rs.getTimestamp("updated_at"));
        return s;
    }
}
