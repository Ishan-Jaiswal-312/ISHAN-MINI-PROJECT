/**
 * Smart Campus Event Transportation System
 * GPS Live Tracking Module
 * Engine: GPS Tracking + OS (Threading concept simulated in JS)
 * 
 * This script handles two sides of GPS tracking:
 * 
 * 1. DRIVER SIDE (gps-sender.jsp):
 *    - Uses browser's navigator.geolocation API
 *    - Sends latitude/longitude to /gps servlet every 5 seconds
 *    - Simulates an OS background process sending location updates
 * 
 * 2. STUDENT SIDE (live-tracking.jsp):
 *    - Displays Leaflet.js interactive map
 *    - Polls /gps servlet every 10 seconds for updated bus location
 *    - Updates marker on map without page reload (AJAX)
 *    - Shows last-updated timestamp
 */

// ============================================================
// LEAFLET MAP INITIALIZATION
// Leaflet.js is an open-source JavaScript map library
// Uses OpenStreetMap tiles (free, no API key needed)
// ============================================================

/** Global map instance */
let gpsMap = null;

/** Bus marker on the map */
let busMarker = null;

/** Polling interval reference (for cleanup) */
let pollingInterval = null;

/**
 * Initialize the Leaflet map on the student tracking page
 * @param {number} initialLat   - Initial latitude to center map
 * @param {number} initialLng   - Initial longitude to center map
 * @param {string} busNumber    - Bus number for the popup label
 */
function initStudentMap(initialLat, initialLng, busNumber) {
  if (gpsMap !== null) return;
  const mapEl = document.getElementById('gps-map');
  if (!mapEl) return;

  // Default to KLE Technological University location if no GPS yet
  const lat = initialLat || 15.3647;
  const lng = initialLng || 75.1240;

  // Create the Leaflet map in the #gps-map div
  gpsMap = L.map('gps-map', {
    center: [lat, lng],
    zoom: 15,
    zoomControl: true,
    attributionControl: true
  });

  // Add OpenStreetMap tile layer (clean light standard tiles)
  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
    maxZoom: 19
  }).addTo(gpsMap);

  // Create custom bus icon
  const busIcon = L.divIcon({
    html: `
      <div style="
        background: linear-gradient(135deg, #4f9eff, #a855f7);
        border-radius: 50% 50% 50% 0;
        width: 40px; height: 40px;
        transform: rotate(-45deg);
        border: 3px solid white;
        box-shadow: 0 4px 12px rgba(79,158,255,0.5);
        display: flex; align-items: center; justify-content: center;
      ">
        <span style="transform: rotate(45deg); font-size: 18px;">🚌</span>
      </div>
    `,
    iconSize: [40, 40],
    iconAnchor: [20, 40],
    popupAnchor: [0, -44],
    className: ''
  });

  // Add bus marker to map
  busMarker = L.marker([lat, lng], { icon: busIcon })
    .addTo(gpsMap)
    .bindPopup(`
      <div style="font-family:Inter,sans-serif;min-width:150px;">
        <strong style="color:#4f9eff;">🚌 Bus ${busNumber}</strong><br/>
        <small>Live Location</small>
      </div>
    `)
    .openPopup();

  // Add campus boundary circle (visual reference)
  L.circle([15.3647, 75.1240], {
    radius: 1000,
    color: 'rgba(79,158,255,0.5)',
    fillColor: 'rgba(79,158,255,0.05)',
    fillOpacity: 0.3,
    weight: 1,
    dashArray: '5,5'
  }).addTo(gpsMap).bindTooltip('KLE Technological University Campus Area');
}

/**
 * Smoothly move the bus marker to a new position
 * @param {number} newLat - New latitude
 * @param {number} newLng - New longitude
 */
function moveBusMarker(newLat, newLng) {
  if (!busMarker || !gpsMap) return;

  // Animate the marker to new position
  busMarker.setLatLng([newLat, newLng]);

  // Smoothly pan the map to keep bus in view
  gpsMap.panTo([newLat, newLng], { animate: true, duration: 1 });
}

// ============================================================
// STUDENT SIDE: POLL GPS LOCATION FROM SERVER
// This simulates reading from a shared memory location
// (OS concept: inter-process communication via database)
// ============================================================

/**
 * Start polling the /gps endpoint for live bus location
 * @param {string} busId        - Bus ID to track
 * @param {string} busNumber    - Bus number for display
 * @param {number} intervalMs   - Polling interval in ms (default 10000 = 10 sec)
 */
