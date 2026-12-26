package model;

import java.math.BigDecimal;
import java.sql.Timestamp;
import util.ValidationUtil;

public class Proposal {
    private int proposalId;
    private int taskId;
    private int studentId;
    private BigDecimal bidAmount = BigDecimal.ZERO;
    private int deliveryDays;
    private String coverLetter;
    private String status; // PENDING, ACCEPTED, REJECTED, WITHDRAWN
    private Timestamp createdAt;
    private Timestamp updatedAt;

    // Joined display fields
    private String studentName;
    private String studentDepartment;
    private String studentCollege;
    private String studentImage;
    private BigDecimal studentRating = BigDecimal.ZERO;
    private int studentReviewCount;
    private String taskTitle;
    private String taskStatus;

    public int getProposalId() { return proposalId; }
    public void setProposalId(int proposalId) { this.proposalId = proposalId; }

    public int getTaskId() { return taskId; }
    public void setTaskId(int taskId) { this.taskId = taskId; }

    public int getStudentId() { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }

    public BigDecimal getBidAmount() { return bidAmount; }
    public void setBidAmount(BigDecimal bidAmount) { this.bidAmount = bidAmount == null ? BigDecimal.ZERO : bidAmount; }

    public int getDeliveryDays() { return deliveryDays; }
    public void setDeliveryDays(int deliveryDays) { this.deliveryDays = deliveryDays; }

    public String getCoverLetter() { return coverLetter; }
    public void setCoverLetter(String coverLetter) { this.coverLetter = coverLetter; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getStudentName() { return studentName; }
    public void setStudentName(String studentName) { this.studentName = studentName; }

    public String getStudentDepartment() { return studentDepartment; }
    public void setStudentDepartment(String studentDepartment) { this.studentDepartment = studentDepartment; }

    public String getStudentCollege() { return studentCollege; }
    public void setStudentCollege(String studentCollege) { this.studentCollege = studentCollege; }

    public String getStudentImage() { return studentImage; }
    public void setStudentImage(String studentImage) { this.studentImage = studentImage; }

    public BigDecimal getStudentRating() { return studentRating; }
    public void setStudentRating(BigDecimal studentRating) { this.studentRating = studentRating == null ? BigDecimal.ZERO : studentRating; }

    public int getStudentReviewCount() { return studentReviewCount; }
    public void setStudentReviewCount(int studentReviewCount) { this.studentReviewCount = studentReviewCount; }

    public String getTaskTitle() { return taskTitle; }
    public void setTaskTitle(String taskTitle) { this.taskTitle = taskTitle; }

    public String getTaskStatus() { return taskStatus; }
    public void setTaskStatus(String taskStatus) { this.taskStatus = taskStatus; }

    public String getStudentInitials() {
        return ValidationUtil.getInitials(studentName);
    }
}
