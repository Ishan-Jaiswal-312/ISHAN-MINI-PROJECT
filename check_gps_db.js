const pool = require('./db');
pool.query('SELECT * FROM gps_locations').then(([rows]) => {
    console.table(rows);
    process.exit(0);
});
