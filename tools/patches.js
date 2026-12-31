// Changes made to the original's JavaScript before it's turned into Luau: [module, find, replace].
// Each `find` has to be there exactly once (or, with 'all', at least once) - the build says so if the original has moved on.
module.exports = [
  // no files to fetch: the editor's guns come with the build, if there are any
  ['combat/customguns.js', /async function load\(\) \{[\s\S]*?\n\}\n/, 'function load() { return []; }\n'],
  ['combat/customguns.js', 'await load()', 'load()'],
  ['engine/pixel.js', /export function loadImage\(src\) \{[\s\S]*?\n\}\n/, 'export function loadImage(src) { return hostImage(src); }\n'],
];
// the screen's drawn at one pixel to a world pixel, and Roblox scales it up (see host.client.luau for how big it is)
module.exports.push(
  ['engine/renderer.js', 'this.fitScale = Math.max(2, ', 'this.fitScale = Math.max(1, '],
  ['arena/main.js', 'const hudScale = () => Math.max(2, ', 'const hudScale = () => Math.max(1, '],
);
// letters of a string, one by one (Luau's strings can't be indexed; where the types don't say it's a string, say so here)
module.exports.push(
  ['arena/level.js', "if (bits[i] === '1')", "if (bits.charAt(i) === '1')"],
  ['combat/gunart.js', "rows[y][x] ?? '.'", "(rows[y].charAt(x) || '.')"],
);
// Roblox keeps ESC for its own menu: M does its work (host.client.luau), and the words on the screen say so
for (const m of ['arena/main.js', 'arena/online.js', 'arena/maps.js']) module.exports.push([m, /\bESC\b/g, 'M', 'all']);
module.exports.push(
  // the cards along the top start clear of Roblox's own button in the corner
  ['arena/main.js', "if ((Wd - 12 - 8 * (n - 1)) / n < 70) return drawMiniCards(ctx, u, Wd, ours, theirs);", "const HL = Math.max(6, hostInset() / u);\n  if ((Wd - 6 - HL - 8 * (n - 1)) / n < 70) return drawMiniCards(ctx, u, Wd, ours, theirs);"],
  ['arena/main.js', "Math.floor((Wd - 12 - gap * (n - 1)) / n)", "Math.floor((Wd - 6 - HL - gap * (n - 1)) / n)", 'all'],
  ['arena/main.js', "const n = ours.length + theirs.length, gap = 4,", "const HL = Math.max(6, hostInset() / u), n = ours.length + theirs.length, gap = 4,"],
  ['arena/main.js', "place.set(f, 6 + i * (CW + gap))", "place.set(f, HL + i * (CW + gap))", 'all'],
  // a name others will see goes through Roblox's filter first
  ['arena/online.js', "function finishEdit(keep, enter = false) {\n  const v = N.draft.trim(), what = N.edit;\n  N.edit = null;\n  if (!keep) return;\n",
    "async function finishEdit(keep, enter = false) {\n  let v = N.draft.trim();\n  const what = N.edit;\n  N.edit = null;\n  if (!keep) return;\n  if (v && (what === 'name' || what === 'room' || what === 'crname')) v = hostFilter(v);\n"],
  ['arena/online.js', "'FREE - PICK THE ONE YOUR FRIENDS PICK'", "'YOU PLAY WITH THOSE IN THE SAME ROBLOX SERVER'"],
  ['arena/online.js', "t.direct ? 'DIRECT' : 'PHOTON'", "'ROBLOX'"],
);
// ---------- the parts that would be slow on Roblox, done another way ----------
module.exports.push(
  // the level's still light and the haze in the beams: pictures made once (see tools/luau/arena__light.js)
  ['arena/light.js', "export class Lights {", "function stillTiles(lights, what, x, y, w, h, draw) {}\nfunction acidOf(L) { if (!L._acid) { L._acid = []; for (let cx = 0; cx < L.w; cx++) for (let cy = 0; cy < L.h; cy++) if (L.get(cx, cy) === ACID) L._acid.push([cx, cy]); } return L._acid; }\nexport class Lights {"],
  ['arena/light.js', "    ctx.globalAlpha = 0.13;\n    for (const l of this.lamps) if (l.on) ctx.drawImage(l.sprite.img, Math.round(l.x - l.sprite.ox), Math.round(l.y - l.sprite.oy));\n",
    "    stillTiles(this, 'haze', this.at.x, this.at.y, this.at.w, this.at.h, (c, x, y) => ctx.drawImage(c, x, y));\n"],
  ['arena/light.js', "  glow(ctx, time) {\n    const L = this.level;", "  glow(ctx, time, r) {\n    const L = this.level;\n    this.at = { x: r.left, y: r.top, w: r.viewW, h: r.viewH };"],
  ['arena/light.js', "    for (let cx = 0; cx < L.w; cx++) for (let cy = 0; cy < L.h; cy++) {\n      if (L.get(cx, cy) !== ACID) continue;\n", "    for (const [cx, cy] of acidOf(L)) {\n"],
  ['arena/main.js', "game.lights.glow(ctx, time);", "game.lights.glow(ctx, time, renderer);"],
  // the glowing fittings go on the wall before anyone's drawn in front of them, rather than being cut round them after
  ['arena/main.js', "  ctx.drawImage(level.front, 0, 0);\n", "  game.lights.glowDeco(ctx, time);\n"],
  // the level's back and front: one picture
  ['arena/level.js', "    const [back, bg] = makeCanvas(PW, PH);\n", "    const [back, bg] = makeCanvas(PW, PH);\n    bg.fillStyle = '#05080a';\n    bg.fillRect(0, 0, PW, PH);\n"],
  ['arena/level.js', "const [front, ft] = makeCanvas(PW, PH);", "const front = back, ft = bg;"],
  ['arena/main.js', "  drawDecoGlow(ctx, time);\n", ""],
);
module.exports.push(
  // the hands of the goddess: each a picture, made once for the way it's turned and held
  ['arena/guanyin.js', "function hand(ctx, hx, hy, ha, spread, curl, side) {", `function hand(ctx, hx, hy, ha, spread, curl, side) {
  const a = Math.round(ha * 8), s = Math.round(clamp(spread) * 3), u = Math.round(clamp(curl) * 3);
  const c = hostKeep('hand' + a + ',' + s + ',' + u + ',' + side, 64, 64, (g) => handPaint(g, 32, 32, a / 8, s / 3, u / 3, side));
  ctx.drawImage(c, Math.round(hx) - 32, Math.round(hy) - 32);
}
function handPaint(ctx, hx, hy, ha, spread, curl, side) {`],
);
// ---------- online: null and nothing are the same in Lua, so where the difference is sent, null is hostNull ----------
{
  const o = (a, b, ...r) => ['arena/online.js', a, b, ...r];
  module.exports.push(
    o("let A = null;   // what this needs", "const val = (v) => (v === hostNull ? null : v);\n// (settings that can be null: '-' on the way)\nconst CAN_BE_NULL = ['myskill', 'botskill'];\nconst packed = (s) => { const o = { ...s }; for (const k of CAN_BE_NULL) if (o[k] === null || o[k] === undefined) o[k] = '-'; return o; };\nconst unpacked = (s) => { const o = { ...s }; for (const k of CAN_BE_NULL) if (o[k] === '-') o[k] = null; return o; };\nconst takeSettings = (s) => { const o = unpacked(s); for (const k of CAN_BE_NULL) A.settings[k] = null; Object.assign(A.settings, o); };\nlet A = null;   // what this needs"),
    // (Roblox has room for a good deal more a second than Photon: twice as often, or half as often again in a full room)
    o("(N.members.length > 5 ? 1 / 20 : 1 / 30);\nconst ctl", "(N.members.length > 4 ? 1 / 30 : 1 / 60);\nconst ctl"),
    o("?.open ? STEP : N.members.length > 5 ? 1 / 20 : 1 / 30);", "?.open ? STEP : N.members.length > 4 ? 1 / 30 : STEP);"),
    o("const DELAY_MIN = 0.035", "const DELAY_MIN = 0.025"),
    // (our commands go a way that doesn't wait for one that's been lost: so each time, all that the host hasn't said it has)
    o("  N.room.ctl.send({ c: N.out_, v: Math.round(then * 1000) }, { target: N.room.hostId });\n  N.out_ = [];",
      "  N.unheard = (N.unheard ?? []).filter((x) => x.seq > N.ack && x.seq > N.lastSeq - 58).concat(N.out_);\n  N.room.ctl.send({ c: N.unheard.map((x) => x.enc), v: Math.round(then * 1000) }, { target: N.room.hostId });\n  N.out_ = [];"),
    o("    N.out_.push(encodeCmd(cmd));", "    N.out_.push({ seq: cmd.seq, enc: encodeCmd(cmd) });\n    N.lastSeq = cmd.seq;"),
    o("  N.out_ = [];\n  N.latch = {};", "  N.out_ = [];\n  N.unheard = [];\n  N.latch = {};"),
    o("String(N.skill)", "N.skill ?? 'null'"),
    o("  if (v === null || typeof v !== 'object') return v;\n  if (Array.isArray(v)) return v.map((x) => rev(x));", "  if (v === hostNull) return null;\n  if (v === null || typeof v !== 'object') return v;\n  if (Array.isArray(v)) return v.map((x) => rev(x));"),
    o("  } else if (last.$gun !== null) { out.gun = null; last.$gun = null; }", "  } else if (last.$gun !== false) { out.gun = hostNull; last.$gun = false; }"),
    o("  for (const k in hd) { const j = JSON.stringify(hd[k]); if (N.hdrSent[k] !== j) { h[k] = hd[k]; N.hdrSent[k] = j; } }\n  if ('bk' in h) h.bn = ser(A.banner);",
      "  for (const k of ['st', 'sT', 'rd', 'rT', 'ot', 'sl', 'tk', 'wi', 'ch', 'bk', 'la', 'ob', 'tc']) { const v = hd[k] ?? hostNull, j = JSON.stringify(v); if (N.hdrSent[k] !== j) { h[k] = v; N.hdrSent[k] = j; } }\n  if ('bk' in h) h.bn = ser(A.banner) ?? hostNull;"),
    o("{ if (!e.i) e.sk = f.skin ?? null; f._skinSent", "{ if (!e.i) e.sk = f.skin ?? hostNull; f._skinSent"),
    o("delta.decoy = ser(f.decoy);", "delta.decoy = ser(f.decoy) ?? hostNull;"),
    o("if (e.sk !== undefined && (f.skin ?? null) !== e.sk) f.setSkin(e.sk ?? undefined);", "if (e.sk !== undefined && (f.skin ?? hostNull) !== e.sk) f.setSkin(val(e.sk));"),
    o("if ('ot' in h) A.overtime = h.ot;", "if ('ot' in h) A.overtime = val(h.ot);"),
    o("if ('sl' in h) A.slow = h.sl;", "if ('sl' in h) A.slow = val(h.sl);"),
    o("if (h.tc) Object.assign", "if (val(h.tc)) Object.assign"),
    o("N.auth[k] = s[k] === null ? null : typeof s[k] === 'object' ? rev(s[k]) : s[k];", "N.auth[k] = s[k] === hostNull ? hostNull : typeof s[k] === 'object' ? rev(s[k]) ?? hostNull : s[k];"),
    o("if (s.slashes) { for", "if (val(s.slashes)) { for"),
    o("  if (s.roll) s.roll.trail = f.roll?.trail ?? [];", "  if (val(s.roll)) s.roll.trail = f.roll?.trail ?? [];"),
    o("if (N.auth[k] !== undefined) self[k] = N.auth[k];\n    self.roll = N.auth.roll ?", "if (N.auth[k] !== undefined) self[k] = val(N.auth[k]);\n    self.roll = val(N.auth.roll) ?"),
    o("'winded', 'boostT']) if (a[k] !== undefined) gh[k] = a[k];\n  gh.roll = a.roll ?", "'winded', 'boostT']) if (a[k] !== undefined) gh[k] = val(a[k]);\n  gh.roll = val(a.roll) ?"),
    o("if (a[k] !== undefined) gh[k] = a[k] && typeof a[k] === 'object'", "if (a[k] !== undefined) gh[k] = a[k] === hostNull ? null : a[k] && typeof a[k] === 'object'"),
    o("slots: N.slots, settings: { ...A.settings }, playing", "slots: N.slots, settings: packed(A.settings), playing"),
    o("  Object.assign(A.settings, st.settings);", "  takeSettings(st.settings);"),
    o("if (N.saved) { Object.assign(A.settings, N.saved); N.saved = null; }", "if (N.saved) { takeSettings(N.saved); N.saved = null; }"),
    o("    N.hostSettings = m.settings;", "    N.hostSettings = unpacked(m.settings);"),
    o("    Object.assign(A.settings, m.settings);", "    takeSettings(m.settings);"),
    o("N.match = { roster, map, settings: { ...s } };", "N.match = { roster, map, settings: packed(s) };"),
    // (a number has no fields to ask for)
    o("if (v?.$w) for (const l of GUN_LOOKS)", "if (typeof v === 'object' && v?.$w) for (const l of GUN_LOOKS)"),
    o("if (v?.$m) for (const l of MELEE_LOOKS)", "if (typeof v === 'object' && v?.$m) for (const l of MELEE_LOOKS)"),
    o("if (v && was && (was.$w", "if (v && was && typeof v === 'object' && typeof was === 'object' && (was.$w"),
    ['arena/main.js', "try { Object.assign(settings, JSON.parse(localStorage.getItem('arena.settings') ?? '{}')); } catch {}", "try { Object.assign(settings, JSON.parse(localStorage.getItem('arena.settings') ?? '{}')); for (const k of ['myskill', 'botskill']) if (settings[k] === '-') settings[k] = null; } catch {}"],
    ['arena/main.js', "localStorage.setItem('arena.settings', JSON.stringify(settings));", "localStorage.setItem('arena.settings', JSON.stringify({ ...settings, myskill: settings.myskill ?? '-', botskill: settings.botskill ?? '-' }));"],
  );
}
module.exports.push(
  // a room's screen at 290 pixels high: a little less over the title and to a slot, or the buttons at its foot are half off it
  ['arena/online.js', "  y += 22 * u;\n  if (host) {\n    // RENAME", "  y += (H < 300 * u ? 18 : 22) * u;\n  if (host) {\n    // RENAME"],
  ['arena/online.js', "  const slotH = 18 * u;\n  let rowH = 10 * u;\n  while (need(rowH, slotH) > H && rowH > 8 * u) rowH -= u;", "  let slotH = 18 * u, rowH = 10 * u;\n  while (need(rowH, slotH) > H && rowH > 8 * u) rowH -= u;\n  while (need(rowH, slotH) > H && slotH > 16 * u) slotH -= u;"],
);
module.exports.push(
  // M (ESC) on a menu goes back; it doesn't leave the next match paused as well
  ['arena/main.js', "else if (!locker && input.wasPressed('Escape')) paused = !paused;", "else if (!locker && !onMenu() && !online.isScreen(state) && input.wasPressed('Escape')) paused = !paused;"],
  // (M being ESC here, SOUND in the pause menu is N)
  ['arena/main.js', "['sound', 'SOUND', 'M'],", "['sound', 'SOUND', 'N'],"],
  ['arena/main.js', "else if (input.wasPressed('KeyM') || c === 'sound') soundPanel = true;", "else if (input.wasPressed('KeyN') || c === 'sound') soundPanel = true;"],
);
// the game's name here
module.exports.push(
  ['arena/main.js', "kit.text('PROJECT Z',", "kit.text('PIXEL TRIGGER',"],
);
// ---------- the picture in layers (src/runtime/layers.luau): where one ends and the next begins ----------
module.exports.push(
  ["engine/renderer.js", "this.ctx.setTransform(s, 0, 0, s, -Math.round(this.left * s), -Math.round(this.top * s));", "const q = hostScroll(this.left * s, this.top * s);\n    this.ctx.setTransform(s, 0, 0, s, -q.x, -q.y);"],
  ["engine/renderer.js", "  clear(color) {\n", "  clear(color) {\n    hostPhase('start');\n"],
  ["arena/main.js", "  for (const p of game.props) p.draw(ctx);\n  drawThrown(ctx);\n", "  hostPhase('sprites');\n  for (const p of game.props) p.draw(ctx);\n  drawThrown(ctx);\n"],
  ["arena/main.js", "  game.fx.viewer = player;\n  game.fx.draw(ctx);\n", "  hostPhase('lit');\n  game.fx.viewer = player;\n  game.fx.draw(ctx);\n"],
  ["arena/main.js", "  // (theirs - and anyone adapted to it, moving in it too:", "  hostPhase('post');\n  // (theirs - and anyone adapted to it, moving in it too:"],
  ["arena/main.js", "  drawSande(ctx);\n  if (uiHidden) return;", "  drawSande(ctx);\n  hostPhase('tags');\n  if (uiHidden) return;"],
  ["arena/main.js", "  const ctx = renderer.ctx, u = hudScale(), W = renderer.width, H = renderer.height;\n  // (one map to the next", "  hostPhase('hud');\n  const ctx = renderer.ctx, u = hudScale(), W = renderer.width, H = renderer.height;\n  // (one map to the next"],
  // no magazine (null) and nothing said about it (undefined) are the same in Lua: where nothing was said, it has its magazine
  ["combat/gunart.js", "drawGunFine(g, key, { attach });", "drawGunFine(g, key, { attach, magDrop: 0 });"],
  ["arena/octo.js", "drawGun(ctx, def.art, { slide:", "drawGun(ctx, def.art, { magDrop: 0, slide:"],
  ["arena/main.js", "kit.hazard(W / 2 - 112 * u, y, 224 * u, 4 * u);", "kit.hazard(W / 2 - 130 * u, y, 260 * u, 4 * u);"],
);
// ---------- along the top: only you and your team; the skill a square of its own after the melee, the gun and the grenades ----------
module.exports.push(
  ['arena/main.js', "  const list = game.fighters.filter((f) => !f.dummy && !f.isDecoy && (state !== 'training' || f === player || f.peer));\n",
    "  const list = game.fighters.filter((f) => !f.dummy && !f.isDecoy && (f === player || (teamMode() && state !== 'training' && f.team === player.team)));\n"],
  // the Q on the portrait's corner: gone (its fill's now the square's: see skillSquare)
  ['arena/main.js', /    \/\/ the skill \(Q\) on the portrait's corner[\s\S]*?(?=    \/\/ lives left: a heart)/, ''],
  ['arena/main.js', "    const cw = Math.floor((CW - 2 - 4) / 3), sy = y + 26;\n", "    const SQ = 18, cw = Math.floor((CW - 2 - 6 - SQ) / 3), sy = y + 26;\n    skillSquare(px, text, ctx, u, f, x + CW - SQ, sy, SQ);\n"],
  ['arena/main.js', "// The whole of the wait a skill's on: its own", `// A fighter's skill, a square with its picture: edged in its colour when it's ready, in shadow (and the seconds
// left on it) while it waits, edged in violet while it's going.
function skillSquare(px, text, ctx, u, f, x, y, s) {
  const sk = f.usingSkill, info = SKILL_INFO.find((k) => k.key === sk);
  if (!info) return;
  const k = sk === 'grapple' && f.charges > 0 ? 1 : Math.max(0, Math.min(1, 1 - f.skillCD / cdTotal(f))), on = f.alive && skillOn(f), ready = f.alive && k >= 1 && !on;
  px(x, y, s, s, on ? '#d8c8ff' : ready ? info.color : '#3a4440');
  px(x + 1, y + 1, s - 2, s - 2, '#0b100e');
  // (the picture just as it is in the original: every pixel of it whole, in its own colours)
  const img = info.img, res = img.res ?? 1, iw = img.width / res, ih = img.height / res, sz = (s - 2) * u;
  const z = Math.max(1, Math.floor(Math.min(sz / iw, sz / ih))), w = Math.round(iw * z), h = Math.round(ih * z);
  ctx.drawImage(img, Math.round((x + s / 2) * u - w / 2), Math.round((y + s / 2) * u - h / 2), w, h);
  // while it waits, what's left of it in shadow, going up off it
  if (!on && k < 1) px(x + 1, y + 1, s - 2, Math.round((s - 2) * (1 - k)), 'rgba(6, 10, 12, 0.6)');
  if (f.alive && !on && k < 1) {
    const left = f.skillCD / game.cdRate(), t = left >= 9.95 ? String(Math.ceil(left)) : left.toFixed(1);
    text(t, x + Math.round((s - textWidth(t)) / 2) + 0.5, y + 7, '#ffffff');
  }
}
// The whole of the wait a skill's on: its own`],
);
// the goddess's arms: pictures (tools/luau/arena__guanyin.js/bone.luau), made by the original's drawing
module.exports.push(
  ['arena/guanyin.js', "function bone(ctx, x0, y0, x1, y1, w0, w1) {\n", "function bone(ctx, x0, y0, x1, y1, w0, w1) {}\nfunction bonePaint(ctx, x0, y0, x1, y1, w0, w1) {\n"],
  ['arena/guanyin.js', "function disc(ctx, x, y, r, col) {\n", "function disc(ctx, x, y, r, col) {\n  const c = hostKeep('disc' + r + col, 12, 12, (g) => discPaint(g, 6, 6, r, col));\n  ctx.drawImage(c, Math.round(x) - 6, Math.round(y) - 6);\n}\nfunction discPaint(ctx, x, y, r, col) {\n"],
);
// the black holes and the flying swords: on a layer behind everyone (see layers.luau), so nobody has to be cut out of it
module.exports.push(
  ['arena/main.js', /  const cv = ctx\.canvas;\n  if \(!galaxyLayer [\s\S]*?  g\.imageSmoothingEnabled = false;\n(?=  for \(const o of game\.galaxies\) \{\n    if \(o\.t < GAL_HOLE\) drawHole)/, "  hostPhase('back');\n  const g = ctx;\n"],
  ['arena/main.js', /  g\.globalCompositeOperation = 'destination-out';\n  for \(const p of game\.props\) p\.draw\(g\);\n  drawThrown\(g\);\n[\s\S]*?  ctx\.drawImage\(c, 0, 0\);\n  ctx\.restore\(\);\n(?=  for \(const o of game\.galaxies\) if \(o\.t < GAL_HOLE\) drawHoleShine)/, "  hostPhase('glow');\n"],
);
// (effects cost next to nothing now: none's dropped for there being too many)
module.exports.push(['arena/vfx.js', "    if (this.list.length > 220) this.list.splice(0, this.list.length - 220);\n", "    if (this.list.length > 1500) this.list.splice(0, this.list.length - 1500);\n"]);
module.exports.push(
  ['arena/guanyin.js', "function prayHand(ctx, hx, hy, side) {\n", "function prayHand(ctx, hx, hy, side) {}\nfunction prayPaint(ctx, hx, hy, side) {\n"],
  // the judge's sphere: what's always in it on its own (it's played back: see flips.luau), then the cuts across it (what's
  // behind it no longer copied into it: there's no one picture of the screen to copy)
  ['arena/cutfx.js', /export function drawJcSphere\([\s\S]*?\n(  const r = [^\n]*\n)[\s\S]*?(  \/\/ gone dark and blue inside[\s\S]*?    ctx\.globalAlpha = 1;\n)(    \/\/ the cuts across it\n[\s\S]*?\n\}\n)/,
    (_, r, inside, cuts) => "function jcSphere(ctx, x, y, R, open, t, seed) {\n" + r + inside + "  });\n}\nexport function drawJcSphere(ctx, x, y, R, open, t, seed, cuts) {\n" + r + "  jcSphere(ctx, x, y, R, open, t, seed);\n  lit(ctx, () => {\n" + cuts],
);
module.exports.push(
  // the void's beam, and the swords that come out of the sky: pictures the graphics card stretches (src/runtime/flipkinds.luau)
  ['arena/main.js', /    ctx\.save\(\);\n    ctx\.globalCompositeOperation = 'lighter';\n    ctx\.lineCap = 'round';\n    for \(const \[w, col\] of \[\[30,[\s\S]*?\n    \}\n    ctx\.restore\(\);\n(?=    drawVoidGlitter)/, "    voidBeam(ctx, o.x0, o.y0, o.x, o.y, fade);\n"],
  ['arena/main.js', "function drawVoids(ctx) {\n", `function voidBeam(ctx, x0, y0, x1, y1, fade) {
  ctx.save();
  ctx.globalCompositeOperation = 'lighter';
  const l = Math.hypot(x1 - x0, y1 - y0);
  ctx.translate(x0, y0);
  ctx.rotate(Math.atan2(y1 - y0, x1 - x0));
  ctx.globalAlpha *= fade;
  for (const [w, col] of [[30, 'rgba(150, 50, 255, 0.14)'], [16, 'rgba(190, 110, 255, 0.28)'], [7, 'rgba(230, 180, 255, 0.5)'], [2.5, 'rgba(255, 255, 255, 0.8)']]) {
    const gr = ctx.createLinearGradient(0, 0, l, 0);
    gr.addColorStop(0, col.slice(0, col.lastIndexOf(',')) + ', 0)');
    gr.addColorStop(0.35, col);
    gr.addColorStop(1, col);
    ctx.fillStyle = gr;
    ctx.fillRect(0, -w / 2, l + 1, w);
  }
  ctx.restore();
}
function drawVoids(ctx) {
`],
  ['arena/swords.js', /  if \(scale === 1 && alpha === 1\) \{\n[\s\S]*?\n  \} else \{\n[\s\S]*?\n  \}\n/, `  const n = Math.round(a / STEP);
  let cache = turned.get(n);
  if (!cache) turned.set(n, (cache = {}));
  if (scale === 1 && alpha === 1) drawPixels(ctx, x, y, 34, LIGHT, (g) => { g.rotate(n * STEP); paintSword(g); }, cache, n);
  else {
    ctx.save();
    ctx.translate(Math.round(x), Math.round(y));
    ctx.scale(scale, scale);
    ctx.globalAlpha *= alpha;
    drawPixels(ctx, 0, 0, 34, LIGHT, (g) => { g.rotate(n * STEP); paintSword(g); }, cache, n);
    ctx.restore();
  }
`],
);
module.exports.push(...require('./patches-lobby.js'));
module.exports.push(...require('./patches-look.js'));
module.exports.push(...require('./patches-phone.js'));
module.exports.push(...require('./patches-smooth.js'));

// How the others hold their guns, on a screen that isn't the host's. Which way each faces came at once, but where they aim
// a little later, with where they are: a gun was upside down, and behind them, for that long each time they turned round.
// Now it's all of the one moment. And the very spot they aim at was only sent with a whole state, and stayed: the gun went
// on pointing there, wherever they shot. It isn't sent now, nor kept: the way they aim is enough.
{
  const o = (a, b, ...r) => module.exports.push(['arena/online.js', a, b, ...r]);
  o("'gun', 'melee', 'decoy']);", "'gun', 'melee', 'decoy', 'aimTarget']);");
  o("f._sx = x; f._sy = y; f._aim = aim;", "f._sx = x; f._sy = y; f._aim = aim; f._fc = facing;");
  o("a: f._aim ?? f.aim });", "a: f._aim ?? f.aim, fc: f._fc ?? f.facing });");
  o("let x = b.x, y = b.y, aim = b.a;", "let x = b.x, y = b.y, aim = b.a, fc = b.fc;");
  o("y = h[0].y; aim = h[0].a; }", "y = h[0].y; aim = h[0].a; fc = h[0].fc; }");
  o("Math.cos(b.a - a.a)) * k;\n", "Math.cos(b.a - a.a)) * k;\n      if (a.fc !== b.fc) { const cs = Math.cos(aim); fc = cs > 0.15 ? 1 : cs < -0.15 ? -1 : a.fc; }   // (turning round between the two: as the aim goes over)\n");
  o("    f.y = y;\n    f.aim = aim;\n", "    f.y = y;\n    f.aim = aim;\n    f.facing = fc;\n    f.aimTarget = null;\n");
}

// Rooms: getting back into one.
{
  const o = (a, b, ...r) => module.exports.push(['arena/online.js', a, b, ...r]);
  // who's banned is this room's business: not the next one's
  o("    N.pass = pass;\n    N.made = Date.now();\n", "    N.pass = pass;\n    N.banned.clear();\n    N.made = Date.now();\n");
  // the list may still have whoever ran it before (us, even): whoever runs it now answers
  o("    N.room = await GameRoom.open(N.server, ad.host, ad.rid);\n    N.mode = 'client';\n    N.welcomed = false;\n    N.members = [];\n    N.roomName = ad.name;\n    hookRoom();\n    // no answer from the host for a while: give up\n    const r = N.room;\n",
    "    N.room = await GameRoom.open(N.server, ad.host === myId() ? null : ad.host, ad.rid);\n    N.mode = 'client';\n    N.welcomed = false;\n    N.members = [];\n    N.roomName = ad.name;\n    hookRoom();\n    // no answer from the host for a while: give up\n    const r = N.room;\n    const whoever = () => { if (N.room !== r || N.welcomed) return; r.hostId = null; r.send({ t: 'hello', name: N.name, skill: N.skill, skin: mySkin(), pass: N.joinPass }); };\n    setTimeout(whoever, ad.host === myId() ? 50 : 3000);\n");
}

// What runs by itself on every screen (a flash, a kick, the time since a hit) is only told when it starts again. But it
// starts at the same number each time, and what's the same as was last sent wasn't sent: the others weren't seen to flash
// when hit again, nor their guns to kick. And which way they somersault was told only once.
{
  const o = (a, b, ...r) => module.exports.push(['arena/online.js', a, b, ...r]);
  o("flipT: 'run', flipDir: 'once',", "flipT: 'run',");
  // (the rest of it is in tools/luau/arena__online.js/changed.luau)
}

// What's in their hands: only what's changed of it is told - but someone who changes gun (or takes a knife from a skill, and
// goes back to their fists) has a new one of it made on the others' screens, which knew nothing of the rounds in it, or
// of the swing under way, till it was all told again some seconds later. So a thing newly in hand is told whole.
{
  const o = (a, b, ...r) => module.exports.push(['arena/online.js', a, b, ...r]);
  o("  if (f.gun) {\n    const d = changed(f.gun,", "  if (f.gun && last.$gunIs !== f.gun) N.sent.delete(f.gun);\n  if (last.$meleeIs !== f.melee) N.sent.delete(f.melee);\n  last.$gunIs = f.gun;\n  last.$meleeIs = f.melee;\n  if (f.gun) {\n    const d = changed(f.gun,");
  // a room that's gone since the list was read: the list's read again
  o("    say('COULD NOT JOIN');\n    console.error(e);\n    N.busy = '';\n", "    say('THAT ROOM IS GONE');\n    N.busy = '';\n    N.lobby?.refresh();\n");
}

// Your own name's over your head too, all the time, as everyone else's is (it was YOU, and only before a round).
module.exports.push(['arena/main.js', "name = you ? 'YOU' : f.name, w = textWidth(name);\n    if (!you || state === 'intro') drawText(", "as = f.isDecoy ? f.owner ?? f : f, name = hostClan.tag(as === player && !as.peer ? online.me() : as.peer) + (as === player && f.name === 'YOU' ? online.debug.name : f.name), w = textWidth(name);\n    drawText("]);

// Whose clan they're in, before their names: in a room's places, and in the scores.
module.exports.push(['arena/main.js', "const nw = kit.text(me ? `${f.name === 'YOU' ? 'YOU' : f.name + ' (YOU)'}` : f.name, col.name, y,", "const nw = kit.text(hostClan.tag(me && !f.peer ? online.me() : f.peer) + (me ? `${f.name === 'YOU' ? 'YOU' : f.name + ' (YOU)'}` : f.name), col.name, y,"]);
module.exports.push(['arena/online.js', "k.text(m?.name ?? '...', sx + 14 * u, sy + 1.5 * u, { color: '#ffffff', size: 0.85 })", "k.text(m ? hostClan.tag(m.id) + m.name : '...', sx + 14 * u, sy + 1.5 * u, { color: '#ffffff', size: 0.85, max: colW - (host && !isHost && !N.playing ? 120 : 74) * u })"]);
module.exports.push(...require('./patches-guard.js'));
