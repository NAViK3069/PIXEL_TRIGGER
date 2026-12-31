-- arena/adapt.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/adapt.js"]
local function hoist()
	M.nameSkills = function(self, map, skills)
		M.names = map
		for k, s in JS.entriesOf(skills) do
			for _, h in JS.of((if s.hits ~= nil then s.hits else JS.arr({length = 0}))) do
				JS.set(M.HOW, h, "skill:" .. JS.str(k))
			end
		end
		for k, n in JS.entriesOf(map) do
			if M.HOW[n] == nil then
				JS.set(M.HOW, n, "skill:" .. JS.str(k))
			end
		end
	end

	-- What's just hurt v, as the wheel knows it: { key, ref } (ref: the gun, blade or skill, for its picture) or null.
	M.harmFrom = function(self, v)
		if v.hitSrc and v.hitSrc ~= 0 and v.hitSrc ~= "" then
			return {key = v.hitSrc, ref = (if v.hitRef ~= nil then v.hitRef else nil)}
		end
		local h = v.hitHow
		if not (h and h ~= 0 and h ~= "") then
			return nil
		end
		local key = (if M.HOW[h] ~= nil then M.HOW[h] else "how:" .. JS.str(h))
		return {key = key, ref = (if JS.truthy(JS.S.startsWith(key, "skill:")) then JS.S.slice(key, 6) else nil)}
	end

	-- Its name, for the screen.
	M.harmName = function(self, key)
		if not (key and key ~= 0 and key ~= "") then
			return ""
		end
		local kind, k
		do
			local _t1 = JS.iterable(JS.S.split(key, ":"))
			kind = _t1[0]
			k = _t1[1]
		end
		if kind == "gun" then
			return (if M.GUNS[k] ~= nil then M.GUNS[k] else "GUNS")
		end
		if kind == "skill" then
			return (if M.names[k] ~= nil then M.names[k] else JS.S.toUpperCase(k))
		end
		if kind == "how" then
			return k
		end
		return (if M.OTHER[key] ~= nil then M.OTHER[key] else JS.S.toUpperCase(key))
	end

	M.drawWheel = function(self, ctx, x, y, r, ang, tilt, light)
		if tilt == nil then
			tilt = 1
		end
		if light == nil then
			light = 0
		end
		local px = function(_, X, Y, c)
				ctx.fillStyle = c
				ctx:fillRect(math.floor((X or 0/0) + 0.5), math.floor((Y or 0/0) + 0.5), 1, 1)
			end
		local at = function(_, a, rr)
				return JS.arr({[0] = (x or 0/0) + math.cos((a or 0/0)) * (rr or 0/0), ((y or 0/0) + math.sin((a or 0/0)) * (rr or 0/0) * (tilt or 0/0)), length = 2})
			end
		local spokes = JS.arr({length = 0})
		for i = 0, 7 do
			spokes:push((ang or 0/0) + i * 3.141592653589793 / 4)
		end
		local back = function(_, a) return math.sin((a or 0/0)) < 0 and (tilt or 0/0) < 0.9 end
		-- the far spokes and knobs, then the rim, then the near ones
		local spoke = function(_, a)
				local far = back(nil, a)
				do
					for s = 2, (r or 0/0) - 1e-9, 0.5 do
						local X, Y
						do
							local _t1 = at(nil, a, s)
							X = _t1[0]
							Y = _t1[1]
						end
						px(nil, X, Y, (if far then M.GOLD.dark else (if (light or 0/0) > 0.5 then M.GOLD.hi else M.GOLD.mid)))
					end
				end
			end
		local knob = function(_, a)
				local far = back(nil, a)
				local X, Y
				do
					local _t1 = at(nil, a, (r or 0/0) + 2.5)
					X = _t1[0]
					Y = _t1[1]
				end
				local s = (if (r or 0/0) > 10 then 2 else 1)
				ctx.fillStyle = M.GOLD.ink
				ctx:fillRect(math.floor((X or 0/0) + 0.5) - s, math.floor((Y or 0/0) + 0.5) - s, s * 2 + 1, s * 2 + 1)
				ctx.fillStyle = (if far then M.GOLD.dark else M.GOLD.mid)
				ctx:fillRect(math.floor((X or 0/0) + 0.5) - s + 1, math.floor((Y or 0/0) + 0.5) - s + 1, s * 2 - 1, s * 2 - 1)
				if not far then
					px(nil, (X or 0/0) - (if s > 1 then 1 else 0), (Y or 0/0) - (if s > 1 then 1 else 0), (if (light or 0/0) > 0.3 then M.GOLD.hi else M.GOLD.lit))
				end
			end
		for _, a in JS.nextItem, spokes, -1 do
			if back(nil, a) then
				spoke(nil, a)
				knob(nil, a)
			end
		end
		-- the rim: dark edges, gold, lit on its upper side
		local n = math.ceil((r or 0/0) * 7)
		do
			for i = 0, n - 1e-9 do
				local a = i / n * 3.141592653589793 * 2
				local up = -math.sin(a) * (if (tilt or 0/0) < 0.9 then -1 else 1)
				local far = (tilt or 0/0) < 0.9 and math.sin(a) < 0
				local ox, oy
				do
					local _t1 = at(nil, a, (r or 0/0) + 1)
					ox = _t1[0]
					oy = _t1[1]
				end
				local mx, my
				do
					local _t2 = at(nil, a, r)
					mx = _t2[0]
					my = _t2[1]
				end
				local ix, iy
				do
					local _t3 = at(nil, a, (r or 0/0) - 1)
					ix = _t3[0]
					iy = _t3[1]
				end
				px(nil, ox, oy, M.GOLD.ink)
				px(nil, mx, my, (if far then M.GOLD.dark else (if (light or 0/0) > 0.6 then M.GOLD.hi else (if up > 0.3 then M.GOLD.lit else M.GOLD.mid))))
				if (r or 0/0) > 6 then
					px(nil, ix, iy, (if far then M.GOLD.ink else M.GOLD.dark))
				end
			end
		end
		for _, a in JS.nextItem, spokes, -1 do
			if not back(nil, a) then
				spoke(nil, a)
				knob(nil, a)
			end
		end
		-- the hub
		ctx.fillStyle = M.GOLD.ink
		ctx:fillRect(math.floor((x or 0/0) + 0.5) - 2, math.floor((y or 0/0) + 0.5) - 1, 5, 3)
		ctx.fillStyle = (if (light or 0/0) > 0.4 then M.GOLD.hi else M.GOLD.lit)
		ctx:fillRect(math.floor((x or 0/0) + 0.5) - 1, math.floor((y or 0/0) + 0.5) - 1, 3, 2)
	end
