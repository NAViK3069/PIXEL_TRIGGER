-- arena/fighter.js, part 2 of 3: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/fighter.js"]
local M_combat_melee = R["combat/melee.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_combat_weapons = R["combat/weapons.js"]
local M_combat_gunart = R["combat/gunart.js"]
local M_arena_skillfx = R["arena/skillfx.js"]
local M_arena_shadefx = R["arena/shadefx.js"]
local M_arena_eafx = R["arena/eafx.js"]
local M_arena_holyfx = R["arena/holyfx.js"]
local M_arena_cutfx = R["arena/cutfx.js"]
local M_arena_guanyin = R["arena/guanyin.js"]
local M_arena_octo = R["arena/octo.js"]
local M_arena_adapt = R["arena/adapt.js"]
local M_entities_rig = R["entities/rig.js"]
local M_arena_cloakfx = R["arena/cloakfx.js"]
local M_arena_visor = R["arena/visor.js"]
local M_arena_rift = R["arena/rift.js"]
local M_arena_dragonfx = R["arena/dragonfx.js"]
local function hoist()
	-- ---------- shadow kill (skill, Q) ----------
	-- Q, with a foe near and in sight: first the sword's drawn (REAP_DRAW) - rooted to the spot, the eyes lit red, there
	-- for anyone to hit - and then you're gone into shadow - nothing to see, nothing to hit - and shadows of you
	-- come out of nowhere, one after another, cutting through the nearest of them, wherever they go - each cut on the
	-- same one a little weaker. Only when someone else comes up close to them (REAP_CHAIN) might the shadows go on to that
	-- one instead, at full strength again - and on from them, the same way; and if the one being cut falls, on to
	-- whoever's close to where they were. Then you're back, behind the last
	-- of them, with one last cut. Nobody near: nothing happens (it isn't spent). Only with your feet on the floor.
	M.Fighter.prototype.updateReap = function(self, dt, c)
		local m = self.reap
		if not (m and m ~= 0 and m ~= "") then
			if not (c.skill and c.skill ~= 0 and c.skill ~= "") or (self.skillCD or 0/0) > 0 or not self.alive or self.roll and self.roll ~= 0 and self.roll ~= "" or not self.onGround then
				return
			end
			local G_ = self.game
			local near = G_.fighters:filter(function(_, v)
					local _t1 = v ~= self and v.alive
					local _t2 = (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (v.vanish and v.vanish ~= 0 and v.vanish ~= "") else _t1)) and (not JS.truthy(JS.get(v, "shade", "get_shade")))) and G_:foes(self, v)
					return (((if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then not (JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed"))) else _t2)) and (JS.hypot((v.x or 0/0) - (self.x or 0/0), (v.y or 0/0) - (self.y or 0/0)) < 140)) and (G_:los(self.x, (self.y or 0/0) - 14, v.x, (v.y or 0/0) - 14))
				end)
			if not (JS.len(near) and JS.len(near) ~= 0 and JS.len(near) ~= "") then
				if G_.viewer == self then
					G_.fx:motes(self.x, (self.y or 0/0) - 16, 6, JS.arr({[0] = "#3a0a5a", "#9a3aff", length = 2}))
				end
				return
			end
			near:sort(function(_, a, b)
					return JS.hypot((a.x or 0/0) - (self.x or 0/0), (a.y or 0/0) - (self.y or 0/0)) - JS.hypot((b.x or 0/0) - (self.x or 0/0), (b.y or 0/0) - (self.y or 0/0))
				end)
			do
				local _t1 = {
					t = 0,
					phase = "draw",
					cur = near[0],
					run = 0,
					n = 0,
					next = 0,
					cuts = JS.arr({length = 0}),
					px = self.x,
					py = self.y,
					seed = math.random() * 100,
				}
				self.reap = _t1
				m = _t1
			end
			self.hook = nil
			self.onLadder = false
			self.wall = nil
			do
			local _t1 = self:get_weapon()
				if _t1 and _t1:get_reloading() then
					self:get_weapon():cancelReload()
				end
			end
			do
				local _t2 = math.sign((near[0].x or 0/0) - (self.x or 0/0))
				self.facing = (if _t2 and _t2 ~= 0 and _t2 == _t2 then _t2 else self.facing)
			end
			G_.lights:flash(self.x, (self.y or 0/0) - 20, 60, "255, 40, 70", 0.12)
			return
		end
		m.t = JS.add(m.t, dt)
		for _, q in JS.of(m.cuts) do
			q.t = JS.add(q.t, dt)
		end
		m.cuts = m.cuts:filter(function(_, q) return (q.t or 0/0) < 0.34 end)
		local G_ = self.game
		local foe = function(_, o)
				local _t1 = ((if o and o ~= 0 and o ~= "" and o == o then o ~= self else o)) and o.alive
				local _t2 = (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (o.vanish and o.vanish ~= 0 and o.vanish ~= "") else _t1)) and (not JS.truthy(JS.get(o, "shade", "get_shade")))) and G_:foes(self, o)
				return (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then not (JS.truthy(JS.get(o, "hidden", "get_hidden")) and not JS.truthy(JS.get(o, "glimpsed", "get_glimpsed"))) else _t2)
			end
		local h = function(_, k)
				local q = math.sin((k or 0/0) * 127.1 + (m.seed or 0/0) * 311.7) * 43758.5453
				return q - math.floor(q)
			end
		-- the nearest foe to (x, y) within r of it (but not `not`)
		local nearTo = function(_, x, y, r, not_)
				local best = nil
				local bd = r
				for _, o in JS.of(G_.fighters) do
					if o == not_ or not foe(nil, o) then
						continue
					end
					local d = JS.hypot((o.x or 0/0) - (x or 0/0), (o.y or 0/0) - (y or 0/0))
					if d < (bd or 0/0) then
						bd = d
						best = o
					end
				end
				return best
			end
		if m.phase == "draw" and (m.t or 0/0) >= 0.5 then
			-- drawn: gone into shadow
			m.phase = "in"
			G_.fx:vfx("ring", self.x, (self.y or 0/0) - 14, {r = 36, pal = "shade", w = 5, sq = 1.2})
			G_.fx:vfx("spikes", self.x, (self.y or 0/0) - 14, {r = 30, n = 8, pal = "shade", dur = 0.35})
			m.t = 0
			G_.fx:motes(self.x, (self.y or 0/0) - 14, 16, JS.arr({[0] = "#0a0412", "#3a0a5a", "#9a3aff", "#ff3a5a", length = 4}))
			G_.lights:flash(self.x, (self.y or 0/0) - 14, 110, "160, 50, 255", 0.2)
			if G_.viewer == self or m.cur and m.cur ~= 0 and m.cur ~= "" and G_.viewer == m.cur then
				if G_.kick then
					G_.kick(G_, (self.facing or 0/0) * 3, -2)
				end
			end
		end
		if m.phase == "in" and (m.t or 0/0) >= 0.32 then
			m.phase = "cut"
		end
		if m.phase == "cut" then
			-- who the next cut's for: the same one - fallen, whoever's close by where they were; someone else up close to
			-- them, maybe that one
			if (m.next or 0/0) - (dt or 0/0) <= 0 and (m.n or 0/0) < 12 then
				local was = m.cur
				if not foe(nil, m.cur) then
					do
						local _t2 = m.cur and m.cur.x
						local _t4 = (if _t2 ~= nil then _t2 else m.px)
						local _t3 = m.cur and m.cur.y
						m.cur = nearTo(nil, _t4, (if _t3 ~= nil then _t3 else m.py), 150, m.cur)
					end
				elseif (m.n or 0/0) > 0 and (h(nil, (m.n or 0/0) + 3) or 0/0) < 0.35 then
					local o = nearTo(nil, m.cur.x, m.cur.y, 100, m.cur)
					if o and o ~= 0 and o ~= "" then
						m.cur = o
					end
				end
				if m.cur ~= was then
					m.run = 0
				end
			end
			local v = m.cur
			do
			m.next = (m.next or 0/0) - (dt or 0/0)
			local _t2 = m.next
				if (_t2 or 0/0) <= 0 and (m.n or 0/0) < 12 and v and v ~= 0 and v ~= "" then
					local a = (h(nil, (m.n or 0/0) + 1) or 0/0) * 3.141592653589793 * 2
					local r = 40
					local cy = (v.y or 0/0) - 14 + ((h(nil, (m.n or 0/0) + 5) or 0/0) - 0.5) * 8
					local ux = math.cos(a)
					local uy = math.sin(a) * 0.6
					m.cuts:push({
							x0 = (v.x or 0/0) - ux * r,
							y0 = cy - uy * r,
							x1 = (v.x or 0/0) + ux * r,
							y1 = cy + uy * r,
							b = ((h(nil, (m.n or 0/0) + 11) or 0/0) - 0.5) * 14,
							t = 0,
							s = (h(nil, (m.n or 0/0) + 7) or 0/0) * 100,
						})
					m.n = (m.n or 0/0) + 1
					m.next = 0.11
					m.px = v.x
					m.py = v.y
					if self.game.reapCut then
						self.game.reapCut(self.game, self, v, 22 * math.max(0.25, 0.78 ^ ((m.run or 0/0))), ux, uy)
					end
					m.run = (m.run or 0/0) + 1
				end
			end
			if (m.n or 0/0) >= 12 or not (v and v ~= 0 and v ~= "") then
				-- out of the shadows behind the one being cut - with the last cut
				m.phase = "out"
				m.t = 0
				if v and v ~= 0 and v ~= "" then
					local bx = (v.x or 0/0) - (v.facing or 0/0) * 16
					local room = not JS.truthy(self:hits(bx - 5, (v.y or 0/0) - 28, bx + 5, (v.y or 0/0) - 1))
					m.px = (if room then bx else v.x)
					m.py = v.y
					do
						local _t3 = math.sign((v.x or 0/0) - (m.px or 0/0))
						self.facing = (if _t3 and _t3 ~= 0 and _t3 == _t3 then _t3 else -(v.facing or 0/0))
					end
					m.fin = {x = v.x, y = (v.y or 0/0) - 14}
					if self.game.reapCut then
						self.game.reapCut(self.game, self, v, 55, self.facing, 0, true)
					end
				end
				self.game.fx:motes(m.px, (m.py or 0/0) - 14, 18, JS.arr({[0] = "#0a0412", "#3a0a5a", "#9a3aff", "#ffd8ff", length = 4}))
			end
		end
		self.x = m.px
		self.y = m.py
		self.vx = 0
		self.vy = 0
		if m.phase == "out" and (m.t or 0/0) >= 0.4 then
			self.reap = nil
			self.skillCD = 22
		end
	end

	-- how far the shadow kill's sword is out of its scabbard: a click of it, then held
	M.Fighter.prototype.reapPull = function(self)
		local m = self.reap
		return (if (m and m.phase) == "draw" then 5 * math.min(1, math.max(0, ((m.t or 0/0) / 0.5 - 0.45) / 0.1)) else 0)
	end

	-- The shadow kill's looks (after the lighting): going into shadow, the marks on whoever's caught, the shadows
	-- cutting through them, the last cut
	M.Fighter.prototype.drawReap = function(self, ctx, t)
		local m = self.reap
		if not (m and m ~= 0 and m ~= "") then
			return
		end
		local paint = function(_)
				-- (a shadow of you with a blade, not the gun: a katana's put in its hand for the picture)
				local ms = self.melee
				local sl = self.slot
				do
					if M.SHADE_BLADE == nil then
						M.SHADE_BLADE = M_combat_melee.MeleeWeapon.new(M_combat_melee.MELEE.katana or M_combat_melee.FISTS)
					end
					local _t1 = M.SHADE_BLADE
					self.melee = _t1
				end
				self.slot = 1
				do
					local _ok1, _s1, _v1 = JS.pcall(function()
						return 1, self:paintSelf(0.94, "12, 4, 24")[0]
					end)
					do
						self.melee = ms
						self.slot = sl
					end
					if not _ok1 then error(_s1, 0) end
					if _s1 == 1 then return _v1 end
				end
			end
		if m.phase == "draw" then
			-- (where the blade comes out: the scabbard's mouth, and the bit of steel out of it)
			local a = (if (self.facing or 0/0) > 0 then 2.8415926535897933 else 0.3)
			local hx = (self.x or 0/0) + (self.facing or 0/0) * 5
			local hy = (JS.add(self.y, self.pose.body) or 0/0) - 11
			M_arena_shadefx.drawReapDraw(nil, ctx, self.x, self.y, (JS.add(self.y, self.pose.head) or 0/0) - 17, self.facing, (m.t or 0/0) / 0.5, t, m.seed, (hx or 0/0) + math.cos(a) * 5, hy + math.sin(a) * 5, a, self:reapPull())
		end
		if m.phase == "in" then
			M_arena_shadefx.drawReapIn(nil, ctx, paint(nil), m.px, m.py, (m.t or 0/0) / 0.32, t, m.seed, m.cur and m.cur.x, (if m.cur and m.cur ~= 0 and m.cur ~= "" then (m.cur.y or 0/0) - 14 else nil), self.facing)
		end
		if m.phase ~= "out" and JS.truthy(m.cur and m.cur.alive) then
			M_arena_shadefx.drawReapMarks(nil, ctx, JS.arr({[0] = m.cur, length = 1}), t, (if m.phase == "draw" then (m.t or 0/0) / 0.5 else 1))
		end
		if JS.len(m.cuts) and JS.len(m.cuts) ~= 0 and JS.len(m.cuts) ~= "" then
			M_arena_shadefx.drawShades(nil, ctx, paint(nil), m.cuts, t, self.facing)
		end
		if m.phase == "out" and m.fin and m.fin ~= 0 and m.fin ~= "" then
			M_arena_shadefx.drawReapFinish(nil, ctx, m.fin.x, m.fin.y, self.facing, (m.t or 0/0) / 0.4, t, m.seed)
		end
	end

	-- ---------- enuma elish (skill, Q) ----------
	-- Q: weapons away, and a sword out of a ripple of gold - a blade of three black cylinders - held up to the sky in
	-- both hands. The cylinders start to turn, each its own way, faster and faster, the wind pulled in round it in red
	-- rings and the light at its point growing (EA_CHARGE: rooted there, to be hit). Then it's brought down to the aim
	-- and it all goes, a beam of red wind as far as EA_RANGE, through walls and all, that turns after the aim as you
	-- hold it - slowly (EA_TURN) - and tears into anyone in it (main.js: eaBeam). Then lowered, and the long wait.
	M.Fighter.prototype.updateEa = function(self, dt, c)
		local m = self.ea
		local G_ = self.game
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.onLadder and self.alive then
				self.ea = {
						phase = "raise",
						t = 0,
						a = self.aim,
						len = 0,
						spin = 0,
						seed = math.floor(math.random() * 1000) / 10,
						air = not self.onGround,
					}
			end
			return
		end
		m.t = (m.t or 0/0) + (dt or 0/0)
		local me = G_.viewer == self
		if m.phase == "raise" then
			m.spin = (m.spin or 0/0) + (dt or 0/0) * 3
			if (m.t or 0/0) >= 0.4 then
				m.phase = "charge"
				m.t = 0
			end
		elseif m.phase == "charge" then
			local k = math.min(1, (m.t or 0/0) / 1.4)
			m.spin = (m.spin or 0/0) + (dt or 0/0) * (4 + 46 * k * k)
			m.a = self.aim
			if math.random() < (dt or 0/0) * 14 * k then
				local p = self:eaTip()
				G_.fx:sparks(p.x, p.y, 1 + math.floor(k * 2 + 0.5), 0, -1, (if math.random() < 0.5 then "#ff4a3a" else "#ffb08a"))
			end
			if me then
				if G_.kick then
					G_.kick(G_, (math.random() - 0.5) * 2.4 * k * k, (math.random() - 0.5) * 2.4 * k * k)
				end
			end
			if (m.t or 0/0) >= 1.4 then
				m.phase = "fire"
				m.t = 0
				m.a = self.aim
			end
		elseif m.phase == "fire" then
			m.spin = (m.spin or 0/0) + (dt or 0/0) * 70
			if (m.t or 0/0) - (dt or 0/0) < 0.1 and (m.t or 0/0) >= 0.1 then
				local p = self:eaTip()
				if G_.eaFire then
					G_.eaFire(G_, self, p.x, p.y, m.a)
				end
			end
			local d = math.fmod((self.aim or 0/0) - (m.a or 0/0) + 9.42477796076938, 6.283185307179586) - 3.141592653589793
			m.a = (m.a or 0/0) + math.max((-0.6) * (dt or 0/0), math.min(0.6 * (dt or 0/0), d))
			if (m.t or 0/0) >= 0.1 then
				m.len = math.min(900, ((m.len or 0/0) + 2600 * (dt or 0/0) or 0/0))
			end
			local p = self:eaTip()
			if G_.eaBeam then
				G_.eaBeam(G_, self, p.x, p.y, m.a, m.len, self:eaWidth(), m.seed)
			end
			if not m.air then
				self.vx = (self.vx or 0/0) - math.cos((m.a or 0/0)) * 240 * (dt or 0/0)
			end
			if me then
				if G_.kick then
					G_.kick(G_, (math.random() - 0.5) * 3 - math.cos((m.a or 0/0)) * 1.2, (math.random() - 0.5) * 3 - math.sin((m.a or 0/0)) * 1.2)
				end
			end
			if (m.t or 0/0) >= 1.2 then
				m.phase = "out"
				m.t = 0
			end
		elseif (m.t or 0/0) >= 0.4 then
			self.ea = nil
			self.skillCD = 30
		end
	end

	-- How wide the beam is (0..1): there at once, held, gone thin at the end.
	M.Fighter.prototype.eaWidth = function(self)
		local m = self.ea
		if (m and m.phase) ~= "fire" or (m.t or 0/0) < 0.1 then
			return 0
		end
		return math.max(0, math.min(1, ((m.t or 0/0) - 0.1) / 0.06, (1.2 - (m.t or 0/0)) / 0.3))
	end

	-- The sword's grip and which way it points: drawn from the hip and swung up overhead; held there; brought down to the
	-- aim to fire along; lowered after.
	M.Fighter.prototype.eaGrip = function(self) return self:skySwordGrip(self.ea, M.EA_T) end

	-- (enuma elish's and excalibur's, held as a katana is: in front of the body at the waist, both hands on the grip - and
	-- for the charge, raised over the head, the blade straight up to the sky. T: their phases' times.)
	M.Fighter.prototype.skySwordGrip = function(self, m, T)
		local f = self.facing
		local b = self.pose.body
		local ease = function(_, k)
				k = math.max(0, math.min(1, (k or 0/0)))
				return (k or 0/0) * (k or 0/0) * (3 - 2 * (k or 0/0))
			end
		local turn = function(_, from, to, k) return (from or 0/0) + (M.wrapAngle(nil, (to or 0/0) - (from or 0/0)) or 0/0) * (k or 0/0) end
		local fwd = function(_, a)
				return {x = (JS.add(self.x, f) or 0/0) + math.cos((a or 0/0)) * 4, y = (JS.add(self.y, b) or 0/0) - 9 + math.sin((a or 0/0)) * 4, a = a}
			end
		local ready = (if (f or 0/0) > 0 then -0.45 else 3.5915926535897933)
		local upA = -1.5707963267948966
		local over = {x = JS.add(self.x, f), y = (JS.add(self.y, b) or 0/0) - 31, a = upA}
		local toward = function(_, p, q, k)
				return {x = (p.x or 0/0) + ((q.x or 0/0) - (p.x or 0/0)) * (k or 0/0), y = (p.y or 0/0) + ((q.y or 0/0) - (p.y or 0/0)) * (k or 0/0), a = turn(nil, p.a, q.a, k)}
			end
		if m.phase == "raise" then
			return toward(nil, fwd(nil, ready), over, ease(nil, (m.t or 0/0) / (T.raise or 0/0)))
		end
		if m.phase == "charge" or m.phase == "guide" then
			local k = (if m.phase == "guide" then 1 else (m.t or 0/0) / (T.charge or 0/0))
			local sh = (if k > 0.4 then math.floor(math.sin((self.game.time or 0/0) * 53) * k + 0.5) else 0)
			return JS.assign({}, over, {x = (over.x or 0/0) + sh})
		end
		if m.phase == "fire" then
			return (if (m.t or 0/0) >= (T.swing or 0/0) then fwd(nil, m.a) else toward(nil, over, fwd(nil, m.a), ease(nil, (m.t or 0/0) / (T.swing or 0/0))))
		end
		local rest = (if (f or 0/0) > 0 then 0.35 else 2.791592653589793)
		return fwd(nil, turn(nil, m.a, rest, ease(nil, (m.t or 0/0) / (T.out or 0/0))))
	end

	M.Fighter.prototype.eaTip = function(self, g)
		if g == nil then
			g = self:eaGrip()
		end
		return {x = (g.x or 0/0) + math.cos((g.a or 0/0)) * 33, y = (g.y or 0/0) + math.sin((g.a or 0/0)) * 33}
	end

	-- After the lighting: the gold it comes out of; the charge round it and the warning down the aim; the beam.
	M.Fighter.prototype.drawEa = function(self, ctx, t)
		local m = self.ea
		if not m then
			return
		end
		local g = self:eaGrip()
		local p = self:eaTip(g)
		if m.phase == "raise" then
			M_arena_eafx.drawEaRipple(nil, ctx, (g.x or 0/0) + math.cos((g.a or 0/0)) * 12, (g.y or 0/0) + math.sin((g.a or 0/0)) * 12, (m.t or 0/0) / 0.4, t)
		elseif m.phase == "charge" then
			local k = math.min(1, (m.t or 0/0) / 1.4)
			M_arena_eafx.drawEaCharge(nil, ctx, p.x, p.y, g.x, g.y, self.x, self.y, k, t, m.seed)
			-- where it'll go: red dots down the aim, for anyone to see coming (more and more, at the end)
			if k > 0.35 then
				local a = self.aim
				local sx = self.x
				local sy = (JS.add(self.y, self.pose.body) or 0/0) - 15
				local run = math.fmod((t or 0/0) * 160, 8)
				ctx:save()
				ctx.globalCompositeOperation = "lighter"
				ctx.fillStyle = "#ff2a3a"
				for i = 14 + run, 320 - 1e-9, 8 do
					ctx.globalAlpha = math.min(1, (k - 0.35) / 0.4) * 0.6 * (1 - i / 320)
					ctx:fillRect(math.floor(((sx or 0/0) + math.cos((a or 0/0)) * i or 0/0) + 0.5), math.floor(sy + math.sin((a or 0/0)) * i + 0.5), 2, 1)
				end
				ctx:restore()
			end
		elseif m.phase == "fire" then
			M_arena_eafx.drawEaBeam(nil, ctx, p.x, p.y, m.a, m.len, self:eaWidth(), t, m.seed)
			if (m.t or 0/0) >= 0.1 and (m.t or 0/0) < 0.44999999999999996 then
				M_arena_eafx.drawEaBlast(nil, ctx, p.x, p.y, ((m.t or 0/0) - 0.1) / 0.35, t)
			end
		end
	end

	-- ---------- excalibur (skill, Q) ----------
	-- Q: weapons away, and the sword unveiled - the wind wrapped round it torn away in white ribbons - and raised up to
	-- the sky in both hands. Light gathers to it (EX_CHARGE, rooted there): motes rising off the ground all round and
	-- spiralling up into it, a column of light let down from the sky onto it, the steel going gold, then white. Then it's
	-- brought down in one stroke, and a wave of light as wide as a wall goes straight down the aim as it was when the
	-- stroke began - not to be turned - through walls and all (main.js: xcBeam). The gold it leaves fades; the long wait.
	M.Fighter.prototype.updateExcal = function(self, dt, c)
		local m = self.xc
		local G_ = self.game
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.onLadder and self.alive then
				self.xc = {
						phase = "raise",
						t = 0,
						a = self.aim,
						len = 0,
						seed = math.floor(math.random() * 1000) / 10,
						air = not self.onGround,
						ox = self.x,
						oy = self.y,
					}
			end
			return
		end
		m.t = (m.t or 0/0) + (dt or 0/0)
		local me = G_.viewer == self
		if m.phase == "raise" then
			if (m.t or 0/0) >= 0.45 then
				m.phase = "charge"
				m.t = 0
			end
		elseif m.phase == "charge" then
			local k = math.min(1, (m.t or 0/0) / 1.3)
			if math.random() < (dt or 0/0) * 12 * k then
				local p = self:xcTip()
				G_.fx:sparks(p.x, p.y, 1 + math.floor(k * 2 + 0.5), 0, -1, (if math.random() < 0.5 then "#ffd24a" else "#ffffff"))
			end
			if me then
				if G_.kick then
					G_.kick(G_, (math.random() - 0.5) * 2 * k * k, (math.random() - 0.5) * 2 * k * k)
				end
			end
			if (m.t or 0/0) >= 1.3 then
				m.phase = "guide"
				m.t = 0
				m.a = self.aim
				m.glen = 0
			end
		elseif m.phase == "guide" then
			-- the aim's set now: the thread of light runs out along it, then the stroke
			m.glen = math.min(1000, ((m.glen or 0/0) + 3400 * (dt or 0/0) or 0/0))
			if (m.t or 0/0) >= 0.45 then
				m.phase = "fire"
				m.t = 0
			end
		elseif m.phase == "fire" then
			if (m.t or 0/0) - (dt or 0/0) < 0.14 and (m.t or 0/0) >= 0.14 then
				local p = self:xcTip()
				if G_.xcFire then
					G_.xcFire(G_, self, p.x, p.y, m.a)
				end
			end
			if (m.t or 0/0) >= 0.14 then
				local p = self:xcTip()
				m.ox = p.x
				m.oy = p.y
				m.len = math.min(1000, ((m.len or 0/0) + 1900 * (dt or 0/0) or 0/0))
				if G_.xcBeam then
					G_.xcBeam(G_, self, p.x, p.y, m.a, m.len, self:xcWidth(), m.seed)
				end
				if not m.air then
					self.vx = (self.vx or 0/0) - math.cos((m.a or 0/0)) * 200 * (dt or 0/0)
				end
				if me then
					if G_.kick then
						G_.kick(G_, (math.random() - 0.5) * 3.5 - math.cos((m.a or 0/0)) * 1.5, (math.random() - 0.5) * 3.5 - math.sin((m.a or 0/0)) * 1.5)
					end
				end
			end
			if (m.t or 0/0) >= 0.9 then
				m.phase = "out"
				m.t = 0
			end
		elseif (m.t or 0/0) >= 0.7 then
			self.xc = nil
			self.skillCD = 30
		end
	end

	M.Fighter.prototype.xcWidth = function(self)
		local m = self.xc
		if (m and m.phase) ~= "fire" or (m.t or 0/0) < 0.14 then
			return 0
		end
		return math.max(0, math.min(1, ((m.t or 0/0) - 0.14) / 0.05, (0.9 - (m.t or 0/0)) / 0.25))
	end

	-- how much light is in the blade: gathering through the charge, all of it as it goes, draining after
	M.Fighter.prototype.xcLight = function(self)
		local m = self.xc
		return (if not m then 0 else (if m.phase == "raise" then 0 else (if m.phase == "charge" then math.min(1, (m.t or 0/0) / 1.3) else (if m.phase == "fire" or m.phase == "guide" then 1 else 1 - (m.t or 0/0) / 0.7))))
	end

	M.Fighter.prototype.xcGrip = function(self) return self:skySwordGrip(self.xc, M.EX_T) end

	M.Fighter.prototype.xcTip = function(self, g)
		if g == nil then
			g = self:xcGrip()
		end
		return {x = (g.x or 0/0) + math.cos((g.a or 0/0)) * 34, y = (g.y or 0/0) + math.sin((g.a or 0/0)) * 34}
	end

	-- After the lighting: the wind torn away, the light gathering and where it'll go, the stroke, the wave, what it leaves.
	M.Fighter.prototype.drawExcal = function(self, ctx, t)
		local m = self.xc
		if not m then
			return
		end
		local g = self:xcGrip()
		local p = self:xcTip(g)
		if m.phase == "raise" then
			M_arena_holyfx.drawExVeil(nil, ctx, g.x, g.y, g.a, (m.t or 0/0) / 0.45, t, m.seed)
		elseif m.phase == "charge" then
			local k = math.min(1, (m.t or 0/0) / 1.3)
			M_arena_holyfx.drawExCharge(nil, ctx, p.x, p.y, g.x, g.y, self.x, self.y, k, t, m.seed)
			-- where it'll go: gold dots down the aim, for anyone to see coming
			if k > 0.35 then
				local a = self.aim
				local sx = self.x
				local sy = (JS.add(self.y, self.pose.body) or 0/0) - 9
				local run = math.fmod((t or 0/0) * 160, 8)
				ctx:save()
				ctx.globalCompositeOperation = "lighter"
				ctx.fillStyle = "#ffd24a"
				for i = 14 + run, 340 - 1e-9, 8 do
					ctx.globalAlpha = math.min(1, (k - 0.35) / 0.4) * 0.6 * (1 - i / 340)
					ctx:fillRect(math.floor(((sx or 0/0) + math.cos((a or 0/0)) * i or 0/0) + 0.5), math.floor(sy + math.sin((a or 0/0)) * i + 0.5), 2, 1)
				end
				ctx:restore()
			end
		elseif m.phase == "guide" then
			M_arena_holyfx.drawExCharge(nil, ctx, p.x, p.y, g.x, g.y, self.x, self.y, 1, t, m.seed)
			-- the thread: from where the stroke will end, out along the aim
			local from = self:xcTip(self:skySwordGrip({phase = "fire", t = 0.14, a = m.a}, M.EX_T))
			M_arena_holyfx.drawExGuide(nil, ctx, from.x, from.y, m.a, m.glen, (m.t or 0/0) / 0.45, t, m.seed)
		elseif m.phase == "fire" then
			-- the thread, left there as the wave goes, dying away
			if (m.t or 0/0) < 0.5 and m.glen and m.glen ~= 0 and m.glen ~= "" then
				local from = self:xcTip(self:skySwordGrip({phase = "fire", t = 0.14, a = m.a}, M.EX_T))
				M_arena_holyfx.drawExGuide(nil, ctx, from.x, from.y, m.a, m.glen, 1, t, m.seed, 1 - (m.t or 0/0) / 0.5)
			end
			if (m.t or 0/0) < 0.34 then
				M_arena_holyfx.drawExSlash(nil, ctx, g.x, g.y, -1.5707963267948966, (-1.5707963267948966) + (M.wrapAngle(nil, (m.a or 0/0) + 1.5707963267948966) or 0/0), math.max(0, ((m.t or 0/0) - 0.07) / 0.25))
			end
			M_arena_holyfx.drawExWave(nil, ctx, p.x, p.y, m.a, m.len, self:xcWidth(), t, m.seed, (m.len or 0/0) >= 1000)
			if (m.t or 0/0) >= 0.14 and (m.t or 0/0) < 0.54 then
				M_arena_holyfx.drawExBlast(nil, ctx, p.x, p.y, ((m.t or 0/0) - 0.14) / 0.4, t)
			end
		else
			M_arena_holyfx.drawExAfter(nil, ctx, m.ox, m.oy, m.a, m.len, (m.t or 0/0) / 0.7, t, m.seed)
		end
	end

	-- ---------- judgement cut (skill, Q) ----------
	-- Q: into the stance - the katana at the hip, the hand on its hilt - and a mark where you aim (JC_RANGE at most, and
	-- walls no matter: it's the space there that's cut). Then, there, a sphere of space is cut loose and cut across again
	-- and again (JC_CUTS, each hitting anyone in it), the sword in and out of its scabbard by you too fast to see. Then
	-- it's put away, slowly - and at the click the sphere breaks like glass, the last and hardest hit. Rooted throughout.
	M.Fighter.prototype.jcPoint = function(self)
		local sx = self.x
		local sy = (self.y or 0/0) - 16
		local t = (if self.aimTarget ~= nil then self.aimTarget else {x = (sx or 0/0) + math.cos((self.aim or 0/0)) * 160, y = sy + math.sin((self.aim or 0/0)) * 160})
		local dx = (t.x or 0/0) - (sx or 0/0)
		local dy = (t.y or 0/0) - sy
		local d
		do
			local _t1 = JS.hypot(dx, dy)
			d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local r = math.min(d, 300)
		return {x = (sx or 0/0) + dx / d * r, y = sy + dy / d * r}
	end

	M.Fighter.prototype.updateJudge = function(self, dt, c)
		local m = self.jc
		local G_ = self.game
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.onLadder and self.alive then
				self.jc = JS.assign({}, {phase = "stance", t = 0}, self:jcPoint(), {seed = math.floor(math.random() * 1000) / 10, air = not self.onGround})
			end
			return
		end
		local before = m.t
		m.t = (m.t or 0/0) + (dt or 0/0)
		if m.phase == "stance" then
			G.Object:assign(m, self:jcPoint())
			if (m.t or 0/0) >= 0.45 then
				m.phase = "cut"
				m.t = 0
				do
					local _t1 = math.sign((m.x or 0/0) - (self.x or 0/0))
					self.facing = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else self.facing)
				end
				if G_.jcOpen then
					G_.jcOpen(G_, self, m.x, m.y)
				end
			end
		elseif m.phase == "cut" then
			for i = 0, 11 do
				if (before or 0/0) < i * 0.06 and (m.t or 0/0) >= i * 0.06 then
					if G_.jcCut then
						G_.jcCut(G_, self, m.x, m.y, 46, 11, false)
					end
				end
			end
			if G_.viewer == self then
				if G_.kick then
					G_.kick(G_, (math.random() - 0.5) * 1.4, (math.random() - 0.5) * 1.4)
				end
			end
			if (m.t or 0/0) >= 0.82 then
				m.phase = "end"
				m.t = 0
			end
		else
			if (before or 0/0) < 0.15 and (m.t or 0/0) >= 0.15 then
				m.broke = true
				if G_.jcCut then
					G_.jcCut(G_, self, m.x, m.y, 46, 70, true)
				end
			end
			if (before or 0/0) < 0.15 and (m.t or 0/0) >= 0.15 then
				m.shut = true
			end
			if (m.t or 0/0) >= 0.7 then
				self.jc = nil
				self.skillCD = 18
			end
		end
	end

	-- Where the katana is: in its scabbard (sheathed, pulled out `pull` - a touch in the stance, more coming home) or
	-- out (drawn: its grip and angle, as seen facing right). As it cuts it's held swept out forward, wavering between
	-- two angles too fast to follow; put away, it swings round and down to the scabbard's mouth and slides in.
	M.Fighter.prototype.jcPose = function(self)
		local m = self.jc
		local ease = function(_, k)
				k = math.max(0, math.min(1, (k or 0/0)))
				return (k or 0/0) * (k or 0/0) * (3 - 2 * (k or 0/0))
			end
		if m.phase == "stance" then
			return self:jcSheath(2 * math.min(1, (m.t or 0/0) / 0.45))
		end
		local tt = (if m.phase == "cut" then m.t else 0.82 + (m.t or 0/0))
		local spun = 0.54
		if (tt or 0/0) < 0.18 then
			return self:jcSheath(2 + 20 * (ease(nil, (tt or 0/0) / 0.18) or 0/0))
		end
		if (tt or 0/0) < spun then
			return JS.assign({}, {sheathed = false}, self:jcSpin(tt))
		end
		-- straight back in, all but the last of it - held so - and, the sphere broken, snapped shut
		if m.phase == "cut" or (m.t or 0/0) < 0.15 then
			return self:jcSheath(5 + 17 * (1 - (ease(nil, ((tt or 0/0) - spun) / 0.2) or 0/0)))
		end
		return self:jcSheath(0)
	end

	-- in its scabbard at the hip, pulled out p: where the hand on its hilt is
	M.Fighter.prototype.jcSheath = function(self, p)
		local f = self.facing
		local hx = (self.x or 0/0) + (f or 0/0) * 5
		local hy = (JS.add(self.y, self.pose.body) or 0/0) - 11
		return {sheathed = true, pull = p, gx = (hx or 0/0) + (f or 0/0) * math.cos(0.3) * (p or 0/0), gy = hy - math.sin(0.3) * (p or 0/0)}
	end

	-- the spin (tt: from the cuts' start): right where it came out of the scabbard, round the hand three times, fast and
	-- even, coming round lined up with the scabbard again (ang as seen facing right). Round in a ring that leans away a
	-- little (sq: squashed top to bottom, so the point keeps off the floor) - flat at either end, to meet the scabbard.
	M.Fighter.prototype.jcSpin = function(self, tt)
		local SA = 2.8415926535897933
		local u = math.max(0, math.min(1, ((tt or 0/0) - 0.18) / 0.36))
		local at = self:jcSheath(22)
		local sq = 1 - 0.28 * math.min(1, u / 0.12, (1 - u) / 0.12)
		return {ang = SA + u * 3.141592653589793 * 6, sq = sq, gx = at.gx, gy = at.gy}
	end

	-- the katana out at (gx, gy) along ang (as seen facing right), as the leaning ring of the spin shows it
	M.Fighter.prototype.drawKatanaSpun = function(self, ctx, gx, gy, ang, sq)
		local k
		do
			if self._kata == nil then
				self._kata = M_combat_melee.MeleeWeapon.new(M_combat_melee.MELEE.katana)
			end
			local _t1 = self._kata
			k = _t1
		end
		local w = (if (self.facing or 0/0) > 0 then ang else 3.141592653589793 - (ang or 0/0))
		local dx = math.cos((w or 0/0))
		local dy = math.sin((w or 0/0)) * (sq or 0/0)
		local a = math.atan2(dy, dx)
		ctx:save()
		ctx:translate(math.floor((gx or 0/0) + 0.5), math.floor((gy or 0/0) + 0.5))
		ctx:rotate(a)
		ctx:scale(math.max(0.3, JS.hypot(dx, dy)), (if math.cos(a) >= 0 then 1 else -1))
		k:draw(ctx)
		ctx:restore()
	end

	-- After the lighting: the mark, the sphere and its cuts, the twirl and the wind round you, the break.
	M.Fighter.prototype.drawJudge = function(self, ctx, t)
		local m = self.jc
		if not m then
			return
		end
		local hx = (self.x or 0/0) + (self.facing or 0/0) * 5
		local hy = (JS.add(self.y, self.pose.body) or 0/0) - 11
		if m.phase == "stance" then
			M_arena_cutfx.drawJcMark(nil, ctx, m.x, m.y, 46, (m.t or 0/0) / 0.45, t)
			M_arena_cutfx.drawJcAura(nil, ctx, self.x, self.y, hx, hy, (m.t or 0/0) / 0.45, t, m.seed)
			-- a glint along the scabbard's mouth, and the line of where it'll go, faint
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			ctx.globalAlpha = 0.35 * math.min(1, (m.t or 0/0) / 0.45)
			ctx.fillStyle = "#5ad8ff"
			local d
			do
				local _t1 = JS.hypot((m.x or 0/0) - (self.x or 0/0), (m.y or 0/0) - hy)
				d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
			end
			for i = 10, d - 46 - 1e-9, 6 do
				ctx:fillRect(math.floor(((self.x or 0/0) + ((m.x or 0/0) - (self.x or 0/0)) * i / d or 0/0) + 0.5), math.floor(hy + ((m.y or 0/0) - hy) * i / d + 0.5), 1, 1)
			end
			ctx:restore()
			return
		end
		local since = (if m.phase == "cut" then m.t else 0.82 + (m.t or 0/0))
		local broken = not not (m.broke and m.broke ~= 0 and m.broke ~= "")
		if not broken then
			M_arena_cutfx.drawJcSphere(nil, ctx, m.x, m.y, 46, math.min(1, (since or 0/0) / 0.08), t, m.seed, M_arena_cutfx.jcCutList(nil, m.seed, 46, 12, 0.06, since))
		else
			M_arena_cutfx.drawJcShatter(nil, ctx, m.x, m.y, 46, math.min(1, ((m.t or 0/0) - 0.15) / 0.5499999999999999), t, m.seed)
		end
		if m.shut and m.shut ~= 0 and m.shut ~= "" then
			M_arena_cutfx.drawJcShut(nil, ctx, hx, hy, self.facing, ((m.t or 0/0) - 0.15) / 0.5499999999999999, t)
		end
		-- the wind of it all round you, cut through again and again - there at once, fading slowly after; and the ring of
		-- light the blade's point leaves as it spins, fading off behind it
		M_arena_cutfx.drawJcWind(nil, ctx, self.x, (JS.add(self.y, self.pose.body) or 0/0) - 14, since, t, m.seed, 12, 0.06, 0.54)
		local tips = JS.arr({length = 0})
		local AGE = 0.5
		do
			local j = 0
			while j * 0.01 < AGE do
				do
					local t2 = (since or 0/0) - j * 0.01
					if t2 < 0.18 then
						break
					end
					if t2 > 0.54 then
						j = j + 1
						continue
					end
					local q = self:jcSpin(t2)
					local a = (if (self.facing or 0/0) > 0 then q.ang else 3.141592653589793 - (q.ang or 0/0))
					tips:push({x = (q.gx or 0/0) + math.cos((a or 0/0)) * 28, y = (q.gy or 0/0) + math.sin((a or 0/0)) * 28 * (q.sq or 0/0), k = j * 0.01 / AGE})
				end
				j = j + 1
			end
		end
		if tips.length > 1 then
			M_arena_cutfx.drawJcTrail(nil, ctx, tips)
		end
		if m.phase == "cut" then
			M_arena_cutfx.drawJcAura(nil, ctx, self.x, self.y, hx, hy, 1, t, m.seed)
		end
	end

	-- ---------- adaptation (skill, Q) ----------
	-- Q: the wheel over the head turns to whatever last did something to them (lastHarm - see adapt.js), a moment
	-- (ADAPT_SPIN), and from then on that does nothing to them; ADAPT_MAX at once, a new one pushing out the oldest.
	-- Nothing to adapt to - nothing lately, or only what's adapted to already - and Q does nothing (it isn't spent).
	-- Free to move and fight while it turns.
	M.Fighter.prototype.updateAdapt = function(self, dt, c)
		local m = self.adaptCast
		local G_ = self.game
		do
		local _t2 = self.adaptPop
		if _t2 then
			self.adaptPop.t = (self.adaptPop.t or 0/0) + (dt or 0/0)
			local _t1 = self.adaptPop.t
			_t2 = (_t1 or 0/0) > 1.4
		end
			if _t2 then
				self.adaptPop = nil
			end
		end
		if not m then
			if not (c.skill and c.skill ~= 0 and c.skill ~= "") or (self.skillCD or 0/0) > 0 or not self.alive then
				return
			end
			local h = self.lastHarm
			if not h or (G_.time or 0/0) - (h.at or 0/0) > 8 or self:adaptedTo(h.key) then
				if G_.adaptNothing then
					G_.adaptNothing(G_, self, h)
				end
				return
			end
			self.adaptCast = {t = 0, key = h.key, ref = h.ref, seed = math.random() * 100}
			self.adaptPop = nil
			if G_.adaptStart then
				G_.adaptStart(G_, self)
			end
			return
		end
		m.t = (m.t or 0/0) + (dt or 0/0)
		if (m.t or 0/0) < 1.2 then
			return
		end
		self.adapted = JS.concat(self.adapted:filter(function(_, a) return a.key ~= m.key end), JS.arr({[0] = {key = m.key, ref = m.ref}, length = 1})):slice(-3)
		self.adaptTurns = (self.adaptTurns or 0/0) + 1
		self.adaptCast = nil
		self.skillCD = 10
		self.adaptPop = {key = m.key, ref = m.ref, t = 0}
		if G_.adaptDone then
			G_.adaptDone(G_, self, m)
		end
	end

	-- Adapted to this (a harm key - adapt.js)?
	M.Fighter.prototype.adaptedTo = function(self, key)
		return (not not (key and key ~= 0 and key ~= "") and G.Array:isArray(self.adapted)) and self.adapted:some(function(_, a) return a.key == key end)
	end

	-- Something done to them that isn't a hit (caught in a Sandevistan, hacked, a shot stopped by a shield...): the last
	-- thing, as far as adapting goes.
	M.Fighter.prototype.noteHarm = function(self, key, ref)
		if ref == nil then
			ref = nil
		end
		if key and key ~= 0 and key ~= "" and self.alive then
			self.lastHarm = {key = key, ref = ref, at = self.game.time}
		end
	end

	-- Someone hidden that adapting lets them see: the shadow clone's maker, the cloaked, the phantom.
	M.Fighter.prototype.adaptSees = function(self, o)
		if not JS.truthy(self.adapted and JS.len(self.adapted)) or not (o and o ~= 0 and o ~= "") then
			return false
		end
		return ((not not (o.veil and o.veil ~= 0 and o.veil ~= "") and self:adaptedTo("skill:decoy")) or (not not (o.cloak and o.cloak ~= 0 and o.cloak ~= "") and not (o.cloak.out and o.cloak.out ~= 0 and o.cloak.out ~= "") and self:adaptedTo("skill:cloak"))) or (not not JS.truthy(JS.get(o, "phantom", "get_phantom")) and self:adaptedTo("skill:cards"))
	end

	-- How far the wheel's turned: a notch (an eighth) for every adaptation - and while adapting, a whole turn and the
	-- next notch, quick in the middle, settling into it.
	M.Fighter.prototype.wheelAngle = function(self)
		local base = (self.adaptTurns or 0/0) * 3.141592653589793 / 4
		local m = self.adaptCast
		if not m then
			return base
		end
		local k = math.min(1, (m.t or 0/0) / 1.2)
		local e = (if k < 0.5 then 4 * k * k * k else 1 - ((-2) * k + 2) ^ 3 / 2)
		return base + e * 7.0685834705770345
	end

	-- ---------- roar (skill, Q) ----------
	-- Q: a breath drawn in, head back (ROAR_CAST - slowed, there to be hit), then the roar - every foe near it afraid
	-- (main.js: roarBurst; being afraid: update, fearT).
	M.Fighter.prototype.updateRoar = function(self, dt, c)
		local m = self.roarCast
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
				self.roarCast = {t = 0, seed = math.random() * 100}
				do
				local _t1 = self:get_weapon()
					if _t1 and _t1:get_reloading() then
						self:get_weapon():cancelReload()
					end
				end
				self.hook = nil
			end
			return
		end
		do
		m.t = (m.t or 0/0) + (dt or 0/0)
		local _t2 = m.t
			if (_t2 or 0/0) < 0.4 then
				return
			end
		end
		self.roarCast = nil
		self.skillCD = 16
		if self.game.roarBurst then
			self.game.roarBurst(self.game, self)
		end
	end

	-- ---------- ice truck (skill, Q) ----------
	-- Q: the flare, up into the sky. It bursts: every foe there is, their faces dealt out round the mouse - held still on
	-- your own screen where the mouse was, a drag toward one locks on (main.js: c.truckHover, c.truckPick, as the buff
	-- cards are); everyone else sees them held that far from you. Locked on: the gate behind you, the truck out of it, in
	-- you get, and off it goes at them (truckStep) - crash (main.js: truckCrash).
	M.Fighter.prototype.updateTruck = function(self, dt, c)
		local m = self.truck
		if not (m and m ~= 0 and m ~= "") then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") and not self.onLadder then
				local s = self:get_shoulder()
				self.truck = {phase = "flare", t = 0, seed = math.random() * 100, fx = (s.x or 0/0) - (self.x or 0/0), fy = (s.y or 0/0) - (self.y or 0/0), dir = self.facing}
				do
				local _t1 = self:get_weapon()
					if _t1 and _t1:get_reloading() then
						self:get_weapon():cancelReload()
					end
				end
				self.hook = nil
				if self.game.truckFlare then
					self.game.truckFlare(self.game, self)
				end
			end
			return
		end
		m.t = JS.add(m.t, dt)
		if m.phase == "flare" then
			if (m.t or 0/0) < 0.6 then
				return
			end
			m.bx = JS.add(self.x, m.fx)
			m.by = (JS.add(self.y, m.fy) or 0/0) - 150
			if self.game.truckBurst then
				self.game.truckBurst(self.game, self, m.bx, m.by)
			end
			-- whoever there is to go after (a shadow clone too - fooled) - the eight nearest - their faces round the ring in
			-- the order they're round you, the first one the way it really is
			local foes = JS.S.slice(self.game.fighters:filter(function(_, o)
					local _t1 = o ~= self and o.alive
					local _t2 = ((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (o.vanish and o.vanish ~= 0 and o.vanish ~= "") else _t1)) and self.game:foes(self, o)
					return (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then not (JS.truthy(JS.get(o, "hidden", "get_hidden")) and not JS.truthy(JS.get(o, "glimpsed", "get_glimpsed"))) else _t2)
				end):map(function(_, o)
					return {o = o, a = math.atan2((o.y or 0/0) - (self.y or 0/0), (o.x or 0/0) - (self.x or 0/0)), d = JS.hypot((o.x or 0/0) - (self.x or 0/0), (o.y or 0/0) - (self.y or 0/0))}
				end):sort(function(_, p, q) return (p.d or 0/0) - (q.d or 0/0) end), 0, 8):sort(function(_, p, q) return (p.a or 0/0) - (q.a or 0/0) end)
			if not (JS.len(foes) and JS.len(foes) ~= 0 and JS.len(foes) ~= "") then
				self.truck = nil
				self.skillCD = 3
				return
			end
			local n = JS.len(foes)
			local a0 = foes[0].a
			local at = (if self.bot and self.bot ~= 0 and self.bot ~= "" then {x = self.x, y = (self.y or 0/0) - 50} else (if c.target ~= nil then c.target else {x = (self.x or 0/0) + math.cos((self.aim or 0/0)) * 60, y = (self.y or 0/0) - 14 + math.sin((self.aim or 0/0)) * 60}))
			G.Object:assign(m, {phase = "pick", t = 0, foes = foes:map(function(_, p) return p.o end), slots = foes:map(function(_, p, i) return (if n == 1 then p.a else (a0 or 0/0) + (i or 0/0) * 3.141592653589793 * 2 / (n or 0/0)) end), pick = {x = (at.x or 0/0) - (self.x or 0/0), y = (at.y or 0/0) - (self.y or 0/0), hover = -1}})
			return
		end
		if m.phase == "pick" then
			local p = m.pick
			local take = -1
			if self.bot and self.bot ~= 0 and self.bot ~= "" then
				-- it makes up its mind - whoever's nearest it can see, else nearest - leans to them and takes them
				if p.want == nil then
					p.want = self:botTruckPick(m.foes)
				end
				p.hover = (if (m.t or 0/0) > 0.15 then p.want else -1)
				take = (if (m.t or 0/0) > 0.55 then p.want else -1)
			else
				p.hover = (if G.Number:isInteger(c.truckHover) then c.truckHover else -1)
				if G.Number:isInteger(c.truckPick) and (c.truckPick or 0/0) >= 0 and (m.t or 0/0) > 0.12 then
					take = c.truckPick
				end
			end
			if (take or 0/0) >= 0 and not (JS.truthy(m.foes[take] and m.foes[take].alive) and not (m.foes[take].vanish and m.foes[take].vanish ~= 0 and m.foes[take].vanish ~= "")) then
				take = -1
			end
			if (take or 0/0) < 0 and (c.skill and c.skill ~= 0 and c.skill ~= "" and (m.t or 0/0) > 0.2 or (m.t or 0/0) > 5) then
				self.truck = nil
				return
			end
			if (take or 0/0) < 0 then
				return
			end
			local v = m.foes[take]
			local dir
			do
				local _t2 = math.sign((v.x or 0/0) - (self.x or 0/0))
				dir = (if _t2 and _t2 ~= 0 and _t2 == _t2 then _t2 else self.facing)
			end
			-- the gate: behind you, on the floor - or where you are, if there's a wall there
			local gx = (if JS.truthy(self:hits((self.x or 0/0) - (dir or 0/0) * 34 - 5, (self.y or 0/0) - 28, (self.x or 0/0) - (dir or 0/0) * 34 + 5, self.y)) then self.x else (self.x or 0/0) - (dir or 0/0) * 34)
			G.Object:assign(m, {
					phase = "call",
					pt = m.t,
					t = 0,
					target = v,
					slot = take,
					pick = nil,
					dir = dir,
					gx = gx,
					gy = self.y,
					tx = (gx or 0/0) - (dir or 0/0) * 84 / 2,
					ty = self.y,
					tilt = 0,
					speed = 0,
					inside = false,
					hit = JS.arr({length = 0}),
					road = JS.arr({length = 0}),
				})
			self.facing = dir
			if self.game.truckCall then
				self.game.truckCall(self.game, self, v)
			end
			return
		end
		if m.phase == "call" then
			-- out of the gate it rolls, slowing to a stop with its middle where you are; you jump in on the way
			local k = math.min(1, (m.t or 0/0) / 0.76)
			local e = 1 - (1 - k) ^ 3
			local from = (m.gx or 0/0) - (m.dir or 0/0) * 84 / 2
			m.tx = from + ((self.x or 0/0) - from) * e
			m.ty = self.y
			if not (m.inside and m.inside ~= 0 and m.inside ~= "") and (m.t or 0/0) >= 0.6 then
				m.inside = true
				if self.game.truckBoard then
					self.game.truckBoard(self.game, self)
				end
			end
			if (m.t or 0/0) >= 0.95 then
				G.Object:assign(m, {phase = "ride", t = 0, speed = 160, lx = m.target.x, ly = m.target.y})
			end
		end
	end

	-- Riding it: straight at them, quicker and quicker, after them wherever they go - through anything; an ice road laid
	-- under it as it goes. There (or out of time): the crash.
	M.Fighter.prototype.truckStep = function(self, dt)
		local m = self.truck
		self.vx = 0
		self.vy = 0
		self.onGround = false
		if m.phase ~= "ride" then
			self.x = m.tx
			self.y = m.ty
			return
		end
		local v = (if JS.truthy(m.target and m.target.alive) and not (m.target.vanish and m.target.vanish ~= 0 and m.target.vanish ~= "") then m.target else nil)
		if v and v ~= 0 and v ~= "" then
			m.lx = v.x
			m.ly = v.y
		end
		local front = (m.tx or 0/0) + (m.dir or 0/0) * 84 * 0.3
		local dx = (m.lx or 0/0) - (front or 0/0)
		local dy = (m.ly or 0/0) - (m.ty or 0/0)
		local d
		do
			local _t1 = JS.hypot(dx, dy)
			d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		m.speed = math.min(620, ((m.speed or 0/0) + 900 * (dt or 0/0) or 0/0))
		local step = math.min(d, (m.speed or 0/0) * (dt or 0/0))
		m.tx = (m.tx or 0/0) + dx / d * step
		m.ty = (m.ty or 0/0) + dy / d * step
		if math.abs(dx) > 6 then
			m.dir = math.sign(dx)
		end
		m.tilt = (m.tilt or 0/0) + (math.max(-0.45, math.min(0.45, math.atan2(dy, math.abs(dx) + 1))) - (m.tilt or 0/0)) * math.min(1, (dt or 0/0) * 8)
		m.road:push({x = m.tx, y = m.ty, t = self.game.time})
		if (JS.len(m.road) or 0/0) > 40 then
			m.road:shift()
		end
		self.x = m.tx
		self.y = m.ty
		self.facing = m.dir
		if self.game.truckRam then
			self.game.truckRam(self.game, self, m)
		end
		if not (self.truck and self.truck ~= 0 and self.truck ~= "") then
			return
		end
		local there = (if v and v ~= 0 and v ~= "" then math.abs((v.x or 0/0) - (front or 0/0)) < 18 and (v.y or 0/0) - (m.ty or 0/0) > (-40) and (v.y or 0/0) - (m.ty or 0/0) < 30 else d - step < 4)
		if there or (m.t or 0/0) > 2.4 then
			self:truckOut((if v and v ~= 0 and v ~= "" and there then v else nil))
		end
	end

	-- Out of it: the crash, at them (v) or wherever it got to - the truck goes to pieces and you're thrown clear, head over
	-- heels, up out of anything it went into.
	M.Fighter.prototype.truckOut = function(self, v)
		local m = self.truck
		if not (m and m ~= 0 and m ~= "") then
			return
		end
		self.truck = nil
		self.skillCD = 24
		do
			local i = 0
			while i < 40 and JS.truthy(self:hits((self.x or 0/0) - 5, (self.y or 0/0) - 28, (self.x or 0/0) + 5, self.y)) do
				do
					self.y = (self.y or 0/0) - 1
				end
				i = i + 1
			end
		end
		self.vx = -(m.dir or 0/0) * 110
		self.vy = -270
		self.onGround = false
		self.flipT = 0
		self.flipDir = -(m.dir or 0/0)
		if self.game.truckCrash then
			self.game.truckCrash(self.game, self, v, m)
		end
	end

	-- Cut off (a hack, dying): whatever it got to, gone - out of the truck if you were in it.
	M.Fighter.prototype.truckOff = function(self)
		if JS.truthy(self.truck and self.truck.inside) then
			return self:truckOut(nil)
		end
		self.truck = nil
		self.skillCD = math.max((self.skillCD or 0/0), 3)
	end

	-- A bot's pick: whoever's nearest that it can see; failing that, whoever's nearest.
	M.Fighter.prototype.botTruckPick = function(self, foes)
		local best = -1
		local bd = math.huge
		for _, seeing in JS.nextItem, JS.arr({[0] = true, false, length = 2}), -1 do
			foes:forEach(function(_, o, i)
						local d = JS.hypot((o.x or 0/0) - (self.x or 0/0), (o.y or 0/0) - (self.y or 0/0))
						if o.alive and o.alive ~= 0 and o.alive ~= "" and d < (bd or 0/0) and (not seeing or JS.truthy(self.game.los and self.game.los(self.game, self.x, (self.y or 0/0) - 14, o.x, (o.y or 0/0) - 14))) then
							bd = d
							best = i
						end
					end)
			if (best or 0/0) >= 0 then
				return best
			end
		end
		return 0
	end

	-- ---------- guanyin (skill, Q) ----------
	-- Q: prayer, and the bodhisattva rising up behind you (it keeps behind you as you go). Then the click: held, one arm
	-- after another - from whichever shoulder's free and nearest - reaches out to the mouse and slaps down there (the
	-- slap: main.js, guanSlap, as the hand lands). A bot slaps at the nearest foe in reach. Q again, or its time, and it
	-- goes - once the arms out have come back.
	M.Fighter.prototype.updateGuan = function(self, dt, c)
		local m = self.guan
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") and not self.onLadder then
				self.guan = {
						phase = "pray",
						t = 0,
						seed = math.random() * 100,
						ax = (self.x or 0/0) - (self.facing or 0/0) * 16,
						ay = self.y,
						arms = JS.arr({length = 0}),
						next = 0,
						last = -1,
					}
				do
				local _t1 = self:get_weapon()
					if _t1 and _t1:get_reloading() then
						self:get_weapon():cancelReload()
					end
				end
				self.hook = nil
				if self.game.guanCall then
					self.game.guanCall(self.game, self)
				end
			end
			return
		end
		m.t = (m.t or 0/0) + (dt or 0/0)
		-- it keeps behind you
		local k = math.min(1, (dt or 0/0) * 6)
		m.ax = (m.ax or 0/0) + ((self.x or 0/0) - (self.facing or 0/0) * 16 - (m.ax or 0/0)) * k
		m.ay = (m.ay or 0/0) + ((self.y or 0/0) - (m.ay or 0/0)) * k
		-- the arms out: each slaps as its hand lands
		for _, a in JS.nextItem, m.arms, -1 do
			a.t = JS.add(a.t, dt)
			if not (a.hit and a.hit ~= 0 and a.hit ~= "") and (a.t or 0/0) >= 0.24 then
				a.hit = true
				if self.game.guanSlap then
					self.game.guanSlap(self.game, self, a)
				end
			end
		end
		m.arms = m.arms:filter(function(_, a) return (a.t or 0/0) < 0.6799999999999999 end)
		if m.phase == "pray" then
			if (m.t or 0/0) >= 0.8 then
				m.phase = "on"
				m.t = 0
				if self.game.guanRise then
					self.game.guanRise(self.game, self)
				end
			end
			return
		end
		if m.phase == "out" then
			if (m.t or 0/0) >= 0.6 and not (m.arms.length and m.arms.length ~= 0 and m.arms.length == m.arms.length) then
				self.guan = nil
				self.skillCD = 28
			end
			return
		end
		if c.skill and c.skill ~= 0 and c.skill ~= "" and (m.t or 0/0) > 0.3 or (m.t or 0/0) >= 5 then
			m.phase = "out"
			m.t = 0
			if self.game.guanEnd then
				self.game.guanEnd(self.game, self)
			end
			return
		end
		do
		m.next = (m.next or 0/0) - (dt or 0/0)
		local _t2 = m.next
			if (_t2 or 0/0) > 0 then
				return
			end
		end
		local to = nil
		if self.bot and self.bot ~= 0 and self.bot ~= "" then
			to = self:guanPrey()
		elseif c.guanFire and c.guanFire ~= 0 and c.guanFire ~= "" then
			to = (if c.target ~= nil then c.target else {x = (self.x or 0/0) + math.cos((self.aim or 0/0)) * 200, y = (self.y or 0/0) - 14 + math.sin((self.aim or 0/0)) * 200})
		end
		if to and to ~= 0 and to ~= "" then
			self:guanStrike(to)
		end
	end

	-- Where its hands go by themselves (a bot's, or on a phone - main.js, playerControl): the nearest foe in its reach,
	-- a little ahead of where they're going. None in reach: null.
	M.Fighter.prototype.guanPrey = function(self)
		local m = self.guan
		if not m then
			return nil
		end
		local bd = 330
		local to = nil
		for _, o in JS.of(self.game.fighters) do
			if o == self or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not JS.truthy(self.game:foes(self, o)) or JS.truthy(JS.get(o, "hidden", "get_hidden")) and not JS.truthy(JS.get(o, "glimpsed", "get_glimpsed")) then
				continue
			end
			local d = JS.hypot((o.x or 0/0) - (m.ax or 0/0), (o.y or 0/0) - 14 - ((m.ay or 0/0) - 140))
			if d < bd then
				bd = d
				to = {x = (o.x or 0/0) + (o.vx or 0/0) * 0.2, y = (o.y or 0/0) - 12}
			end
		end
		return to
	end

	-- An arm out at `to`: of those not out already, the one whose hand at rest is nearest it (not the one just used, if
	-- there's another as near), as far as it reaches from its shoulder.
	M.Fighter.prototype.guanStrike = function(self, to)
		local m = self.guan
		local busy = G.Set.new(m.arms:map(function(_, a) return a.slot end))
		local t = self.game.time
		local best = -1
		local bd = math.huge
		M_arena_guanyin.GUAN_ARMS:forEach(function(_, A, i)
				if busy:has(i) then
					return
				end
				local r = M_arena_guanyin.armRest(nil, i, m.ax, m.ay, t)
				local d = JS.hypot((r.hx or 0/0) - (to.x or 0/0), (r.hy or 0/0) - (to.y or 0/0)) + (if i == m.last then 40 else 0)
				if d < (bd or 0/0) then
					bd = d
					best = i
				end
			end)
		if (best or 0/0) < 0 then
			return
		end
		local r = M_arena_guanyin.armRest(nil, best, m.ax, m.ay, t)
		local ox = r.sx
		local oy = r.sy
		local dx = (to.x or 0/0) - (ox or 0/0)
		local dy = (to.y or 0/0) - (oy or 0/0)
		local d
		do
			local _t1 = JS.hypot(dx, dy)
			d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local k = math.min(1, 330 / d)
		m.arms:push({slot = best, t = 0, tx = (ox or 0/0) + dx * k, ty = (oy or 0/0) + dy * k, hit = false, seed = math.random() * 100})
		m.last = best
		m.next = 0.28
	end

	-- Cut off (a hack): it goes, there and then.
	M.Fighter.prototype.guanOff = function(self)
		if not self.guan then
			return
		end
		self.guan = nil
		self.skillCD = 28
		if self.game.guanEnd then
			self.game.guanEnd(self.game, self)
		end
	end

	-- Afraid, walking that way: is there anything under the next step but acid? (A drop's all right; the acid isn't.)
	M.Fighter.prototype.fearSafe = function(self, dir)
		local L = self.game.level
		local cx = math.floor(((self.x or 0/0) + (dir or 0/0) * 10 or 0/0) / 16)
		for cy = math.floor((self.y or 0/0) / 16), math.floor((self.y or 0/0) / 16) + 14 - 1e-9 do
			local v = L:get(cx, cy)
			if v == 4 then
				return false
			end
			if v == 1 or v == 2 then
				return true
			end
		end
		return true
	end

	-- ---------- jumper (skill, Q) ----------
	-- Q: a rift tears open where you stand and you step through it into the other place - nothing touches you there,
	-- you're quicker, and you can't shoot - and wherever you go is the path (see main.js: updateRifts, which lays it).
	-- Q again, or the time's up, and a second rift opens where you are, the two joined: anyone at all, either side, who
	-- steps into one goes along the path as light and out of the other, for as long as the rifts last.
	M.Fighter.prototype.updateJumper = function(self, dt, c)
		local m = self.phase
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") and not (self.jump and self.jump ~= 0 and self.jump ~= "") then
				self.phase = {t = 4.5, age = 0}
				self.onLadder = false
				if self.game.openRift then
					self.game.openRift(self.game, self)
				end
			end
			return
		end
		m.age = (m.age or 0/0) + (dt or 0/0)
		do
		m.t = (m.t or 0/0) - (dt or 0/0)
		local _t1 = m.t
			if (_t1 or 0/0) <= 0 or c.skill and c.skill ~= 0 and c.skill ~= "" and (m.age or 0/0) > 0.3 then
				self.phase = nil
				self.skillCD = 24
			end
		end
	end

	-- ---------- skill thief (skill, Q) ----------
	-- Q: a hack reaches out for the foe nearest the mouse (in reach, in sight, with a skill worth having) and takes hold:
	-- a moment holding it on them - slower on your feet, no shooting, rolling, second jump or ladders - and it's done: they're cut off (whatever they had
	-- going stops, no skill of their own for a moment) and you've a copy of their skill for the next Q. Out of sight, or
	-- too far, or Q again: it's broken off. Used (or held too long), it's back to taking them.
	M.Fighter.prototype.updateSteal = function(self, dt, c)
		local m = self.steal
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
				local v = self:stealTarget(c)
				if v and v ~= 0 and v ~= "" then
					self.steal = {t = 0, target = v, seed = math.random() * 10}
					self.onLadder = false
				else
					self.skillCD = 0.5
					self.game.fx:sparks((self.x or 0/0) + (self.facing or 0/0) * 6, (self.y or 0/0) - 17, 5, self.facing, -0.5, "#ff6ad8")
				end
			end
			return
		end
		local v = m.target
		m.t = (m.t or 0/0) + (dt or 0/0)
		local ok
		do
			local _t1 = v and v.alive
			ok = (((((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (v.vanish and v.vanish ~= 0 and v.vanish ~= "") else _t1)) and (not (v.wraith and v.wraith ~= 0 and v.wraith ~= ""))) and (not (JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed"))))) and (JS.hypot((v.x or 0/0) - (self.x or 0/0), (v.y or 0/0) - (self.y or 0/0)) < 190)) and self:stealSees(v)
		end
		if not (ok and ok ~= 0 and ok ~= "") or c.skill and c.skill ~= 0 and c.skill ~= "" and (m.t or 0/0) > 0.2 then
			self.steal = nil
			self.skillCD = 3
			self.game.fx:sparks((self.x or 0/0) + (self.facing or 0/0) * 6, (self.y or 0/0) - 17, 6, self.facing, -0.5, "#c05aff")
			return
		end
		if (m.t or 0/0) < 0.9 then
			return
		end
		self.steal = nil
		-- a skill that can't be taken (another thief's, a grapple): they're hacked all the same, and that's all - the wait
		if M.UNSTEALABLE:includes(JS.get(v, "usingSkill", "get_usingSkill")) then
			self.stealWait = 14
			self.skillCD = 14
		else
			self.stolen = {skill = JS.get(v, "usingSkill", "get_usingSkill"), left = 15, used = false, t = 0}
			self.skillCD = 0
		end
		if self.game.stealHit then
			self.game.stealHit(self.game, self, v)
		end
	end

	-- Who a hack could go for: the foes in reach and in sight with a skill (one that can't be taken still gets them hacked).
	M.Fighter.prototype.stealable = function(self)
		return self.game.fighters:filter(function(_, v)
			local _t1 = v ~= self and v.alive
			local _t2 = (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (v.vanish and v.vanish ~= 0 and v.vanish ~= "") else _t1)) and (not (v.wraith and v.wraith ~= 0 and v.wraith ~= ""))) and self.game:foes(self, v)
			local _t3 = ((if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then not (JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed"))) else _t2)) and JS.get(v, "usingSkill", "get_usingSkill")
			return ((if _t3 and _t3 ~= 0 and _t3 ~= "" and _t3 == _t3 then JS.hypot((v.x or 0/0) - (self.x or 0/0), (v.y or 0/0) - (self.y or 0/0)) <= 150 else _t3)) and self:stealSees(v)
		end)
	end

	-- In sight for a hack: a clear line chest to chest, or head to head (over low cover).
	M.Fighter.prototype.stealSees = function(self, v)
		local _t1 = self.game:los(self.x, (self.y or 0/0) - 17, v.x, (v.y or 0/0) - 14)
		return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else self.game:los(self.x, (self.y or 0/0) - 25, v.x, (v.y or 0/0) - 24))
	end

	-- ...and which of them it does go for: the one nearest the mouse (at: where that is; else out along the aim).
	M.Fighter.prototype.stealTarget = function(self, c, list)
		if list == nil then
			list = self:stealable()
		end
		local at = (if c.target ~= nil then c.target else {x = (self.x or 0/0) + math.cos((self.aim or 0/0)) * 120, y = (self.y or 0/0) - 14 + math.sin((self.aim or 0/0)) * 120})
		local best = nil
		local bd = math.huge
		for _, v in JS.of(list) do
			local d = JS.hypot((v.x or 0/0) - (at.x or 0/0), (v.y or 0/0) - 14 - (at.y or 0/0))
			if d < (bd or 0/0) then
				bd = d
				best = v
			end
		end
		return best
	end

	-- ---------- octo arms (skill, Q) ----------
	-- Q: four steel arms out of the back, each reaching out and pulling a gun - any kind, at random - out of nowhere.
	-- Then they hang round you and fire where you aim whenever you do (your own gun too) - held down, every gun goes as
	-- fast as it can, a semi-automatic as if you were clicking for it - never running dry, till its time's up or Q again:
	-- then they throw their guns away and draw back in. While they're out there's no rolling, no somersault of a second
	-- jump, no ladders.
	M.Fighter.prototype.updateOcto = function(self, dt, c)
		local m = self.octo
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
				local W = self.game.weapons
				local pool = G.Object:keys(W):filter(function(_, k)
						local _t1 = M.OCTO_KINDS:includes(W[k].cls) and W[k].art
						return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then M_combat_gunart.GUN_ART[W[k].art] else _t1)
					end)
				local arms = M.OCTO_SLOTS:map(function(_, __, i) return {key = pool[math.floor(math.random() * pool.length)], cd = 0.05 + (i or 0/0) * 0.06, kick = 0} end)
				self.octo = {
						t = 0,
						on = false,
						left = 4,
						gone = -1,
						arms = arms,
						tx = (self.x or 0/0) + (self.facing or 0/0) * 100,
						ty = (self.y or 0/0) - 14,
					}
				self.onLadder = false
			end
			return
		end
		m.t = (m.t or 0/0) + (dt or 0/0)
		if (m.gone or 0/0) >= 0 then
			do
			m.gone = (m.gone or 0/0) + (dt or 0/0)
			local _t1 = m.gone
				if (_t1 or 0/0) >= 0.55 then
					self.octo = nil
				end
			end
			return
		end
		local tg = (if c.target ~= nil then c.target else {x = (self.x or 0/0) + math.cos((self.aim or 0/0)) * 200, y = (self.y or 0/0) - 14 + math.sin((self.aim or 0/0)) * 200})
		m.tx = tg.x
		m.ty = tg.y
		if c.skill and c.skill ~= 0 and c.skill ~= "" and (m.t or 0/0) > 0.3 then
			return self:octoEnd()
		end
		if not m.on then
			if (m.t or 0/0) >= 0.9 then
				m.on = true
			end
			return
		end
		do
		m.left = (m.left or 0/0) - (dt or 0/0)
		local _t2 = m.left
			if (_t2 or 0/0) <= 0 then
				return self:octoEnd()
			end
		end
		local W = self.game.weapons
		m.arms:forEach(function(_, a, i)
				a.kick = math.max(0, (a.kick or 0/0) - (dt or 0/0) * 9)
				a.cd = (a.cd or 0/0) - (dt or 0/0)
				local d = W[a.key]
				if not (c.fire and c.fire ~= 0 and c.fire ~= "") or (a.cd or 0/0) > 0 then
					return
				end
				a.cd = (d.fireInterval or 0/0) * (1 + math.random() * 0.15)
				a.kick = 1
				self:octoFire(i, d)
			end)
	end

	-- Where arm i's claw is, and which way its gun points (at what's aimed at). Reaching out first, then hanging round
	-- you, swaying; going, drawn back in to the root. grow: how far the gun's come into being; held: it's there.
	M.Fighter.prototype.octoTip = function(self, i)
		local m = self.octo
		local f = self.facing
		local t = self.game.time
		local k = (m.t or 0/0) - (i or 0/0) * 0.09
		local a = m.arms[i]
		local root = M_arena_octo.octoRoot(nil, self)
		local sx, sy
		do
			local _t1 = M.OCTO_SLOTS[i]
			sx = _t1[0]
			sy = _t1[1]
		end
		local rx, ry
		do
			local _t2 = M.OCTO_REACH_AT[i]
			rx = _t2[0]
			ry = _t2[1]
		end
		local slot = {x = ((self.x or 0/0) + (f or 0/0) * (sx or 0/0) or 0/0) + math.sin((t or 0/0) * 2.1 + (i or 0/0) * 1.7) * 2, y = ((self.y or 0/0) + (sy or 0/0) or 0/0) + math.cos(((t or 0/0) * 1.6 + (i or 0/0) or 0/0)) * 2}
		local reach = {x = (self.x or 0/0) + (f or 0/0) * (rx or 0/0), y = (self.y or 0/0) + (ry or 0/0)}
		local x
		local y
		if (m.gone or 0/0) >= 0 then
			-- (the gun flung off first, then the arm drawn back in, a little after the one before)
			local q = M.ease(nil, math.max(0, ((m.gone or 0/0) - 0.1 - (i or 0/0) * 0.04) / 0.36))
			local from = (if JS.truthy(m.from and m.from[i]) then {x = JS.add(self.x, m.from[i].x), y = JS.add(self.y, m.from[i].y)} else slot)
			x = (from.x or 0/0) + ((root.x or 0/0) - (from.x or 0/0)) * (q or 0/0)
			y = (from.y or 0/0) + ((root.y or 0/0) - (from.y or 0/0)) * (q or 0/0)
		elseif k < 0.32 then
			local q = M.ease(nil, k / 0.32)
			x = (root.x or 0/0) + ((reach.x or 0/0) - (root.x or 0/0)) * (q or 0/0)
			y = (root.y or 0/0) + ((reach.y or 0/0) - (root.y or 0/0)) * (q or 0/0)
		else
			local q = M.ease(nil, (k - 0.32) / 0.38)
			x = (reach.x or 0/0) + ((slot.x or 0/0) - (reach.x or 0/0)) * (q or 0/0)
			y = (reach.y or 0/0) + ((slot.y or 0/0) - (reach.y or 0/0)) * (q or 0/0)
		end
		local ang = math.atan2((m.ty or 0/0) - (y or 0/0), (m.tx or 0/0) - (x or 0/0))
		x = (x or 0/0) - math.cos(ang) * (a.kick or 0/0) * 3
		y = (y or 0/0) - math.sin(ang) * (a.kick or 0/0) * 3
		return {x = x, y = y, ang = ang, grow = math.max(0, math.min(1, (k - 0.22) / 0.14)), held = k >= 0.22 and (m.gone or 0/0) < 0, gone = (if (m.gone or 0/0) >= 0 then math.min(1, (m.gone or 0/0) / 0.55) else 0)}
	end

	M.Fighter.prototype.octoFire = function(self, i, d)
		local tip = self:octoTip(i)
		local art = M_combat_gunart.GUN_ART[d.art]
		local gp = art.points.grip
		local mp = JS.get(art.points, "muzzle", "get_muzzle")
		local ux = math.cos((tip.ang or 0/0))
		local uy = math.sin((tip.ang or 0/0))
		local flip = (if ux < 0 then -1 else 1)
		local ox = (mp.x or 0/0) - (gp.x or 0/0)
		local oy = ((mp.y or 0/0) - (gp.y or 0/0)) * flip
		local mx = ((tip.x or 0/0) + ux * ox or 0/0) - uy * oy
		local my = ((tip.y or 0/0) + uy * ox or 0/0) + ux * oy
		local pellets = (if d.pellets ~= nil then d.pellets else 1)
		do
			for j = 0, (pellets or 0/0) - 1e-9 do
				local spread = (if (pellets or 0/0) > 1 then (j / ((pellets or 0/0) - 1) * 2 - 1 + (math.random() - 0.5) * 0.4) * (JS.get(d, "spread", "get_spread") or 0/0) else (math.random() * 2 - 1) * (JS.get(d, "spread", "get_spread") or 0/0) * 1.2)
				do
					local _t2 = self.game
					local _t3 = mx
					local _t4 = my
					local _t5 = (tip.ang or 0/0) + spread
					local _t6 = (d.bulletSpeed or 0/0) * (if (pellets or 0/0) > 1 then 0.85 + math.random() * 0.3 else 1)
					local _t7 = (JS.get(d, "damage", "get_damage") or 0/0) * 0.36 * (M.gunMul(nil, d) or 0/0) * ((if self.game.gunDamage ~= nil then self.game.gunDamage else 1) or 0/0) * 0.45
					local _t8 = (if d.range ~= nil then d.range else 520)
					local _t9 = (if d.pierce ~= nil then d.pierce else 0)
					local _t1 = M.FAR_HIT[d.cls]
					_t2:fireBullet(self, _t3, _t4, _t5, _t6, _t7, _t8, _t9, (if _t1 ~= nil then _t1 else 0.6), "skill:octo", "octo")
				end
			end
		end
		self.game:muzzle(mx, my, tip.ang, {suppressed = false, shake = 0.5, def = d}, self)
		if art.shell and art.shell ~= 0 and art.shell ~= "" then
			self.game.fx:casing({x = tip.x, y = (tip.y or 0/0) - 1}, {x = -ux * 0.3, y = -0.8}, art.shell, 0.8)
		end
		self.lastFireT = 0
	end

	-- Over: each arm flings its gun away, spinning, then they draw back in with a hiss of steam off the back - put away
	-- before they'd all got their guns, they're drawn back in from wherever they'd reached. quick: gone at once (dead).
	M.Fighter.prototype.octoEnd = function(self, quick)
		if quick == nil then
			quick = false
		end
		local m = self.octo
		if not m then
			return
		end
		self.skillCD = 22
		if quick then
			self.octo = nil
			return
		end
		if (m.gone or 0/0) < 0 then
			-- (where each claw is now - out reaching still, or hanging in place - for it to be drawn back in from there)
			m.from = m.arms:map(function(_, __, i)
					local p = self:octoTip(i)
					return {x = (p.x or 0/0) - (self.x or 0/0), y = (p.y or 0/0) - (self.y or 0/0), held = p.held}
				end)
			m.gone = 0
			local r = M_arena_octo.octoRoot(nil, self)
			local W = self.game.weapons
			self.game.fx:smoke((r.x or 0/0) - (self.facing or 0/0) * 4, r.y, 5)
			m.arms:forEach(function(_, a, i)
					if not JS.truthy(JS.get(m.from[i], "held", "get_held")) then
						return
					end
					-- (thrown out the way the arm was holding it from you, up and spinning)
					local tip = self:octoTip(i)
					local dx = (tip.x or 0/0) - (r.x or 0/0)
					local dy = (tip.y or 0/0) - (r.y or 0/0)
					local d
					do
						local _t1 = JS.hypot(dx, dy)
						d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
					end
					local icon
					do
						local _t1 = a.key
						if M.OCTO_ICONS[_t1] == nil then
							M.OCTO_ICONS[_t1] = M_combat_weapons.Weapon.new(W[a.key]):get_icon()
						end
						local _t2 = M.OCTO_ICONS[_t1]
						icon = _t2
					end
					self.game.fx:add({
							x = tip.x,
							y = tip.y,
							vx = dx / d * (120 + math.random() * 70),
							vy = dy / d * 90 - 170 - math.random() * 60,
							life = 5,
							img = icon,
							grav = 700,
							bounce = 0.3,
							drag = 0.6,
							vrot = (math.random() - 0.5) * 26,
							kind = "debris",
						})
					self.game.fx:sparks(tip.x, tip.y, 4, dx / d, -1, "#ffd0a0")
				end)
		end
	end

	-- ---------- chidori (skill, Q) ----------
	-- Q: a moment gathering it, then lightning crackling in the hand, and quicker on your feet: run into a foe and it's
	-- driven through them (see main.js: chidoriStrike). An attack (click, the melee button) or Q again: a lunge to the
	-- mouse (CHIDORI_REACH at most), the hand out in front - once. Missed, it's still in hand till its time's up. No
	-- shooting with it in hand. Held too long, it goes out.
	M.Fighter.prototype.updateChidori = function(self, dt, c)
		local m = self.chidori
		local attack = not not (c.fire and c.fire ~= 0 and c.fire ~= "" or c.melee and c.melee ~= 0 and c.melee ~= "")
		local pressed
		do
			local _t1 = attack and m
			pressed = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not JS.truthy(JS.get(m, "held", "get_held")) else _t1)
		end
		if m and m ~= 0 and m ~= "" then
			m.held = attack
		end
		if not (m and m ~= 0 and m ~= "") then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
				self.chidori = {phase = "charge", t = 0, a = self.aim, lunged = false, held = not not (c.fire and c.fire ~= 0 and c.fire ~= "" or c.melee and c.melee ~= 0 and c.melee ~= "")}
				do
				local _t1 = self:get_weapon()
					if _t1 and _t1:get_reloading() then
						self:get_weapon():cancelReload()
					end
				end
				self.hook = nil
			end
			return
		end
		local over = function(_)
				self.chidori = nil
				self.skillCD = 16
			end
		-- turned the way it's going in, whatever the mouse is doing: into them, along the lunge, the way you're running with it
		local face = function(_, d)
				if d and d ~= 0 and d ~= "" and d ~= self.facing then
					self.facing = d
					self.settle = 0
				end
			end
		if m.phase == "stab" or m.phase == "lunge" then
			self.aim = m.a
			face(nil, math.sign(math.cos((m.a or 0/0))))
		elseif m.phase == "hold" and c.move and c.move ~= 0 and c.move ~= "" then
			face(nil, math.sign((c.move or 0/0)))
		end
		-- in them: held there, the two of you, till it throws them off
		if m.phase == "stab" then
			self.vy = 0
			self.vx = 0
			if self.game.chidoriHold then
				self.game.chidoriHold(self.game, self, m)
			end
			do
			m.t = (m.t or 0/0) - (dt or 0/0)
			local _t2 = m.t
				if (_t2 or 0/0) <= 0 then
					if self.game.chidoriRelease then
						self.game.chidoriRelease(self.game, self, m)
					end
					over(nil)
				end
			end
			return
		end
		if m.phase == "charge" then
			do
			m.t = JS.add(m.t, dt)
			local _t3 = m.t
				if (_t3 or 0/0) >= 0.45 then
					m.phase = "hold"
					m.t = 4
					self.game.lights:flash(self.x, (self.y or 0/0) - 14, 120, "150, 210, 255", 0.25)
					local h = self:chidoriHand()
					self.game.fx:vfx("star", h.x, h.y, {r = 14, pal = "volt", dur = 0.3})
					for i = 0, 2 do
						local a = math.random() * 3.141592653589793 * 2
						self.game.fx:vfx("bolt", h.x, h.y, {x1 = (h.x or 0/0) + math.cos(a) * 22, y1 = (h.y or 0/0) + math.sin(a) * 22, pal = "volt", dur = 0.25, fork = 0})
					end
				end
			end
			return
		end
		if m.phase == "lunge" then
			do
			m.t = (m.t or 0/0) - (dt or 0/0)
			local _t4 = m.t
				if (_t4 or 0/0) <= 0 then
					m.phase = "hold"
					m.t = math.max((m.t or 0/0), (m.left or 0/0))
					self.vx = (self.vx or 0/0) * 0.3
					self.vy = math.min((self.vy or 0/0), 0) * 0.3
				end
			end
		else
			do
			m.t = (m.t or 0/0) - (dt or 0/0)
			local _t5 = m.t
				if (_t5 or 0/0) <= 0 then
					return over(nil)
				end
			end
			if (c.skill and c.skill ~= 0 and c.skill ~= "" or pressed) and not (m.lunged and m.lunged ~= 0 and m.lunged ~= "") then
				local sx = self.x
				local sy = (self.y or 0/0) - 14
				local to = self.aimTarget
				m.phase = "lunge"
				m.lunged = true
				m.left = m.t
				m.a = (if to and to ~= 0 and to ~= "" then math.atan2((to.y or 0/0) - sy, (to.x or 0/0) - (sx or 0/0)) else self.aim)
				m.t = (if to and to ~= 0 and to ~= "" then math.max(0.12, math.min(0.42, JS.hypot((to.x or 0/0) - (sx or 0/0), (to.y or 0/0) - sy) / 520)) else 0.42)
				self.onLadder = false
				self.crouch = false
				self.game.fx:sparks(self.x, (self.y or 0/0) - 14, 10, -math.cos((m.a or 0/0)), -math.sin((m.a or 0/0)), "#9fe6ff")
				self.game.fx:vfx("ring", self.x, (self.y or 0/0) - 14, {r = 20, pal = "volt", w = 4})
			end
		end
		local v = self.game.chidoriStrike and self.game.chidoriStrike(self.game, self, m)
		if v and v ~= 0 and v ~= "" then
			G.Object:assign(m, {phase = "stab", t = 0.45, victim = v, a = (if m.phase == "lunge" then m.a else (if math.sign((v.x or 0/0) - (self.x or 0/0)) >= 0 then 0 else 3.141592653589793)), seed = math.random() * 100})
		end
		if v and v ~= 0 and v ~= "" then
			self.aim = m.a
			face(nil, math.sign(math.cos((m.a or 0/0))))
		end
	end

	-- Where the lit hand is: out in front, gathering and standing; trailing low behind, running with it; thrust out along
	-- the line, lunging.
	M.Fighter.prototype.chidoriHand = function(self)
		local m = self.chidori
		local y = JS.add(self.y, self.pose.body)
		if m.phase == "stab" then
			return {x = (self.x or 0/0) + math.cos((m.a or 0/0)) * 12, y = (y or 0/0) - 14 + math.sin((m.a or 0/0)) * 12}
		end
		if m.phase == "lunge" then
			return {x = (self.x or 0/0) + math.cos((m.a or 0/0)) * 13, y = (y or 0/0) - 14 + math.sin((m.a or 0/0)) * 13}
		end
		if m.phase == "hold" and self.onGround and math.abs((self.vx or 0/0)) > 40 then
			return {x = (self.x or 0/0) - math.sign((self.vx or 0/0)) * 10, y = (y or 0/0) - 5}
		end
		return {x = (self.x or 0/0) + (self.facing or 0/0) * 8, y = (y or 0/0) - 11}
	end

	-- ---------- deflect (skill, Q) ----------
	-- Q: hand on the hilt, the katana still at the hip, and a field of force comes up round the body: any shot that reaches
	-- it turns back the way you're aiming (see main.js). No shooting, no rolling, slower on your feet. At the end of it (or
	-- Q again) the draw: one dash along the mouse with the blade out, cutting whoever's in the way, and a moment to finish.
	M.Fighter.prototype.updateDeflect = function(self, dt, c)
		local m = self.deflect
		if not (m and m ~= 0 and m ~= "") then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.onLadder and not (self.roll and self.roll ~= 0 and self.roll ~= "") and self.alive then
				self.deflect = {
						phase = "guard",
						t = 1.5,
						age = 0,
						spark = 0,
						ripples = JS.arr({length = 0}),
						a = self.aim,
						dist = 0,
						hit = JS.arr({length = 0}),
						trail = JS.arr({length = 0}),
					}
				self.game.fx:vfx("ring", self.x, (self.y or 0/0) - 14, {r = 30, pal = "mint", w = 4, sq = 1.2})
				do
				local _t1 = self:get_weapon()
					if _t1 and _t1:get_reloading() then
						self:get_weapon():cancelReload()
					end
				end
				self.hook = nil
			end
			return
		end
		m.spark = math.max(0, (m.spark or 0/0) - (dt or 0/0) * 5)
		for _, r in JS.of(m.ripples) do
			r.t = (r.t or 0/0) - (dt or 0/0) * 3.2
		end
		m.ripples = m.ripples:filter(function(_, r) return (r.t or 0/0) > 0 end)
		if m.phase == "guard" then
			m.age = JS.add(m.age, dt)
			do
			m.t = (m.t or 0/0) - (dt or 0/0)
			local _t2 = m.t
				if (_t2 or 0/0) <= 0 or c.skill and c.skill ~= 0 and c.skill ~= "" and (m.age or 0/0) > 0.25 then
					m.phase = "dash"
					m.a = self.aim
					m.dist = 0
					m.x0 = self.x
					m.y0 = (self.y or 0/0) - 14
					self.onLadder = false
					self.crouch = false
					self.game.fx:sparks(self.x, (self.y or 0/0) - 14, 12, -math.cos((m.a or 0/0)), -math.sin((m.a or 0/0)), "#7affd0")
					self.game.lights:flash(self.x, (self.y or 0/0) - 14, 90, "90, 255, 190", 0.15)
					if self.game.viewer == self then
						if self.game.kick then
							self.game.kick(self.game, -math.cos((m.a or 0/0)) * 4, -math.sin((m.a or 0/0)) * 4)
						end
					end
				end
			end
		elseif m.phase == "finish" then
			self.aim = m.a
			do
			m.t = (m.t or 0/0) - (dt or 0/0)
			local _t3 = m.t
				if (_t3 or 0/0) <= 0 then
					self.deflect = nil
				end
			end
		end
	end

	M.Fighter.prototype.deflectStep = function(self, moved, dt)
		local m = self.deflect
		m.dist = JS.add(m.dist, moved)
		m.trail:unshift({x = self.x, y = (self.y or 0/0) - 14})
		JS.setLength(m.trail, math.min((JS.len(m.trail) or 0/0), 40))
		if self.game.deflectCut then
			self.game.deflectCut(self.game, self, m, 70)
		end
		-- the end of its reach, or a wall: stopped dead, the blade out, the cut left hanging in the air behind
		if (m.dist or 0/0) >= 260 or (moved or 0/0) < 720 * (dt or 0/0) * 0.3 then
			self.vx = (self.vx or 0/0) * 0.15
			self.vy = math.min(0, (self.vy or 0/0) * 0.15)
			self.skillCD = 14
			if self.game.deflectEnd then
				self.game.deflectEnd(self.game, self, m)
			end
			self.deflect = JS.assign({}, m, {phase = "finish", t = 0.24})
		end
	end

	-- The katana itself - the real one, as it's carried in hand - at (x, y) along ang as seen facing right.
	-- In its scabbard: the hilt showing, black lacquer over the blade with a bright line along it and a cap at the end.
	-- (pull: the katana drawn that far out of the scabbard - the hilt forward of where it was, the scabbard where it was)
	M.Fighter.prototype.drawKatanaAt = function(self, ctx, x, y, ang, sheathed, pull, blade)
		if pull == nil then
			pull = 0
		end
		if blade == nil then
			blade = true
		end
		local k
		do
			if self._kata == nil then
				self._kata = M_combat_melee.MeleeWeapon.new(M_combat_melee.MELEE.katana)
			end
			local _t1 = self._kata
			k = _t1
		end
		local a = (if (self.facing or 0/0) > 0 then ang else 3.141592653589793 - (ang or 0/0))
		local flip = (if math.cos((a or 0/0)) >= 0 then 1 else -1)
		ctx:save()
		ctx:translate(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5))
		ctx:rotate(a)
		ctx:scale(1, flip)
		if not blade then
		elseif pull and pull ~= 0 and pull == pull then
			ctx:save()
			ctx:translate(-math.floor((pull or 0/0) + 0.5), 0)
			k:draw(ctx)
			ctx:restore()
		else
			k:draw(ctx)
		end
		if sheathed and sheathed ~= 0 and sheathed ~= "" then
			ctx.fillStyle = "#0b0e12"
			ctx:fillRect(5, -3.5, 25, 6)
			ctx.fillStyle = "#1c232c"
			ctx:fillRect(5, -3, 25, 5)
			ctx.fillStyle = "#46586c"
			ctx:fillRect(6, -2.5, 23, 1)
			ctx.fillStyle = "#c9a83a"
			ctx:fillRect(5, -3, 2, 5)
			ctx:fillRect(28, -3, 2, 5)
			ctx.fillStyle = "#7a2a3a"
			ctx:fillRect(9, -3, 3, 5)
		end
		ctx:restore()
	end

	-- A grenade out of the hand, thrown along the aim.
	M.Fighter.prototype.throwNade = function(self)
		if (self.grenades or 0/0) <= 0 or (self.grenadeCD or 0/0) > 0 then
			return
		end
		self.grenades = (self.grenades or 0/0) - 1
		self.grenadeCD = 0.6
		self.throwT = 0
		local s = self:get_shoulder()
		self.game:throwGrenade(self, s.x, (s.y or 0/0) - 4, math.cos((self.aim or 0/0)) * 290 + (self.vx or 0/0) * 0.4, math.sin((self.aim or 0/0)) * 290 - 110, self.nade)
	end

	-- A hit goes out: leave its effect - a crescent for a
	-- slash, a long streak for a thrust, a little burst for a punch.
	M.Fighter.prototype.strike = function(self, m)
		local a = self.aim
		local time = (m.def.time or 0/0) * (if m.move == "slash" then 1 else 0.85)
		self.slashes:push({
				kind = m.move,
				a = a,
				dir = (m.side or 0/0) * (self.facing or 0/0),
				arc = JS.get(m, "arc", "get_arc"),
				r = (JS.get(m, "reach", "get_reach") or 0/0) + 5,
				t = 0,
				grow = time * 0.22,
				life = (if m.move == "slash" then time * 0.22 + 0.21 else (if m.move == "thrust" then 0.18 else 0.16)),
				path = (if m.move == "jab" then self:punchPath(self.x, self.y, m, true) else nil),
				hook = m.move == "jab" and m.step == 2,
			})
		if m.move == "jab" then
			do
				local _t1 = JS.S.at(self.slashes, -1)
				_t1.life = time * 0.22 + 0.15
			end
		end
	end

	-- A punch, in world space (or relative to the aim origin): the guard it starts
	-- from, where it's cocked back to, the bend it travels round and where it lands.
	-- Jab and cross go almost straight; the hook swings wide round the side.
	M.Fighter.prototype.punchPath = function(self, x, y, m, local_)
		if local_ == nil then
			local_ = false
		end
		local g = self:bodyPoint(x, y, M.FIST_GUARD[m.hand])
		local ox = x
		local oy = (y or 0/0) - 9
		local dx = math.cos((self.aim or 0/0))
		local dy = math.sin((self.aim or 0/0))
		-- a straight punch bows out a touch to its hand's side; the hook comes
		-- over the top, swung round from above
		local hook = m.step == 2
		local side = (if hook then -(self.facing or 0/0) else (if m.hand == "R" then 1 else -1) * (self.facing or 0/0))
		local px = -dy * side
		local py = dx * side
		local reach = (if hook then 17 else (if m.step == 1 then 20 else 18))
		local e = {x = (ox or 0/0) + dx * reach, y = oy + dy * reach}
		local b = (if hook then {x = (g.x or 0/0) - dx * 4 + px * 5, y = (g.y or 0/0) - dy * 4 + py * 5} else {x = (g.x or 0/0) - dx * 4, y = (g.y or 0/0) - dy * 4})
		local bend = (if hook then 10 else 2)
		local c = {x = ((b.x or 0/0) + (e.x or 0/0) or 0/0) / 2 + px * bend, y = ((b.y or 0/0) + (e.y or 0/0) or 0/0) / 2 + py * bend}
		if not local_ then
			return {g = g, b = b, c = c, e = e}
		end
		local rel = function(_, p) return {x = (p.x or 0/0) - (ox or 0/0), y = (p.y or 0/0) - oy} end
		return {g = rel(nil, g), b = rel(nil, b), c = rel(nil, c), e = rel(nil, e)}
	end

	-- Where a fist is now: in its guard, or partway through a punch (cock back,
	-- whip round the curve into the hit, hold a beat, then back to the guard).
	-- The other hand tucks in to cover while one punches.
	M.Fighter.prototype.fistPoint = function(self, x, y, hand)
		local m = self.melee
		local g = self:bodyPoint(x, y, M.FIST_GUARD[hand])
		if (m.t or 0/0) < 0 then
			return g
		end
		local dx = math.cos((self.aim or 0/0))
		local dy = math.sin((self.aim or 0/0))
		if hand ~= m.hand then
			return {x = (g.x or 0/0) - dx, y = (g.y or 0/0) - dy + 1}
		end
		local b, c, e
		do
			local _t1 = self:punchPath(x, y, m)
			b = _t1.b
			c = _t1.c
			e = _t1.e
		end
		local t = m.t
		if (t or 0/0) < 0.28 then
			return M.lerpPt(nil, g, b, M.smooth(nil, (t or 0/0) / 0.28))
		end
		if (t or 0/0) < 0.5 then
			local k = (((t or 0/0) - 0.28) / 0.21999999999999997) ^ 0.7
			local j = 1 - k
			return {x = j * j * (b.x or 0/0) + 2 * j * k * (c.x or 0/0) + k * k * (e.x or 0/0), y = j * j * (b.y or 0/0) + 2 * j * k * (c.y or 0/0) + k * k * (e.y or 0/0)}
		end
		return M.lerpPt(nil, e, g, M.smooth(nil, math.max(0, ((t or 0/0) - 0.5 - 0.1) / 0.4)))
	end

	-- Same as the main game: pellets fan out evenly, single shots wobble by the gun's spread.
	M.Fighter.prototype.shoot = function(self, g)
		local w = self:get_weapon()
		local d = w.def
		local m = self:gunPoint(g, w:get_muzzle())
		local pellets = (if d.pellets ~= nil then d.pellets else 1)
		local dir = self:shotDir(g, m)
		local rnd = (if self.shotSeed and self.shotSeed ~= 0 and self.shotSeed ~= "" then M.seeded(nil, self.shotSeed) else G.Math.random)
		local kickK = self:get_stanceKick()
		local far
		do
			local _t1 = M.FAR_HIT[d.cls]
			far = (if _t1 ~= nil then _t1 else 0.6)
		end
		local weak = (if self.barrier then 0.75 else 1)
		for i = 0, (pellets or 0/0) - 1e-9 do
			-- (a shotgun's fan: only half as much of it, it's a fan whatever you're doing)
			local spread = (if (pellets or 0/0) > 1 then (i / ((pellets or 0/0) - 1) * 2 - 1 + ((rnd(nil) or 0/0) - 0.5) * 0.4) * (w:get_spread() or 0/0) * (1 + ((kickK or 0/0) - 1) * 0.5) else ((rnd(nil) or 0/0) * 2 - 1) * (w:get_spread() or 0/0) * (kickK or 0/0))
			local speed = (d.bulletSpeed or 0/0) * (if (pellets or 0/0) > 1 then 0.85 + (rnd(nil) or 0/0) * 0.3 else 1)
			self.game:fireBullet(self, m.x, m.y, (dir or 0/0) + spread, speed, (w:get_damage() or 0/0) * 0.36 * (M.gunMul(nil, d) or 0/0) * ((if self.game.gunDamage ~= nil then self.game.gunDamage else 1) or 0/0) * weak, (if d.range ~= nil then d.range else 520), (if d.pierce ~= nil then d.pierce else 0), far)
		end
		if not (d.action and d.action ~= 0 and d.action ~= "") and not (d.keepsShells and d.keepsShells ~= 0 and d.keepsShells ~= "") then
			self:ejectShell(g)
		end
		self.lastFireT = 0
		-- a shove from the heavy ones, mostly felt in the air
		local kick = math.min(110, (w:get_damage() or 0/0) * 0.36 * (M.gunMul(nil, d) or 0/0) * (pellets or 0/0) * 0.7) * (if self.onGround then 0.25 else 0.8) * (if self.lockOn then 0.65 else 1)
		self.vx = (self.vx or 0/0) - math.cos((g.a or 0/0)) * kick
		if not self.onGround then
			self.vy = (self.vy or 0/0) - math.sin((g.a or 0/0)) * kick * 0.4
		end
		self.game:muzzle(m.x, m.y, g.a, w, self)
	end

	M.Fighter.prototype.ejectShell = function(self, g)
		local w = self:get_weapon()
		local p = self:gunPoint(g, w.art.points.port)
		local dir = self:gunDir(g, (-0.35) - math.random() * 0.3, -1)
		self.game.fx:casing(p, dir, w.art.shell)
	end

	M.Fighter.prototype.reloadEvent = function(self, name)
		local w = self:get_weapon()
		local g = self:gunPose()
		if name == "eject" then
			self:ejectShell(g)
		elseif name == "dump" then
			local p = self:gunPoint(g, self:breakPoint(w.art.points.breech))
			local n = math.min(8, ((if w.spentIn ~= nil then w.spentIn else 0) or 0/0))
			for i = 0, n - 1e-9 do
				self.game.fx:casing(p, (if w.art.revolver and w.art.revolver ~= 0 and w.art.revolver ~= "" then self:gunDir(g, (-0.3) + math.random() * 0.3, 0.6) else self:gunDir(g, -1, (-0.8) - math.random() * 0.4)), w.art.shell, 0.6)
			end
			w.spentIn = 0
		elseif name == "load" or name == "loadAll" then
			w.recoil = 0.8
		elseif name == "close" then
			w.recoil = 1.5
			w.climb = 0.12
		elseif name == "shellIn" or name == "action" then
			w.recoil = 1
		elseif name == "magOut" then
			local p = self:gunPoint(g, w.art.points.magwell)
			local img = w:get_magImg()
			if img and img ~= 0 and img ~= "" then
				self.game.fx:dropMag((if img.img ~= nil then img.img else img), p.x, (p.y or 0/0) + 2, self.facing)
			end
		elseif name == "magIn" then
			w.recoil = 1.5
		elseif name == "rack" then
			w.recoil = 2
			w.climb = -0.15
		end
	end

	-- Where the loading hand is during a reload, what it holds - as the main game.
	M.Fighter.prototype.reloadHand = function(self, g)
		local w = self:get_weapon()
		local d = w.def
		local t = w.reload
		local pts = w.art.points
		local hp = self:get_handlePoint()
		local port = (if d.loadFrom == "top" then {x = pts.port.x, y = (pts.port.y or 0/0) + 1} else pts.magwell)
		local points = {rest = self:gunPoint(g, (if d.loadFrom == "top" then pts.grip else pts.support)), well = self:gunPoint(g, (if d.loadFrom == "top" then {x = port.x, y = (port.y or 0/0) - 5} else {x = port.x, y = (port.y or 0/0) + 3})), wellUp = self:gunPoint(g, port), belt = self:bodyPoint(self.x, self.y, M.BELT), handle = self:gunPoint(g, hp), handleBack = self:gunPoint(g, {x = (hp.x or 0/0) - 3, y = hp.y})}
		if pts.breech and pts.breech ~= 0 and pts.breech ~= "" then
			local h = w.art.hinge
			points.breech = self:gunPoint(g, self:breakPoint(pts.breech))
			points.barrel = self:gunPoint(g, self:breakPoint({x = (h.x or 0/0) + 5, y = (h.y or 0/0) - 2}))
		end
		local shells = d.reload == "shells"
		local steps = d.reload == "steps"
		local path = (if steps then d.handPath else (if shells then (if w.cycle == 0 then M.FIRST_SHELL_PATH else M.SHELL_PATH) else (if d.noRack and d.noRack ~= 0 and d.noRack ~= "" then M.NO_RACK_PATH else M.RELOAD_PATH)))
		local i = 0
		while i < (JS.len(path) or 0/0) - 2 and (t or 0/0) > (path[i + 1][0] or 0/0) do
			i = i + 1
		end
		local t0, k0
		do
			local _t1 = JS.iterable(path[i])
			t0 = _t1[0]
			k0 = _t1[1]
		end
		local t1, k1
		do
			local _t2 = JS.iterable(path[i + 1])
			t1 = _t2[0]
			k1 = _t2[1]
		end
		local k = M.smooth(nil, math.min(1, math.max(0, ((t or 0/0) - (t0 or 0/0)) / ((t1 or 0/0) - (t0 or 0/0)))))
		local a = (if points[k0] ~= nil then points[k0] else points.rest)
		local b = (if points[k1] ~= nil then points[k1] else points.rest)
		local holding = nil
		if steps then
			do
				local _t4 = M.HELD
				local _t3 = d.holding:find(function(_, _p1)
					local from, to = _p1[0], _p1[1]
					return (t or 0/0) > (from or 0/0) and (t or 0/0) < (to or 0/0)
				end)
				local _t5 = _t4[_t3 and _t3[2]]
				holding = (if _t5 ~= nil then _t5 else nil)
			end
		elseif shells then
			holding = (if (t or 0/0) > 0.36 and (t or 0/0) < 0.82 then (if d.cls == "shotgun" then M.HELD.shell else M.HELD.round).img else nil)
		else
			holding = (if (t or 0/0) > 0.38 and (t or 0/0) < 0.58 then w:get_magImg() else nil)
		end
		if holding and holding ~= 0 and holding ~= "" and not JS.instanceof(holding, G.HTMLCanvasElement) then
			holding = holding.img
		end
		local under = not not (holding and holding ~= 0 and holding ~= "") and (k1 == "wellUp" or k1 == "breech") and (k or 0/0) > 0.45
		local pose = M.reloadPose(nil, k0, k1, k)
		if d.loadFrom == "top" and pose == "support" then
			pose = "trigger"
		end
		return {x = (a.x or 0/0) + ((b.x or 0/0) - (a.x or 0/0)) * (k or 0/0), y = (a.y or 0/0) + ((b.y or 0/0) - (a.y or 0/0)) * (k or 0/0), holding = holding, under = under, pose = pose, trigger = d.loadFrom == "top"}
	end

	-- ---------- movement against the level ----------
	M.Fighter.prototype.hits = function(self, l, t, r, b)
		local L = self.game.level
		for cy = math.floor((t or 0/0) / 16), math.floor(((b or 0/0) - 0.01) / 16) do
			for cx = math.floor((l or 0/0) / 16), math.floor(((r or 0/0) - 0.01) / 16) do
				local v = L:get(cx, cy)
				if v == 1 then
					return {l = cx * 16, t = cy * 16, r = cx * 16 + 16, b = cy * 16 + 16}
				end
				if v == 5 and (t or 0/0) < cy * 16 + 6 then
					return {l = cx * 16, t = cy * 16, r = cx * 16 + 16, b = cy * 16 + 6}
				end
			end
		end
		for _, p in JS.of(self.game.props) do
			if p.solid and p.solid ~= 0 and p.solid ~= "" and (l or 0/0) < (JS.get(p, "box", "get_box").r or 0/0) and (r or 0/0) > (JS.get(p, "box", "get_box").l or 0/0) and (t or 0/0) < (JS.get(p, "box", "get_box").b or 0/0) and (b or 0/0) > (JS.get(p, "box", "get_box").t or 0/0) then
				return JS.get(p, "box", "get_box")
			end
		end
		return nil
	end

	M.Fighter.prototype.room = function(self, h) return not JS.truthy(self:hits((self.x or 0/0) - 5, (self.y or 0/0) - (h or 0/0), (self.x or 0/0) + 5, self.y)) end

	M.Fighter.prototype.move = function(self, dt)
		self:unstick()
		local n = math.max(1, math.ceil(math.max(math.abs((self.vx or 0/0)), math.abs((self.vy or 0/0))) * (dt or 0/0) / 6))
		for i = 0, n - 1e-9 do
			self:moveStep((dt or 0/0) / n)
		end
	end

	-- Caught inside something (a crate thrown onto it, standing up under a ceiling): out to the nearest place the
	-- body fits - on this side of the wall, never out through it, unless it's in so deep there's no other way.
	M.Fighter.prototype.unstick = function(self)
		local h = self:get_h()
		local fits = function(_, x, y) return not JS.truthy(self:hits((x or 0/0) - 5, (y or 0/0) - (h or 0/0), (x or 0/0) + 5, y)) end
		if fits(nil, self.x, self.y) then
			return
		end
		local deep = not not JS.truthy(self:hits((self.x or 0/0) - 5, (self.y or 0/0) - 1, (self.x or 0/0) + 5, self.y))
		local any = nil
		for r = 2, 40, 2 do
			for _, _v in JS.nextItem, M.UNSTICK, -1 do
				local ux, uy = _v[0], _v[1]
				local x = (self.x or 0/0) + (ux or 0/0) * r
				local y = (self.y or 0/0) + (uy or 0/0) * r
				if not fits(nil, x, y) then
					continue
				end
				if JS.truthy(self.game:los(self.x, (self.y or 0/0) - 1, x, (y or 0/0) - 1)) then
					self.x = x
					self.y = y
					return
				end
				if any == nil then
					any = {x = x, y = y}
				end
			end
		end
		if any and deep then
			self.x = any.x
			self.y = any.y
		end
	end

	M.Fighter.prototype.moveStep = function(self, dt)
		local dx = (self.vx or 0/0) * (dt or 0/0)
		if dx and dx ~= 0 and dx == dx then
			local nx = (self.x or 0/0) + dx
			local b = self:get_box()
			local hit = self:hits((nx or 0/0) - 5, b.t, (nx or 0/0) + 5, (b.b or 0/0) - 0.5)
			if hit and hit ~= 0 and hit ~= "" then
				-- a step of a few pixels (a curb, a lip) is walked up, not a wall
				local step = ((self.onGround or self.onLadder) and ((b.b or 0/0) - (hit.t or 0/0) <= (if self.onLadder then 8 else 5))) and (not JS.truthy(self:hits((nx or 0/0) - 5, (hit.t or 0/0) - (self:get_h() or 0/0), (nx or 0/0) + 5, hit.t)))
				if step then
					self.x = nx
					self.y = hit.t
				else
					self.x = (if dx > 0 then (hit.l or 0/0) - 5 - 0.01 else ((hit.r or 0/0) + 5 or 0/0) + 0.01)
					self.vx = 0
				end
			else
				self.x = nx
			end
		end
		local dy = (self.vy or 0/0) * (dt or 0/0)
		local oldB = self.y
		self.onGround = false
		if dy and dy ~= 0 and dy == dy then
			local ny = (self.y or 0/0) + dy
			local h = self:get_h()
			local hit = self:hits((self.x or 0/0) - 5, (ny or 0/0) - (h or 0/0), (self.x or 0/0) + 5, ny)
			if hit and hit ~= 0 and hit ~= "" then
				if dy > 0 then
					self.y = hit.t
					self.onGround = true
				else
					self.y = ((hit.b or 0/0) + (h or 0/0) or 0/0) + 0.01
				end
				self.vy = 0
			else
				self.y = ny
				if dy > 0 and (self.dropT or 0/0) <= 0 and not self.onLadder then
					local top = self:platTop(oldB, ny)
					if top ~= nil then
						self.y = top
						self.vy = 0
						self.onGround = true
					end
				end
			end
		else
			self.onGround = not not JS.truthy(self:hits((self.x or 0/0) - 5, self.y, (self.x or 0/0) + 5, (self.y or 0/0) + 1)) or (self.dropT or 0/0) <= 0 and not self.onLadder and self:platTop((self.y or 0/0) - 0.5, (self.y or 0/0) + 1) ~= nil
		end
		if (self.y or 0/0) - (self:get_h() or 0/0) < 0 then
			self.y = self:get_h()
			self.vy = math.max(0, (self.vy or 0/0))
		end
		if self.onLadder then
			self.onGround = false
		end
	end

	M.Fighter.prototype.platTop = function(self, y0, y1)
		local L = self.game.level
		for cy = math.floor((y0 or 0/0) / 16), math.floor((y1 or 0/0) / 16) do
			local top = cy * 16
			if top < (y0 or 0/0) - 0.5 or top > (y1 or 0/0) then
				continue
			end
			for _, cx in JS.nextItem, JS.arr({[0] = math.floor(((self.x or 0/0) - 5 + 1) / 16), (math.floor((((self.x or 0/0) + 5 or 0/0) - 1) / 16)), length = 2}), -1 do
				local v = L:get(cx, cy)
				if v == 2 or v == 3 and L:get(cx, cy - 1) ~= 3 then
					return top
				end
			end
		end
		return nil
	end

	M.Fighter.prototype.standingOnPlat = function(self)
		local L = self.game.level
		local v = L:get(math.floor((self.x or 0/0) / 16), math.floor(((self.y or 0/0) + 1 or 0/0) / 16))
		return v == 2 or v == 3
	end

	M.Fighter.prototype.overLadder = function(self)
		local L = self.game.level
		local cx = math.floor((self.x or 0/0) / 16)
		for _, y in JS.nextItem, JS.arr({[0] = (self.y or 0/0) - 2, (self.y or 0/0) - 12, length = 2}), -1 do
			if L:get(cx, math.floor((y or 0/0) / 16)) == 3 then
				return {x = (cx + 0.5) * 16}
			end
		end
		if self:ladderBelow() then
			return {x = (cx + 0.5) * 16}
		end
		return nil
	end

	-- ladder at the body (to climb up), not only under the feet
	M.Fighter.prototype.ladderAt = function(self)
		local L = self.game.level
		local cx = math.floor((self.x or 0/0) / 16)
		return (JS.arr({[0] = (self.y or 0/0) - 2, (self.y or 0/0) - 12, length = 2})):some(function(_, y) return L:get(cx, math.floor((y or 0/0) / 16)) == 3 end)
	end

	M.Fighter.prototype.ladderBelow = function(self) return self.game.level:get(math.floor((self.x or 0/0) / 16), math.floor(((self.y or 0/0) + 2 or 0/0) / 16)) == 3 end

	-- ---------- being hit ----------
	-- true: true damage (judgement cut's - it's space itself that's cut): nothing's out of its reach - not a roll, the
	-- other place, wraith form, the phantom, the shadows - and no blue shield takes any of it.
	M.Fighter.prototype.hurt = function(self, dmg, from, kx, ky, head, pierce)
		if head == nil then
			head = false
		end
		if pierce == nil then
			pierce = false
		end
		if not self.alive or self.vanish and self.vanish ~= 0 and self.vanish ~= "" then
			return false
		end
		-- what it is, to the wheel (adapt.js): adapted to it, nothing - not even true damage gets past that
		local harm = M_arena_adapt.harmFrom(nil, self)
		self.hitRef = nil
		self.hitSrc = nil
		if harm and self:adaptedTo(harm.key) then
			if self.game.onAdapted then
				self.game.onAdapted(self.game, self, harm.key)
			end
			return false
		end
		if not pierce and JS.truthy(self:get_untouchable()) then
			return false
		end
		if harm then
			self.lastHarm = JS.assign({}, harm, {at = self.game.time})
		end
		do
		local _t1 = from and from.owner
		local _t2 = (if _t1 ~= nil then _t1 else from)
			if JS.truthy(_t2 and _t2.noDmg) then
				self.flash = 0.04
				return true
			end
		end
		local d = (dmg or 0/0) * (if head then 1.15 else 1) * (if (self.hackedT or 0/0) > 0 then 1.2 else 1)
		-- whoever hit them with a clone's charge on: it counts for more, the once (a shotgun's pellets all count as the one)
		local hitter = from and from.powered
		local charged = false
		if hitter and hitter ~= 0 and hitter ~= "" then
			if (hitter.hit or 0/0) < 0 then
				hitter.hit = 0.08
			end
			d = d * 1.8
			charged = true
		end
		-- the shield takes it first, what's left of it - a melee blow counts double on it, a blast half as much again
		-- (a blue shield: what it stops is something done to whoever hit it - and adapted to it, it stops nothing of theirs)
		local atk
		do
			local _t4
			if JS.truthy(from and from.isDecoy) then
				_t4 = from.owner
			else
				local _t3 = from and from.owner
				_t4 = (if _t3 ~= nil then _t3 else from)
			end
			atk = _t4
		end
		local b = (if pierce or JS.truthy(atk and atk.adaptedTo and atk.adaptedTo(atk, "skill:shield")) then nil else self.barrier)
		if b then
			if atk and atk.noteHarm then
				atk.noteHarm(atk, "skill:shield", "shield")
			end
		end
		if b then
			local worth = (if self.blast and self.blast ~= 0 and self.blast ~= "" then 1.5 else (if self.hitHow and self.hitHow ~= 0 and self.hitHow ~= "" then 2 else 1))
			b.hit = 1
			b.hp = (b.hp or 0/0) - d * worth
			if self.game.onShieldHit then
				self.game.onShieldHit(self.game, self, d)
			end
			if (b.hp or 0/0) > 0 then
				self.vx = (self.vx or 0/0) + (kx or 0/0) * 0.2
				self.vy = (self.vy or 0/0) + (ky or 0/0) * 0.2
				self.hitBy = (if JS.truthy(from and from.isDecoy) then from.owner else from)
				return true
			end
			self:breakBarrier(true)
			return true
		end
		self.hp = (self.hp or 0/0) - d
		self.flash = 0.06
		self.hurtT = 0
		self.hitBy = (if JS.truthy(from and from.isDecoy) then from.owner else from)
		self.vx = (self.vx or 0/0) + (kx or 0/0) * (if self.dummy and self.dummy ~= 0 and self.dummy ~= "" then 0.25 else 1)
		self.vy = (self.vy or 0/0) + (ky or 0/0) * (if self.dummy and self.dummy ~= 0 and self.dummy ~= "" then 0.25 else 1)
		if self.onLadder and math.abs((kx or 0/0)) > 80 then
			self.onLadder = false
		end
		-- the damage number that pops up (head / blast / critical / melee / body), training's meter
		if self.game.onHurt then
			self.game.onHurt(self.game, self, d, (if charged then "crit" else (if head then "head" else (if self.blast and self.blast ~= 0 and self.blast ~= "" then "blast" else (if self.hitHow == "BACKSTAB" then "crit" else (if self.hitHow and self.hitHow ~= 0 and self.hitHow ~= "" then "melee" else "body"))))), from)
		end
		if self.vanish and self.vanish ~= 0 and self.vanish ~= "" then
			return false
		end
		if self.veil then
			self:dropDecoy()
		end
		-- hurt while cloaked: seen (a stab already going in finishes first)
		if self.cloak then
			if (self.melee.t or 0/0) >= 0 then
				self.cloak.out = true
			else
				self:uncloak()
			end
		end
		if self.immortal and self.immortal ~= 0 and self.immortal ~= "" then
			self.hp = math.max(1, (self.hp or 0/0))
		end
		if (self.hp or 0/0) <= 0 then
			self:die(from, (if head then "HEADSHOT" else nil), kx, ky)
		end
		return true
	end

	M.Fighter.prototype.die = function(self, killer, how, kx, ky)
		if not self.alive then
			return
		end
		if self.isDecoy and self.isDecoy ~= 0 and self.isDecoy ~= "" then
			self.hp = 0
			if (self.owner and self.owner.decoy) == self then
				self.owner:dropDecoy()
			else
				self.game:dropDecoy(self)
			end
			return
		end
		if self.decoy and self.decoy ~= 0 and self.decoy ~= "" then
			local d = self.decoy
			self.decoy = nil
			self.game:dropDecoy(d)
		end
		self.veil = nil
		self.bow = nil
		self.mura = nil
		self.blaze = nil
		self.gal = nil
		self.summon = nil
		self.lockOn = nil
		self.barrier = nil
		self.guardT = 0
		self.card = nil
		self.allyCard = nil
		self.powered = nil
		self.hackCast = nil
		self.hackedT = 0
		self.sande = nil
		self.batCast = nil
		self.wraith = nil
		self.chidori = nil
		if self.octo then
			self:octoEnd(true)
		end
		self.steal = nil
		self.stolen = nil
		self.phase = nil
		self.jump = nil
		self.deflect = nil
		self.fang = nil
		self.aurum = nil
		self._prevGun = nil
		self.reap = nil
		self.ea = nil
		self.xc = nil
		self.jc = nil
		self.adaptCast = nil
		self.adapted = JS.arr({length = 0})
		self.lastHarm = nil
		self.adaptPop = nil
		self.roarCast = nil
		self.fearT = 0
		self.truck = nil
		self.iceT = 0
		self.guan = nil
		self.jamT = 0
		self.alive = false
		self.hp = 0
		self.killer = killer
		self.deadT = 0
		self.onLadder = false
		self.roll = nil
		self.hook = nil
		self.lunge = nil
		if self.cloak then
			self.melee = self.cloak.saved
			self.cloak = nil
		end
		self.fade = nil
		do
			local _t2 = self.x
			local _t3 = self.y
			local _t4 = (self.vx or 0/0) * 0.6 + (kx or 0/0) * 0.4
			local _t5 = math.min(-80, (self.vy or 0/0) - 120)
			local _t1 = math.sign(((if kx and kx ~= 0 and kx ~= "" and kx == kx then kx else self.facing) or 0/0))
			self.corpse = {
				x = _t2,
				y = _t3,
				vx = _t4,
				vy = _t5,
				rot = 0,
				spin = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1) * (6 + math.random() * 4),
				down = false,
				melted = how == "MELTED",
			}
		end
		if self:get_weapon() then
			self.game.fx:thrownGun(self, self:get_weapon())
		end
		self.gun = nil
		self.slashes = JS.arr({length = 0})
		self.game:onDeath(self, killer, how)
	end

	M.Fighter.prototype.updateCorpse = function(self, dt)
		self.deadT = (self.deadT or 0/0) + (dt or 0/0)
		local c = self.corpse
		if not c or c.down then
			return
		end
		c.vy = math.min(560, ((c.vy or 0/0) + 720 * (dt or 0/0) or 0/0))
		c.vx = (c.vx or 0/0) * math.exp((-1.5) * (dt or 0/0))
		local L = self.game.level
		local H = 10
		local W = 4
		local box = function(_, x, y) return self:hits((x or 0/0) - W, (y or 0/0) - H, (x or 0/0) + W, y) end
		-- stuck in something (knocked into a wall as it died): up out of it
		do
			local k = 0
			while k < 16 and JS.truthy(box(nil, c.x, c.y)) do
				do
					c.y = (c.y or 0/0) - 1
				end
				k = k + 1
			end
		end
		local steps = math.max(1, math.ceil(math.max(math.abs((c.vx or 0/0)), math.abs((c.vy or 0/0))) * (dt or 0/0) / 3))
		do
			local i = 0
			while i < steps and not c.down do
				do
					local h = (c.vx or 0/0) * (dt or 0/0) / steps
					local v = (c.vy or 0/0) * (dt or 0/0) / steps
					if h and h ~= 0 and h == h then
						if JS.truthy(box(nil, (c.x or 0/0) + h, c.y)) then
							c.vx = (c.vx or 0/0) * (-0.3)
							c.spin = (c.spin or 0/0) * 0.5
						else
							c.x = (c.x or 0/0) + h
						end
					end
					if not (v and v ~= 0 and v == v) then
						i = i + 1
						continue
					end
					local ny = (c.y or 0/0) + v
					local hit = box(nil, c.x, ny)
					if v < 0 then
						if hit and hit ~= 0 and hit ~= "" then
							c.y = ((hit.b or 0/0) + H or 0/0) + 0.01
							c.vy = 0
						else
							c.y = ny
						end
						i = i + 1
						continue
					end
					-- falling: onto something solid, a catwalk or into the acid
					local top = (if hit and hit ~= 0 and hit ~= "" then hit.t else nil)
					if top == nil then
						for cy = math.floor((c.y or 0/0) / 16), math.floor((ny or 0/0) / 16) do
							local cell = L:get(math.floor((c.x or 0/0) / 16), cy)
							if (cell == 2 or cell == 4) and cy * 16 >= (c.y or 0/0) - 0.01 and cy * 16 <= (ny or 0/0) then
								top = cy * 16
								c.melted = c.melted or cell == 4
								break
							end
						end
					end
					if top == nil then
						c.y = ny
						i = i + 1
						continue
					end
					c.y = top
					if math.abs((c.vy or 0/0)) > 200 then
						c.vy = (c.vy or 0/0) * (-0.25)
						c.vx = (c.vx or 0/0) * 0.5
						self.game.fx:blood(c.x, (c.y or 0/0) - 3, 6, 0, -1)
					else
						c.down = true
					end
					break
				end
				i = i + 1
			end
		end
		c.rot = (c.rot or 0/0) + (c.spin or 0/0) * (dt or 0/0)
		if c.down or c.vy == 0 then
			c.spin = (c.spin or 0/0) * 0.8
		end
		if c.down then
			c.rot = (if math.cos((c.rot or 0/0)) >= 0 then 1.5707963267948966 else -1.5707963267948966)
		end
	end

	-- ---------- animation (the main game's walk / idle) ----------
	-- A kick to the body's spring: + squashes it down, - stretches it up.
	M.Fighter.prototype.bounce = function(self, v) self.sqV = JS.add(self.sqV, v) end

	M.Fighter.prototype.animate = function(self, dt)
		local pose = self.pose
		do
		local _t2 = self.fade
		if _t2 then
			self.fade.t = (self.fade.t or 0/0) + (dt or 0/0)
			local _t1 = self.fade.t
			_t2 = (_t1 or 0/0) >= (self.fade.dur or 0/0)
		end
			if _t2 then
				self.fade = nil
			end
		end
		pose.headX = 0
		self.settle = math.max(0, (self.settle or 0/0) - (dt or 0/0))
		-- the spring: overshoots and wobbles back a couple of times before it settles
		self.sqV = (self.sqV or 0/0) + ((-420) * (self.sq or 0/0) - 14 * (self.sqV or 0/0)) * (dt or 0/0)
		self.sq = math.max(-2.5, math.min(4, ((self.sq or 0/0) + (self.sqV or 0/0) * (dt or 0/0) or 0/0)))
		if self.roll and self.roll ~= 0 and self.roll ~= "" then
			pose.legL = JS.arr({[0] = 0, 0, length = 2})
			pose.legR = JS.arr({[0] = 0, 0, length = 2})
			pose.head = 0
			pose.body = 0
			return
		end
		if self.onLadder then
			local s = math.fmod(math.floor((self.climbT or 0/0) / 8), 2)
			pose.legL = JS.arr({[0] = 0, ((if s and s ~= 0 and s == s then 0 else 2)), length = 2})
			pose.legR = JS.arr({[0] = 0, ((if s and s ~= 0 and s == s then 2 else 0)), length = 2})
			pose.head = 0
			pose.body = 0
			return
		end
		if not self.onGround then
			-- in the air: knees up going up, tucked at the top, legs reaching down coming down
			local top = math.abs((self.vy or 0/0)) < 70
			pose.legL = (if top then JS.arr({[0] = -1, 3, length = 2}) else (if (self.vy or 0/0) < 0 then JS.arr({[0] = -1, 2, length = 2}) else JS.arr({[0] = -1, 1, length = 2})))
			pose.legR = (if top then JS.arr({[0] = 1, 3, length = 2}) else (if (self.vy or 0/0) < 0 then JS.arr({[0] = 1, 1, length = 2}) else JS.arr({[0] = 1, 0, length = 2})))
			pose.body = (if (self.vy or 0/0) < (-70) then -1 else 0)
			pose.head = (pose.body or 0/0) + (if (self.vy or 0/0) > 200 then -1 else 0)
			return self:springPose(pose)
		end
		local walking = math.abs((self.vx or 0/0)) > 8
		local state = (if walking then "walk" else "idle")
		if state ~= self.state then
			if state == "walk" then
				self.game.fx:step(self.x, self.y)
			else
				self.settle = 0.1
			end
			self.state = state
			self.animT = 0
			self.frame = -1
		end
		if walking then
			local speed = math.min(1.85, math.abs((self.vx or 0/0)) / M.WALK)
			local backward = (self.vx or 0/0) * (self.facing or 0/0) < (-10)
			self.animT = (self.animT or 0/0) + (if backward then -1 else 1) * (dt or 0/0) * (0.55 + 0.45 * speed)
			local n = M_entities_rig.WALK_BODY.length
			local f = math.fmod(math.fmod(math.floor((self.animT or 0/0) * 16), n) + n, n)
			if f ~= self.frame then
				self.frame = f
				if M_entities_rig.STEP_FRAMES[f] and M_entities_rig.STEP_FRAMES[f] ~= 0 and M_entities_rig.STEP_FRAMES[f] ~= "" then
					self.game.fx:step((self.x or 0/0) + (self.facing or 0/0) * 2, self.y)
					if self.sprinting then
						self.game.fx:runDust(self.x, self.y, math.sign((self.vx or 0/0)))
					end
					self:bounce((if self.sprinting then 30 else 12))
				end
			end
			do
				local _t3 = M_entities_rig.walkLegs(nil, f, 1)
				pose.legL = _t3[0]
				pose.legR = _t3[1]
			end
			pose.body = M_entities_rig.WALK_BODY[f]
			pose.head = M_entities_rig.WALK_HEAD[f]
			if math.abs((self.vx or 0/0)) > 20 and not backward then
				pose.headX = 1
			end
		else
			self.animT = (self.animT or 0/0) + (dt or 0/0)
			self.frame = (if math.fmod((self.animT or 0/0), 1.5) < 0.75 then 0 else 1)
			pose.legL = JS.arr({[0] = 0, 0, length = 2})
			pose.legR = JS.arr({[0] = 0, 0, length = 2})
			pose.body = 0
			pose.head = self.frame
		end
		if (self.settle or 0/0) > 0 then
			pose.head = 1
			pose.body = 1
		end
		if self.crouch then
			pose.body = (pose.body or 0/0) + 3
			pose.head = (pose.head or 0/0) + 5
			pose.legL = JS.arr({[0] = (pose.legL[0] or 0/0) - 1, 0, length = 2})
			pose.legR = JS.arr({[0] = (pose.legR[0] or 0/0) + 1, 0, length = 2})
		end
		self:springPose(pose)
	end

	-- The spring on top of the pose: squashed, the body sinks and the head sinks
	-- further (into the shoulders), the knees spread; stretched, the other way.
	M.Fighter.prototype.springPose = function(self, pose)
		local s = self.sq
		if (s or 0/0) > 0 then
			pose.body = (pose.body or 0/0) + math.floor((s or 0/0) * 0.55 + 0.5)
			pose.head = (pose.head or 0/0) + math.floor((s or 0/0) + 0.5)
			if (s or 0/0) > 1.6 then
				pose.legL = JS.arr({[0] = (pose.legL[0] or 0/0) - 1, pose.legL[1], length = 2})
				pose.legR = JS.arr({[0] = (pose.legR[0] or 0/0) + 1, pose.legR[1], length = 2})
			end
		else
			pose.body = (pose.body or 0/0) + math.max(-1, math.floor((s or 0/0) * 0.5 + 0.5))
			pose.head = (pose.head or 0/0) + math.max(-2, math.floor((s or 0/0) + 0.5))
		end
	end

	-- ---------- online: the others' screens ----------
	-- Between one state of the game from the host and the next, what only moves with time carried on
	-- here - the limbs and the bounce, the gun's kick and flash and the motion of a reload, a swing, a
	-- skill building up - so it moves at the screen's own rate, not twenty times a second. Nothing the
	-- host decides changes: ammo, health, what's in hand, whether a reload is done. (limbs: false - our
	-- own fighter, whose limbs come from its stand-in; see online.js)
	-- arms false: what's in hand and its skill are being run already (our own fighter, online: see stepOwn)
	M.Fighter.prototype.coast = function(self, dt, limbs, arms)
		if limbs == nil then
			limbs = true
		end
		if arms == nil then
			arms = true
		end
		local game_ = self.game
		self.game = M.quietGame(nil, game_)
		do
			local _ok1, _s1, _v1 = JS.pcall(function()
				self.hurtT = (self.hurtT or 0/0) + (dt or 0/0)
				self.lastFireT = (self.lastFireT or 0/0) + (dt or 0/0)
				if self.beamT ~= nil then
					self.beamT = JS.add(self.beamT, dt)
				end
				self.flash = (self.flash or 0/0) - (dt or 0/0)
				self.exposeT = (self.exposeT or 0/0) - (dt or 0/0)
				if limbs and (self.flipT or 0/0) >= 0 then
					self.flipT = (self.flipT or 0/0) + (dt or 0/0) / (if self.onGround then 0.12 else 0.5)
					if (self.flipT or 0/0) >= 1 or self.onLadder then
						self.flipT = -1
					end
				end
				if not self.alive then
					self.deadT = (self.deadT or 0/0) + (dt or 0/0)
					return 1
				end
				if limbs then
					self:animate(dt)
				end
				if limbs and self.onLadder then
					self.climbT = (self.climbT or 0/0) + math.abs((self.vy or 0/0)) * (dt or 0/0)
				end
				if arms and (self.hook and self.hook.state) == "on" then
					self.trail:unshift({x = self.x, y = self.y})
					JS.setLength(self.trail, math.min((JS.len(self.trail) or 0/0), 9))
				elseif arms and JS.len(self.trail) and JS.len(self.trail) ~= 0 and JS.len(self.trail) ~= "" then
					self.trail:pop()
				end
				if arms then
					if (self.throwT or 0/0) >= 0 then
						self.throwT = (self.throwT or 0/0) + (dt or 0/0) / 0.35
						if (self.throwT or 0/0) >= 1 then
							self.throwT = -1
						end
					end
					if self.slot == 1 then
						local m = self.melee
						m:update(dt)
						self.tilt = (self.tilt or 0/0) + ((JS.get(m, "raising", "get_raising") or 0/0) * (-1.1) - (self.tilt or 0/0)) * math.min(1, (dt or 0/0) * 16)
					elseif self:get_weapon() then
						local w = self:get_weapon()
						local keep = {ammo = w.ammo, reserve = w._reserve, reloading = w:get_reloading(), reload = w.reload}
						w:update(dt)
						w.ammo = keep.ammo
						w._reserve = keep.reserve
						if keep.reloading and not w:get_reloading() then
							w.reload = keep.reload
						end
						local tilt = (if not w:get_reloading() then 0 else (if w.def.reload == "shells" then (-0.4) else (if w.def.reload == "steps" then (w:get_openAngle() or 0/0) / (JS.get(w.def, "openAngle", "get_openAngle") or 0/0) * (-0.3) else math.sin(3.141592653589793 * math.min(1, (w.reload or 0/0) * 1.15)) * 0.55)))
						tilt = tilt + (w:get_raising() or 0/0) * (-1.1)
						self.tilt = (self.tilt or 0/0) + (tilt - (self.tilt or 0/0)) * math.min(1, (dt or 0/0) * 16)
					end
					for _, sl in JS.of(self.slashes) do
						sl.t = JS.add(sl.t, dt)
					end
					for _, c in JS.of(self.cuts) do
						c.t = JS.add(c.t, dt)
					end
				end
				if arms then
					for _, k in JS.nextItem, JS.arr({[0] = "bow", "mura", "gal", "summon", length = 4}), -1 do
						if self[k] and self[k] ~= 0 and self[k] ~= "" and JS.typeof(self[k].t) == "number" then
							self[k].t = JS.add(self[k].t, dt)
						end
					end
					if (self.blaze and self.blaze.phase) == "charge" then
						self.blaze.t = (self.blaze.t or 0/0) + (dt or 0/0)
					end
					if self.cloak and not self.cloak.out then
						self.cloak.t = (self.cloak.t or 0/0) - (dt or 0/0)
						self.cloak.flick = (self.cloak.flick or 0/0) - (dt or 0/0)
					end
					if self.veil then
						self.veil.t = (self.veil.t or 0/0) - (dt or 0/0)
					end
				end
				if self.roll and self.roll ~= 0 and self.roll ~= "" and limbs then
					self.roll.t = math.min(0.99, ((self.roll.t or 0/0) + (dt or 0/0) / 0.4 or 0/0))
					do
						if self.roll.trail == nil then
							self.roll.trail = JS.arr({length = 0})
						end
						local _t2 = self.roll.trail
						_t2:unshift({x = self.x, y = self.y, t = self.roll.t})
					end
					JS.setLength(self.roll.trail, math.min((JS.len(self.roll.trail) or 0/0), 10))
				end
			end)
			do
				self.game = game_
			end
			if not _ok1 then error(_s1, 0) end
			if _s1 == 1 then return _v1 end
		end
	end

	-- ---------- drawing ----------
	M.Fighter.prototype.draw = function(self, ctx)
		local prev = M.handSet
		M.handSet = self.hands or M_combat_gunart.HANDS
		do
			local _ok1, _s1, _v1 = JS.pcall(function()
				self:drawBody(ctx)
			end)
			do
				M.handSet = prev
			end
			if not _ok1 then error(_s1, 0) end
			if _s1 == 1 then return _v1 end
		end
	end

	M.Fighter.prototype.drawBody = function(self, ctx)
		if not self.alive then
			return self:drawCorpse(ctx)
		end
		if self.fade and not self.painting and not (self.fade.secret and self.game.viewer ~= self) then
			return self:drawFade(ctx)
		end
		if (self.wraith or self.phase or self.jump and self.jump ~= 0 and self.jump ~= "" or self:get_shade()) and not self.painting then
			return
		end
		if self:get_hidden() and not self.painting then
			if self:get_glimpsed() then
				return
			end
			if not self:get_seesThrough() then
				return
			end
			-- you, cloaked: a faint violet ghost of yourself, a band of it flickering sideways now and then
			local c
			do
				local _t1 = JS.iterable(self:paintSelf(0.55, (if self.veil then M.SHADOW else nil)))
				c = _t1[0]
			end
			local x = math.floor((self.x or 0/0) + 0.5)
			local y = math.floor((self.y or 0/0) + 0.5)
			local t = self.game.time
			local glitch = (if math.sin((t or 0/0) * 3.1) > 0.7 then math.floor(math.fmod((t or 0/0) * 20, 48)) else -9)
			ctx.globalAlpha = 0.26 + 0.06 * math.sin((t or 0/0) * 9)
			for r = 0, 63, 2 do
				ctx:drawImage(c, 0, r, 64, 2, x - 32 + (if math.abs(r - glitch) < 4 then 2 else 0), y - 50 + r, 64, 2)
			end
			ctx.globalAlpha = 1
			return
		end
		if JS.truthy(self.truck and self.truck.inside) then
			return
		end
		local shake = (if (self.fearT or 0/0) > 0 or self.roarCast then (if JS.truthy(math.fmod(math.floor((self.game.time or 0/0) * 28), 2)) then 1 else -1) else 0)
		local P_ = self.parts
		local white = (self.flash or 0/0) > 0
		local x = math.floor((self.x or 0/0) + 0.5) + shake
		local y = math.floor((self.y or 0/0) + 0.5)
		local pose = self.pose
		local part = function(_, k) return (if white then P_[JS.str(k) .. "W"] else P_[k]) end
		local ox = -16
		local oy = -32
		if self.roll and self.roll ~= 0 and self.roll ~= "" then
			return self:drawRoll(ctx, x, y)
		end
		if (self.flipT or 0/0) >= 0 then
			return self:drawFlip(ctx, x, y)
		end
		if self.onLadder and P_.backBody and P_.backBody ~= 0 and P_.backBody ~= "" then
			return self:drawClimbing(ctx, x, y, part)
		end
		if (JS.len(self.trail) or 0/0) > 2 and not self.painting then
			self:drawTrail(ctx)
		end
		if not self.wraith then
			self:drawSlung(ctx, x, y)
		end
		if self.octo then
			M_arena_octo.drawOctoArms(nil, ctx, self)
		end
		if self.slot == 1 and self.melee.def.fists and self.melee.def.fists ~= 0 and self.melee.def.fists ~= "" and not self.onLadder and (self:get_guardUp() or 0/0) <= 0 and not self:get_busyHands() then
			local h = self:easyHand(x, y, true)
			M.drawHand(nil, ctx, "open", math.floor((h.x or 0/0) + 0.5), math.floor((h.y or 0/0) + 0.5))
		end
		ctx:save()
		ctx:translate((if (self.facing or 0/0) < 0 then x + 1 else x), y)
		if (self.facing or 0/0) < 0 then
			ctx:scale(-1, 1)
		end
		ctx:drawImage(part(nil, "legL"), ox + (pose.legL[0] or 0/0), oy - (pose.legL[1] or 0/0))
		ctx:drawImage(part(nil, "legR"), ox + (pose.legR[0] or 0/0), oy - (pose.legR[1] or 0/0))
		ctx:drawImage(part(nil, "body"), ox, oy + (pose.body or 0/0))
		ctx:drawImage(part(nil, (if (self.blinkLeft or 0/0) > 0 then "headBlink" else "head")), ox + (pose.headX or 0/0), oy + (pose.head or 0/0))
		ctx:restore()
		if self.wraith then
			return
		end
		if self.octo then
			M_arena_octo.drawOctoGuns(nil, ctx, self, self.game.weapons)
		end
		self:drawArms(ctx)
		for _, sl in JS.of(self.slashes) do
			self:drawSlash(ctx, sl)
		end
	end

	-- The cloak glitching (after the lighting, so it glows in the dark): a violet
	-- hologram of you, there for a blink - torn into slices that jump sideways,
	-- scanlines through it, flickering, a scan bar running down it - and gone again.
	M.Fighter.prototype.drawGlimpse = function(self, ctx)
		local k = (self.cloak.flick or 0/0) / 0.2
		local t = self.game.time
		local c
		do
			local _t1 = JS.iterable(self:paintSelf(0.6))
			c = _t1[0]
		end
		local x = math.floor((self.x or 0/0) + 0.5)
		local y = math.floor((self.y or 0/0) + 0.5)
		local seed = math.floor((t or 0/0) * 30)
		local noise = function(_, r)
				local v = math.sin((r or 0/0) * 12.9898 + seed * 78.233) * 43758.5453
				return v - math.floor(v)
			end
		local on = math.fmod(math.floor((t or 0/0) * 40), 3) ~= 0
		for r = 0, 63, 2 do
			local n = noise(nil, r)
			if (n or 0/0) < 0.12 then
				continue
			end
			local off = (if (n or 0/0) > 0.82 then math.floor(((noise(nil, r + 7) or 0/0) - 0.5) * 10 + 0.5) else 0)
			local a = (if on then 0.8 else 0.4) * (0.5 + 0.5 * math.sin(3.141592653589793 * math.min(1, (1 - k) * 1.3 + 0.1))) * (if JS.truthy(math.fmod(r, 4)) then 1 else 0.5)
			ctx.globalAlpha = a
			ctx:drawImage(c, 0, r, 64, 2, x - 32 + off, y - 50 + r, 64, 2)
			-- and again added on, for the glow
			ctx.globalCompositeOperation = "lighter"
			ctx.globalAlpha = a * 0.45
			ctx:drawImage(c, 0, r, 64, 2, x - 32 + off, y - 50 + r, 64, 2)
			ctx.globalCompositeOperation = "source-over"
		end
		ctx.globalAlpha = 1
		-- the scan bar running down it
		local sy = math.floor(y - 30 + (1 - k) * 30 + 0.5)
		ctx.fillStyle = "rgba(230, 220, 255, 0.8)"
		ctx:fillRect(x - 7, sy, 15, 1)
		ctx.fillStyle = "rgba(150, 110, 255, 0.45)"
		ctx:fillRect(x - 9, sy + 1, 19, 1)
	end

	-- This fighter as it looks (no cloak), drawn on its own 64 px canvas - feet
	-- at (32, 50) - and washed over in violet by `tint` (0..1).
	M.Fighter.prototype.paintSelf = function(self, tint, rgb)
		if rgb == nil then
			rgb = "150, 110, 255"
		end
		if self.selfCanvas == nil then
			self.selfCanvas = M_engine_pixel.makeCanvas(nil, 64, 64)
		end
		local c, g
		do
			local _t1 = JS.iterable(self.selfCanvas)
			c = _t1[0]
			g = _t1[1]
		end
		g.globalCompositeOperation = "source-over"
		g:clearRect(0, 0, 64, 64)
		g:save()
		g:translate(32 - math.floor((self.x or 0/0) + 0.5), 50 - math.floor((self.y or 0/0) + 0.5))
		self.painting = true
		self:draw(g)
		self.painting = false
		g:restore()
		g.globalCompositeOperation = "source-atop"
		g.fillStyle = "rgba(" .. JS.str(rgb) .. ", " .. JS.str(tint) .. ")"
		g:fillRect(0, 0, 64, 64)
		g.globalCompositeOperation = "source-over"
		return self.selfCanvas
	end

	-- Going into the cloak, or coming out of it: the body comes apart in violet
	-- slices that jitter sideways and drop out one by one, a line of light
	-- sweeping up it, a ring opening on the floor - or all that run backwards,
	-- as it comes back together.
	M.Fighter.prototype.drawFade = function(self, ctx)
		local F = self.fade
		local k = math.min(1, (F.t or 0/0) / (F.dur or 0/0))
		local vis = (if F.out then 1 - k else k)
		local x = math.floor((self.x or 0/0) + 0.5)
		local y = math.floor((self.y or 0/0) + 0.5)
		local t = self.game.time
		local rgb = F.rgb or "150, 110, 255"
		local c
		do
			local _t1 = JS.iterable(self:paintSelf(0.25 + 0.65 * (1 - vis), rgb))
			c = _t1[0]
		end
		local noise = function(_, r)
				local v = math.sin((r or 0/0) * 12.9898 + (F.seed or 0/0) * 78.233) * 43758.5453
				return v - math.floor(v)
			end
		for r = 0, 63, 2 do
			local on = math.min(1, (vis * 1.35 - (noise(nil, r) or 0/0)) * 3)
			if on <= 0 then
				continue
			end
			local off = math.floor(math.sin((r * 1.9 + (t or 0/0) * 45 + (F.seed or 0/0) or 0/0)) * (1 - vis) * 6 + 0.5)
			ctx.globalAlpha = math.min(1, 0.3 + vis) * on
			ctx:drawImage(c, 0, r, 64, 2, x - 32 + off, y - 50 + r, 64, 2)
		end
		ctx.globalAlpha = 1
		-- the line of light: up the body going, down it coming back
		local ly = math.floor(y - 2 - 30 * (if F.out then k else 1 - k) + 0.5)
		ctx.fillStyle = "rgba(225, 210, 255, 0.55)"
		ctx:fillRect(x - 7, ly, 15, 1)
		ctx.fillStyle = "rgba(" .. JS.str(rgb) .. ", 0.35)"
		ctx:fillRect(x - 10, ly + 1, 21, 1)
		M_arena_cloakfx.drawSparkle(nil, ctx, x, y, k, t, F.seed, rgb)
	end

	-- The grapple's line, as pixels from the hand to the hook: rippling as it
	-- flies out, pulled tight (and humming) while it reels in, whipping as it
	-- comes away and springs back.
	M.Fighter.prototype.hookLine = function(self)
		local h = self.hook
		local s = self:lineFrom()
		local x0 = s.x
		local y0 = s.y
		local dx = (h.x or 0/0) - (x0 or 0/0)
		local dy = (h.y or 0/0) - (y0 or 0/0)
		local n = math.max(1, math.ceil(JS.hypot(dx, dy)))
		local px = -dy / n
		local py = dx / n
		local t = h.t
		local whip = math.max(0, 1 - (h.snap or 0/0) / 0.3)
		local pts = JS.arr({length = 0})
		for i = 0, n do
			local k = i / n
			local bell = math.sin(3.141592653589793 * k)
			local off = (if h.state == "fly" then 1.4 * bell * math.sin(k * 18 - (t or 0/0) * 50) else (if h.state == "on" then 0.45 * bell * math.sin((t or 0/0) * 90 + k * 6) else 3.2 * whip * bell * math.sin(k * 11 - (h.snap or 0/0) * 60)))
			pts:push(JS.arr({[0] = math.floor((((x0 or 0/0) + dx * k or 0/0) + px * off or 0/0) + 0.5), (math.floor((((y0 or 0/0) + dy * k or 0/0) + py * off or 0/0) + 0.5)), length = 2}))
		end
		return pts
	end

	-- The line: a white strand with a cyan edge and a dark shadow; while it's
	-- reeling in, flashes of tension race up it to the hand and speed streaks
	-- trail off the body. A claw on its end (turned the way it flies, biting
	-- into the surface once it's stuck), a flash at the hand as it's shot.
	M.Fighter.prototype.drawHook = function(self, ctx)
		local h = self.hook
		if not (h and h ~= 0 and h ~= "") or not self.alive then
			return
		end
		local pts = self:hookLine()
		local n = pts.length - 1
		ctx.fillStyle = "rgba(20, 28, 36, 0.75)"
		for _, _v in JS.nextItem, pts, -1 do
			local x, y = _v[0], _v[1]
			ctx:fillRect(x, (y or 0/0) + 1, 1, 1)
		end
		ctx.fillStyle = "rgba(90, 200, 255, 0.8)"
		for _, _v in JS.nextItem, pts, -1 do
			local x, y = _v[0], _v[1]
			ctx:fillRect((x or 0/0) + 1, y, 1, 1)
		end
		ctx.fillStyle = "#f2faff"
		for _, _v in JS.nextItem, pts, -1 do
			local x, y = _v[0], _v[1]
			ctx:fillRect(x, y, 1, 1)
		end
		if h.state == "on" then
			for p = 0, 1 do
				local k = 1 - math.fmod((h.t or 0/0) * 3.5 + p / 2, 1)
				local c = math.floor(k * n + 0.5)
				for i = -2, 2 do
					local q = pts[c + i]
					if not q then
						continue
					end
					ctx.fillStyle = (if i and i ~= 0 and i == i then "#bfefff" else "#ffffff")
					ctx:fillRect((q[0] or 0/0) - (if i and i ~= 0 and i == i then 0 else 1), (q[1] or 0/0) - (if i and i ~= 0 and i == i then 0 else 1), (if i and i ~= 0 and i == i then 1 else 3), (if i and i ~= 0 and i == i then 1 else 3))
				end
			end
			-- speed streaks off the body
			local sp = JS.hypot((self.vx or 0/0), (self.vy or 0/0))
			if sp > 160 then
				local ux = -(self.vx or 0/0) / sp
				local uy = -(self.vy or 0/0) / sp
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -5, 12, "#ffffff", length = 3}), JS.arr({[0] = 0, 18, "#bfefff", length = 3}), (JS.arr({[0] = 5, 10, "#7fd8ff", length = 3})), length = 3}), -1 do
					local side, len, col = _v[0], _v[1], _v[2]
					local sx = (self.x or 0/0) - uy * (side or 0/0) + ux * 6
					local sy = (self.y or 0/0) - 14 + ux * (side or 0/0) + uy * 6
					ctx.fillStyle = col
					for i = 0, (len or 0/0) - 1e-9 do
						if math.fmod(i + math.floor((h.t or 0/0) * 30), 5) ~= 0 then
							ctx:fillRect(math.floor(sx + ux * i + 0.5), math.floor(sy + uy * i + 0.5), 1, 1)
						end
					end
				end
			end
		end
		-- the claw: three prongs, turned the way it's going (into the surface once it's stuck)
		local a = (if h.state == "on" then math.atan2(-(h.ny or 0/0), -(h.nx or 0/0)) else math.atan2((h.dy or 0/0), (h.dx or 0/0)))
		local snapA = math.floor(a / 0.7853981633974483 + 0.5) * 0.7853981633974483
		local c = math.cos(snapA)
		local sn = math.sin(snapA)
		local put = function(_, lx, ly, col)
				ctx.fillStyle = col
				ctx:fillRect(math.floor(((h.x or 0/0) + (lx or 0/0) * c or 0/0) - (ly or 0/0) * sn + 0.5), math.floor((((h.y or 0/0) + (lx or 0/0) * sn or 0/0) + (ly or 0/0) * c or 0/0) + 0.5), 1, 1)
			end
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -2, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, 0, length = 2}), JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = 2, 0, length = 2}), JS.arr({[0] = 1, -1, length = 2}), JS.arr({[0] = 0, -2, length = 2}), JS.arr({[0] = 1, 1, length = 2}), (JS.arr({[0] = 0, 2, length = 2})), length = 9}), -1 do
			local lx, ly = _v[0], _v[1]
			put(nil, lx, ly, "#2a3440")
		end
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, 0, length = 2}), JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = 2, 0, length = 2}), JS.arr({[0] = 0, -1, length = 2}), (JS.arr({[0] = 0, 1, length = 2})), length = 6}), -1 do
			local lx, ly = _v[0], _v[1]
			put(nil, lx, ly, "#d8e4ec")
		end
		put(nil, 2, 0, "#ffffff")
		-- the shot: a ring opening at the hand
		if h.state == "fly" and (h.t or 0/0) < 0.1 then
			local s = self:lineFrom()
			local R_ = 2 + (h.t or 0/0) * 50
			ctx.fillStyle = "rgba(220, 245, 255, " .. JS.str(1 - (h.t or 0/0) / 0.1) .. ")"
			for i = 0, 11 do
				local r = i / 12 * 3.141592653589793 * 2
				ctx:fillRect(math.floor(((s.x or 0/0) + math.cos(r) * R_ or 0/0) + 0.5), math.floor(((s.y or 0/0) + math.sin(r) * R_ or 0/0) + 0.5), 1, 1)
			end
		end
	end

	-- After the lighting: a soft cyan bloom behind the grapple's spin slash.
	M.Fighter.prototype.drawSpinGlow = function(self, ctx, s)
		local a = 0.5 * math.max(0, 1 - (s.t or 0/0) / (s.life or 0/0))
		local x = self.x
		local y = (self.y or 0/0) - 12
		local R_ = 30
		local gr = ctx:createRadialGradient(x, y, 0, x, y, R_)
		gr:addColorStop(0, "rgba(180, 235, 255, " .. JS.str(a) .. ")")
		gr:addColorStop(0.6, "rgba(80, 190, 255, " .. JS.str(a * 0.5) .. ")")
		gr:addColorStop(1, "rgba(60, 150, 255, 0)")
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		ctx.fillStyle = gr
		ctx:fillRect((x or 0/0) - R_, y - R_, R_ * 2, R_ * 2)
		ctx:restore()
	end

	-- A flash-cut across each foe the spin caught (after the lighting): a white
	-- line sliced through them in an instant, cyan either side while it's fresh,
	-- a spark at each end - then thinning to a hairline and gone.
	M.Fighter.prototype.drawCuts = function(self, ctx)
		for _, c in JS.of(self.cuts) do
			local v = c.v
			local k = (c.t or 0/0) / 0.3
			local L = 34 * math.min(1, (c.t or 0/0) / 0.035)
			local fresh = (c.t or 0/0) < 0.1
			local x0 = v.x
			local y0 = (v.y or 0/0) - 15
			local dx = math.cos((c.a or 0/0))
			local dy = math.sin((c.a or 0/0))
			ctx.globalAlpha = 1 - k * k
			for i = -L / 2, L / 2 do
				local x = math.floor(((x0 or 0/0) + dx * i or 0/0) + 0.5)
				local y = math.floor(y0 + dy * i + 0.5)
				local end_ = math.abs(i) > L / 2 - 5
				if fresh and not end_ then
					ctx.fillStyle = "#5ec8f0"
					ctx:fillRect(x, y - 1, 1, 3)
				end
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(x, y, 1, (if fresh and not end_ then 2 else 1))
			end
			if fresh then
				for _, e in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
					local ex = math.floor(((x0 or 0/0) + dx * (e or 0/0) * (L / 2 + 2) or 0/0) + 0.5)
					local ey = math.floor(y0 + dy * (e or 0/0) * (L / 2 + 2) + 0.5)
					ctx.fillStyle = "#e8faff"
					ctx:fillRect(ex - 1, ey, 3, 1)
					ctx:fillRect(ex, ey - 1, 1, 3)
				end
			end
		end
		ctx.globalAlpha = 1
	end

	-- Whatever's said over someone's head goes above their name and health, one above another: where the top of a
	-- thing h high goes, this frame (main.js sets _labelUp back to 0 each frame).
	M.Fighter.prototype.labelY = function(self, h)
		local y = (self.y or 0/0) - (if self.bow then 48 else 36) - 10 - ((if self._labelUp ~= nil then self._labelUp else 0) or 0/0) - (h or 0/0)
		self._labelUp = (JS.add((if self._labelUp ~= nil then self._labelUp else 0), h) or 0/0) + 2
		return y
	end

	-- After the lighting: the newer skills' looks. What's going on with someone unseen is for themselves alone to see.
	M.Fighter.prototype.drawSkillLooks = function(self, ctx)
		if not self.alive then
			return
		end
		local t = self.game.time
		local mine = self:get_seesThrough()
		self:drawReap(ctx, t)
		self:drawAurum(ctx, t)
		self:drawEa(ctx, t)
		self:drawExcal(ctx, t)
		if JS.truthy(self.fang and self.fang.dash) then
			-- the dash: afterimages of you in gold strung out behind, fading
			local d = self.fang.dash
			local img = self:paintSelf(0.85, "255, 200, 90")[0]
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			for i = 1, 4 do
				local k = math.max(0, math.min(1, (d.t or 0/0) / (d.dur or 0/0)) - i * 0.09)
				local e = (if k < 0.5 then 2 * k * k else 1 - 2 * (1 - k) * (1 - k))
				ctx.globalAlpha = 0.5 - i * 0.1
				ctx:drawImage(img, math.floor(((d.x0 or 0/0) + ((d.x1 or 0/0) - (d.x0 or 0/0)) * e or 0/0) + 0.5) - 32, math.floor(((d.y0 or 0/0) + ((d.y1 or 0/0) - (d.y0 or 0/0)) * e or 0/0) + 0.5) - 50)
			end
			ctx:restore()
		end
		self:drawJudge(ctx, t)
		local burst = self:cardBurst()
		if (burst or 0/0) > 0 and math.abs((self.vx or 0/0)) > 40 then
			-- the blue card's burst: streaks of blue blown off you as you go
			local dir = -math.sign((self.vx or 0/0))
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			for i = 0, 5 do
				local y = math.floor((self.y or 0/0) - 4 - i * 4 - math.fmod(i * 7 + math.floor((t or 0/0) * 40), 3) + 0.5)
				local L = 6 + math.fmod(i * 13 + math.floor((t or 0/0) * 30), 9)
				ctx.globalAlpha = (burst or 0/0) * (0.4 + 0.1 * math.fmod(i, 3))
				ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#5ac8ff" else "#d8f4ff")
				ctx:fillRect(math.floor(((self.x or 0/0) + dir * (6 + math.fmod(i, 3) * 3) or 0/0) - (if dir < 0 then L else 0) + 0.5), y, L, 1)
			end
			ctx:restore()
		end
		if self.lockOn and not (self:get_hidden() and not self:get_seesThrough()) then
			local p = self:lockPod()
			local v = self.lockOn.target
			M_arena_visor.drawLockPod(nil, ctx, p.x, p.y, self.facing, p.up, self.lockOn.shots or 0, t, (if JS.truthy(v and v.alive) then math.atan2((v.y or 0/0) - 14 - (p.y or 0/0), (v.x or 0/0) - (p.x or 0/0)) else self.aim))
		end
		-- wraith form going on and off: a burst of smoke, on whoever's screen this is. And all the while, more pouring off it.
		local wr = self.wraith
		local now = G.performance:now()
		if not not wr ~= not not self._wraithWas then
			self.game.fx:wraith(self.x, self.y, 26, 10, 70)
			self.game.fx:sparks(self.x, (self.y or 0/0) - 16, 12, 0, -1, "#ff2a40")
			self.game.lights:flash(self.x, (self.y or 0/0) - 16, 100, "255, 40, 60", 0.2)
		end
		self._wraithWas = wr
		if wr then
			self._wraithSmoke = ((if self._wraithSmoke ~= nil then self._wraithSmoke else 0) or 0/0) + ((now or 0/0) - (self._wraithAt or now or 0/0)) / 1000 * 42
			self._wraithAt = now
			local n = math.min(6, math.floor((self._wraithSmoke or 0/0)))
			self._wraithSmoke = (self._wraithSmoke or 0/0) - math.floor((self._wraithSmoke or 0/0))
			if n and n ~= 0 and n == n then
				self.game.fx:wraith(self.x, self.y, n)
			end
			M_arena_skillfx.drawWraith(nil, ctx, self.x, self.y, (JS.add(self.y, self.pose.head) or 0/0) - 17, self.facing, wr.age, wr.t, t, self.vx, function(_, tint, rgb) return self:paintSelf(tint, rgb) end)
		else
			self._wraithAt = nil
		end
		if self:get_hidden() and not mine then
			return
		end
		local b = self.barrier
		if b then
			M_arena_skillfx.drawShieldBubble(nil, ctx, self.x, (self.y or 0/0) - 14, math.max(0, (b.hp or 0/0) / (b.max or 0/0)), b.hit, b.age, b.t, t)
		end
		if (self.hackedT or 0/0) > 0 then
			M_arena_skillfx.drawHacked(nil, ctx, self.x, self.y, self.hackedT, 5, t, 1, self:labelY(25))
		end
		local m = self.card
		local pin
		do
			local _t1 = (m and m.pick) or (m and m.fly)
			pin = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then self.game.cardPin and self.game.cardPin(self.game, self) else _t1)
		end
		-- (how far the card's ring will reach: faint, round you, while it's being picked - gone once it's used)
		if m and (m.pick or m.fly and m.fly ~= 0 and m.fly ~= "") and (mine or not JS.truthy(self.game:foes((if self.game.viewer ~= nil then self.game.viewer else self), self))) then
			M_arena_skillfx.drawCardRange(nil, ctx, self.x, (self.y or 0/0) - 14, 170, (if m.pick then (if m.pick.hover ~= nil then m.pick.hover else "joker") else m.kind), t)
		end
		if m and m.pick then
			M_arena_skillfx.drawCardFan(nil, ctx, (if pin and pin ~= 0 and pin ~= "" then pin.x else (self.x or 0/0) + (m.pick.x or 0/0)), (if pin and pin ~= 0 and pin ~= "" then pin.y else (self.y or 0/0) + (m.pick.y or 0/0)), m.pick.t, m.pick.hover, t, mine, m.joker)
		elseif JS.truthy(m and m.fly) then
			M_arena_skillfx.drawCardFly(nil, ctx, (if pin and pin ~= 0 and pin ~= "" then pin.x else JS.add(self.x, m.fly.x)), (if pin and pin ~= 0 and pin ~= "" then pin.y else JS.add(self.y, m.fly.y)), m.kind, self.x, (self:labelY(34) or 0/0) + 21, (m.fly.t or 0/0) / 0.24, t, m.seed, (if m.slot ~= nil then m.slot else m.kind), m.joker)
		elseif m then
			if m.on then
				M_arena_skillfx.drawCardAura(nil, ctx, self.x, self.y, m.kind, t, 1, self.vx, self.facing)
			end
			if not (m.on and m.kind == "purple" and not mine) then
				local flipEnd = 0.85
				local full = not m.on or (m.t or 0/0) < flipEnd + 1.3
				local h = (if full then (if m.kind and m.kind ~= 0 and m.kind ~= "" then 34 else 26) else 16)
				M_arena_skillfx.drawCard(nil, ctx, self.x, (self:labelY(h) or 0/0) + h, m.kind, m.t, 0.5, flipEnd, t, (if m.on then (m.left or 0/0) / (m.total or 0/0) else 1))
			end
		end
		local al = self.allyCard
		if al and al ~= 0 and al ~= "" then
			M_arena_skillfx.drawCardAura(nil, ctx, self.x, self.y, al.kind, t, 2, self.vx, self.facing)
			if not (al.kind == "purple" and not mine) then
				M_arena_skillfx.drawCard(nil, ctx, self.x, (self:labelY(16) or 0/0) + 16, al.kind, 99, 0, 0.01, t, (al.left or 0/0) / (al.total or 0/0))
			end
		end
		if (self.guardT or 0/0) > 0 then
			M_arena_skillfx.drawGuard(nil, ctx, self.x, self.y, self.guardT, t)
		end
		if self.batCast then
			M_arena_skillfx.drawBatCast(nil, ctx, self.x, (self.y or 0/0) - 16, math.min(1, (self.batCast.t or 0/0) / 0.35), t)
		end
		-- (the claws' red eyes: only with the arms there to see - not gone into a rift's light, the other place, the shadows,
		-- smoke, or unseen)
		if self.octo and not (self.wraith or self.phase or self.jump and self.jump ~= 0 and self.jump ~= "" or self:get_shade() or self:get_hidden()) then
			M_arena_octo.drawOctoGlow(nil, ctx, self, t)
		end
		if self.phase then
			M_arena_rift.drawPhased(nil, ctx, self:paintSelf(0.85, "150, 90, 255")[0], self.x, self.y, t, mine)
		end
		if JS.truthy(self.steal and self.steal.target) then
			local v = self.steal.target
			M_arena_skillfx.drawStealTether(nil, ctx, (self.x or 0/0) + (self.facing or 0/0) * 6, (JS.add(self.y, self.pose.body) or 0/0) - 17, v.x, (v.y or 0/0) - 14, math.min(1, (self.steal.t or 0/0) / 0.9), t, self.steal.seed or 0, v:labelY(8))
		end
		if self.stolen then
			M_arena_skillfx.drawStolen(nil, ctx, self.x, (if (self.stolen.t or 0/0) < 1.8 then self:labelY(10) else 0), (if self.stolen.name ~= nil then self.stolen.name else JS.S.toUpperCase(self.stolen.skill)), self.stolen.color, self.stolen.t, t, (JS.add(self.y, self.pose.head) or 0/0) - 22)
		end
		local ch = self.chidori
		if ch and ch ~= 0 and ch ~= "" then
			local h = self:chidoriHand()
			local tr
			do
				if self._zapTrail == nil then
					self._zapTrail = JS.arr({length = 0})
				end
				local _t1 = self._zapTrail
				tr = _t1
			end
			local now = G.performance:now()
			tr:unshift({x = h.x, y = h.y})
			JS.setLength(tr, math.min((JS.len(tr) or 0/0), 12))
			-- sparks thrown up off the floor as it's dragged along it
			if ch.phase == "hold" and self.onGround and math.abs((self.vx or 0/0)) > 40 and (now or 0/0) - (self._zapSpark or 0) > 45 then
				self._zapSpark = now
				self.game.fx:sparks(h.x, (self.y or 0/0) - 1, 2, -math.sign((self.vx or 0/0)), -0.6, "#9fe6ff")
			end
			if ch.phase == "stab" then
				local k = 1 - math.max(0, (ch.t or 0/0)) / 0.45
				local v = ch.victim
				if JS.truthy(v and v.alive) and not JS.truthy(JS.get(v, "hidden", "get_hidden")) then
					M_arena_skillfx.drawShocked(nil, ctx, v.x, v.y, t, k, function(_, tint, rgb) return v:paintSelf(tint, rgb) end)
				end
				M_arena_skillfx.drawChidoriStab(nil, ctx, h.x, h.y, ch.a, k, t, (if ch.seed ~= nil then ch.seed else 0))
			end
			-- (in them, it's all gone into the spear: only a small hot knot left at the wrist)
			M_arena_skillfx.drawChidori(nil, ctx, h.x, h.y, (if ch.phase == "charge" then math.min(1, (ch.t or 0/0) / 0.45) else (if ch.phase == "stab" then 0.35 else 1)), t, ch.phase == "charge", (if ch.phase == "stab" then JS.arr({length = 0}) else tr), self.y, ch.phase == "lunge")
		else
			self._zapTrail = nil
		end
		local dm = self.deflect
		if (dm and dm.phase) == "guard" then
			M_arena_skillfx.drawDeflectField(nil, ctx, self.x, (self.y or 0/0) - 14, dm.age, dm.t, t, dm.ripples)
			-- the way it's all going, the line stopping at a wall; how near the draw is, over the head
			local len = 0
			if self:get_seesThrough() then
				local L = self.game.level
				local ux = math.cos((self.aim or 0/0))
				local uy = math.sin((self.aim or 0/0))
				while len < 260 and not JS.truthy(L:solidAt((self.x or 0/0) + ux * (len + 4), (self.y or 0/0) - 14 + uy * (len + 4))) do
					len = len + 4
				end
			end
			M_arena_skillfx.drawDeflectAim(nil, ctx, self.x, (self.y or 0/0) - 14, self.aim, dm.age, t, dm.spark, len)
			M_arena_skillfx.drawDeflectBar(nil, ctx, self.x, math.floor((self:labelY(3) or 0/0) + 0.5), 1 - (dm.t or 0/0) / 1.5, (dm.age or 0/0) > 0.25)
		elseif (dm and dm.phase) == "dash" and JS.len(dm.trail) and JS.len(dm.trail) ~= 0 and JS.len(dm.trail) ~= "" then
			-- the band of light, and copies of the body strung along it, in the colour of the field
			local c0
			do
				local _t1 = JS.iterable(self:paintSelf(0.72, "90, 255, 190"))
				c0 = _t1[0]
			end
			ctx:save()
			dm.trail:forEach(function(_, q, i)
					if math.fmod((i or 0/0), 3) ~= 2 then
						return
					end
					ctx.globalAlpha = (1 - (i or 0/0) / (JS.len(dm.trail) or 0/0)) * 0.55
					ctx:drawImage(c0, math.floor((q.x or 0/0) + 0.5) - 32, math.floor(((q.y or 0/0) + 14 or 0/0) + 0.5) - 50)
				end)
			ctx:restore()
			M_arena_skillfx.drawDeflectDash(nil, ctx, JS.S.slice(dm.trail, 3, 14), dm.a)
		end
		-- the dragon flying with the dash: its head out in front of you, its body back along the way you came; at the end
		-- of the dash it flies on a little, and is gone
		if dm and dm ~= 0 and dm ~= "" and (dm.phase == "dash" or dm.phase == "finish") and JS.truthy(dm.trail and JS.len(dm.trail)) then
			local fin = (if dm.phase == "finish" then 1 - (dm.t or 0/0) / 0.24 else 0)
			local ux = math.cos((dm.a or 0/0))
			local uy = math.sin((dm.a or 0/0))
			local go = 34 + fin * 30
			M_arena_dragonfx.drawDragon(nil, ctx, (self.x or 0/0) + ux * go, (self.y or 0/0) - 15 + uy * go, dm.a, JS.concat(JS.arr({[0] = {x = (self.x or 0/0) + ux * (go - 22), y = (self.y or 0/0) - 15 + uy * (go - 22)}, length = 1}), dm.trail), t, (if dm.phase == "dash" then 1 else 1 - fin), (if dm.seed ~= nil then dm.seed else 3))
		end
		if self.powered then
			M_arena_skillfx.drawPowered(nil, ctx, (self.x or 0/0) + (self.facing or 0/0) * 8, (self.y or 0/0) - 14, t, 1)
		end
		if self.hackCast then
			M_arena_skillfx.drawHackCast(nil, ctx, (self.x or 0/0) + (self.facing or 0/0) * 5, (self.y or 0/0) - 22, math.min(1, (self.hackCast.t or 0/0) / 0.35), t)
		end
	end

	-- After the lighting: the line glows (a soft cyan along it, brighter at the claw).
	M.Fighter.prototype.drawHookGlow = function(self, ctx)
		self:drawBlaze(ctx)
		self:drawGalCast(ctx)
		self:drawSumCast(ctx)
		if self.alive and self.lockOn and not (self.roll and self.roll ~= 0 and self.roll ~= "") and (self.flipT or 0/0) < 0 then
			-- (the cone looks at whoever's locked, while they can be seen; otherwise along the aim)
			local v = self.lockOn.target
			local y = (JS.add(self.y, self.pose.head) or 0/0) - 17
			local look = (if JS.truthy(v and v.alive) and not (v.vanish and v.vanish ~= 0 and v.vanish ~= "") and not JS.truthy(JS.get(v, "stealthed", "get_stealthed")) then math.atan2((v.y or 0/0) - 14 - y, (v.x or 0/0) - (self.x or 0/0)) else self.aim)
			M_arena_visor.drawVisor(nil, ctx, self.x, y, self.facing, self.lockOn.k, self.lockOn.t, self.game.time, 18, look)
		end
		self:drawSkillLooks(ctx)
		if self.alive and self:get_glimpsed() then
			self:drawGlimpse(ctx)
		end
		self:drawArchery(ctx)
		self:drawMurasaki(ctx)
		if self.alive then
			for _, sl in JS.of(self.slashes) do
				if sl.spin and sl.spin ~= 0 and sl.spin ~= "" then
					self:drawSpinGlow(ctx, sl)
				end
			end
		end
		self:drawCuts(ctx)
		local h = self.hook
		if not (h and h ~= 0 and h ~= "") or not self.alive then
			return
		end
		local s = self:lineFrom()
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		ctx.lineCap = "round"
		ctx.strokeStyle = "rgba(80, 190, 255, " .. JS.str((if h.state == "on" then 0.32 else 0.22)) .. ")"
		ctx.lineWidth = 3
		ctx:beginPath()
		ctx:moveTo(s.x, s.y)
		ctx:lineTo(h.x, h.y)
		ctx:stroke()
		local gr = ctx:createRadialGradient(h.x, h.y, 0, h.x, h.y, 7)
		gr:addColorStop(0, "rgba(200, 240, 255, 0.7)")
		gr:addColorStop(1, "rgba(80, 190, 255, 0)")
		ctx.fillStyle = gr
		ctx:fillRect((h.x or 0/0) - 7, (h.y or 0/0) - 7, 14, 14)
		ctx:restore()
	end

	-- Reeling in: cyan afterimages of the body strung out behind it.
	M.Fighter.prototype.drawTrail = function(self, ctx)
		local c
		do
			local _t1 = JS.iterable(self:paintSelf(0.85, "110, 210, 255"))
			c = _t1[0]
		end
		ctx:save()
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 8, 0.12, length = 2}), JS.arr({[0] = 6, 0.18, length = 2}), JS.arr({[0] = 4, 0.26, length = 2}), (JS.arr({[0] = 2, 0.34, length = 2})), length = 4}), -1 do
			local i, al = _v[0], _v[1]
			local p = self.trail[i]
			if not (p and p ~= 0 and p ~= "") then
				continue
			end
			ctx.globalAlpha = al
			ctx:drawImage(c, math.floor((p.x or 0/0) + 0.5) - 32, math.floor((p.y or 0/0) + 0.5) - 50)
		end
		ctx:restore()
	end

	-- The gun, when it isn't in hand, is slung across the back, muzzle up at 45
	-- degrees - or, a pistol, sits on the hip, muzzle down.
	-- (A melee weapon that isn't out isn't shown.)
	M.Fighter.prototype.drawSlung = function(self, ctx, x, y)
		local put = function(_, obj, ang, ax, ay)
				local a = (if (self.facing or 0/0) > 0 then ang else 3.141592653589793 - (ang or 0/0))
				local flip = (if math.cos((a or 0/0)) >= 0 then 1 else -1)
				ctx:save()
				ctx:translate((x or 0/0) - (self.facing or 0/0) * (ax or 0/0), (y or 0/0) - (ay or 0/0) + (self.pose.body or 0/0))
				ctx:rotate(a)
				ctx:scale(1, flip)
				obj:draw(ctx)
				ctx:restore()
			end
		local g = self.gun
		if not g or self.slot == 2 and not self.bow and not self.mura and not self.blaze and not self.gal and not self.summon and not (self.deflect and self.deflect ~= 0 and self.deflect ~= "") and not (self.chidori and self.chidori ~= 0 and self.chidori ~= "") and not (self.reap and self.reap ~= 0 and self.reap ~= "") and not self.ea and not self.xc and not self.jc then
			return
		end
		if g.def.cls == "pistol" then
			put(nil, g, 1.9477874452256718, 2, 10)
		else
			put(nil, g, -2.356194490192345, 3, 13)
		end
	end

	-- The second jump's somersault: the whole character drawn off to the side and turned once about the middle of
	-- the body - smoothly, slow into it and slow out.
	M.Fighter.prototype.drawFlip = function(self, ctx, x, y)
		if self.rollCanvas == nil then
			self.rollCanvas = M_engine_pixel.makeCanvas(nil, 64, 64)
		end
		local c, rc
		do
			local _t1 = JS.iterable(self.rollCanvas)
			c = _t1[0]
			rc = _t1[1]
		end
		local FX = 32
		local FY = 46
		local MID = 12
		local t = self.flipT
		rc:clearRect(0, 0, 64, 64)
		rc:save()
		rc:translate(FX - (x or 0/0), FY - (y or 0/0))
		self.flipT = -1
		self:draw(rc)
		self.flipT = t
		rc:restore()
		ctx:save()
		ctx:translate(x, (y or 0/0) - MID)
		ctx:rotate((self.flipDir or 0/0) * (M.smooth(nil, t) or 0/0) * 3.141592653589793 * 2)
		ctx:drawImage(c, -FX, -(FY - MID))
		ctx:restore()
	end

	-- The main game's dodge roll: the whole character (gun and all) drawn off to
	-- the side, then turned one full somersault about the middle of the body,
	-- squashed into a ball mid-turn and dropped low. Behind it: cyan afterimages
	-- of where it just was, speed streaks trailing back, and spin lines curling round.
	M.Fighter.prototype.drawRoll = function(self, ctx, x, y)
		local r = self.roll
		if self.rollCanvas == nil then
			self.rollCanvas = M_engine_pixel.makeCanvas(nil, 64, 64)
		end
		if self.rollGhost == nil then
			self.rollGhost = M_engine_pixel.makeCanvas(nil, 64, 64)
		end
		local c, rc
		do
			local _t1 = JS.iterable(self.rollCanvas)
			c = _t1[0]
			rc = _t1[1]
		end
		local gc, gx
		do
			local _t2 = JS.iterable(self.rollGhost)
			gc = _t2[0]
			gx = _t2[1]
		end
		local FX = 32
		local FY = 46
		local MID = 10
		rc:clearRect(0, 0, 64, 64)
		rc:save()
		rc:translate(FX - (x or 0/0), FY - (y or 0/0))
		local roll = self.roll
		self.roll = nil
		self:draw(rc)
		self.roll = roll
		rc:restore()
		gx.globalCompositeOperation = "copy"
		gx:drawImage(c, 0, 0)
		gx.globalCompositeOperation = "source-atop"
		gx.fillStyle = "#7fe3ff"
		gx:fillRect(0, 0, 64, 64)
		local pose = function(_, t)
				local k = M.smooth(nil, math.min(1, (t or 0/0) / 0.9))
				local curl = math.sin(3.141592653589793 * math.min(1, (t or 0/0) / 0.9))
				return {spin = math.floor((r.spin or 0/0) * (k or 0/0) * 3.141592653589793 * 2 / 0.39269908169872414 + 0.5) * 0.39269908169872414, curl = curl}
			end
		local put = function(_, img, px, py, t)
				local p = pose(nil, t)
				local cy = (py or 0/0) - MID + math.floor((p.curl or 0/0) * 3 + 0.5)
				ctx:save()
				ctx:translate(px, cy)
				ctx:rotate(p.spin)
				ctx:scale(1 - (p.curl or 0/0) * 0.1, 1 - (p.curl or 0/0) * 0.2)
				ctx:drawImage(img, -FX, -(FY - MID))
				ctx:restore()
				return JS.assign({}, {cy = cy}, p)
			end
		local ox = (x or 0/0) - (self.x or 0/0)
		local oy = (y or 0/0) - (self.y or 0/0)
		local fast = 1 - (r.t or 0/0)
		local back = {x = -(r.dir or 0/0), y = 0}
		local rdx = r.dir
		local rdy = 0
		if fast > 0.15 then
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -6, 16, "#ffffff", length = 3}), JS.arr({[0] = -2, 24, "#bff2ff", length = 3}), JS.arr({[0] = 3, 20, "#ffffff", length = 3}), (JS.arr({[0] = 7, 12, "#7fe3ff", length = 3})), length = 4}), -1 do
				local side, len, col = _v[0], _v[1], _v[2]
				local L = math.floor((len or 0/0) * fast + 0.5)
				local sx = ((x or 0/0) + (back.x or 0/0) * 8 or 0/0) - rdy * (side or 0/0)
				local sy = (y or 0/0) - MID + (back.y or 0/0) * 8 + (rdx or 0/0) * (side or 0/0)
				ctx.fillStyle = col
				for i = 0, L - 1e-9 do
					if math.fmod(i, 7) ~= 5 then
						ctx:fillRect(math.floor(sx + (back.x or 0/0) * i + 0.5), math.floor(sy + (back.y or 0/0) * i + 0.5), 1, 1)
					end
				end
			end
		end
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 6, 0.18, length = 2}), JS.arr({[0] = 4, 0.3, length = 2}), (JS.arr({[0] = 2, 0.45, length = 2})), length = 3}), -1 do
			local n, a = _v[0], _v[1]
			local g = r.trail[n]
			if not (g and g ~= 0 and g ~= "") then
				continue
			end
			ctx.globalAlpha = (a or 0/0) * (1 - (r.t or 0/0) * 0.5)
			put(nil, gc, math.floor(((g.x or 0/0) + ox or 0/0) + 0.5), math.floor(((g.y or 0/0) + oy or 0/0) + 0.5), g.t)
		end
		ctx.globalAlpha = 1
		local p = put(nil, c, x, y, r.t)
		if (p.curl or 0/0) > 0.25 then
			local R_ = 13
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0, 1.8, "#ffffff", length = 3}), (JS.arr({[0] = 3.141592653589793, 1.2, "#9fe9ff", length = 3})), length = 2}), -1 do
				local off, len, col = _v[0], _v[1], _v[2]
				ctx.fillStyle = col
				for i = 0, 15 do
					if math.fmod(i, 5) == 4 and (len or 0/0) < 1.5 then
						continue
					end
					local a = ((p.spin or 0/0) + (off or 0/0) or 0/0) - (r.spin or 0/0) * (i / 16) * (len or 0/0) - 1.5707963267948966
					ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * R_ or 0/0) + 0.5), math.floor(((p.cy or 0/0) + math.sin(a) * (R_ - 2) or 0/0) + 0.5), 1, 1)
				end
			end
		end
	end
end
local function run()

end
return hoist, run
end
