-- arena/main.js, part 1 of 4: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/main.js"]
local M_arena_fighter = R["arena/fighter.js"]
local M_combat_weapons = R["combat/weapons.js"]
local M_arena_maps = R["arena/maps.js"]
local M_arena_level = R["arena/level.js"]
local M_arena_lobby = R["arena/lobby.js"]
local M_arena_fx = R["arena/fx.js"]
local M_arena_light = R["arena/light.js"]
local M_arena_props = R["arena/props.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_combat_melee = R["combat/melee.js"]
local M_arena_online = R["arena/online.js"]
local M_arena_skillfx = R["arena/skillfx.js"]
local M_arena_ai = R["arena/ai.js"]
local M_arena_objfx = R["arena/objfx.js"]
local M_ui_font = R["ui/font.js"]
local M_arena_skills = R["arena/skills.js"]
local M_arena_icetruck = R["arena/icetruck.js"]
local M_arena_archery = R["arena/archery.js"]
local M_arena_void = R["arena/void.js"]
local M_arena_flame = R["arena/flame.js"]
local M_arena_galaxy = R["arena/galaxy.js"]
local M_arena_swords = R["arena/swords.js"]
local M_arena_rift = R["arena/rift.js"]
local M_arena_goldfx = R["arena/goldfx.js"]
local M_arena_visor = R["arena/visor.js"]
local M_arena_cloakfx = R["arena/cloakfx.js"]
local M_arena_guanyin = R["arena/guanyin.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local M_arena_adapt = R["arena/adapt.js"]
local function hoist()
	M.loadMap = function(self, key)
		M.level = (if key == "lobby" then M_arena_lobby.LobbyLevel.new() else M_arena_level.Level.new((if M_arena_maps.MAPS[key] ~= nil then M_arena_maps.MAPS[key] else M_arena_maps.MAPS.lab)))
		M.PW = (M.level.w or 0/0) * 16
		M.PH = (M.level.h or 0/0) * 16
		M.game.level = M.level
		M.game._nav = nil
		M.game.fx = M_arena_fx.Fx.new(M.level)
		M.game.lights = M_arena_light.Lights.new(M.level)
		M.game.props = M_arena_props.placeProps(nil, M.level.props, M.level)
	end

	-- ---------- little sprites ----------
	M.sprite = function(self, w, h, paint)
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, w, h)
			c = _t1[0]
			g = _t1[1]
		end
		paint(nil, g)
		return c
	end

	M.makeFighters = function(self)
		local M_
		do
			local _t1 = M.MODES[M.settings.mode]
			M_ = (if _t1 ~= nil then _t1 else M.MODES.ffa)
		end
		local teams = not not (M_.teams and M_.teams ~= 0 and M_.teams ~= "")
		local n = (if M_.duel and M_.duel ~= 0 and M_.duel ~= "" then 1 else (if teams then JS.bor((M.settings.bots or 0/0), 1) else M.settings.bots))
		M.game.fighters = M.ROSTER:slice(0, (n or 0/0) + 1):map(function(_, r, i)
				-- teams: the first half (you among them) against the rest; otherwise everyone for themselves
				local team = (if teams then (if (i or 0/0) < ((n or 0/0) + 1 or 0/0) / 2 then 0 else 1) else i)
				local look = JS.assign({}, r, {skill = (if r.bot then M.botSkill(nil) else (if M.skillOK(nil, M.settings.myskill) then M.settings.myskill else nil)), skin = (if r.bot then r.skin else M.settings.skin)})
				local f = M_arena_fighter.Fighter.new(M.game, M.images, (if teams then JS.assign({}, look, M.TEAMS[team].look) else look))
				f.team = team
				return f
			end)
		M.player = M.game.fighters[0]
		if not (M.settings.skills and M.settings.skills ~= 0 and M.settings.skills == M.settings.skills) then
			for _, f in JS.nextItem, M.game.fighters, -1 do
				f.skill = nil
			end
		end
		M.bots = M.game.fighters:filter(function(_, f) return f.bot end):map(function(_, f, i) return M_arena_ai.Bot.new(M.game, f, (0.9 + (i or 0/0) * 0.04) * (M.settings.skill or 0/0)) end)
	end

	M.startRound = function(self)
		M.spectating = nil
		M.round = (M.round or 0/0) + 1
		M.roundT = 0
		M.overtime = false
		M.state = "intro"
		M.stateT = 0
		M.game.bullets = JS.arr({length = 0})
		M.game.blasts = JS.arr({length = 0})
		M.game.grenades = JS.arr({length = 0})
		M.game.pickups = JS.arr({length = 0})
		M.game.feed = JS.arr({length = 0})
		M.game.thrown = JS.arr({length = 0})
		M.game.arrows = JS.arr({length = 0})
		M.game.voids = JS.arr({length = 0})
		M.game.fists = JS.arr({length = 0})
		M.game.galaxies = JS.arr({length = 0})
		M.game.swordSets = JS.arr({length = 0})
		M.game.bursts = JS.arr({length = 0})
		M.game.bats = JS.arr({length = 0})
		M.game.rifts = JS.arr({length = 0})
		M.game.fangs = JS.arr({length = 0})
		M.game.missiles = JS.arr({length = 0})
		M.game.bloods = JS.arr({length = 0})
		M.game.punches = JS.arr({length = 0})
		M.game.numbers = JS.arr({length = 0})
		M.game.fx = M_arena_fx.Fx.new(M.level)
		M.game.lights = M_arena_light.Lights.new(M.level)
		M.game.props = M_arena_props.placeProps(nil, M.level.props, M.level)
		M.clearDecoys(nil)
		if M.game.onRound then
			M.game.onRound(M.game)
		end
		-- (BUY & FIGHT: whoever's still standing keeps their gun)
		local keep = G.Map.new()
		if JS.truthy(M.mode(nil).economy) and (M.round or 0/0) > 1 then
			for _, f in JS.nextItem, M.game.fighters, -1 do
				if f.alive and f.alive ~= 0 and f.alive ~= "" and f.gun and f.gun ~= 0 and f.gun ~= "" and not (f.gun.def.skillGun and f.gun.def.skillGun ~= 0 and f.gun.def.skillGun ~= "") then
					keep:set(f, {key = f.gun.def.key, ammo = f.gun.ammo, reserve = JS.get(f.gun, "reserve", "get_reserve"), nades = f.grenades, nade = f.nade})
				end
			end
		end
		M.game.obj = M.newObjective(nil)
		M.game.tags = JS.arr({length = 0})
		-- everyone to a spot of their own, shuffled - in TEAMS, each side on its own half of the map
		local sides = G.Map.new()
		for _, f in JS.nextItem, M.game.fighters, -1 do
			local key = (if M.teamMode(nil) then f.team else "all")
			if not sides:has(key) then
				sides:set(key, JS.arr({length = 0}))
			end
			sides:get(key):push(f)
		end
		for key, list in JS.mapPairs(sides) do
			local spots = M.spawnSpots(nil, key):sort(function(_) return math.random() - 0.5 end)
			list:forEach(function(_, f, i)
						local s = spots[math.fmod((i or 0/0), spots.length)]
						M.spawnAt(nil, f, (s.x or 0/0) + math.floor((i or 0/0) / spots.length) * 12, s.y)
						f.lives = M.livesRule(nil)
						f.respawnT = 0
						f.score = 0
						local k = keep:get(f)
						if k and k ~= 0 and k ~= "" and JS.truthy(M.game.weapons[k.key]) then
							local w = f:give(k.key, JS.get(k, "reserve", "get_reserve"))
							if w and w ~= 0 and w ~= "" then
								w.ammo = k.ammo
							end
							f.grenades = math.max((f.grenades or 0/0), (k.nades or 0/0))
							f.nade = k.nade
							f.slot = 2
						end
					end)
		end
		for _, b in JS.nextItem, M.bots, -1 do
			b:reset()
		end
		local M_ = M.mode(nil)
		if (M.settings.drops or 0/0) > 0 and not (M_.economy and M_.economy ~= 0 and M_.economy ~= "") then
			for i = 0, math.floor(6 * (M.settings.drops or 0/0) + 0.5) - 1 do
				M.game:spawnPickup()
			end
		end
		for _, p in JS.nextItem, M.game.pickups, -1 do
			p.beam = 0
		end
		M.pickupT = 2 / math.max(0.5, (M.settings.drops or 0/0))
		M.banner = {text = "ROUND " .. JS.str(M.round), sub = M.roundScores(nil), t = 1.4, color = "#e8e2d0"}
		if M_.score and M_.score ~= 0 and M_.score ~= "" then
			M.banner = {text = M_.name, sub = (if M_.score == "caps" then "FIRST TO " .. JS.str(M.goalRule(nil)) .. " CAPTURES" else (if M_.score == "tags" then "FIRST TO " .. JS.str(M.goalRule(nil)) .. " TAGS" else "FIRST TO " .. JS.str(M.goalRule(nil)) .. " KILLS")), t = 2, color = "#ffd25a"}
		end
		if M_.economy and M_.economy ~= 0 and M_.economy ~= "" then
			for _, b in JS.nextItem, M.bots, -1 do
				M.botBuy(nil, b.f)
			end
			if M.state == "intro" and M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" and not M_arena_online.online.watching and not M_arena_online.online.isClient and not (M.player.bot and M.player.bot ~= 0 and M.player.bot ~= "") then
				M.openLocker(nil, {use = "shop"})
			end
		end
	end

	-- The round's score line: BLUE 2 - 1 RED, or everyone's rounds won.
	M.roundScores = function(self)
		if not M.teamMode(nil) then
			return M.game.fighters:filter(function(_, f) return not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end):map(function(_, f) return JS.str(f.name) .. " " .. JS.str(f.wins) end):join("   ")
		end
		local b, r
		do
			local _t1 = (JS.arr({[0] = 0, 1, length = 2})):map(function(_, t)
				return G.Math:max(0, JS.unpack(M.game.fighters:filter(function(_, f) return f.team == t and not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end):map(function(_, f) return f.wins end)))
			end)
			b = _t1[0]
			r = _t1[1]
		end
		return "BLUE " .. JS.str(b) .. "  -  " .. JS.str(r) .. " RED"
	end

	-- Where a side starts and comes back: in TEAMS, BLUE (0) the map's left half and RED (1) its right; otherwise anywhere.
	M.spawnSpots = function(self, team)
		local all = JS.concat(M.level.spawns)
		if not M.teamMode(nil) or team ~= 0 and team ~= 1 then
			return all
		end
		local half = all:filter(function(_, s) return ((s.x or 0/0) < M.PW / 2) == (team == 0) end)
		return (if half.length and half.length ~= 0 and half.length == half.length then half else all)
	end

	-- A fighter in at (x, y) with the room's loadout.
	M.spawnAt = function(self, f, x, y)
		M.lifeSkill(nil, f)
		f:reset(x, y)
		local L = M.game:loadout()
		if L.melee and L.melee ~= "" then
			f:giveMelee(M_combat_melee.MELEE[L.melee])
		end
		-- RANDOM GUNS: whatever turns up, plenty for it
		if JS.truthy(M.mode(nil).randomGuns) and M.state ~= "title" and not (f.dummy and f.dummy ~= 0 and f.dummy ~= "") then
			local k = M.pick(nil, M.GUN_POOL:filter(M.gunOK))
			if k and k ~= 0 and k ~= "" then
				f:give(k, (JS.get(M_combat_weapons.WEAPONS[k], "magSize", "get_magSize") or 0/0) * 4)
				f.slot = 2
			end
		end
		while JS.truthy(f:hits((f.x or 0/0) - 5, (f.y or 0/0) - 28, (f.x or 0/0) + 5, f.y)) do
			f.y = (f.y or 0/0) - 1
		end
		f.hitHow = nil
	end

	-- The room's SKILL MODE, each time someone comes in: RANDOM EVERY LIFE - a new one (not the last, if there's another
	-- to have); PICK WHEN YOU DIE - the one picked while dead (see drawNextSkill), if one was.
	M.lifeSkill = function(self, f)
		f.picked = false
		if not (M.settings.skills and M.settings.skills ~= 0 and M.settings.skills == M.settings.skills) or M.state == "training" or M.state == "title" or f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "" or f.dummy and f.dummy ~= 0 and f.dummy ~= "" then
			return
		end
		local key = f.skill
		if M.settings.skillmode == "random" then
			local ok = M.SKILL_INFO:map(function(_, k) return k.key end):filter(M.skillOK)
			local others = ok:filter(function(_, k) return k ~= f.skill end)
			do
				local _t1 = M.pick(nil, (if others.length and others.length ~= 0 and others.length == others.length then others else ok))
				key = (if _t1 ~= nil then _t1 else nil)
			end
		elseif M.settings.skillmode == "pick" and f.nextSkill ~= nil then
			key = f.nextSkill
		end
		f.nextSkill = nil
		if key == f.skill then
			return
		end
		f.skill = key
		local info = M.SKILL_INFO:find(function(_, k) return k.key == key end)
		if info then
			M.game.numbers:push({text = info.name, x = f.x, y = (f.y or 0/0) - 40, t = 0, color = info.color, big = false})
		end
	end

	M.updateRespawns = function(self, dt)
		do
			for _, f in JS.nextItem, M.game.fighters, -1 do
				do
				local _t2 = (f.alive and f.alive ~= 0 and f.alive ~= "" or not ((f.respawnT or 0/0) > 0))
				if not _t2 then
					f.respawnT = (f.respawnT or 0/0) - (dt or 0/0)
					local _t1 = f.respawnT
					_t2 = (_t1 or 0/0) > 0
				end
					if _t2 then
						continue
					end
				end
				f.respawnT = 0
				local foes = M.game.fighters:filter(function(_, o)
						return ((if o.alive and o.alive ~= 0 and o.alive ~= "" and o.alive == o.alive then not (o.isDecoy and o.isDecoy ~= 0 and o.isDecoy ~= "") else o.alive)) and M.game:foes(f, o)
					end)
				local far = function(_, s)
						return G.Math:min(9999, JS.unpack(foes:map(function(_, o) return JS.hypot((o.x or 0/0) - (s.x or 0/0), (o.y or 0/0) - (s.y or 0/0)) end)))
					end
				local s = M.spawnSpots(nil, f.team):sort(function(_, a, b) return (far(nil, b) or 0/0) - (far(nil, a) or 0/0) end)[0]
				M.spawnAt(nil, f, s.x, s.y)
				f.shield = 2
				f.beamT = 0
				do
					local _t3 = M.bots:find(function(_, b) return b.f == f end)
					if _t3 then
						_t3:reset()
					end
				end
				M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 16, 0, -1, "#8ff0ff")
				M.game.lights:flash(f.x, (f.y or 0/0) - 14, 90, "120, 230, 255", 0.25)
			end
		end
	end

	-- After the lighting: the beam that brings someone back, and the shield
	-- round them after - a ring of light turning round them, flickering as it runs out.
	M.drawShields = function(self, ctx)
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") then
				continue
			end
			if f.beamT ~= nil and (f.beamT or 0/0) < 0.6 then
				local k = (f.beamT or 0/0) / 0.6
				local w = 2 + 10 * (1 - k)
				local gr = ctx:createLinearGradient(0, (f.y or 0/0) - 90, 0, (f.y or 0/0) + 4)
				gr:addColorStop(0, "rgba(120, 230, 255, 0)")
				gr:addColorStop(0.75, "rgba(170, 245, 255, " .. JS.str(0.7 * (1 - k)) .. ")")
				gr:addColorStop(1, "rgba(170, 245, 255, 0)")
				ctx.fillStyle = gr
				ctx:fillRect(math.floor((f.x or 0/0) - w / 2 + 0.5), (f.y or 0/0) - 90, math.floor(w + 0.5), 94)
			end
			if not ((f.shield or 0/0) > 0) or f.vanish and f.vanish ~= 0 and f.vanish ~= "" or f.cloak and f.cloak ~= 0 and f.cloak ~= "" and f ~= M.player then
				continue
			end
			local fade = math.min(1, (f.shield or 0/0) / 0.6)
			local cx = f.x
			local cy = (f.y or 0/0) - 14
			local R_ = 18
			ctx.fillStyle = "rgba(110, 220, 255, " .. JS.str(0.08 * fade) .. ")"
			ctx:beginPath()
			ctx:arc(cx, cy, R_, 0, 6.283185307179586)
			ctx:fill()
			for i = 0, 63 do
				local a = i / 64 * 3.141592653589793 * 2
				local lit = math.cos(a - (M.game.time or 0/0) * 5) > 0.6
				ctx.fillStyle = (if lit then "rgba(220, 250, 255, " .. JS.str(0.9 * fade) .. ")" else "rgba(110, 220, 255, " .. JS.str(0.45 * fade) .. ")")
				ctx:fillRect(math.floor(((cx or 0/0) + math.cos(a) * R_ or 0/0) + 0.5), math.floor(cy + math.sin(a) * R_ + 0.5), 1, 1)
			end
		end
		ctx:restore()
	end

	-- A side's flag stand: the map's, or the spawn furthest its way.
	M.flagBase = function(self, team)
		local set = M.level.flags:find(function(_, b) return b.team == team end)
		if set and set ~= 0 and set ~= "" then
			return set
		end
		local s = JS.concat(M.level.spawns):sort(function(_, a, b)
				local _t1 = (if team == 0 then (a.x or 0/0) - (b.x or 0/0) else (b.x or 0/0) - (a.x or 0/0))
				return (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else (b.y or 0/0) - (a.y or 0/0))
			end)[0]
		return {team = team, x = s.x, y = s.y}
	end

	M.newObjective = function(self)
		local M_ = M.mode(nil)
		if not (M_.score and M_.score ~= 0 and M_.score ~= "") then
			return nil
		end
		local O = {score = JS.arr({[0] = 0, 0, length = 2})}
		if M_.score == "caps" then
			O.flags = (JS.arr({[0] = 0, 1, length = 2})):map(function(_, team)
					local b = M.flagBase(nil, team)
					return {
						team = team,
						hx = b.x,
						hy = b.y,
						x = b.x,
						y = b.y,
						vx = 0,
						vy = 0,
						state = "home",
						carrier = nil,
						back = 0,
					}
				end)
		end
		if M_.randomGuns and M_.randomGuns ~= 0 and M_.randomGuns ~= "" then
			O.shuffle = 30
		end
		return O
	end

	-- The round's over: who for (a side, a fighter, nobody), and why.
	M.endRound = function(self, who, why)
		if why == nil then
			why = ""
		end
		if M.state ~= "fight" then
			return
		end
		M.state = "end"
		M.stateT = 0
		M.roundWhy = why
		M.banner = nil
		do
			local _t2
			if JS.typeof(who) == "number" then
				local _t1 = M.game.fighters:find(function(_, f) return f.team == who and not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end)
				_t2 = (if _t1 ~= nil then _t1 else nil)
			else
				_t2 = who
			end
			M.winner = _t2
		end
		-- the whole winning side scores (the dead teammates too)
		if M.winner and M.winner ~= 0 and M.winner ~= "" then
			for _, f in JS.nextItem, M.game.fighters, -1 do
				if f.team == M.winner.team then
					f.wins = (f.wins or 0/0) + 1
				end
			end
		end
		if JS.truthy(M.mode(nil).economy) then
			for _, f in JS.nextItem, M.game.fighters, -1 do
				if not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") then
					f.money = math.min(16000, (((if f.money ~= nil then f.money else 0) or 0/0) + (if M.winner and M.winner ~= 0 and M.winner ~= "" and f.team == M.winner.team then 3000 else 1900) or 0/0))
				end
			end
		end
	end

	-- on points: whoever's ahead (a side, or a fighter), or nobody if it's level
	M.scoreLead = function(self)
		local O = M.game.obj
		if M.teamMode(nil) then
			return (if O.score[0] == O.score[1] then nil else (if (O.score[0] or 0/0) > (O.score[1] or 0/0) then 0 else 1))
		end
		local list = M.game.fighters:filter(function(_, f) return not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end):sort(function(_, a, b) return ((if b.score ~= nil then b.score else 0) or 0/0) - ((if a.score ~= nil then a.score else 0) or 0/0) end)
		local _t3 = list[0] and list[0] ~= 0 and list[0] ~= ""
		if _t3 then
			local _t2 = ((if list[0].score ~= nil then list[0].score else 0) or 0/0)
			local _t1 = list[1] and list[1].score
			_t3 = _t2 > ((if _t1 ~= nil then _t1 else -1) or 0/0)
		end
		return (if _t3 then list[0] else nil)
	end

	-- BUY & FIGHT, out of time: the side with more left standing (and then more health)
	M.aheadAlive = function(self)
		local n = function(_, t)
				return M.game.fighters:filter(function(_, f)
					local _t1 = f.team == t and f.alive
					return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") else _t1)
				end)
			end
		local hp = function(_, t) return n(nil, t):reduce(function(_, s, f) return JS.add(s, f.hp) end, 0) end
		return (if n(nil, 0).length ~= n(nil, 1).length then (if n(nil, 0).length > n(nil, 1).length then 0 else 1) else (if hp(nil, 0) == hp(nil, 1) then nil else (if (hp(nil, 0) or 0/0) > (hp(nil, 1) or 0/0) then 0 else 1)))
	end

	-- a point to a side (or a fighter) - and the round, if that's enough (or it's sudden death)
	M.addScore = function(self, who, why)
		local O = M.game.obj
		if not (O and O ~= 0 and O ~= "") or M.state ~= "fight" then
			return
		end
		local n
		do
			local _t3
			if JS.typeof(who) == "number" then
				JS.set(O.score, who, (O.score[who] or 0/0) + 1)
				local _t1 = O.score[who]
				_t3 = _t1
			else
				local _t2 = ((if who.score ~= nil then who.score else 0) or 0/0) + 1
				who.score = _t2
				_t3 = _t2
			end
			n = _t3
		end
		if (n or 0/0) >= (M.goalRule(nil) or 0/0) or M.overtime then
			M.endRound(nil, who, why)
		end
	end

	-- Someone's gone down (game.onDeath, before their lives are counted): what that means for the mode.
	M.modeDeath = function(self, f, killer)
		local M_ = M.mode(nil)
		local O = M.game.obj
		if f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "" then
			return
		end
		local foe = ((if killer and killer ~= 0 and killer ~= "" and killer == killer then killer ~= f else killer)) and M.game:foes(killer, f)
		if M_.economy and M_.economy ~= 0 and M_.economy ~= "" and foe then
			killer.money = math.min(16000, (((if killer.money ~= nil then killer.money else 0) or 0/0) + 300 or 0/0))
		end
		if not (O and O ~= 0 and O ~= "") or M.state ~= "fight" then
			return
		end
		if M_.score == "kills" and foe then
			M.addScore(nil, (if M.teamMode(nil) then killer.team else killer))
		end
		if M_.score == "tags" then
			M.game.tags:push({
					x = f.x,
					y = (f.y or 0/0) - 6,
					vx = M.rand(nil, -30, 30),
					vy = -170,
					team = f.team,
					t = 0,
					seed = math.random() * 6,
				})
		end
		for _, fl in JS.of((if O.flags ~= nil then O.flags else JS.arr({length = 0}))) do
			if fl.carrier == f then
				G.Object:assign(fl, {
							carrier = nil,
							state = "dropped",
							x = f.x,
							y = (f.y or 0/0) - 4,
							vx = 0,
							vy = -100,
							back = 18,
						})
			end
		end
	end

	-- Something dropped, falling onto what's below (as a pickup does). Into acid or off the map: lost.
	M.fallItem = function(self, o, dt)
		o.vy = math.min(500, (((if o.vy ~= nil then o.vy else 0) or 0/0) + 800 * (dt or 0/0) or 0/0))
		o.vx = ((if o.vx ~= nil then o.vx else 0) or 0/0) * math.exp((-3) * (dt or 0/0))
		local nx = (o.x or 0/0) + (o.vx or 0/0) * (dt or 0/0)
		if not M.level:solidAt(nx, (o.y or 0/0) - 3) then
			o.x = nx
		end
		local ny = (o.y or 0/0) + (o.vy or 0/0) * (dt or 0/0)
		local top = nil
		if (o.vy or 0/0) > 0 then
			for cy = math.floor((o.y or 0/0) / 16), math.floor((ny or 0/0) / 16) do
				local v = M.level:get(math.floor((o.x or 0/0) / 16), cy)
				if (v == 1 or v == 2) and cy * 16 >= (o.y or 0/0) - 0.5 and cy * 16 <= (ny or 0/0) then
					top = cy * 16
					break
				end
				if v == 4 and cy * 16 <= (ny or 0/0) then
					o.lost = true
					break
				end
			end
		end
		if top ~= nil then
			o.y = top
			o.vy = 0
		else
			o.y = ny
		end
		if (o.y or 0/0) > M.PH + 40 then
			o.lost = true
		end
	end

	M.updateObjectives = function(self, dt)
		local M_ = M.mode(nil)
		local O = M.game.obj
		if not (O and O ~= 0 and O ~= "") then
			return
		end
		-- RANDOM GUNS: every so often, everyone's gun for another
		do
		local _t2 = M_.randomGuns and M_.randomGuns ~= 0 and M_.randomGuns ~= ""
		if _t2 then
			O.shuffle = (O.shuffle or 0/0) - (dt or 0/0)
			local _t1 = O.shuffle
			_t2 = (_t1 or 0/0) <= 0
		end
			if _t2 then
				O.shuffle = 30
				for _, f in JS.nextItem, M.game.fighters, -1 do
					if not (f.alive and f.alive ~= 0 and f.alive ~= "") or f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "" then
						continue
					end
					local k = M.pick(nil, M.GUN_POOL:filter(function(_, g) return M.gunOK(nil, g) and (g ~= (f.gun and f.gun.def.key)) end))
					if not (k and k ~= 0 and k ~= "") then
						continue
					end
					f:give(k, (JS.get(M_combat_weapons.WEAPONS[k], "magSize", "get_magSize") or 0/0) * 4)
					if f.slot ~= 1 then
						f.slot = 2
					end
					M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 10, 0, -1, "#8ff0ff")
				end
				M.say(nil, "GUNS SHUFFLED!", "#8ff0ff", nil, 1.1)
			end
		end
		-- DOG TAGS: lying where they fell; theirs picked up scores, yours picked up denies it them
		if M_.score == "tags" then
			for _, g in JS.nextItem, M.game.tags, -1 do
				g.t = JS.add(g.t, dt)
				M.fallItem(nil, g, dt)
				if g.lost and g.lost ~= 0 and g.lost ~= "" or (g.t or 0/0) > 25 then
					g.gone = true
					continue
				end
				if (g.t or 0/0) < 0.3 then
					continue
				end
				local f = M.game.fighters:find(function(_, o) return M.touching(nil, o, g.x, (g.y or 0/0) + 4) end)
				if not (f and f ~= 0 and f ~= "") then
					continue
				end
				g.gone = true
				local theirs = f.team ~= g.team
				M.game.numbers:push({text = (if theirs then "CONFIRMED" else "DENIED"), x = g.x, y = (g.y or 0/0) - 20, t = 0, color = (if theirs then M.TEAMS[f.team].color else "#c8d0d4"), big = theirs})
				M.game.fx:sparks(g.x, (g.y or 0/0) - 4, 8, 0, -1, (if theirs then "#ffd25a" else "#c8d0d4"))
				if theirs then
					M.addScore(nil, f.team, "THE TAGS ARE IN")
				end
			end
			M.game.tags = M.game.tags:filter(function(_, g) return not (g.gone and g.gone ~= 0 and g.gone ~= "") end)
		end
		-- CAPTURE THE FLAG
		if O.flags and O.flags ~= 0 and O.flags ~= "" then
			do
				for _, fl in JS.of(O.flags) do
					local home = function(_) return G.Object:assign(fl, {state = "home", carrier = nil, x = fl.hx, y = fl.hy, vx = 0, vy = 0}) end
					if fl.state == "carried" then
						local c = fl.carrier
						if not JS.truthy(c and c.alive) then
							G.Object:assign(fl, {state = "dropped", carrier = nil, vy = 0, back = 18})
							continue
						end
						fl.x = c.x
						fl.y = c.y
						-- home with it - theirs has to be at home too
						local mine = O.flags:find(function(_, q) return q.team == c.team end)
						if mine.state == "home" and math.abs((c.x or 0/0) - (mine.hx or 0/0)) < 18 and math.abs((c.y or 0/0) - (mine.hy or 0/0)) < 22 then
							home(nil)
							M.game.fx:sparks(mine.hx, (mine.hy or 0/0) - 16, 24, 0, -1, M.TEAMS[c.team].color)
							M.game.lights:flash(mine.hx, (mine.hy or 0/0) - 16, 160, "255, 220, 120", 0.3)
							M.say(nil, JS.str(M.TEAMS[c.team].name) .. " CAPTURES!", M.TEAMS[c.team].color, JS.str((if c.name == "YOU" then "YOU" else c.name)) .. " BROUGHT IT HOME")
							M.addScore(nil, c.team, "FLAGS CAPTURED")
						end
						continue
					end
					if fl.state == "dropped" then
						M.fallItem(nil, fl, dt)
						do
						local _t4 = (fl.lost and fl.lost ~= 0 and fl.lost ~= "")
						if not _t4 then
							fl.back = (fl.back or 0/0) - (dt or 0/0)
							local _t3 = fl.back
							_t4 = (_t3 or 0/0) <= 0
						end
							if _t4 then
								home(nil)
								M.say(nil, JS.str(M.TEAMS[fl.team].name) .. " FLAG RETURNED", M.TEAMS[fl.team].color, nil, 1.1)
								continue
							end
						end
					end
					for _, f in JS.nextItem, M.game.fighters, -1 do
						if not M.touching(nil, f, fl.x, fl.y) then
							continue
						end
						if f.team ~= fl.team then
							if JS.truthy(O.flags:some(function(_, q) return q.carrier == f end)) then
								continue
							end
							G.Object:assign(fl, {state = "carried", carrier = f})
							M.say(nil, JS.str(M.TEAMS[f.team].name) .. " HAS THE " .. JS.str(M.TEAMS[fl.team].name) .. " FLAG", M.TEAMS[f.team].color, nil, 1.1)
							break
						elseif fl.state == "dropped" then
							home(nil)
							M.say(nil, JS.str(M.TEAMS[fl.team].name) .. " FLAG RETURNED", M.TEAMS[fl.team].color, nil, 1.1)
							break
						end
					end
				end
			end
		end
	end

	-- (online, a player's buy comes to the host as a message: see online.js)
	M.applyBuy = function(self, f, kind, key)
		local it = M.shopTabs(nil):flatMap(function(_, t) return t.items end):find(function(_, q) return q.kind == kind and (if q.key ~= nil then q.key else nil) == (if key ~= nil then key else nil) end)
		if not (it and it ~= 0 and it ~= "") or not M.canBuy(nil, f) or ((if f.money ~= nil then f.money else 0) or 0/0) < (it.price or 0/0) then
			return false
		end
		if kind == "gun" then
			if (f.gun and f.gun.def.key) == key then
				return false
			end
			f:give(key, (JS.get(M_combat_weapons.WEAPONS[key], "magSize", "get_magSize") or 0/0) * 4)
			f.slot = 2
		elseif kind == "nades" then
			if f.nade == key and (f.grenades or 0/0) >= 3 then
				return false
			end
			if f.nade ~= key then
				f.nade = key
				f.grenades = 1
			else
				f.grenades = (f.grenades or 0/0) + 1
			end
		elseif kind == "ammo" then
			local w = f.gun
			if not (w and w ~= 0 and w ~= "") or w.def.skillGun and w.def.skillGun ~= 0 and w.def.skillGun ~= "" then
				return false
			end
			w.ammo = JS.get(w.def, "magSize", "get_magSize")
			w.ammoSource:give(w.def.caliber, math.max(0, (JS.get(w.def, "magSize", "get_magSize") or 0/0) * 4 - (JS.get(w, "reserve", "get_reserve") or 0/0)))
		else
			return false
		end
		f.money = (f.money or 0/0) - (it.price or 0/0)
		return true
	end

	M.buyItem = function(self, it)
		if not M.canBuy(nil, M.player) or ((if M.player.money ~= nil then M.player.money else 0) or 0/0) < ((if it.price ~= nil then it.price else 0) or 0/0) then
			return false
		end
		if M_arena_online.online.isClient then
			M_arena_online.online:sendBuy(it.kind, (if it.key ~= nil then it.key else nil))
			return true
		end
		return M.applyBuy(nil, M.player, it.kind, (if it.key ~= nil then it.key else nil))
	end

	-- A bot's shopping: the best gun it can afford over what it's got (saving up, now and then, when it's short), a grenade.
	M.botBuy = function(self, f)
		local have = (if f.gun and f.gun ~= 0 and f.gun ~= "" then M_arena_ai.gunTier(nil, f.gun.def) else 0)
		local money = (if f.money ~= nil then f.money else 0)
		local want = M.SHOP_GUNS(nil):filter(function(_, d) return (M.priceOf(nil, d) or 0/0) <= (money or 0/0) and (M_arena_ai.gunTier(nil, d) or 0/0) > ((have or 0/0) + 0.3 or 0/0) end):sort(function(_, a, b) return (M.priceOf(nil, b) or 0/0) - (M.priceOf(nil, a) or 0/0) end)[0]
		if want and want ~= 0 and want ~= "" and ((money or 0/0) >= 2500 or math.random() < 0.55) then
			M.applyBuy(nil, f, "gun", want.key)
		end
		if ((if f.money ~= nil then f.money else 0) or 0/0) >= 700 and (f.grenades or 0/0) < 2 and math.random() < 0.5 then
			M.applyBuy(nil, f, "nades", (if f.nade ~= nil then f.nade else "frag"))
		end
	end

	-- ---------- what a bot should be doing for the mode ----------
	-- { x, y: where; r: near enough; urgent: before anything but its life; hunt: someone to go after }
	M.objectiveFor = function(self, f)
		local M_ = M.mode(nil)
		local O = M.game.obj
		if not (O and O ~= 0 and O ~= "") or M.state ~= "fight" or not (f.alive and f.alive ~= 0 and f.alive ~= "") or f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "" then
			return nil
		end
		-- (its part on its side, among the bots: the players do as they like)
		local mates = M.game.fighters:filter(function(_, o) return o.team == f.team and not (o.isDecoy and o.isDecoy ~= 0 and o.isDecoy ~= "") and o.bot end)
		local role = math.max(0, (mates:indexOf(f) or 0/0))
		if M_.score == "tags" then
			local best = nil
			local bd = 380
			for _, g in JS.nextItem, M.game.tags, -1 do
				local d = JS.hypot((g.x or 0/0) - (f.x or 0/0), (g.y or 0/0) - (f.y or 0/0))
				if d < bd then
					bd = d
					best = g
				end
			end
			return (if best and best ~= 0 and best ~= "" then {x = best.x, y = best.y, r = 6, urgent = bd < 160} else nil)
		end
		if O.flags and O.flags ~= 0 and O.flags ~= "" then
			local mine = O.flags[f.team]
			local theirs = O.flags[1 - (f.team or 0/0)]
			if theirs.carrier == f then
				return {x = mine.hx, y = mine.hy, r = 6, urgent = true}
			end
			if mine.state == "dropped" then
				return {x = mine.x, y = mine.y, r = 6, urgent = true}
			end
			if mine.state == "carried" then
				return {x = mine.carrier.x, y = mine.carrier.y, r = 24, urgent = true, hunt = mine.carrier}
			end
			if theirs.state == "carried" then
				return {x = theirs.carrier.x, y = theirs.carrier.y, r = 48}
			end
			if math.fmod(role, 2) == 0 or mates.length < 2 then
				return {x = theirs.x, y = theirs.y, r = 6, urgent = true}
			end
			return {x = (mine.hx or 0/0) + (if f.team == 0 then 1 else -1) * 40, y = mine.hy, r = 48}
		end
		return nil
	end

	-- ---------- the modes' things, drawn ----------
	-- In the world, before the fighters: the flag stands and flags, the tags.
	M.drawObjectives = function(self, ctx)
		local M_ = M.mode(nil)
		local O = M.game.obj
		local t = M.game.time
		if not (O and O ~= 0 and O ~= "") then
			return
		end
		for _, fl in JS.of((if O.flags ~= nil then O.flags else JS.arr({length = 0}))) do
			local col = M.TEAMS[fl.team].color
			M_arena_objfx.drawFlagBase(nil, ctx, fl.hx, fl.hy, col, t, fl.state == "home")
			if fl.state == "carried" and fl.carrier and fl.carrier ~= 0 and fl.carrier ~= "" then
				local c = fl.carrier
				if not JS.truthy(JS.get(c, "hidden", "get_hidden")) or JS.truthy(JS.get(c, "seesThrough", "get_seesThrough")) then
					M_arena_objfx.drawFlag(nil, ctx, (c.x or 0/0) - (c.facing or 0/0) * 4, (c.y or 0/0) - 6, col, t, -(c.facing or 0/0), 20)
				end
			else
				M_arena_objfx.drawFlag(nil, ctx, fl.x, (fl.y or 0/0) - (if fl.state == "home" then 5 else 0), col, t, (if fl.team == 0 then 1 else -1), (if fl.state == "home" then 24 else 16))
			end
		end
		do
			for _, g in JS.nextItem, M.game.tags or JS.arr({length = 0}), -1 do
				do
					local _t2 = ctx
					local _t3 = g.x
					local _t4 = (g.y or 0/0) - 2
					local _t1 = M.TEAMS[g.team]
					M_arena_objfx.drawTag(nil, _t2, _t3, _t4, (_t1 and _t1.color) or "#c8d0d4", t, (if g.seed ~= nil then g.seed else 0))
				end
			end
		end
	end

	-- After the lighting: the flags' glow.
	M.drawObjectivesLit = function(self, ctx)
		local O = M.game.obj
		do
			local _t1 = O and O.flags
			for _, fl in JS.of((if _t1 ~= nil then _t1 else JS.arr({length = 0}))) do
				local c = (if fl.state == "carried" then fl.carrier else nil)
				M_arena_objfx.drawFlagGlow(nil, ctx, (if c and c ~= 0 and c ~= "" then c.x else fl.x), (if c and c ~= 0 and c ~= "" then c.y else fl.y), (if fl.team == 0 then "110, 200, 255" else "255, 110, 100"), (if c and c ~= 0 and c ~= "" then 0.6 else 1))
			end
		end
	end

	-- On the HUD, under the round's line: the points, the flags, the money.
	M.drawModeHud = function(self, u, W, H, ty)
		local M_ = M.mode(nil)
		local O = M.game.obj
		if O and O ~= 0 and O ~= "" and M_.score and M_.score ~= 0 and M_.score ~= "" then
			local goal = M.goalRule(nil)
			if M.teamMode(nil) then
				local parts = JS.arr({[0] = JS.arr({[0] = "BLUE " .. JS.str(O.score[0]), M.TEAMS[0].color, length = 2}), JS.arr({[0] = "  -  ", "#9aa49c", length = 2}), JS.arr({[0] = JS.str(O.score[1]) .. " RED", M.TEAMS[1].color, length = 2}), (JS.arr({[0] = "   TO " .. JS.str(goal), "#9aa49c", length = 2})), length = 4})
				local x = (W or 0/0) / 2 - (M.kit:width(parts:map(function(_, p) return p[0] end):join("")) or 0/0) / 2
				for _, _v in JS.nextItem, parts, -1 do
					local txt, c = _v[0], _v[1]
					x = (x or 0/0) + (M.kit:text(txt, x, ty, {color = c}) or 0/0)
				end
			else
				local top = M.game.fighters:filter(function(_, f) return not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end):sort(function(_, a, b) return ((if b.score ~= nil then b.score else 0) or 0/0) - ((if a.score ~= nil then a.score else 0) or 0/0) end)[0]
				M.kit:text(JS.str((if top and top ~= 0 and top ~= "" then JS.str(top.name) .. " " .. JS.str((if top.score ~= nil then top.score else 0)) else "")) .. "   -   YOU " .. JS.str((if M.player.score ~= nil then M.player.score else 0)) .. "   TO " .. JS.str(goal), (W or 0/0) / 2, ty, {color = "#e8e2d0", align = "center"})
			end
			ty = (ty or 0/0) + 11 * (u or 0/0)
			if O.flags and O.flags ~= 0 and O.flags ~= "" then
				local said = function(_, fl)
						local _t4
						if fl.state == "home" then
							_t4 = "HOME"
						else
							local _t3
							if fl.state == "dropped" then
								_t3 = "DROPPED " .. JS.str(math.ceil((fl.back or 0/0)))
							else
								local _t2
								if fl.carrier == M.player then
									_t2 = "YOU HAVE IT!"
								else
									local _t1 = fl.carrier and fl.carrier.name
									_t2 = "TAKEN BY " .. JS.str((if _t1 ~= nil then _t1 else "?"))
								end
								_t3 = _t2
							end
							_t4 = _t3
						end
						return _t4
					end
				M.kit:text("BLUE FLAG: " .. JS.str(said(nil, O.flags[0])) .. "     RED FLAG: " .. JS.str(said(nil, O.flags[1])), (W or 0/0) / 2, ty, {small = true, color = "#c8d0c4", align = "center"})
				ty = (ty or 0/0) + 9 * (u or 0/0)
			end
			if M_.randomGuns and M_.randomGuns ~= 0 and M_.randomGuns ~= "" then
				M.kit:text("GUNS SHUFFLE IN " .. JS.str(math.ceil((O.shuffle or 0/0))), (W or 0/0) / 2, ty, {small = true, color = "#8ff0ff", align = "center"})
				ty = (ty or 0/0) + 9 * (u or 0/0)
			end
		end
		if M_.economy and M_.economy ~= 0 and M_.economy ~= "" and M.player and M.player ~= 0 and M.player ~= "" then
			M_ui_font.drawText(nil, M.kit.ctx, "$ " .. JS.str((if M.player.money ~= nil then M.player.money else 0)), math.floor(8 * (u or 0/0) + 0.5), math.floor((H or 0/0) - 18 * (u or 0/0) + 0.5), (u or 0/0) * 2, "#8aff9a", "#08080c")
			if M.canBuy(nil, M.player) and not (M.locker and M.locker ~= 0 and M.locker ~= "") then
				M.kit:text("B - SHOP", 8 * (u or 0/0), (H or 0/0) - 26 * (u or 0/0), {small = true, color = "#ffd25a"})
			end
		end
	end

	M.startMatch = function(self)
		M.loadMap(nil, (if M.settings.map == "random" then M.pick(nil, M_arena_maps.MAP_KEYS) else M.settings.map))
		M.makeFighters(nil)
		M.matchSetup(nil)
		M.startRound(nil)
	end

	-- what everyone starts a match with, whatever the mode
	M.matchSetup = function(self)
		M.round = 0
		for _, f in JS.nextItem, M.game.fighters, -1 do
			f.wins = 0
			f.kills = 0
			f.deaths = 0
			f.money = 800
			f.score = 0
		end
		M.champion = nil
	end

	M.updateRounds = function(self, dt, realDt)
		M.stateT = (M.stateT or 0/0) + (realDt or 0/0)
		if M.state == "training" then
			M.slow = 1
			return
		end
		if M.state == "intro" and (M.stateT or 0/0) > (if JS.truthy(M.mode(nil).economy) then 9 else 1.6) then
			M.state = "fight"
			M.banner = {text = "FIGHT!", t = 0.8, color = "#ffd25a"}
			if (M.locker and M.locker.use) == "shop" then
				M.locker = nil
			end
		end
		if M.state == "fight" then
			M.roundT = (M.roundT or 0/0) + (dt or 0/0)
			local M_ = M.mode(nil)
			if M.settings.time and M.settings.time ~= 0 and M.settings.time == M.settings.time and (M.roundT or 0/0) > (M.settings.time or 0/0) and not M.overtime then
				M.overtime = true
				if M_.score and M_.score ~= 0 and M_.score ~= "" then
					-- on points: ahead when the time's up wins; level, the next point does
					local lead = M.scoreLead(nil)
					if lead and lead ~= 0 and lead ~= "" then
						M.endRound(nil, lead, "TIME UP")
					else
						M.banner = {text = "SUDDEN DEATH", sub = "THE NEXT POINT WINS", t = 2, color = "#ff6a5a"}
					end
				elseif M_.economy and M_.economy ~= 0 and M_.economy ~= "" then
					M.endRound(nil, M.aheadAlive(nil), "TIME UP")
				else
					M.banner = {text = "OVERTIME", sub = (if (M.settings.lives or 0/0) > 1 then "THE LAB IS VENTING - NO MORE COMING BACK" else "THE LAB IS VENTING - EVERYONE IS LOSING HP"), t = 2, color = "#ff6a5a"}
				end
			end
			if M.overtime and not (M_.score and M_.score ~= 0 and M_.score ~= "") and not (M_.economy and M_.economy ~= 0 and M_.economy ~= "") then
				for _, f in JS.nextItem, M.game.fighters, -1 do
					if f.alive and f.alive ~= 0 and f.alive ~= "" then
						f.hp = (f.hp or 0/0) - 9 * (dt or 0/0)
						if (f.hp or 0/0) <= 0 then
							f:die(nil, "GAS", 0, 0)
						end
					end
				end
			end
			M.updateRespawns(nil, dt)
			if M.state == "fight" then
				M.updateObjectives(nil, dt)
			end
			if M.state == "fight" and not (M_.respawn and M_.respawn ~= 0 and M_.respawn ~= "") then
				local alive = M.game.fighters:filter(function(_, f)
						local _t1 = (if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then f.alive else (f.respawnT or 0/0) > 0)
						return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") else _t1)
					end)
				local sides = G.Set.new(alive:map(function(_, f) return f.team end))
				if (sides.size or 0/0) <= 1 then
					do
						local _t1 = alive:find(function(_, f) return f.alive end)
						local _t2 = (if _t1 ~= nil then _t1 else alive[0])
						M.endRound(nil, (if _t2 ~= nil then _t2 else nil))
					end
				end
			end
		end
		if M.state == "end" then
			M.slow = (if (M.stateT or 0/0) < 1.1 then 0.3 else 1)
			if (M.stateT or 0/0) > 1.1 and not (M.banner and M.banner ~= 0 and M.banner ~= "") then
				local text = (if not (M.winner and M.winner ~= 0 and M.winner ~= "") then "DRAW" else (if M.teamMode(nil) then JS.str(M.TEAMS[M.winner.team].name) .. " TEAM WINS" .. JS.str((if JS.truthy(M.mode(nil).score) then "" else " THE ROUND")) else JS.str((if M.winner.name == "YOU" then "YOU WIN" else JS.str(M.winner.name) .. " WINS")) .. JS.str((if JS.truthy(M.mode(nil).score) then "" else " THE ROUND"))))
				M.banner = {text = text, sub = JS.str((if M.roundWhy and M.roundWhy ~= "" then JS.str(M.roundWhy) .. "  -  " else "")) .. JS.str(M.roundScores(nil)), t = 2.2, color = (if M.winner and M.winner ~= 0 and M.winner ~= "" then M.tagColor(nil, M.winner) else "#e8e2d0")}
			end
			if (M.stateT or 0/0) > 3.6 then
				do
					local _t1 = M.game.fighters:find(function(_, f) return (f.wins or 0/0) >= (M.roundsRule(nil) or 0/0) end)
					M.champion = (if _t1 ~= nil then _t1 else nil)
				end
				if M.champion and M.champion ~= 0 and M.champion ~= "" then
					M.state = "match"
					M.stateT = 0
					M.banner = nil
				else
					M.startRound(nil)
				end
			end
		else
			M.slow = 1
		end
	end

	-- ---------- player controls ----------
	M.mouseWorld = function(self) return M.renderer:screenToWorld(M.input.mouse.x, M.input.mouse.y) end

	M.dropTap = function(self)
		if not M.input:wasPressed("KeyS", "ArrowDown") then
			return false
		end
		local now = (G.performance:now() or 0/0) / 1000
		local twice = now - M.lastDownTap < 0.3
		M.lastDownTap = (if twice then -9 else now)
		return twice
	end

	M.running = function(self)
		local now = (G.performance:now() or 0/0) / 1000
		for _, k in JS.nextItem, JS.arr({[0] = "KeyA", "KeyD", length = 2}), -1 do
			if M.input:wasPressed(k) then
				if now - (M.lastTap[k] or 0/0) < 0.28 then
					M.run = true
				end
				M.lastTap[k] = now
			end
		end
		-- (a brief gap between letting go of one key and pressing the other doesn't count)
		if M.input.touchRun and M.input.touchRun ~= 0 and M.input.touchRun ~= "" then
			M.run = true
		end
		if M.input:down("KeyA", "KeyD", "ArrowLeft", "ArrowRight") then
			M.runIdle = M.game.time
		elseif (M.game.time or 0/0) - (M.runIdle or 0/0) > 0.12 then
			M.run = false
		end
		return M.run
	end

	M.playerControl = function(self)
		local f = M.player
		local ladder = f:ladderAt()
		local c = {
				move = (if M.input:down("KeyD", "ArrowRight") then 1 else 0) - (if M.input:down("KeyA", "ArrowLeft") then 1 else 0),
				up = M.input:down("KeyW", "ArrowUp"),
				down = M.input:down("KeyS", "ArrowDown"),
				jump = M.input:wasPressed("Space") or (M.input:wasPressed("KeyW", "ArrowUp") and (not (ladder and ladder ~= 0 and ladder ~= ""))),
				jumpHeld = M.input:down("Space", "KeyW", "ArrowUp"),
				fire = M.input.mouse.down,
				aim = nil,
				reload = M.input:wasPressed("KeyR"),
				sprint = M.running(nil),
				roll = M.input:wasPressed("ShiftLeft", "ShiftRight"),
				target = nil,
				melee = M.input:wasPressed("Mouse2"),
				meleeHeld = M.rightHeld or M.input:down("Mouse2"),
				grenade = M.input:wasPressed("KeyF"),
				skill = M.input:wasPressed("KeyQ"),
				crouch = ((M.input:down("KeyS", "ArrowDown") and (not JS.truthy(f:ladderBelow()))) and (not (f.onLadder and f.onLadder ~= 0 and f.onLadder ~= ""))) and (not JS.truthy(f:overLadder())),
				drop = M.dropTap(nil),
				throwWeapon = M.input:wasPressed("KeyG"),
				pickup = M.input:wasPressed("KeyE"),
				slot = (JS.arr({[0] = 1, 2, 3, length = 3})):find(function(_, n) return M.input:wasPressed("Digit" .. JS.str(n)) end) or 0,
				cycle = math.sign((M.input.wheel or 0/0)),
			}
		if M.input.mouse.active then
			local m = M.mouseWorld(nil)
			local s = JS.get(f, "shoulder", "get_shoulder")
			c.aim = math.atan2((m.y or 0/0) - (s.y or 0/0), (m.x or 0/0) - (s.x or 0/0))
			c.target = m
		elseif c.move and c.move ~= 0 and c.move == c.move then
			c.aim = (if (c.move or 0/0) > 0 then 0 else 3.141592653589793)
		end
		-- a phone: the aim's a way, not a place - a skill that goes to a point goes to the foe nearest that way (skills.js)
		M.phoneTarget = (if M.touch and M.input.mouse.active then M_arena_skills.phoneLock(nil, f, M.game, true) else nil)
		local lock = (if M.touch and M.input.mouse.active then M_arena_skills.phoneLock(nil, f, M.game, c.skill) else nil)
		if lock and lock ~= 0 and lock ~= "" then
			c.target = {x = lock.x, y = (lock.y or 0/0) - 14}
		end
		-- a phone: the bodhisattva's hands go to the nearest foe in its reach by themselves (the fire button still says when)
		if M.touch and (f.guan and f.guan.phase) == "on" then
			local to = f:guanPrey()
			if to and to ~= 0 and to ~= "" then
				c.target = to
			end
		end
		-- the buff cards fanned out: they're held still on the screen where the mouse was, and the mouse leans from there
		if JS.truthy(f.card and f.card.pick) and M.input.mouse.active then
			if M.cardPin == nil then
				M.cardPin = {x = M.input.mouse.x, y = M.input.mouse.y}
			end
			local k = (M.renderer.dpr or 0/0) / (M.renderer.scale or 0/0)
			local dx = ((M.input.mouse.x or 0/0) - (M.cardPin.x or 0/0)) * k
			local dy = ((M.input.mouse.y or 0/0) - (M.cardPin.y or 0/0)) * k
			local d = JS.hypot(dx, dy)
			c.cardHover = (if d > 6 then M_arena_skillfx.cardToward(nil, dx, dy) else nil)
			c.cardPick = (if d >= 20 then c.cardHover else nil)
		elseif (f.truck and f.truck.phase) == "pick" and f.truck.slots and f.truck.slots ~= 0 and f.truck.slots ~= "" and M.input.mouse.active then
			-- the ice truck's faces dealt out: held still where the mouse was, the same way
			if M.cardPin == nil then
				M.cardPin = {x = M.input.mouse.x, y = M.input.mouse.y}
			end
			local k = (M.renderer.dpr or 0/0) / (M.renderer.scale or 0/0)
			local dx = ((M.input.mouse.x or 0/0) - (M.cardPin.x or 0/0)) * k
			local dy = ((M.input.mouse.y or 0/0) - (M.cardPin.y or 0/0)) * k
			local d = JS.hypot(dx, dy)
			c.truckHover = (if d > 6 then M_arena_icetruck.truckToward(nil, f.truck.slots, dx, dy) else -1)
			c.truckPick = (if d >= 22 then c.truckHover else -1)
		elseif not JS.truthy(f.card and f.card.fly) then
			M.cardPin = nil
		end
		return c
	end

	M.clearDecoys = function(self)
		for _, d in JS.nextItem, M.decoys, -1 do
			if d.f.owner and d.f.owner ~= 0 and d.f.owner ~= "" then
				d.f.owner.decoy = nil
			end
		end
		M.game.fighters = M.game.fighters:filter(function(_, f) return not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end)
		M.decoys = JS.arr({length = 0})
	end

	M.decoyControl = function(self, d, dt)
		local c = d.bot:control(dt)
		local f = d.f
		if c.aim ~= nil and c.aim ~= nil then
			local diff = M.wrap(nil, (c.aim or 0/0) - (d.aim or 0/0))
			d.aim = (d.aim or 0/0) + math.sign((diff or 0/0)) * math.min(math.abs((diff or 0/0)), 2.4 * (dt or 0/0))
			c.aim = d.aim
			c.target = nil
		end
		d.fireT = (d.fireT or 0/0) - (dt or 0/0)
		if c.fire and c.fire ~= 0 and c.fire ~= "" and (d.fireT or 0/0) <= 0 then
			d.fireT = M.rand(nil, 0.5, 0.9)
		else
			c.fire = false
		end
		return JS.assign({}, c, {grenade = false, roll = false, skill = false, pickup = false, throwWeapon = false, sprint = false})
	end

	M.updateDecoys = function(self, dt, live)
		do
			for _, d in JS.nextItem, M.decoys, -1 do
				local f = d.f
				if f.vanish and f.vanish ~= 0 and f.vanish ~= "" then
					f:update(dt, M.IDLE)
					do
					f.vanish = (f.vanish or 0/0) - (dt or 0/0)
					local _t1 = f.vanish
						if (_t1 or 0/0) <= 0 then
							d.gone = true
						end
					end
					continue
				end
				f:update(dt, (if live and live ~= 0 and live ~= "" then M.decoyControl(nil, d, dt) else M.IDLE))
				-- a wisp of shadow off it now and then
				do
				d.wispT = (d.wispT or 0/0) - (dt or 0/0)
				local _t2 = d.wispT
					if (_t2 or 0/0) <= 0 then
						d.wispT = M.rand(nil, 0.15, 0.35)
						M.game.fx:wisp(JS.add(f.x, M.rand(nil, -4, 4)), (f.y or 0/0) - (M.rand(nil, 0, 20) or 0/0), f.owner)
					end
				end
			end
		end
		if M.decoys:some(function(_, d) return d.gone end) then
			local gone = G.Set.new(M.decoys:filter(function(_, d) return d.gone end):map(function(_, d) return d.f end))
			M.game.fighters = M.game.fighters:filter(function(_, f) return not gone:has(f) end)
			M.decoys = M.decoys:filter(function(_, d) return not (d.gone and d.gone ~= 0 and d.gone ~= "") end)
		end
	end

	M.loose = function(self, f, targets, point)
		-- straight up from the bow to the burst point (where the lasers came from)
		local h = JS.get(f, "bowHand", "get_bowHand")
		do
			local _t7 = M.game.arrows
			local _t2 = f
			local _t3 = h.x
			local _t4 = (h.y or 0/0) - 4
			local _t5 = JS.arr({length = 0})
			local _t6 = targets
			local _t1 = point and point.y
			_t7:push({
				kind = "sky",
				owner = _t2,
				x = _t3,
				y = _t4,
				vx = 0,
				vy = -720,
				t = 0,
				trail = _t5,
				targets = _t6,
				top = (if _t1 ~= nil then _t1 else (h.y or 0/0) - 70),
			})
		end
		M.game.fx:sparks(h.x, (h.y or 0/0) - 4, 8, 0, -1, "#9cff9c")
	end

	M.burstArrow = function(self, o)
		o.dead = true
		-- (ran into the ceiling: burst a step back, out in the open)
		while M.level:solidAt(o.x, o.y) and JS.len(o.trail) and JS.len(o.trail) ~= 0 and JS.len(o.trail) ~= "" do
			do
				local _t1 = o.trail:shift()
				o.x = _t1.x
				o.y = _t1.y
			end
		end
		M.game.arrows:push({kind = "ring", x = o.x, y = o.y, t = 0})
		M.game.fx:sparks(o.x, o.y, 16, 0, 0, "#b8ffc0")
		M.feathers(nil, o.x, o.y, 12)
		M.game.lights:flash(o.x, o.y, 90, "120, 255, 140", 0.2)
		local targets = (if JS.len(o.targets) and JS.len(o.targets) ~= 0 and JS.len(o.targets) ~= "" then o.targets else nil)
		local n = (if targets and targets ~= 0 and targets ~= "" then JS.len(targets) else 4)
		local f = o.owner
		do
			for i = 0, (n or 0/0) - 1e-9 do
				-- each one sets off roughly at its own, fanned a little, then turns after it
				local spread = (if (n or 0/0) > 1 then (i / ((n or 0/0) - 1) - 0.5) * 1.2 else 0)
				-- none locked: they come down round it instead, two either side, and go off where they land
				local point = (if targets and targets ~= 0 and targets ~= "" then nil else {x = JS.add((f.x or 0/0) + (if i < 2 then -1 else 1) * (if JS.truthy(math.fmod(i, 2)) then 110 else 50), M.rand(nil, -8, 8)), y = (f.y or 0/0) - 2})
				local goal = (if targets and targets ~= 0 and targets ~= "" then {x = targets[i].x, y = (targets[i].y or 0/0) - 14} else point)
				local a = math.atan2((goal.y or 0/0) - (o.y or 0/0), (goal.x or 0/0) - (o.x or 0/0)) + spread
				do
					local _t3 = M.game.arrows
					local _t2 = f
					local _t1 = targets and targets[i]
					_t3:push({
						kind = "seek",
						owner = _t2,
						target = (if _t1 ~= nil then _t1 else nil),
						point = point,
						x = o.x,
						y = o.y,
						vx = math.cos(a) * 240,
						vy = math.sin(a) * 240,
						t = 0,
						trail = JS.arr({length = 0}),
					})
				end
			end
		end
	end

	-- Feathers of light drifting down where it bursts.
	M.feathers = function(self, x, y, n)
		for i = 0, (n or 0/0) - 1e-9 do
			M.game.fx:add({
						x = JS.add(x, M.rand(nil, -6, 6)),
						y = JS.add(y, M.rand(nil, -4, 4)),
						vx = M.rand(nil, -70, 70),
						vy = M.rand(nil, -60, 0),
						life = M.rand(nil, 0.7, 1.3),
						color = M.pick(nil, JS.arr({[0] = "#7aff8a", "#c8ffc8", "#2ad05a", length = 3})),
						size = 2,
						grav = 50,
						drag = 2.2,
						glow = true,
						kind = "spark",
					})
		end
	end

	M.arrowBurst = function(self, o)
		o.dead = true
		M.game.arrows:push({kind = "ring", x = o.x, y = o.y, t = 0, small = true})
		M.game.fx:sparks(o.x, o.y, 12, 0, -1, "#9cff9c")
		M.game.fx:vfx("spikes", o.x, o.y, {r = 22, n = 7, pal = "mint", dur = 0.3})
		M.feathers(nil, o.x, (o.y or 0/0) - 2, 6)
		M.game.lights:flash(o.x, o.y, 60, "120, 255, 140", 0.12)
		do
			for _, v in JS.nextItem, M.game.fighters, -1 do
				if not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not M.game:foes(o.owner, v) then
					continue
				end
				local dx = (v.x or 0/0) - (o.x or 0/0)
				local d = JS.hypot(dx, (v.y or 0/0) - 12 - (o.y or 0/0))
				if d > 30 then
					continue
				end
				v.hitHow = "ARROW"
				do
					local _t2 = v
					local _t3 = o.owner
					local _t1 = math.sign(dx)
					_t2:hurt(38.5, _t3, (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1) * 150, -120)
				end
			end
		end
	end

	M.arrowHit = function(self, o, v)
		o.dead = true
		v.hitHow = "ARROW"
		local sp
		do
			local _t1 = JS.hypot((o.vx or 0/0), (o.vy or 0/0))
			sp = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		if JS.truthy(v:hurt(55, o.owner, (o.vx or 0/0) / sp * 120, -80)) then
			M.game.fx:blood(v.x, (v.y or 0/0) - 14, 6, (o.vx or 0/0) / sp, (o.vy or 0/0) / sp)
			M.game.fx:vfx("star", o.x, o.y, {r = 10, pal = "mint"})
			-- pinned: out of breath - no stamina at all (no running, no rolling) for ARROW_DRAIN s, then it refills as usual
			v.stamina = 0
			v.winded = true
			v.boostT = 0
			v.staminaRest = math.max((v.staminaRest or 0/0), 2)
		end
		M.game.fx:sparks(o.x, o.y, 10, -(o.vx or 0/0) / sp, -(o.vy or 0/0) / sp, "#9cff9c")
		M.feathers(nil, o.x, o.y, 5)
		M.game.arrows:push({kind = "ring", x = o.x, y = o.y, t = 0, small = true})
	end

	M.updateArrows = function(self, dt)
		for _, o in JS.nextItem, M.game.arrows, -1 do
			o.t = JS.add(o.t, dt)
			if o.kind == "ring" then
				if (o.t or 0/0) > 0.45 then
					o.dead = true
				end
				continue
			end
			o.trail:unshift({x = o.x, y = o.y})
			JS.setLength(o.trail, math.min((JS.len(o.trail) or 0/0), 14))
			if o.kind == "sky" then
				o.y = math.max((o.top or 0/0), ((o.y or 0/0) + (o.vy or 0/0) * (dt or 0/0) or 0/0))
				if (o.y or 0/0) <= (o.top or 0/0) or (o.t or 0/0) > 0.4 or M.level:solidAt(o.x, o.y) then
					M.burstArrow(nil, o)
				end
				continue
			end
			-- seeking: after a moment, turn toward the target (where it is now), at a limited rate
			local goal = (if JS.truthy(o.target and o.target.alive) and not (o.target.vanish and o.target.vanish ~= 0 and o.target.vanish ~= "") then {x = o.target.x, y = (o.target.y or 0/0) - 14} else (if o.point ~= nil then o.point else nil))
			local a = math.atan2((o.vy or 0/0), (o.vx or 0/0))
			local sp = JS.hypot((o.vx or 0/0), (o.vy or 0/0))
			if goal and goal ~= 0 and goal ~= "" and (o.t or 0/0) > 0.06 then
				local want = math.atan2((goal.y or 0/0) - (o.y or 0/0), (goal.x or 0/0) - (o.x or 0/0))
				local diff = M.wrap(nil, want - a)
				a = a + math.sign((diff or 0/0)) * math.min(math.abs((diff or 0/0)), 6 * (dt or 0/0))
			end
			sp = math.min(560, sp + 1500 * (dt or 0/0))
			o.vx = math.cos(a) * sp
			o.vy = math.sin(a) * sp
			-- in small steps: walls stop it, the first foe it meets takes it
			local n = math.ceil(sp * (dt or 0/0) / 3)
			do
				local i = 0
				while i < n and not (o.dead and o.dead ~= 0 and o.dead ~= "") do
					do
						o.x = (o.x or 0/0) + (o.vx or 0/0) * (dt or 0/0) / n
						o.y = (o.y or 0/0) + (o.vy or 0/0) * (dt or 0/0) / n
						if o.point and o.point ~= 0 and o.point ~= "" and not (o.target and o.target ~= 0 and o.target ~= "") and ((o.y or 0/0) >= (o.point.y or 0/0) or M.level:solidAt(o.x, o.y)) then
							M.arrowBurst(nil, o)
							break
						end
						if M.level:solidAt(o.x, o.y) then
							o.dead = true
							M.game.fx:sparks(o.x, o.y, 6, -(o.vx or 0/0) / sp, -(o.vy or 0/0) / sp, "#9cff9c")
							break
						end
						local v = M.game.fighters:find(function(_, q)
									local _t1 = q ~= o.owner and q.alive
									return (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (q.vanish and q.vanish ~= 0 and q.vanish ~= "") else _t1)) and M.game:foes(o.owner, q)) and q:hitPart(o.x, o.y)
								end)
						if v and v ~= 0 and v ~= "" then
							M.arrowHit(nil, o, v)
						end
					end
					i = i + 1
				end
			end
			if (o.t or 0/0) > 2.5 or (o.y or 0/0) > M.PH + 40 then
				o.dead = true
			end
		end
		M.game.arrows = M.game.arrows:filter(function(_, o) return not (o.dead and o.dead ~= 0 and o.dead ~= "") end)
	end

	-- After the lighting: the arrows of light, and the rings where they burst and hit (see archery.js).
	M.drawArrows = function(self, ctx)
		for _, o in JS.nextItem, M.game.arrows, -1 do
			if o.kind == "ring" then
				M_arena_archery.drawArrowRing(nil, ctx, o, math.min(1, (o.t or 0/0) / 0.45))
			else
				M_arena_archery.drawArrow(nil, ctx, o, M.game.time)
			end
		end
		ctx.globalAlpha = 1
	end

	M.updateVoids = function(self, dt)
		for _, o in JS.nextItem, M.game.voids, -1 do
			o.t = JS.add(o.t, dt)
			if (o.done or 0/0) >= 0 then
				o.done = JS.add(o.done, dt)
				continue
			end
			local ux = math.cos((o.a or 0/0))
			local uy = math.sin((o.a or 0/0))
			o.sp = math.min(760, ((o.sp or 0/0) + 3000 * (dt or 0/0) or 0/0))
			local step = (o.sp or 0/0) * (dt or 0/0)
			o.x = (o.x or 0/0) + ux * step
			o.y = (o.y or 0/0) + uy * step
			o.dist = (o.dist or 0/0) + step
			for _, v in JS.nextItem, M.game.fighters, -1 do
				if v == o.owner or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or JS.truthy(o.hit:has(v)) or not M.game:foes(o.owner, v) then
					continue
				end
				if JS.hypot((v.x or 0/0) - (o.x or 0/0), (v.y or 0/0) - 14 - (o.y or 0/0)) > 25 then
					continue
				end
				o.hit:add(v)
				v.hitHow = "MURASAKI"
				if JS.truthy(v:hurt(150, o.owner, ux * 320, (-160) + uy * 120)) then
					M.game.fx:blood(v.x, (v.y or 0/0) - 14, 14, ux, uy)
				end
				M.game.fx:sparks(v.x, (v.y or 0/0) - 14, 12, ux, uy, "#d8a0ff")
				M.game.fx:vfx("spikes", v.x, (v.y or 0/0) - 14, {r = 30, n = 7, pal = "void", a = o.a, spread = 2.2})
				M.game.fx:vfx("star", v.x, (v.y or 0/0) - 14, {r = 14, pal = "void"})
			end
			for _, p in JS.nextItem, M.game.props, -1 do
				if not (p.dead and p.dead ~= 0 and p.dead ~= "") and JS.hypot((p.x or 0/0) - (o.x or 0/0), (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - (o.y or 0/0)) < 16 + (p.w or 0/0) / 2 then
					M.game:damageProp(p, 999, o.owner, ux * 200, -80)
				end
			end
			if math.random() < 0.6 then
				M.game.fx:motes((o.x or 0/0) - ux * 6, (o.y or 0/0) - uy * 6, 1, JS.arr({[0] = "#b060ff", "#e0b0ff", "#ffffff", length = 3}))
			end
			if o.owner == M.player or JS.hypot((M.player.x or 0/0) - (o.x or 0/0), (M.player.y or 0/0) - (o.y or 0/0)) < 160 then
				M.renderer:kick((math.random() - 0.5) * 2, (math.random() - 0.5) * 2)
			end
			if (o.dist or 0/0) > 600 or (o.x or 0/0) < (-40) or (o.x or 0/0) > M.PW + 40 or (o.y or 0/0) < (-40) or (o.y or 0/0) > M.PH + 40 then
				o.done = 0
				M.game.fx:sparks(o.x, o.y, 18, ux, uy, "#d8a0ff")
				M.game.fx:motes(o.x, (o.y or 0/0) + 14, 14, JS.arr({[0] = "#b060ff", "#e0b0ff", "#7a3ad0", length = 3}))
				M.game.fx:vfx("blast", o.x, o.y, {r = 20, pal = "void", dur = 0.9})
				M.game.fx:vfx("ring", o.x, o.y, {r = 40, pal = "void", w = 5})
				M.game.fx:vfx("glitter", o.x, o.y, {r = 34, n = 8, pal = "void", size = 6})
				M.game.lights:flash(o.x, o.y, 70, "170, 70, 255", 0.2)
			end
		end
		M.game.voids = M.game.voids:filter(function(_, o) return (o.done or 0/0) < 0.7 end)
	end

	-- After the lighting: the beam back along its path (a wide soft purple, a
	-- brighter band, a white core, all fading as it ends), the orb and its lightning.
	M.voidBeam = function(self, ctx, x0, y0, x1, y1, fade)
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		local l = JS.hypot((x1 or 0/0) - (x0 or 0/0), (y1 or 0/0) - (y0 or 0/0))
		ctx:translate(x0, y0)
		ctx:rotate(math.atan2((y1 or 0/0) - (y0 or 0/0), (x1 or 0/0) - (x0 or 0/0)))
		ctx.globalAlpha = (ctx.globalAlpha or 0/0) * (fade or 0/0)
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 30, "rgba(150, 50, 255, 0.14)", length = 2}), JS.arr({[0] = 16, "rgba(190, 110, 255, 0.28)", length = 2}), JS.arr({[0] = 7, "rgba(230, 180, 255, 0.5)", length = 2}), (JS.arr({[0] = 2.5, "rgba(255, 255, 255, 0.8)", length = 2})), length = 4}), -1 do
			local w, col = _v[0], _v[1]
			local gr = ctx:createLinearGradient(0, 0, l, 0)
			gr:addColorStop(0, JS.str(JS.S.slice(col, 0, JS.S.lastIndexOf(col, ","))) .. ", 0)")
			gr:addColorStop(0.35, col)
			gr:addColorStop(1, col)
			ctx.fillStyle = gr
			ctx:fillRect(0, -(w or 0/0) / 2, l + 1, w)
		end
		ctx:restore()
	end

	M.drawVoids = function(self, ctx)
		do
			for _, o in JS.nextItem, M.game.voids, -1 do
				local fade = (if (o.done or 0/0) < 0 then 1 else 1 - (o.done or 0/0) / 0.7)
				M.voidBeam(nil, ctx, o.x0, o.y0, o.x, o.y, fade)
				M_arena_void.drawVoidGlitter(nil, ctx, o, M.game.time, fade)
				if (o.done or 0/0) < 0 then
					do
						local _t2 = ctx
						local _t3 = ctx
						local _t4 = o.x
						local _t5 = o.y
						local _t6 = M.game.time
						if o.seed == nil then
							o.seed = math.random() * 9
						end
						local _t1 = o.seed
						if o.pix == nil then
							o.pix = {}
						end
						local _t7 = o.pix
						M_arena_void.drawVoidHole(nil, _t2, _t3, _t4, _t5, 16, _t6, _t1, _t7)
					end
					M_arena_void.drawBolts(nil, ctx, o.x, o.y, 16, 8, M.game.time, 30)
				elseif (o.done or 0/0) < 0.25 then
					-- gone out: the orb collapsing
					do
						local _t2 = ctx
						local _t3 = ctx
						local _t4 = o.x
						local _t5 = o.y
						local _t6 = 16 * (1 - (o.done or 0/0) / 0.25)
						local _t7 = M.game.time
						local _t8 = (if o.seed ~= nil then o.seed else 0)
						if o.pix == nil then
							o.pix = {}
						end
						local _t1 = o.pix
						M_arena_void.drawVoidHole(nil, _t2, _t3, _t4, _t5, _t6, _t7, _t8, _t1)
					end
					M_arena_void.drawBolts(nil, ctx, o.x, o.y, 3, 3, M.game.time, 16)
				end
			end
		end
	end

	M.flameFist = function(self, f, x, y, a, v)
		local fx = M.game.fx
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		M.game.bursts:push({kind = "fireburst", x = x, y = y, t = 0, seed = math.random() * 100})
		for _, o in JS.nextItem, M.game.fighters, -1 do
			if o == f or o == v or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not M.game:foes(f, o) then
				continue
			end
			local dx = (o.x or 0/0) - (x or 0/0)
			local dy = (o.y or 0/0) - 14 - (y or 0/0)
			local d = JS.hypot(dx, dy)
			if d > 72 or not M.game:los(x, y, o.x, (o.y or 0/0) - 14) then
				continue
			end
			local k = 1 - d / 72
			local n = (if d and d ~= 0 and d == d then d else 1)
			o.hitHow = "FLAME FIST"
			o.blast = true
			o:hurt(45 * (0.4 + 0.6 * k), f, dx / n * 440 * k, (-220) * k)
			o.blast = false
		end
		for _, p in JS.nextItem, M.game.props, -1 do
			if p.dead and p.dead ~= 0 and p.dead ~= "" then
				continue
			end
			local d = JS.hypot((p.x or 0/0) - (x or 0/0), (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - (y or 0/0))
			if d < 72 + (p.w or 0/0) / 2 then
				M.game:damageProp(p, (if p.explosive and p.explosive ~= 0 and p.explosive ~= "" then 999 else 120), f, ux * 260, -120)
			end
		end
		fx:fire(x, y, 10)
		fx:smoke(x, y, 10, true)
		fx:sparks(x, y, 22, ux, uy, "#ffd27a")
		fx:sparks(x, y, 12, -ux, -uy, "#ff7a2a")
		fx:vfx("blast", x, y, {r = 22, pal = "fire", smoke = true, dur = 1})
		fx:vfx("spikes", x, y, {r = 34, n = 7, pal = "fire", a = a, spread = 1.6, dur = 0.3})
		fx:vfx("ring", x, y, {r = 64.8, pal = "fire", w = 5, sq = 0.7})
		if not (v and v ~= 0 and v ~= "") then
			fx:scorch(x, y, 16)
		end
		M.game.lights:flash(x, y, 170, "255, 140, 60", 0.35)
		if f == M.player or JS.hypot((M.player.x or 0/0) - (x or 0/0), (M.player.y or 0/0) - (y or 0/0)) < 200 then
			M.renderer:kick(ux * 6, uy * 6 - 2)
		end
	end

	M.updateFists = function(self, dt)
		for _, o in JS.nextItem, M.game.fists, -1 do
			o.t = JS.add(o.t, dt)
		end
		M.game.fists = M.game.fists:filter(function(_, o) return (o.t or 0/0) < 0.6 end)
	end

	-- after the lighting
	M.drawFists = function(self, ctx)
		for _, o in JS.nextItem, M.game.fists, -1 do
			M_arena_flame.drawBlast(nil, ctx, o.x, o.y, (o.t or 0/0) / 0.6, M.game.time, o.seed, o.ax, o.ay)
		end
	end

	M.updateGalaxies = function(self, dt)
		do
			for _, o in JS.nextItem, M.game.galaxies, -1 do
				o.t = JS.add(o.t, dt)
				if (o.t or 0/0) < 1.5 then
					local grow = math.min(1, (o.t or 0/0) / 0.44999999999999996)
					do
						for _, v in JS.nextItem, M.game.fighters, -1 do
							if not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not M.game:foes(o.owner, v) or JS.truthy(v.adaptedTo and v.adaptedTo(v, "skill:galaxy")) then
								continue
							end
							local dx = (o.x or 0/0) - (v.x or 0/0)
							local dy = (o.y or 0/0) - ((v.y or 0/0) - 14)
							local d
							do
								local _t1 = JS.hypot(dx, dy)
								d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
							end
							if d > 110 then
								continue
							end
							local k = 1 - d / 110
							local pull = 2000 * (0.35 + 0.65 * k) * grow * (dt or 0/0)
							v.vx = (v.vx or 0/0) + dx / d * pull
							v.vy = (v.vy or 0/0) + (dy / d * pull - 720 * k * grow * (dt or 0/0))
							if v.onLadder and v.onLadder ~= 0 and v.onLadder ~= "" and k > 0.3 then
								v.onLadder = false
							end
							local sp = JS.hypot((v.vx or 0/0), (v.vy or 0/0))
							if sp > 280 then
								v.vx = (v.vx or 0/0) * (280 / sp)
								v.vy = (v.vy or 0/0) * (280 / sp)
							end
							if d < 30 then
								-- in it: burning, a few HP at a time
								local b
								do
									local _t1 = o.burn:get(v)
									b = ((if _t1 ~= nil then _t1 else 0) or 0/0) + 16 * (dt or 0/0)
								end
								if (b or 0/0) >= 6 then
									v.hitHow = "GALAXY"
									v:hurt(6, o.owner, 0, 0)
									o.burn:set(v, (b or 0/0) - 6)
								else
									o.burn:set(v, b)
								end
							end
						end
					end
					-- the loose things: dragged in the same way (heavy crates less - see Prop.push), and slowed right
					-- at its heart so they hang there turning in it rather than shooting through
					local drag = function(_, cx, cy, grav, push, slow)
							local dx = (o.x or 0/0) - (cx or 0/0)
							local dy = (o.y or 0/0) - (cy or 0/0)
							local d
							do
								local _t1 = JS.hypot(dx, dy)
								d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
							end
							if d > 110 then
								return
							end
							local k = 1 - d / 110
							local pull = 2000 * (0.35 + 0.65 * k) * grow * (dt or 0/0)
							push(nil, dx / d * pull, dy / d * pull - (grav or 0/0) * k * grow * (dt or 0/0))
							if d < 24 then
								slow(nil, math.exp((-6) * (dt or 0/0)))
							end
						end
					local cap = function(_, b)
							local sp = JS.hypot((b.vx or 0/0), (b.vy or 0/0))
							if sp > 260 then
								b.vx = (b.vx or 0/0) * (260 / sp)
								b.vy = (b.vy or 0/0) * (260 / sp)
							end
						end
					for _, p in JS.nextItem, M.game.props, -1 do
						if not (p.dead and p.dead ~= 0 and p.dead ~= "") then
							drag(nil, p.x, (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2, 900, function(_, vx, vy)
										p:push(vx, vy)
										cap(nil, p)
									end, function(_, s)
										p.vx = (p.vx or 0/0) * (s or 0/0)
										p.vy = (p.vy or 0/0) * (s or 0/0)
									end)
						end
					end
					for _, b in JS.nextItem, JS.concat(M.game.pickups:filter(function(_, p) return p.ready end), M.game.grenades, M.game.thrown), -1 do
						drag(nil, b.x, (b.y or 0/0) - 3, 800, function(_, vx, vy)
									b.vx = JS.add(b.vx, vx)
									b.vy = JS.add(b.vy, vy)
									cap(nil, b)
								end, function(_, s)
									b.vx = (b.vx or 0/0) * (s or 0/0)
									b.vy = (b.vy or 0/0) * (s or 0/0)
								end)
					end
					if JS.hypot((M.player.x or 0/0) - (o.x or 0/0), (M.player.y or 0/0) - (o.y or 0/0)) < 200 then
						M.renderer:kick((math.random() - 0.5) * 1.2, (math.random() - 0.5) * 1.2)
					end
				elseif not (o.boomed and o.boomed ~= 0 and o.boomed ~= "") then
					o.boomed = true
					M.game.fx:vfx("blast", o.x, o.y, {r = 36, pal = "void", dur = 1.2})
					M.game.fx:vfx("ring", o.x, o.y, {r = 93.60000000000001, pal = "volt", w = 8, dur = 0.5})
					M.game.fx:vfx("ring", o.x, o.y, {r = 64.8, pal = "void", w = 4, dur = 0.6, delay = 0.08})
					M.game.fx:vfx("glitter", o.x, o.y, {r = 72, n = 14, pal = "volt", size = 7, dur = 0.6})
					-- Which way the blast throws something at (dx, dy) from its heart: straight
					-- out - but anything it had dragged right into its heart (which is
					-- everything, by now) goes off up and away to one side or the other at
					-- random; nothing goes straight up, and nothing down into the floor:
					-- always a good shove sideways, and up.
					local scatter = function(_, dx, dy, d)
							local ux = (dx or 0/0) / ((if d and d ~= 0 and d ~= "" and d == d then d else 1) or 0/0)
							local uy = (dy or 0/0) / ((if d and d ~= 0 and d ~= "" and d == d then d else 1) or 0/0)
							if (d or 0/0) < 24 then
								local a = (-1.5707963267948966) + (if math.random() < 0.5 then -1 else 1) * (0.45 + math.random() * 1)
								ux = math.cos(a)
								uy = math.sin(a)
							end
							if math.abs(ux) < 0.6 then
								do
									local _t1 = math.sign(ux)
									ux = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else (if math.random() < 0.5 then -1 else 1)) * (0.6 + math.random() * 0.3)
								end
								uy = math.sqrt(1 - ux * ux)
							end
							return {ux = ux, uy = -math.abs(uy)}
						end
					do
						for _, v in JS.nextItem, M.game.fighters, -1 do
							if not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not M.game:foes(o.owner, v) then
								continue
							end
							local dx = (v.x or 0/0) - (o.x or 0/0)
							local dy = (v.y or 0/0) - 14 - (o.y or 0/0)
							local d = JS.hypot(dx, dy)
							if d > 72 then
								continue
							end
							local k = 1 - d / 72
							local ux, uy
							do
								local _t1 = scatter(nil, dx, dy, d)
								ux = _t1.ux
								uy = _t1.uy
							end
							local sp = 380 + 220 * k
							v.hitHow = "GALAXY"
							v.blast = true
							v:hurt(150 * (0.45 + 0.55 * k), o.owner, (ux or 0/0) * sp, (uy or 0/0) * sp * 0.6 - 180)
							v.blast = false
						end
					end
					do
						for _, p in JS.nextItem, M.game.props, -1 do
							if p.dead and p.dead ~= 0 and p.dead ~= "" then
								continue
							end
							local dx = (p.x or 0/0) - (o.x or 0/0)
							local dy = (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - (o.y or 0/0)
							local d = JS.hypot(dx, dy)
							if d > 72 then
								continue
							end
							local ux, uy
							do
								local _t1 = scatter(nil, dx, dy, d)
								ux = _t1.ux
								uy = _t1.uy
							end
							M.game:damageProp(p, 999, o.owner, (ux or 0/0) * 300, (uy or 0/0) * 200 - 140)
						end
					end
					-- the loose things in it, thrown out every which way
					do
						for _, b in JS.nextItem, JS.concat(M.game.pickups:filter(function(_, p) return p.ready end), M.game.grenades, M.game.thrown), -1 do
							local dx = (b.x or 0/0) - (o.x or 0/0)
							local dy = (b.y or 0/0) - 3 - (o.y or 0/0)
							local d = JS.hypot(dx, dy)
							if d > 72 then
								continue
							end
							local ux, uy
							do
								local _t1 = scatter(nil, dx, dy, d)
								ux = _t1.ux
								uy = _t1.uy
							end
							local sp = 240 + 160 * (1 - d / 72)
							b.vx = (ux or 0/0) * sp
							b.vy = (uy or 0/0) * sp - 120
							if b.vrot ~= nil then
								b.vrot = math.sign((b.vx or 0/0)) * (10 + math.random() * 14)
							end
						end
					end
					M.game.fx:sparks(o.x, o.y, 24, 0, 0, "#7af0ff")
					M.game.fx:sparks(o.x, o.y, 18, 0, 0, "#b67aff")
					M.game.fx:sparks(o.x, o.y, 10, 0, 0, "#ffffff")
					M.game.lights:flash(o.x, o.y, 220, "150, 120, 255", 0.45)
					if JS.hypot((M.player.x or 0/0) - (o.x or 0/0), (M.player.y or 0/0) - (o.y or 0/0)) < 260 then
						M.renderer:kick((math.random() - 0.5) * 10, -6)
					end
				end
			end
		end
		M.game.galaxies = M.game.galaxies:filter(function(_, o) return (o.t or 0/0) < 2.2 end)
	end

	M.drawGalaxies = function(self, ctx)
		local casting = M.game.fighters:filter(function(_, f) return (if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then f.gal else f.alive) end)
		local calling = M.game.fighters:filter(function(_, f) return (if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then f.summon else f.alive) end)
		if not (M.game.galaxies.length and M.game.galaxies.length ~= 0 and M.game.galaxies.length == M.game.galaxies.length) and not (casting.length and casting.length ~= 0 and casting.length == casting.length) and not (calling.length and calling.length ~= 0 and calling.length == calling.length) and not (M.game.swordSets.length and M.game.swordSets.length ~= 0 and M.game.swordSets.length == M.game.swordSets.length) then
			return
		end
		G.hostPhase(nil, "back")
		local g = ctx
		for _, o in JS.nextItem, M.game.galaxies, -1 do
			if (o.t or 0/0) < 1.5 then
				M_arena_galaxy.drawHole(nil, g, ctx, o.x, o.y, 24, (o.t or 0/0) / 1.5, M.game.time, o.seed)
			else
				M_arena_galaxy.drawBoom(nil, g, ctx, o.x, o.y, 24, ((o.t or 0/0) - 1.5) / 0.7, M.game.time, o.seed)
			end
		end
		for _, f in JS.nextItem, calling, -1 do
			M_arena_swords.drawSwordCircle(nil, g, ctx, f.x, (f.y or 0/0) - 17, (f.summon.t or 0/0) / (M_arena_fighter.SKILL_TIME.demon or 0/0), M.game.time)
		end
		M.drawSwordsHanging(nil, g, ctx)
		G.hostPhase(nil, "glow")
		for _, o in JS.nextItem, M.game.galaxies, -1 do
			if (o.t or 0/0) < 1.5 then
				M_arena_galaxy.drawHoleShine(nil, ctx, o.x, o.y, 24, (o.t or 0/0) / 1.5, M.game.time, o.seed)
			end
		end
		for _, f in JS.nextItem, casting, -1 do
			M_arena_galaxy.drawCircle(nil, ctx, ctx, f.gal.x, f.gal.y, 20, (f.gal.t or 0/0) / (M_arena_fighter.SKILL_TIME.galaxy or 0/0), M.game.time)
		end
		for _, o in JS.nextItem, M.game.galaxies, -1 do
			if (o.t or 0/0) < 0.5 then
				M_arena_galaxy.drawCircle(nil, ctx, ctx, o.x, o.y, 20, 1, M.game.time, 1 - (o.t or 0/0) / 0.5)
			end
		end
	end

	M.summonSwords = function(self, f, seed, n)
		if n == nil then
			n = 5
		end
		local swords = M.SWORD_PLACES[n]:map(function(_, i) return JS.arr({[0] = M.SWORD_REST[i], i, length = 2}) end):map(function(_, _p1)
				local r, i = _p1[0], _p1[1]
				return {
					i = i,
					state = "rest",
					ang = (-1.5707963267948966) + (r.a or 0/0),
					_a = (-1.5707963267948966) + (r.a or 0/0),
					x = f.x,
					y = f.y,
					vx = 0,
					vy = 0,
					dist = 0,
					aimT = 0,
					target = nil,
				}
			end)
		M.game.swordSets:push({
				owner = f,
				x = f.x,
				y = (f.y or 0/0) - 17,
				t = 0,
				life = 12,
				seed = seed,
				cd = 0.75,
				lock = nil,
				total = n,
				swords = swords,
			})
		M.game.fx:sparks(f.x, (f.y or 0/0) - 17, 26, 0, -1, "#8fe0ff")
		M.game.fx:motes(f.x, (f.y or 0/0) - 17, 16, JS.arr({[0] = "#ffffff", "#8fe0ff", "#43a6ff", length = 3}))
		M.game.lights:flash(f.x, (f.y or 0/0) - 17, 130, "120, 200, 255", 0.3)
	end

	-- where a sword hangs: from its summoner as they stand, bobbing a little
	M.swordRest = function(self, d, s)
		local o = d.owner
		local r = M.SWORD_REST[s.i]
		local _t1 = o and o.x
		local _t3 = ((if _t1 ~= nil then _t1 else d.x) or 0/0) + (r.x or 0/0)
		local _t2 = o and o.y
		return {x = _t3, y = (((if _t2 ~= nil then _t2 else (d.y or 0/0) + 17) or 0/0) + (r.y or 0/0) or 0/0) + math.sin((M.game.time or 0/0) * 2.2 + (s.i or 0/0) * 1.3) * 1.2, a = (-1.5707963267948966) + (r.a or 0/0)}
	end

	-- ... and drawing back to go
	M.swordDrawn = function(self, d, s)
		local p = M.swordRest(nil, d, s)
		local k = (if s.state == "aim" then math.min(1, (s.aimT or 0/0) / 0.16) else 0)
		return {x = (p.x or 0/0) - math.cos((s.ang or 0/0)) * 5 * k, y = (p.y or 0/0) - math.sin((s.ang or 0/0)) * 5 * k}
	end

	M.swordGone = function(self, s)
		s.state = "done"
		M.game.fx:motes(s.x, s.y, 8, JS.arr({[0] = "#ffffff", "#8fe0ff", "#43a6ff", length = 3}))
	end

	M.updateSwords = function(self, dt)
		do
			for _, d in JS.nextItem, M.game.swordSets, -1 do
				local o = d.owner
				d.t = JS.add(d.t, dt)
				d.x = o.x
				d.y = (o.y or 0/0) - 17
				d.life = (d.life or 0/0) - (dt or 0/0)
				local over = (d.life or 0/0) <= 0 or not (o.alive and o.alive ~= 0 and o.alive ~= "")
				-- the nearest foe that can be seen within reach
				local tgt = nil
				local best = 230
				if not over then
					for _, v in JS.nextItem, M.game.fighters, -1 do
						if not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not M.game:foes(o, v) or JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed")) then
							continue
						end
						local dd = JS.hypot((v.x or 0/0) - (d.x or 0/0), (v.y or 0/0) - 14 - (d.y or 0/0))
						if dd < best and M.game:los(d.x, d.y, v.x, (v.y or 0/0) - 14) then
							best = dd
							tgt = v
						end
					end
				end
				-- (someone new in sight: a moment to see them all turn on them)
				if tgt and tgt ~= 0 and tgt ~= "" and tgt ~= d.lock then
					d.cd = math.max((d.cd or 0/0), 0.22)
				end
				d.lock = tgt
				d.cd = (d.cd or 0/0) - (dt or 0/0)
				if tgt and tgt ~= 0 and tgt ~= "" and (d.cd or 0/0) <= 0 then
					local s = d.swords:filter(function(_, q) return q.state == "rest" end):sort(function(_, a, b)
							return JS.hypot((M.swordRest(nil, d, a).x or 0/0) - (tgt.x or 0/0), (M.swordRest(nil, d, a).y or 0/0) - (tgt.y or 0/0)) - JS.hypot((M.swordRest(nil, d, b).x or 0/0) - (tgt.x or 0/0), (M.swordRest(nil, d, b).y or 0/0) - (tgt.y or 0/0))
						end)[0]
					if s and s ~= 0 and s ~= "" then
						s.state = "aim"
						s.aimT = 0
						s.target = tgt
						d.cd = 0.35
					end
				end
				do
					for _, s in JS.of(d.swords) do
						if s.state == "rest" or s.state == "aim" then
							local p = M.swordRest(nil, d, s)
							local v = (if s.state == "aim" then s.target else tgt)
							if over then
								s.x = p.x
								s.y = p.y
								M.swordGone(nil, s)
								continue
							end
							if s.state == "aim" and not JS.truthy(v and v.alive) then
								s.state = "rest"
								continue
							end
							local want = (if v and v ~= 0 and v ~= "" then math.atan2((v.y or 0/0) - 14 - (p.y or 0/0), (v.x or 0/0) - (p.x or 0/0)) else p.a)
							s._a = M.turnTo(nil, (if s._a ~= nil then s._a else s.ang), want, 14 * (dt or 0/0))
							s.ang = math.floor((s._a or 0/0) / 0.05 + 0.5) * 0.05
							do
							local _t2 = s.state == "aim"
							if _t2 then
								s.aimT = JS.add(s.aimT, dt)
								local _t1 = s.aimT
								_t2 = (_t1 or 0/0) >= 0.16
							end
								if _t2 then
									local from = M.swordDrawn(nil, d, s)
									s.state = "out"
									s.x = from.x
									s.y = from.y
									s._a = want
									s.ang = want
									s.dist = 0
									M.game.fx:sparks(s.x, s.y, 6, math.cos((want or 0/0)), math.sin((want or 0/0)), "#d6f6ff")
								end
							end
							continue
						end
						-- in flight, a few short steps at a time: steering after them, into whoever's in the way, stopped by a wall
						local v = s.target
						local n = 3
						if JS.truthy(v and v.alive) and not (v.vanish and v.vanish ~= 0 and v.vanish ~= "") then
							s._a = M.turnTo(nil, (if s._a ~= nil then s._a else s.ang), math.atan2((v.y or 0/0) - 14 - (s.y or 0/0), (v.x or 0/0) - (s.x or 0/0)), 6 * (dt or 0/0))
						end
						s.ang = (if s._a ~= nil then s._a else s.ang)
						local ux = math.cos((s.ang or 0/0))
						local uy = math.sin((s.ang or 0/0))
						s.vx = ux * 580
						s.vy = uy * 580
						do
							local i = 0
							while i < n and s.state == "out" do
								do
									s.x = (s.x or 0/0) + (s.vx or 0/0) * (dt or 0/0) / n
									s.y = (s.y or 0/0) + (s.vy or 0/0) * (dt or 0/0) / n
									s.dist = (s.dist or 0/0) + 580 * (dt or 0/0) / n
									local tipX = (s.x or 0/0) + ux * 12
									local tipY = (s.y or 0/0) + uy * 12
									if M.level:solidAt(tipX, tipY) then
										M.game.punches:push({x = tipX, y = tipY, ax = ux, ay = uy, t = 0, seed = math.random() * 100})
										M.game.fx:sparks(tipX, tipY, 8, -ux, -uy, "#8fe0ff")
										s.state = "done"
										break
									end
									local h = M.game.fighters:find(function(_, q)
											local _t1 = ((if q.alive and q.alive ~= 0 and q.alive ~= "" and q.alive == q.alive then not (q.vanish and q.vanish ~= 0 and q.vanish ~= "") else q.alive)) and (not JS.truthy(JS.get(q, "hidden", "get_hidden")) or JS.get(q, "glimpsed", "get_glimpsed"))
											local _t3 = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then M.game:foes(o, q) else _t1)
											local _t4 = _t3
											if _t3 then
												local _t2 = q:hitPart(tipX, tipY)
												_t4 = (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then _t2 else JS.hypot((q.x or 0/0) - (tipX or 0/0), (q.y or 0/0) - 14 - (tipY or 0/0)) < 9)
											end
											return _t4
										end)
									if h and h ~= 0 and h ~= "" then
										h.hitHow = "FLYING SWORDS"
										h:hurt(32, o, ux * 260, (-110) + uy * 60)
										M.game.punches:push({x = tipX, y = tipY, ax = ux, ay = uy, t = 0, seed = math.random() * 100})
										M.game.fx:sparks(tipX, tipY, 10, ux, uy, "#d6f6ff")
										M.game.fx:vfx("star", tipX, tipY, {r = 12, pal = "volt"})
										M.game.fx:vfx("spikes", tipX, tipY, {r = 20, n = 5, pal = "volt", a = math.atan2(uy, ux), spread = 1.4, dur = 0.25})
										M.game.lights:flash(tipX, tipY, 70, "120, 200, 255", 0.15)
										if JS.hypot((M.player.x or 0/0) - (tipX or 0/0), (M.player.y or 0/0) - (tipY or 0/0)) < 180 then
											M.renderer:kick(ux * 5, uy * 4)
										end
										s.state = "done"
									end
								end
								i = i + 1
							end
						end
						if s.state == "out" and (s.dist or 0/0) > 320 then
							M.swordGone(nil, s)
						end
					end
				end
				d.swords = d.swords:filter(function(_, q) return q.state ~= "done" end)
				-- the last of them gone: now the wait starts
				if not (JS.len(d.swords) and JS.len(d.swords) ~= 0 and JS.len(d.swords) ~= "") then
					d.over = true
					o.swordsOut = false
					if o.alive and o.alive ~= 0 and o.alive ~= "" then
						o.skillCD = M_arena_fighter.SKILL_CD.demon
					end
				end
			end
		end
		M.game.swordSets = M.game.swordSets:filter(function(_, d) return not (d.over and d.over ~= 0 and d.over ~= "") end)
		for _, p in JS.nextItem, M.game.punches, -1 do
			p.t = JS.add(p.t, dt)
		end
		M.game.punches = M.game.punches:filter(function(_, p) return (p.t or 0/0) < 0.45 end)
	end

	-- On the layer behind the fighters: the circle fading as they come out, and the swords hanging there - coming out
	-- of the heart of it one after the other, and drawing back to go.
	M.drawSwordsHanging = function(self, g, gl)
		for _, d in JS.nextItem, M.game.swordSets, -1 do
			local o = d.owner
			if not (o and o ~= 0 and o ~= "") then
				continue
			end
			if (d.t or 0/0) < 0.6 then
				M_arena_swords.drawSwordCircle(nil, g, gl, o.x, (o.y or 0/0) - 17, 1, M.game.time, 1 - (d.t or 0/0) / 0.6)
			end
			for _, s in JS.of(d.swords) do
				if s.state ~= "rest" and s.state ~= "aim" then
					continue
				end
				local p = M.swordDrawn(nil, d, s)
				local k = math.max(0, math.min(1, ((d.t or 0/0) - (s.i or 0/0) * 0.08) / 0.32))
				local e = 1 - (1 - k) ^ 3
				local x = (o.x or 0/0) + ((p.x or 0/0) - (o.x or 0/0)) * e
				local y = (o.y or 0/0) - 17 + ((p.y or 0/0) - ((o.y or 0/0) - 17)) * e
				M_arena_swords.drawSword(nil, g, gl, x, y, s.ang, M.game.time, JS.add(d.seed, s.i), (if k < 1 then {scale = 0.45 + 0.55 * e, alpha = math.min(1, k * 2), hot = 1 - k} else {hot = (if s.state == "aim" then 0.8 else 0)}))
			end
		end
	end

	M.summonBats = function(self, f)
		for i = 0, 15 do
			local a = i / 16 * 3.141592653589793 * 2 + (M.rand(nil, -0.12, 0.12) or 0/0)
			local sp = 215 * (M.rand(nil, 0.85, 1.15) or 0/0)
			M.game.bats:push({
						owner = f,
						x = (f.x or 0/0) + math.cos((a or 0/0)) * 6,
						y = (f.y or 0/0) - 16 + math.sin((a or 0/0)) * 6,
						a = a,
						sp = sp,
						vx = math.cos((a or 0/0)) * sp,
						vy = math.sin((a or 0/0)) * sp,
						t = -i * 0.008,
						seed = math.random() * 100,
					})
		end
		M.game.fx:sparks(f.x, (f.y or 0/0) - 16, 18, 0, -1, "#ff4a5a")
		M.game.fx:vfx("ring", f.x, (f.y or 0/0) - 16, {r = 60, pal = "blood", w = 6})
		M.game.fx:vfx("spikes", f.x, (f.y or 0/0) - 16, {r = 34, n = 9, pal = "blood", dur = 0.35})
		M.game.lights:flash(f.x, (f.y or 0/0) - 16, 120, "255, 50, 70", 0.25)
	end

	M.updateBats = function(self, dt)
		do
			for _, b in JS.nextItem, M.game.bats, -1 do
				do
				b.t = JS.add(b.t, dt)
				local _t1 = b.t
					if (_t1 or 0/0) < 0 then
						continue
					end
				end
				if (b.t or 0/0) > 1.15 then
					b.done = true
					M.game.fx:sparks(b.x, b.y, 3, 0, -1, "#8a1020")
					continue
				end
				local tgt = nil
				local best = 130
				for _, v in JS.nextItem, M.game.fighters, -1 do
					if not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not M.game:foes(b.owner, v) or JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed")) then
						continue
					end
					local d = JS.hypot((v.x or 0/0) - (b.x or 0/0), (v.y or 0/0) - 14 - (b.y or 0/0))
					if d < best then
						best = d
						tgt = v
					end
				end
				if tgt and tgt ~= 0 and tgt ~= "" then
					local want = math.atan2((tgt.y or 0/0) - 14 - (b.y or 0/0), (tgt.x or 0/0) - (b.x or 0/0))
					local d = math.atan2(math.sin(want - (b.a or 0/0)), math.cos(want - (b.a or 0/0)))
					b.a = (b.a or 0/0) + math.max((-5) * (dt or 0/0), math.min(5 * (dt or 0/0), d))
				end
				b.a = (b.a or 0/0) + math.sin(((M.game.time or 0/0) * 11 + (b.seed or 0/0) or 0/0)) * (dt or 0/0) * 3.2
				b.vx = math.cos((b.a or 0/0)) * (b.sp or 0/0)
				b.vy = math.sin((b.a or 0/0)) * (b.sp or 0/0)
				local nx = (b.x or 0/0) + (b.vx or 0/0) * (dt or 0/0)
				local ny = (b.y or 0/0) + (b.vy or 0/0) * (dt or 0/0)
				if M.level:solidAt(nx, ny) then
					b.a = (b.a or 0/0) + 2.356194490192345
				else
					b.x = nx
					b.y = ny
				end
				for _, v in JS.nextItem, M.game.fighters, -1 do
					if not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not M.game:foes(b.owner, v) or JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed")) then
						continue
					end
					if JS.hypot((v.x or 0/0) - (b.x or 0/0), (v.y or 0/0) - 14 - (b.y or 0/0)) > 11 then
						continue
					end
					local before = v.hp
					v.hitHow = "BATS"
					if JS.truthy(v:hurt(10, b.owner, (b.vx or 0/0) * 0.15, -30)) then
						local drawn = math.max(0, (before or 0/0) - (v.hp or 0/0))
						if drawn > 0 and not (v.isDecoy and v.isDecoy ~= 0 and v.isDecoy ~= "") then
							M.game.bloods:push({
										owner = b.owner,
										x = b.x,
										y = b.y,
										vx = -(b.vx or 0/0) * 0.5 + (M.rand(nil, -60, 60) or 0/0),
										vy = (-140) + (M.rand(nil, -50, 20) or 0/0),
										t = 0,
										heal = drawn * 2,
										seed = b.seed,
									})
						end
						M.game.fx:blood(v.x, (v.y or 0/0) - 14, 4, math.cos((b.a or 0/0)), math.sin((b.a or 0/0)))
					end
					b.done = true
					break
				end
			end
		end
		M.game.bats = M.game.bats:filter(function(_, b) return not (b.done and b.done ~= 0 and b.done ~= "") end)
		-- the blood on its way home: thrown clear, then drawn in harder and harder
		do
			for _, o in JS.nextItem, M.game.bloods, -1 do
				o.t = JS.add(o.t, dt)
				local f = o.owner
				if not JS.truthy(f and f.alive) then
					o.done = true
					continue
				end
				local dx = (f.x or 0/0) - (o.x or 0/0)
				local dy = (f.y or 0/0) - 14 - (o.y or 0/0)
				local d
				do
					local _t1 = JS.hypot(dx, dy)
					d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
				end
				local pull = 500 + (o.t or 0/0) * 1700
				o.vx = (o.vx or 0/0) + dx / d * pull * (dt or 0/0)
				o.vy = (o.vy or 0/0) + dy / d * pull * (dt or 0/0)
				o.vx = (o.vx or 0/0) * math.exp((-1.6) * (dt or 0/0))
				o.vy = (o.vy or 0/0) * math.exp((-1.6) * (dt or 0/0))
				o.x = (o.x or 0/0) + (o.vx or 0/0) * (dt or 0/0)
				o.y = (o.y or 0/0) + (o.vy or 0/0) * (dt or 0/0)
				if d < 9 or (o.t or 0/0) > 3 then
					o.done = true
					f.hp = math.min((f.maxHp or 0/0), (JS.add(f.hp, o.heal) or 0/0))
					M.game.numbers:push({text = "+" .. JS.str(math.floor((o.heal or 0/0) + 0.5)), x = JS.add(f.x, M.rand(nil, -6, 6)), y = (f.y or 0/0) - 34, t = 0, color = "#5aff7a", big = false})
					M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 3, 0, -1, "#ff5a6a")
				end
			end
		end
		M.game.bloods = M.game.bloods:filter(function(_, o) return not (o.done and o.done ~= 0 and o.done ~= "") end)
	end

	M.drawBats = function(self, ctx)
		for _, o in JS.nextItem, M.game.bloods, -1 do
			M_arena_skillfx.drawBlood(nil, ctx, o.x, o.y, (if o.vx ~= nil then o.vx else 0), (if o.vy ~= nil then o.vy else 0), M.game.time)
		end
		local live = G.Set.new()
		do
			for _, b in JS.nextItem, M.game.bats, -1 do
				if (b.t or 0/0) < 0 then
					continue
				end
				live:add(b.seed)
				local tr
				do
					local _t1 = M.batTrails:get(b.seed)
					tr = (if _t1 ~= nil then _t1 else JS.arr({length = 0}))
				end
				if not (JS.len(tr) and JS.len(tr) ~= 0 and JS.len(tr) ~= "") or JS.hypot((tr[0].x or 0/0) - (b.x or 0/0), (tr[0].y or 0/0) - (b.y or 0/0)) > 1 then
					tr:unshift({x = b.x, y = b.y})
				end
				JS.setLength(tr, math.min((JS.len(tr) or 0/0), 14))
				M.batTrails:set(b.seed, tr)
				M_arena_skillfx.drawBatTrail(nil, ctx, tr)
			end
		end
		for _, k in JS.of(M.batTrails:keys()) do
			if not live:has(k) then
				M.batTrails:delete(k)
			end
		end
		for _, b in JS.nextItem, M.game.bats, -1 do
			if (b.t or 0/0) >= 0 then
				M_arena_skillfx.drawBat(nil, ctx, b.x, b.y, b.a, (G.performance:now() or 0/0) / 1000, b.seed)
			end
		end
	end

	M.riftAt = function(self, r, d)
		local L = r.lens
		local P_ = r.path
		local i = 1
		while i < (JS.len(L) or 0/0) - 1 and (L[i] or 0/0) < (d or 0/0) do
			i = i + 1
		end
		local k = math.max(0, math.min(1, ((d or 0/0) - (L[i - 1] or 0/0)) / math.max(0.001, (L[i] or 0/0) - (L[i - 1] or 0/0))))
		return {x = (P_[i - 1].x or 0/0) + ((P_[i].x or 0/0) - (P_[i - 1].x or 0/0)) * k, y = (P_[i - 1].y or 0/0) + ((P_[i].y or 0/0) - (P_[i - 1].y or 0/0)) * k}
	end

	M.riftOut = function(self, f, r)
		local end_ = (if (f.jump.dir or 0/0) > 0 then r.b else r.a)
		local prev = (if (f.jump.dir or 0/0) > 0 then r.path[(JS.len(r.path) or 0/0) - 2] else r.path[1])
		local out
		do
			local _t2 = (end_.x or 0/0)
			local _t1 = prev and prev.x
			local _t3 = math.sign(_t2 - ((if _t1 ~= nil then _t1 else end_.x) or 0/0))
			out = (if _t3 and _t3 ~= 0 and _t3 == _t3 then _t3 else f.facing)
		end
		f.x = end_.x
		f.y = end_.y
		f.vx = (out or 0/0) * 90
		f.vy = -80
		f.jump = nil
		f.riftCool = 1.2
		-- the jumper's foes don't come through it whole: a little taken out of them
		if r.owner and r.owner ~= 0 and r.owner ~= "" and f ~= r.owner and M.game:foes(r.owner, f) then
			f.hitHow = "RIFT"
			f:hurt(25, r.owner, (out or 0/0) * 40, -40)
		end
		M.game.bursts:push({kind = "rift", x = end_.x, y = (end_.y or 0/0) - 15, t = 0})
		M.game.fx:sparks(end_.x, (end_.y or 0/0) - 14, 12, out, -0.5, "#d0a8ff")
		M.game.lights:flash(end_.x, (end_.y or 0/0) - 14, 80, "170, 90, 255", 0.15)
	end

	-- (own: a fighter's own time - a Sandevistan going, theirs runs on while the world's all but stopped)
	M.updateRifts = function(self, dt, own)
		if own == nil then
			own = function(_) return dt end
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			f.riftCool = math.max(0, ((if f.riftCool ~= nil then f.riftCool else 0) or 0/0) - (own(nil, f) or 0/0))
		end
		do
			for _, r in JS.nextItem, M.game.rifts, -1 do
				r.t = JS.add(r.t, dt)
				if not (r.open and r.open ~= 0 and r.open ~= "") then
					-- being laid: after the jumper, as far as they go; out of the other place, the second rift
					local o = r.owner
					local last = r.path[(JS.len(r.path) or 0/0) - 1]
					if JS.truthy(o and o.alive) and o.phase and o.phase ~= 0 and o.phase ~= "" then
						if JS.hypot((o.x or 0/0) - (last.x or 0/0), (o.y or 0/0) - (last.y or 0/0)) > 5 and (JS.len(r.path) or 0/0) < 320 then
							r.path:push({x = o.x, y = o.y})
						end
						if (M.riftLen(nil, r) or 0/0) < 640 then
							continue
						end
						o.phase = nil
						o.skillCD = M_arena_fighter.SKILL_CD.jumper
					end
					if JS.truthy(o and o.alive) and JS.hypot((o.x or 0/0) - (last.x or 0/0), (o.y or 0/0) - (last.y or 0/0)) > 1 then
						r.path:push({x = o.x, y = o.y})
					end
					if (M.riftLen(nil, r) or 0/0) < 40 then
						r.dead = true
						continue
					end
					r.open = true
					r.b = JS.assign({}, r.path[(JS.len(r.path) or 0/0) - 1])
					r.t = 0
					if o and o ~= 0 and o ~= "" then
						o.riftCool = 1.2
					end
					-- both ends at once: the crack bursts open, the other end tears open - ready
					for _, e in JS.nextItem, JS.arr({[0] = r.a, r.b, length = 2}), -1 do
						M.game.bursts:push({kind = "rift", x = e.x, y = (e.y or 0/0) - 15, t = 0})
						M.game.lights:flash(e.x, (e.y or 0/0) - 15, 110, "170, 90, 255", 0.25)
						M.game.fx:sparks(e.x, (e.y or 0/0) - 15, 14, 0, 0, "#d0a8ff")
					end
					continue
				end
				do
				r.life = (r.life or 0/0) - (dt or 0/0)
				local _t1 = r.life
					if (_t1 or 0/0) <= 0 then
						r.dead = true
					end
				end
				-- who's stepped in
				for _, f in JS.nextItem, M.game.fighters, -1 do
					if r.dead and r.dead ~= 0 and r.dead ~= "" or not (f.alive and f.alive ~= 0 and f.alive ~= "") or f.jump and f.jump ~= 0 and f.jump ~= "" or f.phase and f.phase ~= 0 and f.phase ~= "" or (f.riftCool or 0/0) > 0 or f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "" then
						continue
					end
					local atA = JS.hypot((f.x or 0/0) - (r.a.x or 0/0), (f.y or 0/0) - (r.a.y or 0/0)) < 11
					local atB = not atA and JS.hypot((f.x or 0/0) - (r.b.x or 0/0), (f.y or 0/0) - (r.b.y or 0/0)) < 11
					if not atA and not atB then
						continue
					end
					f.jump = {ri = r.id, dir = (if atA then 1 else -1), d = 0}
					if f.uncloak then
						f.uncloak(f)
					end
					M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 10, 0, -1, "#d0a8ff")
				end
			end
		end
		-- those going through: along the path, as it was walked (or back the other way), and out
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if not (f.jump and f.jump ~= 0 and f.jump ~= "") then
				continue
			end
			local r = M.game.rifts:find(function(_, q) return q.id == f.jump.ri end)
			if not JS.truthy(r and r.open) then
				f.jump = nil
				continue
			end
			local total = (if (r.lens and JS.len(r.lens)) == JS.len(r.path) then r.lens[(JS.len(r.lens) or 0/0) - 1] else M.riftLen(nil, r))
			f.jump.d = (f.jump.d or 0/0) + 480 * (own(nil, f) or 0/0)
			if (f.jump.d or 0/0) >= (total or 0/0) or not (f.alive and f.alive ~= 0 and f.alive ~= "") then
				M.riftOut(nil, f, r)
				continue
			end
			local p = M.riftAt(nil, r, (if (f.jump.dir or 0/0) > 0 then f.jump.d else (total or 0/0) - (f.jump.d or 0/0)))
			f.x = p.x
			f.y = p.y
		end
		-- a rift gone with someone still in it: out at the far end
		for _, r in JS.nextItem, M.game.rifts, -1 do
			if r.dead and r.dead ~= 0 and r.dead ~= "" then
				for _, f in JS.nextItem, M.game.fighters, -1 do
					if (f.jump and f.jump.ri) == r.id then
						M.riftOut(nil, f, r)
					end
				end
			end
		end
		M.game.rifts = M.game.rifts:filter(function(_, r) return not (r.dead and r.dead ~= 0 and r.dead ~= "") end)
	end

	-- (the rifts and their path go behind the props and everyone: see drawWorld)
	M.drawRiftsUnder = function(self, ctx)
		for _, r in JS.nextItem, M.game.rifts, -1 do
			local fade = (if r.open and r.open ~= 0 and r.open ~= "" then math.min(1, (r.life or 0/0) / 0.5) else 1)
			M_arena_rift.drawRiftPath(nil, ctx, r.path, M.game.time, fade)
			-- (the first: only a crack till the other end's open - then it bursts open into a rift too, both ready)
			if r.open and r.open ~= 0 and r.open ~= "" then
				M_arena_rift.drawRiftPortal(nil, ctx, r.a.x, r.a.y, math.min(1, (r.t or 0/0) / 0.3), M.game.time, r.seed, fade)
			else
				M_arena_rift.drawRiftCrack(nil, ctx, r.a.x, r.a.y, math.min(1, (r.t or 0/0) / 0.25), M.game.time, r.seed)
			end
			if r.b and r.b ~= 0 and r.b ~= "" then
				M_arena_rift.drawRiftPortal(nil, ctx, r.b.x, r.b.y, math.min(1, (r.t or 0/0) / 0.3), M.game.time, (r.seed or 0/0) + 3, fade)
			end
		end
	end

	-- ...and anyone going through, as light, over everything
	M.drawRifts = function(self, ctx)
		do
			for _, f in JS.nextItem, M.game.fighters, -1 do
				if not (f.jump and f.jump ~= 0 and f.jump ~= "") then
					f._riftTrail = nil
					continue
				end
				local tr
				do
					if f._riftTrail == nil then
						f._riftTrail = JS.arr({length = 0})
					end
					local _t1 = f._riftTrail
					tr = _t1
				end
				tr:unshift({x = f.x, y = (f.y or 0/0) - 14})
				JS.setLength(tr, math.min((JS.len(tr) or 0/0), 16))
				M_arena_rift.drawRiftTraveller(nil, ctx, f.x, (f.y or 0/0) - 14, tr, M.game.time)
			end
		end
	end

	-- The shield going off. charge: what it took, of all it could (0 .. 1, a little over if the blow that broke it was
	-- big): nothing taken, a shove and a scratch; all of it, a real blast, twice as wide - harder and wider the more.
	M.barrierBurst = function(self, f, broken, charge)
		if charge == nil then
			charge = (if broken and broken ~= 0 and broken ~= "" then 1 else 0)
		end
		local x = f.x
		local y = (f.y or 0/0) - 14
		local reach = 68 * (0.8 + 0.6 * math.min(1.2, (charge or 0/0)))
		local dmg = 26 * (0.5 + 1.8 * (charge or 0/0))
		M.game.bursts:push({kind = "shield", x = x, y = y, t = 0, seed = math.random() * 100, r = reach})
		M.game.lights:flash(x, y, 110 + 90 * (charge or 0/0), "120, 200, 255", 0.2 + 0.2 * math.min(1, (charge or 0/0)))
		local near = math.max(0, 1 - JS.hypot((M.player.x or 0/0) - (x or 0/0), (M.player.y or 0/0) - y) / (180 + 120 * (charge or 0/0)))
		if near > 0 then
			M.renderer:kick((M.rand(nil, -1, 1) or 0/0) * (3 + 7 * (charge or 0/0)) * near, (M.rand(nil, -1, 1) or 0/0) * (3 + 6 * (charge or 0/0)) * near)
		end
		if (charge or 0/0) > 0.5 then
			M.game.fx:sparks(x, y, math.floor(10 + 20 * (charge or 0/0) + 0.5), 0, 0, "#bfefff")
		end
		M.game.fx:vfx("ring", x, y, {r = reach, pal = "ice", w = 6 + 6 * (charge or 0/0), dur = 0.45})
		M.game.fx:vfx("spikes", x, y, {r = reach * 0.55, n = 10, pal = "ice", dur = 0.4})
		M.game.fx:vfx("glitter", x, y, {r = reach * 0.8, n = math.floor(6 + 10 * (charge or 0/0) + 0.5), pal = "ice", size = 6, dur = 0.5})
		do
			for _, o in JS.nextItem, M.game.fighters, -1 do
				if o == f or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not M.game:foes(f, o) then
					continue
				end
				local dx = (o.x or 0/0) - (x or 0/0)
				local dy = (o.y or 0/0) - 14 - y
				local d
				do
					local _t1 = JS.hypot(dx, dy)
					d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
				end
				if d > reach or not M.game:los(x, y, o.x, (o.y or 0/0) - 14) then
					continue
				end
				local k = 1 - d / reach
				local push = 1 + 0.8 * (charge or 0/0)
				o.blast = true
				o.hitHow = "BLUE SHIELD"
				o:hurt(dmg * (0.4 + 0.6 * k), f, dx / d * 300 * (0.4 + k) * push, ((-120) - 120 * k) * push)
				o.blast = false
			end
		end
		for _, p in JS.nextItem, M.game.props, -1 do
			if not (p.dead and p.dead ~= 0 and p.dead ~= "") and JS.hypot((p.x or 0/0) - (x or 0/0), (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - y) < reach then
				M.game:damageProp(p, 20 + 40 * (charge or 0/0), f, math.sign((p.x or 0/0) - (x or 0/0)) * 120, -60)
			end
		end
	end

	M.hackBurst = function(self, f)
		local x = f.x
		local y = (f.y or 0/0) - 18
		local links = JS.arr({length = 0})
		for _, o in JS.nextItem, M.game.fighters, -1 do
			if o == f or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not M.game:foes(f, o) then
				continue
			end
			if JS.hypot((o.x or 0/0) - (x or 0/0), (o.y or 0/0) - 14 - y) > 170 then
				continue
			end
			links:push({x = o.x, y = (o.y or 0/0) - 16})
			if o.isDecoy and o.isDecoy ~= 0 and o.isDecoy ~= "" then
				o:die(f, "HACK", 0, 0)
				continue
			end
			-- swords hanging behind them: gone
			for _, d in JS.nextItem, M.game.swordSets, -1 do
				if d.owner == o then
					for _, s in JS.of(d.swords) do
						M.game.fx:motes((if s.state == "out" then s.x else o.x), (if s.state == "out" then s.y else (o.y or 0/0) - 30), 5, JS.arr({[0] = "#ffffff", "#8fe0ff", "#3aff8a", length = 3}))
					end
					d.swords = JS.arr({length = 0})
					d.over = true
					o.swordsOut = false
					o.skillCD = M_arena_fighter.SKILL_CD.demon
				end
			end
			o:hacked(5)
			M.game.fx:sparks(o.x, (o.y or 0/0) - 18, 8, 0, -1, "#3aff8a")
		end
		M.game.swordSets = M.game.swordSets:filter(function(_, d) return not (d.over and d.over ~= 0 and d.over ~= "") end)
		M.game.bursts:push({
				kind = "hack",
				x = x,
				y = y,
				t = 0,
				seed = math.random() * 100,
				r = 170,
				links = links,
			})
		M.game.fx:vfx("ring", x, y, {r = 170, pal = "mint", w = 4, dur = 0.5})
		for _, l in JS.nextItem, links, -1 do
			M.game.fx:vfx("bolt", x, y, {x1 = l.x, y1 = l.y, pal = "mint", dur = 0.3, fork = 1})
		end
		M.game.lights:flash(x, y, 130, "60, 255, 140", 0.25)
	end

	M.throwFangs = function(self, f)
		local s = JS.get(f, "shoulder", "get_shoulder")
		local seed = math.random() * 100
		for i = 0, 4 do
			local a = JS.add((f.aim or 0/0) + (i - 2) * 0.15, M.rand(nil, -0.025, 0.025))
			local sp = 820 * (M.rand(nil, 0.94, 1.06) or 0/0)
			M.game.fangs:push({
						owner = f,
						x = (s.x or 0/0) + math.cos((a or 0/0)) * 6,
						y = (s.y or 0/0) + math.sin((a or 0/0)) * 6,
						vx = math.cos((a or 0/0)) * sp,
						vy = math.sin((a or 0/0)) * sp,
						a = a,
						state = "fly",
						dist = 0,
						on = nil,
						ox = 0,
						oy = 0,
						hits = JS.arr({length = 0}),
						seed = seed + i * 7,
						t = 0,
					})
		end
		local a = f.aim
		local sp = 942.9999999999999
		M.game.fangs:push({
				owner = f,
				mark = true,
				x = (s.x or 0/0) + math.cos((a or 0/0)) * 6,
				y = (s.y or 0/0) + math.sin((a or 0/0)) * 6,
				vx = math.cos((a or 0/0)) * sp,
				vy = math.sin((a or 0/0)) * sp,
				a = a,
				state = "fly",
				dist = 0,
				on = nil,
				ox = 0,
				oy = 0,
				hits = JS.arr({length = 0}),
				seed = seed + 99,
				t = 0,
			})
		M.game.bursts:push({kind = "fang", x = s.x, y = s.y, a = f.aim, t = 0})
		M.game.lights:flash(s.x, s.y, 80, "255, 200, 90", 0.12)
		M.game.fx:sparks(s.x, s.y, 8, math.cos((f.aim or 0/0)), math.sin((f.aim or 0/0)), "#ffd25a")
	end

	-- (dur: called home with the dash - each turned round where it is first, then home at its own pace)
	M.recallFangs = function(self, f, dur)
		if dur == nil then
			dur = 0
		end
		do
			for _, d in JS.nextItem, M.game.fangs, -1 do
				if d.owner ~= f or d.state == "back" then
					continue
				end
				if dur and dur ~= 0 and dur == dur then
					d.timed = {t0 = M.game.time, dur = dur}
				end
				d.hits = JS.arr({length = 0})
				local v = JS.get(d, "on", "get_on")
				if d.state == "in" and JS.truthy(v and v.alive) then
					-- torn out of them on the way
					local ax
					do
						local _t1 = math.sign((f.x or 0/0) - (v.x or 0/0))
						ax = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
					end
					v.hitHow = "GOLDEN FANGS"
					v:hurt(12, f, ax * 110, -60)
					M.game.fx:blood(d.x, d.y, 6, ax, -0.3)
					d.hits:push(v)
				end
				d.state = "back"
				d.on = nil
				d.sp = 120
			end
		end
		M.game.lights:flash(f.x, (f.y or 0/0) - 14, 70, "255, 200, 90", 0.1)
	end

	M.updateFangs = function(self, dt)
		do
			for _, d in JS.nextItem, M.game.fangs, -1 do
				local o = d.owner
				d.t = JS.add(d.t, dt)
				if not JS.truthy(o and o.alive) or not (o.fang and o.fang ~= 0 and o.fang ~= "") then
					d.gone = true
					M.game.fx:motes(d.x, d.y, 4, JS.arr({[0] = "#ffd25a", "#fff6c8", length = 2}))
					continue
				end
				if d.state == "fly" then
					local n = 3
					local ux = math.cos((d.a or 0/0))
					local uy = math.sin((d.a or 0/0))
					do
						local i = 0
						while i < n and d.state == "fly" do
							do
								d.x = (d.x or 0/0) + (d.vx or 0/0) * (dt or 0/0) / n
								d.y = (d.y or 0/0) + (d.vy or 0/0) * (dt or 0/0) / n
								d.dist = (d.dist or 0/0) + 820 * (dt or 0/0) / n
								local tx = (d.x or 0/0) + ux * 7
								local ty = (d.y or 0/0) + uy * 7
								if M.level:solidAt(tx, ty) then
									d.state = "wall"
									M.game.fx:sparks(tx, ty, 5, -ux, -uy, "#ffd25a")
									if d.mark and d.mark ~= 0 and d.mark ~= "" then
										d.gone = true
										M.game.fx:motes(d.x, d.y, 6, JS.arr({[0] = "#ffd25a", "#fff6c8", "#c09aff", length = 3}))
									end
									break
								end
								local h = M.game.fighters:find(function(_, q)
										local _t1 = (((if q.alive and q.alive ~= 0 and q.alive ~= "" and q.alive == q.alive then not (q.vanish and q.vanish ~= 0 and q.vanish ~= "") else q.alive)) and (not JS.truthy(JS.S.includes(d.hits, q)))) and (not JS.truthy(JS.get(q, "hidden", "get_hidden")) or JS.get(q, "glimpsed", "get_glimpsed"))
										local _t3 = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then M.game:foes(o, q) else _t1)
										local _t4 = _t3
										if _t3 then
											local _t2 = q:hitPart(tx, ty)
											_t4 = (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then _t2 else JS.hypot((q.x or 0/0) - (tx or 0/0), (q.y or 0/0) - 14 - (ty or 0/0)) < 8)
										end
										return _t4
									end)
								if h and h ~= 0 and h ~= "" and d.mark and d.mark ~= 0 and d.mark ~= "" then
									-- marked: in them, and theirs to wear till it's called home
									h.hitHow = "GOLDEN FANGS"
									if not JS.truthy(h:hurt(15, o, ux * 60, -30)) and JS.truthy(h.adaptedTo and h.adaptedTo(h, "skill:fang")) then
										d.gone = true
										break
									end
									d.state = "in"
									d.on = h
									d.ox = (tx or 0/0) - (h.x or 0/0)
									d.oy = (ty or 0/0) - (h.y or 0/0)
									if o.fang and o.fang ~= 0 and o.fang ~= "" then
										o.fang.mark = h
									end
									M.game.fx:sparks(tx, ty, 10, ux, uy, "#ffd25a")
									M.game.fx:sparks(tx, ty, 6, 0, -1, "#c09aff")
									M.game.lights:flash(tx, ty, 60, "255, 200, 90", 0.15)
									break
								end
								if h and h ~= 0 and h ~= "" then
									h.hitHow = "GOLDEN FANGS"
									h:hurt(30, o, ux * 140, -60, h:hitPart(tx, ty) == "head")
									d.hits:push(h)
									M.game.fx:blood(tx, ty, 5, ux, uy)
									M.game.fx:sparks(tx, ty, 6, ux, uy, "#ffd25a")
								end
							end
							i = i + 1
						end
					end
					if d.state == "fly" and (d.dist or 0/0) > 420 then
						if d.mark and d.mark ~= 0 and d.mark ~= "" then
							d.gone = true
							M.game.fx:motes(d.x, d.y, 6, JS.arr({[0] = "#ffd25a", "#fff6c8", "#c09aff", length = 3}))
						else
							d.state = "hang"
						end
					end
					if d.state ~= "fly" then
						d.vx = 0
						d.vy = 0
					end
				elseif d.state == "in" then
					local v = JS.get(d, "on", "get_on")
					if not JS.truthy(v and v.alive) or v.vanish and v.vanish ~= 0 and v.vanish ~= "" then
						d.state = "hang"
						d.on = nil
					else
						d.x = JS.add(v.x, d.ox)
						d.y = JS.add(v.y, d.oy)
					end
				elseif d.state == "back" then
					local s = JS.get(o, "shoulder", "get_shoulder")
					local dx = (s.x or 0/0) - (d.x or 0/0)
					local dy = (s.y or 0/0) - (d.y or 0/0)
					local dist
					do
						local _t1 = JS.hypot(dx, dy)
						dist = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
					end
					local ux = dx / dist
					local uy = dy / dist
					if d.timed and d.timed ~= 0 and d.timed ~= "" and (M.game.time or 0/0) - (d.timed.t0 or 0/0) < 0.12 then
						-- (first turned round where it is, point to its owner - then it goes)
						local want = math.atan2(uy, ux)
						local dd = math.atan2(math.sin(want - (d.a or 0/0)), math.cos(want - (d.a or 0/0)))
						d.a = (d.a or 0/0) + dd * math.min(1, (dt or 0/0) / math.max((dt or 0/0), 0.12 - ((M.game.time or 0/0) - (d.timed.t0 or 0/0))))
						if d.state == "in" or JS.truthy(JS.get(d, "on", "get_on")) then
							d.on = nil
						end
						continue
					end
					d.sp = math.min(1000, (((if d.sp ~= nil then d.sp else 120) or 0/0) + 3400 * (dt or 0/0) or 0/0))
					d.a = math.atan2(uy, ux)
					local step = math.min(dist, (d.sp or 0/0) * (dt or 0/0))
					d.x = (d.x or 0/0) + ux * step
					d.y = (d.y or 0/0) + uy * step
					d.vx = ux * (d.sp or 0/0)
					d.vy = uy * (d.sp or 0/0)
					for _, q in JS.nextItem, M.game.fighters, -1 do
						if not (q.alive and q.alive ~= 0 and q.alive ~= "") or q.vanish and q.vanish ~= 0 and q.vanish ~= "" or JS.truthy(JS.S.includes(d.hits, q)) or JS.truthy(JS.get(q, "hidden", "get_hidden")) and not JS.truthy(JS.get(q, "glimpsed", "get_glimpsed")) or not M.game:foes(o, q) or JS.hypot((q.x or 0/0) - (d.x or 0/0), (q.y or 0/0) - 14 - (d.y or 0/0)) > 10 then
							continue
						end
						d.hits:push(q)
						q.hitHow = "GOLDEN FANGS"
						q:hurt((if d.timed and d.timed ~= 0 and d.timed ~= "" then 16 else 30), o, ux * 120, -50)
						M.game.fx:blood(d.x, d.y, 4, ux, uy)
						M.game.fx:sparks(d.x, d.y, 5, ux, uy, "#ffd25a")
					end
					if dist < 9 then
						d.gone = true
						M.game.fx:sparks(s.x, s.y, 4, 0, -1, "#fff6c8")
					end
				end
			end
		end
		M.game.fangs = M.game.fangs:filter(function(_, d) return not (d.gone and d.gone ~= 0 and d.gone ~= "") end)
		-- all back in the hand: now the wait starts
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if JS.truthy(f.fang and f.fang.back) and not M.game.fangs:some(function(_, d) return d.owner == f end) then
				f.fang = nil
				if f.alive and f.alive ~= 0 and f.alive ~= "" then
					f.skillCD = M_arena_fighter.SKILL_CD.fang
				end
			end
		end
	end

	-- Arriving: the cut on whoever was marked - a hard one, thrown off - and the gold of it
	M.fangDash = function(self, f, v)
		if not JS.truthy(v and v.alive) then
			return
		end
		local ux
		do
			local _t1 = math.sign((v.x or 0/0) - (f.x or 0/0))
			ux = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else f.facing)
		end
		v.hitHow = "GOLDEN FANGS"
		v:hurt(35, f, (ux or 0/0) * 260, -160)
		M.game.fx:blood(v.x, (v.y or 0/0) - 14, 10, ux, -0.3)
		M.game.fx:sparks(v.x, (v.y or 0/0) - 14, 18, ux, -0.4, "#ffd25a")
		M.game.fx:sparks(v.x, (v.y or 0/0) - 14, 10, -(ux or 0/0), -0.6, "#fff6c8")
		M.game.bursts:push({kind = "fangcut", x = v.x, y = (v.y or 0/0) - 14, a = (if (ux or 0/0) > 0 then 0 else 3.141592653589793), t = 0, seed = math.random() * 100})
		M.game.fx:vfx("slash", v.x, (v.y or 0/0) - 14, {
				r = 26,
				a = (if (ux or 0/0) > 0 then -0.2 else 3.3415926535897933),
				sweep = 2.6,
				dir = (if (ux or 0/0) > 0 then 1 else -1),
				pal = "holy",
				tilt = 0.7,
				dur = 0.34,
			})
		M.game.fx:vfx("glitter", v.x, (v.y or 0/0) - 14, {r = 26, n = 9, pal = "holy", size = 6})
		M.game.lights:flash(v.x, (v.y or 0/0) - 14, 130, "255, 200, 90", 0.35)
		if JS.hypot((M.player.x or 0/0) - (v.x or 0/0), (M.player.y or 0/0) - (v.y or 0/0)) < 260 then
			M.renderer:kick((ux or 0/0) * 6, -3)
		end
	end

	M.lockMissile = function(self, f, v, x, y)
		-- (off toward them, tipped up a little - so it arcs in, low enough to go under a ceiling)
		local to = math.atan2((v.y or 0/0) - 14 - (y or 0/0), (v.x or 0/0) - (x or 0/0))
		local tip = 0.5 * math.min(1, JS.hypot((v.x or 0/0) - (x or 0/0), (v.y or 0/0) - 14 - (y or 0/0)) / 160)
		local a = to + (if math.cos(to) >= 0 then -tip else tip)
		M.game.missiles:push({
				owner = f,
				target = v,
				x = x,
				y = y,
				vx = math.cos(a) * 160,
				vy = math.sin(a) * 160,
				a = a,
				sp = 160,
				t = 0,
				seed = math.random() * 100,
			})
		M.game.fx:sparks(x, y, 6, math.cos(a), math.sin(a), "#8fe8ff")
		M.game.fx:smoke(x, y, 2)
	end

	M.updateMissiles = function(self, dt)
		for _, m in JS.nextItem, M.game.missiles, -1 do
			m.t = JS.add(m.t, dt)
			local v = (if JS.truthy(m.target and m.target.alive) and not (m.target.vanish and m.target.vanish ~= 0 and m.target.vanish ~= "") then m.target else nil)
			m.sp = math.min(340, ((m.sp or 0/0) + 520 * (dt or 0/0) or 0/0))
			if v and v ~= 0 and v ~= "" and (m.t or 0/0) > 0.12 then
				local want = math.atan2((v.y or 0/0) - 14 - (m.y or 0/0), (v.x or 0/0) - (m.x or 0/0))
				local d = math.atan2(math.sin(want - (m.a or 0/0)), math.cos(want - (m.a or 0/0)))
				m.a = (m.a or 0/0) + math.max((-6.5) * (dt or 0/0), math.min(6.5 * (dt or 0/0), d))
			end
			m.vx = math.cos((m.a or 0/0)) * (m.sp or 0/0)
			m.vy = math.sin((m.a or 0/0)) * (m.sp or 0/0)
			m.x = (m.x or 0/0) + (m.vx or 0/0) * (dt or 0/0)
			m.y = (m.y or 0/0) + (m.vy or 0/0) * (dt or 0/0)
			if math.random() < 0.6 then
				M.game.fx:smoke((m.x or 0/0) - math.cos((m.a or 0/0)) * 3, (m.y or 0/0) - math.sin((m.a or 0/0)) * 3, 1)
			end
			local hit = M.game.fighters:find(function(_, o)
						local _t1 = o ~= m.owner and o.alive
						return (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (o.vanish and o.vanish ~= 0 and o.vanish ~= "") else _t1)) and M.game:foes(m.owner, o)) and (JS.hypot((o.x or 0/0) - (m.x or 0/0), (o.y or 0/0) - 14 - (m.y or 0/0)) < 13)
					end)
			if hit and hit ~= 0 and hit ~= "" or M.level:solidAt(m.x, m.y) or M.game.props:some(function(_, p) return not (p.dead and p.dead ~= 0 and p.dead ~= "") and p:contains(m.x, m.y) end) or (m.t or 0/0) > 2.6 then
				m.gone = true
				M.game.bursts:push({kind = "missile", x = m.x, y = m.y, t = 0, seed = m.seed})
				for _, o in JS.nextItem, M.game.fighters, -1 do
					if not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not M.game:foes(m.owner, o) then
						continue
					end
					local dx = (o.x or 0/0) - (m.x or 0/0)
					local dy = (o.y or 0/0) - 14 - (m.y or 0/0)
					local d = JS.hypot(dx, dy)
					if d > 26 then
						continue
					end
					local k = 1 - d / 26
					local n = (if d and d ~= 0 and d == d then d else 1)
					o.hitHow = "TARGET LOCK"
					o.blast = true
					o:hurt(20 * (0.4 + 0.6 * k), m.owner, dx / n * 180 * k, (-90) * k)
					o.blast = false
				end
				for _, p in JS.nextItem, M.game.props, -1 do
					if not (p.dead and p.dead ~= 0 and p.dead ~= "") and JS.hypot((p.x or 0/0) - (m.x or 0/0), (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - (m.y or 0/0)) < 26 then
						M.game:damageProp(p, 40, m.owner, 0, -60)
					end
				end
				M.game.fx:sparks(m.x, m.y, 12, 0, -1, "#ffd27a")
				M.game.fx:sparks(m.x, m.y, 8, 0, 0, "#8fe8ff")
				M.game.fx:vfx("blast", m.x, m.y, {r = 13, pal = "fire", smoke = true, dur = 0.9})
				M.game.fx:smoke(m.x, m.y, 4)
				M.game.lights:flash(m.x, m.y, 70, "255, 180, 110", 0.2)
				if JS.hypot((M.player.x or 0/0) - (m.x or 0/0), (M.player.y or 0/0) - (m.y or 0/0)) < 160 then
					M.renderer:kick((math.random() - 0.5) * 3, -1.5)
				end
			end
		end
		M.game.missiles = M.game.missiles:filter(function(_, m) return not (m.gone and m.gone ~= 0 and m.gone ~= "") end)
	end

	M.drawFangs = function(self, ctx)
		-- whoever's marked: a gold sigil turning over them; and the dash: a streak of gold the way you went
		for _, f in JS.nextItem, M.game.fighters, -1 do
			local m = f.fang
			if not (m and m ~= 0 and m ~= "") then
				continue
			end
			if JS.truthy(m.mark and m.mark.alive) and not (m.dash and m.dash ~= 0 and m.dash ~= "") then
				M_arena_goldfx.drawFangMarked(nil, ctx, m.mark.x, m.mark.y, M.game.time)
				M_arena_goldfx.drawFangMark(nil, ctx, m.mark.x, (m.mark.y or 0/0) - 40, M.game.time)
				-- (and to whoever threw it - and their side - the way to them)
				if not M.game:foes(M.player, f) then
					M_arena_goldfx.drawFangGuide(nil, ctx, f.x, (f.y or 0/0) - 14, m.mark.x, (m.mark.y or 0/0) - 14, M.game.time)
				end
			end
			if m.dash and m.dash ~= 0 and m.dash ~= "" then
				M_arena_goldfx.drawFangDash(nil, ctx, m.dash.x0, (m.dash.y0 or 0/0) - 14, f.x, (f.y or 0/0) - 14, math.min(1, (m.dash.t or 0/0) / (m.dash.dur or 0/0)), M.game.time)
			end
		end
		do
			for _, d in JS.nextItem, M.game.fangs, -1 do
				local tr
				do
					if d._pts == nil then
						d._pts = JS.arr({length = 0})
					end
					local _t1 = d._pts
					tr = _t1
				end
				local moving = d.state == "fly" or d.state == "back"
				if moving then
					tr:unshift({x = d.x, y = d.y})
					JS.setLength(tr, math.min((JS.len(tr) or 0/0), (if d.state == "back" then 12 else 9)))
				elseif JS.len(tr) and JS.len(tr) ~= 0 and JS.len(tr) ~= "" then
					tr:pop()
				end
				if d.state == "fly" then
					if d.x0 == nil then
						d.x0 = (d.x or 0/0) - math.cos((d.a or 0/0)) * 2
					end
					if d.y0 == nil then
						d.y0 = (d.y or 0/0) - math.sin((d.a or 0/0)) * 2
					end
					M_arena_goldfx.drawGoldShot(nil, ctx, d.x, d.y, math.cos((d.a or 0/0)), math.sin((d.a or 0/0)), math.min(140, JS.hypot((d.x or 0/0) - (d.x0 or 0/0), (d.y or 0/0) - (d.y0 or 0/0))), M.game.time, d.seed, d.mark)
				end
				M_arena_goldfx.drawFangTrail(nil, ctx, tr, d.state == "back", d.seed, d.mark)
				local bob = (if d.state == "hang" then math.sin(((M.game.time or 0/0) * 3 + (d.seed or 0/0) or 0/0)) * 1.5 else 0)
				M_arena_goldfx.drawFang(nil, ctx, d.x, (d.y or 0/0) + bob, d.a, (if d.mark and d.mark ~= 0 and d.mark ~= "" then "mark" else "fang"))
				M_arena_goldfx.drawFangGlow(nil, ctx, d.x, (d.y or 0/0) + bob, d.a, M.game.time, d.seed, d.state == "back" or d.mark)
			end
		end
	end

	-- ---------- aurum ----------
	-- Q: whatever gun's in the hands is put by, and the gold sniper's built there (it can't fire till it's done); its five
	-- shots gone, Q again, the time up - or knocked out of the hands, swapped, thrown - and it comes apart, the gun that was
	-- put by back. (The owner's side of it: Fighter.updateAurum.)
	M.aurumOn = function(self, f)
		if not JS.truthy(f.gun and f.gun.def.skillGun) then
			f._prevGun = f.gun
		end
		if JS.truthy(f.gun and JS.get(f.gun, "reloading", "get_reloading")) then
			f.gun:cancelReload()
		end
		local w = f:give("aurum", 0)
		if not (w and w ~= 0 and w ~= "") then
			return
		end
		w.drawT = 0.2
		f.slot = 2
		f.quick = nil
		local s = JS.get(f, "shoulder", "get_shoulder")
		M.game.lights:flash(s.x, s.y, 90, "170, 110, 255", 0.15)
		M.game.fx:motes((s.x or 0/0) + math.cos((f.aim or 0/0)) * 14, (s.y or 0/0) + math.sin((f.aim or 0/0)) * 14, 10, JS.arr({[0] = "#7a3aff", "#b88aff", "#ffd85a", length = 3}))
	end

	M.aurumOff = function(self, f)
		local w = f.gun
		if JS.truthy(w and w.def.skillGun) then
			local s = JS.get(f, "shoulder", "get_shoulder")
			M.game.fx:motes((s.x or 0/0) + math.cos((f.aim or 0/0)) * 14, (s.y or 0/0) + math.sin((f.aim or 0/0)) * 14, 14, JS.arr({[0] = "#ffd85a", "#b88aff", "#7a3aff", "#fff6c8", length = 4}))
			M.game.lights:flash(s.x, s.y, 70, "170, 110, 255", 0.12)
			f.gun = (if f._prevGun ~= nil then f._prevGun else nil)
			if f.gun and f.gun ~= 0 and f.gun ~= "" then
				f.gun.drawT = 0.25
				if f.slot == 2 then
					f.tilt = -1.1
				end
			elseif f.slot == 2 then
				f.slot = 1
			end
		end
		f._prevGun = nil
		if f.aurum and f.aurum ~= 0 and f.aurum ~= "" then
			f.aurum = nil
			f.skillCD = M_arena_fighter.SKILL_CD.aurum
		end
	end

	M.updateAurums = function(self)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			local m = f.aurum
			if not (m and m ~= 0 and m ~= "") then
				continue
			end
			local g = f.gun
			if not JS.truthy(g and g.def.skillGun) then
				f.aurum = nil
				f._prevGun = nil
				f.skillCD = M_arena_fighter.SKILL_CD.aurum
				continue
			end
			if m.quit and m.quit ~= 0 and m.quit ~= "" or (m.t or 0/0) >= (M_arena_fighter.SKILL_TIME.aurum or 0/0) or (g.ammo or 0/0) <= 0 and (g.cooldown or 0/0) <= 0 then
				M.aurumOff(nil, f)
			end
		end
	end

	-- ---------- shadow kill ----------
	-- A shadow's cut going through v (or the last one, the fighter's own, behind them). (The rest: Fighter.updateReap.)
	M.reapCut = function(self, f, v, dmg, ux, uy, last)
		if not JS.truthy(v and v.alive) then
			return
		end
		v.hitHow = "SHADOW KILL"
		v:hurt(dmg, f, (ux or 0/0) * (if last and last ~= 0 and last ~= "" then 260 else 30), (if last and last ~= 0 and last ~= "" then -150 else -20))
		M.game.fx:blood(v.x, (v.y or 0/0) - 14, (if last and last ~= 0 and last ~= "" then 12 else 4), ux, -0.3)
		M.game.fx:sparks(v.x, (v.y or 0/0) - 14, (if last and last ~= 0 and last ~= "" then 14 else 5), ux, uy, "#b06aff")
		if last and last ~= 0 and last ~= "" then
			M.game.fx:vfx("slash", v.x, (v.y or 0/0) - 14, {
					r = 30,
					a = (if (ux or 0/0) > 0 then 0.3 else 2.8415926535897933),
					sweep = 2.8,
					dir = (if (ux or 0/0) > 0 then -1 else 1),
					pal = "shade",
					w = 11,
					dur = 0.4,
				})
			M.game.fx:vfx("ring", v.x, (v.y or 0/0) - 14, {r = 46, pal = "shade", w = 5})
			M.game.fx:vfx("spikes", v.x, (v.y or 0/0) - 14, {r = 36, n = 8, pal = "shade"})
		else
			M.game.fx:vfx("star", JS.add(v.x, M.rand(nil, -8, 8)), (v.y or 0/0) - 14 + (M.rand(nil, -8, 8) or 0/0), {r = 7, pal = "shade", dur = 0.2})
		end
		M.game.lights:flash(v.x, (v.y or 0/0) - 14, (if last and last ~= 0 and last ~= "" then 140 else 60), "150, 60, 255", (if last and last ~= 0 and last ~= "" then 0.3 else 0.1))
		if JS.hypot((M.player.x or 0/0) - (v.x or 0/0), (M.player.y or 0/0) - (v.y or 0/0)) < 200 then
			M.renderer:kick((ux or 0/0) * (if last and last ~= 0 and last ~= "" then 7 else 2), (if last and last ~= 0 and last ~= "" then -4 else (uy or 0/0) * 2))
		end
	end

	M.eaFire = function(self, f, x, y, a)
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		M.game.fx:sparks(x, y, 30, ux, uy, "#ff5a3a")
		M.game.fx:sparks(x, y, 16, -ux, -uy, "#ffb08a")
		M.game.fx:sparks(x, y, 12, 0, -1, "#ffffff")
		M.game.fx:smoke(x, f.y, 8, true)
		M.game.fx:vfx("ring", x, y, {r = 56, pal = "blood", w = 9, dur = 0.45})
		M.game.fx:vfx("spikes", x, y, {r = 46, n = 9, pal = "blood", a = a, spread = 2.6})
		M.game.fx:vfx("star", x, y, {r = 22, pal = "blood", dur = 0.4})
		M.game.lights:flash(x, y, 280, "255, 40, 40", 0.55)
		if f == M.player or JS.hypot((M.player.x or 0/0) - (x or 0/0), (M.player.y or 0/0) - (y or 0/0)) < 300 then
			M.renderer:kick(-ux * 10, -uy * 10 - 3)
		end
	end

	M.eaBeam = function(self, f, ox, oy, a, len, wk, seed)
		M.skyBeam(nil, f, ox, oy, a, len, 17 * (wk or 0/0), seed, {
				first = 40,
				hit = 24,
				every = 0.1,
				how = "ENUMA ELISH",
				spark = "#ff5a3a",
				kx = 240,
				ky = -70,
				kFirst = 1,
				far = 0.4,
				range = 900,
				pal = "blood",
			})
	end

	-- (enuma elish's and excalibur's: whoever's within w of the line takes `first` the first time, then `hit` every `every` -
	-- with o.far, down to that much of it at o.range along the line; with o.front, `first` only if it's the front of it that
	-- gets them (within o.front of it, as it runs out) - come into it after it's gone by, it's `hit`)
	M.skyBeam = function(self, f, ox, oy, a, len, w, seed, o)
		if (w or 0/0) <= 0.8 then
			return
		end
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local h = M.eaHits:get(f)
		if not (h and h ~= 0 and h ~= "") or h.seed ~= seed then
			do
				local _t2 = M.eaHits
				local _t3 = f
				local _t1 = {seed = seed, next = G.Map.new()}
				h = _t1
				_t2:set(_t3, _t1)
			end
		end
		for _, v in JS.nextItem, M.game.fighters, -1 do
			if v == f or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not M.game:foes(f, v) then
				continue
			end
			local dx = (v.x or 0/0) - (ox or 0/0)
			local dy = (v.y or 0/0) - 14 - (oy or 0/0)
			local along = dx * ux + dy * uy
			if along < (-8) or along > (len or 0/0) or math.abs(-dx * uy + dy * ux) > ((w or 0/0) + 9 or 0/0) then
				continue
			end
			local at = h.next:get(v)
			local first = at == nil and (not (o.front and o.front ~= 0 and o.front ~= "") or along > (len or 0/0) - (o.front or 0/0))
			if at ~= nil and (M.game.time or 0/0) < (at or 0/0) then
				continue
			end
			h.next:set(v, (M.game.time or 0/0) + (o.every or 0/0))
			v.hitHow = o.how
			local kk = (if first then o.kFirst else 1)
			local fall = (if o.far and o.far ~= 0 and o.far ~= "" then 1 - (1 - (o.far or 0/0)) * math.min(1, math.max(0, along) / (o.range or 0/0)) else 1)
			if JS.truthy(v:hurt(((if first then o.first else o.hit) or 0/0) * fall, f, ux * (o.kx or 0/0) * (kk or 0/0), (o.ky or 0/0) * (kk or 0/0) + uy * 140)) then
				M.game.fx:blood(v.x, (v.y or 0/0) - 14, (if first then 10 else 6), ux, uy)
			end
			M.game.fx:sparks(v.x, (v.y or 0/0) - 14, (if first then 14 else 6), ux, uy, o.spark)
			if first and o.flash and o.flash ~= 0 and o.flash ~= "" then
				M.game.lights:flash(v.x, (v.y or 0/0) - 14, 90, o.flash, 0.25)
			end
			if first then
				M.game.fx:vfx("star", v.x, (v.y or 0/0) - 14, {r = 16, pal = o.pal})
				M.game.fx:vfx("spikes", v.x, (v.y or 0/0) - 14, {r = 28, n = 6, pal = o.pal, a = a, spread = 1.8, dur = 0.3})
			end
		end
		for _, p in JS.nextItem, M.game.props, -1 do
			if p.dead and p.dead ~= 0 and p.dead ~= "" then
				continue
			end
			local dx = (p.x or 0/0) - (ox or 0/0)
			local dy = (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - (oy or 0/0)
			local along = dx * ux + dy * uy
			if along > 0 and along < (len or 0/0) and math.abs(-dx * uy + dy * ux) < ((w or 0/0) + (p.w or 0/0) / 2 or 0/0) then
				M.game:damageProp(p, 999, f, ux * 260, -120)
			end
		end
		-- through the rock: sparks and dust off it, here and there along the way
		for i = 0, 1 do
			local at = math.random() * (len or 0/0)
			local x = (ox or 0/0) + ux * at
			local y = (oy or 0/0) + uy * at
			if not M.level:solidAt(x, y) then
				continue
			end
			local side = (if math.random() < 0.5 then 1 else -1)
			M.game.fx:sparks(x, y, 3, -uy * side, ux * side, (if math.random() < 0.5 then "#ff8a5a" else "#ffd0a0"))
			if math.random() < 0.3 then
				M.game.fx:smoke(x, y, 1)
			end
		end
		if f ~= M.player then
			local near = math.abs(-((M.player.x or 0/0) - (ox or 0/0)) * uy + ((M.player.y or 0/0) - 14 - (oy or 0/0)) * ux)
			if near < 140 then
				M.renderer:kick((math.random() - 0.5) * 3 * (1 - near / 140), (math.random() - 0.5) * 3 * (1 - near / 140))
			end
		end
	end

	M.xcFire = function(self, f, x, y, a)
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		M.game.fx:sparks(x, y, 34, ux, uy, "#ffd24a")
		M.game.fx:sparks(x, y, 18, -ux, -uy, "#fff0a8")
		M.game.fx:sparks(x, y, 14, 0, -1, "#ffffff")
		M.game.fx:smoke(x, f.y, 8, true)
		M.game.fx:vfx("ring", x, y, {r = 64, pal = "holy", w = 10, dur = 0.5})
		M.game.fx:vfx("star", x, y, {r = 28, pal = "holy", dur = 0.45})
		M.game.fx:vfx("glitter", x, y, {r = 50, n = 14, pal = "holy", size = 7, dur = 0.6})
		M.game.lights:flash(x, y, 320, "255, 220, 120", 0.6)
		if f == M.player or JS.hypot((M.player.x or 0/0) - (x or 0/0), (M.player.y or 0/0) - (y or 0/0)) < 320 then
			M.renderer:kick(-ux * 12, -uy * 12 - 4)
		end
	end

	M.xcBeam = function(self, f, ox, oy, a, len, wk, seed)
		M.skyBeam(nil, f, ox, oy, a, len, 24 * (wk or 0/0), seed, {
				first = 98,
				hit = 12,
				every = 0.1,
				how = "EXCALIBUR",
				spark = "#ffd24a",
				kx = 120,
				ky = -40,
				kFirst = 3.2,
				flash = "255, 220, 120",
				front = 90,
				pal = "holy",
			})
	end

	-- ---------- judgement cut ----------
	-- The sphere of space cut loose (fighter.js: updateJudge; its looks: cutfx.js). Each cut catches everyone in it -
	-- walls no matter - and holds them there, drawn a little into the middle; the last, as it breaks, throws them out.
	-- It's true damage: nothing's untouchable to it (a blue shield takes none of it, the smoke and the phantom and the other
	-- place are no hiding place), and when the sphere breaks, so does whatever was keeping them untouchable (breakGuard).
	M.jcOpen = function(self, f, x, y)
		M.game.fx:vfx("ring", x, y, {r = 54, pal = "volt", w = 3, dur = 0.3})
		M.game.lights:flash(x, y, 120, "90, 180, 255", 0.3)
		if JS.hypot((M.player.x or 0/0) - (x or 0/0), (M.player.y or 0/0) - (y or 0/0)) < 260 then
			M.renderer:kick(0, -2)
		end
	end

	M.jcCut = function(self, f, x, y, r, dmg, last)
		for _, v in JS.nextItem, M.game.fighters, -1 do
			if v == f or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not M.game:foes(f, v) then
				continue
			end
			local dx = (v.x or 0/0) - (x or 0/0)
			local dy = (v.y or 0/0) - 14 - (y or 0/0)
			local d = JS.hypot(dx, dy)
			if d > ((r or 0/0) + 8 or 0/0) then
				continue
			end
			local n = (if d and d ~= 0 and d == d then d else 1)
			v.hitHow = "JUDGEMENT CUT"
			if last and last ~= 0 and last ~= "" and not JS.truthy(v.adaptedTo and v.adaptedTo(v, "skill:judge")) and JS.truthy(v.breakGuard and v.breakGuard(v)) then
				M.game.fx:sparks(v.x, (v.y or 0/0) - 14, 16, 0, -1, "#ffffff")
				M.game.lights:flash(v.x, (v.y or 0/0) - 14, 90, "200, 240, 255", 0.3)
			end
			if last and last ~= 0 and last ~= "" then
				v:hurt(dmg, f, dx / n * 340, (-200) + dy / n * 120, false, true)
			elseif JS.truthy(v:hurt(dmg, f, -(dx / n) * 40, -(dy / n) * 30 - 20, false, true)) then
				v.vx = (v.vx or 0/0) * 0.3
			end
			M.game.fx:blood(v.x, (v.y or 0/0) - 14, (if last and last ~= 0 and last ~= "" then 12 else 3), dx / n, dy / n)
			M.game.fx:sparks(v.x, (v.y or 0/0) - 14, (if last and last ~= 0 and last ~= "" then 14 else 4), dx / n, dy / n, "#9ae8ff")
		end
		if last and last ~= 0 and last ~= "" then
			M.game.fx:vfx("spikes", x, y, {r = (r or 0/0) * 1.6, n = 14, pal = "ice", dur = 0.5})
			M.game.fx:vfx("ring", x, y, {r = (r or 0/0) * 1.9, pal = "volt", w = 8, dur = 0.5})
			M.game.fx:vfx("star", x, y, {r = 26, pal = "volt", dur = 0.4})
			M.game.fx:vfx("glitter", x, y, {r = (r or 0/0) * 1.5, n = 16, pal = "ice", size = 6, dur = 0.6})
		else
			local ca = math.random() * 3.141592653589793 * 2
			M.game.fx:vfx("slash", (x or 0/0) + math.cos(ca) * (r or 0/0) * 0.2, (y or 0/0) + math.sin(ca) * (r or 0/0) * 0.2, {
					r = (r or 0/0) * 0.9,
					a = ca,
					sweep = 1.6,
					dir = (if math.random() < 0.5 then 1 else -1),
					pal = "volt",
					w = 4,
					tilt = 0.35 + math.random() * 0.5,
					dur = 0.18,
				})
		end
		if last and last ~= 0 and last ~= "" then
			for _, p in JS.nextItem, M.game.props, -1 do
				if not (p.dead and p.dead ~= 0 and p.dead ~= "") and JS.hypot((p.x or 0/0) - (x or 0/0), (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - (y or 0/0)) < ((r or 0/0) + (p.w or 0/0) / 2 or 0/0) then
					M.game:damageProp(p, 999, f, 0, -120)
				end
			end
			M.game.fx:sparks(x, y, 26, 0, -1, "#bff4ff")
			M.game.fx:sparks(x, y, 18, 0, 1, "#5ad8ff")
			M.game.lights:flash(x, y, 220, "150, 220, 255", 0.5)
			if JS.hypot((M.player.x or 0/0) - (x or 0/0), (M.player.y or 0/0) - (y or 0/0)) < 320 then
				M.renderer:kick((math.random() - 0.5) * 10, -6)
			end
		else
			M.game.lights:flash(x, y, 70, "120, 200, 255", 0.12)
			if JS.hypot((M.player.x or 0/0) - (x or 0/0), (M.player.y or 0/0) - (y or 0/0)) < 200 then
				M.renderer:kick((math.random() - 0.5) * 3, (math.random() - 0.5) * 3)
			end
		end
	end

	M.updateBursts = function(self, dt)
		for _, b in JS.nextItem, M.game.bursts, -1 do
			b.t = JS.add(b.t, dt)
		end
		M.game.bursts = M.game.bursts:filter(function(_, b) return (b.t or 0/0) < ((if b.life ~= nil then b.life else 0.7) or 0/0) end)
	end

	M.drawBursts = function(self, ctx)
		for _, b in JS.nextItem, M.game.bursts, -1 do
			local k = (b.t or 0/0) / ((if b.life ~= nil then b.life else 0.7) or 0/0)
			if b.kind == "truckwreck" then
				continue
			end
			if b.kind == "shield" then
				M_arena_skillfx.drawShieldBurst(nil, ctx, b.x, b.y, k, M.game.time, b.seed, b.r)
			elseif b.kind == "cut" then
				M_arena_skillfx.drawDeflectCut(nil, ctx, b.x0, b.y0, b.x, b.y, k, b.seed)
			elseif b.kind == "chidori" then
				M_arena_skillfx.drawChidoriHit(nil, ctx, b.x, b.y, b.a, k, b.seed)
			elseif b.kind == "rift" then
				M_arena_rift.drawRiftBurst(nil, ctx, b.x, b.y, k)
			elseif b.kind == "fang" then
				M_arena_goldfx.drawFangFlash(nil, ctx, b.x, b.y, b.a, (b.t or 0/0) / 0.25)
			elseif b.kind == "fangcut" then
				M_arena_goldfx.drawFangCut(nil, ctx, b.x, b.y, b.a, k, b.seed)
			elseif b.kind == "missile" then
				M_arena_visor.drawMissileBoom(nil, ctx, b.x, b.y, k, b.seed)
			elseif b.kind == "fireburst" then
				M_arena_flame.drawFireBurst(nil, ctx, b.x, b.y, k, M.game.time, b.seed)
			elseif b.kind == "blazego" then
				M_arena_flame.drawFireGo(nil, ctx, b.x, b.y, b.a, math.min(1, k * 2.5))
			elseif b.kind == "vmuzzle" then
				M_arena_goldfx.drawVioletMuzzle(nil, ctx, b.x, b.y, b.a, k, M.game.time, b.seed)
			elseif b.kind == "vtrace" then
				M_arena_goldfx.drawVioletTrace(nil, ctx, b.x0, b.y0, b.x, b.y, k, M.game.time, b.seed)
			elseif b.kind == "card" then
				M_arena_skillfx.drawCardBurst(nil, ctx, b.x, b.y, b.r, b.card, k, M.game.time, b.seed, b.links)
			elseif b.kind == "stab" then
				M_arena_cloakfx.drawStabBurst(nil, ctx, b.x, b.y, b.a, k, b.back, b.seed)
			elseif b.kind == "steal" then
				M_arena_skillfx.drawStealBurst(nil, ctx, b.x, b.y, (if JS.truthy(b.owner and b.owner.alive) then b.owner.x else b.x0), (if JS.truthy(b.owner and b.owner.alive) then (b.owner.y or 0/0) - 17 else b.y0), k, b.seed)
			else
				M_arena_skillfx.drawHackWave(nil, ctx, b.x, b.y, k, M.game.time, b.seed, b.r, b.links)
			end
		end
	end

	-- In with the world, behind everyone: the bodhisattva itself (lit as everything is)
	M.drawGuanBodies = function(self, ctx)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") or not (f.guan and f.guan ~= 0 and f.guan ~= "") then
				continue
			end
			local m = f.guan
			local k = M.guanK(nil, m)
			-- its arms behind it - unfolding from its sides once the body's up past them - then the body, then the praying
			-- pair in front of it (each arm out striking drawn where it's got to, on its own side of the body as ever)
			local strikes = G.Map.new(m.arms:map(function(_, a) return JS.arr({[0] = a.slot, a, length = 2}) end))
			M_arena_guanyin.drawGuanArms(nil, ctx, m.ax, m.ay, M.game.time, (if m.phase == "pray" then math.max(0, ((k.rise or 0/0) - 0.55) / 0.45) else 1), strikes, false, k.fade)
			M_arena_guanyin.drawGuanBody(nil, ctx, m.ax, m.ay, k.rise, k.fade)
			M_arena_guanyin.drawGuanArms(nil, ctx, m.ax, m.ay, M.game.time, (if (k.rise or 0/0) > 0.72 then 1 else 0), strikes, true, k.fade)
		end
	end

	-- After the lighting: its light, its halo - and the arms out, over everything, the hands coming down
	M.drawGuanLit = function(self, ctx)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") or not (f.guan and f.guan ~= 0 and f.guan ~= "") then
				continue
			end
			local m = f.guan
			local k = M.guanK(nil, m)
			M_arena_guanyin.drawGuanGlow(nil, ctx, m.ax, m.ay, k.rise, M.game.time, m.seed, k.fade)
			for _, a in JS.of(m.arms) do
				M_arena_guanyin.drawGuanStrikeGlow(nil, ctx, m.ax, m.ay, a, M.game.time)
			end
		end
	end

	-- ---------- the ice truck (fighter.js: updateTruck; its looks: icetruck.js) ----------
	-- In with the fighters, lit as they are: the truck - rolling out of its gate (only what's through it), driving, the
	-- driver in the window - and the wrecks of crashed ones flying apart.
	M.drawTrucks = function(self, ctx)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			local m = f.truck
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") or not (m and m ~= 0 and m ~= "") or m.phase ~= "call" and m.phase ~= "ride" then
				continue
			end
			M_arena_icetruck.drawIceTruck(nil, ctx, m.tx, m.ty, m.dir, (if m.phase == "ride" then m.tilt else 0), (m.tx or 0/0) / 7, (if m.inside and m.inside ~= 0 and m.inside ~= "" then f.parts.head else nil), M.game.time, (if m.phase == "call" then m.gx else nil))
		end
		for _, b in JS.nextItem, M.game.bursts, -1 do
			if b.kind == "truckwreck" then
				M_arena_icetruck.drawTruckWreck(nil, ctx, b.x, b.y, b.dir, b.t, b.life, b.seed)
			end
		end
	end

	-- After the lighting: the flare going up and its light hanging there; the faces dealt out to pick from; the gate; the
	-- sight on whoever it's after; the ice road, the headlight, the cold off it, speed streaking past; the frozen in their ice.
	M.drawTrucksLit = function(self, ctx)
		local t = M.game.time
		for _, f in JS.nextItem, M.game.fighters, -1 do
			local m = f.truck
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") or not (m and m ~= 0 and m ~= "") then
				continue
			end
			if m.phase == "flare" then
				M_arena_icetruck.drawFlareRise(nil, ctx, JS.add(f.x, m.fx), JS.add(f.y, m.fy), 150, (m.t or 0/0) / 0.6, t, m.seed)
			end
			if m.bx ~= nil and m.phase == "pick" then
				M_arena_icetruck.drawFlareLight(nil, ctx, m.bx, m.by, m.t, t, m.seed)
			end
			if m.bx ~= nil and m.phase == "call" then
				M_arena_icetruck.drawFlareLight(nil, ctx, m.bx, m.by, JS.add((if m.pt ~= nil then m.pt else 0), m.t), t, m.seed, math.max(0, 1 - (m.t or 0/0) / 0.95))
			end
			if m.phase == "pick" and m.pick and m.pick ~= 0 and m.pick ~= "" then
				local pin = (if f == M.player then M.game.cardPin and M.game.cardPin(M.game, f) else nil)
				M_arena_icetruck.drawTruckFan(nil, ctx, (if pin then pin.x else JS.add(f.x, m.pick.x)), (if pin then pin.y else JS.add(f.y, m.pick.y)), m.t, m.slots, m.foes, m.pick.hover, t)
				local h = m.foes[m.pick.hover]
				if JS.truthy(h and h.alive) then
					M_arena_icetruck.drawTruckLock(nil, ctx, h.x, h.y, t, 0.6)
				end
			end
			if m.phase == "call" or m.phase == "ride" then
				local gate = (if m.phase == "call" then 1 else math.max(0, 1 - (m.t or 0/0) / 0.45))
				if gate > 0 then
					M_arena_icetruck.drawIceGate(nil, ctx, m.gx, m.gy, (if m.phase == "call" then (m.t or 0/0) / 0.3 else 1), t, m.seed, gate)
				end
				if JS.truthy(m.target and m.target.alive) then
					M_arena_icetruck.drawTruckLock(nil, ctx, m.target.x, m.target.y, t)
				end
				M_arena_icetruck.drawIceTruckGlow(nil, ctx, m.tx, m.ty, m.dir, t, (if m.phase == "call" then math.min(1, (m.t or 0/0) / 0.4) else 1))
			end
			if m.phase == "ride" then
				M_arena_icetruck.drawIceRoad(nil, ctx, m.road, t)
				-- speed: streaks of frost blown back off it
				ctx:save()
				ctx.globalCompositeOperation = "lighter"
				for i = 0, 9 do
					local ph = math.fmod((t or 0/0) * 3 + i / 10, 1)
					local sx = (m.tx or 0/0) - (m.dir or 0/0) * (30 + ph * 60)
					local sy = (m.ty or 0/0) - 4 - math.fmod(i * 7, 38)
					ctx.globalAlpha = 0.5 * (1 - ph)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#a8dcff" else "#ffffff")
					ctx:fillRect(math.floor(sx - (if (m.dir or 0/0) > 0 then 8 else 0) + 0.5), math.floor(sy + 0.5), 8, 1)
				end
				ctx:restore()
			end
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and (f.iceT or 0/0) > 0 then
				M_arena_icetruck.drawIceBlock(nil, ctx, f.x, f.y, 1 - (f.iceT or 0/0) / 0.9, t, ((if f.nid ~= nil then f.nid else 1) or 0/0) * 1.7)
			end
		end
		for _, b in JS.nextItem, M.game.bursts, -1 do
			if b.kind == "truckwreck" and b.road and b.road ~= 0 and b.road ~= "" then
				M_arena_icetruck.drawIceRoad(nil, ctx, b.road, t, math.max(0, 1 - (b.t or 0/0) / ((b.life or 0/0) * 0.6)))
			end
		end
	end

	-- ---------- roar: the breath before it, and the afraid ----------
	-- After the lighting. Drawing the breath: the air streaking in to the mouth, the eyes lit red. Afraid: a cold dark
	-- glow round them, lines of dread hanging over the face, a shiver either side of the head, a drop of sweat running
	-- down - all fading as it wears off.
	M.drawRoar = function(self, ctx)
		local t = M.game.time
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") or JS.truthy(JS.get(f, "hidden", "get_hidden")) and not JS.truthy(JS.get(f, "seesThrough", "get_seesThrough")) or f.wraith and f.wraith ~= 0 and f.wraith ~= "" or f.phase and f.phase ~= 0 and f.phase ~= "" or f.jump and f.jump ~= 0 and f.jump ~= "" or JS.truthy(JS.get(f, "shade", "get_shade")) then
				continue
			end
			local hx = math.floor((f.x or 0/0) + 0.5)
			local hy = math.floor((JS.add(f.y, f.pose.head) or 0/0) + 0.5)
			local m = f.roarCast
			if m and m ~= 0 and m ~= "" then
				local k = math.min(1, (m.t or 0/0) / 0.4)
				local mx = hx + (f.facing or 0/0) * 6
				local my = hy - 15
				M_arena_pixfx.glowAt(nil, ctx, mx, my, 16 + 30 * k, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 110, 60, " .. JS.str(0.25 + 0.55 * k) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 40, 20, 0)", length = 2})), length = 2}))
				ctx:save()
				for i = 0, 15 do
					local a = i / 16 * 3.141592653589793 * 2 + (m.seed or 0/0)
					local d = (1 - math.fmod(k * 2.4 + i * 0.37, 1)) * 40 + 5
					ctx.globalAlpha = 0.5 + 0.5 * k
					for j = 0, 6 do
						ctx.fillStyle = (if j < 2 then "#ffffff" else (if JS.truthy(math.fmod(i, 3)) then "#ffb07a" else "#ff5a3a"))
						ctx:fillRect(math.floor(mx + math.cos((a or 0/0)) * (d + j * 1.5) + 0.5), math.floor(my + math.sin((a or 0/0)) * (d + j * 1.5) * 0.8 + 0.5), 1, 1)
					end
				end
				-- the eyes, lit
				ctx.globalAlpha = 0.6 + 0.4 * k
				ctx.fillStyle = "#ff3a2a"
				for _, ex in JS.nextItem, JS.arr({[0] = 4, 9, length = 2}), -1 do
					ctx:fillRect(hx + (if (f.facing or 0/0) > 0 then (ex or 0/0) - 6 else 6 - (ex or 0/0) - 1), hy - 17, 2, 1)
				end
				ctx:restore()
			end
			if (f.fearT or 0/0) > 0 then
				local k = math.min(1, (f.fearT or 0/0) / 0.4)
				local x = hx
				local top = hy - 30
				M_arena_pixfx.glowAt(nil, ctx, x, (f.y or 0/0) - 14, 26, JS.arr({[0] = JS.arr({[0] = 0, "rgba(120, 50, 190, " .. JS.str((0.45 + 0.15 * math.sin((t or 0/0) * 12)) * k) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 20, 100, 0)", length = 2})), length = 2}))
				ctx:save()
				ctx.globalAlpha = k
				-- lines of dread, hanging over the face
				ctx.fillStyle = "#3a1a5a"
				for i = 0, 3 do
					local lx = x + (if (f.facing or 0/0) > 0 then 1 + i * 2 else (-2) - i * 2)
					local len = 3 + math.fmod(i * 7 + math.floor((t or 0/0) * 6), 3)
					ctx:fillRect(lx, hy - 23, 1, len)
				end
				-- the shiver, either side of the head: zigzags, flickering
				local sh = math.fmod(math.floor((t or 0/0) * 20), 2)
				for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
					for j = 0, 3 do
						ctx.fillStyle = (if JS.truthy(math.fmod(j, 2)) then "#a88aff" else "#efe6ff")
						ctx:fillRect(x + (side or 0/0) * (12 + math.fmod(j + sh, 2) * 2), top + 3 + j * 3, 2, 2)
					end
				end
				-- over the head: a dread mark, wobbling - a jagged purple scribble
				local wob = math.floor(math.sin((t or 0/0) * 9) * 1 + 0.5)
				ctx.fillStyle = "#c070ff"
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -3, 0, length = 2}), JS.arr({[0] = -2, -1, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, -1, length = 2}), JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = 2, -1, length = 2}), (JS.arr({[0] = 3, 0, length = 2})), length = 7}), -1 do
					local dx, dy = _v[0], _v[1]
					ctx:fillRect((x + (dx or 0/0) or 0/0) + wob, top - 5 + (dy or 0/0), 1, 1)
				end
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(x + wob, top - 6, 1, 1)
				-- a drop of sweat, running down the side of the head
				local run = math.fmod((t or 0/0) * 0.9, 1)
				local sx = x - (f.facing or 0/0) * 9
				local sy = top + 4 + math.floor(run * 10 + 0.5)
				ctx.fillStyle = "#8ad8ff"
				ctx:fillRect(sx, sy, 1, 1)
				ctx:fillRect(sx - 1, sy + 1, 3, 2)
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(sx - 1, sy + 1, 1, 1)
				ctx:restore()
			end
		end
	end

	-- The picture of a thing adapted to (or being): the gun that did it, the skill's own, a blade, a grenade, a drum.
	M.harmIcon = function(self, h)
		if not JS.truthy(h and h.key) then
			return nil
		end
		local kind, k
		do
			local _t1 = JS.iterable(JS.S.split(h.key, ":"))
			kind = _t1[0]
			k = _t1[1]
		end
		if (kind == "gun" or h.key == "thrown") and h.ref and h.ref ~= 0 and h.ref ~= "" and JS.truthy(M_combat_weapons.WEAPONS[h.ref]) then
			return M.iconOf(nil, h.ref)
		end
		if kind == "skill" then
			local _t2 = M.SKILL_INFO:find(function(_, s) return s.key == k end)
			return (_t2 and _t2.img) or nil
		end
		if h.key == "melee" then
			local _t4 = h.ref
			if h.ref and h.ref ~= 0 and h.ref ~= "" and h.ref == h.ref then
				local _t3 = M_combat_melee.MELEE[h.ref]
				_t4 = _t3 and _t3.img
			end
			return (if _t4 and _t4 ~= 0 and _t4 ~= "" and _t4 == _t4 then _t4 else nil)
		end
		if h.key == "grenade" then
			return M.NADES
		end
		if h.key == "barrel" then
			return M.BARREL_ICON
		end
		return nil
	end

	-- The skill box's line, ready: what Q would adapt to now.
	M.adaptHint = function(self, f)
		local h = f.lastHarm
		if h and h ~= 0 and h ~= "" and (M.game.time or 0/0) - (h.at or 0/0) <= 8 and not JS.truthy(f:adaptedTo(h.key)) then
			return "Q: ADAPT TO " .. JS.str(M_arena_adapt.harmName(nil, h.key))
		end
		return "READY  -  NOTHING NEW TO ADAPT TO"
	end

	-- (a picture, in the world, no wider than w, centred on (x, y))
	M.worldIcon = function(self, ctx, img, x, y, w)
		local res = (if img.res ~= nil then img.res else 1)
		local iw = (img.width or 0/0) / (res or 0/0)
		local ih = (img.height or 0/0) / (res or 0/0)
		local sc = math.min(1, (w or 0/0) / iw)
		ctx:drawImage(img, math.floor((x or 0/0) - iw * sc / 2 + 0.5), math.floor((y or 0/0) - ih * sc / 2 + 0.5), math.floor(iw * sc + 0.5), math.floor(ih * sc + 0.5))
	end

	-- After the lighting: the wheel over the head of whoever has it - lying flat, turned a notch for each thing adapted
	-- to, spinning while it adapts, flaring when something it's adapted to comes at them - and over that, while it
	-- adapts and a moment after, the wheel face on, the thing in the middle of it, its name.
	M.drawAdapt = function(self, ctx)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") or JS.get(f, "usingSkill", "get_usingSkill") ~= "adapt" and not JS.truthy(f.adapted and JS.len(f.adapted)) then
				continue
			end
			if JS.truthy(JS.get(f, "hidden", "get_hidden")) and not JS.truthy(JS.get(f, "seesThrough", "get_seesThrough")) or f.wraith and f.wraith ~= 0 and f.wraith ~= "" or f.phase and f.phase ~= 0 and f.phase ~= "" or f.jump and f.jump ~= 0 and f.jump ~= "" or JS.truthy(JS.get(f, "shade", "get_shade")) then
				continue
			end
			local x = math.floor((f.x or 0/0) + 0.5)
			local y = math.floor((JS.add(f.y, f.pose.head) or 0/0) - 33 + 0.5)
			local m = f.adaptCast
			local flare = math.max(0, 1 - ((M.game.time or 0/0) - ((if f.adaptFlashAt ~= nil then f.adaptFlashAt else -9) or 0/0)) / 0.35)
			local k = (if m and m ~= 0 and m ~= "" then math.min(1, (m.t or 0/0) / 1.2) else 0)
			local light = math.max(flare, (if m and m ~= 0 and m ~= "" then 0.3 + 0.5 * k else 0))
			M_arena_pixfx.glowAt(nil, ctx, x, y, 16 + 10 * light, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 215, 120, " .. JS.str(0.18 + 0.4 * light) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 190, 80, 0)", length = 2})), length = 2}))
			M_arena_adapt.drawWheel(nil, ctx, x, y, 8, f:wheelAngle(), 0.34, light)
			if m and m ~= 0 and m ~= "" or f.adaptPop and f.adaptPop ~= 0 and f.adaptPop ~= "" then
				M.drawAdaptPop(nil, ctx, f, x, y - 44)
			end
		end
	end

	M.drawAdaptPop = function(self, ctx, f, x, y)
		local m = f.adaptCast
		local p = f.adaptPop
		local key = (if m and m ~= 0 and m ~= "" then m.key else p.key)
		local ref = (if m and m ~= 0 and m ~= "" then m.ref else p.ref)
		local k = (if m and m ~= 0 and m ~= "" then math.min(1, (m.t or 0/0) / 1.2) else 1)
		local after = (if p and p ~= 0 and p ~= "" and not (m and m ~= 0 and m ~= "") then p.t else 0)
		local a = (if m and m ~= 0 and m ~= "" then math.min(1, (m.t or 0/0) / 0.12) else math.max(0, 1 - math.max(0, (after or 0/0) - 0.8) / 0.6))
		if a <= 0 then
			return
		end
		local rise = (if m and m ~= 0 and m ~= "" then math.floor((1 - math.min(1, (m.t or 0/0) / 0.18)) * 8 + 0.5) else 0)
		local yy = (y or 0/0) + rise
		ctx:save()
		ctx.globalAlpha = a
		M_arena_pixfx.glowAt(nil, ctx, x, yy, 40, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 220, 130, " .. JS.str((if m and m ~= 0 and m ~= "" then 0.25 + 0.3 * k else 0.6 * math.max(0, 1 - (after or 0/0) * 1.5))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 190, 80, 0)", length = 2})), length = 2}))
		-- behind it: a dark disc, for the thing to read against
		ctx.fillStyle = "rgba(14, 9, 3, 0.78)"
		for j = -12, 12 do
			local w = math.floor(math.sqrt(144 - j * j) + 0.5)
			ctx:fillRect((x or 0/0) - w, (yy or 0/0) + j, w * 2 + 1, 1)
		end
		M_arena_adapt.drawWheel(nil, ctx, x, yy, 15, (f:wheelAngle() or 0/0) * (if m and m ~= 0 and m ~= "" then 1 else 1), 1, (if m and m ~= 0 and m ~= "" then 0.25 + 0.55 * k * k else math.max(0, 1 - (after or 0/0) * 2.5)))
		-- how far it's got: a ring of light filling round it
		ctx.fillStyle = "#fff0b0"
		if m and m ~= 0 and m ~= "" then
			M_arena_pixfx.pixArc(nil, ctx, x, yy, 21, 21, 0, -1.5707963267948966, (-1.5707963267948966) + 6.283185307179586 * k)
		end
		-- the thing, in the middle
		local img = M.harmIcon(nil, {key = key, ref = ref})
		ctx.fillStyle = "#0e0903"
		for j = -7, 7 do
			local w = math.floor(math.sqrt(49 - j * j) + 0.5)
			ctx:fillRect((x or 0/0) - w, (yy or 0/0) + j, w * 2 + 1, 1)
		end
		if img and img ~= 0 and img ~= "" then
			M.worldIcon(nil, ctx, img, x, yy, 13)
		end
		-- and its name, under it; over it, what's happening
		local name = M_arena_adapt.harmName(nil, key)
		local top = (if m and m ~= 0 and m ~= "" then "ADAPTING" else "ADAPTED")
		M_ui_font.drawText(nil, ctx, top, math.floor((x or 0/0) - (M_ui_font.textWidth(nil, top) or 0/0) / 2 + 0.5), (yy or 0/0) - 31, 1, (if m and m ~= 0 and m ~= "" then "#ffe8a8" else "#ffffff"))
		M_ui_font.drawText(nil, ctx, name, math.floor((x or 0/0) - (M_ui_font.textWidth(nil, name) or 0/0) / 2 + 0.5), (yy or 0/0) + 23, 1, "#ffd27a")
		ctx:restore()
	end
end
local function run()

end
return hoist, run
end
