// The clans' page: with none, make one or go into one; with one, who's in it, and (its leader) who may come in.
// What's so is the server's to say (hostClan: src/runtime/clans.luau, src/server/clans.luau); this shows it and asks.

import { K } from '../ui/kit.js';

const page = { tag: '', name: '', find: '', edit: null, top: 0, view: null, tab: 'who', sure: null, sureT: 0 };
const LIMIT = { tag: 4, name: 16, find: 4 }, WORDS = { tag: 'TAG (2 TO 4 LETTERS)', name: 'CLAN NAME', find: 'FIND A CLAN BY ITS TAG' };

export function openClan() { page.edit = null; page.top = 0; page.sure = null; page.tab = 'who'; hostClan.fresh(); }

const letters = (what, s) => s.toUpperCase().replace(what === 'name' ? /[^A-Z0-9 '-]/g : /[^A-Z0-9]/g, '').slice(0, LIMIT[what]);
function done(what) {
  page.edit = null;
  page[what] = page[what].trim();
  if (what === 'find') { page.top = 0; if (page.find.length >= 2) hostClan.ask('find', page.find); else hostClan.found = null; }
}
function edit(what, touch) {
  page.edit = what;
  if (!touch) return;
  // (a phone: Roblox's own box, with its keyboard)
  const v = prompt(WORDS[what], page[what]);
  if (v !== null) page[what] = letters(what, v);
  done(what);
}
// typing into a box: true while the keys are its
function typing(input, click) {
  const what = page.edit;
  if (!what) return false;
  for (const code of input.pressed) {
    if (code === 'Enter') { done(what); if (what === 'tag') page.edit = 'name'; return true; }
    if (code === 'Escape') { page.edit = null; return true; }
    if (code === 'Tab') { done(what); if (what !== 'find') page.edit = what === 'tag' ? 'name' : 'tag'; return true; }
    if (code === 'Backspace') page[what] = page[what].slice(0, -1);
    else if (page[what].length < LIMIT[what]) {
      if (code.startsWith('Key')) page[what] += code.slice(3);
      else if (code.startsWith('Digit')) page[what] += code.slice(5);
      else if (what === 'name' && code === 'Space') page[what] += ' ';
      else if (what === 'name' && code === 'Minus') page[what] += '-';
      else if (what === 'name' && code === 'Quote') page[what] += "'";
    }
  }
  if (click && click !== `clan:f:${what}`) { done(what); return false; }
  return true;
}
// (what can't be taken back is asked twice)
const sure = (id) => page.sure === id && performance.now() - page.sureT < 3000;
function twice(id) {
  if (sure(id)) { page.sure = null; return true; }
  page.sure = id; page.sureT = performance.now();
  return false;
}
const rowsOf = () => { const m = hostClan.mine; return m ? (page.tab === 'asks' && m.lead ? m.asks : m.who) : hostClan.found ?? hostClan.list; };

// 'close' when it's to go
export function clanInput(kit, input) {
  hostClan.watch();
  const c = kit.click, m = hostClan.mine, v = page.view;
  if (typing(input, c)) return null;
  if (c === 'clan:close' || input.wasPressed('Escape', 'KeyE')) return 'close';
  const step = (input.wheel ? Math.sign(input.wheel) : 0) + (c === 'clan:up' || input.wasPressed('KeyW', 'ArrowUp') ? -1 : c === 'clan:down' || input.wasPressed('KeyS', 'ArrowDown') ? 1 : 0);
  if (v) page.top = Math.max(0, Math.min(v.all - v.rows, page.top + step));
  if (!c?.startsWith('clan:')) return null;
  const [, what, a] = c.split(':');
  if (what === 'f') { edit(a, kit.touch); return null; }
  if (what === 'all') { page.find = ''; hostClan.found = null; page.top = 0; return null; }
  if (what === 'tab') { page.tab = a; page.top = 0; return null; }
  if (hostClan.busy) return null;
  if (what === 'make' && page.tag.length >= 2 && page.name.length >= 3) hostClan.ask('create', page.tag, page.name);
  else if (what === 'join') hostClan.ask('join', a);
  else if (m && what === 'leave') { if (twice(c)) { hostClan.ask('leave'); page.top = 0; } }
  else if (m && what === 'open') hostClan.ask('open', !m.open);
  else if (m && (what === 'accept' || what === 'refuse')) hostClan.ask(what, +a);
  else if (m && (what === 'kick' || what === 'lead')) { if (twice(c)) hostClan.ask(what, +a); }
  return null;
}

export function drawClan(kit, u, W, H) {
  kit.shade(0.6);
  const t = kit.touch, m = hostClan.mine, pw = Math.min(kit.room - 12 * u, 440 * u), ph = Math.min(H - 12 * u, 262 * u), px = Math.round(W / 2 - pw / 2), py = Math.round(H / 2 - ph / 2);
  const y0 = kit.panel(px, py, pw, ph, { title: m ? `[${m.tag}] ${m.name}` : 'CLANS', keep: 36 * u }) + 6 * u;
  if (t) kit.shut('clan:close', px, py, pw);
  else kit.button('clan:close', px + pw - 24 * u, py + 4 * u, 18 * u, 16 * u, 'X', { kind: 'danger' });
  const x = px + 8 * u, w = pw - 16 * u, foot = py + ph - 8 * u;
  if (!hostClan.ready || hostClan.bad) kit.text(hostClan.ready ? 'CLANS CANNOT BE READ JUST NOW - TRY LATER' : 'ONE MOMENT...', W / 2, py + ph / 2, { color: K.muted, align: 'center', max: w });
  else if (m) drawMine(kit, u, m, x, y0, w, foot);
  else drawNone(kit, u, x, y0, w, foot);
  if (performance.now() / 1000 - hostClan.noteAt < 3.5) kit.toast(hostClan.note, hostClan.good ? K.green : K.red);
}
// a list of rows, as many as fit: draw(row, x, y, w, h)
function list(kit, u, x, y, w, foot, draw, none) {
  const l = rowsOf(), h = (kit.touch ? 27 : 21) * u, gap = 3 * u, rows = Math.max(1, Math.floor((foot - y + gap) / (h + gap))), all = l.length, bar = all > rows ? 10 * u : 0;
  page.view = { rows: Math.min(rows, all), all };
  page.top = Math.max(0, Math.min(all - Math.min(rows, all), page.top));
  if (!all) kit.text(none, x + w / 2, y + 14 * u, { small: true, color: K.muted, align: 'center', max: w });
  for (let i = 0; i < Math.min(rows, all); i++) {
    const ry = y + i * (h + gap);
    kit.box(x, ry, w - bar, h, K.tile, 4 * u);
    kit.surface(x, ry, w - bar, h, true);
    draw(l[page.top + i], x, ry, w - bar, h);
  }
  if (bar) kit.scrollbar('clan', x + w - 6 * u, y, rows * (h + gap) - gap, page.top, rows, all);
}
function drawNone(kit, u, x, y, w, foot) {
  const t = kit.touch, fh = (t ? 23 : 19) * u, left = Math.floor(w * 0.4), wait = hostClan.busy;
  // make one
  kit.box(x, y, left, foot - y, K.panelHi, 6 * u);
  kit.surface(x, y, left, foot - y, true);
  const ix = x + 7 * u, iw = left - 14 * u;
  let cy = y + 7 * u;
  kit.text('MAKE A CLAN', ix, cy, { weight: 3, max: iw });
  cy += 14 * u;
  for (const what of ['tag', 'name']) {
    kit.text(WORDS[what], ix, cy, { small: true, color: K.muted, max: iw });
    kit.field(`clan:f:${what}`, ix, cy + 7 * u, iw, fh, page[what], page.edit === what);
    cy += 11 * u + fh;
  }
  const ok = page.tag.length >= 2 && page.name.trim().length >= 3;
  kit.button('clan:make', ix, cy + u, iw, (t ? 25 : 20) * u, wait ? 'ONE MOMENT...' : 'MAKE IT', { kind: 'primary', disabled: !ok || wait });
  cy += (t ? 32 : 28) * u;
  if (foot - cy > 16 * u) kit.wrap('YOUR TAG GOES BEFORE YOUR NAME, FOR EVERYONE TO SEE', iw).slice(0, Math.floor((foot - cy) / (7 * u))).forEach((s, i) => kit.text(s, ix, cy + i * 7 * u, { small: true, color: K.faint, max: iw }));
  // or go into one
  const rx = x + left + 8 * u, rw = w - left - 8 * u, bw = 42 * u;
  kit.field('clan:f:find', rx, y, rw - (hostClan.found ? bw + 4 * u : 0), fh, page.edit === 'find' || page.find ? page.find : WORDS.find, page.edit === 'find');
  if (hostClan.found) kit.button('clan:all', rx + rw - bw, y, bw, fh, 'ALL', { size: 0.85 });
  list(kit, u, rx, y + fh + 5 * u, rw, foot, (c, cx, ry, cw, h) => {
    const label = c.open ? 'JOIN' : 'ASK', jw = 46 * u, full = c.n >= 30;
    kit.button(`clan:join:${c.tag}`, cx + cw - jw - 2 * u, ry + 2 * u, jw, h - 4 * u, full ? 'FULL' : label, { kind: c.open ? 'primary' : 'normal', size: 0.85, disabled: full || wait });
    const nw = kit.text(`${c.n}/30`, cx + cw - jw - 7 * u, ry + h / 2 - 2.4 * u, { small: true, color: K.muted, align: 'right' });
    const gw = kit.text(`[${c.tag}]`, cx + 6 * u, ry + h / 2 - 3.5 * u, { color: K.gold });
    kit.text(c.name, cx + 11 * u + gw, ry + h / 2 - 3.5 * u, { max: cw - jw - nw - gw - 26 * u });
  }, wait ? 'LOOKING...' : 'NO CLANS YET - MAKE THE FIRST ONE');
}
function drawMine(kit, u, m, x, y, w, foot) {
  const t = kit.touch, bh = (t ? 23 : 18) * u, wait = hostClan.busy, many = m.asks.length;
  // along the top: who's in it, who's asking; how it's come into, the way out
  const lw = 52 * u;
  kit.button('clan:leave', x + w - lw, y, lw, bh, sure('clan:leave') ? 'SURE?' : 'LEAVE', { kind: 'danger', size: 0.85, disabled: wait });
  const ow = 82 * u;
  if (m.lead) kit.button('clan:open', x + w - lw - ow - 4 * u, y, ow, bh, m.open ? 'OPEN TO ALL' : 'ASK FIRST', { size: 0.85, disabled: wait });
  else kit.text(m.open ? 'OPEN TO ALL' : 'ASK FIRST', x + w - lw - 8 * u, y + bh / 2 - 2.4 * u, { small: true, color: K.muted, align: 'right' });
  if (m.lead) {
    if (page.tab === 'asks' && !many) page.tab = 'who';
    const label = `MEMBERS ${m.who.length}/${m.most}`, a = kit.width(label, { size: 0.85 }) + 14 * u;
    kit.button('clan:tab:who', x, y, a, bh, label, { size: 0.85, selected: page.tab === 'who' });
    if (many) { const s = `ASKING ${many}`; kit.button('clan:tab:asks', x + a + 4 * u, y, kit.width(s, { size: 0.85 }) + 14 * u, bh, s, { size: 0.85, selected: page.tab === 'asks', kind: page.tab === 'asks' ? 'normal' : 'primary' }); }
  } else kit.text(`${m.who.length}/${m.most} MEMBERS`, x + 2 * u, y + bh / 2 - 3.5 * u, { color: K.text });
  const asks = m.lead && page.tab === 'asks';
  list(kit, u, x, y + bh + 5 * u, w, foot, (p, cx, ry, cw, h) => {
    let right = cx + cw - 2 * u;
    const acts = asks ? [['refuse', 'NO', 'danger'], ['accept', 'LET IN', 'primary']] : m.lead && !p.me ? [['kick', 'KICK', 'danger'], ['lead', 'MAKE LEADER', 'normal']] : [];
    for (const [what, label, kind] of acts) {
      const id = `clan:${what}:${p.id}`, s = sure(id) ? 'SURE?' : label, bw = kit.width(label, { size: 0.8 }) + 14 * u;
      kit.button(id, right - bw, ry + 2 * u, bw, h - 4 * u, s, { kind, size: 0.8, disabled: wait });
      right -= bw + 3 * u;
    }
    const mid = ry + h / 2;
    if (!asks) kit.box(cx + 6 * u, mid - 2 * u, 4 * u, 4 * u, p.here ? '#4be08a' : '#3a4670', 2 * u);
    const nx = cx + (asks ? 6 : 15) * u, nw = kit.text(p.name, nx, mid - 3.5 * u, { color: p.me ? '#ffd86b' : K.text, max: right - nx - 44 * u });
    if (p.lead) kit.text('LEADER', nx + nw + 6 * u, mid - 2.4 * u, { small: true, weight: 2, color: K.gold });
    else if (p.here && !asks) kit.text('HERE', nx + nw + 6 * u, mid - 2.4 * u, { small: true, color: K.green });
  }, 'NOBODY');
}
