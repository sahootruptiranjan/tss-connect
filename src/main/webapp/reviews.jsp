<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, dao.*, model.*, util.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Ratings & Reviews – TSS Connect");
    Student me = (Student) session.getAttribute("studentUser");
    TaskDAO taskDAO = new TaskDAO();
    ReviewDAO reviewDAO = new ReviewDAO();

    List<Task> pendingReviewTasks = new ArrayList<>();
    List<Review> receivedReviews = Collections.emptyList();
    List<Review> givenReviews = Collections.emptyList();
    try {
        List<Task> completed = taskDAO.findCompletedForReview(me.getStudentId());
        for (Task t : completed) {
            if (!reviewDAO.hasReviewed(t.getTaskId(), me.getStudentId())) {
                pendingReviewTasks.add(t);
            }
        }
        receivedReviews = reviewDAO.findForReviewee(me.getStudentId());
        givenReviews = reviewDAO.findByReviewer(me.getStudentId());
    } catch (Exception ignored) {}
%>
<%@ include file="includes/header.jsp" %>

<div class="tss-app-shell">
    <%@ include file="includes/sidebar.jsp" %>

    <main id="mainContent" class="tss-app-main">
        <div class="mx-auto" style="max-width: 1000px;">
            <h1 class="h3 fw-bold mb-1">Ratings &amp; Reviews</h1>
            <p class="text-muted small mb-4">Rate completed collaborations to build trust across the student marketplace.</p>

            <!-- Completed tasks awaiting review -->
            <section class="mb-5">
                <h2 class="h5 fw-bold mb-3">Awaiting Your Review (<%= pendingReviewTasks.size() %>)</h2>
                <% if (pendingReviewTasks.isEmpty()) { %>
                    <div class="tss-card p-4 text-center text-muted small">
                        <i class="fa-regular fa-circle-check text-success fs-4 d-block mb-2"></i>
                        No pending reviews! Once a task is completed, you can leave feedback here.
                    </div>
                <% } else { %>
                    <div class="d-flex flex-column gap-3">
                        <% for (Task t : pendingReviewTasks) {
                            String partnerName = (me.getStudentId() == t.getStudentId())
                                    ? t.getAssignedProviderName() : t.getStudentName(); %>
                        <div class="tss-card p-4">
                            <div class="mb-3">
                                <span class="tss-status status-completed mb-1">Completed Task</span>
                                <h3 class="h6 fw-bold mb-0"><%= ValidationUtil.escapeHtml(t.getTitle()) %></h3>
                                <div class="small text-muted">Reviewing: <strong><%= ValidationUtil.escapeHtml(partnerName != null ? partnerName : "Collaborator") %></strong></div>
                            </div>
                            <form action="<%= ctx %>/reviews" method="POST">
                                <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                <input type="hidden" name="taskId" value="<%= t.getTaskId() %>">
                                <div class="mb-2">
                                    <span class="form-label d-block">Star Rating</span>
                                    <div class="tss-star-picker" role="radiogroup" aria-label="Rating out of 5 stars">
                                        <% for (int s = 5; s >= 1; s--) { %>
                                            <input type="radio" id="star-<%= t.getTaskId() %>-<%= s %>" name="rating" value="<%= s %>" <%= s == 5 ? "checked" : "" %>>
                                            <label for="star-<%= t.getTaskId() %>-<%= s %>" title="<%= s %> stars"><i class="fa-solid fa-star"></i></label>
                                        <% } %>
                                    </div>
                                </div>
                                <div class="mb-3">
                                    <label for="comment-<%= t.getTaskId() %>" class="form-label">Written Feedback</label>
                                    <textarea id="comment-<%= t.getTaskId() %>" name="comment" class="form-control" rows="2" required minlength="8" maxlength="1000"
                                              placeholder="Share what went well during this collaboration..."></textarea>
                                </div>
                                <button type="submit" class="btn btn-tss-primary btn-sm px-4">Submit Review</button>
                            </form>
                        </div>
                        <% } %>
                    </div>
                <% } %>
            </section>

            <div class="row g-4">
                <div class="col-md-6">
                    <h2 class="h5 fw-bold mb-3">Reviews Received (<%= receivedReviews.size() %>)</h2>
                    <% if (receivedReviews.isEmpty()) { %>
                        <div class="tss-card p-4 text-muted small text-center">No reviews received yet.</div>
                    <% } else { %>
                        <div class="d-flex flex-column gap-3">
                            <% for (Review r : receivedReviews) { %>
                            <div class="tss-card p-3">
                                <div class="d-flex justify-content-between align-items-center mb-1">
                                    <strong class="small"><%= ValidationUtil.escapeHtml(r.getReviewerName()) %></strong>
                                    <span class="tss-stars"><% for (int i = 0; i < r.getRating(); i++) { %><i class="fa-solid fa-star"></i><% } %></span>
                                </div>
                                <p class="small text-muted mb-2"><%= ValidationUtil.escapeHtml(r.getComment()) %></p>
                                <div class="d-flex justify-content-between text-muted" style="font-size:.73rem;">
                                    <span><%= ValidationUtil.escapeHtml(r.getTaskTitle()) %></span>
                                    <% if (r.isSample()) { %><span>Sample</span><% } %>
                                </div>
                            </div>
                            <% } %>
                        </div>
                    <% } %>
                </div>

                <div class="col-md-6">
                    <h2 class="h5 fw-bold mb-3">Reviews You Wrote (<%= givenReviews.size() %>)</h2>
                    <% if (givenReviews.isEmpty()) { %>
                        <div class="tss-card p-4 text-muted small text-center">You haven't written any reviews yet.</div>
                    <% } else { %>
                        <div class="d-flex flex-column gap-3">
                            <% for (Review r : givenReviews) { %>
                            <div class="tss-card p-3">
                                <div class="d-flex justify-content-between align-items-center mb-1">
                                    <strong class="small">For <%= ValidationUtil.escapeHtml(r.getRevieweeName()) %></strong>
                                    <span class="tss-stars"><% for (int i = 0; i < r.getRating(); i++) { %><i class="fa-solid fa-star"></i><% } %></span>
                                </div>
                                <p class="small text-muted mb-2"><%= ValidationUtil.escapeHtml(r.getComment()) %></p>
                                <div class="text-muted" style="font-size:.73rem;"><%= ValidationUtil.escapeHtml(r.getTaskTitle()) %></div>
                            </div>
                            <% } %>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </main>
</div>

<%@ include file="includes/footer.jsp" %>
