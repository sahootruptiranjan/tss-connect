<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    request.setAttribute("pageTitle", "Admin Sign In – TSS Connect");
    if (session.getAttribute("adminUser") != null) {
        response.sendRedirect(request.getContextPath() + "/admin-dashboard.jsp");
        return;
    }
%>
<%@ include file="includes/header.jsp" %>

<main id="mainContent" class="tss-auth-wrapper" style="background: linear-gradient(135deg, #F1F5F9 0%, #EEF2FF 100%);">
    <div class="tss-auth-card">
        <div class="text-center mb-4">
            <span class="tss-brand-mark mx-auto mb-3" style="width:48px;height:48px;font-size:1.25rem;background:var(--tss-navy);" aria-hidden="true">
                <i class="fa-solid fa-shield-halved"></i>
            </span>
            <h1 class="h3 fw-bold mb-1">Admin Console</h1>
            <p class="text-muted small mb-0">Authorized TSS Connect platform administrators only.</p>
        </div>

        <form action="<%= ctx %>/admin-login" method="POST">
            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">

            <div class="mb-3">
                <label for="adminEmail" class="form-label">Administrator Email</label>
                <input type="email" id="adminEmail" name="email" class="form-control" required
                       autocomplete="username" autocorrect="off" autocapitalize="none" spellcheck="false"
                       placeholder="admin@tssconnect.edu">
            </div>

            <div class="mb-4">
                <label for="adminPassword" class="form-label">Password</label>
                <div class="input-group">
                    <input type="password" id="adminPassword" name="password" class="form-control" required
                           autocomplete="current-password" placeholder="Enter admin password">
                    <button class="btn btn-outline-secondary" type="button" data-toggle-password="adminPassword" aria-pressed="false" aria-label="Show password">
                        <i class="fa-regular fa-eye"></i>
                    </button>
                </div>
            </div>

            <button type="submit" class="btn btn-tss-navy w-100 py-2" data-loading-text="Verifying...">
                <i class="fa-solid fa-lock me-2"></i>Sign In to Admin Panel
            </button>
        </form>

        <div class="mt-4 p-3 rounded-3 bg-light border small">
            <div class="fw-semibold mb-1"><i class="fa-solid fa-flask text-primary me-1"></i>Demo Admin Credentials</div>
            <div class="text-muted">Email: <code>admin@tssconnect.edu</code></div>
            <div class="text-muted">Password: <code>Admin@123</code></div>
        </div>

        <p class="text-center small mt-3 mb-0">
            <a href="<%= ctx %>/login.jsp" class="text-muted">&larr; Back to Student Login</a>
        </p>
    </div>
</main>

<%@ include file="includes/footer.jsp" %>
