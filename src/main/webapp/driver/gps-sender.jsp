<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.smartcampus.model.Bus" %>
<%@ page import="com.smartcampus.dao.BusDAO" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String driverName = (String) session.getAttribute("fullName");
    BusDAO busDAO = new BusDAO();
    List<Bus> allBuses = busDAO.getAllBuses();
    String busIdParam = request.getParameter("busId");
    int defaultBusId = 1;
    try {
        if (busIdParam != null) defaultBusId = Integer.parseInt(busIdParam);
    } catch (Exception ignored) {}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=no">
    <meta name="context-path" content="<%= request.getContextPath() %>">
    <title>Driver Location Sharing | Smart Campus Transport</title>

    <!-- Leaflet.js (OpenStreetMap, no API key required) -->
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" crossorigin=""/>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        body { background: var(--bg-page); }

        .driver-panel {
            max-width: 520px;
            margin: 0 auto;
            padding: 1.5rem 1rem;
        }

        .driver-header {
            text-align: center;
            padding: 1.75rem 1.25rem;
            background: #ffffff;
            border-radius: var(--border-radius-lg);
            border: 1px solid var(--border-color);
            margin-bottom: 1.25rem;
            box-shadow: var(--shadow-sm);
        }

        .status-row {
            display: flex;
            align-items: center;
            gap: 0.85rem;
            padding: 1rem 1.25rem;
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius);
            margin-bottom: 1rem;
        }

        #driver-dot {
            width: 14px; height: 14px;
            border-radius: 50%;
            background: #94a3b8;
            flex-shrink: 0;
            transition: background 0.3s;
        }

        .gps-control-btn {
            width: 100%;
            padding: 1rem;
            font-size: 1.05rem;
            font-weight: 700;
            border-radius: var(--border-radius);
            border: none;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            transition: background-color 0.2s;
        }

        .gps-start {
            background-color: var(--primary-blue);
            color: #ffffff;
        }
        .gps-start:hover {
            background-color: var(--primary-blue-hover);
        }

        .gps-stop {
            background-color: #dc2626;
            color: #ffffff;
        }
        .gps-stop:hover {
            background-color: #b91c1c;
        }

        #driver-map {
            height: 280px;
            border-radius: var(--border-radius);
            border: 1px solid var(--border-color);
            margin-top: 1rem;
            background: #f1f5f9;
        }

        .coord-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 0.75rem;
            margin-top: 1rem;
        }

        .coord-box {
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius);
            padding: 0.75rem;
            text-align: center;
        }
        .coord-box .label { font-size: 0.75rem; color: var(--text-muted); text-transform: uppercase; }
        .coord-box .value { font-weight: 700; font-size: 0.95rem; font-family: monospace; color: var(--primary-blue); }
    </style>
</head>
<body>

<header class="navbar">
    <div class="nav-brand">
        <span class="logo-icon">🚌</span>
        <div>
            <span>SmartCampus Transport</span>
            <span class="college-sub">DRIVER CONSOLE</span>
        </div>
    </div>
    <div class="nav-links">
        <a href="<%= request.getContextPath() %>/logout" class="nav-link">🚪 Sign Out</a>
    </div>
</header>

<div class="driver-panel">

    <!-- Permission / Signal Alert Banner -->
    <div id="gps-permission-alert" class="alert alert-error" style="display: none; margin-bottom: 1rem; border-left: 4px solid #dc2626;">
        <div style="font-weight: 700; font-size: 0.95rem;">⚠️ Location Permission Notice</div>
        <div id="gps-permission-text" style="font-size: 0.85rem; margin-top: 0.25rem; line-height: 1.4;">
            Location access is required to stream live coordinates.
        </div>
    </div>

    <!-- Driver Header -->
    <div class="driver-header">
        <div style="font-size: 2.5rem; margin-bottom: 0.25rem;">👨‍✈️</div>
        <h1 style="font-size: 1.35rem; font-weight: 800; color: var(--primary-blue); margin: 0;">Driver Location Sharing</h1>
        <p style="font-size: 0.9rem; color: var(--text-secondary); margin-top: 0.25rem;">
            Welcome, <strong><%= driverName != null ? driverName : "Driver" %></strong>
        </p>
    </div>

    <!-- Bus Selection -->
    <div class="card" style="margin-bottom: 1rem;">
        <label class="form-label" for="busSelect">Select Your Bus Vehicle:</label>
        <select id="busSelect" class="form-control" style="font-size: 1rem; font-weight: 600;" onchange="updateModalBusDisplay()">
            <% if (allBuses != null) {
                for (Bus b : allBuses) { %>
                    <option value="<%= b.getBusId() %>" <%= b.getBusId() == defaultBusId ? "selected" : "" %>>
                        <%= b.getBusNumber() %> (<%= b.getDriverName() != null ? b.getDriverName() : "Fleet" %>)
                    </option>
            <%  }
            } %>
        </select>
        <div style="font-size: 0.8rem; color: var(--text-muted); margin-top: 0.35rem;">
            Select the bus you are currently driving before starting GPS transmission.
        </div>
    </div>

    <!-- Live GPS Status Bar -->
    <div class="status-row">
        <div id="driver-dot"></div>
        <div style="flex: 1;">
            <div id="driver-status" style="font-weight: 700; font-size: 0.95rem; color: var(--text-primary);">GPS Inactive</div>
            <div style="font-size: 0.8rem; color: var(--text-muted);" id="driver-substatus">Click button below to start sending live location</div>
        </div>
        <span id="driver-accuracy" style="font-size: 0.8rem; color: var(--text-secondary); font-weight: 600;"></span>
    </div>

    <!-- START / STOP Button -->
    <button class="gps-control-btn gps-start" id="gpsToggleBtn" onclick="toggleGPS()">
        <span id="btnIcon">📡</span>
        <span id="btnText">Start Sharing Live Location</span>
    </button>

    <div style="text-align: center; font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.75rem;">
        Coordinates transmitted: <strong id="update-count" style="color: var(--primary-blue);">0</strong>
    </div>

    <!-- Coordinate Display -->
    <div class="coord-grid">
        <div class="coord-box">
            <div class="label">Latitude</div>
            <div class="value" id="driver-lat">—</div>
        </div>
        <div class="coord-box">
            <div class="label">Longitude</div>
            <div class="value" id="driver-lng">—</div>
        </div>
    </div>

    <!-- Driver's Map Preview -->
    <div id="driver-map"></div>

    <div class="card" style="margin-top: 1rem; font-size: 0.85rem; color: var(--text-secondary);">
        <strong>ℹ️ Browser Location Note:</strong>
        <p style="margin-top: 0.35rem; line-height: 1.5;">
            When prompted by your browser, tap <strong>"Allow"</strong> to grant location permissions. Live coordinates are transmitted securely to the campus server every few seconds.
        </p>
    </div>