function startGPSPolling(busId, busNumber, intervalMs = 10000) {
  console.log(`[GPS] Starting live tracking for Bus ${busNumber} (ID: ${busId})`);
  console.log(`[OS Engine] Background polling thread started. Interval: ${intervalMs}ms`);

  // Update status bar
  updateStatusBar('Connecting...', 'orange');

  // Immediate first poll
  pollGPSLocation(busId, busNumber);

  // Then poll on interval (OS concept: recurring background process)
  pollingInterval = setInterval(() => {
    pollGPSLocation(busId, busNumber);
  }, intervalMs);
}

/**
 * Stop GPS polling (cleanup)
 */
function stopGPSPolling() {
  if (pollingInterval) {
    clearInterval(pollingInterval);
    pollingInterval = null;
    console.log('[GPS] Polling stopped.');
  }
}

/**
 * Fetch latest GPS location from server and update map
 * @param {string} busId    - Bus ID
 * @param {string} busNumber - Bus number for display
 */
async function pollGPSLocation(busId, busNumber) {
  try {
    // GET /gps?busId=X returns JSON: {busId, latitude, longitude, updatedAt, busNumber}
    const data = await getJSON(`${getContextPath()}/gps?busId=${busId}`);

    if (data && data.latitude && data.longitude) {
      // Update map marker position
      if (!gpsMap) {
        // First data received - initialize map
        initStudentMap(data.latitude, data.longitude, busNumber);
      } else {
        moveBusMarker(data.latitude, data.longitude);
      }

      // Update status bar with live info
      updateStatusBar('Live', 'green', data.updatedAt, data.latitude, data.longitude);

      // Update coordinates display
      updateCoordinatesDisplay(data.latitude, data.longitude, data.updatedAt);
    } else {
      updateStatusBar('Waiting for bus location...', 'orange');
    }
  } catch (error) {
    console.error('[GPS] Poll failed:', error);
    updateStatusBar('Connection error. Retrying...', 'red');
  }
}

/**
 * Update the GPS status bar UI element
 */
function updateStatusBar(statusText, color, updatedAt, lat, lng) {
  const statusEl  = document.getElementById('gps-status-text');
  const timeEl    = document.getElementById('gps-last-update');
  const coordsEl  = document.getElementById('gps-coords');
  const dotEl     = document.getElementById('gps-dot');

  const colors = { green: '#34d399', orange: '#fb923c', red: '#f87171' };

  if (statusEl) statusEl.textContent = statusText;
  if (dotEl)    dotEl.style.background = colors[color] || colors.orange;
  if (timeEl && updatedAt) timeEl.textContent = `Updated: ${timeAgo(updatedAt)}`;
  if (coordsEl && lat && lng) coordsEl.textContent = `${parseFloat(lat).toFixed(6)}, ${parseFloat(lng).toFixed(6)}`;
}

/**
 * Update coordinates display panel
 */
function updateCoordinatesDisplay(lat, lng, updatedAt) {
  const latEl   = document.getElementById('coord-lat');
  const lngEl   = document.getElementById('coord-lng');
  const timeEl2 = document.getElementById('coord-time');

  if (latEl) latEl.textContent = parseFloat(lat).toFixed(6);
  if (lngEl) lngEl.textContent = parseFloat(lng).toFixed(6);
  if (timeEl2 && updatedAt) timeEl2.textContent = new Date(updatedAt).toLocaleTimeString('en-IN');
}

// ============================================================
// DRIVER SIDE: SEND GPS LOCATION TO SERVER
// Uses browser's Geolocation API (simulates a GPS device)
// ============================================================

/** Whether geolocation sending is active */
let isSendingGPS = false;

/** Geolocation watchPosition ID */
let geoWatchId = null;

/** Driver-side map for showing their own location */
let driverMap = null;
let driverMarker = null;

/**
 * Initialize driver side map
 */
function initDriverMap() {
  if (driverMap !== null) return;
  const mapEl = document.getElementById('driver-map');
  if (!mapEl) return;
  driverMap = L.map('driver-map', { center: [15.3647, 75.1240], zoom: 15 });
  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
    maxZoom: 19
  }).addTo(driverMap);
}

/**
 * Start sending GPS location (driver presses "Start Sharing")
 * @param {string} busId - The bus ID for this driver
 */
