-- arena/main.js, part 4 of 4: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/main.js"]
local M_arena_touch = R["arena/touch.js"]
local M_arena_fighter = R["arena/fighter.js"]
local M_combat_weapons = R["combat/weapons.js"]
local M_arena_maps = R["arena/maps.js"]
local M_arena_lobby = R["arena/lobby.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_arena_skins = R["arena/skins.js"]
local M_combat_melee = R["combat/melee.js"]
local M_arena_online = R["arena/online.js"]
local M_arena_ai = R["arena/ai.js"]
local M_ui_font = R["ui/font.js"]
local M_arena_skills = R["arena/skills.js"]
local M_arena_adapt = R["arena/adapt.js"]
local function hoist()

end
local function run()
	M.touching = function(_, f, x, y, r)
			if r == nil then
				r = 12
			end
			return (((((((if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") else f.alive)) and (not (f.phase and f.phase ~= 0 and f.phase ~= ""))) and (not (f.jump and f.jump ~= 0 and f.jump ~= ""))) and (not (f.wraith and f.wraith ~= 0 and f.wraith ~= ""))) and (not JS.truthy(JS.get(f, "shade", "get_shade")))) and (math.abs((f.x or 0/0) - (x or 0/0)) < (r or 0/0))) and (math.abs((f.y or 0/0) - (y or 0/0)) < 20)
		end
	M.say = function(_, text, color, sub, t)
			if t == nil then
				t = 1.4
			end
			M.banner = {text = text, sub = sub, t = t, color = color}
		end
	-- ---------- the shop (BUY & FIGHT) ----------
	-- What can be had, and for how much: the guns that turn up and a few pistols - by the sort of gun - and grenades, ammo.
	M.SHOP_GUNS = function(_)
			return JS.concat(G.Set.new(JS.concat(JS.arr({[0] = "m9", "glock", "usp", "p99", "deagle", "revolver", length = 6}), M.GUN_POOL))):filter(function(_, k)
				return (if M_combat_weapons.WEAPONS[k] and M_combat_weapons.WEAPONS[k] ~= 0 and M_combat_weapons.WEAPONS[k] ~= "" and M_combat_weapons.WEAPONS[k] == M_combat_weapons.WEAPONS[k] then M.gunOK(nil, k) else M_combat_weapons.WEAPONS[k])
			end):map(function(_, k) return M_combat_weapons.WEAPONS[k] end)
		end
	M.CLASS_PRICE = JS.ordered({pistol = 400, smg = 1250, shotgun = 1500, rifle = 2700, sniper = 3800, lmg = 4200}, {"pistol", "smg", "shotgun", "rifle", "sniper", "lmg"})
	M.priceOf = function(_, d)
			local _t2
			if d.key == "m9" then
				_t2 = 200
			else
				local _t1 = M.CLASS_PRICE[d.cls]
				_t2 = (((if _t1 ~= nil then _t1 else 1000) or 0/0) + (if d.cls == "pistol" and (JS.get(d, "damage", "get_damage") or 0/0) > 60 then 300 else 0) or 0/0) + (if d.cls == "sniper" and (JS.get(d, "damage", "get_damage") or 0/0) > 180 then 900 else 0)
			end
			return _t2
		end
	M.shopTabs = function(_)
			return JS.concat(M_combat_weapons.WEAPON_CLASSES:map(function(_, c)
				return {label = c.label, items = M.SHOP_GUNS(nil):filter(function(_, d) return d.cls == c.cls end):map(function(_, d) return JS.assign({}, M.gunItem(nil, d), {price = M.priceOf(nil, d)}) end)}
			end):filter(function(_, t) return t.items.length end), JS.arr({[0] = {label = "GEAR", items = JS.arr({[0] = {kind = "nades", key = "frag", name = "FRAG GRENADE", img = M.NADES, price = 300, desc = "ONE MORE - YOU CAN CARRY 3"}, {kind = "nades", key = "impact", name = "IMPACT GRENADE", img = M.IMPACT_PAIR, price = 400, desc = "ONE MORE - YOU CAN CARRY 3"}, {kind = "ammo", name = "AMMO", img = M.AMMO, price = 200, desc = "THE MAG FULL, AND FOUR MORE"}, length = 3})}, length = 1}))
		end
	M.canBuy = function(_, f)
			local _t1 = M.mode(nil).economy
			return ((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then M.state == "intro" else _t1)) and (not not JS.truthy(f and f.alive))
		end
	-- S tapped twice quickly drops through the catwalk underfoot
	M.lastDownTap = -9
	-- A direction tapped twice quickly (A A / D D) starts a run. It keeps running
	-- as long as either direction is held - turning round included - and ends
	-- once you stop (nothing held for a moment).
	M.lastTap = JS.ordered({KeyA = -9, KeyD = -9}, {"KeyA", "KeyD"})
	M.run = false
	M.runIdle = 0
	M.cardPin = nil
	M.phoneTarget = nil
	-- the right mouse button held down (the input only tracks the left one)
	M.rightHeld = false
	M.canvas:addEventListener("pointerdown", function(_, e)
			if e.button == 2 then
				M.rightHeld = true
			end
		end)
	G.addEventListener(nil, "pointerup", function(_, e)
			if e.button == 2 then
				M.rightHeld = false
			end
		end)
	G.addEventListener(nil, "blur", function(_)
			M.rightHeld = false
			return false
		end)
	M.IDLE = JS.ordered({
			move = 0,
			up = false,
			down = false,
			jump = false,
			jumpHeld = false,
			fire = false,
			aim = nil,
			reload = false,
			roll = false,
			melee = false,
			grenade = false,
			pickup = false,
			slot = 0,
			cycle = 0,
		}, {"move", "up", "down", "jump", "jumpHeld", "fire", "aim", "reload", "roll", "melee", "grenade", "pickup", "slot", "cycle"})
	-- ---------- shadow clones ----------
	-- A double made by the shadow clone skill: a bot, but a poor one - its aim
	-- swings round slowly (anyone quick gets away from it), it only gets a shot
	-- off now and then, and it never throws, rolls or picks anything up.
	M.decoys = JS.arr({length = 0})
	-- ---------- archery ----------
	-- The archery skill's shot: one arrow of light up into the air that bursts
	-- (a flash, a ring) into an arrow for each foe that was locked on - fanned out
	-- and then curving round after them. They turn only so fast, so a quick foe
	-- can get out of the way (or roll under one); walls stop them, and each one
	-- stops in the first foe it hits.
	M.ARROW_DMG = 55
	M.ARROW_SPEED = 560
	M.ARROW_TURN = 6
	M.ARROW_DRAIN = 2
	M.ARROW_RING = 0.45
	-- One that had nobody to go for, come down: a little burst where it lands.
	M.ARROW_BURST = 30
	-- ---------- murasaki ----------
	-- The murasaki skill's shot: the purple orb, straight down the aim, picking up
	-- speed. Nothing stops it - it goes through walls - and anyone it passes
	-- through takes a terrible hit and is flung along with it; crates and drums in
	-- its way are gone. A beam of purple light runs back along the way it came,
	-- lightning crackles off it, the screen shakes; when it's run its course it
	-- fades out and the beam with it, leaving a drift of purple behind.
	M.VOID_DMG = 150
	M.VOID_RANGE = 600
	M.VOID_SPEED = 760
	M.VOID_R = 16
	-- ---------- flame fist ----------
	-- Where the flame fist lands (on someone, a wall, or just the air at the end of
	-- its dash) it all goes up: anyone else close by is caught in it and thrown
	-- back, crates and drums nearby are smashed or set off, and the blast itself
	-- (see flame.js) - a flash, a fireball, a ring of fire, tongues of flame - with
	-- sparks, smoke, a scorch on whatever it hit and the screen shaking.
	M.FIST_SPLASH = 45
	M.FIST_R = 72
	M.FIST_LIFE = 0.6
	-- ---------- galaxy ----------
	-- The galaxy skill, once it's cast: a black hole opens where the circle was
	-- (it goes through walls, as space does) and drags in every foe near it -
	-- harder the closer they are, lifting them off their feet - burning anyone
	-- right in it, and everything loose about too: crates and drums, guns and
	-- medkits lying about, grenades in the air, weapons flying. Then it goes off:
	-- a terrible hit to anyone close, flung away, crates and drums gone, the
	-- loose things thrown out, the screen shaking (the look of it: galaxy.js).
	M.GAL_HOLE = 1.5
	M.GAL_BOOM = 0.7
	M.GAL_R = 24
	M.GAL_PULL_R = 110
	M.GAL_PULL = 2000
	M.GAL_BURN = 16
	M.GAL_DMG = 150
	M.GAL_BLAST_R = 72
	-- After the lighting: the hole, then the blast - and the flying swords' circle and the swords hanging there -
	-- behind the fighters and everything else in the world - drawn on a layer of their own with every
	-- fighter, crate, drum, gun lying about, grenade and thrown weapon cut out of
	-- it, so they show in front of it (the glow round each goes straight on the
	-- scene). The magic circles - being cast, and fading as the hole opens - go
	-- on top of it all, as before.
	M.galaxyLayer = nil
	-- ---------- flying swords ----------
	-- Called up by the skill: swords of light (as many as it had the stamina for) come out of the circle behind their summoner and hang there in a
	-- fan, not going round. With a foe in reach and in sight they all turn to point at them; then, one at a time, one
	-- draws back and flies straight in to stab them - steering after them a little, stopped by a wall, one blow each.
	-- The skill's wait starts when the last has gone, or they burn out unused. The look of it: swords.js.
	M.SWORD_LIFE = 12
	M.SWORD_COUNT = 5
	M.SWORD_RANGE = 230
	M.SWORD_EVERY = 0.35
	M.SWORD_HIT = 32
	M.SWORD_AIM = 0.16
	M.SWORD_SPEED = 580
	M.SWORD_REACH = 320
	M.SWORD_TURN = 6
	M.SWORD_COME = 0.75
	M.STAB_LIFE = 0.45
	-- where they hang, from the summoner's feet, and which way from straight up they point
	M.SWORD_REST = JS.arr({[0] = JS.ordered({x = 0, y = -46, a = 0}, {"x", "y", "a"}), JS.ordered({x = -16, y = -38, a = -0.14}, {"x", "y", "a"}), JS.ordered({x = 16, y = -38, a = 0.14}, {"x", "y", "a"}), JS.ordered({x = -21, y = -17, a = -0.42}, {"x", "y", "a"}), (JS.ordered({x = 21, y = -17, a = 0.42}, {"x", "y", "a"})), length = 5})
	-- (fewer than five: which of the places they take, so that the fan stays even)
	M.SWORD_PLACES = JS.ordered({[1] = JS.arr({[0] = 0, length = 1}), [2] = JS.arr({[0] = 1, 2, length = 2}), [3] = JS.arr({[0] = 0, 1, 2, length = 3}), [4] = JS.arr({[0] = 1, 2, 3, 4, length = 4}), [5] = JS.arr({[0] = 0, 1, 2, 3, 4, length = 5})}, {1, 2, 3, 4, 5})
	M.turnTo = function(_, a, to, by)
			return (a or 0/0) + math.max(-(by or 0/0), math.min((by or 0/0), math.atan2(math.sin((to or 0/0) - (a or 0/0)), math.cos((to or 0/0) - (a or 0/0)))))
		end
	-- ---------- the vampire's bats ----------
	-- A swarm bursting out every way from the caster. Each flies on with a flutter, going for the nearest foe it can smell;
	-- it bites once and it's done, and the blood it drew goes back to the caster, twice over as health. Walls turn them.
	M.BAT_COUNT = 16
	M.BAT_SPEED = 215
	M.BAT_LIFE = 1.15
	M.BAT_BITE = 10
	M.BAT_SMELL = 130
	M.BAT_TURN = 5
	M.BAT_DRAIN = 2
	-- (each bat's streak is kept here, on whoever's screen it is, by its seed: online the bats come in fresh every time)
	M.batTrails = G.Map.new()
	-- ---------- the blue shield's burst, the hack's wave ----------
	-- ---------- the jumper's rifts ----------
	-- While the jumper's in the other place, the path's laid after them; once they're out, the second rift opens there and
	-- the two are joined. Anyone at all who steps into one goes as light along the path, as it was walked, and out of the
	-- other - a moment before they'll go back in. The rifts last RIFT_LIFE; a path too short is no rift at all.
	M.RIFT_LIFE = 14
	M.RIFT_SPEED = 480
	M.RIFT_MIN = 40
	M.RIFT_MAX = 640
	M.RIFT_POINTS = 320
	M.RIFT_IN = 11
	M.RIFT_AGAIN = 1.2
	M.RIFT_HURT = 25
	M.riftLen = function(_, r)
			local d = 0
			r.lens = JS.arr({[0] = 0, length = 1})
			do
				for i = 1, (JS.len(r.path) or 0/0) - 1 do
					do
						local _t2 = r.lens
						d = d + JS.hypot((r.path[i].x or 0/0) - (r.path[i - 1].x or 0/0), (r.path[i].y or 0/0) - (r.path[i - 1].y or 0/0))
						local _t1 = d
						_t2:push(_t1)
					end
				end
			end
			return d
		end
	M.CHIDORI_DMG = 120
	M.STEAL_HACK = 1.5
	M.CARD_SHARE = 170
	-- The ring of it as the card lands goes out to CARD_SHARE: teammates in it get their share (green: all of it); and foes
	-- in it get the other side of the card - red: burnt (CARD_BURN), blue: thrown back out of it, purple: dazzled (their
	-- guns won't fire for CARD_DAZZLE), the joker: all three. (Green does nothing to foes: it's all for your side.)
	M.CARD_BURN = 20
	M.CARD_DAZZLE = 1.2
	M.CARD_SHOT = 0.15
	M.SHIELD_BLAST = 26
	M.SHIELD_REACH = 68
	M.BURST_LIFE = 0.7
	M.HACK_REACH = 170
	-- ---------- golden fangs ----------
	-- Thrown fanned out the way they aim, each flies straight through whoever's in its way (once each) till it's in a
	-- wall or out of reach (it hangs there in the air). Called back, every one comes flying home to its owner - quicker as
	-- it goes, through walls, through anyone in the way, as hard as it went out - and is gone once it's back in the hand.
	-- (The owner's side of it: Fighter.updateFang.)
	M.FANG_N = 5
	M.FANG_SPREAD = 0.6
	M.FANG_SPEED = 820
	M.FANG_REACH = 420
	M.FANG_HIT = 30
	M.FANG_HOME = 1000
	M.FANG_PULL = 3400
	M.FANG_BACK_HIT = 30
	M.FANG_RIP = 12
	-- (the sixth, the mark: straight at the mouse, quicker, no further than FANG_REACH, stopped by a wall - gone if it
	-- hits nothing; whoever it hits, it sticks in and marks)
	M.FANG_MARK_HIT = 15
	M.FANG_DASH_HIT = 35
	M.FANG_STAB = 16
	M.FANG_TURN = 0.12
	-- ---------- the target lock's missiles ----------
	-- Off the shoulder, kicked up and back a little, then after whoever's locked: quicker as they go, but only turning so
	-- fast (MIS_TURN) - so a quick enough change of direction, or a wall in the way, gets out of one. A little blast where
	-- one goes off: not much (MIS_DMG at most), a shove. They burn out after MIS_LIFE.
	M.MIS_SPEED = 340
	M.MIS_TURN = 6.5
	M.MIS_LIFE = 2.6
	M.MIS_DMG = 20
	M.MIS_R = 26
	-- ---------- enuma elish ----------
	-- The beam (fighter.js: updateEa; its looks: eafx.js). Nothing stops it - walls, floors, it's through them all - and
	-- whoever's in it is torn at as long as they stay there: a hard first hit, then one every EA_EVERY, thrown along it.
	-- Crates and drums in it are gone; where it runs through rock, sparks and dust are thrown off. The further down it, the
	-- less it hurts: at EA_RANGE, EA_FAR of what it does up close.
	M.EA_W = 17
	M.EA_FIRST = 40
	M.EA_HIT = 24
	M.EA_EVERY = 0.1
	M.EA_FAR = 0.4
	M.eaHits = G.WeakMap.new()
	-- ---------- excalibur ----------
	-- The wave of light (fighter.js: updateExcal; its looks: holyfx.js): as with enuma elish, through everything - but it
	-- goes where it was sent and isn't turned. Its front hits hard and throws them; then, while they're still in it, less -
	-- and anyone who got out of the way of the front (over it, say: the thread of light before it shows where) and comes
	-- down into it after only gets the less.
	M.EX_W = 24
	M.EX_FIRST = 98
	M.EX_HIT = 12
	M.EX_EVERY = 0.1
	-- ---------- guanyin (fighter.js: updateGuan; its looks: guanyin.js) ----------
	-- how far risen it is, and how far gone
	M.guanK = function(_, m)
			return {rise = (if m.phase == "pray" then math.min(1, (m.t or 0/0) / 0.8) else 1), fade = (if m.phase == "out" then math.max(0, 1 - (m.t or 0/0) / 0.6) else 1)}
		end
	-- ---------- adaptation: the wheel over the head, and what it's adapted to ----------
	M.BARREL_ICON = M.sprite(nil, 9, 11, function(_, g)
			-- a red drum, a warning band round it
			M_engine_pixel.rect(nil, g, M.K, 1, 0, 7, 11)
			M_engine_pixel.rect(nil, g, M.K, 0, 1, 9, 9)
			M_engine_pixel.rect(nil, g, "#b8241c", 1, 1, 7, 9)
			M_engine_pixel.rect(nil, g, "#e8542c", 2, 1, 2, 9)
			M_engine_pixel.rect(nil, g, "#6a1010", 7, 1, 1, 9)
			M_engine_pixel.rect(nil, g, "#ffd25a", 1, 4, 7, 2)
			M_engine_pixel.rect(nil, g, "#2a2a2a", 3, 4, 1, 2)
			M_engine_pixel.rect(nil, g, "#2a2a2a", 6, 4, 1, 2)
		end)
	-- ---------- Sandevistan ----------
	-- While anyone has it going the world is all but stopped (see tick): drained of colour, the ones with it in full colour
	-- over the top of that, their after-images strung out behind them.
	M.sandeUsers = function(_)
			return M.game.fighters:filter(function(_, f) return (if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then f.sande else f.alive) end)
		end
	M.sandeOut = 0
	-- ---------- world updates ----------
	-- Space torn up, and shots: a judgement cut's sphere is a hole nothing gets through - any shot in it, whoever's, is
	-- gone (so nobody in it can shoot out either); a galaxy's black hole bends shots going by it toward it, harder the
	-- nearer - but they fly on through, as fast as ever, only the way they're going changed.
	M.BEND_R = 150
	M.BEND_TURN = 12
	-- A glint across a pickup: a bright slanted band sweeping over the item's own
	-- pixels, left to right (k 0..1). Made at the image's own resolution, so it
	-- lines up with the 2x art pixel for pixel.
	M.glint = nil
	-- ---------- camera ----------
	M.spectating = nil
	M.titlePan = 0
	M.LOOK_DEAD_X = 90
	M.LOOK_DEAD_Y = 64
	M.LOOK_EASE = 2.6
	M.lookX = 0
	M.lookY = 0
	M.wasAlive = false
	M.justDied = false
	-- The back wall's glowing fittings (screens, tanks, the cabinets) glow after
	-- the lighting - but they're behind everything, so they go on a layer of
	-- their own with whatever's standing in front (fighters, crates) cut out of
	-- it, and that's added over the scene.
	M.decoLayer = nil
	-- ---------- sound ----------
	-- The volumes: a panel over whatever's up (from the main menu, the pause menu, the room's menu).
	M.soundPanel = false
	M.SOUND_ROWS = JS.arr({[0] = JS.arr({[0] = "master", "ALL SOUND", length = 2}), JS.arr({[0] = "sfx", "EFFECTS", length = 2}), (JS.arr({[0] = "music", "MUSIC", length = 2})), length = 3})
	M.soundBars = JS.arr({length = 0})
	M.soundDrag = nil
	-- The pause menu: buttons (or their keys).
	M.canReset = function(_) return (M.state == "fight" or M.state == "training") and M.player.alive end
	M.pauseItems = function(_)
			return JS.concat(JS.arr({[0] = JS.arr({[0] = "resume", "RESUME", "M", length = 3}), length = 1}), (if JS.truthy(M.canReset(nil)) then JS.arr({[0] = JS.arr({[0] = "kill", "RESET CHARACTER (DIE)", "K", length = 3}), length = 1}) else JS.arr({length = 0})), JS.arr({[0] = JS.arr({[0] = "sound", "SOUND", "N", length = 3}), (JS.arr({[0] = "hud", "HIDE THE HUD (FOR VIDEO)", "\\", length = 3})), length = 2}), (if M.state == "training" then JS.concat(JS.arr({[0] = JS.arr({[0] = "room", "ROOM, BOTS, SETTINGS (TAB)", "TAB", length = 3}), (JS.arr({[0] = "clear", "CLEAR THE DPS", "T", length = 3})), length = 2}), (if M.isAdmin(nil, M.myRole(nil)) then JS.arr({[0] = JS.arr({[0] = "reset", "RESET THE RANGE", "R", length = 3}), length = 1}) else JS.arr({length = 0})), (if M_arena_online.online.training then JS.arr({[0] = JS.arr({[0] = "leave", (if M_arena_online.online.isHost then "CLOSE THE ROOM" else "LEAVE THE ROOM"), "L", length = 3}), length = 1}) else JS.arr({length = 0})), JS.arr({[0] = JS.arr({[0] = "menu", "LOBBY", "Q", length = 3}), length = 1})) else JS.arr({[0] = JS.arr({[0] = "restart", "RESTART THE MATCH", "R", length = 3}), JS.arr({[0] = "setup", "ROOM SETUP", "S", length = 3}), (JS.arr({[0] = "menu", "LOBBY", "Q", length = 3})), length = 3})))
		end
	-- The main game's HUD colours.
	M.HUDC = JS.ordered({
			frame = "#050604",
			panel = "#1b2117",
			panelHi = "#2c3526",
			hp = "#d7313d",
			hpHi = "#ff6670",
			hpLost = "#f4e7d0",
			stamina = "#3fd0a0",
			staminaHi = "#8af0cc",
			barBg = "#0f130d",
			text = "#e8ecd8",
			red = "#ff4a4a",
			dim = "#6f7a62",
		}, {"frame", "panel", "panelHi", "hp", "hpHi", "hpLost", "stamina", "staminaHi", "barBg", "text", "red", "dim"})
	-- A card for every fighter along the top, in the main game's style (no
	-- backing, straight over the scene): the portrait, name and rounds won, health
	-- (what was just lost trails off in pale) and stamina, and the four slots. You and your team from the left edge going right, everyone
	-- else from the right edge going left. Returns where the row ends (device px).
	M.cardsRight = 0
	-- The whole of the wait a skill's on: its own - or, for the skill thief after a hack, however long that one is.
	M.cdTotal = function(_, f)
			return (if JS.get(f, "usingSkill", "get_usingSkill") == "steal" and f.stealWait and f.stealWait ~= 0 and f.stealWait ~= "" then math.max((f.stealWait or 0/0), 0.01) else M_arena_fighter.SKILL_CD[JS.get(f, "usingSkill", "get_usingSkill")])
		end
	-- A skill going (cast, out, or what it called up still about).
	M.skillOn = function(_, f)
			return ((not not (f.guan and f.guan ~= 0 and f.guan ~= "") or not not (f.truck and f.truck ~= 0 and f.truck ~= "") or not not (f.roarCast and f.roarCast ~= 0 and f.roarCast ~= "") or not not (f.adaptCast and f.adaptCast ~= 0 and f.adaptCast ~= "") or not not (f.fang and f.fang ~= 0 and f.fang ~= "") or not not (f.aurum and f.aurum ~= 0 and f.aurum ~= "") or not not (f.reap and f.reap ~= 0 and f.reap ~= "") or not not (f.ea and f.ea ~= 0 and f.ea ~= "") or not not (f.xc and f.xc ~= 0 and f.xc ~= "") or not not (f.jc and f.jc ~= 0 and f.jc ~= "") or not not (f.cloak and f.cloak ~= 0 and f.cloak ~= "") or not not (f.decoy and f.decoy ~= 0 and f.decoy ~= "") or not not (f.bow and f.bow ~= 0 and f.bow ~= "") and not (f.bow.fired and f.bow.fired ~= 0 and f.bow.fired ~= "") or not not (f.mura and f.mura ~= 0 and f.mura ~= "") or not not (f.blaze and f.blaze ~= 0 and f.blaze ~= "") or not not (f.gal and f.gal ~= 0 and f.gal ~= "") or not not (f.summon and f.summon ~= 0 and f.summon ~= "") or not not (f.batCast and f.batCast ~= 0 and f.batCast ~= "") or not not (f.wraith and f.wraith ~= 0 and f.wraith ~= "") or not not (f.chidori and f.chidori ~= 0 and f.chidori ~= "") or not not (f.octo and f.octo ~= 0 and f.octo ~= "") or not not (f.steal and f.steal ~= 0 and f.steal ~= "") or not not (f.phase and f.phase ~= 0 and f.phase ~= "") or not not (f.deflect and f.deflect ~= 0 and f.deflect ~= "") or not not (f.sande and f.sande ~= 0 and f.sande ~= "") or not not (f.lockOn and f.lockOn ~= 0 and f.lockOn ~= "") or not not (f.barrier and f.barrier ~= 0 and f.barrier ~= "") or not not (f.card and f.card ~= 0 and f.card ~= "") or not not (f.hackCast and f.hackCast ~= 0 and f.hackCast ~= "")) or M.game.swordSets:some(function(_, d) return d.owner == f end)) or (not not (f.swordsOut and f.swordsOut ~= 0 and f.swordsOut ~= ""))
		end
	-- The room's setup screen (single player): the settings in two columns (click a
	-- half, or W S to pick and A D to change), the controls, START.
	M.menuSel = 0
	M.CONTROLS = JS.arr({[0] = "A D  WALK      A A / D D  RUN      W / SPACE  JUMP (TWICE IN THE AIR)      S  CROUCH      S S  DROP DOWN", "SHIFT  ROLL      MOUSE  AIM AND SHOOT      R  RELOAD      Q  SKILL      RIGHT CLICK  QUICK MELEE      F  GRENADE", "1  MELEE      2  GUN      3  GRENADE      G  THROW WHAT YOU HOLD      E  PICK UP / SWAP", "HIT SOMEONE WITH MELEE AS THEY SHOOT AND THEIR GUN FLIES OUT OF THEIR HANDS", length = 4})
	M.menuPage = 0
	M.PAGE_ROWS = 7
	-- The maps' pictures: made the first time they're asked for, from the map itself, without the headroom over it.
	M.mapThumbs = G.Map.new()
	-- ---------- training ----------
	-- A big test room: the armory's cabinets (open one with E - every gun and
	-- melee weapon, the skills, medkits and drinks), a firing range with dummies,
	-- a movement course, a grapple shaft and a yard of crates to smash (they come
	-- back) - with the main game's DPS meter.
	-- What you're doing to the dummies, a burst at a time: it starts with your first hit and it's over when you've stopped
	-- for STATS_GAP - DPS is the burst's damage over the burst's length (never less than a second), and it stays up to read
	-- when you stop, until you start again. PEAK: the most done in any one second. All on the wall clock, Sandevistan or not.
	M.STATS_GAP = 2.5
	M.stats = JS.ordered({
			dps = 0,
			peak = 0,
			burst = 0,
			time = 0,
			hits = 0,
			heads = 0,
			last = 0,
			dist = 0,
			going = false,
			startT = 0,
			lastT = 0,
			recent = JS.arr({length = 0}),
			taken = JS.arr({length = 0}),
			takenDps = 0,
			now = function(_) return (G.performance:now() or 0/0) / 1000 end,
			record = function(self, dmg, kind, dist)
			local now = self:now()
			if not self.going then
				G.Object:assign(self, {
						going = true,
						startT = now,
						burst = 0,
						hits = 0,
						heads = 0,
						peak = 0,
						recent = JS.arr({length = 0}),
					})
			end
			self.burst = (self.burst or 0/0) + (dmg or 0/0)
			self.hits = (self.hits or 0/0) + 1
			if kind == "head" then
				self.heads = (self.heads or 0/0) + 1
			end
			self.last = dmg
			if dist ~= nil then
				self.dist = dist
			end
			self.lastT = now
			self.recent:push(JS.arr({[0] = now, dmg, length = 2}))
		end,
			hurt = function(self, dmg) self.taken:push(JS.arr({[0] = self:now(), dmg, length = 2})) end,
			update = function(self)
			local now = self:now()
			self.taken = self.taken:filter(function(_, _p1)
					local t = _p1[0]
					return (now or 0/0) - (t or 0/0) < 2
				end)
			self.takenDps = (self.taken:reduce(function(_, n, _p2)
					local d = _p2[1]
					return JS.add(n, d)
				end, 0) or 0/0) / 2
			if not self.going then
				return
			end
			if (now or 0/0) - (self.lastT or 0/0) > 2.5 then
				self.going = false
				return
			end
			self.time = math.max(0, (self.lastT or 0/0) - (self.startT or 0/0))
			self.dps = (self.burst or 0/0) / math.max(1, ((if (now or 0/0) - (self.startT or 0/0) < 1 then 1 else self.time) or 0/0))
			self.recent = self.recent:filter(function(_, _p1)
					local t = _p1[0]
					return (now or 0/0) - (t or 0/0) < 1
				end)
			self.peak = math.max((self.peak or 0/0), (self.recent:reduce(function(_, n, _p2)
					local d = _p2[1]
					return JS.add(n, d)
				end, 0) or 0/0))
		end,
			reset = function(self)
			G.Object:assign(self, {
					dps = 0,
					peak = 0,
					burst = 0,
					time = 0,
					hits = 0,
					heads = 0,
					last = 0,
					dist = 0,
					going = false,
					startT = 0,
					lastT = 0,
					recent = JS.arr({length = 0}),
					taken = JS.arr({length = 0}),
					takenDps = 0,
				})
		end,
		}, {"dps", "peak", "burst", "time", "hits", "heads", "last", "dist", "going", "startT", "lastT", "recent", "taken", "takenDps", "now", "record", "hurt", "update", "reset"})
	-- Training each frame: smashed crates come back, dummies heal up and the walking one walks.
	M.AT_EASE = 0.6
	-- ---------- training: the room (TAB) ----------
	-- The room's settings (the host's say, or an admin's: online they come to everyone with the game - see online.js),
	-- everyone training in it (you, and online the others), the bots put in it, where each comes back in, where to go.
	M.trainCfg = JS.ordered({immortal = true, endless = false, cooldowns = false, shooters = true, pvp = true}, {"immortal", "endless", "cooldowns", "shooters", "pvp"})
	M.isTrainee = function(_, f)
			return not not (f and f ~= 0 and f ~= "") and not (f.dummy and f.dummy ~= 0 and f.dummy ~= "") and not (f.bot and f.bot ~= 0 and f.bot ~= "") and not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") and (f == M.player or not not (f.peer and f.peer ~= 0 and f.peer ~= ""))
		end
	M.trainees = function(_) return M.game.fighters:filter(M.isTrainee) end
	-- (nearest of those training to (x, y), alive - for the dummies to look at, the shooters to shoot at)
	M.nearestTrainee = function(_, x, y, ok)
			if ok == nil then
				ok = function(_) return true end
			end
			local _t1 = M.trainees(nil):filter(function(_, t)
				return ((if t.alive and t.alive ~= 0 and t.alive ~= "" and t.alive == t.alive then not JS.truthy(JS.get(t, "hidden", "get_hidden")) else t.alive)) and ok(nil, t)
			end):sort(function(_, a, b) return JS.hypot((a.x or 0/0) - (x or 0/0), (a.y or 0/0) - (y or 0/0)) - JS.hypot((b.x or 0/0) - (x or 0/0), (b.y or 0/0) - (y or 0/0)) end)[0]
			return (if _t1 ~= nil then _t1 else nil)
		end
	-- the places to go straight to (TAB, SPAWN): [name, cell column, floor row] - the map's own list
	M.trainAreas = function(_)
			return (M_arena_maps.MAPS.training.areas or JS.arr({length = 0})):map(function(_, _p1)
				local name, cx, floor = _p1[0], _p1[1], _p1[2]
				return {name = name, x = ((cx or 0/0) + 0.5 or 0/0) * 16, y = (JS.add(floor, M.level.pad or 0) or 0/0) * 16}
			end)
		end
	M.defaultSpawn = function(_) return M.level.spawns[0] end
	-- ---- the bots ----
	-- Each put in with how it's to be: FIGHTS (a bot) or STANDS STILL; its shots and blows hurt, or don't; killed, it
	-- comes back where it was put, stays dead, or can't die at all; a skill of its own, or none.
	M.BOT_OPTS = JS.ordered({side = JS.arr({[0] = JS.arr({[0] = "foe", "ENEMY", length = 2}), (JS.arr({[0] = "ally", "ON YOUR SIDE", length = 2})), length = 2}), fight = JS.arr({[0] = JS.arr({[0] = true, "FIGHTS", length = 2}), (JS.arr({[0] = false, "STANDS STILL", length = 2})), length = 2}), dmg = JS.arr({[0] = JS.arr({[0] = true, "ON", length = 2}), (JS.arr({[0] = false, "OFF", length = 2})), length = 2}), death = JS.arr({[0] = JS.arr({[0] = "back", "COMES BACK", length = 2}), JS.arr({[0] = "stay", "STAYS DEAD", length = 2}), (JS.arr({[0] = "never", "CAN'T DIE", length = 2})), length = 3}), skill = JS.arr({[0] = JS.arr({[0] = true, "RANDOM", length = 2}), (JS.arr({[0] = false, "NONE", length = 2})), length = 2})}, {"side", "fight", "dmg", "death", "skill"})
	M.trainBotOpts = JS.ordered({side = "foe", fight = true, dmg = true, death = "back", skill = true}, {"side", "fight", "dmg", "death", "skill"})
	M.trainBotN = 0
	-- ---- who may do what, and doing it ----
	-- (offline it's all yours; online the host's ROOT, admins may change the settings and the bots, kick players; ROOT
	-- alone makes admins and a new code)
	M.myRole = function(_) return (if M_arena_online.online.training then M_arena_online.online.myRole else "root") end
	M.isAdmin = function(_, role) return role == "root" or role == "admin" end
	-- (the host) someone in with the room's code: a fighter of their own, at the way in
	M.TRAIN_LOOKS = M.ROSTER:map(function(_, _p1)
			local color = _p1.color
			local hue = _p1.hue
			local sat = _p1.sat
			return {color = color, hue = hue, sat = sat}
		end)
	-- ---- the panel: the room's tabs in the armory (TAB) ----
	M.trainEdit = nil
	M.trainServer = 0
	M.trainSure = nil
	M.sureOf = function(_, id)
			if (M.trainSure and M.trainSure.id) == id and (G.performance:now() or 0/0) - (M.trainSure.at or 0/0) < 2500 then
				M.trainSure = nil
				return true
			end
			M.trainSure = {id = id, at = G.performance:now()}
			return false
		end
	M.asked = function(_, id) return (M.trainSure and M.trainSure.id) == id and (G.performance:now() or 0/0) - (M.trainSure.at or 0/0) < 2500 end
	M.TRAIN_TABS = JS.arr({[0] = JS.ordered({label = "ROOM", custom = "room", items = JS.arr({length = 0})}, {"label", "custom", "items"}), JS.ordered({label = "SETTINGS", custom = "cfg", items = JS.arr({length = 0})}, {"label", "custom", "items"}), JS.ordered({label = "PLAYERS", custom = "players", items = JS.arr({length = 0})}, {"label", "custom", "items"}), JS.ordered({label = "BOTS", custom = "bots", items = JS.arr({length = 0})}, {"label", "custom", "items"}), (JS.ordered({label = "SPAWN", custom = "spawn", items = JS.arr({length = 0})}, {"label", "custom", "items"})), length = 5})
	-- ---------- training: the cabinets ----------
	-- Walk up to one and press E: a panel of what's in it, in tabs. Take as much
	-- as you like - it stays open; M or E shuts it. Each cabinet is a list, so
	-- adding more (skills, items) is adding to it.
	M.DRINK = M.sprite(nil, 6, 10, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 6, 10)
			M_engine_pixel.rect(nil, g, "#c8d0d4", 1, 1, 4, 1)
			M_engine_pixel.rect(nil, g, "#2a9ad8", 1, 2, 4, 7)
			M_engine_pixel.rect(nil, g, "#1a6aa0", 4, 2, 1, 7)
			M_engine_pixel.rect(nil, g, "#ffd25a", 2, 3, 2, 1)
			M_engine_pixel.rect(nil, g, "#ffd25a", 1, 4, 2, 1)
			M_engine_pixel.rect(nil, g, "#ffd25a", 2, 5, 2, 1)
			M_engine_pixel.rect(nil, g, "#ffd25a", 3, 6, 1, 1)
		end)
	M.AMMO = M.sprite(nil, 11, 9, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 3, 11, 6)
			M_engine_pixel.rect(nil, g, "#4a5a3a", 1, 4, 9, 4)
			M_engine_pixel.rect(nil, g, "#5e7048", 1, 4, 9, 1)
			M_engine_pixel.rect(nil, g, "#2a3424", 4, 6, 3, 1)
			for i = 0, 3 do
				M_engine_pixel.rect(nil, g, "#e8b84a", 2 + i * 2, 1, 1, 3)
				M_engine_pixel.rect(nil, g, "#b8892e", 2 + i * 2, 0, 1, 1)
			end
		end)
	M.GRAPPLE_ICON = M.sprite(nil, 12, 10, function(_, g)
			for i = 0, 7 do
				M_engine_pixel.rect(nil, g, "#eef6ff", 1 + i, 9 - math.floor(i * 0.85 + 0.5), 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#4a5560", 8, 0, 4, 4)
			M_engine_pixel.rect(nil, g, "#c8d4dc", 9, 1, 2, 2)
			M_engine_pixel.rect(nil, g, "#c8d4dc", 11, 0, 1, 1)
			M_engine_pixel.rect(nil, g, "#c8d4dc", 8, 3, 1, 1)
		end)
	M.CLOAK_ICON = M.sprite(nil, 11, 11, function(_, g)
			-- a hooded figure fading out, a knife held point down
			for j = 0, 10 do
				for i = 0, 6 do
					local head = JS.hypot(i - 3, j - 3) < 3
					local body = j > 5 and math.abs(i - 3) < 2 + (j - 5) * 0.4
					if (head or body) and math.fmod(i + j, 2) == 0 then
						M_engine_pixel.rect(nil, g, "#7a6aa8", i, j, 1, 1)
					end
				end
			end
			M_engine_pixel.rect(nil, g, "#d8dce0", 9, 4, 1, 5)
			M_engine_pixel.rect(nil, g, "#5a4a3a", 8, 2, 3, 2)
		end)
	-- a stopwatch for the cooldown switch; struck through when it's off
	M.CLOCK = function(_, off)
			return M.sprite(nil, 9, 10, function(_, g)
				M_engine_pixel.rect(nil, g, M.K, 3, 0, 3, 1)
				for j = 0, 8 do
					for i = 0, 8 do
						local d = JS.hypot(i - 4, j - 5)
						if d < 4.4 then
							M_engine_pixel.rect(nil, g, (if d > 3.3 then "#c8d0d4" else "#1d3a44"), i, j + 1, 1, 1)
						end
					end
				end
				M_engine_pixel.rect(nil, g, "#8ff0ff", 4, 3, 1, 3)
				M_engine_pixel.rect(nil, g, "#8ff0ff", 5, 5, 2, 1)
				if off and off ~= 0 and off ~= "" then
					for i = 0, 8 do
						M_engine_pixel.rect(nil, g, "#c83a2a", i, 9 - i, 1, 1)
					end
				end
			end)
		end
	M.CLOCK_ON = M.CLOCK(nil, false)
	M.CLOCK_OFF = M.CLOCK(nil, true)
	M.CLONE_ICON = M.sprite(nil, 13, 11, function(_, g)
			-- two figures, one solid, one a dark shadow beside it, mist at their feet
			local fig = function(_, ox, a, b)
					for j = 0, 8 do
						for i = 0, 4 do
							local head = JS.hypot(i - 2, j - 2) < 2.2
							local body = j > 3 and math.abs(i - 2) < 1.5 + (j - 4) * 0.25
							if head or body then
								M_engine_pixel.rect(nil, g, (if i + j < 5 then a else b), (ox or 0/0) + i, j, 1, 1)
							end
						end
					end
				end
			fig(nil, 6, "#5a6a9a", "#3a4670")
			fig(nil, 1, "#d8dce0", "#9aa4b0")
			for i = 0, 12, 2 do
				M_engine_pixel.rect(nil, g, "#7a8aaa", i, 9 + (if JS.truthy(math.fmod(i, 4)) then 1 else 0), 2, 1)
			end
		end)
	M.BOW_ICON = M.sprite(nil, 14, 14, function(_, g)
			-- a bow of green light, seen side on, its string drawn back and an arrow on it, pointing up and to the right
			local ink = "#06180c"
			local limb = "#2ad05a"
			local hi = "#a8ffb8"
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = ink, (JS.arr({[0] = JS.arr({[0] = 2, 1, length = 2}), JS.arr({[0] = 3, 1, length = 2}), JS.arr({[0] = 4, 1, length = 2}), JS.arr({[0] = 5, 1, length = 2}), JS.arr({[0] = 6, 1, length = 2}), JS.arr({[0] = 7, 2, length = 2}), JS.arr({[0] = 8, 3, length = 2}), JS.arr({[0] = 9, 4, length = 2}), JS.arr({[0] = 9, 5, length = 2}), JS.arr({[0] = 10, 6, length = 2}), JS.arr({[0] = 10, 7, length = 2}), JS.arr({[0] = 10, 8, length = 2}), JS.arr({[0] = 10, 9, length = 2}), JS.arr({[0] = 11, 10, length = 2}), (JS.arr({[0] = 11, 11, length = 2})), length = 15})), length = 2}), JS.arr({[0] = limb, (JS.arr({[0] = JS.arr({[0] = 1, 2, length = 2}), JS.arr({[0] = 2, 2, length = 2}), JS.arr({[0] = 3, 2, length = 2}), JS.arr({[0] = 4, 2, length = 2}), JS.arr({[0] = 5, 2, length = 2}), JS.arr({[0] = 6, 2, length = 2}), JS.arr({[0] = 7, 3, length = 2}), JS.arr({[0] = 8, 4, length = 2}), JS.arr({[0] = 8, 5, length = 2}), JS.arr({[0] = 9, 6, length = 2}), JS.arr({[0] = 9, 7, length = 2}), JS.arr({[0] = 9, 8, length = 2}), JS.arr({[0] = 9, 9, length = 2}), JS.arr({[0] = 10, 10, length = 2}), (JS.arr({[0] = 10, 11, length = 2})), length = 15})), length = 2}), (JS.arr({[0] = hi, (JS.arr({[0] = JS.arr({[0] = 3, 2, length = 2}), JS.arr({[0] = 4, 2, length = 2}), JS.arr({[0] = 7, 3, length = 2}), JS.arr({[0] = 8, 4, length = 2}), (JS.arr({[0] = 9, 7, length = 2})), length = 5})), length = 2})), length = 3}), -1 do
				local c, cells = _v[0], _v[1]
				for _, _v in JS.of(cells) do
					local x, y = _v[0], _v[1]
					M_engine_pixel.rect(nil, g, c, x, y, 1, 1)
				end
			end
			-- the string: from the top tip back to the hand and down to the bottom tip
			for i = 0, 4 do
				M_engine_pixel.rect(nil, g, "#d8ffe0", 1 + i, 3 + i, 1, 1)
				M_engine_pixel.rect(nil, g, "#d8ffe0", 5 + i, 8 + math.floor(i * 0.7 + 0.5), 1, 1)
			end
			-- the arrow, from the hand out past the bow, white
			for i = 0, 7 do
				M_engine_pixel.rect(nil, g, (if i > 5 then "#ffffff" else "#7aff9a"), 4 + i, 8 - i, 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#ffffff", 10, 0, 3, 1)
			M_engine_pixel.rect(nil, g, "#ffffff", 12, 0, 1, 3)
			M_engine_pixel.rect(nil, g, "#7aff9a", 11, 1, 1, 1)
			M_engine_pixel.rect(nil, g, "#2ad05a", 2, 8, 2, 1)
			M_engine_pixel.rect(nil, g, "#2ad05a", 3, 9, 1, 2)
		end)
	M.VOID_ICON = M.sprite(nil, 15, 13, function(_, g)
			-- red from one side and blue from the other, meeting and going to a great purple orb with a white-hot heart
			local dot = function(_, x, y, c) return M_engine_pixel.rect(nil, g, c, x, y, 1, 1) end
			for j = 0, 12 do
				for i = 0, 14 do
					local d = JS.hypot(i - 7, j - 6.5)
					if d <= 5.6 then
						dot(nil, i, j, (if d > 4.7 then "#3a0a6a" else (if d > 3.8 then "#8a30e0" else (if d > 2.4 then "#c070ff" else (if d > 1.2 then "#f0d8ff" else "#ffffff")))))
					end
				end
			end
			-- the streams going in
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#ff3a4a", (JS.arr({[0] = JS.arr({[0] = 0, 2, length = 2}), JS.arr({[0] = 1, 2, length = 2}), JS.arr({[0] = 1, 3, length = 2}), JS.arr({[0] = 2, 3, length = 2}), (JS.arr({[0] = 3, 4, length = 2})), length = 5})), length = 2}), JS.arr({[0] = "#ffb0b8", (JS.arr({[0] = JS.arr({[0] = 0, 1, length = 2}), JS.arr({[0] = 2, 2, length = 2}), (JS.arr({[0] = 3, 3, length = 2})), length = 3})), length = 2}), JS.arr({[0] = "#3a9aff", (JS.arr({[0] = JS.arr({[0] = 14, 10, length = 2}), JS.arr({[0] = 13, 10, length = 2}), JS.arr({[0] = 13, 9, length = 2}), JS.arr({[0] = 12, 9, length = 2}), (JS.arr({[0] = 11, 8, length = 2})), length = 5})), length = 2}), (JS.arr({[0] = "#b8e0ff", (JS.arr({[0] = JS.arr({[0] = 14, 11, length = 2}), JS.arr({[0] = 12, 10, length = 2}), (JS.arr({[0] = 11, 9, length = 2})), length = 3})), length = 2})), length = 4}), -1 do
				local c, cells = _v[0], _v[1]
				for _, _v in JS.of(cells) do
					local x, y = _v[0], _v[1]
					dot(nil, x, y, c)
				end
			end
			-- a band of it going round
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 3, 7, length = 2}), JS.arr({[0] = 4, 8, length = 2}), JS.arr({[0] = 5, 9, length = 2}), (JS.arr({[0] = 6, 9, length = 2})), length = 4}), -1 do
				local x, y = _v[0], _v[1]
				dot(nil, x, y, "#ff8ac8")
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 11, 6, length = 2}), JS.arr({[0] = 10, 5, length = 2}), JS.arr({[0] = 9, 4, length = 2}), (JS.arr({[0] = 8, 4, length = 2})), length = 4}), -1 do
				local x, y = _v[0], _v[1]
				dot(nil, x, y, "#8ac8ff")
			end
		end)
	M.FIST_FIRE_ICON = M.sprite(nil, 11, 12, function(_, g)
			-- a fist with fire going up off it
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#7a1c12", 2, 0, 1, 2, length = 5}), JS.arr({[0] = "#7a1c12", 7, 1, 1, 2, length = 5}), JS.arr({[0] = "#d8341a", 3, 1, 2, 3, length = 5}), JS.arr({[0] = "#d8341a", 6, 2, 2, 2, length = 5}), JS.arr({[0] = "#ff6a1a", 2, 3, 7, 2, length = 5}), JS.arr({[0] = "#ffa92a", 3, 4, 5, 2, length = 5}), JS.arr({[0] = "#ffe066", 4, 5, 3, 1, length = 5}), JS.arr({[0] = "#1a1410", 1, 6, 9, 6, length = 5}), JS.arr({[0] = "#f0c4b0", 2, 7, 7, 4, length = 5}), JS.arr({[0] = "#d8a08c", 2, 10, 7, 1, length = 5}), JS.arr({[0] = "#d8a08c", 4, 7, 1, 3, length = 5}), (JS.arr({[0] = "#d8a08c", 6, 7, 1, 3, length = 5})), length = 12}), -1 do
				local c, x, y, w, h = _v[0], _v[1], _v[2], _v[3], _v[4]
				M_engine_pixel.rect(nil, g, c, x, y, w, h)
			end
		end)
	M.GALAXY_ICON = M.sprite(nil, 13, 11, function(_, g)
			-- a dark sphere with a violet rim and a white slash across it
			for j = 0, 10 do
				for i = 0, 12 do
					local d = JS.hypot(i - 6, j - 5)
					if d <= 4.6 then
						M_engine_pixel.rect(nil, g, (if d > 3.6 then "#b67aff" else (if d > 2.8 then "#7af0ff" else "#24086a")), i, j, 1, 1)
					end
				end
			end
			for i = 0, 12 do
				local j = math.floor(8 - i * 0.55 + 0.5)
				M_engine_pixel.rect(nil, g, (if i > 3 and i < 9 then "#ffffff" else "#c8fbff"), i, j, 1, 1)
			end
		end)
	M.SWORDS_ICON = M.sprite(nil, 11, 12, function(_, g)
			-- three blades of light, in a fan, pointing up
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#43a6ff", 0, 3, 2, 5, length = 5}), JS.arr({[0] = "#d6f6ff", 1, 2, 1, 5, length = 5}), JS.arr({[0] = "#43a6ff", 9, 3, 2, 5, length = 5}), JS.arr({[0] = "#d6f6ff", 9, 2, 1, 5, length = 5}), JS.arr({[0] = "#43a6ff", 4, 1, 3, 7, length = 5}), JS.arr({[0] = "#8fe0ff", 4, 2, 3, 6, length = 5}), JS.arr({[0] = "#ffffff", 5, 0, 1, 8, length = 5}), JS.arr({[0] = "#d6f6ff", 3, 8, 5, 1, length = 5}), JS.arr({[0] = "#ffffff", 5, 8, 1, 1, length = 5}), JS.arr({[0] = "#1f62dc", 5, 9, 1, 2, length = 5}), (JS.arr({[0] = "#d6f6ff", 5, 11, 1, 1, length = 5})), length = 11}), -1 do
				local c, x, y, w, h = _v[0], _v[1], _v[2], _v[3], _v[4]
				M_engine_pixel.rect(nil, g, c, x, y, w, h)
			end
		end)
	M.LOCK_ICON = M.sprite(nil, 11, 11, function(_, g)
			-- a sight: a ring broken at the four points, brackets of red in it, a dot at the heart
			for j = 0, 10 do
				for i = 0, 10 do
					local d = JS.hypot(i - 5, j - 5)
					if d > 3.9 and d < 5.1 and i ~= 5 and j ~= 5 then
						M_engine_pixel.rect(nil, g, "#8fe8ff", i, j, 1, 1)
					end
				end
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#ff4a55", 5, 0, 1, 3, length = 5}), JS.arr({[0] = "#ff4a55", 5, 8, 1, 3, length = 5}), JS.arr({[0] = "#ff4a55", 0, 5, 3, 1, length = 5}), JS.arr({[0] = "#ff4a55", 8, 5, 3, 1, length = 5}), (JS.arr({[0] = "#ffffff", 5, 5, 1, 1, length = 5})), length = 5}), -1 do
				local c, x, y, w, h = _v[0], _v[1], _v[2], _v[3], _v[4]
				M_engine_pixel.rect(nil, g, c, x, y, w, h)
			end
		end)
	M.SHIELD_ICON = M.sprite(nil, 11, 12, function(_, g)
			-- a shield of blue plates
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#2a8cff", 1, 1, 9, 6, length = 5}), JS.arr({[0] = "#2a8cff", 2, 7, 7, 2, length = 5}), JS.arr({[0] = "#2a8cff", 3, 9, 5, 1, length = 5}), JS.arr({[0] = "#2a8cff", 4, 10, 3, 1, length = 5}), JS.arr({[0] = "#2a8cff", 5, 11, 1, 1, length = 5}), JS.arr({[0] = "#c8f4ff", 1, 0, 9, 1, length = 5}), JS.arr({[0] = "#6ad8ff", 2, 2, 3, 3, length = 5}), JS.arr({[0] = "#6ad8ff", 6, 2, 3, 3, length = 5}), JS.arr({[0] = "#6ad8ff", 4, 6, 3, 3, length = 5}), (JS.arr({[0] = "#ffffff", 5, 1, 1, 9, length = 5})), length = 10}), -1 do
				local c, x, y, w, h = _v[0], _v[1], _v[2], _v[3], _v[4]
				M_engine_pixel.rect(nil, g, c, x, y, w, h)
			end
		end)
	M.CARDS_ICON = M.sprite(nil, 12, 12, function(_, g)
			-- two cards, fanned: the back of one, the face of the other
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#d8b860", 0, 2, 7, 10, length = 5}), JS.arr({[0] = "#1a1430", 1, 3, 5, 8, length = 5}), JS.arr({[0] = "#d8b860", 3, 6, 1, 2, length = 5}), JS.arr({[0] = "#ece6d4", 5, 0, 7, 10, length = 5}), JS.arr({[0] = "#7a1410", 6, 1, 5, 8, length = 5}), JS.arr({[0] = "#ff5a48", 7, 3, 3, 3, length = 5}), JS.arr({[0] = "#ffd25a", 8, 2, 1, 3, length = 5}), (JS.arr({[0] = "#ffffff", 8, 5, 1, 1, length = 5})), length = 8}), -1 do
				local c, x, y, w, h = _v[0], _v[1], _v[2], _v[3], _v[4]
				M_engine_pixel.rect(nil, g, c, x, y, w, h)
			end
		end)
	M.HACK_ICON = M.sprite(nil, 11, 11, function(_, g)
			-- a broken lock in code
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#3aff8a", 2, 5, 7, 6, length = 5}), JS.arr({[0] = "#08120c", 4, 7, 3, 2, length = 5}), JS.arr({[0] = "#3aff8a", 3, 1, 1, 4, length = 5}), JS.arr({[0] = "#3aff8a", 3, 0, 4, 1, length = 5}), JS.arr({[0] = "#3aff8a", 7, 1, 1, 2, length = 5}), JS.arr({[0] = "#b8ffd8", 0, 3, 1, 2, length = 5}), JS.arr({[0] = "#b8ffd8", 10, 5, 1, 2, length = 5}), JS.arr({[0] = "#ff3a55", 9, 1, 1, 2, length = 5}), (JS.arr({[0] = "#ff3a55", 1, 8, 1, 1, length = 5})), length = 9}), -1 do
				local c, x, y, w, h = _v[0], _v[1], _v[2], _v[3], _v[4]
				M_engine_pixel.rect(nil, g, c, x, y, w, h)
			end
		end)
	M.SANDE_ICON = M.sprite(nil, 11, 12, function(_, g)
			-- the spine: a column of bright vertebrae, wings of after-image off them
			for i = 0, 4 do
				local y = 1 + i * 2
				M_engine_pixel.rect(nil, g, "#ffffff", 5, y, 1, 1)
				M_engine_pixel.rect(nil, g, "#7affc8", 3, y, 2, 1)
				M_engine_pixel.rect(nil, g, "#7affc8", 6, y, 2, 1)
				M_engine_pixel.rect(nil, g, (if JS.truthy(math.fmod(i, 2)) then "#ff5ac8" else "#5af0ff"), 1, y, 2, 1)
				M_engine_pixel.rect(nil, g, (if JS.truthy(math.fmod(i, 2)) then "#ff5ac8" else "#5af0ff"), 8, y, 2, 1)
			end
			M_engine_pixel.rect(nil, g, "#7affc8", 5, 0, 1, 12)
		end)
	M.VAMPIRE_ICON = M.sprite(nil, 13, 10, function(_, g)
			-- a bat, wings spread, red eyes, a drop of blood under it
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#1a0610", 5, 1, 3, 5, length = 5}), JS.arr({[0] = "#1a0610", 5, 0, 1, 1, length = 5}), JS.arr({[0] = "#1a0610", 7, 0, 1, 1, length = 5}), JS.arr({[0] = "#1a0610", 1, 2, 4, 2, length = 5}), JS.arr({[0] = "#1a0610", 8, 2, 4, 2, length = 5}), JS.arr({[0] = "#c01a30", 0, 1, 2, 1, length = 5}), JS.arr({[0] = "#c01a30", 11, 1, 2, 1, length = 5}), JS.arr({[0] = "#c01a30", 0, 3, 1, 2, length = 5}), JS.arr({[0] = "#c01a30", 12, 3, 1, 2, length = 5}), JS.arr({[0] = "#1a0610", 2, 4, 3, 1, length = 5}), JS.arr({[0] = "#1a0610", 8, 4, 3, 1, length = 5}), JS.arr({[0] = "#ff5a6a", 5, 2, 1, 1, length = 5}), JS.arr({[0] = "#ff5a6a", 7, 2, 1, 1, length = 5}), JS.arr({[0] = "#ff3a4a", 6, 7, 1, 2, length = 5}), JS.arr({[0] = "#ff8a96", 6, 7, 1, 1, length = 5}), (JS.arr({[0] = "#b01828", 5, 8, 3, 2, length = 5})), length = 16}), -1 do
				local c, x, y, w, h = _v[0], _v[1], _v[2], _v[3], _v[4]
				M_engine_pixel.rect(nil, g, c, x, y, w, h)
			end
		end)
	M.DEFLECT_ICON = M.sprite(nil, 12, 12, function(_, g)
			-- a katana on the slant, a bright arc swept round in front of it
			for i = 0, 8 do
				M_engine_pixel.rect(nil, g, "#ffffff", 3 + i, 8 - i, 1, 1)
				M_engine_pixel.rect(nil, g, "#c8d8e0", 3 + i, 9 - i, 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#7affd0", 1, 8, 3, 3)
			M_engine_pixel.rect(nil, g, "#101418", 0, 10, 2, 2)
			M_engine_pixel.rect(nil, g, "#1a4a40", 2, 9, 1, 1)
			for i = 0, 8 do
				local a = (-0.3) + i * 0.26
				M_engine_pixel.rect(nil, g, (if JS.truthy(math.fmod(i, 3)) then "#3ae8a0" else "#c8ffe8"), math.floor(4 + math.cos(a) * 7 + 0.5), math.floor(4 + math.sin(a) * 7 + 0.5), 1, 1)
			end
		end)
	M.CHIDORI_ICON = M.sprite(nil, 13, 11, function(_, g)
			-- a white-hot knot, forks of lightning cracking out of it
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 6, 2, length = 2}), JS.arr({[0] = 5, 1, length = 2}), JS.arr({[0] = 4, 0, length = 2}), JS.arr({[0] = 7, 1, length = 2}), JS.arr({[0] = 8, 0, length = 2}), JS.arr({[0] = 2, 4, length = 2}), JS.arr({[0] = 1, 3, length = 2}), JS.arr({[0] = 0, 4, length = 2}), JS.arr({[0] = 10, 4, length = 2}), JS.arr({[0] = 11, 3, length = 2}), JS.arr({[0] = 12, 2, length = 2}), JS.arr({[0] = 3, 7, length = 2}), JS.arr({[0] = 2, 8, length = 2}), JS.arr({[0] = 1, 9, length = 2}), JS.arr({[0] = 9, 7, length = 2}), JS.arr({[0] = 10, 8, length = 2}), JS.arr({[0] = 11, 9, length = 2}), JS.arr({[0] = 12, 10, length = 2}), JS.arr({[0] = 6, 8, length = 2}), JS.arr({[0] = 6, 9, length = 2}), (JS.arr({[0] = 5, 10, length = 2})), length = 21}), -1 do
				local x, y = _v[0], _v[1]
				M_engine_pixel.rect(nil, g, "#4a9aff", x, y, 1, 1)
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 5, 4, length = 2}), JS.arr({[0] = 7, 4, length = 2}), JS.arr({[0] = 4, 5, length = 2}), JS.arr({[0] = 8, 5, length = 2}), JS.arr({[0] = 5, 6, length = 2}), JS.arr({[0] = 7, 6, length = 2}), JS.arr({[0] = 3, 4, length = 2}), (JS.arr({[0] = 9, 4, length = 2})), length = 8}), -1 do
				local x, y = _v[0], _v[1]
				M_engine_pixel.rect(nil, g, "#9fe6ff", x, y, 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#ffffff", 5, 5, 3, 1)
			M_engine_pixel.rect(nil, g, "#ffffff", 6, 4, 1, 3)
		end)
	M.OCTO_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- a steel arm curling up out of the corner, a claw at the end with a red eye
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 11, length = 2}), JS.arr({[0] = 2, 10, length = 2}), JS.arr({[0] = 2, 9, length = 2}), JS.arr({[0] = 3, 8, length = 2}), JS.arr({[0] = 4, 7, length = 2}), JS.arr({[0] = 5, 6, length = 2}), JS.arr({[0] = 6, 5, length = 2}), JS.arr({[0] = 7, 5, length = 2}), JS.arr({[0] = 8, 4, length = 2}), (JS.arr({[0] = 9, 4, length = 2})), length = 10}), -1 do
				local x, y = _v[0], _v[1]
				M_engine_pixel.rect(nil, g, "#0d1014", (x or 0/0) - 1, y, 3, 2)
				M_engine_pixel.rect(nil, g, "#6a7480", x, y, 1, 1)
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 10, 2, length = 2}), JS.arr({[0] = 11, 1, length = 2}), JS.arr({[0] = 12, 3, length = 2}), JS.arr({[0] = 11, 5, length = 2}), (JS.arr({[0] = 12, 6, length = 2})), length = 5}), -1 do
				local x, y = _v[0], _v[1]
				M_engine_pixel.rect(nil, g, "#9aa6b4", x, y, 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#ff3a2a", 10, 4, 1, 1)
		end)
	M.STEAL_ICON = M.sprite(nil, 12, 12, function(_, g)
			-- a hexagon of light, a hand's hook of a line pulling out of it
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 4, 1, length = 2}), JS.arr({[0] = 5, 1, length = 2}), JS.arr({[0] = 6, 1, length = 2}), JS.arr({[0] = 7, 1, length = 2}), JS.arr({[0] = 3, 2, length = 2}), JS.arr({[0] = 8, 2, length = 2}), JS.arr({[0] = 2, 3, length = 2}), JS.arr({[0] = 9, 3, length = 2}), JS.arr({[0] = 2, 4, length = 2}), JS.arr({[0] = 9, 4, length = 2}), JS.arr({[0] = 3, 5, length = 2}), JS.arr({[0] = 8, 5, length = 2}), JS.arr({[0] = 4, 6, length = 2}), JS.arr({[0] = 5, 6, length = 2}), JS.arr({[0] = 6, 6, length = 2}), (JS.arr({[0] = 7, 6, length = 2})), length = 16}), -1 do
				local x, y = _v[0], _v[1]
				M_engine_pixel.rect(nil, g, "#c05aff", x, y, 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#ff6ad8", 5, 3, 2, 2)
			M_engine_pixel.rect(nil, g, "#ffe8ff", 5, 3, 1, 1)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 6, 7, length = 2}), JS.arr({[0] = 6, 8, length = 2}), JS.arr({[0] = 5, 9, length = 2}), JS.arr({[0] = 4, 10, length = 2}), JS.arr({[0] = 3, 10, length = 2}), (JS.arr({[0] = 2, 9, length = 2})), length = 6}), -1 do
				local x, y = _v[0], _v[1]
				M_engine_pixel.rect(nil, g, "#6af0ff", x, y, 1, 1)
			end
		end)
	M.JUMPER_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- two tears in the air, a dotted path of violet between them
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 2, length = 1}), (JS.arr({[0] = 10, length = 1})), length = 2}), -1 do
				local cx = _v[0]
				for y = 1, 10 do
					local w = (if y < 3 or y > 8 then 0 else 1)
					M_engine_pixel.rect(nil, g, "#0b0418", (cx or 0/0) - w, y, w * 2 + 1, 1)
					M_engine_pixel.rect(nil, g, "#a05aff", (cx or 0/0) - w - 1, y, 1, 1)
					M_engine_pixel.rect(nil, g, "#ff9af0", ((cx or 0/0) + w or 0/0) + 1, y, 1, 1)
				end
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 4, 6, length = 2}), JS.arr({[0] = 6, 5, length = 2}), (JS.arr({[0] = 8, 6, length = 2})), length = 3}), -1 do
				local x, y = _v[0], _v[1]
				M_engine_pixel.rect(nil, g, "#d0a8ff", x, y, 1, 1)
			end
		end)
	M.FANG_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- three gold daggers fanned out from the one hand
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0.72, -0.72, length = 2}), JS.arr({[0] = 0.93, -0.36, length = 2}), (JS.arr({[0] = 0.36, -0.93, length = 2})), length = 3}), -1 do
				local dx, dy = _v[0], _v[1]
				for i = 0, 10 do
					local x = math.floor(1 + (dx or 0/0) * i + 0.5)
					local y = math.floor(10 + (dy or 0/0) * i + 0.5)
					M_engine_pixel.rect(nil, g, (if i < 2 then "#7a3aa8" else (if i == 2 then "#ffd85a" else (if i == 10 then "#fff6c8" else (if JS.truthy(math.fmod(i, 2)) then "#e0a820" else "#ffd85a")))), x, y, 1, 1)
				end
			end
			M_engine_pixel.rect(nil, g, "#e07aff", 0, 11, 2, 1)
		end)
	M.AURUM_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- a gold sniper on the slant, violet in its lines, a scope on top
			for i = 0, 12 do
				local y = 10 - math.floor(i * 0.66 + 0.5)
				M_engine_pixel.rect(nil, g, "#9a6a12", i, y + 1, 1, 1)
				M_engine_pixel.rect(nil, g, (if math.fmod(i, 3) == 1 then "#9a5aff" else "#f5d25a"), i, y, 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#4a1a86", 0, 10, 3, 2)
			M_engine_pixel.rect(nil, g, "#2a1048", 4, 5, 4, 1)
			M_engine_pixel.rect(nil, g, "#c09aff", 5, 5, 1, 1)
			M_engine_pixel.rect(nil, g, "#ffffff", 12, 2, 1, 1)
		end)
	M.REAP_ICON = M.sprite(nil, 12, 12, function(_, g)
			-- a shadow of someone, red-eyed, a violet cut right across it
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 4, 0, 4, 4, length = 4}), JS.arr({[0] = 3, 4, 6, 5, length = 4}), JS.arr({[0] = 3, 9, 2, 3, length = 4}), (JS.arr({[0] = 7, 9, 2, 3, length = 4})), length = 4}), -1 do
				local x, y, w, h = _v[0], _v[1], _v[2], _v[3]
				M_engine_pixel.rect(nil, g, "#7a3aff", (x or 0/0) - 1, y, (w or 0/0) + 2, h)
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 4, 1, 4, 3, length = 4}), JS.arr({[0] = 4, 4, 4, 5, length = 4}), JS.arr({[0] = 3, 9, 2, 3, length = 4}), (JS.arr({[0] = 7, 9, 2, 3, length = 4})), length = 4}), -1 do
				local x, y, w, h = _v[0], _v[1], _v[2], _v[3]
				M_engine_pixel.rect(nil, g, "#14081e", x, y, w, h)
			end
			M_engine_pixel.rect(nil, g, "#ff2a4a", 5, 2, 1, 1)
			M_engine_pixel.rect(nil, g, "#ff2a4a", 7, 2, 1, 1)
			for i = 0, 11 do
				M_engine_pixel.rect(nil, g, (if i > 3 and i < 9 then "#ffe8ff" else "#b06aff"), i, 10 - math.floor(i * 0.75 + 0.5), 1, 1)
			end
		end)
	M.EA_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- the sword on the slant, point up: a gold hilt and guard, three black cylinders lined in red, red light at the point
			for i = 0, 11 do
				local x = 1 + i
				local y = 11 - i
				if i < 3 then
					M_engine_pixel.rect(nil, g, (if i == 0 then "#ffe08a" else "#7a5410"), x, y, 1, 1)
					continue
				end
				if i == 3 then
					M_engine_pixel.rect(nil, g, "#d8a42a", x - 1, y - 1, 3, 3)
					M_engine_pixel.rect(nil, g, "#ff2a3a", x, y, 1, 1)
					continue
				end
				local red = i == 5 or i == 8 or i == 10
				M_engine_pixel.rect(nil, g, (if red then "#ff2a3a" else "#2c2a34"), x, y, 1, 1)
				if i < 10 then
					M_engine_pixel.rect(nil, g, (if red then "#c01a2a" else "#121016"), x + 1, y, 1, 1)
					M_engine_pixel.rect(nil, g, (if red then "#ff5a4a" else "#4a4652"), x, y - 1, 1, 1)
				end
			end
			M_engine_pixel.rect(nil, g, "#ff7a5a", 12, 0, 1, 1)
		end)
	M.EXCAL_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- a longsword on the slant, point up: blue grip, a wide gold guard, bright steel with a gold line, light at the point
			for i = 0, 11 do
				local x = 1 + i
				local y = 11 - i
				if i < 3 then
					M_engine_pixel.rect(nil, g, (if i == 0 then "#ffd24a" else "#1e3a9a"), x, y, 1, 1)
					continue
				end
				if i == 3 then
					M_engine_pixel.rect(nil, g, "#d89a1a", x - 2, y - 2, 2, 2)
					M_engine_pixel.rect(nil, g, "#d89a1a", x + 1, y + 1, 2, 2)
					M_engine_pixel.rect(nil, g, "#5a8aff", x, y, 1, 1)
					continue
				end
				M_engine_pixel.rect(nil, g, (if math.fmod(i, 3) == 0 then "#ffd24a" else "#c4ccd8"), x, y, 1, 1)
				if i < 10 then
					M_engine_pixel.rect(nil, g, "#6a7484", x + 1, y, 1, 1)
					M_engine_pixel.rect(nil, g, "#f4f8ff", x, y - 1, 1, 1)
				end
			end
			M_engine_pixel.rect(nil, g, "#ffffff", 12, 0, 1, 1)
			M_engine_pixel.rect(nil, g, "#fff0a8", 11, 0, 1, 1)
			M_engine_pixel.rect(nil, g, "#fff0a8", 12, 1, 1, 1)
		end)
	M.ROAR_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- a mouth open wide in a roar, fangs, and the waves of it going out
			M_engine_pixel.rect(nil, g, "#2a0a0a", 1, 3, 6, 6)
			M_engine_pixel.rect(nil, g, "#c8302a", 2, 4, 4, 4)
			M_engine_pixel.rect(nil, g, "#ffffff", 2, 4, 1, 1)
			M_engine_pixel.rect(nil, g, "#ffffff", 5, 4, 1, 1)
			M_engine_pixel.rect(nil, g, "#ffffff", 2, 7, 1, 1)
			M_engine_pixel.rect(nil, g, "#ffffff", 5, 7, 1, 1)
			M_engine_pixel.rect(nil, g, "#7a1010", 3, 6, 2, 2)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 3, "#ff9a6a", length = 2}), JS.arr({[0] = 6, "#ff5a3a", length = 2}), (JS.arr({[0] = 9, "#c8302a", length = 2})), length = 3}), -1 do
				local r, c = _v[0], _v[1]
				for a = -0.9, 0.9, 0.15 do
					M_engine_pixel.rect(nil, g, c, math.floor(4 + math.cos(a) * (r or 0/0) + 2 + 0.5), math.floor(5.5 + math.sin(a) * (r or 0/0) + 0.5), 1, 1)
				end
			end
		end)
	M.GUAN_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- a golden figure on a lotus, a halo behind its head, arms fanned out round it
			for i = 0, 8 do
				local a = 3.441592653589793 + i / 8 * 2.541592653589793
				M_engine_pixel.rect(nil, g, "#d88a1a", math.floor(6 + math.cos(a) * 5.5 + 0.5), math.floor(5 + math.sin(a) * 4.5 + 0.5), 1, 1)
			end
			for i = 0, 11 do
				local a = i / 12 * 3.141592653589793 * 2
				M_engine_pixel.rect(nil, g, "#fff6d0", math.floor(6 + math.cos(a) * 2.5 + 0.5), math.floor(3 + math.sin(a) * 2.5 + 0.5), 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#ffc23a", 5, 2, 3, 3)
			M_engine_pixel.rect(nil, g, "#ffe08a", 4, 5, 5, 4)
			M_engine_pixel.rect(nil, g, "#ffc23a", 3, 8, 7, 2)
			M_engine_pixel.rect(nil, g, "#d88a1a", 1, 10, 11, 2)
			M_engine_pixel.rect(nil, g, "#ffe08a", 2, 10, 2, 1)
			M_engine_pixel.rect(nil, g, "#ffe08a", 6, 10, 2, 1)
			M_engine_pixel.rect(nil, g, "#ffe08a", 10, 10, 1, 1)
		end)
	M.TRUCK_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- a little white truck with a box on the back, a blue band, a snowflake on it, frost over it
			M_engine_pixel.rect(nil, g, "#06080c", 0, 1, 9, 9)
			M_engine_pixel.rect(nil, g, "#e2e9f1", 1, 2, 7, 7)
			M_engine_pixel.rect(nil, g, "#f6f9fc", 1, 2, 7, 1)
			M_engine_pixel.rect(nil, g, "#2a74d8", 1, 6, 7, 1)
			M_engine_pixel.rect(nil, g, "#5aa8ff", 3, 3, 1, 3)
			M_engine_pixel.rect(nil, g, "#5aa8ff", 2, 4, 3, 1)
			M_engine_pixel.rect(nil, g, "#06080c", 8, 4, 5, 6)
			M_engine_pixel.rect(nil, g, "#e2e9f1", 9, 5, 3, 4)
			M_engine_pixel.rect(nil, g, "#24384e", 9, 5, 2, 2)
			M_engine_pixel.rect(nil, g, "#fff6c8", 11, 7, 1, 1)
			M_engine_pixel.rect(nil, g, "#06080c", 1, 9, 3, 3)
			M_engine_pixel.rect(nil, g, "#c8d0da", 2, 10, 1, 1)
			M_engine_pixel.rect(nil, g, "#06080c", 9, 9, 3, 3)
			M_engine_pixel.rect(nil, g, "#c8d0da", 10, 10, 1, 1)
			M_engine_pixel.rect(nil, g, "#ffffff", 2, 1, 1, 1)
			M_engine_pixel.rect(nil, g, "#a8dcff", 5, 1, 1, 1)
		end)
	M.ADAPT_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- the dharma wheel, face on: a gold rim, eight spokes, a knob at the end of each
			for j = 0, 11 do
				for i = 0, 12 do
					local d = JS.hypot(i - 6, j - 5.5)
					if d > 3.6 and d < 4.8 then
						M_engine_pixel.rect(nil, g, (if j < 5 then "#f0c860" else "#c89a3a"), i, j, 1, 1)
					end
				end
			end
			for s = 0, 7 do
				local a = s * 3.141592653589793 / 4
				for r = 1, 3 do
					M_engine_pixel.rect(nil, g, "#b8862a", math.floor(6 + math.cos(a) * r + 0.5), math.floor(5.5 + math.sin(a) * r + 0.5), 1, 1)
				end
				M_engine_pixel.rect(nil, g, "#fff0b0", math.floor(6 + math.cos(a) * 5.6 + 0.5), math.floor(5.5 + math.sin(a) * 5.4 + 0.5), 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#fff4c0", 6, 5, 1, 1)
		end)
	M.JUDGE_ICON = M.sprite(nil, 13, 12, function(_, g)
			-- a ring of cut space, cut across, a katana's handle at the corner
			for j = 0, 11 do
				for i = 0, 12 do
					local d = JS.hypot(i - 7, j - 5)
					if d < 5.2 then
						M_engine_pixel.rect(nil, g, (if d > 4.3 then "#5ad8ff" else "#14245a"), i, j, 1, 1)
					end
				end
			end
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0.5, 0, length = 2}), JS.arr({[0] = -0.7, 1.5, length = 2}), (JS.arr({[0] = 2, -1.5, length = 2})), length = 3}), -1 do
				local a, o = _v[0], _v[1]
				for s = -5, 5 do
					M_engine_pixel.rect(nil, g, "#ffffff", math.floor(7 + math.cos((a or 0/0)) * s - math.sin((a or 0/0)) * (o or 0/0) + 0.5), math.floor(5 + math.sin((a or 0/0)) * s + math.cos((a or 0/0)) * (o or 0/0) + 0.5), 1, 1)
				end
			end
			M_engine_pixel.rect(nil, g, "#2a2a34", 0, 10, 4, 2)
			M_engine_pixel.rect(nil, g, "#c9a83a", 3, 9, 1, 3)
		end)
	M.NO_SKILL = M.sprite(nil, 9, 9, function(_, g)
			for j = 0, 8 do
				for i = 0, 8 do
					local d = JS.hypot(i - 4, j - 4)
					if d > 3 and d < 4.6 then
						M_engine_pixel.rect(nil, g, "#c83a2a", i, j, 1, 1)
					end
				end
			end
			for i = 1, 7 do
				M_engine_pixel.rect(nil, g, "#c83a2a", i, 8 - i, 1, 1)
			end
		end)
	-- Every skill: its name, picture, colour and what it does (for the lists to pick one from, and the skill bay).
	M.SKILL_INFO = JS.arr({[0] = JS.ordered({key = "grapple", name = "GRAPPLE LINE", img = M.GRAPPLE_ICON, color = "#9ad0ff", desc = "2 SHOTS SAVED UP - ZIP TO WHERE YOU AIM, OR LOCK ON TO A FOE - UNTOUCHABLE ON THE WAY. ITS SPIN CUT HEALS YOU 80% OF WHAT IT DEALS"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "cloak", name = "CLOAK", img = M.CLOAK_ICON, color = "#a89aff", desc = "8 S UNSEEN WITH A KNIFE - ONE STAB, X4.5 IN THE BACK"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "decoy", name = "SHADOW CLONE", img = M.CLONE_ICON, color = "#8aa8ff", desc = "A DOUBLE FIGHTS FOR YOU, 3 S UNSEEN, AND YOUR NEXT HIT COUNTS X1.8"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "archery", name = "ARCHERY", img = M.BOW_ICON, color = "#7aff8a", desc = "LOCK ON TO EVERY FOE NEAR, EVEN THE UNSEEN - NOBODY: IT RAINS ROUND YOU"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "murasaki", name = "MURASAKI", img = M.VOID_ICON, color = "#c07aff", desc = "RED AND BLUE MADE ONE: A PURPLE THAT ERASES ALL IN ITS LINE"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "blaze", name = "FLAME FIST", img = M.FIST_FIRE_ICON, color = "#ff9a4a", desc = "FISTS ALIGHT, THEN A DASH AND A PUNCH THE WAY YOU AIM - CATCH THEM SHOOTING AND THE GUN GOES FLYING"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "galaxy", name = "GALAXY", img = M.GALAXY_ICON, color = "#7af0ff", desc = "A BLACK HOLE WHERE YOU AIM: DRAGS THEM IN, THEN GOES OFF"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "demon", name = "FLYING SWORDS", img = M.SWORDS_ICON, color = "#8fe0ff", desc = "TAKES ALL YOUR STAMINA: A SWORD FOR EVERY 20%, THEY FLY AT WHOEVER COMES NEAR"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "lock", name = "TARGET LOCK", img = M.LOCK_ICON, color = "#8fe8ff", desc = "5 S: YOUR SHOTS GO FOR THE FOE NEAREST THE MOUSE, WITH LESS KICK - AND A LITTLE DRONE FLYING WITH YOU SENDS 4 MISSILES AFTER THEM, ONE AT A TIME. THEY SEE IT, AND CAN DODGE"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "shield", name = "BLUE SHIELD", img = M.SHIELD_ICON, color = "#6ad8ff", desc = "TAKES 110 DAMAGE FOR 4 S, THEN GOES OFF - THE MORE IT TOOK, THE HARDER AND WIDER THE BLAST. UNTOUCHABLE 0.5 S AFTER. SLOWER, WEAKER SHOTS"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "cards", name = "BUFF CARDS", img = M.CARDS_ICON, color = "#ffd25a", desc = "THE RING AS IT LANDS: ALLIES IN IT SHARE IT, FOES GET THE OTHER SIDE - RED BURNS, BLUE THROWS BACK, PURPLE JAMS THEIR GUNS. DRAG TO A CARD: RED FULL MAG + FIRE RATE + HARDER SHOTS, GREEN HEAL + SHAKES OFF HACKS, BLUE FULL STAMINA + SPEED, PURPLE UNSEEN THEN A X1.8 HIT. SOMETIMES A JOKER: RED, GREEN AND BLUE AT ONCE. TEAMMATES NEAR SHARE IT"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "vampire", name = "VAMPIRE", img = M.VAMPIRE_ICON, color = "#ff5a6a", desc = "BATS DRAW BLOOD FOR YOU, AND YOU TURN TO SMOKE: UNTOUCHABLE, FAST, UNTIL YOU ATTACK OR ROLL"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "deflect", name = "DEFLECT", img = M.DEFLECT_ICON, color = "#7affd0", desc = "KATANA AT THE HIP: A FIELD TURNS SHOTS BACK WHERE YOU AIM, THEN DASH AND CUT"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "chidori", name = "CHIDORI", img = M.CHIDORI_ICON, color = "#9fe6ff", desc = "LIGHTNING IN THE HAND, AND QUICKER FEET: RUN INTO A FOE TO DRIVE IT THROUGH THEM. CLICK OR Q: LUNGE TO THE MOUSE, ONCE - MISS AND IT STAYS IN HAND"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "octo", name = "OCTO ARMS", img = M.OCTO_ICON, color = "#ff7a5a", desc = "4 S: FOUR STEEL ARMS GRAB GUNS FROM NOWHERE AND FIRE WHERE YOU AIM, NEVER EMPTY. Q: PUT AWAY. NO ROLLING"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "steal", name = "SKILL THIEF", img = M.STEAL_ICON, color = "#ff6ad8", desc = "HACK THE FOE NEAREST THE MOUSE: THEIR SKILL IS CUT OFF, AND YOURS TO USE ONCE"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "jumper", name = "JUMPER", img = M.JUMPER_ICON, color = "#c08aff", desc = "INTO THE OTHER PLACE: UNTOUCHABLE, FAST. Q AGAIN OPENS A RIFT BACK - ANYONE CAN GO THROUGH THE PAIR"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "sande", name = "SANDEVISTAN", img = M.SANDE_ICON, color = "#7affc8", desc = "THE WORLD ALL BUT STOPS AND YOU MOVE ON, QUICKER: AS LONG AS YOUR STAMINA, UP TO 2.6 S. COSTS 15% HEALTH"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "hack", name = "HACK", img = M.HACK_ICON, color = "#3aff8a", desc = "A WAVE CUTS OFF EVERY FOE NEAR: SKILLS STOP, THE UNSEEN SHOW, NO SKILLS AND +20% HURT 5 S, NO SHOOTING 1.6 S"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "fang", name = "GOLDEN FANGS", img = M.FANG_ICON, color = "#ffd25a", desc = "FIVE GOLD DAGGERS FANNED OUT, THROUGH WHOEVER THEY HIT - AND A SIXTH AT THE MOUSE THAT MARKS. Q AGAIN: ALL FLY HOME - AND WITH SOMEONE MARKED, YOU GO TO THEM, THROUGH WALLS, UNTOUCHABLE, AND CUT"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "aurum", name = "AURUM", img = M.AURUM_ICON, color = "#d0a8ff", desc = "A GOLD SNIPER BUILT IN YOUR HANDS: 5 HEAVY SHOTS THROUGH ANYONE IN LINE, A VIOLET STREAK BEHIND. 12 S, Q: PUT AWAY"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "roar", name = "ROAR", img = M.ROAR_ICON, color = "#ff6a4a", desc = "A BREATH IN, THEN A ROAR: EVERY FOE NEAR, NOT BEHIND A WALL, IS AFRAID - FOR 1.8 S THEY CAN ONLY WALK AWAY FROM YOU, SLOWLY, AND DO NOTHING ELSE"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "truck", name = "ICE TRUCK", img = M.TRUCK_ICON, color = "#8ad8ff", desc = "A FLARE UP INTO THE SKY, THEN THE FACE OF EVERY FOE ROUND THE MOUSE: DRAG TO ONE TO LOCK ON. AN ICE TRUCK OUT OF A GATE, IN YOU GET AND IT CHARGES THEM - FROZEN SOLID, THEN FLUNG"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "guanyin", name = "100-TYPE GUANYIN", img = M.GUAN_ICON, color = "#ffd25a", desc = "HANDS JOINED IN PRAYER, A GOLDEN BODHISATTVA RISES BEHIND YOU: FOR 5 S HOLD THE CLICK AND ITS ARMS SLAP DOWN WHERE THE MOUSE IS - Q TO DISMISS IT"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "adapt", name = "ADAPTATION", img = M.ADAPT_ICON, color = "#ffd27a", desc = "A WHEEL TURNS OVER YOUR HEAD: Q ADAPTS TO THE LAST THING DONE TO YOU - A SORT OF GUN, A BLADE, A GRENADE, A DRUM, A SKILL - AND IT DOES NOTHING TO YOU AGAIN. 3 AT ONCE: A 4TH PUSHES THE FIRST OUT. CAUGHT IN A SANDEVISTAN: MOVE IN IT. A BLUE SHIELD: HIT THROUGH IT. A CLONE, A CLOAK: SEE THEM"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "judge", name = "JUDGEMENT CUT", img = M.JUDGE_ICON, color = "#5ad8ff", desc = "THE STANCE, THEN THE SPACE WHERE YOU AIM IS CUT - WALLS NO MATTER: 12 CUTS ON ANYONE IN IT, HELD THERE, THEN IT BREAKS LIKE GLASS FOR 70. UP TO 200. TRUE DAMAGE: THROUGH SHIELDS, SMOKE, PHANTOMS AND THE OTHER PLACE - AND THE BREAK ENDS THEM"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "excal", name = "EXCALIBUR", img = M.EXCAL_ICON, color = "#ffd24a", desc = "THE SWORD UNVEILED, RAISED TO THE SKY: 1.75 S GATHERING LIGHT, ROOTED - A GLITTERING THREAD SHOWS WHERE IT GOES - THEN ONE STROKE, A WAVE OF LIGHT AS WIDE AS A WALL STRAIGHT DOWN THE AIM, THROUGH ALL. ITS FRONT HITS 98"}, {"key", "name", "img", "color", "desc"}), JS.ordered({key = "ea", name = "ENUMA ELISH", img = M.EA_ICON, color = "#ff4a3a", desc = "A SWORD OUT OF THE GOLD, RAISED TO THE SKY: 1.8 S CHARGING, ROOTED - THEN A BEAM OF RED WIND THROUGH WALLS AND ALL, WEAKER FURTHER OUT. IT FOLLOWS THE AIM, SLOWLY"}, {"key", "name", "img", "color", "desc"}), (JS.ordered({key = "reap", name = "SHADOW KILL", img = M.REAP_ICON, color = "#b06aff", desc = "INTO SHADOW, UNTOUCHABLE: SHADOWS OF YOU CUT THE NEAREST FOE 12 TIMES - ANYONE WHO COMES CLOSE TO THEM MAY BE NEXT - THEN YOU ARE BEHIND THEM FOR THE LAST CUT. FEET ON THE FLOOR ONLY"}, {"key", "name", "img", "color", "desc"})), length = 29})
	-- (the wheel's names for the skills, and which hits are whose - adapt.js)
	M_arena_adapt.nameSkills(nil, G.Object:fromEntries(M.SKILL_INFO:map(function(_, s) return JS.arr({[0] = s.key, s.name, length = 2}) end)), M_arena_skills.SKILLS)
	-- (every skill in every list it should be in - any missing, said in the console: skills.js)
	M_arena_skills.checkSkills(nil, JS.ordered({
			["SKILL_INFO (main.js)"] = M.SKILL_INFO:map(function(_, s) return s.key end),
			["YOUR SKILL (main.js OPTIONS)"] = M.OPTIONS:find(function(_, o) return o[0] == "myskill" end)[2]:map(function(_, _p1)
			local k = _p1[0]
			return k
		end),
			["BOT SKILLS (main.js OPTIONS)"] = M.OPTIONS:find(function(_, o) return o[0] == "botskill" end)[2]:map(function(_, _p1)
			local k = _p1[0]
			return k
		end),
			["SKILLS (online.js)"] = M_arena_online.SKILLS:map(function(_, _p1)
			local k = _p1[0]
			return k
		end),
			["BOT_SKILLS (ai.js)"] = G.Object:keys(M_arena_ai.BOT_SKILLS),
		}, {"SKILL_INFO (main.js)", "YOUR SKILL (main.js OPTIONS)", "BOT SKILLS (main.js OPTIONS)", "SKILLS (online.js)", "BOT_SKILLS (ai.js)"}))
	M.skillName = function(_, key)
			local _t1 = M.SKILL_INFO:find(function(_, k) return k.key == key end)
			return (_t1 and _t1.name) or (if key == "random" then "RANDOM" else "NO SKILL")
		end
	-- The pick list open over a screen: { id, title, items, current, apply(key), sel }.
	M.picker = nil
	M.drawPicker = function(_)
			if not (M.picker and M.picker ~= 0 and M.picker ~= "") then
				return
			end
			if M.picker.multi and M.picker.multi ~= 0 and M.picker.multi ~= "" then
				M.picker.view = M.kit:toggles(M.picker.id, M.picker.title, M.picker.items:map(function(_, it) return JS.assign({}, it, {off = JS.S.includes(M.settings[M.picker.multi], it.key)}) end), M.picker.sel, M.picker.top)
				M.picker.cols = M.picker.view.cols
				return
			end
			if not (M.picker.maps and M.picker.maps ~= 0 and M.picker.maps ~= "") then
				M.picker.view = M.kit:choices(M.picker.id, M.picker.title, M.picker.items, M.picker.current, M.picker.sel, M.picker.top)
				M.picker.cols = M.picker.view.cols
				return
			end
			-- (the maps' pictures: one a frame, the one wanted first if it's still to come)
			local next_
			do
				local _t1 = M.picker.items[M.picker.sel]
				next_ = (if JS.truthy(_t1 and _t1.maps) and not JS.truthy(M.picker.items[M.picker.sel].thumb) then M.picker.items[M.picker.sel] else M.picker.items:find(function(_, it)
						return (if it.maps and it.maps ~= 0 and it.maps ~= "" and it.maps == it.maps then not (it.thumb and it.thumb ~= 0 and it.thumb ~= "") else it.maps)
					end))
			end
			if next_ and next_ ~= 0 and next_ ~= "" then
				next_.thumb = M.mapThumb(nil, next_.key)
			end
			M.picker.view = M.kit:mapChoices(M.picker.id, M.picker.title, M.picker.items, M.picker.current, M.picker.sel, M.picker.top)
			M.picker.cols = M.picker.view.cols
		end
	M.gunItem = function(_, d) return {kind = "gun", key = d.key, name = d.name, img = M.iconOf(nil, d.key), def = d} end
	M.LOCKERS = JS.ordered({
			guns = JS.ordered({
			name = "GUN LOCKER",
			tabs = function(_)
			return JS.concat(M_combat_weapons.WEAPON_CLASSES:filter(function(_, c) return c.guns.length end):map(function(_, c) return {label = c.label, items = c.guns:map(M.gunItem)} end), JS.arr({[0] = {
				label = "MELEE",
				items = G.Object:entries(M_combat_melee.MELEE):filter(function(_, _p1)
				local d = _p1[1]
				return not (d.skillOnly and d.skillOnly ~= 0 and d.skillOnly ~= "")
			end):map(function(_, _p1)
				local k, d = _p1[0], _p1[1]
				return {kind = "melee", key = k, name = d.name, img = d.img, def = d}
			end),
			}, {label = "SUPPLIES", items = JS.arr({[0] = {kind = "ammo", name = "AMMO", img = M.AMMO, desc = "TOPS UP YOUR GUN - THE MAG AND THE SPARES"}, {kind = "nades", key = "frag", name = "FRAG GRENADES", img = M.NADES, desc = "4 OF THEM - THEY GO OFF A MOMENT AFTER THEY LAND"}, {kind = "nades", key = "impact", name = "IMPACT GRENADES", img = M.IMPACT_PAIR, desc = "4 OF THEM - THEY GO OFF THE MOMENT THEY HIT"}, length = 3})}, length = 2}))
		end,
		}, {"name", "tabs"}),
			skills = JS.ordered({
			name = "SKILL BAY",
			tabs = function(_)
			return JS.arr({[0] = {
				label = "SKILLS",
				items = JS.concat(M.SKILL_INFO:map(function(_, k) return {kind = "skill", key = k.key, name = k.name, img = k.img, desc = "Q - " .. JS.str(k.desc)} end), JS.arr({[0] = {kind = "skill", key = nil, name = "NO SKILL", img = M.NO_SKILL, desc = "GO WITHOUT ONE"}, JS.accessors({kind = "cooldown"}, {name = function(self) return (if M.trainCfg.cooldowns then "COOLDOWN ON" else "COOLDOWN OFF") end, img = function(self) return (if M.trainCfg.cooldowns then M.CLOCK_ON else M.CLOCK_OFF) end, desc = function(self)
				return (if M.trainCfg.cooldowns then "A WAIT BETWEEN USES, AS IN A FIGHT - TAKE TO TURN IT OFF" else "NO WAIT BETWEEN USES - TAKE TO TURN IT ON")
			end}, {}), {kind = "soon", name = "MORE SOON", desc = "MORE SKILLS ARE ON THE WAY"}, length = 3})),
			}, length = 1})
		end,
		}, {"name", "tabs"}),
			med = JS.ordered({
			name = "MED CABINET",
			tabs = function(_)
			return JS.arr({[0] = {label = "MEDICAL", items = JS.arr({[0] = {kind = "heal", name = "MEDKIT", img = M.MEDKIT, desc = "BACK TO FULL HEALTH"}, {kind = "drink", name = "ENERGY DRINK", img = M.DRINK, desc = "FULL STAMINA - AND RUNNING COSTS NOTHING FOR 15 S"}, length = 2})}, length = 1})
		end,
		}, {"name", "tabs"}),
			closet = JS.ordered({name = "WARDROBE", tabs = function(_) return M.closetTabs(nil) end, cell = JS.ordered({h = 40, img = 23}, {"h", "img"})}, {"name", "tabs", "cell"}),
			shop = JS.ordered({name = "SHOP", close = "B / M - CLOSE", tabs = function(_) return M.shopTabs(nil) end}, {"name", "close", "tabs"}),
			all = JS.ordered({name = "ARMORY", close = "M / TAB - CLOSE", tabs = function(_) return JS.concat(M.LOCKERS.guns:tabs(), M.LOCKERS.skills:tabs(), M.LOCKERS.med:tabs(), M.TRAIN_TABS) end}, {"name", "close", "tabs"}),
		}, {"guns", "skills", "med", "closet", "shop", "all"})
	M.locker = nil
	-- The wardrobe's tabs. Your look is settings.skin (the one you'll wear from now on); a bit of it changed makes it a
	-- look of your own (skins.js: myKey), starting from what the look you had is made of.
	M.myLookNow = function(_) return M_arena_skins.lookOf(nil, M.settings.skin or "crimson") end
	M.PRESET_ICONS = G.Map.new()
	-- each panel opens again on the tab (and the pick, and how far down) it was left on
	M.lockerLeft = {}
	-- you, standing, in what you've got on (drawn once for each look)
	M.youFor = nil
	M.youPic = nil
	-- ---------- the main menu ----------
	-- The way into everything: SINGLE PLAYER (you against bots, set up the room
	-- first), MULTIPLAYER (online rooms - see online.js) and TRAINING; STORY shows
	-- what it'll be. (The gun editor, editor.html, is off the menu.)
	M.MENU_ITEMS = JS.arr({[0] = JS.ordered({key = "story", name = "STORY", desc = "FIGHT YOUR WAY OUT OF THE LAB", soon = JS.arr({[0] = "A CAMPAIGN THROUGH THE RESEARCH FACILITY:", "LEVEL AFTER LEVEL OF GUARDS, BOSSES AND WHAT GOT OUT OF THE TANKS,", "WITH A STORY TOLD BETWEEN THE FIGHTS", length = 3})}, {"key", "name", "desc", "soon"}), JS.ordered({key = "single", name = "SINGLE PLAYER", desc = "YOU AGAINST BOTS - SET UP THE ROOM AND FIGHT"}, {"key", "name", "desc"}), JS.ordered({key = "multi", name = "MULTIPLAYER", desc = "ONLINE - PICK A SERVER, MAKE OR JOIN A ROOM WITH FRIENDS"}, {"key", "name", "desc"}), (JS.ordered({key = "training", name = "TRAINING", desc = "EVERY WEAPON AND SKILL - A RANGE, A COURSE, A GRAPPLE SHAFT"}, {"key", "name", "desc"})), length = 4})
	M.modeSel = 1
	M.soonMode = nil
	M.onMenu = function(_)
			return (M.state == "lobby" or M.state == "shop" or M.state == "clan" or M.state == "soon" or M.state == "title") or M_arena_online.online:isScreen(M.state)
		end
	M_arena_lobby.initLobby(nil, JS.accessors(JS.ordered({
			game = M.game,
			renderer = M.renderer,
			SKILL_INFO = M.SKILL_INFO,
			mySkill = function(_) return M_arena_online.online.skill end,
			myName = function(_) return M_arena_online.online.debug.name end,
			myId = function(_) return M_arena_online.online:me() end,
			touch = M_arena_touch.isPhone,
			cooldown = function(_, k) return (if M_arena_fighter.SKILL_CD[k] ~= nil then M_arena_fighter.SKILL_CD[k] else 0) end,
			makeOther = function(_, name, skin) return M.emptyHanded(nil, name, skin) end,
		}, {"game", "renderer", "SKILL_INFO", "mySkill", "myName", "myId", "touch", "cooldown", "makeOther"}), {player = function(self) return M.player end}, {}))
	M_arena_online.initOnline(nil, JS.accessors(JS.ordered({
			game = M.game,
			settings = M.settings,
			OPTIONS = M.OPTIONS,
			input = M.input,
			renderer = M.renderer,
			images = M.images,
			IDLE = M.IDLE,
			MAP_KEYS = M_arena_maps.MAP_KEYS,
			pick = M.pick,
			weapons = M_combat_weapons.WEAPONS,
			iconOf = M.iconOf,
			drawText = M_ui_font.drawText,
			textWidth = M_ui_font.textWidth,
			centerText = M.centerText,
			panel = M.panel,
			playerControl = M.playerControl,
			startNetMatch = M.startNetMatch,
			addNetFighter = M.addNetFighter,
			changeNetSetting = M.changeNetSetting,
			kit = M.kit,
			tagColor = M.tagColor,
			skillItems = M.skillItems,
			skillName = M.skillName,
			openPicker = M.openPicker,
			pickMap = M.pickMap,
			openBans = M.openBans,
			banShown = M.banShown,
			openSound = function(self) M.soundPanel = true end,
			botSkill = M.botSkill,
			SKILL_INFO = M.SKILL_INFO,
			setSetting = function(self, k, v)
			JS.set(M.settings, k, v)
			M.saveSettings(nil)
		end,
			isTeams = function(_, k) return not not JS.truthy(M.MODES[k] and M.MODES[k].teams) end,
			applyBuy = function(_, f, kind, key) return M.applyBuy(nil, f, kind, key) end,
			trainCfg = M.trainCfg,
			trainJoin = M.trainJoin,
			trainTake = M.trainTake,
			trainAct = M.trainAct,
			handsBusy = function(_)
			return ((not not (M.locker and M.locker ~= 0 and M.locker ~= "")) or M.paused) or (not not (M.trainEdit and M.trainEdit ~= 0 and M.trainEdit ~= ""))
		end,
			trainHost = function(self, name)
			M.player.peer = M_arena_online.online:me()
			M.player.name = name
		end,
			trainAlone = function(self, wasHost)
			if not (wasHost and wasHost ~= 0 and wasHost ~= "") then
				return M.startTraining(nil)
			end
			M.game.fighters = M.game.fighters:filter(function(_, f) return not (f.peer and f.peer ~= 0 and f.peer ~= "") or f == M.player end)
			M.player.peer = nil
			M.player.name = M.ROSTER[0].name
		end,
			trainGuest = function(self)
			-- into someone else's training: their map, their everything - all of it from them, as it comes
			M.loadMap(nil, "training")
			M.makeWardrobe(nil)
			M.state = "training"
			M.game.obj = nil
			M.game.tags = JS.arr({length = 0})
			M.stateT = 0
			M.paused = false
			M.locker = nil
			for _, k in JS.nextItem, JS.arr({[0] = "bullets", "grenades", "pickups", "feed", "blasts", "thrown", "numbers", "arrows", "voids", "fists", "galaxies", "swordSets", "punches", "bursts", "bats", "bloods", "fangs", "missiles", "props", "racks", length = 20}), -1 do
				M.game[k] = JS.arr({length = 0})
			end
			M.stats:reset()
			M.player = M_arena_fighter.Fighter.new(M.game, M.images, M.ROSTER[0])
			M.player.alive = false
			M.game.fighters = JS.arr({length = 0})
			M.bots = JS.arr({length = 0})
			M.decoys = JS.arr({length = 0})
			M.banner = {text = "TRAINING TOGETHER", sub = "TAB: THE ARMORY AND THE ROOM", t = 2.2, color = "#8ff0ff"}
		end,
		}, {"game", "settings", "OPTIONS", "input", "renderer", "images", "IDLE", "MAP_KEYS", "pick", "weapons", "iconOf", "drawText", "textWidth", "centerText", "panel", "playerControl", "startNetMatch", "addNetFighter", "changeNetSetting", "kit", "tagColor", "skillItems", "skillName", "openPicker", "pickMap", "openBans", "banShown", "openSound", "botSkill", "SKILL_INFO", "setSetting", "isTeams", "applyBuy", "trainCfg", "trainJoin", "trainTake", "trainAct", "handsBusy", "trainHost", "trainAlone", "trainGuest"}), {state = function(self) return M.state end, player = function(self) return M.player end, stateT = function(self) return M.stateT end, round = function(self) return M.round end, roundT = function(self) return M.roundT end, overtime = function(self) return M.overtime end, slow = function(self) return M.slow end, banner = function(self) return M.banner end, winner = function(self) return M.winner end, champion = function(self) return M.champion end}, {state = function(self, v) M.state = v end, player = function(self, v) M.player = v end, stateT = function(self, v) M.stateT = v end, round = function(self, v) M.round = v end, roundT = function(self, v) M.roundT = v end, overtime = function(self, v) M.overtime = v end, slow = function(self, v) M.slow = v end, banner = function(self, v) M.banner = v end, winner = function(self, v) M.winner = v end, champion = function(self, v) M.champion = v end}))
	-- ---------- the loop ----------
	M.enterLobby(nil)
	M.state = "lobby"
	M.banner = nil
	M.last = G.performance:now()
	-- Online, a hidden tab (another tab in front, the window minimised) gets no frames - and the
	-- host's game is everyone's, so it would stop for all of them. So a worker keeps time too (the
	-- browser doesn't hold a worker's clock back the way it does the page's): when no frame has come
	-- for a moment, its ticks run the game instead - everything but the drawing.
	M.backupClock = G.Worker.new(G.URL:createObjectURL(G.Blob.new(JS.arr({[0] = "setInterval(() => postMessage(0), 1000 / 30);", length = 1}), {type = "text/javascript"})))
	M.backupClock.onmessage = function(_)
			local now = G.performance:now()
			if M.frozen or not M_arena_online.online.active or (now or 0/0) - (M.last or 0/0) < (if G.document.hidden then 25 else 100) then
				return
			end
			do
				local _ok1, _s1, _v1 = JS.pcall(function()
					M.runFor(nil, ((now or 0/0) - (M.last or 0/0)) / 1000, false)
				end)
				if not _ok1 then
					JS.caught(_s1)
					_ok1, _s1, _v1 = JS.pcall(function()
						local e = JS.errorOf(_s1)
						G.console:error(e)
						M.input:endFrame()
					end)
				end
				if not _ok1 then error(_s1, 0) end
				if _s1 == 1 then return _v1 end
			end
			M.last = now
		end
	-- your skill: the one picked in the shop, that you've got
	M.mySkill = function(_) return M_arena_online.online.skill end
	-- Each frame, wherever we are: what we're doing, for the others to see; a match just over: what it paid
	M.paidFor = false
	-- On a phone: the controls are up while there's a body to steer and nothing open over the game.
	M.touchCombat = function(_)
			local _t1 = (JS.arr({[0] = "lobby", "intro", "fight", "end", "training", length = 5})):includes(M.state) and M.player.alive
			return ((((((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not M.paused else _t1)) and (not (M.locker and M.locker ~= 0 and M.locker ~= ""))) and (not (M.picker and M.picker ~= 0 and M.picker ~= ""))) and (not M.soundPanel)) and (not M_arena_online.online.menuOpen)) and (not M_arena_online.online.watching)
		end
	M.touch = (if M_arena_touch.isPhone then M_arena_touch.TouchControls.new(M.input, JS.ordered({
				combat = M.touchCombat,
				lobby = function(_) return M.state == "lobby" end,
				near = function(_) return M.state == "lobby" and not not M_arena_lobby.nearStation(nil, M.player) end,
				scroll = function(_)
				return not not (M.locker and M.locker ~= 0 and M.locker ~= "") or not not (M.picker and M.picker ~= 0 and M.picker ~= "") or M.state == "shop" or M.state == "clan"
			end,
				showEsc = function(_)
				return (((JS.arr({[0] = "fight", "end", "training", length = 3})):includes(M.state) and (not (M.player.alive and M.player.alive ~= 0 and M.player.alive ~= ""))) and (not M.paused)) and (not M_arena_online.online.menuOpen)
			end,
				skill = function(_) return {has = not not (M.player.skill and M.player.skill ~= 0 and M.player.skill ~= ""), cd = M.skillShown(nil)} end,
				pin = function(_)
				return (if (JS.truthy(M.player and M.player.card and M.player.card.pick) or (M.player and M.player.truck and M.player.truck.phase) == "pick") and M.cardPin and M.cardPin ~= 0 and M.cardPin ~= "" then JS.assign({}, M.cardPin, {k = (M.renderer.scale or 0/0) / (M.renderer.dpr or 0/0)}) else nil)
			end,
				aimFrom = function(_)
				local s = JS.get(M.player, "shoulder", "get_shoulder")
				local k = (M.renderer.scale or 0/0) / (M.renderer.dpr or 0/0)
				return {x = ((s.x or 0/0) - (M.renderer.left or 0/0)) * k, y = ((s.y or 0/0) - (M.renderer.top or 0/0)) * k, k = k}
			end,
			}, {"combat", "lobby", "near", "scroll", "showEsc", "skill", "pin", "aimFrom"})) else nil)
	M.TAP_SLACK = 16
	M.skillShown = function(_)
			return (if (M.player.skillCD or 0/0) > 0 and not JS.truthy(M.player.game.noCooldown and M.player.game.noCooldown(M.player.game, M.player)) then (M.player.skillCD or 0/0) / (M.game:cdRate() or 0/0) else 0)
		end
	M.zoomSteps = 0
	G.requestAnimationFrame(nil, M.frame)
	-- for testing from the console: arena.step(seconds) runs the game without the browser's frame clock
	M.testControl = nil
	M.frozen = false
	G.window.arena = JS.accessors(JS.ordered({
			game = M.game,
			renderer = M.renderer,
			startMatch = M.startMatch,
			startTraining = M.startTraining,
			settings = M.settings,
			loadMap = M.loadMap,
			online = M_arena_online.online,
			touch = M.touch,
			kit = M.kit,
			trainAct = function(_, m) return M.trainDo(nil, m) end,
			trainCfg = M.trainCfg,
			step = function(self, sec, dt)
			if dt == nil then
				dt = 0.016666666666666666
			end
			do
				local t = 0
				while (t or 0/0) < (sec or 0/0) do
					do
						M.tick(nil, dt, false)
					end
					t = (t or 0/0) + (dt or 0/0)
				end
			end
			M.drawFrame(nil)
		end,
		}, {"game", "renderer", "startMatch", "startTraining", "settings", "loadMap", "online", "touch", "kit", "trainAct", "trainCfg", "step"}), {level = function(self) return M.level end, player = function(self) return M.player end, state = function(self) return M.state end, bots = function(self) return M.bots end, locker = function(self) return M.locker end, trainBotOpts = function(self) return M.trainBotOpts end}, {state = function(self, v) M.state = v end, control = function(self, c) M.testControl = c end, frozen = function(self, v) M.frozen = v end})
end
return hoist, run
end
