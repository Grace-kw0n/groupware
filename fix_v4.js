const fs = require('fs');
const path = require('path');
function walk(dir) {
    let r = [];
    fs.readdirSync(dir).forEach(f => {
        let fp = path.join(dir, f);
        if (fs.statSync(fp).isDirectory()) {
            r = r.concat(walk(fp));
        } else if (fp.endsWith('.blade.php')) {
            r.push(fp);
        }
    });
    return r;
}
let count = 0;
walk('resources/views').forEach(f => {
    let txt = fs.readFileSync(f, 'utf8');
    if (txt.includes('bg-linear-to-')) {
        fs.writeFileSync(f, txt.replace(/bg-linear-to-/g, 'bg-gradient-to-'));
        count++;
    }
});
console.log('Fixed', count, 'files!');
