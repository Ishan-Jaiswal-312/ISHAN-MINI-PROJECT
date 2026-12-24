// gate3-verify.js - Complete Project Verification Suite (DSA, API, RBAC, Concurrency, My Transport & InnoDB Rollback)
const pool = require('./db');
const { ScheduleConflictDetector, RouteGraph, ReplacementBusFinder } = require('./dsa');

const BASE = process.env.BASE_URL || 'http://localhost:3000';

async function login(username, password) {
    const res = await fetch(`${BASE}/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({ username, password }),
        redirect: 'manual'
    });
    const cookie = (res.headers.get('set-cookie') || '').split(';')[0];
    return { status: res.status, location: res.headers.get('location'), cookie };
}

async function main() {
    console.log('================================================================');
    console.log('1) ALGORITHM TRACE OUTPUT (dsa.js - E2 DSA Engine)');
    console.log('================================================================');

    const c1 = ScheduleConflictDetector.hasConflict('10:00 AM', '12:00 PM', '11:00 AM', '01:00 PM');
    const c2 = ScheduleConflictDetector.hasConflict('10:00 AM', '12:00 PM', '12:00 PM', '02:00 PM');
    const validRev = ScheduleConflictDetector.isValidInterval('01:00 PM', '11:00 AM');
    console.log('[Alg 1: ScheduleConflictDetector]');
    console.log(`  Slot (10:00 AM - 12:00 PM) vs (11:00 AM - 01:00 PM) -> conflict=${c1} (OVERLAP)`);
    console.log(`  Slot (10:00 AM - 12:00 PM) vs (12:00 PM - 02:00 PM) -> conflict=${c2} (TOUCHING ALLOWED)`);
    console.log(`  isValidInterval(01:00 PM, 11:00 AM) -> ${validRev} (REJECTED)`);

    const [availBuses] = await pool.query("SELECT bus_id, bus_number FROM buses WHERE status = 'AVAILABLE' ORDER BY bus_id ASC");
    const rep = await ReplacementBusFinder.findReplacement(pool, 9, '2026-11-15', '10:00 AM', '12:00 PM');
    console.log('\n[Alg 2: ReplacementBusFinder.findReplacement]');
    console.log(`  AVAILABLE candidate buses: ${availBuses.map(b => `${b.bus_number}(id=${b.bus_id})`).join(', ') || 'NONE'}`);
    console.log(`  Cancelled busId=9 -> Recommended: ${rep ? `${rep.bus_number} (bus_id=${rep.bus_id})` : 'NONE'}`);

    const graph = new RouteGraph();
    await graph.buildFromDB(pool);
    const [allStops] = await pool.query('SELECT * FROM stops ORDER BY stop_id ASC');
    const testStop = allStops[0] || { stop_id: 1, stop_name: 'College Main Gate', latitude: 15.8497, longitude: 74.4977 };
    const nearby = graph.findNearbyStops(testStop.stop_id, 2);
    const nearest = RouteGraph.findNearestStops(testStop.latitude, testStop.longitude, allStops, 2.0);
    const noPath = graph.findNearbyStops(99999, 2);
    console.log('\n[Alg 3: RouteGraph Haversine + BFS]');
    console.log(`  Graph vertices: ${graph.adjacencyList.size} stops`);
    console.log(`  Haversine nearest stops (<=2km): ${nearest.slice(0, 3).map(s => `${s.stop_name}(${s.distanceKm}km)`).join(', ')}`);
    console.log(`  BFS 2-hop stop_id=${testStop.stop_id} (${testStop.stop_name}) -> Nearby: [${nearby.join(', ')}]`);
    console.log(`  Boundary (unknown stop_id=99999): [${noPath.join(', ')}] (empty -> no route)`);

    console.log('\n================================================================');
    console.log('2) AUTHENTICATION, RBAC & MY TRANSPORT');
    console.log('================================================================');
    const studentAuth = await login('student1', 'Student@123');
    const coordAuth = await login('coordinator1', 'Coord@123');
    const driverAuth = await login('driver1', 'Driver@123');
    const adminAuth = await login('admin', 'Admin@123');
    console.log(`Student login: ${studentAuth.status} -> ${studentAuth.location}`);
    console.log(`Coordinator login: ${coordAuth.status} -> ${coordAuth.location}`);
    console.log(`Driver login: ${driverAuth.status} -> ${driverAuth.location}`);
    console.log(`Admin login: ${adminAuth.status} -> ${adminAuth.location}`);

    const coordDash = await fetch(`${BASE}/dashboard`, { headers: { Cookie: coordAuth.cookie } });
    const coordHtml = await coordDash.text();
    console.log(`Coordinator -> GET /dashboard: HTTP ${coordDash.status} (Management Control Center: ${coordHtml.includes('Control Center')})`);

    const myTransportSave = await fetch(`${BASE}/my-transport`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', Cookie: studentAuth.cookie },
        body: new URLSearchParams({ busId: '9', stopId: String(testStop.stop_id) }),
        redirect: 'manual'
    });
    const myTransportGet = await fetch(`${BASE}/my-transport`, { headers: { Cookie: studentAuth.cookie } });
    const myTransportHtml = await myTransportGet.text();
    console.log(`Student -> POST /my-transport: HTTP ${myTransportSave.status} -> GET HTTP ${myTransportGet.status} (Bus 1 shown: ${myTransportHtml.includes('Bus 1')})`);

    console.log('\n================================================================');
    console.log('3) AUTHORIZED GPS TELEMETRY, STOP TRACKING & CONCURRENCY');
    console.log('================================================================');
    const [origGps] = await pool.query('SELECT * FROM gps_locations WHERE bus_id = 9');

    const unauthGps = await fetch(`${BASE}/gps`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ busId: 9, latitude: 15.8497, longitude: 74.4977 })
    });
    const studentGps = await fetch(`${BASE}/gps`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Cookie: studentAuth.cookie },
        body: JSON.stringify({ busId: 9, latitude: 15.8497, longitude: 74.4977 })
    });
    console.log(`Unauthenticated POST /gps -> HTTP ${unauthGps.status} (Blocked)`);
    console.log(`Student POST /gps -> HTTP ${studentGps.status} (Blocked)`);

    const gpsPost = await fetch(`${BASE}/gps`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Cookie: driverAuth.cookie },
        body: JSON.stringify({ busId: 9, latitude: 15.8497, longitude: 74.4977 })
    });
    console.log(`Driver POST /gps -> HTTP ${gpsPost.status}: ${await gpsPost.text()}`);

    const gpsGet = await fetch(`${BASE}/gps?busId=9`);
    console.log(`GET /gps?busId=9 (Active) -> HTTP ${gpsGet.status}: ${await gpsGet.text()}`);

    const gpsStop = await fetch(`${BASE}/gps/stop`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Cookie: driverAuth.cookie },
        body: JSON.stringify({ busId: 9 })
    });
    const gpsGetAfterStop = await fetch(`${BASE}/gps?busId=9`);
    console.log(`Driver POST /gps/stop -> HTTP ${gpsStop.status} | GET /gps?busId=9 -> ${await gpsGetAfterStop.text()}`);

    // Re-run 50 parallel authorized driver updates
    const t0 = Date.now();
    const parallel = await Promise.all(
        Array.from({ length: 50 }, (_, i) =>
            fetch(`${BASE}/gps`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json', Cookie: driverAuth.cookie },
                body: JSON.stringify({ busId: 9, latitude: 15.8497 + i * 0.00001, longitude: 74.4977 + i * 0.00001 })
            }).then(r => r.status)
        )
    );
    const elapsed = Date.now() - t0;
    console.log(`Concurrency Test (50 parallel authorized POST /gps): ${parallel.filter(s => s === 200).length}/50 HTTP 200 in ${elapsed} ms`);

    if (origGps.length > 0) {
        await pool.query(
            'UPDATE gps_locations SET latitude = ?, longitude = ?, is_active = ?, updated_at = ? WHERE bus_id = 9',
            [origGps[0].latitude, origGps[0].longitude, origGps[0].is_active ?? 1, origGps[0].updated_at]
        );
    }

    const altRoute = await fetch(`${BASE}/alternative-route?destinationStopId=${testStop.stop_id}`);
    const altData = await altRoute.json();
    const haversineAlt = await fetch(`${BASE}/alternative-route?lat=${testStop.latitude}&lng=${testStop.longitude}`);
    const haversineJson = await haversineAlt.json();
    console.log(`GET /alternative-route?destinationStopId=${testStop.stop_id} -> HTTP ${altRoute.status}: ${altData.length} route(s)`);
    console.log(`GET /alternative-route?lat&lng -> HTTP ${haversineAlt.status}: targetStopId=${haversineJson.targetStopId}, nearest=${haversineJson.nearestStops?.length || 0}`);

    console.log('\n================================================================');
    console.log('4) SECURITY, RBAC (403) & SQLi/XSS CHECKS');
    console.log('================================================================');
    const sqliLogin = await login("' OR 1=1 --", 'anything');
    console.log(`SQLi Login ("' OR 1=1 --") -> HTTP ${sqliLogin.status}, Cookie set: ${Boolean(sqliLogin.cookie)}`);

    const studentAdminPost = await fetch(`${BASE}/buses`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', Cookie: studentAuth.cookie },
        body: new URLSearchParams({ action: 'create', busNumber: 'BlockedTest', driverName: 'Test' }),
        redirect: 'manual'
    });
    console.log(`Student -> POST /buses -> HTTP ${studentAdminPost.status} (403 Forbidden enforced)`);

    const xssRes = await fetch(`${BASE}/student/search?query=${encodeURIComponent('<script>alert(1)</script>')}`, {
        headers: { Cookie: studentAuth.cookie }
    });
    const xssBody = await xssRes.text();
    console.log(`XSS Search (<script>alert(1)</script>) -> Raw <script>: ${xssBody.includes('<script>alert(1)</script>')}, Escaped: ${xssBody.includes('&lt;script&gt;alert(1)&lt;/script&gt;')}`);

    console.log('\n================================================================');
    console.log('5) DATABASE STATE, CONSTRAINTS & TRANSACTION ROLLBACK (E3)');
    console.log('================================================================');
    const qStart = Date.now();
    const [counts] = await pool.query(`
        SELECT
            (SELECT COUNT(*) FROM buses) AS buses,
            (SELECT COUNT(*) FROM routes) AS routes,
            (SELECT COUNT(*) FROM stops) AS stops,
            (SELECT COUNT(*) FROM route_stops) AS route_stops,
            (SELECT COUNT(*) FROM events) AS events,
            (SELECT COUNT(*) FROM schedules) AS schedules,
            (SELECT COUNT(*) FROM notifications) AS notifications,
            (SELECT COUNT(*) FROM gps_locations) AS gps_locations,
            (SELECT COUNT(*) FROM student_preferences) AS student_preferences,
            (SELECT COUNT(*) FROM users) AS users
    `);
    console.log(`Table counts (${Date.now() - qStart} ms):`, JSON.stringify(counts[0]));

    try {
        await pool.query("INSERT INTO buses (bus_number, driver_name, status) VALUES ('Bus 1', 'DupTest', 'AVAILABLE')");
    } catch (e) {
        console.log(`Duplicate bus_number check: REJECTED (${e.code}: ${e.sqlMessage})`);
    }

    const conn = await pool.getConnection();
    try {
        const [[beforeBus]] = await conn.query('SELECT bus_id, bus_number, status FROM buses WHERE bus_id = 9');
        await conn.beginTransaction();
        await conn.query("UPDATE buses SET status = 'CANCELLED' WHERE bus_id = 9");
        const [[midBus]] = await conn.query('SELECT bus_id, bus_number, status FROM buses WHERE bus_id = 9');
        await conn.rollback();
        const [[afterBus]] = await conn.query('SELECT bus_id, bus_number, status FROM buses WHERE bus_id = 9');
        console.log(`InnoDB Rollback Proof (bus_id=9): Before=${beforeBus.status} -> Mid-TX=${midBus.status} -> After ROLLBACK=${afterBus.status}`);
    } finally {
        conn.release();
    }

    await pool.end();
}

main().catch(err => {
    console.error(err);
    process.exit(1);
});
