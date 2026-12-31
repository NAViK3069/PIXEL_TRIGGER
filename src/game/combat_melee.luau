-- combat/melee.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["combat/melee.js"]
local M_combat_gunart = R["combat/gunart.js"]
local M_combat_gunbuild = R["combat/gunbuild.js"]
local M_engine_pixel = R["engine/pixel.js"]
local function hoist()
	-- A blade from x0, L long, between rows y0 (spine) and y1 (edge); the last
	-- `tip` columns sweep the spine down to the point. clip: the edge rises to the
	-- point instead (a clip point / katana tip). Spine dark, flat bright, edge brightest.
	M.blade = function(self, s, x0, L, y0, y1, tip, _p7)
		if _p7 == nil then
			_p7 = {}
		end
		local spine = _p7.spine
		if spine == nil then
			spine = "c"
		end
		local flat = _p7.flat
		if flat == nil then
			flat = "l"
		end
		local edge = _p7.edge
		if edge == nil then
			edge = "S"
		end
		local clip = _p7.clip
		if clip == nil then
			clip = false
		end
		local fuller = _p7.fuller
		if fuller == nil then
			fuller = false
		end
		for i = 0, (L or 0/0) - 1e-9 do
			local x = (x0 or 0/0) + i
			local k = math.max(0, i - ((L or 0/0) - (tip or 0/0))) / (tip or 0/0)
			local top = y0
			local bot = y1
			if clip then
				bot = math.floor((y1 or 0/0) - ((y1 or 0/0) - (y0 or 0/0)) * k * k + 0.5)
			else
				top = math.floor(((y0 or 0/0) + ((y1 or 0/0) - (y0 or 0/0)) * k * k or 0/0) + 0.5)
			end
			if (top or 0/0) > (bot or 0/0) then
				continue
			end
			for y = (top or 0/0), (bot or 0/0) do
				s:set(x, y, (if y == top then spine else (if y == bot then edge else flat)))
			end
			if fuller and (bot or 0/0) - (top or 0/0) > 3 and i > 2 and i < (L or 0/0) - (tip or 0/0) then
				s:set(x, (top or 0/0) + 1, "c")
			end
		end
	end

	-- A round haft from x0 to x1 on centre row cy, `r` px either side, wood (or anything).
	M.haft = function(self, s, x0, x1, cy, r, _p6, grain)
		if _p6 == nil then
			_p6 = JS.arr({[0] = "v", "w", "W", "x", length = 4})
		end
		local lo, mid, hi, top = _p6[0], _p6[1], _p6[2], _p6[3]
		if grain == nil then
			grain = true
		end
		for x = (x0 or 0/0), (x1 or 0/0) do
			for y = (cy or 0/0) - (r or 0/0), (JS.add(cy, r) or 0/0) do
				local c = (if y == (cy or 0/0) - (r or 0/0) then top else (if y == JS.add(cy, r) then lo else (if y < (cy or 0/0) then hi else mid)))
				if grain and c == mid and (M.hash(nil, JS.sar((x or 0/0), 2), y) or 0/0) < 0.25 then
					c = lo
				end
				s:set(x, y, c)
			end
		end
	end

	-- grip wrap: crossing bands
	M.wrap = function(self, s, x0, x1, cy, r, a, b)
		if a == nil then
			a = "g"
		end
		if b == nil then
			b = "f"
		end
		for x = (x0 or 0/0), (x1 or 0/0) do
			for y = (cy or 0/0) - (r or 0/0), (JS.add(cy, r) or 0/0) do
				s:set(x, y, (if math.fmod(((x or 0/0) + y or 0/0), 3) == 0 then b else a))
			end
		end
	end

	-- The cordless chainsaw, drawn from code so the chain can run: a motor body with
	-- a loop handle on top and a pistol grip at the back, a battery pack slotted
	-- into its rear, and a bar whose teeth move round it (phase = how far along).
	M.chainsawArt = function(self, s, phase, pack)
		if pack == nil then
			pack = true
		end
		s:rect(8, 0, 12, 2, "h"):rect(6, 2, 2, 2, "h"):rect(20, 2, 2, 2, "h")
		s:rect(6, 4, 18, 10, "a"):rect(6, 4, 18, 1, "A"):rect(6, 5, 18, 1, "A"):rect(8, 12, 16, 2, "R")
		for x = 10, 17, 2 do
			s:rect(x, 8, 1, 3, "f")
		end
		s:rect(22, 6, 2, 2, "h"):rect(22, 10, 2, 2, "h")
		s:rect(2, 14, 10, 2, "h"):rect(2, 12, 2, 2, "h"):rect(10, 12, 2, 2, "h")
		if pack then
			M.packArt(nil, s, 0, 4)
		end
		s:rect(24, 8, 30, 6, "d"):rect(24, 8, 30, 1, "c"):rect(24, 10, 30, 2, "e")
		s:rect(52, 9, 2, 4, "c")
		-- chain teeth: along the top they run out to the tip, along the bottom back in
		for x = 24, 53 do
			if math.fmod(x - (phase or 0/0) * 2 + 600, 6) < 2 then
				s:set(x, 7, "S")
			end
			if math.fmod(x + (phase or 0/0) * 2, 6) < 2 then
				s:set(x, 14, "S")
			end
		end
		s:rect(54, 9 + math.fmod((phase or 0/0), 3) * 2, 1, 2, "S")
	end

	M.packArt = function(self, s, x, y) s:rect(x, y, 6, 10, "h"):rect((x or 0/0) + 2, (y or 0/0) + 2, 2, 6, "y"):set((x or 0/0) + 2, (y or 0/0) + 2, "Y") end

	M.MeleeWeapon = JS.class("MeleeWeapon")
	M.MeleeWeapon.ctor = function(self, def)
		self.def = def
		self.art = def.art
		self.attach = {}
		self.t = -1
		self.side = 1
		self.move = nil
		self.step = 0
		self.hand = "R"
		self.sinceHit = 99
		self.rest = (if def.rest ~= nil then def.rest else 0)
		self.climb = self.rest
		self.engage = 0
		self.holdT = 0
		self.chain = 0
		self.charge = (if def.battery and def.battery ~= 0 and def.battery ~= "" then 100 else 0)
		self.reload = -1
		self.recoil = 0
		self.drawT = 0.25
		self.cooldown = 0
		self.sawing = 0
		self.events = JS.arr({length = 0})
		self.hits = G.Set.new()
	end

	M.MeleeWeapon.prototype.get_icon = function(self) return self.def.img end

	M.MeleeWeapon.prototype.get_reloading = function(self) return (self.reload or 0/0) >= 0 end

	M.MeleeWeapon.prototype.get_raising = function(self) return math.max(0, (self.drawT or 0/0) / 0.25) end

	M.MeleeWeapon.prototype.get_muzzle = function(self) return JS.get(self.art.points, "muzzle", "get_muzzle") end

	M.MeleeWeapon.prototype.get_striking = function(self)
		if self.def.style == "saw" then
			return (self.sawing or 0/0) > 0
		end
		return (self.t or 0/0) >= 0.28 and (self.t or 0/0) < 0.5
	end

	-- This hit's reach, arc and damage: a thrust reaches further down a narrow
	-- line and hits one thing; a slash sweeps wide; the last hit of a combo hits harder.
	M.MeleeWeapon.prototype.get_reach = function(self) return (if self.move == "thrust" then (JS.get(self.def, "reach", "get_reach") or 0/0) * 1.2 else JS.get(self.def, "reach", "get_reach")) end

	M.MeleeWeapon.prototype.get_arc = function(self)
		return (if self.move == "slash" then math.max((JS.get(self.def, "arc", "get_arc") or 0/0), 1.8) else math.min((JS.get(self.def, "arc", "get_arc") or 0/0), 0.7))
	end

	M.MeleeWeapon.prototype.get_damage = function(self) return (JS.get(self.def, "damage", "get_damage") or 0/0) * (if self.step == 2 then 1.25 else 1) end

	-- An upward swing is made with the weapon turned over, so its edge leads the
	-- way up; it turns back as it settles into the stance again.
	M.MeleeWeapon.prototype.get_flipped = function(self) return self.move == "slash" and (self.side or 0/0) < 0 and (self.t or 0/0) >= 0 and (self.t or 0/0) < 0.85 end

	M.MeleeWeapon.prototype.get_single = function(self) return self.move ~= "slash" and self.def.style ~= "saw" end

	-- Start an attack (or keep sawing). Returns true if something started.
	M.MeleeWeapon.prototype.attack = function(self, held)
		if (self.drawT or 0/0) > 0 then
			return false
		end
		if self.def.style == "saw" then
			if (self.reload or 0/0) >= 0 or self.def.battery and self.def.battery ~= 0 and self.def.battery ~= "" and (self.charge or 0/0) <= 0 then
				return false
			end
			self.sawing = 0.12
			return true
		end
		if (self.t or 0/0) >= 0 or (self.cooldown or 0/0) > 0 then
			return false
		end
		self.step = (if (self.sinceHit or 0/0) < 0.45 then math.fmod(((self.step or 0/0) + 1 or 0/0), 3) else 0)
		do
			local _t1 = M.COMBOS[(if self.def.fists and self.def.fists ~= 0 and self.def.fists ~= "" then "fists" else (if self.def.combo ~= nil then self.def.combo else self.def.style))]
			self.move = (if _t1 ~= nil then _t1 else M.COMBOS.swing)[self.step]
		end
		if self.move == "slash" then
			self.side = -(self.side or 0/0)
		end
		if self.move == "jab" then
			self.hand = (if self.step == 1 then "L" else "R")
		end
		self.t = 0
		self.hits:clear()
		return true
	end

	M.MeleeWeapon.prototype.update = function(self, dt)
		JS.setLength(self.events, 0)
		self.drawT = (self.drawT or 0/0) - (dt or 0/0)
		self.cooldown = (self.cooldown or 0/0) - (dt or 0/0)
		local d = self.def
		local rest = self.rest
		-- turned toward the cursor while attacking; back into the stance a moment after
		if (self.t or 0/0) >= 0 or (self.sawing or 0/0) > 0 then
			self.engage = math.min(1, ((self.engage or 0/0) + (dt or 0/0) * 12 or 0/0))
			self.holdT = 0.35
		else
			self.holdT = (self.holdT or 0/0) - (dt or 0/0)
			local _t1 = self.holdT
			if (_t1 or 0/0) <= 0 then
				self.engage = math.max(0, (self.engage or 0/0) - (dt or 0/0) * 3)
			end
		end
		if d.battery and d.battery ~= 0 and d.battery ~= "" then
			self:updateBattery(dt)
		end
		if d.style == "saw" then
			self.sawing = (self.sawing or 0/0) - (dt or 0/0)
			local on = (self.sawing or 0/0) > 0
			-- revving: the bar shakes and pushes forward while cutting (and after a fresh battery goes in)
			local rev = on or ((self.reload or 0/0) > 0.82 and (self.reload or 0/0) < 0.95)
			self.climb = (rest or 0/0) + (if rev then (math.random() - 0.5) * 0.12 else 0)
			self.recoil = (if on then (-2) + math.random() else 0)
			if on and (self.cooldown or 0/0) <= 0 then
				self.cooldown = d.time
				self.hits:clear()
				self.events:push("tick")
			end
			return
		end
		if (self.t or 0/0) < 0 then
			self.sinceHit = (self.sinceHit or 0/0) + (dt or 0/0)
			self.climb = (self.climb or 0/0) + ((rest or 0/0) - (self.climb or 0/0)) * math.min(1, (dt or 0/0) * 12)
			self.recoil = (self.recoil or 0/0) * math.exp((-14) * (dt or 0/0))
			return
		end
		local before = self.t
		self.t = (self.t or 0/0) + (dt or 0/0) / ((if self.move == "slash" then d.time else (d.time or 0/0) * 0.85) or 0/0)
		if (before or 0/0) < 0.28 and (self.t or 0/0) >= 0.28 then
			self.events:push("strike")
		end
		local t = self.t
		if self.move == "slash" then
			-- raise to one side, sweep right across to the other, settle back into the guard
			local hi = 1.5 * (self.side or 0/0)
			local lo = (-1.4) * (self.side or 0/0)
			if (t or 0/0) < 0.28 then
				self.climb = M.lerp(nil, rest, hi, M.ease(nil, (t or 0/0) / 0.28))
			elseif (t or 0/0) < 0.5 then
				self.climb = M.lerp(nil, hi, lo, M.ease(nil, ((t or 0/0) - 0.28) / 0.21999999999999997))
			else
				self.climb = M.lerp(nil, lo, rest, M.ease(nil, ((t or 0/0) - 0.5) / 0.5))
			end
			self.recoil = (if (t or 0/0) >= 0.28 and (t or 0/0) < 0.5 then -2 else 0)
		else
			-- thrust / jab: draw back, drive straight out, ease back. A reverse grip
			-- stabs overhand instead: the point comes up, then drives down through the line.
			local lunge = (if self.move == "jab" then 7 else (if d.lunge ~= nil then d.lunge else 10))
			if d.reverse and d.reverse ~= 0 and d.reverse ~= "" then
				local up = 1.15
				local down = -0.4
				if (t or 0/0) < 0.28 then
					self.climb = M.lerp(nil, self.climb, up, math.min(1, (dt or 0/0) * 30))
				elseif (t or 0/0) < 0.5 then
					self.climb = M.lerp(nil, up, down, M.ease(nil, ((t or 0/0) - 0.28) / 0.21999999999999997))
				else
					self.climb = M.lerp(nil, down, rest, M.ease(nil, ((t or 0/0) - 0.5) / 0.5))
				end
			else
				self.climb = (if d.fists and d.fists ~= 0 and d.fists ~= "" then 0 else M.lerp(nil, self.climb, 0.05, math.min(1, (dt or 0/0) * 20)))
			end
			if (t or 0/0) < 0.28 then
				self.recoil = M.lerp(nil, 0, 3, M.ease(nil, (t or 0/0) / 0.28))
			elseif (t or 0/0) < 0.5 then
				self.recoil = M.lerp(nil, 3, -(lunge or 0/0), M.ease(nil, ((t or 0/0) - 0.28) / 0.21999999999999997))
			else
				self.recoil = M.lerp(nil, -(lunge or 0/0), 0, M.ease(nil, ((t or 0/0) - 0.5) / 0.5))
			end
		end
		if (self.t or 0/0) >= 1 then
			self.t = -1
			-- bare fists catch a breath between punches, and a longer one after the hook
			self.cooldown = (if d.fists and d.fists ~= 0 and d.fists ~= "" then (if self.step == 2 then (if d.hookRest ~= nil then d.hookRest else 0.4) else (if d.jabRest ~= nil then d.jabRest else 0.1)) else 0.04)
			self.sinceHit = 0
		end
	end

	-- Battery weapons: cutting drains the pack and runs the chain (still otherwise). A swap: the old pack slides out of
	-- the back and drops (battOut), a new one is pushed in (battIn) and it revs.
	M.MeleeWeapon.prototype.updateBattery = function(self, dt)
		if (self.sawing or 0/0) > 0 then
			self.charge = math.max(0, (self.charge or 0/0) - 12 * (dt or 0/0))
		end
		if (self.sawing or 0/0) > 0 then
			self.chain = (self.chain or 0/0) + (dt or 0/0) * 45
		end
		if (self.reload or 0/0) < 0 then
			return
		end
		local before = self.reload
		self.reload = (self.reload or 0/0) + (dt or 0/0) / 1.5
		if (before or 0/0) < 0.18 and (self.reload or 0/0) >= 0.18 then
			self.events:push("battOut")
		end
		if (before or 0/0) < 0.78 and (self.reload or 0/0) >= 0.78 then
			self.events:push("battIn")
		end
		if (self.reload or 0/0) >= 1 then
			self.reload = -1
		end
		if (self.reload or 0/0) > 0.82 and (self.reload or 0/0) < 0.95 then
			self.chain = (self.chain or 0/0) + (dt or 0/0) * 45
		end
	end

	-- Start a battery swap (the player checks there's a spare pack first).
	M.MeleeWeapon.prototype.startReload = function(self)
		if not (self.def.battery and self.def.battery ~= 0 and self.def.battery ~= "") or (self.reload or 0/0) >= 0 or (self.charge or 0/0) >= 100 then
			return false
		end
		self.reload = 0
		self.sawing = 0
		return true
	end

	M.MeleeWeapon.prototype.cancelReload = function(self)
		if (self.reload or 0/0) >= 0 and (self.reload or 0/0) < 0.78 then
			self.reload = -1
		end
	end

	-- How far the pack has slid out of the back (px), or null while it's out.
	M.MeleeWeapon.prototype.get_packOffset = function(self)
		local t = self.reload
		if (t or 0/0) < 0 then
			return 0
		end
		if (t or 0/0) < 0.18 then
			return (-6) * ((t or 0/0) / 0.18)
		end
		if (t or 0/0) < 0.65 then
			return nil
		end
		if (t or 0/0) < 0.78 then
			return (-6) * (1 - ((t or 0/0) - 0.65) / 0.13)
		end
		return 0
	end

	-- Grip at the origin, pointing along +x (world pixels; the art is on the finer gun grid).
	M.MeleeWeapon.prototype.draw = function(self, ctx)
		local grip
		do
			local _t1 = self.art.points
			grip = _t1.grip
		end
		local gx = math.floor((grip.x or 0/0) * 2 + 0.5)
		local gy = math.floor((grip.y or 0/0) * 2 + 0.5)
		ctx:save()
		ctx:scale(0.5, 0.5)
		if self.art.frames and self.art.frames ~= 0 and self.art.frames ~= "" then
			local f = self.art.frames[math.fmod(math.floor((self.chain or 0/0)), 3)]
			ctx:drawImage(f.img, (f.x or 0/0) - gx - 1, (f.y or 0/0) - gy - 1)
			local off = self:get_packOffset()
			if off ~= nil then
				ctx:drawImage(self.art.pack, math.floor(((self.art.packAt.x or 0/0) + (off or 0/0) or 0/0) * 2 + 0.5) - gx - 1, math.floor((self.art.packAt.y or 0/0) * 2 + 0.5) - gy - 1)
			end
		else
			ctx:drawImage(self.art.img, -gx - 1, -gy - 1)
		end
		ctx:restore()
	end

	M.MeleeWeapon.prototype.drawFlash = function(self)
	end

	-- A picture of a melee weapon for menus (same as the art).
	M.meleeIcon = function(self, key) return M.MELEE[key].img end

	-- Small helper for menus that want a fixed-size thumbnail.
	M.thumb = function(self, img, w, h)
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, w, h)
			c = _t1[0]
			g = _t1[1]
		end
		local s = math.min(1, (w or 0/0) / (M_combat_gunart.artW(nil, img) or 0/0), (h or 0/0) / (M_combat_gunart.artH(nil, img) or 0/0))
		g.imageSmoothingEnabled = false
		g:drawImage(img, math.floor(((w or 0/0) - (M_combat_gunart.artW(nil, img) or 0/0) * s) / 2 + 0.5), math.floor(((h or 0/0) - (M_combat_gunart.artH(nil, img) or 0/0) * s) / 2 + 0.5), math.floor((M_combat_gunart.artW(nil, img) or 0/0) * s + 0.5), math.floor((M_combat_gunart.artH(nil, img) or 0/0) * s + 0.5))
		return c
	end
