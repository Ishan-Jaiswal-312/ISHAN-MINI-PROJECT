const pool = require('./db');

async function check() {
    try {
        const [cols] = await pool.query('DESCRIBE users');
        console.log('Columns in users:');
        console.table(cols);
        const [users] = await pool.query('SELECT * FROM users');
        console.log('Users:');
        console.table(users);
        process.exit(0);
    } catch (e) {
        console.error(e);
        process.exit(1);
    }
}
check();
