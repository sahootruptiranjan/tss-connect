<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, dao.*, model.*, util.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "My Tasks & Wallet – TSS Connect");
    Student me = (Student) session.getAttribute("studentUser");
    TaskDAO taskDAO = new TaskDAO();
    ProposalDAO proposalDAO = new ProposalDAO();
    WalletDAO walletDAO = new WalletDAO();
    TransactionDAO txnDAO = new TransactionDAO();

    List<Task> postedTasks = Collections.emptyList();
    List<Task> assignedTasks = Collections.emptyList();
    List<Task> activeTasks = new ArrayList<>();
    List<Task> completedTasks = new ArrayList<>();
    List<Task> cancelledTasks = new ArrayList<>();
    List<Proposal> myProposals = Collections.emptyList();
    Wallet wallet = new Wallet();
    List<Transaction> transactions = Collections.emptyList();
    String loadErr = null;

    try {
        postedTasks = taskDAO.findByStudentPosted(me.getStudentId(), null);
        assignedTasks = taskDAO.findAssignedToProvider(me.getStudentId());
        myProposals = proposalDAO.findByStudent(me.getStudentId());
        wallet = walletDAO.findByStudentId(me.getStudentId());
        transactions = txnDAO.findByWalletId(wallet.getWalletId());

        Set<Integer> seenActive = new HashSet<>();
        Set<Integer> seenDone = new HashSet<>();
        Set<Integer> seenCancel = new HashSet<>();
        List<Task> allMine = new ArrayList<>(postedTasks);
        allMine.addAll(assignedTasks);
        for (Task t : allMine) {
            if ("COMPLETED".equals(t.getStatus())) {
                if (seenDone.add(t.getTaskId())) completedTasks.add(t);
            } else if ("CANCELLED".equals(t.getStatus())) {
                if (seenCancel.add(t.getTaskId())) cancelledTasks.add(t);
            } else if (seenActive.add(t.getTaskId())) {
                activeTasks.add(t);
            }
        }
    } catch (Exception ex) {
        loadErr = ex.getMessage();
    }
%>
<%@ include file="includes/header.jsp" %>

