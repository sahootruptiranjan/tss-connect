<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.math.BigDecimal, dao.*, model.*, util.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Browse Tasks – TSS Connect");
    String q = ValidationUtil.trim(request.getParameter("q"));
    Integer catId = ValidationUtil.parseOptionalInt(request.getParameter("category"));
    BigDecimal minBudget = ValidationUtil.parseBigDecimal(request.getParameter("minBudget"));
    BigDecimal maxBudget = ValidationUtil.parseBigDecimal(request.getParameter("maxBudget"));
    String statusFilter = ValidationUtil.trim(request.getParameter("status"));
    String sortBy = ValidationUtil.trim(request.getParameter("sort"));

    CategoryDAO catDAO = new CategoryDAO();
    TaskDAO taskDAO = new TaskDAO();
    List<Category> categories = Collections.emptyList();
    List<Task> tasks = Collections.emptyList();
    String loadErr = null;
    try {
        categories = catDAO.findAllActive();
        tasks = taskDAO.search("REQUEST", q, catId, minBudget, maxBudget, statusFilter, sortBy.isEmpty() ? "latest" : sortBy, 0);
    } catch (Exception ex) {
        loadErr = ex.getMessage();
    }
%>
<%@ include file="includes/header.jsp" %>

<main id="mainContent" class="py-4 py-lg-5">
    <div class="container" style="max-width: 1280px;">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h1 class="h2 fw-bold mb-1">Browse Available Tasks</h1>
                <p class="text-muted mb-0">Find student task requests matching your skills and submit a competitive proposal.</p>
            </div>
            <a href="<%= ctx %>/post-task.jsp" class="btn btn-tss-primary">
                <i class="fa-solid fa-plus me-1"></i>Post a Task
            </a>
        </div>

        <search class="tss-card p-3 p-md-4 mb-4">
            <form action="<%= ctx %>/browse-tasks.jsp" method="GET" class="row g-3 align-items-end">
                <div class="col-md-3">
                    <label for="tkQ" class="form-label">Search tasks</label>
                    <input type="search" id="tkQ" name="q" value="<%= ValidationUtil.escapeHtml(q) %>" class="form-control" placeholder="Keyword or skill...">
                </div>
                <div class="col-md-2">
                    <label for="tkCat" class="form-label">Category</label>
                    <select id="tkCat" name="category" class="form-select">
                        <option value="">All Categories</option>
                        <% for (Category c : categories) { %>
                            <option value="<%= c.getCategoryId() %>" <%= (catId != null && catId == c.getCategoryId()) ? "selected" : "" %>>
                                <%= ValidationUtil.escapeHtml(c.getName()) %>
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="col-6 col-md-2">
                    <label for="tkMin" class="form-label">Min &#8377;</label>
                    <input type="number" id="tkMin" name="minBudget" value="<%= minBudget != null ? minBudget.stripTrailingZeros().toPlainString() : "" %>" class="form-control" min="0" placeholder="0">
                </div>
                <div class="col-6 col-md-2">
                    <label for="tkMax" class="form-label">Max &#8377;</label>
                    <input type="number" id="tkMax" name="maxBudget" value="<%= maxBudget != null ? maxBudget.stripTrailingZeros().toPlainString() : "" %>" class="form-control" min="50" placeholder="5000">
                </div>
                <div class="col-6 col-md-2">
                    <label for="tkSort" class="form-label">Sort by</label>
                    <select id="tkSort" name="sort" class="form-select">
                        <option value="latest" <%= "latest".equals(sortBy) ? "selected" : "" %>>Latest First</option>
                        <option value="budget_desc" <%= "budget_desc".equals(sortBy) ? "selected" : "" %>>Highest Budget</option>
                        <option value="budget_asc" <%= "budget_asc".equals(sortBy) ? "selected" : "" %>>Lowest Budget</option>
                        <option value="deadline" <%= "deadline".equals(sortBy) ? "selected" : "" %>>Soonest Deadline</option>
                    </select>
                </div>
                <div class="col-6 col-md-1 d-grid">
                    <button type="submit" class="btn btn-tss-navy">Apply</button>
                </div>
            </form>
        </search>

        <% if (loadErr != null) { %>
            <div class="alert alert-warning rounded-3">Database error: <%= ValidationUtil.escapeHtml(loadErr) %></div>
        <% } %>

        <div class="d-flex justify-content-between align-items-center mb-3 small text-muted">
            <span>Found <strong><%= tasks.size() %></strong> task<%= tasks.size() == 1 ? "" : "s" %></span>
            <div class="d-flex gap-2">
                <a href="<%= ctx %>/browse-tasks.jsp?status=OPEN" class="badge rounded-pill text-decoration-none <%= "OPEN".equals(statusFilter) ? "text-bg-primary" : "text-bg-light border text-dark" %>">Open Only</a>
                <a href="<%= ctx %>/browse-tasks.jsp" class="badge rounded-pill text-decoration-none <%= statusFilter.isEmpty() ? "text-bg-primary" : "text-bg-light border text-dark" %>">All Statuses</a>
            </div>
        </div>

        <% if (tasks.isEmpty()) { %>
            <div class="tss-empty">
                <span class="tss-empty-icon"><i class="fa-regular fa-folder-open"></i></span>
                <h2 class="h5 fw-bold">No tasks match your filters</h2>
                <p class="text-muted mb-3">Reset filters to view all requests or post a new task.</p>
                <a href="<%= ctx %>/browse-tasks.jsp" class="btn btn-tss-outline">Reset Filters</a>
            </div>
        <% } else { %>
            <div class="d-flex flex-column gap-3">
                <% for (Task t : tasks) { %>
                <article class="tss-card tss-card-hover p-4">
                    <div class="row g-3 align-items-center">
                        <div class="col-lg-9">
                            <div class="d-flex flex-wrap align-items-center gap-2 mb-2">
                                <span class="tss-status <%= t.getStatusBadgeClass() %>"><%= t.getStatusLabel() %></span>
                                <span class="tss-demo-pill" style="color:<%= ValidationUtil.escapeHtml(t.getCategoryColor()) %>;">
                                    <i class="<%= ValidationUtil.escapeHtml(t.getCategoryIcon()) %>"></i>
                                    <%= ValidationUtil.escapeHtml(t.getCategoryName()) %>
                                </span>
                                <% if (t.isSample()) { %>
                                    <span class="tss-demo-pill">Sample</span>
                                <% } %>
                                <span class="small text-muted ms-auto ms-sm-0">
                                    <i class="fa-regular fa-calendar me-1"></i>Deadline: <%= t.getDeadline() %>
                                </span>
                            </div>
                            <h2 class="h5 fw-bold mb-2">
                                <a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="text-reset"><%= ValidationUtil.escapeHtml(t.getTitle()) %></a>
                            </h2>
                            <p class="small text-muted mb-2"><%= ValidationUtil.escapeHtml(t.getDescription()) %></p>
                            <div class="d-flex flex-wrap align-items-center gap-2">
                                <% for (String sk : t.getSkillsArray()) { %>
                                    <span class="tss-skill-chip"><%= ValidationUtil.escapeHtml(sk) %></span>
                                <% } %>
                                <span class="small text-muted ms-sm-2">
                                    <i class="fa-regular fa-user me-1"></i><%= ValidationUtil.escapeHtml(t.getStudentName()) %> &bull;
                                    <i class="fa-regular fa-paper-plane ms-2 me-1"></i><%= t.getProposalCount() %> offer<%= t.getProposalCount() == 1 ? "" : "s" %>
                                </span>
                            </div>
                        </div>
                        <div class="col-lg-3 text-lg-end border-top border-lg-0 pt-3 pt-lg-0">
                            <div class="small text-muted">Budget</div>
                            <div class="tss-price fs-4 mb-2">&#8377;<%= t.getBudget().stripTrailingZeros().toPlainString() %></div>
                            <a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="btn <%= ("OPEN".equals(t.getStatus()) || "PROPOSAL_RECEIVED".equals(t.getStatus())) ? "btn-tss-primary" : "btn-tss-outline" %> btn-sm px-3">
                                <%= ("OPEN".equals(t.getStatus()) || "PROPOSAL_RECEIVED".equals(t.getStatus())) ? "View &amp; Apply" : "View Details" %>
                            </a>
                        </div>
                    </div>
                </article>
                <% } %>
            </div>
        <% } %>
    </div>
</main>

<%@ include file="includes/footer.jsp" %>
