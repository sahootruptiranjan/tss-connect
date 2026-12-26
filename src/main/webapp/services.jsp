<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.math.BigDecimal, dao.*, model.*, util.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Explore Student Services – TSS Connect");
    String q = ValidationUtil.trim(request.getParameter("q"));
    Integer catId = ValidationUtil.parseOptionalInt(request.getParameter("category"));
    BigDecimal maxBudget = ValidationUtil.parseBigDecimal(request.getParameter("maxBudget"));
    String sortBy = ValidationUtil.trim(request.getParameter("sort"));

    CategoryDAO catDAO = new CategoryDAO();
    TaskDAO taskDAO = new TaskDAO();
    List<Category> categories = Collections.emptyList();
    List<Task> services = Collections.emptyList();
    String loadError = null;
    try {
        categories = catDAO.findAllActive();
        services = taskDAO.search("SERVICE_OFFERING", q, catId, null, maxBudget, "OPEN", sortBy.isEmpty() ? "rating" : sortBy, 0);
    } catch (Exception ex) {
        loadError = ex.getMessage();
    }
%>
<%@ include file="includes/header.jsp" %>

<main id="mainContent" class="py-4 py-lg-5">
    <div class="container" style="max-width: 1280px;">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center mb-4 gap-3">
            <div>
                <h1 class="h2 fw-bold mb-1">Explore Student Services</h1>
                <p class="text-muted mb-0">Discover peer-offered tutoring, design, development, and academic support.</p>
            </div>
            <div class="d-flex gap-2">
                <a href="<%= ctx %>/browse-tasks.jsp" class="btn btn-tss-outline">Browse Open Tasks</a>
                <a href="<%= ctx %>/post-task.jsp?type=service" class="btn btn-tss-primary">
                    <i class="fa-solid fa-plus me-1"></i>Offer a Service
                </a>
            </div>
        </div>

        <search class="tss-card p-3 p-md-4 mb-4">
            <form action="<%= ctx %>/services.jsp" method="GET" class="row g-3 align-items-end">
                <div class="col-md-4">
                    <label for="svcQuery" class="form-label">Search keyword</label>
                    <input type="search" id="svcQuery" name="q" value="<%= ValidationUtil.escapeHtml(q) %>"
                           class="form-control" placeholder="Python, PPT, UI design, Java..."
                           autocorrect="off" autocapitalize="none" spellcheck="false">
                </div>
                <div class="col-md-3">
                    <label for="svcCat" class="form-label">Category</label>
                    <select id="svcCat" name="category" class="form-select">
                        <option value="">All Categories</option>
                        <% for (Category c : categories) { %>
                            <option value="<%= c.getCategoryId() %>" <%= (catId != null && catId == c.getCategoryId()) ? "selected" : "" %>>
                                <%= ValidationUtil.escapeHtml(c.getName()) %>
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-2">
                    <label for="svcBudget" class="form-label">Max Price (&#8377;)</label>
                    <input type="number" id="svcBudget" name="maxBudget" min="50" step="50"
                           value="<%= maxBudget != null ? maxBudget.stripTrailingZeros().toPlainString() : "" %>"
                           class="form-control" placeholder="e.g. 1000">
                </div>
                <div class="col-md-2">
                    <label for="svcSort" class="form-label">Sort by</label>
                    <select id="svcSort" name="sort" class="form-select">
                        <option value="rating" <%= "rating".equals(sortBy) ? "selected" : "" %>>Top Rated</option>
                        <option value="latest" <%= "latest".equals(sortBy) ? "selected" : "" %>>Latest</option>
                        <option value="budget_asc" <%= "budget_asc".equals(sortBy) ? "selected" : "" %>>Price: Low to High</option>
                        <option value="budget_desc" <%= "budget_desc".equals(sortBy) ? "selected" : "" %>>Price: High to Low</option>
                    </select>
                </div>
                <div class="col-md-1 d-grid">
                    <button type="submit" class="btn btn-tss-navy">Filter</button>
                </div>
            </form>
        </search>

        <% if (loadError != null) { %>
            <div class="alert alert-warning rounded-3">Database error: <%= ValidationUtil.escapeHtml(loadError) %></div>
        <% } %>

        <div class="d-flex justify-content-between align-items-center mb-3 small text-muted">
            <span>Showing <strong><%= services.size() %></strong> student service<%= services.size() == 1 ? "" : "s" %></span>
            <% if (!q.isEmpty() || catId != null || maxBudget != null) { %>
                <a href="<%= ctx %>/services.jsp" class="fw-semibold">Clear filters</a>
            <% } %>
        </div>

        <% if (services.isEmpty()) { %>
            <div class="tss-empty">
                <span class="tss-empty-icon"><i class="fa-solid fa-magnifying-glass"></i></span>
                <h2 class="h5 fw-bold">No matching services found</h2>
                <p class="text-muted mb-3">Try adjusting your search keywords or budget filter, or post a custom task request.</p>
                <a href="<%= ctx %>/post-task.jsp" class="btn btn-tss-primary">Post a Task Request</a>
            </div>
        <% } else { %>
            <div class="row g-4">
                <% for (Task svc : services) { %>
                <div class="col-md-6 col-lg-4">
                    <article class="tss-card tss-card-hover p-4 h-100 d-flex flex-column">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <span class="tss-demo-pill" style="color:<%= ValidationUtil.escapeHtml(svc.getCategoryColor()) %>;border-color:<%= ValidationUtil.escapeHtml(svc.getCategoryColor()) %>33;background:<%= ValidationUtil.escapeHtml(svc.getCategoryColor()) %>10;">
                                <i class="<%= ValidationUtil.escapeHtml(svc.getCategoryIcon()) %>"></i>
                                <%= ValidationUtil.escapeHtml(svc.getCategoryName()) %>
                            </span>
                            <% if (svc.isSample()) { %>
                                <span class="tss-demo-pill">Sample</span>
                            <% } %>
                        </div>
                        <h2 class="h5 fw-bold mb-2">
                            <a href="<%= ctx %>/task-details.jsp?id=<%= svc.getTaskId() %>" class="text-reset stretched-link"><%= ValidationUtil.escapeHtml(svc.getTitle()) %></a>
                        </h2>
                        <p class="small text-muted mb-3 flex-grow-1"><%= ValidationUtil.escapeHtml(svc.getDescription()) %></p>
                        <div class="mb-3">
                            <% String[] sk = svc.getSkillsArray();
                               for (int i = 0; i < Math.min(3, sk.length); i++) { %>
                                <span class="tss-skill-chip"><%= ValidationUtil.escapeHtml(sk[i]) %></span>
                            <% } %>
                        </div>
                        <div class="d-flex align-items-center justify-content-between pt-3 border-top">
                            <div class="d-flex align-items-center gap-2 overflow-hidden">
                                <span class="tss-avatar tss-avatar-sm">
                                    <% if (svc.getStudentImage() != null && !svc.getStudentImage().isEmpty()) { %>
                                        <img src="<%= ctx %>/uploads/<%= ValidationUtil.escapeHtml(svc.getStudentImage()) %>" alt="">
                                    <% } else { %>
                                        <%= ValidationUtil.escapeHtml(svc.getStudentInitials()) %>
                                    <% } %>
                                </span>
                                <div class="overflow-hidden">
                                    <div class="small fw-semibold text-truncate"><%= ValidationUtil.escapeHtml(svc.getStudentName()) %></div>
                                    <div class="text-muted" style="font-size:.75rem;">
                                        <i class="fa-solid fa-star text-warning"></i> <%= svc.getStudentRating() %> (<%= svc.getStudentReviewCount() %>)
                                    </div>
                                </div>
                            </div>
                            <div class="text-end">
                                <div class="text-muted" style="font-size:.7rem;">Price</div>
                                <div class="tss-price">&#8377;<%= svc.getBudget().stripTrailingZeros().toPlainString() %></div>
                            </div>
                        </div>
                    </article>
                </div>
                <% } %>
            </div>
        <% } %>
    </div>
</main>

<%@ include file="includes/footer.jsp" %>
