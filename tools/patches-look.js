// The new look for what the original's main.js and online.js draw by themselves (the rest is ui/kit.js's): the cards
// along the top, the skill's box, the feed, the wardrobe and the armory, the rooms. See patches.js.
const main = (a, b, ...r) => ['arena/main.js', a, b, ...r], net = (a, b, ...r) => ['arena/online.js', a, b, ...r];
const PILL = "'rgba(10, 14, 30, 0.62)'";
module.exports = [
  // ---------- along the top ----------
  main(/function drawCards\(ctx, u, W\) \{\n[\s\S]*?\n\}\n(?=\/\/ A fighter's skill, a square with its picture)/, `let cardsRight = 0;   // (where the row ends, to the right)
function drawCards(ctx, u, W) {
  // (training: only the real players get a card - not the bots put in, nor the range's own)
  const list = game.fighters.filter((f) => !f.dummy && !f.isDecoy && (f === player || (teamMode() && state !== 'training' && f.team === player.team)));
  const HL = Math.max(6, hostInset() / u), Wd = W / u, n = list.length, gap = 4;
  const fit = Math.floor((Wd - (touch ? 100 : 30) - HL - gap * (n - 1)) / n);
  if (fit < 80) return drawMiniCards(ctx, u, Wd, list, HL);
  // (small enough for four of them in a row, whatever the screen)
  const CW = Math.min(98, fit), y = 5, SQ = 14;
  cardsRight = (HL + n * (CW + gap)) * u;
  list.forEach((f, i) => {
    const x = HL + i * (CW + gap), me = f === player && !online.watching, box = (bx, by, w, h, c, r = 0, line = null) => kit.box(bx * u, by * u, w * u, h * u, c, r * u, line, u);
    const say = (t, tx, ty, color, o = {}) => kit.text(t, tx * u, ty * u, { small: true, color, raw: true, edge: false, weight: 2, ...o });
    box(x, y, CW, 37, 'rgba(10, 14, 30, 0.58)', 6);
    // portrait, in their colour
    box(x + 3, y + 3, 15, 15, '#232c4f', 4, f.alive ? tagColor(f) : '#5a6690');
    ctx.drawImage(f.parts.head, 5, 0, 22, 21, Math.round((x + 3.5) * u), Math.round((y + 4.5) * u), 14 * u, 13 * u);
    // name; lives left and rounds won at the right of it
    const right = x + CW - 4;
    let rx = right;
    if (livesShown()) {
      const l = f.lives ?? 0;
      rx -= say(l, rx, y + 3.5, '#ffffff', { align: 'right' }) / u + 2;
      rx -= 7;
      for (const [a, b, w] of [[1, 0, 2], [4, 0, 2], [0, 1, 7], [1, 2, 5], [2, 3, 3], [3, 4, 1]]) box(rx + a, y + 3.5 + b, w, 1, l > 0 ? '#ff5a72' : '#5a6690');
      rx -= 4;
    }
    if (state !== 'training' && f.wins > 0) for (let k = 0; k < Math.min(5, f.wins); k++) { rx -= 5; box(rx, y + 4, 4, 4, '#ffc53d', 2); }
    say(me ? 'YOU' : f.name, x + 22, y + 3.5, f.alive ? '#ffffff' : '#8f9cc4', { max: (rx - x - 23) * u });
    // health with the lost part trailing, stamina under it
    const bx = x + 22, bw = right - bx;
    f.hpShown ??= f.hp;
    f.hpShown += (Math.max(0, f.hp) - f.hpShown) * Math.min(1, 0.05 + (f.hpShown > f.hp ? 0.04 : 1));
    const k = (v) => Math.max(0, Math.min(1, v / f.maxHp)), low = f.hp < f.maxHp * 0.25;
    box(bx, y + 10, bw, 5, 'rgba(8, 12, 34, 0.6)', 1.5);
    if (k(f.hpShown) > 0.03) box(bx, y + 10, bw * k(f.hpShown), 5, '#ffe3b0', 1.5);
    if (k(f.hp) > 0.03) box(bx, y + 10, bw * k(f.hp), 5, low ? '#ff3b52' : '#ff5a72', 1.5);
    box(bx, y + 16, bw, 2, 'rgba(8, 12, 34, 0.6)');
    if (f.stamina > 2) box(bx, y + 16, (bw * f.stamina) / MAX_STAMINA, 2, '#3fe0a0');
    // the four slots in a row under it: melee, the gun, grenades, the skill - what's out is lit
    const sy = y + 20, wide = [SQ, CW - 6 - 6 - 2 * SQ - 20, 20];
    skillSquare(ctx, u, f, x + CW - 3 - SQ, sy, SQ);
    for (let n = 1, cx = x + 3; n <= 3; cx += wide[n - 1] + 2, n++) {
      const cw = wide[n - 1], out = f.alive && f.slot === n, g = f.gunIn(n);
      const img = !f.alive ? null : n === 1 ? (f.melee.def.fists ? FIST_ICON : f.melee.def.img) : n === 3 ? (f.grenades > 0 ? NADE_ART[f.nade] : null) : g?.icon;
      box(cx, sy, cw, SQ, out ? 'rgba(90, 144, 255, 0.55)' : 'rgba(255, 255, 255, 0.1)', 3, out ? '#ffffff' : null);
      if (!img) { say(n, cx + cw / 2, sy + 4.6, 'rgba(255, 255, 255, 0.35)', { align: 'center' }); continue; }
      // the picture, and beside it: rounds (in the mag / left) or grenades left
      let t = n === 3 ? \`X\${f.grenades}\` : g ? \`\${g.ammo}/\${g.reserve}\` : '', tw = t ? kit.width(t, { small: true, weight: 2 }) / u + 2 : 0;
      if (g && cw - tw < 14) { t = String(g.ammo); tw = kit.width(t, { small: true, weight: 2 }) / u + 2; }
      const iw = artW(img), ih = artH(img), res = img.res ?? 1, room = cw - tw - 2;
      const sc = Math.max(1, Math.floor(Math.min(1, room / iw, (SQ - 2) / ih) * u * res)) / (u * res);
      ctx.globalAlpha = out ? 1 : 0.6;
      ctx.drawImage(img, Math.round((cx + 1 + (room - iw * sc) / 2) * u), Math.round((sy + (SQ - ih * sc) / 2) * u), Math.round(iw * sc * u), Math.round(ih * sc * u));
      ctx.globalAlpha = 1;
      if (t) say(t, cx + cw - 2, sy + 4.6, g && g.ammo === 0 ? '#ff8a98' : g?.reloading ? '#9be4ff' : out ? '#ffffff' : 'rgba(255, 255, 255, 0.7)', { align: 'right' });
    }
    // dead: the portrait goes dark
    if (!f.alive) {
      box(x + 3, y + 3, 15, 15, 'rgba(10, 15, 40, 0.7)', 4);
      say(f.respawnT > 0 ? f.respawnT.toFixed(1) : state === 'training' ? 'DOWN' : 'OUT', x + 10.5, y + 8.5, f.respawnT > 0 ? '#9be4ff' : '#ff8a98', { align: 'center', max: 16 * u });
    }
  });
  return (y + 38) * u;
}
`),
  main(/function skillSquare\(px, text, ctx, u, f, x, y, s\) \{\n[\s\S]*?\n\}\n/, `function skillSquare(ctx, u, f, x, y, s) {
  const sk = f.usingSkill, info = SKILL_INFO.find((k) => k.key === sk);
  if (!info) return;
  const k = sk === 'grapple' && f.charges > 0 ? 1 : Math.max(0, Math.min(1, 1 - f.skillCD / cdTotal(f))), on = f.alive && skillOn(f), ready = f.alive && k >= 1 && !on;
  kit.box(x * u, y * u, s * u, s * u, KC.night, 4 * u, on ? '#d8c8ff' : ready ? info.color : '#4a5a90', u);
  // (the picture just as it is in the original: every pixel of it whole, in its own colours)
  const img = info.img, res = img.res ?? 1, iw = img.width / res, ih = img.height / res, sz = (s - 1) * u;
  const z = Math.max(1, Math.floor(Math.min(sz / iw, sz / ih))), w = Math.round(iw * z), h = Math.round(ih * z);
  ctx.drawImage(img, Math.round((x + s / 2) * u - w / 2), Math.round((y + s / 2) * u - h / 2), w, h);
  // while it waits, what's left of it in shadow, going up off it, and the seconds
  if (on || k >= 1) return;
  kit.box(x * u, y * u, s * u, s * u * (1 - k), 'rgba(10, 15, 40, 0.68)', Math.min(4, (s * (1 - k)) / 2) * u);
  if (f.alive) {
    const left = f.skillCD / game.cdRate();
    kit.text(left >= 9.95 ? String(Math.ceil(left)) : left.toFixed(1), (x + s / 2) * u, (y + s / 2 - 2.4) * u, { small: true, color: '#ffffff', align: 'center', raw: true, edge: true, weight: 3 });
  }
}
`),
  main("    const SQ = 18, cw =", "    const SQ = 18, cw =", 'gone'),
  main(/\/\/ In TEAMS, a bar of each side's colour over its cards, and its name\.\n[\s\S]*?\n\}\n(?=\n\/\/ Hold TAB: the scores)/, `// Cards for a crowd (more than the full ones fit): the face, the name, health.
function drawMiniCards(ctx, u, Wd, list, HL) {
  const n = list.length, gap = 4, CW = Math.max(40, Math.min(84, Math.floor((Wd - (touch ? 100 : 30) - HL - gap * (n - 1)) / n))), y = 5;
  cardsRight = (HL + n * (CW + gap)) * u;
  list.forEach((f, i) => {
    const x = HL + i * (CW + gap), me = f === player && !online.watching;
    kit.box(x * u, y * u, CW * u, 22 * u, 'rgba(10, 14, 30, 0.58)', 6 * u);
    kit.box((x + 3) * u, (y + 3) * u, 16 * u, 16 * u, '#232c4f', 4 * u, f.alive ? tagColor(f) : '#5a6690', u);
    ctx.drawImage(f.parts.head, 5, 0, 22, 21, Math.round((x + 4) * u), Math.round((y + 5) * u), 14 * u, 13 * u);
    if (!f.alive) kit.box((x + 3) * u, (y + 3) * u, 16 * u, 16 * u, 'rgba(10, 15, 40, 0.7)', 4 * u);
    const o = { small: true, raw: true, edge: false, weight: 2 }, bw = CW - 26, k = Math.max(0, Math.min(1, f.hp / f.maxHp));
    kit.text(me ? 'YOU' : f.name, (x + 22) * u, (y + 4) * u, { ...o, color: f.alive ? '#ffffff' : '#8f9cc4', max: bw * u });
    if (!f.alive) kit.text(f.respawnT > 0 ? f.respawnT.toFixed(1) : 'OUT', (x + 22) * u, (y + 12) * u, { ...o, color: f.respawnT > 0 ? '#9be4ff' : '#ff8a98' });
    else {
      kit.box((x + 22) * u, (y + 12) * u, bw * u, 5 * u, 'rgba(8, 12, 34, 0.6)', 2.5 * u);
      if (k > 0.03) kit.box((x + 22) * u, (y + 12) * u, bw * k * u, 5 * u, '#ff5a72', 2.5 * u);
    }
  });
  return (y + 23) * u;
}
`),
  // the round and the clock: in the middle at the top, where there's room there
  main("    let ty = cardsBottom + 4 * u;\n    if (teamMode() && !mode().score) {", `    const two = teamMode() && !mode().score, pw = (two ? 112 : 24) * u + (two ? 0 : kit.width(t)), up = cardsRight < W / 2 - pw / 2 - 4 * u;
    let ty = up ? 10 * u : cardsBottom + 5 * u;
    kit.box(W / 2 - pw / 2, ty - 5 * u, pw, (two ? 28 : 17) * u, ${PILL}, 8 * u);
    if (two) {`),
  main("    kit.text(t, W / 2, ty, { color: overtime ? '#ff6a5a' : '#c8d0c4', align: 'center' });\n    drawModeHud(u, W, H, ty + 11 * u);", "    kit.text(t, W / 2, ty, { color: overtime ? '#ff8a98' : '#ffffff', align: 'center', edge: false, max: pw - 8 * u });\n    drawModeHud(u, W, H, ty + 16 * u);"),
  main("  let fy = cardsBottom + 16 * u;\n", "  let fy = touch ? cardsBottom + 16 * u : cardsRight < W * 0.62 ? 32 * u : cardsBottom + 9 * u;\n"),
  main(/function panel\(ctx, x, y, w, h, u, edge = '#3a4c46'\) \{\n[\s\S]*?\n\}\n/, `function panel(ctx, x, y, w, h, u, edge = '') {
  kit.box(x, y - u, w, h + u, ${PILL}, h / 2, edge === '#c9a83a' ? '#ffc53d' : null, u);
}
`),
  main("    fy += 11 * u;\n  }\n\n  drawBanner(ctx, u, H);", "    fy += 13 * u;\n  }\n\n  drawBanner(ctx, u, H);"),

  // ---------- the skill's box, bottom right ----------
  main(/  const edge = ready \? info\.color : on \? '#d8c8ff' : KC\.edge;\n[\s\S]*?(?=  kit\.text\(info\.name, x \+ 31 \* u, y \+ 5 \* u,)/, `  const edge = ready ? info.color : on ? '#d8c8ff' : null, ctx = kit.ctx;
  kit.box(x, y, w, h, 'rgba(10, 14, 30, 0.5)', 7 * u, edge, u);
  kit.pic(info.img, x + 4 * u, y + 4 * u, 22 * u, ready ? info.color : null, !ready && !on);
  // the key, on the picture's corner
  kit.box(x + 18 * u, y + 18 * u, 10 * u, 10 * u, ready ? '#ffffff' : '#8f9cc4', 3 * u);
  kit.text('Q', x + 23 * u, y + 20.4 * u, { small: true, color: '#1d2a4d', raw: true, edge: false, weight: 3, align: 'center' });
`),
  main("kit.text(info.name, x + 31 * u, y + 5 * u, { color: ready ? '#ffffff' : KC.muted });", "kit.text(info.name, x + 31 * u, y + 5.5 * u, { color: ready ? '#ffffff' : '#b9c4e4', raw: true, size: 0.9, max: w - 36 * u });"),
  main("    kit.rect(x, y, w, h, '#ffffff');\n    ctx.globalAlpha = 1;", "    kit.box(x, y, w, h, '#ffffff', 7 * u);\n    ctx.globalAlpha = 1;"),

  main("    const pulse = 0.6 + 0.4 * Math.sin(game.time * 6);\n    ctx.globalAlpha = pulse;\n    kit.text(shots", "    const pulse = 0.85 + 0.15 * Math.sin(game.time * 6);\n    ctx.globalAlpha = pulse;\n    kit.text(shots"),
  // (the DPS meter: its figures up against the right)
  main("  say('DPS', x + w - textWidth('DPS'), y, '#c8d0ba');", "  const right = (t, tx, ty, col, size) => kit.text(t, tx * u, ty * u, { small: size === 1, size: 1.3, color: col, align: 'right', weight: size === 1 ? 2 : 3 });\n  right('DPS', x + w, y, '#c8d0ba', 1);"),
  main("  say(dps, x + w - textWidth(dps) * 2 - textWidth('DPS') - 3, y - 3,", "  right(dps, x + w - 18, y - 3,"),
  main("    say(taken, x + w - textWidth(taken), ty, '#ff7a6a');", "    right(taken, x + w, ty, '#ff7a6a', 1);"),
  main("    say(v, x + w - textWidth(String(v)), y + 13 + i * 7, '#e8e2d0');", "    right(v, x + w, y + 13 + i * 7, '#e8e2d0', 1);"),

  // ---------- the menus ----------
  main("  kit.text('SINGLE PLAYER', W / 2, y, { size: 3, color: KC.gold, align: 'center' });\n  y += 28 * u;", "  kit.text('PLAY WITH BOTS', W / 2, y, { size: 2, color: '#ffffff', align: 'center' });\n  y += 21 * u;"),
  main("W / 2, y, { small: true, color: KC.gold, align: 'center' });\n  y += 8 * u;", "W / 2, y + u, { small: true, color: '#ffffff', align: 'center', weight: 2 });\n  y += 10 * u;"),
  main("  if (y + ch + 40 * u < H) {", "  if (!touch && y + ch + 40 * u < H) {"),
  net("  k.text('FIND A ROOM', W / 2, y, { size: 3, color: K.gold, align: 'center' });\n  y += 26 * u;", "  k.text('FIND A ROOM', W / 2, y, { size: 2, color: '#ffffff', align: 'center' });\n  y += 19 * u;"),
  net("${p ? `      PING ${p.ms} MS VIA ${p.where}` : ''}`, W / 2, y, { small: true, color: K.teal, align: 'center' });", "`, W / 2, y, { small: true, color: '#dfe7fa', align: 'center' });"),
  net("k.text(N.roomName, W / 2, y + 2 * u, { size: 2, color: K.gold, align: 'center' });", "k.text(N.roomName, W / 2, y + 2 * u, { size: 2, color: '#ffffff', align: 'center' });"),
  net("k.text(`${N.server?.name ?? ''}   -   ${status}`, W / 2, y, { small: true, color: K.teal, align: 'center' });", "k.text(status, W / 2, y, { small: true, color: '#dfe7fa', align: 'center' });"),
  net("'LOST THE CONNECTION TO THE SERVER - PICK ONE AGAIN'", "'LOST THE CONNECTION - TRY AGAIN'"),
  net("sx + 14 * u, sy + 2 * u, { color: '#ffffff' });", "sx + 14 * u, sy + 1.5 * u, { color: '#ffffff', size: 0.85 });"),
  net("sx + 14 * u, sy + 10 * u, { small: true, color: K.teal });", "sx + 14 * u, sy + 9 * u, { small: true, color: K.teal });"),
  net("  k.rect(px, y, colW + 8 * u, 18 * u, 'rgba(14, 20, 18, 0.95)');\n", ''),
  net(/function field\(k, u, id, x, y, w, h, value, editing\) \{\n[\s\S]*?\n\}\n/, "function field(k, u, id, x, y, w, h, value, editing) { k.field(id, x, y, w, h, editing ? N.draft : value, editing); }\n"),
  net("    k.rect(bx - u, by - u, w + 2 * u, 24 * u, K.ink);\n    k.rect(bx, by, w, 22 * u, 'rgba(14, 20, 18, 0.9)');\n    k.rect(bx, by, w, u, A.tagColor(f));\n", `    k.box(bx, by, w, 22 * u, ${PILL}, 8 * u, A.tagColor(f), u);\n`),

  // ---------- the wardrobe, the armory, the shop between rounds ----------
  main(/function drawLockerAt\(ctx, u, W, H\) \{\n[\s\S]*?\n\}\n(?=\n\/\/ "E - GUN LOCKER")/, `function drawLockerAt(ctx, u, W, H) {
  const L = locker, def = LOCKERS[L.use], K = KC;
  const rectOf = (x, y, w, h, i) => ({ i, x0: x * u, y0: y * u, x1: (x + w) * u, y1: (y + h) * u });
  const small = (t, x, y, color, o = {}) => kit.text(t, x * u, y * u, { small: true, color, ...o });
  kit.shade(0.6);
  const you = L.use === 'closet' ? 92 : 0;   // (the wardrobe: you, at the left, in what you've got on)
  const Wd = W / u, Hd = H / u, pw = Math.min(Wd - 16, 420 + you), ph = Math.min(Hd - 16, L.use === 'all' ? 276 : 246);
  const x0 = Math.round((Wd - pw) / 2), y0 = Math.round((Hd - ph) / 2);
  kit.panel(x0 * u, y0 * u, pw * u, ph * u, { title: def.name });
  L.panel = rectOf(x0, y0, pw, ph);
  if (L.use === 'shop') kit.text(\`$ \${player.money ?? 0}\`, (x0 + pw - 34) * u, (y0 + 7) * u, { color: K.green, align: 'right' });
  kit.button('lk:close', (x0 + pw - 24) * u, (y0 + 4) * u, 18 * u, 15 * u, 'X', { kind: 'danger' });
  // the tabs
  const gx = x0 + 8 + you;
  let tx = gx, ty = y0 + 23;
  L.tabRects = [];
  L.tabs.forEach((t, i) => {
    const on = i === L.tab, w = kit.width(t.label, { small: true, weight: 2 }) / u + 12;
    if (tx + w > x0 + pw - 8) { tx = gx; ty += 15; }   // out of room: another row
    kit.box(tx * u, ty * u, w * u, 13 * u, on ? K.blue : K.soft, 6.5 * u);
    kit.text(t.label, (tx + w / 2) * u, (ty + 4.1) * u, { small: true, weight: 2, color: on ? '#ffffff' : K.muted, align: 'center', raw: true, edge: false });
    L.tabRects.push(rectOf(tx, ty, w, 13, i));
    tx += w + 3;
  });
  if (you) {
    const bh = ph - 32, pic = youNow();
    kit.box((x0 + 8) * u, (y0 + 23) * u, (you - 8) * u, bh * u, K.tile, 6 * u);
    kit.box((x0 + 20) * u, (y0 + 23 + bh - 25) * u, (you - 32) * u, 6 * u, 'rgba(0, 0, 0, 0.35)', 3 * u);
    const z = 2 * u;
    ctx.drawImage(pic, Math.round((x0 + 8 + (you - 8) / 2) * u - (pic.width * z) / 2), Math.round((y0 + 23 + bh - 22) * u - pic.height * z), pic.width * z, pic.height * z);
    small(skinName(settings.skin), x0 + 8 + (you - 8) / 2, y0 + 23 + bh - 12, K.text, { align: 'center', weight: 2, max: (you - 12) * u });
  }
  // a room tab (training): its own contents
  if (L.tabs[L.tab].custom) { L.cellRects = []; drawTrainTab(L.tabs[L.tab].custom, ctx, u, x0 + 8, ty + 21, pw - 16, y0 + ph - 8 - (ty + 21)); return; }
  // the grid
  const items = L.tabs[L.tab].items, ch = def.cell?.h ?? 36, imgH = def.cell?.img ?? 17, gap = 4, gy = ty + 18, gh = y0 + ph - 32 - gy, gw = pw - 18 - you;
  L.cols = Math.max(1, Math.floor((gw + gap) / (76 + gap)));
  const cw = (gw - gap * (L.cols - 1)) / L.cols;
  L.rows = Math.max(1, Math.floor((gh + gap) / (ch + gap)));
  const rowsAll = Math.ceil(items.length / L.cols);
  L.scroll = Math.max(0, Math.min(L.scroll, rowsAll - L.rows));
  L.cellRects = [];
  items.forEach((it, i) => {
    const r = Math.floor(i / L.cols) - L.scroll, c = i % L.cols;
    if (r < 0 || r >= L.rows) return;
    const cx = gx + c * (cw + gap), cy = gy + r * (ch + gap), on = i === L.sel, soon = it.kind === 'soon', have = owned(it);
    const flash = L.flash && L.flash.tab === L.tab && L.flash.i === i && L.flash.t > 0;
    kit.box(cx * u, cy * u, cw * u, ch * u, flash ? '#1f5a48' : on ? K.on : K.tile, 5 * u, have ? '#35c98a' : on ? K.blue : null, u);
    kit.surface(cx * u, cy * u, cw * u, ch * u, true);
    if (you === 0) kit.box((cx + 3) * u, (cy + 3) * u, (cw - 6) * u, (imgH + 3) * u, K.night, 3 * u);   // (guns were made to be seen on dark)
    if (it.img) {
      const iw = artW(it.img), ih = artH(it.img), res = it.img.res ?? 1;
      const sc = Math.max(1, Math.floor(Math.min(2, (cw - 10) / iw, (imgH - 1) / ih) * u * res)) / (u * res);
      ctx.globalAlpha = soon ? 0.4 : 1;
      ctx.drawImage(it.img, Math.round((cx + (cw - iw * sc) / 2) * u), Math.round((cy + 4.5 + (imgH - ih * sc) / 2) * u), Math.round(iw * sc * u), Math.round(ih * sc * u));
      ctx.globalAlpha = 1;
    } else kit.text('?', (cx + cw / 2) * u, (cy + 8) * u, { color: '#c3cfec', align: 'center', raw: true, edge: false });
    small(it.name, cx + cw / 2, cy + ch - 9, soon ? K.faint : on ? '#a9c3ff' : K.text, { align: 'center', weight: 2, max: (cw - 6) * u });
    if (it.price !== undefined) small(\`$\${it.price}\`, cx + 6, cy + 5, (player.money ?? 0) >= it.price ? '#ffd25a' : '#ff8a98', { raw: true, edge: false, weight: 2 });
    L.cellRects.push(rectOf(cx, cy, cw, ch, i));
  });
  if (rowsAll > L.rows) {
    // a bar down the right: where in the list
    const bx = x0 + pw - 6, k = L.rows / rowsAll;
    kit.box(bx * u, gy * u, 3 * u, gh * u, K.soft, 1.5 * u);
    kit.box(bx * u, (gy + (gh * L.scroll) / rowsAll) * u, 3 * u, Math.max(8, gh * k) * u, '#4f66ad', 1.5 * u);
  }
  // what the picked one is
  const it = items[L.sel];
  if (!it) return;
  kit.text(it.name, gx * u, (y0 + ph - 25) * u, { size: 0.8, color: K.text });
  if (owned(it)) small('YOURS', gx + kit.width(it.name, { size: 0.8 }) / u + 8, y0 + ph - 24.5, K.green, { weight: 2 });
  let info = it.desc ?? '';
  if (it.kind === 'gun') {
    const d = it.def, dmg = Math.round(d.damage * DAMAGE * gunMul(d) * settings.dmg);
    info = \`\${(WEAPON_CLASSES.find((c) => c.cls === d.cls)?.label ?? d.cls).toUpperCase()}  -  DAMAGE \${dmg}\${d.pellets > 1 ? ' X' + d.pellets : ''}  -  \${Math.round(60 / d.fireInterval)} RPM\${d.auto ? ' AUTO' : ''}  -  MAG \${d.magSize}\`;
  } else if (it.kind === 'melee') info = \`MELEE  -  DAMAGE \${Math.round(it.def.damage * 1.5)}  -  REACH \${it.def.reach}  -  \${it.def.hands > 1 ? 'TWO HANDS' : 'ONE HAND'}\`;
  small(info, gx, y0 + ph - 13, K.muted, { max: (pw - 16 - you) * u });
}
// you, standing, in what you've got on (drawn once for each look)
let youFor = null, youPic = null;
function youNow() {
  if (youFor === settings.skin && youPic) return youPic;
  youFor = settings.skin;
  const [c, g] = makeCanvas(36, 44), f = emptyHanded('', settings.skin);
  f.reset(18, 43);
  f.onGround = true;
  f.facing = 1;
  f.aim = 0;
  f.gun = null; f.slot = 1;
  f.draw(g);
  youPic = c;
  return c;
}
`),
  main("  const text = (t, X, Y, col, size = 1) => drawText(ctx, String(t), Math.round(X * u), Math.round(Y * u), u * size, col);\n  const btn =", "  const text = (t, X, Y, col, size = 1) => kit.text(t, X * u, Y * u, { small: size === 1, size: size * 0.7, color: col, weight: 2 });\n  const btn ="),
  main("  const px = (X, Y, W, H, col) => { ctx.fillStyle = col; ctx.fillRect(Math.round(X * u), Math.round(Y * u), Math.round(W * u), Math.round(H * u)); };\n  const text = (t, X, Y, col, size = 1) => kit.text", "  const px = (X, Y, W, H, col) => kit.rect(X * u, Y * u, W * u, H * u, col);\n  const text = (t, X, Y, col, size = 1) => kit.text"),
  main(/      const sv = online\.servers\[trainServer\];\n[\s\S]*?(?=      btn\('tm:open')/, "      text('ANYONE IN THIS ROBLOX SERVER CAN COME IN', x, y + 30, '#e8ecd8');\n"),
  main("'A CODE IS 5 LETTERS AND NUMBERS - THE FIRST IS THE SERVER'", "'A CODE IS 5 LETTERS AND NUMBERS'"),
  ['arena/main.js', "{ small: true, color: KC.faint, align: 'right' });\n    y += bh + 5 * u;", "{ small: true, color: id === 'resume' ? '#cfe0ff' : KC.faint, raw: true, edge: false, align: 'right' });\n    y += bh + 5 * u;"],

  // ---------- the settings' gear, top right (Roblox keeps ESC for itself) ----------
  main("  kit.pointer(input, renderer.dpr);   // (what the mouse is over on the menus, what's clicked)\n", `  kit.pointer(input, renderer.dpr);   // (what the mouse is over on the menus, what's clicked)
  if (kit.click && (kit.click === 'gear' || kit.click.startsWith('pause:') || kit.click.startsWith('net-'))) input.mouse.down = false;   // (not a shot)
  if (kit.click === 'gear') {
    if (onMenu() || online.isScreen(state)) soundPanel = true; else input.pressed.add('Escape');
  }
`),
  main("  if (soundPanel) drawSoundPanel(u, W, H);\n", `  const menus = onMenu() || online.isScreen(state);
  if (!soundPanel && !locker && !picker && state !== 'shop' && state !== 'clan' && state !== 'match' && (menus || (!touch && !uiHidden))) kit.gear('gear', W - 26 * u, 6 * u, 20 * u);
  if (soundPanel) drawSoundPanel(u, W, H);
`),
  main("{ title: 'SOUND', note: 'M TO CLOSE' }", "{ title: onMenu() ? 'SETTINGS' : 'SOUND', note: 'M TO CLOSE' }"),
  // the maps' little pictures come made (tools/thumbs.js)
  main("  if (!mapThumbs.has(key)) {\n", "  if (!mapThumbs.has(key)) { const made = hostPicture(`maps/${key}`); if (made) mapThumbs.set(key, made); }\n  if (!mapThumbs.has(key)) {\n"),
  main("k = Math.min(1, 320 / sw), [c, g]", "k = Math.min(1, 240 / sw), [c, g]"),

  // ---------- the looks: the art's own (CRIMSON) and the drawn ones - none of its recolours ----------
  ['arena/skins.js', /  \{ key: 'ronin', name: 'RONIN'[\s\S]*?(?=  \/\/ looks put together from drawn parts)/, ''],
  ...Object.entries({ shade: 'raven', tide: 'mint', oak: 'blaze', sol: 'rook', neko: 'punk', ronin: 'drift', sakura: 'haze' })
    .map(([was, now]) => main(`bot: true, skin: '${was}' }`, `bot: true, skin: '${now}' }`)),
  net("['shade', 'tide', 'oak', 'sol', 'neko', 'ronin', 'sakura', 'admiral']", "['raven', 'mint', 'blaze', 'rook', 'punk', 'drift', 'haze', 'ace']"),
  // (a look of your own - 'my:...' - isn't one of the list's: kept as it is, as long as it's made of parts there are)
  main("vals.length ? !vals.some(([v]) => v === settings[k]) :", "vals.length ? !vals.some(([v]) => v === settings[k]) && !(k === 'skin' && skinOf(settings[k])) :"),
  // (training's stands: the drawn looks only, where they were - the row by the ladders is gone, its sign with it)
  ['arena/maps.js', "for (let i = 0; i < 22; i++) L.wardrobe.push({ x: i < 12 ? 5 + i * 1.6 : 53 + (i - 12) * 1.6, y: 36 });", "for (let i = 0; i < 10; i++) L.wardrobe.push({ x: 53 + i * 1.6, y: 36 });"],
  ['arena/maps.js', "{ x: 9.5, y: 31.6, text: 'WARDROBE - E: WEAR' }, { x: 59, y: 31.6, text: 'MORE LOOKS' }", "{ x: 59, y: 31.6, text: 'WARDROBE - E: WEAR' }"],
  ['arena/maps.js', "['WARDROBE', 14, 36]", "['WARDROBE', 70, 36]"],
  main("const sk = SKINS[i % SKINS.length],", "const sk = SKINS[1 + (i % (SKINS.length - 1))],"),
].filter((p) => p[3] !== 'gone');
