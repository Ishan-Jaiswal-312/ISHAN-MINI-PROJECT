const ejs = require('ejs');
const path = require('path');
const pool = require('./db');

async function test() {
    try {
        const [events] = await pool.query('SELECT * FROM events ORDER BY event_date ASC');
        const viewPath = path.join(__dirname, 'views', 'admin', 'events.ejs');
        const html = await ejs.renderFile(viewPath, {
            events,
            role: 'ADMIN',
            fullName: 'Administrator',
            user: { role: 'ADMIN' }
        });
        console.log('Events rendered successfully! HTML length:', html.length);
        process.exit(0);
    } catch (err) {
        console.error('Rendering error in events.ejs:');
        console.error(err);
        process.exit(1);
    }
}
test();
