<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String fullName     = (String) session.getAttribute("fullName");
    String role         = (String) session.getAttribute("role");
    int totalEvents     = request.getAttribute("totalEvents")   != null ? (int) request.getAttribute("totalEvents")   : 0;
    int activeEvents    = request.getAttribute("activeEvents")  != null ? (int) request.getAttribute("activeEvents")  : 0;
    int totalBuses      = request.getAttribute("totalBuses")    != null ? (int) request.getAttribute("totalBuses")    : 0;
    int availBuses      = request.getAttribute("availBuses")    != null ? (int) request.getAttribute("availBuses")    : 0;
    int totalSchedules  = request.getAttribute("totalSchedules")!= null ? (int) request.getAttribute("totalSchedules"): 0;
    int unreadNotifs    = request.getAttribute("unreadNotifs")  != null ? (int) request.getAttribute("unreadNotifs")  : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <title><%= role %> Dashboard | Smart Campus Transport</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .stat-card {
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius-lg);
            padding: 1.5rem;
            position: relative;
            box-shadow: var(--shadow-sm);
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .stat-card:hover { transform: translateY(-3px); box-shadow: var(--shadow-md); }
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
        }
        .stat-card.blue::before   { background: var(--primary-blue); }
        .stat-card.green::before  { background: #16a34a; }
        .stat-card.purple::before { background: #2563eb; }
        .stat-card.orange::before { background: #ea580c; }

        .stat-icon { font-size: 2rem; margin-bottom: 0.5rem; display: block; }
        .stat-value {
            font-size: 2.25rem;
            font-weight: 800;
            line-height: 1;
            margin-bottom: 0.25rem;
            color: var(--primary-blue);
        }
        .stat-label { font-size: 0.875rem; color: var(--text-secondary); font-weight: 600; }
        .stat-sub   { font-size: 0.8rem; color: var(--text-muted); margin-top: 0.4rem; }

        .quick-nav {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 1.25rem;
            margin-top: 1rem;
        }
        .quick-nav-item {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 0.65rem;
            padding: 1.5rem 1rem;
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius-lg);
            text-decoration: none;
            color: var(--text-primary);
            font-size: 0.95rem;
            font-weight: 600;
            transition: all 0.2s;
            text-align: center;
            box-shadow: var(--shadow-sm);
        }
        .quick-nav-item:hover {
            border-color: var(--primary-blue);
            color: var(--primary-blue);
            transform: translateY(-2px);
            box-shadow: var(--shadow-md);
        }
        .quick-nav-item .nav-icon { font-size: 2rem; }
    </style>
</head>
<body>

<!-- Navigation -->
<nav class="navbar">
    <div class="nav-brand">
        <span class="logo-icon">🚌</span>
        <div>
            <span>SmartCampus Transport</span>
            <span class="college-sub"><%= role != null ? role.toUpperCase() : "MANAGEMENT" %> PORTAL</span>
        </div>
    </div>
    <div class="nav-links">
        <a href="<%= request.getContextPath() %>/dashboard"     class="nav-link active">🏠 Dashboard</a>
        <a href="<%= request.getContextPath() %>/events"        class="nav-link">📅 Events</a>
        <a href="<%= request.getContextPath() %>/buses"         class="nav-link">🚌 Buses</a>
        <a href="<%= request.getContextPath() %>/schedules"     class="nav-link">🗓️ Schedules</a>
        <a href="<%= request.getContextPath() %>/routes"        class="nav-link">🗺️ Routes</a>
        <a href="<%= request.getContextPath() %>/cancellation"  class="nav-link">❌ Cancellation</a>
        <a href="<%= request.getContextPath() %>/notifications" class="nav-link">
            🔔 Alerts <% if (unreadNotifs > 0) { %><span class="badge badge-warning"><%= unreadNotifs %></span><% } %>
        </a>
        <a href="<%= request.getContextPath() %>/logout" class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top: 2rem;">

    <!-- Welcome Header -->
    <div class="card" style="margin-bottom: 2rem; border-left: 5px solid var(--primary-blue);">
        <div style="display:flex; align-items:center; gap:1rem;">
            <span style="font-size:2.5rem;">🛡️</span>
            <div>
                <h1 style="font-size:1.5rem; font-weight:800; color: var(--primary-blue); margin:0;">
                    <%= role %> Control Center — <%= fullName != null ? fullName : "Administrator" %>
                </h1>
                <p style="color: var(--text-secondary); margin:0.25rem 0 0; font-size:0.9rem;">
                    KLE Technological University, Hubballi &bull; Campus Transit Operations
                </p>
            </div>
        </div>
    </div>

    <!-- Operational Stats Grid -->
    <div class="grid grid-4" style="margin-bottom: 2rem;">
        <div class="stat-card blue">
            <span class="stat-icon">📅</span>
            <div class="stat-value"><%= totalEvents %></div>
            <div class="stat-label">Total Campus Events</div>
            <div class="stat-sub"><%= activeEvents %> currently active</div>
        </div>

        <div class="stat-card green">
            <span class="stat-icon">🚌</span>
            <div class="stat-value" style="color: #16a34a;"><%= totalBuses %></div>
            <div class="stat-label">Fleet Buses</div>
            <div class="stat-sub"><%= availBuses %> available in service</div>
        </div>

        <div class="stat-card purple">
            <span class="stat-icon">🗓️</span>
            <div class="stat-value" style="color: #2563eb;"><%= totalSchedules %></div>
            <div class="stat-label">Transit Schedules</div>
            <div class="stat-sub">Active event assignments</div>
        </div>

        <div class="stat-card orange">
            <span class="stat-icon">🔔</span>
            <div class="stat-value" style="color: #ea580c;"><%= unreadNotifs %></div>
            <div class="stat-label">System Notifications</div>
            <div class="stat-sub">Broadcasts & alerts</div>
        </div>
    </div>

    <!-- Quick Navigation Actions -->
    <div class="card">
        <div class="card-header">
            <h2 class="card-title" style="font-size: 1.2rem;">⚡ Quick Operations & Management</h2>
        </div>
        <div class="quick-nav">
            <a href="<%= request.getContextPath() %>/buses" class="quick-nav-item">
                <span class="nav-icon">🚌</span>
                <span>Manage Buses</span>
            </a>
            <a href="<%= request.getContextPath() %>/routes" class="quick-nav-item">
                <span class="nav-icon">🗺️</span>
                <span>Manage Routes & Stops</span>
            </a>
            <a href="<%= request.getContextPath() %>/events" class="quick-nav-item">
                <span class="nav-icon">📅</span>
                <span>Manage Events</span>
            </a>
            <a href="<%= request.getContextPath() %>/schedules" class="quick-nav-item">
                <span class="nav-icon">🗓️</span>
                <span>Assign Schedules</span>
            </a>
            <a href="<%= request.getContextPath() %>/cancellation" class="quick-nav-item">
                <span class="nav-icon">❌</span>
                <span>Bus Cancellation & Replace</span>
            </a>
            <a href="<%= request.getContextPath() %>/notifications" class="quick-nav-item">
                <span class="nav-icon">🔔</span>
                <span>Send Notifications</span>
            </a>
        </div>
    </div>

</div>

<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    KLE Technological University &bull; Smart Campus Event Transportation System
</footer>

<script src="<%= request.getContextPath() %>/js/main.js"></script>
</body>
</html>
