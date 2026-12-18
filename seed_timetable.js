// seed_timetable.js - Seeds the 8 KLE Tech Belagavi Bus Routes, Stops, and 8 Buses
const pool = require('./db');

const routesData = [
    {
        routeNumber: 'R1',
        routeName: 'R1: Indal Route',
        origin: 'Indal',
        destination: 'College Campus',
        busNumber: 'Bus 1',
        driverName: 'Ramesh Patil',
        driverPhone: '+91 98451 10001',
        stops: [
            { name: 'Indal', t1: '7.05am', t2: '8.05am' },
            { name: 'Basav Colony', t1: '7.05am', t2: '8.05am' },
            { name: 'Azam Nagar', t1: '7.05am', t2: '8.05am' },
            { name: 'Basavan Circle', t1: '7.10am', t2: '8.10am' },
            { name: 'Laxmi Complex', t1: '7.15am', t2: '8.15am' },
            { name: 'Channamma Circle', t1: '7.20am', t2: '8.20am' },
            { name: 'Bogar Vase', t1: '7.25am', t2: '8.25am' },
            { name: 'Rail Way Station', t1: '7.30am', t2: '8.30am' },
            { name: 'First Railway Gate', t1: '7.35am', t2: '8.35am' },
            { name: 'Third Railway Gate', t1: '7.40am', t2: '8.40am' },
            { name: 'College Campus', t1: '7.45am', t2: '8.45am' }
        ]
    },
    {
        routeNumber: 'R2',
        routeName: 'R2: Hanuman Nagar Route',
        origin: 'Azam Nagar Circle',
        destination: 'College',
        busNumber: 'Bus 2',
        driverName: 'Suresh Kumar',
        driverPhone: '+91 98451 10002',
        stops: [
            { name: 'Azam Nagar Circle', t1: '7.05am', t2: '8.05am' },
            { name: 'Hanuman Nagar', t1: '7.10am', t2: '8.10am' },
            { name: 'DC House', t1: '7.15am', t2: '8.15am' },
            { name: 'Laxmi Complex', t1: '7.15am', t2: '8.15am' },
            { name: 'Channamma Circle', t1: '7.20am', t2: '8.20am' },
            { name: 'Bogar Vase', t1: '7.25am', t2: '8.25am' },
            { name: 'Rail Way Station', t1: '7.30am', t2: '8.30am' },
            { name: 'Goa Vase Circle', t1: '7.35am', t2: '8.35am' },
            { name: 'Angol Naka', t1: '7.40am', t2: '8.40am' },
            { name: 'College', t1: '7.45am', t2: '8.45am' }
        ]
    },
    {
        routeNumber: 'R3',
        routeName: 'R3: Mahantesh Nagar Route',
        origin: 'Shivabasava Nagar',
        destination: 'College Campus',
        busNumber: 'Bus 3',
        driverName: 'Mahesh Hegde',
        driverPhone: '+91 98450 11223',
        stops: [
            { name: 'Shivabasava Nagar', t1: '7.05am', t2: '8.05am' },
            { name: 'Sai Mandir Nagar', t1: '7.05am', t2: '8.05am' },
            { name: 'Auto Nagar', t1: '7.10am', t2: '8.10am' },
            { name: 'Dairy', t1: '7.15am', t2: '8.15am' },
            { name: 'Mahantesh Nagar', t1: '7.20am', t2: '8.20am' },
            { name: 'Fort Lake', t1: '7.20am', t2: '8.20am' },
            { name: 'Channamma Circle', t1: '7.25am', t2: '8.25am' },
            { name: 'Bogar Vase', t1: '7.25am', t2: '8.25am' },
            { name: 'First Railway Gate', t1: '7.30am', t2: '8.30am' },
            { name: 'Third Railway Gate', t1: '7.40am', t2: '8.40am' },
            { name: 'College Campus', t1: '7.45am', t2: '8.45am' }
        ]
    },
    {
        routeNumber: 'R4',
        routeName: 'R4: Kanabargi Route',
        origin: 'Kanabargi',
        destination: 'College Campus',
        busNumber: 'Bus 4',
        driverName: 'Ganesh Naik',
        driverPhone: '+91 98450 44556',
        stops: [
            { name: 'Kanabargi', t1: '7.05am', t2: '8.05am' },
            { name: 'Surabhi', t1: '7.10am', t2: '8.10am' },
            { name: 'Dairy', t1: '7.15am', t2: '8.15am' },
            { name: 'Mahantesh Bridge', t1: '7.20am', t2: '8.20am' },
            { name: 'Fort Lake', t1: '7.20am', t2: '8.20am' },
            { name: 'Channamma Circle', t1: '7.25am', t2: '8.25am' },
            { name: 'Bogar Vase', t1: '7.25am', t2: '8.25am' },
            { name: 'First Railway Gate', t1: '7.30am', t2: '8.30am' },
            { name: 'Third Railway Gate', t1: '7.40am', t2: '8.40am' },
            { name: 'College Campus', t1: '7.45am', t2: '8.45am' }
        ]
    },
    {
        routeNumber: 'R5',
        routeName: 'R5: Shahpur Route',
        origin: 'Kapileshwar Temple',
        destination: 'College Campus',
        busNumber: 'Bus 5',
        driverName: 'Basavaraj Patil',
        driverPhone: '+91 98450 12345',
        stops: [
            { name: 'Kapileshwar Temple', t1: '7.05am', t2: '8.05am' },
            { name: 'Dharwad Road', t1: '7.10am', t2: '8.10am' },
            { name: 'Shahpur Khade Bazar', t1: '7.10am', t2: '8.10am' },
            { name: 'Nath Pai Circle', t1: '7.15am', t2: '8.15am' },
            { name: 'Vadagaon', t1: '7.20am', t2: '8.20am' },
            { name: 'Hindwadi', t1: '7.25am', t2: '8.25am' },
            { name: 'RPD', t1: '7.30am', t2: '8.30am' },
            { name: 'Hari Mandir', t1: '7.35am', t2: '8.35am' },
            { name: 'Marathi School', t1: '7.40am', t2: '8.40am' },
            { name: 'College Campus', t1: '7.45am', t2: '8.45am' }
        ]
    },
    {
        routeNumber: 'R6',
        routeName: 'R6: Sahyadri Nagar Route',
        origin: 'Sahyadri Nagar',
        destination: 'Bemco & College',
        busNumber: 'Bus 6',
        driverName: 'raj',
        driverPhone: '6360093068',
        stops: [
            { name: 'Sahyadri Nagar', t1: '7.05am', t2: '8.05am' },
            { name: 'Ganapati Temple', t1: '7.10am', t2: '8.10am' },
            { name: 'Ganesh Pur', t1: '7.10am', t2: '8.10am' },
            { name: 'Bagicha Hotel', t1: '7.15am', t2: '8.15am' },
            { name: 'Military Hospital', t1: '7.15am', t2: '8.15am' },
            { name: 'Bogar Vase', t1: '7.20am', t2: '8.20am' },
            { name: 'Rail Way Station', t1: '7.25am', t2: '8.25am' },
            { name: 'First Railway Gate', t1: '7.30am', t2: '8.30am' },
            { name: 'Second Railway Gate', t1: '7.35am', t2: '8.35am' },
            { name: 'Third Railway Gate', t1: '7.40am', t2: '8.40am' },
            { name: 'Bemco & College', t1: '7.45am', t2: '8.45am' }
        ]
    },
    {
        routeNumber: 'R7',
        routeName: 'R7: Samra Route',
        origin: 'Samra',
        destination: 'College Campus',
        busNumber: 'Bus 7',
        driverName: 'Anand Shinde',
        driverPhone: '+91 98451 10007',
        stops: [
            { name: 'Samra', t1: '7.05am', t2: '—' },
            { name: 'SC Motors', t1: '7.10am', t2: '—' },
            { name: 'RTO Circle', t1: '7.15am', t2: '—' },
            { name: 'Channamma Circle', t1: '7.20am', t2: '—' },
            { name: 'Bogar Vase', t1: '7.25am', t2: '—' },
            { name: 'First Railway Gate', t1: '7.30am', t2: '—' },
            { name: 'Third Railway Gate', t1: '7.35am', t2: '—' },
            { name: 'Bemco Cross', t1: '7.40am', t2: '—' },
            { name: 'College Campus', t1: '7.45am', t2: '—' }
        ]
    },
    {
        routeNumber: 'R8',
        routeName: 'R8: Khanapur Route',
        origin: 'Nandgad Exit',
        destination: 'Bemco & College',
        busNumber: 'Bus 8',
        driverName: 'Prakash Kulkarni',
        driverPhone: '+91 98451 10008',
        stops: [
            { name: 'Nandgad Exit', t1: '7.00am', t2: '—' },
            { name: 'Pottery Institute', t1: '7.05am', t2: '—' },
            { name: 'Bus Stand', t1: '7.05am', t2: '—' },
            { name: 'KLE BCA College', t1: '7.10am', t2: '—' },
            { name: 'Desur', t1: '7.20am', t2: '—' },
            { name: 'Macche', t1: '7.25am', t2: '—' },
            { name: 'KSRP – VTU Road', t1: '7.30am', t2: '—' },
            { name: 'Peeranwadi', t1: '7.35am', t2: '—' },
            { name: 'Majgaon Cross', t1: '7.40am', t2: '—' },
            { name: 'Bemco & College', t1: '7.45am', t2: '—' }
        ]
    }
];

