-- arena/skills.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/skills.js"]
local M_arena_fighter = R["arena/fighter.js"]
local function hoist()
	-- Every skill's danger to `me` that's on its way: [{ d, f, t, eta }] - d the shape, eta how long till it reaches them.
	M.dangersTo = function(self, me, G_)
		local out = JS.arr({length = 0})
		local cx = me.x
		local cy = (me.y or 0/0) - 14
		do
			for _, f in JS.of(G_.fighters) do
				if f == me or not (f.alive and f.alive ~= 0 and f.alive ~= "") or not JS.truthy(G_:foes(f, me)) then
					continue
				end
				local list
				do
					local _t1 = M.SKILLS[JS.get(f, "usingSkill", "get_usingSkill")]
					list = _t1 and _t1.danger and _t1.danger(_t1, f, G_)
				end
				if not (list and list ~= 0 and list ~= "") then
					continue
				end
				for _, d in JS.of(list) do
					if d.line and d.line ~= 0 and d.line ~= "" then
						local ux = math.cos((d.a or 0/0))
						local uy = math.sin((d.a or 0/0))
						local dx = (cx or 0/0) - (d.x or 0/0)
						local dy = cy - (d.y or 0/0)
						local along = dx * ux + dy * uy
						if along < (-10) or along > (d.len or 0/0) or math.abs(dx * uy - dy * ux) > ((d.w or 0/0) + 8 or 0/0) then
							continue
						end
						out:push({d = d, f = f, eta = (d.t or 0/0) + math.max(0, along - (d.front or 0/0)) / (d.speed or 0/0)})
					elseif JS.hypot((cx or 0/0) - (d.x or 0/0), cy - (d.y or 0/0)) < ((d.r or 0/0) + 8 or 0/0) and (not (d.los and d.los ~= 0 and d.los ~= "") or JS.truthy(G_:los(d.x, d.y, cx, cy))) then
						out:push({d = d, f = f, eta = d.t})
					end
				end
			end
		end
		return out
	end

	-- On a phone: the foe a point skill goes to - the one nearest the way it's aimed, within its reach (and not too far
	-- off that way). null: none, or not this skill / not now. now: Q's going down (or would: for showing who it'd be).
	M.phoneLock = function(self, f, G_, now)
		local s = M.SKILLS[JS.get(f, "usingSkill", "get_usingSkill")]
		if not (s and s ~= 0 and s ~= "") or s.aim ~= "point" and s.aim ~= "pick" or not (f.alive and f.alive ~= 0 and f.alive ~= "") then
			return nil
		end
		local ready = (f.skillCD or 0/0) <= 0 and not ((f.hackedT or 0/0) > 0) and not JS.truthy(JS.get(f, "skillBusy", "get_skillBusy"))
		if not (now and now ~= 0 and now ~= "" and ready) and not (JS.truthy(JS.get(f, "skillBusy", "get_skillBusy")) and JS.truthy(s.aiming and s.aiming(s, f))) then
			return nil
		end
		local sx = f.x
		local sy = (f.y or 0/0) - 14
		local ax = math.cos((f.aim or 0/0))
		local ay = math.sin((f.aim or 0/0))
		local best = nil
		local bs = math.huge
		for _, v in JS.of(G_.fighters) do
			if v == f or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed")) or not JS.truthy(G_:foes(f, v)) then
				continue
			end
			local p = (if f.seen and f.seen ~= 0 and f.seen ~= "" then f:seen(v) else v)
			local dx = (p.x or 0/0) - (sx or 0/0)
			local dy = (p.y or 0/0) - 14 - sy
			local d = JS.hypot(dx, dy)
			if d > (JS.get(s, "reach", "get_reach") or 0/0) * 1.15 or d < 1 then
				continue
			end
			local off = math.acos(math.max(-1, math.min(1, (dx * ax + dy * ay) / d)))
			if off > 0.5 then
				continue
			end
			local score = off + d / (JS.get(s, "reach", "get_reach") or 0/0) * 0.15
			if score < (bs or 0/0) then
				bs = score
				best = v
			end
		end
		return best
	end

	-- Anything a skill should be in and isn't: said in the console (once). lists: { name: [keys] }.
	M.checkSkills = function(self, lists)
		local all = G.Object:keys(M_arena_fighter.SKILL_CD)
		local have = JS.assign({}, {SKILLS = G.Object:keys(M.SKILLS)}, lists)
		for name, keys in JS.entriesOf(have) do
			local missing = all:filter(function(_, k) return not JS.truthy(JS.S.includes(keys, k)) end)
			if missing.length and missing.length ~= 0 and missing.length == missing.length then
				G.console:warn("skills missing from " .. JS.str(name) .. ": " .. JS.str(missing:join(", ")))
			end
		end
	end
