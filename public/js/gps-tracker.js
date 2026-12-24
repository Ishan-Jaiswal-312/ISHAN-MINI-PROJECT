/**
 * Smart Campus Event Transportation System
 * GPS Live Tracking Engine (Google Maps Navigation with Instant Lock & Fallback)
 */

// Student Tracking State
let gpsMap = null;
let busMarker = null;
let pollingInterval = null;
let lastStudentLat = null;
let lastStudentLng = null;
let lastStudentTime = null;
let studentTotalDistance = 0;
let autoFollowStudent = true;

// Driver Broadcaster State
let driverMap = null;
let driverMarker = null;
let driverAccuracyCircle = null;
let isSendingGPS = false;
let geoWatchId = null;
let gpsHeartbeatInterval = null;
let lastDriverLat = null;
let lastDriverLng = null;
let lastDriverTime = null;
let driverTotalDistance = 0;
let autoFollowDriver = true;

// Minimum meters required to count as actual vehicle motion (suppresses GPS satellite jitter)
const MOVEMENT_THRESHOLD_METERS = 7.0;

function haversineMeters(lat1, lon1, lat2, lon2) {
  const R = 6371e3;
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a = Math.sin(dLat/2) * Math.sin(dLat/2) +
            Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
            Math.sin(dLon/2) * Math.sin(dLon/2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
  return R * c;
}

function calculateBearing(lat1, lon1, lat2, lon2) {
  const y = Math.sin((lon2 - lon1) * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180);
  const x = Math.cos(lat1 * Math.PI / 180) * Math.sin(lat2 * Math.PI / 180) -
            Math.sin(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) * Math.cos((lon2 - lon1) * Math.PI / 180);
  const brng = Math.atan2(y, x) * 180 / Math.PI;
  return (brng + 360) % 360;
}

function animateMarker(marker, startLat, startLng, endLat, endLng, durationMs = 900) {
  if (!marker) return;
  const startTime = performance.now();

  function step(now) {
    const elapsed = now - startTime;
    const progress = Math.min(elapsed / durationMs, 1.0);
    const ease = progress < 0.5 ? 2 * progress * progress : -1 + (4 - 2 * progress) * progress;

    const curLat = startLat + (endLat - startLat) * ease;
    const curLng = startLng + (endLng - startLng) * ease;
    marker.setLatLng([curLat, curLng]);

    if (progress < 1.0) {
      requestAnimationFrame(step);
    } else {
      marker.setLatLng([endLat, endLng]);
    }
  }
  requestAnimationFrame(step);
}

// Highly Visible Bus Vehicle DivIcon
function createBusDivIcon(busNumber, bearing = 0, isMoving = false) {
  return L.divIcon({
    html: `
      <div style="position: relative; width: 54px; height: 54px; display: flex; align-items: center; justify-content: center;">
        <div style="position: absolute; width: 48px; height: 48px; border-radius: 50%; background: ${isMoving ? 'rgba(34, 197, 94, 0.3)' : 'rgba(37, 99, 235, 0.22)'}; ${isMoving ? 'animation: pulse 1.6s infinite;' : ''} pointer-events: none;"></div>
        <div style="
          width: 40px; height: 40px;
          background: linear-gradient(135deg, #1d4ed8, #2563eb);
          border: 3px solid #ffffff;
          border-radius: 50%;
          box-shadow: 0 4px 16px rgba(0,0,0,0.35);
          display: flex; align-items: center; justify-content: center;
          font-size: 20px;
          transform: rotate(${bearing}deg);
          transition: transform 0.4s ease-out;
        ">
          <span style="transform: rotate(-${bearing}deg); filter: drop-shadow(0 2px 3px rgba(0,0,0,0.3));">🚌</span>
        </div>
        ${isMoving ? '<div style="position: absolute; top: 1px; right: 1px; width: 12px; height: 12px; background: #22c55e; border: 2px solid white; border-radius: 50%; box-shadow: 0 0 6px #22c55e;"></div>' : ''}
      </div>
    `,
    iconSize: [54, 54],
    iconAnchor: [27, 27],
    popupAnchor: [0, -30],
    className: ''
  });
}

function createDriverDivIcon(bearing = 0, isMoving = false) {
  return L.divIcon({
    html: `
      <div style="position: relative; width: 54px; height: 54px; display: flex; align-items: center; justify-content: center;">
        <div style="position: absolute; width: 48px; height: 48px; border-radius: 50%; background: ${isMoving ? 'rgba(34, 197, 94, 0.3)' : 'rgba(37, 99, 235, 0.22)'}; ${isMoving ? 'animation: pulse 1.6s infinite;' : ''} pointer-events: none;"></div>
        <div style="
          width: 40px; height: 40px;
          background: linear-gradient(135deg, #15803d, #16a34a);
          border: 3px solid #ffffff;
          border-radius: 50%;
          box-shadow: 0 4px 16px rgba(0,0,0,0.35);
          display: flex; align-items: center; justify-content: center;
          font-size: 20px;
          transform: rotate(${bearing}deg);
          transition: transform 0.4s ease-out;
        ">
          <span style="transform: rotate(-${bearing}deg); filter: drop-shadow(0 2px 3px rgba(0,0,0,0.3));">🚌</span>
        </div>
        ${isMoving ? '<div style="position: absolute; top: 1px; right: 1px; width: 12px; height: 12px; background: #22c55e; border: 2px solid white; border-radius: 50%; box-shadow: 0 0 6px #22c55e;"></div>' : ''}
      </div>
    `,
    iconSize: [54, 54],
    iconAnchor: [27, 27],
    popupAnchor: [0, -30],
    className: ''
  });
}

// ============================================================
// STUDENT SIDE MAP INITIALIZATION & POLLING
// ============================================================

function initStudentMap(initialLat, initialLng, busNumber) {
  if (gpsMap !== null) return;
  const mapEl = document.getElementById('gps-map');
  if (!mapEl) return;

  const lat = initialLat || 15.8734;
  const lng = initialLng || 74.5350;

  lastStudentLat = lat;
  lastStudentLng = lng;
  lastStudentTime = Date.now();

  gpsMap = L.map('gps-map', {
    center: [lat, lng],
    zoom: 18,
    zoomControl: true,
    attributionControl: true
  });

  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '&copy; OpenStreetMap contributors',
    maxZoom: 19
  }).addTo(gpsMap);

  busMarker = L.marker([lat, lng], { icon: createBusDivIcon(busNumber, 0, false) })
    .addTo(gpsMap)
    .bindPopup(`<strong>🚌 ${busNumber}</strong><br/>Live Location`)
    .openPopup();

  setTimeout(() => { if (gpsMap) gpsMap.invalidateSize(); }, 200);
  setTimeout(() => { if (gpsMap) gpsMap.invalidateSize(); }, 600);
}

