<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.smartcampus.model.*" %>
<%
    List<Schedule> schedules = (List<Schedule>) request.getAttribute("schedules");
    List<Event>    events    = (List<Event>)    request.getAttribute("events");
    List<Bus>      buses     = (List<Bus>)      request.getAttribute("buses");
    List<Route>    routes    = (List<Route>)    request.getAttribute("routes");
    String conflictError     = (String)         request.getAttribute("conflictError");
    String role              = (String)         session.getAttribute("role");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <title>Manage Bus Schedules | Smart Campus Transport</title>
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
        <a href="<%= request.getContextPath() %>/dashboard"    class="nav-link">🏠 Dashboard</a>
        <a href="<%= request.getContextPath() %>/events"       class="nav-link">📅 Events</a>
        <a href="<%= request.getContextPath() %>/buses"        class="nav-link">🚌 Buses</a>
        <a href="<%= request.getContextPath() %>/schedules"    class="nav-link active">🗓️ Schedules</a>
        <a href="<%= request.getContextPath() %>/routes"       class="nav-link">🗺️ Routes</a>
        <a href="<%= request.getContextPath() %>/cancellation" class="nav-link">❌ Cancellation</a>
        <a href="<%= request.getContextPath() %>/logout"       class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top:2rem;">
    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:1.5rem; flex-wrap:wrap; gap:1rem;">
        <div>
            <h1 style="font-size:1.5rem; font-weight:800; color: var(--primary-blue);">🗓️ Campus Transit Schedules</h1>
            <p style="color: var(--text-secondary); font-size:0.875rem; margin-top:0.25rem;">
                Assign buses to campus events along configured transit routes with departure and arrival times.
            </p>
        </div>
        <button class="btn btn-primary" onclick="openModal('createScheduleModal')">+ Assign Bus to Event</button>
    </div>

    <!-- Conflict Warning Alert -->
    <% if (conflictError != null && !conflictError.isEmpty()) { %>
    <div class="alert alert-error">
        <span>⚠️</span>
        <div>
            <strong>Schedule Overlap Detected:</strong> <%= conflictError %>
        </div>
    </div>
    <% } %>

    <!-- Schedules Table -->
    <div class="card">
        <div class="card-header">
            <h3 class="card-title">Active Schedule Assignments</h3>
            <span class="badge badge-primary"><%= schedules != null ? schedules.size() : 0 %> Schedules</span>
        </div>

        <% if (schedules == null || schedules.isEmpty()) { %>
            <div class="empty-state">
                <div class="empty-state-icon">🗓️</div>
                <div class="empty-state-text">No bus schedules created yet</div>
                <div class="empty-state-subtext">Click "+ Assign Bus to Event" to schedule transit for an event.</div>
            </div>
        <% } else { %>
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th style="width: 7%;">ID</th>
                        <th style="width: 22%;">Event</th>
                        <th style="width: 14%;">Assigned Bus</th>
                        <th style="width: 18%;">Route</th>
                        <th style="width: 12%;">Date</th>
                        <th style="width: 15%;">Timing</th>
                        <th style="width: 12%; text-align: right;">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Schedule s : schedules) { 
                        // Look up names
                        String evName = "Event #" + s.getEventId();
                        if (events != null) {
                            for (Event e : events) {
                                if (e.getEventId() == s.getEventId()) { evName = e.getEventName(); break; }
                            }
                        }
                        String busNum = "Bus " + s.getBusId();
                        if (buses != null) {
                            for (Bus b : buses) {
                                if (b.getBusId() == s.getBusId()) { busNum = b.getBusNumber(); break; }
                            }
                        }
                        String rtName = "Route #" + s.getRouteId();
                        if (routes != null) {
                            for (Route r : routes) {
                                if (r.getRouteId() == s.getRouteId()) { rtName = r.getRouteName(); break; }
                            }
                        }
                    %>
                    <tr>
                        <td><code>#<%= s.getScheduleId() %></code></td>
                        <td><strong style="color: var(--primary-blue);"><%= evName %></strong></td>
                        <td>
                            <strong style="color: var(--accent-blue);">🚌 <%= busNum %></strong>
                        </td>
                        <td><%= rtName %></td>
                        <td><%= s.getScheduleDate() != null ? s.getScheduleDate().toString() : "—" %></td>
                        <td>
                            <div style="color: #16a34a; font-weight:600; font-size: 0.85rem;">Dep: <%= s.getDepartureTime() %></div>
                            <div style="color: var(--primary-blue); font-weight:600; font-size: 0.85rem;">Arr: <%= s.getArrivalTime() %></div>
                        </td>
                        <td style="text-align: right;">
                            <div style="display:flex; gap:0.35rem; justify-content: flex-end;">
                                <a href="<%= request.getContextPath() %>/cancellation" class="btn btn-secondary btn-sm" style="color: #dc2626; padding: 0.25rem 0.5rem; font-size: 0.75rem;" title="Cancel & Replace Bus">
                                    Cancel
                                </a>
                                <form action="<%= request.getContextPath() %>/schedules" method="post" style="display:inline;" onsubmit="return confirm('Delete this schedule assignment?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="scheduleId" value="<%= s.getScheduleId() %>">
                                    <button type="submit" class="btn btn-danger btn-sm" style="padding: 0.25rem 0.5rem; font-size: 0.75rem;">
                                        Delete
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        <% } %>
    </div>
