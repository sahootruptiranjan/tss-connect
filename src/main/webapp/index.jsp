<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, dao.*, model.*, util.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "TSS Connect – Your Skills. Your Opportunities. Your Community.");
    CategoryDAO catDAO = new CategoryDAO();
    TaskDAO taskDAO = new TaskDAO();
    StudentDAO studentDAO = new StudentDAO();

    List<Category> categories = Collections.emptyList();
    List<Task> featuredServices = Collections.emptyList();
    List<Student> topProviders = Collections.emptyList();
    Map<String, Integer> stats = Collections.emptyMap();
    boolean dbReady = true;
    String dbErrorMsg = null;

    try {
        categories = catDAO.findAllActive();
        featuredServices = taskDAO.search("SERVICE_OFFERING", null, null, null, null, null, "rating", 6);
        topProviders = studentDAO.findTopProviders(4);
        stats = taskDAO.getPlatformStats();
    } catch (Exception ex) {
        dbReady = false;
        dbErrorMsg = ex.getMessage();
    }
%>
<%@ include file="includes/header.jsp" %>

<main id="mainContent">
    <!-- Hero Section -->
    <section class="tss-hero">
        <div class="container" style="max-width: 1280px;">
            <div class="row align-items-center g-5">
                <div class="col-lg-7">
                    <span class="tss-hero-eyebrow">
                        <i class="fa-solid fa-sparkles" aria-hidden="true"></i>
                        Trusted Student-to-Student Service Marketplace
                    </span>
                    <h1 class="tss-hero-title">
                        Your Skills.<br>
                        <span class="accent">Your Opportunities.</span><br>
                        Your Community.
                    </h1>
                    <p class="tss-hero-subtitle">
                        TSS Connect helps university students offer their talents, request academic assistance, collaborate safely on real tasks, and earn through a transparent campus marketplace.
                    </p>

                    <search class="mb-4">
                        <form action="<%= ctx %>/services.jsp" method="GET" class="tss-search-shell">
                            <i class="fa-solid fa-magnifying-glass text-muted ms-2" aria-hidden="true"></i>
                            <label for="heroSearch" class="visually-hidden">Search student services</label>
                            <input type="search" id="heroSearch" name="q" placeholder="Try &ldquo;Python tutoring&rdquo;, &ldquo;PowerPoint&rdquo;, or &ldquo;Java project&rdquo;..."
                                   autocorrect="off" autocapitalize="none" spellcheck="false" enterkeyhint="search">
                            <button type="submit" class="btn btn-tss-primary px-4">Search</button>
                        </form>
                    </search>

                    <div class="d-flex flex-wrap gap-2 mb-4">
                        <a href="<%= ctx %>/register.jsp" class="btn btn-tss-navy px-4 py-2">
                            <i class="fa-solid fa-rocket me-2" aria-hidden="true"></i>Get Started
                        </a>
                        <a href="<%= ctx %>/services.jsp" class="btn btn-tss-outline px-4 py-2">
                            Explore Services <i class="fa-solid fa-arrow-right ms-2" aria-hidden="true"></i>
                        </a>
                    </div>

                    <div class="d-flex flex-wrap gap-4 pt-2 small text-muted">
                        <div><strong class="text-dark fs-6 d-block"><%= dbReady ? stats.getOrDefault("totalStudents", 0) : "—" %>+</strong>Verified Students</div>
                        <div><strong class="text-dark fs-6 d-block"><%= dbReady ? stats.getOrDefault("totalServices", 0) : "—" %>+</strong>Student Services</div>
                        <div><strong class="text-dark fs-6 d-block"><%= dbReady ? stats.getOrDefault("completedTasks", 0) : "—" %>+</strong>Tasks Completed</div>
                        <div><strong class="text-dark fs-6 d-block"><%= dbReady ? categories.size() : "9" %></strong>Service Categories</div>
                    </div>
                </div>

                <div class="col-lg-5">
                    <div class="tss-hero-panel">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <span class="fw-bold small text-uppercase text-muted" style="letter-spacing:.05em;">Live Marketplace Preview</span>
                            <span class="tss-status status-open"><i class="fa-solid fa-circle" style="font-size:.45rem;"></i>Active</span>
                        </div>
                        <% if (!featuredServices.isEmpty()) {
                            int previewCount = Math.min(3, featuredServices.size());
                            for (int i = 0; i < previewCount; i++) {
                                Task svc = featuredServices.get(i);
                        %>
                        <a href="<%= ctx %>/task-details.jsp?id=<%= svc.getTaskId() %>" class="d-flex align-items-center gap-3 p-3 rounded-3 border mb-2 text-decoration-none text-reset tss-card-hover bg-white">
                            <span class="tss-cat-icon mb-0 flex-shrink-0" style="width:42px;height:42px;background:<%= ValidationUtil.escapeHtml(svc.getCategoryColor()) %>18;color:<%= ValidationUtil.escapeHtml(svc.getCategoryColor()) %>;">
                                <i class="<%= ValidationUtil.escapeHtml(svc.getCategoryIcon()) %>" aria-hidden="true"></i>
                            </span>
                            <div class="flex-grow-1 overflow-hidden">
                                <div class="fw-semibold text-truncate small"><%= ValidationUtil.escapeHtml(svc.getTitle()) %></div>
                                <div class="text-muted" style="font-size:.76rem;">
                                    by <%= ValidationUtil.escapeHtml(svc.getStudentName()) %> &bull;
                                    <i class="fa-solid fa-star text-warning"></i> <%= svc.getStudentRating() %>
                                </div>
                            </div>
                            <span class="fw-bold small text-nowrap" style="color:var(--tss-navy);">&#8377;<%= svc.getBudget().stripTrailingZeros().toPlainString() %></span>
                        </a>
                        <% } } else { %>
                        <div class="p-4 text-center bg-light rounded-3 border border-dashed">
                            <i class="fa-solid fa-database text-muted fs-3 mb-2"></i>
                            <div class="fw-semibold small mb-1">Connect MySQL to load live listings</div>
                            <div class="text-muted" style="font-size:.78rem;">Import <code>tss_connect_database.sql</code> and set your credentials in <code>db.properties</code>.</div>
                        </div>
                        <% } %>
                        <div class="d-flex align-items-center justify-content-between pt-3 mt-2 border-top small text-muted">
                            <span><i class="fa-solid fa-shield-check text-success me-1"></i>Atomic Demo Wallet</span>
                            <span><i class="fa-solid fa-lock text-primary me-1"></i>PBKDF2 Secured</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <% if (!dbReady) { %>
    <section class="container my-4" style="max-width: 1280px;">
        <div class="alert alert-warning border-warning-subtle rounded-4 shadow-sm d-flex align-items-start gap-3">
            <i class="fa-solid fa-triangle-exclamation fs-4 mt-1"></i>
            <div>
                <h2 class="h6 fw-bold mb-1">Database Connection Not Configured Yet</h2>
                <p class="mb-1 small">TSS Connect loads real data from MySQL 8.0 (<code>tss_connect_db</code>). Update <code>src/main/resources/db.properties</code> with your MySQL password and run <code>tss_connect_database.sql</code>, then redeploy.</p>
                <div class="small text-muted">Details: <%= ValidationUtil.escapeHtml(dbErrorMsg) %></div>
            </div>
        </div>
    </section>
    <% } %>

    <!-- Popular Service Categories -->
    <section class="py-5">
        <div class="container" style="max-width: 1280px;">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-4 gap-2">
                <div>
                    <h2 class="tss-section-title mb-1">Popular Service Categories</h2>
                    <p class="text-muted mb-0">Find peer specialists across technical, creative, and academic disciplines.</p>
                </div>
                <a href="<%= ctx %>/services.jsp" class="fw-semibold small">View all services <i class="fa-solid fa-arrow-right ms-1"></i></a>
            </div>
            <div class="row g-3">
                <% if (!categories.isEmpty()) {
                    for (Category cat : categories) { %>
                <div class="col-6 col-md-4 col-lg-3">
                    <a href="<%= ctx %>/services.jsp?category=<%= cat.getCategoryId() %>" class="tss-card tss-card-hover tss-cat-card">
                        <span class="tss-cat-icon" style="background:<%= ValidationUtil.escapeHtml(cat.getColorAccent()) %>18;color:<%= ValidationUtil.escapeHtml(cat.getColorAccent()) %>;">
                            <i class="<%= ValidationUtil.escapeHtml(cat.getIconClass()) %>" aria-hidden="true"></i>
                        </span>
                        <h3 class="h6 fw-bold mb-1"><%= ValidationUtil.escapeHtml(cat.getName()) %></h3>
                        <p class="small text-muted mb-2 flex-grow-1"><%= ValidationUtil.escapeHtml(cat.getDescription()) %></p>
                        <span class="small fw-semibold" style="color:var(--tss-primary);"><%= cat.getTaskCount() %> listings &rarr;</span>
                    </a>
                </div>
                <% } } else { %>
                <div class="col-12"><div class="tss-empty"><p class="mb-0 text-muted">Categories will load automatically once MySQL is connected.</p></div></div>
                <% } %>
            </div>
        </div>
    </section>

    <!-- How It Works -->
    <section class="py-5 bg-white border-top border-bottom">
        <div class="container" style="max-width: 1280px;">
            <div class="text-center mb-5">
                <h2 class="tss-section-title mb-2">How TSS Connect Works</h2>
                <p class="text-muted mx-auto" style="max-width: 580px;">A clear, end-to-end task workflow designed for student trust, accountability, and fair collaboration.</p>
            </div>
            <div class="row g-4">
                <div class="col-md-6 col-lg-3">
                    <div class="p-4 rounded-4 h-100" style="background: var(--tss-bg);">
                        <span class="badge rounded-pill text-bg-primary mb-3 px-3 py-2">Step 1</span>
                        <h3 class="h6 fw-bold">Post a Task or Service</h3>
                        <p class="small text-muted mb-0">Describe what you need help with, set your budget and deadline, or publish your own student skill offering.</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="p-4 rounded-4 h-100" style="background: var(--tss-bg);">
                        <span class="badge rounded-pill text-bg-primary mb-3 px-3 py-2">Step 2</span>
                        <h3 class="h6 fw-bold">Review Proposals</h3>
                        <p class="small text-muted mb-0">Talented peers submit competitive proposals with bid amounts, timelines, and cover notes.</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="p-4 rounded-4 h-100" style="background: var(--tss-bg);">
                        <span class="badge rounded-pill text-bg-primary mb-3 px-3 py-2">Step 3</span>
                        <h3 class="h6 fw-bold">Collaborate &amp; Deliver</h3>
                        <p class="small text-muted mb-0">Accept one proposal, track status from Assigned to In Progress, and message directly inside the platform.</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="p-4 rounded-4 h-100" style="background: var(--tss-bg);">
                        <span class="badge rounded-pill text-bg-success mb-3 px-3 py-2">Step 4</span>
                        <h3 class="h6 fw-bold">Confirm, Pay &amp; Review</h3>
                        <p class="small text-muted mb-0">Confirm completion to release atomic demo wallet payment and leave verified 5-star feedback.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Featured Services -->
    <section class="py-5">
        <div class="container" style="max-width: 1280px;">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-4 gap-2">
                <div>
                    <h2 class="tss-section-title mb-1">Featured Student Services</h2>
                    <p class="text-muted mb-0">Popular skill offerings ready to help you excel this semester.</p>
                </div>
                <a href="<%= ctx %>/browse-tasks.jsp" class="fw-semibold small">Browse open task requests <i class="fa-solid fa-arrow-right ms-1"></i></a>
            </div>
            <div class="row g-4">
                <% for (Task svc : featuredServices) { %>
                <div class="col-md-6 col-lg-4">
                    <article class="tss-card tss-card-hover p-4 h-100 d-flex flex-column">
                        <div class="d-flex justify-content-between align-items-start gap-2 mb-3">
                            <span class="tss-demo-pill" style="color:<%= ValidationUtil.escapeHtml(svc.getCategoryColor()) %>;border-color:<%= ValidationUtil.escapeHtml(svc.getCategoryColor()) %>33;background:<%= ValidationUtil.escapeHtml(svc.getCategoryColor()) %>10;">
                                <i class="<%= ValidationUtil.escapeHtml(svc.getCategoryIcon()) %>"></i>
                                <%= ValidationUtil.escapeHtml(svc.getCategoryName()) %>
                            </span>
                            <% if (svc.isSample()) { %>
                                <span class="tss-demo-pill" title="Demonstration seed listing">Sample</span>
                            <% } %>
                        </div>
                        <h3 class="h5 fw-bold mb-2">
                            <a href="<%= ctx %>/task-details.jsp?id=<%= svc.getTaskId() %>" class="text-reset stretched-link"><%= ValidationUtil.escapeHtml(svc.getTitle()) %></a>
                        </h3>
                        <p class="small text-muted mb-3 flex-grow-1"><%= ValidationUtil.escapeHtml(svc.getDescription()) %></p>
                        <div class="d-flex align-items-center justify-content-between pt-3 border-top mt-auto">
                            <div class="d-flex align-items-center gap-2 overflow-hidden">
                                <span class="tss-avatar tss-avatar-sm">
                                    <%= ValidationUtil.escapeHtml(svc.getStudentInitials()) %>
                                </span>
                                <div class="overflow-hidden">
                                    <div class="small fw-semibold text-truncate"><%= ValidationUtil.escapeHtml(svc.getStudentName()) %></div>
                                    <div style="font-size:.75rem;" class="text-muted">
                                        <i class="fa-solid fa-star text-warning"></i> <%= svc.getStudentRating() %> (<%= svc.getStudentReviewCount() %>)
                                    </div>
                                </div>
                            </div>
                            <div class="text-end">
                                <div class="text-muted" style="font-size:.7rem;">Starting at</div>
                                <div class="tss-price">&#8377;<%= svc.getBudget().stripTrailingZeros().toPlainString() %></div>
                            </div>
                        </div>
                    </article>
                </div>
                <% } %>
            </div>
        </div>
    </section>

    <!-- Top-Rated Providers -->
    <section class="py-5 bg-white border-top">
        <div class="container" style="max-width: 1280px;">
            <div class="mb-4">
                <h2 class="tss-section-title mb-1">Top-Rated Student Providers</h2>
                <p class="text-muted mb-0">Learn from and collaborate with high-performing peers across campuses.</p>
            </div>
            <div class="row g-4">
                <% for (Student p : topProviders) { %>
                <div class="col-md-6 col-lg-3">
                    <div class="tss-card tss-card-hover p-4 text-center h-100 d-flex flex-column">
                        <span class="tss-avatar tss-avatar-lg mx-auto mb-3">
                            <% if (p.getProfileImage() != null && !p.getProfileImage().isEmpty()) { %>
                                <img src="<%= ctx %>/uploads/<%= ValidationUtil.escapeHtml(p.getProfileImage()) %>" alt="">
                            <% } else { %>
                                <%= ValidationUtil.escapeHtml(p.getInitials()) %>
                            <% } %>
                        </span>
                        <h3 class="h6 fw-bold mb-0"><%= ValidationUtil.escapeHtml(p.getFullName()) %></h3>
                        <div class="small text-muted mb-2"><%= ValidationUtil.escapeHtml(p.getCourse()) %></div>
                        <div class="mb-3">
                            <span class="tss-stars"><i class="fa-solid fa-star"></i></span>
                            <strong class="small"><%= p.getAvgRating() %></strong>
                            <span class="small text-muted">(<%= p.getTotalReviews() %> reviews)</span>
                        </div>
                        <div class="mb-3 flex-grow-1">
                            <% String[] sk = p.getSkillsArray();
                               for (int i = 0; i < Math.min(3, sk.length); i++) { %>
                                <span class="tss-skill-chip"><%= ValidationUtil.escapeHtml(sk[i]) %></span>
                            <% } %>
                        </div>
                        <div class="small text-muted pt-2 border-top">
                            <i class="fa-solid fa-circle-check text-success me-1"></i><%= p.getCompletedTasks() %> completed tasks
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        </div>
    </section>

    <!-- Benefits CTA -->
    <section class="py-5">
        <div class="container" style="max-width: 1280px;">
            <div class="p-4 p-lg-5 rounded-4 text-white" style="background: linear-gradient(135deg, #0F172A 0%, #312E81 100%);">
                <div class="row align-items-center g-4">
                    <div class="col-lg-8">
                        <h2 class="text-white fw-bold mb-2">Ready to Turn Your Skills Into Opportunities?</h2>
                        <p class="mb-0 text-white-50">Join TSS Connect free today. New student accounts receive &#8377;1,000 in simulated demo wallet credits to test posting tasks, accepting proposals, and tracking earnings.</p>
                    </div>
                    <div class="col-lg-4 text-lg-end">
                        <a href="<%= ctx %>/register.jsp" class="btn btn-light fw-bold px-4 py-2 me-2">Get Started</a>
                        <a href="<%= ctx %>/about.jsp" class="btn btn-outline-light px-4 py-2">Learn More</a>
                    </div>
                </div>
            </div>
        </div>
    </section>
</main>

<%@ include file="includes/footer.jsp" %>