function startSendingGPS(busId) {
  if (!navigator.geolocation) {
    showToast('Geolocation is not supported by your browser.', 'error');
    updateDriverStatus('Geolocation Not Supported', 'red');
    return;
  }

  isSendingGPS = true;
  updateDriverStatus('Acquiring GPS signal...', 'orange');

  // Watch position with fallback for devices/browsers without high-accuracy GPS chips
  const highAccuracyOptions = {
    enableHighAccuracy: true,
    maximumAge: 5000,
    timeout: 10000
  };

  geoWatchId = navigator.geolocation.watchPosition(
    (position) => onDriverLocationUpdate(busId, position),
    (error)    => {
      // If high-accuracy timed out or unavailable on PC/laptop, fallback to standard Wi-Fi/IP location
      if (error.code === 3 || error.code === 2) {
        console.warn('[GPS Driver] High accuracy unavailable, falling back to standard network positioning...');
        if (geoWatchId !== null) {
          navigator.geolocation.clearWatch(geoWatchId);
        }
        geoWatchId = navigator.geolocation.watchPosition(
          (pos) => onDriverLocationUpdate(busId, pos),
          (err2) => onGPSError(err2),
          { enableHighAccuracy: false, maximumAge: 10000, timeout: 15000 }
        );
      } else {
        onGPSError(error);
      }
    },
    highAccuracyOptions
  );

  console.log('[GPS Driver] Started watching geolocation. Bus ID:', busId);
  console.log('[OS Engine] GPS update process running in background...');
}

/**
 * Stop sending GPS location (driver presses "Stop Sharing")
 */
function stopSendingGPS() {
  if (geoWatchId !== null) {
    navigator.geolocation.clearWatch(geoWatchId);
    geoWatchId = null;
  }
  isSendingGPS = false;
  updateDriverStatus('Stopped', 'red');
  showToast('GPS sharing stopped.', 'info');
}

/**
 * Called when driver's position updates
 * @param {string}           busId    - Bus ID
 * @param {GeolocationPosition} pos  - Browser geolocation position object
 */
async function onDriverLocationUpdate(busId, pos) {
  const { latitude, longitude, accuracy } = pos.coords;

  console.log(`[GPS Driver] Position: ${latitude.toFixed(6)}, ${longitude.toFixed(6)} (±${accuracy.toFixed(0)}m)`);

  // Update driver's own map
  if (driverMap) {
    if (!driverMarker) {
      const icon = L.divIcon({
        html: '<div style="background:#34d399;border-radius:50%;width:16px;height:16px;border:3px solid white;box-shadow:0 0 10px #34d399;"></div>',
        iconSize: [16,16], iconAnchor: [8,8], className: ''
      });
      driverMarker = L.marker([latitude, longitude], { icon }).addTo(driverMap);
    } else {
      driverMarker.setLatLng([latitude, longitude]);
    }
    driverMap.setView([latitude, longitude], 16);
  }

  // Update UI
  updateDriverStatus('Sending live location...', 'green');
  const driverLatEl = document.getElementById('driver-lat');
  const driverLngEl = document.getElementById('driver-lng');
  const driverAccEl = document.getElementById('driver-accuracy');
  if (driverLatEl) driverLatEl.textContent = latitude.toFixed(6);
  if (driverLngEl) driverLngEl.textContent = longitude.toFixed(6);
  if (driverAccEl) driverAccEl.textContent = `±${accuracy.toFixed(0)}m`;

  // POST location to server servlet
  try {
    const params = new URLSearchParams({
      busId:     busId,
      latitude:  latitude,
      longitude: longitude
    });

    const response = await fetch(`${getContextPath()}/gps`, {
      method: 'POST',
      body: params,
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
    });

    const result = await response.json();
    if (result.status === 'ok') {
      // Update sent count
      const countEl = document.getElementById('update-count');
      if (countEl) countEl.textContent = (parseInt(countEl.textContent || '0') + 1);
    }
  } catch (err) {
    console.error('[GPS Driver] Failed to send location:', err);
    updateDriverStatus('Send failed. Retrying...', 'orange');
  }
}

/**
 * Handle geolocation errors
 */
function onGPSError(error) {
  const messages = {
    1: 'Location permission was denied. Tap the lock/tune icon near your browser URL bar and change Location to "Allow", then try again.',
    2: 'GPS position unavailable. Please ensure device location/GPS is switched ON.',
    3: 'Location request timed out. Retrying connection...'
  };
  const msg = messages[error.code] || 'Unable to access GPS coordinates.';
  showToast(msg, 'error', 6000);
  updateDriverStatus(error.code === 1 ? 'Permission Denied' : 'GPS Signal Issue', 'red');

  // Display prominent inline alert box if present
  const alertEl = document.getElementById('gps-permission-alert');
  const alertText = document.getElementById('gps-permission-text');
  if (alertEl && alertText) {
    alertText.innerHTML = `<strong>Attention Driver:</strong> ${msg}`;
    alertEl.style.display = 'block';
  }

  // Reset toggle button if permission was blocked
  if (error.code === 1) {
    const btn = document.getElementById('gpsToggleBtn');
    const btnIcon = document.getElementById('btnIcon');
    const btnText = document.getElementById('btnText');
    if (btn && btnIcon && btnText) {
      btn.className = 'gps-control-btn gps-start';
      btnIcon.textContent = '📡';
      btnText.textContent = 'Retry Sharing Live Location';
    }
    if (typeof gpsActive !== 'undefined') {
      gpsActive = false;
    }
    if (geoWatchId !== null) {
      navigator.geolocation.clearWatch(geoWatchId);
      geoWatchId = null;
    }
  }
}

