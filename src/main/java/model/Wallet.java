package model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class Wallet {
    private int walletId;
    private int studentId;
    private BigDecimal availableBalance = BigDecimal.ZERO;
    private BigDecimal totalEarned = BigDecimal.ZERO;
    private BigDecimal totalSpent = BigDecimal.ZERO;
    private BigDecimal totalToppedUp = BigDecimal.ZERO;
    private Timestamp updatedAt;

    public int getWalletId() { return walletId; }
    public void setWalletId(int walletId) { this.walletId = walletId; }

    public int getStudentId() { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }

    public BigDecimal getAvailableBalance() { return availableBalance; }
    public void setAvailableBalance(BigDecimal availableBalance) { this.availableBalance = availableBalance == null ? BigDecimal.ZERO : availableBalance; }

    public BigDecimal getTotalEarned() { return totalEarned; }
    public void setTotalEarned(BigDecimal totalEarned) { this.totalEarned = totalEarned == null ? BigDecimal.ZERO : totalEarned; }

    public BigDecimal getTotalSpent() { return totalSpent; }
    public void setTotalSpent(BigDecimal totalSpent) { this.totalSpent = totalSpent == null ? BigDecimal.ZERO : totalSpent; }

    public BigDecimal getTotalToppedUp() { return totalToppedUp; }
    public void setTotalToppedUp(BigDecimal totalToppedUp) { this.totalToppedUp = totalToppedUp == null ? BigDecimal.ZERO : totalToppedUp; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }
}
