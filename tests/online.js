// node tests/online.js <mode:skill:seconds:seed:lag>...   (see online.luau)
const path = require('path'), { spawnSync } = require('child_process');
require('./peer.js');
const r = spawnSync('node', [path.join(__dirname, 'run.js'), '--codegen', ...process.argv.slice(2).map((a) => 'online:' + a)], { stdio: 'inherit' });
process.exit(r.status);
