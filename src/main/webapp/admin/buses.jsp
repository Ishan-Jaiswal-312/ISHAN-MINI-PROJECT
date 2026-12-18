<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.smartcampus.model.Bus" %>
<%
    List<Bus> buses = (List<Bus>) request.getAttribute("buses");
    String role = (String) session.getAttribute("role");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <title>Manage Buses | Smart Campus Transport</title>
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
        <a href="<%= request.getContextPath() %>/buses"        class="nav-link active">🚌 Buses</a>
        <a href="<%= request.getContextPath() %>/schedules"    class="nav-link">🗓️ Schedules</a>
        <a href="<%= request.getContextPath() %>/routes"       class="nav-link">🗺️ Routes</a>
        <a href="<%= request.getContextPath() %>/cancellation" class="nav-link">❌ Cancellation</a>
        <a href="<%= request.getContextPath() %>/logout"       class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top:2rem;">
    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:1.5rem;">
        <div>
            <h1 style="font-size:1.5rem; font-weight:800; color: var(--primary-blue);">🚌 Manage Fleet Buses</h1>
            <p style="color: var(--text-secondary); font-size:0.875rem; margin-top:0.25rem;">
                Register and manage campus buses identified as Bus 1, Bus 2, Bus 3, etc.
            </p>
        </div>
        <button class="btn btn-primary" onclick="openModal('addBusModal')">+ Add New Bus</button>
    </div>

    <!-- Bus Fleet Table -->
    <div class="card">
        <div class="card-header">
            <h3 class="card-title">Campus Bus Fleet Directory</h3>
            <span class="badge badge-primary"><%= buses != null ? buses.size() : 0 %> Registered Buses</span>
        </div>

        <% if (buses == null || buses.isEmpty()) { %>
            <div class="empty-state">
                <div class="empty-state-icon">🚌</div>
                <div class="empty-state-text">No buses registered yet</div>
                <div class="empty-state-subtext">Click "+ Add New Bus" above to add Bus 1, Bus 2, etc.</div>
            </div>
        <% } else { %>
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th style="width: 10%;">ID</th>
                        <th style="width: 25%;">Bus Identifier</th>
                        <th style="width: 30%;">Assigned Driver</th>
                        <th style="width: 20%;">Current Status</th>
                        <th style="width: 15%; text-align: right;">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Bus bus : buses) { %>
                    <tr>
                        <td><code>#<%= bus.getBusId() %></code></td>
                        <td>
                            <strong style="color: var(--primary-blue); font-size: 1rem;">
                                🚌 <%= bus.getBusNumber() %>
                            </strong>
                        </td>
                        <td>
                            <div><strong>👨‍✈️ <%= bus.getDriverName() != null ? bus.getDriverName() : "Unassigned" %></strong></div>
                            <% if (bus.getDriverPhone() != null && !bus.getDriverPhone().isEmpty()) { %>
                                <div style="font-size: 0.8rem; color: var(--text-muted);">📞 <%= bus.getDriverPhone() %></div>
                            <% } %>
                        </td>
                        <td>
                            <% String st = bus.getStatus();
                               if ("AVAILABLE".equalsIgnoreCase(st)) { %><span class="badge badge-success">AVAILABLE</span>
                            <% } else if ("ASSIGNED".equalsIgnoreCase(st)) { %><span class="badge badge-primary">ASSIGNED</span>
                            <% } else if ("CANCELLED".equalsIgnoreCase(st)) { %><span class="badge badge-danger">CANCELLED</span>
                            <% } else { %><span class="badge badge-warning"><%= st %></span><% } %>
                        </td>
                        <td style="text-align: right;">
                            <div style="display: flex; gap: 0.35rem; justify-content: flex-end;">
                                <button class="btn btn-secondary btn-sm"
                                        onclick="openEditBusModal(<%= bus.getBusId() %>, '<%= bus.getBusNumber() %>', '<%= bus.getDriverName() != null ? bus.getDriverName() : "" %>', '<%= bus.getDriverPhone() != null ? bus.getDriverPhone() : "" %>', '<%= bus.getStatus() %>')">
                                    Edit
                                </button>
                                <form action="<%= request.getContextPath() %>/buses" method="post" style="display:inline;" onsubmit="return confirm('Are you sure you want to delete <%= bus.getBusNumber() %>?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="busId" value="<%= bus.getBusId() %>">
                                    <button type="submit" class="btn btn-danger btn-sm">Delete</button>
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

<!-- Add Bus Modal -->
<div class="modal" id="addBusModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Register New Bus</h3>
            <button class="modal-close" onclick="closeModal('addBusModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/buses" method="post">
            <input type="hidden" name="action" value="create">
            <div class="form-group">
                <label class="form-label" for="add_busNumber">Bus Identifier</label>
                <input type="text" id="add_busNumber" name="busNumber" class="form-control" placeholder="e.g. Bus 1, Bus 2, Bus 3" required>
                <small style="color: var(--text-muted); font-size: 0.8rem;">Identify buses consistently as Bus 1, Bus 2, Bus 3, etc.</small>
            </div>
            <div class="form-group">
                <label class="form-label" for="add_driverName">Driver Name</label>
                <input type="text" id="add_driverName" name="driverName" class="form-control" placeholder="Driver full name" required>
            </div>
            <div class="form-group">
                <label class="form-label" for="add_driverPhone">Driver Phone Number</label>
                <input type="tel" id="add_driverPhone" name="driverPhone" class="form-control" placeholder="e.g. +91 9876543210">
            </div>
            <div class="form-group">
                <label class="form-label" for="add_status">Initial Bus Status</label>
                <select id="add_status" name="status" class="form-control">
                    <option value="AVAILABLE" selected>AVAILABLE</option>
                    <option value="ASSIGNED">ASSIGNED</option>
                    <option value="MAINTENANCE">MAINTENANCE</option>
                </select>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('addBusModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Bus</button>
            </div>
        </form>
    </div>
</div>

<!-- Edit Bus Modal -->
<div class="modal" id="editBusModal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 class="modal-title">Edit Bus Details</h3>
            <button class="modal-close" onclick="closeModal('editBusModal')">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/buses" method="post">
            <input type="hidden" name="action" value="update">
            <input type="hidden" id="edit_busId" name="busId">
            <div class="form-group">
                <label class="form-label" for="edit_busNumber">Bus Identifier</label>
                <input type="text" id="edit_busNumber" name="busNumber" class="form-control" required>
            </div>
            <div class="form-group">
                <label class="form-label" for="edit_driverName">Driver Name</label>
                <input type="text" id="edit_driverName" name="driverName" class="form-control" required>
            </div>
            <div class="form-group">
                <label class="form-label" for="edit_driverPhone">Driver Phone Number</label>
                <input type="tel" id="edit_driverPhone" name="driverPhone" class="form-control">
            </div>
            <div class="form-group">
                <label class="form-label" for="edit_status">Bus Status</label>
                <select id="edit_status" name="status" class="form-control">
                    <option value="AVAILABLE">AVAILABLE</option>
                    <option value="ASSIGNED">ASSIGNED</option>
                    <option value="CANCELLED">CANCELLED</option>
                    <option value="MAINTENANCE">MAINTENANCE</option>
                </select>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:0.5rem; margin-top:1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal('editBusModal')">Cancel</button>
                <button type="submit" class="btn btn-primary">Update Bus</button>
            </div>
        </form>
    </div>
</div>

<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    KLE Technological University &bull; Smart Campus Event Transportation System
</footer>

<script src="<%= request.getContextPath() %>/js/main.js"></script>
<script>
function openEditBusModal(id, number, driver, phone, status) {
    document.getElementById('edit_busId').value = id;
    document.getElementById('edit_busNumber').value = number;
    document.getElementById('edit_driverName').value = driver;
    document.getElementById('edit_driverPhone').value = phone;
    document.getElementById('edit_status').value = status;
    openModal('editBusModal');
}
</script>
</body>
</html>