function moveBusMarker(newLat, newLng, updatedAt) {
  if (!busMarker || !gpsMap) return;

  const now = Date.now();
  const timeDeltaSec = lastStudentTime ? Math.max((now - lastStudentTime) / 1000, 0.5) : 1;
  const distMeters = (lastStudentLat && lastStudentLng) ? haversineMeters(lastStudentLat, lastStudentLng, newLat, newLng) : 0;

  if (distMeters > 2000) {
    studentTotalDistance = 0;
    busMarker.setLatLng([newLat, newLng]);
    gpsMap.setView([newLat, newLng], 18);
    lastStudentLat = newLat;
    lastStudentLng = newLng;
    lastStudentTime = now;
    updateStudentTelemetry(newLat, newLng, 0, 0, false, updatedAt);
    return;
  }

  if (distMeters < MOVEMENT_THRESHOLD_METERS) {
    updateStudentTelemetry(lastStudentLat, lastStudentLng, 0, studentTotalDistance, false, updatedAt);
    return;
  }

  const bearing = calculateBearing(lastStudentLat, lastStudentLng, newLat, newLng);
  const speedKmh = Math.min(Math.round((distMeters / timeDeltaSec) * 3.6), 110);
  studentTotalDistance += distMeters;

  animateMarker(busMarker, lastStudentLat, lastStudentLng, newLat, newLng, 900);
  busMarker.setIcon(createBusDivIcon("Bus", bearing, true));

  if (autoFollowStudent) {
    gpsMap.panTo([newLat, newLng], { animate: true, duration: 0.8 });
  }

  updateStudentTelemetry(newLat, newLng, speedKmh, studentTotalDistance, true, updatedAt);

  lastStudentLat = newLat;
  lastStudentLng = newLng;
  lastStudentTime = now;
}

