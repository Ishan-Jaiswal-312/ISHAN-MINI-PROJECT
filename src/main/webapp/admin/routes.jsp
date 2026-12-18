<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.smartcampus.model.Route" %>
<%@ page import="com.smartcampus.model.Stop" %>
<%
    List<Route> routes = (List<Route>) request.getAttribute("routes");
    Map<Integer, List<Stop>> routeStopsMap = (Map<Integer, List<Stop>>) request.getAttribute("routeStopsMap");
    List<Stop> allStops = (List<Stop>) request.getAttribute("allStops");
    String role = (String) session.getAttribute("role");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <title>Manage Routes & Stops | Smart Campus Transport</title>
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
        <a href="<%= request.getContextPath() %>/routes"       class="nav-link active">🗺️ Routes</a>
        <a href="<%= request.getContextPath() %>/cancellation" class="nav-link">❌ Cancellation</a>
        <a href="<%= request.getContextPath() %>/logout"       class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top:2rem;">
    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:1.5rem; flex-wrap:wrap; gap:1rem;">
        <div>
            <h1 style="font-size:1.5rem; font-weight:800; color: var(--primary-blue);">🗺️ Manage Routes & Stop Timings</h1>
            <p style="color: var(--text-secondary); font-size:0.875rem; margin-top:0.25rem;">
                Configure transit routes and assign individual arrival times for each stop along the route.
            </p>
        </div>
        <div style="display:flex; gap:0.5rem;">
            <button class="btn btn-secondary" onclick="openModal('createStopModal')">+ Create New Stop</button>
            <button class="btn btn-primary" onclick="openModal('addRouteModal')">+ Create Route</button>
        </div>
    </div>

    <!-- Routes Listing -->
    <% if (routes == null || routes.isEmpty()) { %>
        <div class="empty-state card">
            <div class="empty-state-icon">🗺️</div>
            <div class="empty-state-text">No routes created yet</div>
            <div class="empty-state-subtext">Click "+ Create Route" above to set up bus paths and intermediate stops.</div>
        </div>
    <% } else { %>
        <% for (Route r : routes) { 
            List<Stop> stops = routeStopsMap != null ? routeStopsMap.get(r.getRouteId()) : null;
        %>
            <div class="card" style="margin-bottom:2rem;">
                <div class="card-header" style="flex-wrap: wrap; gap: 0.75rem;">
                    <div>
                        <h2 class="card-title" style="font-size: 1.25rem;">
                            🗺️ <%= r.getRouteName() %>
                        </h2>
                        <div style="font-size:0.875rem; color: var(--text-secondary); margin-top:0.25rem;">
                            <strong>Origin:</strong> <%= r.getOrigin() %> &bull; <strong>Destination:</strong> <%= r.getDestination() %>
                        </div>
                        <% if (r.getDescription() != null && !r.getDescription().isEmpty()) { %>
                            <div style="font-size:0.8rem; color: var(--text-muted); margin-top:0.25rem;">
                                <%= r.getDescription() %>
                            </div>
                        <% } %>
                    </div>
                    <div style="display:flex; gap:0.5rem; align-items:center;">
                        <button class="btn btn-primary btn-sm" onclick="openAddStopToRouteModal(<%= r.getRouteId() %>, '<%= r.getRouteName() %>')">
                            + Add Stop to Route
                        </button>
                        <form action="<%= request.getContextPath() %>/routes" method="post" style="display:inline;" onsubmit="return confirm('Delete route <%= r.getRouteName() %>?');">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="routeId" value="<%= r.getRouteId() %>">
                            <button type="submit" class="btn btn-danger btn-sm">Delete Route</button>
                        </form>
                    </div>
                </div>

                <!-- Stops and Timings Table -->
                <div style="margin-top: 1rem;">
                    <h4 style="font-size:0.9rem; font-weight:700; color: var(--text-secondary); text-transform: uppercase; margin-bottom: 0.5rem; letter-spacing: 0.05em;">
                        Stop Sequence & Individual Arrival Timings
                    </h4>

                    <% if (stops == null || stops.isEmpty()) { %>
                        <div style="padding: 1.5rem; text-align: center; background-color: #f8fafc; border-radius: var(--border-radius); border: 1px dashed var(--border-color); font-size: 0.875rem; color: var(--text-muted);">
                            No intermediate stops linked to this route yet. Click "+ Add Stop to Route" to add stops like Mahantesh Nagar, Kanabargi, CBT, etc.
                        </div>
                    <% } else { %>
                        <div class="table-container">
                            <table class="table">
                                <thead>
                                    <tr>
                                        <th style="width: 10%;">Order</th>
                                        <th style="width: 35%;">Bus Stop Name</th>
                                        <th style="width: 25%;">Scheduled Arrival Time</th>
                                        <th style="width: 30%; text-align: right;">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% int order = 1; for (Stop s : stops) { %>
                                        <tr>
                                            <td>
                                                <span class="stop-item-badge" style="width: 26px; height: 26px; line-height: 26px;">
                                                    <%= order++ %>
                                                </span>
                                            </td>
                                            <td>
                                                <strong style="font-size: 0.95rem; color: var(--text-primary);"><%= s.getStopName() %></strong>
                                                <% if (s.getLocation() != null && !s.getLocation().isEmpty()) { %>
                                                    <div style="font-size: 0.8rem; color: var(--text-muted);"><%= s.getLocation() %></div>
                                                <% } %>
                                            </td>
                                            <td>
                                                <span style="font-weight: 700; color: var(--primary-blue); font-size: 0.95rem; background: var(--accent-blue-subtle); padding: 0.25rem 0.6rem; border-radius: 4px; display: inline-block;">
                                                    ⏱️ <%= s.getArrivalTime() != null ? s.getArrivalTime() : "Not set" %>
                                                </span>
                                            </td>
                                            <td style="text-align: right;">
                                                <div style="display:flex; gap:0.4rem; justify-content: flex-end;">
                                                    <button class="btn btn-secondary btn-sm"
                                                            onclick="openEditTimingModal(<%= r.getRouteId() %>, <%= s.getStopId() %>, '<%= s.getStopName() %>', '<%= s.getArrivalTime() != null ? s.getArrivalTime() : "07:30 AM" %>', <%= order - 1 %>)">
                                                        ✏️ Edit Timing
                                                    </button>
                                                    <form action="<%= request.getContextPath() %>/routes" method="post" style="display:inline;" onsubmit="return confirm('Remove stop <%= s.getStopName() %> from this route?');">
                                                        <input type="hidden" name="action" value="removestop">
                                                        <input type="hidden" name="routeId" value="<%= r.getRouteId() %>">
                                                        <input type="hidden" name="stopId" value="<%= s.getStopId() %>">
                                                        <button type="submit" class="btn btn-danger btn-sm">Remove</button>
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
        <% } %>
    <% } %>
</div>

<!-- Modal 1: Create Route -->
<div class="modal" id="addRouteModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Create New Bus Route</h3>
            <button class="modal-close" onclick="closeModal('addRouteModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/routes" method="post">
            <input type="hidden" name="action" value="create">
            <div class="form-group">
                <label class="form-label" for="routeName">Route Name</label>
                <input type="text" id="routeName" name="routeName" class="form-control" placeholder="e.g. Route 1 - Mahantesh Nagar to College" required>
            </div>
            <div class="grid grid-2" style="gap: 1rem; margin-bottom: 0;">
                <div class="form-group">
                    <label class="form-label" for="origin">Origin Stop</label>
                    <input type="text" id="origin" name="origin" class="form-control" placeholder="e.g. Mahantesh Nagar" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="destination">Destination</label>
                    <input type="text" id="destination" name="destination" class="form-control" placeholder="e.g. KLE Tech College" required>
                </div>
            </div>
            <div class="form-group">
                <label class="form-label" for="description">Route Description</label>
                <textarea id="description" name="description" class="form-control" rows="2" placeholder="Describe key transit waypoints"></textarea>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('addRouteModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Route</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal 2: Add Stop to Route with Individual Timing -->
<div class="modal" id="addStopToRouteModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Add Stop to Route</h3>
            <button class="modal-close" onclick="closeModal('addStopToRouteModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/routes" method="post">
            <input type="hidden" name="action" value="addstop">
            <input type="hidden" id="addStop_routeId" name="routeId">
            <p id="addStop_routeNameLabel" style="font-size:0.9rem; color:var(--text-secondary); margin-bottom:1rem;"></p>

            <div class="form-group">
                <label class="form-label" for="addStop_stopId">Select Bus Stop</label>
                <select id="addStop_stopId" name="stopId" class="form-control" required>
                    <% if (allStops != null) { 
                        for (Stop st : allStops) { %>
                            <option value="<%= st.getStopId() %>"><%= st.getStopName() %> (<%= st.getLocation() != null ? st.getLocation() : "Campus Stop" %>)</option>
                    <%  } 
                    } %>
                </select>
            </div>

            <div class="grid grid-2" style="gap: 1rem; margin-bottom: 0;">
                <div class="form-group">
                    <label class="form-label" for="addStop_stopOrder">Stop Sequence Order</label>
                    <input type="number" id="addStop_stopOrder" name="stopOrder" class="form-control" value="1" min="1" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="addStop_arrivalTime">Arrival Time</label>
                    <input type="text" id="addStop_arrivalTime" name="arrivalTime" class="form-control" placeholder="e.g. 07:15 AM" required>
                </div>
            </div>

            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('addStopToRouteModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Add Stop & Timing</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal 3: Edit Stop Timing -->
<div class="modal" id="editTimingModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Update Stop Arrival Timing</h3>
            <button class="modal-close" onclick="closeModal('editTimingModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/routes" method="post">
            <input type="hidden" name="action" value="updatestoptiming">
            <input type="hidden" id="editTiming_routeId" name="routeId">
            <input type="hidden" id="editTiming_stopId" name="stopId">

            <div class="form-group">
                <label class="form-label">Bus Stop</label>
                <input type="text" id="editTiming_stopName" class="form-control" readonly style="background:#f1f5f9;">
            </div>

            <div class="grid grid-2" style="gap: 1rem; margin-bottom: 0;">
                <div class="form-group">
                    <label class="form-label" for="editTiming_arrivalTime">Individual Arrival Time</label>
                    <input type="text" id="editTiming_arrivalTime" name="arrivalTime" class="form-control" placeholder="e.g. 07:25 AM" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="editTiming_stopOrder">Sequence Order</label>
                    <input type="number" id="editTiming_stopOrder" name="stopOrder" class="form-control" min="1" required>
                </div>
            </div>

            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('editTimingModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Timing</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal 4: Create Brand New Stop -->
<div class="modal" id="createStopModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Register New Campus Stop</h3>
            <button class="modal-close" onclick="closeModal('createStopModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/routes" method="post">
            <input type="hidden" name="action" value="createstop">
            <div class="form-group">
                <label class="form-label" for="new_stopName">Stop Name</label>
                <input type="text" id="new_stopName" name="stopName" class="form-control" placeholder="e.g. Kanabargi, Mahantesh Nagar, CBT" required>
            </div>
            <div class="form-group">
                <label class="form-label" for="new_location">Location Details / Landmark</label>
                <input type="text" id="new_location" name="location" class="form-control" placeholder="e.g. Near CBT Main Circle, Hubballi" required>
            </div>
            <div class="grid grid-2" style="gap: 1rem; margin-bottom: 0;">
                <div class="form-group">
                    <label class="form-label" for="new_latitude">Latitude</label>
                    <input type="number" step="0.000001" id="new_latitude" name="latitude" class="form-control" value="15.3647">
                </div>
                <div class="form-group">
                    <label class="form-label" for="new_longitude">Longitude</label>
                    <input type="number" step="0.000001" id="new_longitude" name="longitude" class="form-control" value="75.1240">
                </div>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('createStopModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Register Stop</button>
            </div>
        </form>
    </div>
</div>

<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    KLE Technological University &bull; Smart Campus Event Transportation System
</footer>

<script src="<%= request.getContextPath() %>/js/main.js"></script>
<script>
function openAddStopToRouteModal(routeId, routeName) {
    document.getElementById('addStop_routeId').value = routeId;
    document.getElementById('addStop_routeNameLabel').textContent = 'Configuring route: ' + routeName;
    openModal('addStopToRouteModal');
}

function openEditTimingModal(routeId, stopId, stopName, arrivalTime, order) {
    document.getElementById('editTiming_routeId').value = routeId;
    document.getElementById('editTiming_stopId').value = stopId;
    document.getElementById('editTiming_stopName').value = stopName;
    document.getElementById('editTiming_arrivalTime').value = arrivalTime;
    document.getElementById('editTiming_stopOrder').value = order;
    openModal('editTimingModal');
}
</script>
</body>
</html>
