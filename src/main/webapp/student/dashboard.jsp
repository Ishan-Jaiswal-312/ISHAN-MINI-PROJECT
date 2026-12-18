<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.smartcampus.model.Event" %>
<%@ page import="com.smartcampus.model.SearchResult" %>
<%@ page import="com.smartcampus.model.Stop" %>
<%@ page import="com.smartcampus.model.Bus" %>
<%@ page import="com.smartcampus.model.Route" %>
<%@ page import="com.smartcampus.model.Schedule" %>
<%
    String fullName   = (String) session.getAttribute("fullName");
    List<Event> events = (List<Event>) request.getAttribute("events");
    int unreadCount   = request.getAttribute("unreadCount") != null
                        ? (int) request.getAttribute("unreadCount") : 0;

    SearchResult searchResult = (SearchResult) request.getAttribute("searchResult");
    String searchQuery = (String) request.getAttribute("searchQuery");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <title>Student Portal | Smart Campus Transport</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .search-hero {
            background: linear-gradient(135deg, #0f2b5c 0%, #1e3a8a 100%);
            color: #ffffff;
            padding: 2.5rem 1.5rem;
            border-radius: var(--border-radius-lg);
            margin-bottom: 2rem;
            box-shadow: var(--shadow-md);
        }
        .search-hero h1 {
            font-size: 1.75rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
            color: #ffffff;
        }
        .search-hero p {
            color: #cbd5e1;
            font-size: 0.95rem;
            margin-bottom: 1.5rem;
        }
        .search-box-white {
            display: flex;
            gap: 0.5rem;
            background: #ffffff;
            padding: 0.35rem;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-lg);
        }
        .search-box-white input {
            flex: 1;
            border: none;
            outline: none;
            padding: 0.75rem 1rem;
            font-size: 1rem;
            border-radius: var(--border-radius-sm);
            color: var(--text-primary);
        }
        .search-box-white button {
            background-color: var(--primary-blue);
            color: #ffffff;
            border: none;
            padding: 0.75rem 1.75rem;
            font-size: 0.95rem;
            font-weight: 700;
            border-radius: var(--border-radius-sm);
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            transition: background-color 0.2s ease;
        }
        .search-box-white button:hover {
            background-color: var(--primary-blue-hover);
        }
        .result-section-title {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--primary-blue);
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        .timings-table th {
            background-color: #f1f5f9;
        }
    </style>
</head>
<body>

<!-- Navigation Bar -->
<header class="navbar">
    <div class="nav-brand">
        <span class="logo-icon">🚌</span>
        <div>
            <span>SmartCampus Transport</span>
            <span class="college-sub">KLE Technological University</span>
        </div>
    </div>
    <div class="nav-links">
        <a href="<%= request.getContextPath() %>/dashboard" class="nav-link active">🏠 Home</a>
        <a href="<%= request.getContextPath() %>/notifications" class="nav-link">
            🔔 Notifications
            <% if (unreadCount > 0) { %>
                <span class="badge badge-warning" style="margin-left:0.25rem;"><%= unreadCount %></span>
            <% } %>
        </a>
        <a href="<%= request.getContextPath() %>/logout" class="nav-link">🚪 Sign Out</a>
    </div>
</header>