function updateStudentTelemetry(lat, lng, speedKmh, totalDist, isMoving, updatedAt) {
  const statusEl = document.getElementById('gps-status-text');
  const dotEl    = document.getElementById('gps-dot');
  const latEl    = document.getElementById('coord-lat');
  const lngEl    = document.getElementById('coord-lng');
  const timeEl   = document.getElementById('coord-time');
  const speedEl  = document.getElementById('telemetry-speed');
  const distEl   = document.getElementById('telemetry-dist');

  if (statusEl) {
    statusEl.innerHTML = isMoving 
      ? `🟢 <strong style="color:#16a34a;">LIVE MOVING</strong> (${speedKmh} km/h)` 
      : `🔵 <strong style="color:#2563eb;">STATIONARY (PARKED)</strong>`;
  }
  if (dotEl) {
    dotEl.style.background = isMoving ? '#16a34a' : '#2563eb';
    dotEl.style.boxShadow = isMoving ? '0 0 10px #16a34a' : 'none';
  }
  if (latEl && lat) latEl.textContent = parseFloat(lat).toFixed(6);
  if (lngEl && lng) lngEl.textContent = parseFloat(lng).toFixed(6);
  if (timeEl) {
    const d = updatedAt ? new Date(updatedAt) : new Date();
    timeEl.textContent = !isNaN(d.getTime()) ? d.toLocaleTimeString('en-IN') : 'Just now';
  }
  if (speedEl) speedEl.textContent = `${speedKmh} km/h`;
  if (distEl) distEl.textContent = totalDist > 1000 ? `${(totalDist/1000).toFixed(2)} km` : `${Math.round(totalDist)} m`;
}

function startGPSPolling(busId, busNumber, intervalMs = 1500) {
  pollGPSLocation(busId, busNumber);
  if (pollingInterval) clearInterval(pollingInterval);
  pollingInterval = setInterval(() => {
    pollGPSLocation(busId, busNumber);
  }, intervalMs);
}

function stopGPSPolling() {
  if (pollingInterval) {
    clearInterval(pollingInterval);
    pollingInterval = null;
  }
}

