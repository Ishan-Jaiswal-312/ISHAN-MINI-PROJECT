<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.smartcampus.model.*" %>
<%
    List<Schedule> schedules = (List<Schedule>) request.getAttribute("schedules");
    List<Event>    events    = (List<Event>)    request.getAttribute("events");
    List<Bus>      buses     = (List<Bus>)      request.getAttribute("buses");
    List<Bus>      availBuses = (List<Bus>)     request.getAttribute("availableBuses");
    String role              = (String)         session.getAttribute("role");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <title>Bus Cancellation & Replacement | Smart Campus Transport</title>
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
        <a href="<%= request.getContextPath() %>/schedules"    class="nav-link">🗓️ Schedules</a>
        <a href="<%= request.getContextPath() %>/routes"       class="nav-link">🗺️ Routes</a>
        <a href="<%= request.getContextPath() %>/cancellation" class="nav-link active">❌ Cancellation</a>
        <a href="<%= request.getContextPath() %>/logout"       class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top:2rem;">
    <div style="margin-bottom:1.5rem;">
        <h1 style="font-size:1.5rem; font-weight:800; color: var(--primary-blue);">❌ Bus Cancellation & Replacement Management</h1>
        <p style="color: var(--text-secondary); font-size:0.875rem; margin-top:0.25rem;">
            When a bus cannot operate, cancel it and assign a replacement bus. Real-time notifications will be dispatched to students automatically.
        </p>
    </div>

    <!-- Active Schedules Table -->
    <div class="card">
        <div class="card-header">
            <h3 class="card-title">Scheduled Bus Operations</h3>
            <span class="badge badge-primary"><%= schedules != null ? schedules.size() : 0 %> Active</span>
        </div>

        <% if (schedules == null || schedules.isEmpty()) { %>
            <div class="empty-state">
                <div class="empty-state-icon">✅</div>
                <div class="empty-state-text">No active schedules to cancel</div>
                <div class="empty-state-subtext">All assigned buses are currently operating normally.</div>
            </div>
        <% } else { %>
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th style="width: 8%;">ID</th>
                        <th style="width: 22%;">Event</th>
                        <th style="width: 18%;">Assigned Bus</th>
                        <th style="width: 15%;">Schedule Date</th>
                        <th style="width: 15%;">Departure</th>
                        <th style="width: 10%;">Status</th>
                        <th style="width: 12%; text-align: right;">Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Schedule s : schedules) {
                        // Only show SCHEDULED entries — skip cancelled and completed
                        if ("CANCELLED".equalsIgnoreCase(s.getStatus()) || "COMPLETED".equalsIgnoreCase(s.getStatus())) continue;
                        String evName = "Event #" + s.getEventId();
                        if (events != null) {
                            for (Event e : events) {
                                if (e.getEventId() == s.getEventId()) { evName = e.getEventName(); break; }
                            }
                        }
                        String busNum = "Bus #" + s.getBusId();
                        if (buses != null) {
                            for (Bus b : buses) {
                                if (b.getBusId() == s.getBusId()) { busNum = b.getBusNumber(); break; }
                            }
                        }
                    %>
                    <tr>
                        <td><code>#<%= s.getScheduleId() %></code></td>
                        <td><strong style="color: var(--primary-blue);"><%= evName %></strong></td>
                        <td><strong style="color: var(--accent-blue);">🚌 <%= busNum %></strong></td>
                        <td><%= s.getScheduleDate() != null ? s.getScheduleDate().toString() : "—" %></td>
                        <td>🟢 <%= s.getDepartureTime() %></td>
                        <td><span class="badge badge-success" style="font-size:0.7rem;">SCHEDULED</span></td>
                        <td style="text-align: right;">
                            <button class="btn btn-danger btn-sm"
                                    onclick="openCancelModal(<%= s.getScheduleId() %>, <%= s.getBusId() %>, <%= s.getEventId() %>, '<%= busNum %>', '<%= evName %>')">
                                Cancel &amp; Replace
                            </button>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        <% } %>
    </div>
</div>

<!-- CANCEL BUS MODAL -->
<div class="modal" id="cancelModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title" style="color: #dc2626;">Cancel Bus & Dispatch Replacement</h3>
            <button class="modal-close" onclick="closeModal('cancelModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/cancellation" method="post">
            <input type="hidden" name="action" value="cancel">
            <input type="hidden" id="cancel_scheduleId" name="scheduleId">
            <input type="hidden" id="cancel_busId" name="busId">
            <input type="hidden" id="cancel_eventId" name="eventId">

            <div class="alert alert-warning" style="margin-bottom: 1.25rem;">
                <div style="font-size: 0.9rem;">
                    You are cancelling <strong id="cancel_busLabel"></strong> for <strong id="cancel_eventLabel"></strong>.
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="cancel_reason">Cancellation Reason</label>
                <input type="text" id="cancel_reason" name="reason" class="form-control" placeholder="e.g. Mechanical breakdown, Driver emergency" required>
            </div>

            <div class="form-group">
                <label class="form-label" for="cancel_replacementBusId">Select Replacement Bus (Auto or Manual)</label>
                <select id="cancel_replacementBusId" name="replacementBusId" class="form-control">
                    <option value="auto">🤖 Auto-Assign — System finds conflict-free bus (Recommended)</option>
                    <% if (availBuses != null && !availBuses.isEmpty()) { %>
                        <optgroup label="── Available Buses ──">
                        <% for (Bus b : availBuses) { %>
                            <option value="<%= b.getBusId() %>"><%= b.getBusNumber() %> (Driver: <%= b.getDriverName() != null ? b.getDriverName() : "Assigned" %>) — AVAILABLE</option>
                        <% } %>
                        </optgroup>
                    <% } else if (buses != null) { %>
                        <optgroup label="── All Buses ──">
                        <% for (Bus b : buses) { 
                            if (!"CANCELLED".equalsIgnoreCase(b.getStatus())) { %>
                                <option value="<%= b.getBusId() %>"><%= b.getBusNumber() %> (Driver: <%= b.getDriverName() != null ? b.getDriverName() : "Assigned" %>)</option>
                        <%  }
                            }
                        } %>
                        </optgroup>
                </select>
                <small style="color: var(--text-muted); font-size: 0.8rem; margin-top: 0.25rem; display: block;">
                    The system verifies schedule compatibility and notifies all affected students instantly.
                </small>
            </div>

            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('cancelModal')">Abort</button>
                <button type="submit" class="btn btn-danger">Confirm Cancellation</button>
            </div>
        </form>
    </div>
</div>

<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    KLE Technological University &bull; Smart Campus Event Transportation System
</footer>

<script src="<%= request.getContextPath() %>/js/main.js"></script>
<script>
function openCancelModal(schedId, busId, eventId, busNum, evName) {
    document.getElementById('cancel_scheduleId').value = schedId;
    document.getElementById('cancel_busId').value = busId;
    document.getElementById('cancel_eventId').value = eventId;
    document.getElementById('cancel_busLabel').textContent = busNum;
    document.getElementById('cancel_eventLabel').textContent = evName;
    openModal('cancelModal');
}
</script>
</body>
</html>
