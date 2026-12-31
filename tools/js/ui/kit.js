// The menus' look, shared by every screen (in place of the original's kit.js, with the same names, so its screens draw
// themselves with this): dark cards in pixels (stepped corners, the little pixel font), light words, one bright blue for what's to be
// pressed. Boxes and words are put on the screen by hostBox and hostText (src/runtime/layers.luau, pixels.luau).
//
// The original's screens ask for words and boxes in their own colours: what's asked for is made to suit what it's on
// (see on, inkOn, fillOn).

import { drawText, textWidth, drawBig, bigWidth } from './font.js';
import { makeCanvas } from '../engine/pixel.js';

export const K = {
  gold: '#ffb84a', goldDim: '#7a5a24', teal: '#4cc4ff', red: '#ff5a72', green: '#3ddc97', blue: '#3b78ff',
  text: '#eef2ff', muted: '#9ba8d0', faint: '#707eac', ink: '#070a16',
  panel: '#131930', panelHi: '#1a2140', edge: '#303c66', row: 'rgba(59, 120, 255, 0.22)', rowAlt: 'rgba(255, 255, 255, 0.035)',
  tile: '#1b2341', on: '#24376f', soft: '#232c4f', hot: '#30407a', night: '#0b1020', pill: 'rgba(10, 14, 30, 0.72)',
};
const SOFT = K.soft, SOFT_HOT = K.hot, NIGHT = K.night;

const parsed = new Map();
function parse(c) {
  let p = parsed.get(c);
  if (p) return p;
  if (c.startsWith('#')) {
    const h = c.length < 6 ? [...c.slice(1)].map((q) => q + q).join('') : c.slice(1);
    p = { r: parseInt(h.slice(0, 2), 16), g: parseInt(h.slice(2, 4), 16), b: parseInt(h.slice(4, 6), 16), a: h.length > 6 ? parseInt(h.slice(6, 8), 16) / 255 : 1 };
  } else {
    const n = c.slice(c.indexOf('(') + 1, c.indexOf(')')).split(',').map((q) => parseFloat(q));
    p = { r: n[0], g: n[1], b: n[2], a: n.length > 3 ? n[3] : 1 };
  }
  p.l = (p.r * 0.299 + p.g * 0.587 + p.b * 0.114) / 255;
  p.s = (Math.max(p.r, p.g, p.b) - Math.min(p.r, p.g, p.b)) / 255;   // how much of a colour it is
  parsed.set(c, p);
  return p;
}
const rgba = (r, g, b, a) => `rgba(${Math.round(r)}, ${Math.round(g)}, ${Math.round(b)}, ${a})`;
const inks = new Map(), fills = new Map();
// words of this colour, on a card or on the game: never too dark to read
function inkOn(c, card) {
  const key = (card ? 'c' : 'g') + c;
  let out = inks.get(key);
  if (out) return out;
  const p = parse(c), least = card ? 0.44 : 0.6, to = card ? 0.6 : 0.68;
  out = c;
  if (p.l < least) {
    if (p.s < 0.32) out = card ? K.muted : '#dfe7fa';
    else { const k = Math.min(1, (to - p.l) / (1 - p.l)); out = rgba(p.r + (255 - p.r) * k, p.g + (255 - p.g) * k, p.b + (255 - p.b) * k, p.a); }
  }
  inks.set(key, out);
  return out;
}
// a box of this colour, on a card or on the game
function fillOn(c, card) {
  const key = (card ? 'c' : 'g') + c;
  let out = fills.get(key);
  if (out) return out;
  const p = parse(c);
  out = c;
  if (p.s < 0.25 && p.l < 0.45) {
    if (card) out = p.a < 0.95 ? rgba(6, 9, 22, p.a * 0.8) : SOFT;
    else if (p.l < 0.3) out = rgba(10, 14, 30, Math.min(0.78, p.a * 0.85));
  }
  fills.set(key, out);
  return out;
}

const GEAR = ['....###....', '.##.###.##.', '.#########.', '..#######..', '####...####', '####...####', '####...####', '..#######..', '.#########.', '.##.###.##.', '....###....'];
let gearIs = null;
export function gearPicture() {
  if (gearIs) return gearIs;
  const [c, g] = makeCanvas(11, 11);
  g.fillStyle = '#eef2ff';
  GEAR.forEach((row, y) => { for (let x = 0; x < 11; x++) if (row[x] === '#') g.fillRect(x, y, 1, 1); });
  return (gearIs = c);
}

