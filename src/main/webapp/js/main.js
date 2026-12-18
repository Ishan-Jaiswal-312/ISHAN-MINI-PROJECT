/**
 * Smart Campus Event Transportation System
 * Main JavaScript Utilities
 * Engine: Web Technologies & Networks
 * 
 * This file provides common client-side utilities:
 * - Modal management
 * - Form validation
 * - AJAX helpers
 * - Toast notifications
 * - Dynamic table search/filter
 */

// ============================================================
// MODAL MANAGEMENT
// Open and close modal dialogs dynamically
// ============================================================

/**
 * Opens a modal dialog by ID
 * @param {string} modalId - The ID of the modal backdrop element
 */
function openModal(modalId) {
  const modal = document.getElementById(modalId);
  if (modal) {
    modal.classList.add('open');
    modal.classList.add('active');
    modal.style.display = 'flex';
    document.body.style.overflow = 'hidden'; // Prevent background scroll
  }
}

/**
 * Closes a modal dialog by ID
 * @param {string} modalId - The ID of the modal backdrop element
 */
function closeModal(modalId) {
  const modal = document.getElementById(modalId);
  if (modal) {
    modal.classList.remove('open');
    modal.classList.remove('active');
    modal.style.display = 'none';
    document.body.style.overflow = '';
  }
}

// Close modal when clicking outside of it (on the backdrop)
document.addEventListener('click', function(e) {
  if (e.target.classList.contains('modal-backdrop') || (e.target.classList.contains('modal') && !e.target.closest('.modal-content'))) {
    e.target.classList.remove('open');
    e.target.classList.remove('active');
    e.target.style.display = 'none';
    document.body.style.overflow = '';
  }
});

// Close modal with Escape key
document.addEventListener('keydown', function(e) {
  if (e.key === 'Escape') {
    document.querySelectorAll('.modal, .modal-backdrop').forEach(m => {
      m.classList.remove('open');
      m.classList.remove('active');
      m.style.display = 'none';
      document.body.style.overflow = '';
    });
  }
});

// ============================================================
// TOAST NOTIFICATION SYSTEM
// Shows temporary popup messages (success, error, info, warning)
// ============================================================

// Create toast container if it doesn't exist
function ensureToastContainer() {
  let container = document.getElementById('toast-container');
  if (!container) {
    container = document.createElement('div');
    container.id = 'toast-container';
    container.style.cssText = `
      position: fixed; bottom: 2rem; right: 2rem; z-index: 9999;
      display: flex; flex-direction: column; gap: 0.75rem;
      max-width: 360px;
    `;
    document.body.appendChild(container);
  }
  return container;
}

/**
 * Show a toast notification
 * @param {string} message  - The message to display
 * @param {string} type     - 'success' | 'error' | 'warning' | 'info'
 * @param {number} duration - Duration in ms (default 3500)
 */
function showToast(message, type = 'info', duration = 3500) {
  const container = ensureToastContainer();

  // Map type to color + icon
  const typeMap = {
    success: { color: '#34d399', icon: '✓', bg: 'rgba(52,211,153,0.12)', border: 'rgba(52,211,153,0.3)' },
    error:   { color: '#f87171', icon: '✕', bg: 'rgba(248,113,113,0.12)', border: 'rgba(248,113,113,0.3)' },
    warning: { color: '#fb923c', icon: '⚠', bg: 'rgba(251,146,60,0.12)',  border: 'rgba(251,146,60,0.3)' },
    info:    { color: '#4f9eff', icon: 'ℹ', bg: 'rgba(79,158,255,0.12)',  border: 'rgba(79,158,255,0.3)' }
  };
  const t = typeMap[type] || typeMap.info;

  const toast = document.createElement('div');
  toast.style.cssText = `
    display: flex; align-items: center; gap: 0.75rem;
    background: ${t.bg}; border: 1px solid ${t.border};
    border-left: 3px solid ${t.color}; border-radius: 10px;
    padding: 0.9rem 1.25rem; color: #f0f4ff;
    font-family: 'Inter', sans-serif; font-size: 0.9rem;
    box-shadow: 0 8px 24px rgba(0,0,0,0.4);
    animation: slideUp 0.3s ease;
    backdrop-filter: blur(10px); cursor: pointer;
  `;
  toast.innerHTML = `
    <span style="color:${t.color};font-size:1.1rem;font-weight:700;">${t.icon}</span>
    <span style="flex:1;">${message}</span>
    <span style="color:#64748b;font-size:0.8rem;">×</span>
  `;

  // Click to dismiss
  toast.addEventListener('click', () => removeToast(toast));

  container.appendChild(toast);

  // Auto remove after duration
  setTimeout(() => removeToast(toast), duration);
}

