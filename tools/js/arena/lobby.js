// The lobby: a square at night everyone in the server comes in to, to walk about in, wait for a room, dress up, buy skills.
// Where the original had its main menu. The others are the other players in this server (hostHere: src/runtime/here.luau),
// the money's the server's (hostWallet). main.js calls in here through what initLobby's given, as it does online.js.

import { Level, T, PLAT, SOLID, THEMES } from './level.js';
import { makeCanvas, rect } from '../engine/pixel.js';
import { drawBig, drawText, bigWidth, textWidth } from '../ui/font.js';
import { K } from '../ui/kit.js';

THEMES.lobby = { ambient: '#eceeff', back: 'sky', sky: ['#070a1c', '#141a42', '#3a2a5e'], solid: ['#1c2342', '#171d38', '#5f74b8', '#5f74b8', '#232b50'], plat: ['#6d82c6', '#333f70', '#1f2748'] };

const FLOOR = 20;   // the row whose top everyone walks on
// what there is to walk up to: x0..x1 px; go: what it opens (see openStation)
export const STATIONS = [
  { go: 'training', name: 'TRAINING', does: 'TRY EVERY GUN AND SKILL', x0: 40, x1: 136, c: '#12b886', c2: '#0c9a70' },
  { go: 'closet', name: 'WARDROBE', does: 'CHANGE YOUR LOOK', x0: 216, x1: 328, c: '#f06595', c2: '#d6487a' },
  { go: 'rooms', name: 'FIND A ROOM', does: 'PLAY WITH OTHERS', x0: 464, x1: 624, c: '#3b78ff', c2: '#2a5bd0' },
  { go: 'shop', name: 'SKILL SHOP', does: 'BUY NEW SKILLS', x0: 760, x1: 872, c: '#ff9f1c', c2: '#e07f00' },
  { go: 'bots', name: 'VS BOTS', does: 'A MATCH OF YOUR OWN', x0: 952, x1: 1048, c: '#845ef7', c2: '#6741d9' },
  { go: 'clan', name: 'CLANS', does: 'MAKE OR JOIN A CLAN', x0: 1128, x1: 1232, c: '#ff5a6e', c2: '#d23a50' },
];

const MAP = {
  name: 'LOBBY', w: 80, h: 24, theme: 'lobby', pad: 0,
  build(L) {
    L.fill(0, FLOOR, L.w - 1, L.h - 1, SOLID);
    for (const [y, a, b] of [[17, 10, 12], [14, 9, 11], [11, 13, 20], [17, 22, 24], [14, 25, 27], [8, 29, 38], [14, 40, 42], [17, 43, 45], [11, 47, 55], [17, 56, 58], [14, 57, 59], [8, 60, 64], [8, 4, 8], [14, 66, 68], [11, 71, 76]]) L.row(y, a, b, PLAT);
    L.pad(28, FLOOR); L.pad(40, FLOOR);
    L.spawn(31, FLOOR); L.spawn(33, FLOOR); L.spawn(35, FLOOR); L.spawn(37, FLOOR); L.spawn(29, FLOOR); L.spawn(39, FLOOR);
  },
};

const hash = (i, s = 0) => { const v = Math.sin(i * 127.1 + s * 311.7) * 43758.5453; return v - Math.floor(v); };

