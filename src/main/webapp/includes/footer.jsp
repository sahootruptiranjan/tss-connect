<%@ page pageEncoding="UTF-8" %>
<% String ftCtx = request.getContextPath(); %>
<footer class="tss-footer">
    <div class="container" style="max-width: 1280px;">
        <div class="row g-4 pb-4 border-bottom border-secondary border-opacity-25">
            <div class="col-lg-4">
                <div class="d-flex align-items-center gap-2 mb-3">
                    <span class="tss-brand-mark" aria-hidden="true"><i class="fa-solid fa-graduation-cap"></i></span>
                    <span class="font-display fw-bold fs-5 text-white">TSS Connect</span>
                </div>
                <p class="small text-secondary mb-3" style="max-width: 320px;">
                    Task &amp; Student Services Platform — a peer-to-peer academic marketplace where students share skills, collaborate on tasks, and grow together.
                </p>
                <span class="badge bg-white bg-opacity-10 text-light fw-normal px-2 py-1 small">
                    <i class="fa-solid fa-flask me-1"></i>Academic Demo Wallet Enabled
                </span>
            </div>
            <div class="col-6 col-lg-2">
                <h2 class="tss-footer-heading">Platform</h2>
                <ul class="list-unstyled d-flex flex-column gap-2 mb-0">
                    <li><a href="<%= ftCtx %>/index.jsp">Home</a></li>
                    <li><a href="<%= ftCtx %>/services.jsp">Explore Services</a></li>
                    <li><a href="<%= ftCtx %>/browse-tasks.jsp">Browse Tasks</a></li>
                    <li><a href="<%= ftCtx %>/about.jsp">About Us</a></li>
                </ul>
            </div>
            <div class="col-6 col-lg-3">
                <h2 class="tss-footer-heading">Students</h2>
                <ul class="list-unstyled d-flex flex-column gap-2 mb-0">
                    <li><a href="<%= ftCtx %>/register.jsp">Create Student Account</a></li>
                    <li><a href="<%= ftCtx %>/login.jsp">Student Sign In</a></li>
                    <li><a href="<%= ftCtx %>/post-task.jsp">Post a Task Request</a></li>
                    <li><a href="<%= ftCtx %>/my-tasks.jsp">Wallet &amp; Transactions</a></li>
                </ul>
            </div>
            <div class="col-lg-3">
                <h2 class="tss-footer-heading">Administration &amp; Tech</h2>
                <ul class="list-unstyled d-flex flex-column gap-2 mb-0">
                    <li><a href="<%= ftCtx %>/admin-login.jsp">Admin Console Login</a></li>
                    <li class="small text-secondary">Built with Java Servlets, JSP &amp; JDBC</li>
                    <li class="small text-secondary">MySQL 8.0 &bull; Apache GlassFish 5</li>
                    <li class="small text-secondary">NetBeans Compatible MVC Architecture</li>
                </ul>
            </div>
        </div>
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-center pt-3 gap-2 small text-secondary">
            <div>&copy; 2026 TSS Connect – Task &amp; Student Services Platform.</div>
            <div>Simulated internal wallet transactions are clearly marked as demo transactions (no real payments processed).</div>
        </div>
    </div>
</footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="<%= ftCtx %>/assets/js/tss-connect.js"></script>
</body>
</html>
