// A phone's screens: everything there is on a computer's, but for a thumb and a small screen - bigger all round, and what
// then doesn't fit in pages. (kit.js, lobby.js and touch.js have their own share of it.) See patches.js.
const main = (a, b, ...r) => ['arena/main.js', a, b, ...r], net = (a, b, ...r) => ['arena/online.js', a, b, ...r];
module.exports = [
  // ---------- how big ----------
  // On a phone the menus' unit is about two of the screen's own points (letters 9 tall, buttons 40 and more), as far as they
  // fit; over a fight, less: there it's the fight that's to be seen.
  main("const hudScale = () => Math.max(1, Math.floor(Math.min(renderer.width / 480, renderer.height / 295)));", `const plainScale = () => Math.max(1, Math.floor(Math.min(renderer.width / 480, renderer.height / 295)));
const menuScale = () => (touch ? Math.max(1, Math.min(1.9 * renderer.dpr, renderer.height / 203, (renderer.width - 2 * hostSafe(0)) / 375)) : plainScale());
const hudScale = () => (touch ? (['intro', 'fight', 'end', 'match', 'training'].includes(state) ? Math.max(1, Math.min(1.55 * renderer.dpr, menuScale())) : menuScale()) : plainScale());`),
  main("  kit.begin(ctx, u, W, H);\n", "  kit.begin(ctx, u, W, H, !!touch, menuScale());\n"),
  main("const TAP_SLACK = 12;", "const TAP_SLACK = 16;"),
  main("  scroll: () => !!locker || !!picker,\n", "  scroll: () => !!locker || !!picker || state === 'shop' || state === 'clan',\n"),
  // what's opened over a fight
  main("  if (paused) drawPause(ctx, u, W, H);\n", "  if (paused) kit.big((b) => drawPause(ctx, b, W, H));\n", 'all'),
  main("  if (state === 'match') drawMatch(ctx, u, W, H);\n", "  if (state === 'match') kit.big((b) => drawMatch(ctx, b, W, H));\n"),
  main("picking()) drawNextSkill(u, W, H);", "picking()) kit.big((b) => drawNextSkill(b, W, H));"),
  main("  if (soundPanel) drawSoundPanel(u, W, H);\n", "  if (soundPanel) kit.big((b) => drawSoundPanel(b, W, H));\n"),
  main("kit.gear('gear', W - 26 * u, 6 * u, 20 * u);", "{\n    // (a phone: in the lobby - the other screens fill it)\n    if (!touch) kit.gear('gear', W - 26 * u, 6 * u, 20 * u);\n    else if (state === 'lobby') kit.gear('gear', W - hostSafe(1) - 32 * u, 4 * u, 26 * u);\n  }"),
  // the fight's own, clear of the notch and the buttons in the corner
  main("(touch ? 100 : 30)", "(touch ? 96 + hostSafe(1) / u : 30)", 'all'),
  main("    let fx = W - 6 * u - width;\n", "    let fx = W - 6 * u - hostSafe(1) - width;\n"),
  main("x = W / u - w - 6, y = touch ? Math.round(84 *", "x = (W - hostSafe(1)) / u - w - 6, y = touch ? Math.round(106 *"),
  main("sub: 'TAB: GUNS, SKILLS - M: OPTIONS - LIVE FIRE, FAR RIGHT'", "sub: touch ? 'TAB: GUNS AND SKILLS - LIVE FIRE, FAR RIGHT' : 'TAB: GUNS, SKILLS - M: OPTIONS - LIVE FIRE, FAR RIGHT'"),
  main("m = f.adaptCast, x0 = 6 * u,", "m = f.adaptCast, x0 = 6 * u + hostSafe(-1),"),
  main("Math.floor((W - 20 * u + gap) / (t + gap))", "Math.floor((kit.room - 20 * u + gap) / (t + gap))"),
  main("  kit.text('LEFT / RIGHT CLICK: SOMEONE ELSE',", "  kit.text(touch ? 'TAP: SOMEONE ELSE' : 'LEFT / RIGHT CLICK: SOMEONE ELSE',"),

  // ---------- the volumes ----------
  main("pw = Math.min(W - 16 * u, 270 * u), rowH = 18 * u, ph = 26 * u + SOUND_ROWS.length * rowH + 30 * u,", "pw = Math.min(kit.room - 16 * u, (touch ? 330 : 270) * u), rowH = (touch ? 32 : 18) * u, ph = 26 * u + SOUND_ROWS.length * rowH + (touch ? 42 : 30) * u,"),
  main("note: 'M TO CLOSE' }", "note: touch ? '' : 'M TO CLOSE' }"),
  main("bh = 9 * u, blocks = 20;", "bh = (touch ? 20 : 9) * u, blocks = 20, mid = (bh - 9 * u) / 2;"),
  main("    kit.text(label, px + 8 * u, by + 1 * u,", "    kit.text(label, px + 8 * u, by + u + mid,"),
  main("px + pw - 8 * u, by + u, { color: v ?", "px + pw - 8 * u, by + u + mid, { color: v ?"),
  main("  kit.button('snd:close', px + 8 * u, y, pw - 16 * u, 16 * u, 'DONE', { kind: 'primary' });", "  kit.button('snd:close', px + 8 * u, y, pw - 16 * u, (touch ? 28 : 16) * u, 'DONE', { kind: 'primary' });"),

  // ---------- the menu over a fight, the end of a match ----------
  main("  let y = kit.panel(px, py, pw, ph, { title: 'PAUSED' });\n", `  if (touch) {
    // (two across, each as big as a thumb)
    const tw = Math.min(kit.room - 12 * u, 360 * u), th = 30 * u, gap = 5 * u, rows = Math.ceil((items.length + 1) / 2), all = 26 * u + rows * (th + gap), x0 = Math.round(W / 2 - tw / 2), y0 = Math.round(H / 2 - all / 2), bw = (tw - 16 * u - gap) / 2;
    const top = kit.panel(x0, y0, tw, all, { title: 'PAUSED' });
    items.forEach(([id, label], i) => {
      const n = i === 0 ? 0 : i + 1;   // (RESUME: a row of its own)
      kit.button(\`pause:\${id}\`, x0 + 8 * u + (n % 2) * (bw + gap), top + Math.floor(n / 2) * (th + gap), i === 0 ? tw - 16 * u : bw, th, label.replace(' (TAB)', ''), { kind: i === 0 ? 'primary' : 'normal' });
    });
    return;
  }
  let y = kit.panel(px, py, pw, ph, { title: 'PAUSED' });
`),
  main("  const pw = Math.min(W - 16 * u, 320 * u), rowH = 11 * u, ph = 26 * u + 24 * u + 12 * u + rows.length * rowH + 30 * u;", "  const bh = (touch ? 26 : 18) * u, pw = Math.min(kit.room - 16 * u, (touch ? 350 : 320) * u), rowH = Math.min(11 * u, (H - 76 * u - bh) / Math.max(1, rows.length)), ph = 26 * u + 24 * u + 12 * u + rows.length * rowH + 12 * u + bh;"),
  main("py = Math.max(8 * u, Math.round(H / 2 - ph / 2));\n  let y = kit.panel(px, py, pw, ph, { title: 'MATCH OVER' });", "py = Math.max((touch ? 2 : 8) * u, Math.round(H / 2 - ph / 2));\n  let y = kit.panel(px, py, pw, ph, { title: 'MATCH OVER' });"),
  main("kit.button('back-room', px + 8 * u, y, pw - 16 * u, 18 * u,", "kit.button('back-room', px + 8 * u, y, pw - 16 * u, bh,"),
  main("kit.button('rematch', px + 8 * u, y, bw, 18 * u,", "kit.button('rematch', px + 8 * u, y, bw, bh,"),
  main("kit.button('setup', px + 8 * u + bw + 6 * u, y, bw, 18 * u,", "kit.button('setup', px + 8 * u + bw + 6 * u, y, bw, bh,"),
  main("kit.button('menu', px + 8 * u + (bw + 6 * u) * 2, y, bw, 18 * u,", "kit.button('menu', px + 8 * u + (bw + 6 * u) * 2, y, bw, bh,"),

  // ---------- a match with bots: its settings in two pages ----------
  main("function drawTitle(ctx, u, W, H) {\n", "let menuPage = 0;   // (a phone: which of the two)\nconst PAGE_ROWS = 7;\nfunction drawTitle(ctx, u, W, H) {\n"),
  main("  const pw = Math.min(W - 16 * u, 440 * u), px = Math.round(W / 2 - pw / 2);\n  let y = 10 * u;\n  kit.text('PLAY WITH BOTS', W / 2, y, { size: 2, color: '#ffffff', align: 'center' });\n  y += 21 * u;\n", "  const pw = Math.min(kit.room - (touch ? 8 : 16) * u, 440 * u), px = Math.round(W / 2 - pw / 2);\n  let y = (touch ? 4 : 10) * u;\n  if (!touch) {\n    kit.text('PLAY WITH BOTS', W / 2, y, { size: 2, color: '#ffffff', align: 'center' });\n    y += 21 * u;\n  }\n"),
  main("const rows = Math.ceil(OPTIONS.length / 2), rowH = 12 * u,", "const rows = touch ? PAGE_ROWS : Math.ceil(OPTIONS.length / 2), rowH = (touch ? 20 : 12) * u,"),
  main("{ title: 'ROOM SETUP', note: 'CLICK A SIDE, OR A / D, TO CHANGE' }", "{ title: touch ? 'PLAY WITH BOTS' : 'ROOM SETUP', note: touch ? (MODES[settings.mode] ?? MODES.ffa).desc : 'CLICK A SIDE, OR A / D, TO CHANGE' }"),
  main("    const c = Math.floor(i / rows), r = i % rows;\n    let shown = vals", "    const at = touch ? i - menuPage * rows * 2 : i;\n    if (at < 0 || at >= rows * 2) return;\n    const deep = touch ? Math.min(rows, Math.ceil((OPTIONS.length - menuPage * rows * 2) / 2)) : rows, c = Math.floor(at / deep), r = at % deep;\n    let shown = vals"),
  main("  y += ph + 4 * u;\n  kit.text((MODES[settings.mode] ?? MODES.ffa).desc,", `  y += ph + 4 * u;
  if (touch) {
    const bh = 25 * u, pages = Math.ceil(OPTIONS.length / (rows * 2));
    kit.button('back', px, y, 82 * u, bh, 'BACK', { kind: 'danger' });
    kit.button('page', px + 88 * u, y, pw - 232 * u, bh, menuPage + 1 < pages ? 'MORE SETTINGS' : 'FIRST SETTINGS');
    kit.button('start', px + pw - 138 * u, y, 138 * u, bh, 'START MATCH', { kind: 'primary' });
    return drawPicker();
  }
  kit.text((MODES[settings.mode] ?? MODES.ffa).desc,`),
  main("function titleInput() {\n", "function titleInput() {\n  if (kit.click === 'page') { menuPage = (menuPage + 1) % Math.ceil(OPTIONS.length / (PAGE_ROWS * 2)); return; }\n"),
  main("  picker.cols = kit.mapChoices(picker.id, picker.title, picker.items, picker.current, picker.sel);\n", "  picker.view = kit.mapChoices(picker.id, picker.title, picker.items, picker.current, picker.sel, picker.top);\n  picker.cols = picker.view.cols;\n"),

  // ---------- the wardrobe, the armory ----------
  // (the armory's in a fight's size: it has fifteen tabs)
  main("  const u = touch ? Math.max(hu, Math.floor(Math.min(W / 440, H / 236))) : hu, ku = kit.u;\n  kit.u = u;\n  try { drawLockerAt(ctx, u, W, H); } finally { kit.u = ku; }\n", `  if (locker.use === 'all') return drawLockerAt(ctx, hu, W, H);
  kit.big((b) => drawLockerAt(ctx, b, W, H));
`),
  main("  const you = L.use === 'closet' ? 92 : 0;", "  const thumb = !!touch, tabH = thumb ? (L.use === 'all' ? 17 : 20) : 13, foot = thumb && L.use === 'closet' ? 8 : 32;\n  const you = L.use === 'closet' ? (thumb ? 82 : 92) : 0;"),
  main("const Wd = W / u, Hd = H / u, pw = Math.min(Wd - 16, 420 + you), ph = Math.min(Hd - 16, L.use === 'all' ? 276 : 246);", "const Wd = W / u, Hd = H / u, pw = Math.min(kit.room / u - (thumb ? 8 : 16), 420 + you), ph = Math.min(Hd - (thumb ? 8 : 16), L.use === 'all' ? 276 : 246);"),
  main("  kit.button('lk:close', (x0 + pw - 24) * u, (y0 + 4) * u, 18 * u, 15 * u, 'X', { kind: 'danger' });\n", "  if (thumb) kit.shut('lk:close', x0 * u, y0 * u, pw * u);\n  else kit.button('lk:close', (x0 + pw - 24) * u, (y0 + 4) * u, 18 * u, 15 * u, 'X', { kind: 'danger' });\n"),
  // (a phone: all of them in one row if they'll go)
  main("  L.tabRects = [];\n  L.tabs.forEach((t, i) => {\n", "  L.tabRects = [];\n  const words = L.tabs.reduce((a, t) => a + kit.width(t.label, { small: true, weight: 2 }) / u + 3, 0), tabPad = thumb && L.use !== 'all' ? Math.max(9, Math.min(20, (x0 + pw - 7 - gx - words) / L.tabs.length)) : 12;\n  L.tabs.forEach((t, i) => {\n"),
  main("const sc = Math.max(1, Math.floor(Math.min(2, (cw - 10) / iw, (imgH - 1) / ih) * u * res)) / (u * res);", "const fits = Math.min(2, (cw - 10) / iw, (imgH - 1) / ih), sc = thumb ? fits : Math.max(1, Math.floor(fits * u * res)) / (u * res);"),
  main("w = kit.width(t.label, { small: true, weight: 2 }) / u + 12;\n    if (tx + w > x0 + pw - 8) { tx = gx; ty += 15; }", "w = kit.width(t.label, { small: true, weight: 2 }) / u + tabPad;\n    if (tx + w > x0 + pw - 8) { tx = gx; ty += tabH + (thumb ? 3 : 2); }"),
  main("    kit.box(tx * u, ty * u, w * u, 13 * u, on ? K.blue : K.soft, 6.5 * u);\n    kit.text(t.label, (tx + w / 2) * u, (ty + 4.1) * u,", "    kit.box(tx * u, ty * u, w * u, tabH * u, on ? K.blue : K.soft, 6.5 * u);\n    kit.text(t.label, (tx + w / 2) * u, (ty + 4.1 + (tabH - 13) / 2) * u,"),
  main("    L.tabRects.push(rectOf(tx, ty, w, 13, i));", "    L.tabRects.push(rectOf(tx, ty, w, tabH, i));"),
  main("drawTrainTab(L.tabs[L.tab].custom, ctx, u, x0 + 8, ty + 21, pw - 16, y0 + ph - 8 - (ty + 21)); return; }", "drawTrainTab(L.tabs[L.tab].custom, ctx, u, x0 + 8, ty + tabH + 8, pw - 16, y0 + ph - 8 - (ty + tabH + 8)); return; }"),
  main("gap = 4, gy = ty + 18, gh = y0 + ph - 32 - gy, gw = pw - 18 - you;\n  L.cols = Math.max(1, Math.floor((gw + gap) / (76 + gap)));", "gap = 4, gy = ty + tabH + 5, gh = y0 + ph - foot - gy, gw = pw - 18 - you;\n  L.cols = Math.max(1, Math.floor((gw + gap) / ((thumb && you ? 64 : 76) + gap)));"),
  main("  const it = items[L.sel];\n  if (!it) return;\n  kit.text(it.name, gx * u,", "  const it = items[L.sel];\n  if (!it || foot < 32) return;\n  kit.text(it.name, gx * u,"),

  // ---------- finding a room, and in it ----------
  net("function drawLobby(k, u, W, H) {\n", `// (a phone: the list, and three big buttons under it)
function drawLobbyTouch(k, u, W, H) {
  const L = N.lobby, list = L?.list ?? [], pw = Math.min(k.room - 8 * u, 440 * u), px = Math.round(W / 2 - pw / 2), y = 4 * u, foot = 26 * u, ph = H - y - foot - 8 * u;
  const rowH = 24 * u, rows = Math.max(1, Math.floor((ph - 34 * u) / rowH)), pages = Math.max(1, Math.ceil(list.length / rows)), asking = performance.now() - N.listAsked < 500;
  N.listPages = pages;
  const page = Math.min(pages - 1, N.listPage ?? 0), cy = k.panel(px, y, pw, ph, { title: 'FIND A ROOM', keep: 150 * u });
  k.button('refresh', px + pw - 70 * u, y + 3 * u, 64 * u, 17 * u, asking ? 'WAIT...' : 'REFRESH', { size: 0.85, disabled: asking });
  if (pages > 1) k.button('list-page', px + pw - 140 * u, y + 3 * u, 64 * u, 17 * u, \`PAGE \${page + 1}/\${pages}\`, { size: 0.85 });
  const col = { name: px + 22 * u, mode: px + pw * 0.47, map: px + pw * 0.59, n: px + pw * 0.77, st: px + pw * 0.86 };
  for (const [key, label] of [['name', 'ROOM NAME'], ['mode', 'MODE'], ['map', 'MAP'], ['n', 'IN IT'], ['st', 'STATE']]) k.text(label, col[key], cy + 3 * u, { small: true, color: K.faint });
  for (let i = 0; i < rows; i++) {
    const r = list[page * rows + i], ry = cy + 11 * u + i * rowH, ty = ry + (rowH - 9 * u) / 2;
    k.rect(px + 5 * u, ry, pw - 10 * u, rowH - 2 * u, r ? K.tile : 'rgba(0, 0, 0, 0.15)');
    if (!r) continue;
    const full = r.n >= r.max, st = full ? 'WATCH' : r.playing ? 'PLAYING' : 'JOIN';
    if (r.lock) drawLock(k, u, px + 11 * u, ty);
    k.text(String(r.name).slice(0, 20), col.name, ty, { color: K.text, max: pw * 0.4 });
    k.text(MODE_NAME[r.mode] ?? r.mode, col.mode, ty, { color: K.muted, max: pw * 0.11 });
    k.text(String(r.map).toUpperCase().slice(0, 9), col.map, ty, { color: K.muted, max: pw * 0.17 });
    k.text(\`\${r.n}/\${r.max}\`, col.n, ty, { color: full ? K.red : K.green });
    k.text(st, col.st, ty, { color: st === 'WATCH' ? K.gold : st === 'JOIN' ? K.green : K.red, max: pw * 0.12 });
    k.hit(\`room:\${r.host}\`, px + 5 * u, ry, pw - 10 * u, rowH - 2 * u);
  }
  if (!list.length) k.text('NO ROOMS YET - MAKE THE FIRST ONE', W / 2, cy + 11 * u + rowH * 1.4, { color: K.muted, align: 'center', max: pw - 20 * u });
  const bw = Math.floor((pw - 12 * u) / 3), by = y + ph + 4 * u;
  k.button('servers', px, by, bw, foot, 'BACK', { kind: 'danger' });
  k.button('quick', px + bw + 6 * u, by, bw, foot, 'QUICK JOIN');
  k.button('create', px + (bw + 6 * u) * 2, by, bw, foot, 'CREATE ROOM', { kind: 'primary' });
  if (N.creating) drawCreateBox(k, u, W, H);
  else if (N.joinAsk) drawPassBox(k, u, W, H);
}
// (a phone: who's in it, and its rules, a page each - as many of the rules' as they take)
let roomPage = 0;
function drawRoomTouch(k, u, W, H) {
  const host = N.mode === 'host', me = N.members.find((m) => m.id === myId()), settings = host ? A.settings : (N.hostSettings ?? A.settings), teams = settings.mode === 'teams';
  const pw = Math.min(k.room - 8 * u, 440 * u), px = Math.round(W / 2 - pw / 2), gap = 4 * u, foot = 26 * u, y = 4 * u, ph = H - y - foot - 8 * u, colW = Math.floor((pw - 16 * u - gap) / 2);
  const opts = A.OPTIONS.map((o, i) => [o, i]).filter(([o]) => o[0] !== 'bots' && o[0] !== 'myskill' && o[0] !== 'skin');
  const head = host ? 23 * u : 0, rows = Math.max(1, Math.floor((ph - 26 * u - head) / (20 * u))), rowH = Math.min(24 * u, (ph - 26 * u - head) / rows), tabs = ['PLAYERS'];
  for (let i = 0; i * rows * 2 < opts.length; i++) tabs.push(i ? 'MORE' : 'RULES');
  roomPage = Math.min(roomPage, tabs.length - 1);
  const tw = 56 * u, cy = k.panel(px, y, pw, ph, { title: N.roomName, keep: tabs.length * (tw + 3 * u) }) + 3 * u;
  tabs.forEach((label, i) => k.button(\`rp:\${i}\`, px + pw - 5 * u - (tabs.length - i) * (tw + 3 * u) + 3 * u, y + 3 * u, tw, 17 * u, label, { size: 0.85, kind: i === roomPage ? 'primary' : 'normal' }));
  if (roomPage > 0) {
    if (host) {
      const hw = Math.floor((pw - 16 * u - gap) / 2);
      if (N.edit === 'room') field(k, u, 'room', px + 8 * u, cy, hw, 19 * u, N.roomName, true);
      else k.button('rename', px + 8 * u, cy, hw, 19 * u, 'RENAME ROOM', { size: 0.85 });
      if (N.edit === 'pass') field(k, u, 'pass', px + 8 * u + hw + gap, cy, hw, 19 * u, N.pass, true);
      else k.button('roompass', px + 8 * u + hw + gap, cy, hw, 19 * u, N.pass ? \`PASSWORD: \${N.pass}\` : 'PASSWORD: NONE', { size: 0.85, selected: !!N.pass });
    }
    const shown = opts.slice((roomPage - 1) * rows * 2, roomPage * rows * 2), deep = Math.ceil(shown.length / 2);
    shown.forEach(([[key, label, vals], oi], n) => {
      const shown = vals.find(([v]) => v === settings[key])?.[1] ?? '?', ox = px + 8 * u + Math.floor(n / deep) * (colW + gap), oy = cy + head + (n % deep) * rowH, h = rowH - 2 * u;
      if (key === 'botskill') k.select('pick-botskill', ox, oy, colW, h, label, settings.skills ? shown : 'OFF', { enabled: host && !!settings.skills });
      else if (key === 'map') k.select('pick-map', ox, oy, colW, h, label, shown, { enabled: host });
      else if (key === 'banGuns' || key === 'banSkills') k.select(\`pick-ban:\${key}\`, ox, oy, colW, h, label, A.banShown(settings[key]), { enabled: host });
      else k.stepper(\`opt:\${oi}\`, ox, oy, colW, h, label, shown, { enabled: host });
    });
  } else drawSeatsTouch(k, u, W, px, cy, pw, y + ph - 4 * u - cy, colW, gap, host, teams);
  // your skill; ready / start; leave
  const by = y + ph + 4 * u, info = A.SKILL_INFO.find((x) => x.key === N.skill), sk = (settings.banSkills ?? []).includes(N.skill) ? 'BANNED' : A.skillName(N.skill);
  const sw = Math.floor(pw * 0.4), lw = Math.floor(pw * 0.2), bx = px + sw + 6 * u, bw = pw - sw - lw - 12 * u, allReady = seated().every((m) => m.ready);
  k.select('pick-skill', px, by, sw, foot, 'SKILL', settings.skills ? sk : 'OFF', { img: settings.skills ? info?.img : null });
  if (host) k.button('start', bx, by, bw, foot, allReady ? 'START' : 'NOT ALL READY', { kind: 'primary', disabled: !allReady });
  else if (N.playing && N.out) k.button(canJoin() ? 'watch-join' : 'watch-match', bx, by, bw, foot, canJoin() ? 'JOIN' : 'WATCH THE MATCH', { kind: 'primary' });
  else if (seatOf(myId()) < 0) k.button('ready', bx, by, bw, foot, 'WATCHING', { disabled: true });
  else k.button('ready', bx, by, bw, foot, me?.ready ? 'READY!' : 'READY', { kind: me?.ready ? 'normal' : 'primary', selected: !!me?.ready });
  k.button('leave', px + pw - lw, by, lw, foot, 'LEAVE', { kind: 'danger' });
}
// the eight places, four down each side
function drawSeatsTouch(k, u, W, px, y0, pw, h, colW, gap, host, teams) {
  const watch = watchers(), slotH = Math.min(32 * u, (h - 28 * u) / 4), mySide = seatOf(myId()) >= 0 ? teamOf(seatOf(myId())) : -1;
  const sides = [['BLUE TEAM', K.blue, 'rgba(59, 120, 255, 0.25)'], ['RED TEAM', K.red, 'rgba(255, 90, 114, 0.22)']];
  if (teams) sides.forEach(([label, c, tint], t) => {
    const cx = px + 8 * u + t * (colW + gap), n = N.slots.filter((x, j) => teamOf(j) === t && (x.k === 'p' || x.k === 'bot')).length;
    k.box(cx, y0, colW, 16 * u, tint, 4 * u);
    const lw = k.text(label, cx + 6 * u, y0 + 4.5 * u, { color: c });
    k.text(\`\${n}/4\`, cx + 12 * u + lw, y0 + 5.5 * u, { small: true, color: K.muted });
    if (mySide === t) k.text('YOUR SIDE', cx + colW - 6 * u, y0 + 5.5 * u, { small: true, color: c, align: 'right' });
    else if (N.slots.some((x, j) => teamOf(j) === t && x.k === 'open')) k.button(\`team:\${t}\`, cx + colW - 62 * u, y0, 62 * u, 16 * u, 'JOIN', { size: 0.85 });
  });
  else {
    const n = N.slots.filter((x) => x.k === 'p' || x.k === 'bot').length;
    k.box(px + 8 * u, y0, pw - 16 * u, 16 * u, 'rgba(255, 184, 74, 0.16)', 4 * u);
    const lw = k.text('FREE FOR ALL', px + 14 * u, y0 + 4.5 * u, { color: K.gold });
    k.text(\`\${n}/8\`, px + 20 * u + lw, y0 + 5.5 * u, { small: true, color: K.muted });
  }
  const cy = y0 + 19 * u;
  for (let i = 0; i < SLOTS; i++) {
    const c = Math.floor(i / 4), sx = px + 8 * u + c * (colW + gap), sy = cy + (i % 4) * slotH, x = N.slots[i] ?? { k: 'closed' }, mine = x.k === 'p' && x.id === myId(), sh = slotH - 3 * u;
    const side = teams ? (c ? K.red : K.blue) : null, isHost = x.k === 'p' && N.room?.hostId === x.id, person = x.k === 'p' ? N.members.find((o) => o.id === x.id) : null;
    k.box(sx, sy, colW, sh, mine ? 'rgba(255, 184, 74, 0.2)' : x.k === 'closed' ? 'rgba(0, 0, 0, 0.25)' : K.tile, 4 * u);
    k.box(sx, sy, 3 * u, sh, x.k === 'p' || x.k === 'bot' ? side ?? (mine ? K.gold : LOOKS[i].color) : K.edge, u);
    // the host's buttons, at the right (KICK and HOST ask SURE? first)
    let right = sx + colW - 3 * u;
    const acts = !host ? [] : x.k === 'p' ? (isHost || N.playing ? [] : [[\`mkhost:\${i}\`, 'HOST'], [\`kick:\${i}\`, 'KICK']]) : x.k === 'open' ? [[\`set:\${i}:closed\`, 'CLOSE'], [\`set:\${i}:bot\`, 'ADD BOT']] : x.k === 'closed' ? [[\`set:\${i}:open\`, 'OPEN'], [\`set:\${i}:bot\`, 'ADD BOT']] : [[\`set:\${i}:closed\`, 'CLOSE'], [\`set:\${i}:open\`, 'REMOVE']];
    for (const [id, label] of acts) {
      const ask = x.k === 'p' && asking(id), t = ask ? 'SURE?' : label, bw = k.width(t, { small: true, weight: 2 }) + 13 * u;
      k.button(id, right - bw, sy + 3 * u, bw, sh - 6 * u, t, { small: true, kind: ask || label === 'KICK' ? 'danger' : 'normal' });
      right -= bw + 3 * u;
    }
    const tx = sx + 8 * u, room = right - tx - 3 * u, mid = sy + (sh - 7 * u) / 2;
    if (x.k === 'p') {
      const tag = isHost ? 'HOST' : person?.ready ? 'READY' : 'NOT READY';
      const nw = k.text(person ? hostClan.tag(person.id) + person.name : '...', tx, sy + sh / 2 - 9.5 * u, { color: '#ffffff', max: room - (isHost ? 11 * u : 0) });
      if (isHost) drawCrown(k, u, tx + nw + 4 * u, sy + sh / 2 - 9.5 * u);
      const gw = k.text(tag, tx, sy + sh / 2 + 2 * u, { small: true, weight: 2, color: isHost ? K.gold : person?.ready ? K.green : K.red });
      k.text(SKILLS.find(([s]) => s === person?.skill)?.[1] ?? 'NO SKILL', tx + gw + 6 * u, sy + sh / 2 + 2 * u, { small: true, color: K.teal, max: Math.max(u, room - gw - 6 * u) });
    } else {
      const bots = N.slots.slice(0, i).filter((o) => o.k === 'bot').length;
      k.text(x.k === 'bot' ? \`BOT \${BOT_NAMES[bots]}\` : x.k === 'open' ? (host || mySide < 0 ? 'OPEN' : 'OPEN - CLICK TO MOVE') : 'CLOSED', tx, mid, { color: x.k === 'bot' ? K.text : x.k === 'open' ? K.muted : K.faint, max: room });
    }
    k.hit(\`slot:\${i}\`, sx, sy, colW, sh);
  }
  const line = watch.length ? \`WATCHING: \${watch.map((m) => m.name).join(', ')}\` : host ? '' : N.playing ? 'A MATCH IS GOING ON' : 'WAITING FOR THE HOST TO START';
  if (line) k.text(line, W / 2, cy + 4 * slotH + u, { small: true, color: K.muted, align: 'center', max: pw - 20 * u });
}
function drawLobby(k, u, W, H) {
  if (k.touch) return drawLobbyTouch(k, u, W, H);
`),
  net("function drawRoom(k, u, W, H) {\n", "function drawRoom(k, u, W, H) {\n  if (k.touch) return drawRoomTouch(k, u, W, H);\n"),
  net("    if (click?.startsWith('set:') && host) {", "    if (click?.startsWith('rp:')) roomPage = +click.slice(3);\n    else if (click?.startsWith('set:') && host) {"),
  net("    } else if (click === 'refresh' ||", "    } else if (click === 'list-page') N.listPage = ((N.listPage ?? 0) + 1) % (N.listPages ?? 1);\n    else if (click === 'refresh' ||"),
  // (the boxes over the lobby: their buttons)
  net("cy + 27 * u, { small: true, color: K.faint });", "cy + 27 * u, { small: true, color: K.faint, max: pw - 16 * u });"),
  net("26 * u + 94 * u);", "26 * u + (k.touch ? 102 : 94) * u);"),
  net("cy, bw, 18 * u, 'CREATE'", "cy, bw, (k.touch ? 26 : 18) * u, 'CREATE'"),
  net("cy, bw, 18 * u, 'CANCEL'", "cy, bw, (k.touch ? 26 : 18) * u, 'CANCEL'"),
  net("26 * u + 60 * u);", "26 * u + (k.touch ? 68 : 60) * u);"),
  net("y + 34 * u, bw, 18 * u, 'JOIN'", "y + 34 * u, bw, (k.touch ? 26 : 18) * u, 'JOIN'"),
  net("y + 34 * u, bw, 18 * u, 'CANCEL'", "y + 34 * u, bw, (k.touch ? 26 : 18) * u, 'CANCEL'"),
  // the menu in a game with others
  net("  k.shade(0.65);\n  const host = N.mode === 'host', reset = canReset(),", "  k.big((b) => drawNetMenu(k, b, W, H));\n}\nfunction drawNetMenu(k, u, W, H) {\n  k.shade(0.65);\n  const bh = (k.touch ? 25 : 18) * u, host = N.mode === 'host', reset = canReset(),"),
  net("pw = 220 * u, ph = 26 * u + 16 * u + (reset ? 5 : 4) * 23 * u + 10 * u,", "pw = (k.touch ? 280 : 220) * u, ph = 26 * u + 16 * u + (reset ? 5 : 4) * (bh + 5 * u) + 10 * u,"),
  net("y, pw - 16 * u, 18 * u,", "y, pw - 16 * u, bh,", 'all'),
  net("  y += 23 * u;\n", "  y += bh + 5 * u;\n", 'all'),
  net("  y += 21 * u;\n  k.text(host ? 'CLOSING", "  y += bh + 3 * u;\n  k.text(host ? 'CLOSING"),
];