export class LobbyLevel extends Level {
  constructor() { super(MAP); }
  drawPad(g, cx, cy) {
    const x = cx * T, y = cy * T + T;
    rect(g, '#2a5bd0', x, y - 3, T, 3);
    rect(g, '#5a90ff', x + 1, y - 4, T - 2, 2);
    for (const dy of [8, 12]) for (let i = 0; i < 4; i++) { rect(g, '#3b78ff', x + 7 - i, y - dy + i, 1, 1); rect(g, '#3b78ff', x + 8 + i, y - dy + i, 1, 1); }
  }
  render() {
    const PW = this.w * T, PH = this.h * T, F = FLOOR * T, [c, g] = makeCanvas(PW, PH);
    // the night sky, stars and a moon, a town far off with its lights on, hills and trees nearer
    const sky = g.createLinearGradient(0, 0, 0, F);
    sky.addColorStop(0, '#070a1c'); sky.addColorStop(0.55, '#141a42'); sky.addColorStop(1, '#40306b');
    g.fillStyle = sky;
    g.fillRect(0, 0, PW, F);
    for (let i = 0; i < 260; i++) {
      const x = Math.floor(hash(i, 11) * PW), y = Math.floor(hash(i, 12) ** 1.4 * F * 0.72), b = hash(i, 13);
      rect(g, `rgba(${b < 0.2 ? '180, 200, 255' : b < 0.3 ? '255, 220, 190' : '255, 255, 255'}, ${(0.25 + hash(i, 14) * 0.65).toFixed(2)})`, x, y, 1, 1);
      if (b > 0.94) { rect(g, 'rgba(200, 215, 255, 0.35)', x - 1, y, 3, 1); rect(g, 'rgba(200, 215, 255, 0.35)', x, y - 1, 1, 3); rect(g, '#ffffff', x, y, 1, 1); }
    }
    const disc = (cx, cy, r, col) => { for (let j = -r; j < r; j++) { const q = Math.round(Math.sqrt(r * r - (j + 0.5) * (j + 0.5))); rect(g, col, cx - q, cy + j, q * 2, 1); } };
    for (const [r, a] of [[46, 0.04], [36, 0.05], [27, 0.07]]) disc(742, 64, r, `rgba(190, 205, 255, ${a})`);
    disc(742, 64, 18, '#e6ebff');
    for (const [dx, dy, r] of [[-6, -5, 4], [5, 3, 5], [-4, 8, 3], [8, -8, 2]]) disc(742 + dx, 64 + dy, r, '#c3cdf2');
    for (let i = 0; i < 9; i++) {
      const x = Math.floor(hash(i, 1) * PW) - 30, y = 34 + Math.floor(hash(i, 2) * 130), w = 50 + Math.floor(hash(i, 3) * 70);
      rect(g, 'rgba(96, 112, 180, 0.16)', x, y + 6, w, 6);
      rect(g, 'rgba(96, 112, 180, 0.2)', x + 8, y, w - 22, 7);
    }
    let x = -8;
    for (let i = 0; x < PW; i++) {
      const w = 22 + Math.floor(hash(i, 5) * 30), h = 60 + Math.floor(hash(i, 6) * 90);
      rect(g, '#141a3c', x, F - h, w, h);
      rect(g, '#202855', x, F - h, 2, h);
      rect(g, '#202855', x, F - h, w, 1);
      if (h > 128) { rect(g, '#202855', x + w / 2, F - h - 12, 1, 12); rect(g, '#ff5a72', x + w / 2, F - h - 13, 1, 2); }
      for (let wy = F - h + 7; wy < F - 30; wy += 9) for (let wx = x + 6; wx < x + w - 5; wx += 7) {
        const v = hash(wx, wy);
        rect(g, v < 0.24 ? '#ffd27a' : v < 0.32 ? '#8fd4ff' : v < 0.36 ? '#ff9ad0' : '#1b2249', wx, wy, 3, 4);
      }
      x += w + Math.floor(hash(i, 7) * 10);
    }
    for (let i = 0; i < PW; i += 2) {
      const h = 26 + Math.sin(i * 0.011) * 12 + Math.sin(i * 0.027 + 2) * 6;
      rect(g, '#10243a', i, F - h, 2, h);
      rect(g, '#1b3a52', i, F - h, 2, 1);
    }
    for (const [tx, s] of [[18, 1], [160, 1.2], [196, 0.9], [352, 1.1], [430, 0.9], [650, 1], [700, 1.2], [892, 1], [930, 1.15], [1066, 1], [1104, 0.9], [1256, 1.1]]) this.tree(g, tx, F, s);
    // the ground: dark stone, a lit kerb
    rect(g, '#1f2748', 0, F, PW, PH - F);
    for (let cy = 0; cy < 4; cy++) for (let cx = 0; cx < this.w; cx++) {
      const bx = cx * T, by = F + cy * T;
      if (cy) rect(g, cy === 1 ? '#1a213e' : cy === 2 ? '#161c36' : '#12172d', bx, by, T, T);
      if ((cx + cy) % 2 === 0) rect(g, '#0f1428', bx, by + (cy ? 0 : 6), 1, T - (cy ? 0 : 6));
      if (cy) rect(g, '#0f1428', bx, by, T, 1);
    }
    rect(g, '#6d82c6', 0, F, PW, 1);
    rect(g, '#3b4880', 0, F + 1, PW, 3);
    rect(g, '#141a33', 0, F + 4, PW, 1);
    // the middle: a ring of tiles in the game's colours
    for (let i = 0; i < 16; i++) rect(g, i % 2 ? '#3b78ff' : '#7fd8ff', 416 + i * 16, F + 1, 16, 2);
    for (const s of STATIONS) this.booth(g, s, F);
    for (const [lx, h] of [[176, 62], [386, 62], [676, 62], [912, 62], [1084, 62]]) this.post(g, lx, F, h);
    for (const bx of [350, 700]) this.bench(g, bx, F);
    for (let cy = 0; cy < FLOOR; cy++) for (let cx = 0; cx < this.w; cx++) if (this.get(cx, cy) === PLAT) this.deck(g, cx, cy);
    for (const p of this.pads) this.drawPad(g, p.cx, p.cy);
    this.back = c;
    this.front = c;
  }
  tree(g, x, F, s) {
    const h = Math.round(46 * s), w = Math.round(30 * s);
    rect(g, '#3a2c3c', x - 2, F - h + 16, 4, h - 16);
    rect(g, '#574058', x - 2, F - h + 16, 1, h - 16);
    for (const [dx, dy, ww, hh, col] of [[-w / 2, 0, w, 20, '#1f5a58'], [-w / 2 + 4, -7, w - 8, 10, '#2b7468'], [-w / 2 - 3, 6, w + 6, 9, '#184846'], [-w / 2 + 6, -5, 7, 3, '#3f9680']]) rect(g, col, Math.round(x + dx), Math.round(F - h + dy), Math.round(ww), hh);
    rect(g, '#2b3560', x - 9, F - 6, 18, 6);
    rect(g, '#4c5c98', x - 10, F - 7, 20, 2);
  }
  post(g, x, F, h) {
    // its light: a pool round the lamp and one on the ground
    for (const [r, a] of [[40, 0.04], [30, 0.05], [21, 0.07], [13, 0.1]]) for (let j = -r; j < r; j++) { const q = Math.round(Math.sqrt(r * r - (j + 0.5) * (j + 0.5))); rect(g, `rgba(255, 214, 140, ${a})`, x - q, F - h - 4 + j, q * 2, 1); }
    for (let j = 0; j < h - 1; j++) { const q = 5 + Math.round(j * 0.5); rect(g, 'rgba(255, 214, 140, 0.055)', x - q, F - h + 1 + j, q * 2 + 1, 1); }
    for (const [q, a] of [[40, 0.1], [30, 0.12], [18, 0.16]]) rect(g, `rgba(255, 214, 140, ${a})`, x - q, F, q * 2, 4);
    rect(g, '#2f3a68', x - 1, F - h, 3, h);
    rect(g, '#52639f', x - 1, F - h, 1, h);
    rect(g, '#2f3a68', x - 4, F - 3, 9, 3);
    rect(g, '#2f3a68', x - 6, F - h - 9, 13, 10);
    rect(g, '#ffdf9a', x - 5, F - h - 8, 11, 8);
    rect(g, '#ffffff', x - 4, F - h - 7, 4, 6);
  }
  bench(g, x, F) {
    rect(g, '#6b4a58', x, F - 10, 40, 3); rect(g, '#92697a', x, F - 10, 40, 1);
    rect(g, '#6b4a58', x, F - 18, 40, 3); rect(g, '#92697a', x, F - 18, 40, 1);
    for (const d of [3, 35]) rect(g, '#52639f', x + d, F - 18, 2, 18);
  }
  deck(g, cx, cy) {
    const x = cx * T, y = cy * T, l = this.get(cx - 1, cy) !== PLAT, r = this.get(cx + 1, cy) !== PLAT;
    rect(g, '#6d82c6', x, y, T, 1);
    rect(g, '#45548f', x, y + 1, T, 3);
    rect(g, '#2b3560', x, y + 4, T, 2);
    rect(g, '#1f2748', x + (l ? 2 : 0), y + 6, T - (l ? 2 : 0) - (r ? 2 : 0), 2);
    if (l || r) { rect(g, '#1f5a58', x + (l ? 1 : 9), y + 8, 6, 4); rect(g, '#2b7468', x + (l ? 2 : 10), y + 12, 3, 4); rect(g, '#1f5a58', x + (l ? 3 : 11), y + 16, 1, 3); }   // (ivy at its ends)
  }
  // a stall: a striped awning, its name on a board, what it's about inside
  booth(g, s, F) {
    const x = s.x0, w = s.x1 - s.x0, H = 74, y = F - H, cx = x + w / 2;
    rect(g, 'rgba(0, 0, 0, 0.35)', x - 2, F - 2, w + 4, 2);
    // (the light from in it, on the ground and the air about)
    g.globalAlpha = 0.05;
    for (const d of [22, 15, 8]) rect(g, s.c, x - d, y - d + 4, w + 2 * d, H + d - 4);
    g.globalAlpha = 0.28;
    rect(g, s.c, x - 6, F, w + 12, 4);
    g.globalAlpha = 1;
    rect(g, '#222b50', x + 3, y + 10, w - 6, H - 10);
    rect(g, '#2c3764', x + 3, y + 10, w - 6, 14);
    g.globalAlpha = 0.16;
    rect(g, s.c, x + 4, y + 19, w - 8, H - 19);
    g.globalAlpha = 1;
    rect(g, s.c2, x, y + 8, 4, H - 8);
    rect(g, s.c2, x + w - 4, y + 8, 4, H - 8);
    rect(g, s.c, x, y + 8, 2, H - 8);
    rect(g, s.c, x + w - 4, y + 8, 2, H - 8);
    // inside
    this.inside(g, s, x + 6, y + 26, w - 12, H - 26);
    // the awning
    for (let i = 0; i < w + 8; i += 8) {
      const col = (i / 8) % 2 ? '#d5def8' : s.c;
      rect(g, col, x - 4 + i, y + 4, 8, 13);
      rect(g, col, x - 3 + i, y + 17, 6, 2);
    }
    rect(g, 'rgba(10, 14, 36, 0.3)', x - 4, y + 14, w + 8, 3);
    rect(g, s.c2, x - 4, y + 2, w + 8, 2);
    // the board
    const u = s.go === 'rooms' ? 2 : 1, tw = bigWidth(s.name, u), bw = tw + 14, bh = 7 * u + 8, by = y - bh + 1;
    g.globalAlpha = 0.09;
    for (const d of [9, 6, 3]) rect(g, s.c, cx - bw / 2 - d, by - d, bw + 2 * d, bh + 2 * d);
    g.globalAlpha = 1;
    rect(g, s.c2, cx - bw / 2, by, bw, bh);
    rect(g, s.c, cx - bw / 2, by, bw, bh - 2);
    rect(g, 'rgba(255, 255, 255, 0.35)', cx - bw / 2, by, bw, 1);
    drawBig(g, s.name, Math.round(cx - tw / 2), by + 3, u, '#ffffff', s.c2);
  }
  inside(g, s, x, y, w, h) {
    const F = y + h, mid = x + w / 2;
    if (s.go === 'training') {
      // a target, a rack of guns
      for (const [r, c] of [[15, '#ff5a6e'], [11, '#ffffff'], [7, '#ff5a6e'], [3, '#ffffff']]) for (let j = -r; j < r; j++) { const q = Math.round(Math.sqrt(r * r - (j + 0.5) * (j + 0.5))); rect(g, c, x + 24 - q, y + 19 + j, q * 2, 1); }
      rect(g, '#52639f', x + 23, y + 34, 2, h - 34);
      for (let i = 0; i < 3; i++) { rect(g, '#45548f', x + 46, y + 8 + i * 12, 32, 2); const im = MAP.art?.[i]; if (im) { const k = Math.min(30 / im.width, 9 / im.height); g.drawImage(im, x + 47, y + 7 + i * 12 - im.height * k, im.width * k, im.height * k); } }
    } else if (s.go === 'closet') {
      // a rail of clothes, a mirror
      rect(g, '#52639f', x + 4, y + 6, 58, 2); rect(g, '#52639f', x + 4, y + 6, 2, h - 6); rect(g, '#52639f', x + 60, y + 6, 2, h - 6);
      ['#ff5a6e', '#ffc53d', '#3b78ff', '#12b886', '#845ef7'].forEach((c, i) => { const cx = x + 10 + i * 10; rect(g, '#52639f', cx + 3, y + 8, 1, 2); rect(g, c, cx, y + 10, 8, 15); rect(g, c, cx - 1, y + 11, 10, 5); rect(g, 'rgba(255, 255, 255, 0.35)', cx + 1, y + 11, 1, 13); });
      rect(g, '#f06595', x + 72, y + 4, 22, h - 4); rect(g, '#3d5a86', x + 74, y + 6, 18, h - 9); rect(g, '#9ec4ee', x + 77, y + 9, 3, 20); rect(g, '#9ec4ee', x + 82, y + 9, 1, 14);
    } else if (s.go === 'rooms') {
      // a big screen: a map of who's where
      rect(g, '#0b1020', x + 4, y, w - 8, 36); rect(g, '#141d44', x + 6, y + 2, w - 12, 32);
      for (let i = 0; i < 3; i++) {
        rect(g, '#22306a', x + 12, y + 6 + i * 9, w - 24, 7);
        for (let j = 0; j < 4; j++) rect(g, j < 3 - i + (i === 2 ? 2 : 0) ? '#4be08a' : '#51659f', x + 16 + j * 7, y + 8 + i * 9, 4, 3);
        rect(g, '#8fb4ff', x + 50, y + 8 + i * 9, 34 - i * 6, 3);
        rect(g, i === 1 ? '#ffc53d' : '#3b78ff', x + w - 36, y + 7 + i * 9, 20, 5);
      }
      rect(g, '#323e70', x + 12, F - 10, w - 24, 10); rect(g, '#6d82c6', x + 10, F - 12, w - 20, 3);
    } else if (s.go === 'shop') {
      // shelves of skills
      const icons = MAP.icons ?? [];
      for (let r = 0; r < 2; r++) {
        for (let i = 0; i < 5; i++) {
          const bx = x + 2 + i * 20, by = y + 1 + r * 21;
          rect(g, '#0b1020', bx, by, 17, 17);
          const im = icons[r * 5 + i];
          if (im) { g.imageSmoothingEnabled = false; g.drawImage(im, bx + 1, by + 1, 15, 15); }
        }
        rect(g, '#a8743c', x - 1, y + 18 + r * 21, w + 2, 2);
      }
    } else if (s.go === 'clan') {
      // three banners, a shield on a stand between
      for (const [bx, c, d] of [[x + 6, '#3b78ff', '#2a5bd0'], [x + w - 24, '#12b886', '#0c9a70']]) {
        rect(g, '#52639f', bx - 2, y + 3, 22, 2);
        rect(g, c, bx, y + 5, 18, 26); rect(g, d, bx + 14, y + 5, 4, 26);
        for (let i = 0; i < 9; i++) { rect(g, c, bx, y + 31, 9 - i, i + 1); rect(g, d, bx + 9 + i, y + 31, 9 - i, i + 1); }
        rect(g, '#ffffff', bx + 6, y + 13, 6, 2); rect(g, '#ffffff', bx + 8, y + 11, 2, 8);
      }
      rect(g, '#45548f', mid - 2, y + 30, 4, h - 30); rect(g, '#6d82c6', mid - 10, F - 3, 20, 3);
      for (let j = 0; j < 30; j++) { const q = j < 16 ? 14 : Math.round(14 * Math.sqrt(1 - ((j - 16) / 14) ** 2)); if (q) { rect(g, '#ffc53d', mid - q, y + 3 + j, q * 2, 1); if (j > 1 && j < 27 && q > 3) { rect(g, '#ff5a6e', mid - q + 2, y + 3 + j, q - 2, 1); rect(g, '#d23a50', mid, y + 3 + j, q - 2, 1); } } }
      rect(g, '#ffffff', mid - 2, y + 9, 4, 16); rect(g, '#ffffff', mid - 7, y + 14, 14, 4);
    } else {
      // two arcade machines
      for (const [mx, c, sc] of [[mid - 34, '#845ef7', '#4be0ff'], [mid + 6, '#ff5a6e', '#ffc53d']]) {
        rect(g, c, mx, y + 4, 28, h - 4); rect(g, 'rgba(255, 255, 255, 0.3)', mx, y + 4, 2, h - 4);
        rect(g, '#0b1020', mx + 4, y + 9, 20, 15); rect(g, sc, mx + 7, y + 13, 5, 5); rect(g, '#ffffff', mx + 15, y + 17, 5, 3);
        rect(g, '#ffffff', mx + 2, y + 28, 24, 4); rect(g, '#ff5a6e', mx + 6, y + 26, 3, 3); rect(g, '#ffc53d', mx + 17, y + 27, 2, 2);
      }
    }
  }
}
export const lobbyArt = (icons, guns) => { MAP.icons = icons; MAP.art = guns; };

