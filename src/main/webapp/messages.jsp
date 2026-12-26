<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, dao.*, model.*, util.ValidationUtil" %>
<%
    request.setAttribute("pageTitle", "Messages – TSS Connect");
    Student me = (Student) session.getAttribute("studentUser");
    MessageDAO msgDAO = new MessageDAO();
    StudentDAO studentDAO = new StudentDAO();

    Integer partnerIdParam = ValidationUtil.parseOptionalInt(request.getParameter("partner"));
    Integer taskIdParam = ValidationUtil.parseOptionalInt(request.getParameter("task"));

    List<Message> conversations = Collections.emptyList();
    List<Message> thread = Collections.emptyList();
    Student activePartner = null;
    List<Student> allPeers = Collections.emptyList();

    try {
        conversations = msgDAO.findConversations(me.getStudentId());
        allPeers = studentDAO.findAll(null);

        int selectedPartnerId = 0;
        if (partnerIdParam != null && partnerIdParam > 0 && partnerIdParam != me.getStudentId()) {
            selectedPartnerId = partnerIdParam;
        } else if (!conversations.isEmpty()) {
            selectedPartnerId = conversations.get(0).getPartnerId();
        }

        if (selectedPartnerId > 0) {
            activePartner = studentDAO.findById(selectedPartnerId);
            if (activePartner != null) {
                msgDAO.markRead(me.getStudentId(), selectedPartnerId);
                thread = msgDAO.findThread(me.getStudentId(), selectedPartnerId);
            }
        }
    } catch (Exception ignored) {}
%>
<%@ include file="includes/header.jsp" %>

