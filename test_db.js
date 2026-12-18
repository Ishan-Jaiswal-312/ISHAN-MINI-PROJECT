const pool = require('./db');

async function test() {
    try {
        const [rows] = await pool.query('SELECT 1 + 1 AS solution');
        console.log('Database connected successfully! Result:', rows[0].solution);
        
        const [tables] = await pool.query('SHOW TABLES');
        console.log('Available tables count:', tables.length);
        
        process.exit(0);
    } catch (err) {
        console.error('Database connection error details:');
        console.error(err);
        process.exit(1);
    }
}

test();
