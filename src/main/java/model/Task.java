package model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;
import util.ValidationUtil;

public class Task {
    private int taskId;
    private int studentId;
    private int categoryId;
    private String title;
    private String description;
    private String requiredSkills;
    private BigDecimal budget = BigDecimal.ZERO;
    private Date deadline;
    private String attachmentPath;
    private String attachmentName;
    private String taskType; // REQUEST or SERVICE_OFFERING
    private String status;   // OPEN, PROPOSAL_RECEIVED, ASSIGNED, IN_PROGRESS, COMPLETED, CANCELLED
    private boolean providerCompleted;
    private boolean clientConfirmed;
    private boolean sample;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    // Joined display fields
    private String studentName;
    private String studentDepartment;
    private String studentCollege;
    private String studentImage;
    private BigDecimal studentRating = BigDecimal.ZERO;
    private int studentReviewCount;
    private String categoryName;
    private String categorySlug;
    private String categoryIcon;
    private String categoryColor;
    private int proposalCount;

    // Joined assignment fields
    private Integer assignedProviderId;
    private String assignedProviderName;
    private BigDecimal agreedAmount;
    private String assignmentStatus;

    public int getTaskId() { return taskId; }
    public void setTaskId(int taskId) { this.taskId = taskId; }

    public int getStudentId() { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }

    public int getCategoryId() { return categoryId; }
    public void setCategoryId(int categoryId) { this.categoryId = categoryId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getRequiredSkills() { return requiredSkills; }
    public void setRequiredSkills(String requiredSkills) { this.requiredSkills = requiredSkills; }

    public BigDecimal getBudget() { return budget; }
    public void setBudget(BigDecimal budget) { this.budget = budget == null ? BigDecimal.ZERO : budget; }

    public Date getDeadline() { return deadline; }
    public void setDeadline(Date deadline) { this.deadline = deadline; }

    public String getAttachmentPath() { return attachmentPath; }
    public void setAttachmentPath(String attachmentPath) { this.attachmentPath = attachmentPath; }

    public String getAttachmentName() { return attachmentName; }
    public void setAttachmentName(String attachmentName) { this.attachmentName = attachmentName; }

    public String getTaskType() { return taskType; }
    public void setTaskType(String taskType) { this.taskType = taskType; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public boolean isProviderCompleted() { return providerCompleted; }
    public void setProviderCompleted(boolean providerCompleted) { this.providerCompleted = providerCompleted; }

    public boolean isClientConfirmed() { return clientConfirmed; }
    public void setClientConfirmed(boolean clientConfirmed) { this.clientConfirmed = clientConfirmed; }

    public boolean isSample() { return sample; }
    public void setSample(boolean sample) { this.sample = sample; }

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

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }

    public String getCategorySlug() { return categorySlug; }
    public void setCategorySlug(String categorySlug) { this.categorySlug = categorySlug; }

    public String getCategoryIcon() { return categoryIcon; }
    public void setCategoryIcon(String categoryIcon) { this.categoryIcon = categoryIcon; }

    public String getCategoryColor() { return categoryColor; }
    public void setCategoryColor(String categoryColor) { this.categoryColor = categoryColor; }

    public int getProposalCount() { return proposalCount; }
    public void setProposalCount(int proposalCount) { this.proposalCount = proposalCount; }

    public Integer getAssignedProviderId() { return assignedProviderId; }
    public void setAssignedProviderId(Integer assignedProviderId) { this.assignedProviderId = assignedProviderId; }

    public String getAssignedProviderName() { return assignedProviderName; }
    public void setAssignedProviderName(String assignedProviderName) { this.assignedProviderName = assignedProviderName; }

    public BigDecimal getAgreedAmount() { return agreedAmount; }
    public void setAgreedAmount(BigDecimal agreedAmount) { this.agreedAmount = agreedAmount; }

    public String getAssignmentStatus() { return assignmentStatus; }
    public void setAssignmentStatus(String assignmentStatus) { this.assignmentStatus = assignmentStatus; }

    public String getStudentInitials() {
        return ValidationUtil.getInitials(studentName);
    }

    public String getStatusLabel() {
        if (status == null) return "Open";
        switch (status) {
            case "PROPOSAL_RECEIVED": return "Proposal Received";
            case "IN_PROGRESS": return "In Progress";
            case "ASSIGNED": return "Assigned";
            case "COMPLETED": return "Completed";
            case "CANCELLED": return "Cancelled";
            default: return "Open";
        }
    }

    public String getStatusBadgeClass() {
        if (status == null) return "status-open";
        switch (status) {
            case "PROPOSAL_RECEIVED": return "status-proposal";
            case "ASSIGNED": return "status-assigned";
            case "IN_PROGRESS": return "status-progress";
            case "COMPLETED": return "status-completed";
            case "CANCELLED": return "status-cancelled";
            default: return "status-open";
        }
    }

    public String[] getSkillsArray() {
        if (ValidationUtil.isBlank(requiredSkills)) {
            return new String[0];
        }
        String[] raw = requiredSkills.split(",");
        java.util.List<String> list = new java.util.ArrayList<>();
        for (String r : raw) {
            String t = r.trim();
            if (!t.isEmpty()) list.add(t);
        }
        return list.toArray(new String[0]);
    }
}