<div class="container">

    <!-- Smart Search Hero Section -->
    <div class="search-hero" style="padding: 1.5rem 2rem;">
        <form action="<%= request.getContextPath() %>/student/search" method="get" class="search-box-white">
            <input 
                type="text" 
                name="query" 
                value="<%= searchQuery != null ? searchQuery : "" %>"
                placeholder="Enter Bus (e.g. Bus 1), Stop (e.g. Kanabargi), Route, or Event (e.g. TechFest)..."
                required
                autocomplete="off"
            >
            <button type="submit">
                🔍 Search
            </button>
        </form>
    </div>

    <!-- SEARCH RESULTS DISPLAY AREA -->
    <% if (searchResult != null) { %>
        <div id="searchResultsArea" style="margin-bottom: 2.5rem;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.25rem;">
                <h2 style="font-size: 1.35rem; font-weight: 800; color: var(--primary-blue);">
                    Search Results for "<span style="color: var(--accent-blue);"><%= searchResult.getQuery() %></span>"
                </h2>
                <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-secondary btn-sm">Clear Search</a>
            </div>

            <% if (!searchResult.isHasResults()) { %>
                <div class="alert alert-warning" style="padding: 1.5rem; text-align: center;">
                    <div style="font-size: 1.1rem; font-weight: 700; margin-bottom: 0.25rem;">No direct matching results found</div>
                    <div style="font-size: 0.9rem;">We could not find any bus, stop, or event matching "<strong><%= searchResult.getQuery() %></strong>". Please try searching with "Bus 1", "Kanabargi", "Mahantesh Nagar", or "CBT".</div>
                </div>
            <% } else { %>

                <!-- 1. MATCHING BUSES -->
                <% if (!searchResult.getMatchingBuses().isEmpty()) { %>
                    <h3 class="result-section-title">🚌 Bus Route & Timing Details</h3>
                    <div class="grid grid-2" style="margin-bottom: 2rem;">
                        <% for (SearchResult.BusCardResult bResult : searchResult.getMatchingBuses()) { 
                            Bus b = bResult.getBus();
                            Route r = bResult.getRoute();
                            Schedule s = bResult.getSchedule();
                            boolean isCancelled = bResult.isCancelled();
                        %>
                            <div class="card" style="border-top: 4px solid <%= isCancelled ? "#dc2626" : "var(--primary-blue)" %>;">
                                <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.75rem;">
                                    <div>
                                        <h3 style="font-size: 1.3rem; font-weight: 800; color: var(--primary-blue); margin: 0;">
                                            <%= b != null ? b.getBusNumber() : "Bus" %>
                                        </h3>
                                        <div style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.2rem;">
                                            Route: <strong><%= r != null ? r.getRouteName() : "Standard Campus Route" %></strong>
                                        </div>
                                    </div>
                                    <div>
                                        <% if (isCancelled) { %>
                                            <span class="badge badge-danger">CANCELLED</span>
                                        <% } else { %>
                                            <span class="badge badge-success">ACTIVE</span>
                                        <% } %>
                                    </div>
                                </div>

                                <!-- Driver & Schedule Details -->
                                <div style="background-color: #f8fafc; border: 1px solid var(--border-color); border-radius: var(--border-radius); padding: 0.75rem 1rem; margin-bottom: 1rem; font-size: 0.875rem;">
                                    <div>👨‍✈️ <strong>Driver:</strong> <%= b != null && b.getDriverName() != null ? b.getDriverName() : "Assigned Driver" %> 
                                        <% if (b != null && b.getDriverPhone() != null) { %>(📞 <%= b.getDriverPhone() %>)<% } %>
                                    </div>
                                    <% if (s != null) { %>
                                        <div style="margin-top: 0.25rem;">⏰ <strong>Departure Time:</strong> <%= s.getDepartureTime() %> | <strong>Arrival:</strong> <%= s.getArrivalTime() %></div>
                                    <% } %>
                                    <% if (bResult.getEvent() != null) { %>
                                        <div style="margin-top: 0.25rem;">🎉 <strong>Event:</strong> <%= bResult.getEvent().getEventName() %> (<%= bResult.getEvent().getVenue() %>)</div>
                                    <% } %>
                                </div>

                                <!-- Cancellation & Replacement Notice -->
                                <% if (isCancelled) { %>
                                    <div class="alert alert-error" style="margin-bottom: 1rem; padding: 1rem;">
                                        <div>
                                            <div style="font-size: 1.05rem; font-weight: 800;">⚠️ Notice: <%= b != null ? b.getBusNumber() : "Bus" %> is CANCELLED</div>
                                            <p style="margin-top: 0.25rem; font-size: 0.875rem;">
                                                This bus service has been suspended for this schedule. Check the replacement bus and alternative routes below.
                                            </p>
                                        </div>
                                    </div>

                                    <% if (bResult.getReplacementBus() != null) { 
                                        Bus rep = bResult.getReplacementBus();
                                    %>
                                        <div style="background: #ecfdf5; border: 2px solid #10b981; border-radius: var(--border-radius); padding: 1rem; margin-bottom: 1.25rem;">
                                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.5rem;">
                                                <span class="badge badge-success" style="font-size: 0.75rem;">OFFICIAL REPLACEMENT</span>
                                                <span style="font-size: 1.25rem;">🔄</span>
                                            </div>
                                            <h4 style="font-size: 1.15rem; font-weight: 800; color: #065f46; margin: 0;">
                                                Replacement Bus: <%= rep.getBusNumber() %>
                                            </h4>
                                            <div style="font-size: 0.85rem; color: #047857; margin-top: 0.35rem; line-height: 1.4;">
                                                <div>👨‍✈️ <strong>Driver:</strong> <%= rep.getDriverName() != null ? rep.getDriverName() : "Assigned Driver" %> 
                                                    <% if (rep.getDriverPhone() != null && !rep.getDriverPhone().isEmpty()) { %>(📞 <%= rep.getDriverPhone() %>)<% } %>
                                                </div>
                                                <div style="margin-top: 0.2rem;">⏱️ Assigned to operate this route with the same schedule & stops.</div>
                                            </div>
                                            <div style="margin-top: 0.75rem;">
                                                <a href="<%= request.getContextPath() %>/student/search?query=<%= rep.getBusNumber().replace(" ", "+") %>" class="btn btn-success btn-sm" style="width: 100%; text-align: center;">
                                                    🔍 View <%= rep.getBusNumber() %> Stops & Timings
                                                </a>
                                            </div>
                                        </div>
                                    <% } %>

                                    <!-- Alternative Bus Recommendations -->
                                    <% if (bResult.getAlternativeBuses() != null && !bResult.getAlternativeBuses().isEmpty()) { %>
                                        <div style="background: #f8fafc; border: 1px solid var(--border-color); border-radius: var(--border-radius); padding: 1rem; margin-bottom: 1.25rem;">
                                            <div style="font-size: 0.85rem; font-weight: 700; color: var(--primary-blue); text-transform: uppercase; margin-bottom: 0.5rem; letter-spacing: 0.05em; display: flex; align-items: center; gap: 0.4rem;">
                                                <span>🔀</span> Recommended Alternative Buses & Routes
                                            </div>
                                            <div style="display: flex; flex-direction: column; gap: 0.5rem;">
                                                <% for (SearchResult.BusPassingInfo alt : bResult.getAlternativeBuses()) { %>
                                                    <div style="display: flex; justify-content: space-between; align-items: center; background: #ffffff; border: 1px solid var(--border-color); border-radius: var(--border-radius-sm); padding: 0.6rem 0.85rem;">
                                                        <div>
                                                            <strong style="color: var(--primary-blue);">🚌 <%= alt.getBus() != null ? alt.getBus().getBusNumber() : "Alternative Bus" %></strong>
                                                            <div style="font-size: 0.75rem; color: var(--text-secondary); margin-top: 0.15rem;">
                                                                <%= alt.getRoute() != null ? alt.getRoute().getRouteName() : "Campus Route" %>
                                                            </div>
                                                        </div>
                                                        <div style="text-align: right;">
                                                            <span style="font-weight: 700; color: #16a34a; font-size: 0.8rem;">
                                                                Arr: <%= alt.getArrivalTime() != null ? alt.getArrivalTime() : "08:00 AM" %>
                                                            </span>
                                                            <div style="margin-top: 0.2rem;">
                                                                <a href="<%= request.getContextPath() %>/student/search?query=<%= alt.getBus() != null ? alt.getBus().getBusNumber().replace(" ", "+") : "" %>" class="btn btn-secondary btn-sm" style="padding: 0.15rem 0.5rem; font-size: 0.7rem;">
                                                                    View Route
                                                                </a>
                                                            </div>
                                                        </div>
                                                    </div>
                                                <% } %>
                                            </div>
                                        </div>
                                    <% } %>
                                <% } %>

                                <!-- Stop-Wise Timings Table -->
                                <div style="margin-bottom: 1rem;">
                                    <div style="font-size: 0.85rem; font-weight: 700; color: var(--text-secondary); text-transform: uppercase; margin-bottom: 0.4rem; letter-spacing: 0.05em;">
                                        Stop Sequence & Arrival Timings
                                    </div>
                                    <% if (bResult.getStops() != null && !bResult.getStops().isEmpty()) { %>
                                        <div class="table-container">
                                            <table class="table timings-table">
                                                <thead>
                                                    <tr>
                                                        <th style="width: 15%;">#</th>
                                                        <th>Bus Stop</th>
                                                        <th style="width: 35%;">Arrival Time</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <% int order = 1; for (Stop st : bResult.getStops()) { %>
                                                        <tr>
                                                            <td><span class="stop-item-badge" style="width:22px; height:22px; line-height:22px; font-size:0.75rem;"><%= order++ %></span></td>
                                                            <td><strong><%= st.getStopName() %></strong></td>
                                                            <td style="color: var(--primary-blue); font-weight: 700;">
                                                                <%= st.getArrivalTime() != null ? st.getArrivalTime() : "Scheduled" %>
                                                            </td>
                                                        </tr>
                                                    <% } %>
                                                </tbody>
                                            </table>
                                        </div>
                                    <% } else { %>
                                        <div style="font-size: 0.85rem; color: var(--text-muted); font-style: italic;">No intermediate stops recorded for this route.</div>
                                    <% } %>
                                </div>

                                <!-- Action Buttons -->
                                <div style="display: flex; gap: 0.5rem; margin-top: 1rem;">
                                    <% if (bResult.getEvent() != null) { %>
                                        <a href="<%= request.getContextPath() %>/student/search?eventId=<%= bResult.getEvent().getEventId() %>" class="btn btn-primary" style="flex: 1;">
                                            📍 View Live Map
                                        </a>
                                    <% } %>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } %>

                <!-- 2. MATCHING BUS STOPS -->
                <% if (!searchResult.getMatchingStops().isEmpty()) { %>
                    <h3 class="result-section-title">📍 Buses Passing Through Stop</h3>
                    <div class="grid grid-2" style="margin-bottom: 2rem;">
                        <% for (SearchResult.StopCardResult stopCard : searchResult.getMatchingStops()) { 
                            Stop st = stopCard.getStop();
                        %>
                            <div class="card">
                                <div class="card-header">
                                    <div>
                                        <h3 class="card-title" style="font-size: 1.2rem;">📍 <%= st.getStopName() %></h3>
                                        <p style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.2rem;">All scheduled buses serving this pickup location</p>
                                    </div>
                                    <span class="badge badge-primary">BUS STOP</span>
                                </div>

                                <% if (stopCard.getBusesPassing() != null && !stopCard.getBusesPassing().isEmpty()) { %>
                                    <div class="table-container">
                                        <table class="table timings-table">
                                            <thead>
                                                <tr>
                                                    <th>Bus</th>
                                                    <th>Route</th>
                                                    <th>Arrival At Stop</th>
                                                    <th>Status</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <% for (SearchResult.BusPassingInfo pInfo : stopCard.getBusesPassing()) { %>
                                                    <tr>
                                                        <td>
                                                            <strong style="color: var(--primary-blue);">
                                                                <%= pInfo.getBus() != null ? pInfo.getBus().getBusNumber() : "Bus" %>
                                                            </strong>
                                                        </td>
                                                        <td><%= pInfo.getRoute() != null ? pInfo.getRoute().getRouteName() : "Direct Route" %></td>
                                                        <td>
                                                            <span style="font-weight: 700; color: var(--primary-blue); background: var(--accent-blue-subtle); padding: 0.2rem 0.5rem; border-radius: 4px;">
                                                                <%= pInfo.getArrivalTime() != null ? pInfo.getArrivalTime() : "Scheduled" %>
                                                            </span>
                                                        </td>
                                                        <td>
                                                            <% if ("CANCELLED".equalsIgnoreCase(pInfo.getBusStatus())) { %>
                                                                <span class="badge badge-danger">CANCELLED</span>
                                                            <% } else { %>
                                                                <span class="badge badge-success">RUNNING</span>
                                                            <% } %>
                                                        </td>
                                                    </tr>
                                                <% } %>
                                            </tbody>
                                        </table>
                                    </div>
                                <% } else { %>
                                    <p style="font-size: 0.85rem; color: var(--text-muted); font-style: italic;">No active buses currently scheduled through this stop.</p>
                                <% } %>
                            </div>
                        <% } %>
                    </div>
                <% } %>

                <!-- 3. MATCHING EVENTS -->
                <% if (!searchResult.getMatchingEvents().isEmpty()) { %>
                    <h3 class="result-section-title">📅 Matching Events & Transport</h3>
                    <div class="grid grid-3" style="margin-bottom: 2rem;">
                        <% for (SearchResult.EventCardResult eCard : searchResult.getMatchingEvents()) { 
                            Event ev = eCard.getEvent();
                        %>
                            <div class="card">
                                <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:0.75rem;">
                                    <span class="badge badge-success">UPCOMING EVENT</span>
                                </div>
                                <h3 style="font-size: 1.15rem; font-weight: 700; color: var(--primary-blue); margin-bottom: 0.5rem;">
                                    <%= ev.getEventName() %>
                                </h3>
                                <div style="font-size: 0.85rem; color: var(--text-secondary); margin-bottom: 1rem;">
                                    <div>📍 <strong>Venue:</strong> <%= ev.getVenue() != null ? ev.getVenue() : "Campus Venue" %></div>
                                    <div style="margin-top: 0.25rem;">📆 <strong>Date:</strong> <%= ev.getEventDate() != null ? ev.getEventDate().toString() : "TBD" %></div>
                                    <div style="margin-top: 0.25rem;">⏰ <strong>Time:</strong> <%= ev.getEventTime() != null ? ev.getEventTime() : "TBD" %></div>
                                </div>

                                <div style="background-color: var(--accent-blue-subtle); border-radius: var(--border-radius); padding: 0.75rem; margin-bottom: 1rem; font-size: 0.85rem;">
                                    <% if (eCard.getBus() != null) { %>
                                        <div>🚌 <strong>Assigned:</strong> <%= eCard.getBus().getBusNumber() %></div>
                                        <% if (eCard.getRoute() != null) { %>
                                            <div style="margin-top: 0.2rem; font-size: 0.8rem; color: var(--text-secondary);">Route: <%= eCard.getRoute().getRouteName() %></div>
                                        <% } %>
                                    <% } else { %>
                                        <div style="color: var(--text-muted);">Bus assignment in progress</div>
                                    <% } %>
                                </div>

                                <a href="<%= request.getContextPath() %>/student/search?eventId=<%= ev.getEventId() %>" class="btn btn-primary" style="width: 100%;">
                                    View Full Bus & Route
                                </a>
                            </div>
                        <% } %>
                    </div>
                <% } %>

            <% } %>
        </div>
    <% } %>

    <!-- ACTIVE EVENTS DIRECTORY -->
    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.25rem;">
        <div>
            <h2 style="font-size: 1.35rem; font-weight: 700; color: var(--primary-blue); margin: 0;">📅 Campus Events & Transit</h2>
            <p style="color: var(--text-secondary); font-size: 0.9rem; margin-top: 0.2rem;">Select an event below to check its dedicated bus route, stop timings, and live tracking.</p>
        </div>
    </div>

    <% if (events == null || events.isEmpty()) { %>
        <div class="empty-state card">
            <div class="empty-state-icon">📅</div>
            <div class="empty-state-text">No active campus events currently scheduled.</div>
            <div class="empty-state-subtext">Check back soon or search for standard campus bus routes above.</div>
        </div>
    <% } else { %>
        <div class="grid grid-3">
            <% for (Event event : events) { %>
                <div class="card" style="display: flex; flex-direction: column; justify-content: space-between;">
                    <div>
                        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.75rem;">
                            <span class="badge badge-success">ACTIVE EVENT</span>
                        </div>
                        <h3 style="font-size: 1.15rem; font-weight: 700; color: var(--primary-blue); margin-bottom: 0.5rem;">
                            <%= event.getEventName() %>
                        </h3>
                        <div style="font-size: 0.875rem; color: var(--text-secondary); margin-bottom: 1rem; line-height: 1.5;">
                            <div>📍 <strong>Venue:</strong> <%= event.getVenue() != null ? event.getVenue() : "Campus" %></div>
                            <div>📆 <strong>Date:</strong> <%= event.getEventDate() != null ? event.getEventDate().toString() : "TBD" %></div>
                            <div>⏰ <strong>Time:</strong> <%= event.getEventTime() != null ? event.getEventTime() : "TBD" %></div>
                        </div>

                        <% if (event.getDescription() != null && !event.getDescription().isEmpty()) { %>
                            <p style="font-size: 0.825rem; color: var(--text-muted); margin-bottom: 1rem;">
                                <%= event.getDescription() %>
                            </p>
                        <% } %>
                    </div>

                    <div>
                        <a href="<%= request.getContextPath() %>/student/search?eventId=<%= event.getEventId() %>" class="btn btn-primary" style="width: 100%;">
                            🚌 View Bus & Stop Timings
                        </a>
                    </div>
                </div>
            <% } %>
        </div>
    <% } %>

</div>

<!-- Footer -->
<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    <p style="font-weight: 600; color: var(--primary-blue);">KLE Technological University, Hubballi</p>
    <p style="margin-top: 0.25rem;">Smart Campus Event Transportation and Route Recommendation System</p>
</footer>

<script src="<%= request.getContextPath() %>/js/main.js"></script>
</body>
</html>