async function pollGPSLocation(busId, busNumber) {
  try {
    const res = await fetch(`/gps?busId=${busId}`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();

    const statusEl = document.getElementById('gps-status-text');
    const dotEl    = document.getElementById('gps-dot');

    if (data && data.latitude && data.longitude) {
      if (!gpsMap) {
        initStudentMap(data.latitude, data.longitude, busNumber);
      } else {
        moveBusMarker(data.latitude, data.longitude, data.updatedAt);
      }

      if (data.isStopped) {
        if (statusEl) statusEl.innerHTML = `🔴 <strong style="color:#dc2626;">Driver Stopped Sharing (${data.busNumber || busNumber})</strong>`;
        if (dotEl) { dotEl.style.background = '#dc2626'; dotEl.style.boxShadow = 'none'; }
      } else if (data.isLive === false) {
        if (statusEl) statusEl.innerHTML = `🟠 <strong style="color:#ea580c;">Signal Stale (${data.busNumber || busNumber})</strong> (Last fix: ${data.diffSeconds ? Math.round(data.diffSeconds/60) + ' min ago' : 'Recently'})`;
        if (dotEl) { dotEl.style.background = '#ea580c'; dotEl.style.boxShadow = 'none'; }
      } else if (data.freshness === 'Delayed') {
        if (statusEl) statusEl.innerHTML = `🟡 <strong style="color:#d97706;">SIGNAL DELAYED (${data.busNumber || busNumber})</strong> (${data.diffSeconds}s ago)`;
        if (dotEl) { dotEl.style.background = '#d97706'; dotEl.style.boxShadow = 'none'; }
      }
    } else {
      if (statusEl) statusEl.innerHTML = `⏳ <strong style="color:#ea580c;">Waiting for Driver (${busNumber}) to start live location sharing...</strong>`;
      if (dotEl) { dotEl.style.background = '#94a3b8'; dotEl.style.boxShadow = 'none'; }
    }
  } catch (err) {
    console.warn('[GPS Poll]:', err.message);
  }
}

function reCenterStudentMap() {
  if (gpsMap && lastStudentLat && lastStudentLng) {
    gpsMap.setView([lastStudentLat, lastStudentLng], 18, { animate: true });
    autoFollowStudent = true;
    showToast('Camera re-centered on live bus location', 'info');
  }
}

// ============================================================
// DRIVER SIDE MAP INITIALIZATION & STREAMING
// ============================================================

function initDriverMap() {
  if (driverMap !== null) return;
  const mapEl = document.getElementById('driver-map');
  if (!mapEl) return;

  const lat = 15.8734;
  const lng = 74.5350;

  driverMap = L.map('driver-map', {
    center: [lat, lng],
    zoom: 18,
    zoomControl: true,
    attributionControl: true
  });

  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '&copy; OpenStreetMap contributors',
    maxZoom: 19
  }).addTo(driverMap);

  setTimeout(() => { if (driverMap) driverMap.invalidateSize(); }, 200);
  setTimeout(() => { if (driverMap) driverMap.invalidateSize(); }, 600);
  setTimeout(() => { if (driverMap) driverMap.invalidateSize(); }, 1200);

  // Pre-load current selected bus location immediately so a bus icon is always visible!
  const busSelect = document.getElementById('busSelect');
  if (busSelect && busSelect.value) {
    loadBusLocationOnMap(busSelect.value);
  }
}

// Immediately load bus location from database onto driver map
async function loadBusLocationOnMap(busId) {
  try {
    const res = await fetch(`/gps?busId=${busId}`);
    if (!res.ok) return;
    const data = await res.json();
    if (data && data.latitude && data.longitude) {
      const lat = parseFloat(data.latitude);
      const lng = parseFloat(data.longitude);

      if (driverMap) {
        if (!driverMarker) {
          driverMarker = L.marker([lat, lng], { icon: createDriverDivIcon(0, false) })
            .addTo(driverMap)
            .bindPopup(`<strong>🚌 Current Vehicle Location</strong><br/>Lat: ${lat.toFixed(6)}, Lng: ${lng.toFixed(6)}`)
            .openPopup();
        } else {
          driverMarker.setLatLng([lat, lng]);
        }
        driverMap.setView([lat, lng], 18);
      }
      lastDriverLat = lat;
      lastDriverLng = lng;
      updateDriverTelemetryDisplay(lat, lng, 10, 0, 0);
    }
  } catch(e) {}
}

