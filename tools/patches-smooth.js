// What fades, fades: a little less of it every frame. In the original a good many effects go by leaving pixels out at
// random, afresh several times a second (more and more of them the nearer the end), or by going on and off - on a screen
// whose pixels are as big as they are here that's a flicker. Each of those is as bright as the odds of it being there now.
const FLOW = `
// a number 0..1 for each a and c, wandering as q goes on (a new one at every whole q, smoothly from one to the next)
function flow(a, q, c = 0) {
  const n = Math.floor(q), f = q - n;
  return hash(a, n, c) * (1 - f) + hash(a, n + 1, c) * f;
}
// how much of something's there, for how far over (0) it is
function there(v) { return Math.max(0, Math.min(1, v * 4)); }
`;
const flowing = (mod) => [`arena/${mod}.js`, /$/, FLOW];
module.exports = [
  ...['eafx', 'flame', 'holyfx', 'galaxy', 'goldfx', 'rift', 'skillfx'].map(flowing),
  ['arena/eafx.js', "      if (hash(i, Math.floor(t * 20)) > 0.5 * (1 - k) + 0.25) continue;\n", "      const on = there(0.5 * (1 - k) + 0.3 - flow(i, t * 9)) * Math.min(1, (1 - k) * 4);\n      if (on <= 0) continue;\n      ctx.globalAlpha = on;\n"],
  ['arena/flame.js', "      if (hash(i, r, Math.floor(t * 20)) > 0.45 + 0.5 * k) continue;\n      ctx.globalAlpha = ", "      const on = there(0.5 + 0.5 * k - flow(i + r * 50, t * 9));\n      if (on <= 0) continue;\n      ctx.globalAlpha = on * "],
  ['arena/holyfx.js', "    ctx.fillStyle = C.goldHi;\n    for (let i = 0; i < L; i += 1) {\n      if (hash(i, Math.floor(t * 14)) > 0.55) continue;\n", "    ctx.fillStyle = C.goldHi;\n    const all = ctx.globalAlpha;\n    for (let i = 0; i < L; i += 1) {\n      const on = there(0.62 - flow(i, t * 14));\n      if (on <= 0) continue;\n      ctx.globalAlpha = all * on;\n"],
  ['arena/galaxy.js', "on = hash(j, Math.floor(t * 16), seed) > 0.25;\n    if (!on) continue;\n    ctx.globalAlpha = open * 0.8;", "on = there(flow(j, t * 8, seed) - 0.15);\n    if (on <= 0) continue;\n    ctx.globalAlpha = open * 0.8 * on;"],
  ['arena/goldfx.js', "      if (q < 0.6 && hash(i, 3, Math.floor(t * 20)) > q * 1.6) continue;\n      ctx.globalAlpha = 0.25 + 0.75 * q;", "      const on = q < 0.6 ? there(q * 1.7 - flow(i, t * 9, 3)) : 1;\n      if (on <= 0) continue;\n      ctx.globalAlpha = on * (0.25 + 0.75 * q);"],
  ['arena/rift.js', "      if (hash(i, tick, seed) < 0.3) continue;\n      ctx.fillStyle = i % 3 ? V.light : V.white;\n", "      const on = there(flow(i, t * 6, seed) - 0.2);\n      if (on <= 0) continue;\n      ctx.globalAlpha = fade * on;\n      ctx.fillStyle = i % 3 ? V.light : V.white;\n"],
  ['arena/rift.js', "    // the rim: rings of light turning round it, one way and the other\n    for (const [kx,", "    ctx.globalAlpha = fade;\n    // the rim: rings of light turning round it, one way and the other\n    for (const [kx,"],
  ['arena/skillfx.js', "        if (hash(Math.floor(s), Math.floor(t * 20), seed) > 0.7) continue;\n        ctx.globalAlpha = fade * ", "        const on = there(0.8 - flow(Math.floor(s), t * 9, seed));\n        if (on <= 0) continue;\n        ctx.globalAlpha = on * fade * "],
  ['arena/skillfx.js', "      if (hash(i, Math.floor(t * 18), seed) < 0.28) continue;\n      const a = (i / segs) * 6.28;\n      g.beginPath();\n      g.arc(0, 0, rr, a, a + (6.28 / segs) * 0.78);\n      g.stroke();\n    }\n", "      const on = there(flow(i, t * 8, seed) - 0.15);\n      if (on <= 0) continue;\n      const a = (i / segs) * 6.28;\n      g.globalAlpha = (1 - k * k) * on;\n      g.beginPath();\n      g.arc(0, 0, rr, a, a + (6.28 / segs) * 0.78);\n      g.stroke();\n    }\n    g.globalAlpha = 1 - k * k;\n"],
  ['arena/skillfx.js', "      if (hash(tick, i, seed) < 0.35) continue;\n      ctx.fillStyle = i % 3 === 0 ? STEAL.cyan", "      const on = there(flow(i, k * 14, seed) - 0.25);\n      if (on <= 0) continue;\n      ctx.globalAlpha = (1 - k) * on;\n      ctx.fillStyle = i % 3 === 0 ? STEAL.cyan"],
  ['arena/skillfx.js', "      ctx.globalAlpha = 1 - q * 0.6;\n      ctx.fillStyle = i % 2 ? STEAL.hot : STEAL.white;", "      ctx.globalAlpha = (1 - q * 0.6) * Math.min(1, (1 - k) * 4);\n      ctx.fillStyle = i % 2 ? STEAL.hot : STEAL.white;"],
  ['arena/skillfx.js', "    // the stream home\n", "    ctx.globalAlpha = 1 - k;\n    // the stream home\n"],
  ['arena/skillfx.js', "      if (hash(i, tick, 7) < 0.45) continue;\n", "      const on = there(flow(i, t * 7, 7) - 0.35);\n      if (on <= 0) continue;\n"],
  ['arena/skillfx.js', "      ctx.globalAlpha = 0.65 * fade;\n      pixArc(ctx, x, y, R, R, 0, a, a + 0.2);", "      ctx.globalAlpha = 0.65 * fade * on;\n      pixArc(ctx, x, y, R, R, 0, a, a + 0.2);"],
  ['arena/skillfx.js', "      if (low > 0.55 && hash(r, tick, 6) < (low - 0.55) * 1.9) continue;\n      ctx.globalAlpha = k * alpha * ", "      const on = low > 0.55 ? there(flow(r, t * 9, 6) - (low - 0.55) * 1.9 + 0.12) : 1;\n      if (on <= 0) continue;\n      ctx.globalAlpha = on * k * alpha * "],
  // someone fading away: every slice of them a little fainter, the ones that go first sooner
  ['arena/fighter.js', "      if (noise(r) > vis * 1.2) continue;   // gone already\n", "      const on = Math.min(1, (vis * 1.35 - noise(r)) * 3);\n      if (on <= 0) continue;   // gone already\n"],
  ['arena/fighter.js', "      ctx.globalAlpha = Math.min(1, 0.3 + vis);\n      ctx.drawImage(c, 0, r, 64, 2, x - 32 + off,", "      ctx.globalAlpha = Math.min(1, 0.3 + vis) * on;\n      ctx.drawImage(c, 0, r, 64, 2, x - 32 + off,"],
  // the shield running out, and what's lying about for too long: fading, not going on and off
  ['arena/main.js', "    if (f.shield < 0.6 && Math.floor(game.time * 20) % 2) continue;   // running out: flickering\n", ""],
  ['arena/main.js', "    if (p.life < 3 && Math.floor(p.life * 8) % 2) continue;   // about to vanish\n", "    if (p.life <= 0) continue;\n    ctx.globalAlpha = p.life < 3 ? Math.min(1, 0.1 + p.life * 0.3) : 1;   // about to vanish\n"],
  ['arena/main.js', "    ctx.drawImage(img, x, y, artW(img), artH(img));\n    const k = ((game.time + p.bob * 0.37) % 2.4) / 0.5;\n    if (k < 1) drawGlint(ctx, img, x, y, k);\n", "    ctx.drawImage(img, x, y, artW(img), artH(img));\n    ctx.globalAlpha = 1;\n    const k = ((game.time + p.bob * 0.37) % 2.4) / 0.5;\n    if (k < 1 && p.life > 3) drawGlint(ctx, img, x, y, k);\n"],
];
