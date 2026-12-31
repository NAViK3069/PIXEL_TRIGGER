// A small PNG reader (8-bit grey, rgb, palette, rgba; not interlaced).
const zlib = require('zlib');
exports.png = (b) => {
  let p = 8, w, h, bits, type, pal, trns; const idat = [];
  while (p < b.length) {
    const n = b.readUInt32BE(p), k = b.toString('latin1', p + 4, p + 8), d = b.subarray(p + 8, p + 8 + n);
    if (k === 'IHDR') { w = d.readUInt32BE(0); h = d.readUInt32BE(4); bits = d[8]; type = d[9]; if (d[12]) throw new Error('interlaced png'); }
    if (k === 'PLTE') pal = d; if (k === 'tRNS') trns = d; if (k === 'IDAT') idat.push(d);
    p += 12 + n;
  }
  const ch = { 0: 1, 2: 3, 3: 1, 4: 2, 6: 4 }[type], raw = zlib.inflateSync(Buffer.concat(idat)), bpp = Math.max(1, (ch * bits) >> 3), stride = Math.ceil((w * ch * bits) / 8);
  const px = Buffer.alloc(stride * h), data = Buffer.alloc(w * h * 4);
  for (let y = 0; y < h; y++) {
    const f = raw[y * (stride + 1)];
    for (let i = 0; i < stride; i++) {
      const a = i >= bpp ? px[y * stride + i - bpp] : 0, u = y ? px[(y - 1) * stride + i] : 0, c = y && i >= bpp ? px[(y - 1) * stride + i - bpp] : 0;
      let v = raw[y * (stride + 1) + 1 + i];
      if (f === 1) v += a; else if (f === 2) v += u; else if (f === 3) v += (a + u) >> 1; else if (f === 4) { const q = a + u - c, pa = Math.abs(q - a), pb = Math.abs(q - u), pc = Math.abs(q - c); v += pa <= pb && pa <= pc ? a : pb <= pc ? u : c; }
      px[y * stride + i] = v;
    }
  }
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const o = (y * w + x) * 4; let r, g, bl, a = 255;
    if (type === 3) { const i = (px[y * stride + ((x * bits) >> 3)] >> (8 - bits - ((x * bits) % 8))) & ((1 << bits) - 1); r = pal[i * 3]; g = pal[i * 3 + 1]; bl = pal[i * 3 + 2]; a = trns && i < trns.length ? trns[i] : 255; }
    else { if (bits !== 8) throw new Error('png depth ' + bits); const i = y * stride + x * ch; if (ch < 3) { r = g = bl = px[i]; if (ch === 2) a = px[i + 1]; } else { r = px[i]; g = px[i + 1]; bl = px[i + 2]; if (ch === 4) a = px[i + 3]; } }
    if (!a) r = g = bl = 0;
    data[o] = r; data[o + 1] = g; data[o + 2] = bl; data[o + 3] = a;
  }
  return { w, h, data };
};
