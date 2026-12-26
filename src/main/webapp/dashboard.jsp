<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, dao.*, model.*, util.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Student Dashboard – TSS Connect");
    Student me = (Student) session.getAttribute("studentUser");
    TaskDAO taskDAO = new TaskDAO();
    WalletDAO walletDAO = new WalletDAO();
    NotificationDAO notifDAO = new NotificationDAO();
    StudentDAO studentDAO = new StudentDAO();

    Map<String, Integer> myStats = Collections.emptyMap();
    Wallet myWallet = new Wallet();
    List<Notification> recentNotifs = Collections.emptyList();
    List<Task> recommended = Collections.emptyList();
    List<Task> myActive = Collections.emptyList();
    String dbErr = null;

    try {
        Student fresh = studentDAO.findById(me.getStudentId());
        if (fresh != null) {
            me = fresh;
            session.setAttribute("studentUser", fresh);
        }
        myStats = taskDAO.getStudentDashboardStats(me.getStudentId());
        myWallet = walletDAO.findByStudentId(me.getStudentId());
        recentNotifs = notifDAO.findRecent(me.getStudentId(), 6);
        recommended = taskDAO.search("SERVICE_OFFERING", null, null, null, null, "OPEN", "rating", 3);
        List<Task> posted = taskDAO.findByStudentPosted(me.getStudentId(), "REQUEST");
        List<Task> assigned = taskDAO.findAssignedToProvider(me.getStudentId());
        List<Task> combined = new ArrayList<>();
        for (Task t : posted) {
            if (!"COMPLETED".equals(t.getStatus()) && !"CANCELLED".equals(t.getStatus())) combined.add(t);
        }
        for (Task t : assigned) {
            if (!"COMPLETED".equals(t.getStatus()) && !"CANCELLED".equals(t.getStatus())) combined.add(t);
        }
        myActive = combined.size() > 4 ? combined.subList(0, 4) : combined;
    } catch (Exception ex) {
        dbErr = ex.getMessage();
    }
%>
<%@ include file="includes/header.jsp" %>

