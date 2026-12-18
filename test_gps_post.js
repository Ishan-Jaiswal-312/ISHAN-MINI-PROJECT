const http = require('http');

const data = JSON.stringify({
    busId: 2,
    latitude: 15.3647,
    longitude: 75.1240
});

const req = http.request({
    hostname: 'localhost',
    port: 3000,
    path: '/gps',
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        'Content-Length': data.length
    }
}, (res) => {
    let body = '';
    res.on('data', chunk => body += chunk);
    res.on('end', () => {
        console.log('GPS POST response:', res.statusCode, body);
        process.exit(res.statusCode === 200 ? 0 : 1);
    });
});

req.on('error', (e) => {
    console.error('Request error:', e);
    process.exit(1);
});

req.write(data);
req.end();