async function seed() {
    try {
        console.log('Seeding KLE Tech Belagavi Bus Timetable...');

        for (const rData of routesData) {
            // 1. Check or Insert Bus
            let busId;
            const [existingBus] = await pool.query(
                'SELECT bus_id FROM buses WHERE bus_number = ? OR bus_number = ?',
                [rData.busNumber, rData.busNumber.toLowerCase()]
            );

            if (existingBus.length > 0) {
                busId = existingBus[0].bus_id;
                await pool.query(
                    'UPDATE buses SET bus_number = ?, driver_name = ?, driver_phone = ?, status = "AVAILABLE" WHERE bus_id = ?',
                    [rData.busNumber, rData.driverName, rData.driverPhone, busId]
                );
            } else {
                const [ins] = await pool.query(
                    'INSERT INTO buses (bus_number, driver_name, driver_phone, status) VALUES (?, ?, ?, "AVAILABLE")',
                    [rData.busNumber, rData.driverName, rData.driverPhone]
                );
                busId = ins.insertId;
            }

            // 2. Check or Insert Route
            let routeId;
            const [existingRoute] = await pool.query(
                'SELECT route_id FROM routes WHERE route_name LIKE ?',
                [`${rData.routeNumber}%`]
            );

            if (existingRoute.length > 0) {
                routeId = existingRoute[0].route_id;
                await pool.query(
                    'UPDATE routes SET route_name = ?, origin = ?, destination = ? WHERE route_id = ?',
                    [rData.routeName, rData.origin, rData.destination, routeId]
                );
            } else {
                const [insR] = await pool.query(
                    'INSERT INTO routes (route_name, origin, destination) VALUES (?, ?, ?)',
                    [rData.routeName, rData.origin, rData.destination]
                );
                routeId = insR.insertId;
            }

            // 3. Clear and re-populate route stops
            await pool.query('DELETE FROM route_stops WHERE route_id = ?', [routeId]);

            let order = 1;
            for (const s of rData.stops) {
                // Find or insert stop in stops table
                let stopId;
                const [existingStop] = await pool.query('SELECT stop_id FROM stops WHERE stop_name = ?', [s.name]);
                if (existingStop.length > 0) {
                    stopId = existingStop[0].stop_id;
                } else {
                    const [insS] = await pool.query(
                        'INSERT INTO stops (stop_name, location) VALUES (?, ?)',
                        [s.name, `${s.name}, Belagavi Transit`]
                    );
                    stopId = insS.insertId;
                }

                // Link to route_stops with Trip 01 arrival time
                await pool.query(
                    'INSERT INTO route_stops (route_id, stop_id, stop_order, arrival_time) VALUES (?, ?, ?, ?)',
                    [routeId, stopId, order++, s.t1]
                );
            }

            // 4. Ensure initial GPS entry
            await pool.query(
                `INSERT INTO gps_locations (bus_id, latitude, longitude, updated_at)
                 VALUES (?, 15.8202, 74.4989, NOW())
                 ON DUPLICATE KEY UPDATE updated_at = NOW()`,
                [busId]
            );

            console.log(`[OK] Route ${rData.routeNumber} (${rData.busNumber}) populated with ${rData.stops.length} stops.`);
        }

        console.log('Successfully seeded all 8 buses, routes, and stop timings!');
        process.exit(0);
    } catch (err) {
        console.error('Seeding error:', err);
        process.exit(1);
    }
}

seed();