end
local function run()
	M.chest = function(_, f) return {x = f.x, y = (f.y or 0/0) - 14} end
	M.SKILLS = JS.ordered({
			grapple = JS.ordered({hits = JS.arr({[0] = "GRAPPLE", length = 1}), aim = "dir", reach = 360}, {"hits", "aim", "reach"}),
			cloak = JS.ordered({hits = JS.arr({[0] = "BACKSTAB", length = 1}), aim = "self"}, {"hits", "aim"}),
			decoy = {aim = "self"},
			archery = JS.ordered({hits = JS.arr({[0] = "ARROW", length = 1}), aim = "self"}, {"hits", "aim"}),
			murasaki = JS.ordered({
			hits = JS.arr({[0] = "MURASAKI", length = 1}),
			aim = "dir",
			danger = function(_, f)
			return (if f.mura and f.mura ~= 0 and f.mura ~= "" and (f.mura.t or 0/0) > 0.44000000000000006 then JS.arr({[0] = JS.assign({}, {line = true}, M.chest(nil, f), {a = f.aim, w = 22, len = 600, t = 1.1 - (f.mura.t or 0/0), front = 0, speed = 760}), length = 1}) else nil)
		end,
		}, {"hits", "aim", "danger"}),
			blaze = JS.ordered({
			hits = JS.arr({[0] = "FLAME FIST", length = 1}),
			aim = "dir",
			reach = 180,
			danger = function(_, f)
			return (if (f.blaze and f.blaze.phase) == "charge" then JS.arr({[0] = JS.assign({}, {line = true}, M.chest(nil, f), {a = f.aim, w = 18, len = 200, t = 0.7 - ((if f.blaze.t ~= nil then f.blaze.t else 0) or 0/0), front = 0, speed = 560}), length = 1}) else nil)
		end,
		}, {"hits", "aim", "reach", "danger"}),
			galaxy = JS.ordered({
			hits = JS.arr({[0] = "GALAXY", length = 1}),
			aim = "point",
			reach = 240,
			danger = function(_, f, G_)
			local out = JS.arr({length = 0})
			if f.gal and f.gal ~= 0 and f.gal ~= "" then
				out:push({x = f.gal.x, y = f.gal.y, r = 115, t = math.max(0, 0.8 - (f.gal.t or 0/0))})
			end
			for _, o in JS.of((if G_.galaxies ~= nil then G_.galaxies else JS.arr({length = 0}))) do
				if o.owner == f and not (o.boomed and o.boomed ~= 0 and o.boomed ~= "") then
					out:push({x = o.x, y = o.y, r = 115, t = 0})
				end
			end
			return out
		end,
		}, {"hits", "aim", "reach", "danger"}),
			demon = JS.ordered({hits = JS.arr({[0] = "FLYING SWORDS", length = 1}), aim = "self"}, {"hits", "aim"}),
			lock = JS.ordered({hits = JS.arr({[0] = "TARGET LOCK", length = 1}), aim = "pick", reach = 480, aiming = function(_, f) return not not (f.lockOn and f.lockOn ~= 0 and f.lockOn ~= "") end}, {"hits", "aim", "reach", "aiming"}),
			shield = JS.ordered({hits = JS.arr({[0] = "BLUE SHIELD", length = 1}), aim = "self"}, {"hits", "aim"}),
			cards = JS.ordered({hits = JS.arr({[0] = "BUFF CARDS", length = 1}), aim = "self"}, {"hits", "aim"}),
			hack = {aim = "self"},
			sande = {aim = "self"},
			vampire = JS.ordered({hits = JS.arr({[0] = "BATS", length = 1}), aim = "self"}, {"hits", "aim"}),
			deflect = JS.ordered({hits = JS.arr({[0] = "DEFLECT", length = 1}), aim = "dir"}, {"hits", "aim"}),
			chidori = JS.ordered({
			hits = JS.arr({[0] = "CHIDORI", length = 1}),
			aim = "point",
			reach = 218.4,
			aiming = function(_, f)
			return not not (f.chidori and f.chidori ~= 0 and f.chidori ~= "") and not (f.chidori.lunged and f.chidori.lunged ~= 0 and f.chidori.lunged ~= "")
		end,
		}, {"hits", "aim", "reach", "aiming"}),
			octo = {aim = "dir"},
			steal = JS.ordered({aim = "pick", reach = 150}, {"aim", "reach"}),
			jumper = JS.ordered({hits = JS.arr({[0] = "RIFT", length = 1}), aim = "self"}, {"hits", "aim"}),
			fang = JS.ordered({hits = JS.arr({[0] = "GOLDEN FANGS", length = 1}), aim = "dir", reach = 420}, {"hits", "aim", "reach"}),
			aurum = {aim = "dir"},
			reap = JS.ordered({hits = JS.arr({[0] = "SHADOW KILL", length = 1}), aim = "self"}, {"hits", "aim"}),
			ea = JS.ordered({
			hits = JS.arr({[0] = "ENUMA ELISH", length = 1}),
			aim = "dir",
			reach = 900,
			danger = function(_, f)
			local m = f.ea
			if not (m and m ~= 0 and m ~= "") then
				return nil
			end
			if m.phase == "charge" and (m.t or 0/0) > 0.5599999999999999 then
				return JS.arr({[0] = JS.assign({}, {line = true}, M.chest(nil, f), {a = f.aim, w = 28, len = 900, t = 1.4 - (m.t or 0/0) + 0.1, front = 0, speed = 2600}), length = 1})
			end
			if m.phase == "fire" then
				return JS.arr({[0] = JS.assign({}, {line = true}, M.chest(nil, f), {a = m.a, w = 28, len = 900, t = math.max(0, 0.1 - (m.t or 0/0)), front = m.len, speed = 2600}), length = 1})
			end
			return nil
		end,
		}, {"hits", "aim", "reach", "danger"}),
			excal = JS.ordered({
			hits = JS.arr({[0] = "EXCALIBUR", length = 1}),
			aim = "dir",
			reach = 1000,
			danger = function(_, f)
			local m = f.xc
			if not (m and m ~= 0 and m ~= "") then
				return nil
			end
			if m.phase == "charge" and (m.t or 0/0) > 0.65 then
				return JS.arr({[0] = JS.assign({}, {line = true}, M.chest(nil, f), {a = f.aim, w = 34, len = 1000, t = 1.3 - (m.t or 0/0) + 0.45 + 0.14, front = 0, speed = 1900}), length = 1})
			end
			if m.phase == "guide" then
				return JS.arr({[0] = JS.assign({}, {line = true}, M.chest(nil, f), {a = m.a, w = 34, len = 1000, t = 0.45 - (m.t or 0/0) + 0.14, front = 0, speed = 1900}), length = 1})
			end
			if m.phase == "fire" then
				return JS.arr({[0] = JS.assign({}, {line = true}, M.chest(nil, f), {a = m.a, w = 34, len = 1000, t = math.max(0, 0.14 - (m.t or 0/0)), front = m.len, speed = 1900}), length = 1})
			end
			return nil
		end,
		}, {"hits", "aim", "reach", "danger"}),
			judge = JS.ordered({
			hits = JS.arr({[0] = "JUDGEMENT CUT", length = 1}),
			aim = "point",
			reach = 300,
			aiming = function(_, f) return (f.jc and f.jc.phase) == "stance" end,
			danger = function(_, f)
			return (if (f.jc and f.jc.phase) == "stance" then JS.arr({[0] = {x = f.jc.x, y = f.jc.y, r = 60, t = 0.45 - (f.jc.t or 0/0)}, length = 1}) else nil)
		end,
		}, {"hits", "aim", "reach", "aiming", "danger"}),
			adapt = {aim = "self"},
			roar = JS.ordered({
			aim = "self",
			danger = function(_, f)
			return (if f.roarCast and f.roarCast ~= 0 and f.roarCast ~= "" then JS.arr({[0] = {x = f.x, y = (f.y or 0/0) - 14, r = 150, t = 0.4 - (f.roarCast.t or 0/0), los = true}, length = 1}) else nil)
		end,
		}, {"aim", "danger"}),
			truck = JS.ordered({
			hits = JS.arr({[0] = "ICE TRUCK", length = 1}),
			aim = "self",
			danger = function(_, f)
			return (if (f.truck and f.truck.phase) == "ride" then JS.arr({[0] = {x = (f.truck.tx or 0/0) + (f.truck.dir or 0/0) * 84 * 0.3, y = (f.truck.ty or 0/0) - 18, r = 44, t = 0}, length = 1}) else nil)
		end,
		}, {"hits", "aim", "danger"}),
			guanyin = JS.ordered({
			hits = JS.arr({[0] = "GUANYIN", length = 1}),
			aim = "self",
			danger = function(_, f)
			local _t1 = f.guan and f.guan.arms:filter(function(_, a) return not (a.hit and a.hit ~= 0 and a.hit ~= "") end):map(function(_, a) return {x = a.tx, y = a.ty, r = 38, t = math.max(0, 0.24 - (a.t or 0/0))} end)
			return (if _t1 ~= nil then _t1 else nil)
		end,
		}, {"hits", "aim", "danger"}),
		}, {"grapple", "cloak", "decoy", "archery", "murasaki", "blaze", "galaxy", "demon", "lock", "shield", "cards", "hack", "sande", "vampire", "deflect", "chidori", "octo", "steal", "jumper", "fang", "aurum", "reap", "ea", "excal", "judge", "adapt", "roar", "truck", "guanyin"})
end
return hoist, run
end
