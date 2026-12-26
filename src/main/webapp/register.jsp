<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    request.setAttribute("pageTitle", "Student Registration – TSS Connect");
    if (session.getAttribute("studentUser") != null) {
        response.sendRedirect(request.getContextPath() + "/dashboard.jsp");
        return;
    }
%>
<%@ include file="includes/header.jsp" %>

<main id="mainContent" class="tss-auth-wrapper">
    <div class="tss-auth-card tss-auth-card-wide">
        <div class="text-center mb-4">
            <h1 class="h3 fw-bold mb-1">Create Your Student Account</h1>
            <p class="text-muted small mb-0">Join TSS Connect and receive <strong>&#8377;1,000 demo wallet credits</strong> to explore tasks right away.</p>
        </div>

        <form action="<%= ctx %>/register" method="POST" enctype="multipart/form-data">
            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">

            <div class="row g-3">
                <div class="col-md-6">
                    <label for="fullName" class="form-label">Full Name <span class="text-danger">*</span></label>
                    <input type="text" id="fullName" name="fullName" class="form-control" required minlength="2" maxlength="100"
                           autocomplete="name" placeholder="e.g., Meera Krishnan" data-error-msg="Enter your full name (at least 2 characters).">
                    <div class="field-error">Please enter your full name.</div>
                </div>
                <div class="col-md-6">
                    <label for="email" class="form-label">Student Email <span class="text-danger">*</span></label>
                    <input type="email" id="email" name="email" class="form-control" required maxlength="150"
                           autocomplete="email" autocorrect="off" autocapitalize="none" spellcheck="false"
                           placeholder="you@college.edu" data-error-msg="Enter a valid email address.">
                    <div class="field-error">Please enter a valid email address.</div>
                </div>
                <div class="col-md-6">
                    <label for="phone" class="form-label">Phone Number <span class="text-danger">*</span></label>
                    <input type="tel" id="phone" name="phone" class="form-control" required minlength="8" maxlength="20"
                           autocomplete="tel" placeholder="+91 98765 43210" data-error-msg="Enter a valid phone number.">
                    <div class="field-error">Please enter a valid phone number.</div>
                </div>
                <div class="col-md-6">
                    <label for="collegeName" class="form-label">College / University <span class="text-danger">*</span></label>
                    <input type="text" id="collegeName" name="collegeName" class="form-control" required maxlength="160"
                           autocomplete="organization" placeholder="e.g., National Institute of Technology">
                    <div class="field-error">College name is required.</div>
                </div>
                <div class="col-md-4">
                    <label for="department" class="form-label">Department <span class="text-danger">*</span></label>
                    <input type="text" id="department" name="department" class="form-control" required maxlength="100"
                           placeholder="e.g., Computer Science">
                    <div class="field-error">Department is required.</div>
                </div>
                <div class="col-md-4">
                    <label for="course" class="form-label">Course <span class="text-danger">*</span></label>
                    <input type="text" id="course" name="course" class="form-control" required maxlength="100"
                           placeholder="e.g., B.Tech CSE">
                    <div class="field-error">Course is required.</div>
                </div>
                <div class="col-md-4">
                    <label for="yearOfStudy" class="form-label">Year of Study</label>
                    <select id="yearOfStudy" name="yearOfStudy" class="form-select">
                        <option value="1st Year">1st Year</option>
                        <option value="2nd Year">2nd Year</option>
                        <option value="3rd Year" selected>3rd Year</option>
                        <option value="4th Year">4th Year</option>
                        <option value="Postgraduate">Postgraduate</option>
                    </select>
                </div>
                <div class="col-12">
                    <label for="skills" class="form-label">Key Skills <span class="text-muted fw-normal">(comma-separated, optional)</span></label>
                    <input type="text" id="skills" name="skills" class="form-control" maxlength="500"
                           placeholder="e.g., Java, Python, MySQL, PowerPoint, UI Design">
                </div>
                <div class="col-md-6">
                    <label for="password" class="form-label">Password <span class="text-danger">*</span></label>
                    <div class="input-group">
                        <input type="password" id="password" name="password" class="form-control" required minlength="8" maxlength="128"
                               autocomplete="new-password" aria-describedby="pwdHelp" placeholder="At least 8 characters">
                        <button class="btn btn-outline-secondary" type="button" data-toggle-password="password" aria-pressed="false" aria-label="Show password">
                            <i class="fa-regular fa-eye"></i>
                        </button>
                    </div>
                    <div id="pwdHelp" class="form-text small">Use 8 or more characters with letters and numbers.</div>
                </div>
                <div class="col-md-6">
                    <label for="confirmPassword" class="form-label">Confirm Password <span class="text-danger">*</span></label>
                    <div class="input-group">
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" required minlength="8" maxlength="128"
                               autocomplete="new-password" placeholder="Re-enter password">
                        <button class="btn btn-outline-secondary" type="button" data-toggle-password="confirmPassword" aria-pressed="false" aria-label="Show confirm password">
                            <i class="fa-regular fa-eye"></i>
                        </button>
                    </div>
                    <div class="field-error">Passwords must match.</div>
                </div>
                <div class="col-12">
                    <label for="profileImage" class="form-label">Profile Picture <span class="text-muted fw-normal">(optional, PNG/JPG/WEBP, max 2 MB)</span></label>
                    <input type="file" id="profileImage" name="profileImage" class="form-control" accept=".png,.jpg,.jpeg,.webp,.gif">
                </div>
            </div>

            <button type="submit" class="btn btn-tss-primary w-100 py-2 mt-4" data-loading-text="Creating account...">
                Create Student Account
            </button>
        </form>

        <p class="text-center small text-muted mt-4 mb-0">
            Already have an account? <a href="<%= ctx %>/login.jsp" class="fw-semibold">Sign in here</a>
        </p>
    </div>
</main>

<%@ include file="includes/footer.jsp" %>
