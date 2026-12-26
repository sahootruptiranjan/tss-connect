<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.math.BigDecimal, dao.*, model.*, util.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Admin Dashboard – TSS Connect");
    Admin admin = (Admin) session.getAttribute("adminUser");
    String activeTab = ValidationUtil.trim(request.getParameter("tab"));
    if (activeTab.isEmpty()) activeTab = "overview";
    String studentSearch = ValidationUtil.trim(request.getParameter("studentSearch"));
    String taskStatusFilter = ValidationUtil.trim(request.getParameter("taskStatus"));

    StudentDAO studentDAO = new StudentDAO();
    TaskDAO taskDAO = new TaskDAO();
    CategoryDAO categoryDAO = new CategoryDAO();
    TransactionDAO txnDAO = new TransactionDAO();
    ReportDAO reportDAO = new ReportDAO();
    ReviewDAO reviewDAO = new ReviewDAO();

    Map<String, Integer> stats = Collections.emptyMap();
    BigDecimal totalVolume = BigDecimal.ZERO;
    List<Student> students = Collections.emptyList();
    List<Task> tasks = Collections.emptyList();
    List<Category> categories = Collections.emptyList();
    List<Transaction> transactions = Collections.emptyList();
    List<Report> reports = Collections.emptyList();
    List<Review> reviews = Collections.emptyList();
    String loadErr = null;

    try {
        stats = taskDAO.getPlatformStats();
        totalVolume = txnDAO.getTotalVolume();
        students = studentDAO.findAll(studentSearch);
        tasks = taskDAO.findAllAdmin(taskStatusFilter, null);
        categories = categoryDAO.findAll();
        transactions = txnDAO.findAllAdmin(50);
        reports = reportDAO.findAll();
        reviews = reviewDAO.findAllAdmin();
    } catch (Exception ex) {
        loadErr = ex.getMessage();
    }
%>
<%@ include file="includes/header.jsp" %>

