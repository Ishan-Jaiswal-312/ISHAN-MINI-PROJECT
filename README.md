# 🚌 Smart Campus Event Transportation & Dynamic Route Recommendation System

**KLE Technological University — School of Computer Science & Engineering**  
**Mini Project (Team 14 · Div B)**

---

## 🔗 Quick Links
* **GitHub Repository:** `https://github.com/Reshma-hash/mini-project`
* **Local Web Application:** `http://localhost:3000` *(after starting MySQL and `node server.js`)*

---

## 1. Project Introduction
The **Smart Campus Event Transportation and Dynamic Route Recommendation System** is a full-stack web platform built to coordinate daily college bus timetables and campus event transit. It connects **Students**, **Transport Drivers**, **Coordinators**, and **Administrators** in real time with smart search, stop-wise arrival schedules, automated disruption alerts, DSA-based route recommendations, and live Leaflet GPS vehicle tracking.

---

## 2. Problem Statement
Campus transit schedules frequently change due to technical fests, sports events, traffic delays, or vehicle breakdowns. Without a centralized platform:
1. Students lack visibility into exact pickup stop timings and live bus locations.
2. Coordinators risk double-booking buses across overlapping event schedules.
3. Bus cancellations or timing changes fail to reach affected students promptly, and students have no automated alternative route guidance.

---

## 3. Objectives
1. Provide a unified **Student Portal** with smart search (by bus, stop, route, or event), **My Transport** personal preferences, and **Everyday Timetable** (Routes `R1`–`R8`).
2. Implement **Live GPS Tracking** from an authorized driver's mobile device to the student Leaflet.js map without full-page reloads.
3. Integrate **DSA Engines** directly into core workflows:
   * **Interval Overlap Detection** (`ScheduleConflictDetector`) to prevent double-booking.
   * **Greedy Replacement Selection** (`ReplacementBusFinder`) during cancellations.
   * **Haversine Distance + Breadth-First Search (BFS)** (`RouteGraph`) to recommend nearby stops and alternative routes.
4. Enforce **Atomic Transactions** and **Role-Based Access Control (RBAC)** across Admin, Coordinator, Driver, and Student portals.
5. Automatically broadcast **event, bus, schedule, cancellation, and replacement notifications** to students.

---

## 4. System Architecture (3-Tier Architecture)

```text
┌───────────────────────────────────────────────────────────────────────────┐
│                      TIER 1: PRESENTATION (Client)                        │
│   HTML5 • CSS3 (Navy/White Theme) • Vanilla JS (ES6+) • EJS Templates     │
│   Leaflet.js + OpenStreetMap • W3C Geolocation API (watchPosition)        │
└────────────────────────────────────┬──────────────────────────────────────┘
                                     │ HTTP / JSON / Session Cookies
                                     ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                   TIER 2: APPLICATION & DSA ENGINE                        │
│   Node.js + Express.js (`server.js`) • RBAC & Auth (`SHA-256`, Sessions)  │
│   DSA Engine (`dsa.js`): Interval Overlap, Greedy Search, Haversine + BFS │
│   *(Java Servlets/JSP + OS Thread reference also archived under `src/`)*  │
└────────────────────────────────────┬──────────────────────────────────────┘
                                     │ TCP/IP Port 3306 (`mysql2/promise`)
                                     ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                       TIER 3: DATABASE (MySQL / MariaDB)                  │
│   `smart_campus_transport` (10 InnoDB Relational Tables, FKs & Indexes)   │
└───────────────────────────────────────────────────────────────────────────┘
```

---

## 5. Technology Stack

| Layer | Technologies Used |
|---|---|
| **Frontend** | HTML5, CSS3 (`public/css/style.css`), JavaScript ES6+, EJS (`views/`), Leaflet.js, OpenStreetMap |
| **Geolocation** | W3C Browser Geolocation API (`navigator.geolocation.watchPosition`) |
| **Backend** | Node.js (v18+), Express.js, `express-session`, `mysql2/promise` |
| **Database** | MySQL / MariaDB (`InnoDB`, 3NF relational schema, prepared statements) |
| **DSA Engine** | Custom JavaScript module (`dsa.js`): Interval Scheduling, Greedy Linear Search, Adjacency-List Graph + BFS, Haversine |
| **Security** | SHA-256 password hashing (`SHA2(?, 256)`), `httpOnly` session cookies, RBAC (`401`/`403` guards), SQL injection & EJS XSS protection |

