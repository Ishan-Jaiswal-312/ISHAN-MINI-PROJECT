# 🚌 Mini Project — Smart Campus Event Transportation & Dynamic Route Recommendation System

**KLE Technological University**
**Mini Project — School of CSE (2026)**

---

## 🔗 Quick Links
* **GitHub Repository (Source Code):** `https://github.com/Reshma-hash/mini-project`
* **Live Website (Local Server):** `http://localhost:3000` *(Run `run_node.bat` or `node server.js` with MySQL active on port `3306`)*
* **Cloud Deployment:** Connect this repo on [Railway](https://railway.app) + MySQL (`db.js` supports `MYSQL*` / `DB_*` environment variables)

---

## 📋 Project Overview

A full-stack web application (**Node.js + Express + EJS + MySQL**, with Java Servlets/JSP support) for managing daily college bus timetables and event-based campus transportation.
Students can search buses/stops/events, view everyday route schedules (R1–R8), receive instant cancellation/update alerts, and track buses live on a Leaflet GPS map.
Admins can manage events, buses, schedules (with interval-overlap conflict detection), and handle cancellations with automatic greedy replacement & student notifications.

---

## ⚙️ Five Integrated Engines

| Engine | Technology | Key Classes |
|--------|-----------|-------------|
| 🌐 Web Technologies | Java Servlets + JSP (MVC) | All `servlet/*.java`, all `*.jsp` |
| 🗄️ DBMS | MySQL + JDBC PreparedStatements | All `dao/*.java`, `schema.sql` |
| ⚙️ DSA | BFS Graph, Interval Overlap | `RouteGraph.java`, `ScheduleConflictDetector.java`, `ReplacementBusFinder.java` |
| 🖥️ OS | Threads, Blocking Queue, Mutex | `GPSUpdateThread.java`, `NotificationThread.java` |
| 📡 GPS Tracking | Browser Geolocation + Leaflet.js | `GPSServlet.java`, `gps-tracker.js` |

---

## 🗂️ Project Structure

```
SmartCampusTransport/
├── database/
│   └── schema.sql                    # MySQL schema + sample data
├── pom.xml                           # Maven dependencies
└── src/main/
    ├── java/com/smartcampus/
    │   ├── model/                    # DBMS Engine: Data models
    │   │   ├── User.java
    │   │   ├── Event.java
    │   │   ├── Bus.java
    │   │   ├── Route.java
    │   │   ├── Stop.java
    │   │   ├── Schedule.java
    │   │   ├── Notification.java
    │   │   └── GPSLocation.java
    │   ├── dao/                      # DBMS Engine: Database Access Objects
    │   │   ├── UserDAO.java
    │   │   ├── EventDAO.java
    │   │   ├── BusDAO.java
    │   │   ├── RouteDAO.java
    │   │   ├── ScheduleDAO.java
    │   │   ├── NotificationDAO.java
    │   │   └── GPSLocationDAO.java   # synchronized methods = Mutex Lock
    │   ├── dsa/                      # DSA Engine
    │   │   ├── RouteGraph.java       # Adjacency List + BFS Algorithm
    │   │   ├── ScheduleConflictDetector.java  # Interval Overlap Detection
    │   │   └── ReplacementBusFinder.java      # Linear Search + Conflict Filter
    │   ├── os/                       # OS Engine: Background Threads
    │   │   ├── GPSUpdateThread.java  # Producer-Consumer, LinkedBlockingQueue
    │   │   └── NotificationThread.java
    │   ├── servlet/                  # Web Engine: MVC Controllers
    │   │   ├── LoginServlet.java
    │   │   ├── LogoutServlet.java
    │   │   ├── DashboardServlet.java
    │   │   ├── EventServlet.java
    │   │   ├── BusServlet.java
    │   │   ├── RouteServlet.java
    │   │   ├── ScheduleServlet.java
    │   │   ├── CancellationServlet.java
    │   │   ├── GPSServlet.java
    │   │   ├── NotificationServlet.java
    │   │   ├── StudentSearchServlet.java
    │   │   └── AlternativeRouteServlet.java
    │   └── util/
    │       ├── DBConnection.java     # MySQL Singleton Connection
    │       └── SessionUtil.java      # Session/Auth helper
    └── webapp/
        ├── index.jsp
        ├── login.jsp
        ├── student/
        │   ├── dashboard.jsp         # Active events list
        │   ├── bus-info.jsp          # Bus details + Live GPS Map
        │   └── notifications.jsp
        ├── admin/
        │   ├── dashboard.jsp         # Stats + quick navigation
        │   ├── events.jsp            # CRUD events
        │   ├── buses.jsp             # Manage bus fleet
        │   ├── schedules.jsp         # Assign buses (with DSA conflict check)
        │   ├── routes.jsp            # DSA graph routes + stops
        │   ├── cancellation.jsp      # Cancel + auto-replace (DSA + OS)
        │   └── notifications.jsp
        ├── driver/
        │   └── gps-sender.jsp        # Driver shares live GPS location
        ├── css/style.css             # Dark mode design system
        ├── js/
        │   ├── main.js               # Utilities: toast, modal, AJAX
        │   └── gps-tracker.js        # Leaflet map + GPS polling
        └── WEB-INF/
            ├── web.xml
            ├── error404.jsp
            └── error500.jsp
```

---

## 🚀 Setup & Run (Node.js + Express + MySQL — Primary Portal)

### Prerequisites
- Node.js 18+ (verified on v24)
- MySQL / MariaDB (e.g., XAMPP MySQL on port `3306`)

### Step 1: Database Setup
```sql
mysql -u root < database/schema.sql
```

### Step 2: Install Dependencies & Start Server
```bash
npm install
node server.js
```
*(Or double-click `run_node.bat` on Windows.)*

### Step 3: Open the Website
Open browser: **`http://localhost:3000`**

### Step 4: Run Gate 3 Verification Tests
```bash
node gate3-verify.js
```

---

## ☕ Alternative Java / Tomcat Build (in `src/`)
```bash
mvn clean package
```
Copy `target/SmartCampusTransport.war` to Tomcat `webapps/` and open `http://localhost:9090/SmartCampusTransport`.

---

## 🔑 Demo Credentials

| Role | Username | Password |
|------|----------|----------|
| Admin | `admin` | `Admin@123` |
| Coordinator | `coordinator1` | `Coord@123` |
| Student | `student1` | `Student@123` |
| Driver | `driver1` | `Driver@123` |

---

## 🧠 DSA Algorithms Explained

### 1. RouteGraph — Breadth-First Search (BFS)
```
Graph (Adjacency List):
  College(1) → CBT(2) → Port(3) → Lake(4) → Mahantesh Nagar(5)

BFS from College(1) to Lake(4):
  Queue: [1]
  Visit 1 → enqueue neighbors [2]
  Visit 2 → enqueue neighbors [3]
  Visit 3 → enqueue neighbors [4]
  Visit 4 = TARGET → Path: [1, 2, 3, 4] ✅
```

### 2. ScheduleConflictDetector — Interval Overlap
```
Two intervals [s1,e1] and [s2,e2] CONFLICT if:
  s1 < e2  AND  s2 < e1

Example:
  Bus A: 09:00–11:00  &  Proposed: 10:30–12:00
  09:00 < 12:00 = TRUE ✓  AND  10:30 < 11:00 = TRUE ✓ → CONFLICT! ❌
```

### 3. ReplacementBusFinder — Linear Search
```
Available buses: [Bus2, Bus3, Bus4]
For each:
  → ConflictDetector(Bus2, same date+time) → No conflict → REPLACEMENT FOUND ✅
```

---

## 🖥️ OS Concepts

### GPSUpdateThread (Producer-Consumer)
```
Driver (Producer)  →  LinkedBlockingQueue  →  GPSUpdateThread (Consumer)  →  MySQL
     POST /gps              [GPS Data]              synchronized write         GPS table
```

### NotificationThread
```
CancellationServlet  →  LinkedBlockingQueue  →  NotificationThread  →  MySQL
  queueNotification()       [Notification]         take() + save()      notifications table
```

---

## 📡 GPS Live Tracking Flow

```
Driver Phone:
  navigator.geolocation.watchPosition()
        ↓ (every position change)
  POST /gps {busId, lat, lng}
        ↓
  GPSServlet → GPSUpdateThread.submitUpdate(loc)
        ↓ (background thread)
  GPSLocationDAO.upsertLocation()  [synchronized, ON DUPLICATE KEY UPDATE]
        ↓
  MySQL: gps_locations table

Student Browser:
  setInterval(pollGPSLocation, 10000)  ← every 10 seconds
        ↓
  GET /gps?busId=X → JSON {lat, lng}
        ↓
  Leaflet.js marker.setLatLng([lat, lng])
```

---

*Smart Campus Event Transportation System — Built with Java Servlets, JSP, MySQL, Leaflet.js*