<div class="tss-app-shell">
    <%@ include file="includes/sidebar.jsp" %>

    <main id="mainContent" class="tss-app-main">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2 mb-4">
            <div>
                <h1 class="h3 fw-bold mb-1">My Tasks &amp; Wallet</h1>
                <p class="text-muted small mb-0">Manage your posted tasks, assigned collaborations, demo wallet balance, and transaction history.</p>
            </div>
            <a href="<%= ctx %>/post-task.jsp" class="btn btn-tss-primary btn-sm px-3 py-2">
                <i class="fa-solid fa-plus me-1"></i>Post New Task
            </a>
        </div>

        <% if (loadErr != null) { %>
            <div class="alert alert-warning rounded-3"><%= ValidationUtil.escapeHtml(loadErr) %></div>
        <% } %>

        <!-- Wallet Hero & Demo Top-Up -->
        <section id="wallet" class="tss-wallet-hero mb-4">
            <div class="row g-4 align-items-center">
                <div class="col-lg-7">
                    <div class="d-flex align-items-center gap-2 mb-2">
                        <span class="badge bg-white bg-opacity-15 text-white fw-semibold">
                            <i class="fa-solid fa-flask me-1"></i>Simulated Academic Demo Wallet
                        </span>
                    </div>
                    <div class="text-white-50 small">Available Balance</div>
                    <div class="display-5 fw-bold text-white mb-3">&#8377;<%= wallet.getAvailableBalance().stripTrailingZeros().toPlainString() %></div>
                    <div class="d-flex flex-wrap gap-4 small">
                        <div><span class="text-white-50 d-block">Total Earnings</span><strong class="text-success-emphasis fs-6" style="color:#6EE7B7 !important;">&#8377;<%= wallet.getTotalEarned().stripTrailingZeros().toPlainString() %></strong></div>
                        <div><span class="text-white-50 d-block">Total Spending</span><strong class="text-white fs-6">&#8377;<%= wallet.getTotalSpent().stripTrailingZeros().toPlainString() %></strong></div>
                        <div><span class="text-white-50 d-block">Demo Credits Added</span><strong class="text-white fs-6">&#8377;<%= wallet.getTotalToppedUp().stripTrailingZeros().toPlainString() %></strong></div>
                    </div>
                </div>
                <div class="col-lg-5">
                    <div class="bg-white bg-opacity-10 rounded-4 p-3 border border-white border-opacity-15">
                        <div class="fw-semibold small text-white mb-2">Add Simulated Demo Funds</div>
                        <form action="<%= ctx %>/wallet" method="POST" class="d-flex flex-column gap-2">
                            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                            <input type="hidden" name="action" value="topup_demo">
                            <div class="d-flex flex-wrap gap-1 mb-1">
                                <button type="button" class="btn btn-sm btn-outline-light py-0 px-2" data-quick-amount="500">+&#8377;500</button>
                                <button type="button" class="btn btn-sm btn-outline-light py-0 px-2" data-quick-amount="1000">+&#8377;1,000</button>
                                <button type="button" class="btn btn-sm btn-outline-light py-0 px-2" data-quick-amount="2500">+&#8377;2,500</button>
                            </div>
                            <div class="input-group">
                                <span class="input-group-text bg-white border-0">&#8377;</span>
                                <input type="number" id="topupAmount" name="amount" min="1" max="50000" step="50" value="1000"
                                       class="form-control border-0" required aria-label="Demo top-up amount">
                                <button type="submit" class="btn btn-light fw-bold text-primary">Add Demo</button>
                            </div>
                            <div class="text-white-50" style="font-size:.72rem;">For academic demonstration only — no real money or card is charged.</div>
                        </form>
                    </div>
                </div>
            </div>
        </section>

        <!-- Task Tabs -->
        <ul class="nav nav-pills mb-3 gap-1 flex-wrap" id="taskTabs" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link active" id="tab-posted" data-bs-toggle="pill" data-bs-target="#pane-posted" type="button" role="tab">
                    Posted by Me (<%= postedTasks.size() %>)
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="tab-assigned" data-bs-toggle="pill" data-bs-target="#pane-assigned" type="button" role="tab">
                    Assigned to Me (<%= assignedTasks.size() %>)
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="tab-active" data-bs-toggle="pill" data-bs-target="#pane-active" type="button" role="tab">
                    Active (<%= activeTasks.size() %>)
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="tab-completed" data-bs-toggle="pill" data-bs-target="#pane-completed" type="button" role="tab">
                    Completed (<%= completedTasks.size() %>)
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="tab-cancelled" data-bs-toggle="pill" data-bs-target="#pane-cancelled" type="button" role="tab">
                    Cancelled (<%= cancelledTasks.size() %>)
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="tab-proposals" data-bs-toggle="pill" data-bs-target="#pane-proposals" type="button" role="tab">
                    My Proposals (<%= myProposals.size() %>)
                </button>
            </li>
        </ul>

        <div class="tab-content mb-5">
            <!-- Posted by Me -->
            <div class="tab-pane fade show active" id="pane-posted" role="tabpanel">
                <% if (postedTasks.isEmpty()) { %>
                    <div class="tss-empty"><p class="text-muted mb-2">You haven't posted any tasks or services yet.</p><a href="<%= ctx %>/post-task.jsp" class="btn btn-tss-primary btn-sm">Post a Task</a></div>
                <% } else { %>
                    <div class="tss-card overflow-hidden"><div class="table-responsive">
                        <table class="table tss-table mb-0">
                            <thead><tr><th>Title</th><th>Type</th><th>Budget</th><th>Offers</th><th>Status</th><th class="text-end">Action</th></tr></thead>
                            <tbody>
                            <% for (Task t : postedTasks) { %>
                                <tr>
                                    <td>
                                        <a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="fw-semibold text-reset"><%= ValidationUtil.escapeHtml(t.getTitle()) %></a>
                                        <div class="small text-muted"><%= ValidationUtil.escapeHtml(t.getCategoryName()) %> &bull; Due <%= t.getDeadline() %></div>
                                    </td>
                                    <td><span class="tss-demo-pill"><%= "SERVICE_OFFERING".equals(t.getTaskType()) ? "Service" : "Request" %></span></td>
                                    <td class="fw-bold">&#8377;<%= t.getBudget().stripTrailingZeros().toPlainString() %></td>
                                    <td><%= t.getProposalCount() %></td>
                                    <td><span class="tss-status <%= t.getStatusBadgeClass() %>"><%= t.getStatusLabel() %></span></td>
                                    <td class="text-end text-nowrap">
                                        <a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="btn btn-light btn-sm border">View</a>
                                        <% if ("OPEN".equals(t.getStatus()) || "CANCELLED".equals(t.getStatus())) { %>
                                            <form action="<%= ctx %>/tasks" method="POST" class="d-inline" data-confirm="Delete this listing permanently?">
                                                <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                                                <input type="hidden" name="action" value="delete">
                                                <input type="hidden" name="taskId" value="<%= t.getTaskId() %>">
                                                <button type="submit" class="btn btn-outline-danger btn-sm">Delete</button>
                                            </form>
                                        <% } %>
                                    </td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div></div>
                <% } %>
            </div>

            <!-- Assigned to Me -->
            <div class="tab-pane fade" id="pane-assigned" role="tabpanel">
                <% if (assignedTasks.isEmpty()) { %>
                    <div class="tss-empty"><p class="text-muted mb-2">No tasks assigned to you yet.</p><a href="<%= ctx %>/browse-tasks.jsp" class="btn btn-tss-outline btn-sm">Browse Tasks</a></div>
                <% } else { %>
                    <div class="tss-card overflow-hidden"><div class="table-responsive">
                        <table class="table tss-table mb-0">
                            <thead><tr><th>Task</th><th>Client</th><th>Agreed Fee</th><th>Status</th><th class="text-end">Action</th></tr></thead>
                            <tbody>
                            <% for (Task t : assignedTasks) { %>
                                <tr>
                                    <td><a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="fw-semibold text-reset"><%= ValidationUtil.escapeHtml(t.getTitle()) %></a></td>
                                    <td><%= ValidationUtil.escapeHtml(t.getStudentName()) %></td>
                                    <td class="fw-bold">&#8377;<%= t.getAgreedAmount() != null ? t.getAgreedAmount().stripTrailingZeros().toPlainString() : t.getBudget().stripTrailingZeros().toPlainString() %></td>
                                    <td><span class="tss-status <%= t.getStatusBadgeClass() %>"><%= t.getStatusLabel() %></span></td>
                                    <td class="text-end"><a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="btn btn-tss-primary btn-sm">Open</a></td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div></div>
                <% } %>
            </div>

            <!-- Active Tasks -->
            <div class="tab-pane fade" id="pane-active" role="tabpanel">
                <% if (activeTasks.isEmpty()) { %>
                    <div class="tss-empty"><p class="text-muted mb-0">No active tasks currently in progress.</p></div>
                <% } else { %>
                    <div class="row g-3">
                        <% for (Task t : activeTasks) { %>
                        <div class="col-md-6">
                            <div class="tss-card p-3 h-100 d-flex justify-content-between align-items-center gap-3">
                                <div class="overflow-hidden">
                                    <span class="tss-status <%= t.getStatusBadgeClass() %> mb-1"><%= t.getStatusLabel() %></span>
                                    <div class="fw-bold text-truncate"><%= ValidationUtil.escapeHtml(t.getTitle()) %></div>
                                    <div class="small text-muted">Due <%= t.getDeadline() %> &bull; &#8377;<%= t.getBudget().stripTrailingZeros().toPlainString() %></div>
                                </div>
                                <a href="<%= ctx %>/task-details.jsp?id=<%= t.getTaskId() %>" class="btn btn-tss-outline btn-sm flex-shrink-0">Open</a>
                            </div>
                        </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <!-- Completed Tasks -->
            <div class="tab-pane fade" id="pane-completed" role="tabpanel">
                <% if (completedTasks.isEmpty()) { %>
                    <div class="tss-empty"><p class="text-muted mb-0">No completed tasks yet.</p></div>
                <% } else { %>
                    <div class="row g-3">
                        <% for (Task t : completedTasks) { %>
                        <div class="col-md-6">
                            <div class="tss-card p-3 h-100 d-flex justify-content-between align-items-center gap-3">
                                <div class="overflow-hidden">
                                    <span class="tss-status status-completed mb-1">Completed</span>
                                    <div class="fw-bold text-truncate"><%= ValidationUtil.escapeHtml(t.getTitle()) %></div>
                                    <div class="small text-muted">Final: &#8377;<%= (t.getAgreedAmount() != null ? t.getAgreedAmount() : t.getBudget()).stripTrailingZeros().toPlainString() %> (Demo)</div>
                                </div>
                                <a href="<%= ctx %>/reviews.jsp" class="btn btn-tss-outline btn-sm flex-shrink-0">Review</a>
                            </div>
                        </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <!-- Cancelled Tasks -->
            <div class="tab-pane fade" id="pane-cancelled" role="tabpanel">
                <% if (cancelledTasks.isEmpty()) { %>
                    <div class="tss-empty"><p class="text-muted mb-0">No cancelled tasks.</p></div>
                <% } else { %>
                    <div class="d-flex flex-column gap-2">
                        <% for (Task t : cancelledTasks) { %>
                            <div class="tss-card p-3 d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="fw-semibold"><%= ValidationUtil.escapeHtml(t.getTitle()) %></div>
                                    <div class="small text-muted"><%= ValidationUtil.escapeHtml(t.getCategoryName()) %></div>
                                </div>
                                <span class="tss-status status-cancelled">Cancelled</span>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <!-- My Proposals -->
            <div class="tab-pane fade" id="pane-proposals" role="tabpanel">
                <% if (myProposals.isEmpty()) { %>
                    <div class="tss-empty"><p class="text-muted mb-2">You haven't submitted any proposals yet.</p><a href="<%= ctx %>/browse-tasks.jsp" class="btn btn-tss-primary btn-sm">Browse Tasks</a></div>
                <% } else { %>
                    <div class="tss-card overflow-hidden"><div class="table-responsive">
                        <table class="table tss-table mb-0">
                            <thead><tr><th>Task</th><th>My Offer</th><th>Delivery</th><th>Status</th><th class="text-end">View</th></tr></thead>
                            <tbody>
                            <% for (Proposal p : myProposals) { %>
                                <tr>
                                    <td class="fw-semibold"><%= ValidationUtil.escapeHtml(p.getTaskTitle()) %></td>
                                    <td>&#8377;<%= p.getBidAmount().stripTrailingZeros().toPlainString() %></td>
                                    <td><%= p.getDeliveryDays() %> day<%= p.getDeliveryDays() == 1 ? "" : "s" %></td>
                                    <td><span class="tss-status <%= "ACCEPTED".equals(p.getStatus()) ? "status-completed" : "REJECTED".equals(p.getStatus()) ? "status-cancelled" : "status-proposal" %>"><%= p.getStatus() %></span></td>
                                    <td class="text-end"><a href="<%= ctx %>/task-details.jsp?id=<%= p.getTaskId() %>" class="btn btn-light btn-sm border">Open Task</a></td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div></div>
                <% } %>
            </div>
        </div>

        <!-- Transaction & Payment History -->
        <section>
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h2 class="h5 fw-bold mb-0">Transaction &amp; Payment History</h2>
                <span class="tss-demo-pill"><i class="fa-solid fa-flask"></i>All amounts are Demo Transactions</span>
            </div>
            <div class="tss-card overflow-hidden">
                <% if (transactions.isEmpty()) { %>
                    <div class="p-4 text-center text-muted small">No wallet transactions recorded yet.</div>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="table tss-table mb-0">
                            <thead>
                                <tr><th>Ref ID</th><th>Description</th><th>Type</th><th>Status</th><th class="text-end">Amount</th></tr>
                            </thead>
                            <tbody>
                            <% for (Transaction tr : transactions) { %>
                                <tr>
                                    <td><code class="small"><%= ValidationUtil.escapeHtml(tr.getTxnRef()) %></code></td>
                                    <td>
                                        <div class="small fw-semibold"><%= ValidationUtil.escapeHtml(tr.getDescription()) %></div>
                                        <div class="text-muted" style="font-size:.74rem;">
                                            <%= tr.getCreatedAt() %>
                                            <% if (tr.isDemo()) { %> &bull; <span class="text-primary fw-semibold">Demo Transaction</span><% } %>
                                            <% if (tr.isSample()) { %> &bull; <span>Sample Data</span><% } %>
                                        </div>
                                    </td>
                                    <td><span class="tss-demo-pill"><%= tr.getTxnType() %></span></td>
                                    <td><span class="tss-status status-completed"><%= tr.getPaymentStatus() %></span></td>
                                    <td class="text-end fw-bold <%= tr.isIncoming() ? "text-success" : "text-danger" %>">
                                        <%= tr.isIncoming() ? "+" : "-" %>&#8377;<%= tr.getAmount().stripTrailingZeros().toPlainString() %>
                                    </td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </div>
        </section>
    </main>
</div>

<%@ include file="includes/footer.jsp" %>