// ---------- who's in it ----------
let A = null;
const others = new Map();   // their number -> { f: a fighter of ours standing in for them, p }
export function initLobby(api) { A = api; }
export const nearStation = (f) => (Math.abs(f.y - FLOOR * T) < 6 ? STATIONS.find((s) => f.x > s.x0 - 6 && f.x < s.x1 + 6) ?? null : null);

export function lobbyPeople(dt) {
  const game = A.game, r = A.renderer, me = A.player, seen = new Set(), list = [];
  hostHere.people().forEach((p) => {
    seen.add(p.nr);
    let o = others.get(p.nr);
    const skin = p.look ?? 'crimson';
    if (!o || o.id !== p.id) { o = { id: p.id, f: A.makeOther(p.name, skin), skin }; others.set(p.nr, o); }
    if (o.skin !== skin) { o.skin = skin; o.f.setSkin(skin); }
    o.p = p;
    const f = o.f;
    if (!p.heard) return;
    // (not on the screen: nothing's done for them - however many there are, only those you see cost anything)
    if (p.x < r.left - 30 || p.x > r.left + r.viewW + 30 || p.y < r.top - 10 || p.y > r.top + r.viewH + 60) { o.seen = false; return; }
    f.x = p.x; f.y = p.y; f.vx = p.vx; f.vy = p.vy;
    f.aim = p.aim;
    f.facing = p.flags % 2 ? 1 : -1;
    const ground = Math.floor(p.flags / 2) % 2 === 1;
    if (ground && !f.onGround) f.bounce?.(20);
    f.onGround = ground;
    f.crouch = Math.floor(p.flags / 4) % 2 === 1;
    f.sprinting = Math.floor(p.flags / 8) % 2 === 1;
    f.coast(dt, true, false);
    o.seen = true;
    list.push(f);
  });
  for (const nr of [...others.keys()]) if (!seen.has(nr)) others.delete(nr);
  list.push(me);
  game.fighters = list;
  hostHere.say(me.x, me.y, me.vx, me.vy, me.aim, (me.facing > 0 ? 1 : 0) + (me.onGround ? 2 : 0) + (me.crouch ? 4 : 0) + (me.sprinting ? 8 : 0));
}
export const lobbyClear = () => others.clear();

