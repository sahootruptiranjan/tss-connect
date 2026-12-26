<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%
    request.setAttribute("pageTitle", "Page Issue – TSS Connect");
    Integer statusCode = (Integer) request.getAttribute("javax.servlet.error.status_code");
    if (statusCode == null) statusCode = 500;
    String heading = statusCode == 404 ? "Page Not Found"
            : statusCode == 403 ? "Access Restricted"
            : "Something Went Wrong";
    String desc = statusCode == 404
            ? "The page you are looking for might have moved or does not exist."
            : statusCode == 403
            ? "You do not have permission to view this resource."
            : "We encountered an unexpected server issue. Please return home or check MySQL connectivity if the issue persists.";
%>
<%@ include file="includes/header.jsp" %>
<main id="mainContent" class="tss-auth-wrapper">
    <div class="tss-auth-card text-center">
        <div class="display-4 fw-bold text-primary mb-2"><%= statusCode %></div>
        <h1 class="h4 fw-bold mb-2"><%= heading %></h1>
        <p class="text-muted small mb-4"><%= desc %></p>
        <div class="d-flex justify-content-center gap-2">
            <a href="<%= ctx %>/index.jsp" class="btn btn-tss-primary">Back to Home</a>
            <a href="<%= ctx %>/services.jsp" class="btn btn-tss-outline">Explore Services</a>
        </div>
    </div>
</main>
<%@ include file="includes/footer.jsp" %>
