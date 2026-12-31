// More changes to the original's JavaScript (see patches.js): the lobby where its main menu was, the shop, and the new look.
const main = (a, b, ...r) => ['arena/main.js', a, b, ...r], net = (a, b, ...r) => ['arena/online.js', a, b, ...r];
module.exports = [
  // ---------- the lobby ----------
  main("import { SKILLS as ONLINE_SKILLS,", "import { LobbyLevel, STATIONS, initLobby, lobbyArt, lobbyPeople, nearStation, drawLobbyOver, drawLobbyBar, drawShop, openShop, shopInput } from './lobby.js';\nimport { openClan, clanInput, drawClan } from './clan.js';\nimport { SKILLS as ONLINE_SKILLS,"),
  main("  level = new Level(MAPS[key] ?? MAPS.lab);", "  level = key === 'lobby' ? new LobbyLevel() : new Level(MAPS[key] ?? MAPS.lab);"),
  main("let state = 'menu';", "let state = 'lobby';"),
  main("state = 'menu'", "state = 'lobby'", 'all'),
  net("A.state = 'menu'", "A.state = 'lobby'"),
  main("const onMenu = () => state === 'menu' ||", "const onMenu = () => state === 'lobby' || state === 'shop' || state === 'clan' ||"),
  main("  else if (state === 'menu') mainMenuInput();\n", "  else if (state === 'lobby') lobbyInput();\n  else if (state === 'shop') shopScreenInput();\n  else if (state === 'clan') { if (clanInput(kit, input) === 'close') state = 'lobby'; }\n"),
  main("  if (state === 'menu') return drawMainMenu(ctx, u, W, H);\n", `  if (state === 'lobby') {
    drawLobbyOver(kit, u, W, H, !locker && !soundPanel && !picker);
    if (locker) drawLocker(ctx, u, W, H);
    else drawLobbyBar(kit, u, W, H, hostInset());
    return;
  }
  if (state === 'shop') return drawShop(kit, u, W, H);
  if (state === 'clan') return drawClan(kit, u, W, H);
`),
  main(/  \/\/ \(one map to the next, behind the menus: through black\)\n[\s\S]*?\n(?=  renderer\.beginScreen\(\);)/, ''),
  main("makeFighters();\nstartRound();\nstate = 'lobby';\nbanner = null;\n", "enterLobby();\nstate = 'lobby';\nbanner = null;\n"),
  main(/    menuBackdrop\(realDt\);\n[\s\S]*?(?=  \} else if \(online\.isClient\) \{\n    \/\/ in someone else's game: what the host sends)/, '    lobbyTick(realDt);\n'),
  main(/let backdropT = 0, backdropFade = 0;\nfunction menuBackdrop\(dt\) \{[\s\S]*?\n\}\n/, `// Back in the lobby (from anywhere): the square itself, and you in it, with nothing in your hands.
function enterLobby() {
  lobbyArt(SKILL_INFO.filter((s) => ['murasaki', 'galaxy', 'excal', 'chidori', 'guanyin', 'sande', 'judge', 'truck', 'roar', 'shield'].includes(s.key)).map((s) => s.img), ['m4a1', 'ak47', 'm9'].filter((k) => WEAPONS[k]).map(iconOf));
  loadMap('lobby');
  game.obj = null;
  bots = [];
  decoys = [];
  for (const name of ['tags', 'bullets', 'grenades', 'pickups', 'thrown', 'arrows', 'voids', 'galaxies', 'swordSets', 'blasts', 'punches', 'bursts', 'bats', 'bloods', 'rifts', 'fists', 'numbers', 'feed', 'fangs', 'missiles']) game[name] = [];
  slow = 1;
  overtime = false;
  locker = null;
  game.mannequins = null;
  const s = pick(level.spawns);
  player = emptyHanded('YOU', settings.skin);
  player.reset(s.x, s.y);
  player.gun = null; player.slot = 1; player.grenades = 0;
  game.fighters = [player];
  renderer.camera.x = s.x;
  renderer.camera.y = s.y - 40;
}
function emptyHanded(name, skin) {
  const f = new Fighter(game, images, { ...ROSTER[0], name, skin });
  f.team = 0;
  f.reset(0, 0);
  f.gun = null; f.slot = 1; f.grenades = 0;
  f.strolling = true;   // (arms at its sides: see Fighter.draw)
  return f;
}
// your skill: the one picked in the shop, that you've got
const mySkill = () => online.skill;
function useSkill(key) {
  settings.myskill = key;
  saveSettings();
  online.setSkill(key);
}
function lobbyControl() {
  const c = playerControl(), aim = touch ? (c.move ? (c.move > 0 ? 0 : Math.PI) : player.facing > 0 ? 0 : Math.PI) : c.aim;
  return { ...IDLE, move: c.move, up: c.up, down: c.down, jump: c.jump, jumpHeld: c.jumpHeld, sprint: c.sprint, roll: c.roll, crouch: c.crouch, drop: c.drop, aim, target: touch ? null : c.target };
}
function lobbyTick(dt) {
  if (level.themeKey !== 'lobby') enterLobby();
  game.time += dt;
  stateT += dt;
  game.timeK = 1;
  if (banner) { banner.t -= dt; if (banner.t <= 0) banner = null; }
  const free = state === 'lobby' && !locker && !soundPanel && !picker;
  if (locker) lockerInput(dt);
  if (player.skin !== settings.skin) player.setSkin(settings.skin);
  player.update(dt, free ? (testControl ? { ...IDLE, ...testControl } : lobbyControl()) : IDLE);
  player.stamina = MAX_STAMINA;
  player.hp = player.maxHp;
  if (player.y > PH + 40 || !player.alive) enterLobby();
  lobbyPeople(dt);
  game.fx.update(dt);
  game.lights.update(dt);
  renderer.update(dt);
  updateCamera(dt);
}
// one of the lobby's stalls, or its button along the top
function openStation(go) {
  sound.play('ui');
  if (go === 'rooms') openOnline();
  else if (go === 'shop') { state = 'shop'; openShop(); }
  else if (go === 'clan') { state = 'clan'; openClan(); }
  else if (go === 'closet') openLocker({ use: 'closet' });
  else if (go === 'training') startTraining();
  else if (go === 'bots') { state = 'title'; menuSel = OPTIONS.length; }
}
function lobbyInput() {
  if (locker) return;
  if (kit.click?.startsWith('go:')) return openStation(kit.click.slice(3));
  if (kit.click === 'open-sound') { soundPanel = true; return; }
  if (input.wasPressed('KeyE')) { const s = nearStation(player); if (s) openStation(s.go); }
}
function shopScreenInput() {
  const r = shopInput(kit, input);
  if (r?.do === 'close') state = 'lobby';
  else if (r?.do === 'wear') { useSkill(r.key); sound.play('ready'); }
  else if (r?.do === 'try') { startTraining(); player.skill = r.key; player.skillCD = 0; }
}
// Each frame, wherever we are: what we're doing, for the others to see; a match just over: what it paid
let paidFor = false;
function lobbyWatch() {
  const doing = state === 'training' ? 'training' : ['intro', 'fight', 'end', 'match'].includes(state) ? 'match' : state === 'net-room' ? 'room' : state === 'net-lobby' ? 'rooms' : 'lobby';
  hostHere.tell(settings.skin, mySkill(), doing);
  if (state !== 'match') paidFor = false;
  else if (!paidFor) {
    paidFor = true;
    if (!online.watching && player) hostWallet.earn(!!champion && (champion === player || (teamMode() && champion.team === player.team)), player.kills ?? 0);
  }
  if (hostWallet.ready && onMenu() && !hostWallet.has(mySkill())) useSkill('grapple');
  else if (onMenu() && !online.active && settings.myskill !== mySkill()) useSkill(mySkill());
}
`),
  main("  netUpdate(realDt);\n  touch?.update(realDt);\n", "  netUpdate(realDt);\n  lobbyWatch();\n  touch?.update(realDt);\n"),
  main("  if (player.alive && !onMenu()) player.draw(ctx);", "  if (player.alive) player.draw(ctx);"),
  main("  if (onMenu()) {\n    titlePan += dt * 0.12;", "  if (false) {\n    titlePan += dt * 0.12;"),
  main("  drawNumbers(ctx);\n\n  // name tags, health and stamina over heads", "  if (onMenu()) return;\n  drawNumbers(ctx);\n\n  // name tags, health and stamina over heads"),
  main("initOnline({\n", "initLobby({ game, renderer, SKILL_INFO, mySkill: () => online.skill, myName: () => online.debug.name, myId: () => online.me(), get player() { return player; }, touch: isPhone, cooldown: (k) => SKILL_CD[k] ?? 0, makeOther: (name, skin) => emptyHanded(name, skin) });\ninitOnline({\n"),
  main("  renderer.drawVignette();\n", "  if (onMenu()) renderer.beginScreen();\n  else renderer.drawVignette();\n"),
  // Empty hands hang at the sides and go to and fro with the steps, each with the other side's leg - the near one in
  // front of the body, the far one behind it. Bare fists come up into the guard to punch (and a moment after).
  ['arena/fighter.js', "  // Melee weapon in hand: trigger hand on the grip,", `  easyHand(x, y, far) {
    const P = this.pose, v = Math.abs(this.vx);
    if (!this.onGround) return this.bodyPoint(x, y, far ? { x: 7, y: -10 } : { x: -7, y: -9 });
    if (v <= 8) return this.bodyPoint(x, y, { x: far ? 6 : -6, y: -6 });
    const run = v > 100, k = (far ? P.legL[0] : P.legR[0]) * (run ? 2 : 1.5);
    return this.bodyPoint(x, y, { x: (far ? 3 : -3) + k, y: (run ? -7 : -6) - (k > 1 ? 1 : 0) });
  }
  // how far up the fists are: 0 easy at the sides .. 1 in the guard
  get guardUp() {
    return this.strolling ? 0 : this.melee.t >= 0 ? 1 : this.melee.engage;
  }
  // (a skill's got the hands: see drawArms)
  get busyHands() {
    return !!(this.bow || this.mura || this.blaze || this.gal || this.summon || this.chidori || this.ea || this.xc || this.jc || this.deflect || this.reap?.phase === 'draw');
  }
  easyFist(x, y, hand) {
    const e = this.easyHand(x, y, hand === 'R'), k = this.guardUp;
    return k > 0 ? lerpPt(e, this.fistPoint(x, y, hand), k) : e;
  }
  // Melee weapon in hand: trigger hand on the grip,`],
  ['arena/fighter.js', "        const f = this.fistPoint(x, y, hand);\n", "        if (hand === 'R' && this.guardUp <= 0) continue;   // (behind the body: see drawBody)\n        const f = this.easyFist(x, y, hand);\n"],
  ['arena/fighter.js', "const off = this.bodyPoint(x, y, { x: -3, y: -8 });", "const off = this.easyHand(x, y, false);"],
  ['arena/fighter.js', "      const h = this.bodyPoint(x, y, { x: -4, y: -8 });\n      drawHand(ctx, 'open', h.x, h.y);", "      const h = this.easyHand(x, y, false);\n      drawHand(ctx, 'open', Math.round(h.x), Math.round(h.y));"],
  ['arena/fighter.js', "    if (this.octo) drawOctoArms(ctx, this);\n    ctx.save();", `    if (this.octo) drawOctoArms(ctx, this);
    if (this.slot === 1 && this.melee.def.fists && !this.onLadder && this.guardUp <= 0 && !this.busyHands) { const h = this.easyHand(x, y, true); drawHand(ctx, 'open', Math.round(h.x), Math.round(h.y)); }
    ctx.save();`],
  // the wardrobe, opened in the lobby
  main("  if (state !== 'training' && !(L.use === 'shop' && canBuy(player))) { locker = null; return; }", "  if (state !== 'training' && state !== 'lobby' && !(L.use === 'shop' && canBuy(player))) { locker = null; return; }"),
  // the setup screen over the lobby: nothing behind it to do over
  main("  if (k === 'map' || k === 'mode') loadMap(settings.map === 'random' ? 'lab' : settings.map);   // the backdrop shows the map picked\n  makeFighters();\n  startRound();   // everyone placed again for the backdrop\n  round = 0;\n", ""),
  main("  loadMap(key === 'random' ? 'lab' : key);\n  makeFighters();\n  startRound();\n  round = 0;\n", ""),
  main("    if (state === 'title') { makeFighters(); startRound(); round = 0; state = 'title'; banner = null; }\n", "    if (!bots) useSkill(key);\n"),
  main("'MAIN MENU'", "'LOBBY'", 'all'),
  // on a phone: the lobby's stick and buttons
  main("const touchCombat = () => ['intro', 'fight', 'end', 'training'].includes(state)", "const touchCombat = () => ['lobby', 'intro', 'fight', 'end', 'training'].includes(state)"),
  main("  combat: touchCombat,\n", "  combat: touchCombat,\n  lobby: () => state === 'lobby',\n  near: () => state === 'lobby' && !!nearStation(player),\n"),

  // ---------- only the skills you've got ----------
  main("note: `${+(SKILL_CD[k.key] * mul).toFixed(1)} S` }));", "note: `${+(SKILL_CD[k.key] * mul).toFixed(1)} S`, lock: !forBots && !hostWallet.has(k.key) }));"),
  main("    const it = P.items[i !== null ? +i : P.sel];\n    picker = null;", "    const it = P.items[i !== null ? +i : P.sel];\n    if (it?.lock) return;   // (not theirs: it's in the shop)\n    picker = null;"),
  main("  const items = SKILL_INFO.filter((k) => skillOK(k.key)), n = items.length;", "  const items = SKILL_INFO.filter((k) => skillOK(k.key) && hostWallet.has(k.key)), n = items.length;"),
  net("ok = SKILLS.filter(([k]) => !k || !bans.includes(k))", "ok = SKILLS.filter(([k]) => !k || (!bans.includes(k) && hostWallet.has(k)))"),
  net("  me: () => myId(),\n", "  me: () => myId(),\n  get skill() { return N.skill; },\n  setSkill: (k) => setMySkill(k),\n"),
  // (the host goes by what the server says each has)
  net("N.members.push({ id: from, name, skill: m.skill ?? null,", "N.members.push({ id: from, name, skill: hostHere.has(from, m.skill) ? m.skill ?? null : 'grapple',"),
  net("    x.skill = typeof m.skill === 'string' ? m.skill : null;", "    x.skill = typeof m.skill === 'string' ? (hostHere.has(from, m.skill) ? m.skill : 'grapple') : null;"),
  net("A.game.pickNext(f, typeof m.skill === 'string' ? m.skill : null);", "A.game.pickNext(f, typeof m.skill === 'string' && hostHere.has(from, m.skill) ? m.skill : null);"),

  // ---------- one server, the one you're in: straight to its rooms ----------
  net("export function openOnline() {\n  A.state = 'net-servers';\n}", "export function openOnline() {\n  A.state = 'net-lobby';\n  enterServer(SERVERS[0]);\n}"),
  net("  A.state = N.lobby ? 'net-lobby' : 'net-servers';", "  A.state = N.lobby ? 'net-lobby' : 'lobby';"),
  net("  N.lobby = null;\n  A.state = 'net-servers';", "  N.lobby = null;\n  A.state = 'lobby';"),
  net("  N.busy = `CONNECTING TO ${server.name}...`;\n", "  N.busy = 'LOOKING FOR ROOMS...';\n"),
  net("M  SERVERS'", "M  BACK'"),
  net("'CHANGE SERVER'", "'BACK TO THE LOBBY'"),
  net("`${N.server?.name ?? ''} LOBBY`", "'FIND A ROOM'"),
  net("'NO ROOMS ON THIS SERVER YET - MAKE ONE, AND TELL YOUR FRIENDS WHICH SERVER'", "'NO ROOMS YET - MAKE THE FIRST ONE'"),
];
