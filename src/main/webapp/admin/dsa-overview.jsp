<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String role     = (String) session.getAttribute("role");
    String fullName = (String) session.getAttribute("fullName");
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>DSA & Algorithm Overview | Smart Campus Transport</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .algo-card {
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius-lg);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: var(--shadow-sm);
            border-left: 5px solid var(--primary-blue);
            transition: box-shadow 0.2s, transform 0.2s;
        }
        .algo-card:hover {
            box-shadow: var(--shadow-md);
            transform: translateY(-2px);
        }
        .algo-card.green   { border-left-color: #16a34a; }
        .algo-card.orange  { border-left-color: #ea580c; }
        .algo-card.purple  { border-left-color: #7c3aed; }
        .algo-card.red     { border-left-color: #dc2626; }
        .algo-card.teal    { border-left-color: #0d9488; }
        .algo-card.indigo  { border-left-color: #4f46e5; }

        .algo-title {
            font-size: 1.15rem;
            font-weight: 800;
            color: var(--primary-blue);
            margin-bottom: 0.4rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        .algo-category {
            font-size: 0.72rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.08em;
            color: #ffffff;
            background: var(--primary-blue);
            border-radius: 999px;
            padding: 0.2rem 0.65rem;
        }
        .algo-category.os     { background: #7c3aed; }
        .algo-category.db     { background: #0d9488; }
        .algo-category.gps    { background: #16a34a; }
        .algo-category.web    { background: #ea580c; }

        .algo-desc {
            font-size: 0.875rem;
            color: var(--text-secondary);
            line-height: 1.6;
            margin: 0.5rem 0;
        }
        .algo-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 0.5rem;
            margin-top: 0.75rem;
        }
        .meta-pill {
            background: #f1f5f9;
            border: 1px solid var(--border-color);
            border-radius: 999px;
            padding: 0.2rem 0.75rem;
            font-size: 0.75rem;
            font-weight: 600;
            color: var(--text-primary);
        }
        .meta-pill.complexity { background: #fff7ed; border-color: #fed7aa; color: #c2410c; }
        .meta-pill.space      { background: #f0fdf4; border-color: #bbf7d0; color: #15803d; }
        .meta-pill.where      { background: #eff6ff; border-color: #bfdbfe; color: #1d4ed8; }

        .section-header {
            font-size: 1.3rem;
            font-weight: 800;
            color: var(--primary-blue);
            margin: 2rem 0 1rem;
            padding-bottom: 0.5rem;
            border-bottom: 2px solid var(--border-color);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        .summary-box {
            background: linear-gradient(135deg, #0f2b5c 0%, #1e3a8a 100%);
            color: #ffffff;
            border-radius: var(--border-radius-lg);
            padding: 2rem 2rem 1.5rem;
            margin-bottom: 2rem;
        }
        .summary-box h1 { font-size: 1.5rem; font-weight: 800; margin-bottom: 0.4rem; }
        .summary-box p { color: #cbd5e1; font-size: 0.95rem; margin-bottom: 1rem; }
        .stat-row {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
            gap: 1rem;
            margin-top: 1.25rem;
        }
        .mini-stat {
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.15);
            border-radius: var(--border-radius);
            padding: 0.75rem;
            text-align: center;
        }
        .mini-stat .num { font-size: 1.75rem; font-weight: 800; }
        .mini-stat .lbl { font-size: 0.75rem; color: #94a3b8; margin-top: 0.1rem; }
        .code-snippet {
            background: #1e293b;
            color: #e2e8f0;
            border-radius: var(--border-radius);
            padding: 1rem 1.25rem;
            font-family: monospace;
            font-size: 0.82rem;
            line-height: 1.6;
            margin-top: 0.75rem;
            overflow-x: auto;
            border: 1px solid #334155;
        }
        .code-snippet .kw  { color: #93c5fd; }
        .code-snippet .cm  { color: #64748b; }
        .code-snippet .str { color: #86efac; }
        .code-snippet .fn  { color: #fde68a; }
    </style>
</head>
<body>

<nav class="navbar">
    <div class="nav-brand">
        <span class="logo-icon">🚌</span>
        <div>
            <span>SmartCampus Transport</span>
            <span class="college-sub"><%= role != null ? role.toUpperCase() : "MANAGEMENT" %> PORTAL</span>
        </div>
    </div>
    <div class="nav-links">
        <a href="<%= request.getContextPath() %>/dashboard"    class="nav-link">🏠 Dashboard</a>
        <a href="<%= request.getContextPath() %>/events"       class="nav-link">📅 Events</a>
        <a href="<%= request.getContextPath() %>/buses"        class="nav-link">🚌 Buses</a>
        <a href="<%= request.getContextPath() %>/schedules"    class="nav-link">🗓️ Schedules</a>
        <a href="<%= request.getContextPath() %>/routes"       class="nav-link">🗺️ Routes</a>
        <a href="<%= request.getContextPath() %>/cancellation" class="nav-link">❌ Cancellation</a>
        <a href="<%= request.getContextPath() %>/logout"       class="nav-link">🚪 Sign Out</a>
    </div>
</nav>

<div class="container" style="padding-top: 2rem;">

    <!-- Hero Summary Box -->
    <div class="summary-box">
        <h1>🧠 DSA & Algorithm Engine Overview</h1>
        <p>Smart Campus Event Transportation System — KLE Technological University, Hubballi</p>
        <p style="margin:0; font-size:0.85rem; color:#94a3b8;">
            This system integrates <strong style="color:#fff">5 core computer science engines</strong>: Data Structures & Algorithms (DSA), Database Management (DBMS), Operating Systems (OS), Web Technologies & Networks, and GPS Tracking. Each algorithm is mapped to a real-world problem it solves.
        </p>
        <div class="stat-row">
            <div class="mini-stat">
                <div class="num">7</div>
                <div class="lbl">Algorithms Used</div>
            </div>
            <div class="mini-stat">
                <div class="num">5</div>
                <div class="lbl">CS Engines</div>
            </div>
            <div class="mini-stat">
                <div class="num">12+</div>
                <div class="lbl">DB Queries</div>
            </div>
            <div class="mini-stat">
                <div class="num">3</div>
                <div class="lbl">Roles / Access</div>
            </div>
            <div class="mini-stat">
                <div class="num">O(V+E)</div>
                <div class="lbl">BFS Complexity</div>
            </div>
        </div>
    </div>

    <!-- DSA SECTION -->
    <div class="section-header">📐 Section 1: DSA (Data Structures & Algorithms)</div>

    <!-- 1. Interval Overlap / Conflict Detection -->
    <div class="algo-card">
        <div class="algo-title">
            <span>⚡</span>
            Algorithm 1: Interval Scheduling Conflict Detection
            <span class="algo-category">DSA</span>
        </div>
        <div class="algo-desc">
            <strong>Problem Solved:</strong> When an Admin or Coordinator assigns a bus to an event, the system checks if that bus is already scheduled during the same time slot on the same date. This prevents double-booking (e.g., Bus 5 assigned to both Garba Night and Hackathon at 6:00 PM).<br><br>
            <strong>Algorithm:</strong> Interval Overlap Detection. Two time intervals [s1, e1] and [s2, e2] on the same date CONFLICT if:<br>
            &nbsp;&nbsp;• Same start time: s1 == s2, OR<br>
            &nbsp;&nbsp;• They overlap: max(s1, s2) &lt; min(e1, e2)<br><br>
            Times are converted to <strong>minutes-from-midnight</strong> (integer arithmetic) for reliable comparison regardless of format (12h/24h/with seconds).
        </div>
        <div class="code-snippet">
<span class="cm">// INTERVAL OVERLAP — Java Implementation</span>
<span class="kw">public boolean</span> <span class="fn">hasConflict</span>(String start1, String end1, String start2, String end2) {
    <span class="kw">int</span> s1 = parseToMinutes(start1), e1 = parseToMinutes(end1);
    <span class="kw">int</span> s2 = parseToMinutes(start2), e2 = parseToMinutes(end2);
    <span class="kw">if</span> (s1 == s2) <span class="kw">return true</span>;  <span class="cm">// Same start = auto conflict</span>
    <span class="kw">if</span> (e1 &lt;= s1) e1 = s1 + 60;    <span class="cm">// Normalize missing end time</span>
    <span class="kw">if</span> (e2 &lt;= s2) e2 = s2 + 60;
    <span class="kw">return</span> Math.max(s1, s2) &lt; Math.min(e1, e2);  <span class="cm">// Overlap condition</span>
}
        </div>
        <div class="algo-meta">
            <span class="meta-pill complexity">Time: O(n) — n = existing schedules</span>
            <span class="meta-pill space">Space: O(1)</span>
            <span class="meta-pill where">📁 ScheduleConflictDetector.java</span>
            <span class="meta-pill where">📁 ScheduleServlet.java (create action)</span>
        </div>
    </div>

    <!-- 2. BFS Graph Traversal -->
    <div class="algo-card green">
        <div class="algo-title">
            <span>🌐</span>
            Algorithm 2: BFS — Shortest Path on Stop Graph
            <span class="algo-category">DSA</span>
        </div>
        <div class="algo-desc">
            <strong>Problem Solved:</strong> When a bus is cancelled and no direct replacement is available, the system uses BFS on the Route Graph to find <em>nearby stops</em> (within N hops). This powers the <strong>Alternative Route Recommendation</strong> feature visible to students.<br><br>
            <strong>Data Structure:</strong> Undirected Graph using <code>HashMap&lt;Integer, List&lt;Integer&gt;&gt;</code> as an Adjacency List. Each node is a Stop ID; edges are bidirectional (bus can serve both directions).<br><br>
            <strong>BFS Steps:</strong>
            <ol style="margin:0.5rem 0 0 1.25rem; font-size:0.875rem;">
                <li>Initialize queue with start stop. Mark visited.</li>
                <li>Dequeue stop → if it's the target, trace parent map back (path reconstruction).</li>
                <li>Enqueue all unvisited neighbors; record their parent.</li>
                <li>Return empty list if no path found.</li>
            </ol>
            <strong>BFS guarantees shortest path (fewest hops)</strong> because it explores all distance-1 stops before distance-2.
        </div>
        <div class="code-snippet">
<span class="cm">// BFS SHORTEST PATH — RouteGraph.java (Adjacency List)</span>
<span class="kw">Map</span>&lt;Integer, <span class="kw">List</span>&lt;Integer&gt;&gt; adjacencyList = <span class="kw">new</span> HashMap&lt;&gt;();
Queue&lt;Integer&gt; queue = <span class="kw">new</span> LinkedList&lt;&gt;();
<span class="kw">Map</span>&lt;Integer, Integer&gt; parent = <span class="kw">new</span> HashMap&lt;&gt;();
queue.add(start); visited.add(start); parent.put(start, -1);
<span class="kw">while</span> (!queue.isEmpty()) {
    <span class="kw">int</span> curr = queue.poll();
    <span class="kw">if</span> (curr == target) <span class="kw">return</span> reconstructPath(parent, start, target);
    <span class="kw">for</span> (<span class="kw">int</span> neighbor : adjacencyList.getOrDefault(curr, emptyList))
        <span class="kw">if</span> (!visited.contains(neighbor)) { visited.add(neighbor); queue.add(neighbor); }
}
        </div>
        <div class="algo-meta">
            <span class="meta-pill complexity">Time: O(V + E)</span>
            <span class="meta-pill space">Space: O(V) — visited + queue</span>
            <span class="meta-pill where">📁 RouteGraph.java (bfsPath, findNearbyStops)</span>
            <span class="meta-pill where">📁 SearchDAO.java (alternative route lookup)</span>
        </div>
    </div>

    <!-- 3. Linear Search + Greedy Resource Allocation -->
    <div class="algo-card orange">
        <div class="algo-title">
            <span>🔍</span>
            Algorithm 3: Linear Search + Greedy Replacement Selection
            <span class="algo-category">DSA</span>
        </div>
        <div class="algo-desc">
            <strong>Problem Solved:</strong> When a bus is cancelled, the system automatically finds the <em>first available bus with no schedule conflict</em> at the cancelled time slot. This is a classic <strong>resource allocation</strong> problem.<br><br>
            <strong>Algorithm:</strong> Linear search over all AVAILABLE buses. For each candidate, the interval conflict detector is called. The <em>first conflict-free bus</em> is returned (greedy — not globally optimal, but efficient for small fleets).<br><br>
            <strong>Why Greedy?</strong> For a typical campus fleet of 5–20 buses, greedy linear search is O(n) and finds a valid replacement in milliseconds. A Hungarian Algorithm (O(n³)) is overkill for this scale.
        </div>
        <div class="code-snippet">
<span class="cm">// GREEDY LINEAR SEARCH — ReplacementBusFinder.java</span>
<span class="kw">for</span> (Bus candidate : busDAO.getAvailableBuses()) {
    <span class="kw">if</span> (candidate.getBusId() == cancelledBusId) <span class="kw">continue</span>;
    <span class="kw">boolean</span> hasConflict = conflictDetector.busHasConflict(
        candidate.getBusId(), proposedDate, proposedStart, proposedEnd, scheduleDAO
    );
    <span class="kw">if</span> (!hasConflict) <span class="kw">return</span> candidate;  <span class="cm">// First conflict-free bus wins</span>
}
<span class="kw">return null</span>;  <span class="cm">// No replacement available</span>
        </div>
        <div class="algo-meta">
            <span class="meta-pill complexity">Time: O(n × m) — n buses, m schedules each</span>
            <span class="meta-pill space">Space: O(1)</span>
            <span class="meta-pill where">📁 ReplacementBusFinder.java</span>
            <span class="meta-pill where">📁 CancellationServlet.java</span>
        </div>
    </div>

    <!-- 4. Multi-Criteria Search -->
    <div class="algo-card purple">
        <div class="algo-title">
            <span>🔎</span>
            Algorithm 4: Multi-Criteria Intelligent Search
            <span class="algo-category">DSA</span>
        </div>
        <div class="algo-desc">
            <strong>Problem Solved:</strong> Students can search for "Bus 1", "Kanabargi", "Hackathon", or "CBT" and get the right result. The search engine runs <strong>4 parallel searches</strong> across different entity types: Buses, Stops, Events, and Routes.<br><br>
            The results are merged into a unified <code>SearchResult</code> object (Strategy Pattern). Each sub-search uses LIKE queries in SQL (index-based substring search), combined with Java-side enrichment (joining bus, route, stop, schedule data).
        </div>
        <div class="code-snippet">
<span class="cm">// MULTI-CRITERIA SEARCH — SearchDAO.java</span>
SearchResult result = <span class="kw">new</span> SearchResult(query);
result.getMatchingBuses().addAll( busDAO.searchBuses(query) );     <span class="cm">// Bus number / driver</span>
result.getMatchingStops().addAll( routeDAO.searchStops(query) );   <span class="cm">// Stop name / location</span>
result.getMatchingEvents().addAll( eventDAO.searchEvents(query) ); <span class="cm">// Event name / venue</span>
<span class="cm">// Also handle numeric input like "1" → "Bus 1"</span>
<span class="kw">if</span> (query.matches(<span class="str">"\\d+"</span>)) result.getMatchingBuses().add( busDAO.getBusByNumber(<span class="str">"Bus "</span> + query) );
        </div>
        <div class="algo-meta">
            <span class="meta-pill complexity">Time: O(q) — q = DB query time (indexed LIKE)</span>
            <span class="meta-pill space">Space: O(r) — r = result set size</span>
            <span class="meta-pill where">📁 SearchDAO.java</span>
            <span class="meta-pill where">📁 StudentSearchServlet.java</span>
        </div>
    </div>

    <!-- OS SECTION -->
    <div class="section-header">🖥️ Section 2: Operating Systems (OS) Concepts</div>

    <!-- 5. Producer-Consumer with Blocking Queue -->
    <div class="algo-card" style="border-left-color:#7c3aed;">
        <div class="algo-title">
            <span>⚙️</span>
            Algorithm 5: Producer-Consumer with Blocking Queue (GPS Update Thread)
            <span class="algo-category os">OS</span>
        </div>
        <div class="algo-desc">
            <strong>Problem Solved:</strong> Multiple drivers might send GPS coordinates simultaneously. If each update hit the database directly, we'd have race conditions and performance bottlenecks.<br><br>
            <strong>OS Solution:</strong> A <strong>Java BlockingQueue</strong> acts as the shared buffer. The Driver's HTTP request is the <em>Producer</em> (adds location to queue). A background daemon thread <code>GPSUpdateThread</code> is the <em>Consumer</em> (processes updates one-at-a-time, writes to DB). This is the classic <strong>Producer-Consumer synchronization pattern</strong>.<br><br>
            <code>synchronized</code> in <code>GPSLocationDAO</code> acts as a <strong>Mutex Lock</strong> preventing concurrent DB writes (simulates OS critical section protection).
        </div>
        <div class="code-snippet">
<span class="cm">// PRODUCER-CONSUMER — GPSUpdateThread.java (OS Pattern)</span>
<span class="kw">private static final</span> BlockingQueue&lt;GPSLocation&gt; updateQueue = <span class="kw">new</span> LinkedBlockingQueue&lt;&gt;();

<span class="cm">// PRODUCER: Driver sends location (non-blocking, O(1))</span>
<span class="kw">public static void</span> <span class="fn">submitUpdate</span>(GPSLocation loc) { updateQueue.offer(loc); }

<span class="cm">// CONSUMER: Background thread processes queue entries</span>
<span class="kw">public void</span> <span class="fn">run</span>() {
    <span class="kw">while</span> (running) {
        GPSLocation loc = updateQueue.take(); <span class="cm">// Blocks if queue empty</span>
        gpsDAO.upsertLocation(loc);           <span class="cm">// Thread-safe DB write</span>
    }
}
        </div>
        <div class="algo-meta">
            <span class="meta-pill complexity">Producer: O(1) enqueue, Consumer: O(1) dequeue</span>
            <span class="meta-pill space">Space: O(n) — n pending updates in queue</span>
            <span class="meta-pill where">📁 GPSUpdateThread.java</span>
            <span class="meta-pill where">📁 GPSLocationDAO.java (synchronized)</span>
        </div>
    </div>

    <!-- 6. Mutex / Synchronized -->
    <div class="algo-card teal">
        <div class="algo-title">
            <span>🔒</span>
            Algorithm 6: Mutex Lock / Synchronized Critical Section
            <span class="algo-category os">OS</span>
        </div>
        <div class="algo-desc">
            <strong>Problem Solved:</strong> The GPS database table has a UNIQUE constraint on <code>bus_id</code> (one row per bus). Without synchronization, two concurrent GPS updates for the same bus could cause a race condition — both reading "no row exists" and both trying to INSERT, causing a constraint violation.<br><br>
            <strong>OS Solution:</strong> <code>synchronized</code> keyword on all <code>GPSLocationDAO</code> methods creates a <strong>monitor lock</strong>. Only one thread can execute inside the GPS DAO at a time — simulating a binary semaphore (mutex) protecting the critical section.<br><br>
            The DB-side uses <code>INSERT ... ON DUPLICATE KEY UPDATE</code> as an atomic upsert — a hardware-level atomic instruction equivalent.
        </div>
        <div class="algo-meta">
            <span class="meta-pill complexity">Java synchronized = O(1) lock acquisition</span>
            <span class="meta-pill space">Space: O(1)</span>
            <span class="meta-pill where">📁 GPSLocationDAO.java (synchronized methods)</span>
        </div>
    </div>

    <!-- DB SECTION -->
    <div class="section-header">🗄️ Section 3: Database Management (DBMS) Queries</div>

    <div class="card" style="margin-bottom:1.5rem;">
        <div class="card-header">
            <h3 class="card-title">Key SQL Patterns & Queries Used</h3>
            <span class="badge badge-primary">12+ Queries</span>
        </div>
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Query Type</th>
                        <th>Purpose</th>
                        <th>File</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td><code>Q1</code></td>
                        <td><strong>SELECT with ORDER + LIMIT</strong></td>
                        <td>Get latest schedule per event</td>
                        <td>ScheduleDAO.getScheduleForEvent()</td>
                    </tr>
                    <tr>
                        <td><code>Q2</code></td>
                        <td><strong>INSERT ... ON DUPLICATE KEY UPDATE</strong></td>
                        <td>Atomic GPS upsert (no race conditions)</td>
                        <td>GPSLocationDAO.upsertLocation()</td>
                    </tr>
                    <tr>
                        <td><code>Q3</code></td>
                        <td><strong>JOIN (schedules → buses → gps_locations)</strong></td>
                        <td>Get bus locations for event tracking</td>
                        <td>GPSLocationDAO.getLocationsForEvent()</td>
                    </tr>
                    <tr>
                        <td><code>Q4</code></td>
                        <td><strong>JOIN (stops → route_stops) + ORDER BY</strong></td>
                        <td>Ordered stop sequence with arrival times per route</td>
                        <td>RouteDAO.getStopsForRoute()</td>
                    </tr>
                    <tr>
                        <td><code>Q5</code></td>
                        <td><strong>LIKE (double wildcard)</strong></td>
                        <td>Fuzzy search across buses, stops, events</td>
                        <td>BusDAO/RouteDAO/EventDAO.search*()</td>
                    </tr>
                    <tr>
                        <td><code>Q6</code></td>
                        <td><strong>UPDATE SET status = 'CANCELLED'</strong></td>
                        <td>Mark bus/schedule as cancelled atomically</td>
                        <td>BusDAO.cancelBus(), ScheduleDAO.cancelSchedule()</td>
                    </tr>
                    <tr>
                        <td><code>Q7</code></td>
                        <td><strong>SELECT WHERE status != 'CANCELLED'</strong></td>
                        <td>Conflict check — only active schedules</td>
                        <td>ScheduleDAO.getSchedulesForBus()</td>
                    </tr>
                    <tr>
                        <td><code>Q8</code></td>
                        <td><strong>INSERT with RETURN_GENERATED_KEYS</strong></td>
                        <td>Create stop and get auto-generated ID immediately</td>
                        <td>RouteDAO.createStop()</td>
                    </tr>
                    <tr>
                        <td><code>Q9</code></td>
                        <td><strong>ON DUPLICATE KEY UPDATE (route_stops)</strong></td>
                        <td>Idempotent stop-to-route linking</td>
                        <td>RouteDAO.addStopToRoute()</td>
                    </tr>
                    <tr>
                        <td><code>Q10</code></td>
                        <td><strong>SELECT COUNT(*) WHERE is_read = FALSE</strong></td>
                        <td>Unread notification badge count</td>
                        <td>NotificationDAO.getUnreadCount()</td>
                    </tr>
                    <tr>
                        <td><code>Q11</code></td>
                        <td><strong>Subquery via JOIN (route_stops → routes)</strong></td>
                        <td>Find all routes passing through a specific stop</td>
                        <td>RouteDAO.getRoutesPassingThroughStop()</td>
                    </tr>
                    <tr>
                        <td><code>Q12</code></td>
                        <td><strong>LOWER(TRIM()) + CONCAT comparison</strong></td>
                        <td>Case-insensitive bus lookup (Bus 1, BUS 1, bus 1)</td>
                        <td>BusDAO.getBusByNumber()</td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>

    <!-- GPS / Web Section -->
    <div class="section-header">📡 Section 4: GPS Tracking & Web Technologies</div>

    <div class="algo-card indigo">
        <div class="algo-title">
            <span>📍</span>
            Algorithm 7: Real-Time GPS Polling / Location Streaming
            <span class="algo-category gps">GPS</span>
        </div>
        <div class="algo-desc">
            <strong>Problem Solved:</strong> Students need to see live bus location on a map. The driver's browser uses <code>navigator.geolocation.watchPosition()</code> to continuously stream GPS coordinates to the server.<br><br>
            <strong>Client Side:</strong> Browser Geolocation API → HTTP POST to <code>/gps</code> every 5 seconds with <code>{ busId, latitude, longitude }</code>.<br>
            <strong>Server Side:</strong> GPSServlet receives coordinates → submits to OS BlockingQueue → GPSUpdateThread writes to DB.<br>
            <strong>Student View:</strong> Leaflet.js map polls <code>GET /gps?busId=X</code> every 10 seconds → updates map marker position.<br><br>
            The map uses <strong>OpenStreetMap tiles</strong> (no Google API key required). KLE University's approximate coordinates (15.3647°N, 75.1240°E) are used as the default center.
        </div>
        <div class="algo-meta">
            <span class="meta-pill complexity">Polling interval: 10s (student), 5s (driver send)</span>
            <span class="meta-pill where">📁 gps-tracker.js (watchPosition + fetch POST)</span>
            <span class="meta-pill where">📁 GPSServlet.java (REST endpoint)</span>
            <span class="meta-pill where">📁 bus-info.jsp (Leaflet map polling)</span>
        </div>
    </div>

    <!-- Architecture Summary -->
    <div class="section-header">🏗️ Section 5: System Architecture Summary</div>

    <div class="card" style="margin-bottom:2rem;">
        <div class="card-header">
            <h3 class="card-title">Role-Based Access & Feature Matrix</h3>
        </div>
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th>Feature</th>
                        <th>Admin</th>
                        <th>Coordinator</th>
                        <th>Student</th>
                        <th>Driver</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>Add/Edit/Delete Events</td>
                        <td><span class="badge badge-success">✓ Full</span></td>
                        <td><span class="badge badge-success">✓ Full</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                    </tr>
                    <tr>
                        <td>Manage Bus Fleet</td>
                        <td><span class="badge badge-success">✓ Full</span></td>
                        <td><span class="badge badge-primary">View Only</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                    </tr>
                    <tr>
                        <td>Assign Bus to Event (Schedule)</td>
                        <td><span class="badge badge-success">✓ Full</span></td>
                        <td><span class="badge badge-success">✓ Full</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                    </tr>
                    <tr>
                        <td>Cancel Bus & Auto-Replace</td>
                        <td><span class="badge badge-success">✓ Full</span></td>
                        <td><span class="badge badge-success">✓ Full</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                    </tr>
                    <tr>
                        <td>Manage Routes & Stops</td>
                        <td><span class="badge badge-success">✓ Full</span></td>
                        <td><span class="badge badge-success">✓ Full</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                    </tr>
                    <tr>
                        <td>Conflict Detection (Schedule)</td>
                        <td><span class="badge badge-success">Auto</span></td>
                        <td><span class="badge badge-success">Auto</span></td>
                        <td>N/A</td>
                        <td>N/A</td>
                    </tr>
                    <tr>
                        <td>Search Buses / Stops / Events</td>
                        <td><span class="badge badge-primary">Admin View</span></td>
                        <td><span class="badge badge-primary">Admin View</span></td>
                        <td><span class="badge badge-success">✓ Student Portal</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                    </tr>
                    <tr>
                        <td>Live GPS Location Sharing</td>
                        <td><span class="badge badge-danger">✗</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                        <td><span class="badge badge-primary">View Map</span></td>
                        <td><span class="badge badge-success">✓ Share Location</span></td>
                    </tr>
                    <tr>
                        <td>Broadcast Notifications</td>
                        <td><span class="badge badge-success">✓ Manual</span></td>
                        <td><span class="badge badge-success">✓ Manual</span></td>
                        <td><span class="badge badge-primary">Receive Only</span></td>
                        <td><span class="badge badge-danger">✗</span></td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>

    <div class="card" style="margin-bottom: 2rem; border-top: 4px solid var(--primary-blue);">
        <div class="card-header">
            <h3 class="card-title">Java Package Architecture</h3>
        </div>
        <div style="font-size: 0.875rem; line-height: 2; font-family: monospace; padding: 0.5rem;">
            <div><strong style="color:var(--primary-blue);">com.smartcampus.dsa</strong> → ScheduleConflictDetector, RouteGraph, ReplacementBusFinder</div>
            <div><strong style="color:#7c3aed;">com.smartcampus.os</strong>  → GPSUpdateThread (Producer-Consumer), NotificationThread</div>
            <div><strong style="color:#0d9488;">com.smartcampus.dao</strong> → BusDAO, EventDAO, RouteDAO, ScheduleDAO, GPSLocationDAO, SearchDAO, NotificationDAO, UserDAO</div>
            <div><strong style="color:#ea580c;">com.smartcampus.servlet</strong> → LoginServlet, DashboardServlet, EventServlet, BusServlet, ScheduleServlet, RouteServlet, CancellationServlet, GPSServlet, StudentSearchServlet, NotificationServlet, RegisterServlet, LogoutServlet, AlternativeRouteServlet</div>
            <div><strong style="color:#16a34a;">com.smartcampus.model</strong> → Bus, Event, Route, Stop, Schedule, GPSLocation, User, Notification, SearchResult</div>
            <div><strong style="color:#dc2626;">com.smartcampus.util</strong>  → DBConnection (HikariCP/JDBC), SessionUtil</div>
        </div>
    </div>

</div>

<footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.85rem; margin-top: 3rem;">
    KLE Technological University &bull; Smart Campus Event Transportation System &bull; DSA Algorithm Reference
</footer>

<script src="<%= request.getContextPath() %>/js/main.js"></script>
</body>
</html>
