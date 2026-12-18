// server.js - Smart Campus Transport Backend in Node.js & Express.js
const express = require('express');
const session = require('express-session');
const path = require('path');
const pool = require('./db');
const { ScheduleConflictDetector, RouteGraph, ReplacementBusFinder } = require('./dsa');
const timetableData = require('./timetableData');

const app = express();
const PORT = process.env.PORT || 3000;

// ==========================================
// Middleware Configuration
// ==========================================
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));

app.use(express.static(path.join(__dirname, 'public')));
app.use(express.urlencoded({ extended: true }));
app.use(express.json());

app.use(session({
    secret: 'smart_campus_transport_secret_key_2026',
    resave: false,
    saveUninitialized: false,
    cookie: { maxAge: 1000 * 60 * 60 * 24 } // 24 hours
}));

// Global template variables middleware
app.use((req, res, next) => {
    res.locals.user = req.session.user || null;
    res.locals.role = req.session.user ? req.session.user.role : null;
    res.locals.fullName = req.session.user ? req.session.user.fullName : null;
    res.locals.userId = req.session.user ? req.session.user.userId : null;
    next();
});

// Authentication Guards
function requireAuth(req, res, next) {
    if (!req.session.user) {
        return res.redirect('/login');
    }
    next();
}

function requireAdmin(req, res, next) {
    if (!req.session.user || req.session.user.role !== 'ADMIN') {
        return res.redirect('/login');
    }
    next();
}

// ==========================================
// 1. Landing & Authentication Routes
// ==========================================
app.get('/', (req, res) => {
    if (req.session.user) {
        return res.redirect('/dashboard');
    }
    res.render('index');
});

app.get('/login', (req, res) => {
    if (req.session.user) {
        return res.redirect('/dashboard');
    }
    const selectedRole = req.query.role || 'student';
    const msg = req.query.msg || null;
    res.render('login', { selectedRole, error: null, msg });
});

app.post('/login', async (req, res) => {
    const { username, password } = req.body;
    try {
        const u = username ? username.trim() : '';
        const [users] = await pool.query(
            'SELECT * FROM users WHERE (username = ? OR srn = ? OR email = ?) AND password = SHA2(?, 256) AND approved = 1',
            [u, u.toUpperCase(), u, password]
        );

        if (users.length === 0) {
            return res.render('login', {
                selectedRole: 'student',
                error: 'Invalid credentials. Please verify your username and password.',
                msg: null
            });
        }

        const user = users[0];
        req.session.user = {
            userId: user.user_id,
            username: user.username,
            role: user.role,
            fullName: user.full_name,
            email: user.email
        };

        if (user.role === 'DRIVER') {
            return res.redirect('/driver/gps-sender');
        }
        res.redirect('/dashboard');
    } catch (err) {
        console.error('Login error:', err);
        res.render('login', {
            selectedRole: 'student',
            error: 'Database connection failed. Please ensure MySQL is running.',
            msg: null
        });
    }
});

app.get('/logout', (req, res) => {
    req.session.destroy(() => {
        res.redirect('/login?msg=loggedout');
    });
});

app.get('/register', (req, res) => {
    res.render('register', { error: null, success: null });
});

app.post('/register', async (req, res) => {
    const { fullName, srn, username, email, password } = req.body;
    try {
        await pool.query(
            `INSERT INTO users (username, password, role, full_name, email, srn, approved)
             VALUES (?, SHA2(?, 256), 'STUDENT', ?, ?, ?, 1)`,
            [username.trim(), password, fullName.trim(), email.trim(), srn ? srn.trim().toUpperCase() : null]
        );
        res.render('register', {
            error: null,
            success: 'Account created successfully! You can now sign in.'
        });
    } catch (err) {
        console.error('Registration error:', err);
        let errorMsg = 'Failed to register account.';
        if (err.code === 'ER_DUP_ENTRY') {
            errorMsg = 'Username or SRN is already registered. Please use a unique username.';
        }
        res.render('register', { error: errorMsg, success: null });
    }
});

// ==========================================
// 2. Dashboard Router (Role-Based)
// ==========================================
app.get('/dashboard', requireAuth, async (req, res) => {
    const role = req.session.user.role;

    if (role === 'DRIVER') {
        return res.redirect('/driver/gps-sender');
    }

    if (role === 'ADMIN') {
        try {
            const [[{ totalEvents }]] = await pool.query('SELECT COUNT(*) AS totalEvents FROM events');
            const [[{ activeEvents }]] = await pool.query("SELECT COUNT(*) AS activeEvents FROM events WHERE status = 'ACTIVE'");
            const [[{ totalBuses }]] = await pool.query('SELECT COUNT(*) AS totalBuses FROM buses');
            const [[{ availBuses }]] = await pool.query("SELECT COUNT(*) AS availBuses FROM buses WHERE status = 'AVAILABLE'");
            const [[{ totalSchedules }]] = await pool.query("SELECT COUNT(*) AS totalSchedules FROM schedules WHERE status != 'CANCELLED'");
            const [[{ unreadNotifs }]] = await pool.query('SELECT COUNT(*) AS unreadNotifs FROM notifications WHERE is_read = 0');

            res.render('admin/dashboard', {
                totalEvents,
                activeEvents,
                totalBuses,
                availBuses,
                totalSchedules,
                unreadNotifs
            });
        } catch (err) {
            console.error('Admin dashboard error:', err);
            res.status(500).send('Database error loading admin dashboard.');
        }
    } else {
        // STUDENT DASHBOARD
        try {
            const [events] = await pool.query("SELECT * FROM events WHERE status = 'ACTIVE' ORDER BY event_date ASC");
            const [[{ unreadCount }]] = await pool.query('SELECT COUNT(*) AS unreadCount FROM notifications WHERE is_read = 0');
            const [recentAlerts] = await pool.query("SELECT * FROM notifications WHERE is_read = 0 ORDER BY created_at DESC, notification_id DESC LIMIT 1");
            const recentAlert = recentAlerts[0] || null;

            res.render('student/dashboard', {
                events,
                unreadCount,
                recentAlert,
                searchResult: null,
                searchQuery: null
            });
        } catch (err) {
            console.error('Student dashboard error:', err);
            res.status(500).send('Database error loading student dashboard.');
        }
    }
});