end
local function run()
	-- style, damage, time (s per attack), reach (px from the body), arc (radians),
	-- knock (knockback), lunge (stab thrust px), hands (1/2)
	M.MELEE = JS.ordered({
			knife = JS.ordered({
			name = "KNIFE",
			style = "stab",
			damage = 45,
			time = 0.3,
			reach = 20,
			arc = 0.9,
			knock = 40,
			lunge = 7,
			hands = 1,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "lunge", "hands"}),
			shade = JS.ordered({
			name = "SHADE KNIFE",
			style = "stab",
			damage = 45,
			time = 0.32,
			reach = 20,
			arc = 0.9,
			knock = 40,
			lunge = 9,
			hands = 1,
			reverse = true,
			cloak = true,
			skillOnly = true,
			restHeight = 12,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "lunge", "hands", "reverse", "cloak", "skillOnly", "restHeight"}),
			tacknife = JS.ordered({
			name = "TACTICAL KNIFE",
			style = "stab",
			damage = 55,
			time = 0.3,
			reach = 22,
			arc = 0.9,
			knock = 50,
			lunge = 8,
			hands = 1,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "lunge", "hands"}),
			bat = JS.ordered({
			name = "BAT",
			style = "swing",
			damage = 60,
			time = 0.55,
			reach = 26,
			arc = 2.2,
			knock = 170,
			hands = 2,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "hands"}),
			crowbar = JS.ordered({
			name = "CROWBAR",
			style = "swing",
			damage = 55,
			time = 0.48,
			reach = 24,
			arc = 1.9,
			knock = 110,
			hands = 1,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "hands"}),
			axe = JS.ordered({
			name = "AXE",
			style = "swing",
			damage = 85,
			time = 0.62,
			reach = 28,
			arc = 1.8,
			knock = 120,
			hands = 2,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "hands"}),
			hammer = JS.ordered({
			name = "HAMMER",
			style = "swing",
			damage = 115,
			time = 0.85,
			reach = 26,
			arc = 2,
			knock = 240,
			hands = 2,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "hands"}),
			katana = JS.ordered({
			name = "KATANA",
			style = "swing",
			damage = 75,
			time = 0.4,
			reach = 34,
			arc = 2.4,
			knock = 70,
			hands = 2,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "hands"}),
			machete = JS.ordered({
			name = "MACHETE",
			style = "swing",
			damage = 65,
			time = 0.42,
			reach = 24,
			arc = 2,
			knock = 80,
			hands = 1,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "hands"}),
			spear = JS.ordered({
			name = "SPEAR",
			style = "stab",
			damage = 70,
			time = 0.5,
			reach = 38,
			arc = 0.5,
			knock = 90,
			lunge = 12,
			hands = 2,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "lunge", "hands"}),
			shovel = JS.ordered({
			name = "SHOVEL",
			style = "swing",
			damage = 65,
			time = 0.6,
			reach = 27,
			arc = 2,
			knock = 150,
			hands = 2,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "hands"}),
			chainsaw = JS.ordered({
			name = "CHAINSAW",
			style = "saw",
			damage = 14,
			time = 0.08,
			reach = 27,
			arc = 1,
			knock = 25,
			hands = 2,
			speedMul = 0.9,
			battery = true,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "hands", "speedMul", "battery"}),
			fireaxe = JS.ordered({
			name = "FIRE AXE",
			style = "swing",
			damage = 100,
			time = 0.72,
			reach = 29,
			arc = 2,
			knock = 180,
			hands = 2,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "hands"}),
		}, {"knife", "shade", "tacknife", "bat", "crowbar", "axe", "hammer", "katana", "machete", "spear", "shovel", "chainsaw", "fireaxe"})
	-- How each weapon is held at rest - its stance (radians raised above level,
	-- facing the way you face). It doesn't follow the mouse until you attack.
	M.STANCE = JS.ordered({
			fists = 0,
			knife = -0.55,
			tacknife = -0.55,
			shade = -1.72,
			machete = -0.45,
			crowbar = 0.25,
			bat = 0.5,
			axe = 0.5,
			hammer = 0.4,
			katana = 0.55,
			spear = 0.35,
			shovel = 0.4,
			fireaxe = 0.5,
			chainsaw = 0.1,
		}, {"fists", "knife", "tacknife", "shade", "machete", "crowbar", "bat", "axe", "hammer", "katana", "spear", "shovel", "fireaxe", "chainsaw"})
	-- Bare hands, when the melee slot is empty: a quick jab (not an item, not for sale).
	M.FISTS = JS.ordered({
			name = "FISTS",
			style = "stab",
			damage = 16,
			time = 0.4,
			reach = 20,
			arc = 0.9,
			knock = 60,
			lunge = 7,
			hands = 1,
			fists = true,
		}, {"name", "style", "damage", "time", "reach", "arc", "knock", "lunge", "hands", "fists"})
	-- The gun palette, plus a couple of colours only melee weapons use.
	M.MELEE_PAL = JS.assign(JS.ordered({}, {}), M_combat_gunart.GUN_PAL, JS.ordered({N = "#3a5064", M = "#6a4ab0", m = "#3a2a66", H = "#9a7ae8"}, {"N", "M", "m", "H"}))
	-- ---------- the art ----------
	-- Drawn on the fine gun grid (RES gun pixels to a world pixel), each weapon
	-- pointing right, with the same lighting pass as the guns (a lit top edge and
	-- a shadowed bottom edge on every part). HOLD: where the hands go, in gun pixels.
	M.hash = function(_, x, y)
			local h = JS.int(JS.imul((x or 0/0), 374761393) + JS.imul((y or 0/0), 668265263))
			h = JS.imul(JS.bxor(h, JS.shr(h, 13)), 1274126177)
			return JS.shr(JS.bxor(h, JS.shr(h, 16)), 0) / 4294967296
		end
	M.ART = JS.ordered({
			knife = function(self, s)
			s:rect(0, 1, 10, 4, "g"):rect(0, 1, 10, 1, "e"):rect(0, 1, 1, 4, "f")
			for i = 2, 8, 2 do
				s:set(i, 3, "f")
			end
			s:rect(10, 0, 2, 6, "d"):rect(10, 0, 2, 1, "c")
			M.blade(nil, s, 12, 13, 1, 4, 5)
		end,
			shade = function(self, s)
			s:rect(0, 2, 2, 5, "d"):rect(0, 2, 2, 1, "c"):set(0, 6, "e"):rect(1, 4, 1, 1, "h")
			for x = 2, 11 do
				for y = 2, 6 do
					s:set(x, y, (if y == 2 then "H" else (if y == 6 then "m" else (if math.fmod(x + y, 3) == 0 then "m" else "M"))))
				end
			end
			for x = 3, 11, 3 do
				s:set(x, 4, "h")
			end
			s:rect(12, 1, 2, 7, "d"):rect(12, 1, 2, 1, "c"):rect(12, 7, 2, 1, "e")
			M.blade(nil, s, 14, 14, 2, 6, 7, JS.ordered({spine = "g", flat = "e", edge = "Z", clip = true}, {"spine", "flat", "edge", "clip"}))
			for x = 15, 22 do
				if math.fmod(x, 4) ~= 2 then
					s:set(x, 4, "d")
				end
			end
			for x = 15, 18, 2 do
				s:set(x, 1, "g")
			end
		end,
			tacknife = function(self, s)
			s:rect(0, 1, 11, 4, "o"):rect(0, 1, 11, 1, "O"):rect(0, 1, 1, 4, "q")
			for i = 2, 9, 3 do
				s:rect(i, 2, 1, 2, "q")
			end
			s:rect(11, 0, 2, 7, "e"):rect(11, 0, 2, 1, "d")
			M.blade(nil, s, 13, 15, 1, 5, 6, JS.ordered({spine = "e", flat = "d", edge = "S", clip = true}, {"spine", "flat", "edge", "clip"}))
			for x = 14, 20, 2 do
				s:set(x, 0, "e")
			end
		end,
			bat = function(self, s)
			-- a wooden baseball bat: the knob flaring out at the butt, a thin handle wound in black grip tape, then a smooth
			-- long taper out to the barrel and its rounded end. The grain runs along it, a light catching the top of the
			-- round, the underside in shadow; a brand burnt into the barrel.
			local cy = 5.5
			local L = 46
			local radius = function(_, x)
					if (x or 0/0) <= 1 then
						return 2.7
					end
					if (x or 0/0) <= 3 then
						return 2.7 - ((x or 0/0) - 1) * 0.65
					end
					if (x or 0/0) <= 13 then
						return 1.4
					end
					local k = math.min(1, ((x or 0/0) - 13) / 24)
					local r = 1.4 + 2.5 * k * k * (3 - 2 * k)
					if x == L - 2 then
						r = r - 0.6
					end
					if x == L - 1 then
						r = r - 1.6
					end
					return r
				end
			for x = 0, L - 1e-9 do
				local r = radius(nil, x)
				local top = math.floor(cy - (r or 0/0) + 0.5)
				local bot = math.floor(((cy + (r or 0/0) or 0/0) + 0.5 or 0/0) + 0.5) - 1
				local mid = (top + bot) / 2
				local half = math.max(0.5, (bot - top) / 2)
				for y = top, bot do
					local u = (y - mid) / half
					local col = (if y == top then "x" else (if u < (-0.3) then "W" else (if u < 0.45 then "w" else (if y == bot then "V" else "v"))))
					if col == "w" and (M.hash(nil, JS.sar(x, 3), y) or 0/0) < 0.18 then
						col = "v"
					end
					if col == "W" and (M.hash(nil, JS.sar(x, 3), y + 7) or 0/0) < 0.12 then
						col = "w"
					end
					s:set(x, y, col)
				end
			end
			-- the tape: black, wound on the slant, a lighter edge where each turn overlaps
			for x = 3, 13 do
				for y = 4, 6 do
					s:set(x, y, (if math.fmod(x + y, 3) == 0 then "g" else (if y == 4 then "e" else "h")))
				end
			end
			s:set(14, 4, "g"):set(14, 6, "h")
			-- the brand on the barrel
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 32, 4, length = 2}), JS.arr({[0] = 33, 4, length = 2}), JS.arr({[0] = 34, 5, length = 2}), JS.arr({[0] = 35, 4, length = 2}), (JS.arr({[0] = 36, 4, length = 2})), length = 5}), -1 do
				local x, y = _v[0], _v[1]
				s:set(x, y, "V")
			end
		end,
			crowbar = function(self, s)
			-- a red steel bar, hexagonal, worn bare at both ends: the chisel at the back with a slight bend to it, and at the
			-- front the gooseneck - bent right round on itself into a hook - with a split claw at its tip
			local cy = 11
			-- the bar
			for x = 4, 34 do
				s:set(x, cy - 1, "r"):set(x, cy, "R"):set(x, cy + 1, "V")
			end
			for x = 8, 32, 6 do
				s:set(x, cy, "s")
			end
			-- the chisel: bent up a little, flattened, bare steel
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 3, cy, length = 2}), JS.arr({[0] = 2, cy - 1, length = 2}), JS.arr({[0] = 1, cy - 1, length = 2}), (JS.arr({[0] = 0, cy - 2, length = 2})), length = 4}), -1 do
				local x, y = _v[0], _v[1]
				s:set(x, (y or 0/0) - 1, "l"):set(x, y, "c"):set(x, (y or 0/0) + 1, "e")
			end
			s:set(0, cy - 3, "S")
			-- the gooseneck: round from the bar's end, up and back over itself
			for i = 0, 30 do
				local a = 1.5707963267948966 - i / 30 * 3.6128315516282616
				local x = 35 + math.cos(a) * 5
				local y = cy - 5 + math.sin(a) * 5
				local bare = i > 24
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0, -1, ((if bare then "l" else "r")), length = 3}), JS.arr({[0] = 0, 0, ((if bare then "c" else "R")), length = 3}), JS.arr({[0] = 0, 1, ((if bare then "e" else "V")), length = 3}), (JS.arr({[0] = 1, 0, ((if bare then "c" else "R")), length = 3})), length = 4}), -1 do
					local dx, dy, col = _v[0], _v[1], _v[2]
					s:set(math.floor((x + (dx or 0/0) or 0/0) + 0.5), math.floor((y + (dy or 0/0) or 0/0) + 0.5), col)
				end
			end
			-- the claw: the tip split in two, a notch between
			s:set(32, cy - 10, "S"):set(31, cy - 10, "c"):set(31, cy - 8, "S"):set(30, cy - 8, "c"):set(31, cy - 9, "h")
		end,
			axe = function(self, s)
			-- a felling axe: a long ash haft swelling to a knob at the butt, a dark band to grip; the head - a short poll above
			-- the eye, the cheek narrowing below it, then flaring out to a bearded bit, its curved edge bright where it's honed
			local cy = 7
			M.haft(nil, s, 2, 44, cy, 1)
			s:rect(0, cy - 2, 3, 5, "v"):rect(0, cy - 2, 3, 1, "w")
			M.wrap(nil, s, 3, 12, cy, 1, "V", "v")
			local rows = JS.arr({length = 0})
			for y = cy - 6, cy + 13 do
				local d = y - cy
				local l
				local r
				if d < (-2) then
					l = 38
					r = 43
				elseif d <= 2 then
					l = 36
					r = 45
				elseif d <= 5 then
					l = 37
					r = 44
				else
					local k = d - 5
					l = 37 - math.floor(k * 0.9 + 0.5)
					r = 44 + math.floor(k * 0.55 + 0.5)
				end
				rows:push(JS.arr({[0] = y, l, r, length = 3}))
			end
			local bottom = cy + 13
			for _, _v in JS.nextItem, rows, -1 do
				local y, l, r = _v[0], _v[1], _v[2]
				for x = (l or 0/0), (r or 0/0) do
					-- the edge, curved: its middle lowest
					local mid = ((l or 0/0) + (r or 0/0) or 0/0) / 2
					local half = ((r or 0/0) - (l or 0/0)) / 2
					local edgeY = bottom - math.floor((((x or 0/0) - mid) / math.max(1, half)) ^ 2 * 2 + 0.5)
					if (y or 0/0) > edgeY then
						continue
					end
					local fromEdge = edgeY - (y or 0/0)
					s:set(x, y, (if fromEdge == 0 then "Z" else (if fromEdge == 1 then "S" else (if fromEdge == 2 then "l" else (if (y or 0/0) < cy - 4 then "d" else (if x == l then "f" else (if x == r then "c" else "e")))))))
				end
			end
			s:rect(38, cy - 6, 6, 1, "c")
			s:rect(46, cy - 1, 1, 3, "x")
		end,
			hammer = function(self, s)
			M.haft(nil, s, 0, 26, 6, 1)
			M.wrap(nil, s, 0, 10, 6, 1, "f", "h")
			s:rect(24, 0, 9, 13, "e"):rect(24, 0, 9, 1, "c"):rect(24, 1, 9, 1, "d"):rect(24, 12, 9, 1, "f")
			s:rect(25, 2, 1, 9, "d"):rect(31, 2, 1, 9, "f")
			s:rect(23, 4, 1, 5, "f"):rect(33, 4, 1, 5, "g")
		end,
			katana = function(self, s)
			-- brass pommel, the wrapped grip (diamonds), oval guard, collar, a long curved blade
			s:rect(0, 2, 2, 6, "y"):rect(0, 2, 2, 1, "Y")
			for x = 2, 19 do
				for y = 2, 7 do
					s:set(x, y, (if math.fmod(x + y, 4) < 2 then "N" else (if math.fmod(x - y + 8, 4) < 2 then "h" else "g")))
				end
			end
			s:rect(20, 0, 2, 10, "n"):rect(20, 0, 2, 1, "Y"):rect(20, 9, 2, 1, "n")
			s:rect(22, 2, 3, 6, "y"):rect(22, 2, 3, 1, "Y")
			-- the blade: a gentle upward curve along its length, tip swept up
			for i = 0, 45 do
				local x = 25 + i
				local lift = math.floor((i / 46) ^ 2 * 3 + 0.5)
				local k = math.max(0, i - 40) / 6
				local top = 3 - lift
				local bot = math.floor(7 - lift - k * k * 4 + 0.5)
				for y = top, bot do
					s:set(x, y, (if y == top then "c" else (if y == bot then "Z" else (if y == bot - 1 and math.fmod(i, 5) < 3 then "S" else "l"))))
				end
			end
		end,
			machete = function(self, s)
			-- a black grip with brass rivets, a hook of a pommel; a long blade, a little wider toward the tip, the belly of the
			-- edge curving round to a rounded point, a darker band of steel along the straight spine
			s:rect(0, 2, 12, 5, "g"):rect(0, 2, 12, 1, "e"):rect(0, 6, 12, 1, "h"):rect(0, 6, 3, 2, "g"):set(0, 7, "h")
			for x = 3, 9, 3 do
				s:set(x, 4, "y")
			end
			s:rect(12, 1, 2, 7, "f"):rect(12, 1, 2, 1, "d")
			local L = 38
			for i = 0, L - 1e-9 do
				local x = 14 + i
				local q = i / L
				local tip = math.max(0, i - (L - 7)) / 7
				local bot = math.floor(6 + q * 2.5 - tip * tip * 6 + 0.5)
				local top = 1 + math.floor(tip * tip * 2 + 0.5)
				for y = top, bot do
					s:set(x, y, (if y == top then "d" else (if y == top + 1 and i > 2 then "c" else (if y == bot then "Z" else (if y == bot - 1 then "S" else "l")))))
				end
			end
		end,
			spear = function(self, s)
			M.haft(nil, s, 0, 47, 3, 1)
			s:rect(0, 1, 3, 5, "e"):rect(0, 1, 3, 1, "d")
			s:rect(44, 1, 5, 5, "e"):rect(44, 1, 5, 1, "d")
			for i = 0, 11 do
				local x = 49 + i
				local w = math.floor(math.sin((i + 2) / 13 * 3.141592653589793) * 3.2 + 0.5)
				for y = 3 - w, 3 + w do
					s:set(x, y, (if y == 3 then "S" else (if y < 3 then "l" else "c")))
				end
			end
		end,
			shovel = function(self, s)
			-- a D-handle, the wooden shaft, the steel spade
			s:rect(0, 0, 2, 9, "f"):rect(0, 0, 5, 2, "f"):rect(0, 7, 5, 2, "f")
			M.haft(nil, s, 4, 36, 4, 1)
			s:rect(34, 2, 4, 5, "e")
			for i = 0, 11 do
				local x = 38 + i
				local half = 5 - (if i > 8 then i - 8 else 0)
				for y = 4 - half, 4 + half do
					s:set(x, y, (if y == 4 - half then "l" else (if y == 4 + half then "e" else (if i == 0 then "c" else "d"))))
				end
			end
			s:rect(40, 3, 8, 1, "c")
		end,
			fireaxe = function(self, s)
			-- a fire axe: a yellow fibreglass haft with a black rubber grip; a red head - the pick standing up off it, tapering
			-- to a point, and the blade below flaring out, its edge ground back to bare steel
			local cy = 12
			M.haft(nil, s, 3, 42, cy, 1, JS.arr({[0] = "n", "y", "Y", "Y", length = 4}), false)
			M.wrap(nil, s, 0, 12, cy, 1, "h", "g")
			s:rect(0, cy - 2, 2, 5, "h")
			-- the eye, round the haft
			for y = cy - 3, cy + 3 do
				for x = 36, 44 do
					s:set(x, y, (if y == cy - 3 then "r" else (if x == 36 then "V" else "R")))
				end
			end
			-- the pick: up and a little back, to a point
			for i = 0, 10 do
				local y = cy - 4 - i
				local w = math.max(0, 3 - math.floor(i / 3))
				local x0 = 39 - math.floor(i * 0.25 + 0.5)
				for x = x0, x0 + w do
					s:set(x, y, (if x == x0 then "V" else (if x == x0 + w then "r" else "R")))
				end
			end
			s:set(37, cy - 14, "c")
			-- the blade: flaring down from the eye, the bottom of it bare steel, its edge curved
			for y = cy + 4, cy + 12 do
				local k = y - cy - 3
				local l = 37 - math.floor(k * 0.6 + 0.5)
				local r = 44 + math.floor(k * 0.6 + 0.5)
				for x = l, r do
					local mid = (l + r) / 2
					local edgeY = cy + 12 - math.floor(((x - mid) / ((r - l) / 2)) ^ 2 * 2 + 0.5)
					if y > edgeY then
						continue
					end
					local f = edgeY - y
					s:set(x, y, (if f == 0 then "Z" else (if f == 1 then "S" else (if f <= 3 then "l" else (if x == l then "V" else "R")))))
				end
			end
			s:rect(45, cy - 1, 1, 3, "n")
		end,
		}, {"knife", "shade", "tacknife", "bat", "crowbar", "axe", "hammer", "katana", "machete", "spear", "shovel", "fireaxe"})
	M.HOLD = JS.ordered({
			fists = JS.arr({[0] = 0, 0, length = 2}),
			knife = JS.arr({[0] = 3, 3, length = 2}),
			tacknife = JS.arr({[0] = 3, 3, length = 2}),
			shade = JS.arr({[0] = 7, 4, length = 2}),
			bat = JS.arr({[0] = 5, 5, 15, length = 3}),
			crowbar = JS.arr({[0] = 7, 11, length = 2}),
			axe = JS.arr({[0] = 6, 7, 24, length = 3}),
			hammer = JS.arr({[0] = 4, 6, 15, length = 3}),
			katana = JS.arr({[0] = 15, 5, 6, length = 3}),
			machete = JS.arr({[0] = 5, 4, length = 2}),
			spear = JS.arr({[0] = 10, 3, 22, length = 3}),
			shovel = JS.arr({[0] = 9, 4, 20, length = 3}),
			chainsaw = JS.arr({[0] = 7, 15, 14, length = 3}),
			fireaxe = JS.arr({[0] = 6, 12, 24, length = 3}),
		}, {"fists", "knife", "tacknife", "shade", "bat", "crowbar", "axe", "hammer", "katana", "machete", "spear", "shovel", "chainsaw", "fireaxe"})
	do
		for _, _v in JS.nextItem, JS.concat(G.Object:entries(M.MELEE), JS.arr({[0] = JS.arr({[0] = "fists", M.FISTS, length = 2}), length = 1})), -1 do
			local key, d = _v[0], _v[1]
			d.key = key
			d.cls = "melee"
			d.rest = (if M.STANCE[key] ~= nil then M.STANCE[key] else 0)
			if (JS.arr({[0] = "bat", "crowbar", "axe", "hammer", "shovel", "fireaxe", "machete", length = 7})):includes(key) then
				d.combo = "chop"
			end
			-- knives already point down, so they stay at chest height; the rest drop to the waist
			if (JS.arr({[0] = "knife", "tacknife", "machete", length = 3})):includes(key) then
				d.restHeight = 9
			end
			-- the art on the gun grid; the points the hands and the rig read are in world pixels
			local draw = function(_, fn)
					local sk = M_combat_gunbuild.Sketch.new()
					fn(nil, sk)
					return sk:part()
				end
			local src = (if key == "fists" then JS.ordered({x = 0, y = 0, rows = JS.arr({[0] = ".", length = 1})}, {"x", "y", "rows"}) else (if key == "chainsaw" then draw(nil, function(_, sk) return M.chainsawArt(nil, sk, 0) end) else draw(nil, M.ART[key])))
			local p = M_combat_gunart.part(nil, src.rows, M.MELEE_PAL, 2)
			local gx, gy, sx
			do
				local _t1 = JS.iterable(M.HOLD[key]:map(function(_, v) return v end))
				gx = _t1[0]
				gy = _t1[1]
				sx = _t1[2]
			end
			-- (the trimmed art may not start at 0, 0: points are relative to its top-left)
			local pt = function(_, x, y) return JS.ordered({x = ((x or 0/0) - (src.x or 0/0)) / 2, y = ((y or 0/0) - (src.y or 0/0)) / 2}, {"x", "y"}) end
			d.art = JS.ordered({img = p.img, points = JS.ordered({grip = pt(nil, gx, gy), support = (if sx ~= nil then pt(nil, sx, gy) else nil), light = pt(nil, (gx or 0/0) + 6, (gy or 0/0) + 2), muzzle = JS.ordered({x = (p.w or 0/0) / 2, y = ((gy or 0/0) - (src.y or 0/0)) / 2}, {"x", "y"}), port = pt(nil, gx, gy)}, {"grip", "support", "light", "muzzle", "port"})}, {"img", "points"})
			-- the chainsaw: three frames of the chain running (without its pack, which
			-- is drawn on its own so it can slide out), the top handle for the other hand
			if key == "chainsaw" then
				d.art.points.support = pt(nil, 14, 1)
				d.art.points.muzzle = pt(nil, 55, 11)
				d.art.frames = (JS.arr({[0] = 0, 1, 2, length = 3})):map(function(_, ph)
						local f = draw(nil, function(_, sk) return M.chainsawArt(nil, sk, ph, false) end)
						return JS.ordered({img = M_combat_gunart.part(nil, f.rows, M.MELEE_PAL, 2).img, x = (f.x or 0/0) - (src.x or 0/0), y = (f.y or 0/0) - (src.y or 0/0)}, {"img", "x", "y"})
					end)
				d.art.pack = M_combat_gunart.part(nil, draw(nil, function(_, sk) return M.packArt(nil, sk, 0, 0) end).rows, M.MELEE_PAL, 2).img
				d.art.packAt = pt(nil, 0, 4)
			end
			-- icon: the weapon on a transparent canvas (trimmed by part() already)
			d.img = p.img
		end
	end
	M.ease = function(_, t) return (t or 0/0) * (t or 0/0) * (3 - 2 * (t or 0/0)) end
	M.lerp = function(_, a, b, t) return (a or 0/0) + ((b or 0/0) - (a or 0/0)) * (t or 0/0) end
	M.BATT_TIME = 1.5
	M.DRAIN = 12
	M.DRAW_TIME = 0.25
	-- attack phases (fraction of the attack time)
	M.WIND = 0.28
	M.STRIKE = 0.5
	M.COMBO_GAP = 0.45
	-- the three hits of a combo, by weapon style
	M.COMBOS = JS.ordered({swing = JS.arr({[0] = "slash", "slash", "thrust", length = 3}), chop = JS.arr({[0] = "slash", "slash", "slash", length = 3}), stab = JS.arr({[0] = "thrust", "thrust", "slash", length = 3}), fists = JS.arr({[0] = "jab", "jab", "jab", length = 3})}, {"swing", "chop", "stab", "fists"})
end
return hoist, run
end