export class Kit {
  constructor() {
    this.hits = [];
    this.on = [];
    this.hover = null;
    this.click = null;
  }

  // ---- input (before the frame's drawing): what the mouse is over, what was clicked ----
  pointer(input, dpr) {
    this.click = null;
    if (!input.mouse.active) return;
    const mx = input.mouse.x * dpr, my = input.mouse.y * dpr;
    let h = this.hits.find((q) => mx >= q.x0 && mx < q.x1 && my >= q.y0 && my < q.y1);
    // (slack, on a phone: a tap that just misses a button is for the nearest one - not for something the size of the
    // screen behind it, like a list's "anywhere else closes it")
    const big = (q) => (q.x1 - q.x0) * (q.y1 - q.y0) > this.W * this.H * 0.25;
    if (this.slack && (!h || big(h))) {
      let bd = this.slack;
      for (const q of this.hits) {
        if (big(q)) continue;
        const d = Math.hypot(Math.max(q.x0 - mx, 0, mx - q.x1), Math.max(q.y0 - my, 0, my - q.y1));
        if (d < bd) { bd = d; h = q; }
      }
    }
    const id = h?.id ?? null;
    this.hover = this.touch && !input.mouse.down ? null : id;   // (a finger that's gone isn't over anything)
    if (input.wasPressed('Mouse0')) this.click = id;
  }