// ---------- what's over it ----------
const DOES = { rooms: 'LOOKING FOR A ROOM', room: 'IN A ROOM' };
// names over heads, and what each is up to; the sign over the stall you're at
export function drawLobbyOver(kit, u, W, H, open) {
  const r = A.renderer, me = A.player, at = (x, y) => [(x - r.left) * r.scale, (y - r.top) * r.scale];
  const name = (f, text, col, sub) => {
    const [x, y] = at(f.x, f.y - 38), w = kit.width(text, { size: 0.8 }) + 10 * u, h = 10 * u;
    kit.box(x - w / 2, y - h, w, h, K.pill, h / 2);
    kit.text(text, x, y - 7.8 * u, { size: 0.8, color: col, align: 'center', raw: true, edge: false });
    if (sub) { const sw = kit.width(sub, { small: true }) + 10 * u; kit.box(x - sw / 2, y - h - 11 * u, sw, 9 * u, K.blue, 4.5 * u); kit.text(sub, x, y - h - 8.8 * u, { small: true, color: '#ffffff', align: 'center', raw: true, edge: false, weight: 2 }); }
  };
  for (const o of others.values()) if (o.seen && o.p) name(o.f, hostClan.tag(o.p.id) + o.p.name, '#ffffff', DOES[o.p.doing]);
  name(me, hostClan.tag(A.myId()) + A.myName(), '#ffd86b', null);
  if (!open) return;
  const s = nearStation(me);
  if (s) {
    const [x, y] = at((s.x0 + s.x1) / 2, FLOOR * T - 108 - (s.go === 'rooms' ? 8 : 0)), label = A.touch ? s.does : `E   ${s.does}`, w = kit.width(label) + 22 * u, b = Math.sin(performance.now() / 260) * u;
    kit.button(`go:${s.go}`, x - w / 2, Math.max((A.touch ? 66 : 34) * u, y - 16 * u + b), w, 18 * u, label, { kind: 'primary' });
  }
}
// the bar along the top: what you have, where to go
export function drawLobbyBar(kit, u, W, H, inset) {
  if (kit.touch) return drawLobbyTop(kit, u, W, inset);
  const y = 6 * u, h = 20 * u, tabs = [['rooms', 'PLAY'], ['shop', 'SKILLS'], ['closet', 'WARDROBE'], ['training', 'TRAINING'], ['bots', 'VS BOTS'], ['clan', 'CLAN']];
  let right = W - 31 * u;   // (the gear's at the very right: see main.js)
  const cw = drawCoins(kit, u, right, y, true);
  right -= cw + 5 * u;
  const ws = tabs.map(([, l]) => kit.width(l, { size: 0.95 }) + 18 * u), gap = 4 * u, all = ws.reduce((a, b) => a + b + gap, -gap);
  const left = Math.max(6 * u, inset);
  let x = Math.max(left, Math.min(right - all, W / 2 - all / 2));
  tabs.forEach(([go, label], i) => { kit.button(`go:${go}`, x, y, ws[i], h, label, { kind: i ? 'normal' : 'primary', size: 0.95 }); x += ws[i] + gap; });
  // how many are about
  const n = hostHere.count(), t = `${n} IN THIS SERVER`, tw = kit.width(t, { small: true }) + 20 * u, ty = y + h + 5 * u, tx = W - 6 * u - tw;
  kit.box(tx, ty, tw, 11 * u, K.pill, 5.5 * u);
  kit.box(tx + 6 * u, ty + 3.5 * u, 4 * u, 4 * u, '#4be08a', 2 * u);
  kit.text(t, tx + 14 * u, ty + 3.1 * u, { small: true, color: '#ffffff', raw: true, edge: false, weight: 2 });
  const since = performance.now() / 1000 - hostWallet.gotAt;
  if (since < 4) kit.toast(`+${hostWallet.got} COINS`, '#ffc53d');
}
// (a phone: what you have along the very top, beside Roblox's own buttons; where to go in a row of its own under it, big
// enough for a thumb, and clear of the chat's button at its left)
function drawLobbyTop(kit, u, W, inset) {
  const edge = 6 * u + hostSafe(1), tabs = [['rooms', 'PLAY'], ['shop', 'SKILLS'], ['closet', 'WARDROBE'], ['training', 'TRAINING'], ['bots', 'VS BOTS'], ['clan', 'CLAN']];
  let right = W - edge - 31 * u;   // (the gear: see main.js)
  right -= drawCoins(kit, u, right, 5 * u, true, 22 * u) + 6 * u;
  const n = hostHere.count(), t = `${n} HERE`, tw = kit.width(t, { small: true, weight: 2 }) + 19 * u;
  if (right - tw > inset) {
    kit.box(right - tw, 9 * u, tw, 14 * u, K.pill, 7 * u);
    kit.box(right - tw + 6 * u, 14 * u, 4 * u, 4 * u, '#4be08a', 2 * u);
    kit.text(t, right - tw + 13 * u, 13.6 * u, { small: true, color: '#ffffff', raw: true, edge: false, weight: 2 });
  }
  const left = hostSafe(-1) + hostTalk() + 6 * u, room = W - edge - left, gap = 4 * u, words = tabs.map(([, l]) => kit.width(l)), all = words.reduce((a, b) => a + b, 0) + gap * (tabs.length - 1);
  const pad = Math.max(6 * u, Math.min(24 * u, (room - all) / tabs.length)), wide = all + pad * tabs.length;
  let x = Math.max(left, Math.min(W - edge - wide, W / 2 - wide / 2));
  tabs.forEach(([go, label], i) => { kit.button(`go:${go}`, x, 34 * u, words[i] + pad, 27 * u, label, { kind: i ? 'normal' : 'primary' }); x += words[i] + pad + gap; });
  if (performance.now() / 1000 - hostWallet.gotAt < 4) kit.toast(`+${hostWallet.got} COINS`, '#ffc53d');
}
// your coins, in a pill; (x, y): its right end, or its left. How wide it is.
export function drawCoins(kit, u, x, y, right = false, h = 20 * u) {
  const t = hostWallet.ready ? String(hostWallet.coins) : '...', w = kit.width(t) + 26 * u, x0 = right ? x - w : x;
  kit.box(x0, y, w, h, K.tile, h / 2, K.edge, u);
  coin(kit, u, x0 + 5 * u, y + h / 2 - 5.5 * u, 11 * u);
  kit.text(t, x0 + 20 * u, y + h / 2 - 3.5 * u, { color: '#ffffff', raw: true, edge: false, weight: 3 });
  return w;
}
function coin(kit, u, x, y, s) {
  kit.box(x, y, s, s, '#ffc53d', s / 2, '#e89a00', Math.max(1, s * 0.09));
  kit.box(x + s * 0.4, y + s * 0.24, s * 0.2, s * 0.52, '#e89a00', s * 0.08);
}

