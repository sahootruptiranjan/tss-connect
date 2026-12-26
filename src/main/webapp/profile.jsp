<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, dao.*, model.*, util.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "My Profile – TSS Connect");
    Student me = (Student) session.getAttribute("studentUser");
    StudentDAO studentDAO = new StudentDAO();
    TaskDAO taskDAO = new TaskDAO();
    ReviewDAO reviewDAO = new ReviewDAO();

    List<Task> myServices = Collections.emptyList();
    List<Review> receivedReviews = Collections.emptyList();
    try {
        Student fresh = studentDAO.findById(me.getStudentId());
        if (fresh != null) {
            me = fresh;
            session.setAttribute("studentUser", fresh);
        }
        myServices = taskDAO.findByStudentPosted(me.getStudentId(), "SERVICE_OFFERING");
        receivedReviews = reviewDAO.findForReviewee(me.getStudentId());
    } catch (Exception ignored) {}
%>
<%@ include file="includes/header.jsp" %>

<div class="tss-app-shell">
    <%@ include file="includes/sidebar.jsp" %>

    <main id="mainContent" class="tss-app-main">
        <div class="mx-auto" style="max-width: 1020px;">
            <!-- Profile Header Banner -->
            <div class="tss-card p-4 mb-4">
                <div class="d-flex flex-column flex-sm-row align-items-sm-center gap-4">
                    <span class="tss-avatar tss-avatar-xl">
                        <% if (me.getProfileImage() != null && !me.getProfileImage().isEmpty()) { %>
                            <img src="<%= ctx %>/uploads/<%= ValidationUtil.escapeHtml(me.getProfileImage()) %>" alt="Profile picture of <%= ValidationUtil.escapeHtml(me.getFullName()) %>">
                        <% } else { %>
                            <%= ValidationUtil.escapeHtml(me.getInitials()) %>
                        <% } %>
                    </span>
                    <div class="flex-grow-1">
                        <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                            <h1 class="h3 fw-bold mb-0"><%= ValidationUtil.escapeHtml(me.getFullName()) %></h1>
                            <% if (me.isSample()) { %><span class="tss-demo-pill">Sample Account</span><% } %>
                        </div>
                        <div class="text-muted small mb-2">
                            <%= ValidationUtil.escapeHtml(me.getCourse()) %> &bull; <%= ValidationUtil.escapeHtml(me.getDepartment()) %> &bull; <%= ValidationUtil.escapeHtml(me.getCollegeName()) %>
                        </div>
                        <div class="d-flex flex-wrap gap-3 small">
                            <span><i class="fa-solid fa-star text-warning me-1"></i><strong><%= me.getAvgRating() %></strong> (<%= me.getTotalReviews() %> reviews)</span>
                            <span><i class="fa-solid fa-circle-check text-success me-1"></i><strong><%= me.getCompletedTasks() %></strong> completed tasks</span>
                            <span><i class="fa-solid fa-briefcase text-primary me-1"></i><strong><%= myServices.size() %></strong> services offered</span>
                        </div>
                    </div>
                </div>
                <% if (me.getSkillsArray().length > 0) { %>
                <div class="mt-3 pt-3 border-top">
                    <% for (String sk : me.getSkillsArray()) { %>
                        <span class="tss-skill-chip"><%= ValidationUtil.escapeHtml(sk) %></span>
                    <% } %>
                </div>
                <% } %>
            </div>

            <div class="row g-4">
                <!-- Edit Profile Form -->
                <div class="col-lg-7">
                    <div class="tss-card p-4 mb-4">
                        <h2 class="h5 fw-bold mb-3">Edit Profile Details</h2>
                        <form action="<%= ctx %>/profile" method="POST" enctype="multipart/form-data">
                            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                            <input type="hidden" name="action" value="update_profile">
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label for="pfName" class="form-label">Full Name</label>
                                    <input type="text" id="pfName" name="fullName" class="form-control" required value="<%= ValidationUtil.escapeHtml(me.getFullName()) %>">
                                </div>
                                <div class="col-md-6">
                                    <label for="pfPhone" class="form-label">Phone Number</label>
                                    <input type="tel" id="pfPhone" name="phone" class="form-control" required value="<%= ValidationUtil.escapeHtml(me.getPhone()) %>">
                                </div>
                                <div class="col-12">
                                    <label for="pfCollege" class="form-label">College / University</label>
                                    <input type="text" id="pfCollege" name="collegeName" class="form-control" required value="<%= ValidationUtil.escapeHtml(me.getCollegeName()) %>">
                                </div>
                                <div class="col-md-5">
                                    <label for="pfDept" class="form-label">Department</label>
                                    <input type="text" id="pfDept" name="department" class="form-control" required value="<%= ValidationUtil.escapeHtml(me.getDepartment()) %>">
                                </div>
                                <div class="col-md-4">
                                    <label for="pfCourse" class="form-label">Course</label>
                                    <input type="text" id="pfCourse" name="course" class="form-control" required value="<%= ValidationUtil.escapeHtml(me.getCourse()) %>">
                                </div>
                                <div class="col-md-3">
                                    <label for="pfYear" class="form-label">Year</label>
                                    <input type="text" id="pfYear" name="yearOfStudy" class="form-control" value="<%= ValidationUtil.escapeHtml(me.getYearOfStudy() != null ? me.getYearOfStudy() : "") %>">
                                </div>
                                <div class="col-12">
                                    <label for="pfSkills" class="form-label">Skills (comma-separated)</label>
                                    <input type="text" id="pfSkills" name="skills" class="form-control" value="<%= ValidationUtil.escapeHtml(me.getSkills() != null ? me.getSkills() : "") %>">
                                </div>
                                <div class="col-12">
                                    <label for="pfBio" class="form-label">Bio</label>
                                    <textarea id="pfBio" name="bio" class="form-control" rows="3" maxlength="1000"><%= ValidationUtil.escapeHtml(me.getBio() != null ? me.getBio() : "") %></textarea>
                                </div>
                                <div class="col-12">
                                    <label for="pfImage" class="form-label">Update Profile Picture <span class="text-muted fw-normal">(max 2 MB)</span></label>
                                    <input type="file" id="pfImage" name="profileImage" class="form-control" accept=".png,.jpg,.jpeg,.webp,.gif">
                                </div>
                            </div>
                            <button type="submit" class="btn btn-tss-primary mt-3 px-4">Save Changes</button>
                        </form>
                    </div>

                    <!-- Security / Password Change -->
                    <div class="tss-card p-4" id="security">
                        <h2 class="h5 fw-bold mb-3">Change Password</h2>
                        <form action="<%= ctx %>/profile" method="POST">
                            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                            <input type="hidden" name="action" value="change_password">
                            <div class="mb-3">
                                <label for="currentPassword" class="form-label">Current Password</label>
                                <input type="password" id="currentPassword" name="currentPassword" class="form-control" required autocomplete="current-password">
                            </div>
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label for="password" class="form-label">New Password</label>
                                    <input type="password" id="password" name="newPassword" class="form-control" required minlength="8" autocomplete="new-password">
                                </div>
                                <div class="col-md-6">
                                    <label for="confirmPassword" class="form-label">Confirm New Password</label>
                                    <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" required minlength="8" autocomplete="new-password">
                                </div>
                            </div>
                            <button type="submit" class="btn btn-tss-navy mt-3 px-4">Update Password</button>
                        </form>
                    </div>
                </div>

                <!-- Right Column: Services & Reviews -->
                <div class="col-lg-5">
                    <div class="tss-card p-4 mb-4">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h2 class="h6 fw-bold mb-0">Services Offered</h2>
                            <a href="<%= ctx %>/post-task.jsp?type=service" class="small fw-semibold">+ Add</a>
                        </div>
                        <% if (myServices.isEmpty()) { %>
                            <p class="small text-muted mb-0">You haven't published any services yet.</p>
                        <% } else { %>
                            <div class="d-flex flex-column gap-2">
                                <% for (Task s : myServices) { %>
                                    <a href="<%= ctx %>/task-details.jsp?id=<%= s.getTaskId() %>" class="p-3 border rounded-3 text-reset d-flex justify-content-between align-items-center">
                                        <div class="overflow-hidden me-2">
                                            <div class="fw-semibold small text-truncate"><%= ValidationUtil.escapeHtml(s.getTitle()) %></div>
                                            <div class="text-muted" style="font-size:.75rem;"><%= ValidationUtil.escapeHtml(s.getCategoryName()) %></div>
                                        </div>
                                        <strong class="small">&#8377;<%= s.getBudget().stripTrailingZeros().toPlainString() %></strong>
                                    </a>
                                <% } %>
                            </div>
                        <% } %>
                    </div>

                    <div class="tss-card p-4">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h2 class="h6 fw-bold mb-0">Reviews Received (<%= receivedReviews.size() %>)</h2>
                            <a href="<%= ctx %>/reviews.jsp" class="small fw-semibold">Manage</a>
                        </div>
                        <% if (receivedReviews.isEmpty()) { %>
                            <p class="small text-muted mb-0">Complete tasks to receive verified peer ratings and reviews.</p>
                        <% } else { %>
                            <div class="d-flex flex-column gap-3">
                                <% for (Review r : receivedReviews) { %>
                                <div class="pb-3 border-bottom">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <strong class="small"><%= ValidationUtil.escapeHtml(r.getReviewerName()) %></strong>
                                        <span class="tss-stars"><% for (int i = 0; i < r.getRating(); i++) { %><i class="fa-solid fa-star"></i><% } %></span>
                                    </div>
                                    <p class="small text-muted mb-1"><%= ValidationUtil.escapeHtml(r.getComment()) %></p>
                                    <div style="font-size:.72rem;" class="text-muted"><%= ValidationUtil.escapeHtml(r.getTaskTitle()) %></div>
                                </div>
                                <% } %>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<%@ include file="includes/footer.jsp" %>
