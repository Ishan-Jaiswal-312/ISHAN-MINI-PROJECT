<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.smartcampus.model.Notification" %>
<%
    List<Notification> notifications = (List<Notification>) request.getAttribute("notifications");
    int unreadCount = request.getAttribute("unreadCount") != null
                      ? (int) request.getAttribute("unreadCount") : 0;
    String role = (String) session.getAttribute("role");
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
            <span class="college-sub"><%= role != null ? role.toUpperCase() : "MANAGEMENT" %></span>
        </div>
    </div>
    <div class="nav-links">
        <a href="<%= request.getContextPath() %>/dashboard"     class="nav-link">🏠 Dashboard</a>
        <a href="<%= request.getContextPath() %>/events"        class="nav-link">📅 Events</a>
        <a href="<%= request.getContextPath() %>/buses"         class="nav-link">🚌 Buses</a>
        <a href="<%= request.getContextPath() %>/schedules"     class="nav-link">🗓️ Schedules</a>
        <a href="<%= request.getContextPath() %>/routes"        class="nav-link">🗺️ Routes</a>
        <a href="<%= request.getContextPath() %>/cancellation"  class="nav-link">❌ Cancellation</a>
        <a href="<%= request.getContextPath() %>/notifications" class="nav-link active">
            🔔 Alerts <% if (unreadCount > 0) { %><span class="badge badge-warning"><%= unreadCount %></span><% } %>
        </a>
        <a href="<%= request.getContextPath() %>/logout" class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top:2rem;">
    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:1.5rem; flex-wrap:wrap; gap:1rem;">
        <div>
            <h1 style="font-size:1.5rem; font-weight:800; color: var(--primary-blue);">🔔 System Notifications & Broadcasts</h1>
            <p style="color: var(--text-secondary); font-size:0.875rem; margin-top:0.25rem;">
                Review automated transit alerts and broadcast updates across campus portals.
            </p>
        </div>
        <div style="display:flex; gap:0.5rem;">
            <button class="btn btn-primary btn-sm" onclick="openModal('broadcastModal')">+ Broadcast Alert</button>
            <% if (unreadCount > 0) { %>
            <form action="<%= request.getContextPath() %>/notifications" method="post">
                <input type="hidden" name="action" value="markallread">
                <button type="submit" class="btn btn-secondary btn-sm">Mark All Read</button>
            </form>
            <% } %>
        </div>
    </div>

    <!-- Notifications List -->
    <div class="card">
        <div class="card-header">
            <h3 class="card-title">Notification Log</h3>
            <span class="badge badge-primary"><%= notifications != null ? notifications.size() : 0 %> Total</span>
        </div>

        <% if (notifications == null || notifications.isEmpty()) { %>
            <div class="empty-state">
                <div class="empty-state-icon">🔔</div>
                <div class="empty-state-text">No notifications logged</div>
                <div class="empty-state-subtext">Automated alerts for schedule modifications, cancellations, and route adjustments appear here.</div>
            </div>
        <% } else { %>
        <div style="display:flex; flex-direction:column; gap:0.75rem;">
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
                } else if ("ASSIGNMENT".equalsIgnoreCase(n.getNotificationType())) {
                    borderCol = "#2563eb";
                    icon = "🚌";
                    badgeClass = "badge-primary";
                }
            %>
            <div class="card" style="border-left:4px solid <%= borderCol %>; margin-bottom:0; background:<%= n.isRead() ? "#ffffff" : "#f8fafc" %>;">
                <div style="display:flex; align-items:flex-start; gap:0.85rem;">
                    <span style="font-size:1.5rem; line-height:1;"><%= icon %></span>
                    <div style="flex:1;">
                        <div style="display:flex; align-items:center; gap:0.5rem; flex-wrap:wrap; margin-bottom:0.25rem;">
                            <strong style="font-size:0.95rem; color:var(--primary-blue);"><%= n.getTitle() %></strong>
                            <% if (!n.isRead()) { %>
                                <span class="badge badge-warning" style="font-size:0.65rem;">NEW</span>
                            <% } %>
                            <span class="badge <%= badgeClass %>" style="margin-left:auto; font-size:0.7rem;">
                                <%= n.getNotificationType() %>
                            </span>
                        </div>
                        <p style="font-size:0.875rem; color:var(--text-primary); margin:0 0 0.5rem;">
                            <%= n.getMessage() %>
                        </p>
                        <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:0.5rem; font-size:0.8rem; color:var(--text-muted);">
                            <span>📅 <%= n.getCreatedAt() != null ? n.getCreatedAt().toString() : "Recent" %></span>
                            <% if (!n.isRead()) { %>
                            <form action="<%= request.getContextPath() %>/notifications" method="post" style="display:inline;">
                                <input type="hidden" name="action"         value="markread">
                                <input type="hidden" name="notificationId" value="<%= n.getNotificationId() %>">
                                <button type="submit" class="btn btn-secondary btn-sm" style="font-size:0.75rem; padding:0.2rem 0.5rem;">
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
</div>

<!-- Broadcast Alert Modal -->
<div class="modal" id="broadcastModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Broadcast Transit Announcement</h3>
            <button class="modal-close" onclick="closeModal('broadcastModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/notifications" method="post">
            <input type="hidden" name="action" value="broadcast">
            <div class="form-group">
                <label class="form-label" for="bc_title">Notification Title *</label>
                <input type="text" id="bc_title" name="title" class="form-control" placeholder="e.g. Weather Alert - Delayed Transit" required>
            </div>
            <div class="form-group">
                <label class="form-label" for="bc_message">Message Details *</label>
                <textarea id="bc_message" name="message" class="form-control" rows="3" placeholder="Enter message to display on student portals..." required></textarea>
            </div>
            <div class="form-group">
                <label class="form-label" for="bc_type">Alert Category</label>
                <select id="bc_type" name="type" class="form-control">
                    <option value="UPDATE">General Transit Update</option>
                    <option value="ASSIGNMENT">Bus Assignment Alert</option>
                    <option value="CANCELLATION">Service Cancellation</option>
                </select>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('broadcastModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Send Broadcast</button>
            </div>
        </form>
    </div>
</div>

<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    KLE Technological University &bull; Smart Campus Event Transportation System
</footer>

<script src="<%= request.getContextPath() %>/js/main.js"></script>
</body>
</html>
