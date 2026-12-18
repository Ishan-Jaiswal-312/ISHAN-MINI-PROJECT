const pool = require('./db');

async function debug() {
    try {
        console.log('--- BUSES ---');
        const [buses] = await pool.query('SELECT * FROM buses');
        console.table(buses);

        console.log('--- GPS LOCATIONS ---');
        const [gps] = await pool.query('SELECT * FROM gps_locations');
        console.table(gps);

        console.log('--- SCHEDULES ---');
        const [schedules] = await pool.query('SELECT * FROM schedules');
        console.table(schedules);

        process.exit(0);
    } catch (e) {
        console.error(e);
        process.exit(1);
    }
}
debug();
