<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.smartcampus.model.*" %>
<%@ page import="com.smartcampus.model.SearchResult.BusPassingInfo" %>
<%
    Event    event    = (Event)    request.getAttribute("event");
    Schedule schedule = (Schedule) request.getAttribute("schedule");
    Bus      bus      = (Bus)      request.getAttribute("bus");
    Route    route    = (Route)    request.getAttribute("route");
    List<Stop> stops  = (List<Stop>) request.getAttribute("stops");
    List<GPSLocation> gpsLocs = (List<GPSLocation>) request.getAttribute("gpsLocs");
    boolean  hasGPS   = Boolean.TRUE.equals(request.getAttribute("hasGPS"));
    Bus replacementBus = (Bus) request.getAttribute("replacementBus");
    List<BusPassingInfo> alternativeBuses = (List<BusPassingInfo>) request.getAttribute("alternativeBuses");

    // Prepare first GPS location for map initialization
    GPSLocation firstGPS = (hasGPS && gpsLocs != null && !gpsLocs.isEmpty()) ? gpsLocs.get(0) : null;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <% if (bus != null) { %>
        <meta name="bus-id"     content="<%= bus.getBusId() %>">
        <meta name="bus-number" content="<%= bus.getBusNumber() %>">
    <% } %>
    <title>Bus Transit & GPS Tracking | Smart Campus Transport</title>

    <!-- Leaflet.js CSS for open-source map (No Google Maps API Key required) -->
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" crossorigin=""/>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        #gps-map {
            height: 420px;
            border-radius: var(--border-radius);
            overflow: hidden;
            border: 1px solid var(--border-color);
            background-color: #f1f5f9;
        }
        .gps-status-bar {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            padding: 0.75rem 1rem;
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius);
            margin-bottom: 0.75rem;
            font-size: 0.85rem;
        }
        .gps-dot {
            width: 10px; height: 10px;
            border-radius: 50%;
            background: #16a34a;
            flex-shrink: 0;
        }
        .info-pill {
            background-color: #f8fafc;
            border: 1px solid var(--border-color);
            padding: 0.75rem 1rem;
            border-radius: var(--border-radius);
        }
    </style>
</head>
<body>

