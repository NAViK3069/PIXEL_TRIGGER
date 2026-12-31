// What the others' machines say, not taken on trust (src/runtime/guard.luau; the server's part: src/server/host.server.luau).
const P = module.exports = [];
const o = (a, b, ...r) => P.push(['arena/online.js', a, b, ...r]);
// the host: only so much from each, names as Roblox has them, looks that are looks
o("function hostMsg(m, from) {\n", "function hostMsg(m, from) {\n  if (!m || typeof m.t !== 'string' || !hostGuard.spend(from, m.t)) return;\n");
o("const name = String(m.name ?? '').slice(0, 12) || 'PLAYER';", "const name = hostGuard.name(from, '');", 'all');
o("skin: typeof m.skin === 'string' ? m.skin : null, ready", "skin: hostGuard.skin(m.skin) ?? null, ready");
o("skin: typeof m.skin === 'string' ? m.skin : null, i:", "skin: hostGuard.skin(m.skin) ?? null, i:");
// a password can't be tried over and over
o("async function createRoom(", "const wrong = new Map();\nfunction triedWrong(from, pass) {\n  if (!pass) return;\n  const n = (wrong.get(from) ?? 0) + 1;\n  wrong.set(from, n);\n  if (n >= 5) { wrong.delete(from); N.banned.set(from, performance.now() + 60000); N.room.bar(from, false); }\n}\nasync function createRoom(");
o("if (!had && N.pass && m.pass !== N.pass) return N.room.send({ t: 'no', why: m.pass ? 'WRONG PASSWORD' : 'THAT ROOM HAS A PASSWORD' }, from);", "if (!had && N.pass && m.pass !== N.pass) { N.room.send({ t: 'no', why: m.pass ? 'WRONG PASSWORD' : 'THAT ROOM HAS A PASSWORD' }, from); return triedWrong(from, m.pass); }");
o("if (!had && m.pass !== N.code) return N.room.send({ t: 'no', why: 'THAT CODE IS OUT OF DATE' }, from);", "if (!had && m.pass !== N.code) { N.room.send({ t: 'no', why: 'THAT CODE IS OUT OF DATE' }, from); return triedWrong(from, '?'); }");
// all of it sent again to everyone: as often as it's asked for, but no more than so often
o("else if (m.t === 'resync') { x.out = false; sendAllAgain(); }", "else if (m.t === 'resync') { x.out = false; againSoon(); }");
o("function sendAllAgain() {\n", "let againAt = -1e9, againDue = false;\nfunction againSoon() {\n  const wait = againAt + 400 - performance.now();\n  if (wait <= 0) { againAt = performance.now(); sendAllAgain(); }\n  else if (!againDue) { againDue = true; setTimeout(() => { againDue = false; againAt = performance.now(); if (N.mode === 'host') sendAllAgain(); }, wait); }\n}\nfunction sendAllAgain() {\n");
// commands: numbered as they come, pointing at what's on their screen
o("if (c && c.seq > e.last) {", "if (c && c.seq > e.last && hostGuard.seq(e, c.seq, now)) {");
o("      if (c.pickup) f.pickupPressed = true;\n", "      hostGuard.near(f, c);\n      if (c.pickup) f.pickupPressed = true;\n");
// the players: what the host says
o("function clientMsg(m, from) {\n", "function clientMsg(m, from) {\n  if (!m || typeof m.t !== 'string') return;\n");
o("  if (from !== N.room.hostId) return;\n", "  if (from !== N.room.hostId) return;\n  m = hostGuard.fromHost(m);\n");
o("    if (N.mode !== 'client' || from !== r.hostId || N.out || s.rt < N.snapRt) return;\n", "    if (N.mode !== 'client' || from !== r.hostId || N.out) return;\n    s = hostGuard.snap(s);\n    if (!s || s.rt < N.snapRt) return;\n");
// the room's name: as the server has it, filtered
o("  N.lobby?.update(dt);\n  N.room?.update(dt);\n", "  N.lobby?.update(dt);\n  N.room?.update(dt);\n  if (N.mode === 'client' && N.room) N.roomName = N.room.title() ?? N.roomName;\n");
// who's in, who runs it, who's out: the server told, which sees to it
o("  if (N.mode !== 'host') return;\n  N.room.send(roomState());\n", "  if (N.mode !== 'host') return;\n  N.room.admit(N.members.map((m) => m.id));\n  N.room.send(roomState());\n");
o("  if (N.mode !== 'host' || !N.room) return;\n  N.room.send({ t: 'troom',", "  if (N.mode !== 'host' || !N.room) return;\n  N.room.admit(N.members.map((m) => m.id));\n  N.room.send({ t: 'troom',");
o("  N.room.send({ t: 'kicked', ban }, id);\n", "  N.room.send({ t: 'kicked', ban }, id);\n  N.room.bar(id, ban);\n");
o("  N.room.send({ t: 'host', to: id, st: roomState() });\n", "  N.room.send({ t: 'host', to: id, st: roomState() });\n  N.room.handTo(id);\n");
o("heir = members.find((m) => m.id === myId() || r.peers.has(m.id));", "heir = members.find((m) => m.id === r.heir) ?? members.find((m) => m.id === myId() || r.peers.has(m.id));");
o("say('THAT ROOM IS GONE');\n    N.busy", "say(e?.message === 'barred' ? 'YOU WERE KICKED - TRY AGAIN LATER' : e?.message === 'full' ? 'THAT ROOM IS FULL' : 'THAT ROOM IS GONE');\n    N.busy");
// a training room's code: the server's asked which room it is (a few goes at it, not one every moment)
o("    for (let i = 0; i < 24 && !ad; i++) {\n      ad = N.lobby.byCode(code);\n      if (!ad) { if (i % 4 === 3) N.lobby.refresh(); await sleep(250); }\n    }\n", "    for (let i = 0; i < 2 && !ad; i++) {\n      if (i) await sleep(700);\n      ad = await N.lobby.byCode(code);\n    }\n");
// how a match went, for each: the host's word, which the server pays by
P.push(['arena/online.js', "export function hostFrame(dt) {\n", "export function hostWent(wonBy) {\n  if (N.mode === 'host' && N.room && !N.training) N.room.went(N.members.filter((m) => m.id !== myId()).map((m) => { const f = A.game.fighters.find((x) => x.peer === m.id && !x.isDecoy); return f ? { id: m.id, won: !!wonBy(f), kills: f.kills ?? 0 } : null; }).filter(Boolean));\n}\nexport function hostFrame(dt) {\n"]);
P.push(['arena/main.js', "    if (!online.watching && player) hostWallet.earn(", "    hostWent((f) => champion && (champion === f || (teamMode() && champion.team === f.team)));\n    if (!online.watching && player) hostWallet.earn("]);
P.push(['arena/main.js', "hostFrame, clientFrame }", "hostFrame, hostWent, clientFrame }"]);