</div>

<!-- CREATE SCHEDULE MODAL -->
<div class="modal" id="createScheduleModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Assign Bus to Campus Event</h3>
            <button class="modal-close" onclick="closeModal('createScheduleModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/schedules" method="post">
            <input type="hidden" name="action" value="create">

            <% if (conflictError != null && !conflictError.isEmpty()) { %>
            <div class="alert alert-error" style="margin-bottom: 1.25rem; border-left: 4px solid #dc2626;">
                <span>⚠️</span>
                <div>
                    <strong>Assignment Blocked:</strong> <%= conflictError %>
                </div>
            </div>
            <% } %>

            <div class="form-group">
                <label class="form-label" for="sched_eventId">Select Campus Event *</label>
                <select id="sched_eventId" name="eventId" class="form-control" required>
                    <option value="">-- Choose Event --</option>
                    <% if (events != null) {
                        for (Event e : events) { %>
                    <option value="<%= e.getEventId() %>"><%= e.getEventName() %> (<%= e.getEventDate() %> - <%= e.getVenue() %>)</option>
                    <% }} %>
                </select>
            </div>

            <div class="form-group">
                <label class="form-label" for="sched_busId">Select Bus *</label>
                <select id="sched_busId" name="busId" class="form-control" required>
                    <option value="">-- Choose Bus (Bus 1, Bus 2, etc.) --</option>
                    <% if (buses != null) {
                        for (Bus b : buses) { %>
                    <option value="<%= b.getBusId() %>"><%= b.getBusNumber() %> (Driver: <%= b.getDriverName() != null ? b.getDriverName() : "Assigned" %>)</option>
                    <% }} %>
                </select>
            </div>

            <div class="form-group">
                <label class="form-label" for="sched_routeId">Select Transit Route *</label>
                <select id="sched_routeId" name="routeId" class="form-control" required>
                    <option value="">-- Choose Route --</option>
                    <% if (routes != null) {
                        for (Route r : routes) { %>
                    <option value="<%= r.getRouteId() %>"><%= r.getRouteName() %> (<%= r.getOrigin() %> → <%= r.getDestination() %>)</option>
                    <% }} %>
                </select>
            </div>

            <div class="form-group">
                <label class="form-label" for="sched_date">Schedule Date *</label>
                <input type="date" id="sched_date" name="scheduleDate" class="form-control" required>
            </div>

            <div class="grid grid-2" style="gap: 1rem; margin-bottom: 0;">
                <div class="form-group">
                    <label class="form-label" for="sched_departure">Departure Time *</label>
                    <input type="time" id="sched_departure" name="departureTime" class="form-control" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="sched_arrival">Arrival Time *</label>
                    <input type="time" id="sched_arrival" name="arrivalTime" class="form-control" required>
                </div>
            </div>

            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('createScheduleModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Schedule Assignment</button>
            </div>
        </form>
    </div>
</div>

<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    KLE Technological University &bull; Smart Campus Event Transportation System
</footer>

<script src="<%= request.getContextPath() %>/js/main.js"></script>
<% if (conflictError != null) { %>
<script>
    window.addEventListener('load', function() { openModal('createScheduleModal'); });
</script>
<% } %>
</body>
</html>