// ==========================================
// 3. Student Smart Search Engine
// ==========================================
app.get('/student/search', requireAuth, async (req, res) => {
    const { query, eventId, busId } = req.query;

    // A. Specific Bus or Event Bus Tracking Info View
    if (busId || eventId) {
        try {
            let bus = null;
            let schedule = null;
            let event = null;
            let route = null;
            let stops = [];
            let gpsLocs = [];
            let replacementBus = null;
            let alternativeBuses = [];

            if (busId) {
                const [[b]] = await pool.query('SELECT * FROM buses WHERE bus_id = ?', [busId]);
                bus = b;
                const [schedules] = await pool.query(
                    'SELECT * FROM schedules WHERE bus_id = ? ORDER BY schedule_id DESC LIMIT 1',
                    [busId]
                );
                schedule = schedules[0] || null;
                if (schedule) {
                    if (schedule.event_id) {
                        const [[ev]] = await pool.query('SELECT * FROM events WHERE event_id = ?', [schedule.event_id]);
                        event = ev;
                    }
                    if (schedule.route_id) {
                        const [[r]] = await pool.query('SELECT * FROM routes WHERE route_id = ?', [schedule.route_id]);
                        route = r;
                    }
                }
                
                // Map bus to route if not from event schedule
                if (!route && bus) {
                    const busToRouteMap = {
                        9: 5,   // Bus 1 -> R1: Indal Route
                        10: 6,  // Bus 2 -> R2: Hanuman Nagar Route
                        3: 7,   // Bus 3 -> R3: Mahantesh Nagar Route
                        4: 8,   // Bus 4 -> R4: Kanabargi Route
                        5: 9,   // Bus 5 -> R5: Shahpur Route
                        7: 10,  // Bus 6 -> R6: Sahyadri Nagar Route
                        11: 11, // Bus 7 -> R7: Samra Route
                        12: 12, // Bus 8 -> R8: Khanapur Route
                        13: 8   // bus9
                    };
                    const rId = busToRouteMap[bus.bus_id] || bus.bus_id;
                    const [[r]] = await pool.query('SELECT * FROM routes WHERE route_id = ?', [rId]);
                    route = r;
                }

                // If no event schedule exists, provide a Daily College Transit schedule
                if (!schedule && bus) {
                    schedule = {
                        schedule_id: 0,
                        schedule_date: 'Mon – Sat (Daily Transit)',
                        departure_time: '07:00 AM (Trip 1) / 08:00 AM (Trip 2)',
                        arrival_time: '07:45 AM / 08:45 AM',
                        status: bus.status || 'ACTIVE'
                    };
                }
            } else if (eventId) {
                const [[ev]] = await pool.query('SELECT * FROM events WHERE event_id = ?', [eventId]);
                event = ev;
                const [schedules] = await pool.query(
                    'SELECT * FROM schedules WHERE event_id = ? ORDER BY schedule_id DESC LIMIT 1',
                    [eventId]
                );
                schedule = schedules[0] || null;
                if (schedule && schedule.bus_id) {
                    const [[b]] = await pool.query('SELECT * FROM buses WHERE bus_id = ?', [schedule.bus_id]);
                    bus = b;
                }
                if (schedule && schedule.route_id) {
                    const [[r]] = await pool.query('SELECT * FROM routes WHERE route_id = ?', [schedule.route_id]);
                    route = r;
                }
            }

            if (bus) {
                const routeId = (schedule && schedule.route_id) || (route && route.route_id) || bus.bus_id;
                const [st] = await pool.query(
                    `SELECT s.*, rs.arrival_time, rs.stop_order
                     FROM stops s
                     JOIN route_stops rs ON s.stop_id = rs.stop_id
                     WHERE rs.route_id = ?
                     ORDER BY rs.stop_order ASC`,
                    [routeId]
                );
                stops = st;

                const [g] = await pool.query('SELECT * FROM gps_locations WHERE bus_id = ?', [bus.bus_id]);
                gpsLocs = g;

                // Check for replacement bus and alternative routes if bus is cancelled
                if (bus.status === 'CANCELLED') {
                    if (schedule && schedule.event_id) {
                        const [activeScheds] = await pool.query(
                            "SELECT * FROM schedules WHERE event_id = ? AND status != 'CANCELLED' ORDER BY schedule_id DESC LIMIT 1",
                            [schedule.event_id]
                        );
                        if (activeScheds.length > 0 && activeScheds[0].bus_id !== bus.bus_id) {
                            const [[rep]] = await pool.query('SELECT * FROM buses WHERE bus_id = ?', [activeScheds[0].bus_id]);
                            replacementBus = rep;
                        }
                    }

                    // Alternative buses connecting to campus
                    const [alt] = await pool.query(
                        `SELECT b.*, r.route_name, r.origin, r.destination, sc.arrival_time
                         FROM schedules sc
                         JOIN buses b ON sc.bus_id = b.bus_id
                         JOIN routes r ON sc.route_id = r.route_id
                         WHERE sc.route_id != ? AND sc.status != 'CANCELLED' AND b.status != 'CANCELLED'
                         LIMIT 5`,
                        [routeId]
                    );
                    alternativeBuses = alt.map(item => ({
                        bus: { bus_id: item.bus_id, bus_number: item.bus_number, driver_name: item.driver_name, driver_phone: item.driver_phone },
                        route: { route_name: item.route_name, origin: item.origin, destination: item.destination },
                        arrivalTime: item.arrival_time
                    }));
                }
            }

            const firstGPS = gpsLocs && gpsLocs.length > 0 ? gpsLocs[0] : null;

            return res.render('student/bus-info', {
                event,
                schedule,
                bus,
                route,
                stops,
                gpsLocs,
                firstGPS,
                hasGPS: gpsLocs.length > 0,
                replacementBus,
                alternativeBuses
            });
        } catch (err) {
            console.error('Bus info view error:', err);
            return res.redirect('/dashboard');
        }
    }

    // B. Multi-Criteria Smart Search
    if (query && query.trim()) {
        const q = query.trim();
        const wildcard = `%${q}%`;

        try {
            const [events] = await pool.query("SELECT * FROM events WHERE status = 'ACTIVE' ORDER BY event_date ASC");
            const [[{ unreadCount }]] = await pool.query('SELECT COUNT(*) AS unreadCount FROM notifications WHERE is_read = 0');

            const searchResult = {
                query: q,
                hasResults: false,
                matchingBuses: [],
                matchingStops: [],
                matchingEvents: []
            };

            // 1. Match Buses (e.g. "Bus 1", "1", driver name)
            const numeric = q.replace(/[^0-9]/g, '');
            let busQuery = 'SELECT * FROM buses WHERE bus_number LIKE ? OR driver_name LIKE ?';
            const busParams = [wildcard, wildcard];
            if (numeric) {
                busQuery += ' OR bus_number LIKE ?';
                busParams.push(`%Bus ${numeric}%`);
            }
            const [matchedBuses] = await pool.query(busQuery, busParams);

            for (const b of matchedBuses) {
                const [scheds] = await pool.query(
                    'SELECT * FROM schedules WHERE bus_id = ? ORDER BY schedule_id DESC LIMIT 1',
                    [b.bus_id]
                );
                const s = scheds[0] || null;
                let r = null;
                let stops = [];
                let ev = null;
                let replacementBus = null;

                if (s) {
                    const [[routeObj]] = await pool.query('SELECT * FROM routes WHERE route_id = ?', [s.route_id]);
                    r = routeObj;

                    const [stopList] = await pool.query(
                        `SELECT s.*, rs.arrival_time FROM stops s 
                         JOIN route_stops rs ON s.stop_id = rs.stop_id 
                         WHERE rs.route_id = ? ORDER BY rs.stop_order ASC`,
                        [s.route_id]
                    );
                    stops = stopList;

                    const [[evObj]] = await pool.query('SELECT * FROM events WHERE event_id = ?', [s.event_id]);
                    ev = evObj;

                    if (b.status === 'CANCELLED') {
                        const [repList] = await pool.query(
                            "SELECT b.* FROM schedules sc JOIN buses b ON sc.bus_id = b.bus_id WHERE sc.event_id = ? AND sc.bus_id != ? AND sc.status != 'CANCELLED' LIMIT 1",
                            [s.event_id, b.bus_id]
                        );
                        replacementBus = repList[0] || null;
                    }
                }

                searchResult.matchingBuses.push({
                    bus: b,
                    route: r,
                    schedule: s,
                    event: ev,
                    stops,
                    isCancelled: b.status === 'CANCELLED',
                    replacementBus,
                    alternativeBuses: []
                });
            }

            // 2. Match Stops (e.g. "Kanabargi", "Mahantesh Nagar", "CBT")
            const [matchedStops] = await pool.query('SELECT * FROM stops WHERE stop_name LIKE ? OR location LIKE ?', [wildcard, wildcard]);
            for (const st of matchedStops) {
                const [passing] = await pool.query(
                    `SELECT b.*, r.route_name, rs.arrival_time
                     FROM route_stops rs
                     JOIN routes r ON rs.route_id = r.route_id
                     JOIN schedules sc ON r.route_id = sc.route_id
                     JOIN buses b ON sc.bus_id = b.bus_id
                     WHERE rs.stop_id = ?`,
                    [st.stop_id]
                );

                searchResult.matchingStops.push({
                    stop: st,
                    busesPassing: passing.map(p => ({
                        bus: { bus_number: p.bus_number },
                        route: { route_name: p.route_name },
                        arrivalTime: p.arrival_time,
                        busStatus: p.status
                    }))
                });
            }

            // 3. Match Events (e.g. "Hackathon", "Garba", "TechFest")
            const [matchedEvents] = await pool.query('SELECT * FROM events WHERE event_name LIKE ? OR venue LIKE ?', [wildcard, wildcard]);
            for (const e of matchedEvents) {
                const [scheds] = await pool.query('SELECT * FROM schedules WHERE event_id = ? LIMIT 1', [e.event_id]);
                let b = null;
                let r = null;
                if (scheds.length > 0) {
                    const [[busObj]] = await pool.query('SELECT * FROM buses WHERE bus_id = ?', [scheds[0].bus_id]);
                    b = busObj;
                    const [[routeObj]] = await pool.query('SELECT * FROM routes WHERE route_id = ?', [scheds[0].route_id]);
                    r = routeObj;
                }
                searchResult.matchingEvents.push({ event: e, bus: b, route: r });
            }

            searchResult.hasResults =
                searchResult.matchingBuses.length > 0 ||
                searchResult.matchingStops.length > 0 ||
                searchResult.matchingEvents.length > 0;

            const [recentAlerts] = await pool.query("SELECT * FROM notifications WHERE is_read = 0 ORDER BY created_at DESC, notification_id DESC LIMIT 1");
            const recentAlert = recentAlerts[0] || null;

            return res.render('student/dashboard', {
                events,
                unreadCount,
                recentAlert,
                searchResult,
                searchQuery: q
            });
        } catch (err) {
            console.error('Smart search error:', err);
            return res.redirect('/dashboard');
        }
    }

    res.redirect('/dashboard');
});