<!-- Navigation -->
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
        <a href="<%= request.getContextPath() %>/notifications" class="nav-link">🔔 Notifications</a>
        <a href="<%= request.getContextPath() %>/logout" class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top: 1.5rem;">

    <!-- Back button -->
    <div style="margin-bottom: 1.25rem;">
        <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-secondary btn-sm">
            ← Back to Search & Events
        </a>
    </div>

    <!-- Event Header Card -->
    <% if (event != null) { %>
    <div class="card" style="border-left: 5px solid var(--primary-blue);">
        <div style="display: flex; justify-content: space-between; align-items: flex-start; flex-wrap: wrap; gap: 1rem;">
            <div>
                <span class="badge badge-primary" style="margin-bottom: 0.35rem;">CAMPUS EVENT</span>
                <h1 style="font-size: 1.5rem; font-weight: 800; color: var(--primary-blue); margin: 0.25rem 0;">
                    🎉 <%= event.getEventName() %>
                </h1>
                <div style="display: flex; flex-wrap: wrap; gap: 1.25rem; font-size: 0.9rem; color: var(--text-secondary); margin-top: 0.5rem;">
                    <span>📍 <strong>Venue:</strong> <%= event.getVenue() %></span>
                    <span>📆 <strong>Date:</strong> <%= event.getEventDate() %></span>
                    <span>⏰ <strong>Time:</strong> <%= event.getEventTime() %></span>
                </div>
            </div>
            <div>
                <span class="badge badge-success"><%= event.getStatus() %></span>
            </div>
        </div>
    </div>
    <% } %>

    <% if (schedule == null || bus == null) { %>
        <!-- No bus assigned -->
        <div class="empty-state card">
            <div class="empty-state-icon">🚫</div>
            <div class="empty-state-text">No bus assigned to this event schedule yet</div>
            <div class="empty-state-subtext">
                The transportation coordinator is finalizing the fleet schedule. Please check back shortly.
            </div>
            <div style="margin-top: 1rem;">
                <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-primary">
                    ← Return to Dashboard
                </a>
            </div>
        </div>
    <% } else { %>

    <!-- Cancellation Notice & Alternative Recommendations -->
    <% if ("CANCELLED".equalsIgnoreCase(bus.getStatus())) { %>
        <div class="alert alert-error" style="margin-bottom: 1.5rem; padding: 1.25rem;">
            <div>
                <div style="font-size: 1.1rem; font-weight: 800;">⚠️ Bus Service Notice: <%= bus.getBusNumber() %> is CANCELLED</div>
                <p style="margin-top: 0.35rem; font-size: 0.95rem; line-height: 1.4;">
                    The scheduled transit for <strong><%= bus.getBusNumber() %></strong> has been marked as cancelled. Please review the replacement bus and alternative travel options below.
                </p>
            </div>
        </div>

        <% if (replacementBus != null) { %>
            <!-- Official Replacement Bus Card -->
            <div class="card" style="border: 2px solid #16a34a; background: #f0fdf4; margin-bottom: 1.5rem;">
                <div class="card-header" style="border-bottom: 1px solid #bbf7d0; padding-bottom: 0.75rem;">
                    <div>
                        <span class="badge badge-success" style="font-size: 0.75rem;">DISPATCHED</span>
                        <h2 style="font-size: 1.25rem; font-weight: 800; color: #166534; margin: 0.25rem 0 0 0;">
                            🔄 Official Replacement: <%= replacementBus.getBusNumber() %>
                        </h2>
                    </div>
                    <span style="font-size: 0.85rem; font-weight: 700; color: #166534;">RUNNING SCHEDULED ROUTE</span>
                </div>
                <div class="grid grid-2" style="gap: 1rem; margin-top: 1rem;">
                    <div style="background: #ffffff; padding: 0.75rem 1rem; border-radius: var(--border-radius); border: 1px solid #bbf7d0;">
                        <div style="font-size: 0.75rem; color: #166534; text-transform: uppercase; font-weight: 600;">Replacement Driver</div>
                        <div style="font-weight: 700; font-size: 1rem; color: #166534; margin-top: 0.15rem;">
                            👨‍✈️ <%= replacementBus.getDriverName() != null ? replacementBus.getDriverName() : "Assigned Driver" %>
                        </div>
                        <% if (replacementBus.getDriverPhone() != null && !replacementBus.getDriverPhone().isEmpty()) { %>
                            <div style="font-size: 0.8rem; color: #047857; margin-top: 0.2rem;">📞 <%= replacementBus.getDriverPhone() %></div>
                        <% } %>
                    </div>
                    <div style="background: #ffffff; padding: 0.75rem 1rem; border-radius: var(--border-radius); border: 1px solid #bbf7d0;">
                        <div style="font-size: 0.75rem; color: #166534; text-transform: uppercase; font-weight: 600;">Service Status</div>
                        <div style="font-weight: 700; font-size: 1rem; color: #16a34a; margin-top: 0.15rem;">
                            🟢 ACTIVE & ON-TIME
                        </div>
                        <div style="font-size: 0.8rem; color: #047857; margin-top: 0.2rem;">Serving all route stops with original timings.</div>
                    </div>
                </div>
                <div style="margin-top: 1rem; text-align: right;">
                    <a href="<%= request.getContextPath() %>/student/search?query=<%= replacementBus.getBusNumber().replace(" ", "+") %>" class="btn btn-success" style="font-weight: 700;">
                        🔍 View <%= replacementBus.getBusNumber() %> Live Transit & Stops
                    </a>
                </div>
            </div>
        <% } %>

        <% if (alternativeBuses != null && !alternativeBuses.isEmpty()) { %>
            <!-- Alternative Buses Card -->
            <div class="card" style="border: 1px solid var(--border-color); background: #ffffff; margin-bottom: 1.5rem;">
                <div class="card-header" style="padding-bottom: 0.75rem;">
                    <div>
                        <h3 class="card-title" style="color: var(--primary-blue);">🔀 Recommended Alternative Buses & Routes</h3>
                        <p style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.2rem;">
                            Other active campus fleet vehicles operating nearby or connecting to the campus:
                        </p>
                    </div>
                </div>
                <div style="display: flex; flex-direction: column; gap: 0.65rem; margin-top: 0.5rem;">
                    <% for (BusPassingInfo alt : alternativeBuses) { %>
                        <div style="display: flex; justify-content: space-between; align-items: center; background: #f8fafc; border: 1px solid var(--border-color); border-radius: var(--border-radius); padding: 0.75rem 1rem;">
                            <div>
                                <strong style="font-size: 1.05rem; color: var(--primary-blue);">🚌 <%= alt.getBus() != null ? alt.getBus().getBusNumber() : "Bus" %></strong>
                                <div style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.2rem;">
                                    Route: <strong><%= alt.getRoute() != null ? alt.getRoute().getRouteName() : "Campus Route" %></strong> 
                                    (<%= alt.getRoute() != null ? alt.getRoute().getOrigin() + " → " + alt.getRoute().getDestination() : "Campus" %>)
                                </div>
                            </div>
                            <div style="text-align: right;">
                                <div style="font-weight: 700; color: #16a34a; font-size: 0.9rem;">
                                    Arr: <%= alt.getArrivalTime() != null ? alt.getArrivalTime() : "08:00 AM" %>
                                </div>
                                <div style="margin-top: 0.35rem;">
                                    <a href="<%= request.getContextPath() %>/student/search?query=<%= alt.getBus() != null ? alt.getBus().getBusNumber().replace(" ", "+") : "" %>" class="btn btn-secondary btn-sm" style="font-size: 0.8rem;">
                                        View Schedule
                                    </a>
                                </div>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>
        <% } %>
    <% } %>

    <div class="grid grid-2">

        <!-- LEFT: Bus & Route Stop Timings -->
        <div>
            <!-- Bus Summary Card -->
            <div class="card" style="margin-bottom: 1.5rem;">
                <div class="card-header">
                    <h3 class="card-title">🚌 Bus Information</h3>
                    <% if ("CANCELLED".equalsIgnoreCase(bus.getStatus())) { %>
                        <span class="badge badge-danger">CANCELLED</span>
                    <% } else { %>
                        <span class="badge badge-success">ACTIVE</span>
                    <% } %>
                </div>
                <div class="grid grid-2" style="gap: 1rem;">
                    <div class="info-pill">
                        <div style="font-size: 0.75rem; color: var(--text-muted); text-transform: uppercase;">Bus Number</div>
                        <div style="font-weight: 800; font-size: 1.2rem; color: var(--primary-blue);">
                            <%= bus.getBusNumber() %>
                        </div>
                    </div>
                    <div class="info-pill">
                        <div style="font-size: 0.75rem; color: var(--text-muted); text-transform: uppercase;">Driver</div>
                        <div style="font-weight: 700; font-size: 1rem;">
                            👨‍✈️ <%= bus.getDriverName() != null ? bus.getDriverName() : "Assigned Driver" %>
                        </div>
                        <% if (bus.getDriverPhone() != null && !bus.getDriverPhone().isEmpty()) { %>
                            <div style="font-size: 0.8rem; color: var(--text-secondary);">📞 <%= bus.getDriverPhone() %></div>
                        <% } %>
                    </div>
                </div>

                <div style="margin-top: 1rem; padding: 0.75rem 1rem; background-color: var(--accent-blue-subtle); border-radius: var(--border-radius); font-size: 0.875rem;">
                    <div>⏰ <strong>Departure:</strong> <%= schedule.getDepartureTime() %> &bull; <strong>Scheduled Arrival:</strong> <%= schedule.getArrivalTime() %></div>
                    <div style="margin-top: 0.25rem;">📅 <strong>Schedule Date:</strong> <%= schedule.getScheduleDate() %></div>
                </div>
            </div>

            <!-- Route & Stop-Wise Arrival Timings Card -->
            <% if (route != null) { %>
            <div class="card">
                <div class="card-header">
                    <div>
                        <h3 class="card-title">🗺️ Route: <%= route.getRouteName() %></h3>
                        <p style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.2rem;">
                            <%= route.getOrigin() %> → <%= route.getDestination() %>
                        </p>
                    </div>
                </div>

                <div style="margin-bottom: 0.5rem;">
                    <div style="font-size: 0.85rem; font-weight: 700; color: var(--text-secondary); text-transform: uppercase; margin-bottom: 0.5rem; letter-spacing: 0.05em;">
                        Stop-by-Stop Arrival Timings
                    </div>

                    <% if (stops != null && !stops.isEmpty()) { %>
                        <div class="table-container">
                            <table class="table">
                                <thead>
                                    <tr>
                                        <th style="width: 15%;">#</th>
                                        <th>Bus Stop</th>
                                        <th style="width: 35%;">Arrival Time</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% int idx = 1; for (Stop s : stops) { %>
                                        <tr>
                                            <td>
                                                <span class="stop-item-badge" style="width: 24px; height: 24px; line-height: 24px; font-size: 0.75rem;">
                                                    <%= idx++ %>
                                                </span>
                                            </td>
                                            <td>
                                                <strong style="font-size: 0.95rem;"><%= s.getStopName() %></strong>
                                                <% if (s.getLocation() != null && !s.getLocation().isEmpty()) { %>
                                                    <div style="font-size: 0.75rem; color: var(--text-muted);"><%= s.getLocation() %></div>
                                                <% } %>
                                            </td>
                                            <td style="color: var(--primary-blue); font-weight: 700; font-size: 0.95rem;">
                                                <%= s.getArrivalTime() != null ? s.getArrivalTime() : "Scheduled" %>
                                            </td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } else { %>
                        <p style="font-size: 0.85rem; color: var(--text-muted); font-style: italic;">No intermediate stops configured for this route.</p>
                    <% } %>
                </div>
            </div>
            <% } %>
        </div>

        <!-- RIGHT: Live Map GPS Tracking -->
        <div>
            <div class="card">
                <div class="card-header">
                    <h3 class="card-title">📡 Live Bus Location Tracking</h3>
                    <span class="badge badge-primary">OpenStreetMap / Leaflet</span>
                </div>

                <!-- GPS Status Bar -->
                <div class="gps-status-bar">
                    <div class="gps-dot" id="gps-dot"></div>
                    <span id="gps-status-text" style="font-weight: 600;">Connecting to GPS updates...</span>
                    <span style="margin-left: auto; color: var(--text-muted); font-size: 0.8rem;" id="gps-last-update"></span>
                </div>

                <!-- Leaflet Map Container -->
                <div id="gps-map"></div>

                <!-- Live Coordinates Display -->
                <div class="grid grid-3" style="gap: 0.5rem; margin-top: 1rem;">
                    <div style="text-align: center; padding: 0.6rem; background: #f8fafc; border: 1px solid var(--border-color); border-radius: var(--border-radius);">
                        <div style="font-size: 0.7rem; color: var(--text-muted); text-transform: uppercase;">Latitude</div>
                        <div style="font-weight: 700; font-size: 0.85rem;" id="coord-lat">
                            <%= firstGPS != null ? String.format("%.6f", firstGPS.getLatitude()) : "--" %>
                        </div>
                    </div>
                    <div style="text-align: center; padding: 0.6rem; background: #f8fafc; border: 1px solid var(--border-color); border-radius: var(--border-radius);">
                        <div style="font-size: 0.7rem; color: var(--text-muted); text-transform: uppercase;">Longitude</div>
                        <div style="font-weight: 700; font-size: 0.85rem;" id="coord-lng">
                            <%= firstGPS != null ? String.format("%.6f", firstGPS.getLongitude()) : "--" %>
                        </div>
                    </div>
                    <div style="text-align: center; padding: 0.6rem; background: #f8fafc; border: 1px solid var(--border-color); border-radius: var(--border-radius);">
                        <div style="font-size: 0.7rem; color: var(--text-muted); text-transform: uppercase;">Last Signal</div>
                        <div style="font-weight: 700; font-size: 0.85rem;" id="coord-time">--</div>
                    </div>
                </div>

                <div style="margin-top: 0.85rem; padding: 0.65rem 0.85rem; background-color: #f1f5f9; border-radius: var(--border-radius); font-size: 0.8rem; color: var(--text-secondary);">
                    ℹ️ <strong>Live Transit Note:</strong> Bus position updates automatically every 10 seconds via driver browser GPS.
                </div>
            </div>
        </div>

    </div>
    <% } %>

</div>

<!-- Leaflet.js + GPS Tracking -->
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" crossorigin=""></script>
<script src="<%= request.getContextPath() %>/js/main.js"></script>
<script src="<%= request.getContextPath() %>/js/gps-tracker.js"></script>
<script>
    window.addEventListener('load', function() {
        <% if (bus != null) { %>
            var busId = "<%= bus.getBusId() %>";
            var busNumber = "<%= bus.getBusNumber() %>";
            var initialLat = <%= firstGPS != null ? firstGPS.getLatitude() : 15.3647 %>;
            var initialLng = <%= firstGPS != null ? firstGPS.getLongitude() : 75.1240 %>;

            // Initialize map with OpenStreetMap tiles
            initStudentMap(initialLat, initialLng, busNumber);

            // Draw route stops if available
            <% if (stops != null && !stops.isEmpty()) { %>
                var routeStops = [
                    <% for (int i = 0; i < stops.size(); i++) {
                        Stop s = stops.get(i); %>
                    {
                        stopName: '<%= s.getStopName() %>', 
                        latitude: <%= s.getLatitude() %>, 
                        longitude: <%= s.getLongitude() %>,
                        arrivalTime: '<%= s.getArrivalTime() != null ? s.getArrivalTime() : "" %>'
                    }<%= (i < stops.size()-1) ? "," : "" %>
                    <% } %>
                ];
                if (typeof drawRouteOnMap === 'function') {
                    drawRouteOnMap(routeStops, gpsMap);
                }
            <% } %>

            // Start polling GPS location
            startGPSPolling(busId, busNumber, 10000);
        <% } %>
    });
</script>

</body>
</html>
