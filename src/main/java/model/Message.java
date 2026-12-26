package model;

import java.sql.Timestamp;
import util.ValidationUtil;

public class Message {
    private int messageId;
    private int senderId;
    private int receiverId;
    private Integer taskId;
    private String body;
    private boolean read;
    private Timestamp createdAt;

    // Joined display fields
    private String senderName;
    private String receiverName;
    private String taskTitle;
    private int partnerId;
    private String partnerName;
    private String partnerDepartment;
    private int unreadCount;

    public int getMessageId() { return messageId; }
    public void setMessageId(int messageId) { this.messageId = messageId; }

    public int getSenderId() { return senderId; }
    public void setSenderId(int senderId) { this.senderId = senderId; }

    public int getReceiverId() { return receiverId; }
    public void setReceiverId(int receiverId) { this.receiverId = receiverId; }

    public Integer getTaskId() { return taskId; }
    public void setTaskId(Integer taskId) { this.taskId = taskId; }

    public String getBody() { return body; }
    public void setBody(String body) { this.body = body; }

    public boolean isRead() { return read; }
    public void setRead(boolean read) { this.read = read; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getSenderName() { return senderName; }
    public void setSenderName(String senderName) { this.senderName = senderName; }

    public String getReceiverName() { return receiverName; }
    public void setReceiverName(String receiverName) { this.receiverName = receiverName; }

    public String getTaskTitle() { return taskTitle; }
    public void setTaskTitle(String taskTitle) { this.taskTitle = taskTitle; }

    public int getPartnerId() { return partnerId; }
    public void setPartnerId(int partnerId) { this.partnerId = partnerId; }

    public String getPartnerName() { return partnerName; }
    public void setPartnerName(String partnerName) { this.partnerName = partnerName; }

    public String getPartnerDepartment() { return partnerDepartment; }
    public void setPartnerDepartment(String partnerDepartment) { this.partnerDepartment = partnerDepartment; }

    public int getUnreadCount() { return unreadCount; }
    public void setUnreadCount(int unreadCount) { this.unreadCount = unreadCount; }

    public String getPartnerInitials() {
        return ValidationUtil.getInitials(partnerName);
    }

    public String getSenderInitials() {
        return ValidationUtil.getInitials(senderName);
    }
}