// ==========================================
// 4. Admin Event Management
// ==========================================
app.get('/events', requireAdmin, async (req, res) => {
    try {
        const [events] = await pool.query('SELECT * FROM events ORDER BY event_date ASC');
        res.render('admin/events', { events });
    } catch (err) {
        console.error('Get events error:', err);
        res.status(500).send('Database error.');
    }
});

app.post('/events', requireAdmin, async (req, res) => {
    const { action, eventId, eventName, description, venue, eventDate, eventTime } = req.body;
    try {
        if (action === 'create') {
            const [insertRes] = await pool.query(
                `INSERT INTO events (event_name, description, venue, event_date, event_time, status, created_by)
                 VALUES (?, ?, ?, ?, ?, 'ACTIVE', ?)`,
                [eventName, description || '', venue, eventDate, eventTime || '09:00 AM', req.session.user.userId]
            );
            // Broadcast notification to students
            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, event_id, target_role, is_read)
                 VALUES (?, ?, 'GENERAL', ?, 'ALL', 0)`,
                [
                    `New Event Added: ${eventName}`,
                    `A new campus event "${eventName}" is scheduled for ${eventDate} at ${venue} (${eventTime || '09:00 AM'}). Check transport schedules on the portal.`,
                    insertRes.insertId
                ]
            );
        } else if (action === 'update') {
            await pool.query(
                `UPDATE events SET event_name = ?, description = ?, venue = ?, event_date = ?, event_time = ?
                 WHERE event_id = ?`,
                [eventName, description || '', venue, eventDate, eventTime || '09:00 AM', eventId]
            );
            // Broadcast notification to students
            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, event_id, target_role, is_read)
                 VALUES (?, ?, 'UPDATE', ?, 'ALL', 0)`,
                [
                    `Event Updated: ${eventName}`,
                    `Schedule update for "${eventName}": Date: ${eventDate}, Time: ${eventTime || '09:00 AM'}, Venue: ${venue}. Please check your bus timings.`,
                    eventId
                ]
            );
        } else if (action === 'cancel') {
            const [[ev]] = await pool.query('SELECT event_name, event_date FROM events WHERE event_id = ?', [eventId]);
            await pool.query("UPDATE events SET status = 'CANCELLED' WHERE event_id = ?", [eventId]);
            const evName = ev ? ev.event_name : 'Campus Event';
            // Broadcast notification to students
            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, event_id, target_role, is_read)
                 VALUES (?, ?, 'CANCELLATION', ?, 'ALL', 0)`,
                [
                    `Event Cancelled: ${evName}`,
                    `Notice: The event "${evName}" scheduled for ${ev && ev.event_date ? ev.event_date : 'the upcoming date'} has been cancelled. Related transit is suspended.`,
                    eventId
                ]
            );
        } else if (action === 'delete') {
            const [[ev]] = await pool.query('SELECT event_name, event_date FROM events WHERE event_id = ?', [eventId]);
            const evName = ev ? ev.event_name : `Event #${eventId}`;
            const evDate = ev && ev.event_date ? ` (scheduled for ${ev.event_date})` : '';
            await pool.query('DELETE FROM events WHERE event_id = ?', [eventId]);
            // Broadcast notification to students
            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, target_role, is_read)
                 VALUES (?, ?, 'CANCELLATION', 'ALL', 0)`,
                [
                    `Event Deleted: ${evName}`,
                    `Notice: "${evName}"${evDate} has been removed from the campus calendar.`
                ]
            );
        }
        res.redirect('/events');
    } catch (err) {
        console.error('Post events error:', err);
        res.redirect('/events');
    }
});

// ==========================================
// 5. Admin Bus Fleet Management
// ==========================================
app.get('/buses', requireAdmin, async (req, res) => {
    try {
        const [buses] = await pool.query('SELECT * FROM buses ORDER BY bus_id ASC');
        res.render('admin/buses', { buses });
    } catch (err) {
        console.error('Get buses error:', err);
        res.status(500).send('Database error.');
    }
});

app.post('/buses', requireAdmin, async (req, res) => {
    const { action, busId, busNumber, driverName, driverPhone, status } = req.body;
    try {
        if (action === 'create') {
            const bNum = busNumber.trim();
            const dName = driverName.trim();
            const dPhone = driverPhone ? driverPhone.trim() : null;
            const bStatus = status || 'AVAILABLE';
            const [bRes] = await pool.query(
                'INSERT INTO buses (bus_number, driver_name, driver_phone, status) VALUES (?, ?, ?, ?)',
                [bNum, dName, dPhone, bStatus]
            );
            // Broadcast notification to students
            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, bus_id, target_role, is_read)
                 VALUES (?, ?, 'GENERAL', ?, 'ALL', 0)`,
                [
                    `New Bus Added: ${bNum}`,
                    `Vehicle "${bNum}" has joined the campus fleet with Driver ${dName} ${dPhone ? `(📞 ${dPhone})` : ''}.`,
                    bRes.insertId
                ]
            );
        } else if (action === 'update') {
            const bNum = busNumber.trim();
            const dName = driverName.trim();
            const dPhone = driverPhone ? driverPhone.trim() : null;
            const [[oldBus]] = await pool.query('SELECT * FROM buses WHERE bus_id = ?', [busId]);
            await pool.query(
                'UPDATE buses SET bus_number = ?, driver_name = ?, driver_phone = ?, status = ? WHERE bus_id = ?',
                [bNum, dName, dPhone, status, busId]
            );

            let notifType = 'UPDATE';
            let title = `Bus Fleet Update: ${bNum}`;
            let msg = `Notice: Bus "${bNum}" details updated. Driver: ${dName} ${dPhone ? `(📞 ${dPhone})` : ''}, Status: ${status}.`;
            if (oldBus && oldBus.status !== status && status === 'CANCELLED') {
                notifType = 'CANCELLATION';
                title = `Bus Cancelled: ${bNum}`;
                msg = `Alert: Bus "${bNum}" has been marked CANCELLED. Please review alternative routes and timetable.`;
            }

            // Broadcast notification to students
            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, bus_id, target_role, is_read)
                 VALUES (?, ?, ?, ?, 'ALL', 0)`,
                [title, msg, notifType, busId]
            );
        } else if (action === 'delete') {
            const [[b]] = await pool.query('SELECT bus_number FROM buses WHERE bus_id = ?', [busId]);
            const bNum = b ? b.bus_number : `Bus #${busId}`;
            await pool.query('DELETE FROM buses WHERE bus_id = ?', [busId]);
            // Broadcast deletion notification
            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, target_role, is_read)
                 VALUES (?, ?, 'CANCELLATION', 'ALL', 0)`,
                [
                    `Bus Removed from Fleet: ${bNum}`,
                    `Alert: Bus "${bNum}" has been decommissioned and removed from campus transportation service. Please check the timetable for alternate transit options.`
                ]
            );
        }
        res.redirect('/buses');
    } catch (err) {
        console.error('Post buses error:', err);
        res.redirect('/buses');
    }
});

// ==========================================
// 6. Admin Routes & Individual Stop Timings
// ==========================================
app.get('/routes', requireAdmin, async (req, res) => {
    try {
        const [routes] = await pool.query('SELECT * FROM routes ORDER BY route_id ASC');
        const [allStops] = await pool.query('SELECT * FROM stops ORDER BY stop_name ASC');

        const routeStopsMap = {};
        for (const r of routes) {
            const [stops] = await pool.query(
                `SELECT s.*, rs.arrival_time, rs.stop_order
                 FROM stops s
                 JOIN route_stops rs ON s.stop_id = rs.stop_id
                 WHERE rs.route_id = ?
                 ORDER BY rs.stop_order ASC`,
                [r.route_id]
            );
            routeStopsMap[r.route_id] = stops;
        }

        res.render('admin/routes', { routes, allStops, routeStopsMap });
    } catch (err) {
        console.error('Get routes error:', err);
        res.status(500).send('Database error.');
    }
});

app.post('/routes', requireAdmin, async (req, res) => {
    const { action, routeId, routeName, origin, destination, description, stopId, stopOrder, arrivalTime, stopName, location, latitude, longitude } = req.body;
    try {
        if (action === 'create') {
            await pool.query(
                'INSERT INTO routes (route_name, origin, destination, description) VALUES (?, ?, ?, ?)',
                [routeName, origin, destination, description || '']
            );
        } else if (action === 'addstop') {
            await pool.query(
                `INSERT INTO route_stops (route_id, stop_id, stop_order, arrival_time)
                 VALUES (?, ?, ?, ?)
                 ON DUPLICATE KEY UPDATE stop_order = VALUES(stop_order), arrival_time = VALUES(arrival_time)`,
                [routeId, stopId, stopOrder, arrivalTime]
            );
        } else if (action === 'updatestoptiming') {
            await pool.query(
                'UPDATE route_stops SET arrival_time = ?, stop_order = ? WHERE route_id = ? AND stop_id = ?',
                [arrivalTime, stopOrder, routeId, stopId]
            );
        } else if (action === 'removestop') {
            await pool.query('DELETE FROM route_stops WHERE route_id = ? AND stop_id = ?', [routeId, stopId]);
        } else if (action === 'createstop') {
            await pool.query(
                'INSERT INTO stops (stop_name, location, latitude, longitude) VALUES (?, ?, ?, ?)',
                [stopName, location || 'Campus Stop', latitude || 15.3647, longitude || 75.1240]
            );
        } else if (action === 'delete') {
            await pool.query('DELETE FROM routes WHERE route_id = ?', [routeId]);
        }
        res.redirect('/routes');
    } catch (err) {
        console.error('Post routes error:', err);
        res.redirect('/routes');
    }
});

// ==========================================
// 7. Admin Bus Scheduling (with Interval Conflict Detection)
// ==========================================
app.get('/schedules', requireAdmin, async (req, res) => {
    try {
        const [schedules] = await pool.query('SELECT * FROM schedules ORDER BY schedule_date ASC, departure_time ASC');
        const [events] = await pool.query("SELECT * FROM events WHERE status = 'ACTIVE'");
        const [buses] = await pool.query('SELECT * FROM buses');
        const [routes] = await pool.query('SELECT * FROM routes');

        res.render('admin/schedules', {
            schedules,
            events,
            buses,
            routes,
            conflictError: null
        });
    } catch (err) {
        console.error('Get schedules error:', err);
        res.status(500).send('Database error.');
    }
});

app.post('/schedules', requireAdmin, async (req, res) => {
    const { action, scheduleId, eventId, busId, routeId, scheduleDate, departureTime, arrivalTime } = req.body;
    try {
        if (action === 'create') {
            // DSA: Interval Scheduling Conflict Detection
            const hasConflict = await ScheduleConflictDetector.busHasConflict(
                pool,
                busId,
                scheduleDate,
                departureTime,
                arrivalTime
            );

            if (hasConflict) {
                const [schedules] = await pool.query('SELECT * FROM schedules ORDER BY schedule_date ASC');
                const [events] = await pool.query("SELECT * FROM events WHERE status = 'ACTIVE'");
                const [buses] = await pool.query('SELECT * FROM buses');
                const [routes] = await pool.query('SELECT * FROM routes');

                const [[b]] = await pool.query('SELECT bus_number FROM buses WHERE bus_id = ?', [busId]);
                const busLabel = b ? b.bus_number : `Bus ${busId}`;

                return res.render('admin/schedules', {
                    schedules,
                    events,
                    buses,
                    routes,
                    conflictError: `${busLabel} is already scheduled during this time slot on ${scheduleDate}! Overlap detected.`
                });
            }

            await pool.query(
                `INSERT INTO schedules (event_id, bus_id, route_id, schedule_date, departure_time, arrival_time, status)
                 VALUES (?, ?, ?, ?, ?, ?, 'SCHEDULED')`,
                [eventId, busId, routeId, scheduleDate, departureTime, arrivalTime]
            );

            await pool.query("UPDATE buses SET status = 'ASSIGNED' WHERE bus_id = ?", [busId]);

            // Broadcast schedule assignment notification to students
            const [[b]] = await pool.query('SELECT bus_number FROM buses WHERE bus_id = ?', [busId]);
            const [[ev]] = await pool.query('SELECT event_name FROM events WHERE event_id = ?', [eventId]);
            const [[r]] = await pool.query('SELECT route_name FROM routes WHERE route_id = ?', [routeId]);

            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, event_id, bus_id, target_role, is_read)
                 VALUES (?, ?, 'ASSIGNMENT', ?, ?, 'ALL', 0)`,
                [
                    `Transit Scheduled: ${b ? b.bus_number : 'Bus'} for ${ev ? ev.event_name : 'Event'}`,
                    `${b ? b.bus_number : 'Bus'} has been assigned for "${ev ? ev.event_name : 'Event'}" on ${scheduleDate} via ${r ? r.route_name : 'Campus Route'}. Departure: ${departureTime}, Arrival: ${arrivalTime}.`,
                    eventId,
                    busId
                ]
            );
        } else if (action === 'delete') {
            const [[s]] = await pool.query(
                `SELECT s.*, b.bus_number, e.event_name 
                 FROM schedules s 
                 LEFT JOIN buses b ON s.bus_id = b.bus_id 
                 LEFT JOIN events e ON s.event_id = e.event_id 
                 WHERE s.schedule_id = ?`,
                [scheduleId]
            );
            await pool.query('DELETE FROM schedules WHERE schedule_id = ?', [scheduleId]);
            if (s && s.bus_id) {
                await pool.query("UPDATE buses SET status = 'AVAILABLE' WHERE bus_id = ?", [s.bus_id]);
            }
            const bNum = s && s.bus_number ? s.bus_number : 'Bus';
            const evName = s && s.event_name ? s.event_name : 'Campus Event';
            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, target_role, is_read)
                 VALUES (?, ?, 'CANCELLATION', 'ALL', 0)`,
                [
                    `Transit Schedule Removed: ${bNum}`,
                    `Notice: Scheduled transit for ${bNum} (${evName ? `assigned to ${evName}` : 'Campus Schedule'}) has been cancelled/removed.`
                ]
            );
        }
        res.redirect('/schedules');
    } catch (err) {
        console.error('Post schedules error:', err);
        res.redirect('/schedules');
    }
});

// ==========================================
// 8. Admin Bus Cancellation & Greedy Replacement
// ==========================================
app.get('/cancellation', requireAdmin, async (req, res) => {
    try {
        const [schedules] = await pool.query("SELECT * FROM schedules WHERE status != 'CANCELLED'");
        const [events] = await pool.query('SELECT * FROM events');
        const [buses] = await pool.query('SELECT * FROM buses');
        const [availableBuses] = await pool.query("SELECT * FROM buses WHERE status = 'AVAILABLE'");

        res.render('admin/cancellation', {
            schedules,
            events,
            buses,
            availableBuses
        });
    } catch (err) {
        console.error('Get cancellation error:', err);
        res.status(500).send('Database error.');
    }
});

app.post('/cancellation', requireAdmin, async (req, res) => {
    const { action, scheduleId, busId, eventId, replacementBusId, reason } = req.body;
    try {
        if (action === 'cancel') {
            // 1. Mark current schedule and bus as CANCELLED
            await pool.query("UPDATE schedules SET status = 'CANCELLED' WHERE schedule_id = ?", [scheduleId]);
            await pool.query("UPDATE buses SET status = 'CANCELLED' WHERE bus_id = ?", [busId]);

            const [[oldBus]] = await pool.query('SELECT bus_number FROM buses WHERE bus_id = ?', [busId]);
            const [[ev]] = await pool.query('SELECT event_name FROM events WHERE event_id = ?', [eventId]);
            const [[origSched]] = await pool.query('SELECT * FROM schedules WHERE schedule_id = ?', [scheduleId]);

            let repBus = null;

            // 2. Auto-Assign using Greedy Linear Search
            if (replacementBusId === 'auto') {
                if (origSched) {
                    repBus = await ReplacementBusFinder.findReplacement(
                        pool,
                        busId,
                        origSched.schedule_date,
                        origSched.departure_time,
                        origSched.arrival_time
                    );
                }
            } else if (replacementBusId) {
                const [[manualBus]] = await pool.query('SELECT * FROM buses WHERE bus_id = ?', [replacementBusId]);
                repBus = manualBus;
            }

            // 3. If replacement bus is found, create active replacement schedule
            if (repBus && origSched) {
                await pool.query(
                    `INSERT INTO schedules (event_id, bus_id, route_id, schedule_date, departure_time, arrival_time, status)
                     VALUES (?, ?, ?, ?, ?, ?, 'SCHEDULED')`,
                    [eventId, repBus.bus_id, origSched.route_id, origSched.schedule_date, origSched.departure_time, origSched.arrival_time]
                );
                await pool.query("UPDATE buses SET status = 'ASSIGNED' WHERE bus_id = ?", [repBus.bus_id]);

                // Broadcast replacement notification
                await pool.query(
                    `INSERT INTO notifications (title, message, notification_type, event_id, bus_id, target_role, is_read)
                     VALUES (?, ?, 'REPLACEMENT', ?, ?, 'ALL', 0)`,
                    [
                        `Replacement Bus Dispatched for ${ev ? ev.event_name : 'Event'}`,
                        `Notice: ${oldBus ? oldBus.bus_number : 'Bus'} has been cancelled due to: "${reason}". Replacement ${repBus.bus_number} has been assigned with original schedule.`,
                        eventId,
                        repBus.bus_id
                    ]
                );
            } else {
                // Broadcast standard cancellation alert
                await pool.query(
                    `INSERT INTO notifications (title, message, notification_type, event_id, bus_id, target_role, is_read)
                     VALUES (?, ?, 'CANCELLATION', ?, ?, 'ALL', 0)`,
                    [
                        `Bus Cancelled for ${ev ? ev.event_name : 'Event'}`,
                        `Notice: ${oldBus ? oldBus.bus_number : 'Bus'} has been cancelled due to: "${reason}". Alternative routes are recommended on student portal.`,
                        eventId,
                        busId
                    ]
                );
            }
        }
        res.redirect('/cancellation');
    } catch (err) {
        console.error('Post cancellation error:', err);
        res.redirect('/cancellation');
    }
});

// ==========================================
// 9. Notifications Management
// ==========================================
app.get('/notifications', requireAuth, async (req, res) => {
    try {
        const [notifications] = await pool.query('SELECT * FROM notifications ORDER BY created_at DESC, notification_id DESC');
        const [[{ unreadCount }]] = await pool.query('SELECT COUNT(*) AS unreadCount FROM notifications WHERE is_read = 0');

        if (req.session.user.role === 'ADMIN') {
            res.render('admin/notifications', { notifications, unreadCount });
        } else {
            res.render('student/notifications', { notifications, unreadCount });
        }
    } catch (err) {
        console.error('Get notifications error:', err);
        res.status(500).send('Database error.');
    }
});

app.post('/notifications', requireAuth, async (req, res) => {
    const { action, notificationId, title, message, type } = req.body;
    try {
        if (action === 'broadcast' && req.session.user.role === 'ADMIN') {
            await pool.query(
                `INSERT INTO notifications (title, message, notification_type, target_role, is_read)
                 VALUES (?, ?, ?, 'ALL', 0)`,
                [title, message, type || 'UPDATE']
            );
        } else if (action === 'markread') {
            await pool.query('UPDATE notifications SET is_read = 1 WHERE notification_id = ?', [notificationId]);
        } else if (action === 'markallread') {
            await pool.query('UPDATE notifications SET is_read = 1');
        }
        res.redirect('/notifications');
    } catch (err) {
        console.error('Post notifications error:', err);
        res.redirect('/notifications');
    }
});

// ==========================================
// 10. DSA & Algorithm Overview Page (With Live Execution Trace)
// ==========================================
app.get('/dsa-overview', requireAuth, async (req, res) => {
    try {
        // Alg 1: Interval Scheduling Conflict Detection
        const alg1Overlap = ScheduleConflictDetector.hasConflict('10:00 AM', '12:00 PM', '11:00 AM', '01:00 PM');
        const alg1Touching = ScheduleConflictDetector.hasConflict('10:00 AM', '12:00 PM', '12:00 PM', '02:00 PM');
        const alg1RevStart = ScheduleConflictDetector.parseToMinutes('01:00 PM');
        const alg1RevEnd = ScheduleConflictDetector.parseToMinutes('11:00 AM');

        // Alg 2: Replacement Bus Finder (read-only against live DB)
        const [availBuses] = await pool.query("SELECT bus_id, bus_number FROM buses WHERE status = 'AVAILABLE' ORDER BY bus_id ASC");
        const alg2Rep = await ReplacementBusFinder.findReplacement(pool, 9, '2026-11-15', '10:00 AM', '12:00 PM');

        // Alg 3: Route Graph BFS (read-only against live DB)
        const graph = new RouteGraph();
        await graph.buildFromDB(pool);
        const [stops] = await pool.query('SELECT stop_id, stop_name FROM stops ORDER BY stop_id ASC LIMIT 1');
        const sampleStop = stops[0] || { stop_id: 1, stop_name: 'College Main Gate' };
        const alg3Nearby = graph.findNearbyStops(sampleStop.stop_id, 2);
        const alg3Unknown = graph.findNearbyStops(99999, 2);

        // E1: GPS Live Check
        const [gpsRows] = await pool.query('SELECT bus_id, latitude, longitude, updated_at FROM gps_locations WHERE bus_id = 9');
        let gpsSummary = 'No GPS row for bus_id=9';
        if (gpsRows.length > 0) {
            const g = gpsRows[0];
            const diffSeconds = Math.round((Date.now() - new Date(g.updated_at).getTime()) / 1000);
            gpsSummary = `busId=${g.bus_id}, lat=${parseFloat(g.latitude)}, lng=${parseFloat(g.longitude)}, isLive=${diffSeconds < 180}, diffSeconds=${diffSeconds}`;
        }

        const liveTrace = {
            alg1: `10:00 AM-12:00 PM vs 11:00 AM-01:00 PM -> conflict = ${alg1Overlap} | vs 12:00 PM-02:00 PM -> conflict = ${alg1Touching} | reversed 01:00 PM-11:00 AM -> ${alg1RevStart} >= ${alg1RevEnd}`,
            alg2: `AVAILABLE=[${availBuses.map(b => `${b.bus_number}(id=${b.bus_id})`).join(', ')}] | cancel busId=9 -> Recommended: ${alg2Rep ? `${alg2Rep.bus_number} (id=${alg2Rep.bus_id})` : 'NONE'}`,
            alg3: `${graph.adjacencyList.size} stop vertices | stop_id=${sampleStop.stop_id} (${sampleStop.stop_name}), maxHops=2 -> [${alg3Nearby.join(', ')}] | stop_id=99999 -> [${alg3Unknown.join(', ')}]`,
            e1Gps: gpsSummary
        };

        // E3: Database State, Constraints & InnoDB Rollback Proof (non-destructive)
        const qStart = Date.now();
        const [countsRows] = await pool.query(`
            SELECT
                (SELECT COUNT(*) FROM buses) AS buses,
                (SELECT COUNT(*) FROM routes) AS routes,
                (SELECT COUNT(*) FROM stops) AS stops,
                (SELECT COUNT(*) FROM route_stops) AS route_stops,
                (SELECT COUNT(*) FROM events) AS events,
                (SELECT COUNT(*) FROM schedules) AS schedules,
                (SELECT COUNT(*) FROM notifications) AS notifications,
                (SELECT COUNT(*) FROM gps_locations) AS gps_locations,
                (SELECT COUNT(*) FROM users) AS users
        `);
        const queryMs = Date.now() - qStart;

        let dupCheck = 'Passed';
        try {
            await pool.query("INSERT INTO buses (bus_number, driver_name, status) VALUES ('Bus 1', 'DupCheck', 'AVAILABLE')");
        } catch (dupErr) {
            dupCheck = `REJECTED (${dupErr.code}: ${dupErr.sqlMessage})`;
        }

        let rollbackSummary = 'Unavailable';
        const conn = await pool.getConnection();
        try {
            const [[beforeBus]] = await conn.query('SELECT bus_id, bus_number, status FROM buses WHERE bus_id = 9');
            await conn.beginTransaction();
            await conn.query("UPDATE buses SET status = 'CANCELLED' WHERE bus_id = 9");
            const [[midBus]] = await conn.query('SELECT bus_id, bus_number, status FROM buses WHERE bus_id = 9');
            await conn.rollback();
            const [[afterBus]] = await conn.query('SELECT bus_id, bus_number, status FROM buses WHERE bus_id = 9');
            if (beforeBus && midBus && afterBus) {
                rollbackSummary = `bus_id=9 (${beforeBus.bus_number}): Before=${beforeBus.status} -> Mid-TX=${midBus.status} -> After ROLLBACK=${afterBus.status} (0 half-written rows)`;
            }
        } finally {
            conn.release();
        }

        const dbProof = {
            counts: JSON.stringify(countsRows[0]),
            queryMs,
            dupCheck,
            rollbackSummary
        };

        res.render('admin/dsa-overview', { liveTrace, dbProof });
    } catch (err) {
        console.error('DSA overview error:', err);
        res.render('admin/dsa-overview', { liveTrace: null, dbProof: null });
    }
});

// Live 50-Parallel Concurrency Proof Endpoint (restores original GPS row after test)
app.get('/api/gate3-concurrency-test', requireAuth, async (req, res) => {
    try {
        const [orig] = await pool.query('SELECT * FROM gps_locations WHERE bus_id = 9');
        const t0 = Date.now();
        const tasks = Array.from({ length: 50 }, (_, i) =>
            pool.query(
                `INSERT INTO gps_locations (bus_id, latitude, longitude, updated_at)
                 VALUES (?, ?, ?, NOW())
                 ON DUPLICATE KEY UPDATE latitude = VALUES(latitude), longitude = VALUES(longitude), updated_at = NOW()`,
                [9, 15.8497 + i * 0.00001, 74.4977 + i * 0.00001]
            )
        );
        await Promise.all(tasks);
        const elapsed = Date.now() - t0;

        if (orig.length > 0) {
            await pool.query(
                'UPDATE gps_locations SET latitude = ?, longitude = ?, updated_at = ? WHERE bus_id = 9',
                [orig[0].latitude, orig[0].longitude, orig[0].updated_at]
            );
        }

        res.json({ ok: 50, total: 50, busId: 9, elapsedMs: elapsed });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// ==========================================
// Bus Timetable (Daily Schedule & Routes)
// ==========================================
app.get('/timetable', (req, res) => {
    res.render('student/timetable', { routes: timetableData });
});

// ==========================================
// 11. Driver GPS Console & REST Endpoints
// ==========================================
app.get('/driver/gps-sender', requireAuth, async (req, res) => {
    try {
        const [allBuses] = await pool.query('SELECT * FROM buses ORDER BY bus_id ASC');
        const defaultBusId = req.query.busId ? parseInt(req.query.busId, 10) : 1;
        res.render('driver/gps-sender', {
            allBuses,
            defaultBusId,
            driverName: req.session.user.fullName
        });
    } catch (err) {
        console.error('Driver GPS sender view error:', err);
        res.status(500).send('Database error.');
    }
});

// REST POST: Driver streams live coordinates
app.post('/gps', async (req, res) => {
    let { busId, latitude, longitude } = req.body;
    if (!busId || latitude === undefined || longitude === undefined) {
        return res.status(400).json({ status: 'error', message: 'Missing coordinates' });
    }

    const bId = parseInt(busId, 10);
    const lat = parseFloat(latitude);
    const lng = parseFloat(longitude);

    if (isNaN(bId) || isNaN(lat) || isNaN(lng)) {
        return res.status(400).json({ status: 'error', message: 'Invalid coordinates or bus ID' });
    }

    try {
        await pool.query(
            `INSERT INTO gps_locations (bus_id, latitude, longitude, updated_at)
             VALUES (?, ?, ?, NOW())
             ON DUPLICATE KEY UPDATE latitude = VALUES(latitude), longitude = VALUES(longitude), updated_at = NOW()`,
            [bId, lat, lng]
        );
        res.json({ status: 'ok', success: true, busId: bId, latitude: lat, longitude: lng });
    } catch (err) {
        console.error('GPS update error:', err);
        res.status(500).json({ status: 'error', message: err.message });
    }
});

// REST GET: Student Leaflet map polls current coordinates
app.get('/gps', async (req, res) => {
    const busId = req.query.busId;
    if (!busId) {
        return res.status(400).json({ error: 'busId required' });
    }

    try {
        const [rows] = await pool.query('SELECT * FROM gps_locations WHERE bus_id = ?', [busId]);
        if (rows.length === 0) {
            return res.json({
                busId: parseInt(busId, 10),
                latitude: null,
                longitude: null,
                isLive: false,
                updatedAt: null,
                message: 'Driver has not started sharing live location yet.'
            });
        }

        const now = new Date();
        const lastUpdate = new Date(rows[0].updated_at);
        const diffSeconds = (now.getTime() - lastUpdate.getTime()) / 1000;
        const isLive = diffSeconds < 180; // Considered actively broadcasting if updated within 3 mins

        res.json({
            busId: rows[0].bus_id,
            latitude: parseFloat(rows[0].latitude),
            longitude: parseFloat(rows[0].longitude),
            updatedAt: rows[0].updated_at,
            isLive: isLive,
            diffSeconds: Math.round(diffSeconds)
        });
    } catch (err) {
        console.error('GPS fetch error:', err);
        res.status(500).json({ error: err.message });
    }
});

// ==========================================
// 12. Alternative Routes Engine (BFS on Graph)
// ==========================================
app.get('/alternative-route', async (req, res) => {
    const { destinationStopId } = req.query;
    if (!destinationStopId) {
        return res.status(400).json({ error: 'destinationStopId is required' });
    }

    try {
        const graph = new RouteGraph();
        await graph.buildFromDB(pool);
        const nearbyStopIds = graph.findNearbyStops(parseInt(destinationStopId, 10), 2);

        const [allRoutes] = await pool.query('SELECT * FROM routes');
        const results = [];

        for (const r of allRoutes) {
            const [stops] = await pool.query(
                `SELECT s.*, rs.arrival_time FROM stops s 
                 JOIN route_stops rs ON s.stop_id = rs.stop_id 
                 WHERE rs.route_id = ? ORDER BY rs.stop_order ASC`,
                [r.route_id]
            );

            const isAlt = stops.some(s => nearbyStopIds.includes(s.stop_id) || s.stop_id === parseInt(destinationStopId, 10));
            if (isAlt) {
                results.push({
                    routeId: r.route_id,
                    routeName: r.route_name,
                    origin: r.origin,
                    destination: r.destination,
                    stops
                });
            }
        }

        res.json(results);
    } catch (err) {
        console.error('Alternative route BFS error:', err);
        res.status(500).json({ error: err.message });
    }
});

// ==========================================
// Server Start
// ==========================================
app.listen(PORT, () => {
    console.log(`=======================================================`);
    console.log(`  Smart Campus Transport - Node.js Server Active`);
    console.log(`  Port: http://localhost:${PORT}`);
    console.log(`  MySQL Database: smart_campus_transport (Port 3306)`);
    console.log(`=======================================================`);
});
