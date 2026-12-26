<%@ page pageEncoding="UTF-8" %>
<%
    String fSuccess = (String) session.getAttribute("flashSuccess");
    String fError = (String) session.getAttribute("flashError");
    String fInfo = (String) session.getAttribute("flashInfo");
    if (fSuccess != null) session.removeAttribute("flashSuccess");
    if (fError != null) session.removeAttribute("flashError");
    if (fInfo != null) session.removeAttribute("flashInfo");
%>
<div class="tss-toast-region" role="region" aria-label="Notifications">
    <% if (fSuccess != null) { %>
    <div class="tss-toast tss-toast-success" popover="manual" role="status">
        <i class="fa-solid fa-circle-check text-success mt-1" aria-hidden="true"></i>
        <div class="small flex-grow-1"><%= util.ValidationUtil.escapeHtml(fSuccess) %></div>
        <button type="button" class="btn-close btn-sm" data-dismiss-toast aria-label="Close notification"></button>
    </div>
    <% } %>
    <% if (fError != null) { %>
    <div class="tss-toast tss-toast-error" popover="manual" role="alert">
        <i class="fa-solid fa-circle-exclamation text-danger mt-1" aria-hidden="true"></i>
        <div class="small flex-grow-1"><%= util.ValidationUtil.escapeHtml(fError) %></div>
        <button type="button" class="btn-close btn-sm" data-dismiss-toast aria-label="Close notification"></button>
    </div>
    <% } %>
    <% if (fInfo != null) { %>
    <div class="tss-toast tss-toast-info" popover="manual" role="status">
        <i class="fa-solid fa-circle-info text-info mt-1" aria-hidden="true"></i>
        <div class="small flex-grow-1"><%= util.ValidationUtil.escapeHtml(fInfo) %></div>
        <button type="button" class="btn-close btn-sm" data-dismiss-toast aria-label="Close notification"></button>
    </div>
    <% } %>
</div>