</div>

<!-- Proactive Location Prompt Modal (Appears immediately on page load) -->
<div id="driverPromptModal" class="modal" style="z-index: 9999;">
    <div class="modal-content" style="max-width: 440px; text-align: center; padding: 2rem 1.5rem;">
        <div style="font-size: 3rem; margin-bottom: 0.5rem;">🛰️</div>
        <h2 style="font-size: 1.3rem; font-weight: 800; color: var(--primary-blue); margin: 0 0 0.4rem 0;">
            Start Live Location Sharing?
        </h2>
        <p style="font-size: 0.9rem; color: var(--text-secondary); line-height: 1.5; margin-bottom: 1.25rem;">
            Ready to broadcast live coordinates for <strong id="modalBusDisplay" style="color: var(--primary-blue);">Bus 1</strong>? This enables students and coordinators to see your transit in real-time.
        </p>

        <div style="background: #f8fafc; border: 1px solid var(--border-color); border-radius: var(--border-radius); padding: 0.75rem 1rem; margin-bottom: 1.5rem; text-align: left; font-size: 0.82rem; color: var(--text-secondary);">
            🔒 <strong>Browser Permission Notice:</strong><br/>
            When you tap <strong>"Start Live Location"</strong>, your browser will prompt for location access. Tap <strong>"Allow"</strong> to stream coordinates.
        </div>

        <div style="display: flex; gap: 0.75rem;">
            <button type="button" class="btn btn-secondary" style="flex: 1;" onclick="dismissDriverPrompt()">
                Later / Manual
            </button>
            <button type="button" class="btn btn-primary" style="flex: 1; font-weight: 700;" onclick="acceptDriverPrompt()">
                🟢 Yes, Start Live Location
            </button>
        </div>
    </div>
</div>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" crossorigin=""></script>
<script src="<%= request.getContextPath() %>/js/main.js"></script>
<script src="<%= request.getContextPath() %>/js/gps-tracker.js"></script>
<script>
    var gpsActive = false;

    function updateModalBusDisplay() {
        var busSelect = document.getElementById('busSelect');
        var modalBus = document.getElementById('modalBusDisplay');
        if (busSelect && modalBus && busSelect.options[busSelect.selectedIndex]) {
            modalBus.textContent = busSelect.options[busSelect.selectedIndex].text.split('(')[0].trim();
        }
    }

    function dismissDriverPrompt() {
        closeModal('driverPromptModal');
    }

    function acceptDriverPrompt() {
        closeModal('driverPromptModal');
        if (!gpsActive) {
            toggleGPS();
        }
    }

    // Trigger onboarding prompt modal proactively on page load
    window.addEventListener('DOMContentLoaded', function() {
        updateModalBusDisplay();
        openModal('driverPromptModal');
    });

    // Override driver status indicator with clean colors
    function updateDriverStatus(text, color) {
        var statusEl = document.getElementById('driver-status');
        var dotEl    = document.getElementById('driver-dot');
        var subEl    = document.getElementById('driver-substatus');

        if (statusEl) statusEl.textContent = text;
        if (dotEl) {
            if (color === 'green') dotEl.style.background = '#16a34a';
            else if (color === 'orange') dotEl.style.background = '#ea580c';
            else if (color === 'red') dotEl.style.background = '#dc2626';
            else dotEl.style.background = '#94a3b8';
        }
        if (subEl) {
            subEl.textContent = (color === 'green') ? 'Transmitting coordinates to campus network...' : 'Location tracking paused';
        }
    }

    function toggleGPS() {
        var btn     = document.getElementById('gpsToggleBtn');
        var btnIcon = document.getElementById('btnIcon');
        var btnText = document.getElementById('btnText');
        var busId   = document.getElementById('busSelect').value;

        // Hide any previous permission alert banner
        var alertEl = document.getElementById('gps-permission-alert');
        if (alertEl) alertEl.style.display = 'none';

        if (!gpsActive) {
            // Verify geolocation available
            if (!navigator.geolocation) {
                alert('Geolocation is not supported by this browser.');
                return;
            }

            // Init map if not done
            if (!driverMap) {
                initDriverMap();
            }

            gpsActive = true;
            btn.className = 'gps-control-btn gps-stop';
            btnIcon.textContent = '⏹️';
            btnText.textContent = 'Stop Sharing Location';
            startSendingGPS(busId);
        } else {
            gpsActive = false;
            btn.className = 'gps-control-btn gps-start';
            btnIcon.textContent = '📡';
            btnText.textContent = 'Start Sharing Live Location';
            stopSendingGPS();
        }
    }
</script>
</body>
</html>
