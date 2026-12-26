package model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class Transaction {
    private int transactionId;
    private String txnRef;
    private Integer taskId;
    private Integer payerId;
    private Integer payeeId;
    private int walletId;
    private BigDecimal amount = BigDecimal.ZERO;
    private String txnType;       // CREDIT, DEBIT, TOPUP_DEMO, REFUND, BONUS_DEMO
    private String paymentStatus; // COMPLETED, PENDING, FAILED
    private String description;
    private boolean demo;
    private boolean sample;
    private Timestamp createdAt;

    // Joined display fields
    private String taskTitle;
    private String payerName;
    private String payeeName;

    public int getTransactionId() { return transactionId; }
    public void setTransactionId(int transactionId) { this.transactionId = transactionId; }

    public String getTxnRef() { return txnRef; }
    public void setTxnRef(String txnRef) { this.txnRef = txnRef; }

    public Integer getTaskId() { return taskId; }
    public void setTaskId(Integer taskId) { this.taskId = taskId; }

    public Integer getPayerId() { return payerId; }
    public void setPayerId(Integer payerId) { this.payerId = payerId; }

    public Integer getPayeeId() { return payeeId; }
    public void setPayeeId(Integer payeeId) { this.payeeId = payeeId; }

    public int getWalletId() { return walletId; }
    public void setWalletId(int walletId) { this.walletId = walletId; }

    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount == null ? BigDecimal.ZERO : amount; }

    public String getTxnType() { return txnType; }
    public void setTxnType(String txnType) { this.txnType = txnType; }

    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public boolean isDemo() { return demo; }
    public void setDemo(boolean demo) { this.demo = demo; }

    public boolean isSample() { return sample; }
    public void setSample(boolean sample) { this.sample = sample; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getTaskTitle() { return taskTitle; }
    public void setTaskTitle(String taskTitle) { this.taskTitle = taskTitle; }

    public String getPayerName() { return payerName; }
    public void setPayerName(String payerName) { this.payerName = payerName; }

    public String getPayeeName() { return payeeName; }
    public void setPayeeName(String payeeName) { this.payeeName = payeeName; }

    public boolean isIncoming() {
        return "CREDIT".equals(txnType) || "TOPUP_DEMO".equals(txnType)
                || "REFUND".equals(txnType) || "BONUS_DEMO".equals(txnType);
    }
}
