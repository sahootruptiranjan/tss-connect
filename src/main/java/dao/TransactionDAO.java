package dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Transaction;
import util.DBConnection;

/**
 * JDBC Data Access Object for demo transaction ledger history.
 */
public class TransactionDAO {

    private static final String BASE_SELECT =
            "SELECT tr.*, t.title AS task_title, sp.full_name AS payer_name, se.full_name AS payee_name "
            + "FROM transactions tr "
            + "LEFT JOIN tasks t ON t.task_id = tr.task_id "
            + "LEFT JOIN students sp ON sp.student_id = tr.payer_id "
            + "LEFT JOIN students se ON se.student_id = tr.payee_id ";

    public List<Transaction> findByWalletId(int walletId) throws SQLException {
        String sql = BASE_SELECT + "WHERE tr.wallet_id = ? ORDER BY tr.created_at DESC, tr.transaction_id DESC";
        List<Transaction> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, walletId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Transaction> findAllAdmin(int limit) throws SQLException {
        String sql = BASE_SELECT + "ORDER BY tr.created_at DESC, tr.transaction_id DESC"
                + (limit > 0 ? " LIMIT ?" : "");
        List<Transaction> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (limit > 0) ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public BigDecimal getTotalVolume() throws SQLException {
        String sql = "SELECT COALESCE(SUM(amount), 0) FROM transactions WHERE txn_type = 'CREDIT' AND payment_status = 'COMPLETED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
        }
    }

    private Transaction mapRow(ResultSet rs) throws SQLException {
        Transaction t = new Transaction();
        t.setTransactionId(rs.getInt("transaction_id"));
        t.setTxnRef(rs.getString("txn_ref"));
        int tid = rs.getInt("task_id");
        if (!rs.wasNull()) t.setTaskId(tid);
        int pid = rs.getInt("payer_id");
        if (!rs.wasNull()) t.setPayerId(pid);
        int eid = rs.getInt("payee_id");
        if (!rs.wasNull()) t.setPayeeId(eid);
        t.setWalletId(rs.getInt("wallet_id"));
        t.setAmount(rs.getBigDecimal("amount"));
        t.setTxnType(rs.getString("txn_type"));
        t.setPaymentStatus(rs.getString("payment_status"));
        t.setDescription(rs.getString("description"));
        t.setDemo(rs.getBoolean("is_demo"));
        t.setSample(rs.getBoolean("is_sample"));
        t.setCreatedAt(rs.getTimestamp("created_at"));
        t.setTaskTitle(rs.getString("task_title"));
        t.setPayerName(rs.getString("payer_name"));
        t.setPayeeName(rs.getString("payee_name"));
        return t;
    }
}
