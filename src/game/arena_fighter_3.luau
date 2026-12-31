-- arena/fighter.js, part 3 of 3: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/fighter.js"]
local M_combat_melee = R["combat/melee.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_combat_weapons = R["combat/weapons.js"]
local M_combat_gunart = R["combat/gunart.js"]
local M_arena_eafx = R["arena/eafx.js"]
local M_arena_holyfx = R["arena/holyfx.js"]
local function hoist()
	-- On a ladder, seen from behind, facing into the wall: the hands go up the
	-- rails hand over hand - the one reaching up shows above the head, the
	-- other is hidden behind it - and the feet take turns stepping up. Turned the way it's
	-- looking, as ever; the gun's slung across the middle of its back, in plain sight.
	M.Fighter.prototype.drawClimbing = function(self, ctx, x, y, part)
		local ox = -16
		local oy = -32
		local pose = self.pose
		local s = math.fmod(math.floor((self.climbT or 0/0) / 8), 2)
		local reach = math.fmod((self.climbT or 0/0), 8) / 8
		-- hands on the rails at about head height, the reaching one a few pixels higher
		local high = (-25) - math.floor(reach * 2 + 0.5)
		local low = -20
		ctx:save()
		ctx:translate((if (self.facing or 0/0) < 0 then (x or 0/0) + 1 else x), y)
		if (self.facing or 0/0) < 0 then
			ctx:scale(-1, 1)
		end
		M.drawHand(nil, ctx, "grab", -9, (if s and s ~= 0 and s == s then high else low))
		M.drawHand(nil, ctx, "grab", 10, (if s and s ~= 0 and s == s then low else high))
		ctx:drawImage(part(nil, "backLegL"), ox + (pose.legL[0] or 0/0), oy - (pose.legL[1] or 0/0))
		ctx:drawImage(part(nil, "backLegR"), ox + (pose.legR[0] or 0/0), oy - (pose.legR[1] or 0/0))
		ctx:drawImage(part(nil, "backBody"), ox, oy + (pose.body or 0/0))
		ctx:drawImage(part(nil, "backHead"), ox, oy + (pose.head or 0/0))
		local g = self.gun
		if g then
			-- by the middle of the gun, not its grip: from the muzzle back half its length
			local grip
			do
				local _t1 = g.art.points
				grip = _t1.grip
			end
			local m = g:get_muzzle()
			ctx:save()
			ctx:translate(0, (-15) + (pose.body or 0/0))
			ctx:rotate(-0.7853981633974483)
			ctx:translate((M_combat_gunart.artW(nil, g:get_icon()) or 0/0) / 2 - ((m.x or 0/0) - (grip.x or 0/0)), (grip.y or 0/0) - (m.y or 0/0))
			g:draw(ctx)
			ctx:restore()
		end
		ctx:restore()
	end

	M.Fighter.prototype.drawArms = function(self, ctx)
		if self.bow and not self.onLadder then
			return self:drawBowArms(ctx)
		end
		if self.mura then
			return self:drawMuraArms(ctx)
		end
		if self.blaze then
			return self:drawBlazeArms(ctx)
		end
		if self.gal then
			return self:drawGalArms(ctx)
		end
		if self.summon then
			return self:drawSumArms(ctx)
		end
		if self.chidori and self.chidori ~= 0 and self.chidori ~= "" then
			-- the lit hand open; the other gripping its wrist, but for when it's running with it or lunging
			local h = self:chidoriHand()
			local m = self.chidori
			M.drawHand(nil, ctx, "open", math.floor((h.x or 0/0) + 0.5), math.floor((h.y or 0/0) + 0.5))
			if m.phase == "charge" or m.phase == "hold" and math.abs((self.vx or 0/0)) <= 40 or m.phase == "stab" then
				M.drawHand(nil, ctx, "grab", math.floor((h.x or 0/0) - (self.facing or 0/0) * 3 + 0.5), math.floor(((h.y or 0/0) + 2 or 0/0) + 0.5))
			end
			return
		end
		if self.ea then
			-- enuma elish: the sword in both hands - up to the sky, then down along the beam
			-- (as a katana's held: the far hand behind on the grip, the near hand wrapped over it in front of the guard)
			local m = self.ea
			local g = self:eaGrip()
			local c = math.cos((g.a or 0/0))
			local flip = (if math.abs(c) < 0.25 then self.facing else math.sign(c))
			local heat = (if m.phase == "raise" then 0.1 else (if m.phase == "charge" then (m.t or 0/0) / 1.4 else (if m.phase == "fire" then 1 else 1 - (m.t or 0/0) / 0.4)))
			ctx:save()
			ctx:translate(math.floor((g.x or 0/0) + 0.5), math.floor((g.y or 0/0) + 0.5))
			ctx:rotate(g.a)
			ctx:scale(1, flip)
			M.drawHand(nil, ctx, "support", math.floor((-4.5) + 0.5), 0)
			M_arena_eafx.drawEaSword(nil, ctx, m.spin, heat)
			M.drawHand(nil, ctx, "trigger", 0, 0)
			ctx:restore()
			return
		end
		if self.xc then
			-- excalibur: held the same way
			local m = self.xc
			local g = self:xcGrip()
			local c = math.cos((g.a or 0/0))
			local flip = (if math.abs(c) < 0.25 then self.facing else math.sign(c))
			ctx:save()
			ctx:translate(math.floor((g.x or 0/0) + 0.5), math.floor((g.y or 0/0) + 0.5))
			ctx:rotate(g.a)
			ctx:scale(1, flip)
			M.drawHand(nil, ctx, "support", math.floor((-4.5) + 0.5), 0)
			M_arena_holyfx.drawExSword(nil, ctx, self:xcLight(), self.game.time)
			M.drawHand(nil, ctx, "trigger", 0, 0)
			ctx:restore()
			return
		end
		if self.jc then
			-- judgement cut: the stance - the katana at the hip in its scabbard, the far hand steadying the scabbard, the
			-- near on the hilt; drawn straight out as it cuts, and spun round the hand three times, fast, the scabbard left at
			-- the hip; then put back all but the last of it - and snapped shut once the sphere's broken
			local P_ = self:jcPose()
			local hx = (self.x or 0/0) + (self.facing or 0/0) * 5
			local hy = (JS.add(self.y, self.pose.body) or 0/0) - 11
			local SA = 2.8415926535897933
			if P_.sheathed then
				M.drawHand(nil, ctx, "open", math.floor((self.x or 0/0) - (self.facing or 0/0) * 1 + 0.5), hy + 2)
				self:drawKatanaAt(ctx, hx, hy, SA, true, P_.pull)
			else
				self:drawKatanaAt(ctx, hx, hy, SA, true, 0, false)
				M.drawHand(nil, ctx, "open", math.floor((self.x or 0/0) - (self.facing or 0/0) * 1 + 0.5), hy + 2)
				self:drawKatanaSpun(ctx, P_.gx, P_.gy, P_.ang, (if P_.sq ~= nil then P_.sq else 1))
			end
			M.drawHand(nil, ctx, "grab", math.floor((P_.gx or 0/0) + 0.5), math.floor((P_.gy or 0/0) + 0.5))
			return
		end
		if (self.reap and self.reap.phase) == "draw" then
			-- the shadow kill's sword: as deflect's, at the hip in its scabbard - and drawn out of it, just a little
			local hx = (self.x or 0/0) + (self.facing or 0/0) * 5
			local hy = (JS.add(self.y, self.pose.body) or 0/0) - 11
			local p = self:reapPull()
			M.drawHand(nil, ctx, "open", math.floor((self.x or 0/0) - (self.facing or 0/0) * 1 + 0.5), hy + 2)
			self:drawKatanaAt(ctx, hx, hy, 2.8415926535897933, true, p)
			M.drawHand(nil, ctx, "grab", math.floor(((hx or 0/0) + (self.facing or 0/0) * math.cos(0.3) * (p or 0/0) or 0/0) + 0.5), math.floor(hy - math.sin(0.3) * (p or 0/0) + 0.5))
			return
		end
		if self.deflect and self.deflect ~= 0 and self.deflect ~= "" then
			local m = self.deflect
			local y = JS.add(self.y, self.pose.body)
			local f = self.facing
			if m.phase == "guard" then
				-- the stance: the katana at the hip, the blade (in its scabbard) slanting away behind and a little down, the
				-- far hand steadying the scabbard, the near hand on the hilt and waiting
				local hx = (self.x or 0/0) + (f or 0/0) * 5
				local hy = (y or 0/0) - 11
				M.drawHand(nil, ctx, "open", math.floor((self.x or 0/0) - (f or 0/0) * 1 + 0.5), hy + 2)
				self:drawKatanaAt(ctx, hx, hy, 2.8415926535897933, true)
				M.drawHand(nil, ctx, "grab", math.floor((hx or 0/0) + 0.5), hy)
			else
				-- drawn: straight out along the cut; finishing, swung on through and held low
				local ax = math.cos((m.a or 0/0))
				local ay = math.sin((m.a or 0/0))
				local done = (if m.phase == "finish" then 1 - (m.t or 0/0) / 0.24 else 0)
				local sw = (if done > 0 then math.min(1, done * 3) * 0.9 else 0)
				local ang = ((if (f or 0/0) > 0 then m.a else 3.141592653589793 - (m.a or 0/0)) or 0/0) + sw
				local hx = (self.x or 0/0) + ax * 7
				local hy = (y or 0/0) - 14 + ay * 7
				self:drawKatanaAt(ctx, hx, hy, ang, false)
				M.drawHand(nil, ctx, "grab", math.floor((hx or 0/0) + 0.5), math.floor(hy + 0.5))
				M.drawHand(nil, ctx, "grab", math.floor((hx or 0/0) - ax * 3 + 0.5), math.floor(hy - ay * 3 + 0.5))
			end
			return
		end
		local w = self:get_weapon()
		local x = math.floor((self.x or 0/0) + 0.5)
		local y = math.floor((self.y or 0/0) + 0.5)
		local b = self.pose.body
		if self.onLadder then
			-- both hands on the rungs, the gun slung
			local s = math.fmod(math.floor((self.climbT or 0/0) / 6), 2)
			M.drawHand(nil, ctx, "grab", x - 3, y - 13 - (if s and s ~= 0 and s == s then 2 else 0))
			M.drawHand(nil, ctx, "grab", x + 4, y - 13 - (if s and s ~= 0 and s == s then 0 else 2))
			return
		end
		if self.slot == 1 then
			return self:drawMelee(ctx, x, y)
		end
		if not w then
			-- a grenade in the throwing hand, swung over and out when it's thrown
			local t = self.throwT
			local k = (if (t or 0/0) >= 0 then math.sin(3.141592653589793 * (t or 0/0)) else 0)
			local s = self:get_shoulder()
			local hx = ((s.x or 0/0) + math.cos((self.aim or 0/0)) * (2 + k * 9) or 0/0) - (self.facing or 0/0) * (if (t or 0/0) >= 0 and (t or 0/0) < 0.4 then 6 * (1 - (t or 0/0) / 0.4) else 0)
			local hy = (s.y or 0/0) - 2 + math.sin((self.aim or 0/0)) * (2 + k * 9) - (if (t or 0/0) >= 0 and (t or 0/0) < 0.4 then 5 else 0)
			if (self.grenades or 0/0) > 0 and ((t or 0/0) < 0 or (t or 0/0) > 0.6) then
				ctx:drawImage(self.game:nadeArt(self.nade), math.floor(hx + 0.5) - 2, math.floor(hy + 0.5) - 5)
			end
			M.drawHand(nil, ctx, "open", math.floor(hx + 0.5), math.floor(hy + 0.5))
			M.drawHand(nil, ctx, "open", x - (self.facing or 0/0) * 2, y - 8 + (b or 0/0))
			return
		end
		self:drawGun(ctx)
	end

	M.Fighter.prototype.easyHand = function(self, x, y, far)
		local P_ = self.pose
		local v = math.abs((self.vx or 0/0))
		if not self.onGround then
			return self:bodyPoint(x, y, (if far and far ~= 0 and far ~= "" then {x = 7, y = -10} else {x = -7, y = -9}))
		end
		if v <= 8 then
			return self:bodyPoint(x, y, {x = (if far and far ~= 0 and far ~= "" then 6 else -6), y = -6})
		end
		local run = v > 100
		local k = ((if far and far ~= 0 and far ~= "" then P_.legL[0] else P_.legR[0]) or 0/0) * (if run then 2 else 1.5)
		return self:bodyPoint(x, y, {x = (if far and far ~= 0 and far ~= "" then 3 else -3) + k, y = (if run then -7 else -6) - (if k > 1 then 1 else 0)})
	end

	-- how far up the fists are: 0 easy at the sides .. 1 in the guard
	M.Fighter.prototype.get_guardUp = function(self)
		return (if self.strolling and self.strolling ~= 0 and self.strolling ~= "" then 0 else (if (self.melee.t or 0/0) >= 0 then 1 else self.melee.engage))
	end

	-- (a skill's got the hands: see drawArms)
	M.Fighter.prototype.get_busyHands = function(self)
		return not not (self.bow or self.mura or self.blaze or self.gal or self.summon or self.chidori and self.chidori ~= 0 and self.chidori ~= "" or self.ea or self.xc or self.jc or self.deflect and self.deflect ~= 0 and self.deflect ~= "" or (self.reap and self.reap.phase) == "draw")
	end

	M.Fighter.prototype.easyFist = function(self, x, y, hand)
		local e = self:easyHand(x, y, hand == "R")
		local k = self:get_guardUp()
		return (if (k or 0/0) > 0 then M.lerpPt(nil, e, self:fistPoint(x, y, hand), k) else e)
	end

	-- Melee weapon in hand: trigger hand on the grip, the other hand further
	-- up the handle (two-handed) or hanging by the body.
	M.Fighter.prototype.drawMelee = function(self, ctx, x, y)
		local m = self.melee
		local g = self:gunPose()
		local pts = m.art.points
		local grip = pts.grip
		if m.def.fists and m.def.fists ~= 0 and m.def.fists ~= "" then
			-- bare hands in a guard; the punching hand whips out along its path
			for _, hand in JS.nextItem, JS.arr({[0] = "L", "R", length = 2}), -1 do
				if hand == "R" and (self:get_guardUp() or 0/0) <= 0 then
					continue
				end
				local f = self:easyFist(x, y, hand)
				M.drawHand(nil, ctx, "open", math.floor((f.x or 0/0) + 0.5), math.floor((f.y or 0/0) + 0.5))
			end
			return
		end
		if m.def.reverse and m.def.reverse ~= 0 and m.def.reverse ~= "" then
			-- A reverse grip: the knife turned in the fist - the pommel out of the top,
			-- the blade out of the bottom - and the fist itself upright, not turned with
			-- it, held out in front with the blade hanging down, a touch back. The other
			-- hand easy by the body.
			local off = self:easyHand(x, y, false)
			M.drawHand(nil, ctx, "open", math.floor((off.x or 0/0) + 0.5), math.floor((off.y or 0/0) + 0.5))
			self:enterGun(ctx, g)
			m:draw(ctx)
			ctx:restore()
			M.drawHand(nil, ctx, "grab", math.floor((g.x or 0/0) + 0.5), math.floor((g.y or 0/0) + 0.5))
			return
		end
		if not (pts.support and pts.support ~= 0 and pts.support ~= "") then
			local h = self:easyHand(x, y, false)
			M.drawHand(nil, ctx, "open", math.floor((h.x or 0/0) + 0.5), math.floor((h.y or 0/0) + 0.5))
		end
		self:enterGun(ctx, g)
		-- hand, weapon, hand: the far hand holds the handle from behind, the near
		-- hand wraps over it in front (the chainsaw's top loop is gripped from above)
		local behind = (if pts.support and pts.support ~= 0 and pts.support ~= "" and pts.support == pts.support then m.def.style ~= "saw" else pts.support)
		if behind then
			M.drawHand(nil, ctx, "support", (pts.support.x or 0/0) - (grip.x or 0/0), (pts.support.y or 0/0) - (grip.y or 0/0))
		end
		m:draw(ctx)
		M.drawHand(nil, ctx, "trigger", 0, 0)
		if pts.support and pts.support ~= 0 and pts.support ~= "" and not behind then
			M.drawHand(nil, ctx, "support", (pts.support.x or 0/0) - (grip.x or 0/0), (pts.support.y or 0/0) - (grip.y or 0/0))
		end
		ctx:restore()
	end

	M.Fighter.prototype.drawSlash = function(self, ctx, s)
		local o = self:aimOrigin()
		local ox = math.floor((o.x or 0/0) + 0.5)
		local oy = math.floor((o.y or 0/0) + 0.5)
		-- once it's done it goes away: a slash in three frames (big, medium, small),
		-- the streak and punch burst by going see-through
		local after = math.max(0, (s.t or 0/0) - (s.grow or 0/0)) / ((s.life or 0/0) - (s.grow or 0/0))
		local fade = 1 - after
		if fade <= 0 then
			return
		end
		ctx:save()
		local last = nil
		local dot = function(_, x, y, color)
				if color ~= last then
					do
						local _t1 = color
						last = _t1
						ctx.fillStyle = _t1
					end
				end
				ctx:fillRect(ox + (x or 0/0), oy + (y or 0/0), 1, 1)
			end
		if s.kind == "slash" then
			-- a slash wave like a comet: a thick white pointed head where the blade
			-- is now, and a curved tail sweeping back behind it that thins out and
			-- breaks up into stray pixels; cyan on the inside, white on the outer edge
			-- grows with the same easing as the swing, so the head stays on the blade
			local grow = M.smooth(nil, math.min(1, (s.t or 0/0) / (s.grow or 0/0)))
			local a0 = (s.a or 0/0) - (s.dir or 0/0) * (JS.get(s, "arc", "get_arc") or 0/0) / 2
			local span = (JS.get(s, "arc", "get_arc") or 0/0) * (grow or 0/0)
			-- after the swing: frame 1 the whole wave, frame 2 a smaller one, frame 3 a
			-- small hook at the head - each thinner and shorter, shrinking to the head
			local size = (if (s.t or 0/0) <= (s.grow or 0/0) then 1 else (JS.arr({[0] = 1, 0.6, 0.3, length = 3}))[math.min(2, math.floor(after * 3))])
			local from = span * (1 - (size or 0/0))
			-- at its head the wave is filled right in to the blade (its leading edge runs
			-- along the blade); behind that it tapers off round the arc
			local R_ = s.r
			local TH = math.max(9, (R_ or 0/0) - 11) * math.max(0.35, (size or 0/0))
			local Rr = math.ceil((R_ or 0/0))
			if span <= 0.05 then
				ctx:restore()
				return
			end
			for y = -Rr, Rr do
				for x = -Rr, Rr do
					local d = JS.hypot(x, y)
					if d > (R_ or 0/0) or d < (R_ or 0/0) - TH then
						continue
					end
					local rel = (math.atan2(y, x) - a0) * (s.dir or 0/0)
					rel = math.fmod(math.fmod(rel, 6.283185307179586) + 6.283185307179586, 6.283185307179586)
					if rel > span or rel < from then
						continue
					end
					local u = (rel - from) / (span - from)
					local w = 1 + (TH - 1) * u ^ 2.2
					if d < (R_ or 0/0) - w then
						continue
					end
					-- the thin end of the tail is only a scatter of pixels
					if u < 0.45 and math.fmod(JS.shr(JS.bxor(x * 2654435761, y * 40503), 0), 100) / 100 > 0.25 + u * 1.6 then
						continue
					end
					local v = ((R_ or 0/0) - d) / math.max(1, w)
					dot(nil, x, y, (if v < 0.22 then "#f4fbff" else (if v < 0.5 then "#c9f0fd" else (if v < 0.78 then "#8fdaf6" else "#4cc3ec"))))
				end
			end
		elseif s.kind == "thrust" then
			-- a pixel streak in three frames: a big arrowhead with a notched tail, then
			-- a stack of offset bars, then a thin bar with a stray pixel behind it.
			-- Each frame is rows of bars across the thrust (u 0..1 along it, v across)
			local dx = math.cos((s.a or 0/0))
			local dy = math.sin((s.a or 0/0))
			local frame = math.min(2, math.floor((s.t or 0/0) / (s.life or 0/0) * 3))
			local rows = M.THRUST_FRAMES[frame]
			local S = 6
			local L = ((s.r or 0/0) - 2) * (0.7 + 0.3 * (M.smooth(nil, math.min(1, (s.t or 0/0) / (s.grow or 0/0))) or 0/0))
			local R_ = math.ceil(S + L + 1)
			for y = -R_, R_ do
				for x = -R_, R_ do
					local u = (x * dx + y * dy - S) / L
					local v = math.floor(-x * dy + y * dx + 0.5)
					if u < 0 or u > 1 then
						continue
					end
					local row = rows[v]
					if not row then
						continue
					end
					for _, _v in JS.nextItem, row, -1 do
						local u0, u1, c = _v[0], _v[1], _v[2]
						if u >= (u0 or 0/0) and u <= (u1 or 0/0) then
							dot(nil, x, y, c)
							break
						end
					end
				end
			end
		else
			-- a punch: while it flies, a swoosh trailing the fist round its path (a
			-- wide arc for the hook, speed lines for a straight one); when it lands, an
			-- impact star in 3 frames - a big spiky burst, a ring of sparks, a few last specks
			local b, c, e
			do
				local _t1 = s.path
				b = _t1.b
				c = _t1.c
				e = _t1.e
			end
			local at = function(_, k)
					local j = 1 - (k or 0/0)
					return {x = j * j * (b.x or 0/0) + 2 * j * (k or 0/0) * (c.x or 0/0) + (k or 0/0) * (k or 0/0) * (e.x or 0/0), y = j * j * (b.y or 0/0) + 2 * j * (k or 0/0) * (c.y or 0/0) + (k or 0/0) * (k or 0/0) * (e.y or 0/0)}
				end
			local dx = math.cos((s.a or 0/0))
			local dy = math.sin((s.a or 0/0))
			local big = (if s.hook and s.hook ~= 0 and s.hook ~= "" then 1.4 else 1)
			if (s.t or 0/0) <= ((s.grow or 0/0) + 0.03 or 0/0) then
				local head = (math.min(1, (s.t or 0/0) / (s.grow or 0/0))) ^ 0.7
				local W = (if s.hook and s.hook ~= 0 and s.hook ~= "" then 3 else 1)
				do
					for i = 0, 24 do
						local k = math.max(0, head - 0.14) * (0.25 + 0.75 * (i / 24))
						local p = at(nil, k)
						local w = math.floor(W * (i / 24) + 0.5)
						local q = at(nil, math.min(1, k + 0.02))
						local tx = (q.x or 0/0) - (p.x or 0/0)
						local ty = (q.y or 0/0) - (p.y or 0/0)
						local tl
						do
							local _t2 = JS.hypot(tx, ty)
							tl = (if _t2 and _t2 ~= 0 and _t2 == _t2 then _t2 else 1)
						end
						local nx = -ty / tl
						local ny = tx / tl
						for j = -w, w do
							if not (s.hook and s.hook ~= 0 and s.hook ~= "") and j ~= 0 and i < 12 then
								continue
							end
							dot(nil, math.floor(((p.x or 0/0) + nx * j or 0/0) + 0.5), math.floor(((p.y or 0/0) + ny * j or 0/0) + 0.5), (if math.abs(j) == w and w > 0 then "#ffd36b" else "#fff6dc"))
						end
					end
				end
				if not (s.hook and s.hook ~= 0 and s.hook ~= "") then
					-- two short speed lines either side of the straight punch
					local f = at(nil, head)
					local n = math.floor(3 + 6 * head + 0.5)
					for _, side in JS.nextItem, JS.arr({[0] = -2, 2, length = 2}), -1 do
						for i = 3, n do
							dot(nil, math.floor((f.x or 0/0) - dx * i - dy * (side or 0/0) + 0.5), math.floor((f.y or 0/0) - dy * i + dx * (side or 0/0) + 0.5), "#ffe9a8")
						end
					end
				end
			else
				local frame = math.min(2, math.floor(((s.t or 0/0) - (s.grow or 0/0) - 0.03) / ((s.life or 0/0) - (s.grow or 0/0) - 0.03) * 3))
				local cx = (e.x or 0/0) + dx * 2
				local cy = (e.y or 0/0) + dy * 2
				local ray = function(_, ang, r0, r1, col)
						for r = (r0 or 0/0), (r1 or 0/0) do
							dot(nil, math.floor(((cx or 0/0) + math.cos((ang or 0/0)) * (r or 0/0) or 0/0) + 0.5), math.floor(((cy or 0/0) + math.sin((ang or 0/0)) * (r or 0/0) or 0/0) + 0.5), (if (r or 0/0) > (r1 or 0/0) - 1.5 then col else "#fffaf0"))
						end
					end
				if frame == 0 then
					-- a hot core and 8 spikes, longest where the punch was going
					for y = -1, 1 do
						for x = -1, 1 do
							if x * y == 0 then
								dot(nil, math.floor((cx or 0/0) + 0.5) + x, math.floor((cy or 0/0) + 0.5) + y, "#ffffff")
							end
						end
					end
					for i = 0, 7 do
						local off = i / 8 * 3.141592653589793 * 2
						local fw = math.cos(off)
						ray(nil, (s.a or 0/0) + off, 2, math.floor((4 + 3 * math.max(0, fw)) * big + 0.5), (if JS.truthy(math.fmod(i, 2)) then "#ffb347" else "#ffd36b"))
					end
				elseif frame == 1 then
					-- the spikes break off into a ring of sparks
					for i = 0, 7 do
						local ang = ((s.a or 0/0) + i / 8 * 3.141592653589793 * 2 or 0/0) + 0.39269908169872414
						local R_ = math.floor((5 + math.fmod(i, 2)) * big + 0.5)
						ray(nil, ang, R_ - 1, R_, "#ffb347")
					end
					dot(nil, math.floor((cx or 0/0) + 0.5), math.floor((cy or 0/0) + 0.5), "#fff6dc")
				else
					-- a few last specks flying outward
					for i = 0, 4 do
						local ang = (s.a or 0/0) + (i - 2) * 0.55
						local R_ = math.floor((7 + math.fmod(i, 2) * 2) * big + 0.5)
						dot(nil, math.floor(((cx or 0/0) + math.cos((ang or 0/0)) * R_ or 0/0) + 0.5), math.floor(((cy or 0/0) + math.sin((ang or 0/0)) * R_ or 0/0) + 0.5), "#ff9b45")
					end
				end
			end
		end
		ctx:restore()
	end

	-- The main game's drawGun: gun in gun space with both hands, the reload hand travelling.
	M.Fighter.prototype.drawGun = function(self, ctx)
		local w = self:get_weapon()
		local g = self:gunPose()
		local pts = w.art.points
		local grip = pts.grip
		local reloading = w:get_reloading()
		local h = (if reloading then self:reloadHand(g) else nil)
		local enter = function(_, px, py)
				ctx:save()
				ctx:translate(px, py)
				ctx:rotate(g.a)
				ctx:scale(1, g.flip)
			end
		if h and h.under and h.holding and h.holding ~= 0 and h.holding ~= "" then
			enter(nil, h.x, h.y)
			ctx:drawImage(h.holding, -math.floor((M_combat_gunart.artW(nil, h.holding) or 0/0) / 2 + 0.5), -(M_combat_gunart.artH(nil, h.holding) or 0/0) + 1, M_combat_gunart.artW(nil, h.holding), M_combat_gunart.artH(nil, h.holding))
			ctx:restore()
		end
		enter(nil, g.x, g.y)
		local building
		do
			local _t1 = self.aurum and w.def.skillGun
			building = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then (self.aurum.t or 0/0) < 0.55 else _t1)
		end
		if building then
			-- (where the scan's got to, along the gun from its back: the same line goldfx's drawAurumCast draws)
			local at = (-13) + (self.aurum.t or 0/0) / 0.55 * 48
			ctx:save()
			ctx:beginPath()
			ctx:rect(-40, -20, 40 + at, 40)
			ctx:clip()
		end
		local act = (if w.def.action and w.def.action ~= 0 and w.def.action ~= "" and (w:get_actionProgress() or 0/0) >= 0 then w:get_actionProgress() else -1)
		local spin = (if (act or 0/0) >= 0 and w.def.action.spin and w.def.action.spin ~= 0 and w.def.action.spin ~= "" then 6.283185307179586 * (M.smooth(nil, math.min(1, math.max(0, ((act or 0/0) - 0.08) / 0.8))) or 0/0) else 0)
		if spin and spin ~= 0 and spin == spin then
			ctx:save()
			ctx:rotate(-spin)
		end
		w:draw(ctx)
		if (act or 0/0) >= 0 and w.def.action.hand == "handle" then
			local reach = M.smooth(nil, math.min(1, (act or 0/0) / 0.2, (1 - (act or 0/0)) / 0.2))
			local hp = self:get_handlePoint()
			M.drawHand(nil, ctx, (if (reach or 0/0) > 0.8 then "grab" else "open"), ((hp.x or 0/0) - (w:get_actionOffset() or 0/0) - (grip.x or 0/0)) * (reach or 0/0), ((hp.y or 0/0) - (grip.y or 0/0)) * (reach or 0/0))
		elseif not (h and h.trigger) then
			M.drawHand(nil, ctx, (if (act or 0/0) >= 0 and w.def.action.part == "lever" then "support" else "trigger"), 0, 0)
		end
		if spin and spin ~= 0 and spin == spin then
			ctx:restore()
		end
		if building then
			ctx:restore()
		end
		if not reloading or h.trigger then
			local s = pts.support
			if (act or 0/0) >= 0 and w.def.action.part == "pump" then
				s = {x = (s.x or 0/0) - (w:get_actionOffset() or 0/0), y = s.y}
			end
			M.drawHand(nil, ctx, (if spin and spin ~= 0 and spin == spin then "open" else "support"), (s.x or 0/0) - (grip.x or 0/0), (s.y or 0/0) - (grip.y or 0/0))
		end
		ctx:restore()
		if reloading then
			enter(nil, h.x, h.y)
			if h.holding and h.holding ~= 0 and h.holding ~= "" and not h.under then
				ctx:drawImage(h.holding, -math.floor((M_combat_gunart.artW(nil, h.holding) or 0/0) / 2 + 0.5), -(M_combat_gunart.artH(nil, h.holding) or 0/0) + 1, M_combat_gunart.artW(nil, h.holding), M_combat_gunart.artH(nil, h.holding))
			end
			M.drawHand(nil, ctx, h.pose, 0, 0)
			ctx:restore()
		end
	end

	-- The muzzle flash (drawn after the lighting).
	M.Fighter.prototype.drawFlash = function(self, ctx)
		local w = self:get_weapon()
		if not self.alive or not w or (w.flash or 0/0) <= 0 or self.onLadder then
			return
		end
		local g = self:gunPose()
		ctx:save()
		ctx:translate(g.x, g.y)
		ctx:rotate(g.a)
		ctx:scale(1, g.flip)
		w:drawFlash(ctx)
		ctx:restore()
	end

	M.Fighter.prototype.drawCorpse = function(self, ctx)
		local c = self.corpse
		if not c then
			return
		end
		local P_ = self.parts
		local fade = math.min(1, math.max(0, 1 - ((self.deadT or 0/0) - 25) / 4))
		if fade <= 0 then
			return
		end
		ctx:save()
		ctx.globalAlpha = fade
		ctx:translate(math.floor((c.x or 0/0) + 0.5), math.floor((c.y or 0/0) - (if c.down then 6 else 12) + 0.5))
		ctx:rotate(c.rot)
		if c.melted then
			ctx.filter = "brightness(0.55) sepia(1) hue-rotate(60deg)"
		end
		ctx:drawImage(P_.legL, -16, -20)
		ctx:drawImage(P_.legR, -16, -20)
		ctx:drawImage(P_.body, -16, -20)
		ctx:drawImage(P_.head, -16, -20)
		ctx:restore()
	end
end
local function run()
	-- movement
	M.GRAVITY = 720
	M.WALK = 86
	M.AIR_ACCEL = 650
	M.JUMP = 290
	M.JUMP2 = 250
	M.PAD_JUMP = 430
	M.MAX_FALL = 430
	M.SPRINT = 1.85
	M.ACCEL = 950
	M.DECEL = 1250
	M.CLIMB = 75
	M.COYOTE = 0.09
	M.BUFFER = 0.12
	M.HELD_SEMI = 0.17
	M.MAX_STAMINA = 100
	M.STAMINA_DRAIN = 17
	M.STAMINA_REGEN = 24
	M.WINDED_DELAY = 0.75
	M.WINDED_UNTIL = 30
	-- the main game's dodge roll
	M.ROLL_TIME = 0.4
	M.ROLL_SPEED = 250
	M.ROLL_COST = 20
	M.ROLL_COOLDOWN = 0.2
	M.ROLL_SAFE = 0.8
	M.ROLL_CROUCH_IN = 0.6
	-- the grapple (skill, Q): the line's speed and reach, how hard it reels in and
	-- how fast it can pull, how long it holds on at most, the wait between shots
	-- (three shots saved up, one coming back each GRAPPLE_CD, a short gap between them; aim within this much of someone and it locks on)
	M.GRAPPLE_RANGE = 360
	M.GRAPPLE_SPEED = 1200
	M.GRAPPLE_PULL = 2600
	M.GRAPPLE_MAX = 430
	M.GRAPPLE_TIME = 1.6
	M.GRAPPLE_CD = 2.5
	M.GRAPPLE_GAP = 0.2
	M.GRAPPLE_LOCK = 26
	M.GRAPPLE_SHOTS = 2
	M.GRAPPLE_CUT = 48
	M.SPIN_R = 30
	M.GRAPPLE_DRAIN = 0.8
	-- the cloak (skill, Q): how long it lasts, the wait after it ends, the dash in
	-- to a stab (how far it reaches for someone, how fast), and a stab in the back
	M.CLOAK_TIME = 8
	M.CLOAK_CD = 10
	M.CLOAK_KILL = 0.4
	M.LUNGE_RANGE = 64
	M.LUNGE_SPEED = 420
	M.CLOAK_SPEED = 1.2
	M.ROLL_STAB_RANGE = 72
	M.FLICKER_EVERY = 2.5
	M.FLICKER_TIME = 0.2
	M.BACKSTAB = 4.5
	-- the cloak's knife: held point down in a reverse grip, one stab (see melee.js)
	M.SHADE_KNIFE = M_combat_melee.MELEE.shade
	-- the shadow clone (skill, Q): how long you're unseen, how long the double lasts, the wait after it's gone
	M.VEIL_TIME = 3
	M.DECOY_LIFE = 10
	M.DECOY_CD = 12
	M.SHADOW = "70, 92, 150"
	-- archery (skill, Q): how long the draw takes, how far it locks on, how many it can take at once, the wait after
	M.ARCH_CHARGE = 1
	M.ARCH_RANGE = 300
	M.ARCH_MAX = 6
	M.ARCH_CD = 14
	M.ARCH_UP = 72
	-- The archery bow, in pixel art (drawn once): a plain recurve, held level
	-- over the head with its arrow pointing straight up - a wrapped grip in the
	-- middle, limbs of pale green light curving down and out to where the string's
	-- tied, their tips flicking back the other way. (String and arrow are drawn on
	-- their own: they move.)
	M.CRYSTAL_BOW = (function(_)
			local W = 34
			local H = 12
			local cx = 17
			local cy = 3
			local at = G.Map.new()
			local set = function(_, x, y, c) return at:set(JS.str(x) .. "," .. JS.str(y), c) end
			local limbY = function(_, i)
					return (if (i or 0/0) <= 11 then cy + math.floor((i or 0/0) * (i or 0/0) / 26 + 0.5) else cy + math.floor(4.653846153846154 + 0.5) - math.floor(((i or 0/0) - 11) * 0.9 + 0.5))
				end
			for i = 0, 14 do
				for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
					local x = cx + (side or 0/0) * i
					local y = limbY(nil, i)
					local thick = (if i < 5 then 3 else (if i < 12 then 2 else 1))
					for k = 0, thick - 1e-9 do
						set(nil, x, (y or 0/0) + k, (if k == 0 then (if i > 12 then "#ffffff" else "#d8ffe0") else (if k == thick - 1 then "#1a9a44" else "#5aec84")))
					end
				end
			end
			-- the grip: a dark wrap, an arrow rest on top, a band of light either side
			for y = cy - 1, cy + 3 do
				for x = cx - 1, cx + 1 do
					set(nil, x, y, (if JS.truthy(math.fmod(y, 2)) then "#1f3a2a" else "#2f5a3e"))
				end
			end
			set(nil, cx, cy - 1, "#ffffff")
			for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
				set(nil, cx + (side or 0/0) * 2, cy, "#c8ffd0")
				set(nil, cx + (side or 0/0) * 2, cy + 1, "#7aff9a")
			end
			local c, g
			do
				local _t1 = M_engine_pixel.makeCanvas(nil, W + 2, H + 2)
				c = _t1[0]
				g = _t1[1]
			end
			for y = -1, H do
				for x = -1, W do
					local col = at:get(JS.str(x) .. "," .. JS.str(y))
					if not (col and col ~= 0 and col ~= "") and (JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, 1, length = 2}), (JS.arr({[0] = 0, -1, length = 2})), length = 4})):some(function(_, _p1)
									local dx, dy = _p1[0], _p1[1]
									return at:has(JS.str(x + (dx or 0/0)) .. "," .. JS.str(y + (dy or 0/0)))
								end) then
						col = "#04140a"
					end
					if col and col ~= 0 and col ~= "" then
						g.fillStyle = col
						g:fillRect(x + 1, y + 1, 1, 1)
					end
				end
			end
			return {img = c, cx = cx + 1, cy = cy + 1, tipY = (limbY(nil, 14) or 0/0) - cy}
		end)(nil)
	-- murasaki (skill, Q): red and blue come out (until RED_BLUE), close in and hit (MERGE), the purple builds (till MURA_CHARGE) and goes
	M.RED_BLUE = 0.42
	M.MERGE = 0.74
	M.MURA_CD = 18
	M.MURA_CHARGE = 1.1
	-- flame fist (skill, Q): the fire builds on the fists (BLAZE_CHARGE), then the dash - this fast, this far at most -
	-- and the punch, and a moment to come out of it; the punch's hit; the wait after
	M.BLAZE_CHARGE = 0.7
	M.BLAZE_RANGE = 180
	M.BLAZE_SPEED = 560
	M.BLAZE_RECOVER = 0.3
	M.BLAZE_DMG = 150
	M.BLAZE_CD = 9
	-- galaxy (skill, Q): the cast (at a point this far off at most - where you aim), the wait after; how far short of a wall it opens
	M.GAL_CAST = 0.8
	M.GAL_RANGE = 240
	M.GAL_CD = 16
	M.GAL_WALL = 8
	-- the flying swords (skill, Q): the calling-up, the wait once they're all gone (the swords themselves: see main.js)
	M.SUM_CAST = 0.6
	M.SUM_CD = 15
	-- the blue shield (skill, Q): how much it takes, for how long, the wait after. Not a free pass: it's only so much, a blow
	-- from a melee weapon counts double on it and a blast half as much again, your feet and your shots are the weaker
	-- behind it - and it goes off when it goes, not hard, at whoever's crowding you.
	M.BARRIER_HP = 110
	M.BARRIER_TIME = 4
	M.BARRIER_CD = 16
	M.BARRIER_SLOW = 0.85
	M.BARRIER_GUN = 0.75
	M.BARRIER_GUARD = 0.5
	-- the buff cards (skill, Q): up over the head, turned over; how long each lasts; the wait after
	M.CARD_UP = 0.5
	M.CARD_TURN = 0.35
	M.CARD_CD = 15
	M.CARD_WAIT = 4
	M.CARD_FLY = 0.24
	M.CARD_LAST = JS.ordered({red = 5, green = 6, blue = 7, purple = 2.5, joker = 5}, {"red", "green", "blue", "purple", "joker"})
	M.CARD_JOKER = 0.15
	M.CARD_PATCH = 0.12
	M.CARD_ALLY = 0.7
	M.CARD_RING = 170
	M.CARD_BURST = 0.9
	M.CARD_BURST_T = 0.7
	M.CARD_FIRE = 0.6
	M.CARD_MELEE = 0.3
	M.CARD_HEAL = 0.045
	M.CARD_SPEED = 1.3
	M.CARD_DRAIN = 0.4
	-- the shadow clone's charge: the next hit counts this much, for this long once the clone's gone
	M.POWER_MUL = 1.8
	M.POWER_AFTER = 2
	-- the hack (skill, Q): how long it's sent for, the wait after; those it gets: no skill for this long (the reach: see main.js)
	M.HACK_CAST = 0.35
	M.HACK_CD = 18
	M.HACK_LOCK = 5
	M.HACK_JAM = 1.6
	M.KICK_CROUCH = 0.7
	M.KICK_WALK = 1.15
	M.KICK_RUN = 1.4
	M.KICK_AIR = 1.6
	-- how much of a shot's hit is left at the end of its range, by the sort of gun (it holds up to a third of the way out)
	M.ease = function(_, k) return 1 - (1 - math.min(1, math.max(0, (k or 0/0)))) ^ 3 end
	M.OCTO_ICONS = {}
	M.SHADE_BLADE = nil
	M.FAR_HIT = JS.ordered({sniper = 0.85, rifle = 0.65, lmg = 0.65, smg = 0.5, pistol = 0.55, shotgun = 0.35}, {"sniper", "rifle", "lmg", "smg", "pistol", "shotgun"})
	-- Sandevistan (skill, Q): how long it's yours (in your own time), how slow the world goes meanwhile, the wait after
	-- Sandevistan: as long as the stamina it's set off with - the least, a full bar - and what it needs at all; it all goes
	-- into it, the bar running down with the time, and starts again from empty after
	M.SANDE_MIN_T = 0.5
	M.SANDE_MAX_T = 2.6
	M.SANDE_CD = 24
	M.SANDE_SPEED = 1.45
	M.SANDE_COST = 0.15
	M.SANDE_NEED = 15
	M.SANDE_WORLD = 0.06
	-- the vampire (skill, Q): the calling, the wait after (the bats: see main.js)
	M.BAT_CAST = 0.35
	M.BAT_CD = 20
	M.WRAITH_TIME = 2.5
	M.WRAITH_SPEED = 1.5
	-- jumper (skill, Q): how long you can be in the other place laying the path, how much quicker there, the wait after
	M.PHASE_TIME = 4.5
	M.PHASE_SPEED = 1.35
	M.JUMPER_CD = 24
	-- skill thief (skill, Q): how far it reaches for someone, how far they can get before it snaps; how long the hack takes;
	-- the wait after (and after a hack broken off); how long what's taken can be held unused; how long they lose their own
	-- skill; slower on your feet hacking; skills that can't be taken
	M.STEAL_RANGE = 150
	M.STEAL_BREAK = 190
	M.STEAL_LOCK = 0.9
	M.STEAL_CD = 14
	M.STEAL_AFTER = 1.15
	M.STEAL_BROKE_CD = 3
	M.STEAL_HOLD = 15
	M.STEAL_HACK = 1.5
	M.STEAL_SLOW = 0.55
	-- (STEAL_AFTER: a skill taken and done with, the wait's that skill's own, and this much longer)
	M.UNSTEALABLE = JS.arr({[0] = "grapple", "steal", length = 2})
	-- octo arms (skill, Q): reaching out for the guns, how long they're out at most, the wait after; how hard their shots
	-- are next to the same gun in hand; what kinds of gun they grab
	M.OCTO_REACH = 0.9
	M.OCTO_TIME = 4
	M.OCTO_CD = 22
	M.OCTO_DMG = 0.45
	M.OCTO_GONE = 0.55
	M.OCTO_KINDS = JS.arr({[0] = "pistol", "smg", "rifle", "shotgun", "lmg", length = 5})
	-- where each gun hangs, from the feet, facing right (x forward): two up over the head, two out behind; and which way each
	-- arm reaches first, for its gun
	M.OCTO_SLOTS = JS.arr({[0] = JS.arr({[0] = 11, -45, length = 2}), JS.arr({[0] = -9, -50, length = 2}), JS.arr({[0] = -27, -35, length = 2}), (JS.arr({[0] = -27, -15, length = 2})), length = 4})
	M.OCTO_REACH_AT = JS.arr({[0] = JS.arr({[0] = 30, -34, length = 2}), JS.arr({[0] = -6, -58, length = 2}), JS.arr({[0] = -44, -30, length = 2}), (JS.arr({[0] = -40, 4, length = 2})), length = 4})
	-- chidori (skill, Q): gathering it, how long it's held, the wait after; how much quicker on your feet
	-- with it; the lunge (an attack, or Q again - the once): how fast, and how far at most (to the mouse, if that's nearer;
	-- never less than CHIDORI_LUNGE_MIN of a moment)
	M.CHIDORI_CHARGE = 0.45
	M.CHIDORI_TIME = 4
	M.CHIDORI_CD = 16
	M.CHIDORI_RUN = 1.3
	M.CHIDORI_LUNGE = 520
	M.CHIDORI_LUNGE_T = 0.42
	M.CHIDORI_LUNGE_MIN = 0.12
	M.CHIDORI_REACH = 218.4
	M.CHIDORI_STAB = 0.45
	-- deflect (skill, Q): how long the blade's up turning shots back, then the dash - how fast, how far, how hard - the wait after
	M.DEFLECT_TIME = 1.5
	M.DEFLECT_SPEED = 720
	M.DEFLECT_REACH = 260
	M.DEFLECT_CUT = 70
	M.DEFLECT_CD = 14
	M.DEFLECT_SLOW = 0.75
	M.DEFLECT_FINISH = 0.24
	M.HACK_HURT = 1.2
	M.FROZEN_TURN = 9
	M.SWORD_COST = 20
	-- the target lock (skill, Q): how long it lasts, the wait after, how far it reaches; what it takes off the gun's kick
	M.LOCK_TIME = 5
	M.LOCK_CD = 14
	M.LOCK_STICK = 18
	M.LOCK_KICK = 0.65
	M.LOCK_RANGE = 480
	-- (and with someone locked, a little missile off the shoulder at them every LOCK_EVERY - LOCK_MISSILES in all - once the
	-- lock's held a moment; they can be got out of the way of: see main.js, updateMissiles)
	M.LOCK_MISSILES = 4
	M.LOCK_EVERY = 0.95
	M.LOCK_SETTLE = 0.35
	-- golden fangs (skill, Q): out as long as this at most (Q again, or the time's up: they all come back), the wait after
	M.FANG_TIME = 3
	M.FANG_CD = 12
	-- (a sixth dagger thrown straight at the mouse marks whoever it hits; Q again with someone marked: you go to them -
	-- through walls and all - FANG_DASH quick, the five called home to arrive the moment you do, and a cut as you get there)
	M.FANG_DASH = 640
	M.FANG_DASH_MIN = 0.22
	M.FANG_DASH_MAX = 0.6
	-- aurum (skill, Q): the gold sniper building in the hands, how long it's yours at most, the wait after (the gun: catalog.js)
	M.AURUM_CAST = 0.55
	M.AURUM_TIME = 12
	M.AURUM_CD = 20
	-- shadow kill (skill, Q): how far it reaches for a foe; how close another has to be to whoever's being cut for the
	-- shadows to maybe go on to them (and how likely, each cut); going to shadow; the cuts - how many, how often, how
	-- hard the first on someone, how much less each one after on the same one (to no less than REAP_FLOOR of it) - and the
	-- last one; the wait after
	M.REAP_RANGE = 140
	M.REAP_CHAIN = 100
	M.REAP_HOP = 0.35
	M.REAP_IN = 0.32
	M.REAP_CUTS = 12
	M.REAP_EVERY = 0.11
	M.REAP_HIT = 22
	M.REAP_FADE = 0.78
	M.REAP_FLOOR = 0.25
	M.REAP_FINISH = 55
	M.REAP_OUT = 0.4
	M.REAP_CD = 22
	M.REAP_DRAW = 0.5
	-- enuma elish (skill, Q): the sword drawn out of the gold and held up to the sky (EA_RAISE), the charge (EA_CHARGE) -
	-- stood where you are all the while, there to be hit - then the beam (EA_FIRE), turning after the aim no faster than
	-- EA_TURN, and a moment to lower it (EA_OUT); the wait after. (Its hits: main.js, eaBeam.)
	M.EA_RAISE = 0.4
	M.EA_CHARGE = 1.4
	M.EA_FIRE = 1.2
	M.EA_OUT = 0.4
	M.EA_TURN = 0.6
	M.EA_CD = 30
	M.EA_SWING = 0.1
	M.EA_T = JS.ordered({raise = 0.4, charge = 1.4, swing = 0.1, out = 0.4}, {"raise", "charge", "swing", "out"})
	-- excalibur (skill, Q): the sword unveiled out of the wind and raised (EX_RAISE), the light gathered to it (EX_CHARGE)
	-- - rooted, there to be hit - then brought down (EX_SWING) and the wave of light goes, straight down the aim as it was
	-- when the stroke began, out to EX_RANGE at EX_SPEED; how long it shines (EX_FIRE), the gold left fading (EX_OUT); the
	-- wait after. (Its hits: main.js, xcBeam.) Before the stroke, the warning (EX_GUIDE): the aim's fixed, and a thin thread
	-- of glittering light runs out down it (EX_GUIDE_SPEED) - where the wave's going, for anyone in the way to get out of it.
	M.EX_RAISE = 0.45
	M.EX_CHARGE = 1.3
	M.EX_SWING = 0.14
	M.EX_FIRE = 0.9
	M.EX_SPEED = 1900
	M.EX_GUIDE = 0.45
	M.EX_OUT = 0.7
	M.EX_CD = 30
	M.EX_GUIDE_SPEED = 3400
	M.EX_GUIDE_FADE = 0.5
	M.EX_RANGE = 1000
	M.EX_T = JS.ordered({raise = 0.45, charge = 1.3, swing = 0.14, out = 0.7}, {"raise", "charge", "swing", "out"})
	-- judgement cut (skill, Q): the stance, hand on the hilt (JC_STANCE: the mark goes where you aim, JC_RANGE at most,
	-- walls no matter - it's space that's cut); the cuts there (JC_CUTS of them, one every JC_EVERY, each JC_HIT to anyone in
	-- the sphere, JC_R); the sword put away (JC_END) - the sphere breaking first (JC_BREAK into it: JC_LAST), then the click;
	-- the wait after. (Its hits: main.js, jcCut.)
	M.JC_STANCE = 0.45
	M.JC_CUTS = 12
	M.JC_EVERY = 0.06
	M.JC_END = 0.7
	M.JC_BREAK = 0.15
	M.JC_SHUT = 0.15
	M.JC_CD = 18
	-- (the sword by you meanwhile: drawn straight out of the scabbard - JC_DRAW - and spun round the hand three times right
	-- there, fast - JC_SPIN - like a shotgun twirled, to come round lined up with the scabbard and go straight back in,
	-- all but the last of it (JC_GAP still out, JC_SLIDE) - and snapped shut the very moment the sphere breaks
	-- (JC_SHUT, JC_BREAK))
	M.JC_DRAW = 0.18
	M.JC_SPIN = 0.36
	M.JC_SLIDE = 0.2
	M.JC_MOUTH = 22
	M.JC_GAP = 5
	M.JC_SQ = 0.72
	M.JC_R = 46
	M.JC_RANGE = 300
	M.JC_HIT = 11
	M.JC_LAST = 70
	M.JC_CUT = 0.82
	M.EA_RANGE = 900
	-- roar (skill, Q): a breath drawn in (ROAR_CAST, slowed), then the roar: every foe within ROAR_R is afraid - for
	-- ROAR_FEAR they're made to walk away from where it came from, slowly (FEAR_SLOW), and can do nothing else. The wait
	-- after. (Its burst: main.js, roarBurst.)
	M.ROAR_CAST = 0.4
	M.ROAR_R = 150
	M.ROAR_FEAR = 1.8
	M.ROAR_CD = 16
	M.FEAR_SLOW = 0.42
	-- ice truck (skill, Q): a flare shot up into the sky (TRUCK_FLARE), and where it bursts every foe's face is dealt out
	-- round the mouse - a drag toward one locks on to them (TRUCK_WAIT to choose; Q again or none picked: put away, no
	-- wait). Locked on: an ice gate tears open behind you and the ice truck rolls out of it (TRUCK_CALL) - in you jump
	-- (TRUCK_BOARD) - and it charges straight at them, faster and faster (TRUCK_SPEED, after them wherever they go, an ice
	-- road under it, for TRUCK_RIDE at most), bowling over anyone else in the way (TRUCK_RAM). It hits them: TRUCK_DMG,
	-- frozen solid in a block of ice for TRUCK_FREEZE, then flung off as it shatters (and anyone near the crash, TRUCK_SPLASH).
	-- The truck goes to pieces, you somersault out of it. Inside it nothing touches you. (Its looks: icetruck.js; what it
	-- does to others: main.js, truckCall / truckRam / truckCrash / iceShatter.)
	M.TRUCK_FLARE = 0.6
	M.TRUCK_WAIT = 5
	M.TRUCK_CALL = 0.95
	M.TRUCK_BOARD = 0.6
	M.TRUCK_SPEED = 620
	M.TRUCK_RIDE = 2.4
	M.TRUCK_DMG = 165
	M.TRUCK_RAM = 45
	M.TRUCK_SPLASH = 55
	M.TRUCK_FREEZE = 0.9
	M.TRUCK_LEN = 84
	M.TRUCK_CD = 24
	M.TRUCK_ACCEL = 900
	M.TRUCK_FIZZLE = 3
	M.ICE_FLING = 430
	M.ICE_LIFT = 300
	M.FLARE_UP = 150
	-- guanyin (skill, Q): hands joined in prayer (GUAN_CAST, held still) as a towering golden bodhisattva rises up behind
	-- you. Then for GUAN_TIME the click is its: held, one of its arms after another slaps down where the mouse is (one every
	-- GUAN_EVERY, as far as GUAN_REACH) - GUAN_DMG to anyone under the palm (GUAN_R), thrown off; you're slowed, and your
	-- own gun's quiet. Q again (or the time's up) and it goes back into light. (Its looks: guanyin.js; the slap: main.js,
	-- guanSlap.)
	M.GUAN_CAST = 0.8
	M.GUAN_TIME = 5
	M.GUAN_OUT = 0.6
	M.GUAN_DMG = 34
	M.GUAN_R = 30
	M.GUAN_REACH = 330
	M.GUAN_CD = 28
	M.GUAN_EVERY = 0.28
	M.SKILL_CD = JS.ordered({
			grapple = 2.5,
			cloak = 10,
			decoy = 12,
			archery = 14,
			murasaki = 18,
			blaze = 9,
			galaxy = 16,
			demon = 15,
			lock = 14,
			shield = 16,
			cards = 15,
			hack = 18,
			sande = 24,
			vampire = 20,
			deflect = 14,
			chidori = 16,
			octo = 22,
			steal = 14,
			jumper = 24,
			fang = 12,
			aurum = 20,
			reap = 22,
			ea = 30,
			excal = 30,
			judge = 18,
			adapt = 10,
			roar = 16,
			truck = 24,
			guanyin = 28,
		}, {"grapple", "cloak", "decoy", "archery", "murasaki", "blaze", "galaxy", "demon", "lock", "shield", "cards", "hack", "sande", "vampire", "deflect", "chidori", "octo", "steal", "jumper", "fang", "aurum", "reap", "ea", "excal", "judge", "adapt", "roar", "truck", "guanyin"})
	M.SKILL_TIME = JS.ordered({
			cloak = 8,
			decoy = 10,
			veil = 3,
			archery = 1,
			murasaki = 1.1,
			blaze = 0.7,
			galaxy = 0.8,
			demon = 0.6,
			lock = 5,
			shield = 4,
			hack = 0.35,
			sande = 2.6,
			vampire = 0.35,
			deflect = 1.5,
			chidori = 4,
			octo = 4,
			steal = 0.9,
			jumper = 4.5,
			fang = 3,
			aurum = 12,
			reap = 2.54,
			ea = 3,
			excal = 3.1,
			judge = 1.42,
			adapt = 1.2,
			roar = 0.4,
			truck = 3.9499999999999997,
			guanyin = 5.8,
		}, {"cloak", "decoy", "veil", "archery", "murasaki", "blaze", "galaxy", "demon", "lock", "shield", "hack", "sande", "vampire", "deflect", "chidori", "octo", "steal", "jumper", "fang", "aurum", "reap", "ea", "excal", "judge", "adapt", "roar", "truck", "guanyin"})
	-- health / damage
	M.MAX_HP = 300
	M.DAMAGE = 0.36
	-- ...and some harder than that. A sniper: three body shots with a bolt gun, two with a .50. Those that fire quickly have
	-- less of it, or they'd out-damage everything. A shotgun: all its pellets at close range take well over a third of you
	M.CLASS_MUL = JS.ordered({sniper = 2, shotgun = 1.7}, {"sniper", "shotgun"})
	M.GUN_MUL = JS.ordered({
			vss = 1.1,
			dragunov = 1.5,
			m82a1 = 1.5,
			barrett = 1.5,
			m1014 = 1.1,
			s12k = 1.1,
			saiga12 = 1.1,
			aa12 = 1,
			usas12 = 0.95,
			dbs = 1.4,
			ks23 = 1.2,
		}, {"vss", "dragunov", "m82a1", "barrett", "m1014", "s12k", "saiga12", "aa12", "usas12", "dbs", "ks23"})
	-- And these fire too quickly for the fight here: how they handle in this game. (The arena's own: the
	-- catalog's for the top-down game as well.) A shotgun at its best, or a .50, comes out near the bolt guns' 120-200 a second.
	M.GUN_HANDLING = JS.ordered({
			aa12 = JS.ordered({fireInterval = 0.3, magSize = 12, spread = 0.26}, {"fireInterval", "magSize", "spread"}),
			usas12 = JS.ordered({fireInterval = 0.32, magSize = 8}, {"fireInterval", "magSize"}),
			saiga12 = {fireInterval = 0.36},
			s12k = {fireInterval = 0.36},
			m1014 = {fireInterval = 0.38},
			barrett = JS.ordered({fireInterval = 1, magSize = 5, pierce = 2}, {"fireInterval", "magSize", "pierce"}),
			m82a1 = JS.ordered({fireInterval = 1, magSize = 5, pierce = 2}, {"fireInterval", "magSize", "pierce"}),
			mg42 = {fireInterval = 0.07},
			mg3 = {fireInterval = 0.07},
		}, {"aa12", "usas12", "saiga12", "s12k", "m1014", "barrett", "m82a1", "mg42", "mg3"})
	M.gunMul = function(_, d)
			local _t1 = M.GUN_MUL[d.key]
			local _t2 = (if _t1 ~= nil then _t1 else M.CLASS_MUL[d.cls])
			return (if _t2 ~= nil then _t2 else 1)
		end
	M.HEAD_MUL = 1.15
	M.REGEN_DELAY = 4
	M.REGEN = 15
	-- body
	M.MOVE_STEP = 6
	M.UNSTICK = JS.arr({[0] = JS.arr({[0] = 0, -1, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = 0, 1, length = 2}), JS.arr({[0] = -1, -1, length = 2}), JS.arr({[0] = 1, -1, length = 2}), JS.arr({[0] = -1, 1, length = 2}), (JS.arr({[0] = 1, 1, length = 2})), length = 8})
	M.HALF_W = 5
	M.HEIGHT = 28
	M.ROLL_H = 14
	M.CROUCH_H = 22
	M.CROUCH_DROP = 5
	M.CROUCH_BODY = 3
	-- the main game's gun handling
	M.GUN_HEIGHT = 9
	M.GUN_REACH = 4
	M.RELOAD_TILT = 0.55
	M.SHELL_TILT = -0.4
	M.RAISE_TILT = -1.1
	M.STEP_TILT = -0.3
	M.CLIMB_KEEP = 0.35
	-- On a wall: in the air, falling, pushed against it - once a jump. It slides slowly down,
	-- gathering speed gently. Getting on gives the second jump back; a jump off it is that second jump, straight up as usual.
	M.WALL_GRAVITY = 90
	M.WALL_MAX = 110
	M.FLIP_TIME = 0.5
	M.FLIP_LAND = 0.12
	M.WALK_FPS = 16
	M.IDLE_PERIOD = 1.5
	M.SETTLE_TIME = 0.1
	M.SPRING_K = 420
	M.SPRING_D = 14
	M.BELT = JS.ordered({x = -2, y = -5}, {"x", "y"})
	M.RELOAD_PATH = JS.arr({[0] = JS.arr({[0] = 0, "rest", length = 2}), JS.arr({[0] = 0.12, "well", length = 2}), JS.arr({[0] = 0.18, "well", length = 2}), JS.arr({[0] = 0.38, "belt", length = 2}), JS.arr({[0] = 0.45, "belt", length = 2}), JS.arr({[0] = 0.6, "well", length = 2}), JS.arr({[0] = 0.68, "wellUp", length = 2}), JS.arr({[0] = 0.8, "handle", length = 2}), JS.arr({[0] = M_combat_weapons.RELOAD_EVENTS.rack, "handleBack", length = 2}), (JS.arr({[0] = 1, "rest", length = 2})), length = 10})
	M.SHELL_PATH = JS.arr({[0] = JS.arr({[0] = 0, "well", length = 2}), JS.arr({[0] = 0.3, "belt", length = 2}), JS.arr({[0] = 0.42, "belt", length = 2}), JS.arr({[0] = 0.72, "well", length = 2}), JS.arr({[0] = 0.82, "wellUp", length = 2}), (JS.arr({[0] = 1, "well", length = 2})), length = 6})
	M.FIRST_SHELL_PATH = JS.concat(JS.arr({[0] = JS.arr({[0] = 0, "rest", length = 2}), length = 1}), M.SHELL_PATH:slice(1))
	M.NO_RACK_PATH = JS.concat(M.RELOAD_PATH:slice(0, 7), JS.arr({[0] = JS.arr({[0] = 1, "rest", length = 2}), length = 1}))
	M.HELD = JS.ordered({shell = M_combat_gunart.part(nil, JS.arr({[0] = "yrrr", "yRRr", length = 2}), M_combat_gunart.GUN_PAL), round = M_combat_gunart.part(nil, JS.arr({[0] = "yyyW", length = 1}), M_combat_gunart.GUN_PAL), loader = M_combat_gunart.part(nil, JS.arr({[0] = ".yyy.", "yhyhy", ".yyy.", length = 3}), M_combat_gunart.GUN_PAL)}, {"shell", "round", "loader"})
	M.EYES_X = JS.arr({[0] = 15, 20, length = 2})
	M.SKIN = "rgb(249, 226, 219)"
	M.LID = "rgb(24, 22, 22)"
	-- bare fists here are quicker than in the main game: a brawler's jab, barely a breath between punches
	M.ARENA_FISTS = JS.assign(JS.ordered({}, {}), M_combat_melee.FISTS, JS.ordered({time = 0.24, jabRest = 0.03, hookRest = 0.15}, {"time", "jabRest", "hookRest"}))
	M.STANCE_HEIGHT = 5
	-- Bare-hand guard (body-local, facing right): right fist forward at chest
	-- height, left a little lower and back.
	M.FIST_GUARD = JS.ordered({R = JS.ordered({x = 6, y = -11}, {"x", "y"}), L = JS.ordered({x = -2, y = -8}, {"x", "y"})}, {"R", "L"})
	M.lerpPt = function(_, a, b, k) return {x = (a.x or 0/0) + ((b.x or 0/0) - (a.x or 0/0)) * (k or 0/0), y = (a.y or 0/0) + ((b.y or 0/0) - (a.y or 0/0)) * (k or 0/0)} end
	-- The thrust effect's 3 frames: rows across the thrust (keyed by v, px off its
	-- line), each a list of [from, to, colour] bars along it (0 = back, 1 = tip).
	M.TW = "#f4fbff"
	M.TC = "#a8e6fb"
	M.TB = "#6cd0f2"
	M.THRUST_FRAMES = JS.arr({[0] = G.Object:fromEntries((JS.arr({[0] = JS.arr({[0] = -3, 0.02, 0.38, 2, length = 4}), JS.arr({[0] = -2, 0.18, 0.62, 0.42, length = 4}), JS.arr({[0] = -1, 0.35, 0.88, 0.5, length = 4}), JS.arr({[0] = 0, 0.56, 1, 0.62, length = 4}), JS.arr({[0] = 1, 0.3, 0.9, 0.48, length = 4}), JS.arr({[0] = 2, 0.12, 0.66, 0.44, length = 4}), (JS.arr({[0] = 3, 0, 0.42, 2, length = 4})), length = 7})):map(function(_, _p1)
			local v, back, tip, white = _p1[0], _p1[1], _p1[2], _p1[3]
			return JS.arr({[0] = v, (JS.arr({[0] = JS.arr({[0] = white, tip, M.TW, length = 3}), (JS.arr({[0] = back, white, ((if math.abs((v or 0/0)) >= 3 then M.TB else M.TC)), length = 3})), length = 2})), length = 2})
		end)), {[-2] = JS.arr({[0] = JS.arr({[0] = 0.22, 0.6, M.TC, length = 3}), length = 1}), [-1] = JS.arr({[0] = JS.arr({[0] = 0.4, 0.88, M.TW, length = 3}), (JS.arr({[0] = 0.12, 0.4, M.TC, length = 3})), length = 2}), [0] = JS.arr({[0] = JS.arr({[0] = 0.2, 1, M.TW, length = 3}), (JS.arr({[0] = 0, 0.2, M.TC, length = 3})), length = 2}), [1] = JS.arr({[0] = JS.arr({[0] = 0.28, 0.78, M.TW, length = 3}), (JS.arr({[0] = 0.18, 0.28, M.TC, length = 3})), length = 2}), [2] = JS.arr({[0] = JS.arr({[0] = 0.3, 0.62, M.TC, length = 3}), length = 1})}, (JS.ordered({[0] = JS.arr({[0] = JS.arr({[0] = 0.34, 1, M.TW, length = 3}), length = 1}), [1] = JS.arr({[0] = JS.arr({[0] = 0.34, 0.74, M.TW, length = 3}), (JS.arr({[0] = 0.04, 0.09, M.TW, length = 3})), length = 2})}, {0, 1})), length = 3})
	M.smooth = function(_, t) return (t or 0/0) * (t or 0/0) * (3 - 2 * (t or 0/0)) end
	M.wrapAngle = function(_, a) return math.atan2(math.sin((a or 0/0)), math.cos((a or 0/0))) end
	-- Draw hand `name` with its anchor pixel on (x, y) of the current transform (as the main game does).
	-- The hands are those of whoever's being drawn (see Fighter.draw).
	M.handSet = M_combat_gunart.HANDS
	-- Recolour the character art: shirt and hair shift hue - or, with a skin, drawn in that skin (see skins.js). Also a
	-- blinking head and white copies of everything for the hit flash. (Each look made once, and shared.)
	M.PARTS = JS.arr({[0] = "head", "body", "legL", "legR", "backHead", "backBody", "backLegL", "backLegR", length = 8})
	M.LOOKS = G.Map.new()
	-- A game as a fighter sees it, but with no effects or flashes of its own (see coast).
	M.QUIET = G.Proxy.new({}, {
			get = function(_)
			return function(_)
			end
		end,
		})
	M.quietGame = function(_, g)
			if g.quiet == nil then
				g.quiet = G.Object:create(g, {
					fx = {value = M.QUIET},
					lights = {value = M.QUIET},
					kick = {
					value = function(_)
				end,
				},
				})
			end
			local _t1 = g.quiet
			return _t1
		end
end
return hoist, run
end