---

## 6. Database Design (`database/schema.sql`)
Database: `smart_campus_transport` (Port `3306`, InnoDB)

| Table | Purpose | Key Constraints |
|---|---|---|
| `users` | Student, Admin, Coordinator, Driver accounts | PK `user_id`, UNIQUE `username`, `email`, `srn` |
| `buses` | Fleet buses, assigned driver name & phone, status | PK `bus_id`, UNIQUE `bus_number` |
| `routes` | Campus transit routes (`R1`–`R8` & event routes) | PK `route_id` |
| `stops` | Bus stop names, areas, GPS latitude/longitude | PK `stop_id` |
| `route_stops` | Ordered stop sequence & pickup times per route | PK `id`, UNIQUE `(route_id, stop_id)`, FKs to `routes`, `stops` |
| `events` | Campus events with venue, date, time, status | PK `event_id`, FK `created_by` → `users` |
| `schedules` | Event-to-bus-to-route time assignments | PK `schedule_id`, FKs to `events`, `buses`, `routes`, INDEX `(bus_id, schedule_date)` |
| `gps_locations` | Live driver telemetry (`lat`, `lng`, `is_active`, `updated_at`) | PK `location_id`, UNIQUE `bus_id`, FK `bus_id` → `buses` |
| `notifications` | Broadcast & auto-generated transit alerts | PK `notification_id`, FKs to `buses`, `events` |
| `student_preferences` | Saved personal bus & pickup stop for **My Transport** | PK `id`, UNIQUE `user_id`, FKs to `users`, `buses`, `stops` |

---

## 7. Data Flow & Workflow (DFD)

### A. Live GPS Tracking Workflow
```text
Authorized Driver Mobile Browser (`/driver/gps-sender`)
  │  navigator.geolocation.watchPosition()
  ▼
POST /gps { busId, latitude, longitude }  [Requires DRIVER / ADMIN / COORDINATOR session]
  │  MySQL ON DUPLICATE KEY UPDATE (`is_active = 1, updated_at = NOW()`)
  ▼
`gps_locations` Table (MySQL)
  ▲
  │  Polled every 1.5s via `fetch('/gps?busId=...')`
Student Live Tracking Map (`/student/search?busId=...`)
  │  Smooth animated Leaflet bus marker + Freshness badge (`Live` / `Delayed` / `Stale` / `Stopped`)
  ▼
When driver clicks "Stop Sharing Location" → POST /gps/stop (`is_active = 0`)
```

### B. Cancellation, Atomic Transaction & Route Recommendation Workflow
```text
Admin / Coordinator cancels a scheduled bus (`/cancellation`)
  │  BEGIN TRANSACTION
  ├──► Mark schedule & bus CANCELLED
  ├──► Run `ReplacementBusFinder.findReplacement()` (Greedy + `busHasConflict`)
  ├──► If free bus found → Assign replacement schedule & mark bus ASSIGNED
  ├──► Insert REPLACEMENT or CANCELLATION alert into `notifications`
  └──► COMMIT (or ROLLBACK completely on error)
         │
         ▼
If no replacement exists → Student view triggers `RouteGraph` BFS + Haversine (`/alternative-route`)
```

---

## 8. Module Descriptions
1. **Authentication & RBAC (`server.js`, `views/login.ejs`, `views/register.ejs`):** Supports Student registration with validation, SHA-256 credential verification, and role routing for `STUDENT`, `ADMIN`, `COORDINATOR`, and `DRIVER`.
2. **Student Dashboard & Smart Search (`views/student/dashboard.ejs`):** Unified search across buses, intermediate stops, routes, and events; displays active campus events and latest unread alert banner.
3. **My Transport (`views/student/my-transport.ejs`):** Allows students to save their regular bus & pickup stop and view pickup timings, driver details, live GPS state, and bus-specific alerts in one place.
4. **Everyday Timetable & Live Map (`views/student/timetable.ejs`, `views/student/bus-info.ejs`):** Covers 8 daily college routes (`R1`–`R8`) with direct **Live Map Tracking** integration.
5. **Admin & Coordinator Governance (`views/admin/*.ejs`):** Full CRUD for Events, Buses, Routes/Stop Timings, Conflict-Checked Schedules, Atomic Bus Cancellation/Replacement, Broadcast Alerts, and DSA Overview (`/dsa-overview`).
6. **Driver Telemetry Console (`views/driver/gps-sender.ejs`, `public/js/gps-tracker.js`):** Real-time GPS broadcasting using browser geolocation with permission-error guidance, jitter deadband filtering (`7m`), speed calculation, and clean stop-sharing endpoint.

