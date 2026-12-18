<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.smartcampus.model.Event" %>
<%
    List<Event> events = (List<Event>) request.getAttribute("events");
    String role = (String) session.getAttribute("role");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <title>Manage Events | Smart Campus Transport</title>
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
        <a href="<%= request.getContextPath() %>/events"       class="nav-link active">📅 Events</a>
        <a href="<%= request.getContextPath() %>/buses"        class="nav-link">🚌 Buses</a>
        <a href="<%= request.getContextPath() %>/schedules"    class="nav-link">🗓️ Schedules</a>
        <a href="<%= request.getContextPath() %>/routes"       class="nav-link">🗺️ Routes</a>
        <a href="<%= request.getContextPath() %>/cancellation" class="nav-link">❌ Cancellation</a>
        <a href="<%= request.getContextPath() %>/logout"       class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top:2rem;">
    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:1.5rem; flex-wrap:wrap; gap:1rem;">
        <div>
            <h1 style="font-size:1.5rem; font-weight:800; color: var(--primary-blue);">📅 Campus Events</h1>
            <p style="color: var(--text-secondary); font-size:0.875rem; margin-top:0.25rem;">
                Create, reschedule, or cancel campus events requiring dedicated transportation services.
            </p>
        </div>
        <button class="btn btn-primary" onclick="openModal('createEventModal')">
            + Create New Event
        </button>
    </div>

    <!-- Events Table -->
    <div class="card">
        <div class="card-header">
            <h3 class="card-title">Events Directory</h3>
            <span class="badge badge-primary"><%= events != null ? events.size() : 0 %> Events</span>
        </div>

        <% if (events == null || events.isEmpty()) { %>
            <div class="empty-state">
                <div class="empty-state-icon">📅</div>
                <div class="empty-state-text">No events created yet</div>
                <div class="empty-state-subtext">Click "+ Create New Event" above to add an event.</div>
            </div>
        <% } else { %>
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th style="width: 8%;">ID</th>
                        <th style="width: 30%;">Event Details</th>
                        <th style="width: 20%;">Venue</th>
                        <th style="width: 15%;">Date & Time</th>
                        <th style="width: 12%;">Status</th>
                        <th style="width: 15%; text-align: right;">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Event event : events) { %>
                    <tr>
                        <td><code>#<%= event.getEventId() %></code></td>
                        <td>
                            <strong style="color: var(--primary-blue); font-size: 0.95rem;"><%= event.getEventName() %></strong>
                            <% if (event.getDescription() != null && !event.getDescription().isEmpty()) { %>
                            <div style="font-size:0.8rem; color: var(--text-muted); margin-top:0.2rem;">
                                <%= event.getDescription() %>
                            </div>
                            <% } %>
                        </td>
                        <td>📍 <%= event.getVenue() != null ? event.getVenue() : "Campus" %></td>
                        <td>
                            <div><strong><%= event.getEventDate() != null ? event.getEventDate().toString() : "TBD" %></strong></div>
                            <div style="font-size:0.8rem; color: var(--text-muted);"><%= event.getEventTime() != null ? event.getEventTime() : "" %></div>
                        </td>
                        <td>
                            <% if ("ACTIVE".equalsIgnoreCase(event.getStatus())) { %>
                                <span class="badge badge-success">ACTIVE</span>
                            <% } else { %>
                                <span class="badge badge-danger">CANCELLED</span>
                            <% } %>
                        </td>
                        <td style="text-align: right;">
                            <div style="display:flex; gap:0.4rem; justify-content: flex-end;">
                                <button type="button" class="btn btn-secondary btn-sm"
                                        onclick="openEditEventModal(<%= event.getEventId() %>, '<%= event.getEventName().replace("'", "\\'") %>', '<%= event.getDescription() != null ? event.getDescription().replace("'", "\\'").replace("\n", " ") : "" %>', '<%= event.getVenue() != null ? event.getVenue().replace("'", "\\'") : "" %>', '<%= event.getEventDate() != null ? event.getEventDate().toString() : "" %>', '<%= event.getEventTime() != null ? event.getEventTime() : "" %>')">
                                    Edit
                                </button>
                            <% if ("ACTIVE".equalsIgnoreCase(event.getStatus())) { %>
                                <form action="<%= request.getContextPath() %>/events" method="post" style="display:inline;"
                                      onsubmit="return confirm('Cancel event <%= event.getEventName() %>? All assigned bus schedules will be notified.')">
                                    <input type="hidden" name="action"  value="cancel">
                                    <input type="hidden" name="eventId" value="<%= event.getEventId() %>">
                                    <button type="submit" class="btn btn-secondary btn-sm" style="color: #b91c1c;">
                                        Cancel
                                    </button>
                                </form>
                            <% } %>
                                <form action="<%= request.getContextPath() %>/events" method="post" style="display:inline;"
                                      onsubmit="return confirm('Permanently delete this event?')">
                                    <input type="hidden" name="action"  value="delete">
                                    <input type="hidden" name="eventId" value="<%= event.getEventId() %>">
                                    <button type="submit" class="btn btn-danger btn-sm">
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

<!-- CREATE EVENT MODAL -->
<div class="modal" id="createEventModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Create New Campus Event</h3>
            <button class="modal-close" onclick="closeModal('createEventModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/events" method="post">
            <input type="hidden" name="action" value="create">

            <div class="form-group">
                <label class="form-label" for="ev_name">Event Name *</label>
                <input type="text" id="ev_name" name="eventName" class="form-control" placeholder="e.g. Annual Tech Fest 2026" required>
            </div>
            <div class="form-group">
                <label class="form-label" for="ev_desc">Description</label>
                <textarea id="ev_desc" name="description" class="form-control" rows="2" placeholder="Brief event summary..."></textarea>
            </div>
            <div class="form-group">
                <label class="form-label" for="ev_venue">Venue *</label>
                <input type="text" id="ev_venue" name="venue" class="form-control" placeholder="e.g. Main Auditorium, Hubballi" required>
            </div>
            <div class="grid grid-2" style="gap: 1rem; margin-bottom: 0;">
                <div class="form-group">
                    <label class="form-label" for="ev_date">Event Date *</label>
                    <input type="date" id="ev_date" name="eventDate" class="form-control" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="ev_time">Event Time</label>
                    <input type="time" id="ev_time" name="eventTime" class="form-control">
                </div>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('createEventModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Create Event</button>
            </div>
        </form>
    </div>
</div>

<!-- EDIT EVENT MODAL -->
<div class="modal" id="editEventModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Edit Campus Event</h3>
            <button class="modal-close" onclick="closeModal('editEventModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/events" method="post">
            <input type="hidden" name="action" value="update">
            <input type="hidden" id="edit_ev_id" name="eventId">

            <div class="form-group">
                <label class="form-label" for="edit_ev_name">Event Name *</label>
                <input type="text" id="edit_ev_name" name="eventName" class="form-control" required>
            </div>
            <div class="form-group">
                <label class="form-label" for="edit_ev_desc">Description</label>
                <textarea id="edit_ev_desc" name="description" class="form-control" rows="2"></textarea>
            </div>
            <div class="form-group">
                <label class="form-label" for="edit_ev_venue">Venue *</label>
                <input type="text" id="edit_ev_venue" name="venue" class="form-control" required>
            </div>
            <div class="grid grid-2" style="gap: 1rem; margin-bottom: 0;">
                <div class="form-group">
                    <label class="form-label" for="edit_ev_date">Event Date *</label>
                    <input type="date" id="edit_ev_date" name="eventDate" class="form-control" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="edit_ev_time">Event Time</label>
                    <input type="time" id="edit_ev_time" name="eventTime" class="form-control">
                </div>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('editEventModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Changes</button>
            </div>
        </form>
    </div>
</div>

<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    KLE Technological University &bull; Smart Campus Event Transportation System
</footer>

<script src="<%= request.getContextPath() %>/js/main.js"></script>
<script>
function openEditEventModal(id, name, desc, venue, date, time) {
    document.getElementById('edit_ev_id').value = id;
    document.getElementById('edit_ev_name').value = name;
    document.getElementById('edit_ev_desc').value = desc;
    document.getElementById('edit_ev_venue').value = venue;
    document.getElementById('edit_ev_date').value = date;
    document.getElementById('edit_ev_time').value = time;
    openModal('editEventModal');
}
</script>
</body>
</html>