  // ---- drawing ----
  // (a phone: touch; room: how much of the screen's width is clear of its notch, with the middle still in the middle;
  // menuU: how big what's opened over a fight is drawn - bigger than the fight's own, for a thumb)
  begin(ctx, u, W, H, touch = false, menuU = u) {
    Object.assign(this, { ctx, u, W, H, touch, menuU, room: W - 2 * hostSafe(0) });
    hostUnit(u);
    this.hits = [];
    this.on = [];
  }
  // f(u), drawn as big as the menus are
  big(f) {
    const was = this.u;
    this.u = this.menuU;
    hostUnit(this.u);
    f(this.u);
    this.u = was;
    hostUnit(was);
  }
  hit(id, x, y, w, h) {
    if (id) this.hits.push({ id, x0: x, y0: y, x1: x + w, y1: y + h });
  }
  // what's at (x, y): a card (true) or the game, or something plain over it (false)
  light(x, y) {
    for (let i = this.on.length - 1; i >= 0; i--) { const s = this.on[i]; if (x >= s.x0 && x < s.x1 && y >= s.y0 && y < s.y1) return s.light; }
    return false;
  }
  surface(x, y, w, h, light) { this.on.push({ x0: x, y0: y, x1: x + w, y1: y + h, light }); }
  // a box in just this colour, its corners round (r), an edge round it (line, lw thick)
  box(x, y, w, h, fill, r = 0, line = null, lw = 0) {
    const ctx = this.ctx;
    r = Math.min(r, w / 2, h / 2);
    if (hostBox(ctx, x, y, w, h, fill, r, line, lw || this.u)) return;
    const put = (bx, by, bw, bh, br, c) => {
      ctx.fillStyle = c;
      const n = Math.floor(br);
      ctx.fillRect(Math.round(bx), Math.round(by + n), Math.round(bw), Math.round(bh - 2 * n));
      for (let j = 0; j < n; j++) {
        const i = br - Math.sqrt(Math.max(0, br * br - (br - j - 0.5) * (br - j - 0.5)));
        ctx.fillRect(Math.round(bx + i), Math.round(by + j), Math.round(bw - 2 * i), 1);
        ctx.fillRect(Math.round(bx + i), Math.round(by + bh - j - 1), Math.round(bw - 2 * i), 1);
      }
    };
    const l = lw || this.u;
    if (line) put(x - l, y - l, w + 2 * l, h + 2 * l, r ? r + l : 0, line);
    if (fill) put(x, y, w, h, r, fill);
  }
  // a box in a colour made to suit what it's on
  rect(x, y, w, h, color) {
    if (!(w > 0 && h > 0)) return;
    const u = this.u, light = this.light(x + w / 2, y + h / 2);
    if (color === K.ink && w > 7 * u && h > 7 * u) return;   // (the original's black edge round things)
    const c = fillOn(color, light), big = w > 40 * u && h > 12 * u;
    this.box(x, y, w, h, c, h >= 7 * u && w >= 7 * u ? 3 * u : 0);
    if (!light && big && parse(c).a > 0.4 && parse(c).l < 0.4) this.surface(x, y, w, h, false);
  }
  // words: as tall as 7 (or 5, small) of u a letter; align left / center / right of x; max: made smaller to go in that
  text(s, x, y, { size = 1, color = K.text, align = 'left', small = false, weight = 0, max = 0, raw = false, edge = undefined } = {}) {
    s = String(s);
    if (this.touch && s.includes('CLICK')) s = s.replace('CLICK', 'TAP');
    const u = this.u;
    let cap = (small ? 4.8 : 7 * size) * u, w = this.wide(s, cap, weight || (small ? 1 : size > 1.4 ? 3 : 2));
    const wt = weight || (small ? 1 : size > 1.4 ? 3 : 2), full = cap;
    // (too wide: smaller, down to what can still be read - and after that, only as much of it as goes in)
    while (max && w > max && cap > 4.2 * u) { cap *= 0.9; w = this.wide(s, cap, wt); }
    while (max && w > max && s.length > 1) { s = s.slice(0, -1); w = this.wide(s, cap, wt); }
    y += (full - cap) / 2;
    const tx = align === 'center' ? x - w / 2 : align === 'right' ? x - w : x, light = this.light(tx + w / 2, y + cap / 2);
    const col = raw ? color : inkOn(color, light);
    if (hostText(this.ctx, s, tx, y, cap, col, 'left', wt, edge ?? (!light && !raw))) return w;
    // (drawn: the original's letters)
    if (small) drawText(this.ctx, s, Math.round(tx), Math.round(y), Math.max(1, Math.round(cap / 5)), col, null);
    else drawBig(this.ctx, s, Math.round(tx), Math.round(y), Math.max(1, Math.round(cap / 7)), col, null);
    return w;
  }
  wide(s, cap, weight) { return hostTextWidth(s, cap, weight) ?? (cap < 6 * this.u ? (textWidth(s, 1) * cap) / 5 : (bigWidth(s, 1) * cap) / 7); }
  width(s, { size = 1, small = false, weight = 0 } = {}) {
    return this.wide(String(s), (small ? 4.8 : 7 * size) * this.u, weight || (small ? 1 : size > 1.4 ? 3 : 2));
  }
  // the game behind: dimmed, evenly
  shade(alpha = 0.72) {
    this.box(0, 0, this.W, this.H, rgba(4, 6, 16, Math.min(0.66, alpha * 0.9)));
    this.surface(0, 0, this.W, this.H, false);
  }
  hazard() {}
  // a card: its title along the top (a note at its right). Returns where its contents start.
  panel(x, y, w, h, { title = '', note = '', accent = K.blue, noteColor = K.muted, keep = 0 } = {}) {
    const u = this.u;
    this.box(x, y + 2 * u, w, h, 'rgba(0, 0, 0, 0.35)', 8 * u);
    this.box(x, y, w, h, K.panel, 8 * u, K.edge, u);
    this.surface(x, y, w, h, true);
    if (!title) return y + 6 * u;
    const a = accent === K.gold ? K.blue : accent;
    // (up at the top of a phone's screen: clear of Roblox's own buttons, which are over its corner; keep: room for what
    // goes at the right of it)
    const tx = this.touch && y < 24 * u ? Math.max(x + 8 * u, Math.min(hostInset() + 5 * u, x + w * 0.5)) : x + 8 * u;
    this.box(tx, y + 6 * u, 3 * u, 8 * u, a, 1.5 * u);
    const tw = this.text(title, tx + 7 * u, y + 6.5 * u, { color: K.text, weight: 3, max: keep ? x + w - tx - 12 * u - keep : 0 });
    if (note) this.text(note, x + w - 8 * u, y + 7.6 * u, { small: true, color: noteColor, align: 'right', max: x + w - tx - tw - 22 * u - keep });
    return y + 20 * u;
  }
  // a button: primary (blue), normal, danger; hover lights it; disabled greys it and it can't be clicked
  button(id, x, y, w, h, label, { kind = 'normal', disabled = false, selected = false, size = 1, sub = '', small = false, img = null } = {}) {
    const u = this.u, hot = !disabled && this.hover === id, r = Math.min(5 * u, h * 0.36), prim = kind === 'primary' && !disabled;
    const fill = disabled ? '#1d2542' : prim ? (hot ? '#5a90ff' : K.blue) : kind === 'danger' ? (hot ? '#6b2b43' : '#472038') : hot || selected ? SOFT_HOT : this.light(x + w / 2, y + h / 2) ? SOFT : K.tile;
    if (h > 11 * u) this.box(x, y + u, w, h, prim ? '#2450b8' : 'rgba(5, 8, 20, 0.7)', r);   // (a little thickness)
    this.box(x, y, w, h, fill, r, selected && !prim ? K.blue : null, u);
    this.surface(x, y, w, h, !prim);
    const col = disabled ? K.faint : prim ? '#ffffff' : kind === 'danger' ? '#ff93a4' : hot || selected ? '#ffffff' : K.text;
    const iw = img ? h - 4 * u : 0, th = (small ? 4.8 : 7 * size) * u, ty = sub ? y + (h - th - 8 * u) / 2 : y + (h - th) / 2;
    if (img) this.icon(img, x + 3 * u, y + 2 * u, h - 4 * u);
    this.text(label, x + w / 2 + iw / 2, ty, { size, color: col, align: 'center', small, max: w - 6 * u - iw, raw: true, edge: false });
    if (sub) this.text(sub, x + w / 2, ty + th + 3 * u, { small: true, color: prim ? '#dfe9ff' : disabled ? K.faint : K.muted, align: 'center', max: w - 8 * u, raw: true, edge: false });
    if (!disabled) this.hit(id, x, y, w, h);
  }
  // the settings: a gear (Roblox keeps ESC for itself)
  gear(id, x, y, s) {
    const u = this.u, hot = this.hover === id, r = 5 * u;
    this.box(x, y + u, s, s, 'rgba(5, 8, 20, 0.7)', r);
    this.box(x, y, s, s, hot ? K.blue : K.tile, r, K.edge, u);
    this.surface(x, y, s, s, true);
    const g = gearPicture(), d = s * 0.62;
    this.ctx.drawImage(g, x + (s - d) / 2, y + (s - d) / 2, d, d);
    this.hit(id, x, y, s, s);
  }
  // an arrow in a little button
  arrow(x, y, s, dir, hot) {
    this.box(x, y, s, s, hot ? K.blue : SOFT_HOT, s * 0.3);
    this.text(dir < 0 ? '<' : '>', x + s / 2, y + s / 2 - s * 0.3, { size: (s * 0.6) / (7 * this.u), color: hot ? '#ffffff' : '#8fb0ff', align: 'center', raw: true, edge: false, weight: 3 });
  }
  // a setting: its name at the left, its value at the right between arrows (clickable when it can be changed)
  stepper(id, x, y, w, h, label, value, { enabled = true, selected = false } = {}) {
    const u = this.u, lo = this.hover === `${id}:-1`, hi = this.hover === `${id}:1`, hot = enabled && (selected || lo || hi);
    this.box(x, y, w, h, hot ? SOFT_HOT : K.tile, Math.min(4 * u, h * 0.35));
    const ty = y + (h - 7 * u) / 2, s = Math.min(h - 2 * u, (this.touch ? 14 : 9) * u);
    const lw = this.text(label, x + 5 * u, ty + u, { small: true, color: K.muted, weight: 2 });
    const right = x + w - 3 * u - (enabled ? s + 3 * u : 0), vw = this.text(value, right, ty + 0.6 * u, { size: 0.85, color: K.text, align: 'right', max: w - lw - 18 * u - (enabled ? 2 * s : 0) });
    if (!enabled) return;
    this.arrow(right + 3 * u, y + (h - s) / 2, s, 1, hi);
    this.arrow(right - vw - s - 3 * u, y + (h - s) / 2, s, -1, lo);
    this.hit(`${id}:-1`, x, y, w / 2, h);
    this.hit(`${id}:1`, x + w / 2, y, w / 2, h);
  }
  // a setting picked from a list: its name at the left, the value at the right; a click on it opens the list (see choices)
  select(id, x, y, w, h, label, value, { enabled = true, img = null } = {}) {
    const u = this.u, hot = enabled && this.hover === id;
    this.box(x, y, w, h, hot ? SOFT_HOT : K.tile, Math.min(4 * u, h * 0.35));
    this.surface(x, y, w, h, true);
    const ty = y + (h - 7 * u) / 2, lw = this.text(label, x + 5 * u, ty + u, { small: true, color: K.muted, weight: 2 });
    let right = x + w - 5 * u;
    if (enabled) {
      for (let i = 0; i < 3; i++) this.box(right - 5 * u + i * u, ty + 2.5 * u + i * u, (5 - i * 2) * u, u, '#8fb0ff');
      right -= 9 * u;
    }
    const vw = this.text(value, right, ty + 0.6 * u, { size: 0.85, color: enabled ? K.text : K.muted, align: 'right', max: w - lw - (img ? 34 : 22) * u });
    if (img) this.pic(img, right - vw - 3 * u - (h - 2 * u), y + u, h - 2 * u);
    if (enabled) this.hit(id, x, y, w, h);
  }
  // a box to type in
  field(id, x, y, w, h, value, editing) {
    const u = this.u, hot = editing || this.hover === id;
    this.box(x, y, w, h, editing ? K.night : hot ? SOFT_HOT : SOFT, Math.min(5 * u, h * 0.36), editing ? K.blue : K.edge, u);
    this.surface(x, y, w, h, true);
    const caret = editing && Math.floor(performance.now() / 400) % 2 ? '|' : '';
    this.text(value + caret, x + 6 * u, y + (h - 7 * u) / 2, { color: K.text, max: w - 12 * u });
    this.hit(id, x, y, w, h);
  }
  // a picture (a canvas) scaled up by whole pixels to fit a box `size` across, centred in it
  icon(img, x, y, size) { this.fit(img, x, y, size, size); }
  // (in w by h: whole pixels if it'll go up, shrunk if not)
  fit(img, x, y, w, h, alpha = 1) {
    const res = img.res ?? 1, iw = img.width / res, ih = img.height / res, f = Math.min(w / iw, h / ih), sc = f >= 1 ? Math.floor(f) : f;
    this.ctx.globalAlpha = alpha;
    this.ctx.drawImage(img, Math.round(x + (w - iw * sc) / 2), Math.round(y + (h - ih * sc) / 2), Math.round(iw * sc), Math.round(ih * sc));
    this.ctx.globalAlpha = 1;
  }
  // a picture on a dark tile of its own (the pictures were made to be seen on dark), edged in its colour
  pic(img, x, y, size, color = null, dim = false) {
    const u = this.u;
    this.box(x, y, size, size, NIGHT, Math.min(5 * u, size * 0.24), color, u);
    if (img) this.fit(img, x + 0.08 * size, y + 0.08 * size, size * 0.84, size * 0.84, dim ? 0.35 : 1);
    else this.text('?', x + size / 2, y + size * 0.28, { size: (size * 0.44) / (7 * u), color: color ?? '#c3cfec', align: 'center', raw: true, edge: false });
  }
  // words split into lines no wider than w (the small letters)
  wrap(s, w) {
    const out = [];
    let line = '';
    for (const word of String(s).split(' ')) {
      const t = line ? `${line} ${word}` : word;
      if (line && this.width(t, { small: true }) > w) { out.push(line); line = word; } else line = t;
    }
    if (line) out.push(line);
    return out;
  }
  // (a list's rows too many for the screen: as many as fit, from `top` - a bar down the right showing where in it you
  // are; a click on the bar above the handle or below it scrolls a row. Ids `${id}:up`, `${id}:down`.)
  scrollbar(id, x, y, h, top, rows, all) {
    const u = this.u;
    if (all <= rows) return;
    this.box(x, y, 3 * u, h, SOFT, 1.5 * u);
    const th = Math.max(8 * u, (h * rows) / all), ty = y + ((h - th) * top) / Math.max(1, all - rows);
    this.box(x, ty, 3 * u, th, '#4f66ad', 1.5 * u);
    this.hit(`${id}:up`, x - 3 * u, y, 9 * u, ty - y);
    this.hit(`${id}:down`, x - 3 * u, ty + th, 9 * u, y + h - ty - th);
  }
  // how many rows of a list fit, and from which to show them: `top` asked for (or, not asked, the picked one in the
  // middle), kept in range
  static rowsIn(all, fit, top, sel, cols) {
    const rows = Math.max(1, Math.min(all, fit));
    const want = top ?? Math.floor(Math.max(0, sel) / cols) - Math.floor(rows / 2);
    return { rows, top: Math.max(0, Math.min(all - rows, want)) };
  }
  // (a phone: what shuts a list, at its corner)
  shut(id, px, py, pw) { if (this.touch) this.button(id, px + pw - 30 * this.u, py + this.u, 28 * this.u, 19 * this.u, 'X', { kind: 'danger' }); }
  // a card to pick: lit when it's the one picked, or under the mouse
  card(x, y, w, h, on, hot, bad = false) {
    const u = this.u;
    this.box(x, y, w, h, bad ? '#40203a' : on ? K.on : hot ? SOFT_HOT : K.tile, 5 * u, on ? K.blue : bad ? '#a8405c' : null, u);
    this.surface(x, y, w, h, true);
  }
  // A list to pick from, over everything else (a dropdown made big): a card for each choice
  // - its picture, its name, a line or two about it, a note at its corner - the one picked now lit.
  // Only these can be clicked while it's up: `${id}:<n>`, or `${id}:close` outside it. More than the screen
  // holds: as many rows as fit, from `top` (scrolled: the wheel, a drag, the bar). Gives back { cols, rows, top, all }.
  choices(id, title, items, current, sel = -1, top = undefined) {
    const { u, W, H } = this;
    this.shade(0.6);
    this.hits = [];
    const room = this.room, cols = room >= (this.touch ? 380 : 440) * u ? 3 : 2, gap = 5 * u, ch = 34 * u;
    const cw = Math.min(150 * u, Math.floor((room - 28 * u - gap * (cols - 1)) / cols)), all = Math.ceil(items.length / cols);
    const view = Kit.rowsIn(all, Math.floor((H - 12 * u - 30 * u + gap) / (ch + gap)), top, sel, cols), rows = view.rows;
    const pw = cols * cw + (cols - 1) * gap + 16 * u, ph = 26 * u + rows * (ch + gap) + 2 * u;
    const px = Math.round(W / 2 - pw / 2), py = Math.max(6 * u, Math.round(H / 2 - ph / 2));
    const y0 = this.panel(px, py, pw, ph, { title });
    this.shut(`${id}:close`, px, py, pw);
    const cards = [];
    items.forEach((it, i) => {
      const r = Math.floor(i / cols) - view.top;
      if (r < 0 || r >= rows) return;
      const x = px + 8 * u + (i % cols) * (cw + gap), y = y0 + r * (ch + gap), hid = `${id}:${i}`;
      const on = it.key === current, hot = this.hover === hid || sel === i;
      this.card(x, y, cw, ch, on, hot);
      this.pic(it.img, x + 4 * u, y + 5 * u, 24 * u, it.color ?? null, !!it.lock);
      const nw = it.note ? this.text(it.note, x + cw - 5 * u, y + 5 * u, { small: true, color: K.faint, align: 'right' }) : 0;
      this.text(it.label, x + 32 * u, y + 4 * u, { color: on ? '#a9c3ff' : K.text, max: cw - 40 * u - nw, size: 0.9 });
      this.wrap(it.lock ? 'IN THE SKILL SHOP' : it.desc ?? '', cw - 37 * u).slice(0, 3).forEach((l, j) => this.text(l, x + 32 * u, y + 13 * u + j * 6.6 * u, { small: true, color: it.lock ? K.gold : K.muted }));
      cards.push([hid, x, y, cw, ch]);
    });
    this.scrollbar(id, px + pw - 5 * u, y0, rows * (ch + gap) - gap, view.top, rows, all);
    for (const c of cards) this.hit(...c);
    this.hit(`${id}:none`, px, py, pw, ph);   // (the panel itself, between the cards: nothing)
    this.hit(`${id}:close`, 0, 0, W, H);   // (after the cards: the first hit under the mouse is the one that counts)
    return { cols, rows, top: view.top, all };
  }
  // A list to ban things in: a small card for each (its picture, its name), the banned ones in red. A click bans one or
  // lets it back - the list stays open - with ALLOW ALL, BAN ALL and DONE under it. items: { label, img, color, off }.
  toggles(id, title, items, sel = -1, top = undefined) {
    const { u, W, H } = this;
    this.shade(0.6);
    this.hits = [];
    const room = this.room, foot = this.touch ? 20 * u : 14 * u, gap = 3 * u, ch = 20 * u, cols = Math.max(2, Math.min(6, Math.floor((room - 28 * u + gap) / (90 * u + gap))));
    const cw = Math.min(104 * u, Math.floor((room - 28 * u - gap * (cols - 1)) / cols)), all = Math.ceil(items.length / cols);
    const view = Kit.rowsIn(all, Math.floor((H - 12 * u - 38 * u - foot + gap) / (ch + gap)), top, sel, cols), rows = view.rows;
    const pw = cols * cw + (cols - 1) * gap + 16 * u, ph = 26 * u + rows * (ch + gap) + 12 * u + foot;
    const px = Math.round(W / 2 - pw / 2), py = Math.max(6 * u, Math.round(H / 2 - ph / 2)), n = items.filter((it) => it.off).length;
    const y0 = this.panel(px, py, pw, ph, { title, note: n ? `${n} BANNED` : 'CLICK ONE TO BAN IT', noteColor: n ? K.red : K.muted });
    const cards = [];
    items.forEach((it, i) => {
      const r = Math.floor(i / cols) - view.top;
      if (r < 0 || r >= rows) return;
      const x = px + 8 * u + (i % cols) * (cw + gap), y = y0 + r * (ch + gap), hid = `${id}:${i}`;
      const off = !!it.off, hot = this.hover === hid || sel === i;
      this.card(x, y, cw, ch, false, hot, off);
      const bw = 38 * u, bh = ch - 4 * u;
      this.box(x + 2 * u, y + 2 * u, bw, bh, NIGHT, 4 * u);
      if (it.img) this.fit(it.img, x + 4 * u, y + 3 * u, bw - 4 * u, bh - 2 * u, off ? 0.3 : 1);
      this.text(it.label, x + 43 * u, y + 5 * u, { small: true, weight: 2, color: off ? K.red : K.text, max: cw - 46 * u });
      this.text(off ? 'BANNED' : 'ALLOWED', x + 43 * u, y + 11.5 * u, { small: true, color: off ? K.red : K.faint });
      cards.push([hid, x, y, cw, ch]);
    });
    const by = y0 + rows * (ch + gap) + 4 * u, bw = 70 * u;
    this.button(`${id}:clear`, px + 8 * u, by, bw, foot, 'ALLOW ALL', { disabled: !n });
    this.button(`${id}:all`, px + 14 * u + bw, by, bw, foot, 'BAN ALL', { kind: 'danger', disabled: n === items.length });
    this.button(`${id}:done`, px + pw - 8 * u - bw, by, bw, foot, 'DONE', { kind: 'primary' });
    this.scrollbar(id, px + pw - 5 * u, y0, rows * (ch + gap) - gap, view.top, rows, all);
    for (const c of cards) this.hit(...c);
    this.hit(`${id}:none`, px, py, pw, ph);   // (the panel itself: nothing)
    this.hit(`${id}:done`, 0, 0, W, H);       // (outside it: done)
    return { cols, rows, top: view.top, all };
  }
  // The same, for the maps: a card for each with a picture of it (it.thumb, a canvas, when it's ready), its name and a
  // line about it, as many across as fit the screen. Gives back how many across, for the arrow keys.
  // (a phone: three across, scrolled, and it gives back { cols, rows, top, all }.)
  mapChoices(id, title, items, current, sel = -1, top = undefined) {
    const { u, W, H, ctx } = this;
    this.shade(0.6);
    this.hits = [];
    // (as many across as make the pictures biggest, on this shape of screen)
    const gap = 5 * u, TEXT = 24 * u;
    let best = null;
    for (let n = 2; n <= 6; n++) {
      const r = Math.ceil(items.length / n), w = Math.min(180 * u, Math.floor((W - 28 * u - gap * (n - 1)) / n)), h = Math.min(Math.round(w / 2.3) + TEXT, Math.floor((H - 42 * u) / r) - gap);
      const size = Math.min(w - 4 * u, (h - TEXT) * 2.6);
      if (!best || size > best.size) best = { cols: n, rows: r, cw: w, ch: h, size };
    }
    let view = null;
    if (this.touch) {
      const w = Math.min(150 * u, Math.floor((this.room - 28 * u - gap * 2) / 3)), h = Math.round(w / 2.3) + TEXT, all = Math.ceil(items.length / 3);
      view = Kit.rowsIn(all, Math.floor((H - 34 * u + gap) / (h + gap)), top, sel, 3);
      best = { cols: 3, rows: view.rows, cw: w, ch: h };
    }
    const { cols, rows, cw, ch } = best;
    const pw = cols * cw + (cols - 1) * gap + 16 * u, ph = 26 * u + rows * (ch + gap) + 2 * u;
    const px = Math.round(W / 2 - pw / 2), py = Math.max(6 * u, Math.round(H / 2 - ph / 2));
    const y0 = this.panel(px, py, pw, ph, { title });
    this.shut(`${id}:close`, px, py, pw);
    const cards = [];
    items.forEach((it, i) => {
      const r = Math.floor(i / cols) - (view ? view.top : 0);
      if (r < 0 || r >= rows) return;
      const x = px + 8 * u + (i % cols) * (cw + gap), y = y0 + r * (ch + gap), hid = `${id}:${i}`;
      const on = it.key === current, hot = this.hover === hid || sel === i, tw = cw - 6 * u, th = ch - TEXT;
      this.card(x, y, cw, ch, on, hot);
      // the picture: the whole map, as big as it goes in its box
      this.box(x + 3 * u, y + 3 * u, tw, th, NIGHT, 3 * u);
      if (it.thumb) {
        const sc = Math.min(tw / it.thumb.width, th / it.thumb.height), dw = Math.round(it.thumb.width * sc), dh = Math.round(it.thumb.height * sc);
        const smooth = ctx.imageSmoothingEnabled;
        ctx.imageSmoothingEnabled = true;
        ctx.drawImage(it.thumb, Math.round(x + 3 * u + (tw - dw) / 2), Math.round(y + 3 * u + (th - dh) / 2), dw, dh);
        ctx.imageSmoothingEnabled = smooth;
      } else if (it.key === 'random') this.text('?', x + cw / 2, y + 3 * u + (th - 14 * u) / 2, { size: 2, color: '#ffffff', align: 'center', raw: true, edge: false });
      this.text(it.label, x + 4 * u, y + th + 5.5 * u, { color: on ? '#a9c3ff' : K.text, size: 0.8, max: cw - 8 * u });
      this.text(this.wrap(it.desc ?? '', cw - 8 * u)[0] ?? '', x + 4 * u, y + th + 14 * u, { small: true, color: K.muted });
      cards.push([hid, x, y, cw, ch]);
    });
    if (view) this.scrollbar(id, px + pw - 5 * u, y0, rows * (ch + gap) - gap, view.top, rows, view.all);
    for (const c of cards) this.hit(...c);
    if (view) this.hit(`${id}:none`, px, py, pw, ph);
    this.hit(`${id}:close`, 0, 0, W, H);
    return { cols, rows, top: view ? view.top : 0, all: view ? view.all : rows };
  }
  // the keys, at the bottom of the screen (a phone has none)
  hints(s) {
    const { u, W, H } = this;
    if (this.slack) return;
    this.text(s, W / 2, H - 8 * u, { small: true, color: K.faint, align: 'center', max: W - 12 * u });
  }
  // a message, in a pill above the hints
  toast(s, color = K.red) {
    const { u, W, H } = this, w = Math.min(W - 12 * u, this.width(s) + 24 * u), x = W / 2 - w / 2, y = H - 32 * u;
    this.box(x, y, w, 16 * u, 'rgba(10, 14, 30, 0.94)', 8 * u);
    this.surface(x, y, w, 16 * u, false);
    this.box(x + 6 * u, y + 6 * u, 4 * u, 4 * u, color, 2 * u);
    this.text(s, W / 2 + 4 * u, y + 4.5 * u, { color: '#ffffff', align: 'center', max: w - 22 * u, edge: false });
  }
}