function startSendingGPS(busId) {
  if (!navigator.geolocation) {
    showToast('Geolocation is not supported by your browser.', 'error');
    updateDriverStatus('Geolocation Not Supported', 'red');
    return;
  }

  isSendingGPS = true;
  driverTotalDistance = 0;
  updateDriverStatus('Acquiring device location...', 'orange');

  if ('wakeLock' in navigator) {
    try { navigator.wakeLock.request('screen').catch(() => {}); } catch(e){}
  }

  // 1. Two-stage fast acquisition: Try high accuracy first, fallback to Wi-Fi/Network within 3.5s
  navigator.geolocation.getCurrentPosition(
    (pos) => onDriverLocationUpdate(busId, pos),
    (err) => {
      console.warn('[GPS High Accuracy Timeout - falling back to network]:', err.message);
      navigator.geolocation.getCurrentPosition(
        (posFallback) => onDriverLocationUpdate(busId, posFallback),
        (errFallback) => onGPSError(errFallback),
        { enableHighAccuracy: false, maximumAge: 10000, timeout: 8000 }
      );
    },
    { enableHighAccuracy: true, maximumAge: 0, timeout: 3500 }
  );

  // 2. Continuous watchPosition
  geoWatchId = navigator.geolocation.watchPosition(
    (pos) => onDriverLocationUpdate(busId, pos),
    (err) => {
      if (err.code === 3 || err.code === 2) {
        if (geoWatchId !== null) navigator.geolocation.clearWatch(geoWatchId);
        geoWatchId = navigator.geolocation.watchPosition(
          (p) => onDriverLocationUpdate(busId, p),
          (e2) => onGPSError(e2),
          { enableHighAccuracy: false, maximumAge: 2000, timeout: 8000 }
        );
      } else {
        onGPSError(err);
      }
    },
    { enableHighAccuracy: true, maximumAge: 1000, timeout: 8000 }
  );

  // 3. Gentle heartbeat (queries every 4s if watchPosition is silent)
  if (gpsHeartbeatInterval) clearInterval(gpsHeartbeatInterval);
  gpsHeartbeatInterval = setInterval(() => {
    if (!isSendingGPS) return;
    navigator.geolocation.getCurrentPosition(
      (pos) => onDriverLocationUpdate(busId, pos),
      (err) => console.warn('[GPS Pulse]', err.message),
      { enableHighAccuracy: false, maximumAge: 2000, timeout: 5000 }
    );
  }, 4000);

  console.log('[GPS Driver] Active broadcaster for Bus:', busId);
}

async function stopSendingGPS(busId) {
  if (geoWatchId !== null) {
    navigator.geolocation.clearWatch(geoWatchId);
    geoWatchId = null;
  }
  if (gpsHeartbeatInterval !== null) {
    clearInterval(gpsHeartbeatInterval);
    gpsHeartbeatInterval = null;
  }
  isSendingGPS = false;
  if (busId) {
    try {
      await fetch('/gps/stop', {
        method: 'POST',
        body: new URLSearchParams({ busId }),
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });
    } catch (e) {
      console.warn('[GPS Stop Notify]:', e.message);
    }
  }
  updateDriverStatus('GPS Paused / Stopped', 'red');
  showToast('GPS transmission stopped.', 'info');
}

