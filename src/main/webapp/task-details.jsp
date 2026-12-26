<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, dao.*, model.*, util.ValidationUtil" %>
<%
    int taskId = ValidationUtil.parseInt(request.getParameter("id"), 0);
    TaskDAO taskDAO = new TaskDAO();
    ProposalDAO proposalDAO = new ProposalDAO();
    ReviewDAO reviewDAO = new ReviewDAO();
    Student viewer = (session.getAttribute("studentUser") instanceof Student)
            ? (Student) session.getAttribute("studentUser") : null;

    Task task = null;
    List<Proposal> proposals = Collections.emptyList();
    boolean alreadyApplied = false;
    boolean alreadyReviewed = false;
    String loadErr = null;

    try {
        if (taskId > 0) {
            task = taskDAO.findById(taskId);
            if (task != null) {
                proposals = proposalDAO.findByTask(taskId);
                if (viewer != null) {
                    alreadyApplied = proposalDAO.hasAlreadyApplied(taskId, viewer.getStudentId());
                    alreadyReviewed = reviewDAO.hasReviewed(taskId, viewer.getStudentId());
                }
            }
        }
    } catch (Exception ex) {
        loadErr = ex.getMessage();
    }

    request.setAttribute("pageTitle", (task != null ? task.getTitle() : "Task Details") + " – TSS Connect");
    boolean isOwner = viewer != null && task != null && viewer.getStudentId() == task.getStudentId();
    boolean isProvider = viewer != null && task != null && task.getAssignedProviderId() != null
            && viewer.getStudentId() == task.getAssignedProviderId();
    boolean canApply = viewer != null && task != null && !isOwner && !alreadyApplied
            && ("OPEN".equals(task.getStatus()) || "PROPOSAL_RECEIVED".equals(task.getStatus()));
    boolean isServiceListing = task != null && "SERVICE_OFFERING".equals(task.getTaskType());
%>
<%@ include file="includes/header.jsp" %>

