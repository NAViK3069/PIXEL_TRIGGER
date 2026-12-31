// node tests/run.js <name>... : runs tests/<name>.luau (at the same time), saves the pictures they print to build/shots
const { spawn } = require('child_process'), fs = require('fs'), path = require('path'), zlib = require('zlib');
const luau = process.env.LUAU || 'E:/Anime_Mythoria/.tools/luau/luau.exe';
const args = process.argv.slice(2), flags = args.filter((a) => a.startsWith('--')), names = args.filter((a) => !a.startsWith('--'));
const out = path.join(__dirname, '..', 'build', process.env.SHOTS || 'shots'); fs.mkdirSync(out, { recursive: true });
const crcT = [...Array(256)].map((_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1; return n >>> 0; });
const crc = (b) => { let c = ~0; for (const x of b) c = crcT[(c ^ x) & 255] ^ (c >>> 8); return ~c >>> 0; };
const chunk = (t, d) => { const h = Buffer.alloc(8); h.writeUInt32BE(d.length); h.write(t, 4); const c = Buffer.alloc(4); c.writeUInt32BE(crc(Buffer.concat([h.subarray(4), d]))); return Buffer.concat([h, d, c]); };
const png = (w, h, px, k = 1) => { const W = w * k, H = h * k, raw = Buffer.alloc((W * 4 + 1) * H); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) px.copy(raw, y * (W * 4 + 1) + 1 + x * 4, (((y / k) | 0) * w + ((x / k) | 0)) * 4, (((y / k) | 0) * w + ((x / k) | 0)) * 4 + 4); const ih = Buffer.alloc(13); ih.writeUInt32BE(W); ih.writeUInt32BE(H, 4); ih[8] = 8; ih[9] = 6; return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ih), chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]); };
let bad = 0;
Promise.all(names.map((nm) => new Promise((done) => {
  const [file, ...a] = nm.split(':');
  const p = spawn(luau, ['-O2', ...flags, path.join(__dirname, file + '.luau'), ...(a.length ? ['-a', ...a] : [])]);
  let s = '', e = ''; const t0 = Date.now();
  const kill = setTimeout(() => { s += '\nTIMED OUT\n'; p.kill(); }, Number(process.env.LIMIT || 90) * 1000);
  p.stdout.on('data', (d) => (s += d)); p.stderr.on('data', (d) => (e += d));
  p.on('close', (code) => {
    clearTimeout(kill);
    s += '\n' + e;
    s = s.replace(/^@@IMG (\S+) (\d+) (\d+) (\S+)\r?$/gm, (_, n, w, h, b) => { const raw = Buffer.from(b, 'base64'), px = Buffer.alloc(w * h * 4, 255); raw.copy(px); const f = path.join(out, n + '.png'); fs.writeFileSync(f, png(+w, +h, px, w > 700 ? 1 : 2)); return 'picture: ' + f; });
    console.log(`=== ${nm} (${((Date.now() - t0) / 1000).toFixed(1)} s, exit ${code})\n` + s.trim().slice(0, 9000)); if (code) bad++; done();
  });
}))).then(() => process.exit(bad ? 1 : 0));