function removeToast(toast) {
  toast.style.animation = 'fadeIn 0.2s ease reverse';
  setTimeout(() => toast.remove(), 200);
}

// ============================================================
// TABLE SEARCH FILTER
// Filters table rows based on a search input
// ============================================================

/**
 * Set up a live search filter for a table
 * @param {string} inputId - ID of the search input element
 * @param {string} tableId - ID of the table to filter
 */
function setupTableSearch(inputId, tableId) {
  const input = document.getElementById(inputId);
  const table = document.getElementById(tableId);
  if (!input || !table) return;

  input.addEventListener('input', function() {
    const query = this.value.toLowerCase().trim();
    const rows  = table.querySelectorAll('tbody tr');

    rows.forEach(row => {
      // Check if any cell text matches the query
      const text = row.textContent.toLowerCase();
      row.style.display = text.includes(query) ? '' : 'none';
    });
  });
}

// ============================================================
// CONFIRM ACTION DIALOG
// Shows a confirmation before performing dangerous actions (delete/cancel)
// ============================================================

/**
 * Show a confirmation dialog and execute callback if confirmed
 * @param {string}   message  - Confirmation message
 * @param {Function} callback - Function to call if user confirms
 * @param {string}   type     - 'danger' | 'warning'
 */
function confirmAction(message, callback, type = 'danger') {
  // Create confirm dialog
  const overlay = document.createElement('div');
  overlay.style.cssText = `
    position:fixed;inset:0;z-index:9998;
    background:rgba(0,0,0,0.7);backdrop-filter:blur(4px);
    display:flex;align-items:center;justify-content:center;
  `;

  const color = type === 'danger' ? '#f87171' : '#fb923c';

  overlay.innerHTML = `
    <div style="
      background:#0f1629;border:1px solid rgba(255,255,255,0.08);border-radius:16px;
      padding:2rem;max-width:420px;width:90%;box-shadow:0 16px 48px rgba(0,0,0,0.5);
      animation:slideUp 0.3s ease;
    ">
      <div style="font-size:2.5rem;text-align:center;margin-bottom:1rem;">⚠️</div>
      <h3 style="font-family:'Outfit',sans-serif;font-weight:700;margin-bottom:0.75rem;text-align:center;color:#f0f4ff;">Are you sure?</h3>
      <p style="color:#94a3b8;text-align:center;font-size:0.9rem;margin-bottom:1.5rem;">${message}</p>
      <div style="display:flex;gap:0.75rem;justify-content:center;">
        <button id="confirm-cancel-btn" style="
          flex:1;padding:0.65rem;border-radius:8px;border:1px solid rgba(255,255,255,0.08);
          background:rgba(255,255,255,0.04);color:#94a3b8;cursor:pointer;font-size:0.9rem;
        ">Cancel</button>
        <button id="confirm-ok-btn" style="
          flex:1;padding:0.65rem;border-radius:8px;border:none;
          background:${color};color:white;cursor:pointer;font-size:0.9rem;font-weight:600;
        ">Confirm</button>
      </div>
    </div>
  `;

  document.body.appendChild(overlay);

  document.getElementById('confirm-cancel-btn').onclick = () => overlay.remove();
  document.getElementById('confirm-ok-btn').onclick    = () => { overlay.remove(); callback(); };
}

// ============================================================
// AJAX HELPER FUNCTIONS
// Simplified fetch wrappers for JSON API calls
// ============================================================

/**
 * GET request returning JSON
 * @param {string} url - Endpoint URL
 * @returns {Promise<Object>} - Parsed JSON response
 */
async function getJSON(url) {
  const response = await fetch(url, {
    headers: { 'Accept': 'application/json' }
  });
  if (!response.ok) throw new Error(`HTTP error: ${response.status}`);
  return response.json();
}

