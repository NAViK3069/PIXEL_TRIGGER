-- arena/main.js, part 2 of 4: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/main.js"]
local M_ui_kit = R["ui/kit.js"]
local M_arena_fighter = R["arena/fighter.js"]
local M_combat_weapons = R["combat/weapons.js"]
local M_arena_maps = R["arena/maps.js"]
local M_arena_level = R["arena/level.js"]
local M_arena_lobby = R["arena/lobby.js"]
local M_arena_props = R["arena/props.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_arena_skins = R["arena/skins.js"]
local M_combat_melee = R["combat/melee.js"]
local M_combat_gunart = R["combat/gunart.js"]
local M_arena_online = R["arena/online.js"]
local M_arena_skillfx = R["arena/skillfx.js"]
local M_arena_ai = R["arena/ai.js"]
local M_ui_font = R["ui/font.js"]
local M_arena_swords = R["arena/swords.js"]
local M_arena_goldfx = R["arena/goldfx.js"]
local M_arena_visor = R["arena/visor.js"]
local M_arena_cloakfx = R["arena/cloakfx.js"]
local M_arena_adapt = R["arena/adapt.js"]
local M_arena_sound = R["arena/sound.js"]
local function hoist()
	-- Under your card, top left: what you're adapted to (the oldest first: the one a new one would push out), and what
	-- you're adapting to now.
	M.drawAdaptHud = function(self, ctx, u, top)
		local f = M.player
		if M_arena_online.online.watching or not (f and f ~= 0 and f ~= "") or JS.get(f, "usingSkill", "get_usingSkill") ~= "adapt" and not JS.truthy(f.adapted and JS.len(f.adapted)) then
			return
		end
		local list = (if f.adapted ~= nil then f.adapted else JS.arr({length = 0}))
		local m = f.adaptCast
		local x0 = 6 * (u or 0/0) + (G.hostSafe(nil, -1) or 0/0)
		local rowH = 13 * (u or 0/0)
		local rows = (JS.len(list) or 0/0) + (if m and m ~= 0 and m ~= "" then 1 else 0)
		local w = 112 * (u or 0/0)
		local h = 13 * (u or 0/0) + math.max(1, (rows or 0/0)) * rowH + 2 * (u or 0/0)
		local y = (top or 0/0) + 3 * (u or 0/0)
		M.kit:rect(x0, y, w, h, "rgba(8, 7, 4, 0.72)")
		M.kit:rect(x0, y, w, u, "#c9a83a")
		-- the wheel, and how many
		local flare = math.max(0, 1 - ((M.game.time or 0/0) - ((if f.adaptFlashAt ~= nil then f.adaptFlashAt else -9) or 0/0)) / 0.35)
		ctx:save()
		ctx:translate((x0 or 0/0) + 9 * (u or 0/0), (y or 0/0) + 7 * (u or 0/0))
		ctx:scale((u or 0/0) * 0.5, (u or 0/0) * 0.5)
		M_arena_adapt.drawWheel(nil, ctx, 0, 0, 9, f:wheelAngle(), 1, math.max(flare, (if m and m ~= 0 and m ~= "" then 0.5 else 0)))
		ctx:restore()
		M.kit:text("ADAPTED", (x0 or 0/0) + 19 * (u or 0/0), (y or 0/0) + 3 * (u or 0/0), {small = true, color = "#ffd27a"})
		M.kit:text(JS.str(JS.len(list)) .. "/" .. JS.str(3), ((x0 or 0/0) + w or 0/0) - 4 * (u or 0/0), (y or 0/0) + 3 * (u or 0/0), {small = true, color = (if (JS.len(list) or 0/0) >= 3 then "#ffb070" else M_ui_kit.K.muted), align = "right"})
		y = (y or 0/0) + 13 * (u or 0/0)
		if not (rows and rows ~= 0 and rows ~= "") then
			M.kit:text("NOTHING YET", (x0 or 0/0) + 6 * (u or 0/0), (y or 0/0) + 3 * (u or 0/0), {small = true, color = M_ui_kit.K.faint})
		end
		list:forEach(function(_, a, i)
				local out = (JS.len(list) or 0/0) >= 3 and i == 0
				local img = M.harmIcon(nil, a)
				M.kit:rect((x0 or 0/0) + 4 * (u or 0/0), JS.add(y, u), 11 * (u or 0/0), 11 * (u or 0/0), (if out then "#3a2e14" else "#5a4418"))
				M.kit:rect((x0 or 0/0) + 5 * (u or 0/0), (y or 0/0) + 2 * (u or 0/0), 9 * (u or 0/0), 9 * (u or 0/0), "#120d05")
				if img and img ~= 0 and img ~= "" then
					M.kit:icon(img, (x0 or 0/0) + 5 * (u or 0/0), (y or 0/0) + 2 * (u or 0/0), 9 * (u or 0/0))
				end
				M.kit:text(M_arena_adapt.harmName(nil, a.key), (x0 or 0/0) + 18 * (u or 0/0), (y or 0/0) + 4 * (u or 0/0), {small = true, color = (if out then "#a89060" else "#fff0c8")})
				y = (y or 0/0) + rowH
			end)
		if m and m ~= 0 and m ~= "" then
			local k = math.min(1, (m.t or 0/0) / 1.2)
			local pulse = 0.6 + 0.4 * math.sin((M.game.time or 0/0) * 12)
			local img = M.harmIcon(nil, m)
			ctx.globalAlpha = pulse
			M.kit:rect((x0 or 0/0) + 4 * (u or 0/0), JS.add(y, u), 11 * (u or 0/0), 11 * (u or 0/0), "#ffd27a")
			ctx.globalAlpha = 1
			M.kit:rect((x0 or 0/0) + 5 * (u or 0/0), (y or 0/0) + 2 * (u or 0/0), 9 * (u or 0/0), 9 * (u or 0/0), "#120d05")
			if img and img ~= 0 and img ~= "" then
				M.kit:icon(img, (x0 or 0/0) + 5 * (u or 0/0), (y or 0/0) + 2 * (u or 0/0), 9 * (u or 0/0))
			end
			M.kit:text(M_arena_adapt.harmName(nil, m.key), (x0 or 0/0) + 18 * (u or 0/0), (y or 0/0) + 2 * (u or 0/0), {small = true, color = "#ffe8a8"})
			M.kit:rect((x0 or 0/0) + 18 * (u or 0/0), (y or 0/0) + 9 * (u or 0/0), 86 * (u or 0/0), 2 * (u or 0/0), "#2a2210")
			M.kit:rect((x0 or 0/0) + 18 * (u or 0/0), (y or 0/0) + 9 * (u or 0/0), math.floor(86 * k + 0.5) * (u or 0/0), 2 * (u or 0/0), "#ffd27a")
		end
	end

	M.drawSande = function(self, ctx)
		local users = M.sandeUsers(nil)
		local trails = M.game.fighters:filter(function(_, f) return f._sandeTrail and JS.len(f._sandeTrail.items) end)
		if not (users.length and users.length ~= 0 and users.length == users.length) and not (trails.length and trails.length ~= 0 and trails.length == trails.length) then
			M.sandeOut = math.max(0, M.sandeOut - 0.08333333333333333)
			if not (M.sandeOut and M.sandeOut ~= 0 and M.sandeOut == M.sandeOut) then
				return
			end
		end
		if users.length and users.length ~= 0 and users.length == users.length then
			M.sandeOut = 1
		end
		local lead = users:reduce(function(_, a, f) return (if not (a and a ~= 0 and a ~= "") or (f.sande.age or 0/0) < (a.sande.age or 0/0) then f else a) end, nil)
		local age
		do
			local _t1 = lead and lead.sande.age
			age = (if _t1 ~= nil then _t1 else 9)
		end
		local rampIn = math.min(1, (age or 0/0) / 0.14)
		local rampOut = (if lead and lead ~= 0 and lead ~= "" then math.min(1, (lead.sande.t or 0/0) / 0.18) else 0)
		local k = (if users.length and users.length ~= 0 and users.length == users.length then rampIn * math.max(rampOut, (if users.length > 1 then 1 else rampOut)) else M.sandeOut)
		local v = ctx:getTransform()
		local sx = (if lead and lead ~= 0 and lead ~= "" then (v.a or 0/0) * (lead.x or 0/0) + (v.e or 0/0) else 0)
		local sy = (if lead and lead ~= 0 and lead ~= "" then (v.d or 0/0) * ((lead.y or 0/0) - 14) + (v.f or 0/0) else 0)
		M_arena_skillfx.drawSandeScreen(nil, ctx, ctx.canvas, k, age, (G.performance:now() or 0/0) / 1000, sx, sy)
		if not (users.length and users.length ~= 0 and users.length == users.length) then
			M.sandeOut = math.max(0, M.sandeOut - 0.08333333333333333)
		end
		G.hostPhase(nil, "post")
		-- (theirs - and anyone adapted to it, moving in it too: their after-images, and them in full colour over the wash)
		local moving = M.game.fighters:filter(function(_, f)
				return (if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then (if f.sande and f.sande ~= 0 and f.sande ~= "" and f.sande == f.sande then f.sande else JS.get(f, "sandeWalk", "get_sandeWalk")) else f.alive)
			end)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if JS.truthy(f._sandeTrail and JS.len(f._sandeTrail.items)) or f.sande and f.sande ~= 0 and f.sande ~= "" or JS.truthy(JS.get(f, "sandeWalk", "get_sandeWalk")) then
				if f.alive and f.alive ~= 0 and f.alive ~= "" and (not JS.truthy(JS.get(f, "hidden", "get_hidden")) or f == M.player) then
					f:drawSandeTrail(ctx)
				end
			end
		end
		for _, f in JS.nextItem, moving, -1 do
			if not JS.truthy(JS.get(f, "hidden", "get_hidden")) or f == M.player then
				f:draw(ctx)
			end
		end
	end

	-- You, cloaked with the stab still to use: the foe nearest you, which way they're facing and where their back is, and
	-- the reach of your stab round them, clearer the closer you get (see cloakfx.js). Only you see it.
	M.drawCloakSense = function(self, ctx)
		local f = M.player
		local k = f and f.cloak
		if not JS.truthy(f and f.alive) or not (k and k ~= 0 and k ~= "") or k.out and k.out ~= 0 and k.out ~= "" or k.used and k.used ~= 0 and k.used ~= "" or M_arena_online.online.watching then
			return
		end
		local v = nil
		local d = 230
		for _, o in JS.nextItem, M.game.fighters, -1 do
			if o == f or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not M.game:foes(f, o) or JS.truthy(JS.get(o, "hidden", "get_hidden")) and not JS.truthy(JS.get(o, "glimpsed", "get_glimpsed")) then
				continue
			end
			local od = JS.hypot((o.x or 0/0) - (f.x or 0/0), (o.y or 0/0) - (f.y or 0/0))
			if od < d then
				d = od
				v = o
			end
		end
		if v and v ~= 0 and v ~= "" then
			M_arena_cloakfx.drawStabRing(nil, ctx, v.x, (v.y or 0/0) - 14, (if v.facing and v.facing ~= 0 and v.facing ~= "" and v.facing == v.facing then v.facing else 1), d, 64, ((f.x or 0/0) - (v.x or 0/0)) * ((if v.facing and v.facing ~= 0 and v.facing ~= "" and v.facing == v.facing then v.facing else 1) or 0/0) < 0, M.game:los(f.x, (f.y or 0/0) - 14, v.x, (v.y or 0/0) - 14), M.game.time)
		end
	end

	-- Holding the skill thief: the one Q would hack now, marked, with what it'd take over them (faint while it's waiting).
	M.drawStealMarks = function(self, ctx)
		local f = M.player
		if not JS.truthy(f and f.alive) or JS.get(f, "usingSkill", "get_usingSkill") ~= "steal" or f.steal and f.steal ~= 0 and f.steal ~= "" or M_arena_online.online.watching or not (JS.arr({[0] = "fight", "end", "training", length = 3})):includes(M.state) then
			return
		end
		local list = f:stealable()
		if not (JS.len(list) and JS.len(list) ~= 0 and JS.len(list) ~= "") then
			return
		end
		local ready = (f.skillCD or 0/0) <= 0 and not ((f.hackedT or 0/0) > 0)
		local pick = f:stealTarget({target = (if M.input.mouse.active then M.mouseWorld(nil) else nil)}, list)
		if pick and pick ~= 0 and pick ~= "" then
			M_arena_skillfx.drawStealMark(nil, ctx, pick.x, (pick.y or 0/0) - 14, true, ready, M.game.time)
		end
		if pick and pick ~= 0 and pick ~= "" and ready then
			local only = JS.get(pick, "usingSkill", "get_usingSkill") == "steal" or JS.get(pick, "usingSkill", "get_usingSkill") == "grapple"
			local info = M.SKILL_INFO:find(function(_, k) return k.key == JS.get(pick, "usingSkill", "get_usingSkill") end)
			local text = (if only then "Q: HACK ONLY" else "Q: " .. JS.str((info and info.name) or JS.S.toUpperCase(JS.get(pick, "usingSkill", "get_usingSkill"))))
			M_ui_font.drawText(nil, ctx, text, math.floor((pick.x or 0/0) - (M_ui_font.textWidth(nil, text) or 0/0) / 2 + 0.5), math.floor((pick:labelY(8) or 0/0) + 0.5), 1, (info and info.color) or "#ff6ad8", "#12041a")
		end
	end

	-- The target lock's mark on whoever's locked, for all to see: the line to them, the mark round them, a word over them.
	M.drawLocks = function(self, ctx)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			local m = f.lockOn
			local v = m and m.target
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") or not JS.truthy(v and v.alive) or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or JS.truthy(JS.get(v, "stealthed", "get_stealthed")) then
				continue
			end
			local y = (v.y or 0/0) - 14
			M_arena_visor.drawLockBeam(nil, ctx, f.x, (f.y or 0/0) - 17, v.x, y, M.game.time)
			M_arena_visor.drawLockMark(nil, ctx, ctx, v.x, y, m.acq, m.t, M.game.time)
			if (m.acq or 0/0) > 0.2 and (m.t or 0/0) > 0.6 then
				M_ui_font.drawText(nil, ctx, "LOCKED", math.floor((v.x or 0/0) - (M_ui_font.textWidth(nil, "LOCKED") or 0/0) / 2 + 0.5), math.floor((v:labelY(7) or 0/0) + 0.5), 1, "#ff6a75", "#2a060c")
			end
		end
	end

	-- After the lighting, over everything: the swords in flight and the bursts where they land.
	M.drawSwordsOnTop = function(self, ctx)
		for _, d in JS.nextItem, M.game.swordSets, -1 do
			for _, s in JS.of(d.swords) do
				if s.state ~= "out" then
					continue
				end
				M_arena_swords.drawSwordTrail(nil, ctx, s.x, s.y, s.ang)
				M_arena_swords.drawSword(nil, ctx, ctx, s.x, s.y, s.ang, M.game.time, JS.add(d.seed, s.i), {hot = 0.5})
			end
		end
		for _, p in JS.nextItem, M.game.punches, -1 do
			M_arena_swords.drawStab(nil, ctx, ctx, p.x, p.y, (p.t or 0/0) / 0.45, M.game.time, p.seed, p.ax, p.ay)
		end
	end

	M.cutSpheres = function(self)
		return M.game.fighters:filter(function(_, f)
			return (if f.jc and f.jc ~= 0 and f.jc ~= "" and f.jc == f.jc then f.jc.phase == "cut" or f.jc.phase == "end" and not (f.jc.broke and f.jc.broke ~= 0 and f.jc.broke ~= "") else f.jc)
		end):map(function(_, f) return f.jc end)
	end

	M.bendShot = function(self, b, dt)
		for _, o in JS.nextItem, M.game.galaxies, -1 do
			if (o.t or 0/0) >= 1.5 then
				continue
			end
			local ex = (o.x or 0/0) - (b.x or 0/0)
			local ey = (o.y or 0/0) - (b.y or 0/0)
			local d = JS.hypot(ex, ey)
			if d > 150 or d < 16.799999999999997 then
				continue
			end
			local k = 1 - d / 150
			local w = 12 * k * k * math.min(1, (o.t or 0/0) / 0.44999999999999996) * (dt or 0/0)
			local a = math.atan2((b.vy or 0/0), (b.vx or 0/0))
			local to = math.atan2(ey, ex)
			local turn = math.max(-w, math.min(w, math.atan2(math.sin(to - a), math.cos(to - a))))
			local na = a + turn
			b.vx = math.cos(na) * (b.speed or 0/0)
			b.vy = math.sin(na) * (b.speed or 0/0)
		end
	end

	M.updateBullets = function(self, dt)
		local fx = M.game.fx
		local spheres = M.cutSpheres(nil)
		for _, b in JS.nextItem, M.game.bullets, -1 do
			if b.dead and b.dead ~= 0 and b.dead ~= "" and b.violet and b.violet ~= 0 and b.violet ~= "" and b.x0 ~= nil then
				M.game.bursts:push({
							kind = "vtrace",
							x0 = b.x0,
							y0 = b.y0,
							x = b.x,
							y = b.y,
							t = 0,
							seed = ((if b.id ~= nil then b.id else 0) or 0/0) * 3.1,
						})
			end
		end
		M.game.bullets = M.game.bullets:filter(function(_, b) return not (b.dead and b.dead ~= 0 and b.dead ~= "") end)
		do
			for _, b in JS.nextItem, M.game.bullets, -1 do
				if M.game.galaxies.length and M.game.galaxies.length ~= 0 and M.game.galaxies.length == M.game.galaxies.length then
					M.bendShot(nil, b, dt)
				end
				if b.violet and b.violet ~= 0 and b.violet ~= "" and (b.travelled or 0/0) > 4 then
					M.game.fx:motes((b.x or 0/0) - (b.vx or 0/0) * (dt or 0/0) * math.random(), (b.y or 0/0) - (b.vy or 0/0) * (dt or 0/0) * math.random(), 2, JS.arr({[0] = "#c09aff", "#ffd25a", "#ffffff", "#e8d8ff", length = 4}))
				end
				local dist = (b.speed or 0/0) * (dt or 0/0)
				local n = math.ceil(dist / 3)
				local sx = (b.vx or 0/0) * (dt or 0/0) / n
				local sy = (b.vy or 0/0) * (dt or 0/0) / n
				local dx = (b.vx or 0/0) / (b.speed or 0/0)
				local dy = (b.vy or 0/0) / (b.speed or 0/0)
				do
					local i = 0
					while i < n and not (b.dead and b.dead ~= 0 and b.dead ~= "") do
						do
							b.x = (b.x or 0/0) + sx
							b.y = (b.y or 0/0) + sy
							if spheres.length and spheres.length ~= 0 and spheres.length == spheres.length and spheres:some(function(_, m) return JS.hypot((b.x or 0/0) - (m.x or 0/0), (b.y or 0/0) - (m.y or 0/0)) < 46 end) then
								b.dead = true
								fx:sparks(b.x, b.y, 3, -dx, -dy, "#9ae8ff")
								break
							end
							b.left = (b.left or 0/0) - dist / n
							b.travelled = (b.travelled or 0/0) + dist / n
							if (b.left or 0/0) <= 0 then
								b.dead = true
								break
							end
							if M.level:solidAt(b.x, b.y) then
								b.dead = true
								fx:impact((b.x or 0/0) - dx * 2, (b.y or 0/0) - dy * 2, -dx, -dy)
								M.game.lights:flash(b.x, b.y, 18, "255, 210, 150", 0.05)
								break
							end
							local lamp = M.game.lights:hitLamp(b.x, b.y)
							if lamp and lamp ~= 0 and lamp ~= "" then
								fx:sparks(lamp.x, lamp.y, 14, dx, 1, "#fff6d0")
								M.game.lights:flash(lamp.x, lamp.y, 60, "255, 240, 200", 0.12)
							end
							for _, p in JS.nextItem, M.game.props, -1 do
								if p.dead and p.dead ~= 0 and p.dead ~= "" or not JS.truthy(p:contains(b.x, b.y)) then
									continue
								end
								M.game:damageProp(p, b.dmg, b.owner, dx * (b.dmg or 0/0) * 1.2, -8)
								fx:impact((b.x or 0/0) - dx * 2, (b.y or 0/0) - dy * 2, -dx, -dy)
								b.dead = true
								break
							end
							if b.dead and b.dead ~= 0 and b.dead ~= "" then
								break
							end
							do
								for _, o in JS.nextItem, M.game.fighters, -1 do
									if o == b.owner or not (o.alive and o.alive ~= 0 and o.alive ~= "") or JS.truthy(b.done:has(o)) or not M.game:foes(b.owner, o) then
										continue
									end
									-- deflect's field: a shot reaching it, from any side, goes back along their aim, as hard as it came, theirs now
									if (o.deflect and o.deflect.phase) == "guard" and JS.hypot((b.x or 0/0) - (o.x or 0/0), (b.y or 0/0) - ((o.y or 0/0) - 14)) < 26 then
										local m = o.deflect
										b.dead = true
										m.spark = 1
										m.ripples:push({a = math.atan2((b.y or 0/0) - ((o.y or 0/0) - 14), (b.x or 0/0) - (o.x or 0/0)), t = 1})
										if (JS.len(m.ripples) or 0/0) > 5 then
											m.ripples:shift()
										end
										fx:sparks(b.x, b.y, 6, -dx, -dy, "#7affd0")
										M.game.lights:flash(b.x, b.y, 40, "90, 255, 190", 0.08)
										M.game:fireBullet(o, (o.x or 0/0) + math.cos((o.aim or 0/0)) * 28, (o.y or 0/0) - 14 + math.sin((o.aim or 0/0)) * 28, JS.add(o.aim, M.rand(nil, -0.02, 0.02)), b.speed, b.dmg, math.max(320, (JS.add(b.travelled, b.left) or 0/0)), b.pierce, b.far, "skill:deflect", "deflect")
										break
									end
									-- (online, a player's shot: tested against where they saw this one when they fired - see pastOf)
									local seen = (if b.rw and b.rw ~= 0 and b.rw ~= "" then M.game.pastOf and M.game.pastOf(M.game, o, b.rw) else nil)
									local part = (if seen and seen ~= 0 and seen ~= "" then o:hitPart((JS.add(b.x, o.x) or 0/0) - (seen.x or 0/0), (JS.add(b.y, o.y) or 0/0) - (seen.y or 0/0)) else o:hitPart(b.x, b.y))
									if not (part and part ~= 0 and part ~= "") then
										continue
									end
									b.done:add(o)
									if (o.shield or 0/0) > 0 or (o.guardT or 0/0) > 0 then
										fx:sparks(b.x, b.y, 4, -dx, -dy, "#8ff0ff")
										b.dead = true
										break
									end
									local head = part == "head"
									local shielded = not not (o.barrier and o.barrier ~= 0 and o.barrier ~= "")
									o.hitHow = nil
									o.hitSrc = b.src
									o.hitRef = b.ref
									-- weaker the further it's come: full to a third of its range, down to its gun's `far` at the end, the shove with it
									local spent = (b.travelled or 0/0) / math.max(1, (JS.add(b.travelled, b.left) or 0/0))
									local hit
									do
										local _t2 = (b.dmg or 0/0) * (if spent < 0.33 then 1 else 1 + (((if b.far ~= nil then b.far else 1) or 0/0) - 1) * ((spent - 0.33) / 0.67))
										local _t1 = b.owner and b.owner.cardPower and b.owner.cardPower(b.owner, "red")
										hit = _t2 * (1 + 0.15 * ((if _t1 ~= nil then _t1 else 0) or 0/0))
									end
									if not JS.truthy(o:hurt(hit, b.owner, dx * hit * 2.2, dy * hit * 1.2 - 15, head)) then
										continue
									end
									if not shielded then
										fx:blood(b.x, b.y, (if head then 10 else 6), dx, dy)
									end
									if o == M.player then
										M.renderer:kick(dx * 3, dy * 3)
									end
									if (b.pierce or 0/0) > 0 then
										b.pierce = (b.pierce or 0/0) - 1
									else
										b.dead = true
										break
									end
								end
							end
						end
						i = i + 1
					end
				end
			end
		end
	end

	M.updateGrenades = function(self, dt)
		local fx = M.game.fx
		for _, g in JS.nextItem, M.game.grenades, -1 do
			g.t = (g.t or 0/0) - (dt or 0/0)
			g.age = JS.add(g.age, dt)
			-- an impact grenade: off the moment it touches a fighter
			if g.kind == "impact" and (g.age or 0/0) > 0.08 then
				for _, o in JS.nextItem, M.game.fighters, -1 do
					if o.alive and o.alive ~= 0 and o.alive ~= "" and o ~= g.owner and math.abs((o.x or 0/0) - (g.x or 0/0)) < 7 and (g.y or 0/0) > (o.y or 0/0) - 28 and (g.y or 0/0) < ((o.y or 0/0) + 2 or 0/0) then
						g.t = 0
					end
				end
			end
			g.vy = (g.vy or 0/0) + 700 * (dt or 0/0)
			g.rot = (g.rot or 0/0) + (g.vrot or 0/0) * (dt or 0/0)
			local solidOrProp = function(_, x, y)
						return M.level:solidAt(x, y) or (M.game.props:some(function(_, p)
								return not (p.dead and p.dead ~= 0 and p.dead ~= "") and (x or 0/0) > (JS.get(p, "box", "get_box").l or 0/0) and (x or 0/0) < (JS.get(p, "box", "get_box").r or 0/0) and (y or 0/0) > (JS.get(p, "box", "get_box").t or 0/0) and (y or 0/0) < (JS.get(p, "box", "get_box").b or 0/0)
							end))
					end
			local nx = (g.x or 0/0) + (g.vx or 0/0) * (dt or 0/0)
			if solidOrProp(nil, nx, g.y) then
				g.vx = (g.vx or 0/0) * (-0.45)
				g.vrot = (g.vrot or 0/0) * (-0.6)
				if g.kind == "impact" and (g.age or 0/0) > 0.08 then
					g.t = 0
				end
			else
				g.x = nx
			end
			local ny = (g.y or 0/0) + (g.vy or 0/0) * (dt or 0/0)
			local landed = false
			if (g.vy or 0/0) > 0 then
				local cy0 = math.floor((g.y or 0/0) / 16)
				local cy1 = math.floor((ny or 0/0) / 16)
				for cy = cy0, cy1 do
					local v = M.level:get(math.floor((g.x or 0/0) / 16), cy)
					if (v == 1 or v == 2 or v == 4) and cy * 16 >= (g.y or 0/0) - 0.5 and cy * 16 <= (ny or 0/0) then
						if v == 4 or g.kind == "impact" and (g.age or 0/0) > 0.08 then
							g.t = math.min((g.t or 0/0), 0.01)
						end
						g.y = cy * 16 - 0.5
						g.vy = (if math.abs((g.vy or 0/0)) > 80 then -(g.vy or 0/0) * 0.4 else 0)
						g.vx = (g.vx or 0/0) * 0.7
						g.vrot = (g.vrot or 0/0) * 0.6
						landed = true
						break
					end
				end
				if not landed and solidOrProp(nil, g.x, ny) then
					g.vy = -(g.vy or 0/0) * 0.35
					g.vx = (g.vx or 0/0) * 0.7
					landed = true
				end
			elseif solidOrProp(nil, g.x, ny) then
				g.vy = 0
				landed = true
			end
			if not landed then
				g.y = ny
			end
			if (g.t or 0/0) <= 0 then
				g.dead = true
				M.game:explode(g.x, (g.y or 0/0) - 3, g.owner)
			end
		end
		M.game.grenades = M.game.grenades:filter(function(_, g) return not (g.dead and g.dead ~= 0 and g.dead ~= "") end)
		for _, p in JS.nextItem, M.game.props, -1 do
			if (p.fuse or 0/0) >= 0 and not (p.dead and p.dead ~= 0 and p.dead ~= "") then
				p.fuse = (p.fuse or 0/0) - (dt or 0/0)
				if (p.fuse or 0/0) < 0.05 then
					p.fuse = -1
					M.game:damageProp(p, 999, p.owner)
				end
			end
		end
		M.updateProps(nil, dt)
	end

	-- Props fall, slide, stack; one in the acid fizzles away.
	M.updateProps = function(self, dt)
		for _, p in JS.nextItem, M.game.props, -1 do
			if p.dead and p.dead ~= 0 and p.dead ~= "" then
				continue
			end
			p:update(dt, M.level, M.game.props)
			if p.dissolve and p.dissolve ~= 0 and p.dissolve ~= "" then
				p.dead = true
				M.game.fx:smoke(p.x, (p.y or 0/0) - 4, 6)
				M.game.fx:sparks(p.x, (p.y or 0/0) - 2, 6, 0, -1, "#9aff6a")
			end
			if p.landed and p.landed ~= 0 and p.landed ~= "" then
				if (p.landed or 0/0) < (-60) then
					M.game.fx:dust(p.x, p.y, 4)
				end
				p.landed = 0
			end
		end
		M.game.props = M.game.props:filter(function(_, p) return not (p.dead and p.dead ~= 0 and p.dead ~= "") end)
	end

	-- Weapons thrown with G: spin through the air, hit whoever's in the way, land as a pickup.
	M.updateThrown = function(self, dt)
		local fx = M.game.fx
		do
			for _, o in JS.nextItem, M.game.thrown, -1 do
				o.t = JS.add(o.t, dt)
				o.vy = math.min(600, ((o.vy or 0/0) + 800 * (dt or 0/0) or 0/0))
				o.rot = (o.rot or 0/0) + (o.vrot or 0/0) * (dt or 0/0)
				local sp = JS.hypot((o.vx or 0/0), (o.vy or 0/0))
				if sp > 130 then
					do
						for _, v in JS.nextItem, M.game.fighters, -1 do
							if not (v.alive and v.alive ~= 0 and v.alive ~= "") or v == o.owner or JS.truthy(o.hit:has(v)) or not M.game:foes(o.owner, v) or not JS.truthy(v:hitPart(o.x, o.y)) then
								continue
							end
							o.hit:add(v)
							local heavy = o.weight == "heavy" or o.weight == "lmg" or o.weight == "sniper" or o.weight == "shotgun"
							v.hitHow = "THROWN"
							local shooting
							do
								local _t1 = JS.get(v, "weapon", "get_weapon")
								shooting = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then (v.lastFireT or 0/0) < 0.7 else _t1)
							end
							if JS.truthy(v:hurt((if heavy then 42 else (if o.kind == "melee" then 34 else 26)), o.owner, math.sign((o.vx or 0/0)) * 230, -120)) then
								fx:blood(v.x, (v.y or 0/0) - 14, 6, math.sign((o.vx or 0/0)), -0.3)
								if shooting and v.alive and v.alive ~= 0 and v.alive ~= "" then
									M.game:disarm(v, math.sign((o.vx or 0/0)))
								end
							end
							o.vx = (o.vx or 0/0) * (-0.3)
							o.vy = -90
						end
					end
					for _, p in JS.nextItem, M.game.props, -1 do
						if p.dead and p.dead ~= 0 and p.dead ~= "" or JS.truthy(o.hit:has(p)) or not JS.truthy(p:contains(o.x, o.y)) then
							continue
						end
						o.hit:add(p)
						M.game:damageProp(p, 24, o.owner, (o.vx or 0/0) * 0.4, -40)
						o.vx = (o.vx or 0/0) * (-0.4)
					end
				end
				local nx = (o.x or 0/0) + (o.vx or 0/0) * (dt or 0/0)
				if M.level:solidAt(nx, o.y) then
					o.vx = (o.vx or 0/0) * (-0.4)
					o.vrot = (o.vrot or 0/0) * (-0.5)
				else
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
					end
				end
				if top ~= nil then
					o.y = (top or 0/0) - 1
					if (o.vy or 0/0) > 160 then
						o.vy = (o.vy or 0/0) * (-0.3)
						o.vx = (o.vx or 0/0) * 0.6
						o.vrot = (o.vrot or 0/0) * 0.5
					else
						o.rest = true
					end
				elseif (o.vy or 0/0) < 0 and M.level:solidAt(o.x, ny) then
					o.vy = 0
				else
					o.y = ny
				end
				if o.rest and o.rest ~= 0 and o.rest ~= "" or (o.t or 0/0) > 4 then
					-- down: it's a pickup again
					o.done = true
					M.game.pickups:push({
							kind = o.kind,
							key = o.key,
							ammo = o.ammo,
							reserve = JS.get(o, "reserve", "get_reserve"),
							x = o.x,
							y = (o.y or 0/0) + 1,
							vx = 0,
							vy = 0,
							beam = 0,
							life = (if M.state == "training" then 8 else 25),
							bob = 0,
							ready = true,
							noGrab = 0.25,
						})
				end
				if (o.y or 0/0) > M.PH + 60 then
					o.done = true
				end
			end
		end
		M.game.thrown = M.game.thrown:filter(function(_, o) return not (o.done and o.done ~= 0 and o.done ~= "") end)
	end

	-- what's lying about to be picked up (glinting now and then; blinking when it's about to vanish)
	M.drawPickups = function(self, ctx)
		for _, p in JS.nextItem, M.game.pickups, -1 do
			if not (p.ready and p.ready ~= 0 and p.ready ~= "") then
				continue
			end
			if (p.life or 0/0) <= 0 then
				continue
			end
			ctx.globalAlpha = (if (p.life or 0/0) < 3 then math.min(1, 0.1 + (p.life or 0/0) * 0.3) else 1)
			local img = (if p.kind == "gun" then M.iconOf(nil, p.key) else (if p.kind == "melee" then M_combat_melee.MELEE[p.key].img else (if p.kind == "health" then M.MEDKIT else (if p.nade == "impact" then M.IMPACT_PAIR else M.NADES))))
			local y = math.floor((p.y or 0/0) - (M_combat_gunart.artH(nil, img) or 0/0) - (if p.vy == 0 then 1 + math.floor(math.sin((p.bob or 0/0) * 3) + 0.5) else 0) + 0.5)
			local x = math.floor((p.x or 0/0) - (M_combat_gunart.artW(nil, img) or 0/0) / 2 + 0.5)
			ctx:drawImage(img, x, y, M_combat_gunart.artW(nil, img), M_combat_gunart.artH(nil, img))
			ctx.globalAlpha = 1
			local k = math.fmod(((M.game.time or 0/0) + (p.bob or 0/0) * 0.37 or 0/0), 2.4) / 0.5
			if k < 1 and (p.life or 0/0) > 3 then
				M.drawGlint(nil, ctx, img, x, y, k)
			end
		end
	end

	M.drawGrenades = function(self, ctx)
		do
			for _, g in JS.nextItem, M.game.grenades, -1 do
				ctx:save()
				ctx:translate(math.floor((g.x or 0/0) + 0.5), math.floor((g.y or 0/0) - 3 + 0.5))
				ctx:rotate(math.floor((g.rot or 0/0) / 0.7853981633974483 + 0.5) * 0.7853981633974483)
				do
					local _t2 = ctx
					local _t1 = M.NADE_ART[g.kind]
					_t2:drawImage((if _t1 ~= nil then _t1 else M.NADE), -2, -3)
				end
				ctx:restore()
			end
		end
	end

	M.drawThrown = function(self, ctx)
		for _, o in JS.nextItem, M.game.thrown, -1 do
			local img = o.img
			local w = M_combat_gunart.artW(nil, img)
			local h = M_combat_gunart.artH(nil, img)
			ctx:save()
			ctx:translate(math.floor((o.x or 0/0) + 0.5), math.floor((o.y or 0/0) + 0.5))
			ctx:rotate(math.floor((o.rot or 0/0) / 0.39269908169872414 + 0.5) * 0.39269908169872414)
			ctx:drawImage(img, -math.floor((w or 0/0) / 2 + 0.5), -math.floor((h or 0/0) / 2 + 0.5), w, h)
			ctx:restore()
		end
	end

	M.drawGlint = function(self, ctx, img, x, y, k)
		local W = img.width
		local H = img.height
		local res = (if img.res ~= nil then img.res else 1)
		if not (M.glint and M.glint ~= 0 and M.glint ~= "") or (M.glint[0].width or 0/0) < (W or 0/0) or (M.glint[0].height or 0/0) < (H or 0/0) then
			do
				local _t2 = (W or 0/0)
				local _t1 = M.glint and M.glint[0].width
				local _t5 = math.max(_t2, ((if _t1 ~= nil then _t1 else 0) or 0/0))
				local _t4 = (H or 0/0)
				local _t3 = M.glint and M.glint[0].height
				M.glint = M_engine_pixel.makeCanvas(nil, _t5, math.max(_t4, ((if _t3 ~= nil then _t3 else 0) or 0/0)))
			end
		end
		local c, g
		do
			c = M.glint[0]
			g = M.glint[1]
		end
		g.globalCompositeOperation = "source-over"
		g:clearRect(0, 0, c.width, c.height)
		local s = math.floor(-(H or 0/0) + (k or 0/0) * ((W or 0/0) + (H or 0/0) * 2 or 0/0) + 0.5)
		local band = function(_, from, w, col)
				g.fillStyle = col
				g:beginPath()
				g:moveTo(s + (from or 0/0), 0)
				g:lineTo(JS.add(s + (from or 0/0), w), 0)
				g:lineTo((JS.add(s + (from or 0/0), w) or 0/0) - (H or 0/0), H)
				g:lineTo((s + (from or 0/0) or 0/0) - (H or 0/0), H)
				g:fill()
			end
		band(nil, (-2) * (res or 0/0), 2 * (res or 0/0), "rgba(200, 245, 255, 0.55)")
		band(nil, 0, 2 * (res or 0/0), "rgba(255, 255, 255, 0.95)")
		band(nil, 3 * (res or 0/0), res, "rgba(255, 255, 255, 0.6)")
		g.globalCompositeOperation = "destination-in"
		g:drawImage(img, 0, 0)
		ctx:drawImage(c, 0, 0, W, H, x, y, M_combat_gunart.artW(nil, img), M_combat_gunart.artH(nil, img))
	end

	-- The damage numbers: rise and fade (the main game's).
	M.drawNumbers = function(self, ctx)
		for _, n in JS.nextItem, M.game.numbers, -1 do
			local k = (n.t or 0/0) / 0.9
			local size = (if n.big and n.big ~= 0 and n.big ~= "" then 2 else 1)
			ctx.globalAlpha = math.max(0, 1 - k * k)
			M_ui_font.drawText(nil, ctx, n.text, math.floor((n.x or 0/0) - (M_ui_font.textWidth(nil, n.text, size) or 0/0) / 2 + 0.5), math.floor((n.y or 0/0) - 16 * math.sqrt(k) * 1.2 + 0.5), size, n.color)
		end
		ctx.globalAlpha = 1
	end

	M.updatePickups = function(self, dt)
		if M.state == "fight" then
			M.pickupT = M.pickupT - (dt or 0/0)
			if M.pickupT <= 0 and (M.settings.drops or 0/0) > 0 and not JS.truthy(M.mode(nil).economy) and M.game.pickups.length < math.floor(12 * (M.settings.drops or 0/0) + 0.5) then
				M.game:spawnPickup()
				M.pickupT = (M.rand(nil, 1.8, 3.5) or 0/0) / (M.settings.drops or 0/0)
			end
		end
		for _, p in JS.nextItem, M.game.pickups, -1 do
			p.beam = (p.beam or 0/0) - (dt or 0/0)
			if not (M.overtime and p.kind == "health") then
				p.life = (p.life or 0/0) - (dt or 0/0)
			end
			p.noGrab = ((if p.noGrab ~= nil then p.noGrab else 0) or 0/0) - (dt or 0/0)
			p.bob = JS.add(p.bob, dt)
			p.ready = (p.beam or 0/0) <= 0
			if not (p.ready and p.ready ~= 0 and p.ready ~= "") then
				continue
			end
			-- fall onto whatever is below
			p.vy = math.min(500, ((p.vy or 0/0) + 800 * (dt or 0/0) or 0/0))
			p.vx = (p.vx or 0/0) * math.exp((-3) * (dt or 0/0))
			local nx = (p.x or 0/0) + (p.vx or 0/0) * (dt or 0/0)
			if not M.level:solidAt(nx, (p.y or 0/0) - 3) then
				p.x = nx
			end
			local ny = (p.y or 0/0) + (p.vy or 0/0) * (dt or 0/0)
			local top = nil
			if (p.vy or 0/0) > 0 then
				for cy = math.floor((p.y or 0/0) / 16), math.floor((ny or 0/0) / 16) do
					local v = M.level:get(math.floor((p.x or 0/0) / 16), cy)
					if (v == 1 or v == 2) and cy * 16 >= (p.y or 0/0) - 0.5 and cy * 16 <= (ny or 0/0) then
						top = cy * 16
						break
					end
					if v == 4 and cy * 16 <= (ny or 0/0) then
						p.life = 0
						M.game.fx:smoke(p.x, cy * 16, 4)
						break
					end
				end
			end
			for _, pr in JS.nextItem, M.game.props, -1 do
				if top == nil and (p.vy or 0/0) > 0 and math.abs((pr.x or 0/0) - (p.x or 0/0)) < (pr.w or 0/0) / 2 and (p.y or 0/0) <= ((JS.get(pr, "box", "get_box").t or 0/0) + 0.5 or 0/0) and (ny or 0/0) >= (JS.get(pr, "box", "get_box").t or 0/0) then
					top = JS.get(pr, "box", "get_box").t
				end
			end
			if top ~= nil then
				p.y = top
				p.vy = 0
			else
				p.y = ny
			end
		end
		-- who takes what
		do
			for _, p in JS.nextItem, M.game.pickups, -1 do
				if not (p.ready and p.ready ~= 0 and p.ready ~= "") or (p.life or 0/0) <= 0 or (p.noGrab or 0/0) > 0 then
					continue
				end
				do
					for _, f in JS.nextItem, M.game.fighters, -1 do
						if not (f.alive and f.alive ~= 0 and f.alive ~= "") or f.dummy and f.dummy ~= 0 and f.dummy ~= "" or f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "" or math.abs((f.x or 0/0) - (p.x or 0/0)) > 11 or math.abs((f.y or 0/0) - (p.y or 0/0)) > 18 then
							continue
						end
						if p.kind == "health" then
							if (f.hp or 0/0) >= (f.maxHp or 0/0) then
								continue
							end
							f.hp = math.min((f.maxHp or 0/0), ((f.hp or 0/0) + (f.maxHp or 0/0) * 0.45 or 0/0))
							M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 10, 0, -1, "#8aff9a")
						elseif p.kind == "nades" then
							if (f.grenades or 0/0) >= 4 and f.nade == p.nade then
								continue
							end
							-- a different kind replaces what's in slot 3
							f.grenades = (if f.nade == p.nade then math.min(4, ((f.grenades or 0/0) + 2 or 0/0)) else 2)
							f.nade = (if p.nade ~= nil then p.nade else "frag")
						elseif p.kind == "melee" then
							if f.cloak and f.cloak ~= 0 and f.cloak ~= "" then
								continue
							end
							local fists = f.melee.def.fists
							local wants = (if f == M.player or f.peer and f.peer ~= 0 and f.peer ~= "" then (if fists and fists ~= 0 and fists ~= "" and fists == fists then fists else f.pickupPressed) else fists)
							if not (wants and wants ~= 0 and wants ~= "") then
								continue
							end
							local old = f:giveMelee(M_combat_melee.MELEE[p.key])
							if old and old ~= 0 and old ~= "" then
								M.game.pickups:push({
										kind = "melee",
										key = old.def.key,
										x = f.x,
										y = (f.y or 0/0) - 10,
										vx = -(f.facing or 0/0) * 60,
										vy = -140,
										beam = 0,
										life = 20,
										bob = 0,
										ready = false,
										noGrab = 0.6,
									})
							end
							f.pickupPressed = false
						else
							local def = M_combat_weapons.WEAPONS[p.key]
							local w = f:gunIn(f:slotFor(def))
							local armed = (if w and w ~= 0 and w ~= "" and w == w then (w.ammo or 0/0) > 0 or (JS.get(w, "reserve", "get_reserve") or 0/0) > 0 else w)
							local wants = (if f == M.player or f.peer and f.peer ~= 0 and f.peer ~= "" then not armed or f.pickupPressed else not armed or (M_arena_ai.gunTier(nil, def) or 0/0) > ((M_arena_ai.gunTier(nil, w.def) or 0/0) + 0.4 or 0/0))
							if not (wants and wants ~= 0 and wants ~= "") then
								continue
							end
							if armed and not (w.def.skillGun and w.def.skillGun ~= 0 and w.def.skillGun ~= "") then
								-- drop the old one where the new one was (the gold sniper: just gone)
								M.game.pickups:push({
										kind = "gun",
										key = w.def.key,
										ammo = w.ammo,
										reserve = JS.get(w, "reserve", "get_reserve"),
										x = f.x,
										y = (f.y or 0/0) - 10,
										vx = -(f.facing or 0/0) * 60,
										vy = -140,
										beam = 0,
										life = 20,
										bob = 0,
										ready = false,
										noGrab = 0.6,
									})
							end
							if JS.truthy(w and JS.get(w, "reloading", "get_reloading")) then
								w:cancelReload()
							end
							local nw
							do
								local _t2 = f
								local _t3 = p.key
								local _t1 = JS.get(p, "reserve", "get_reserve")
								nw = _t2:give(_t3, (if _t1 ~= nil then _t1 else (JS.get(def, "magSize", "get_magSize") or 0/0) * 2))
							end
							if p.ammo ~= nil then
								nw.ammo = p.ammo
							end
							f.pickupPressed = false
						end
						p.life = 0
						M.game.fx:sparks(p.x, (p.y or 0/0) - 4, 6, 0, -1, "#e8ffd0")
						break
					end
				end
			end
		end
		M.game.pickups = M.game.pickups:filter(function(_, p) return (p.life or 0/0) > 0 end)
	end

	-- Dead, waiting to come back or out of it: left and right click go on to the next one still in it, and back.
	M.spectateInput = function(self)
		if M.onMenu(nil) or M.paused or M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" or M_arena_online.online.watching or M_arena_online.online.menuOpen or M.locker and M.locker ~= 0 and M.locker ~= "" then
			return
		end
		local dir = (if M.input:wasPressed("Mouse0") then 1 else (if M.input:wasPressed("Mouse2") then -1 else 0))
		if not (dir and dir ~= 0 and dir == dir) or JS.truthy(M.kit.hover and JS.S.startsWith(M.kit.hover, "nextsk:")) then
			return
		end
		local list = M.game.fighters:filter(function(_, o)
				return ((((if o.alive and o.alive ~= 0 and o.alive ~= "" and o.alive == o.alive then not (o.isDecoy and o.isDecoy ~= 0 and o.isDecoy ~= "") else o.alive)) and (not (o.dummy and o.dummy ~= 0 and o.dummy ~= ""))) and o ~= M.player) and (not JS.truthy(JS.get(o, "hidden", "get_hidden")) or JS.get(o, "seesThrough", "get_seesThrough"))
			end)
		if not (list.length and list.length ~= 0 and list.length == list.length) then
			return
		end
		local at = list:indexOf(M.spectating)
		M.spectating = list[(if (at or 0/0) < 0 then 0 else math.fmod((((at or 0/0) + dir or 0/0) + list.length or 0/0), list.length))]
	end

	M.drawSpectating = function(self, u, W, H)
		if M.onMenu(nil) or M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" or M_arena_online.online.watching or M.state == "match" or not JS.truthy(M.spectating and M.spectating.alive) or M.spectating == M.player then
			return
		end
		local dy = (if (M.player.respawnT or 0/0) > 0 then 12 * (u or 0/0) else 0)
		M.kit:text("WATCHING " .. JS.str(M.spectating.name), (W or 0/0) / 2, (H or 0/0) - 42 * (u or 0/0) + dy, {color = M.tagColor(nil, M.spectating), align = "center"})
		M.kit:text((if M.touch then "TAP: SOMEONE ELSE" else "LEFT / RIGHT CLICK: SOMEONE ELSE"), (W or 0/0) / 2, (H or 0/0) - 31 * (u or 0/0) + dy, {small = true, color = M_ui_kit.K.muted, align = "center"})
	end

	M.updateCamera = function(self, dt)
		local cam = M.renderer.camera
		local tx
		local ty
		if false then
			M.titlePan = M.titlePan + (dt or 0/0) * 0.12
			tx = M.PW / 2 + math.sin(M.titlePan) * (M.PW / 2)
			ty = M.PH / 2 + math.sin(M.titlePan * 1.7) * (M.PH / 3)
		else
			if M.wasAlive and not (M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "") then
				M.justDied = true
			end
			local f = (if M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" then M.player else nil)
			if not (f and f ~= 0 and f ~= "") then
				-- someone still in this game to watch - who got you, if they're about (not a shadow clone, nor
				-- someone from a match before: kept from one to the next, the camera sat where they'd last been).
				-- The moment you die it's whoever killed you, always (or whoever last hit you, if it was the drop or the
				-- acid that did it) - not still whoever you were watching last time round.
				local ok = function(_, o)
						local _t1 = (if o and o ~= 0 and o ~= "" and o == o then o.alive else o)
						return ((((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (o.isDecoy and o.isDecoy ~= 0 and o.isDecoy ~= "") else _t1)) and (not (o.dummy and o.dummy ~= 0 and o.dummy ~= ""))) and o ~= M.player) and M.game.fighters:includes(o)
					end
				local by = function(_, o)
						local _t1 = o and o.owner
						return (if _t1 ~= nil then _t1 else o)
					end
				local killer = (if ok(nil, by(nil, M.player.killer)) then by(nil, M.player.killer) else (if ok(nil, by(nil, M.player.hitBy)) then by(nil, M.player.hitBy) else nil))
				if M.justDied and killer and killer ~= 0 and killer ~= "" then
					M.spectating = killer
				end
				if not ok(nil, M.spectating) then
					do
						local _t1 = (if killer and killer ~= 0 and killer ~= "" and killer == killer then killer else M.game.fighters:find(ok))
						M.spectating = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else M.player)
					end
				end
				f = M.spectating
			end
			M.justDied = false
			M.wasAlive = M.player.alive
			local target = (if f.alive and f.alive ~= 0 and f.alive ~= "" then f else (if f.corpse ~= nil then f.corpse else f))
			tx = target.x
			ty = (target.y or 0/0) - 20
			-- Looking ahead, toward the mouse: not at all while it's anywhere near the body - a little wave of the hand there
			-- doesn't move the world - and once it's further out, gently, the look easing over rather than following every twitch.
			local lx = 0
			local ly = 0
			if f == M.player and M.input.mouse.active and M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" then
				local m = M.mouseWorld(nil)
				local past = function(_, d, near) return (if math.abs((d or 0/0)) <= (near or 0/0) then 0 else (d or 0/0) - math.sign((d or 0/0)) * (near or 0/0)) end
				lx = math.max(-90, math.min(90, (past(nil, (m.x or 0/0) - (M.player.x or 0/0), 90) or 0/0) * 0.3))
				ly = math.max(-60, math.min(60, (past(nil, (m.y or 0/0) - (M.player.y or 0/0), 64) or 0/0) * 0.3))
			end
			local lk = 1 - math.exp((-2.6) * (dt or 0/0))
			M.lookX = M.lookX + (lx - M.lookX) * lk
			M.lookY = M.lookY + (ly - M.lookY) * lk
			tx = (tx or 0/0) + M.lookX
			ty = (ty or 0/0) + M.lookY
		end
		local k = 1 - math.exp((-6) * (dt or 0/0))
		cam.x = (cam.x or 0/0) + ((tx or 0/0) - (cam.x or 0/0)) * k
		cam.y = (cam.y or 0/0) + ((ty or 0/0) - (cam.y or 0/0)) * k
		local hw = (M.renderer.viewW or 0/0) / 2
		local hh = (M.renderer.viewH or 0/0) / 2
		cam.x = (if M.PW > hw * 2 then math.max(hw, math.min(M.PW - hw, (cam.x or 0/0))) else M.PW / 2)
		cam.y = (if M.PH > hh * 2 then math.max(hh, math.min(M.PH - hh, (cam.y or 0/0))) else M.PH / 2)
	end

	-- ---------- drawing ----------
	M.drawWorld = function(self)
		local ctx = M.renderer.ctx
		local time = M.game.time
		M.renderer:clear("#05080a")
		M.renderer:beginWorld()
		ctx:drawImage(M.level.back, 0, 0)
		M.game.lights:glowDeco(ctx, time)
		M.game.fx:drawStains(ctx)
		M.game.fx:drawScorches(ctx)
		M.drawRiftsUnder(nil, ctx)
		G.hostPhase(nil, "sprites")
		for _, p in JS.nextItem, M.game.props, -1 do
			p:draw(ctx)
		end
		M.drawThrown(nil, ctx)
		M.drawPickups(nil, ctx)
		M.drawObjectives(nil, ctx)
		ctx.fillStyle = "rgba(0, 0, 0, 0.4)"
		local seen = function(_, f) return not JS.truthy(JS.get(f, "hidden", "get_hidden")) or f == M.player end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and f.onGround and f.onGround ~= 0 and f.onGround ~= "" and seen(nil, f) then
				ctx:fillRect(math.floor((f.x or 0/0) + 0.5) - 5, math.floor((f.y or 0/0) + 0.5) - 1, 11, 1)
			end
		end
		M.drawWardrobe(nil, ctx)
		M.drawGuanBodies(nil, ctx)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") then
				f:draw(ctx)
			end
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and f ~= M.player then
				f:draw(ctx)
			end
		end
		if M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" then
			M.player:draw(ctx)
		end
		M.drawTrucks(nil, ctx)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			f:drawHook(ctx)
		end
		M.drawGrenades(nil, ctx)
		G.hostPhase(nil, "lit")
		M.game.fx.viewer = M.player
		M.game.fx:draw(ctx)
		-- light it
		for _, f in JS.nextItem, M.game.fighters, -1 do
			f._labelUp = 0
		end
		local extra = JS.arr({length = 0})
		-- a little light on each fighter so they read in the dark corners
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and not JS.truthy(JS.get(f, "hidden", "get_hidden")) then
				extra:push({x = f.x, y = (f.y or 0/0) - 14, r = 30, rgb = "190, 210, 230", k = 0.22})
			end
		end
		-- a violet flash round someone going into the cloak or coming out of it
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and f.fade and f.fade ~= 0 and f.fade ~= "" and not (f.fade.secret and f.fade.secret ~= 0 and f.fade.secret ~= "" and f ~= M.player) then
				extra:push({x = f.x, y = (f.y or 0/0) - 14, r = 38, rgb = (if f.fade.rgb ~= nil then f.fade.rgb else "150, 110, 255"), k = 0.5 * (1 - (f.fade.t or 0/0) / (f.fade.dur or 0/0))})
			end
		end
		-- the grapple's claw lights up what it's stuck in
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.hook and f.hook ~= 0 and f.hook ~= "" and f.hook.state ~= "back" then
				extra:push({x = f.hook.x, y = f.hook.y, r = 22, rgb = "120, 210, 255", k = 0.4})
			end
		end
		do
			for _, d in JS.nextItem, M.game.swordSets, -1 do
				do
					local _t4 = extra
					local _t1 = d.owner and d.owner.x
					local _t3 = (if _t1 ~= nil then _t1 else d.x)
					local _t2 = d.owner and d.owner.y
					_t4:push({x = _t3, y = ((if _t2 ~= nil then _t2 else d.y) or 0/0) - 30, r = 56, rgb = "110, 190, 255", k = 0.35})
				end
			end
		end
		for _, d in JS.nextItem, M.game.fangs, -1 do
			extra:push({x = d.x, y = d.y, r = 18, rgb = "255, 200, 90", k = 0.35})
		end
		-- the bodhisattva: the light of it
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and f.guan and f.guan ~= 0 and f.guan ~= "" then
				local m = f.guan
				local k = M.guanK(nil, m)
				extra:push({x = m.ax, y = (m.ay or 0/0) - 120, r = 220, rgb = "255, 210, 130", k = 0.22 * (k.rise or 0/0) * (k.fade or 0/0)})
				for _, a in JS.of(m.arms) do
					extra:push({x = a.tx, y = a.ty, r = 60, rgb = "255, 220, 140", k = 0.35})
				end
			end
		end
		-- the ice truck: its flare's light hanging up there, the gate, the headlight
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and f.truck and f.truck ~= 0 and f.truck ~= "" then
				local m = f.truck
				if m.bx ~= nil and (m.phase == "pick" or m.phase == "call") then
					extra:push({x = m.bx, y = m.by, r = 260, rgb = "150, 210, 255", k = 0.3})
				end
				if m.phase == "call" then
					extra:push({x = m.gx, y = (m.gy or 0/0) - 30, r = 90, rgb = "120, 190, 255", k = 0.5})
				end
				if m.phase == "call" or m.phase == "ride" then
					extra:push({x = (m.tx or 0/0) + (m.dir or 0/0) * 50, y = (m.ty or 0/0) - 18, r = 70, rgb = "255, 240, 200", k = 0.45})
				end
			end
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and f.ea and f.ea ~= 0 and f.ea ~= "" and not JS.truthy(JS.get(f, "hidden", "get_hidden")) then
				local m = f.ea
				local p = f:eaTip()
				if m.phase == "charge" then
					local k = math.min(1, (m.t or 0/0) / 1.4)
					extra:push({x = p.x, y = p.y, r = 40 + 80 * k, rgb = "255, 40, 40", k = 0.2 + 0.4 * k})
				elseif m.phase == "fire" then
					local w = f:eaWidth()
					for s = 0, (m.len or 0/0) - 1e-9, 70 do
						extra:push({x = (p.x or 0/0) + math.cos((m.a or 0/0)) * s, y = (p.y or 0/0) + math.sin((m.a or 0/0)) * s, r = 90, rgb = "255, 50, 40", k = 0.55 * (w or 0/0)})
					end
				end
			end
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and f.jc and f.jc ~= 0 and f.jc ~= "" and not JS.truthy(JS.get(f, "hidden", "get_hidden")) and f.jc.phase ~= "stance" then
				local m = f.jc
				local broke = not not (m.broke and m.broke ~= 0 and m.broke ~= "")
				extra:push({x = m.x, y = m.y, r = (if broke then 140 else 90), rgb = "110, 190, 255", k = (if broke then 0.6 * math.max(0, 1 - ((m.t or 0/0) - 0.15) / 0.45) else 0.35)})
			end
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.alive and f.alive ~= 0 and f.alive ~= "" and f.xc and f.xc ~= 0 and f.xc ~= "" and not JS.truthy(JS.get(f, "hidden", "get_hidden")) then
				local m = f.xc
				local p = f:xcTip()
				if m.phase == "charge" then
					local k = math.min(1, (m.t or 0/0) / 1.3)
					extra:push({x = p.x, y = p.y, r = 50 + 90 * k, rgb = "255, 220, 130", k = 0.25 + 0.4 * k}, {x = f.x, y = (f.y or 0/0) - 4, r = 60, rgb = "255, 210, 120", k = 0.25 * k})
				elseif m.phase == "fire" then
					local w = f:xcWidth()
					for s = 0, (m.len or 0/0) - 1e-9, 70 do
						extra:push({x = (p.x or 0/0) + math.cos((m.a or 0/0)) * s, y = (p.y or 0/0) + math.sin((m.a or 0/0)) * s, r = 100, rgb = "255, 225, 140", k = 0.6 * (w or 0/0)})
					end
				end
			end
		end
		do
			for _, f in JS.nextItem, M.game.fighters, -1 do
				do
				local _t2 = f.alive and f.alive ~= 0 and f.alive ~= "" and f.aurum and f.aurum ~= 0 and f.aurum ~= "" and not JS.truthy(JS.get(f, "hidden", "get_hidden"))
				if _t2 then
					local _t1 = f.gun and f.gun.flash
					_t2 = ((if _t1 ~= nil then _t1 else 0) or 0/0) > 0
				end
					if _t2 then
						extra:push({x = (f.x or 0/0) + math.cos((f.aim or 0/0)) * 30, y = (f.y or 0/0) - 14 + math.sin((f.aim or 0/0)) * 30, r = 40, rgb = "170, 110, 255", k = 0.5})
					end
				end
			end
		end
		for _, p in JS.nextItem, M.game.pickups, -1 do
			if p.ready and p.ready ~= 0 and p.ready ~= "" then
				extra:push({x = p.x, y = (p.y or 0/0) - 6, r = 26, rgb = (if p.kind == "health" then "255, 120, 110" else "170, 240, 255"), k = 0.3})
			end
		end
		for _, g in JS.nextItem, M.game.grenades, -1 do
			if math.sin((g.t or 0/0) * (if (g.t or 0/0) < 0.6 then 40 else 14)) > 0 then
				extra:push({x = g.x, y = (g.y or 0/0) - 3, r = 16, rgb = "255, 80, 60", k = 0.6})
			end
		end
		if M.overtime then
			extra:push({x = M.renderer.camera.x, y = M.renderer.camera.y, r = 600, rgb = "120, 20, 10", k = 0.15 + 0.08 * math.sin((time or 0/0) * 5)})
		end
		JS.fapply(M.game.lights, ctx, M.renderer, time, extra)
		-- things that glow
		M.game.lights:glow(ctx, time, M.renderer)
		M.drawGalaxies(nil, ctx)
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		-- blasts: a white-hot core and a ring of heat pushing out
		for _, b in JS.nextItem, M.game.blasts, -1 do
			local k = (b.t or 0/0) / 0.35
			local rr = (b.r or 0/0) * (0.4 + k * 1.1)
			local gr = ctx:createRadialGradient(b.x, b.y, 0, b.x, b.y, rr)
			gr:addColorStop(0, "rgba(255, 250, 220, " .. JS.str(0.9 * (1 - k)) .. ")")
			gr:addColorStop(0.35, "rgba(255, 180, 80, " .. JS.str(0.6 * (1 - k)) .. ")")
			gr:addColorStop(0.8, "rgba(255, 90, 30, " .. JS.str(0.25 * (1 - k)) .. ")")
			gr:addColorStop(1, "rgba(255, 60, 20, 0)")
			ctx.fillStyle = gr
			ctx:fillRect((b.x or 0/0) - rr, (b.y or 0/0) - rr, rr * 2, rr * 2)
		end
		-- the beams that bring pickups in
		for _, p in JS.nextItem, M.game.pickups, -1 do
			if (p.beam or 0/0) <= 0 then
				continue
			end
			local k = math.min(1, (p.beam or 0/0) / 0.8)
			local w = 2 + 6 * math.sin(3.141592653589793 * k)
			local gr = ctx:createLinearGradient(0, (p.y or 0/0) - 60, 0, (p.y or 0/0) + 18)
			gr:addColorStop(0, "rgba(120, 230, 255, 0)")
			gr:addColorStop(0.7, "rgba(150, 240, 255, " .. JS.str(0.5 * k + 0.2) .. ")")
			gr:addColorStop(1, "rgba(150, 240, 255, 0)")
			ctx.fillStyle = gr
			ctx:fillRect(math.floor((p.x or 0/0) - w / 2 + 0.5), (p.y or 0/0) - 60, math.floor(w + 0.5), 78)
		end
		ctx:restore()
		M.game.fx:drawGlow(ctx)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			f:drawHookGlow(ctx)
		end
		M.drawAdapt(nil, ctx)
		M.drawRoar(nil, ctx)
		M.drawTrucksLit(nil, ctx)
		M.drawGuanLit(nil, ctx)
		M.drawStealMarks(nil, ctx)
		M.drawCloakSense(nil, ctx)
		M.drawShields(nil, ctx)
		M.drawArrows(nil, ctx)
		M.drawVoids(nil, ctx)
		M.drawFists(nil, ctx)
		M.drawBats(nil, ctx)
		M.drawRifts(nil, ctx)
		M.drawSwordsOnTop(nil, ctx)
		M.drawFangs(nil, ctx)
		for _, m in JS.nextItem, M.game.missiles, -1 do
			M_arena_visor.drawMissile(nil, ctx, m, M.game.time)
		end
		M.drawObjectivesLit(nil, ctx)
		M.drawLocks(nil, ctx)
		M.drawBursts(nil, ctx)
		for _, b in JS.nextItem, M.game.bullets, -1 do
			M.drawBullet(nil, ctx, b)
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			f:drawFlash(ctx)
		end
		-- (the Sandevistan's wash over all of it - the last thing in the world, so nothing's left out of it; only what's
		-- said over it - numbers, names - goes on top)
		M.drawSande(nil, ctx)
		G.hostPhase(nil, "tags")
		if M.uiHidden then
			return
		end
		if M.onMenu(nil) then
			return
		end
		M.drawNumbers(nil, ctx)
		-- name tags, health and stamina over heads (at a fixed height: they don't
		-- dip with a roll or a crouch)
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") or JS.truthy(JS.get(f, "hidden", "get_hidden")) and not JS.truthy(JS.get(f, "seesThrough", "get_seesThrough")) then
				continue
			end
			local x = math.floor((f.x or 0/0) + 0.5)
			local y = math.floor((f.y or 0/0) - (if f.bow and f.bow ~= 0 and f.bow ~= "" then 48 else 36) + 0.5)
			local you = f == M.player and not M_arena_online.online.watching
			local name = (if you then "YOU" else f.name)
			local w = M_ui_font.textWidth(nil, name)
			if not you or M.state == "intro" then
				M_ui_font.drawText(nil, ctx, name, x - math.floor((w or 0/0) / 2), y - 8, 1, M.tagColor(nil, f))
			end
			-- a training dummy: what it's taking, a second at a time, over its name
			if JS.truthy(f._hits and JS.len(f._hits)) then
				local now = (G.performance:now() or 0/0) / 1000
				f._hits = f._hits:filter(function(_, h) return now - (h.at or 0/0) < 2.5 end)
				if JS.len(f._hits) and JS.len(f._hits) ~= 0 and JS.len(f._hits) ~= "" then
					local label = G.String(nil, math.floor((f._hits:reduce(function(_, a, h) return JS.add(a, h.d) end, 0) or 0/0) + 0.5))
					local tw = M_ui_font.textWidth(nil, label)
					M_ui_font.drawText(nil, ctx, label, x - math.floor((tw or 0/0) / 2), y - 16, 1, "#ffd84a")
				end
			end
			-- stamina only shows while it's in use (and a moment after it's full
			-- again), fading in and out
			if (f.stamina or 0/0) < 100 then
				f.staminaSeen = M.game.time
			end
			local tired = (M.game.time or 0/0) - ((if f.staminaSeen ~= nil then f.staminaSeen else -9) or 0/0) < 0.6
			local since = math.min(0.1, math.max(0, (M.game.time or 0/0) - ((if f.staminaT ~= nil then f.staminaT else M.game.time) or 0/0)))
			f.staminaT = M.game.time
			f.staminaA = math.max(0, math.min(1, (((if f.staminaA ~= nil then f.staminaA else 0) or 0/0) + (if tired then since else -since) / 0.25 or 0/0)))
			M_engine_pixel.rect(nil, ctx, "#050604", x - 9, y - 1, 18, 3)
			M_engine_pixel.rect(nil, ctx, "#3a1414", x - 8, y, 16, 1)
			M_engine_pixel.rect(nil, ctx, (if (f.hp or 0/0) > (f.maxHp or 0/0) * 0.3 then "#5ad86a" else "#ff5a4a"), x - 8, y, math.ceil(16 * math.max(0, math.min(1, (f.hp or 0/0) / (f.maxHp or 0/0)))), 1)
			if (f.staminaA or 0/0) > 0 then
				ctx.globalAlpha = f.staminaA
				M_engine_pixel.rect(nil, ctx, "#050604", x - 9, y + 2, 18, 2)
				M_engine_pixel.rect(nil, ctx, "#0f1a16", x - 8, y + 2, 16, 1)
				M_engine_pixel.rect(nil, ctx, (if f.winded and f.winded ~= 0 and f.winded ~= "" then "#c9a83a" else M.HUDC.stamina), x - 8, y + 2, math.ceil(16 * (f.stamina or 0/0) / 100), 1)
				ctx.globalAlpha = 1
			end
		end
		-- you, cloaked: whoever's in reach of your stab right now, locked on
		local mine
		do
			local _t2
			if M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" then
				local _t1 = M.player:stabTarget()
				_t2 = (if _t1 ~= nil then _t1 else M.player:hookTarget())
			else
				_t2 = nil
			end
			mine = _t2
		end
		if JS.truthy(mine and mine.alive) then
			M.drawMarked(nil, ctx, mine)
		end
		M.drawCabinetPrompt(nil, ctx)
		-- E prompt over a weapon the player could swap to
		if M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" and not JS.truthy(M.cabinetNear(nil)) and not JS.truthy(M.mannequinNear(nil)) then
			for _, p in JS.nextItem, M.game.pickups, -1 do
				if not (p.ready and p.ready ~= 0 and p.ready ~= "") or math.abs((M.player.x or 0/0) - (p.x or 0/0)) > 11 or math.abs((M.player.y or 0/0) - (p.y or 0/0)) > 18 then
					continue
				end
				if not (p.kind == "gun" and JS.truthy(M.player:gunIn(M.player:slotFor(M_combat_weapons.WEAPONS[p.key])))) and not (p.kind == "melee" and not (M.player.melee.def.fists and M.player.melee.def.fists ~= 0 and M.player.melee.def.fists ~= "")) then
					continue
				end
				local t = "E " .. JS.str((if p.kind == "gun" then M_combat_weapons.WEAPONS[p.key].name else M_combat_melee.MELEE[p.key].name))
				M_ui_font.drawText(nil, ctx, t, math.floor((p.x or 0/0) - (M_ui_font.textWidth(nil, t) or 0/0) / 2 + 0.5), math.floor((p.y or 0/0) - 22 + 0.5), 1, "#ffd25a")
				break
			end
		end
	end

	-- The one you can stab right now (cloaked): red brackets closing in round
	-- their body - locked on. (Only you see them.)
	M.drawMarked = function(self, ctx, v)
		local t = M.game.time
		local x = math.floor((v.x or 0/0) + 0.5)
		local pulse = 0.5 + 0.5 * math.sin((t or 0/0) * 12)
		-- the brackets: four corners round the body, breathing in and out
		local inset = math.floor(1 + pulse * 2 + 0.5)
		local l = x - 10 + inset
		local r = x + 10 - inset
		local tp = math.floor((v.y or 0/0) - 32 + 0.5) + inset
		local b = math.floor(((v.y or 0/0) + 2 or 0/0) + 0.5) - inset
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = l, tp, 1, 1, length = 4}), JS.arr({[0] = r, tp, -1, 1, length = 4}), JS.arr({[0] = l, b, 1, -1, length = 4}), (JS.arr({[0] = r, b, -1, -1, length = 4})), length = 4}), -1 do
			local cx, cy, sx, sy = _v[0], _v[1], _v[2], _v[3]
			ctx.fillStyle = "#0b100f"
			ctx:fillRect(math.min((cx or 0/0), ((cx or 0/0) + (sx or 0/0) * 4 or 0/0)) - 1, (cy or 0/0) - 1, 6, 3)
			ctx:fillRect((cx or 0/0) - 1, math.min((cy or 0/0), ((cy or 0/0) + (sy or 0/0) * 4 or 0/0)) - 1, 3, 6)
			ctx.fillStyle = "#ff3a2a"
			ctx:fillRect(math.min((cx or 0/0), ((cx or 0/0) + (sx or 0/0) * 3 or 0/0)), cy, 4, 1)
			ctx:fillRect(cx, math.min((cy or 0/0), ((cy or 0/0) + (sy or 0/0) * 3 or 0/0)), 1, 4)
		end
	end

	M.drawDecoGlow = function(self, ctx, time)
		local cv = ctx.canvas
		if not (M.decoLayer and M.decoLayer ~= 0 and M.decoLayer ~= "") or M.decoLayer[0].width ~= cv.width or M.decoLayer[0].height ~= cv.height then
			M.decoLayer = M_engine_pixel.makeCanvas(nil, cv.width, cv.height)
		end
		local c, g
		do
			c = M.decoLayer[0]
			g = M.decoLayer[1]
		end
		g:setTransform(1, 0, 0, 1, 0, 0)
		g:clearRect(0, 0, c.width, c.height)
		g:setTransform(ctx:getTransform())
		g.imageSmoothingEnabled = false
		M.game.lights:glowDeco(g, time)
		g.globalCompositeOperation = "destination-out"
		for _, p in JS.nextItem, M.game.props, -1 do
			p:draw(g)
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			f:draw(g)
		end
		g.globalCompositeOperation = "source-over"
		ctx:save()
		ctx:setTransform(1, 0, 0, 1, 0, 0)
		ctx.globalCompositeOperation = "lighter"
		ctx:drawImage(c, 0, 0)
		ctx:restore()
	end

	-- The main game's bullet: an orange glow streak, a bright core, a white-hot head.
	M.drawBullet = function(self, ctx, b)
		if b.dead and b.dead ~= 0 and b.dead ~= "" and (b.travelled or 0/0) < 2 then
			return
		end
		local dx = (b.vx or 0/0) / (b.speed or 0/0)
		local dy = (b.vy or 0/0) / (b.speed or 0/0)
		if b.violet and b.violet ~= 0 and b.violet ~= "" then
			return M_arena_goldfx.drawVioletShot(nil, ctx, b.x, b.y, dx, dy, math.min(260, (b.travelled or 0/0)), M.game.time, ((if b.id ~= nil then b.id else 0) or 0/0) * 7.3)
		end
		local len = math.min(26, (b.speed or 0/0) * 0.022, (b.travelled or 0/0))
		local x = b.x
		local y = b.y
		ctx:save()
		ctx.lineCap = "round"
		ctx.strokeStyle = "rgba(255, 150, 60, 0.45)"
		ctx.lineWidth = 2.5
		ctx:beginPath()
		ctx:moveTo((x or 0/0) - dx * len, (y or 0/0) - dy * len)
		ctx:lineTo(x, y)
		ctx:stroke()
		ctx.strokeStyle = "#ffe9a8"
		ctx.lineWidth = 1
		ctx:beginPath()
		ctx:moveTo((x or 0/0) - dx * len * 0.6, (y or 0/0) - dy * len * 0.6)
		ctx:lineTo(x, y)
		ctx:stroke()
		ctx:restore()
		ctx.fillStyle = "#fffbe6"
		ctx:fillRect(math.floor((x or 0/0) - 1 + 0.5), math.floor((y or 0/0) - 1 + 0.5), 2, 2)
	end

	M.panel = function(self, ctx, x, y, w, h, u, edge)
		if edge == nil then
			edge = ""
		end
		M.kit:box(x, (y or 0/0) - (u or 0/0), w, JS.add(h, u), "rgba(10, 14, 30, 0.62)", (h or 0/0) / 2, (if edge == "#c9a83a" then "#ffc53d" else nil), u)
	end

	M.centerText = function(self, ctx, text, y, size, color, u)
		local w = (M_ui_font.textWidth(nil, text, size) or 0/0) * (u or 0/0)
		M_ui_font.drawText(nil, ctx, text, math.floor((M.renderer.width or 0/0) / 2 - w / 2 + 0.5), math.floor((y or 0/0) + 0.5), (u or 0/0) * (size or 0/0), color)
	end

	M.soundInput = function(self)
		local c = M.kit.click
		if c == "snd:close" or M.input:wasPressed("Escape") then
			M.soundPanel = false
			M.soundDrag = nil
			return
		end
		-- a bar: click on it, or hold and drag along it
		if JS.truthy(c and JS.S.startsWith(c, "snd:bar:")) then
			M.soundDrag = JS.S.slice(c, 8)
		end
		if not M.input.mouse.down then
			M.soundDrag = nil
		end
		if M.soundDrag and M.soundDrag ~= 0 and M.soundDrag ~= "" then
			local bar = M.soundBars:find(function(_, b) return b.key == M.soundDrag end)
			if bar and bar ~= 0 and bar ~= "" then
				local v = math.max(0, math.min(1, ((M.input.mouse.x or 0/0) * (M.renderer.dpr or 0/0) - (bar.x or 0/0)) / (bar.w or 0/0)))
				local was = M_arena_sound.sound.vol[M.soundDrag]
				M_arena_sound.sound:set(M.soundDrag, v)
				if M_arena_sound.sound.vol[M.soundDrag] ~= was then
					M_arena_sound.sound:play("ui", {gap = 0.09})
				end
			end
		end
	end

	M.drawSoundPanel = function(self, u, W, H)
		M.kit:shade(0.6)
		M.kit.hits = JS.arr({length = 0})
		local pw = math.min((M.kit.room or 0/0) - 16 * (u or 0/0), (if M.touch then 330 else 270) * (u or 0/0))
		local rowH = (if M.touch then 32 else 18) * (u or 0/0)
		local ph = 26 * (u or 0/0) + M.SOUND_ROWS.length * rowH + (if M.touch then 42 else 30) * (u or 0/0)
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.floor((H or 0/0) / 2 - ph / 2 + 0.5)
		local y = M.kit:panel(px, py, pw, ph, {title = (if M.onMenu(nil) then "SETTINGS" else "SOUND"), note = (if M.touch then "" else "M TO CLOSE")})
		M.soundBars = JS.arr({length = 0})
		local labelW = 76 * (u or 0/0)
		local pctW = 34 * (u or 0/0)
		local bx = px + 8 * (u or 0/0) + labelW
		local bw = pw - 16 * (u or 0/0) - labelW - pctW
		local bh = (if M.touch then 20 else 9) * (u or 0/0)
		local blocks = 20
		local mid = (bh - 9 * (u or 0/0)) / 2
		for _, _v in JS.nextItem, M.SOUND_ROWS, -1 do
			local key, label = _v[0], _v[1]
			local by = (y or 0/0) + 2 * (u or 0/0)
			local v = M_arena_sound.sound.vol[key]
			local hot = M.soundDrag == key or M.kit.hover == "snd:bar:" .. JS.str(key)
			M.kit:text(label, px + 8 * (u or 0/0), (JS.add(by, u) or 0/0) + mid, {color = (if hot then M_ui_kit.K.gold else M_ui_kit.K.muted)})
			-- the bar: a trough of blocks, lit as far as it's turned up, the last lit one bright
			M.kit:rect(bx - (u or 0/0), (by or 0/0) - (u or 0/0), bw + 2 * (u or 0/0), bh + 2 * (u or 0/0), M_ui_kit.K.ink)
			M.kit:rect(bx, by, bw, bh, "#141c19")
			local gap = u
			local bwEach = (bw - (gap or 0/0) * (blocks - 1)) / blocks
			local lit = math.floor((v or 0/0) * blocks + 0.5)
			for i = 0, blocks - 1e-9 do
				local on = i < lit
				M.kit:rect(bx + i * (bwEach + (gap or 0/0) or 0/0), JS.add(by, u), math.max(1, bwEach), bh - 2 * (u or 0/0), (if not on then "#222c28" else (if i == lit - 1 then "#ffffff" else (if hot then M_ui_kit.K.gold else M_ui_kit.K.teal))))
			end
			M.kit:text((if v and v ~= 0 and v ~= "" then JS.str(math.floor((v or 0/0) * 100 + 0.5)) .. "%" else "OFF"), px + pw - 8 * (u or 0/0), (JS.add(by, u) or 0/0) + mid, {color = (if v and v ~= 0 and v ~= "" then "#ffffff" else M_ui_kit.K.faint), align = "right"})
			M.kit:hit("snd:bar:" .. JS.str(key), bx - 4 * (u or 0/0), y, bw + 8 * (u or 0/0), rowH - 2 * (u or 0/0))
			M.soundBars:push({key = key, x = bx, w = bw})
			y = (y or 0/0) + rowH
		end
		y = (y or 0/0) + 6 * (u or 0/0)
		M.kit:button("snd:close", px + 8 * (u or 0/0), y, pw - 16 * (u or 0/0), (if M.touch then 28 else 16) * (u or 0/0), "DONE", {kind = "primary"})
	end

	M.drawHud = function(self)
		M.drawHudUnder(nil)
		local u = M.hudScale(nil)
		local W = M.renderer.width
		local H = M.renderer.height
		if not M.uiHidden or M.onMenu(nil) then
			M.drawSpectating(nil, u, W, H)
		end
		local menus = M.onMenu(nil) or M_arena_online.online:isScreen(M.state)
		if not M.soundPanel and not (M.locker and M.locker ~= 0 and M.locker ~= "") and not (M.picker and M.picker ~= 0 and M.picker ~= "") and M.state ~= "shop" and M.state ~= "match" and (menus or not M.touch and not M.uiHidden) then
			-- (a phone: in the lobby - the other screens fill it)
			if not M.touch then
				M.kit:gear("gear", (W or 0/0) - 26 * (u or 0/0), 6 * (u or 0/0), 20 * (u or 0/0))
			elseif M.state == "lobby" then
				M.kit:gear("gear", (W or 0/0) - (G.hostSafe(nil, 1) or 0/0) - 32 * (u or 0/0), 4 * (u or 0/0), 26 * (u or 0/0))
			end
		end
		if M.soundPanel then
			M.kit:big(function(_, b) return M.drawSoundPanel(nil, b, W, H) end)
		end
		M_arena_sound.sound:watch(M.game, M.player, M.renderer.camera, not M.onMenu(nil) and ((if M.game.timeK ~= nil then M.game.timeK else 1) or 0/0) < 1, M.kit.click)
	end

	M.drawHudUnder = function(self)
		G.hostPhase(nil, "hud")
		local ctx = M.renderer.ctx
		local u = M.hudScale(nil)
		local W = M.renderer.width
		local H = M.renderer.height
		M.renderer:beginScreen()
		M.kit:begin(ctx, u, W, H, not not M.touch, M.menuScale(nil))
		if M.onMenu(nil) then
			M.renderer:beginScreen()
		else
			M.renderer:drawVignette()
		end
		-- the keys overlay never sits over a menu
		if M.state == "lobby" then
			M_arena_lobby.drawLobbyOver(nil, M.kit, u, W, H, not (M.locker and M.locker ~= 0 and M.locker ~= "") and not M.soundPanel and not (M.picker and M.picker ~= 0 and M.picker ~= ""))
			if M.locker and M.locker ~= 0 and M.locker ~= "" then
				M.drawLocker(nil, ctx, u, W, H)
			else
				M_arena_lobby.drawLobbyBar(nil, M.kit, u, W, H, G.hostInset(nil))
			end
			return
		end
		if M.state == "shop" then
			return M_arena_lobby.drawShop(nil, M.kit, u, W, H)
		end
		if M.state == "soon" then
			return M.drawSoon(nil, ctx, u, W, H)
		end
		if M.state == "title" then
			return M.drawTitle(nil, ctx, u, W, H)
		end
		if M_arena_online.online:isScreen(M.state) then
			M_arena_online.drawNetScreen(nil, ctx, u, W, H)
			return M.drawPicker(nil)
		end
		-- everyone's card in a row along the top (Superfighters style)
		if not M_arena_online.online.watching then
			M.drawHurt(nil, ctx, W, H, M.player)
		end
		if M.uiHidden and not (M.locker and M.locker ~= 0 and M.locker ~= "") and not M.paused then
			return
		end
		local cardsBottom = M.drawCards(nil, ctx, u, W)
		if not (M.locker and M.locker ~= 0 and M.locker ~= "") then
			M.drawAdaptHud(nil, ctx, u, cardsBottom)
		end
		if not (M.locker and M.locker ~= 0 and M.locker ~= "") and not M.paused and M.state ~= "match" and not M.touch then
			M.drawSkillBox(nil, u, W, H, M.player)
		end
		if M.state == "training" then
			if not (M.locker and M.locker ~= 0 and M.locker ~= "") and (M_arena_online.online.toast and M_arena_online.online.toast ~= "" or M_arena_online.online.busyText and M_arena_online.online.busyText ~= "") then
				M.kit:text((if M_arena_online.online.busyText and M_arena_online.online.busyText ~= 0 and M_arena_online.online.busyText ~= "" and M_arena_online.online.busyText == M_arena_online.online.busyText then M_arena_online.online.busyText else M_arena_online.online.toast), (W or 0/0) / 2, (H or 0/0) - 30 * (u or 0/0), {color = (if M_arena_online.online.busyText and M_arena_online.online.busyText ~= "" then M_ui_kit.K.teal else M_ui_kit.K.gold), align = "center"})
			end
			if M_arena_online.online.training and not (M.locker and M.locker ~= 0 and M.locker ~= "") then
				M.kit:text("ROOM " .. JS.str(M_arena_online.online.trainCode) .. "  -  " .. JS.str(M_arena_online.online.trainMembers.length) .. " IN IT  -  TAB: ROOM", 8 * (u or 0/0), (H or 0/0) - 12 * (u or 0/0), {small = true, color = "#8aff9a"})
			end
			M.drawMeter(nil, ctx, u, W)
			if M.locker and M.locker ~= 0 and M.locker ~= "" then
				M.drawLocker(nil, ctx, u, W, H)
			else
				M.drawCrosshair(nil, ctx, u)
			end
			if M.paused then
				M.kit:big(function(_, b) return M.drawPause(nil, ctx, b, W, H) end)
			end
			if not (M.locker and M.locker ~= 0 and M.locker ~= "") then
				M.drawBanner(nil, ctx, u, H)
			end
			return
		end
		-- the round and the clock, under the cards
		if M.state == "fight" or M.state == "end" or M.state == "intro" then
			local left = math.max(0, (M.settings.time or 0/0) - (M.roundT or 0/0))
			local clock = (if not (M.settings.time and M.settings.time ~= 0 and M.settings.time == M.settings.time) then "" else (if M.overtime then "  OVERTIME" else "  " .. JS.str(math.floor(left / 60)) .. ":" .. JS.str(JS.S.padStart(G.String(nil, math.floor(math.fmod(left, 60))), 2, "0"))))
			local t
			do
				local _t2
				if JS.truthy(M.mode(nil).score) then
					local _t1 = JS.S.trim(clock)
					_t2 = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else M.mode(nil).name)
				else
					_t2 = "ROUND " .. JS.str(math.max(1, (M.round or 0/0))) .. JS.str(clock)
				end
				t = _t2
			end
			local two = M.teamMode(nil) and (not JS.truthy(M.mode(nil).score))
			local pw = (if two then 112 else 24) * (u or 0/0) + ((if two then 0 else M.kit:width(t)) or 0/0)
			local up = M.cardsRight < (W or 0/0) / 2 - (pw or 0/0) / 2 - 4 * (u or 0/0)
			local ty = (if up then 10 * (u or 0/0) else (cardsBottom or 0/0) + 5 * (u or 0/0))
			M.kit:box((W or 0/0) / 2 - (pw or 0/0) / 2, (ty or 0/0) - 5 * (u or 0/0), pw, (if two then 28 else 17) * (u or 0/0), "rgba(10, 14, 30, 0.62)", 8 * (u or 0/0))
			if two then
				-- BLUE 1 - 0 RED, each side in its colour
				local b, r
				do
					local _t1 = (JS.arr({[0] = 0, 1, length = 2})):map(function(_, t)
						return G.Math:max(0, JS.unpack(M.game.fighters:filter(function(_, f) return f.team == t and not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end):map(function(_, f) return f.wins end)))
					end)
					b = _t1[0]
					r = _t1[1]
				end
				local parts = JS.arr({[0] = JS.arr({[0] = "BLUE " .. JS.str(b), M.TEAMS[0].color, length = 2}), JS.arr({[0] = "  -  ", "#9aa49c", length = 2}), (JS.arr({[0] = JS.str(r) .. " RED", M.TEAMS[1].color, length = 2})), length = 3})
				local x = (W or 0/0) / 2 - (M.kit:width(parts:map(function(_, p) return p[0] end):join("")) or 0/0) / 2
				for _, _v in JS.nextItem, parts, -1 do
					local txt, c = _v[0], _v[1]
					x = (x or 0/0) + (M.kit:text(txt, x, ty, {color = c}) or 0/0)
				end
				ty = (ty or 0/0) + 11 * (u or 0/0)
			end
			M.kit:text(t, (W or 0/0) / 2, ty, {color = (if M.overtime then "#ff8a98" else "#ffffff"), align = "center", edge = false, max = (pw or 0/0) - 8 * (u or 0/0)})
			M.drawModeHud(nil, u, W, H, (ty or 0/0) + 16 * (u or 0/0))
		end
		-- kill feed, top right under the cards
		local fy = (if M.touch then (cardsBottom or 0/0) + 16 * (u or 0/0) else (if M.cardsRight < (W or 0/0) * 0.62 then 32 * (u or 0/0) else (cardsBottom or 0/0) + 9 * (u or 0/0)))
		for _, k in JS.nextItem, M.game.feed, -1 do
			k.t = (k.t or 0/0) - 0
			local a = (if k.killer and k.killer ~= 0 and k.killer ~= "" then k.killer.name else "")
			local b = k.victim.name
			local how = "[" .. JS.str(k.how) .. "]"
			local width = ((((M_ui_font.textWidth(nil, a) or 0/0) + (M_ui_font.textWidth(nil, how) or 0/0) or 0/0) + (M_ui_font.textWidth(nil, b) or 0/0) or 0/0) + 10 or 0/0) * (u or 0/0)
			local fx = (W or 0/0) - 6 * (u or 0/0) - (G.hostSafe(nil, 1) or 0/0) - width
			M.panel(nil, ctx, fx - 3 * (u or 0/0), (fy or 0/0) - 2 * (u or 0/0), width + 6 * (u or 0/0), 9 * (u or 0/0), u, (if k.victim == M.player or k.killer == M.player then "#c9a83a" else "#2a3632"))
			if a and a ~= 0 and a ~= "" then
				M_ui_font.drawText(nil, ctx, a, fx, fy, u, M.tagColor(nil, k.killer))
				fx = fx + ((M_ui_font.textWidth(nil, a) or 0/0) + 5 or 0/0) * (u or 0/0)
			end
			M_ui_font.drawText(nil, ctx, how, fx, fy, u, "#9aa49c")
			fx = fx + ((M_ui_font.textWidth(nil, how) or 0/0) + 5 or 0/0) * (u or 0/0)
			M_ui_font.drawText(nil, ctx, b, fx, fy, u, M.tagColor(nil, k.victim))
			fy = (fy or 0/0) + 13 * (u or 0/0)
		end
		M.drawBanner(nil, ctx, u, H)
		if M.state == "intro" and JS.truthy(M.mode(nil).economy) then
			if not (M.locker and M.locker ~= 0 and M.locker ~= "") then
				M.kit:text("BUY - " .. JS.str(math.max(1, math.ceil(9 - (M.stateT or 0/0)))), (W or 0/0) / 2, (H or 0/0) * 0.34 + 36 * (u or 0/0), {size = 3, color = M_ui_kit.K.gold, align = "center"})
			end
		elseif M.state == "intro" and (M.stateT or 0/0) > 0.5 then
			M.kit:text(G.String(nil, math.max(1, 3 - math.floor(((M.stateT or 0/0) - 0.5) / 0.37))), (W or 0/0) / 2, (H or 0/0) * 0.34 + 36 * (u or 0/0), {size = 3, color = M_ui_kit.K.gold, align = "center"})
		end
		if not (M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "") and M.state == "fight" and not M_arena_online.online.watching and not M.paused and M.picking(nil) then
			M.kit:big(function(_, b) return M.drawNextSkill(nil, b, W, H) end)
		end
		if not (M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "") and M.state == "fight" and not M_arena_online.online.watching then
			if (M.player.respawnT or 0/0) > 0 then
				M.kit:text("BACK IN " .. JS.str(JS.S.toFixed(M.player.respawnT, 1)), (W or 0/0) / 2, (H or 0/0) - 48 * (u or 0/0), {size = 2, color = M_ui_kit.K.teal, align = "center"})
			else
				do
					local _t3 = M.kit
					local _t2 = M.spectating and M.spectating.name
					_t3:text("SPECTATING " .. JS.str((if _t2 ~= nil then _t2 else "")), (W or 0/0) / 2, (H or 0/0) - 46 * (u or 0/0), {color = M_ui_kit.K.muted, align = "center"})
				end
			end
		end
		if M.input:down("Tab") and (M.state == "intro" or M.state == "fight" or M.state == "end") and not M.paused then
			M.drawScores(nil, ctx, u, W, H)
		end
		if M.state == "match" then
			M.kit:big(function(_, b) return M.drawMatch(nil, ctx, b, W, H) end)
		end
		if (M.locker and M.locker.use) == "shop" then
			M.drawLocker(nil, ctx, u, W, H)
		end
		if M.paused then
			M.kit:big(function(_, b) return M.drawPause(nil, ctx, b, W, H) end)
		end
		M.drawCrosshair(nil, ctx, u)
		if M_arena_online.online.active then
			M_arena_online.drawNetOverlay(nil, ctx, u, W, H)
		end
	end

	-- PICK WHEN YOU DIE: a row of the skills over the countdown - the one for your next life picked out in gold, the one
	-- under the mouse named over them. A click picks it (see nextSkillInput).
	M.drawNextSkill = function(self, u, W, H)
		local items = M.SKILL_INFO:filter(function(_, k) return M.skillOK(nil, k.key) and G.hostWallet:has(k.key) end)
		local n = items.length
		if not (n and n ~= 0 and n == n) then
			return
		end
		local t = 20 * (u or 0/0)
		local gap = 2 * (u or 0/0)
		local cols = math.max(1, math.min(n, math.floor(((M.kit.room or 0/0) - 20 * (u or 0/0) + gap) / (t + gap))))
		local rows = math.ceil(n / cols)
		local chosen = (if M.player.nextSkill ~= nil then M.player.nextSkill else M.player.skill)
		local y0 = (H or 0/0) - 64 * (u or 0/0) - rows * (t + gap)
		local hot = items:find(function(_, k) return M.kit.hover == "nextsk:" .. JS.str(k.key) end)
		local shown = hot or items:find(function(_, k) return k.key == chosen end)
		local bw = cols * (t + gap) - gap + 12 * (u or 0/0)
		M.kit:rect(math.floor((W or 0/0) / 2 - bw / 2 + 0.5), y0 - 26 * (u or 0/0), bw, rows * (t + gap) + 30 * (u or 0/0), "rgba(5, 8, 7, 0.6)")
		M.kit:text((if (M.player.lives or 0/0) > 0 then "PICK YOUR SKILL FOR THE NEXT LIFE" else "PICK YOUR SKILL FOR THE NEXT ROUND"), (W or 0/0) / 2, y0 - 22 * (u or 0/0), {small = true, color = M_ui_kit.K.muted, align = "center"})
		if shown then
			M.kit:text(shown.name, (W or 0/0) / 2, y0 - 13 * (u or 0/0), {color = shown.color, align = "center"})
		end
		items:forEach(function(_, k, i)
				local r = math.floor((i or 0/0) / cols)
				local inRow = math.min(cols, n - r * cols)
				local x = math.floor((W or 0/0) / 2 - (inRow * (t + gap) - gap) / 2 + math.fmod((i or 0/0), cols) * (t + gap) + 0.5)
				local y = y0 + r * (t + gap)
				local on = k.key == chosen
				local over = hot == k
				M.kit:rect(x - (u or 0/0), y - (u or 0/0), t + 2 * (u or 0/0), t + 2 * (u or 0/0), M_ui_kit.K.ink)
				M.kit:rect(x, y, t, t, (if on then M_ui_kit.K.gold else (if over then M_ui_kit.K.teal else k.color)))
				M.kit:rect(x + (u or 0/0), y + (u or 0/0), t - 2 * (u or 0/0), t - 2 * (u or 0/0), (if on then "#3a3212" else (if over then "#1f3a36" else "rgba(11, 16, 14, 0.85)")))
				M.kit:icon(k.img, x + 2 * (u or 0/0), y + 2 * (u or 0/0), t - 4 * (u or 0/0))
				M.kit:hit("nextsk:" .. JS.str(k.key), x, y, t, t)
			end)
	end

	M.nextSkillInput = function(self)
		local c = M.kit.click
		if M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" and M_arena_online.online.isClient then
			M.player.nextSkill = nil
		end
		if not JS.truthy(c and JS.S.startsWith(c, "nextsk:")) or M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" or not M.picking(nil) then
			return
		end
		local key = JS.S.slice(c, 7)
		if M_arena_online.online.isClient then
			M_arena_online.online:sendPick(key)
			M.player.nextSkill = key
		else
			M.game:pickNext(M.player, key)
		end
	end

	M.drawBanner = function(self, ctx, u, H)
		if not (M.banner and M.banner ~= 0 and M.banner ~= "") then
			return
		end
		local W = M.renderer.width
		ctx.globalAlpha = math.min(1, (M.banner.t or 0/0) * 3)
		M.kit:text(M.banner.text, (W or 0/0) / 2, (H or 0/0) * 0.34, {size = (if (M.kit:width(M.banner.text, {size = 3}) or 0/0) < (W or 0/0) - 20 * (u or 0/0) then 3 else 2), color = M.banner.color, align = "center"})
		-- (the scores under it: in the big font if they fit, the small one if not)
		if M.banner.sub and M.banner.sub ~= 0 and M.banner.sub ~= "" then
			M.kit:text(M.banner.sub, (W or 0/0) / 2, (H or 0/0) * 0.34 + 25 * (u or 0/0), {small = (M.kit:width(M.banner.sub) or 0/0) > (W or 0/0) - 20 * (u or 0/0), color = "#dfe4d6", align = "center"})
		end
		ctx.globalAlpha = 1
	end

	M.drawPause = function(self, ctx, u, W, H)
		M.kit:shade(0.7)
		local items = M.pauseItems(nil)
		local pw = 200 * (u or 0/0)
		local bh = 18 * (u or 0/0)
		local ph = 26 * (u or 0/0) + items.length * (bh + 5 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.floor((H or 0/0) / 2 - ph / 2 + 0.5)
		if M.touch then
			-- (two across, each as big as a thumb)
			local tw = math.min((M.kit.room or 0/0) - 12 * (u or 0/0), 360 * (u or 0/0))
			local th = 30 * (u or 0/0)
			local gap = 5 * (u or 0/0)
			local rows = math.ceil((items.length + 1) / 2)
			local all = 26 * (u or 0/0) + rows * (th + gap)
			local x0 = math.floor((W or 0/0) / 2 - tw / 2 + 0.5)
			local y0 = math.floor((H or 0/0) / 2 - all / 2 + 0.5)
			local bw = (tw - 16 * (u or 0/0) - gap) / 2
			local top = M.kit:panel(x0, y0, tw, all, {title = "PAUSED"})
			items:forEach(function(_, _p1, i)
					local id, label = _p1[0], _p1[1]
					local n = (if i == 0 then 0 else (i or 0/0) + 1)
					M.kit:button("pause:" .. JS.str(id), x0 + 8 * (u or 0/0) + math.fmod((n or 0/0), 2) * (bw + gap), (top or 0/0) + math.floor((n or 0/0) / 2) * (th + gap), (if i == 0 then tw - 16 * (u or 0/0) else bw), th, JS.S.replace(label, " (TAB)", ""), {kind = (if i == 0 then "primary" else "normal")})
				end)
			return
		end
		local y = M.kit:panel(px, py, pw, ph, {title = "PAUSED"})
		for _, _v in JS.nextItem, items, -1 do
			local id, label, key = _v[0], _v[1], _v[2]
			M.kit:button("pause:" .. JS.str(id), px + 8 * (u or 0/0), y, pw - 16 * (u or 0/0), bh, label, {kind = (if id == "resume" then "primary" else "normal")})
			M.kit:text(key, px + pw - 14 * (u or 0/0), (y or 0/0) + 7 * (u or 0/0), {small = true, color = (if id == "resume" then "#cfe0ff" else M_ui_kit.K.faint), raw = true, edge = false, align = "right"})
			y = (y or 0/0) + (bh + 5 * (u or 0/0))
		end
	end

	M.pauseInput = function(self)
		local c = (if JS.truthy(M.kit.click and JS.S.startsWith(M.kit.click, "pause:")) then JS.S.slice(M.kit.click, 6) else nil)
		if c == "resume" then
			M.paused = false
		elseif M.input:wasPressed("KeyN") or c == "sound" then
			M.soundPanel = true
		elseif c == "hud" then
			M.paused = false
			M.uiHidden = true
		elseif M.state == "training" and (M.input:wasPressed("Tab") or c == "room") then
			M.paused = false
			M.openLocker(nil, {use = "all"})
			local i = M.locker.tabs:findIndex(function(_, t) return t.custom == "room" end)
			if (i or 0/0) >= 0 then
				M.locker.tab = i
			end
		elseif M.state == "training" and (M.input:wasPressed("KeyT") or c == "clear") then
			M.stats:reset()
		elseif M.state == "training" and M_arena_online.online.training and (M.input:wasPressed("KeyL") or c == "leave") then
			M.paused = false
			M_arena_online.online:leaveTrain()
		elseif JS.truthy(M.canReset(nil)) and (M.input:wasPressed("KeyK") or c == "kill") then
			M.paused = false
			if M_arena_online.online.isClient then
				M_arena_online.online:sendAct({a = "die"})
			else
				M.player:die(nil, "RESET", 0, 0)
			end
		elseif M.input:wasPressed("KeyQ") or c == "menu" then
			M.paused = false
			if M_arena_online.online.training then
				M_arena_online.online:leaveTrain()
			end
			M.state = "lobby"
			M.banner = nil
		elseif M.input:wasPressed("KeyR") or c == "restart" or c == "reset" then
			M.paused = false
			if M.state == "training" then
				if M_arena_online.online.training then
					if M.isAdmin(nil, M.myRole(nil)) then
						M.trainDo(nil, {a = "reset"})
					end
				else
					M.startTraining(nil)
				end
			else
				M.startMatch(nil)
			end
		elseif M.input:wasPressed("KeyS") and M.state ~= "training" or c == "setup" then
			M.paused = false
			M.state = "title"
			M.banner = nil
		end
	end

	-- Hit: the screen flashes red; low on health it pulses (the main game's).
	M.drawHurt = function(self, ctx, W, H, f)
		if not (f.alive and f.alive ~= 0 and f.alive ~= "") then
			return
		end
		local low = (f.hp or 0/0) < (f.maxHp or 0/0) * 0.25
		local hurt = math.max(0, 0.5 - (f.hurtT or 0/0)) * 0.8 + (if low then 0.12 + 0.08 * math.sin((M.game.time or 0/0) * 6) else 0)
		if hurt > 0 then
			ctx.fillStyle = "rgba(150, 0, 0, " .. JS.str(math.min(0.5, hurt)) .. ")"
			ctx:fillRect(0, 0, W, H)
		end
	end

	M.drawCards = function(self, ctx, u, W)
		-- (training: only the real players get a card - not the bots put in, nor the range's own)
		local list = M.game.fighters:filter(function(_, f)
				return not (f.dummy and f.dummy ~= 0 and f.dummy ~= "") and not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") and (f == M.player or ((M.teamMode(nil) and M.state ~= "training") and f.team == M.player.team))
			end)
		local HL = math.max(6, (G.hostInset(nil) or 0/0) / (u or 0/0))
		local Wd = (W or 0/0) / (u or 0/0)
		local n = list.length
		local gap = 4
		local fit = math.floor((Wd - (if M.touch then 96 + (G.hostSafe(nil, 1) or 0/0) / (u or 0/0) else 30) - HL - gap * (n - 1)) / n)
		if fit < 80 then
			return M.drawMiniCards(nil, ctx, u, Wd, list, HL)
		end
		-- (small enough for four of them in a row, whatever the screen)
		local CW = math.min(98, fit)
		local y = 5
		local SQ = 14
		M.cardsRight = (HL + n * (CW + gap)) * (u or 0/0)
		list:forEach(function(_, f, i)
				local x = HL + (i or 0/0) * (CW + gap)
				local me = f == M.player and not M_arena_online.online.watching
				local box = function(_, bx, by, w, h, c, r, line)
						if r == nil then
							r = 0
						end
						if line == nil then
							line = nil
						end
						return M.kit:box((bx or 0/0) * (u or 0/0), (by or 0/0) * (u or 0/0), (w or 0/0) * (u or 0/0), (h or 0/0) * (u or 0/0), c, (r or 0/0) * (u or 0/0), line, u)
					end
				local say = function(_, t, tx, ty, color, o)
						if o == nil then
							o = {}
						end
						return M.kit:text(t, (tx or 0/0) * (u or 0/0), (ty or 0/0) * (u or 0/0), JS.assign({}, {small = true, color = color, raw = true, edge = false, weight = 2}, o))
					end
				box(nil, x, y, CW, 37, "rgba(10, 14, 30, 0.58)", 6)
				-- portrait, in their colour
				box(nil, x + 3, y + 3, 15, 15, "#232c4f", 4, (if f.alive and f.alive ~= 0 and f.alive ~= "" then M.tagColor(nil, f) else "#5a6690"))
				ctx:drawImage(f.parts.head, 5, 0, 22, 21, math.floor((x + 3.5) * (u or 0/0) + 0.5), math.floor((y + 4.5) * (u or 0/0) + 0.5), 14 * (u or 0/0), 13 * (u or 0/0))
				-- name; lives left and rounds won at the right of it
				local right = x + CW - 4
				local rx = right
				if M.livesShown(nil) then
					local l = (if f.lives ~= nil then f.lives else 0)
					rx = rx - ((say(nil, l, rx, y + 3.5, "#ffffff", {align = "right"}) or 0/0) / (u or 0/0) + 2)
					rx = rx - 7
					for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 0, 2, length = 3}), JS.arr({[0] = 4, 0, 2, length = 3}), JS.arr({[0] = 0, 1, 7, length = 3}), JS.arr({[0] = 1, 2, 5, length = 3}), JS.arr({[0] = 2, 3, 3, length = 3}), (JS.arr({[0] = 3, 4, 1, length = 3})), length = 6}), -1 do
						local a, b, w = _v[0], _v[1], _v[2]
						box(nil, rx + (a or 0/0), y + 3.5 + (b or 0/0), w, 1, (if (l or 0/0) > 0 then "#ff5a72" else "#5a6690"))
					end
					rx = rx - 4
				end
				if M.state ~= "training" and (f.wins or 0/0) > 0 then
					for k = 0, math.min(5, (f.wins or 0/0)) - 1e-9 do
						rx = rx - 5
						box(nil, rx, y + 4, 4, 4, "#ffc53d", 2)
					end
				end
				say(nil, (if me then "YOU" else f.name), x + 22, y + 3.5, (if f.alive and f.alive ~= 0 and f.alive ~= "" then "#ffffff" else "#8f9cc4"), {max = (rx - x - 23) * (u or 0/0)})
				-- health with the lost part trailing, stamina under it
				local bx = x + 22
				local bw = right - bx
				if f.hpShown == nil then
					f.hpShown = f.hp
				end
				f.hpShown = (f.hpShown or 0/0) + (math.max(0, (f.hp or 0/0)) - (f.hpShown or 0/0)) * math.min(1, 0.05 + (if (f.hpShown or 0/0) > (f.hp or 0/0) then 0.04 else 1))
				local k = function(_, v) return math.max(0, math.min(1, (v or 0/0) / (f.maxHp or 0/0))) end
				local low = (f.hp or 0/0) < (f.maxHp or 0/0) * 0.25
				box(nil, bx, y + 10, bw, 5, "rgba(8, 12, 34, 0.6)", 1.5)
				if (k(nil, f.hpShown) or 0/0) > 0.03 then
					box(nil, bx, y + 10, bw * (k(nil, f.hpShown) or 0/0), 5, "#ffe3b0", 1.5)
				end
				if (k(nil, f.hp) or 0/0) > 0.03 then
					box(nil, bx, y + 10, bw * (k(nil, f.hp) or 0/0), 5, (if low then "#ff3b52" else "#ff5a72"), 1.5)
				end
				box(nil, bx, y + 16, bw, 2, "rgba(8, 12, 34, 0.6)")
				if (f.stamina or 0/0) > 2 then
					box(nil, bx, y + 16, bw * (f.stamina or 0/0) / 100, 2, "#3fe0a0")
				end
				-- the four slots in a row under it: melee, the gun, grenades, the skill - what's out is lit
				local sy = y + 20
				local wide = JS.arr({[0] = SQ, CW - 6 - 6 - 2 * SQ - 20, 20, length = 3})
				M.skillSquare(nil, ctx, u, f, x + CW - 3 - SQ, sy, SQ)
				do
					local n = 1
					local cx = x + 3
					while n <= 3 do
						do
							local cw = wide[n - 1]
							local out = (if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then f.slot == n else f.alive)
							local g = f:gunIn(n)
							local img = (if not (f.alive and f.alive ~= 0 and f.alive ~= "") then nil else (if n == 1 then (if f.melee.def.fists and f.melee.def.fists ~= 0 and f.melee.def.fists ~= "" then M.FIST_ICON else f.melee.def.img) else (if n == 3 then (if (f.grenades or 0/0) > 0 then M.NADE_ART[f.nade] else nil) else g and JS.get(g, "icon", "get_icon"))))
							box(nil, cx, sy, cw, SQ, (if out then "rgba(90, 144, 255, 0.55)" else "rgba(255, 255, 255, 0.1)"), 3, (if out then "#ffffff" else nil))
							if not (img and img ~= 0 and img ~= "") then
								say(nil, n, (cx or 0/0) + (cw or 0/0) / 2, sy + 4.6, "rgba(255, 255, 255, 0.35)", {align = "center"})
								cx = (cx or 0/0) + ((wide[n - 1] or 0/0) + 2 or 0/0)
								n = n + 1
								continue
							end
							-- the picture, and beside it: rounds (in the mag / left) or grenades left
							local t = (if n == 3 then "X" .. JS.str(f.grenades) else (if g and g ~= 0 and g ~= "" then JS.str(g.ammo) .. "/" .. JS.str(JS.get(g, "reserve", "get_reserve")) else ""))
							local tw = (if t and t ~= "" then (M.kit:width(t, {small = true, weight = 2}) or 0/0) / (u or 0/0) + 2 else 0)
							if g and g ~= 0 and g ~= "" and (cw or 0/0) - tw < 14 then
								t = G.String(nil, g.ammo)
								tw = (M.kit:width(t, {small = true, weight = 2}) or 0/0) / (u or 0/0) + 2
							end
							local iw = M_combat_gunart.artW(nil, img)
							local ih = M_combat_gunart.artH(nil, img)
							local res = (if img.res ~= nil then img.res else 1)
							local room = (cw or 0/0) - tw - 2
							local sc = math.max(1, math.floor(math.min(1, room / (iw or 0/0), (SQ - 2) / (ih or 0/0)) * (u or 0/0) * (res or 0/0))) / ((u or 0/0) * (res or 0/0))
							ctx.globalAlpha = (if out then 1 else 0.6)
							ctx:drawImage(img, math.floor((((cx or 0/0) + 1 or 0/0) + (room - (iw or 0/0) * sc) / 2 or 0/0) * (u or 0/0) + 0.5), math.floor((sy + (SQ - (ih or 0/0) * sc) / 2) * (u or 0/0) + 0.5), math.floor((iw or 0/0) * sc * (u or 0/0) + 0.5), math.floor((ih or 0/0) * sc * (u or 0/0) + 0.5))
							ctx.globalAlpha = 1
							if t and t ~= "" then
								say(nil, t, ((cx or 0/0) + (cw or 0/0) or 0/0) - 2, sy + 4.6, (if g and g ~= 0 and g ~= "" and g.ammo == 0 then "#ff8a98" else (if JS.truthy(g and JS.get(g, "reloading", "get_reloading")) then "#9be4ff" else (if out then "#ffffff" else "rgba(255, 255, 255, 0.7)"))), {align = "right"})
							end
						end
						cx = (cx or 0/0) + ((wide[n - 1] or 0/0) + 2 or 0/0)
						n = n + 1
					end
				end
				-- dead: the portrait goes dark
				if not (f.alive and f.alive ~= 0 and f.alive ~= "") then
					box(nil, x + 3, y + 3, 15, 15, "rgba(10, 15, 40, 0.7)", 4)
					say(nil, (if (f.respawnT or 0/0) > 0 then JS.S.toFixed(f.respawnT, 1) else (if M.state == "training" then "DOWN" else "OUT")), x + 10.5, y + 8.5, (if (f.respawnT or 0/0) > 0 then "#9be4ff" else "#ff8a98"), {align = "center", max = 16 * (u or 0/0)})
				end
			end)
		return (y + 38) * (u or 0/0)
	end

	-- A fighter's skill, a square with its picture: edged in its colour when it's ready, in shadow (and the seconds
	-- left on it) while it waits, edged in violet while it's going.
	M.skillSquare = function(self, ctx, u, f, x, y, s)
		local sk = JS.get(f, "usingSkill", "get_usingSkill")
		local info = M.SKILL_INFO:find(function(_, k) return k.key == sk end)
		if not info then
			return
		end
		local k = (if sk == "grapple" and (f.charges or 0/0) > 0 then 1 else math.max(0, math.min(1, 1 - (f.skillCD or 0/0) / (M.cdTotal(nil, f) or 0/0))))
		local on = (if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then M.skillOn(nil, f) else f.alive)
		local ready = ((if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then k >= 1 else f.alive)) and (not on)
		M.kit:box((x or 0/0) * (u or 0/0), (y or 0/0) * (u or 0/0), (s or 0/0) * (u or 0/0), (s or 0/0) * (u or 0/0), M_ui_kit.K.night, 4 * (u or 0/0), (if on then "#d8c8ff" else (if ready then info.color else "#4a5a90")), u)
		-- (the picture just as it is in the original: every pixel of it whole, in its own colours)
		local img = info.img
		local res = (if img.res ~= nil then img.res else 1)
		local iw = (img.width or 0/0) / (res or 0/0)
		local ih = (img.height or 0/0) / (res or 0/0)
		local sz = ((s or 0/0) - 1) * (u or 0/0)
		local z = math.max(1, math.floor(math.min(sz / iw, sz / ih)))
		local w = math.floor(iw * z + 0.5)
		local h = math.floor(ih * z + 0.5)
		ctx:drawImage(img, math.floor(((x or 0/0) + (s or 0/0) / 2 or 0/0) * (u or 0/0) - w / 2 + 0.5), math.floor(((y or 0/0) + (s or 0/0) / 2 or 0/0) * (u or 0/0) - h / 2 + 0.5), w, h)
		-- while it waits, what's left of it in shadow, going up off it, and the seconds
		if on or k >= 1 then
			return
		end
		M.kit:box((x or 0/0) * (u or 0/0), (y or 0/0) * (u or 0/0), (s or 0/0) * (u or 0/0), (s or 0/0) * (u or 0/0) * (1 - k), "rgba(10, 15, 40, 0.68)", math.min(4, (s or 0/0) * (1 - k) / 2) * (u or 0/0))
		if f.alive and f.alive ~= 0 and f.alive ~= "" then
			local left = (f.skillCD or 0/0) / (M.game:cdRate() or 0/0)
			M.kit:text((if left >= 9.95 then G.String(nil, math.ceil(left)) else JS.S.toFixed(left, 1)), ((x or 0/0) + (s or 0/0) / 2 or 0/0) * (u or 0/0), (((y or 0/0) + (s or 0/0) / 2 or 0/0) - 2.4) * (u or 0/0), {small = true, color = "#ffffff", align = "center", raw = true, edge = true, weight = 3})
		end
	end

	-- Your skill, bottom right: its picture and name, Q, and how it stands - READY (lit, with a
	-- flash the moment it comes ready), going, or the wait left as a bar filling back up.
	M.drawSkillBox = function(self, u, W, H, f)
		local sk = f and JS.get(f, "usingSkill", "get_usingSkill")
		local info = M.SKILL_INFO:find(function(_, k) return k.key == sk end)
		if not info or not (f.alive and f.alive ~= 0 and f.alive ~= "") then
			return
		end
		local shots = sk == "grapple"
		local swords = sk == "demon"
		local puffed = (swords and ((f.stamina or 0/0) < 20)) or (sk == "sande" and (f.stamina or 0/0) < 15)
		local hacked = (f.hackedT or 0/0) > 0
		local cd = math.max(0, ((if f.skillCD ~= nil then f.skillCD else 0) or 0/0))
		local total = M.cdTotal(nil, f)
		local on = M.skillOn(nil, f)
		local ready = ((((if shots then (f.charges or 0/0) > 0 else cd <= 0)) and (not on)) and (not puffed)) and (not hacked)
		if ready and f.readySeen == false then
			f.readyAt = M.game.time
		end
		f.readySeen = ready
		local flash = math.max(0, 1 - ((M.game.time or 0/0) - ((if f.readyAt ~= nil then f.readyAt else -9) or 0/0)) / 0.7)
		local w = 116 * (u or 0/0)
		local h = 30 * (u or 0/0)
		local x = (W or 0/0) - w - 6 * (u or 0/0)
		local y = (H or 0/0) - h - 6 * (u or 0/0)
		if f.stolen and f.stolen ~= 0 and f.stolen ~= "" then
			M.kit:text("STOLEN - USE IT  " .. JS.str(JS.S.toFixed(math.max(0, (f.stolen.left or 0/0)), 0)) .. " S", x + w, y - 9 * (u or 0/0), {small = true, color = "#ff6ad8", align = "right"})
		end
		local edge = (if ready then info.color else (if on then "#d8c8ff" else nil))
		local ctx = M.kit.ctx
		M.kit:box(x, y, w, h, "rgba(10, 14, 30, 0.5)", 7 * (u or 0/0), edge, u)
		M.kit:pic(info.img, x + 4 * (u or 0/0), y + 4 * (u or 0/0), 22 * (u or 0/0), (if ready then info.color else nil), not ready and not on)
		-- the key, on the picture's corner
		M.kit:box(x + 18 * (u or 0/0), y + 18 * (u or 0/0), 10 * (u or 0/0), 10 * (u or 0/0), (if ready then "#ffffff" else "#8f9cc4"), 3 * (u or 0/0))
		M.kit:text("Q", x + 23 * (u or 0/0), y + 20.4 * (u or 0/0), {small = true, color = "#1d2a4d", raw = true, edge = false, weight = 3, align = "center"})
		M.kit:text(info.name, x + 31 * (u or 0/0), y + 5.5 * (u or 0/0), {color = (if ready then "#ffffff" else "#b9c4e4"), raw = true, size = 0.9, max = w - 36 * (u or 0/0)})
		if ready then
			local pulse = 0.85 + 0.15 * math.sin((M.game.time or 0/0) * 6)
			ctx.globalAlpha = pulse
			M.kit:text((if shots then "PRESS Q" else (if JS.get(f, "usingSkill", "get_usingSkill") == "adapt" then M.adaptHint(nil, f) else (if swords then "Q  -  " .. JS.str(math.min(5, math.floor((f.stamina or 0/0) / 20))) .. " OF 5 SWORDS" else "READY  -  PRESS Q"))), x + 31 * (u or 0/0), y + 17 * (u or 0/0), {small = true, color = M_ui_kit.K.green})
			ctx.globalAlpha = 1
			if shots then
				for i = 0, 1 do
					-- the shots: full, the one coming back filling up, empty
					local px = x + w - (5 + (2 - i) * 7) * (u or 0/0) + 6 * (u or 0/0)
					local k = (if i < (f.charges or 0/0) then 1 else (if i == f.charges then math.max(0, 1 - cd / (total or 0/0)) else 0))
					M.kit:rect(px, y + 17 * (u or 0/0), 5 * (u or 0/0), 5 * (u or 0/0), M_ui_kit.K.ink)
					M.kit:rect(px + (u or 0/0), y + 18 * (u or 0/0), 3 * (u or 0/0) * k, 3 * (u or 0/0), info.color)
				end
			end
		elseif hacked then
			M.kit:text("HACKED  -  " .. JS.str(JS.S.toFixed(f.hackedT, 1)) .. " S" .. JS.str((if (f.jamT or 0/0) > 0 then "  -  GUN DEAD" else "")), x + 31 * (u or 0/0), y + 17 * (u or 0/0), {small = true, color = "#3aff8a"})
		elseif on then
			do
				local _t7 = M.kit
				local _t6
				if f.guan and f.guan ~= 0 and f.guan ~= "" then
					_t6 = (if f.guan.phase == "pray" then "PRAYING..." else (if f.guan.phase == "out" then "..." else "CLICK: STRIKE  -  Q: DISMISS  -  " .. JS.str(JS.S.toFixed(math.max(0, 5 - (f.guan.t or 0/0)), 1)) .. " S"))
				else
					local _t5
					if f.truck and f.truck ~= 0 and f.truck ~= "" then
						local _t4
						if f.truck.phase == "flare" then
							_t4 = "FLARE UP..."
						else
							local _t3
							if f.truck.phase == "pick" then
								_t3 = "DRAG TO WHO IT'S AFTER  -  " .. JS.str(JS.S.toFixed(math.max(0, 5 - (f.truck.t or 0/0)), 1)) .. " S"
							else
								local _t2
								if f.truck.phase == "call" then
									_t2 = (if f.truck.inside and f.truck.inside ~= 0 and f.truck.inside ~= "" then "IN!" else "HERE IT COMES...")
								else
									local _t1 = f.truck.target and f.truck.target.name
									_t2 = "AFTER " .. JS.str((if _t1 ~= nil then _t1 else "THEM")) .. "!"
								end
								_t3 = _t2
							end
							_t4 = _t3
						end
						_t5 = _t4
					else
						_t5 = (if f.roarCast and f.roarCast ~= 0 and f.roarCast ~= "" then "DRAWING BREATH..." else (if f.adaptCast and f.adaptCast ~= 0 and f.adaptCast ~= "" then "ADAPTING TO " .. JS.str(M_arena_adapt.harmName(nil, f.adaptCast.key)) .. "..." else (if f.fang and f.fang ~= 0 and f.fang ~= "" then (if f.fang.back and f.fang.back ~= 0 and f.fang.back ~= "" then "COMING HOME..." else "Q: CALL THEM BACK  -  " .. JS.str(JS.S.toFixed(math.max(0, (M_arena_fighter.SKILL_TIME.fang or 0/0) - (f.fang.t or 0/0)), 1)) .. " S") else (if f.aurum and f.aurum ~= 0 and f.aurum ~= "" then (if (f.aurum.t or 0/0) < 0.55 then "BUILDING..." else JS.str((if JS.truthy(f.gun and f.gun.def.skillGun) then f.gun.ammo else 0)) .. " SHOTS  -  Q: PUT AWAY  -  " .. JS.str(JS.S.toFixed(math.max(0, (M_arena_fighter.SKILL_TIME.aurum or 0/0) - (f.aurum.t or 0/0)), 1)) .. " S") else (if f.reap and f.reap ~= 0 and f.reap ~= "" then "SHADOW KILL!" else (if f.jc and f.jc ~= 0 and f.jc ~= "" then (if f.jc.phase == "stance" then "AIM IT - WALLS NO MATTER" else (if f.jc.phase == "cut" then "JUDGEMENT CUT!" else "...")) else (if f.xc and f.xc ~= 0 and f.xc ~= "" then (if f.xc.phase == "fire" then "EXCALIBUR!" else (if f.xc.phase == "out" then "..." else (if f.xc.phase == "raise" then "UNVEILED..." else "GATHERING THE LIGHT - AIM IT"))) else (if f.ea and f.ea ~= 0 and f.ea ~= "" then (if f.ea.phase == "fire" then "ENUMA ELISH!" else (if f.ea.phase == "out" then "..." else "CHARGING - HOLD THE AIM ON THEM")) else (if f.phase and f.phase ~= 0 and f.phase ~= "" then "THE OTHER PLACE  -  Q: OPEN THE WAY BACK  -  " .. JS.str(JS.S.toFixed(f.phase.t, 1)) .. " S" else (if f.steal and f.steal ~= 0 and f.steal ~= "" then "HACKING " .. JS.str(math.floor(math.min(1, (f.steal.t or 0/0) / (M_arena_fighter.SKILL_TIME.steal or 0/0)) * 100 + 0.5)) .. "%" else (if f.deflect and f.deflect ~= 0 and f.deflect ~= "" then (if f.deflect.phase == "guard" then "Q: DASH  -  " .. JS.str(JS.S.toFixed(f.deflect.t, 1)) .. " S" else "CUT!") else (if f.octo and f.octo ~= 0 and f.octo ~= "" then (if (f.octo.gone or 0/0) >= 0 then "ARMS IN" else (if JS.truthy(JS.get(f.octo, "on", "get_on")) then "HOLD TO FIRE  -  Q: PUT AWAY  -  " .. JS.str(JS.S.toFixed(f.octo.left, 1)) .. " S" else "GRABBING...")) else (if f.chidori and f.chidori ~= 0 and f.chidori ~= "" then (if f.chidori.phase == "charge" then "GATHERING..." else (if f.chidori.phase == "lunge" then "LUNGE!" else (if f.chidori.phase == "stab" then "CHIDORI!" else "RUN INTO THEM" .. JS.str((if f.chidori.lunged and f.chidori.lunged ~= 0 and f.chidori.lunged ~= "" then "" else "  -  Q: LUNGE")) .. "  -  " .. JS.str(JS.S.toFixed(f.chidori.t, 1)) .. " S"))) else (if f.sande and f.sande ~= 0 and f.sande ~= "" then "ACTIVE  -  " .. JS.str(JS.S.toFixed(f.sande.t, 1)) .. " S" else (if f.lockOn and f.lockOn ~= 0 and f.lockOn ~= "" then "LOCKED ON  -  " .. JS.str(JS.S.toFixed(f.lockOn.t, 1)) .. " S" else (if f.barrier and f.barrier ~= 0 and f.barrier ~= "" then "SHIELD " .. JS.str(math.max(0, math.ceil((f.barrier.hp or 0/0)))) .. "  -  BLAST " .. JS.str(math.floor(math.max(0, 1 - (f.barrier.hp or 0/0) / (f.barrier.max or 0/0)) * 100 + 0.5)) .. "%  -  " .. JS.str(JS.S.toFixed(f.barrier.t, 1)) .. " S" else (if JS.truthy(f.card and JS.get(f.card, "on", "get_on")) then JS.str(M_arena_skillfx.CARDS[f.card.kind].name) .. "  -  " .. JS.str(JS.S.toFixed(f.card.left, 1)) .. " S" else (if JS.truthy(f.card and f.card.pick) then "DRAG TO A CARD" else (if f.card and f.card ~= 0 and f.card ~= "" then "DRAWING..." else (if f.powered and f.powered ~= 0 and f.powered ~= "" then "NEXT HIT X1.8" else "IN USE"))))))))))))))))))))
					end
					_t6 = _t5
				end
				_t7:text(_t6, x + 31 * (u or 0/0), y + 17 * (u or 0/0), {small = true, color = "#d8c8ff"})
			end
		elseif puffed and cd <= 0 then
			M.kit:text("NOT ENOUGH STAMINA", x + 31 * (u or 0/0), y + 17 * (u or 0/0), {small = true, color = "#ffa080"})
		else
			-- the wait: a bar filling back up, the seconds left beside it
			local bw = w - 31 * (u or 0/0) - 30 * (u or 0/0)
			local k = math.max(0, math.min(1, 1 - cd / (total or 0/0)))
			M.kit:rect(x + 31 * (u or 0/0), y + 18 * (u or 0/0), bw, 5 * (u or 0/0), M_ui_kit.K.ink)
			M.kit:rect(x + 32 * (u or 0/0), y + 19 * (u or 0/0), (bw - 2 * (u or 0/0)) * k, 3 * (u or 0/0), info.color)
			M.kit:text(JS.str(JS.S.toFixed((cd / (M.game:cdRate() or 0/0)), 1)) .. " S", x + w - 5 * (u or 0/0), y + 17 * (u or 0/0), {small = true, color = M_ui_kit.K.text, align = "right"})
		end
		if flash > 0 then
			ctx.globalAlpha = flash * 0.5
			M.kit:box(x, y, w, h, "#ffffff", 7 * (u or 0/0))
			ctx.globalAlpha = 1
		end
	end

	-- Cards for a crowd (more than the full ones fit): the face, the name, health.
	M.drawMiniCards = function(self, ctx, u, Wd, list, HL)
		local n = JS.len(list)
		local gap = 4
		local CW = math.max(40, math.min(84, math.floor(((Wd or 0/0) - (if M.touch then 96 + (G.hostSafe(nil, 1) or 0/0) / (u or 0/0) else 30) - (HL or 0/0) - gap * ((n or 0/0) - 1)) / (n or 0/0))))
		local y = 5
		M.cardsRight = ((HL or 0/0) + (n or 0/0) * (CW + gap) or 0/0) * (u or 0/0)
		list:forEach(function(_, f, i)
				local x = (HL or 0/0) + (i or 0/0) * (CW + gap)
				local me = f == M.player and not M_arena_online.online.watching
				M.kit:box((x or 0/0) * (u or 0/0), y * (u or 0/0), CW * (u or 0/0), 22 * (u or 0/0), "rgba(10, 14, 30, 0.58)", 6 * (u or 0/0))
				M.kit:box(((x or 0/0) + 3 or 0/0) * (u or 0/0), (y + 3) * (u or 0/0), 16 * (u or 0/0), 16 * (u or 0/0), "#232c4f", 4 * (u or 0/0), (if f.alive and f.alive ~= 0 and f.alive ~= "" then M.tagColor(nil, f) else "#5a6690"), u)
				ctx:drawImage(f.parts.head, 5, 0, 22, 21, math.floor(((x or 0/0) + 4 or 0/0) * (u or 0/0) + 0.5), math.floor((y + 5) * (u or 0/0) + 0.5), 14 * (u or 0/0), 13 * (u or 0/0))
				if not (f.alive and f.alive ~= 0 and f.alive ~= "") then
					M.kit:box(((x or 0/0) + 3 or 0/0) * (u or 0/0), (y + 3) * (u or 0/0), 16 * (u or 0/0), 16 * (u or 0/0), "rgba(10, 15, 40, 0.7)", 4 * (u or 0/0))
				end
				local o = {small = true, raw = true, edge = false, weight = 2}
				local bw = CW - 26
				local k = math.max(0, math.min(1, (f.hp or 0/0) / (f.maxHp or 0/0)))
				M.kit:text((if me then "YOU" else f.name), ((x or 0/0) + 22 or 0/0) * (u or 0/0), (y + 4) * (u or 0/0), JS.assign({}, o, {color = (if f.alive and f.alive ~= 0 and f.alive ~= "" then "#ffffff" else "#8f9cc4"), max = bw * (u or 0/0)}))
				if not (f.alive and f.alive ~= 0 and f.alive ~= "") then
					M.kit:text((if (f.respawnT or 0/0) > 0 then JS.S.toFixed(f.respawnT, 1) else "OUT"), ((x or 0/0) + 22 or 0/0) * (u or 0/0), (y + 12) * (u or 0/0), JS.assign({}, o, {color = (if (f.respawnT or 0/0) > 0 then "#9be4ff" else "#ff8a98")}))
				else
					M.kit:box(((x or 0/0) + 22 or 0/0) * (u or 0/0), (y + 12) * (u or 0/0), bw * (u or 0/0), 5 * (u or 0/0), "rgba(8, 12, 34, 0.6)", 2.5 * (u or 0/0))
					if k > 0.03 then
						M.kit:box(((x or 0/0) + 22 or 0/0) * (u or 0/0), (y + 12) * (u or 0/0), bw * k * (u or 0/0), 5 * (u or 0/0), "#ff5a72", 2.5 * (u or 0/0))
					end
				end
			end)
		return (y + 23) * (u or 0/0)
	end

	-- Hold TAB: the scores - every fighter's rounds, kills, deaths and lives, each side on its own in TEAMS.
	M.drawScores = function(self, ctx, u, W, H)
		local list = M.game.fighters:filter(function(_, f) return not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") and not (f.dummy and f.dummy ~= 0 and f.dummy ~= "") end)
		local order = function(_, a, b)
				local _t1 = (b.wins or 0/0) - (a.wins or 0/0)
				local _t2 = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else (b.kills or 0/0) - (a.kills or 0/0))
				return (if _t2 and _t2 ~= 0 and _t2 == _t2 then _t2 else ((if a.deaths ~= nil then a.deaths else 0) or 0/0) - ((if b.deaths ~= nil then b.deaths else 0) or 0/0))
			end
		local groups = (if M.teamMode(nil) then (JS.arr({[0] = 0, 1, length = 2})):map(function(_, t) return list:filter(function(_, f) return f.team == t end):sort(order) end) else JS.arr({[0] = list:sort(order), length = 1}))
		local rowH = 12 * (u or 0/0)
		local lives = M.livesShown(nil)
		local watching = (if M_arena_online.online.active then M_arena_online.online.watcherRows else JS.arr({length = 0}))
		local pw = math.min((W or 0/0) - 16 * (u or 0/0), 340 * (u or 0/0))
		local ph = ((26 * (u or 0/0) + 12 * (u or 0/0) + (groups:reduce(function(_, h, g) return ((h or 0/0) + g.length * rowH or 0/0) + (if M.teamMode(nil) then 16 * (u or 0/0) else 0) end, 0) or 0/0) or 0/0) + (if watching.length and watching.length ~= 0 and watching.length == watching.length then 12 * (u or 0/0) + watching.length * rowH else 0) or 0/0) + 4 * (u or 0/0)
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.max(8 * (u or 0/0), math.floor((H or 0/0) / 2 - (ph or 0/0) / 2 + 0.5))
		ctx.fillStyle = "rgba(5, 8, 7, 0.45)"
		ctx:fillRect(0, 0, W, H)
		local y = M.kit:panel(px, py, pw, ph, {title = "SCORES", note = JS.str(M.level.name) .. "   ROUND " .. JS.str(math.max(1, (M.round or 0/0))) .. "   FIRST TO " .. JS.str(M.settings.wins)})
		local col = {name = px + 22 * (u or 0/0), rounds = px + pw - 118 * (u or 0/0), kills = px + pw - 84 * (u or 0/0), deaths = px + pw - 50 * (u or 0/0), lives = px + pw - 12 * (u or 0/0)}
		for _, _v in JS.nextItem, JS.concat(JS.arr({[0] = JS.arr({[0] = "rounds", "ROUNDS", length = 2}), JS.arr({[0] = "kills", "KILLS", length = 2}), (JS.arr({[0] = "deaths", "DEATHS", length = 2})), length = 3}), (if lives then JS.arr({[0] = JS.arr({[0] = "lives", "LIVES", length = 2}), length = 1}) else JS.arr({length = 0}))), -1 do
			local k, label = _v[0], _v[1]
			M.kit:text(label, col[k], y, {small = true, color = M_ui_kit.K.faint, align = "right"})
		end
		M.kit:text("NAME", col.name, y, {small = true, color = M_ui_kit.K.faint})
		y = (y or 0/0) + 10 * (u or 0/0)
		for _, g in JS.nextItem, groups, -1 do
			if M.teamMode(nil) and g.length and g.length ~= 0 and g.length == g.length then
				local t = M.TEAMS[g[0].team]
				local won = G.Math:max(0, JS.unpack(g:map(function(_, f) return f.wins end)))
				M.kit:rect(px + 4 * (u or 0/0), y, pw - 8 * (u or 0/0), 13 * (u or 0/0), (if g[0].team and g[0].team ~= 0 and g[0].team ~= "" then "rgba(255, 106, 90, 0.2)" else "rgba(106, 216, 255, 0.2)"))
				M.kit:rect(px + 4 * (u or 0/0), y, 2 * (u or 0/0), 13 * (u or 0/0), t.color)
				M.kit:text(JS.str(t.name) .. " TEAM", px + 10 * (u or 0/0), (y or 0/0) + 3 * (u or 0/0), {color = t.color})
				M.kit:text(JS.str(won), col.rounds, (y or 0/0) + 3 * (u or 0/0), {color = t.color, align = "right"})
				y = (y or 0/0) + 16 * (u or 0/0)
			end
			g:forEach(function(_, f, i)
						local me = f == M.player and not M_arena_online.online.watching
						M.kit:rect(px + 4 * (u or 0/0), (y or 0/0) - 2 * (u or 0/0), pw - 8 * (u or 0/0), rowH, (if me then M_ui_kit.K.row else (if JS.truthy(math.fmod((i or 0/0), 2)) then M_ui_kit.K.rowAlt else "rgba(0, 0, 0, 0)")))
						M.kit:rect(px + 10 * (u or 0/0), y, 6 * (u or 0/0), 7 * (u or 0/0), M.tagColor(nil, f))
						local nw = M.kit:text((if me then JS.str((if f.name == "YOU" then "YOU" else JS.str(f.name) .. " (YOU)")) else f.name), col.name, y, {color = (if f.alive and f.alive ~= 0 and f.alive ~= "" then "#ffffff" else M_ui_kit.K.muted)})
						local crowned
						do
							local _t1 = M_arena_online.online.active and f.peer
							crowned = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then f.peer == M_arena_online.online.hostId else _t1)
						end
						if crowned then
							M_arena_online.online:drawCrown(M.kit, u, ((col.name or 0/0) + (nw or 0/0) or 0/0) + 4 * (u or 0/0), y)
						end
						local tagX = ((col.name or 0/0) + (nw or 0/0) or 0/0) + (if crowned then 15 else 5) * (u or 0/0)
						if f.bot and f.bot ~= 0 and f.bot ~= "" then
							M.kit:text("BOT", tagX, JS.add(y, u), {small = true, color = M_ui_kit.K.faint})
						elseif not (f.alive and f.alive ~= 0 and f.alive ~= "") and (f.respawnT or 0/0) <= 0 then
							M.kit:text("OUT", tagX, JS.add(y, u), {small = true, color = M_ui_kit.K.red})
						end
						M.kit:text(f.wins, col.rounds, y, {align = "right", color = M_ui_kit.K.gold})
						M.kit:text(f.kills, col.kills, y, {align = "right"})
						M.kit:text((if f.deaths ~= nil then f.deaths else 0), col.deaths, y, {align = "right", color = M_ui_kit.K.muted})
						if lives then
							M.kit:text((if f.lives ~= nil then f.lives else 0), col.lives, y, {align = "right", color = (if ((if f.lives ~= nil then f.lives else 0) or 0/0) > 0 then "#ff8a8a" else M_ui_kit.K.faint)})
						end
						if f.peer and f.peer ~= 0 and f.peer ~= "" then
							M_arena_online.online:tabButtons(M.kit, u, f.peer, (col.rounds or 0/0) - 38 * (u or 0/0), (y or 0/0) - (u or 0/0), rowH - 3 * (u or 0/0))
						end
						y = (y or 0/0) + rowH
					end)
		end
		-- in the room, not on the field
		if watching.length and watching.length ~= 0 and watching.length == watching.length then
			y = (y or 0/0) + 2 * (u or 0/0)
			M.kit:text("WATCHING", col.name, y, {small = true, color = M_ui_kit.K.faint})
			y = (y or 0/0) + 10 * (u or 0/0)
			for _, m in JS.nextItem, watching, -1 do
				local nw = M.kit:text(m.name, col.name, y, {color = M_ui_kit.K.muted})
				if m.next then
					M.kit:text("NEXT ROUND", ((col.name or 0/0) + (nw or 0/0) or 0/0) + 5 * (u or 0/0), JS.add(y, u), {small = true, color = M_ui_kit.K.green})
				end
				M_arena_online.online:tabButtons(M.kit, u, m.id, (col.rounds or 0/0) - 38 * (u or 0/0), (y or 0/0) - (u or 0/0), rowH - 3 * (u or 0/0))
				y = (y or 0/0) + rowH
			end
		end
	end

	-- A phone's skill lock: corners round whoever the point skill would go to, closing in and out
	M.drawPhoneLock = function(self, ctx, u, v)
		local k = M.renderer.scale
		local x = math.floor(((v.x or 0/0) - (M.renderer.left or 0/0)) * (k or 0/0) + 0.5)
		local y = math.floor(((v.y or 0/0) - 15 - (M.renderer.top or 0/0)) * (k or 0/0) + 0.5)
		local r = math.floor((15 + math.sin((M.game.time or 0/0) * 8) * 1.5) * (u or 0/0) + 0.5)
		local L = 4 * (u or 0/0)
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#050604", u, length = 2}), (JS.arr({[0] = "#7af0ff", 0, length = 2})), length = 2}), -1 do
			local col, o = _v[0], _v[1]
			ctx.fillStyle = col
			for _, sx in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
				for _, sy in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
					local cx = x + (sx or 0/0) * r
					local cy = y + (sy or 0/0) * r
					ctx:fillRect(math.min(cx, cx - (sx or 0/0) * L) - (o or 0/0), cy - (o or 0/0), (L + (u or 0/0) or 0/0) + (o or 0/0) * 2, (u or 0/0) + (o or 0/0) * 2)
					ctx:fillRect(cx - (o or 0/0), math.min(cy, cy - (sy or 0/0) * L) - (o or 0/0), (u or 0/0) + (o or 0/0) * 2, (L + (u or 0/0) or 0/0) + (o or 0/0) * 2)
				end
			end
		end
	end

	M.drawCrosshair = function(self, ctx, u)
		if not M.input.mouse.active or M_arena_online.online.watching or M.touch and not M.touchCombat(nil) then
			return
		end
		if JS.truthy(M.phoneTarget and M.phoneTarget.alive) then
			M.drawPhoneLock(nil, ctx, u, M.phoneTarget)
		end
		local d = M.renderer.dpr
		local x = math.floor((M.input.mouse.x or 0/0) * (d or 0/0) + 0.5)
		local y = math.floor((M.input.mouse.y or 0/0) * (d or 0/0) + 0.5)
		local spread = (if JS.truthy(JS.get(M.player, "weapon", "get_weapon")) then math.floor((2 + (JS.get(M.player, "weapon", "get_weapon").recoil or 0/0) * 1.2) * (JS.get(M.player, "stanceKick", "get_stanceKick") or 0/0) + 0.5) else 2)
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#050604", 1, length = 2}), (JS.arr({[0] = "#e8ffd0", 0, length = 2})), length = 2}), -1 do
			local col, o = _v[0], _v[1]
			ctx.fillStyle = col
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -spread - 3, 0, 3, 1, length = 4}), JS.arr({[0] = spread + 1, 0, 3, 1, length = 4}), JS.arr({[0] = 0, -spread - 3, 1, 3, length = 4}), (JS.arr({[0] = 0, spread + 1, 1, 3, length = 4})), length = 4}), -1 do
				local dx, dy, w, h = _v[0], _v[1], _v[2], _v[3]
				ctx:fillRect(x + ((dx or 0/0) - (o or 0/0) * 0) * (u or 0/0) - (o or 0/0) * (u or 0/0), y + (dy or 0/0) * (u or 0/0) - (o or 0/0) * (u or 0/0), ((w or 0/0) + (o or 0/0) * 2 or 0/0) * (u or 0/0), ((h or 0/0) + (o or 0/0) * 2 or 0/0) * (u or 0/0))
			end
		end
		ctx.fillStyle = "#ff5a4a"
		ctx:fillRect(x, y, u, u)
		-- reloading: a ring round the crosshair filling up
		local w = JS.get(M.player, "weapon", "get_weapon")
		if w and w ~= 0 and w ~= "" and JS.truthy(JS.get(w, "reloading", "get_reloading")) then
			local k = JS.get(w, "reloadShown", "get_reloadShown")
			local R_ = 10 * (u or 0/0)
			ctx:save()
			ctx.lineWidth = 3 * (u or 0/0)
			ctx.strokeStyle = "rgba(5, 6, 4, 0.75)"
			ctx:beginPath()
			ctx:arc(x + (u or 0/0) / 2, y + (u or 0/0) / 2, R_, 0, 6.283185307179586)
			ctx:stroke()
			ctx.lineWidth = math.max(1, 1.5 * (u or 0/0))
			ctx.strokeStyle = "#8ff0ff"
			ctx:beginPath()
			ctx:arc(x + (u or 0/0) / 2, y + (u or 0/0) / 2, R_, -1.5707963267948966, (-1.5707963267948966) + 6.283185307179586 * (k or 0/0))
			ctx:stroke()
			ctx:restore()
			M_ui_font.drawText(nil, ctx, "RELOAD", math.floor(x - (M_ui_font.textWidth(nil, "RELOAD") or 0/0) * (u or 0/0) / 2 + 0.5), math.floor(y + R_ + 4 * (u or 0/0) + 0.5), u, "#8ff0ff")
		elseif (w and JS.get(w, "waitShown", "get_waitShown")) ~= nil and (w and JS.get(w, "waitShown", "get_waitShown")) ~= nil then
			-- waiting to fire again (a bolt, a pump, a slow one): a thinner ring round the crosshair, amber, so there's no need to look at the gun
			local R_ = 8 * (u or 0/0)
			ctx:save()
			ctx.lineWidth = 2 * (u or 0/0)
			ctx.strokeStyle = "rgba(5, 6, 4, 0.6)"
			ctx:beginPath()
			ctx:arc(x + (u or 0/0) / 2, y + (u or 0/0) / 2, R_, 0, 6.283185307179586)
			ctx:stroke()
			ctx.lineWidth = u
			ctx.strokeStyle = "#ffc24a"
			ctx:beginPath()
			ctx:arc(x + (u or 0/0) / 2, y + (u or 0/0) / 2, R_, -1.5707963267948966, (-1.5707963267948966) + 6.283185307179586 * (JS.get(w, "waitShown", "get_waitShown") or 0/0))
			ctx:stroke()
			ctx:restore()
		end
	end

	M.drawTitle = function(self, ctx, u, W, H)
		M.kit:shade(0.62)
		local pw = math.min((M.kit.room or 0/0) - (if M.touch then 8 else 16) * (u or 0/0), 440 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local y = (if M.touch then 4 else 10) * (u or 0/0)
		if not M.touch then
			M.kit:text("PLAY WITH BOTS", (W or 0/0) / 2, y, {size = 2, color = "#ffffff", align = "center"})
			y = y + 21 * (u or 0/0)
		end
		local rows = (if M.touch then 7 else math.ceil(M.OPTIONS.length / 2))
		local rowH = (if M.touch then 20 else 12) * (u or 0/0)
		local colW = math.floor((pw - 18 * (u or 0/0)) / 2)
		local ph = 26 * (u or 0/0) + rows * rowH
		local cy
		do
			local _t4 = M.kit
			local _t5 = px
			local _t6 = y
			local _t7 = pw
			local _t8 = ph
			local _t3 = (if M.touch then "PLAY WITH BOTS" else "ROOM SETUP")
			local _t2
			if M.touch then
				local _t1 = M.MODES[M.settings.mode]
				_t2 = (if _t1 ~= nil then _t1 else M.MODES.ffa).desc
			else
				_t2 = "CLICK A SIDE, OR A / D, TO CHANGE"
			end
			cy = _t4:panel(_t5, _t6, _t7, _t8, {title = _t3, note = _t2})
		end
		M.OPTIONS:forEach(function(_, _p1, i)
				local k, label, vals = _p1[0], _p1[1], _p1[2]
				local at = (if M.touch then (i or 0/0) - M.menuPage * rows * 2 else i)
				if (at or 0/0) < 0 or (at or 0/0) >= rows * 2 then
					return
				end
				local deep = (if M.touch then math.min(rows, math.ceil((M.OPTIONS.length - M.menuPage * rows * 2) / 2)) else rows)
				local c = math.floor((at or 0/0) / deep)
				local r = math.fmod((at or 0/0), deep)
				local shown
				do
					local _t1 = vals:find(function(_, _p1)
						local v = _p1[0]
						return v == M.settings[k]
					end)
					local _t2 = _t1 and _t1[1]
					shown = (if _t2 ~= nil then _t2 else (if k == "skin" then M_arena_skins.skinName(nil, M.settings.skin) else "?"))
				end
				local M_
				do
					local _t1 = M.MODES[M.settings.mode]
					M_ = (if _t1 ~= nil then _t1 else M.MODES.ffa)
				end
				if k == "bots" and M_.duel and M_.duel ~= 0 and M_.duel ~= "" then
					shown = "1 (1 V 1)"
				elseif k == "bots" and M.teamMode(nil) then
					local n = JS.bor((M.settings.bots or 0/0), 1)
					shown = JS.str(n) .. " (" .. JS.str((n + 1) / 2) .. " V " .. JS.str((n + 1) / 2) .. ")"
				end
				if k == "goal" then
					shown = (if not (M_.score and M_.score ~= 0 and M_.score ~= "") then "NOT USED" else (if M_.score == "caps" then JS.str(M.CAPS[M.settings.goal]) .. " CAPTURES" else JS.str(M.settings.goal) .. " " .. JS.str((if M_.score == "tags" then "TAGS" else "KILLS"))))
				end
				if k == "wins" and M_.rounds and M_.rounds ~= 0 and M_.rounds ~= "" then
					shown = (if M_.score and M_.score ~= 0 and M_.score ~= "" then "ONE GAME" else JS.str(M_.rounds) .. " (MODE)")
				end
				if k == "lives" and (M_.respawn and M_.respawn ~= 0 and M_.respawn ~= "" or M_.oneLife and M_.oneLife ~= 0 and M_.oneLife ~= "") then
					shown = (if M_.respawn and M_.respawn ~= 0 and M_.respawn ~= "" then "ENDLESS" else "1 (MODE)")
				end
				local ox = px + 6 * (u or 0/0) + c * (colW + 6 * (u or 0/0))
				local oy = (cy or 0/0) + r * rowH
				if k == "myskill" or k == "botskill" then
					if M.menuSel == i then
						M.kit:rect(ox, oy, colW, rowH - (u or 0/0), M_ui_kit.K.row)
					end
					do
						local _t4 = M.kit
						local _t5 = "pick:" .. JS.str(k)
						local _t6 = ox
						local _t7 = oy
						local _t8 = colW
						local _t9 = rowH - (u or 0/0)
						local _t10 = label
						local _t11 = (if M.settings.skills and M.settings.skills ~= 0 and M.settings.skills == M.settings.skills then shown else "OFF")
						local _t3 = not not (M.settings.skills and M.settings.skills ~= 0 and M.settings.skills == M.settings.skills)
						local _t2
						if M.settings.skills and M.settings.skills ~= 0 and M.settings.skills == M.settings.skills then
							local _t1 = M.SKILL_INFO:find(function(_, s) return s.key == M.settings[k] end)
							_t2 = _t1 and _t1.img
						else
							_t2 = nil
						end
						_t4:select(_t5, _t6, _t7, _t8, _t9, _t10, _t11, {enabled = _t3, img = _t2})
					end
				elseif k == "map" then
					if M.menuSel == i then
						M.kit:rect(ox, oy, colW, rowH - (u or 0/0), M_ui_kit.K.row)
					end
					M.kit:select("pick:map", ox, oy, colW, rowH - (u or 0/0), label, shown)
				elseif k == "banGuns" or k == "banSkills" then
					if M.menuSel == i then
						M.kit:rect(ox, oy, colW, rowH - (u or 0/0), M_ui_kit.K.row)
					end
					M.kit:select("ban:" .. JS.str(k), ox, oy, colW, rowH - (u or 0/0), label, M.banShown(nil, M.settings[k]))
				else
					M.kit:stepper("opt:" .. JS.str(i), ox, oy, colW, rowH - (u or 0/0), label, shown, {selected = M.menuSel == i})
				end
			end)
		y = y + (ph + 4 * (u or 0/0))
		if M.touch then
			local bh = 25 * (u or 0/0)
			local pages = math.ceil(M.OPTIONS.length / (rows * 2))
			M.kit:button("back", px, y, 82 * (u or 0/0), bh, "BACK", {kind = "danger"})
			M.kit:button("page", px + 88 * (u or 0/0), y, pw - 232 * (u or 0/0), bh, (if M.menuPage + 1 < pages then "MORE SETTINGS" else "FIRST SETTINGS"))
			M.kit:button("start", px + pw - 138 * (u or 0/0), y, 138 * (u or 0/0), bh, "START MATCH", {kind = "primary"})
			return M.drawPicker(nil)
		end
		do
			local _t2 = M.kit
			local _t1 = M.MODES[M.settings.mode]
			_t2:text((if _t1 ~= nil then _t1 else M.MODES.ffa).desc, (W or 0/0) / 2, y + (u or 0/0), {small = true, color = "#ffffff", align = "center", weight = 2})
		end
		y = y + 10 * (u or 0/0)
		-- the controls, if there's room
		local ch = 26 * (u or 0/0) + M.CONTROLS.length * 9 * (u or 0/0)
		if not M.touch and y + ch + 40 * (u or 0/0) < (H or 0/0) then
			local ty = M.kit:panel(px, y, pw, ch, {title = "CONTROLS", accent = M_ui_kit.K.teal})
			M.CONTROLS:forEach(function(_, l, i)
					return M.kit:text(l, px + 8 * (u or 0/0), (ty or 0/0) + (i or 0/0) * 9 * (u or 0/0), {small = true, color = (if i == M.CONTROLS.length - 1 then "#ffa080" else M_ui_kit.K.text)})
				end)
			y = y + (ch + 8 * (u or 0/0))
		end
		M.kit:button("back", px, y, 80 * (u or 0/0), 18 * (u or 0/0), "BACK", {kind = "danger"})
		M.kit:button("start", px + pw - 130 * (u or 0/0), y, 130 * (u or 0/0), 18 * (u or 0/0), "START MATCH", {kind = "primary", selected = M.menuSel == M.OPTIONS.length})
		M.kit:hints("W S  PICK A SETTING      A D / CLICK  CHANGE IT      ENTER  START      M  BACK")
		M.drawPicker(nil)
	end

	-- The list for YOUR SKILL or BOT SKILLS; the pick goes into the setting.
	M.pickSkillSetting = function(self, k)
		local bots = k == "botskill"
		M.openPicker(nil, "pk-" .. JS.str(k), (if bots then "BOT SKILLS" else "YOUR SKILL"), M.skillItems(nil, bots), M.settings[k], function(_, key)
				JS.set(M.settings, k, key)
				M.saveSettings(nil)
				if not bots then
					M.useSkill(nil, key)
				end
			end)
	end

	M.mapThumb = function(self, key)
		if not M.mapThumbs:has(key) then
			local made = G.hostPicture(nil, "maps/" .. JS.str(key))
			if made and made ~= 0 and made ~= "" then
				M.mapThumbs:set(key, made)
			end
		end
		if not M.mapThumbs:has(key) then
			local L = M_arena_level.Level.new(M_arena_maps.MAPS[key])
			local sy = (L.pad or 0/0) * 16
			local sh = ((L.h or 0/0) - (L.pad or 0/0)) * 16
			local sw = (L.w or 0/0) * 16
			local k = math.min(1, 240 / sw)
			local c, g
			do
				local _t1 = M_engine_pixel.makeCanvas(nil, math.floor(sw * k + 0.5), math.floor(sh * k + 0.5))
				c = _t1[0]
				g = _t1[1]
			end
			g.imageSmoothingEnabled = true
			g:drawImage(L.back, 0, sy, sw, sh, 0, 0, c.width, c.height)
			g.fillStyle = "#7fe03a"
			for cy = (L.pad or 0/0), (L.h or 0/0) - 1e-9 do
				for cx = 0, (L.w or 0/0) - 1e-9 do
					if L:get(cx, cy) == 4 then
						g:fillRect(cx * 16 * k, ((cy or 0/0) - (L.pad or 0/0)) * 16 * k, 16 * k + 0.5, 16 * k + 0.5)
					end
				end
			end
			g:drawImage(L.front, 0, sy, sw, sh, 0, 0, c.width, c.height)
			M.mapThumbs:set(key, c)
		end
		return M.mapThumbs:get(key)
	end

	-- The pop-up of the maps; the pick goes to apply(key).
	M.pickMap = function(self, apply)
		local items = JS.concat(M_arena_maps.MAP_KEYS:map(function(_, key) return {key = key, label = M_arena_maps.MAPS[key].name, desc = M_arena_maps.MAPS[key].desc, thumb = M.mapThumbs:get(key), maps = true} end), JS.arr({[0] = {key = "random", label = "RANDOM", desc = "A DIFFERENT ONE EVERY MATCH"}, length = 1}))
		M.openPicker(nil, "pk-map", "MAP", items, M.settings.map, apply)
		M.picker.maps = true
	end

	M.setMap = function(self, key)
		M.settings.map = key
		M.saveSettings(nil)
		M.state = "title"
		M.banner = nil
	end

	-- Step a setting one way or the other.
	M.changeSetting = function(self, i, dir)
		local k, vals
		do
			local _t1 = M.OPTIONS[i]
			k = _t1[0]
			vals = _t1[2]
		end
		if not (JS.len(vals) and JS.len(vals) ~= 0 and JS.len(vals) == JS.len(vals)) then
			return M.openBans(nil, k)
		end
		local at = vals:findIndex(function(_, _p1)
				local v = _p1[0]
				return v == M.settings[k]
			end)
		JS.set(M.settings, k, vals[math.fmod(((JS.add(at, dir) or 0/0) + (JS.len(vals) or 0/0) or 0/0), (JS.len(vals) or 0/0))][0])
		M.saveSettings(nil)
		do
		local _t3 = k == "mode"
		if _t3 then
			local _t2 = M.MODES[M.settings.mode]
			_t3 = JS.truthy(_t2 and _t2.maps)
		end
			if _t3 then
				M.settings.map = M.MODES[M.settings.mode].maps[0]
			end
		end
		M.state = "title"
		M.banner = nil
	end

	M.titleInput = function(self)
		if M.kit.click == "page" then
			M.menuPage = math.fmod(M.menuPage + 1, math.ceil(M.OPTIONS.length / 14))
			return
		end
		local n = M.OPTIONS.length + 1
		if M.input:wasPressed("KeyW", "ArrowUp") then
			M.menuSel = math.fmod(M.menuSel + n - 1, n)
		end
		if M.input:wasPressed("KeyS", "ArrowDown") then
			M.menuSel = math.fmod(M.menuSel + 1, n)
		end
		if M.menuSel < M.OPTIONS.length then
			if M.input:wasPressed("KeyA", "ArrowLeft") then
				M.changeSetting(nil, M.menuSel, -1)
			end
			if M.input:wasPressed("KeyD", "ArrowRight") then
				M.changeSetting(nil, M.menuSel, 1)
			end
		end
		local c = M.kit.click
		if JS.truthy(c and JS.S.startsWith(c, "opt:")) then
			local i, dir
			do
				local _t1 = JS.iterable(JS.S.split(c, ":"))
				i = _t1[1]
				dir = _t1[2]
			end
			M.menuSel = JS.num(i)
			return M.changeSetting(nil, JS.num(i), JS.num(dir))
		end
		if c == "pick:map" then
			return M.pickMap(nil, M.setMap)
		end
		if JS.truthy(c and JS.S.startsWith(c, "ban:")) then
			return M.openBans(nil, JS.S.slice(c, 4))
		end
		if JS.truthy(c and JS.S.startsWith(c, "pick:")) then
			return M.pickSkillSetting(nil, JS.S.slice(c, 5))
		end
		if c == "start" or M.input:wasPressed("Enter") or M.menuSel == M.OPTIONS.length and M.input:wasPressed("Space") then
			return M.startMatch(nil)
		end
		if c == "back" or M.input:wasPressed("Escape") then
			M.state = "lobby"
		end
	end

	-- The match over: who won, everyone's rounds and kills, what next.
	M.drawMatch = function(self, ctx, u, W, H)
		M.kit:shade(0.74)
		local c = M.champion
		local rows = JS.concat(G.Set.new(JS.concat(M.game.fighters, (if M.game.leftMatch ~= nil then M.game.leftMatch else JS.arr({length = 0}))))):filter(function(_, f) return not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end):sort(function(_, a, b)
				local _t1 = (b.wins or 0/0) - (a.wins or 0/0)
				return (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else (b.kills or 0/0) - (a.kills or 0/0))
			end)
		local bh = (if M.touch then 26 else 18) * (u or 0/0)
		local pw = math.min((M.kit.room or 0/0) - 16 * (u or 0/0), (if M.touch then 350 else 320) * (u or 0/0))
		local rowH = math.min(11 * (u or 0/0), ((H or 0/0) - 76 * (u or 0/0) - bh) / math.max(1, rows.length))
		local ph = 26 * (u or 0/0) + 24 * (u or 0/0) + 12 * (u or 0/0) + rows.length * rowH + 12 * (u or 0/0) + bh
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.max((if M.touch then 2 else 8) * (u or 0/0), math.floor((H or 0/0) / 2 - ph / 2 + 0.5))
		local y = M.kit:panel(px, py, pw, ph, {title = "MATCH OVER"})
		local head = (if M.game.walkover and M.game.walkover ~= 0 and M.game.walkover ~= "" then "VICTORY!" else (if M.teamMode(nil) then JS.str(M.TEAMS[c.team].name) .. " TEAM WINS" else (if c == M.player then "YOU WIN!" else JS.str(c.name) .. " WINS")))
		M.kit:text(head, (W or 0/0) / 2, y, {size = 2, color = M.tagColor(nil, c), align = "center"})
		y = (y or 0/0) + 24 * (u or 0/0)
		local colR = px + pw - 70 * (u or 0/0)
		local colK = px + pw - 12 * (u or 0/0)
		M.kit:text("#", px + 10 * (u or 0/0), y, {small = true, color = M_ui_kit.K.faint})
		M.kit:text("NAME", px + 24 * (u or 0/0), y, {small = true, color = M_ui_kit.K.faint})
		M.kit:text("ROUNDS", colR, y, {small = true, color = M_ui_kit.K.faint, align = "right"})
		M.kit:text("KILLS", colK, y, {small = true, color = M_ui_kit.K.faint, align = "right"})
		y = (y or 0/0) + 10 * (u or 0/0)
		rows:forEach(function(_, o, i)
				M.kit:rect(px + 4 * (u or 0/0), (y or 0/0) - 2 * (u or 0/0), pw - 8 * (u or 0/0), rowH, (if o == M.player then M_ui_kit.K.row else (if JS.truthy(math.fmod((i or 0/0), 2)) then M_ui_kit.K.rowAlt else "rgba(0, 0, 0, 0)")))
				M.kit:text((i or 0/0) + 1, px + 10 * (u or 0/0), y, {color = (if i == 0 then M_ui_kit.K.gold else M_ui_kit.K.muted)})
				M.kit:text((if o == M.player and o.name ~= "YOU" then JS.str(o.name) .. " (YOU)" else o.name), px + 24 * (u or 0/0), y, {color = M.tagColor(nil, o)})
				M.kit:text(o.wins, colR, y, {align = "right"})
				M.kit:text(o.kills, colK, y, {align = "right"})
				y = (y or 0/0) + rowH
			end)
		y = (y or 0/0) + 8 * (u or 0/0)
		if M_arena_online.online.active then
			if M_arena_online.online.isHost then
				M.kit:button("back-room", px + 8 * (u or 0/0), y, pw - 16 * (u or 0/0), bh, "BACK TO THE ROOM", {kind = "primary", disabled = (M.stateT or 0/0) < 2})
			else
				M.kit:text("THE HOST WILL TAKE EVERYONE BACK TO THE ROOM", (W or 0/0) / 2, (y or 0/0) + 6 * (u or 0/0), {small = true, color = M_ui_kit.K.muted, align = "center"})
			end
			return
		end
		local bw = math.floor((pw - 16 * (u or 0/0) - 12 * (u or 0/0)) / 3)
		M.kit:button("rematch", px + 8 * (u or 0/0), y, bw, bh, "REMATCH", {kind = "primary", disabled = (M.stateT or 0/0) < 1})
		M.kit:button("setup", px + 8 * (u or 0/0) + bw + 6 * (u or 0/0), y, bw, bh, "ROOM SETUP")
		M.kit:button("menu", px + 8 * (u or 0/0) + (bw + 6 * (u or 0/0)) * 2, y, bw, bh, "LOBBY")
	end

	M.matchInput = function(self)
		local c = M.kit.click
		if (M.stateT or 0/0) > 1 and (c == "rematch" or M.input:wasPressed("Enter")) then
			M.startMatch(nil)
		elseif c == "setup" or M.input:wasPressed("KeyS") then
			M.state = "title"
			M.banner = nil
		elseif c == "menu" or M.input:wasPressed("Escape") then
			M.state = "lobby"
			M.banner = nil
		end
	end

	M.startTraining = function(self)
		M.loadMap(nil, "training")
		M.state = "training"
		M.game.obj = nil
		M.game.tags = JS.arr({length = 0})
		M.stateT = 0
		M.slow = 1
		M.paused = false
		M.banner = {text = "TRAINING", sub = (if M.touch then "TAB: GUNS AND SKILLS - LIVE FIRE, FAR RIGHT" else "TAB: GUNS, SKILLS - M: OPTIONS - LIVE FIRE, FAR RIGHT"), t = 2.4, color = "#8ff0ff"}
		M.locker = nil
		M.game.bullets = JS.arr({length = 0})
		M.game.grenades = JS.arr({length = 0})
		M.game.pickups = JS.arr({length = 0})
		M.game.feed = JS.arr({length = 0})
		M.game.blasts = JS.arr({length = 0})
		M.game.thrown = JS.arr({length = 0})
		M.game.numbers = JS.arr({length = 0})
		M.game.arrows = JS.arr({length = 0})
		M.game.voids = JS.arr({length = 0})
		M.game.fists = JS.arr({length = 0})
		M.game.galaxies = JS.arr({length = 0})
		M.game.swordSets = JS.arr({length = 0})
		M.game.punches = JS.arr({length = 0})
		M.game.bursts = JS.arr({length = 0})
		M.game.bats = JS.arr({length = 0})
		M.game.bloods = JS.arr({length = 0})
		M.game.fangs = JS.arr({length = 0})
		M.game.missiles = JS.arr({length = 0})
		M.stats:reset()
		M.player = M_arena_fighter.Fighter.new(M.game, M.images, JS.assign({}, M.ROSTER[0], {skin = M.settings.skin}))
		M.player.team = 0
		M.player.immortal = M.trainCfg.immortal
		M.player:reset(M.level.spawns[0].x, M.level.spawns[0].y)
		M.player.grenades = 3
		-- the dummies: a crash-test look, they never go down
		local dummies = M.level.dummies:map(function(_, d)
				local f = M_arena_fighter.Fighter.new(M.game, M.images, {name = "DUMMY", color = "#e8c86a", hue = 30, sat = 0})
				f.team = 9
				f:reset(((d.x or 0/0) + 0.5 or 0/0) * 16, (d.y or 0/0) * 16)
				f.gun = nil
				f.tall = d.tall
				f:give(M.pick(nil, M.GUN_POOL), 0)
				f.slot = 2
				f.grenades = 0
				f.immortal = true
				f.dummy = true
				f.skill = M.pick(nil, M.BOT_SKILLS:filter(function(_, k) return k ~= "steal" end))
				f.name = M.skillName(nil, f.skill)
				f.patrol = (if d.patrol and d.patrol ~= 0 and d.patrol ~= "" then d.patrol:map(function(_, c) return ((c or 0/0) + 0.5 or 0/0) * 16 end) else nil)
				f.quick0 = (if d.fast and d.fast ~= 0 and d.fast ~= "" then 1 else 0.6)
				if d.shooter and d.shooter ~= 0 and d.shooter ~= "" then
					f.name = "SHOOTER"
					f.shooter = d.shooter
					f.fixedAim = (if d.aim ~= nil then d.aim else 3.141592653589793)
					f.zone = d.zone:map(function(_, v) return (v or 0/0) * 16 end)
					f:give((if d.gun ~= nil then d.gun else "m4a1"), 9999)
					f.gun.ammo = f.gun:get_magSize()
					f.facing = (if math.cos((f.fixedAim or 0/0)) < 0 then -1 else 1)
				end
				f.walk = 1
				f.home0 = {x = f.x, y = f.y}
				return f
			end)
		M.game.fighters = JS.concat(JS.arr({[0] = M.player, length = 1}), dummies)
		M.makeWardrobe(nil)
		M.decoys = JS.arr({length = 0})
		M.bots = JS.arr({length = 0})
		-- every crate and drum, to put it back a while after it's smashed
		M.game.racks = M.level.props:map(function(_, spec, i) return {spec = spec, prop = M.game.props[i], t = 0} end)
	end

	-- the wardrobe: each look on a stand (not in the fight: nothing hits them)
	M.makeWardrobe = function(self)
		M.game.mannequins = M.level.wardrobe:map(function(_, d, i)
				local sk = M_arena_skins.SKINS[1 + math.fmod((i or 0/0), M_arena_skins.SKINS.length - 1)]
				local f = M_arena_fighter.Fighter.new(M.game, M.images, {name = sk.name, skin = sk.key})
				f:reset(((d.x or 0/0) + 0.5 or 0/0) * 16, (d.y or 0/0) * 16)
				f.gun = nil
				f.slot = 1
				f.mannequin = sk.key
				return f
			end)
	end

	-- What a shooter does. It starts up only with you in its bay. wall: fires at the same place, over and over, whoever's
	-- there. aim: fires short bursts at you, its hand not quite steady - and only with a clear line from the gun to all of
	-- you for a moment (behind cover, or just come out from it, it holds its fire, the gun lowered). Neither moves.
	M.shooterControl = function(self, f, dt)
		local tgt
		do
			local _t1 = M.nearestTrainee(nil, f.x, f.y, function(_, t) return (t.x or 0/0) >= (f.zone[0] or 0/0) and (t.x or 0/0) < (f.zone[1] or 0/0) end)
			tgt = (if _t1 ~= nil then _t1 else M.player)
		end
		local w = f.gun
		local here
		do
			local _t1 = M.trainCfg.shooters and tgt.alive
			here = ((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then (tgt.x or 0/0) >= (f.zone[0] or 0/0) else _t1)) and ((tgt.x or 0/0) < (f.zone[1] or 0/0))
		end
		if w and w ~= 0 and w ~= "" and (w.ammo or 0/0) <= 0 then
			w.ammo = JS.get(w, "magSize", "get_magSize")
		end
		f.shootT = JS.add((if f.shootT ~= nil then f.shootT else M.rand(nil, 0, 1)), dt)
		local cyc = math.fmod((f.shootT or 0/0), (if f.shooter == "wall" then 1.1 else 1.7))
		local on = here and cyc < (if f.shooter == "wall" then 0.55 else 0.6)
		if f.shooter == "wall" then
			return JS.assign({}, M.IDLE, {aim = f.fixedAim, fire = on})
		end
		local tx = tgt.x
		local ty = (tgt.y or 0/0) - 14
		local a0 = math.atan2(ty - ((f.y or 0/0) - 14), (tx or 0/0) - (f.x or 0/0))
		local gx = (f.x or 0/0) + math.cos(a0) * 16
		local gy = (f.y or 0/0) - 14 + math.sin(a0) * 16
		local sees = (here and (not JS.truthy(JS.get(tgt, "hidden", "get_hidden")))) and ((JS.arr({[0] = -20, -14, -4, length = 3})):every(function(_, up) return M.game:los(gx, gy, tx, (tgt.y or 0/0) + (up or 0/0)) end))
		f.seenT = (if sees then JS.add((if f.seenT ~= nil then f.seenT else 0), dt) else 0)
		if not sees then
			return JS.assign({}, M.IDLE, {aim = (if (tgt.x or 0/0) < (f.x or 0/0) then 2.541592653589793 else 0.6)})
		end
		return JS.assign({}, M.IDLE, {aim = a0 + math.sin(((M.game.time or 0/0) * 2.3 + (f.x or 0/0) or 0/0)) * 0.05, fire = on and ((f.seenT or 0/0) > 0.25)})
	end

	-- A bot to practise on that moves and dodges and shoots back (you can't die here, and it can't either).
	M.toggleSparring = function(self)
		if M.bots.length and M.bots.length ~= 0 and M.bots.length == M.bots.length then
			M.game.fighters = M.game.fighters:filter(function(_, f) return not (f.sparring and f.sparring ~= 0 and f.sparring ~= "") end)
			M.bots = JS.arr({length = 0})
			return
		end
		local f = M_arena_fighter.Fighter.new(M.game, M.images, {name = "SPARRING", color = "#ff8a5a", hue = 200, sat = 1})
		f.team = 8
		f.bot = true
		f.immortal = true
		f.sparring = true
		f:reset((M.player.x or 0/0) + (if (M.player.x or 0/0) < M.PW / 2 then 160 else -160), M.player.y)
		f:give("m4a1", 900)
		f.slot = 2
		f.skill = M.pick(nil, M.BOT_SKILLS)
		f.name = "SPARRING - " .. JS.str(M.skillName(nil, f.skill))
		M.game.fighters:push(f)
		M.bots = JS.arr({[0] = M_arena_ai.Bot.new(M.game, f, 0.7), length = 1})
	end

	M.updateTraining = function(self, dt)
		if M.state ~= "training" then
			return
		end
		M.stats:update()
		-- everyone training (online, all of them): the room's settings on them; down, back in at their spawn
		do
			for _, t in JS.nextItem, M.trainees(nil), -1 do
				t.immortal = M.trainCfg.immortal
				if not (t.alive and t.alive ~= 0 and t.alive ~= "") then
					do
					local _t1 = JS.add((if t.tDead ~= nil then t.tDead else 0), dt)
					t.tDead = _t1
						if (_t1 or 0/0) > 2 then
							M.respawnTrainee(nil, t)
						end
					end
					continue
				end
				if M.trainCfg.endless and t.gun and t.gun ~= 0 and t.gun ~= "" and not (t.gun.def.skillGun and t.gun.def.skillGun ~= 0 and t.gun.def.skillGun ~= "") then
					t.gun.ammo = JS.get(t.gun, "magSize", "get_magSize")
					if JS.truthy(JS.get(t.gun, "reloading", "get_reloading")) then
						t.gun:cancelReload()
					end
				end
				if (t.hurtT or 0/0) > 2.5 then
					t.hp = math.min((t.maxHp or 0/0), ((t.hp or 0/0) + (t.maxHp or 0/0) * (dt or 0/0) or 0/0))
				end
				if (t.grenades or 0/0) < 1 and (t.grenadeCD or 0/0) <= 0 then
					t.grenades = 1
				end
			end
		end
		-- the bots put in: killed, back where they were put a moment later (if they're to be)
		do
			for _, f in JS.nextItem, M.game.fighters, -1 do
				do
				local _t2 = f.tbot and f.tbot ~= 0 and f.tbot ~= "" and not (f.alive and f.alive ~= 0 and f.alive ~= "") and f.tbot.death == "back"
				if _t2 then
					local _t1 = JS.add((if f.tDead ~= nil then f.tDead else 0), dt)
					f.tDead = _t1
					_t2 = (_t1 or 0/0) > 3
				end
					if _t2 then
						f:reset(f.home.x, f.home.y)
						f.immortal = f.tbot.death == "never"
						f:give(M.pick(nil, M.GUN_POOL), 900)
						f.slot = 2
						f.tDead = 0
						f.shield = 1
						do
							local _t3 = M.bots:find(function(_, b) return b.f == f end)
							if _t3 then
								_t3:reset()
							end
						end
						M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 12, 0, -1, "#ff8a5a")
					end
				end
			end
		end
		do
			for _, r in JS.nextItem, M.game.racks, -1 do
				if not (r.prop.dead and r.prop.dead ~= 0 and r.prop.dead ~= "") then
					continue
				end
				do
				r.t = JS.add(r.t, dt)
				local _t1 = r.t
					if (_t1 or 0/0) < 6 then
						continue
					end
				end
				-- not into someone standing there
				local x, y
				do
					local _t2 = r.spec
					x = _t2.x
					y = _t2.y
				end
				if M.game.fighters:some(function(_, f)
					return (((if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then math.abs((f.x or 0/0) - (x or 0/0)) < 16 else f.alive)) and ((f.y or 0/0) > (y or 0/0) - 30)) and ((f.y or 0/0) - 28 < (y or 0/0))
				end) then
					continue
				end
				do
					local _t3 = M_arena_props.placeProps(nil, JS.arr({[0] = r.spec, length = 1}), M.level)
					r.prop = _t3[0]
				end
				r.t = 0
				M.game.props:push(r.prop)
				M.game.fx:sparks(x, (y or 0/0) - (JS.get(r.prop, "h", "get_h") or 0/0) / 2, 8, 0, -1, "#8ff0ff")
			end
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if not (f.dummy and f.dummy ~= 0 and f.dummy ~= "") then
				continue
			end
			if (f.hurtT or 0/0) > 2.5 then
				f.hp = f.maxHp
			end
			-- (the gun held low, pointed at the floor a way ahead - at ease)
			local ease = function(_, dir) return (if (dir or 0/0) > 0 then 0.6 else 2.541592653589793) end
			local c = M.IDLE
			if f.shooter and f.shooter ~= 0 and f.shooter ~= "" then
				c = M.shooterControl(nil, f, dt)
			elseif f.patrol and f.patrol ~= 0 and f.patrol ~= "" then
				if (f.x or 0/0) < (f.patrol[0] or 0/0) then
					f.walk = 1
				end
				if (f.x or 0/0) > (f.patrol[1] or 0/0) then
					f.walk = -1
				end
				c = JS.assign({}, M.IDLE, {move = (f.walk or 0/0) * ((if f.quick0 ~= nil then f.quick0 else 0.6) or 0/0), aim = ease(nil, f.walk)})
			else
				local t = M.nearestTrainee(nil, f.x, f.y)
				c = JS.assign({}, M.IDLE, {aim = ease(nil, (if not (t and t ~= 0 and t ~= "") then f.facing else (if (t.x or 0/0) < (f.x or 0/0) then -1 else 1)))})
			end
			f:update(dt, c)
		end
	end

	M.teleport = function(self, f, at)
		if not JS.truthy(f and f.alive) or not (at and at ~= 0 and at ~= "") then
			return
		end
		f.x = at.x
		f.y = at.y
		f.vy = 0
		f.vx = 0
		f.onLadder = false
		f.hook = nil
		while JS.truthy(f:hits((f.x or 0/0) - 5, (f.y or 0/0) - 28, (f.x or 0/0) + 5, f.y)) do
			f.y = (f.y or 0/0) - 1
		end
		M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 12, 0, -1, "#8ff0ff")
		M.game.lights:flash(f.x, (f.y or 0/0) - 14, 80, "120, 230, 255", 0.2)
	end

	-- Someone training back in after going down: at their own spawn if they've saved one, otherwise where everyone starts.
	M.respawnTrainee = function(self, f)
		local s = (if f.saveSpawn ~= nil then f.saveSpawn else M.defaultSpawn(nil))
		f:reset(s.x, s.y)
		f.immortal = M.trainCfg.immortal
		f.grenades = 3
		f.shield = 1
		f.beamT = 0
		f.tDead = 0
		while JS.truthy(f:hits((f.x or 0/0) - 5, (f.y or 0/0) - 28, (f.x or 0/0) + 5, f.y)) do
			f.y = (f.y or 0/0) - 1
		end
		M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 16, 0, -1, "#8ff0ff")
	end

	M.spawnTrainBot = function(self, o, by)
		if M.game.fighters:filter(function(_, f) return f.tbot end).length >= 12 then
			return
		end
		local ally = (if o.side == "ally" and by and by ~= 0 and by ~= "" then by else nil)
		local n
		do
			M.trainBotN = M.trainBotN + 1
			local _t1 = M.trainBotN
			n = _t1
		end
		local f = M_arena_fighter.Fighter.new(M.game, M.images, {name = "BOT " .. JS.str(n), color = (if ally and ally ~= 0 and ally ~= "" then "#7affa0" else "#ff8a5a"), hue = math.fmod(n * 53, 360), sat = 1.2, skin = M_arena_skins.SKINS[1 + math.fmod(n - 1, M_arena_skins.SKINS.length - 1)].key})
		local ox = (if by and by ~= 0 and by ~= "" then (by.x or 0/0) + ((if by.facing and by.facing ~= 0 and by.facing ~= "" and by.facing == by.facing then by.facing else 1) or 0/0) * 48 else M.defaultSpawn(nil).x)
		local oy = (if by and by ~= 0 and by ~= "" then by.y else M.defaultSpawn(nil).y)
		local at
		do
			local _t4
			if by and by ~= 0 and by ~= "" and not M.level:solidAt(ox, (oy or 0/0) - 14) then
				_t4 = {x = ox, y = oy}
			else
				local _t1 = by and by.x
				local _t3 = (if _t1 ~= nil then _t1 else ox)
				local _t2 = by and by.y
				_t4 = {x = _t3, y = (if _t2 ~= nil then _t2 else oy)}
			end
			at = _t4
		end
		f.team = 200 + n
		f.bot = true
		f.tbot = {fight = not not (o.fight and o.fight ~= 0 and o.fight ~= ""), dmg = not not (o.dmg and o.dmg ~= 0 and o.dmg ~= ""), death = (if (JS.arr({[0] = "back", "stay", "never", length = 3})):includes(o.death) then o.death else "back"), skill = not not (o.skill and o.skill ~= 0 and o.skill ~= ""), n = n, ally = ally}
		f.home = at
		f:reset(at.x, at.y)
		while JS.truthy(f:hits((f.x or 0/0) - 5, (f.y or 0/0) - 28, (f.x or 0/0) + 5, f.y)) do
			f.y = (f.y or 0/0) - 1
		end
		f.immortal = f.tbot.death == "never"
		f.noDmg = not (f.tbot.dmg and f.tbot.dmg ~= 0 and f.tbot.dmg ~= "")
		f.still = not (f.tbot.fight and f.tbot.fight ~= 0 and f.tbot.fight ~= "")
		f:give(M.pick(nil, M.GUN_POOL), 900)
		f.slot = 2
		f.skill = (if f.tbot.skill and f.tbot.skill ~= 0 and f.tbot.skill ~= "" then M.pick(nil, M.BOT_SKILLS) else nil)
		f.name = JS.str((if ally and ally ~= 0 and ally ~= "" then "ALLY" else "BOT")) .. " " .. JS.str(n) .. JS.str((if f.skill and f.skill ~= 0 and f.skill ~= "" then " - " .. JS.str(M.skillName(nil, f.skill)) else ""))
		f.facing = (if by and by ~= 0 and by ~= "" then -((if by.facing and by.facing ~= 0 and by.facing ~= "" and by.facing == by.facing then by.facing else 1) or 0/0) else -1)
		M.game.fighters:push(f)
		M.bots:push(M_arena_ai.Bot.new(M.game, f, 0.85))
		M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 14, 0, -1, "#ff8a5a")
	end

	M.removeTrainBots = function(self, pred)
		local gone = G.Set.new(M.game.fighters:filter(function(_, f) return (if f.tbot and f.tbot ~= 0 and f.tbot ~= "" and f.tbot == f.tbot then pred(nil, f) else f.tbot) end))
		for _, f in JS.of(gone) do
			M.game.fx:mist(f.x, (f.y or 0/0) - 12, 10)
		end
		M.game.fighters = M.game.fighters:filter(function(_, f) return not gone:has(f) end)
		M.bots = M.bots:filter(function(_, b) return not gone:has(b.f) end)
	end

	-- the range as it started: every crate and drum back, the dummies where they stood, healed
	M.resetRange = function(self)
		do
			for _, r in JS.nextItem, M.game.racks, -1 do
				if r.prop.dead and r.prop.dead ~= 0 and r.prop.dead ~= "" or not M.game.props:includes(r.prop) then
					do
						local _t1 = M_arena_props.placeProps(nil, JS.arr({[0] = r.spec, length = 1}), M.level)
						r.prop = _t1[0]
					end
					r.t = 0
					M.game.props:push(r.prop)
				end
			end
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			if f.dummy and f.dummy ~= 0 and f.dummy ~= "" then
				f.hp = f.maxHp
				if f.home0 and f.home0 ~= 0 and f.home0 ~= "" then
					f.x = f.home0.x
					f.y = f.home0.y
				end
			end
		end
	end

	-- Something done from the room panel: here if it's our game, sent to the host if not.
	M.trainDo = function(self, m)
		if M_arena_online.online.isClient then
			M_arena_online.online:sendAct(m)
		else
			M.trainAct(nil, M.player, {id = M_arena_online.online.me and M_arena_online.online.me(M_arena_online.online), role = "root"}, m)
		end
	end

	M.trainAct = function(self, f, member, m)
		local role
		do
			local _t1 = member and member.role
			role = (if _t1 ~= nil then _t1 else "player")
		end
		local admin = M.isAdmin(nil, role)
		do
			local _t1 = m and m.a
			if _t1 == "set" then
				if admin and JS.has(M.trainCfg, m.k) then
					do
						local _t2 = m.k
						JS.set(M.trainCfg, _t2, not not (m.v and m.v ~= 0 and m.v ~= ""))
					end
					if m.k == "cooldowns" then
						for _, t in JS.nextItem, M.trainees(nil), -1 do
							t.skillCD = 0
						end
					end
				end
			elseif _t1 == "bot" then
				if admin and f and f ~= 0 and f ~= "" then
					M.spawnTrainBot(nil, (if m.o ~= nil then m.o else {}), f)
				end
			elseif _t1 == "unbot" then
				if admin then
					M.removeTrainBots(nil, function(_, b) return b.tbot.n == m.n end)
				end
			elseif _t1 == "unbots" then
				if admin then
					M.removeTrainBots(nil, function(_) return true end)
				end
			elseif _t1 == "reset" then
				if admin then
					M.resetRange(nil)
				end
			elseif _t1 == "spsave" then
				if JS.truthy(f and f.alive) and f.onGround and f.onGround ~= 0 and f.onGround ~= "" then
					f.saveSpawn = {x = f.x, y = f.y}
					M.game.fx:sparks(f.x, (f.y or 0/0) - 2, 10, 0, -1, "#8aff9a")
				end
			elseif _t1 == "spclear" then
				if f and f ~= 0 and f ~= "" then
					f.saveSpawn = nil
				end
			elseif _t1 == "spgo" then
				do
					local _t3 = f
					local _t2 = f and f.saveSpawn
					M.teleport(nil, _t3, (if _t2 ~= nil then _t2 else M.defaultSpawn(nil)))
				end
			elseif _t1 == "area" then
				M.teleport(nil, f, M.trainAreas(nil)[m.i])
			elseif _t1 == "goto" then
				local o = M.game.fighters:find(function(_, q) return q.nid == m.nid and q.alive end)
				if o and o ~= 0 and o ~= "" and o ~= f then
					M.teleport(nil, f, {x = (o.x or 0/0) - ((if o.facing and o.facing ~= 0 and o.facing ~= "" and o.facing == o.facing then o.facing else 1) or 0/0) * 16, y = o.y})
				end
			elseif _t1 == "die" then
				if JS.truthy(f and f.alive) then
					f:die(nil, "RESET", 0, 0)
				end
			elseif _t1 == "skin" then
				if f and f ~= 0 and f ~= "" and (M_arena_skins.SKINS:some(function(_, k) return k.key == m.k end) or JS.truthy(M_arena_skins.skinOf(nil, m.k))) then
					f:setSkin(m.k)
					M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 14, 0, -1, "#ffd25a")
				end
			elseif _t1 == "kick" then
				if M_arena_online.online.isHost and m.id ~= (member and member.id) and (role == "root" or admin and M_arena_online.online:roleOf(m.id) == "player") then
					M_arena_online.online:trainKick(m.id)
				end
			elseif _t1 == "role" then
				if M_arena_online.online.isHost and role == "root" then
					M_arena_online.online:setRole(m.id, m.role)
				end
			elseif _t1 == "code" then
				if M_arena_online.online.isHost and role == "root" then
					M_arena_online.online:renewCode()
				end
			end
		end
	end

	-- (the host) an armory item for a player in the room
	M.trainTake = function(self, f, kind, key)
		if kind == "cooldown" then
			return M.trainAct(nil, f, {role = M_arena_online.online:roleOf(f.peer)}, {a = "set", k = "cooldowns", v = not M.trainCfg.cooldowns})
		end
		local it = M.LOCKERS.all:tabs():filter(function(_, t) return not (t.custom and t.custom ~= 0 and t.custom ~= "") end):flatMap(function(_, t) return t.items end):find(function(_, q) return q.kind == kind and (if q.key ~= nil then q.key else nil) == (if key ~= nil then key else nil) end)
		if it and it ~= 0 and it ~= "" then
			M.takeItem(nil, it, f)
		end
	end

	M.trainJoin = function(self, _p1)
		local id = _p1.id
		local name = _p1.name
		local skill = _p1.skill
		local i = _p1.i
		local skin = _p1.skin
		local f = M_arena_fighter.Fighter.new(M.game, M.images, JS.assign({}, {name = name}, M.TRAIN_LOOKS[math.fmod(((if i ~= nil then i else 1) or 0/0), M.TRAIN_LOOKS.length)], {skin = (if JS.truthy(M_arena_skins.skinOf(nil, skin)) then skin else nil)}))
		f.peer = id
		f.team = 100 + ((if i ~= nil then i else 1) or 0/0)
		local s = M.defaultSpawn(nil)
		f:reset((s.x or 0/0) + math.fmod(((if i ~= nil then i else 1) or 0/0), 4) * 14, s.y)
		f.immortal = M.trainCfg.immortal
		f.grenades = 3
		f.skill = (if M.SKILL_INFO:some(function(_, k) return k.key == skill end) then skill else nil)
		M.game.fighters:push(f)
		return f
	end

	-- typing the code: letters and numbers, BACKSPACE, ENTER joins, M stops
	M.trainTyping = function(self)
		for _, code in JS.of(M.input.pressed) do
			if code == "Enter" then
				local v = M.trainEdit.draft
				M.trainEdit = nil
				M_arena_online.online:joinTrainRoom(v)
				return
			end
			if code == "Escape" then
				M.trainEdit = nil
				return
			end
			if code == "Backspace" then
				M.trainEdit.draft = JS.S.slice(M.trainEdit.draft, 0, -1)
			elseif (JS.len(M.trainEdit.draft) or 0/0) < 5 and JS.truthy(JS.S.startsWith(code, "Key")) then
				M.trainEdit.draft = JS.add(M.trainEdit.draft, JS.S.slice(code, 3))
			elseif (JS.len(M.trainEdit.draft) or 0/0) < 5 and JS.truthy(JS.S.startsWith(code, "Digit")) then
				M.trainEdit.draft = JS.add(M.trainEdit.draft, JS.S.slice(code, 5))
			end
		end
	end
end
local function run()

end
return hoist, run
end
