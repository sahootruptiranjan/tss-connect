package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import model.Admin;
import util.DBConnection;

/**
 * JDBC Data Access Object for Admin authentication.
 */
public class AdminDAO {

    public Admin findByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM admins WHERE LOWER(email) = LOWER(?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public void updateLastLogin(int adminId) throws SQLException {
        String sql = "UPDATE admins SET last_login = NOW() WHERE admin_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, adminId);
            ps.executeUpdate();
        }
    }

    private Admin mapRow(ResultSet rs) throws SQLException {
        Admin a = new Admin();
        a.setAdminId(rs.getInt("admin_id"));
        a.setFullName(rs.getString("full_name"));
        a.setEmail(rs.getString("email"));
        a.setPasswordHash(rs.getString("password_hash"));
        a.setRole(rs.getString("role"));
        a.setActive(rs.getBoolean("is_active"));
        a.setLastLogin(rs.getTimestamp("last_login"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        return a;
    }
}
