<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.time.LocalDate, dao.CategoryDAO, model.Category, util.ValidationUtil" %>
<%
    String postType = "service".equalsIgnoreCase(request.getParameter("type")) ? "SERVICE_OFFERING" : "REQUEST";
    boolean isService = "SERVICE_OFFERING".equals(postType);
    request.setAttribute("pageTitle", (isService ? "Offer a Service" : "Post a Task") + " – TSS Connect");

    CategoryDAO catDAO = new CategoryDAO();
    List<Category> categories = Collections.emptyList();
    try {
        categories = catDAO.findAllActive();
    } catch (Exception ignored) {}
    String minDate = LocalDate.now().toString();
    String defaultDate = LocalDate.now().plusDays(7).toString();
%>
<%@ include file="includes/header.jsp" %>

<div class="tss-app-shell">
    <%@ include file="includes/sidebar.jsp" %>

    <main id="mainContent" class="tss-app-main">
        <div class="mx-auto" style="max-width: 820px;">
            <div class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 mb-4">
                <div>
                    <h1 class="h3 fw-bold mb-1"><%= isService ? "Offer a Student Service" : "Post a Task Request" %></h1>
                    <p class="text-muted small mb-0">
                        <%= isService
                                ? "Showcase your skills so other students can discover and hire you."
                                : "Describe the academic or creative help you need and receive peer proposals." %>
                    </p>
                </div>
                <div class="btn-group" role="group" aria-label="Listing type">
                    <a href="<%= ctx %>/post-task.jsp" class="btn btn-sm <%= !isService ? "btn-tss-navy" : "btn-tss-outline" %>">Task Request</a>
                    <a href="<%= ctx %>/post-task.jsp?type=service" class="btn btn-sm <%= isService ? "btn-tss-navy" : "btn-tss-outline" %>">Offer Service</a>
                </div>
            </div>

            <div class="tss-card p-4 p-lg-5">
                <form action="<%= ctx %>/tasks" method="POST" enctype="multipart/form-data">
                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                    <input type="hidden" name="action" value="create">
                    <input type="hidden" name="taskType" value="<%= postType %>">

                    <div class="row g-3">
                        <div class="col-12">
                            <label for="title" class="form-label"><%= isService ? "Service Title" : "Task Title" %> <span class="text-danger">*</span></label>
                            <input type="text" id="title" name="title" class="form-control" required minlength="5" maxlength="160"
                                   placeholder="<%= isService ? "e.g., Java Swing & JDBC Project Tutoring" : "e.g., Design 15-Slide Capstone Viva Presentation" %>">
                            <div class="field-error">Enter a clear title (at least 5 characters).</div>
                        </div>

                        <div class="col-md-6">
                            <label for="categoryId" class="form-label">Category <span class="text-danger">*</span></label>
                            <select id="categoryId" name="categoryId" class="form-select" required>
                                <option value="">Select a category...</option>
                                <% for (Category c : categories) { %>
                                    <option value="<%= c.getCategoryId() %>"><%= ValidationUtil.escapeHtml(c.getName()) %></option>
                                <% } %>
                            </select>
                            <div class="field-error">Please select a category.</div>
                        </div>

                        <div class="col-md-3">
                            <label for="budget" class="form-label"><%= isService ? "Starting Price (₹)" : "Budget (₹)" %> <span class="text-danger">*</span></label>
                            <input type="number" id="budget" name="budget" class="form-control" required min="50" max="100000" step="10" placeholder="500">
                            <div class="field-error">Between ₹50 and ₹1,00,000.</div>
                        </div>

                        <div class="col-md-3">
                            <label for="deadline" class="form-label"><%= isService ? "Available Until" : "Deadline" %> <span class="text-danger">*</span></label>
                            <input type="date" id="deadline" name="deadline" class="form-control" required min="<%= minDate %>" value="<%= defaultDate %>">
                        </div>

                        <div class="col-12">
                            <label for="description" class="form-label">Detailed Description <span class="text-danger">*</span></label>
                            <textarea id="description" name="description" class="form-control" rows="5" required minlength="20" maxlength="3000"
                                      placeholder="Explain deliverables, expectations, syllabus/topic scope, and preferred timeline..."></textarea>
                            <div class="field-error">Please enter at least 20 characters describing your <%= isService ? "service" : "task" %>.</div>
                        </div>

                        <div class="col-12">
                            <label for="requiredSkills" class="form-label">Required Skills <span class="text-muted fw-normal">(comma-separated)</span></label>
                            <input type="text" id="requiredSkills" name="requiredSkills" class="form-control" maxlength="300"
                                   placeholder="e.g., Python, Pandas, Data Visualization">
                        </div>

                        <div class="col-12">
                            <label for="attachment" class="form-label">Attachment <span class="text-muted fw-normal">(optional — PDF, DOC, PPT, ZIP, PNG/JPG, max 5 MB)</span></label>
                            <input type="file" id="attachment" name="attachment" class="form-control"
                                   accept=".pdf,.doc,.docx,.ppt,.pptx,.xls,.xlsx,.txt,.zip,.png,.jpg,.jpeg,.webp">
                        </div>
                    </div>

                    <div class="d-flex flex-wrap gap-2 justify-content-end mt-4 pt-3 border-top">
                        <a href="<%= ctx %>/dashboard.jsp" class="btn btn-tss-outline px-4">Cancel</a>
                        <button type="submit" class="btn btn-tss-primary px-4" data-loading-text="Publishing...">
                            <i class="fa-solid fa-paper-plane me-2"></i><%= isService ? "Publish Service" : "Submit Task" %>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </main>
</div>

<%@ include file="includes/footer.jsp" %>
