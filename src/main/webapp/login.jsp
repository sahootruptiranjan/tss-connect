<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    request.setAttribute("pageTitle", "Student Sign In – TSS Connect");
    if (session.getAttribute("studentUser") != null) {
        response.sendRedirect(request.getContextPath() + "/dashboard.jsp");
        return;
    }
%>
<%@ include file="includes/header.jsp" %>

<main id="mainContent" class="tss-auth-wrapper">
    <div class="tss-auth-card">
        <div class="text-center mb-4">
            <span class="tss-brand-mark mx-auto mb-3" style="width:46px;height:46px;font-size:1.2rem;" aria-hidden="true">
                <i class="fa-solid fa-graduation-cap"></i>
            </span>
            <h1 class="h3 fw-bold mb-1">Welcome Back</h1>
            <p class="text-muted small mb-0">Sign in to your TSS Connect student account.</p>
        </div>

        <form action="<%= ctx %>/login" method="POST">
            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">

            <div class="mb-3">
                <label for="email" class="form-label">Student Email</label>
                <input type="email" id="email" name="email" class="form-control" required
                       autocomplete="username" autocorrect="off" autocapitalize="none" spellcheck="false"
                       placeholder="you@college.edu" enterkeyhint="next">
                <div class="field-error">Please enter a valid email address.</div>
            </div>

            <div class="mb-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <label for="password" class="form-label mb-0">Password</label>
                    <button type="button" class="btn btn-link btn-sm p-0 text-decoration-none small"
                            data-bs-toggle="modal" data-bs-target="#forgotModal">Forgot password?</button>
                </div>
                <div class="input-group">
                    <input type="password" id="password" name="password" class="form-control" required
                           autocomplete="current-password" placeholder="Enter your password" enterkeyhint="done">
                    <button class="btn btn-outline-secondary" type="button" data-toggle-password="password" aria-pressed="false" aria-label="Show password">
                        <i class="fa-regular fa-eye"></i>
                    </button>
                </div>
            </div>

            <div class="form-check mb-4">
                <input class="form-check-input" type="checkbox" id="rememberMe" name="rememberMe">
                <label class="form-check-label small text-muted" for="rememberMe">Remember me for 7 days</label>
            </div>

            <button type="submit" class="btn btn-tss-primary w-100 py-2" data-loading-text="Signing in...">
                Sign In
            </button>
        </form>

        <div class="mt-4 p-3 rounded-3 bg-light border small">
            <div class="fw-semibold mb-1"><i class="fa-solid fa-flask text-primary me-1"></i>Demo Student Accounts</div>
            <div class="text-muted">Email: <code>aarav.sharma@campus.edu</code> or <code>kabir.mehta@campus.edu</code></div>
            <div class="text-muted">Password: <code>Student@123</code></div>
        </div>

        <p class="text-center small text-muted mt-4 mb-0">
            New to TSS Connect? <a href="<%= ctx %>/register.jsp" class="fw-semibold">Create an account</a>
        </p>
        <p class="text-center small mt-2 mb-0">
            <a href="<%= ctx %>/admin-login.jsp" class="text-muted"><i class="fa-solid fa-shield-halved me-1"></i>Administrator Sign In</a>
        </p>
    </div>
</main>

<!-- Forgot Password Modal -->
<div class="modal fade" id="forgotModal" tabindex="-1" aria-labelledby="forgotModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content rounded-4 border-0 shadow">
            <form action="<%= ctx %>/forgot-password" method="POST">
                <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                <div class="modal-header border-bottom-0 pb-0">
                    <h2 class="modal-title h5 fw-bold" id="forgotModalLabel">Reset Password</h2>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <p class="small text-muted">Enter your registered student email address. In this local academic setup, reset requests are logged for administrator assistance.</p>
                    <label for="resetEmail" class="form-label">Registered Email</label>
                    <input type="email" id="resetEmail" name="resetEmail" class="form-control" required placeholder="you@college.edu">
                </div>
                <div class="modal-footer border-top-0 pt-0">
                    <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-tss-primary">Request Reset</button>
                </div>
            </form>
        </div>
    </div>
</div>

<%@ include file="includes/footer.jsp" %>