// ---------- the skill shop ----------
const TIERS = [[0, 'YOURS FROM THE START', '#52639f'], [450, 'COMMON', '#12b886'], [800, 'RARE', '#3b78ff'], [1300, 'EPIC', '#845ef7'], [1e9, 'LEGENDARY', '#ff9f1c']];
const tier = (k) => TIERS.find(([most]) => hostWallet.price(k) <= most);
const shop = { sel: 0, top: 0, view: null, sure: null, sureT: 0 };
const goods = () => (shop.list ??= [...A.SKILL_INFO].map((s, i) => ({ s, i })).sort((a, b) => hostWallet.price(a.s.key) - hostWallet.price(b.s.key) || a.i - b.i).map((q) => q.s));
export function openShop(key = null) {
  const at = goods().findIndex((s) => s.key === (key ?? A.mySkill()));
  shop.sel = Math.max(0, at);
  shop.top = shop.view ? Math.max(0, Math.min(shop.view.all - shop.view.rows, Math.floor(shop.sel / shop.view.cols) - 1)) : 0;
  shop.sure = null;
}
// what's come of it: 'close', 'wear', 'try' (and which)
export function shopInput(kit, input) {
  const l = goods(), n = l.length, c = kit.click, v = shop.view, cols = v?.cols ?? 5, was = shop.sel;
  if (c === 'shop:close' || input.wasPressed('Escape', 'KeyE')) return { do: 'close' };
  if (input.wasPressed('KeyA', 'ArrowLeft')) shop.sel = Math.max(0, shop.sel - 1);
  if (input.wasPressed('KeyD', 'ArrowRight')) shop.sel = Math.min(n - 1, shop.sel + 1);
  if (input.wasPressed('KeyW', 'ArrowUp')) shop.sel = Math.max(0, shop.sel - cols);
  if (input.wasPressed('KeyS', 'ArrowDown')) shop.sel = Math.min(n - 1, shop.sel + cols);
  if (v) {
    const step = (input.wheel ? Math.sign(input.wheel) : 0) + (c === 'shop:up' ? -1 : c === 'shop:down' ? 1 : 0), row = Math.floor(shop.sel / cols);
    if (shop.sel !== was) shop.top = Math.max(Math.min(shop.top, row), row - v.rows + 1);
    shop.top = Math.max(0, Math.min(v.all - v.rows, shop.top + step));
  }
  if (c?.startsWith('shop:it:')) shop.sel = +c.slice(8);
  if (shop.sel !== was) shop.sure = null;
  const s = l[shop.sel], enter = input.wasPressed('Enter', 'Space');
  if (c === 'shop:try') return { do: 'try', key: s.key };
  if (c === 'shop:go' || enter) {
    if (hostWallet.has(s.key)) return { do: 'wear', key: s.key };
    if (hostWallet.coins < hostWallet.price(s.key)) return null;
    // (once to ask, once more to buy)
    if (shop.sure === s.key && performance.now() - shop.sureT < 4000) { shop.sure = null; hostWallet.buy(s.key); } else { shop.sure = s.key; shop.sureT = performance.now(); }
  }
  return null;
}
export function drawShop(kit, u, W, H) {
  kit.shade(0.6);
  const l = goods(), mine = A.mySkill(), s = l[shop.sel];
  const t = kit.touch, pw = Math.min(kit.room - 12 * u, 470 * u), ph = Math.min(H - 12 * u, 268 * u), px = Math.round(W / 2 - pw / 2), py = Math.round(H / 2 - ph / 2);
  const y0 = kit.panel(px, py, pw, ph, { title: 'SKILL SHOP' }) + 6 * u;
  if (t) kit.shut('shop:close', px, py, pw);
  else kit.button('shop:close', px + pw - 24 * u, py + 4 * u, 18 * u, 16 * u, 'X', { kind: 'danger' });
  drawCoins(kit, u, px + pw - (t ? 36 : 30) * u, py + (t ? 3 : 4) * u, true, 16 * u);
  // the skills
  const side = Math.min(158 * u, pw * 0.36), gw = pw - side - 26 * u, gap = 4 * u, cols = Math.max(3, Math.floor((gw + gap) / (56 * u))), tw = Math.floor((gw - gap * (cols - 1)) / cols), least = 48 * u, room = py + ph - 8 * u - y0;
  const all = Math.ceil(l.length / cols), rows = Math.max(1, Math.min(all, Math.floor((room + gap) / (least + gap)))), th = Math.min(60 * u, (room + gap) / rows - gap), dy = (th - least) / 2;
  shop.view = { cols, rows, all };
  shop.top = Math.max(0, Math.min(all - rows, shop.top));
  l.forEach((k, i) => {
    const r = Math.floor(i / cols) - shop.top;
    if (r < 0 || r >= rows) return;
    const x = px + 8 * u + (i % cols) * (tw + gap), y = y0 + r * (th + gap), id = `shop:it:${i}`, own = hostWallet.has(k.key), on = k.key === mine;
    kit.card(x, y, tw, th, i === shop.sel, kit.hover === id);
    kit.pic(k.img, x + (tw - 24 * u) / 2, y + dy + 4 * u, 24 * u, tier(k.key)[2]);
    kit.text(k.name, x + tw / 2, y + dy + 31 * u, { small: true, weight: 2, align: 'center', max: tw - 2 * u, color: K.text });
    if (on) kit.text('IN USE', x + tw / 2, y + dy + 39 * u, { small: true, weight: 2, align: 'center', color: '#8fb0ff' });
    else if (own) kit.text('OWNED', x + tw / 2, y + dy + 39 * u, { small: true, align: 'center', color: K.green });
    else { const t = String(hostWallet.price(k.key)), w = kit.width(t, { small: true, weight: 2 }) + 8 * u; coin(kit, u, x + tw / 2 - w / 2, y + dy + 38.6 * u, 5.6 * u); kit.text(t, x + tw / 2 - w / 2 + 8 * u, y + dy + 39 * u, { small: true, weight: 2, color: hostWallet.coins >= hostWallet.price(k.key) ? K.gold : K.red }); }
    kit.hit(id, x, y, tw, th);
  });
  kit.scrollbar('shop', px + pw - side - 14 * u, y0, rows * (th + gap) - gap, shop.top, rows, all);
  // the one picked
  const x = px + pw - side - 6 * u, sh = py + ph - 8 * u - y0, own = hostWallet.has(s.key), price = hostWallet.price(s.key), [, rank, rc] = tier(s.key);
  kit.box(x, y0, side, sh, K.panelHi, 6 * u);
  kit.surface(x, y0, side, sh, true);
  const big = Math.min(44 * u, sh * 0.24);
  kit.pic(s.img, x + 8 * u, y0 + 8 * u, big, rc);
  kit.wrap(s.name, (side - big - 20 * u) * 0.62).slice(0, 2).forEach((t, i) => kit.text(t, x + big + 14 * u, y0 + (10 + i * 10) * u, { weight: 3, max: side - big - 20 * u }));
  kit.text(rank, x + big + 14 * u, y0 + 32 * u, { small: true, weight: 2, color: rc, max: side - big - 20 * u });
  kit.text(`READY EVERY ${+A.cooldown(s.key).toFixed(1)} S`, x + big + 14 * u, y0 + 40 * u, { small: true, color: K.muted, max: side - big - 20 * u });
  const foot = y0 + sh - (t ? 56 : 45) * u, lines = kit.wrap(s.desc, side - 16 * u), most = Math.floor((foot - (y0 + big + 16 * u)) / (7 * u));
  lines.slice(0, most).forEach((t, i) => kit.text(t, x + 8 * u, y0 + big + 16 * u + i * 7 * u, { small: true, color: K.text }));
  kit.button('shop:try', x + 8 * u, foot + 2 * u, side - 16 * u, (t ? 21 : 15) * u, 'TRY IT IN TRAINING', { size: 0.8 });
  const sure = shop.sure === s.key && performance.now() - shop.sureT < 4000;
  const label = mine === s.key ? 'IN USE' : own ? 'USE THIS SKILL' : hostWallet.busy ? 'ONE MOMENT...' : hostWallet.coins < price ? `${price - hostWallet.coins} MORE COINS` : sure ? 'SURE? CLICK AGAIN' : `BUY   ${price}`;
  kit.button('shop:go', x + 8 * u, foot + (t ? 27 : 21) * u, side - 16 * u, (t ? 25 : 18) * u, label, { kind: 'primary', disabled: mine === s.key || (!own && (hostWallet.busy || hostWallet.coins < price)) });
  if (performance.now() / 1000 - hostWallet.noteAt < 3) kit.toast(hostWallet.note);
}