/**
 * POST request with JSON body
 * @param {string} url  - Endpoint URL
 * @param {Object} data - Data to POST as JSON
 * @returns {Promise<Object>} - Parsed JSON response
 */
async function postJSON(url, data) {
  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
    body: JSON.stringify(data)
  });
  if (!response.ok) throw new Error(`HTTP error: ${response.status}`);
  return response.json();
}

/**
 * POST form data (URLSearchParams)
 * @param {string} url  - Endpoint URL
 * @param {Object} data - Key-value pairs to send
 * @returns {Promise<Response>} - Fetch response
 */
async function postForm(url, data) {
  const params = new URLSearchParams(data);
  return fetch(url, { method: 'POST', body: params });
}

// ============================================================
// FORM UTILITIES
// Serialize form data and validate required fields
// ============================================================

/**
 * Get all form values as an object
 * @param {HTMLFormElement} form - The form element
 * @returns {Object} - Key-value pairs of form data
 */
function serializeForm(form) {
  const data = {};
  new FormData(form).forEach((value, key) => { data[key] = value; });
  return data;
}

/**
 * Validate that all required fields in a form are filled
 * @param {HTMLFormElement} form - The form element
 * @returns {boolean} - True if valid
 */
function validateForm(form) {
  let valid = true;
  form.querySelectorAll('[required]').forEach(field => {
    if (!field.value.trim()) {
      field.style.borderColor = '#f87171';
      field.style.boxShadow   = '0 0 0 3px rgba(248,113,113,0.15)';
      valid = false;
      // Remove error styling on focus
      field.addEventListener('focus', () => {
        field.style.borderColor = '';
        field.style.boxShadow   = '';
      }, { once: true });
    }
  });
  if (!valid) showToast('Please fill in all required fields.', 'warning');
  return valid;
}

// ============================================================
// SIDEBAR MOBILE TOGGLE
// ============================================================
function toggleSidebar() {
  const sidebar = document.querySelector('.sidebar');
  if (sidebar) sidebar.classList.toggle('open');
}

// ============================================================
// AUTO-DISMISS ALERT MESSAGES
// Alerts from server (JSP) auto-dismiss after 4 seconds
// ============================================================
document.addEventListener('DOMContentLoaded', function() {
  // Auto-dismiss alerts
  setTimeout(() => {
    document.querySelectorAll('.alert').forEach(a => {
      a.style.transition = 'opacity 0.5s ease';
      a.style.opacity = '0';
      setTimeout(() => a.remove(), 500);
    });
  }, 4000);

  // Set up table search for any table with data-searchable attribute
  document.querySelectorAll('[data-searchable]').forEach(table => {
    const inputId = table.dataset.searchInput;
    if (inputId) setupTableSearch(inputId, table.id);
  });

  // Highlight current sidebar link
  const currentPath = window.location.pathname;
  document.querySelectorAll('.sidebar-link').forEach(link => {
    if (link.getAttribute('href') && currentPath.includes(link.getAttribute('href'))) {
      link.classList.add('active');
    }
  });

  console.log('🚌 Smart Campus Transport System initialized.');
  console.log('📚 Engines: Web Tech | DBMS | DSA | OS | GPS Tracking');
});

// ============================================================
// DATE & TIME FORMATTERS
// ============================================================

/**
 * Format a date string to display format (e.g., "15 Nov 2026")
 */
function formatDate(dateStr) {
  if (!dateStr) return '-';
  const d = new Date(dateStr);
  return d.toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' });
}

/**
 * Format time from 24h to 12h with AM/PM
 */
function formatTime(timeStr) {
  if (!timeStr) return '-';
  const [h, m] = timeStr.split(':').map(Number);
  const period = h >= 12 ? 'PM' : 'AM';
  const hour12 = h % 12 || 12;
  return `${hour12}:${String(m).padStart(2,'0')} ${period}`;
}

/**
 * Time ago string (e.g., "2 minutes ago")
 */
function timeAgo(timestamp) {
  const diff = Date.now() - new Date(timestamp).getTime();
  const seconds = Math.floor(diff / 1000);
  if (seconds < 60)  return `${seconds}s ago`;
  if (seconds < 3600) return `${Math.floor(seconds/60)}m ago`;
  if (seconds < 86400) return `${Math.floor(seconds/3600)}h ago`;
  return `${Math.floor(seconds/86400)}d ago`;
}
