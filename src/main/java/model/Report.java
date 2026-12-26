package model;

import java.sql.Timestamp;

public class Report {
    private int reportId;
    private int reporterId;
    private Integer reportedStudentId;
    private Integer taskId;
    private String reason;
    private String description;
    private String status; // OPEN, INVESTIGATING, RESOLVED, DISMISSED
    private String adminNotes;
    private Integer resolvedBy;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    private String reporterName;
    private String reportedStudentName;
    private String taskTitle;

    public int getReportId() { return reportId; }
    public void setReportId(int reportId) { this.reportId = reportId; }

    public int getReporterId() { return reporterId; }
    public void setReporterId(int reporterId) { this.reporterId = reporterId; }

    public Integer getReportedStudentId() { return reportedStudentId; }
    public void setReportedStudentId(Integer reportedStudentId) { this.reportedStudentId = reportedStudentId; }

    public Integer getTaskId() { return taskId; }
    public void setTaskId(Integer taskId) { this.taskId = taskId; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getAdminNotes() { return adminNotes; }
    public void setAdminNotes(String adminNotes) { this.adminNotes = adminNotes; }

    public Integer getResolvedBy() { return resolvedBy; }
    public void setResolvedBy(Integer resolvedBy) { this.resolvedBy = resolvedBy; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getReporterName() { return reporterName; }
    public void setReporterName(String reporterName) { this.reporterName = reporterName; }

    public String getReportedStudentName() { return reportedStudentName; }
    public void setReportedStudentName(String reportedStudentName) { this.reportedStudentName = reportedStudentName; }

    public String getTaskTitle() { return taskTitle; }
    public void setTaskTitle(String taskTitle) { this.taskTitle = taskTitle; }
}