async function onDriverLocationUpdate(busId, pos) {
  const { latitude, longitude, accuracy, speed } = pos.coords;
  const now = Date.now();

  // First reading initialization (NEVER discarded, always shows the bus symbol immediately!)
  if (!lastDriverLat || !lastDriverLng) {
    lastDriverLat = latitude;
    lastDriverLng = longitude;
    lastDriverTime = now;
    driverTotalDistance = 0;

    if (driverMap) {
      if (!driverMarker) {
        driverMarker = L.marker([latitude, longitude], { icon: createDriverDivIcon(0, false) })
          .addTo(driverMap)
          .bindPopup(`<strong>🚌 Live Vehicle Location</strong><br/>Lat: ${latitude.toFixed(6)}, Lng: ${longitude.toFixed(6)}`)
          .openPopup();
      } else {
        driverMarker.setLatLng([latitude, longitude]);
      }
      driverMap.setView([latitude, longitude], 18);
    }
    updateDriverStatus('🟢 Live Location Active', 'green');
    updateDriverTelemetryDisplay(latitude, longitude, accuracy, 0, 0);
    transmitCoordinatesToServer(busId, latitude, longitude);
    return;
  }

  const distMeters = haversineMeters(lastDriverLat, lastDriverLng, latitude, longitude);

  // Filter out crazy jumps (> 2 km)
  if (distMeters > 2000) {
    driverTotalDistance = 0;
    driverMarker.setLatLng([latitude, longitude]);
    driverMap.setView([latitude, longitude], 18);
    lastDriverLat = latitude;
    lastDriverLng = longitude;
    lastDriverTime = now;
    updateDriverStatus('🟢 Live Location Active', 'green');
    updateDriverTelemetryDisplay(latitude, longitude, accuracy, 0, 0);
    transmitCoordinatesToServer(busId, latitude, longitude);
    return;
  }

  // DEADBAND FILTER: If movement is less than 7 meters, the phone is STILL!
  if (distMeters < MOVEMENT_THRESHOLD_METERS) {
    updateDriverStatus('🟢 Live at Location (Stationary)', 'green');
    updateDriverTelemetryDisplay(lastDriverLat, lastDriverLng, accuracy, 0, driverTotalDistance);
    return;
  }

  // TRUE MOVEMENT: Phone actually walked or vehicle drove >= 7 meters!
  const timeDeltaSec = Math.max((now - lastDriverTime) / 1000, 0.5);
  let speedKmh = 0;
  if (speed !== null && speed !== undefined && speed > 0) {
    speedKmh = Math.round(speed * 3.6);
  } else {
    speedKmh = Math.min(Math.round((distMeters / timeDeltaSec) * 3.6), 110);
  }

  const bearing = calculateBearing(lastDriverLat, lastDriverLng, latitude, longitude);
  driverTotalDistance += distMeters;

  if (driverMap) {
    animateMarker(driverMarker, lastDriverLat, lastDriverLng, latitude, longitude, 900);
    driverMarker.setIcon(createDriverDivIcon(bearing, true));

    if (autoFollowDriver) {
      driverMap.panTo([latitude, longitude], { animate: true, duration: 0.8 });
    }
  }

  updateDriverStatus(`🟢 Moving Live (${speedKmh} km/h)`, 'green');
  updateDriverTelemetryDisplay(latitude, longitude, accuracy, speedKmh, driverTotalDistance);

  lastDriverLat = latitude;
  lastDriverLng = longitude;
  lastDriverTime = now;

  transmitCoordinatesToServer(busId, latitude, longitude);
}

function updateDriverTelemetryDisplay(lat, lng, accuracy, speedKmh, totalDist) {
  const driverLatEl = document.getElementById('driver-lat');
  const driverLngEl = document.getElementById('driver-lng');
  const driverAccEl = document.getElementById('driver-accuracy');
  const speedEl     = document.getElementById('driver-speed');
  const distEl      = document.getElementById('driver-distance');

  if (driverLatEl) driverLatEl.textContent = parseFloat(lat).toFixed(6);
  if (driverLngEl) driverLngEl.textContent = parseFloat(lng).toFixed(6);
  if (driverAccEl) driverAccEl.textContent = `±${Math.round(accuracy || 5)}m`;
  if (speedEl) speedEl.textContent = `${speedKmh} km/h`;
  if (distEl) distEl.textContent = totalDist > 1000 ? `${(totalDist/1000).toFixed(2)} km` : `${Math.round(totalDist)} m`;
}

async function transmitCoordinatesToServer(busId, latitude, longitude) {
  try {
    const params = new URLSearchParams({
      busId: busId,
      latitude: latitude,
      longitude: longitude
    });

    const response = await fetch('/gps', {
      method: 'POST',
      body: params,
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
    });

    if (!response.ok) {
      const errData = await response.json().catch(() => ({}));
      throw new Error(errData.error || errData.message || `HTTP ${response.status}`);
    }

    const result = await response.json();
    if (result.status === 'ok' || result.success) {
      const countEl = document.getElementById('update-count');
      if (countEl) countEl.textContent = (parseInt(countEl.textContent || '0') + 1);
    }
  } catch (err) {
    console.warn('[GPS Transmit Warning]:', err.message);
  }
}