<main id="mainContent" class="py-4">
    <div class="container-fluid px-3 px-lg-4" style="max-width: 1360px;">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <span class="badge text-bg-dark mb-1"><i class="fa-solid fa-shield-halved me-1"></i>Administrator Console</span>
                <h1 class="h3 fw-bold mb-0">TSS Connect Platform Management</h1>
                <p class="text-muted small mb-0">Signed in as <%= ValidationUtil.escapeHtml(admin.getFullName()) %> (<%= ValidationUtil.escapeHtml(admin.getEmail()) %>)</p>
            </div>
            <div class="d-flex gap-2">
                <a href="<%= ctx %>/index.jsp" class="btn btn-tss-outline btn-sm">View Site</a>
                <a href="<%= ctx %>/logout" class="btn btn-outline-danger btn-sm">Sign Out</a>
            </div>
        </div>

        <% if (loadErr != null) { %>
            <div class="alert alert-warning rounded-3">Database error: <%= ValidationUtil.escapeHtml(loadErr) %></div>
        <% } %>

        <!-- Admin KPIs -->
        <div class="row g-3 mb-4">
            <div class="col-6 col-md-4 col-xl-2">
                <div class="tss-stat-card flex-column gap-1">
                    <span class="tss-stat-label">Registered Students</span>
                    <span class="tss-stat-value"><%= stats.getOrDefault("totalStudents", 0) %></span>
                </div>
            </div>
            <div class="col-6 col-md-4 col-xl-2">
                <div class="tss-stat-card flex-column gap-1">
                    <span class="tss-stat-label">Service Requests</span>
                    <span class="tss-stat-value"><%= stats.getOrDefault("totalRequests", 0) %></span>
                </div>
            </div>
            <div class="col-6 col-md-4 col-xl-2">
                <div class="tss-stat-card flex-column gap-1">
                    <span class="tss-stat-label">Active Tasks</span>
                    <span class="tss-stat-value text-primary"><%= stats.getOrDefault("activeTasks", 0) %></span>
                </div>
            </div>
            <div class="col-6 col-md-4 col-xl-2">
                <div class="tss-stat-card flex-column gap-1">
                    <span class="tss-stat-label">Completed Tasks</span>
                    <span class="tss-stat-value text-success"><%= stats.getOrDefault("completedTasks", 0) %></span>
                </div>
            </div>
            <div class="col-6 col-md-4 col-xl-2">
                <div class="tss-stat-card flex-column gap-1">
                    <span class="tss-stat-label">Transactions (Demo)</span>
                    <span class="tss-stat-value"><%= stats.getOrDefault("totalTransactions", 0) %></span>
                    <span class="small text-muted">&#8377;<%= totalVolume.stripTrailingZeros().toPlainString() %> vol</span>
                </div>
            </div>
            <div class="col-6 col-md-4 col-xl-2">
                <div class="tss-stat-card flex-column gap-1">
                    <span class="tss-stat-label">Open Reports</span>
                    <span class="tss-stat-value text-danger"><%= stats.getOrDefault("openReports", 0) %></span>
                </div>
            </div>
        </div>

        <!-- Navigation Tabs -->
        <ul class="nav nav-pills gap-1 mb-4 flex-wrap" role="tablist">
            <li class="nav-item"><a class="nav-link <%= "overview".equals(activeTab) ? "active" : "" %>" href="<%= ctx %>/admin-dashboard.jsp?tab=overview">Overview</a></li>
            <li class="nav-item"><a class="nav-link <%= "students".equals(activeTab) ? "active" : "" %>" href="<%= ctx %>/admin-dashboard.jsp?tab=students">Students (<%= students.size() %>)</a></li>
            <li class="nav-item"><a class="nav-link <%= "tasks".equals(activeTab) ? "active" : "" %>" href="<%= ctx %>/admin-dashboard.jsp?tab=tasks">Tasks (<%= tasks.size() %>)</a></li>
            <li class="nav-item"><a class="nav-link <%= "reports".equals(activeTab) ? "active" : "" %>" href="<%= ctx %>/admin-dashboard.jsp?tab=reports">Reports (<%= reports.size() %>)</a></li>
            <li class="nav-item"><a class="nav-link <%= "transactions".equals(activeTab) ? "active" : "" %>" href="<%= ctx %>/admin-dashboard.jsp?tab=transactions">Transactions</a></li>
            <li class="nav-item"><a class="nav-link <%= "reviews".equals(activeTab) ? "active" : "" %>" href="<%= ctx %>/admin-dashboard.jsp?tab=reviews">Reviews (<%= reviews.size() %>)</a></li>
            <li class="nav-item"><a class="nav-link <%= "categories".equals(activeTab) ? "active" : "" %>" href="<%= ctx %>/admin-dashboard.jsp?tab=categories">Categories (<%= categories.size() %>)</a></li>
        </ul>

        <!-- TAB: OVERVIEW -->
        <% if ("overview".equals(activeTab)) { %>
        <div class="row g-4">
            <div class="col-lg-6">
                <div class="tss-card overflow-hidden">
                    <div class="p-3 border-bottom d-flex justify-content-between align-items-center">
                        <h2 class="h6 fw-bold mb-0">Recent Student Registrations</h2>
                        <a href="<%= ctx %>/admin-dashboard.jsp?tab=students" class="small fw-semibold">Manage all</a>
                    </div>
                    <div class="table-responsive">
                        <table class="table tss-table mb-0">
                            <thead><tr><th>Student</th><th>Department</th><th>Status</th></tr></thead>
                            <tbody>
                            <% for (int i = 0; i < Math.min(6, students.size()); i++) {
                                Student s = students.get(i); %>
                                <tr>
                                    <td>
                                        <div class="fw-semibold small"><%= ValidationUtil.escapeHtml(s.getFullName()) %></div>
                                        <div class="text-muted" style="font-size:.75rem;"><%= ValidationUtil.escapeHtml(s.getEmail()) %></div>
                                    </td>
                                    <td class="small"><%= ValidationUtil.escapeHtml(s.getDepartment()) %></td>
                                    <td><span class="tss-status <%= s.isActive() ? "status-completed" : "status-cancelled" %>"><%= s.isActive() ? "Active" : "Inactive" %></span></td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
            <div class="col-lg-6">
                <div class="tss-card overflow-hidden">
                    <div class="p-3 border-bottom d-flex justify-content-between align-items-center">
                        <h2 class="h6 fw-bold mb-0">Recent Platform Activity</h2>
                        <a href="<%= ctx %>/admin-dashboard.jsp?tab=tasks" class="small fw-semibold">View tasks</a>
                    </div>
                    <div class="table-responsive">
                        <table class="table tss-table mb-0">
                            <thead><tr><th>Task / Service</th><th>Budget</th><th>Status</th></tr></thead>
                            <tbody>
                            <% for (int i = 0; i < Math.min(6, tasks.size()); i++) {
                                Task t = tasks.get(i); %>
                                <tr>
                                    <td>
                                        <a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="fw-semibold small text-reset"><%= ValidationUtil.escapeHtml(t.getTitle()) %></a>
                                        <div class="text-muted" style="font-size:.75rem;">by <%= ValidationUtil.escapeHtml(t.getStudentName()) %></div>
                                    </td>
                                    <td class="small fw-bold">&#8377;<%= t.getBudget().stripTrailingZeros().toPlainString() %></td>
                                    <td><span class="tss-status <%= t.getStatusBadgeClass() %>"><%= t.getStatusLabel() %></span></td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
        <% } %>

        <!-- TAB: STUDENTS -->
        <% if ("students".equals(activeTab)) { %>
        <div class="tss-card p-3 mb-3">
            <form action="<%= ctx %>/admin-dashboard.jsp" method="GET" class="d-flex gap-2">
                <input type="hidden" name="tab" value="students">
                <input type="search" name="studentSearch" class="form-control" value="<%= ValidationUtil.escapeHtml(studentSearch) %>" placeholder="Search students by name, email, department, college, or skill...">
                <button type="submit" class="btn btn-tss-navy px-4">Search</button>
                <% if (!studentSearch.isEmpty()) { %>
                    <a href="<%= ctx %>/admin-dashboard.jsp?tab=students" class="btn btn-tss-outline">Clear</a>
                <% } %>
            </form>
        </div>
        <div class="tss-card overflow-hidden">
            <div class="table-responsive">
                <table class="table tss-table mb-0">
                    <thead><tr><th>Student</th><th>College / Dept</th><th>Rating</th><th>Status</th><th class="text-end">Actions</th></tr></thead>
                    <tbody>
                    <% for (Student s : students) { %>
                        <tr>
                            <td>
                                <div class="fw-semibold"><%= ValidationUtil.escapeHtml(s.getFullName()) %>
                                    <% if (s.isSample()) { %><span class="tss-demo-pill ms-1">Sample</span><% } %>
                                </div>
                                <div class="small text-muted"><%= ValidationUtil.escapeHtml(s.getEmail()) %> &bull; <%= ValidationUtil.escapeHtml(s.getPhone()) %></div>
                            </td>
                            <td class="small"><%= ValidationUtil.escapeHtml(s.getCollegeName()) %><div class="text-muted"><%= ValidationUtil.escapeHtml(s.getCourse()) %> (<%= ValidationUtil.escapeHtml(s.getDepartment()) %>)</div></td>
                            <td class="small"><i class="fa-solid fa-star text-warning"></i> <%= s.getAvgRating() %> (<%= s.getTotalReviews() %>)</td>
                            <td><span class="tss-status <%= s.isActive() ? "status-completed" : "status-cancelled" %>"><%= s.isActive() ? "Active" : "Deactivated" %></span></td>
                            <td class="text-end text-nowrap">
                                <button type="button" class="btn btn-light btn-sm border" data-bs-toggle="modal" data-bs-target="#editStudentModal"
                                        data-id="<%= s.getStudentId() %>"
                                        data-name="<%= ValidationUtil.escapeHtml(s.getFullName()) %>"
                                        data-phone="<%= ValidationUtil.escapeHtml(s.getPhone()) %>"
                                        data-college="<%= ValidationUtil.escapeHtml(s.getCollegeName()) %>"
                                        data-dept="<%= ValidationUtil.escapeHtml(s.getDepartment()) %>"
                                        data-course="<%= ValidationUtil.escapeHtml(s.getCourse()) %>"
                                        data-year="<%= ValidationUtil.escapeHtml(s.getYearOfStudy() != null ? s.getYearOfStudy() : "") %>"
                                        data-active="<%= s.isActive() %>">Edit</button>
                                <form action="<%= ctx %>/admin" method="POST" class="d-inline">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="toggle_student">
                                    <input type="hidden" name="studentId" value="<%= s.getStudentId() %>">
                                    <input type="hidden" name="active" value="<%= s.isActive() ? "0" : "1" %>">
                                    <button type="submit" class="btn btn-sm <%= s.isActive() ? "btn-outline-warning" : "btn-outline-success" %>">
                                        <%= s.isActive() ? "Deactivate" : "Activate" %>
                                    </button>
                                </form>
                                <form action="<%= ctx %>/admin" method="POST" class="d-inline" data-confirm="Permanently delete <%= ValidationUtil.escapeHtml(s.getFullName()) %> and associated records?">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="delete_student">
                                    <input type="hidden" name="studentId" value="<%= s.getStudentId() %>">
                                    <button type="submit" class="btn btn-outline-danger btn-sm">Delete</button>
                                </form>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </div>
        <% } %>

        <!-- TAB: TASKS -->
        <% if ("tasks".equals(activeTab)) { %>
        <div class="d-flex flex-wrap gap-2 mb-3">
            <% String[] statuses = {"", "OPEN", "PROPOSAL_RECEIVED", "ASSIGNED", "IN_PROGRESS", "COMPLETED", "CANCELLED"};
               for (String stOpt : statuses) { %>
                <a href="<%= ctx %>/admin-dashboard.jsp?tab=tasks<%= stOpt.isEmpty() ? "" : "&taskStatus=" + stOpt %>"
                   class="btn btn-sm <%= taskStatusFilter.equals(stOpt) ? "btn-tss-navy" : "btn-tss-outline" %>">
                    <%= stOpt.isEmpty() ? "All" : stOpt.replace("_", " ") %>
                </a>
            <% } %>
        </div>
        <div class="tss-card overflow-hidden">
            <div class="table-responsive">
                <table class="table tss-table mb-0">
                    <thead><tr><th>ID</th><th>Title &amp; Poster</th><th>Type</th><th>Budget</th><th>Status Control</th><th class="text-end">Action</th></tr></thead>
                    <tbody>
                    <% for (Task t : tasks) { %>
                        <tr>
                            <td class="small text-muted">#<%= t.getTaskId() %></td>
                            <td>
                                <a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="fw-semibold text-reset"><%= ValidationUtil.escapeHtml(t.getTitle()) %></a>
                                <div class="small text-muted"><%= ValidationUtil.escapeHtml(t.getStudentName()) %> &bull; <%= ValidationUtil.escapeHtml(t.getCategoryName()) %></div>
                            </td>
                            <td><span class="tss-demo-pill"><%= "SERVICE_OFFERING".equals(t.getTaskType()) ? "Service" : "Request" %></span></td>
                            <td class="fw-bold">&#8377;<%= t.getBudget().stripTrailingZeros().toPlainString() %></td>
                            <td>
                                <form action="<%= ctx %>/admin" method="POST" class="d-flex gap-1 align-items-center" data-no-spinner="true">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="update_task_status">
                                    <input type="hidden" name="taskId" value="<%= t.getTaskId() %>">
                                    <select name="status" class="form-select form-select-sm" style="min-height:34px;width:155px;" aria-label="Status for task <%= t.getTaskId() %>">
                                        <% for (String opt : new String[]{"OPEN","PROPOSAL_RECEIVED","ASSIGNED","IN_PROGRESS","COMPLETED","CANCELLED"}) { %>
                                            <option value="<%= opt %>" <%= opt.equals(t.getStatus()) ? "selected" : "" %>><%= opt %></option>
                                        <% } %>
                                    </select>
                                    <button type="submit" class="btn btn-light btn-sm border">Save</button>
                                </form>
                            </td>
                            <td class="text-end">
                                <form action="<%= ctx %>/admin" method="POST" class="d-inline" data-confirm="Delete task #<%= t.getTaskId() %>?">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="delete_task">
                                    <input type="hidden" name="taskId" value="<%= t.getTaskId() %>">
                                    <button type="submit" class="btn btn-outline-danger btn-sm">Delete</button>
                                </form>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </div>
        <% } %>

        <!-- TAB: REPORTS -->
        <% if ("reports".equals(activeTab)) { %>
        <div class="tss-card overflow-hidden">
            <% if (reports.isEmpty()) { %>
                <div class="p-4 text-center text-muted small">No issue reports submitted.</div>
            <% } else { %>
            <div class="table-responsive">
                <table class="table tss-table mb-0">
                    <thead><tr><th>Issue</th><th>Reporter</th><th>Target</th><th>Status</th><th>Moderation</th></tr></thead>
                    <tbody>
                    <% for (Report rep : reports) { %>
                        <tr>
                            <td>
                                <div class="fw-semibold small"><%= ValidationUtil.escapeHtml(rep.getReason()) %></div>
                                <div class="small text-muted"><%= ValidationUtil.escapeHtml(rep.getDescription()) %></div>
                            </td>
                            <td class="small"><%= ValidationUtil.escapeHtml(rep.getReporterName()) %></td>
                            <td class="small">
                                <% if (rep.getTaskId() != null) { %>
                                    <a href="<%= ctx %>/task-details.jsp?id=<%= rep.getTaskId() %>">Task #<%= rep.getTaskId() %></a>
                                <% } %>
                                <% if (rep.getReportedStudentName() != null) { %>
                                    <div class="text-muted"><%= ValidationUtil.escapeHtml(rep.getReportedStudentName()) %></div>
                                <% } %>
                            </td>
                            <td><span class="tss-status <%= "RESOLVED".equals(rep.getStatus()) ? "status-completed" : "DISMISSED".equals(rep.getStatus()) ? "status-cancelled" : "status-progress" %>"><%= rep.getStatus() %></span></td>
                            <td>
                                <form action="<%= ctx %>/admin" method="POST" class="d-flex flex-column gap-1" style="min-width:220px;" data-no-spinner="true">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="resolve_report">
                                    <input type="hidden" name="reportId" value="<%= rep.getReportId() %>">
                                    <input type="text" name="adminNotes" class="form-control form-control-sm" style="min-height:34px;" placeholder="Admin notes..." value="<%= ValidationUtil.escapeHtml(rep.getAdminNotes() != null ? rep.getAdminNotes() : "") %>">
                                    <div class="d-flex gap-1">
                                        <select name="status" class="form-select form-select-sm" style="min-height:32px;">
                                            <option value="OPEN" <%= "OPEN".equals(rep.getStatus()) ? "selected" : "" %>>OPEN</option>
                                            <option value="INVESTIGATING" <%= "INVESTIGATING".equals(rep.getStatus()) ? "selected" : "" %>>INVESTIGATING</option>
                                            <option value="RESOLVED" <%= "RESOLVED".equals(rep.getStatus()) ? "selected" : "" %>>RESOLVED</option>
                                            <option value="DISMISSED" <%= "DISMISSED".equals(rep.getStatus()) ? "selected" : "" %>>DISMISSED</option>
                                        </select>
                                        <button type="submit" class="btn btn-tss-primary btn-sm">Update</button>
                                    </div>
                                </form>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
            <% } %>
        </div>
        <% } %>

        <!-- TAB: TRANSACTIONS -->
        <% if ("transactions".equals(activeTab)) { %>
        <div class="tss-card overflow-hidden">
            <div class="p-3 border-bottom d-flex justify-content-between align-items-center">
                <h2 class="h6 fw-bold mb-0">Platform Wallet Ledger</h2>
                <span class="tss-demo-pill"><i class="fa-solid fa-flask"></i>Simulated Demo Transactions</span>
            </div>
            <div class="table-responsive">
                <table class="table tss-table mb-0">
                    <thead><tr><th>Ref ID</th><th>Description</th><th>Type</th><th>Participants</th><th class="text-end">Amount</th></tr></thead>
                    <tbody>
                    <% for (Transaction tr : transactions) { %>
                        <tr>
                            <td><code class="small"><%= ValidationUtil.escapeHtml(tr.getTxnRef()) %></code></td>
                            <td>
                                <div class="small fw-semibold"><%= ValidationUtil.escapeHtml(tr.getDescription()) %></div>
                                <div class="text-muted" style="font-size:.74rem;"><%= tr.getCreatedAt() %> <% if (tr.isSample()) { %>&bull; Sample<% } %></div>
                            </td>
                            <td><span class="tss-demo-pill"><%= tr.getTxnType() %></span></td>
                            <td class="small text-muted">
                                <%= tr.getPayerName() != null ? ValidationUtil.escapeHtml(tr.getPayerName()) : "System" %> &rarr;
                                <%= tr.getPayeeName() != null ? ValidationUtil.escapeHtml(tr.getPayeeName()) : "Wallet" %>
                            </td>
                            <td class="text-end fw-bold">&#8377;<%= tr.getAmount().stripTrailingZeros().toPlainString() %></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </div>
        <% } %>

        <!-- TAB: REVIEWS -->
        <% if ("reviews".equals(activeTab)) { %>
        <div class="tss-card overflow-hidden">
            <div class="table-responsive">
                <table class="table tss-table mb-0">
                    <thead><tr><th>Task</th><th>Reviewer &rarr; Reviewee</th><th>Rating</th><th>Comment</th><th class="text-end">Action</th></tr></thead>
                    <tbody>
                    <% for (Review rv : reviews) { %>
                        <tr>
                            <td class="small fw-semibold"><%= ValidationUtil.escapeHtml(rv.getTaskTitle()) %></td>
                            <td class="small"><%= ValidationUtil.escapeHtml(rv.getReviewerName()) %> &rarr; <strong><%= ValidationUtil.escapeHtml(rv.getRevieweeName()) %></strong></td>
                            <td class="tss-stars text-nowrap"><% for (int i = 0; i < rv.getRating(); i++) { %><i class="fa-solid fa-star"></i><% } %></td>
                            <td class="small text-muted"><%= ValidationUtil.escapeHtml(rv.getComment()) %></td>
                            <td class="text-end">
                                <form action="<%= ctx %>/admin" method="POST" data-confirm="Remove this review and recompute rating?">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="delete_review">
                                    <input type="hidden" name="reviewId" value="<%= rv.getReviewId() %>">
                                    <button type="submit" class="btn btn-outline-danger btn-sm">Remove</button>
                                </form>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </div>
        <% } %>

        <!-- TAB: CATEGORIES -->
        <% if ("categories".equals(activeTab)) { %>
        <div class="d-flex justify-content-end mb-3">
            <button type="button" class="btn btn-tss-primary btn-sm" data-bs-toggle="modal" data-bs-target="#categoryModal"
                    data-id="0" data-name="" data-desc="" data-icon="fa-solid fa-briefcase" data-color="#4F46E5" data-active="true">
                <i class="fa-solid fa-plus me-1"></i>Add Category
            </button>
        </div>
        <div class="tss-card overflow-hidden">
            <div class="table-responsive">
                <table class="table tss-table mb-0">
                    <thead><tr><th>Category</th><th>Description</th><th>Listings</th><th>Status</th><th class="text-end">Actions</th></tr></thead>
                    <tbody>
                    <% for (Category c : categories) { %>
                        <tr>
                            <td>
                                <div class="d-flex align-items-center gap-2">
                                    <span class="tss-cat-icon mb-0" style="width:36px;height:36px;font-size:.95rem;background:<%= ValidationUtil.escapeHtml(c.getColorAccent()) %>18;color:<%= ValidationUtil.escapeHtml(c.getColorAccent()) %>;">
                                        <i class="<%= ValidationUtil.escapeHtml(c.getIconClass()) %>"></i>
                                    </span>
                                    <strong class="small"><%= ValidationUtil.escapeHtml(c.getName()) %></strong>
                                </div>
                            </td>
                            <td class="small text-muted"><%= ValidationUtil.escapeHtml(c.getDescription()) %></td>
                            <td class="small fw-semibold"><%= c.getTaskCount() %></td>
                            <td><span class="tss-status <%= c.isActive() ? "status-completed" : "status-cancelled" %>"><%= c.isActive() ? "Active" : "Hidden" %></span></td>
                            <td class="text-end text-nowrap">
                                <button type="button" class="btn btn-light btn-sm border" data-bs-toggle="modal" data-bs-target="#categoryModal"
                                        data-id="<%= c.getCategoryId() %>"
                                        data-name="<%= ValidationUtil.escapeHtml(c.getName()) %>"
                                        data-desc="<%= ValidationUtil.escapeHtml(c.getDescription() != null ? c.getDescription() : "") %>"
                                        data-icon="<%= ValidationUtil.escapeHtml(c.getIconClass()) %>"
                                        data-color="<%= ValidationUtil.escapeHtml(c.getColorAccent()) %>"
                                        data-active="<%= c.isActive() %>">Edit</button>
                                <% if (c.getTaskCount() == 0) { %>
                                <form action="<%= ctx %>/admin" method="POST" class="d-inline" data-confirm="Delete unused category?">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="delete_category">
                                    <input type="hidden" name="categoryId" value="<%= c.getCategoryId() %>">
                                    <button type="submit" class="btn btn-outline-danger btn-sm">Delete</button>
                                </form>
                                <% } %>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </div>
        <% } %>
    </div>
</main>

<!-- Edit Student Modal -->
<div class="modal fade" id="editStudentModal" tabindex="-1" aria-labelledby="editStudentLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content rounded-4 border-0 shadow">
            <form action="<%= ctx %>/admin" method="POST">
                <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                <input type="hidden" name="action" value="edit_student">
                <input type="hidden" id="editStudentId" name="studentId">
                <div class="modal-header"><h2 class="modal-title h5 fw-bold" id="editStudentLabel">Edit Student Account</h2><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <div class="modal-body row g-3">
                    <div class="col-12"><label for="editStudentName" class="form-label">Full Name</label><input type="text" id="editStudentName" name="fullName" class="form-control" required></div>
                    <div class="col-md-6"><label for="editStudentPhone" class="form-label">Phone</label><input type="text" id="editStudentPhone" name="phone" class="form-control" required></div>
                    <div class="col-md-6"><label for="editStudentYear" class="form-label">Year</label><input type="text" id="editStudentYear" name="yearOfStudy" class="form-control"></div>
                    <div class="col-12"><label for="editStudentCollege" class="form-label">College</label><input type="text" id="editStudentCollege" name="collegeName" class="form-control" required></div>
                    <div class="col-md-6"><label for="editStudentDept" class="form-label">Department</label><input type="text" id="editStudentDept" name="department" class="form-control" required></div>
                    <div class="col-md-6"><label for="editStudentCourse" class="form-label">Course</label><input type="text" id="editStudentCourse" name="course" class="form-control" required></div>
                    <div class="col-12"><div class="form-check"><input class="form-check-input" type="checkbox" id="editStudentActive" name="isActive"><label class="form-check-label" for="editStudentActive">Account Active</label></div></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-tss-primary">Save Changes</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Add/Edit Category Modal -->
<div class="modal fade" id="categoryModal" tabindex="-1" aria-labelledby="categoryModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content rounded-4 border-0 shadow">
            <form action="<%= ctx %>/admin" method="POST">
                <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                <input type="hidden" name="action" value="save_category">
                <input type="hidden" id="catId" name="categoryId" value="0">
                <div class="modal-header"><h2 class="modal-title h5 fw-bold" id="categoryModalLabel">Service Category</h2><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <div class="modal-body row g-3">
                    <div class="col-12"><label for="catName" class="form-label">Category Name</label><input type="text" id="catName" name="name" class="form-control" required></div>
                    <div class="col-12"><label for="catDesc" class="form-label">Description</label><input type="text" id="catDesc" name="description" class="form-control"></div>
                    <div class="col-md-8"><label for="catIcon" class="form-label">Font Awesome Icon Class</label><input type="text" id="catIcon" name="iconClass" class="form-control" value="fa-solid fa-briefcase"></div>
                    <div class="col-md-4"><label for="catColor" class="form-label">Accent Color</label><input type="color" id="catColor" name="colorAccent" class="form-control form-control-color w-100" value="#4F46E5"></div>
                    <div class="col-12"><div class="form-check"><input class="form-check-input" type="checkbox" id="catActive" name="isActive" checked><label class="form-check-label" for="catActive">Visible in marketplace</label></div></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-tss-primary">Save Category</button>
                </div>
            </form>
        </div>
    </div>
</div>

<%@ include file="includes/footer.jsp" %>
