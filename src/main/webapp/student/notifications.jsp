<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.smartcampus.model.Notification" %>
<%
    List<Notification> notifications = (List<Notification>) request.getAttribute("notifications");
    int unreadCount = request.getAttribute("unreadCount") != null
                      ? (int) request.getAttribute("unreadCount") : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <title>Transit Notifications | Smart Campus Transport</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

<nav class="navbar">
    <div class="nav-brand">
        <span class="logo-icon">🚌</span>
        <div>
            <span>SmartCampus Transport</span>
            <span class="college-sub">KLE Technological University</span>
        </div>
    </div>
    <div class="nav-links">
        <a href="<%= request.getContextPath() %>/dashboard" class="nav-link">🏠 Dashboard</a>
        <a href="<%= request.getContextPath() %>/notifications" class="nav-link active">🔔 Notifications</a>
        <a href="<%= request.getContextPath() %>/logout" class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top: 2rem;">
    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:1.5rem;">
        <div>
            <h1 style="font-size:1.5rem; font-weight:800; color: var(--primary-blue);">🔔 Transit & Event Alerts</h1>
            <p style="color: var(--text-secondary); font-size:0.875rem; margin-top:0.25rem;">
                Stay updated with route schedule adjustments, bus assignments, and cancellations.
            </p>
        </div>
        <% if (unreadCount > 0) { %>
        <form action="<%= request.getContextPath() %>/notifications" method="post">
            <input type="hidden" name="action" value="markallread">
            <button type="submit" class="btn btn-secondary btn-sm">Mark All as Read</button>
        </form>
        <% } %>
    </div>

    <% if (notifications == null || notifications.isEmpty()) { %>
        <div class="empty-state card">
            <div class="empty-state-icon">🔔</div>
            <div class="empty-state-text">No active notifications</div>
            <div class="empty-state-subtext">You will receive notifications whenever bus schedules, routes, or events are updated.</div>
        </div>
    <% } else { %>
        <div style="display:flex; flex-direction:column; gap:0.85rem;">
            <% for (Notification n : notifications) {
                String borderCol = "var(--primary-blue)";
                String icon = "📢";
                String badgeClass = "badge-primary";
                
                if ("CANCELLATION".equalsIgnoreCase(n.getNotificationType())) {
                    borderCol = "#dc2626";
                    icon = "❌";
                    badgeClass = "badge-danger";
                } else if ("REPLACEMENT".equalsIgnoreCase(n.getNotificationType())) {
                    borderCol = "#16a34a";
                    icon = "🔄";
                    badgeClass = "badge-success";
                } else if ("ASSIGNMENT".equalsIgnoreCase(n.getNotificationType()) || "ROUTE_CHANGE".equalsIgnoreCase(n.getNotificationType())) {
                    borderCol = "var(--accent-blue)";
                    icon = "🚌";
                    badgeClass = "badge-primary";
                }
            %>
            <div class="card" style="border-left: 4px solid <%= borderCol %>; margin-bottom: 0; background: <%= n.isRead() ? "#ffffff" : "#f8fafc" %>;">
                <div style="display:flex; align-items:flex-start; gap:1rem;">
                    <span style="font-size:1.6rem; line-height: 1;"><%= icon %></span>
                    <div style="flex:1;">
                        <div style="display:flex; align-items:center; gap:0.5rem; margin-bottom:0.35rem; flex-wrap: wrap;">
                            <strong style="font-size:1rem; color: var(--primary-blue);"><%= n.getTitle() %></strong>
                            <% if (!n.isRead()) { %>
                                <span class="badge badge-warning" style="font-size: 0.65rem;">UNREAD</span>
                            <% } %>
                            <span class="badge <%= badgeClass %>" style="margin-left: auto; font-size: 0.7rem;">
                                <%= n.getNotificationType() %>
                            </span>
                        </div>
                        <p style="font-size:0.9rem; color: var(--text-primary); margin-bottom:0.5rem; line-height: 1.5;">
                            <%= n.getMessage() %>
                        </p>
                        <div style="display:flex; align-items:center; justify-content:space-between; font-size:0.8rem; color: var(--text-muted);">
                            <span>📅 <%= n.getCreatedAt() != null ? n.getCreatedAt().toString() : "Recent" %></span>
                            <% if (!n.isRead()) { %>
                            <form action="<%= request.getContextPath() %>/notifications" method="post" style="display:inline;">
                                <input type="hidden" name="action" value="markread">
                                <input type="hidden" name="notificationId" value="<%= n.getNotificationId() %>">
                                <button type="submit" class="btn btn-secondary btn-sm" style="padding: 0.2rem 0.5rem; font-size: 0.75rem;">
                                    Mark Read
                                </button>
                            </form>
                            <% } %>
                        </div>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
    <% } %>
</div>

<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    KLE Technological University &bull; Smart Campus Event Transportation System
</footer>

</body>
</html>