end
local function run()
	-- Adaptation (skill, Q): a dharma wheel turning over the head. Whatever last did something to you - a sniper's
	-- round, a grenade, a skill, a drum going up, being caught in someone's Sandevistan - Q, and the wheel turns: a
	-- moment adapting (ADAPT_SPIN), and from then on that does nothing to you. Up to ADAPT_MAX things at once: a fourth
	-- pushes the first out.
	--
	-- What a thing is, to the wheel, is its harm key:
	--   'gun:<class>'   - shot by a gun of that sort (sniper, rifle, smg, pistol, shotgun, lmg): any gun of it
	--   'melee'         - a blade, a blunt thing, fists     'thrown' - something thrown at you
	--   'grenade'       - a grenade's blast                 'barrel' - an explosive drum's
	--   'skill:<key>'   - a skill (its own key, as in SKILL_CD)
	--   'how:<HOW>'     - anything else that hurts, by the name it goes by (hitHow)
	-- Being hurt names it by itself (harmFrom, below): a shot, a blast or a melee blow says what it is as it lands
	-- (hitSrc, hitRef on the one it lands on); a skill's hits go by their hitHow, which skills.js maps to the skill
	-- (SKILLS[k].hits - a new skill's hits are found by its name anyway). What isn't a hit is noted where it happens
	-- (Fighter.noteHarm): caught in a Sandevistan, hacked, a hit stopped by a blue shield, a buff card's other side.
	--
	-- And what adapting to something does, beyond its damage (Fighter.adaptedTo, and where each is checked):
	--   skill:sande  - its stopped world doesn't stop you        skill:shield - your hits go through blue shields
	--   skill:decoy / skill:cloak / skill:cards - you see whoever's hidden by it (the double's maker, the cloaked, the
	--   phantom)                                                  skill:hack / skill:steal - they can't hack you
	--   skill:galaxy - the black hole doesn't drag you            skill:cards - its other side does nothing to you
	-- (nothing imported: fighter.js uses this, and skills.js needs fighter.js - main.js hands the skills in, nameSkills)
	M.ADAPT_MAX = 3
	M.ADAPT_SPIN = 1.2
	M.ADAPT_CD = 10
	M.ADAPT_RECENT = 8
	M.GUNS = JS.ordered({sniper = "SNIPERS", rifle = "RIFLES", smg = "SMGS", pistol = "PISTOLS", shotgun = "SHOTGUNS", lmg = "MACHINE GUNS"}, {"sniper", "rifle", "smg", "pistol", "shotgun", "lmg"})
	M.OTHER = JS.ordered({melee = "MELEE", thrown = "THROWN WEAPONS", grenade = "GRENADES", barrel = "EXPLOSIVE DRUMS"}, {"melee", "thrown", "grenade", "barrel"})
	-- skill names (main.js hands them in: SKILL_INFO's), and the hits each skill's known by (skills.js: SKILLS[k].hits)
	M.names = {}
	M.HOW = JS.ordered({GRENADE = "grenade", THROWN = "thrown", FISTS = "melee"}, {"GRENADE", "THROWN", "FISTS"})
	-- ---------- the wheel ----------
	-- Pixels: a gold rim with a dark edge, eight spokes from a hub, and a knob at the end of each spoke out past the rim,
	-- lit from above. (x, y) its middle, r the rim, ang how far it's turned, tilt how flat it's seen (1: face on; small:
	-- lying flat over a head, seen from the side). light: 0..1, how much it's shining.
	M.GOLD = JS.ordered({ink = "#2a1a06", dark = "#7a5414", mid = "#c89a3a", lit = "#f0c860", hi = "#fff4c0"}, {"ink", "dark", "mid", "lit", "hi"})
end
return hoist, run
end
