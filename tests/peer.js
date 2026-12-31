// What the two-player tests need: a second copy of the game (build/peer), and the server's script as something to call
// with stand-ins for Roblox's services (build/peer/server.luau).
const fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..'), peer = path.join(root, 'build', 'peer');
fs.mkdirSync(path.join(peer, 'tests'), { recursive: true });
fs.cpSync(path.join(root, 'src'), path.join(peer, 'src'), { recursive: true });
fs.copyFileSync(path.join(__dirname, 'harness.luau'), path.join(peer, 'tests', 'harness.luau'));
fs.copyFileSync(path.join(root, 'src/runtime/words.luau'), path.join(peer, 'src', 'runtime', 'words.luau'));
const s = fs.readFileSync(path.join(root, 'src/server/host.server.luau'), 'utf8');
fs.writeFileSync(path.join(peer, 'server.luau'), 'return function(game: any, Instance: any, task: any, os: any, warn: any, require: any)\n' + s + '\nend\n');
fs.writeFileSync(path.join(peer, 'here.luau'), 'return function(task: any)\n' + fs.readFileSync(path.join(root, 'src/runtime/here.luau'), 'utf8') + '\nend\n');
fs.writeFileSync(path.join(peer, 'clans.luau'), 'return function(task: any, os: any, warn: any)\n' + fs.readFileSync(path.join(root, 'src/server/clans.luau'), 'utf8') + '\nend\n');
fs.writeFileSync(path.join(peer, 'clanside.luau'), 'return function(task: any)\n' + fs.readFileSync(path.join(root, 'src/runtime/clans.luau'), 'utf8') + '\nend\n');
