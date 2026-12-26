package model;

import java.sql.Timestamp;
import util.ValidationUtil;

public class Review {
    private int reviewId;
    private int taskId;
    private int reviewerId;
    private int revieweeId;
    private int rating;
    private String comment;
    private boolean sample;
    private Timestamp createdAt;

    // Joined display fields
    private String taskTitle;
    private String reviewerName;
    private String reviewerDepartment;
    private String revieweeName;

    public int getReviewId() { return reviewId; }
    public void setReviewId(int reviewId) { this.reviewId = reviewId; }

    public int getTaskId() { return taskId; }
    public void setTaskId(int taskId) { this.taskId = taskId; }

    public int getReviewerId() { return reviewerId; }
    public void setReviewerId(int reviewerId) { this.reviewerId = reviewerId; }

    public int getRevieweeId() { return revieweeId; }
    public void setRevieweeId(int revieweeId) { this.revieweeId = revieweeId; }

    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }

    public String getComment() { return comment; }
    public void setComment(String comment) { this.comment = comment; }

    public boolean isSample() { return sample; }
    public void setSample(boolean sample) { this.sample = sample; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getTaskTitle() { return taskTitle; }
    public void setTaskTitle(String taskTitle) { this.taskTitle = taskTitle; }

    public String getReviewerName() { return reviewerName; }
    public void setReviewerName(String reviewerName) { this.reviewerName = reviewerName; }

    public String getReviewerDepartment() { return reviewerDepartment; }
    public void setReviewerDepartment(String reviewerDepartment) { this.reviewerDepartment = reviewerDepartment; }

    public String getRevieweeName() { return revieweeName; }
    public void setRevieweeName(String revieweeName) { this.revieweeName = revieweeName; }

    public String getReviewerInitials() {
        return ValidationUtil.getInitials(reviewerName);
    }
}