---

## 9. Installation & Execution Steps

### Prerequisites
* **Node.js** (v18 or higher)
* **MySQL / MariaDB** (e.g., XAMPP MySQL on port `3306`)

### Setup & Run
1. **Clone the repository:**
   ```bash
   git clone https://github.com/Reshma-hash/mini-project.git
   cd mini-project
   ```
2. **Configure environment (optional for custom DB credentials):**
   Copy `.env.example` to `.env` if needed (defaults connect to `localhost:3306`, user `root`, empty password, database `smart_campus_transport`).
3. **Import the database schema & sample data:**
   ```bash
   mysql -u root < database/schema.sql
   ```
4. **Install dependencies & start the server:**
   ```bash
   npm install
   node server.js
   ```
   *(On Windows, you can also double-click `run_node.bat`.)*
5. **Open the application:**
   Visit **`http://localhost:3000`**
6. **Run the verification test suite:**
   ```bash
   npm test
   ```
   *(Executes `gate3-verify.js` checking DSA algorithms, RBAC, My Transport, GPS auth/stop, concurrency, SQLi/XSS, and InnoDB rollback.)*

---

## 10. Demo Credentials

| Role | Username | Password | Access |
|---|---|---|---|
| **Admin** | `admin` | `Admin@123` | Full governance dashboard, fleet, routes, schedules, cancellations, DSA overview |
| **Coordinator** | `coordinator1` | `Coord@123` | Transit management portal (events, buses, routes, schedules, cancellations, alerts) |
| **Student** | `student1` | `Student@123` | Smart search, My Transport, timetable, live map, notifications |
| **Driver** | `driver1` | `Driver@123` | Mobile GPS telemetry console (`/driver/gps-sender`) |

---

## 11. API Documentation

| Endpoint | Method | Auth / Role | Description |
|---|---|---|---|
| `/login`, `/register`, `/logout` | `GET`/`POST` | Public | Authentication & student registration |
| `/dashboard` | `GET` | Any Auth | Role-based dashboard (`ADMIN`/`COORDINATOR` vs `STUDENT` vs `DRIVER`) |
| `/timetable` | `GET` | Public | Everyday `R1`–`R8` college bus timetable |
| `/student/search` | `GET` | Any Auth | Search buses/stops/events or open live tracking (`?busId=` / `?eventId=`) |
| `/my-transport` | `GET`/`POST` | Any Auth | View/save student personal bus & pickup stop |
| `/notifications` | `GET`/`POST` | Any Auth | View alerts, mark read; `ADMIN`/`COORDINATOR` can broadcast |
| `/events`, `/buses`, `/routes`, `/schedules`, `/cancellation` | `GET`/`POST` | `ADMIN` / `COORDINATOR` | Fleet/event/route management (`403` for Student/Driver) |
| `/dsa-overview` | `GET` | Any Auth | Live DSA execution trace, DB rollback proof, and architecture reference |
| `/driver/gps-sender` | `GET` | `DRIVER` / `ADMIN` / `COORDINATOR` | Driver live GPS broadcasting UI |
| `/gps` | `POST` | `DRIVER` / `ADMIN` / `COORDINATOR` | Upsert live bus `{ busId, latitude, longitude }` (`is_active = 1`) |
| `/gps/stop` | `POST` | `DRIVER` / `ADMIN` / `COORDINATOR` | Mark bus tracking stopped (`is_active = 0`) |
| `/gps?busId=<id>` | `GET` | Public | Fetch latest coordinates, `isLive`, and `freshness` (`Live`/`Delayed`/`Stale`) |
| `/alternative-route` | `GET` | Public | Graph BFS & Haversine (`?destinationStopId=` or `?lat=&lng=`) recommendations |

---

## 12. Notes on Live GPS Device Permissions
* Modern browsers require **HTTPS** (or `localhost`) for `navigator.geolocation`. When testing from a mobile phone over LAN Wi-Fi (`http://<laptop-ip>:3000`), allow location access in browser settings or serve via HTTPS tunnel (`ngrok` / local TLS) if the mobile browser blocks geolocation on plain HTTP.
* Always click **"Stop Sharing Location"** when finishing a trip so `POST /gps/stop` immediately marks the vehicle inactive.
