// Every effect there is, made here once and packed into src/effects, to come with the game: nothing's drawn when it's
// played (see flips.luau). To be run again when an effect's drawing changes, or tools/books.js finds more.   node tools/pack.js
//   a skill's effects: u32 how many, then for each u8 its name's length, its name, u32 where it starts, u32 how long it
//   is packed; then each, by zstd. All of that as base64, in pieces a StringValue can hold.
const { spawn } = require('child_process'), fs = require('fs'), path = require('path'), z = require('zlib'), os = require('os');
const luau = process.env.LUAU || 'E:/Anime_Mythoria/.tools/luau/luau.exe';
const root = path.join(__dirname, '..'), out = path.join(root, 'src', 'effects'), parts = 48;
const src = fs.readFileSync(path.join(root, 'src/runtime/flipbooks.luau'), 'utf8');
const names = (s) => [...s.matchAll(/"([^"]+)"/g)].map((m) => m[1]);
const lists = { common: names(src.match(/common = \{(.*)\}/)[1]) };
for (const m of src.matchAll(/^\t\t(\w+) = \{(.*)\}/gm)) lists[m[1]] = names(m[2]);
const got = {}; let bad = 0, raw = 0, next = 1;
const o = { params: { [z.constants.ZSTD_c_compressionLevel]: 19 } };
const one = () => {
  const i = next++;
  if (i > parts) return Promise.resolve();
  return new Promise((done) => {
    const p = spawn(luau, ['-O2', '--codegen', path.join(root, 'tests/pack.luau'), '-a', String(i), String(parts)]);
    const l = [];
    p.stdout.on('data', (d) => l.push(d)); p.stderr.on('data', (d) => l.push(d));
    p.on('close', () => {
      const s = Buffer.concat(l).toString('latin1');
      if (!/errors: 0/.test(s)) { bad++; console.log('part', i, s.split('\n').filter((x) => !x.startsWith('@@')).join('\n').slice(0, 1500)); }
      let at = 0;
      while ((at = s.indexOf('@@P ', at)) >= 0) {
        const e = s.indexOf('\n', at), a = s.indexOf(' ', at + 4), b = s.indexOf(' ', a + 1), n = +s.slice(a + 1, b);
        raw += n;
        got[s.slice(at + 4, a)] = z.zstdCompressSync(Buffer.from(s.slice(b + 1, e).trim(), 'base64').subarray(0, n), o);
        at = e;
      }
      done(one());
    });
  });
};
Promise.all(Array.from({ length: Math.max(2, Math.min(8, os.cpus().length - 3)) }, one)).then(() => {
  if (bad) { console.log('not packed'); process.exit(1); }
  fs.rmSync(out, { recursive: true, force: true });
  fs.mkdirSync(out, { recursive: true });
  const seen = new Set(); let total = 0, files = 0;
  for (const s in lists) {
    const keys = lists[s].filter((k) => !seen.has(k) && got[k]);
    keys.forEach((k) => seen.add(k));
    let head = 4;
    for (const k of keys) head += 9 + k.length;
    const h = Buffer.alloc(head); let at = h.writeUInt32LE(keys.length, 0), from = head;
    for (const k of keys) { at = h.writeUInt8(k.length, at); at += h.write(k, at, 'latin1'); at = h.writeUInt32LE(from, at); at = h.writeUInt32LE(got[k].length, at); from += got[k].length; }
    const t = Buffer.concat([h, ...keys.map((k) => got[k])]).toString('base64');
    total += t.length;
    for (let i = 0, n = 1; i < t.length; i += 180000, n++, files++) fs.writeFileSync(path.join(out, `${s}-${n}.txt`), t.slice(i, i + 180000));
  }
  const all = new Set(Object.values(lists).flat());
  console.log(`${seen.size} effects of ${all.size}, ${(raw / 1e6).toFixed(1)} MB packed into ${(total / 1e6).toFixed(2)} MB, ${files} files`);
});
