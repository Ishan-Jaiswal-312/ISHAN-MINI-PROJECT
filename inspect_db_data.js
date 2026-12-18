const pool = require('./db');

async function check() {
    try {
        const [buses] = await pool.query('SELECT bus_id, bus_number, driver_name, driver_phone, status FROM buses');
        console.log('--- BUSES ---');
        console.table(buses);

        const [routes] = await pool.query('SELECT route_id, route_name, origin, destination FROM routes');
        console.log('--- ROUTES ---');
        console.table(routes);

        const [stops] = await pool.query('SELECT stop_id, stop_name FROM stops LIMIT 20');
        console.log('--- STOPS (sample 20) ---');
        console.table(stops);

        process.exit(0);
    } catch (e) {
        console.error(e);
        process.exit(1);
    }
}
check();
