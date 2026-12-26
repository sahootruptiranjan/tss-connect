<%@ page pageEncoding="UTF-8" %>
<%
    String sbCtx = request.getContextPath();
    String sbPage = request.getServletPath() == null ? "" : request.getServletPath();
    model.Student sbStudent = (session.getAttribute("studentUser") instanceof model.Student)
            ? (model.Student) session.getAttribute("studentUser") : null;
    int sbUnreadMsg = (request.getAttribute("unreadMessages") instanceof Integer)
            ? (Integer) request.getAttribute("unreadMessages") : 0;
%>
<% if (sbStudent != null) { %>
<!-- Desktop Sidebar -->
<aside class="tss-sidebar" aria-label="Student dashboard navigation">
    <div class="d-flex align-items-center gap-2 px-2 pb-3 mb-3 border-bottom">
        <span class="tss-avatar">
            <% if (sbStudent.getProfileImage() != null && !sbStudent.getProfileImage().isEmpty()) { %>
                <img src="<%= sbCtx %>/uploads/<%= util.ValidationUtil.escapeHtml(sbStudent.getProfileImage()) %>" alt="">
            <% } else { %>
                <%= util.ValidationUtil.escapeHtml(sbStudent.getInitials()) %>
            <% } %>
        </span>
        <div class="overflow-hidden">
            <div class="fw-bold text-truncate small"><%= util.ValidationUtil.escapeHtml(sbStudent.getFullName()) %></div>
            <div class="text-muted text-truncate" style="font-size:0.75rem;"><%= util.ValidationUtil.escapeHtml(sbStudent.getDepartment()) %></div>
        </div>
    </div>

    <nav class="nav flex-column tss-sidebar-nav">
        <a class="nav-link <%= "/dashboard.jsp".equals(sbPage) ? "active" : "" %>" href="<%= sbCtx %>/dashboard.jsp">
            <i class="fa-solid fa-gauge-high" aria-hidden="true"></i><span>Dashboard</span>
        </a>
        <a class="nav-link <%= "/post-task.jsp".equals(sbPage) ? "active" : "" %>" href="<%= sbCtx %>/post-task.jsp">
            <i class="fa-solid fa-circle-plus" aria-hidden="true"></i><span>Post a Task</span>
        </a>
        <a class="nav-link <%= "/browse-tasks.jsp".equals(sbPage) ? "active" : "" %>" href="<%= sbCtx %>/browse-tasks.jsp">
            <i class="fa-solid fa-compass" aria-hidden="true"></i><span>Browse Tasks</span>
        </a>
        <a class="nav-link <%= "/services.jsp".equals(sbPage) ? "active" : "" %>" href="<%= sbCtx %>/services.jsp">
            <i class="fa-solid fa-store" aria-hidden="true"></i><span>Explore Services</span>
        </a>
        <a class="nav-link <%= "/my-tasks.jsp".equals(sbPage) ? "active" : "" %>" href="<%= sbCtx %>/my-tasks.jsp">
            <i class="fa-solid fa-wallet" aria-hidden="true"></i><span>My Tasks &amp; Wallet</span>
        </a>
        <a class="nav-link <%= "/messages.jsp".equals(sbPage) ? "active" : "" %>" href="<%= sbCtx %>/messages.jsp">
            <i class="fa-regular fa-comments" aria-hidden="true"></i><span>Messages</span>
            <% if (sbUnreadMsg > 0) { %>
                <span class="badge rounded-pill bg-primary ms-auto"><%= sbUnreadMsg %></span>
            <% } %>
        </a>
        <a class="nav-link <%= "/reviews.jsp".equals(sbPage) ? "active" : "" %>" href="<%= sbCtx %>/reviews.jsp">
            <i class="fa-regular fa-star" aria-hidden="true"></i><span>Ratings &amp; Reviews</span>
        </a>
        <a class="nav-link <%= "/profile.jsp".equals(sbPage) ? "active" : "" %>" href="<%= sbCtx %>/profile.jsp">
            <i class="fa-regular fa-id-badge" aria-hidden="true"></i><span>My Profile</span>
        </a>
    </nav>

    <div class="mt-auto pt-3 border-top">
        <a href="<%= sbCtx %>/post-task.jsp?type=service" class="btn btn-tss-primary btn-sm w-100 mb-2">
            <i class="fa-solid fa-briefcase me-1" aria-hidden="true"></i>Offer a Service
        </a>
        <a href="<%= sbCtx %>/logout" class="btn btn-light btn-sm border w-100 text-muted">
            <i class="fa-solid fa-right-from-bracket me-1" aria-hidden="true"></i>Sign Out
        </a>
    </div>
</aside>
<% } %>
