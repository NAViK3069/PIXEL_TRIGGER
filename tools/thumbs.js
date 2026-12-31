// The maps' little pictures (for the list of maps), made here once: drawing them when the list's opened holds the game up.
// To be run again when a map changes, then build.js.   node tools/thumbs.js
const { spawnSync } = require('child_process'), fs = require('fs'), path = require('path');
const luau = process.env.LUAU || 'E:/Anime_Mythoria/.tools/luau/luau.exe', root = path.join(__dirname, '..'), got = {};
for (let part = 1; part <= 4; part++) {
  const s = spawnSync(luau, ['-O2', '--codegen', path.join(root, 'tests/thumbs.luau'), '-a', String(part)], { maxBuffer: 1 << 28 }).stdout.toString();
  if (!/errors: 0/.test(s)) throw new Error(s.replace(/^@@.*$/gm, '').slice(0, 2000));
  for (const [, key, w, h, b] of s.matchAll(/^@@IMG map_(\S+) (\d+) (\d+) (\S+)\r?$/gm)) {
    const n = w * h, raw = Buffer.from(b, 'base64'), px = Buffer.alloc(n * 4, 255), many = new Map(); raw.copy(px);
    // (no more than 256 colours: the ones there's most of, everything else the nearest of those)
    const at = [...Array(n)].map((_, i) => ((px[i * 4] >> 2) << 12) | ((px[i * 4 + 1] >> 2) << 6) | (px[i * 4 + 2] >> 2));
    for (const c of at) many.set(c, (many.get(c) ?? 0) + 1);
    const pal = [...many].sort((a, b) => b[1] - a[1]).slice(0, 256).map((q) => q[0]), rgb = (c) => [c >> 12, (c >> 6) & 63, c & 63], near = new Map(pal.map((c, i) => [c, i]));
    const idx = Buffer.from(at.map((c) => {
      if (near.has(c)) return near.get(c);
      const [r, g, b] = rgb(c); let best = 0, d = 1e9;
      pal.forEach((p, i) => { const [x, y, z] = rgb(p), q = (x - r) ** 2 * 2 + (y - g) ** 2 * 4 + (z - b) ** 2; if (q < d) { d = q; best = i; } });
      near.set(c, best); return best;
    }));
    const p = Buffer.alloc(pal.length * 4, 255); pal.forEach((c, i) => rgb(c).forEach((v, j) => { p[i * 4 + j] = Math.round((v * 255) / 63); }));
    got[key] = [+w, +h, p.toString('base64'), pal.length, idx.toString('base64')];
  }
}
fs.writeFileSync(path.join(__dirname, 'thumbs.json'), JSON.stringify(got, null, 1));
console.log(Object.keys(got).length + ' maps: ' + Object.keys(got).join(' '));
