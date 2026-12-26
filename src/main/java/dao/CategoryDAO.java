package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Category;
import util.DBConnection;

/**
 * JDBC Data Access Object for service categories.
 */
public class CategoryDAO {

    public List<Category> findAllActive() throws SQLException {
        return fetch(true);
    }

    public List<Category> findAll() throws SQLException {
        return fetch(false);
    }

    private List<Category> fetch(boolean onlyActive) throws SQLException {
        String sql = "SELECT c.*, (SELECT COUNT(*) FROM tasks t WHERE t.category_id = c.category_id "
                + "AND t.status != 'CANCELLED') AS task_count FROM categories c "
                + (onlyActive ? "WHERE c.is_active = 1 " : "")
                + "ORDER BY c.name ASC";
        List<Category> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public Category findById(int categoryId) throws SQLException {
        String sql = "SELECT c.*, (SELECT COUNT(*) FROM tasks t WHERE t.category_id = c.category_id "
                + "AND t.status != 'CANCELLED') AS task_count FROM categories c WHERE c.category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public boolean create(Category c) throws SQLException {
        String sql = "INSERT INTO categories (name, slug, description, icon_class, color_accent, is_active) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getName());
            ps.setString(2, c.getSlug());
            ps.setString(3, c.getDescription());
            ps.setString(4, c.getIconClass());
            ps.setString(5, c.getColorAccent());
            ps.setBoolean(6, c.isActive());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean update(Category c) throws SQLException {
        String sql = "UPDATE categories SET name = ?, slug = ?, description = ?, icon_class = ?, "
                + "color_accent = ?, is_active = ? WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getName());
            ps.setString(2, c.getSlug());
            ps.setString(3, c.getDescription());
            ps.setString(4, c.getIconClass());
            ps.setString(5, c.getColorAccent());
            ps.setBoolean(6, c.isActive());
            ps.setInt(7, c.getCategoryId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int categoryId) throws SQLException {
        String sql = "DELETE FROM categories WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            return ps.executeUpdate() > 0;
        }
    }

    private Category mapRow(ResultSet rs) throws SQLException {
        Category c = new Category();
        c.setCategoryId(rs.getInt("category_id"));
        c.setName(rs.getString("name"));
        c.setSlug(rs.getString("slug"));
        c.setDescription(rs.getString("description"));
        c.setIconClass(rs.getString("icon_class"));
        c.setColorAccent(rs.getString("color_accent"));
        c.setActive(rs.getBoolean("is_active"));
        c.setTaskCount(rs.getInt("task_count"));
        c.setCreatedAt(rs.getTimestamp("created_at"));
        return c;
    }
}