<div class="tss-app-shell">
    <%@ include file="includes/sidebar.jsp" %>

    <main id="mainContent" class="tss-app-main">
        <div class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 mb-3">
            <div>
                <h1 class="h3 fw-bold mb-0">Messages</h1>
                <p class="text-muted small mb-0">Collaborate directly with fellow students about tasks and deliverables.</p>
            </div>
            <div class="dropdown">
                <button class="btn btn-tss-outline btn-sm dropdown-toggle" type="button" data-bs-toggle="dropdown">
                    <i class="fa-regular fa-pen-to-square me-1"></i>New Message
                </button>
                <ul class="dropdown-menu dropdown-menu-end shadow-sm" style="max-height:280px;overflow-y:auto;">
                    <% for (Student peer : allPeers) {
                        if (peer.getStudentId() == me.getStudentId()) continue; %>
                        <li>
                            <a class="dropdown-item small py-2" href="<%= ctx %>/messages.jsp?partner=<%= peer.getStudentId() %>">
                                <strong><%= ValidationUtil.escapeHtml(peer.getFullName()) %></strong>
                                <span class="text-muted d-block" style="font-size:.73rem;"><%= ValidationUtil.escapeHtml(peer.getDepartment()) %></span>
                            </a>
                        </li>
                    <% } %>
                </ul>
            </div>
        </div>

        <div class="tss-chat-shell shadow-sm">
            <!-- Conversations List -->
            <div class="tss-chat-list">
                <div class="p-3 border-bottom fw-bold small text-uppercase text-muted" style="letter-spacing:.04em;">Conversations</div>
                <% if (conversations.isEmpty() && activePartner == null) { %>
                    <div class="p-4 text-center small text-muted">No conversations yet. Pick a peer from &ldquo;New Message&rdquo; above.</div>
                <% } else { %>
                    <% for (Message conv : conversations) {
                        boolean isSel = activePartner != null && activePartner.getStudentId() == conv.getPartnerId(); %>
                    <a href="<%= ctx %>/messages.jsp?partner=<%= conv.getPartnerId() %>" class="tss-chat-item text-decoration-none <%= isSel ? "active" : "" %>">
                        <span class="tss-avatar tss-avatar-sm"><%= ValidationUtil.escapeHtml(conv.getPartnerInitials()) %></span>
                        <div class="flex-grow-1 overflow-hidden">
                            <div class="d-flex justify-content-between align-items-center">
                                <span class="fw-semibold small text-truncate"><%= ValidationUtil.escapeHtml(conv.getPartnerName()) %></span>
                                <% if (conv.getUnreadCount() > 0 && !isSel) { %>
                                    <span class="badge rounded-pill bg-primary" style="font-size:.65rem;"><%= conv.getUnreadCount() %></span>
                                <% } %>
                            </div>
                            <div class="text-muted text-truncate" style="font-size:.77rem;"><%= ValidationUtil.escapeHtml(conv.getBody()) %></div>
                        </div>
                    </a>
                    <% } %>
                <% } %>
            </div>

            <!-- Thread Pane -->
            <div class="tss-chat-thread">
                <% if (activePartner == null) { %>
                    <div class="d-flex flex-column align-items-center justify-content-center h-100 p-4 text-center text-muted">
                        <i class="fa-regular fa-comments fs-1 mb-2 text-primary opacity-50"></i>
                        <div class="fw-semibold">Select a conversation</div>
                        <div class="small">Choose a student from the left or start a new message.</div>
                    </div>
                <% } else { %>
                    <div class="p-3 border-bottom bg-white d-flex align-items-center gap-3">
                        <span class="tss-avatar"><%= ValidationUtil.escapeHtml(activePartner.getInitials()) %></span>
                        <div>
                            <div class="fw-bold small"><%= ValidationUtil.escapeHtml(activePartner.getFullName()) %></div>
                            <div class="text-muted" style="font-size:.75rem;">
                                <%= ValidationUtil.escapeHtml(activePartner.getCourse()) %> &bull; <%= ValidationUtil.escapeHtml(activePartner.getCollegeName()) %>
                            </div>
                        </div>
                    </div>

                    <div class="tss-chat-messages" id="chatMessagesBox">
                        <% if (thread.isEmpty()) { %>
                            <div class="text-center text-muted small my-auto">Start the conversation with <%= ValidationUtil.escapeHtml(activePartner.getFullName().split(" ")[0]) %> below!</div>
                        <% } else {
                            for (Message m : thread) {
                                boolean mine = m.getSenderId() == me.getStudentId(); %>
                            <div class="tss-msg-bubble <%= mine ? "tss-msg-mine" : "tss-msg-theirs" %>">
                                <% if (m.getTaskTitle() != null && !m.getTaskTitle().isEmpty()) { %>
                                    <div class="mb-1 opacity-75" style="font-size:.7rem;">
                                        <i class="fa-solid fa-link me-1"></i>Re: <%= ValidationUtil.escapeHtml(m.getTaskTitle()) %>
                                    </div>
                                <% } %>
                                <div style="white-space: pre-wrap;"><%= ValidationUtil.escapeHtml(m.getBody()) %></div>
                                <div class="mt-1 opacity-75 text-end" style="font-size:.68rem;"><%= m.getCreatedAt() %></div>
                            </div>
                        <% } } %>
                    </div>

                    <form action="<%= ctx %>/messages" method="POST" class="p-3 bg-white border-top d-flex gap-2 align-items-center">
                        <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") %>">
                        <input type="hidden" name="receiverId" value="<%= activePartner.getStudentId() %>">
                        <% if (taskIdParam != null && taskIdParam > 0) { %>
                            <input type="hidden" name="taskId" value="<%= taskIdParam %>">
                        <% } %>
                        <label for="msgBody" class="visually-hidden">Type your message</label>
                        <input type="text" id="msgBody" name="body" class="form-control" required maxlength="2000"
                               placeholder="Write a message to <%= ValidationUtil.escapeHtml(activePartner.getFullName().split(" ")[0]) %>..." enterkeyhint="send">
                        <button type="submit" class="btn btn-tss-primary px-4 flex-shrink-0">
                            <i class="fa-solid fa-paper-plane"></i>
                        </button>
                    </form>
                <% } %>
            </div>
        </div>
    </main>
</div>

<%@ include file="includes/footer.jsp" %>
