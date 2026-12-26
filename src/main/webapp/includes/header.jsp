<%@ page pageEncoding="UTF-8" %>
<%@ page import="model.Student, model.Admin, util.DBConnection" %>
<%
    String ctx = request.getContextPath();
    String currentPage = request.getServletPath() == null ? "" : request.getServletPath();
    Student navStudent = (session.getAttribute("studentUser") instanceof Student)
            ? (Student) session.getAttribute("studentUser") : null;
    Admin navAdmin = (session.getAttribute("adminUser") instanceof Admin)
            ? (Admin) session.getAttribute("adminUser") : null;
    String pageTitle = (request.getAttribute("pageTitle") != null)
            ? request.getAttribute("pageTitle").toString()
            : "TSS Connect – Task & Student Services Platform";
    Integer navUnreadMsg = (request.getAttribute("unreadMessages") instanceof Integer)
            ? (Integer) request.getAttribute("unreadMessages") : 0;
    boolean dbPlaceholder = DBConnection.isPlaceholderPassword();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= util.ValidationUtil.escapeHtml(pageTitle) %></title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css" rel="stylesheet">
    <link href="<%= ctx %>/assets/css/tss-connect.css" rel="stylesheet">
</head>
<body>
<a href="#mainContent" class="visually-hidden">Skip to main content</a>

<nav class="navbar navbar-expand-lg tss-navbar py-2" aria-label="Primary navigation">
    <div class="container-fluid px-3 px-lg-4" style="max-width: 1360px;">
        <a class="navbar-brand tss-brand" href="<%= ctx %>/index.jsp">
            <span class="tss-brand-mark" aria-hidden="true"><i class="fa-solid fa-graduation-cap"></i></span>
            <span>TSS <span style="color: var(--tss-primary);">Connect</span></span>
        </a>

        <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#tssNavbar"
                aria-controls="tssNavbar" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="tssNavbar">
            <ul class="navbar-nav me-auto ms-lg-3 gap-lg-1">
                <li class="nav-item">
                    <a class="nav-link <%= "/index.jsp".equals(currentPage) ? "active" : "" %>" href="<%= ctx %>/index.jsp">Home</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <%= "/services.jsp".equals(currentPage) ? "active" : "" %>" href="<%= ctx %>/services.jsp">Explore Services</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <%= "/browse-tasks.jsp".equals(currentPage) ? "active" : "" %>" href="<%= ctx %>/browse-tasks.jsp">Browse Tasks</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <%= "/about.jsp".equals(currentPage) ? "active" : "" %>" href="<%= ctx %>/about.jsp">About Us</a>
                </li>
            </ul>

            <div class="d-flex flex-column flex-lg-row align-items-lg-center gap-2 mt-3 mt-lg-0">
                <% if (navStudent != null) { %>
                    <a href="<%= ctx %>/post-task.jsp" class="btn btn-tss-outline btn-sm px-3">
                        <i class="fa-solid fa-plus me-1" aria-hidden="true"></i>Post a Task
                    </a>
                    <a href="<%= ctx %>/messages.jsp" class="btn btn-light btn-sm border position-relative px-2" aria-label="Messages">
                        <i class="fa-regular fa-envelope" aria-hidden="true"></i>
                        <% if (navUnreadMsg > 0) { %>
                            <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="font-size:.65rem;">
                                <%= navUnreadMsg %>
                            </span>
                        <% } %>
                    </a>
                    <div class="dropdown">
                        <button class="btn btn-light btn-sm border d-inline-flex align-items-center gap-2 rounded-pill pe-3 py-1"
                                type="button" data-bs-toggle="dropdown" aria-expanded="false">
                            <span class="tss-avatar tss-avatar-sm">
                                <% if (navStudent.getProfileImage() != null && !navStudent.getProfileImage().isEmpty()) { %>
                                    <img src="<%= ctx %>/uploads/<%= util.ValidationUtil.escapeHtml(navStudent.getProfileImage()) %>" alt="">
                                <% } else { %>
                                    <%= util.ValidationUtil.escapeHtml(navStudent.getInitials()) %>
                                <% } %>
                            </span>
                            <span class="fw-semibold small"><%= util.ValidationUtil.escapeHtml(navStudent.getFullName().split(" ")[0]) %></span>
                            <i class="fa-solid fa-chevron-down small text-muted" aria-hidden="true"></i>
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end shadow-sm border-0 rounded-3 mt-2">
                            <li><a class="dropdown-item py-2" href="<%= ctx %>/dashboard.jsp"><i class="fa-solid fa-gauge-high me-2 text-muted"></i>Dashboard</a></li>
                            <li><a class="dropdown-item py-2" href="<%= ctx %>/my-tasks.jsp"><i class="fa-solid fa-list-check me-2 text-muted"></i>My Tasks &amp; Wallet</a></li>
                            <li><a class="dropdown-item py-2" href="<%= ctx %>/profile.jsp"><i class="fa-regular fa-user me-2 text-muted"></i>My Profile</a></li>
                            <li><a class="dropdown-item py-2" href="<%= ctx %>/reviews.jsp"><i class="fa-regular fa-star me-2 text-muted"></i>Ratings &amp; Reviews</a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-item py-2 text-danger" href="<%= ctx %>/logout"><i class="fa-solid fa-right-from-bracket me-2"></i>Sign Out</a></li>
                        </ul>
                    </div>
                <% } else if (navAdmin != null) { %>
                    <a href="<%= ctx %>/admin-dashboard.jsp" class="btn btn-tss-navy btn-sm px-3">
                        <i class="fa-solid fa-shield-halved me-1"></i>Admin Console
                    </a>
                    <a href="<%= ctx %>/logout" class="btn btn-tss-outline btn-sm px-3">Sign Out</a>
                <% } else { %>
                    <a href="<%= ctx %>/admin-login.jsp" class="nav-link small text-muted px-2">Admin</a>
                    <a href="<%= ctx %>/login.jsp" class="btn btn-tss-outline btn-sm px-3">Sign In</a>
                    <a href="<%= ctx %>/register.jsp" class="btn btn-tss-primary btn-sm px-3">Get Started</a>
                <% } %>
            </div>
        </div>
    </div>
</nav>

<% if (dbPlaceholder) { %>
<div class="bg-warning-subtle border-bottom border-warning-subtle py-2 px-3 small text-center" role="status">
    <i class="fa-solid fa-database me-1 text-warning"></i>
    <strong>Setup Note:</strong> Configure your local MySQL password in <code>src/main/resources/db.properties</code> (or set <code>TSS_DB_PASSWORD</code>) and import <code>tss_connect_database.sql</code> to enable live database features.
</div>
<% } %>

<%@ include file="alerts.jsp" %>