function reCenterDriverMap() {
  if (driverMap && lastDriverLat && lastDriverLng) {
    driverMap.setView([lastDriverLat, lastDriverLng], 18, { animate: true });
    autoFollowDriver = true;
    showToast('Driver view re-centered on current location', 'info');
  }
}

function toggleMapFullscreen(elementId) {
  const el = document.getElementById(elementId);
  if (!el) return;

  if (!document.fullscreenElement) {
    el.requestFullscreen().catch(() => {});
  } else {
    document.exitFullscreen().catch(() => {});
  }
}

window.addEventListener('resize', () => {
  if (gpsMap) gpsMap.invalidateSize();
  if (driverMap) driverMap.invalidateSize();
});

document.addEventListener('fullscreenchange', () => {
  setTimeout(() => {
    if (gpsMap) gpsMap.invalidateSize();
    if (driverMap) driverMap.invalidateSize();
  }, 200);
});

function drawRouteOnMap(stops, mapRef) {
  if (!stops || stops.length === 0 || !mapRef) return;
  stops.forEach((stop, index) => {
    const lat = parseFloat(stop.latitude);
    const lng = parseFloat(stop.longitude);
    if (isNaN(lat) || isNaN(lng)) return;
    const color = index === 0 ? '#16a34a' : (index === stops.length - 1 ? '#7c3aed' : '#2563eb');
    L.marker([lat, lng], {
      icon: L.divIcon({
        html: `<div style="
          background:${color};border-radius:50%;width:26px;height:26px;
          border:2px solid white;display:flex;align-items:center;justify-content:center;
          font-size:11px;font-weight:700;color:white;box-shadow:0 2px 6px rgba(0,0,0,0.3);
        ">${index+1}</div>`,
        iconSize: [26,26], iconAnchor: [13,13], className: ''
      })
    }).addTo(mapRef)
      .bindPopup(`<strong>${stop.stopName}</strong><br/><small>Stop #${index+1}</small>`);
  });
}

function onGPSError(error) {
  const messages = {
    1: 'Location permission was denied. Tap the lock/tune icon near your browser URL bar and change Location to "Allow", then try again.',
    2: 'GPS position unavailable. Please ensure device location/GPS is switched ON.',
    3: 'Location request timed out. Retrying connection...'
  };
  const msg = messages[error.code] || 'Unable to access GPS coordinates.';
  showToast(msg, 'error', 6000);
  updateDriverStatus(error.code === 1 ? 'Permission Denied' : 'GPS Signal Issue', 'red');

  const alertEl = document.getElementById('gps-permission-alert');
  const alertText = document.getElementById('gps-permission-text');
  if (alertEl && alertText) {
    alertText.innerHTML = `<strong>Attention Driver:</strong> ${msg}`;
    alertEl.style.display = 'block';
  }
}

function updateDriverStatus(text, color) {
  const statusEl = document.getElementById('driver-status');
  const dotEl    = document.getElementById('driver-dot');
  const colors   = { green: '#16a34a', orange: '#ea580c', red: '#dc2626' };
  if (statusEl) statusEl.innerHTML = text;
  if (dotEl) {
    dotEl.style.background = colors[color] || '#94a3b8';
    dotEl.style.boxShadow  = color === 'green' ? '0 0 10px #16a34a' : 'none';
  }
}

document.addEventListener('DOMContentLoaded', function() {
  const driverMapEl = document.getElementById('driver-map');
  if (driverMapEl) {
    initDriverMap();
  }
});

window.addEventListener('beforeunload', function() {
  stopGPSPolling();
  if (geoWatchId !== null && navigator.geolocation) {
    navigator.geolocation.clearWatch(geoWatchId);
  }
});