<div class="tss-app-shell">
    <%@ include file="includes/sidebar.jsp" %>

    <main id="mainContent" class="tss-app-main">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h1 class="h3 fw-bold mb-1">Welcome back, <%= ValidationUtil.escapeHtml(me.getFullName().split(" ")[0]) %></h1>
                <p class="text-muted small mb-0">
                    <%= ValidationUtil.escapeHtml(me.getCourse()) %> &bull; <%= ValidationUtil.escapeHtml(me.getCollegeName()) %>
                </p>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <a href="<%= ctx %>/browse-tasks.jsp" class="btn btn-tss-outline btn-sm px-3 py-2">
                    <i class="fa-solid fa-compass me-1"></i>Browse Tasks
                </a>
                <a href="<%= ctx %>/post-task.jsp" class="btn btn-tss-primary btn-sm px-3 py-2">
                    <i class="fa-solid fa-plus me-1"></i>Post a Task
                </a>
            </div>
        </div>

        <% if (dbErr != null) { %>
            <div class="alert alert-warning rounded-3 mb-4">Database error: <%= ValidationUtil.escapeHtml(dbErr) %></div>
        <% } %>

        <!-- KPI Summary Cards -->
        <div class="row g-3 mb-4">
            <div class="col-6 col-xl-2">
                <div class="tss-stat-card flex-column gap-2">
                    <span class="tss-stat-icon" style="background:var(--tss-info-soft);color:var(--tss-info);"><i class="fa-regular fa-clipboard"></i></span>
                    <div>
                        <div class="tss-stat-value"><%= myStats.getOrDefault("posted", 0) %></div>
                        <div class="tss-stat-label">Tasks Posted</div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-xl-2">
                <div class="tss-stat-card flex-column gap-2">
                    <span class="tss-stat-icon" style="background:var(--tss-warning-soft);color:var(--tss-warning);"><i class="fa-solid fa-spinner"></i></span>
                    <div>
                        <div class="tss-stat-value"><%= myStats.getOrDefault("active", 0) %></div>
                        <div class="tss-stat-label">Active Tasks</div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-xl-2">
                <div class="tss-stat-card flex-column gap-2">
                    <span class="tss-stat-icon" style="background:var(--tss-success-soft);color:var(--tss-success);"><i class="fa-solid fa-circle-check"></i></span>
                    <div>
                        <div class="tss-stat-value"><%= myStats.getOrDefault("completed", 0) %></div>
                        <div class="tss-stat-label">Completed</div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-xl-3">
                <div class="tss-stat-card">
                    <div>
                        <div class="tss-stat-label mb-1">Total Earnings <span class="tss-demo-pill ms-1">Demo</span></div>
                        <div class="tss-stat-value">&#8377;<%= myWallet.getTotalEarned().stripTrailingZeros().toPlainString() %></div>
                    </div>
                    <span class="tss-stat-icon" style="background:var(--tss-success-soft);color:var(--tss-success);"><i class="fa-solid fa-arrow-trend-up"></i></span>
                </div>
            </div>
            <div class="col-12 col-xl-3">
                <div class="tss-stat-card" style="background: linear-gradient(135deg, #0F172A 0%, #312E81 100%); border-color: transparent;">
                    <div>
                        <div class="tss-stat-label text-white-50 mb-1">Wallet Balance (Demo)</div>
                        <div class="tss-stat-value text-white">&#8377;<%= myWallet.getAvailableBalance().stripTrailingZeros().toPlainString() %></div>
                    </div>
                    <a href="<%= ctx %>/my-tasks.jsp#wallet" class="tss-stat-icon bg-white bg-opacity-10 text-white" aria-label="Manage wallet">
                        <i class="fa-solid fa-wallet"></i>
                    </a>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <!-- Active Tasks & Quick Profile -->
            <div class="col-lg-8">
                <div class="tss-card p-4 mb-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h2 class="h5 fw-bold mb-0">Active Tasks</h2>
                        <a href="<%= ctx %>/my-tasks.jsp" class="small fw-semibold">Manage all &rarr;</a>
                    </div>
                    <% if (myActive.isEmpty()) { %>
                        <div class="text-center py-4 bg-light rounded-3 border border-dashed">
                            <p class="small text-muted mb-2">No active tasks right now.</p>
                            <a href="<%= ctx %>/post-task.jsp" class="btn btn-tss-primary btn-sm">Post Your First Task</a>
                            <a href="<%= ctx %>/browse-tasks.jsp" class="btn btn-tss-outline btn-sm ms-1">Find Work</a>
                        </div>
                    <% } else { %>
                        <div class="d-flex flex-column gap-2">
                            <% for (Task t : myActive) { %>
                            <a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="p-3 border rounded-3 d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 text-decoration-none text-reset tss-card-hover bg-white">
                                <div class="overflow-hidden">
                                    <div class="fw-semibold text-truncate"><%= ValidationUtil.escapeHtml(t.getTitle()) %></div>
                                    <div class="small text-muted">
                                        <%= ValidationUtil.escapeHtml(t.getCategoryName()) %> &bull;
                                        Due <%= t.getDeadline() %> &bull;
                                        <%= t.getProposalCount() %> proposal<%= t.getProposalCount() == 1 ? "" : "s" %>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center gap-3 flex-shrink-0">
                                    <span class="tss-status <%= t.getStatusBadgeClass() %>"><%= t.getStatusLabel() %></span>
                                    <strong class="small">&#8377;<%= t.getBudget().stripTrailingZeros().toPlainString() %></strong>
                                </div>
                            </a>
                            <% } %>
                        </div>
                    <% } %>
                </div>

                <!-- Recommended Services -->
                <div class="tss-card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h2 class="h5 fw-bold mb-0">Recommended Student Services</h2>
                        <a href="<%= ctx %>/services.jsp" class="small fw-semibold">Explore all &rarr;</a>
                    </div>
                    <div class="row g-3">
                        <% for (Task svc : recommended) { %>
                        <div class="col-md-4">
                            <a href="<%= ctx %>/task-details.jsp?id=<%= svc.getTaskId() %>" class="d-flex flex-column p-3 border rounded-3 h-100 text-decoration-none text-reset tss-card-hover bg-white">
                                <span class="small fw-semibold mb-2" style="color:<%= ValidationUtil.escapeHtml(svc.getCategoryColor()) %>;">
                                    <i class="<%= ValidationUtil.escapeHtml(svc.getCategoryIcon()) %> me-1"></i><%= ValidationUtil.escapeHtml(svc.getCategoryName()) %>
                                </span>
                                <div class="fw-bold small mb-2 flex-grow-1"><%= ValidationUtil.escapeHtml(svc.getTitle()) %></div>
                                <div class="d-flex justify-content-between align-items-center small pt-2 border-top">
                                    <span class="text-muted"><i class="fa-solid fa-star text-warning"></i> <%= svc.getStudentRating() %></span>
                                    <strong>&#8377;<%= svc.getBudget().stripTrailingZeros().toPlainString() %></strong>
                                </div>
                            </a>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- Right Column: Profile Summary & Recent Activities -->
            <div class="col-lg-4">
                <div class="tss-card p-4 mb-4">
                    <div class="d-flex align-items-center gap-3 mb-3">
                        <span class="tss-avatar tss-avatar-lg">
                            <% if (me.getProfileImage() != null && !me.getProfileImage().isEmpty()) { %>
                                <img src="<%= ctx %>/uploads/<%= ValidationUtil.escapeHtml(me.getProfileImage()) %>" alt="">
                            <% } else { %>
                                <%= ValidationUtil.escapeHtml(me.getInitials()) %>
                            <% } %>
                        </span>
                        <div class="overflow-hidden">
                            <div class="fw-bold text-truncate"><%= ValidationUtil.escapeHtml(me.getFullName()) %></div>
                            <div class="small text-muted text-truncate"><%= ValidationUtil.escapeHtml(me.getDepartment()) %></div>
                            <div class="small">
                                <i class="fa-solid fa-star text-warning"></i> <strong><%= me.getAvgRating() %></strong>
                                <span class="text-muted">(<%= me.getTotalReviews() %>)</span>
                            </div>
                        </div>
                    </div>
                    <div class="d-grid gap-2">
                        <a href="<%= ctx %>/profile.jsp" class="btn btn-tss-outline btn-sm">Edit Profile &amp; Skills</a>
                        <a href="<%= ctx %>/post-task.jsp?type=service" class="btn btn-light btn-sm border">Offer a New Service</a>
                    </div>
                </div>

                <div class="tss-card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h2 class="h6 fw-bold mb-0">Recent Activity</h2>
                        <% if (!recentNotifs.isEmpty()) { %>
                        <form action="<%= ctx %>/messages" method="POST" data-no-spinner="true">
                            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                            <input type="hidden" name="action" value="mark_notifications_read">
                            <button type="submit" class="btn btn-link btn-sm p-0 text-decoration-none small">Mark read</button>
                        </form>
                        <% } %>
                    </div>
                    <% if (recentNotifs.isEmpty()) { %>
                        <p class="small text-muted mb-0">You're all caught up! Activity from proposals, messages, and completed tasks will appear here.</p>
                    <% } else { %>
                        <div class="d-flex flex-column gap-3">
                            <% for (Notification n : recentNotifs) { %>
                            <div class="d-flex gap-2 align-items-start pb-2 border-bottom">
                                <span class="mt-1" style="width:8px;height:8px;border-radius:99px;background:<%= n.isRead() ? "#CBD5E1" : "var(--tss-primary)" %>;flex-shrink:0;"></span>
                                <div class="small">
                                    <div class="fw-semibold"><%= ValidationUtil.escapeHtml(n.getTitle()) %></div>
                                    <div class="text-muted"><%= ValidationUtil.escapeHtml(n.getMessage()) %></div>
                                    <% if (n.getLinkUrl() != null && !n.getLinkUrl().isEmpty()) { %>
                                        <a href="<%= ctx %>/<%= ValidationUtil.escapeHtml(n.getLinkUrl()) %>" class="fw-semibold" style="font-size:.76rem;">View &rarr;</a>
                                    <% } %>
                                </div>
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