<main id="mainContent" class="py-4 py-lg-5">
    <div class="container" style="max-width: 1180px;">
        <div class="mb-3">
            <a href="<%= ctx %>/<%= isServiceListing ? "services.jsp" : "browse-tasks.jsp" %>" class="small fw-semibold text-muted">
                <i class="fa-solid fa-arrow-left me-1"></i>Back to <%= isServiceListing ? "Services" : "Tasks" %>
            </a>
        </div>

        <% if (loadErr != null) { %>
            <div class="alert alert-warning"><%= ValidationUtil.escapeHtml(loadErr) %></div>
        <% } else if (task == null) { %>
            <div class="tss-empty">
                <span class="tss-empty-icon"><i class="fa-regular fa-circle-question"></i></span>
                <h1 class="h5 fw-bold">Task not found</h1>
                <p class="text-muted mb-3">This task may have been removed or the link is invalid.</p>
                <a href="<%= ctx %>/browse-tasks.jsp" class="btn btn-tss-primary">Browse Tasks</a>
            </div>
        <% } else {
            String st = task.getStatus();
            int stepIdx = "OPEN".equals(st) ? 0
                    : "PROPOSAL_RECEIVED".equals(st) ? 1
                    : "ASSIGNED".equals(st) ? 2
                    : "IN_PROGRESS".equals(st) ? 3
                    : "COMPLETED".equals(st) ? 4 : -1;
        %>
        <div class="row g-4">
            <!-- Left Main Column -->
            <div class="col-lg-8">
                <div class="tss-card p-4 p-lg-5 mb-4">
                    <div class="d-flex flex-wrap align-items-center gap-2 mb-3">
                        <span class="tss-status <%= task.getStatusBadgeClass() %>"><%= task.getStatusLabel() %></span>
                        <span class="tss-demo-pill" style="color:<%= ValidationUtil.escapeHtml(task.getCategoryColor()) %>;">
                            <i class="<%= ValidationUtil.escapeHtml(task.getCategoryIcon()) %>"></i>
                            <%= ValidationUtil.escapeHtml(task.getCategoryName()) %>
                        </span>
                        <span class="tss-demo-pill"><%= isServiceListing ? "Service Offering" : "Task Request" %></span>
                        <% if (task.isSample()) { %>
                            <span class="tss-demo-pill">Sample Record</span>
                        <% } %>
                    </div>

                    <h1 class="h2 fw-bold mb-3"><%= ValidationUtil.escapeHtml(task.getTitle()) %></h1>

                    <% if (!isServiceListing && stepIdx >= 0) { %>
                    <div class="tss-stepper mb-4 pb-3 border-bottom" aria-label="Task workflow status">
                        <span class="tss-step <%= stepIdx > 0 ? "done" : "current" %>">1. Open</span>
                        <span class="tss-step <%= stepIdx > 1 ? "done" : stepIdx == 1 ? "current" : "" %>">2. Proposals</span>
                        <span class="tss-step <%= stepIdx > 2 ? "done" : stepIdx == 2 ? "current" : "" %>">3. Assigned</span>
                        <span class="tss-step <%= stepIdx > 3 ? "done" : stepIdx == 3 ? "current" : "" %>">4. In Progress</span>
                        <span class="tss-step <%= stepIdx == 4 ? "done" : "" %>">5. Completed</span>
                    </div>
                    <% } %>

                    <h2 class="h6 fw-bold text-uppercase text-muted mb-2" style="letter-spacing:.04em;">Description</h2>
                    <p class="mb-4" style="white-space: pre-line;"><%= ValidationUtil.escapeHtml(task.getDescription()) %></p>

                    <% if (task.getSkillsArray().length > 0) { %>
                        <h2 class="h6 fw-bold text-uppercase text-muted mb-2" style="letter-spacing:.04em;">Skills Required</h2>
                        <div class="mb-4">
                            <% for (String sk : task.getSkillsArray()) { %>
                                <span class="tss-skill-chip"><%= ValidationUtil.escapeHtml(sk) %></span>
                            <% } %>
                        </div>
                    <% } %>

                    <% if (task.getAttachmentPath() != null && !task.getAttachmentPath().isEmpty()) { %>
                        <div class="p-3 bg-light rounded-3 border d-flex align-items-center justify-content-between">
                            <div class="small"><i class="fa-solid fa-paperclip me-2 text-primary"></i><%= ValidationUtil.escapeHtml(task.getAttachmentName() != null ? task.getAttachmentName() : "Attached File") %></div>
                            <a href="<%= ctx %>/uploads/<%= ValidationUtil.escapeHtml(task.getAttachmentPath()) %>" class="btn btn-tss-outline btn-sm">Download</a>
                        </div>
                    <% } %>
                </div>

                <!-- Active Assignment Controls -->
                <% if (task.getAssignedProviderId() != null && (isOwner || isProvider)) { %>
                <div class="tss-card p-4 mb-4 border-primary-subtle" style="background: #F8FAFF;">
                    <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                        <div>
                            <div class="small fw-bold text-primary text-uppercase mb-1">Assigned Collaboration</div>
                            <div class="fw-bold">
                                Assigned to <%= ValidationUtil.escapeHtml(task.getAssignedProviderName()) %>
                                &bull; Agreed Demo Amount: &#8377;<%= task.getAgreedAmount().stripTrailingZeros().toPlainString() %>
                            </div>
                            <div class="small text-muted">
                                <% if ("COMPLETED".equals(st)) { %>
                                    Completed &amp; demo wallet payment processed atomically.
                                <% } else if (task.isProviderCompleted()) { %>
                                    Provider marked this task completed! Waiting for client confirmation to release demo payment.
                                <% } else if ("IN_PROGRESS".equals(st)) { %>
                                    Work is currently in progress.
                                <% } else { %>
                                    Proposal accepted — ready to start work.
                                <% } %>
                            </div>
                        </div>
                        <div class="d-flex flex-wrap gap-2">
                            <% if (isProvider && "ASSIGNED".equals(st)) { %>
                                <form action="<%= ctx %>/tasks" method="POST">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="start">
                                    <input type="hidden" name="taskId" value="<%= task.getTaskId() %>">
                                    <button type="submit" class="btn btn-tss-primary btn-sm">Start Working</button>
                                </form>
                            <% } %>
                            <% if (isProvider && ("ASSIGNED".equals(st) || "IN_PROGRESS".equals(st)) && !task.isProviderCompleted()) { %>
                                <form action="<%= ctx %>/tasks" method="POST">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="provider_complete">
                                    <input type="hidden" name="taskId" value="<%= task.getTaskId() %>">
                                    <button type="submit" class="btn btn-success btn-sm">Mark Completed</button>
                                </form>
                            <% } %>
                            <% if (isOwner && !"COMPLETED".equals(st) && !"CANCELLED".equals(st)) { %>
                                <form action="<%= ctx %>/wallet" method="POST"
                                      data-confirm="Confirm completion and release &#8377;<%= task.getAgreedAmount().stripTrailingZeros().toPlainString() %> (simulated demo transaction) to <%= ValidationUtil.escapeHtml(task.getAssignedProviderName()) %>?">
                                    <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                    <input type="hidden" name="action" value="confirm_pay">
                                    <input type="hidden" name="taskId" value="<%= task.getTaskId() %>">
                                    <button type="submit" class="btn btn-success btn-sm">
                                        <i class="fa-solid fa-check-double me-1"></i>Confirm &amp; Pay &#8377;<%= task.getAgreedAmount().stripTrailingZeros().toPlainString() %> (Demo)
                                    </button>
                                </form>
                            <% } %>
                            <% if ("COMPLETED".equals(st) && !alreadyReviewed) { %>
                                <a href="<%= ctx %>/reviews.jsp" class="btn btn-tss-primary btn-sm">
                                    <i class="fa-regular fa-star me-1"></i>Leave Review
                                </a>
                            <% } %>
                        </div>
                    </div>
                </div>
                <% } %>

                <!-- Submit Proposal Form -->
                <% if (canApply) { %>
                <div class="tss-card p-4 mb-4" id="applySection">
                    <h2 class="h5 fw-bold mb-1"><%= isServiceListing ? "Request / Hire This Service" : "Submit Your Proposal" %></h2>
                    <p class="small text-muted mb-3">Propose your price, delivery time, and why you're the right peer to help.</p>
                    <form action="<%= ctx %>/proposals" method="POST">
                        <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                        <input type="hidden" name="action" value="submit">
                        <input type="hidden" name="taskId" value="<%= task.getTaskId() %>">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label for="bidAmount" class="form-label">Your Offer Amount (&#8377;) <span class="text-danger">*</span></label>
                                <input type="number" id="bidAmount" name="bidAmount" class="form-control" required min="50" step="10"
                                       value="<%= task.getBudget().stripTrailingZeros().toPlainString() %>">
                            </div>
                            <div class="col-md-6">
                                <label for="deliveryDays" class="form-label">Estimated Delivery (Days) <span class="text-danger">*</span></label>
                                <input type="number" id="deliveryDays" name="deliveryDays" class="form-control" required min="1" max="90" value="3">
                            </div>
                            <div class="col-12">
                                <label for="coverLetter" class="form-label">Proposal Message <span class="text-danger">*</span></label>
                                <textarea id="coverLetter" name="coverLetter" class="form-control" rows="4" required minlength="15" maxlength="2000"
                                          placeholder="Share your relevant skills, approach, and any questions..."></textarea>
                            </div>
                        </div>
                        <button type="submit" class="btn btn-tss-primary mt-3 px-4" data-loading-text="Submitting...">
                            <i class="fa-solid fa-paper-plane me-2"></i>Submit Proposal
                        </button>
                    </form>
                </div>
                <% } else if (viewer == null && ("OPEN".equals(st) || "PROPOSAL_RECEIVED".equals(st))) { %>
                <div class="tss-card p-4 mb-4 text-center">
                    <h2 class="h6 fw-bold mb-1">Interested in this <%= isServiceListing ? "service" : "task" %>?</h2>
                    <p class="small text-muted mb-3">Sign in with your student account to submit a proposal or message the poster.</p>
                    <a href="<%= ctx %>/login.jsp" class="btn btn-tss-primary btn-sm px-4">Sign In to Apply</a>
                </div>
                <% } else if (alreadyApplied) { %>
                <div class="alert alert-info rounded-4 mb-4">
                    <i class="fa-solid fa-circle-info me-2"></i>You have already submitted a proposal on this listing.
                </div>
                <% } %>

                <!-- Proposals List -->
                <div class="tss-card p-4">
                    <h2 class="h5 fw-bold mb-3">Offers &amp; Proposals (<%= proposals.size() %>)</h2>
                    <% if (proposals.isEmpty()) { %>
                        <p class="small text-muted mb-0">No proposals submitted yet. Be the first to send an offer!</p>
                    <% } else { %>
                        <div class="d-flex flex-column gap-3">
                            <% for (Proposal p : proposals) {
                                boolean canSeeFull = isOwner || (viewer != null && viewer.getStudentId() == p.getStudentId());
                            %>
                            <div class="p-3 border rounded-3 <%= "ACCEPTED".equals(p.getStatus()) ? "border-success bg-success-subtle bg-opacity-25" : "bg-white" %>">
                                <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
                                    <div class="d-flex align-items-center gap-2">
                                        <span class="tss-avatar tss-avatar-sm"><%= ValidationUtil.escapeHtml(p.getStudentInitials()) %></span>
                                        <div>
                                            <div class="fw-bold small"><%= ValidationUtil.escapeHtml(p.getStudentName()) %></div>
                                            <div class="text-muted" style="font-size:.75rem;">
                                                <%= ValidationUtil.escapeHtml(p.getStudentDepartment()) %> &bull;
                                                <i class="fa-solid fa-star text-warning"></i> <%= p.getStudentRating() %>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="text-end">
                                        <div class="fw-bold">&#8377;<%= p.getBidAmount().stripTrailingZeros().toPlainString() %></div>
                                        <div class="text-muted" style="font-size:.75rem;">in <%= p.getDeliveryDays() %> day<%= p.getDeliveryDays() == 1 ? "" : "s" %></div>
                                    </div>
                                </div>
                                <p class="small text-muted mb-2"><%= ValidationUtil.escapeHtml(canSeeFull ? p.getCoverLetter() : "Proposal message visible to the task owner and bidder.") %></p>
                                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2">
                                    <span class="tss-status <%= "ACCEPTED".equals(p.getStatus()) ? "status-completed" : "REJECTED".equals(p.getStatus()) ? "status-cancelled" : "status-proposal" %>">
                                        <%= p.getStatus() %>
                                    </span>
                                    <% if (isOwner && "PENDING".equals(p.getStatus()) && ("OPEN".equals(st) || "PROPOSAL_RECEIVED".equals(st))) { %>
                                        <div class="d-flex gap-2">
                                            <a href="<%= ctx %>/messages.jsp?partner=<%= p.getStudentId() %>&task=<%= task.getTaskId() %>" class="btn btn-light btn-sm border">Message</a>
                                            <form action="<%= ctx %>/proposals" method="POST">
                                                <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                                <input type="hidden" name="action" value="reject">
                                                <input type="hidden" name="taskId" value="<%= task.getTaskId() %>">
                                                <input type="hidden" name="proposalId" value="<%= p.getProposalId() %>">
                                                <button type="submit" class="btn btn-outline-danger btn-sm">Decline</button>
                                            </form>
                                            <form action="<%= ctx %>/proposals" method="POST">
                                                <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                                <input type="hidden" name="action" value="accept">
                                                <input type="hidden" name="taskId" value="<%= task.getTaskId() %>">
                                                <input type="hidden" name="proposalId" value="<%= p.getProposalId() %>">
                                                <button type="submit" class="btn btn-tss-primary btn-sm">Accept &amp; Assign</button>
                                            </form>
                                        </div>
                                    <% } %>
                                </div>
                            </div>
                            <% } %>
                        </div>
                    <% } %>
                </div>
            </div>

            <!-- Right Sidebar Info Card -->
            <div class="col-lg-4">
                <div class="tss-card p-4 mb-4">
                    <div class="text-muted small mb-1"><%= isServiceListing ? "Starting Price" : "Estimated Budget" %></div>
                    <div class="display-6 fw-bold mb-3" style="color:var(--tss-navy);">&#8377;<%= task.getBudget().stripTrailingZeros().toPlainString() %></div>
                    <ul class="list-unstyled small d-flex flex-column gap-2 mb-4 pb-3 border-bottom">
                        <li class="d-flex justify-content-between"><span class="text-muted">Deadline</span><strong><%= task.getDeadline() %></strong></li>
                        <li class="d-flex justify-content-between"><span class="text-muted">Status</span><strong><%= task.getStatusLabel() %></strong></li>
                        <li class="d-flex justify-content-between"><span class="text-muted">Offers Received</span><strong><%= task.getProposalCount() %></strong></li>
                        <li class="d-flex justify-content-between"><span class="text-muted">Payment Mode</span><span class="tss-demo-pill">Demo Wallet</span></li>
                    </ul>

                    <div class="d-flex align-items-center gap-3 mb-3">
                        <span class="tss-avatar tss-avatar-lg">
                            <% if (task.getStudentImage() != null && !task.getStudentImage().isEmpty()) { %>
                                <img src="<%= ctx %>/uploads/<%= ValidationUtil.escapeHtml(task.getStudentImage()) %>" alt="">
                            <% } else { %>
                                <%= ValidationUtil.escapeHtml(task.getStudentInitials()) %>
                            <% } %>
                        </span>
                        <div>
                            <div class="small text-muted">Posted by</div>
                            <div class="fw-bold"><%= ValidationUtil.escapeHtml(task.getStudentName()) %></div>
                            <div class="small text-muted"><%= ValidationUtil.escapeHtml(task.getStudentCollege()) %></div>
                            <div class="small"><i class="fa-solid fa-star text-warning"></i> <strong><%= task.getStudentRating() %></strong> (<%= task.getStudentReviewCount() %>)</div>
                        </div>
                    </div>

                    <% if (viewer != null && !isOwner) { %>
                        <a href="<%= ctx %>/messages.jsp?partner=<%= task.getStudentId() %>&task=<%= task.getTaskId() %>" class="btn btn-tss-outline w-100 mb-2">
                            <i class="fa-regular fa-comment-dots me-1"></i>Message <%= ValidationUtil.escapeHtml(task.getStudentName().split(" ")[0]) %>
                        </a>
                        <button type="button" class="btn btn-light btn-sm border text-muted w-100" data-bs-toggle="modal" data-bs-target="#reportModal">
                            <i class="fa-regular fa-flag me-1"></i>Report Issue
                        </button>
                    <% } else if (isOwner && ("OPEN".equals(st) || "PROPOSAL_RECEIVED".equals(st))) { %>
                        <form action="<%= ctx %>/tasks" method="POST" data-confirm="Cancel this task?">
                            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                            <input type="hidden" name="action" value="cancel">
                            <input type="hidden" name="taskId" value="<%= task.getTaskId() %>">
                            <button type="submit" class="btn btn-outline-danger btn-sm w-100">Cancel Task</button>
                        </form>
                    <% } %>
                </div>
            </div>
        </div>

        <!-- Report Modal -->
        <% if (viewer != null && !isOwner) { %>
        <div class="modal fade" id="reportModal" tabindex="-1" aria-labelledby="reportModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content rounded-4 border-0 shadow">
                    <form action="<%= ctx %>/tasks" method="POST">
                        <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                        <input type="hidden" name="action" value="report">
                        <input type="hidden" name="taskId" value="<%= task.getTaskId() %>">
                        <input type="hidden" name="reportedStudentId" value="<%= task.getStudentId() %>">
                        <div class="modal-header border-bottom-0 pb-0">
                            <h2 class="modal-title h5 fw-bold" id="reportModalLabel">Report Issue</h2>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                        </div>
                        <div class="modal-body">
                            <div class="mb-3">
                                <label for="reportReason" class="form-label">Reason</label>
                                <select id="reportReason" name="reason" class="form-select" required>
                                    <option value="Inappropriate Content">Inappropriate Content</option>
                                    <option value="Academic Misconduct">Academic Integrity Concern</option>
                                    <option value="Spam or Duplicate">Spam or Duplicate Listing</option>
                                    <option value="Payment or Scope Dispute">Payment or Scope Dispute</option>
                                </select>
                            </div>
                            <label for="reportDesc" class="form-label">Details</label>
                            <textarea id="reportDesc" name="description" class="form-control" rows="3" required placeholder="Briefly explain the issue for administrators..."></textarea>
                        </div>
                        <div class="modal-footer border-top-0 pt-0">
                            <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancel</button>
                            <button type="submit" class="btn btn-danger">Submit Report</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
        <% } %>
        <% } %>
    </div>
</main>

<%@ include file="includes/footer.jsp" %>
