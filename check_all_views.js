const fs = require('fs');
const path = require('path');
const ejs = require('ejs');

function getFiles(dir) {
    let results = [];
    const list = fs.readdirSync(dir);
    list.forEach(file => {
        const full = path.join(dir, file);
        const stat = fs.statSync(full);
        if (stat && stat.isDirectory()) {
            results = results.concat(getFiles(full));
        } else if (file.endsWith('.ejs')) {
            results.push(full);
        }
    });
    return results;
}

const viewsDir = path.join(__dirname, 'views');
const files = getFiles(viewsDir);
let allOk = true;

for (const file of files) {
    const rel = path.relative(__dirname, file);
    try {
        const content = fs.readFileSync(file, 'utf8');
        ejs.compile(content, { filename: file });
        console.log(`[PASS] ${rel}`);
    } catch (err) {
        console.error(`[FAIL] ${rel}: ${err.message}`);
        allOk = false;
    }
}

if (!allOk) {
    process.exit(1);
} else {
    console.log('\nAll EJS templates compiled cleanly!');
    process.exit(0);
}