/**
 * Update driver status display
 */
function updateDriverStatus(text, color) {
  const statusEl = document.getElementById('driver-status');
  const dotEl    = document.getElementById('driver-dot');
  const colors   = { green: '#34d399', orange: '#fb923c', red: '#f87171' };
  if (statusEl) statusEl.textContent = text;
  if (dotEl) {
    dotEl.style.background  = colors[color] || colors.orange;
    dotEl.style.boxShadow   = color === 'green' ? '0 0 8px #34d399' : 'none';
    dotEl.style.animation   = color === 'green' ? 'pulse 1.5s infinite' : 'none';
  }
}

// ============================================================
// ROUTE VISUALIZATION ON MAP
// Shows the bus route stops as markers connected by a polyline
// ============================================================

/**
 * Draw a bus route on the map with stop markers
 * @param {Array}  stops  - Array of {stopName, latitude, longitude} objects
 * @param {Object} mapRef - The Leaflet map instance
 */
function drawRouteOnMap(stops, mapRef) {
  if (!stops || stops.length === 0) return;

  const latlngs = [];

  stops.forEach((stop, index) => {
    const lat = parseFloat(stop.latitude);
    const lng = parseFloat(stop.longitude);
    latlngs.push([lat, lng]);

    // Determine marker color: green=first, purple=last, blue=intermediate
    const color = index === 0 ? '#34d399' : (index === stops.length - 1 ? '#a855f7' : '#4f9eff');
    const label = index === 0 ? '🟢' : (index === stops.length - 1 ? '🏁' : `${index}`);

    // Add stop marker
    L.marker([lat, lng], {
      icon: L.divIcon({
        html: `<div style="
          background:${color};border-radius:50%;width:28px;height:28px;
          border:2px solid white;display:flex;align-items:center;justify-content:center;
          font-size:12px;font-weight:700;color:white;box-shadow:0 2px 6px rgba(0,0,0,0.4);
        ">${index+1}</div>`,
        iconSize: [28,28], iconAnchor: [14,14], className: ''
      })
    }).addTo(mapRef)
      .bindPopup(`<strong>${stop.stopName}</strong>`);
  });

  // Draw route polyline connecting all stops
  L.polyline(latlngs, {
    color: '#4f9eff',
    weight: 3,
    opacity: 0.8,
    dashArray: '8, 4'
  }).addTo(mapRef);

  // Fit map to show all stops
  mapRef.fitBounds(latlngs, { padding: [40, 40] });
}

// ============================================================
// CONTEXT PATH HELPER
// Gets the servlet context path for correct URL construction
// ============================================================

function getContextPath() {
  // Get context path from meta tag set in JSP
  const meta = document.querySelector('meta[name="context-path"]');
  return meta ? meta.getAttribute('content') : '';
}

// ============================================================
// INITIALIZATION
// ============================================================
document.addEventListener('DOMContentLoaded', function() {
  // If on student tracking page, check for auto-start
  const busIdMeta = document.querySelector('meta[name="bus-id"]');
  const busNumMeta = document.querySelector('meta[name="bus-number"]');

  if (busIdMeta && busNumMeta) {
    const busId     = busIdMeta.getAttribute('content');
    const busNumber = busNumMeta.getAttribute('content');

    // Initialize map with default position first
    initStudentMap(15.3647, 75.1240, busNumber);

    // Start polling for live updates (10 second interval as per requirements)
    startGPSPolling(busId, busNumber, 10000);
  }

  // If on driver page, initialize driver map
  const driverMapEl = document.getElementById('driver-map');
  if (driverMapEl) {
    initDriverMap();
  }
});

// Cleanup on page unload
window.addEventListener('beforeunload', function() {
  stopGPSPolling();
  if (geoWatchId !== null && navigator.geolocation) {
    navigator.geolocation.clearWatch(geoWatchId);
  }
});
