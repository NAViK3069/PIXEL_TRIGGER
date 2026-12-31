// ProjectZ (JavaScript) -> src/game (Luau).      node tools/build.js [path to ProjectZ]
const fs = require('fs'), path = require('path');
const { Transpiler } = require('./transpile.js');
const { png } = require('./png.js');
const PATCHES = require('./patches.js');
const OVER = require('./overrides.js');

const from = path.resolve(process.argv[2] || process.env.PROJECTZ || 'E:/ProjectZ');
const root = path.join(from, 'src'), out = path.join(__dirname, '..', 'src', 'game');
const MAX = 150000;   // characters to a ModuleScript (Studio's limit is 200,000)
const ENTRY = 'arena/main.js';
const t0 = Date.now();

const used = new Set();
const patch = (m, text) => {
  text = text.replace(/\r\n/g, '\n');
  PATCHES.forEach(([mod, find, to, all], i) => {
    if (mod !== m) return;
    const n = typeof find === 'string' ? text.split(find).length - 1 : (text.match(new RegExp(find.source, find.flags.includes('g') ? find.flags : find.flags + 'g')) ?? []).length;
    if (all ? n < 1 : n !== 1) throw new Error(`patch ${i} for ${m}: found ${n} times: ${String(find).slice(0, 80)}`);
    text = typeof find === 'string' ? text.split(find).join(to) : text.replace(find, to);
    used.add(i);
  });
  return text;
};
const tp = new Transpiler({
  root, entries: [ENTRY], patch, own: path.join(__dirname, 'js'),
  skip: new Set(['arena/net.js', 'vendor/photon-realtime.js']),
  ordered: new Set(['combat/gunbuild.js', 'combat/gunart.js', 'combat/weapons.js', 'combat/melee.js', 'combat/catalog.js', 'arena/skins.js']),
  luau: OVER,
});
const order = tp.order(ENTRY);
fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });
const id = (m) => m.replace(/\.js$/, '').replace(/[^a-zA-Z0-9]/g, '_');
const manifest = [];
let total = 0;
for (const m of order) {
  if (tp.o.skip.has(m)) { manifest.push({ name: m, parts: [], native: true }); continue; }
  const { hoist, run, uses } = tp.module(m);
  const parts = []; let cur = { hoist: [], run: [], n: 0 };
  const cut = () => { if (cur.n) { parts.push(cur); cur = { hoist: [], run: [], n: 0 }; } };
  for (const [k, list] of [['hoist', hoist], ['run', run]]) for (const u of list) { if (cur.n + u.length > MAX) cut(); cur[k].push(u); cur.n += u.length; }
  cut();
  const names = [];
  parts.forEach((p, i) => {
    const nm = id(m) + (parts.length > 1 ? `_${i + 1}` : '');
    const body = [...p.hoist, ...p.run].join('\n');
    const head = [`-- ${m}${parts.length > 1 ? `, part ${i + 1} of ${parts.length}` : ''}: made from ProjectZ by tools/build.js. Changes here are lost at the next build.`, '--!nocheck', '--!optimize 2', 'return function(JS, G, R)', `local M = R["${m}"]`];
    for (const u of uses) if (body.includes('M_' + id(u) + '.') || body.includes('M_' + id(u) + '[')) head.push(`local M_${id(u)} = R["${u}"]`);
    const text = [...head, 'local function hoist()', p.hoist.join('\n\n'), 'end', 'local function run()', p.run.join('\n'), 'end', 'return hoist, run', 'end', ''].join('\n');
    fs.writeFileSync(path.join(out, nm + '.luau'), text);
    total += text.length;
    names.push(nm);
  });
  manifest.push({ name: m, parts: names });
}
PATCHES.forEach((p, i) => { if (!used.has(i)) throw new Error('patch not used: ' + p[0] + ' ' + String(p[1]).slice(0, 60)); });
// every word the game itself can say: what a room's host has the others shown is held up against them (src/runtime/guard.luau)
{
  const words = new Set();
  for (const m of manifest) for (const nm of m.parts) for (const [, s] of fs.readFileSync(path.join(out, nm + '.luau'), 'utf8').matchAll(/"((?:[^"\\\n]|\\.)*)"/g)) if (/^[\x20-\x7e]*[A-Z][\x20-\x7e]*$/.test(s) && !/[a-z]/.test(s)) for (const w of s.match(/[A-Z0-9]+/g) ?? []) if (/[A-Z]/.test(w) && w.length <= 16) words.add(w);
  fs.writeFileSync(path.join(__dirname, '..', 'src', 'runtime', 'words.luau'), '-- Every word the game itself has to say. (Made by tools/build.js.)\nreturn "' + [...words].sort().join(' ') + '"\n');
}
fs.writeFileSync(path.join(out, 'manifest.luau'), ['-- The game\'s modules, in the order they run. (Made by tools/build.js.)', 'return {', ...manifest.map((m) => `\t{ name = "${m.name}", parts = {${m.parts.map((p) => `"${p}"`).join(', ')}}${m.native ? ', native = true' : ''} },`), '}', ''].join('\n'));

// the pictures, as text: width, height, then the pixels (rgba, base64)
const art = [];
const walk = (d) => { for (const f of fs.readdirSync(d, { withFileTypes: true })) { const p = path.join(d, f.name); if (f.isDirectory()) walk(p); else if (f.name.endsWith('.png') && f.name !== 'reference_full.png') art.push(p); } };
walk(path.join(from, 'assets', 'player'));
// each: { width, height, its colours, how many, a byte a pixel saying which }; several files, none too big for Studio
const rows = art.map((f) => {
  const { w, h, data } = png(fs.readFileSync(f)), pal = new Map(), idx = Buffer.alloc(w * h);
  for (let i = 0; i < w * h; i++) { const v = data.readUInt32LE(i * 4); if (!pal.has(v)) pal.set(v, pal.size); idx[i] = pal.get(v); }
  if (pal.size > 256) throw new Error('more than 256 colours: ' + f);
  const p = Buffer.alloc(pal.size * 4); [...pal.keys()].forEach((v, i) => p.writeUInt32LE(v, i * 4));
  return `\t["${path.relative(from, f).replace(/\\/g, '/')}"] = {${w}, ${h}, "${p.toString('base64')}", ${pal.size}, "${idx.toString('base64')}"},`;
});
const thumbs = path.join(__dirname, 'thumbs.json');   // (the maps' little pictures: tools/thumbs.js)
if (fs.existsSync(thumbs)) for (const [k, a] of Object.entries(JSON.parse(fs.readFileSync(thumbs, 'utf8')))) rows.push(`\t["maps/${k}"] = {${a[0]}, ${a[1]}, "${a[2]}", ${a[3]}, "${a[4]}"},`);
for (let n = 1; rows.length; n++) {
  let size = 0; const take = [];
  while (rows.length && size + rows[0].length < MAX) { size += rows[0].length; take.push(rows.shift()); }
  fs.writeFileSync(path.join(out, `art_${n}.luau`), ['-- The pictures in assets/player: { width, height, colours, how many, pixels }. (Made by tools/build.js.)', 'return {', ...take, '}', ''].join('\n'));
}
fs.writeFileSync(path.join(__dirname, '..', 'build', 'warnings.txt'), tp.warnings.join('\n'));
console.log(`${order.length} modules, ${(total / 1e6).toFixed(2)} MB of Luau, ${art.length} pictures, ${tp.warnings.length} notes in build/warnings.txt, ${Date.now() - t0} ms`);
