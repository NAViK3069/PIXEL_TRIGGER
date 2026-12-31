-- arena/fighter.js, part 1 of 3: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/fighter.js"]
local M_combat_melee = R["combat/melee.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_combat_weapons = R["combat/weapons.js"]
local M_combat_gunart = R["combat/gunart.js"]
local M_arena_skins = R["arena/skins.js"]
local M_arena_archery = R["arena/archery.js"]
local M_arena_void = R["arena/void.js"]
local M_arena_flame = R["arena/flame.js"]
local M_arena_skillfx = R["arena/skillfx.js"]
local M_arena_goldfx = R["arena/goldfx.js"]
local function hoist()
	-- The same little run of random numbers for the same seed: online, a shot's spread comes out alike
	-- on the player's screen and on the host's (see Fighter.shoot, shotSeed in online.js).
	M.seeded = function(self, seed)
		local a = JS.shr(JS.imul((seed or 0/0), 2654435761), 0)
		return function(_)
			a = JS.shr(a + 1831565813, 0)
			local t = JS.imul(JS.bxor(a, JS.shr(a, 15)), JS.bor(1, a))
			t = JS.bxor(t + JS.imul(JS.bxor(t, JS.shr(t, 7)), JS.bor(61, t)), t)
			return JS.shr(JS.bxor(t, JS.shr(t, 14)), 0) / 4294967296
		end
	end

	M.reloadPose = function(self, from, to, k)
		if from == "rest" and to == "rest" then
			return "support"
		end
		if to == "barrel" then
			return (if (k or 0/0) > 0.6 then "support" else "open")
		end
		if from == "barrel" then
			return (if to == "barrel" then "support" else (if (k or 0/0) > 0.9 then "support" else "open"))
		end
		if to == "handle" then
			return (if (k or 0/0) > 0.7 then "grab" else "open")
		end
		if from == "handle" then
			return "grab"
		end
		if from == "handleBack" then
			return (if (k or 0/0) < 0.25 then "grab" else (if (k or 0/0) > 0.9 then "support" else "open"))
		end
		if to == "rest" then
			return (if (k or 0/0) > 0.9 then "support" else "open")
		end
		if from == "rest" then
			return (if (k or 0/0) < 0.15 then "support" else "open")
		end
		return "open"
	end

	M.drawHand = function(self, ctx, name, x, y)
		local h = M.handSet[name]
		ctx:drawImage(h.img, (x or 0/0) - (h.at.x or 0/0) - 1, (y or 0/0) - (h.at.y or 0/0) - 1)
	end

	-- The hands recoloured like a fighter's skin (a washed-out fighter - the
	-- training dummies - has hands as grey as its face).
	M.tintedHands = function(self, hue, sat)
		local out = {}
		do
			for k, h in JS.entriesOf(M_combat_gunart.HANDS) do
				local c, g
				do
					local _t1 = M_engine_pixel.makeCanvas(nil, h.img.width, h.img.height)
					c = _t1[0]
					g = _t1[1]
				end
				g.filter = "hue-rotate(" .. JS.str(hue) .. "deg) saturate(" .. JS.str(sat) .. ")"
				g:drawImage(h.img, 0, 0)
				out[k] = JS.assign({}, h, {img = c})
			end
		end
		return out
	end

	M.tinted = function(self, images, hue, sat, skin, teamHue)
		if sat == nil then
			sat = 1
		end
		if skin == nil then
			skin = nil
		end
		local key = JS.str(hue) .. "|" .. JS.str(sat) .. "|" .. JS.str(skin and skin.key) .. "|" .. JS.str(teamHue)
		do
		local _t1 = M.LOOKS:get(key)
			if (_t1 and _t1.images) == images then
				return M.LOOKS:get(key).out
			end
		end
		local out = (if skin and skin ~= 0 and skin ~= "" then M_arena_skins.skinParts(nil, images, skin, teamHue) else {})
		if not (skin and skin ~= 0 and skin ~= "") then
			do
				for _, k in JS.nextItem, M.PARTS, -1 do
					if not (images[k] and images[k] ~= 0 and images[k] ~= "") then
						continue
					end
					local c, g
					do
						local _t2 = M_engine_pixel.makeCanvas(nil, images[k].width, images[k].height)
						c = _t2[0]
						g = _t2[1]
					end
					g.filter = (if hue and hue ~= 0 and hue ~= "" then "hue-rotate(" .. JS.str(hue) .. "deg) saturate(" .. JS.str(sat) .. ")" else "none")
					g:drawImage(images[k], 0, 0)
					out[k] = c
				end
			end
		end
		local b, bg
		do
			local _t2 = M_engine_pixel.makeCanvas(nil, 32, 32)
			b = _t2[0]
			bg = _t2[1]
		end
		bg:drawImage(out.head, 0, 0)
		-- (a drawn look's lids are its own skin: the cheek under the eye)
		local cheek = (if JS.truthy(skin and skin.art) and out.head and out.head ~= 0 and out.head ~= "" then out.head:getContext("2d"):getImageData(M.EYES_X[0], 17, 1, 1).data else nil)
		for _, ex in JS.nextItem, M.EYES_X, -1 do
			bg.fillStyle = (if JS.truthy(cheek and cheek[3]) then "rgb(" .. JS.str(cheek[0]) .. ", " .. JS.str(cheek[1]) .. ", " .. JS.str(cheek[2]) .. ")" else M.SKIN)
			bg:fillRect(ex, 14, 2, 3)
			bg.fillStyle = M.LID
			bg:fillRect(ex, 15, 2, 1)
		end
		out.headBlink = b
		do
			for _, k in JS.nextItem, M.PARTS, -1 do
				if not (out[k] and out[k] ~= 0 and out[k] ~= "") then
					continue
				end
				local w, wg
				do
					local _t3 = M_engine_pixel.makeCanvas(nil, 32, 32)
					w = _t3[0]
					wg = _t3[1]
				end
				wg:drawImage(out[k], 0, 0)
				wg.globalCompositeOperation = "source-atop"
				wg.fillStyle = "#ffffff"
				wg:fillRect(0, 0, 32, 32)
				do
					local _t4 = JS.str(k) .. "W"
					out[_t4] = w
				end
			end
		end
		out.headBlinkW = out.headW
		M.LOOKS:set(key, {images = images, out = out})
		return out
	end

	M.Fighter = JS.class("Fighter")
	M.Fighter.ctor = function(self, game_, images, opts)
		self.game = game_
		G.Object:assign(self, opts)
		self.images = images
		self.parts = M.tinted(nil, images, (if opts.hue ~= nil then opts.hue else 0), (if opts.sat ~= nil then opts.sat else 1), M_arena_skins.skinOf(nil, opts.skin), opts.teamHue)
		self.hands = (if (if opts.sat ~= nil then opts.sat else 1) ~= 1 then M.tintedHands(nil, (if opts.hue ~= nil then opts.hue else 0), opts.sat) else M_combat_gunart.HANDS)
		self.wins = 0
		self.kills = 0
		self.deaths = 0
		self:reset(0, 0)
	end

	-- put on another look (training: the wardrobe)
	M.Fighter.prototype.setSkin = function(self, key)
		self.skin = key
		self.parts = M.tinted(nil, self.images, (if self.hue ~= nil then self.hue else 0), (if self.sat ~= nil then self.sat else 1), M_arena_skins.skinOf(nil, key), self.teamHue)
	end

	M.Fighter.prototype.reset = function(self, x, y)
		G.Object:assign(self, {
				x = x,
				y = y,
				vx = 0,
				vy = 0,
				facing = 1,
				aim = 0,
				aimTarget = nil,
				hp = 300,
				alive = true,
				padT = 0,
				flipT = -1,
				flipDir = 1,
				exposeT = 0,
				swordsOut = false,
				stamina = 100,
				staminaRest = 0,
				winded = false,
				sprinting = false,
				rollCool = 0,
				rollCrouch = 0,
				sq = 0,
				sqV = 0,
				hook = nil,
				charges = 2,
				hookGap = 0,
				trail = JS.arr({length = 0}),
				cuts = JS.arr({length = 0}),
				skillCD = 0,
				boostT = 0,
				cloak = nil,
				lunge = nil,
				fade = nil,
				veil = nil,
				decoy = nil,
				decoyLife = 0,
				bow = nil,
				mura = nil,
				blaze = nil,
				gal = nil,
				summon = nil,
				lockOn = nil,
				barrier = nil,
				guardT = 0,
				card = nil,
				allyCard = nil,
				powered = nil,
				hackCast = nil,
				hackedT = 0,
				sande = nil,
				batCast = nil,
				deflect = nil,
				shield = 0,
				onGround = false,
				onLadder = false,
				ladderCool = 0,
				coyote = 0,
				jumpBuf = 0,
				airJumps = 1,
				wall = nil,
				wallGrabs = 1,
				wraith = nil,
				chidori = nil,
				octo = nil,
				steal = nil,
				stolen = nil,
				phase = nil,
				jump = nil,
				riftCool = 0,
				dropT = 0,
				fang = nil,
				aurum = nil,
				reap = nil,
				ea = nil,
				xc = nil,
				jc = nil,
				jamT = 0,
				adaptCast = nil,
				adapted = JS.arr({length = 0}),
				lastHarm = nil,
				adaptTurns = 0,
				adaptPop = nil,
				heldT = 0,
				roarCast = nil,
				fearT = 0,
				fearX = 0,
				truck = nil,
				iceT = 0,
				iceDir = 0,
				guan = nil,
				roll = nil,
				flash = 0,
				hurtT = 9,
				animT = 0,
				frame = 0,
				climbT = 0,
				state = "idle",
				settle = 0,
				pose = {legL = JS.arr({[0] = 0, 0, length = 2}), legR = JS.arr({[0] = 0, 0, length = 2}), body = 0, head = 0, headX = 0},
				blinkIn = 1 + math.random() * 3,
				blinkLeft = 0,
				tilt = 0,
				triggerHeld = false,
				crouch = false,
				gun = nil,
				grenades = 1,
				grenadeCD = 0,
				killer = nil,
				deadT = 0,
				corpse = nil,
				lastFireT = 9,
				slot = 2,
				melee = M_combat_melee.MeleeWeapon.new(M.ARENA_FISTS),
				slashes = JS.arr({length = 0}),
				nade = "frag",
				quick = nil,
				throwT = -1,
				airRoll = true,
			})
		local L
		do
			local _t1 = self.game.loadout and self.game.loadout(self.game)
			L = (if _t1 ~= nil then _t1 else {gun = "m9", ammo = 36, grenades = 1, hp = 300})
		end
		do
			local _t1 = L.hp
			self.hp = _t1
			self.maxHp = _t1
		end
		self.grenades = L.grenades
		if L.gun and L.gun ~= 0 and L.gun ~= "" then
			self:give(L.gun, L.ammo)
		end
		self.slot = (if self.gun then 2 else 1)
	end

	-- The gun in slot n (just 2: one gun at a time), the one in hand, and
	-- which slot a gun goes in.
	M.Fighter.prototype.gunIn = function(self, n) return (if n == 2 then self.gun else nil) end

	M.Fighter.prototype.get_weapon = function(self) return self:gunIn(self.slot) end

	M.Fighter.prototype.slotFor = function(self, def) return 2 end

	-- the gun, while it has ammo
	M.Fighter.prototype.bestGun = function(self)
		local w = self.gun
		return (if w and ((w.ammo or 0/0) > 0 or (w:get_reserve() or 0/0) > 0) then w else nil)
	end

	-- What's in hand: the melee weapon (slot 1), the gun (2), or nothing (slot 3: a grenade).
	M.Fighter.prototype.get_held = function(self) return (if self.slot == 1 then self.melee else self:get_weapon()) end

	M.Fighter.prototype.get_meleeOut = function(self) return self.slot == 1 end

	M.Fighter.prototype.aimOrigin = function(self) return {x = self.x, y = (self.y or 0/0) - 9 + (if self.crouch then 3 else 0)} end

	-- Take out slot n (1 melee, 2 the gun, 3 grenades); the gun goes on the back (a pistol on the hip).
	M.Fighter.prototype.select = function(self, n)
		if n == self.slot or (n or 0/0) < 1 or (n or 0/0) > 3 or n == 2 and not self.gun or n == 3 and (self.grenades or 0/0) <= 0 then
			return false
		end
		do
		local _t1 = self:get_weapon()
			if _t1 and _t1:get_reloading() then
				self:get_weapon():cancelReload()
			end
		end
		self.slot = n
		self.quick = nil
		self.settle = 0.1
		local h = self:get_held()
		if h and h ~= 0 and h ~= "" then
			h.drawT = 0.25
		end
		if n == 2 then
			self.tilt = (-1.1)
		end
		return true
	end

	-- Pick up / swap a melee weapon (def) into slot 1; returns the one it replaced (not fists).
	M.Fighter.prototype.giveMelee = function(self, def)
		local old = (if self.melee.def.fists and self.melee.def.fists ~= 0 and self.melee.def.fists ~= "" then nil else self.melee)
		self.melee = M_combat_melee.MeleeWeapon.new(def)
		self.melee.drawT = 0.25
		return old
	end

	-- Knocked out of the hands (or dropped): the gun's gone, out comes the melee weapon.
	M.Fighter.prototype.dropGun = function(self)
		local w = self:get_weapon()
		if not w then
			return nil
		end
		if w.def.skillGun and w.def.skillGun ~= 0 and w.def.skillGun ~= "" then
			if self.game.aurumOff then
				self.game.aurumOff(self.game, self)
			end
			return nil
		end
		self.gun = nil
		self.slot = 1
		return w
	end

	M.Fighter.prototype.get_h = function(self) return (if self.roll and self.roll ~= 0 and self.roll ~= "" then 14 else (if self.crouch then 22 else 28)) end

	M.Fighter.prototype.get_box = function(self) return {l = (self.x or 0/0) - 5, r = (self.x or 0/0) + 5, t = (self.y or 0/0) - (self:get_h() or 0/0), b = self.y} end

	-- How much a gun kicks and wanders, by how you're standing: steadiest down low, a little more on the move, more
	-- at a run, most in the air. (A target lock steadies any of it.)
	M.Fighter.prototype.get_stanceKick = function(self)
		local m = (if not self.onGround and not self.onLadder then 1.6 else (if self.crouch then 0.7 else (if self.sprinting then 1.4 else (if math.abs((self.vx or 0/0)) > 25 then 1.15 else 1))))
		return m * (if self.lockOn then 0.65 else 1)
	end

	-- What a bullet at (x, y) hits: the head (the whole head, as it is under the hair: 16 wide, 15 high, up to
	-- 27 over the feet), the body, or nothing (rolling: just the ball).
	M.Fighter.prototype.hitPart = function(self, x, y)
		local dx = ((x or 0/0) - (self.x or 0/0)) * (self.facing or 0/0)
		if self.vanish and self.vanish ~= 0 and self.vanish ~= "" or self:get_phantom() or self.wraith or self.phase or self.jump and self.jump ~= 0 and self.jump ~= "" or self:get_shade() then
			return nil
		end
		if self.roll and self.roll ~= 0 and self.roll ~= "" then
			return (if math.abs(dx) <= 7 and (y or 0/0) > (self.y or 0/0) - 14 and (y or 0/0) <= (self.y or 0/0) then "body" else nil)
		end
		local d = (if self.crouch then 5 else 0)
		if dx >= (-8) and dx <= 7 and (y or 0/0) >= (self.y or 0/0) - 27 + d and (y or 0/0) < (self.y or 0/0) - 12 + d then
			return "head"
		end
		if math.abs(dx) <= 6 and (y or 0/0) >= (self.y or 0/0) - 12 + d and (y or 0/0) <= (self.y or 0/0) then
			return "body"
		end
		return nil
	end

	-- the middle of the body (for aiming at)
	M.Fighter.prototype.get_center = function(self) return {x = self.x, y = (self.y or 0/0) - (if self.roll and self.roll ~= 0 and self.roll ~= "" then 7 else 12)} end

	-- ---------- weapons ----------
	M.Fighter.prototype.give = function(self, key, ammo)
		local def = self.game.weapons[key]
		if not (def and def ~= 0 and def ~= "") then
			return nil
		end
		-- into slot 2, in place of whatever gun was there - whatever's in hand stays in hand
		local w = M_combat_weapons.Weapon.new(def)
		local n = 2
		local left = ammo
		w.ammoSource = {
				count = function(_) return left end,
				take = function(_, c, k)
				local t = math.min((k or 0/0), (left or 0/0))
				left = (left or 0/0) - t
				return t
			end,
				give = function(_, c, k) left = JS.add(left, k) end,
			}
		self.gun = w
		if n == self.slot then
			self.tilt = (-1.1)
		end
		return w
	end

	-- The gun's pivot (chest height, a pixel ahead of the body) - where shots are traced from.
	M.Fighter.prototype.get_shoulder = function(self) return {x = JS.add(self.x, self.facing), y = (self.y or 0/0) - 9 + (self.pose.body or 0/0)} end

	M.Fighter.prototype.gunPose = function(self)
		local w = self:get_held()
		-- a melee weapon sits in its stance facing the way you face, and only
		-- swings round to the aim while it attacks (engage)
		local front = (if (self.facing or 0/0) > 0 then 0 else 3.141592653589793)
		local stance = self:get_meleeOut()
		local base = (if stance then front + (M.wrapAngle(nil, (self.aim or 0/0) - front) or 0/0) * (w.engage or 0/0) else self:zeroAim())
		local a = (base or 0/0) - ((w.climb or 0/0) * (self:get_stanceKick() or 0/0) + (self.tilt or 0/0) or 0/0) * (self.facing or 0/0)
		-- (a reverse grip is held further out, so the blade hangs clear in front of the body)
		local reach = 4 - (w.recoil or 0/0) - (if JS.truthy(JS.get(w, "reloading", "get_reloading")) then 1 else 0) + (if w.def.reverse and w.def.reverse ~= 0 and w.def.reverse ~= "" then 3 else 0)
		local rest = (if w.def.restHeight ~= nil then w.def.restHeight else 5)
		local h = (if stance then (rest or 0/0) + (9 - (rest or 0/0)) * (w.engage or 0/0) else 9)
		local px = JS.add(self.x, self.facing)
		local py = (self.y or 0/0) - (h or 0/0) + (self.pose.body or 0/0)
		local flip = (self.facing or 0/0) * (if stance and JS.truthy(JS.get(w, "flipped", "get_flipped")) then -1 else 1)
		-- (a reverse grip: the fist goes out along the aim, whichever way the blade's turned in it)
		local out = (if w.def.reverse and w.def.reverse ~= 0 and w.def.reverse ~= "" then base else a)
		return {x = (px or 0/0) + math.cos((out or 0/0)) * reach, y = (py or 0/0) + math.sin((out or 0/0)) * reach, a = a, base = base, flip = flip}
	end

	M.Fighter.prototype.enterGun = function(self, ctx, g, x, y)
		if x == nil then
			x = g.x
		end
		if y == nil then
			y = g.y
		end
		ctx:save()
		ctx:translate(x, y)
		ctx:rotate(g.a)
		ctx:scale(1, g.flip)
	end

	M.Fighter.prototype.gunPoint = function(self, g, pt)
		local grip = self:get_held().art.points.grip
		local lx = (pt.x or 0/0) - (grip.x or 0/0)
		local ly = ((pt.y or 0/0) - (grip.y or 0/0)) * (g.flip or 0/0)
		local c = math.cos((g.a or 0/0))
		local s = math.sin((g.a or 0/0))
		return {x = ((g.x or 0/0) + lx * c or 0/0) - ly * s, y = ((g.y or 0/0) + lx * s or 0/0) + ly * c}
	end

	M.Fighter.prototype.gunDir = function(self, g, dx, dy)
		local ly = (dy or 0/0) * (g.flip or 0/0)
		local c = math.cos((g.a or 0/0))
		local s = math.sin((g.a or 0/0))
		return {x = (dx or 0/0) * c - ly * s, y = (dx or 0/0) * s + ly * c}
	end

	M.Fighter.prototype.bodyPoint = function(self, x, y, pt) return {x = JS.add(x, (if (self.facing or 0/0) < 0 then 1 - (pt.x or 0/0) else pt.x)), y = JS.add(JS.add(y, pt.y), self.pose.body)} end

	M.Fighter.prototype.get_handlePoint = function(self)
		local art = self:get_weapon().art
		return (if art.points.handle ~= nil then art.points.handle else art.points.support)
	end

	M.Fighter.prototype.breakPoint = function(self, pt)
		local w = self:get_weapon()
		local h = w.art.hinge
		local a = w:get_openAngle()
		if not (h and h ~= 0 and h ~= "") or not (a and a ~= 0 and a == a) then
			return pt
		end
		local dx = (pt.x or 0/0) - (h.x or 0/0)
		local dy = (pt.y or 0/0) - (h.y or 0/0)
		local c = math.cos((a or 0/0))
		local s = math.sin((a or 0/0))
		return {x = ((h.x or 0/0) + dx * c or 0/0) - dy * s, y = ((h.y or 0/0) + dx * s or 0/0) + dy * c}
	end

	-- Converge the barrel on the point aimed at, unless it's right by the gun.
	M.Fighter.prototype.zeroWeight = function(self)
		local t = self.aimTarget
		local w = self:get_weapon()
		if not (t and t ~= 0 and t ~= "") or not w then
			return 0
		end
		local o = self:get_shoulder()
		local d = JS.hypot((t.x or 0/0) - (o.x or 0/0), (t.y or 0/0) - (o.y or 0/0))
		local near = 4 + ((w:get_muzzle().x or 0/0) - (w.art.points.grip.x or 0/0)) + 16
		local k = math.max(0, math.min(1, (d - near) / 48))
		return k * k * (3 - 2 * k)
	end

	M.Fighter.prototype.zeroAim = function(self)
		local t = self.aimTarget
		local w = self:get_weapon()
		local k = self:zeroWeight()
		if not (t and t ~= 0 and t ~= "") or not w or (k or 0/0) <= 0 then
			return self.aim
		end
		local L = ((w:get_muzzle().y or 0/0) - (w.art.points.grip.y or 0/0)) * (self.facing or 0/0)
		local reach = 4 - (w.recoil or 0/0) - (if w:get_reloading() then 1 else 0)
		local px = JS.add(self.x, self.facing)
		local py = (self.y or 0/0) - 9 + (self.pose.body or 0/0)
		local a = self.aim
		for i = 0, 1 do
			local dx = (t.x or 0/0) - ((px or 0/0) + math.cos((a or 0/0)) * reach or 0/0)
			local dy = (t.y or 0/0) - ((py or 0/0) + math.sin((a or 0/0)) * reach or 0/0)
			local D = JS.hypot(dx, dy)
			if D <= math.abs(L) + 1 then
				return self.aim
			end
			a = math.atan2(dy, dx) - math.asin(L / D)
		end
		return (self.aim or 0/0) + (M.wrapAngle(nil, (a or 0/0) - (self.aim or 0/0)) or 0/0) * (k or 0/0)
	end

	M.Fighter.prototype.shotDir = function(self, g, m)
		local t = self.aimTarget
		local k = self:zeroWeight()
		if not (t and t ~= 0 and t ~= "") or (k or 0/0) <= 0 then
			return g.a
		end
		local a = math.atan2((t.y or 0/0) - (m.y or 0/0), (t.x or 0/0) - (m.x or 0/0))
		if math.cos(a - (g.a or 0/0)) <= 0.6 then
			return g.a
		end
		a = a + ((g.a or 0/0) - (g.base or 0/0)) * 0.35
		return (g.a or 0/0) + (M.wrapAngle(nil, a - (g.a or 0/0)) or 0/0) * (k or 0/0)
	end

	-- ---------- each frame ----------
	-- c: { move (-1..1), up, down, jump (pressed), jumpHeld, sprint, fire, aim, target, reload, roll, melee, grenade }
	M.Fighter.prototype.update = function(self, dt, c)
		local L = self.game.level
		self.flash = (self.flash or 0/0) - (dt or 0/0)
		self.hurtT = (self.hurtT or 0/0) + (dt or 0/0)
		self.grenadeCD = (self.grenadeCD or 0/0) - (dt or 0/0)
		self.lastFireT = (self.lastFireT or 0/0) + (dt or 0/0)
		self.rollCool = (self.rollCool or 0/0) - (dt or 0/0)
		self.exposeT = (self.exposeT or 0/0) - (dt or 0/0)
		do
		local _t2 = (self.flipT or 0/0) >= 0
		if _t2 then
			self.flipT = (self.flipT or 0/0) + (dt or 0/0) / 0.5
			local _t1 = self.flipT
			_t2 = (_t1 or 0/0) >= 1
		end
			if _t2 then
				self.flipT = -1
			end
		end
		if not self.alive then
			return self:updateCorpse(dt)
		end
		-- going through a rift, as light: carried along the path (see main.js: updateRifts), nothing else till it's out
		if self.jump and self.jump ~= 0 and self.jump ~= "" then
			self.vy = 0
			self.vx = 0
			self.onLadder = false
			self.roll = nil
			self.wall = nil
			do
				local _t4 = (dt or 0/0)
				local _t3 = self.game.cdRate and self.game.cdRate(self.game)
				self.skillCD = (self.skillCD or 0/0) - _t4 * ((if _t3 ~= nil then _t3 else 1) or 0/0)
			end
			-- (a Sandevistan going: it runs on in there - the trip through is in its own time, and it ends when it ends,
			-- not held while the world waits: see main.js, updateRifts)
			if self.sande and self.sande ~= 0 and self.sande ~= "" then
				self:updateSande(dt, {skill = false})
			end
			return
		end
		if self.beamT ~= nil then
			self.beamT = JS.add(self.beamT, dt)
		end
		-- the spawn shield: running down, and gone the moment you attack
		if (self.shield or 0/0) > 0 then
			self.shield = (if c.fire and c.fire ~= 0 and c.fire ~= "" or c.melee and c.melee ~= 0 and c.melee ~= "" or c.grenade and c.grenade ~= 0 and c.grenade ~= "" or c.skill and c.skill ~= 0 and c.skill ~= "" then 0 else (self.shield or 0/0) - (dt or 0/0))
		end
		if (self.hurtT or 0/0) > 4 and (self.hp or 0/0) < (self.maxHp or 0/0) and not (self.isDecoy and self.isDecoy ~= 0 and self.isDecoy ~= "") and self.game.regen ~= false then
			self.hp = math.min((self.maxHp or 0/0), ((self.hp or 0/0) + 15 * (dt or 0/0) or 0/0))
		end
		-- caught in someone's Sandevistan: no rolling out of it, no shooting, hitting, throwing or skills till it's over -
		-- but a Sandevistan of your own can be set off in it, and then you're out of it too - and it comes round as
		-- slowly as everything else
		local frozen = self:get_frozen()
		if frozen then
			self:noteHarm("skill:sande", "sande")
		end
		if self:get_sandeWalk() then
			-- the bar drained as fast as the Sandevistan's own (whoever's it is), held from filling back meanwhile
			local u = self.game.fighters:find(function(_, f) return (if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then f.sande else f.alive) end)
			local rate = (if u and u ~= 0 and u ~= "" then (u.sande.from or 0/0) / (u.sande.total or 0/0) else 38.46153846153846)
			self.stamina = math.max(0, (self.stamina or 0/0) - rate * (dt or 0/0))
			self.staminaRest = math.max((self.staminaRest or 0/0), 0.4)
		end
		if frozen then
			c = JS.assign({}, c, {
					roll = false,
					fire = false,
					melee = false,
					meleeHeld = false,
					grenade = false,
					throwWeapon = false,
					skill = not not (c.skill and c.skill ~= 0 and c.skill ~= "") and self:get_usingSkill() == "sande",
				})
		end
		-- the chidori in someone: the two of you held there till it's done - no jumping, rolling, walking or climbing out
		-- of it, either of you (heldT: the one it's in - see main.js, chidoriHold)
		-- afraid (someone's roar): walking away from it, slowly, facing away - nothing else (no jumping, rolling, fighting,
		-- skills) till it wears off; and not on into the acid
		if (self.fearT or 0/0) > 0 then
			self.fearT = (self.fearT or 0/0) - (dt or 0/0)
			local dir
			do
				local _t3 = math.sign((self.x or 0/0) - (self.fearX or 0/0))
				dir = (if _t3 and _t3 ~= 0 and _t3 == _t3 then _t3 else self.facing)
			end
			c = JS.assign({}, c, {
					move = (if self:fearSafe(dir) then dir else 0),
					sprint = false,
					jump = false,
					jumpHeld = false,
					roll = false,
					fire = false,
					melee = false,
					meleeHeld = false,
					grenade = false,
					throwWeapon = false,
					skill = false,
					up = false,
					down = false,
					crouch = false,
					drop = false,
					aim = (if (dir or 0/0) > 0 then 0 else 3.141592653589793),
					target = nil,
				})
		end
		-- frozen solid (the ice truck's crash): held where it is, doing nothing at all; then the ice bursts and off they go
		if (self.iceT or 0/0) > 0 then
			self.iceT = (self.iceT or 0/0) - (dt or 0/0)
			c = JS.assign({}, c, {
					move = 0,
					sprint = false,
					jump = false,
					jumpHeld = false,
					roll = false,
					fire = false,
					melee = false,
					meleeHeld = false,
					grenade = false,
					throwWeapon = false,
					skill = false,
					up = false,
					down = false,
					crouch = false,
					drop = false,
					aim = nil,
					target = nil,
					pickup = false,
					reload = false,
				})
			if (self.iceT or 0/0) <= 0 then
				self.vx = (self.iceDir or 0/0) * 430
				self.vy = -300
				self.onGround = false
				if self.game.iceShatter then
					self.game.iceShatter(self.game, self)
				end
			end
		end
		-- the ice truck called: stood still for it - and once in it, driven (nothing in hand till you're out)
		local tk = self.truck
		if tk and tk ~= 0 and tk ~= "" and (tk.phase == "call" or tk.phase == "ride") then
			c = JS.assign({}, c, {
					move = 0,
					sprint = false,
					jump = false,
					jumpHeld = false,
					roll = false,
					fire = false,
					melee = false,
					meleeHeld = false,
					grenade = false,
					throwWeapon = false,
					up = false,
					down = false,
					crouch = false,
					drop = false,
					pickup = false,
				})
		end
		-- the bodhisattva risen: the click is its (guanFire), not your gun's; praying, held still
		local gn = self.guan
		if gn then
			c = JS.assign({}, c, {
					guanFire = c.fire,
					fire = false,
					melee = false,
					meleeHeld = false,
					grenade = false,
					throwWeapon = false,
					roll = false,
				}, (if gn.phase == "pray" then {move = 0, jump = false, jumpHeld = false, sprint = false} else {}))
		end
		if (self.heldT or 0/0) > 0 then
			self.heldT = (self.heldT or 0/0) - (dt or 0/0)
		end
		if (self.chidori and self.chidori.phase) == "stab" or (self.heldT or 0/0) > 0 then
			c = JS.assign({}, c, {
					move = 0,
					jump = false,
					jumpHeld = false,
					roll = false,
					sprint = false,
					up = false,
					down = false,
					crouch = false,
					drop = false,
				})
		end
		if c.aim ~= nil and c.aim ~= nil then
			if frozen then
				local d = math.atan2(math.sin((c.aim or 0/0) - (self.aim or 0/0)), math.cos((c.aim or 0/0) - (self.aim or 0/0)))
				self.aim = (self.aim or 0/0) + math.max((-9) * (dt or 0/0), math.min(9 * (dt or 0/0), d))
			else
				self.aim = c.aim
			end
		end
		self.aimTarget = (if frozen then nil else (if c.target ~= nil then c.target else nil))
		self._cursor = self.aimTarget
		local prey
		do
			local _t3 = self.lunge and self.lunge.v
			prey = (if _t3 ~= nil then _t3 else self.cloak and self.cloak.prey)
		end
		if JS.truthy(prey and prey.alive) then
			local s = self:seen(prey)
			self.aim = math.atan2((s.y or 0/0) - 14 - ((self.y or 0/0) - 9), (s.x or 0/0) - (self.x or 0/0))
		end
		self:lockAim()
		if not (self.roll and self.roll ~= 0 and self.roll ~= "") and not (self.jc and self.jc.phase ~= "stance") then
			local cs = math.cos((self.aim or 0/0))
			local f = (if cs > 0.15 then 1 else (if cs < (-0.15) then -1 else self.facing))
			if f ~= self.facing then
				self.facing = f
				self.settle = 0.1
			end
		end
		-- S tapped twice (or S + jump) on a catwalk drops through it (S alone crouches)
		if (c.drop and c.drop ~= 0 and c.drop ~= "" or c.down and c.down ~= 0 and c.down ~= "" and c.jump and c.jump ~= 0 and c.jump ~= "") and self.onGround and self:standingOnPlat() and not self:ladderBelow() then
			self.dropT = 0.22
			self.coyote = 0
			self.jumpBuf = 0
			c = JS.assign({}, c, {jump = false, crouch = false})
		elseif (self.dropT or 0/0) > 0 and c.down and c.down ~= 0 and c.down ~= "" then
			c = JS.assign({}, c, {jump = false})
		end
		if c.crouch and c.crouch ~= 0 and c.crouch ~= "" and self.onGround and not self.onLadder and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
			self.crouch = true
		elseif self.crouch and (self.rollCrouch or 0/0) <= 0 and self:room(28) then
			self.crouch = false
		end
		self.rollCrouch = (self.rollCrouch or 0/0) - (dt or 0/0)
		-- under a low ceiling there's no jumping (it would only push up into it)
		if self.crouch and not self:room(28) then
			c = JS.assign({}, c, {jump = false})
		end
		-- Stamina comes back the moment you stop running. Run it right out, though,
		-- and you're winded: a beat before it starts to refill, and no running
		-- until it's partly back (or you let go of run and go again).
		if self.winded and (not (c.sprint and c.sprint ~= 0 and c.sprint ~= "") or (self.stamina or 0/0) >= 30) then
			self.winded = false
		end
		self.sprinting = not not (c.sprint and c.sprint ~= 0 and c.sprint ~= "") and not not (c.move and c.move ~= 0 and c.move ~= "") and (self.stamina or 0/0) > 0 and not self.winded and not self.onLadder and not (self.roll and self.roll ~= 0 and self.roll ~= "") and not self.crouch
		self.boostT = math.max(0, (self.boostT or 0/0) - (dt or 0/0))
		if self.sprinting then
			if (self.boostT or 0/0) <= 0 and not (self.sande and self.sande ~= 0 and self.sande ~= "") then
				self.stamina = math.max(0, (self.stamina or 0/0) - 17 * (dt or 0/0) * (1 - 0.6 * (self:cardPower("blue") or 0/0)) * (if self.octo then 2 else 1))
			end
			if (self.stamina or 0/0) <= 0 then
				self:windOut()
			end
		else
			self.staminaRest = (self.staminaRest or 0/0) - (dt or 0/0)
			local _t3 = self.staminaRest
			if (_t3 or 0/0) <= 0 then
				self.stamina = math.min(100, ((self.stamina or 0/0) + 24 * (dt or 0/0) or 0/0))
			end
		end
		-- (rooted by a skill - the big swords, the shadow kill: no jumping out of it, not even a jump pressed a moment before)
		if self.jc or self.ea and self.ea.phase ~= "out" or self.xc and self.xc.phase ~= "out" or self.reap and self.reap ~= 0 and self.reap ~= "" and self.reap.phase ~= "out" or JS.truthy(self.fang and self.fang.dash) then
			c = JS.assign({}, c, {jump = false, jumpHeld = false, roll = false})
			self.jumpBuf = 0
		end
		self.coyote = (if self.onGround then 0.09 else (self.coyote or 0/0) - (dt or 0/0))
		self.jumpBuf = (if c.jump and c.jump ~= 0 and c.jump ~= "" then 0.12 else (self.jumpBuf or 0/0) - (dt or 0/0))
		self.dropT = (self.dropT or 0/0) - (dt or 0/0)
		-- ladders: grab one by pushing up / down in front of it
		local ladderHere = self:overLadder()
		self.ladderCool = (self.ladderCool or 0/0) - (dt or 0/0)
		if not self.onLadder and not self.octo and not self.steal and not (self.reap and self.reap ~= 0 and self.reap ~= "") and not self.ea and not self.xc and not self.jc and not self.guan and not (self.bow and not self.bow.fired) and ladderHere and (c.up and c.up ~= 0 and c.up ~= "" and self:ladderAt() and (self.ladderCool or 0/0) <= 0 or c.down and c.down ~= 0 and c.down ~= "" and not self.onGround or c.down and c.down ~= 0 and c.down ~= "" and self:ladderBelow()) and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
			self.onLadder = true
			self.x = (self.x or 0/0) + ((ladderHere.x or 0/0) - (self.x or 0/0)) * 0.6
			self.vx = 0
		end
		if self.onLadder and (not ladderHere or (self.jumpBuf or 0/0) > 0) then
			self.onLadder = false
			if (self.jumpBuf or 0/0) > 0 then
				self.vy = -232
				self.jumpBuf = 0
				self.ladderCool = 0.3
			end
		end
		-- wraith form: shooting, hitting, throwing or rolling isn't to be done in it - to try is to fall out of it, then and there
		if self.wraith then
			local w = self.wraith
			if not (c.fire and c.fire ~= 0 and c.fire ~= "") then
				w.held = false
			end
			w.age = (w.age or 0/0) + (dt or 0/0)
			do
			w.t = (w.t or 0/0) - (dt or 0/0)
			local _t4 = w.t
				if (_t4 or 0/0) <= 0 then
					self.wraith = nil
				elseif c.fire and c.fire ~= 0 and c.fire ~= "" and not w.held or c.melee and c.melee ~= 0 and c.melee ~= "" or c.grenade and c.grenade ~= 0 and c.grenade ~= "" or c.throwWeapon and c.throwWeapon ~= 0 and c.throwWeapon ~= "" or c.roll and c.roll ~= 0 and c.roll ~= "" then
					self.wraith = nil
					c = JS.assign({}, c, {fire = false, melee = false, meleeHeld = false, grenade = false, throwWeapon = false, roll = false})
				end
			end
		end
		-- dive roll (costs stamina)
		if c.roll and c.roll ~= 0 and c.roll ~= "" and not (self.roll and self.roll ~= 0 and self.roll ~= "") and not self.octo and not self.steal and not (self.reap and self.reap ~= 0 and self.reap ~= "") and not self.ea and not self.xc and not self.jc and not (self.bow and not self.bow.fired) and not self.mura and not self.blaze and not self.gal and not self.summon and not (self.deflect and self.deflect ~= 0 and self.deflect ~= "") and (self.onGround or self.airRoll) and not self.onLadder and (self.rollCool or 0/0) <= 0 and (self.stamina or 0/0) >= 20 then
			local dir = (if c.move and c.move ~= 0 and c.move ~= "" then math.sign((c.move or 0/0)) else self.facing)
			-- a roll gives a cloak away - unless there's a foe close by: then it stays
			-- hidden through the roll and comes up out of it stabbing them (roll past
			-- someone and it's their back)
			local k = self.cloak
			local near = (if k and not k.out and not k.used then self:foeNear(72) else nil)
			if near and near ~= 0 and near ~= "" then
				k.rollStab = near
			else
				self:uncloak()
			end
			if not self.onGround then
				self.airRoll = false
			end
			self.roll = {t = 0, dir = dir, spin = dir, trail = JS.arr({length = 0})}
			self.stamina = (self.stamina or 0/0) - 20
			if (self.stamina or 0/0) <= 0 then
				self:windOut()
			end
			self.quick = nil
			if self.onGround then
				self.game.fx:dust((self.x or 0/0) - (self.roll.dir or 0/0) * 4, self.y, 6)
			else
				self.game.fx:puff(self.x, (self.y or 0/0) - 8)
			end
		end
		do
			local _t6 = (dt or 0/0)
			local _t5 = self.game.cdRate and self.game.cdRate(self.game)
			self.skillCD = (self.skillCD or 0/0) - _t6 * ((if _t5 ~= nil then _t5 else 1) or 0/0)
		end
		if JS.truthy(self.game.noCooldown and self.game.noCooldown(self.game, self)) then
			self.skillCD = math.min((self.skillCD or 0/0), 0)
		end
		self:updateBuffs(dt, c)
		if (self.hackedT or 0/0) > 0 then
			self.hackedT = (self.hackedT or 0/0) - (dt or 0/0)
			c = JS.assign({}, c, {skill = false})
		end
		local sk = self:get_usingSkill()
		if sk == "grapple" then
			self:updateGrapple(dt, c)
		elseif sk == "cloak" then
			self:updateCloak(dt, c)
		elseif sk == "decoy" then
			self:updateDecoy(dt, c)
		elseif sk == "archery" then
			self:updateArchery(dt, c)
		elseif sk == "murasaki" then
			self:updateMurasaki(dt, c)
		elseif sk == "blaze" then
			self:updateBlaze(dt, c)
		elseif sk == "galaxy" then
			self:updateGalaxy(dt, c)
		elseif sk == "demon" then
			self:updateSummon(dt, c)
		elseif sk == "lock" then
			self:updateLock(dt, c)
		elseif sk == "shield" then
			self:updateBarrier(dt, c)
		elseif sk == "cards" then
			self:updateCard(dt, c)
		elseif sk == "hack" then
			self:updateHack(dt, c)
		elseif sk == "sande" then
			self:updateSande(dt, c)
		elseif sk == "vampire" then
			self:updateBats(dt, c)
		elseif sk == "deflect" then
			self:updateDeflect(dt, c)
		elseif sk == "chidori" then
			self:updateChidori(dt, c)
		elseif sk == "octo" then
			self:updateOcto(dt, c)
		elseif sk == "steal" then
			self:updateSteal(dt, c)
		elseif sk == "jumper" then
			self:updateJumper(dt, c)
		elseif sk == "fang" then
			self:updateFang(dt, c)
		elseif sk == "aurum" then
			self:updateAurum(dt, c)
		elseif sk == "reap" then
			self:updateReap(dt, c)
		elseif sk == "ea" then
			self:updateEa(dt, c)
		elseif sk == "excal" then
			self:updateExcal(dt, c)
		elseif sk == "judge" then
			self:updateJudge(dt, c)
		elseif sk == "adapt" then
			self:updateAdapt(dt, c)
		elseif sk == "roar" then
			self:updateRoar(dt, c)
		elseif sk == "truck" then
			self:updateTruck(dt, c)
		elseif sk == "guanyin" then
			self:updateGuan(dt, c)
		end
		if self.jc or self.reap and self.reap ~= 0 and self.reap ~= "" and self.reap.phase ~= "out" or self.ea and self.ea.phase ~= "out" or self.xc and self.xc.phase ~= "out" then
			c = JS.assign({}, c, {move = 0, jump = false, sprint = false, up = false, down = false, crouch = false})
		end
		-- a skill taken: once it's been used and is over (or it's been held too long unused), back to taking them
		local st = self.stolen
		if st then
			st.t = (st.t or 0/0) + (dt or 0/0)
			if (self.skillCD or 0/0) > 0 or self:get_skillBusy() then
				st.used = true
			end
			do
			local _t6 = st.used
			if not _t6 then
				st.left = (st.left or 0/0) - (dt or 0/0)
				local _t5 = st.left
				_t6 = (_t5 or 0/0) <= 0
			end
				if _t6 and not self:get_skillBusy() then
					self.stolen = nil
					do
						local _t7 = M.SKILL_CD[st.skill]
						local _t8 = ((if _t7 ~= nil then _t7 else 14) or 0/0) * 1.15
						self.stealWait = _t8
						self.skillCD = _t8
					end
				end
			end
		end
		if (self.hook and self.hook.state) ~= "on" and JS.len(self.trail) and JS.len(self.trail) ~= 0 and JS.len(self.trail) ~= "" then
			self.trail:pop()
		end
		local reeling = (self.hook and self.hook.state) == "on"
		self:updateWall(c, reeling)
		if self.roll and self.roll ~= 0 and self.roll ~= "" then
			self.roll.t = (self.roll.t or 0/0) + (dt or 0/0) / 0.4
			self.vx = (self.roll.dir or 0/0) * 250 * (1 - 0.6 * (self.roll.t or 0/0))
			self.roll.trail:unshift({x = self.x, y = self.y, t = self.roll.t})
			JS.setLength(self.roll.trail, math.min((JS.len(self.roll.trail) or 0/0), 10))
			if (self.roll.t or 0/0) >= 1 then
				-- Out of the roll: straight up onto its feet in the open. Under
				-- something low - or heading in under it - it stays down in a crouch
				-- (a roll is a crouch) until there's room to stand.
				local fits = function(_, x, h) return not JS.truthy(self:hits((x or 0/0) - 5, (self.y or 0/0) - (h or 0/0), (x or 0/0) + 5, self.y)) end
				if fits(nil, self.x, 22) then
					local ahead = (self.x or 0/0) + (self.roll.dir or 0/0) * 12
					local low = not fits(nil, self.x, 28) or (not fits(nil, ahead, 28) and fits(nil, ahead, 22))
					self.rollCrouch = (if low then 0.6 else 0)
					self.roll = nil
					self.crouch = low
					self:bounce((if low then 55 else 30))
					self.rollCool = 0.2
					self.settle = 0.1
					self.game.fx:dust(self.x, self.y, 4)
					if JS.truthy(self.cloak and self.cloak.rollStab) then
						local v = self.cloak.rollStab
						self.cloak.rollStab = nil
						self:stabAt(v)
					end
				else
					self.roll.t = 0.95
				end
			end
		elseif self.onLadder then
			self.vy = (if c.up and c.up ~= 0 and c.up ~= "" then -75 else 0) + (if c.down and c.down ~= 0 and c.down ~= "" then 75 else 0)
			self.vx = (c.move or 0/0) * 48
			self.climbT = (self.climbT or 0/0) + math.abs((self.vy or 0/0)) * (dt or 0/0)
		elseif reeling then
			-- on the line: reeled in hard toward the spot (A / D steers a little);
			-- speed across the line dies off, so it curves in rather than orbiting
			local h = self.hook
			local dx = (h.tx or 0/0) - (self.x or 0/0)
			local dy = (h.ty or 0/0) - ((self.y or 0/0) - 14)
			local d
			do
				local _t7 = JS.hypot(dx, dy)
				d = (if _t7 and _t7 ~= 0 and _t7 == _t7 then _t7 else 1)
			end
			local ux = dx / d
			local uy = dy / d
			local along = (self.vx or 0/0) * ux + (self.vy or 0/0) * uy
			local damp = math.exp((-4) * (dt or 0/0))
			self.vx = ux * along + ((self.vx or 0/0) - ux * along) * damp + (ux * 2600 + (c.move or 0/0) * 260) * (dt or 0/0)
			self.vy = uy * along + ((self.vy or 0/0) - uy * along) * damp + uy * 2600 * (dt or 0/0)
			local sp = JS.hypot((self.vx or 0/0), (self.vy or 0/0))
			if sp > 430 then
				self.vx = (self.vx or 0/0) * (430 / sp)
				self.vy = (self.vy or 0/0) * (430 / sp)
			end
			-- (pulled down off the catwalk it was shot from: through that one - only that one, and only while still at it,
			-- so it comes down onto the one it's hooked to rather than through it)
			if uy > 0.35 and (h.passRow or 0/0) >= 0 and math.floor(((self.y or 0/0) + 1 or 0/0) / 16) <= (h.passRow or 0/0) then
				self.dropT = math.max((self.dropT or 0/0), 0.03)
			end
		elseif self.wall then
			local w = self.wall
			self.vx = (w.dir or 0/0) * 20
			self.vy = math.min(110, ((self.vy or 0/0) + 90 * (dt or 0/0) or 0/0))
			do
			w.dust = (w.dust or 0/0) - (dt or 0/0)
			local _t7 = w.dust
				if (_t7 or 0/0) <= 0 then
					w.dust = 0.13
					self.game.fx:dust((self.x or 0/0) + (w.dir or 0/0) * 5, (self.y or 0/0) - 6, 1)
				end
			end
			if (self.jumpBuf or 0/0) > 0 and (self.airJumps or 0/0) > 0 then
				self.vx = 0
				self.vy = -290
				self.jumpBuf = 0
				self.airJumps = (self.airJumps or 0/0) - 1
				self:bounce(-95)
				self.game.fx:dust(self.x, self.y, 4)
				self.wall = nil
			elseif c.down and c.down ~= 0 and c.down ~= "" or c.move == -(w.dir or 0/0) then
				self.vx = -(w.dir or 0/0) * 30
				self.wall = nil
			end
		else
			local top
			do
				local _t10 = M.WALK * (if self.sprinting then 1.85 else 1) * (if self:get_stealthed() then 1.2 else 1) * (if self.bow and not self.bow.fired then 0.5 else 1) * (if self.mura then 0.3 else 1) * (if self.blaze then (if self.blaze.phase == "charge" then 0.25 else 0.5) else 1) * (if self.gal then 0.35 else 1) * (if self.summon then 0.3 else 1) * (if self.deflect and self.deflect ~= 0 and self.deflect ~= "" then 0.75 else 1) * (if self.chidori and self.chidori ~= 0 and self.chidori ~= "" then (if self.chidori.phase == "charge" then 0.35 else 1.3) else 1) * (if self.batCast then 0.5 else 1) * (if self.wraith then 1.5 else 1) * (if self.steal then 0.55 else 1) * (if self.phase then 1.35 else 1) * (if self.sande and self.sande ~= 0 and self.sande ~= "" then 1.45 else 1) * (if self.barrier then 0.85 else 1) * (if self.hackCast then 0.5 else 1) * (if (self.fearT or 0/0) > 0 then 0.42 else 1) * (if self.roarCast then 0.4 else 1) * (if self.guan then 0.45 else 1) * (1 + 0.30000000000000004 * (self:cardPower("blue") or 0/0)) * (1 + 0.9 * (self:cardBurst() or 0/0)) * (if self.crouch then 0.45 else 1) * (if self:get_meleeOut() and (self.melee.t or 0/0) >= 0 then 0.55 else 1)
				local _t8 = self:get_held()
				local _t9 = _t8 and _t8.def.speedMul
				top = _t10 * ((if _t9 ~= nil then _t9 else 1) or 0/0)
			end
			local want = (c.move or 0/0) * top
			local d = want - (self.vx or 0/0)
			local a = (if self.onGround then (if c.move and c.move ~= 0 and c.move ~= "" then 950 else 1250) else 650) * (dt or 0/0)
			self.vx = (self.vx or 0/0) + math.max(-a, math.min(a, d))
			if (self.jumpBuf or 0/0) > 0 and (self.coyote or 0/0) > 0 then
				self.vy = -290
				self.jumpBuf = 0
				self.coyote = 0
				self:bounce(-95)
				self.game.fx:dust(self.x, self.y, 4)
			elseif (self.jumpBuf or 0/0) > 0 and (self.airJumps or 0/0) > 0 and not self.onGround and not self.octo and not self.steal and not (self.bow and not self.bow.fired) then
				self.vy = -250
				self.jumpBuf = 0
				self.airJumps = (self.airJumps or 0/0) - 1
				self.flipT = 0
				self.flipDir = (if c.move and c.move ~= 0 and c.move ~= "" then math.sign((c.move or 0/0)) else self.facing)
				self:bounce(-75)
				self.game.fx:puff(self.x, (self.y or 0/0) - 2)
			end
			if not (c.jumpHeld and c.jumpHeld ~= 0 and c.jumpHeld ~= "") and (self.vy or 0/0) < (-110) and (self.padT or 0/0) <= 0 then
				self.vy = (self.vy or 0/0) + 1200 * (dt or 0/0)
			end
		end
		if self.lunge then
			-- the cloak's dash in to a stab: straight at their body - along the floor,
			-- down off a ledge, up or down through the air - and the knife goes in when it gets there
			local L = self.lunge
			local at = self:seen(L.v)
			local dx = (at.x or 0/0) - (self.x or 0/0)
			local dy = (at.y or 0/0) - (self.y or 0/0)
			local d = JS.hypot(dx, dy)
			do
			L.t = (L.t or 0/0) - (dt or 0/0)
			local _t8 = L.t
				if (_t8 or 0/0) <= 0 or not (L.v.alive and L.v.alive ~= 0 and L.v.alive ~= "") or d < 13 then
					self.lunge = nil
					self.vx = 0
					self.vy = 0
					self.melee:attack()
				else
					self.vx = dx / d * 420
					self.vy = dy / d * 420
					if dy > 4 then
						self.dropT = 0.1
					end
				end
			end
		end
		-- deflect's dash: straight along the mouse, off the ground
		local cutting = (self.deflect and self.deflect.phase) == "dash"
		if cutting then
			local m = self.deflect
			self.aim = m.a
			self.vx = math.cos((m.a or 0/0)) * 720
			self.vy = math.sin((m.a or 0/0)) * 720
			if (self.vy or 0/0) > 100 then
				self.dropT = 0.1
			end
		end
		-- chidori's lunge: straight along the mouse, the hand out in front
		local lunging = (self.chidori and self.chidori.phase) == "lunge" or (self.chidori and self.chidori.phase) == "stab"
		if (self.chidori and self.chidori.phase) == "lunge" then
			self.aim = self.chidori.a
			self.vx = math.cos((self.chidori.a or 0/0)) * 520
			self.vy = math.sin((self.chidori.a or 0/0)) * 520
			if (self.vy or 0/0) > 100 then
				self.dropT = 0.1
			end
		end
		local dashing = (self.blaze and self.blaze.phase) == "dash"
		if dashing then
			-- the flame fist's dash: straight down the line it was thrown along, no falling
			self.vx = math.cos((self.blaze.a or 0/0)) * 560
			self.vy = math.sin((self.blaze.a or 0/0)) * 560
			if (self.vy or 0/0) > 100 then
				self.dropT = 0.1
			end
		end
		-- enuma elish set off in the air: held up there, still, the whole time (and down after)
		local hover = (((((self.ea and self.ea.air) or ((self.xc and self.xc.air) and self.xc.phase ~= "out")) or (self.jc and self.jc.air)) or (not not JS.truthy(self.fang and self.fang.dash))) or (not not JS.truthy(self.truck and self.truck.inside))) or ((self.iceT or 0/0) > 0)
		if hover then
			self.vy = 0
			self.vx = (self.vx or 0/0) * math.exp((-10) * (dt or 0/0))
		end
		if not self.onLadder and not self.lunge and not dashing and not cutting and not lunging and not self.wall and not hover then
			self.vy = math.min(430, ((self.vy or 0/0) + 720 * (if reeling then 0.25 else 1) * (dt or 0/0) or 0/0))
		end
		local wasGround = self.onGround
		local fall = self.vy
		local px = self.x
		local py = self.y
		if JS.truthy(self.fang and self.fang.dash) then
			self:fangDashStep(dt)
		elseif JS.truthy(self.truck and self.truck.inside) then
			self:truckStep(dt)
		else
			self:move(dt)
		end
		if dashing then
			self:blazeStep(JS.hypot((self.x or 0/0) - (px or 0/0), (self.y or 0/0) - (py or 0/0)), dt)
		end
		if cutting then
			self:deflectStep(JS.hypot((self.x or 0/0) - (px or 0/0), (self.y or 0/0) - (py or 0/0)), dt)
		end
		-- climbed down to the floor (or walking off along it): off the ladder
		if self.onLadder and (c.down and c.down ~= 0 and c.down ~= "" or c.move and c.move ~= 0 and c.move ~= "" and not (c.up and c.up ~= 0 and c.up ~= "")) and JS.truthy(self:hits((self.x or 0/0) - 5, self.y, (self.x or 0/0) + 5, (self.y or 0/0) + 1)) then
			self.onLadder = false
			self.onGround = true
		end
		if self.onGround and not wasGround then
			self.settle = 0.1
			self:bounce(math.min(180, (fall or 0/0) * 0.45))
			if (fall or 0/0) > 250 then
				self.game.fx:dust(self.x, self.y, 5)
			end
		end
		if self.onGround then
			self.airJumps = 1
			self.airRoll = true
			self.wallGrabs = 1
		end
		if self.onLadder or self.roll and self.roll ~= 0 and self.roll ~= "" or self.wraith or self.octo or self.steal or self.bow and not self.bow.fired then
			self.flipT = -1
		else
			local _t10 = self.onGround and (self.flipT or 0/0) >= 0
			if _t10 then
				self.flipT = (self.flipT or 0/0) + (dt or 0/0) / 0.12
				local _t9 = self.flipT
				_t10 = (_t9 or 0/0) >= 1
			end
			if _t10 then
				self.flipT = -1
			end
		end
		-- on a jump pad: up you go
		self.padT = (self.padT or 0/0) - (dt or 0/0)
		if self.onGround and not self.onLadder and not (self.roll and self.roll ~= 0 and self.roll ~= "") and JS.truthy(L:padAt(self.x, self.y)) then
			self.vy = -430
			self.onGround = false
			self.padT = 0.8
			self:bounce(-95)
			self.game.fx:dust(self.x, self.y, 6)
			self.game.fx:sparks(self.x, (self.y or 0/0) - 2, 5, 0, -1, "#7ef0e0")
		end
		if L:get(math.floor((self.x or 0/0) / 16), math.floor(((self.y or 0/0) - 2) / 16)) == 4 then
			self:die(nil, "MELTED", 0, -1)
		end
		self:updateCombat(dt, c)
		self:animate(dt)
		if (self.blinkLeft or 0/0) > 0 then
			self.blinkLeft = (self.blinkLeft or 0/0) - (dt or 0/0)
		else
			self.blinkIn = (self.blinkIn or 0/0) - (dt or 0/0)
			local _t11 = self.blinkIn
			if (_t11 or 0/0) <= 0 then
				self.blinkLeft = 0.12
				self.blinkIn = (if math.random() < 0.2 then 0.22 else 2.2 + math.random() * 3)
			end
		end
	end

	M.Fighter.prototype.updateCombat = function(self, dt, c)
		-- hacked: the gun won't fire for a moment (the trigger's dead - the rest of it still works)
		if (self.jamT or 0/0) > 0 then
			self.jamT = (self.jamT or 0/0) - (dt or 0/0)
			if self.slot == 2 then
				c = JS.assign({}, c, {fire = false})
			end
		end
		if self.aurum and (self.aurum.t or 0/0) < 0.55 then
			c = JS.assign({}, c, {fire = false, reload = false})
		end
		-- drawing the archery bow: hands full - no shooting, hitting, throwing or switching till it's loosed
		if self.bow and not self.bow.fired or self.mura or self.blaze or self.gal or self.summon or self.deflect and self.deflect ~= 0 and self.deflect ~= "" or self.wraith or self.chidori and self.chidori ~= 0 and self.chidori ~= "" or self.steal or self.phase or self.reap and self.reap ~= 0 and self.reap ~= "" or self.ea or self.xc or self.jc or JS.truthy(self.fang and self.fang.dash) then
			c = JS.assign({}, c, {
					fire = false,
					melee = false,
					meleeHeld = false,
					grenade = false,
					throwWeapon = false,
					slot = 0,
					cycle = 0,
					reload = false,
				})
		end
		-- behind a shadow clone: any attack of your own ends it - the double goes, you're seen
		if self.decoy and self.decoy ~= 0 and self.decoy ~= "" and (c.fire and c.fire ~= 0 and c.fire ~= "" or c.melee and c.melee ~= 0 and c.melee ~= "" or c.grenade and c.grenade ~= 0 and c.grenade ~= "" or c.throwWeapon and c.throwWeapon ~= 0 and c.throwWeapon ~= "") then
			self:dropDecoy()
		end
		-- cloaked: the knife and nothing else - no throwing or grenades - and one
		-- stab, with a dash in to whoever's close in front. Switching weapons (1-4,
		-- the wheel) is allowed, but it gives the cloak up.
		local k = self.cloak
		if k and not k.out and (c.slot and c.slot ~= 0 and c.slot ~= "" or c.cycle and c.cycle ~= 0 and c.cycle ~= "") then
			self:uncloak()
			k = nil
		end
		if k then
			local stab
			do
				local _t1 = (if c.fire and c.fire ~= 0 and c.fire ~= "" and c.fire == c.fire then c.fire else c.melee)
				stab = (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not k.used else _t1)) and (not (self.roll and self.roll ~= 0 and self.roll ~= ""))) and (not self.onLadder)
			end
			c = JS.assign({}, c, {
					slot = 0,
					cycle = 0,
					throwWeapon = false,
					grenade = false,
					reload = false,
					fire = false,
					melee = false,
					meleeHeld = false,
				})
			self.slot = 1
			if stab then
				k.used = true
				-- who it's going for, and whether they've got their back to it - decided
				-- now, as the stab starts (not wherever everyone is by the time it lands);
				-- someone in reach gets the dash, unless they're at arm's length already
				local v = self:stabVictim()
				local s = (if v and v ~= 0 and v ~= "" and v == v then self:seen(v) else v)
				k.prey = v
				k.backstab = (if v and v ~= 0 and v ~= "" and ((self.x or 0/0) - (s.x or 0/0)) * ((if s.facing ~= nil then s.facing else v.facing) or 0/0) < 0 then v else nil)
				self.lunge = (if v and v ~= 0 and v ~= "" and JS.hypot((s.x or 0/0) - (self.x or 0/0), (s.y or 0/0) - (self.y or 0/0)) >= 13 then {v = v, t = 0.35} else nil)
				if not self.lunge then
					self.melee:attack()
				end
			end
		end
		-- switching slots (1 - 3, or the wheel)
		if c.slot and c.slot ~= 0 and c.slot ~= "" then
			self:select(c.slot)
		end
		if c.cycle and c.cycle ~= 0 and c.cycle ~= "" then
			for i = 1, 3 do
				if self:select(math.fmod((self.slot or 0/0) - 1 + (c.cycle or 0/0) * i + 9, 3) + 1) then
					break
				end
			end
		end
		if self.slot == 2 and not self:get_weapon() then
			self.slot = 1
		end
		if self.slot == 3 and (self.grenades or 0/0) <= 0 and (self.throwT or 0/0) < 0 then
			if not self:select((if self.gun then 2 else 1)) then
				self.slot = 1
			end
		end
		local busy = self.onLadder or self.roll
		-- a quick melee (F / right click) from the gun or grenade: out with it, hit, back
		if c.melee and c.melee ~= 0 and c.melee ~= "" and not self:get_meleeOut() and not (busy and busy ~= 0 and busy ~= "") then
			self.quick = self.slot
			self.slot = 1
			self.melee.drawT = 0
			self.melee.engage = 1
		end
		for _, sl in JS.of(self.slashes) do
			sl.t = JS.add(sl.t, dt)
		end
		for _, c in JS.of(self.cuts) do
			c.t = JS.add(c.t, dt)
		end
		self.cuts = self.cuts:filter(function(_, c) return (c.t or 0/0) < 0.3 end)
		self.slashes = self.slashes:filter(function(_, sl) return (sl.t or 0/0) < (sl.life or 0/0) end)
		if self.slot == 1 then
			local m = self.melee
			if (c.fire and c.fire ~= 0 and c.fire ~= "" or c.melee and c.melee ~= 0 and c.melee ~= "" or self.quick and self.quick ~= 0 and self.quick ~= "" and c.meleeHeld and c.meleeHeld ~= 0 and c.meleeHeld ~= "") and not (busy and busy ~= 0 and busy ~= "") then
				m:attack()
			end
			m:update((dt or 0/0) * (1 + 0.3 * (self:cardPower("red") or 0/0)) * (if self.sande and self.sande ~= 0 and self.sande ~= "" then 1.45 else 1))
			self.tilt = (self.tilt or 0/0) + ((JS.get(m, "raising", "get_raising") or 0/0) * (-1.1) - (self.tilt or 0/0)) * math.min(1, (dt or 0/0) * 16)
			if JS.truthy(JS.S.includes(m.events, "strike")) then
				self:strike(m)
				if k then
					k.out = true
					if self.game.cloakStab then
						self.game.cloakStab(self.game, self, k)
					end
				end
			end
			if JS.truthy(JS.get(m, "striking", "get_striking")) and (m.def.style ~= "saw" or JS.truthy(JS.S.includes(m.events, "tick"))) then
				self.game:meleeHit(self, m)
			end
			if k and k.out and (m.t or 0/0) < 0 then
				self:uncloak()
			end
			-- a quick hit done: back to what was out
			if self.quick and self.quick ~= 0 and self.quick ~= "" and (m.t or 0/0) < 0 and not (c.meleeHeld and c.meleeHeld ~= 0 and c.meleeHeld ~= "") then
				local back = self.quick
				self.quick = nil
				self:select(back)
			end
		elseif self:get_weapon() then
			local w = self:get_weapon()
			-- (both hands on the rungs: no reloading, and what was going on stops)
			if self.onLadder then
				w.reloadQueued = false
				if w:get_reloading() then
					w:cancelReload()
				end
			elseif c.reload and c.reload ~= 0 and c.reload ~= "" then
				w:startReload()
			end
			w:update((dt or 0/0) * (if self.sande and self.sande ~= 0 and self.sande ~= "" then 1.45 else 1))
			if (w.cooldown or 0/0) > 0 then
				w.cooldown = (w.cooldown or 0/0) - (dt or 0/0) * 0.6 * (self:cardPower("red") or 0/0)
			end
			for _, e in JS.nextItem, w.events, -1 do
				self:reloadEvent(e)
			end
			-- the main game's tilts: muzzle up mid-reload, down feeding shells, up from the floor when drawn
			local tilt = (if not w:get_reloading() then 0 else (if w.def.reload == "shells" then (-0.4) else (if w.def.reload == "steps" then (w:get_openAngle() or 0/0) / (JS.get(w.def, "openAngle", "get_openAngle") or 0/0) * (-0.3) else math.sin(3.141592653589793 * math.min(1, (w.reload or 0/0) * 1.15)) * 0.55)))
			tilt = tilt + (w:get_raising() or 0/0) * (-1.1)
			self.tilt = (self.tilt or 0/0) + (tilt - (self.tilt or 0/0)) * math.min(1, (dt or 0/0) * 16)
			-- (a person can hold it down with any gun: a semi-automatic, or a burst, goes again as if clicked - not quicker
			-- than HELD_SEMI though, so a pistol's still no SMG. A bot's own hand clicks for itself: see ai.js.)
			local held = ((not (self.bot and self.bot ~= 0 and self.bot ~= "") and self.triggerHeld) and (not (w.def.auto and w.def.auto ~= 0 and w.def.auto ~= "" and not (w.def.burst and w.def.burst ~= 0 and w.def.burst ~= "")))) and (not ((w.burstLeft or 0/0) > 0))
			local pull = not (busy and busy ~= 0 and busy ~= "") and (((if c.fire and c.fire ~= 0 and c.fire ~= "" and c.fire == c.fire then (((if w.def.auto and w.def.auto ~= 0 and w.def.auto ~= "" and w.def.auto == w.def.auto then not (w.def.burst and w.def.burst ~= 0 and w.def.burst ~= "") else w.def.auto)) or (not self.triggerHeld)) or (held and ((self.game.time or 0/0) - ((if self.lastShotAt ~= nil then self.lastShotAt else -9) or 0/0) >= math.max(0.17, (w.def.fireInterval or 0/0)))) else c.fire)) or ((w.burstLeft or 0/0) > 0))
			if pull then
				local pre = self:gunPose()
				local r = w:tryFire()
				if r == "fired" then
					self:shoot(pre)
					self.lastShotAt = self.game.time
				elseif r == "empty" and (w:get_reserve() or 0/0) <= 0 and not w:get_reloading() and (w.ammo or 0/0) <= 0 then
					if not (w.def.skillGun and w.def.skillGun ~= 0 and w.def.skillGun ~= "") then
						self.game.fx:thrownGun(self, w)
					end
					self:dropGun()
				end
			end
		elseif self.slot == 3 and c.fire and c.fire ~= 0 and c.fire ~= "" and not self.triggerHeld and not (busy and busy ~= 0 and busy ~= "") then
			self:throwNade()
		end
		self.triggerHeld = not not (c.fire and c.fire ~= 0 and c.fire ~= "")
		-- G throws one whatever is out
		if c.grenade and c.grenade ~= 0 and c.grenade ~= "" and not (busy and busy ~= 0 and busy ~= "") then
			self:throwNade()
		end
		if c.throwWeapon and c.throwWeapon ~= 0 and c.throwWeapon ~= "" and not (busy and busy ~= 0 and busy ~= "") then
			self:throwHeld()
		end
		if (self.throwT or 0/0) >= 0 then
			self.throwT = (self.throwT or 0/0) + (dt or 0/0) / 0.35
			if (self.throwT or 0/0) >= 1 then
				self.throwT = -1
			end
		end
	end

	-- G: throw what's in hand at someone - a gun, the melee weapon (a grenade from slot 3).
	M.Fighter.prototype.throwHeld = function(self)
		if self.slot == 3 then
			return self:throwNade()
		end
		local thing = nil
		if self:get_weapon() then
			local w = self:dropGun()
			thing = {kind = "gun", key = w.def.key, ammo = w.ammo, reserve = w:get_reserve(), img = w:get_icon(), weight = w.def.cls}
		elseif self.slot == 1 and not (self.melee.def.fists and self.melee.def.fists ~= 0 and self.melee.def.fists ~= "") then
			local m = self.melee
			self.melee = M_combat_melee.MeleeWeapon.new(M.ARENA_FISTS)
			thing = {kind = "melee", key = m.def.key, img = m.def.img, weight = (if (m.def.hands or 0/0) > 1 then "heavy" else "light")}
		end
		if not thing then
			return
		end
		self.throwT = 0
		local s = self:get_shoulder()
		self.game:throwWeapon(self, thing, s.x, (s.y or 0/0) - 2, math.cos((self.aim or 0/0)) * 340 + (self.vx or 0/0) * 0.4, math.sin((self.aim or 0/0)) * 340 - 60)
	end

	-- Stamina all used up: winded for a moment.
	M.Fighter.prototype.windOut = function(self)
		self.stamina = 0
		self.winded = true
		self.staminaRest = 0.75
	end

	-- ---------- the grapple (skill, Q) ----------
	-- Q shoots a line from the hand along the aim, Spider-Man style. It sticks
	-- in the first solid thing it meets (a wall, a ceiling, a ledge, a catwalk
	-- from either side) and reels you in, fast, to just off that spot - up onto
	-- the ledge, against the wall, under the ceiling - and lets go there with
	-- some of the speed still on. A jump lets go early; Q again fires the next line
	-- straight off this one (three saved up), or lets go if there are none left.
	-- Aimed close to a foe it locks on, and goes for them wherever they go.
	-- where the line leaves the hand
	M.Fighter.prototype.lineFrom = function(self)
		local a = (if self.hook and self.hook ~= 0 and self.hook ~= "" then math.atan2((self.hook.y or 0/0) - ((self.y or 0/0) - 10), (self.hook.x or 0/0) - (self.x or 0/0)) else self.aim)
		return {x = (JS.add(self.x, self.facing) or 0/0) + math.cos((a or 0/0)) * 3, y = (((self.y or 0/0) - 9 + (self.pose.body or 0/0) or 0/0) + math.sin((a or 0/0)) * 3 or 0/0) - 1}
	end

	-- what the line bites into at (x, y), coming from (px, py): the surface's normal, or null
	M.Fighter.prototype.anchorAt = function(self, x, y, px, py)
		local L = self.game.level
		local solid = function(_, sx, sy)
				local _t1 = L:solidAt(sx, sy)
				return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else self.game.props:some(function(_, p)
						return (((((if p.solid and p.solid ~= 0 and p.solid ~= "" and p.solid == p.solid then not (p.dead and p.dead ~= 0 and p.dead ~= "") else p.solid)) and ((sx or 0/0) > (JS.get(p, "box", "get_box").l or 0/0))) and ((sx or 0/0) < (JS.get(p, "box", "get_box").r or 0/0))) and ((sy or 0/0) > (JS.get(p, "box", "get_box").t or 0/0))) and ((sy or 0/0) < (JS.get(p, "box", "get_box").b or 0/0))
					end))
			end
		local cy = math.floor((y or 0/0) / 16)
		-- a catwalk: always up onto it - not the one you're stood on, though: a line shot down from it goes on through it
		if L:get(math.floor((x or 0/0) / 16), cy) == 2 and (y or 0/0) - cy * 16 < 4 and cy ~= (self.hook and self.hook.passRow) then
			return {x = 0, y = -1}
		end
		if not JS.truthy(solid(nil, x, y)) then
			return nil
		end
		-- which way it came in decides the face it hit
		if JS.truthy(solid(nil, px, y)) or not JS.truthy(solid(nil, x, py)) then
			return {x = 0, y = (if (y or 0/0) > (py or 0/0) then -1 else 1)}
		end
		return {x = (if (x or 0/0) > (px or 0/0) then -1 else 1), y = 0}
	end

	-- Who a line shot now would lock on to: a foe it can reach, close to the line of the aim or to the cursor,
	-- nothing solid between. Not someone unseen - only in the moment the cloak glitches and shows them.
	M.Fighter.prototype.hookTarget = function(self)
		if self.skill ~= "grapple" or not ((self.charges or 0/0) > 0) then
			return nil
		end
		local s = self:lineFrom()
		local ax = math.cos((self.aim or 0/0))
		local ay = math.sin((self.aim or 0/0))
		local t = self.aimTarget
		local best = nil
		local bs = math.huge
		for _, v in JS.of(self.game.fighters) do
			if v == self or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed")) or not JS.truthy(self.game:foes(self, v)) then
				continue
			end
			local p = self:seen(v)
			local cx = p.x
			local cy = (p.y or 0/0) - 14
			local dx = (cx or 0/0) - (s.x or 0/0)
			local dy = cy - (s.y or 0/0)
			if JS.hypot(dx, dy) > 360 or dx * ax + dy * ay <= 0 then
				continue
			end
			local off = math.min(math.abs(dx * ay - dy * ax), ((if t and t ~= 0 and t ~= "" then JS.hypot((t.x or 0/0) - (cx or 0/0), (t.y or 0/0) - cy) else math.huge) or 0/0))
			if off > 26 or off >= (bs or 0/0) or not JS.truthy(self.game:los(s.x, s.y, cx, cy)) then
				continue
			end
			bs = off
			best = v
		end
		return best
	end

	M.Fighter.prototype.updateGrapple = function(self, dt, c)
		local h = self.hook
		if h and h ~= 0 and h ~= "" then
			h.snap = JS.add(h.snap, dt)
		end
		self.hookGap = (self.hookGap or 0/0) - (dt or 0/0)
		-- the shots saved up, coming back one at a time
		if (self.charges or 0/0) < 2 and (self.skillCD or 0/0) <= 0 then
			self.charges = (self.charges or 0/0) + 1
			if (self.charges or 0/0) < 2 then
				self.skillCD = 2.5
			end
		end
		if h and h ~= 0 and h ~= "" and (self.roll and self.roll ~= 0 and self.roll ~= "" or self.onLadder) then
			self:letGo()
			h = self.hook
		end
		if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.charges or 0/0) > 0 and (self.hookGap or 0/0) <= 0 and not self.onLadder and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
			-- (on a line already: the next one straight off it)
			local s = self:lineFrom()
			local lock = self:hookTarget()
			do
				local _t1 = {
					state = "fly",
					x = s.x,
					y = s.y,
					dx = math.cos((self.aim or 0/0)),
					dy = math.sin((self.aim or 0/0)),
					len = 0,
					t = 0,
					slow = 0,
					snap = 9,
					lock = lock,
					onUnseen = not not JS.truthy(lock and JS.get(lock, "hidden", "get_hidden")),
					passRow = (if self.onGround and self:standingOnPlat() then math.floor(((self.y or 0/0) + 1 or 0/0) / 16) else -1),
				}
				self.hook = _t1
				h = _t1
			end
			self.charges = (self.charges or 0/0) - 1
			self.hookGap = 0.2
			if (self.skillCD or 0/0) <= 0 then
				self.skillCD = 2.5
			end
			self.game.fx:sparks(s.x, s.y, 4, h.dx, h.dy, "#d8f4ff")
		elseif c.skill and c.skill ~= 0 and c.skill ~= "" and h and h ~= 0 and h ~= "" and h.state ~= "back" then
			self:letGo()
			h = self.hook
		end
		if not (h and h ~= 0 and h ~= "") then
			return
		end
		h.t = JS.add(h.t, dt)
		if h.state == "fly" then
			-- out along the aim a few px at a time, until it bites (or runs out of line)
			local step = 3
			do
				for i = math.ceil(1200 * (dt or 0/0) / step), 0 + 1, -1 do
					-- locked on: it goes for them, wherever they've gone
					local lk = (if JS.truthy(h.lock and h.lock.alive) and (not JS.truthy(JS.get(h.lock, "hidden", "get_hidden")) or h.onUnseen and h.onUnseen ~= 0 and h.onUnseen ~= "") and not (h.lock.vanish and h.lock.vanish ~= 0 and h.lock.vanish ~= "") then h.lock else nil)
					local lp = (if lk and lk ~= 0 and lk ~= "" and lk == lk then self:seen(lk) else lk)
					if lk and lk ~= 0 and lk ~= "" then
						local ldx = (lp.x or 0/0) - (h.x or 0/0)
						local ldy = (lp.y or 0/0) - 14 - (h.y or 0/0)
						local ld
						do
							local _t1 = JS.hypot(ldx, ldy)
							ld = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
						end
						h.dx = ldx / ld
						h.dy = ldy / ld
					end
					local nx = (h.x or 0/0) + (h.dx or 0/0) * step
					local ny = (h.y or 0/0) + (h.dy or 0/0) * step
					-- someone in the way: it hooks them, and pulls you to them (they don't budge)
					local there = (if lk and lk ~= 0 and lk ~= "" and lk == lk then JS.hypot((nx or 0/0) - (lp.x or 0/0), (ny or 0/0) - ((lp.y or 0/0) - 14)) < 10 else lk)
					local v = (if there then lk else self.game.fighters:find(function(_, o)
								local _t1 = o ~= self and o.alive
								local _t2 = ((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (o.vanish and o.vanish ~= 0 and o.vanish ~= "") else _t1)) and (not JS.truthy(JS.get(o, "hidden", "get_hidden")) or JS.get(o, "glimpsed", "get_glimpsed"))
								return ((if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then o.owner ~= self else _t2)) and o:hitPart(nx, ny)
							end))
					if v and v ~= 0 and v ~= "" then
						if JS.truthy(JS.get(v, "hidden", "get_hidden")) then
							h.onUnseen = true
						end
						G.Object:assign(h, {
								state = "on",
								t = 0,
								x = nx,
								y = ny,
								nx = -(h.dx or 0/0),
								ny = -(h.dy or 0/0),
								who = v,
								ox = (if there then 0 else (nx or 0/0) - (v.x or 0/0)),
								oy = (if there then -14 else (ny or 0/0) - (v.y or 0/0)),
							})
						self:followHooked()
						if JS.hypot((h.tx or 0/0) - (self.x or 0/0), (h.ty or 0/0) - ((self.y or 0/0) - 14)) < 14 then
							-- right beside you already: no pull - the spin, straight away
							if JS.truthy(self.game:foes(self, v)) then
								self:spinCut()
							end
							h.state = "back"
							break
						end
						self.game.fx:sparks(nx, ny, 6, -(h.dx or 0/0), -(h.dy or 0/0), "#9fe6ff")
						if self.game.viewer == self then
							if self.game.kick then
								self.game.kick(self.game, (h.dx or 0/0) * 2.5, (h.dy or 0/0) * 2.5)
							end
						end
						self.airJumps = 1
						self.airRoll = true
						self.crouch = false
						break
					end
					local n = self:anchorAt(nx, ny, h.x, h.y)
					if n then
						-- stuck: the spot to be pulled to is just off the surface
						local off = (if n.y and n.y ~= 0 and n.y == n.y then 16 else 9)
						local tx = (h.x or 0/0) + (n.x or 0/0) * off
						local ty = (h.y or 0/0) + (n.y or 0/0) * off
						self.game.fx:impact(h.x, h.y, n.x, n.y, 3)
						self.game.fx:sparks(h.x, h.y, 6, n.x, n.y, "#9fe6ff")
						-- already there (the floor underfoot, a wall right beside): nothing to pull - it just springs back
						if JS.hypot((tx or 0/0) - (self.x or 0/0), (ty or 0/0) - ((self.y or 0/0) - 14)) < 14 then
							h.state = "back"
							self.charges = math.min(2, ((self.charges or 0/0) + 1 or 0/0))
							break
						end
						G.Object:assign(h, {state = "on", t = 0, nx = n.x, ny = n.y, tx = tx, ty = ty})
						if self.game.viewer == self then
							if self.game.kick then
								self.game.kick(self.game, (h.dx or 0/0) * 2.5, (h.dy or 0/0) * 2.5)
							end
						end
						if self.onGround and (ty or 0/0) < (self.y or 0/0) - 30 then
							self.vy = math.min((self.vy or 0/0), -80)
						end
						self.airJumps = 1
						self.airRoll = true
						self.crouch = false
						break
					end
					h.x = nx
					h.y = ny
					do
					h.len = (h.len or 0/0) + step
					local _t1 = h.len
						if (_t1 or 0/0) >= 360 then
							h.state = "back"
							self.charges = math.min(2, ((self.charges or 0/0) + 1 or 0/0))
							break
						end
					end
				end
			end
		elseif h.state == "on" then
			if h.who and h.who ~= 0 and h.who ~= "" then
				-- hooked on someone: the claw goes where they go (and lets go if they're gone)
				if not (h.who.alive and h.who.alive ~= 0 and h.who.alive ~= "") or h.who.vanish and h.who.vanish ~= 0 and h.who.vanish ~= "" or JS.truthy(JS.get(h.who, "hidden", "get_hidden")) and not (h.onUnseen and h.onUnseen ~= 0 and h.onUnseen ~= "") then
					self:letGo()
					return
				end
				self:followHooked()
			end
			self.trail:unshift({x = self.x, y = self.y})
			JS.setLength(self.trail, math.min((JS.len(self.trail) or 0/0), 9))
			self:grappleCut()
			local dx = (h.tx or 0/0) - (self.x or 0/0)
			local dy = (h.ty or 0/0) - ((self.y or 0/0) - 14)
			local d = JS.hypot(dx, dy)
			h.slow = (if JS.hypot((self.vx or 0/0), (self.vy or 0/0)) < 40 then JS.add(h.slow, dt) else 0)
			if d < 9 or d < 22 and (self.vx or 0/0) * dx + (self.vy or 0/0) * dy < 0 then
				self:letGo(true)
			elseif c.jump and c.jump ~= 0 and c.jump ~= "" or (h.t or 0/0) > 1.6 or (h.slow or 0/0) > 0.2 or self:lineCut() then
				self:letGo()
			end
		else
			-- reeled back into the hand
			local s = self:lineFrom()
			local dx = (s.x or 0/0) - (h.x or 0/0)
			local dy = (s.y or 0/0) - (h.y or 0/0)
			local d = JS.hypot(dx, dy)
			if d < 6 then
				self.hook = nil
			else
				local k = math.min(1, 1680 * (dt or 0/0) / d)
				h.x = (h.x or 0/0) + dx * k
				h.y = (h.y or 0/0) + dy * k
			end
		end
	end

	-- Reeling in: run into a foe at speed - or reach the one it's hooked on, at
	-- any speed - and the blade whirls right round the body (see spinCut).
	M.Fighter.prototype.grappleCut = function(self)
		local h = self.hook
		local sp = JS.hypot((self.vx or 0/0), (self.vy or 0/0))
		if h.cut == nil then
			h.cut = G.Set.new()
		end
		local near = function(_, v, r) return JS.hypot((v.x or 0/0) - (self.x or 0/0), (v.y or 0/0) - (self.y or 0/0)) <= (r or 0/0) end
		if JS.truthy(self.game.fighters:some(function(_, v)
			local _t1 = v ~= self and v.alive
			local _t2 = (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (v.vanish and v.vanish ~= 0 and v.vanish ~= "") else _t1)) and (not JS.truthy(h.cut:has(v)))) and self.game:foes(self, v)
			return (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then (if v == h.who then near(nil, v, 26) else sp >= 100 and near(nil, v, 16)) else _t2)
		end)) then
			self:spinCut()
		end
	end

	-- The spin: one whirl of the blade round the body, cutting every foe within
	-- reach (once each pull) and flinging them away from it.
	M.Fighter.prototype.spinCut = function(self)
		local h = self.hook
		if h.cut == nil then
			h.cut = G.Set.new()
		end
		local sp = JS.hypot((self.vx or 0/0), (self.vy or 0/0))
		local ux = (if sp > 1 then (self.vx or 0/0) / sp else self.facing)
		local uy = (if sp > 1 then (self.vy or 0/0) / sp else 0)
		self.slashes:push({
				kind = "slash",
				spin = true,
				a = math.atan2(uy, (ux or 0/0)),
				dir = self.facing,
				arc = 6.220353454107791,
				r = 25,
				t = 0,
				grow = 0.13,
				life = 0.34,
			})
		self.game.fx:vfx("slash", self.x, (self.y or 0/0) - 14, {
				r = 28,
				a = math.atan2(uy, (ux or 0/0)) + 3.141592653589793,
				sweep = 5.8,
				dir = self.facing,
				pal = "ice",
				w = 7,
				tilt = 0.6,
				dur = 0.3,
			})
		local hit = false
		do
			for _, v in JS.of(self.game.fighters) do
				if v == self or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or JS.truthy(h.cut:has(v)) or not JS.truthy(self.game:foes(self, v)) then
					continue
				end
				if JS.hypot((v.x or 0/0) - (self.x or 0/0), (v.y or 0/0) - (self.y or 0/0)) > 30 then
					continue
				end
				h.cut:add(v)
				v.hitHow = "GRAPPLE"
				local ax
				do
					local _t1 = math.sign((v.x or 0/0) - (self.x or 0/0))
					ax = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else self.facing)
				end
				local was = v.hp
				if JS.truthy(v:hurt(48, self, (ax or 0/0) * 170, -110)) then
					hit = true
					local got = math.max(0, (was or 0/0) - math.max(0, (v.hp or 0/0)))
					if got > 0 and not (v.isDecoy and v.isDecoy ~= 0 and v.isDecoy ~= "") then
						if self.game.drain then
							self.game.drain(self.game, self, got * 0.8)
						end
					end
					self.cuts:push({v = v, a = (if math.random() < 0.5 then -1 else 1) * (0.35 + math.random() * 0.4), t = 0})
					self.game.fx:blood(v.x, (v.y or 0/0) - 14, 8, ax, -0.4)
					self.game.fx:sparks(v.x, (v.y or 0/0) - 14, 6, ax, -0.5, "#9fe6ff")
				end
			end
		end
		self.game.fx:sparks(self.x, (self.y or 0/0) - 14, 10, 0, -0.3, "#d8f4ff")
		if hit and self.game.viewer == self then
			if self.game.kick then
				self.game.kick(self.game, (self.facing or 0/0) * 3, -2)
			end
		end
	end

	-- Hooked on someone: the claw rides on them, and the spot to be pulled to is
	-- just short of them (beside them, on your side).
	M.Fighter.prototype.followHooked = function(self)
		local h = self.hook
		local v = h.who
		h.x = JS.add(v.x, h.ox)
		h.y = JS.add(v.y, h.oy)
		local cx = v.x
		local cy = (v.y or 0/0) - 14
		local dx = (cx or 0/0) - (self.x or 0/0)
		local dy = cy - ((self.y or 0/0) - 14)
		local d
		do
			local _t1 = JS.hypot(dx, dy)
			d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		h.tx = (cx or 0/0) - dx / d * 12
		h.ty = cy - dy / d * 12
	end

	-- something solid has come between the hand and the spot
	M.Fighter.prototype.lineCut = function(self)
		-- (checked up to a couple of px out from the surface along its normal - never into it)
		local h = self.hook
		local s = self:lineFrom()
		local dx = ((h.x or 0/0) + (h.nx or 0/0) * 2 or 0/0) - (s.x or 0/0)
		local dy = ((h.y or 0/0) + (h.ny or 0/0) * 2 or 0/0) - (s.y or 0/0)
		local n = math.ceil(JS.hypot(dx, dy) / 4)
		for i = 1, n - 1e-9 do
			if JS.truthy(self.game.level:solidAt((s.x or 0/0) + dx * i / n, (s.y or 0/0) + dy * i / n)) then
				return true
			end
		end
		return false
	end

	-- Let go of the line (it springs back to the hand). Got there: some of the
	-- speed carries on - and coming up onto a ledge, a hop up over its lip (not
	-- when it was pulled down onto a floor).
	M.Fighter.prototype.letGo = function(self, arrived)
		if arrived == nil then
			arrived = false
		end
		local h = self.hook
		if not (h and h ~= 0 and h ~= "") then
			return
		end
		if h.state == "on" and arrived then
			-- (at someone: it stops beside them, rather than sailing on past)
			local rising = (self.vy or 0/0) < (-40)
			local keep = (if h.who and h.who ~= 0 and h.who ~= "" then 0.2 else 0.55)
			self.vx = (self.vx or 0/0) * keep
			self.vy = (self.vy or 0/0) * keep
			if (h.ny or 0/0) < 0 and rising then
				self.vy = math.min((self.vy or 0/0), -170)
			end
			self:bounce((if rising then -60 else 40))
			self.game.fx:puff(self.x, (self.y or 0/0) - 6)
		end
		if h.state == "on" then
			h.snap = 0
		end
		h.state = "back"
	end

	-- ---------- the cloak (skill, Q) ----------
	-- Q: gone from sight for a while, a knife in a reverse grip in hand. Anyone
	-- watching still sees the dust it kicks up (and will hear the steps), just
	-- not who's kicking it. One stab - from close by it dashes in to it - and a
	-- stab in the back is a critical. Stabbing, getting hurt or the time running
	-- out brings it back into view (Q again does too), with what it had in hand.
	-- unseen - unless an archery bow's lock is on them, which shows them to everyone
	M.Fighter.prototype.get_stealthed = function(self) return (not not self.cloak and not self.cloak.out or not not self.veil) or self:get_phantom() end

	M.Fighter.prototype.get_frozen = function(self) return ((if self.game.timeK ~= nil then self.game.timeK else 1) or 0/0) < 1 and not self:get_ownTime() end

	-- In their own time while the world's stopped: theirs is the Sandevistan - or they've adapted to it.
	M.Fighter.prototype.get_ownTime = function(self) return (not not (self.sande and self.sande ~= 0 and self.sande ~= "")) or self:adaptedTo("skill:sande") end

	-- Moving in someone else's Sandevistan, adapted to it: after-images and full colour like theirs, and the stamina
	-- drained as theirs is - but none of its speed (and run dry, still moving).
	M.Fighter.prototype.get_sandeWalk = function(self)
		return not (self.sande and self.sande ~= 0 and self.sande ~= "") and ((if self.game.timeK ~= nil then self.game.timeK else 1) or 0/0) < 1 and self:adaptedTo("skill:sande")
	end

	M.Fighter.prototype.get_phantom = function(self) return (self:cardPower("purple") or 0/0) > 0 end

	-- How much of a card's effect this one has: all of it, drawn themselves; a teammate's share of it.
	M.Fighter.prototype.cardPower = function(self, kind)
		local is = function(_, k) return k == kind or k == "joker" and kind ~= "purple" end
		return (if self.card and self.card.on and is(nil, self.card.kind) then 1 else (if self.allyCard and self.allyCard ~= 0 and self.allyCard ~= "" and is(nil, self.allyCard.kind) then 0.7 else 0))
	end

	-- A card's turned (yours, or a teammate's share, k of it): what it does there and then, before the buff itself.
	-- Red: the gun's magazine filled from what's spare. Green: some health back at once, and a hack shaken off. Blue: a
	-- full bar of stamina, and the roll ready. (The joker: all three.)
	M.Fighter.prototype.cardLands = function(self, kind, k)
		if k == nil then
			k = 1
		end
		local is = function(_, q) return q == kind or kind == "joker" end
		local w = self.gun
		if is(nil, "red") and w and not (w.def.skillGun and w.def.skillGun ~= 0 and w.def.skillGun ~= "") then
			local need = (JS.get(w.def, "magSize", "get_magSize") or 0/0) - (w.ammo or 0/0)
			local got
			do
				local _t2
				if need > 0 then
					local _t1 = w.ammoSource and w.ammoSource.take and w.ammoSource.take(w.ammoSource, w.def.caliber, math.ceil(need * (k or 0/0)))
					_t2 = (if _t1 ~= nil then _t1 else 0)
				else
					_t2 = 0
				end
				got = _t2
			end
			if (got or 0/0) > 0 then
				if w:get_reloading() then
					w:cancelReload()
				end
				w.ammo = (w.ammo or 0/0) + (got or 0/0)
			end
		end
		if is(nil, "green") then
			if self.game.regen ~= false then
				self.hp = math.min((self.maxHp or 0/0), ((self.hp or 0/0) + (self.maxHp or 0/0) * 0.12 * (k or 0/0) or 0/0))
			end
			self.hackedT = 0
			self.jamT = 0
		end
		if is(nil, "blue") then
			self.stamina = 100
			self.winded = false
			self.rollCool = 0
			self.airRoll = true
		end
	end

	-- the blue card's burst: 1 the moment it lands, falling to nothing over CARD_BURST_T (a share of it, a share)
	M.Fighter.prototype.cardBurst = function(self)
		local m = (if self.card and self.card.on then self.card else nil)
		local al = self.allyCard
		local of = function(_, c, k)
				return (if c and c ~= 0 and c ~= "" and (c.kind == "blue" or c.kind == "joker") then (k or 0/0) * math.max(0, 1 - ((c.total or 0/0) - (c.left or 0/0)) / 0.7) else 0)
			end
		return math.max((of(nil, m, 1) or 0/0), (of(nil, al, 0.7) or 0/0))
	end

	-- Whoever's looking at the screen isn't fooled by this one being unseen: it's them, or someone on their side.
	M.Fighter.prototype.get_seesThrough = function(self)
		local v = self.game.viewer
		return not not (v and v ~= 0 and v ~= "") and (v == self or not JS.truthy(self.game:foes(v, self)) or not not JS.truthy(v.adaptSees and v.adaptSees(v, self)))
	end

	M.Fighter.prototype.get_hidden = function(self)
		return ((self:get_stealthed() and (not ((self.exposeT or 0/0) > 0))) or (not not (self.jump and self.jump ~= 0 and self.jump ~= ""))) or self:get_shade()
	end

	-- in the shadow kill, all but its last cut: a shadow - nowhere to be seen, nothing to hit
	M.Fighter.prototype.get_shade = function(self) return not not (self.reap and self.reap ~= 0 and self.reap ~= "") and self.reap.phase ~= "out" and self.reap.phase ~= "draw" end

	-- the cloak glitching: seen (as a flickering hologram) by everyone, just for a moment
	M.Fighter.prototype.get_glimpsed = function(self) return not not self.cloak and not self.cloak.out and (self.cloak.flick or 0/0) > 0 end

	-- (or was just now: online, a player went for them in that moment, and word of it took a moment to get here)
	M.Fighter.prototype.get_glimpsedLately = function(self) return not not self.cloak and not self.cloak.out and (self.cloak.flick or 0/0) > (-0.4) end

	M.Fighter.prototype.updateCloak = function(self, dt, c)
		local k = self.cloak
		if not k then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.onLadder and self.alive then
				self:goCloak()
			end
			return
		end
		if k.out then
			return
		end
		do
		local _t2 = (c.skill and c.skill ~= 0 and c.skill ~= "")
		if not _t2 then
			k.t = (k.t or 0/0) - (dt or 0/0)
			local _t1 = k.t
			_t2 = (_t1 or 0/0) <= 0
		end
			if _t2 then
				return self:uncloak()
			end
		end
		k.flick = (k.flick or 0/0) - (dt or 0/0)
		do
		k.flickIn = (k.flickIn or 0/0) - (dt or 0/0)
		local _t3 = k.flickIn
			if (_t3 or 0/0) <= 0 then
				k.flickIn = 2.5
				k.flick = 0.2
				self.game.fx:sparks(self.x, (self.y or 0/0) - 14, 4, 0, -1, "#c8b4ff")
			end
		end
	end

	M.Fighter.prototype.goCloak = function(self)
		do
		local _t1 = self:get_weapon()
			if _t1 and _t1:get_reloading() then
				self:get_weapon():cancelReload()
			end
		end
		self.cloak = {
				t = 8,
				saved = self.melee,
				slot = self.slot,
				out = false,
				used = false,
				prey = nil,
				flick = -9,
				flickIn = 2.5,
			}
		self.melee = M_combat_melee.MeleeWeapon.new(M.SHADE_KNIFE)
		self.melee.drawT = 0
		self.slot = 1
		self.quick = nil
		self.hook = nil
		self.fade = {t = 0, dur = 0.45, out = true, seed = math.random() * 100}
		self.game.fx:motes(self.x, self.y, 16, JS.arr({[0] = "#b89aff", "#8f6aff", "#e0d4ff", length = 3}))
		self.game.fx:vfx("glitter", self.x, (self.y or 0/0) - 15, {r = 16, n = 10, pal = "violet", size = 5, sq = 1.6, dur = 0.35})
	end

	-- back into view: the knife goes, what was in hand comes back
	M.Fighter.prototype.uncloak = function(self)
		local k = self.cloak
		if not (k and k ~= 0 and k ~= "") then
			return
		end
		self.cloak = nil
		self.lunge = nil
		self.melee = k.saved
		self.slot = k.slot
		self.skillCD = 10 * (if k.killed and k.killed ~= 0 and k.killed ~= "" then 0.4 else 1)
		self.settle = 0.1
		self.fade = {t = 0, dur = 0.3, out = false, seed = math.random() * 100}
		self.game.fx:vfx("glitter", self.x, (self.y or 0/0) - 15, {r = 14, n = 7, pal = "violet", size = 4, sq = 1.6, dur = 0.25})
		self.game.fx:motes(self.x, self.y, 10, JS.arr({[0] = "#b89aff", "#8f6aff", "#e0d4ff", length = 3}))
	end

	-- The cloak's one stab, at v (out of a roll): turned to face them, a dash in
	-- if they're a few steps off, the knife straight in if they're close - a
	-- critical if they've got their back to it. Gone out of reach: just seen.
	M.Fighter.prototype.stabAt = function(self, v)
		local k = self.cloak
		local s = self:seen(v)
		local dx = (s.x or 0/0) - (self.x or 0/0)
		local d = JS.hypot(dx, (s.y or 0/0) - (self.y or 0/0))
		if not k or k.out or not (v.alive and v.alive ~= 0 and v.alive ~= "") or d > 72 then
			return self:uncloak()
		end
		k.used = true
		k.prey = v
		k.backstab = (if ((self.x or 0/0) - (s.x or 0/0)) * ((if s.facing ~= nil then s.facing else v.facing) or 0/0) < 0 then v else nil)
		do
			local _t1 = math.sign(dx)
			self.facing = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else self.facing)
		end
		self.aim = math.atan2((s.y or 0/0) - 14 - ((self.y or 0/0) - 9), dx)
		if d >= 13 then
			self.lunge = {v = v, t = 0.35}
		else
			self.melee:attack()
		end
	end

	-- The nearest foe within r px - a circle round the body: beside it, above,
	-- below, from the air - with nothing solid between (catwalks don't count).
	M.Fighter.prototype.foeNear = function(self, r)
		local best = nil
		for _, v in JS.of(self.game.fighters) do
			if not (v.alive and v.alive ~= 0 and v.alive ~= "") or v == self or JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed")) or not JS.truthy(self.game:foes(self, v)) then
				continue
			end
			local s = self:seen(v)
			local d = JS.hypot((s.x or 0/0) - (self.x or 0/0), (s.y or 0/0) - (self.y or 0/0))
			if d >= (r or 0/0) or not JS.truthy(self.game:los(self.x, (self.y or 0/0) - 14, s.x, (s.y or 0/0) - 14)) then
				continue
			end
			r = d
			best = v
		end
		return best
	end

	-- Where this fighter has v to go by: online, a player goes by where they saw v on their own
	-- screen, a moment ago (see pastOf in online.js); anyone else, where v is.
	M.Fighter.prototype.seen = function(self, v)
		local _t1 = (if self.rewind and self.rewind ~= 0 and self.rewind ~= "" and self.rewind == self.rewind then self.game.pastOf and self.game.pastOf(self.game, v, self.rewind) else self.rewind)
		return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else v)
	end

	-- Who the cloak's stab goes for: the nearest in reach. Online, it's whoever that was on the
	-- player's own screen (preyHint; null for nobody), if that's anywhere near right here too.
	M.Fighter.prototype.stabVictim = function(self)
		local h = self.preyHint
		if h == nil then
			return self:foeNear(64)
		end
		if not JS.truthy(h and h.alive) or JS.truthy(JS.get(h, "hidden", "get_hidden")) and not JS.truthy(JS.get(h, "glimpsedLately", "get_glimpsedLately")) or not JS.truthy(self.game:foes(self, h)) then
			return nil
		end
		local s = self:seen(h)
		return (if JS.hypot((s.x or 0/0) - (self.x or 0/0), (s.y or 0/0) - (self.y or 0/0)) < 88 and JS.truthy(self.game:los(self.x, (self.y or 0/0) - 14, s.x, (s.y or 0/0) - 14)) then h else nil)
	end

	-- cloaked, with the stab still to use: who it could dash in on right now (marked with a "!")
	M.Fighter.prototype.stabTarget = function(self)
		local k = self.cloak
		return (if k and not k.out and not k.used and not (self.roll and self.roll ~= 0 and self.roll ~= "") then self:foeNear(64) else nil)
	end

	-- ---------- the shadow clone (skill, Q) ----------
	-- Q: a burst of mist, and out of it a double of you - your gun, your health
	-- (as a share of a quarter of yours) - that fights on its own, if not well.
	-- You're unseen for a moment (you can roll); when that's up, the double goes
	-- too. Hurt: you're seen (the double fights on). Attack, or the double is
	-- killed (or runs out): it goes up in mist and you're seen.
	M.Fighter.prototype.updateDecoy = function(self, dt, c)
		do
		local _t2 = self.veil
		if _t2 then
			self.veil.t = (self.veil.t or 0/0) - (dt or 0/0)
			local _t1 = self.veil.t
			_t2 = (_t1 or 0/0) <= 0
		end
			if _t2 then
				self:dropDecoy()
			end
		end
		do
		local _t4 = self.decoy and self.decoy ~= 0 and self.decoy ~= ""
		if _t4 then
			self.decoyLife = (self.decoyLife or 0/0) - (dt or 0/0)
			local _t3 = self.decoyLife
			_t4 = (_t3 or 0/0) <= 0
		end
			if _t4 then
				self:dropDecoy()
			end
		end
		if c.skill and c.skill ~= 0 and c.skill ~= "" and not (self.decoy and self.decoy ~= 0 and self.decoy ~= "") and (self.skillCD or 0/0) <= 0 and not self.onLadder and self.alive then
			self:castDecoy()
		end
	end

	M.Fighter.prototype.castDecoy = function(self)
		local d = self.game.spawnDecoy and self.game.spawnDecoy(self.game, self)
		if not (d and d ~= 0 and d ~= "") then
			return
		end
		self.decoy = d
		self.decoyLife = 10
		self.game.fx:vfx("ring", self.x, (self.y or 0/0) - 14, {r = 30, pal = "ice", w = 4, sq = 1.3})
		self.veil = {t = 3}
		self.hook = nil
		self.powered = {after = -1, hit = -1}
		-- only you see it happen: to anyone else the double just carries on being you
		self.fade = {t = 0, dur = 0.4, out = true, seed = math.random() * 100, rgb = M.SHADOW, secret = true}
		self.game.fx:mist(self.x, self.y, 26, self)
		self.game.fx:motes(self.x, self.y, 10, JS.arr({[0] = "#9aaee8", "#c8d4ff", "#5a6a9a", length = 3}), self)
	end

	-- out of the veil: back into view
	M.Fighter.prototype.unveil = function(self)
		if not self.veil then
			return
		end
		self.veil = nil
		self.fade = {t = 0, dur = 0.3, out = false, seed = math.random() * 100, rgb = M.SHADOW}
		self.game.fx:mist(self.x, self.y, 10)
	end

	-- the double goes (and you come out, if you're still unseen); the wait starts
	M.Fighter.prototype.dropDecoy = function(self)
		local d = self.decoy
		if not (d and d ~= 0 and d ~= "") then
			return
		end
		self.decoy = nil
		self.game:dropDecoy(d)
		self:unveil()
		self.skillCD = 12
		if self.powered and (self.powered.after or 0/0) < 0 then
			self.powered.after = 2
		end
	end

	-- ---------- archery (skill, Q) ----------
	-- Q: a bow of green light drawn back for a second (slowed, hands full) while
	-- it locks on to every foe in reach - a green reticle closing on each and a
	-- laser to them, for everyone to see. Loosed: one arrow up into the air that
	-- bursts into an arrow for each one locked (see main.js: they curve after
	-- their targets, but not so hard they can't be dodged, and walls stop them).
	M.Fighter.prototype.get_bowHand = function(self) return {x = (self.x or 0/0) + (self.facing or 0/0) * 3, y = (self.y or 0/0) - 32 + (self.pose.body or 0/0)} end

	-- where the shot bursts: straight up over the bow, under the ceiling if there is one
	M.Fighter.prototype.burstPoint = function(self)
		local h = self:get_bowHand()
		local L = self.game.level
		local top = (h.y or 0/0) - 10 - 72
		local y = (h.y or 0/0) - 10
		while y > top and not JS.truthy(L:solidAt(h.x, y - 8)) do
			y = y - 2
		end
		return {x = h.x, y = y}
	end

	M.Fighter.prototype.updateArchery = function(self, dt, c)
		local b = self.bow
		if not b then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.onLadder and self.alive then
				self.bow = {t = 0, locks = JS.arr({length = 0}), fired = false, out = 0}
				self.game.fx:motes(self.x, self.y, 10, JS.arr({[0] = "#7aff8a", "#c8ffc8", "#2ad05a", length = 3}))
			end
			return
		end
		if b.fired then
			do
			b.out = (b.out or 0/0) + (dt or 0/0)
			local _t1 = b.out
				if (_t1 or 0/0) > 0.25 then
					self.bow = nil
				end
			end
			return
		end
		b.t = (b.t or 0/0) + (dt or 0/0)
		b.point = self:burstPoint()
		for _, v in JS.of(self.game.fighters) do
			if b.locks.length >= 6 then
				break
			end
			if v == self or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not JS.truthy(self.game:foes(self, v)) or b.locks:some(function(_, l) return l.v == v end) then
				continue
			end
			if JS.hypot((v.x or 0/0) - (self.x or 0/0), (v.y or 0/0) - (self.y or 0/0)) <= 300 then
				b.locks:push({v = v, t = 0})
			end
		end
		b.locks = b.locks:filter(function(_, l)
				return ((if l.v.alive and l.v.alive ~= 0 and l.v.alive ~= "" and l.v.alive == l.v.alive then not (l.v.vanish and l.v.vanish ~= 0 and l.v.vanish ~= "") else l.v.alive)) and (JS.hypot((l.v.x or 0/0) - (self.x or 0/0), (l.v.y or 0/0) - (self.y or 0/0)) <= 375)
			end)
		for _, l in JS.nextItem, b.locks, -1 do
			l.t = JS.add(l.t, dt)
			l.v.exposeT = 0.3
		end
		if (b.t or 0/0) >= 1 then
			b.fired = true
			self.skillCD = 14
			if self.game.loose then
				self.game.loose(self.game, self, b.locks:map(function(_, l) return l.v end), b.point)
			end
		end
	end

	-- After the lighting, for everyone to see: the circle of runes at the feet, the sigil where the shot will burst,
	-- the lasers to everything locked on and a mark on each (see archery.js).
	M.Fighter.prototype.drawArchery = function(self, ctx)
		local b = self.bow
		if not b or not self.alive then
			return
		end
		local k = math.min(1, (b.t or 0/0) / 1)
		local t = self.game.time
		local fade = (if b.fired then math.max(0, 1 - (b.out or 0/0) / 0.25) else 1)
		local h = self:get_bowHand()
		local ny = (((h.y or 0/0) + (M.CRYSTAL_BOW.tipY or 0/0) or 0/0) + 2 or 0/0) + (if b.fired then 0 else 8 * k)
		M_arena_archery.drawArcheryCast(nil, ctx, self.x, self.y, h, {x = h.x, y = (ny or 0/0) - 26}, (if b.point ~= nil then b.point else self:burstPoint()), (if b.fired then JS.arr({length = 0}) else b.locks), k, fade, t, b.fired)
		for _, l in JS.nextItem, b.locks, -1 do
			M_arena_archery.drawArcheryMark(nil, ctx, math.floor((l.v.x or 0/0) + 0.5), math.floor((l.v.y or 0/0) - 14 + 0.5), math.min(1, (l.t or 0/0) / 0.35), t, fade)
		end
	end

	-- Drawing the bow (with the body, in place of the arms): the crystal bow held
	-- up over the head by its grip, the string pulled down to the chin as it
	-- charges with an arrow of light on it, a fist round the grip and the other
	-- hand at the string. Loosed: the string springs back, the bow fades.
	M.Fighter.prototype.drawBowArms = function(self, ctx)
		local b = self.bow
		local h = self:get_bowHand()
		local B = M.CRYSTAL_BOW
		local k = math.min(1, (b.t or 0/0) / 1)
		local fade = (if b.fired then math.max(0, 1 - (b.out or 0/0) / 0.25) else 1)
		local put = function(_, x, y, col)
				ctx.fillStyle = col
				ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5), 1, 1)
			end
		local nx = h.x
		local ny = (((h.y or 0/0) + (B.tipY or 0/0) or 0/0) + 2 or 0/0) + (if b.fired then 0 else 8 * k)
		ctx.globalAlpha = fade
		ctx:drawImage(B.img, math.floor((h.x or 0/0) - (B.cx or 0/0) + 0.5), math.floor((h.y or 0/0) - (B.cy or 0/0) + 0.5))
		for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
			local tx = (h.x or 0/0) + (side or 0/0) * 14
			local ty = (h.y or 0/0) + (B.tipY or 0/0)
			for i = 0, 16 do
				local u = i / 16
				put(nil, (tx or 0/0) + ((nx or 0/0) - (tx or 0/0)) * u, (ty or 0/0) + ((ny or 0/0) - (ty or 0/0)) * u, (if JS.truthy(math.fmod(i, 2)) then "#c8ffd0" else "#f0fff0"))
			end
		end
		if not b.fired then
			for i = 0, 26 do
				put(nil, nx, (ny or 0/0) - i, (if i > 23 then "#ffffff" else (if i < 3 then "#2ad05a" else "#b8ffc8")))
			end
			local hy = (ny or 0/0) - 26
			for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
				for j = 1, 2 do
					put(nil, (nx or 0/0) + (side or 0/0) * j, hy + j + 1, "#e8ffe8")
				end
			end
			for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
				for j = 1, 2 do
					put(nil, (nx or 0/0) + (side or 0/0) * j, (ny or 0/0) - j + 1, "#3ae06a")
				end
			end
		end
		ctx.globalAlpha = 1
		-- a fist round the grip, lying flat (the bow's held level); the other upright at the string
		ctx:save()
		ctx:translate(math.floor((h.x or 0/0) + 0.5), math.floor((h.y or 0/0) + 0.5))
		ctx:rotate(1.5707963267948966)
		M.drawHand(nil, ctx, "grab", 0, 0)
		ctx:restore()
		M.drawHand(nil, ctx, "grab", math.floor((nx or 0/0) + 0.5), math.floor(((ny or 0/0) + 1 or 0/0) + 0.5))
	end

	-- ---------- murasaki (skill, Q) ----------
	-- Q: weapons away, hands out - a red black-hole orb at one side, a blue at
	-- the other; they close in, circling each other, and hit (a white flash, a
	-- shockwave) and out of that comes a purple one, crackling with lightning,
	-- in front of you. Then it goes, straight down the aim (see main.js: it
	-- erases everything it passes through, walls no matter). Slowed right down
	-- while it builds, and no attacking or rolling.
	M.Fighter.prototype.muraPoints = function(self)
		local m = self.mura
		local t = m.t
		local c = {x = self.x, y = (self.y or 0/0) - 17 + (self.pose.body or 0/0)}
		local a = self.aim
		local front = {x = (c.x or 0/0) + math.cos((a or 0/0)) * 14, y = (c.y or 0/0) + math.sin((a or 0/0)) * 14}
		local side = function(_, s) return {x = (c.x or 0/0) + (s or 0/0) * 17, y = (c.y or 0/0) - 2} end
		if (t or 0/0) < 0.42 then
			return {red = side(nil, -1), blue = side(nil, 1), front = front, grow = math.min(1, (t or 0/0) / 0.28)}
		end
		local k = math.min(1, ((t or 0/0) - 0.42) / 0.32)
		local e = k * k * (3 - 2 * k)
		-- closing in on the point in front, swinging round each other as they go
		local at = function(_, s)
				local p = side(nil, s)
				local sw = math.sin(e * 3.141592653589793) * 7 * (s or 0/0)
				return {x = ((p.x or 0/0) + ((front.x or 0/0) - (p.x or 0/0)) * e or 0/0) - math.sin((a or 0/0)) * sw, y = ((p.y or 0/0) + ((front.y or 0/0) - (p.y or 0/0)) * e or 0/0) + math.cos((a or 0/0)) * sw}
			end
		return {red = at(nil, -1), blue = at(nil, 1), front = front, grow = 1, merged = (t or 0/0) >= 0.74}
	end

	M.Fighter.prototype.updateMurasaki = function(self, dt, c)
		local m = self.mura
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.onLadder and self.alive then
				self.mura = {t = 0, flash = false}
			end
			return
		end
		local before = m.t
		m.t = (m.t or 0/0) + (dt or 0/0)
		if (before or 0/0) < 0.74 and (m.t or 0/0) >= 0.74 then
			-- the collision: a white flash, a burst of red, blue and purple
			local p = self:muraPoints().front
			self.game.fx:sparks(p.x, p.y, 14, 0, 0, "#ffffff")
			self.game.fx:sparks(p.x, p.y, 8, -1, 0, "#ff6a7a")
			self.game.fx:sparks(p.x, p.y, 8, 1, 0, "#6ab8ff")
			self.game.lights:flash(p.x, p.y, 80, "200, 140, 255", 0.15)
			if self.game.viewer == self then
				if self.game.kick then
					self.game.kick(self.game, 0, -3)
				end
			end
			m.flashT = 0
		end
		if m.flashT ~= nil then
			m.flashT = JS.add(m.flashT, dt)
		end
		if (m.t or 0/0) >= 1.1 then
			local p = self:muraPoints().front
			if self.game.hollowPurple then
				self.game.hollowPurple(self.game, self, p.x, p.y, self.aim)
			end
			self.game.fx:vfx("ring", p.x, p.y, {r = 30, pal = "void", w = 6})
			self.game.fx:vfx("star", p.x, p.y, {r = 20, pal = "void", dur = 0.35})
			self.vx = (self.vx or 0/0) - math.cos((self.aim or 0/0)) * 140
			self.skillCD = 18
			self.mura = nil
		end
	end

	-- Hands open toward the orbs (each to its own side), then both reaching out to the purple.
	M.Fighter.prototype.drawMuraArms = function(self, ctx)
		local P_ = self:muraPoints()
		if not P_.merged then
			for _, o in JS.nextItem, JS.arr({[0] = P_.red, P_.blue, length = 2}), -1 do
				M.drawHand(nil, ctx, "open", math.floor(((self.x or 0/0) + ((o.x or 0/0) - (self.x or 0/0)) * 0.55 or 0/0) + 0.5), math.floor(((o.y or 0/0) + 3 or 0/0) + 0.5))
			end
		else
			local a = self.aim
			M.drawHand(nil, ctx, "open", math.floor(((self.x or 0/0) + math.cos((a or 0/0)) * 8 or 0/0) + 0.5), math.floor((self.y or 0/0) - 15 + math.sin((a or 0/0)) * 8 + 0.5))
			M.drawHand(nil, ctx, "open", math.floor(((self.x or 0/0) + math.cos((a or 0/0)) * 5 or 0/0) - (self.facing or 0/0) + 0.5), math.floor((self.y or 0/0) - 12 + math.sin((a or 0/0)) * 5 + 0.5))
		end
	end

	-- After the lighting: the orbs, the flash where they meet, the purple and its
	-- lightning, and a faint purple line down the aim (anyone can see it coming).
	M.Fighter.prototype.drawMurasaki = function(self, ctx)
		local m = self.mura
		if not m or not self.alive then
			return
		end
		local P_ = self:muraPoints()
		local t = self.game.time
		-- the aim
		local a = self.aim
		ctx.fillStyle = "#c070ff"
		for i = 12, 219, 4 do
			ctx.globalAlpha = 0.35 * math.min(1, (m.t or 0/0) / 0.4) * (1 - i / 220)
			ctx:fillRect(math.floor(((P_.front.x or 0/0) + math.cos((a or 0/0)) * i or 0/0) + 0.5), math.floor(((P_.front.y or 0/0) + math.sin((a or 0/0)) * i or 0/0) + 0.5), 2, 1)
		end
		ctx.globalAlpha = 1
		if not P_.merged then
			local R_ = 5 * (P_.grow or 0/0)
			M_arena_void.drawOrb(nil, ctx, P_.red.x, P_.red.y, R_, M_arena_void.ORB.red, t)
			M_arena_void.drawOrb(nil, ctx, P_.blue.x, P_.blue.y, R_, M_arena_void.ORB.blue, (t or 0/0) + 1.3)
			return
		end
		local k = math.min(1, ((m.t or 0/0) - 0.74) / 0.3600000000000001)
		local f = (if m.flashT ~= nil then m.flashT else 9)
		if (f or 0/0) < 0.12 then
			-- the flash where they hit: a white disc and a ring thrown off
			ctx.fillStyle = "#ffffff"
			local r = 4 + (f or 0/0) * 60
			for i = 0, 47 do
				local q = i / 48 * 3.141592653589793 * 2
				ctx:fillRect(math.floor(((P_.front.x or 0/0) + math.cos(q) * r or 0/0) + 0.5), math.floor(((P_.front.y or 0/0) + math.sin(q) * r or 0/0) + 0.5), 1, 1)
			end
			ctx:beginPath()
			ctx:arc(P_.front.x, P_.front.y, 7 * (1 - (f or 0/0) / 0.12) + 2, 0, 6.283185307179586)
			ctx:fill()
		end
		do
			local _t2 = ctx
			local _t3 = ctx
			local _t4 = P_.front.x
			local _t5 = P_.front.y
			local _t6 = 5 + 6 * k
			local _t7 = t
			if m.pix == nil then
				m.pix = {}
			end
			local _t1 = m.pix
			M_arena_void.drawVoidHole(nil, _t2, _t3, _t4, _t5, _t6, _t7, 3, _t1)
		end
		M_arena_void.drawBolts(nil, ctx, P_.front.x, P_.front.y, 5 + 6 * k, 2 + math.floor(k * 4 + 0.5), t, 10 + k * 12)
	end

	-- ---------- flame fist (skill, Q) ----------
	-- Q: weapons away, fists up in a guard and set alight - the fire builds on
	-- them, embers drawn in (slowed right down, no attacking or rolling while it
	-- does) - then off like a shot down the aim, a comet of fire, and the first
	-- foe in the way takes the punch: a terrible hit and flung away, and it all
	-- goes up round them (see main.js: the blast). A wall or the floor in the
	-- way, it goes off there; nothing at all, it goes off at the end of the dash.
	M.Fighter.prototype.updateBlaze = function(self, dt, c)
		local b = self.blaze
		if not b then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.onLadder and not (self.roll and self.roll ~= 0 and self.roll ~= "") and self.alive then
				self.blaze = {phase = "charge", t = 0, a = self.aim, dist = 0, trail = JS.arr({length = 0}), seed = math.random() * 100}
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
		b.t = (b.t or 0/0) + (dt or 0/0)
		if b.phase == "charge" then
			b.a = self.aim
			local p = self:blazeFist()
			if math.random() < 12 * (dt or 0/0) then
				self.game.fx:sparks(p.x, p.y, 1, 0, -1, (if math.random() < 0.5 then "#ffd27a" else "#ff8a3a"))
			end
			if (b.t or 0/0) >= 0.7 then
				-- off: a burst of flame where it leaves, and a jolt
				b.phase = "dash"
				b.t = 0
				self.onLadder = false
				self.crouch = false
				self.game.fx:sparks(self.x, (self.y or 0/0) - 14, 10, -math.cos((b.a or 0/0)), -math.sin((b.a or 0/0)), "#ffb04a")
				self.game.fx:smoke(self.x, (self.y or 0/0) - 8, 4)
				self.game.lights:flash(self.x, (self.y or 0/0) - 14, 70, "255, 140, 60", 0.15)
				if self.game.blazeGo then
					self.game.blazeGo(self.game, self, self.x, (self.y or 0/0) - 14, b.a)
				end
				self.game.fx:vfx("ring", self.x, (self.y or 0/0) - 14, {r = 26, pal = "fire", w = 5, sq = 0.8})
				if self.game.viewer == self then
					if self.game.kick then
						self.game.kick(self.game, -math.cos((b.a or 0/0)) * 3, -math.sin((b.a or 0/0)) * 3)
					end
				end
			end
		elseif b.phase == "hit" and (b.t or 0/0) >= 0.3 then
			self.blaze = nil
			self.skillCD = 9
			return
		end
		if b.phase ~= "charge" then
			self.aim = b.a
			self.facing = (if math.cos((b.a or 0/0)) >= 0 then 1 else -1)
		end
	end

	-- Each step of the dash (after moving `moved` px): the trail of fire behind, and
	-- whether the fist has met someone, or a wall, or the end of its reach.
	M.Fighter.prototype.blazeStep = function(self, moved, dt)
		local b = self.blaze
		local ux = math.cos((b.a or 0/0))
		local uy = math.sin((b.a or 0/0))
		b.dist = (b.dist or 0/0) + (moved or 0/0)
		b.trail:unshift({x = self.x, y = self.y})
		JS.setLength(b.trail, math.min(b.trail.length, 9))
		local p = self:blazeFist()
		for _, v in JS.of(self.game.fighters) do
			if v == self or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not JS.truthy(self.game:foes(self, v)) then
				continue
			end
			local s = self:seen(v)
			if math.abs((s.x or 0/0) - (p.x or 0/0)) > 11 or (p.y or 0/0) < (s.y or 0/0) - 34 or (p.y or 0/0) > ((s.y or 0/0) + 4 or 0/0) then
				continue
			end
			return self:blazeLand(p.x, p.y, v)
		end
		if (moved or 0/0) < 560 * (dt or 0/0) * 0.35 then
			return self:blazeLand((p.x or 0/0) + ux * 3, (p.y or 0/0) + uy * 3, nil)
		end
		if (b.dist or 0/0) >= 180 then
			self:blazeLand(p.x, p.y, nil)
		end
	end

	M.Fighter.prototype.blazeLand = function(self, x, y, v)
		local b = self.blaze
		local ux = math.cos((b.a or 0/0))
		local uy = math.sin((b.a or 0/0))
		b.phase = "hit"
		b.t = 0
		if v and v ~= 0 and v ~= "" then
			v.hitHow = "FLAME FIST"
			-- (caught firing - the gun in their hands, a shot just gone: it's knocked out of them)
			local firing
			do
				local _t1 = v.slot == 2 and v.gun
				firing = ((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (v.gun.def.skillGun and v.gun.def.skillGun ~= 0 and v.gun.def.skillGun ~= "") else _t1)) and (((if v.lastFireT ~= nil then v.lastFireT else 9) or 0/0) < 0.4)
			end
			v:hurt(150, self, ux * 720, (-300) + uy * 200)
			if firing and v.alive and v.alive ~= 0 and v.alive ~= "" then
				do
					local _t3
					if self.game.disarm then
						local _t2 = v
						local _t1 = math.sign(ux)
						_t3 = self.game.disarm(self.game, _t2, (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else self.facing))
					end
				end
			end
		end
		-- knocked back off it
		self.vx = -ux * 110
		self.vy = math.min(0, -uy * 80) - 90
		if self.game.flameFist then
			self.game.flameFist(self.game, self, x, y, b.a, v)
		end
	end

	-- where the burning fist is: drawn right back behind you while it charges
	-- (the other up in a guard in front), then thrown out down the line (and
	-- drawn back in after)
	M.Fighter.prototype.blazeFist = function(self, lead)
		if lead == nil then
			lead = true
		end
		local b = self.blaze
		local f = self.facing
		local y = JS.add(self.y, self.pose.body)
		if b.phase == "charge" then
			local k = math.min(1, (b.t or 0/0) / 0.18)
			return (if lead then {x = (self.x or 0/0) + (f or 0/0) * (4 - 12 * k), y = (y or 0/0) - 14 + k} else {x = (self.x or 0/0) + (f or 0/0) * 6, y = (y or 0/0) - 15})
		end
		if not lead then
			return {x = (self.x or 0/0) - (f or 0/0), y = (y or 0/0) - 14}
		end
		local reach = (if b.phase == "dash" then 11 else 11 - 6 * math.min(1, (b.t or 0/0) / 0.3))
		return {x = (self.x or 0/0) + math.cos((b.a or 0/0)) * reach, y = (y or 0/0) - 15 + math.sin((b.a or 0/0)) * reach}
	end

	-- the wind-up (the punching fist back, the other up in front, shaking as the fire grows), then the punch
	M.Fighter.prototype.drawBlazeArms = function(self, ctx)
		local b = self.blaze
		local k = (if b.phase == "charge" then math.min(1, (b.t or 0/0) / 0.7) else 0)
		local sh = function(_) return math.floor((math.random() - 0.5) * k * 1.6 + 0.5) end
		local back = self:blazeFist(false)
		local lead = self:blazeFist(true)
		M.drawHand(nil, ctx, "open", math.floor((back.x or 0/0) + 0.5) + (sh(nil) or 0/0), math.floor((back.y or 0/0) + 0.5) + (sh(nil) or 0/0))
		M.drawHand(nil, ctx, "open", math.floor((lead.x or 0/0) + 0.5) + (sh(nil) or 0/0), math.floor((lead.y or 0/0) + 0.5) + (sh(nil) or 0/0))
	end

	-- After the lighting: the fire. Charging: the fists alight and burning
	-- higher, a heat-glow round you, embers spiralling in, a faint line of fire
	-- down the aim. Dashing: orange afterimages of you down the way you came, the
	-- fist a comet of flame streaming back, fire left hanging in the air behind.
	M.Fighter.prototype.drawBlaze = function(self, ctx)
		local b = self.blaze
		if not b or not self.alive then
			return
		end
		local t = self.game.time
		local ux = math.cos((b.a or 0/0))
		local uy = math.sin((b.a or 0/0))
		local p = self:blazeFist(true)
		if b.phase == "charge" then
			local k = math.min(1, (b.t or 0/0) / 0.7)
			local q = self:blazeFist(false)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			local gr = ctx:createRadialGradient(self.x, (self.y or 0/0) - 14, 0, self.x, (self.y or 0/0) - 14, 36)
			gr:addColorStop(0, "rgba(255, 120, 40, " .. JS.str(0.28 * k) .. ")")
			gr:addColorStop(1, "rgba(255, 80, 0, 0)")
			ctx.fillStyle = gr
			ctx:fillRect((self.x or 0/0) - 36, (self.y or 0/0) - 50, 72, 72)
			ctx:restore()
			-- the aim
			ctx.fillStyle = "#ff9a3a"
			for i = 14, 179, 5 do
				ctx.globalAlpha = 0.35 * k * (1 - i / 180)
				ctx:fillRect(math.floor(((self.x or 0/0) + ux * i or 0/0) + 0.5), math.floor((((self.y or 0/0) - 15 + (self.pose.body or 0/0) or 0/0) + uy * i or 0/0) + 0.5), 2, 1)
			end
			-- embers drawn in to the fists
			for i = 0, 11 do
				local ph = math.fmod((t or 0/0) * 1.7 + i / 12, 1)
				local ang = i * 2.39 + (t or 0/0) * 4
				local r = 4 + (1 - ph) * 24
				ctx.globalAlpha = ph * (0.3 + 0.7 * k)
				ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#ffb04a" else "#fff0b0")
				ctx:fillRect(math.floor(((p.x or 0/0) + math.cos(ang) * r or 0/0) + 0.5), math.floor(((p.y or 0/0) + math.sin(ang) * r or 0/0) + 0.5), 1, 1)
			end
			ctx.globalAlpha = 1
			M_arena_flame.drawFireSwirl(nil, ctx, self.x, self.y, p.x, p.y, k, t, b.seed)
			M_arena_flame.drawFlame(nil, ctx, q.x, q.y, 0.8 + k * 1.4, t, (b.seed or 0/0) + 5)
			M_arena_flame.drawFlame(nil, ctx, p.x, p.y, 2 + k * 4.5, t, b.seed)
			return
		end
		if b.phase == "dash" then
			-- afterimages: you, burned orange, down the way you came
			local c
			do
				local _t1 = JS.iterable(self:paintSelf(0.8, "255, 110, 30"))
				c = _t1[0]
			end
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			b.trail:forEach(function(_, q, i)
					if math.fmod((i or 0/0), 2) == 0 or (i or 0/0) > 7 then
						return
					end
					ctx.globalAlpha = 0.5 * (1 - (i or 0/0) / 8)
					ctx:drawImage(c, math.floor((q.x or 0/0) + 0.5) - 32, math.floor((q.y or 0/0) + 0.5) - 50)
				end)
			ctx:restore()
			-- fire left hanging behind
			b.trail:forEach(function(_, q, i)
					if i == 0 then
						return
					end
					M_arena_flame.drawFlame(nil, ctx, (q.x or 0/0) + ux * 11, (q.y or 0/0) - 15 + uy * 11, 4.5 * (1 - (i or 0/0) / b.trail.length), t, (b.seed or 0/0) + (i or 0/0) * 7, 0, -1, 1.7)
				end)
			-- speed lines past you
			ctx.fillStyle = "rgba(255, 230, 180, 0.7)"
			for i = 0, 4 do
				local o = math.fmod(i * 37 + math.floor((t or 0/0) * 60), 22) - 11
				local sx = (self.x or 0/0) - ux * (14 + i * 6) - uy * o
				local sy = (self.y or 0/0) - 14 - uy * (14 + i * 6) + ux * o
				for s = 0, 7 do
					ctx:fillRect(math.floor(sx - ux * s + 0.5), math.floor(sy - uy * s + 0.5), 1, 1)
				end
			end
			M_arena_flame.drawFireHelix(nil, ctx, b.trail, b.a, t, b.seed)
			-- the comet: the fist in a great flame streaming back
			M_arena_flame.drawFlame(nil, ctx, p.x, p.y, 6.5, t, b.seed, -ux, -uy, 4.2)
			return
		end
		-- coming out of it: the fist still burning, going out
		M_arena_flame.drawFlame(nil, ctx, p.x, p.y, 4 * (1 - (b.t or 0/0) / 0.3), t, b.seed)
	end

	-- ---------- galaxy (skill, Q) ----------
	-- Q: weapons away, both hands out toward where you aim - a magic circle opens
	-- there (as far off as GAL_RANGE) and stays there while it's cast, light
	-- streaming from your hands into it (slowed right down, no attacking or
	-- rolling); cast, a black hole opens in it, drags everyone near in and goes
	-- off (see main.js). You're free the moment it's cast.
	-- where it's being cast: the aim point, no further than GAL_RANGE from your chest, and on this side of
	-- any wall in the way (catwalks don't count)
	M.Fighter.prototype.galPoint = function(self)
		local sx = self.x
		local sy = (self.y or 0/0) - 16
		local t = (if self.aimTarget ~= nil then self.aimTarget else {x = (sx or 0/0) + math.cos((self.aim or 0/0)) * 140, y = sy + math.sin((self.aim or 0/0)) * 140})
		local dx = (t.x or 0/0) - (sx or 0/0)
		local dy = (t.y or 0/0) - sy
		local d
		do
			local _t1 = JS.hypot(dx, dy)
			d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local r = math.min(d, 240)
		local L = self.game.level
		for at = 2, r + 2 - 1e-9, 2 do
			if not JS.truthy(L:solidAt((sx or 0/0) + dx / d * math.min(at, r), sy + dy / d * math.min(at, r))) then
				continue
			end
			local back = math.max(0, math.min(at, r) - 8)
			return {x = (sx or 0/0) + dx / d * back, y = sy + dy / d * back}
		end
		return {x = (sx or 0/0) + dx / d * r, y = sy + dy / d * r}
	end

	M.Fighter.prototype.updateGalaxy = function(self, dt, c)
		local m = self.gal
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.onLadder and not (self.roll and self.roll ~= 0 and self.roll ~= "") and self.alive then
				self.gal = JS.assign({}, {t = 0}, self:galPoint(), {seed = math.random() * 100})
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
		m.t = (m.t or 0/0) + (dt or 0/0)
		if (m.t or 0/0) >= 0.8 then
			if self.game.galaxy then
				self.game.galaxy(self.game, self, m.x, m.y, m.seed)
			end
			self.game.fx:vfx("ring", m.x, m.y, {r = 46, pal = "void", w = 5, dur = 0.4})
			self.game.fx:vfx("glitter", m.x, m.y, {r = 30, n = 10, pal = "volt", size = 5, dur = 0.4})
			self.gal = nil
			self.skillCD = 16
		end
	end

	-- both hands held out open toward the circle
	M.Fighter.prototype.drawGalArms = function(self, ctx)
		local m = self.gal
		local y = JS.add(self.y, self.pose.body)
		local a = math.atan2((m.y or 0/0) - ((y or 0/0) - 15), (m.x or 0/0) - (self.x or 0/0))
		M.drawHand(nil, ctx, "open", math.floor(((self.x or 0/0) + math.cos(a) * 8 or 0/0) + 0.5), math.floor((y or 0/0) - 16 + math.sin(a) * 8 + 0.5))
		M.drawHand(nil, ctx, "open", math.floor(((self.x or 0/0) + math.cos(a) * 6 or 0/0) - (self.facing or 0/0) + 0.5), math.floor((y or 0/0) - 12 + math.sin(a) * 6 + 0.5))
	end

	-- After the lighting: light streaming from your hands into the circle being cast (the circle: see main.js).
	M.Fighter.prototype.drawGalCast = function(self, ctx)
		local m = self.gal
		if not m or not self.alive then
			return
		end
		local t = self.game.time
		local y = (JS.add(self.y, self.pose.body) or 0/0) - 15
		local a = math.atan2((m.y or 0/0) - y, (m.x or 0/0) - (self.x or 0/0))
		local hx = (self.x or 0/0) + math.cos(a) * 9
		local hy = y + math.sin(a) * 9
		local d = JS.hypot((m.x or 0/0) - (hx or 0/0), (m.y or 0/0) - hy)
		for i = 0, 13 do
			local ph = math.fmod((t or 0/0) * 1.8 + i / 14, 1)
			local w = math.sin(ph * 3.141592653589793 * 3 + i) * 3
			ctx.globalAlpha = math.sin(ph * 3.141592653589793) * math.min(1, (m.t or 0/0) * 4)
			ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#7af0ff" else "#b67aff")
			ctx:fillRect(math.floor(((hx or 0/0) + math.cos(a) * d * ph or 0/0) - math.sin(a) * w + 0.5), math.floor(hy + math.sin(a) * d * ph + math.cos(a) * w + 0.5), 1, 1)
		end
		ctx.globalAlpha = 1
	end

	-- ---------- flying swords (skill, Q) ----------
	-- Q: weapons away, both hands thrown up - a magic circle opens upright behind you (slowed right down, no
	-- attacking or rolling) - and out of it come swords of light, to hang in a fan behind you and go for whoever
	-- comes near, one blow each (see main.js). They're paid for in stamina: the whole bar goes at once, a sword for
	-- every 20 of it, up to five. The wait starts when the last of them has gone.
	M.Fighter.prototype.updateSummon = function(self, dt, c)
		local m = self.summon
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and not self.swordsOut and not self.onLadder and not (self.roll and self.roll ~= 0 and self.roll ~= "") and self.alive and (self.stamina or 0/0) >= 20 then
				self.summon = {t = 0, seed = math.random() * 100, n = math.min(5, math.floor((self.stamina or 0/0) / 20))}
				self.game.fx:vfx("glitter", self.x, (self.y or 0/0) - 40, {r = 26, n = 12, pal = "volt", size = 6, sq = 0.6, dur = 0.6})
				self.stamina = 0
				self.sprinting = false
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
		m.t = (m.t or 0/0) + (dt or 0/0)
		if (m.t or 0/0) >= 0.6 then
			if self.game.summonSwords then
				self.game.summonSwords(self.game, self, m.seed, m.n)
			end
			self.summon = nil
			self.swordsOut = true
		end
	end

	-- both hands thrown up overhead, open, trembling with it
	M.Fighter.prototype.drawSumArms = function(self, ctx)
		local y = JS.add(self.y, self.pose.body)
		local sh = function(_) return math.floor((math.random() - 0.5) * 1.2 + 0.5) end
		M.drawHand(nil, ctx, "open", math.floor((self.x or 0/0) - (self.facing or 0/0) * 3 + 0.5) + (sh(nil) or 0/0), (y or 0/0) - 27 + (sh(nil) or 0/0))
		M.drawHand(nil, ctx, "open", math.floor(((self.x or 0/0) + (self.facing or 0/0) * 5 or 0/0) + 0.5) + (sh(nil) or 0/0), (y or 0/0) - 28 + (sh(nil) or 0/0))
	end

	-- After the lighting: ice-blue light streaming up from your hands and round into the circle (the circle: see main.js).
	M.Fighter.prototype.drawSumCast = function(self, ctx)
		local m = self.summon
		if not m or not self.alive then
			return
		end
		local t = self.game.time
		local hx = JS.add(self.x, self.facing)
		local hy = (JS.add(self.y, self.pose.body) or 0/0) - 29
		local cy = (self.y or 0/0) - 17
		for i = 0, 15 do
			local ph = math.fmod((t or 0/0) * 1.6 + i / 16, 1)
			local a = i / 16 * 3.141592653589793 * 2 + (t or 0/0) * 2
			local tx = (self.x or 0/0) + math.cos(a) * 24
			local ty = cy + math.sin(a) * 24
			ctx.globalAlpha = math.sin(ph * 3.141592653589793) * math.min(1, (m.t or 0/0) * 5)
			ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#8fe0ff" else "#ffffff")
			ctx:fillRect(math.floor(((hx or 0/0) + ((tx or 0/0) - (hx or 0/0)) * ph or 0/0) + 0.5), math.floor(hy + (ty - hy) * ph + 0.5), 1, 1)
		end
		ctx.globalAlpha = 1
	end

	-- ---------- target lock (skill, Q) ----------
	-- Q: a visor of hologram comes up over the eyes, and for 4 s the sight's on whichever foe is nearest the mouse - point
	-- at someone else and it goes to them. Whoever's locked is what the gun goes for, and it kicks less. Everyone sees the
	-- mark (see main.js). Not the unseen: nothing to lock on to. Nor through a wall.
	M.Fighter.prototype.updateLock = function(self, dt, c)
		local m = self.lockOn
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive then
				self.lockOn = {
						t = 5,
						k = 0,
						acq = 0,
						target = nil,
						shots = 0,
						next = 0.6,
						px = self.x,
						py = (self.y or 0/0) - 22,
					}
				self.game.fx:vfx("ring", self.x, (self.y or 0/0) - 22, {r = 22, pal = "volt", w = 3})
				self.game.fx:sparks((self.x or 0/0) + (self.facing or 0/0) * 6, (self.y or 0/0) - 18, 8, self.facing, 0, "#8fe8ff")
			end
			return
		end
		m.t = (m.t or 0/0) - (dt or 0/0)
		m.k = (m.k or 0/0) + (dt or 0/0)
		m.acq = (m.acq or 0/0) + (dt or 0/0)
		if (m.t or 0/0) <= 0 then
			self.lockOn = nil
			self.skillCD = 14
			return
		end
		local to = (if self._cursor ~= nil then self._cursor else {x = (self.x or 0/0) + math.cos((self.aim or 0/0)) * 140, y = (self.y or 0/0) - 9 + math.sin((self.aim or 0/0)) * 140})
		local best = nil
		local bd = math.huge
		for _, v in JS.of(self.game.fighters) do
			if v == self or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or JS.truthy(JS.get(v, "stealthed", "get_stealthed")) or not JS.truthy(self.game:foes(self, v)) then
				continue
			end
			local s = self:seen(v)
			if JS.hypot((s.x or 0/0) - (self.x or 0/0), (s.y or 0/0) - (self.y or 0/0)) > 480 or not JS.truthy(self.game:los(self.x, (self.y or 0/0) - 9, s.x, (s.y or 0/0) - 12)) then
				continue
			end
			-- (the one it's on: a little harder to take it off, or it flicks between two side by side)
			local d = JS.hypot((s.x or 0/0) - (to.x or 0/0), (s.y or 0/0) - 12 - (to.y or 0/0)) - (if v == m.target then 18 else 0)
			if d < (bd or 0/0) then
				bd = d
				best = v
			end
		end
		if best ~= m.target then
			m.target = best
			m.acq = 0
		end
		-- the drone: up over your shoulder, following you about a little behind, bobbing (gone home at the end)
		local hx = (self.x or 0/0) - (self.facing or 0/0) * 14
		local hy = (JS.add(self.y, self.pose.body) or 0/0) - 44 + math.sin((m.k or 0/0) * 3.1) * 2.5
		local k = 1 - math.exp((-7) * (dt or 0/0))
		m.px = (m.px or 0/0) + (hx - (m.px or 0/0)) * k
		m.py = (m.py or 0/0) + (hy - (m.py or 0/0)) * k
		-- the missiles: one at a time, while there's someone locked and held a moment
		m.next = (m.next or 0/0) - (dt or 0/0)
		if (m.shots or 0/0) < 4 and (m.next or 0/0) <= 0 and m.target and m.target ~= 0 and m.target ~= "" and (m.acq or 0/0) > 0.35 then
			m.shots = (m.shots or 0/0) + 1
			m.next = 0.95
			local p = self:lockPod()
			if self.game.lockMissile then
				self.game.lockMissile(self.game, self, m.target, (p.x or 0/0) + ((m.shots or 0/0) - 2.5) * 2, (p.y or 0/0) + 4)
			end
		end
	end

	-- The little drone that comes up while the lock's on and follows you about: where it is (up: how far it's come out
	-- - it flies up off your shoulder at the start, and back at the end).
	M.Fighter.prototype.lockPod = function(self)
		local m = self.lockOn
		local up = (if m then math.min(1, (m.k or 0/0) / 0.3, (m.t or 0/0) / 0.35) else 0)
		local sx = (self.x or 0/0) - (self.facing or 0/0) * 3
		local sy = (JS.add(self.y, self.pose.body) or 0/0) - 20
		return (if m then {x = sx + ((m.px or 0/0) - sx) * up, y = sy + ((m.py or 0/0) - sy) * up, up = up} else {x = sx, y = sy, up = 0})
	end

	-- Whoever's locked: the aim's on them.
	M.Fighter.prototype.lockAim = function(self)
		local v = self.lockOn and self.lockOn.target
		if not JS.truthy(v and v.alive) or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or JS.truthy(JS.get(v, "stealthed", "get_stealthed")) or self:get_frozen() then
			return
		end
		local s = self:seen(v)
		local tx = s.x
		local ty = (s.y or 0/0) - 9
		local a = math.atan2(ty - ((self.y or 0/0) - 9), (tx or 0/0) - (self.x or 0/0))
		-- (a bot's hand isn't as steady as a machine's)
		if self.bot and self.bot ~= 0 and self.bot ~= "" then
			a = a + math.sin((self.game.time or 0/0) * 3.3) * 0.05
		end
		self.aim = a
		self.aimTarget = (if self.bot and self.bot ~= 0 and self.bot ~= "" then nil else {x = tx, y = ty})
	end

	-- ---------- what's running whatever the skill's doing ----------
	M.Fighter.prototype.updateBuffs = function(self, dt, c)
		if (self.guardT or 0/0) > 0 then
			self.guardT = (self.guardT or 0/0) - (dt or 0/0)
		end
		local al = self.allyCard
		if al and al ~= 0 and al ~= "" then
			if al.kind == "green" and self.game.regen ~= false then
				self.hp = math.min((self.maxHp or 0/0), ((self.hp or 0/0) + (self.maxHp or 0/0) * 0.045 * 0.7 * (dt or 0/0) or 0/0))
			end
			do
			al.left = (al.left or 0/0) - (dt or 0/0)
			local _t1 = al.left
				if (_t1 or 0/0) <= 0 or al.kind == "purple" and (c.fire and c.fire ~= 0 and c.fire ~= "" or c.melee and c.melee ~= 0 and c.melee ~= "" or c.grenade and c.grenade ~= 0 and c.grenade ~= "") then
					if al.kind == "purple" then
						self.fade = {t = 0, dur = 0.25, out = false, seed = math.random() * 100, rgb = "180, 110, 255"}
					end
					self.allyCard = nil
				end
			end
		end
		local p = self.powered
		if p then
			do
			local _t3 = (p.hit or 0/0) >= 0
			if _t3 then
				p.hit = (p.hit or 0/0) - (dt or 0/0)
				local _t2 = p.hit
				_t3 = (_t2 or 0/0) < 0
			end
				if _t3 then
					self.powered = nil
				else
					local _t5 = (p.after or 0/0) >= 0
					if _t5 then
						p.after = (p.after or 0/0) - (dt or 0/0)
						local _t4 = p.after
						_t5 = (_t4 or 0/0) < 0
					end
					if _t5 then
						self.powered = nil
					end
				end
			end
		end
	end

	-- ---------- blue shield (skill, Q) ----------
	-- Q: a sphere of blue plates round you. It takes what's thrown at you till it's taken BARRIER_HP or its time's up -
	-- then it goes off at whoever's close (see main.js) - the more it took, the harder and the wider. See BARRIER_HP for
	-- what it costs.
	M.Fighter.prototype.updateBarrier = function(self, dt, c)
		local b = self.barrier
		if not b then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive then
				self.barrier = {hp = 110, max = 110, t = 4, age = 0, hit = 0}
				self.game.fx:motes(self.x, (self.y or 0/0) - 12, 14, JS.arr({[0] = "#ffffff", "#6ad8ff", "#2a8cff", length = 3}))
			end
			return
		end
		b.age = (b.age or 0/0) + (dt or 0/0)
		b.hit = math.max(0, (b.hit or 0/0) - (dt or 0/0) * 5)
		do
		b.t = (b.t or 0/0) - (dt or 0/0)
		local _t1 = b.t
			if (_t1 or 0/0) <= 0 then
				self:breakBarrier(false)
			end
		end
	end

	-- It's gone: it goes off, and the wait starts. (Hacked away: it just goes out.)
	M.Fighter.prototype.breakBarrier = function(self, broken, quiet)
		if quiet == nil then
			quiet = false
		end
		if not self.barrier then
			return
		end
		local b = self.barrier
		local charge = math.max(0, math.min(1.5, ((b.max or 0/0) - (b.hp or 0/0)) / (b.max or 0/0)))
		self.barrier = nil
		self.skillCD = 16
		if quiet then
			return
		end
		self.guardT = 0.5
		if self.game.barrierBurst then
			self.game.barrierBurst(self.game, self, broken, charge)
		end
	end

	-- ---------- buff cards (skill, Q) ----------
	-- Q: four cards fan out round the mouse - red up, blue right, green down, purple left - and a drag of the mouse
	-- toward one takes it: it flies up over your head and whatever it is, you've got it. Red: your gun recovers faster.
	-- Green: health coming back. Blue: quicker feet, and running costs less. Purple: gone for a moment and nothing can
	-- touch you - until you attack. Q again (or leaving it) puts them away, with no wait to draw again. On your own
	-- screen the fan stays put where the mouse was, whatever the camera does, and which one you lean to is worked out
	-- there (main.js: c.cardHover, c.cardPick); everyone else sees it held that far from you (pick.x, y: from the feet).
	M.Fighter.prototype.updateCard = function(self, dt, c)
		local m = self.card
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive then
				-- (a bot: fanned out over its own head - it's not aiming at anyone while it picks)
				local at = (if self.bot and self.bot ~= 0 and self.bot ~= "" then {x = self.x, y = (self.y or 0/0) - 46} else (if c.target ~= nil then c.target else {x = (self.x or 0/0) + math.cos((self.aim or 0/0)) * 60, y = (self.y or 0/0) - 14 + math.sin((self.aim or 0/0)) * 60}))
				local joker = (if math.random() < 0.15 then (JS.arr({[0] = "red", "blue", "green", "purple", length = 4}))[math.floor(math.random() * 4)] else nil)
				self.card = {
						t = 0,
						kind = nil,
						slot = nil,
						joker = joker,
						on = false,
						left = 0,
						total = 1,
						pick = {x = (at.x or 0/0) - (self.x or 0/0), y = (at.y or 0/0) - (self.y or 0/0), t = 0, hover = nil},
						fly = nil,
						seed = math.random() * 100,
					}
				self.game.fx:sparks(at.x, at.y, 10, 0, -1, "#ffe08a")
			end
			return
		end
		local p = m.pick
		if p then
			p.t = (p.t or 0/0) + (dt or 0/0)
			local take = nil
			if self.bot and self.bot ~= 0 and self.bot ~= "" then
				-- it makes up its mind, leans over to that one - the gun pointing up at it - and takes it
				if p.want == nil then
					p.want = m.joker or self:botCard()
				end
				p.hover = (if (p.t or 0/0) > 0.12 then p.want else nil)
				local ox, oy
				do
					local _t1 = JS.iterable(M_arena_skillfx.CARD_SPOT[p.want])
					ox = _t1[0]
					oy = _t1[1]
				end
				self.aim = math.atan2((((p.y or 0/0) + (oy or 0/0) or 0/0) + 9 or 0/0), ((p.x or 0/0) + (ox or 0/0) or 0/0))
				take = (if (p.t or 0/0) > 0.5 then p.want else nil)
			else
				p.hover = (if c.cardHover ~= nil then c.cardHover else nil)
				if c.cardPick and c.cardPick ~= 0 and c.cardPick ~= "" and (p.t or 0/0) > 0.12 then
					take = c.cardPick
				end
			end
			if not (take and take ~= 0 and take ~= "") and (c.skill and c.skill ~= 0 and c.skill ~= "" and (p.t or 0/0) > 0.2 or (p.t or 0/0) > 4) then
				self.card = nil
				return
			end
			if take and take ~= 0 and take ~= "" then
				m.slot = take
				m.kind = (if take == m.joker then "joker" else take)
				m.pick = nil
				m.fly = {x = p.x, y = p.y, t = 0}
				local ox, oy
				do
					local _t2 = JS.iterable(M_arena_skillfx.CARD_SPOT[take])
					ox = _t2[0]
					oy = _t2[1]
				end
				local at
				do
					local _t3 = self.game.cardPin and self.game.cardPin(self.game, self)
					at = (if _t3 ~= nil then _t3 else {x = (self.x or 0/0) + (p.x or 0/0), y = (self.y or 0/0) + (p.y or 0/0)})
				end
				self.game.fx:sparks(JS.add(at.x, ox), JS.add(at.y, oy), 10, (ox or 0/0) / 27, (oy or 0/0) / 27, "#ffffff")
			end
			return
		end
		if m.fly and m.fly ~= 0 and m.fly ~= "" then
			do
			m.fly.t = JS.add(m.fly.t, dt)
			local _t3 = m.fly.t
				if (_t3 or 0/0) < 0.24 then
					return
				end
			end
			m.fly = nil
			m.t = 0.85
			m.on = true
			do
				local _t4 = M.CARD_LAST[m.kind]
				m.total = _t4
				m.left = _t4
			end
			if m.kind == "purple" then
				self.fade = {t = 0, dur = 0.3, out = true, seed = math.random() * 100, rgb = "180, 110, 255"}
			end
			self:cardLands(m.kind)
			if self.game.shareCard then
				self.game.shareCard(self.game, self, m.kind)
			end
			return
		end
		m.t = (m.t or 0/0) + (dt or 0/0)
		if m.kind == "green" and self.game.regen ~= false then
			self.hp = math.min((self.maxHp or 0/0), ((self.hp or 0/0) + (self.maxHp or 0/0) * 0.045 * (dt or 0/0) or 0/0))
		end
		-- (the phantom: over the moment you attack - nobody gets to shoot from where they can't be touched)
		local ends
		do
			m.left = (m.left or 0/0) - (dt or 0/0)
			local _t4 = m.left
			local _t7 = (_t4 or 0/0) <= 0
			local _t8 = _t7
			if not (_t7) then
				local _t6 = m.kind == "purple"
				if _t6 then
					local _t5 = (if c.fire and c.fire ~= 0 and c.fire ~= "" and c.fire == c.fire then c.fire else c.melee)
					_t6 = (if _t5 and _t5 ~= 0 and _t5 ~= "" and _t5 == _t5 then _t5 else c.grenade)
				end
				_t8 = _t6
			end
			ends = _t8
		end
		if ends and ends ~= 0 and ends ~= "" then
			-- out of the phantom: the next blow, a moment after, counts as a shadow clone's charge does - from nowhere
			if m.kind == "purple" then
				self.fade = {t = 0, dur = 0.25, out = false, seed = math.random() * 100, rgb = "180, 110, 255"}
				self.powered = {hit = -1, after = 2}
			end
			self.card = nil
			self.skillCD = 15
		end
	end

	-- A bot's pick: out of trouble if it's in it, health if it's hurt, the gun if it's been shooting, else its feet.
	M.Fighter.prototype.botCard = function(self)
		local hpK = (self.hp or 0/0) / (self.maxHp or 0/0)
		return (if hpK < 0.35 and (self.hurtT or 0/0) < 1 then "purple" else (if hpK < 0.6 then "green" else (if (self.lastFireT or 0/0) < 1.5 then "red" else "blue")))
	end

	-- ---------- hack (skill, Q) ----------
	-- Q: a moment sending, a wave of signal goes out (see main.js: hackBurst), and every foe in reach has whatever
	-- they've got going cut off, and no skill for HACK_LOCK. It goes through walls, signal does.
	M.Fighter.prototype.updateHack = function(self, dt, c)
		local m = self.hackCast
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
				self.hackCast = {t = 0}
				self.hook = nil
			end
			return
		end
		do
		m.t = (m.t or 0/0) + (dt or 0/0)
		local _t1 = m.t
			if (_t1 or 0/0) >= 0.35 then
				self.hackCast = nil
				self.skillCD = 18
				if self.game.hackBurst then
					self.game.hackBurst(self.game, self)
				end
			end
		end
	end

	-- Got by a hack: everything going is cut off.
	M.Fighter.prototype.hacked = function(self, time, src)
		if src == nil then
			src = "skill:hack"
		end
		if self:adaptedTo(src) then
			if self.game.onAdapted then
				self.game.onAdapted(self.game, self, src)
			end
			return
		end
		self:noteHarm(src, JS.S.slice(src, 6))
		if self.adaptCast then
			self.adaptCast = nil
			self.skillCD = 10
		end
		if self.roarCast then
			self.roarCast = nil
			self.skillCD = 16
		end
		if self.truck and self.truck ~= 0 and self.truck ~= "" then
			self:truckOff()
		end
		if self.guan then
			self:guanOff()
		end
		self.hook = nil
		if self.cloak then
			self:uncloak()
		end
		if self.decoy and self.decoy ~= 0 and self.decoy ~= "" then
			self:dropDecoy()
		end
		self.bow = nil
		self.mura = nil
		self.blaze = nil
		self.gal = nil
		self.summon = nil
		self.lockOn = nil
		self.hackCast = nil
		self.powered = nil
		self.batCast = nil
		self.wraith = nil
		if self.deflect and self.deflect ~= 0 and self.deflect ~= "" then
			self.deflect = nil
			self.skillCD = 14
		end
		if self.chidori and self.chidori ~= 0 and self.chidori ~= "" then
			self.chidori = nil
			self.skillCD = 16
		end
		if self.octo then
			self:octoEnd()
		end
		self.steal = nil
		self.stolen = nil
		if self.phase then
			self.phase = nil
			self.skillCD = 24
		end
		if self.fang and not self.fang.back then
			self.fang.back = true
			if self.game.recallFangs then
				self.game.recallFangs(self.game, self)
			end
		end
		if self.aurum then
			if self.game.aurumOff then
				self.game.aurumOff(self.game, self)
			end
		end
		if self.reap and self.reap ~= 0 and self.reap ~= "" then
			self.reap = nil
			self.skillCD = 22
		end
		if self.ea then
			self.ea = nil
			self.skillCD = 30
		end
		if self.xc then
			self.xc = nil
			self.skillCD = 30
		end
		if self.jc then
			self.jc = nil
			self.skillCD = 18
		end
		self.jamT = 1.6
		if self.sande and self.sande ~= 0 and self.sande ~= "" then
			self.sande = nil
			self.skillCD = 24
		end
		self:breakBarrier(false, true)
		if self.allyCard and self.allyCard ~= 0 and self.allyCard ~= "" then
			self.allyCard = nil
		end
		if self.card then
			if self:get_phantom() then
				self.fade = {t = 0, dur = 0.2, out = false, seed = math.random() * 100, rgb = "180, 110, 255"}
			end
			self.card = nil
		end
		self.hackedT = time
		if self.flash ~= nil then
			self.flash = 0.06
		end
	end

	-- Nothing can touch them just now (bar true damage: see hurt) - and why. Any new skill that makes you untouchable goes
	-- in here (and in breakGuard, to be broken out of).
	M.Fighter.prototype.get_untouchable = function(self)
		if self.roll and self.roll ~= 0 and self.roll ~= "" and (self.roll.t or 0/0) < 0.8 and not (self.blast and self.blast ~= 0 and self.blast ~= "") then
			return "roll"
		end
		if (self.shield or 0/0) > 0 then
			return "spawn"
		end
		if (self.guardT or 0/0) > 0 then
			return "guard"
		end
		if self:get_phantom() then
			return "phantom"
		end
		if self.wraith then
			return "wraith"
		end
		if self.phase or self.jump and self.jump ~= 0 and self.jump ~= "" then
			return "rift"
		end
		if self:get_shade() then
			return "shade"
		end
		if JS.truthy(self.fang and self.fang.dash) then
			return "fang"
		end
		if JS.truthy(self.truck and self.truck.inside) then
			return "truck"
		end
		if (self.hook and self.hook.state) == "on" then
			return "hook"
		end
		return nil
	end

	-- Space broken round them (judgement cut's last cut): out of anything that kept them untouchable - the blue shield
	-- shattered, the smoke, the phantom, the other place, the rift, the shadows, all ended (and their waits started).
	-- Anything else they had going carries on.
	M.Fighter.prototype.breakGuard = function(self)
		local broke = false
		if self.barrier then
			self:breakBarrier(true)
			broke = true
		end
		self.guardT = 0
		self.shield = 0
		if self.wraith then
			self.wraith = nil
			broke = true
		end
		if JS.truthy(self.truck and self.truck.inside) then
			self:truckOut(nil)
			broke = true
		end
		if self.card and self:get_phantom() then
			self.fade = {t = 0, dur = 0.2, out = false, seed = math.random() * 100, rgb = "180, 110, 255"}
			self.card = nil
			self.skillCD = math.max((self.skillCD or 0/0), 15)
			broke = true
		end
		if self.phase then
			self.phase = nil
			self.skillCD = 24
			broke = true
		end
		if self.jump and self.jump ~= 0 and self.jump ~= "" then
			self.jump = nil
			self.riftCool = 0.6
			broke = true
		end
		if self.reap and self.reap ~= 0 and self.reap ~= "" and self.reap.phase ~= "out" then
			self.reap = nil
			self.skillCD = 22
			broke = true
		end
		return broke
	end

	-- ---------- Sandevistan (skill, Q) ----------
	-- Q: for a moment of your own time - as long as the stamina you've got: SANDE_MIN_T on next to none, SANDE_MAX_T on a
	-- full bar, all of it used - the whole world all but stops (see main.js: everyone else, and
	-- everything flying, runs at SANDE_WORLD) and you go on as you were. Everyone caught in it can't shoot, hit, throw,
	-- roll or use a skill till it's over - but anyone with a Sandevistan of their own can set it off, and move with you.
	-- Your shots hang in the air with the rest.
	M.Fighter.prototype.updateSande = function(self, dt, c)
		local m = self.sande
		if not (m and m ~= 0 and m ~= "") then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and (self.stamina or 0/0) >= 15 then
				local k = (self.stamina or 0/0) / 100
				local t = 0.5 + 2.1 * k
				self.sande = {t = t, total = t, age = 0, from = self.stamina}
				self.game.fx:vfx("ring", self.x, (self.y or 0/0) - 14, {r = 70, pal = "mint", w = 7, dur = 0.4})
				self.game.fx:vfx("star", self.x, (self.y or 0/0) - 14, {r = 20, pal = "mint", dur = 0.3})
			end
			return
		end
		m.age = JS.add(m.age, dt)
		m.t = (m.t or 0/0) - (dt or 0/0)
		-- the stamina's what it's running on: the bar going down with the time left
		self.stamina = (m.from or 0/0) * math.max(0, (m.t or 0/0) / (m.total or 0/0))
		self.winded = false
		self.staminaRest = 0.4
		if (m.t or 0/0) <= 0 then
			self.sande = nil
			self.skillCD = 24
			self.stamina = 0
			-- what it takes out of you, the body pushed past what it can do: paid as it ends, and it can be the end of you
			local d = (self.maxHp or 0/0) * 0.15
			self.hp = (self.hp or 0/0) - d
			self.hurtT = 0
			self.flash = 0.08
			if self.game.onHurt then
				self.game.onHurt(self.game, self, d, "body", self)
			end
			self.game.fx:sparks(self.x, (self.y or 0/0) - 16, 10, 0, -1, "#7affc8")
			if self.immortal and self.immortal ~= 0 and self.immortal ~= "" then
				self.hp = math.max(1, (self.hp or 0/0))
			end
			if (self.hp or 0/0) <= 0 then
				self:die(self, "BURNED OUT", 0, -40)
			end
		end
	end

	-- After-images: every so often a hard-edged copy of the body in the next colour, left where it was, fading.
	M.Fighter.prototype.drawSandeTrail = function(self, ctx)
		local now = (G.performance:now() or 0/0) / 1000
		local list
		do
			if self._sandeTrail == nil then
				self._sandeTrail = {items = JS.arr({length = 0}), pool = JS.arr({length = 0}), last = 0, hue = 0}
			end
			local _t1 = self._sandeTrail
			list = _t1
		end
		if self.alive and (self.sande and self.sande ~= 0 and self.sande ~= "" or self:get_sandeWalk()) and now - (list.last or 0/0) > 0.034 then
			list.last = now
			local it
			do
				local _t2
				if (JS.len(list.items) or 0/0) >= 16 then
					_t2 = list.items:shift()
				else
					local _t1 = list.pool:pop()
					_t2 = {cv = (if _t1 ~= nil then _t1 else M_engine_pixel.makeCanvas(nil, 64, 64))}
				end
				it = _t2
			end
			local c, g
			do
				local _t1 = JS.iterable(it.cv)
				c = _t1[0]
				g = _t1[1]
			end
			local hue
			do
				local _t3 = M_arena_skillfx.SANDE_HUES
				local _t2 = (list.hue or 0/0)
				list.hue = _t2 + 1
				hue = _t3[math.fmod((_t2 or 0/0), M_arena_skillfx.SANDE_HUES.length)]
			end
			local src
			do
				local _t2 = JS.iterable(self:paintSelf(0.7, hue))
				src = _t2[0]
			end
			g.globalCompositeOperation = "copy"
			g:drawImage(src, 0, 0)
			g.globalCompositeOperation = "source-over"
			it.x = math.floor((self.x or 0/0) + 0.5)
			it.y = math.floor((self.y or 0/0) + 0.5)
			it.at = now
			it.c = c
			list.items:push(it)
		end
		-- (they don't all go at once: each fades, and those past it go back to be used again)
		-- (laid over one another as colour, not added up: added, they burnt out white where they crowded over the body)
		local life = 0.55
		ctx:save()
		for _, it in JS.of(list.items) do
			local k = 1 - (now - (it.at or 0/0)) / life
			if k <= 0 or now - (it.at or 0/0) < 0.05 then
				continue
			end
			ctx.globalAlpha = k * 0.62
			ctx:drawImage(it.c, (it.x or 0/0) - 32, (it.y or 0/0) - 50)
		end
		ctx:restore()
		while JS.len(list.items) and JS.len(list.items) ~= 0 and JS.len(list.items) ~= "" and now - (list.items[0].at or 0/0) > life do
			list.pool:push(list.items:shift().cv)
		end
	end

	-- ---------- vampire (skill, Q) ----------
	-- Q: a moment calling, then a swarm of bats bursts out every way at once, each to bite whoever it finds and take the
	-- blood back to you, health for what it drew (see main.js) - and you go with them: wraith form, a little while as
	-- black smoke, seen by all but not to be touched, and faster on your feet. It ends early the moment you attack or roll.
	M.Fighter.prototype.updateBats = function(self, dt, c)
		local m = self.batCast
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") and not self.wraith then
				self.batCast = {t = 0}
			end
			return
		end
		do
		m.t = (m.t or 0/0) + (dt or 0/0)
		local _t1 = m.t
			if (_t1 or 0/0) >= 0.35 then
				self.batCast = nil
				self.skillCD = 20
				if self.game.summonBats then
					self.game.summonBats(self.game, self)
				end
				self.wraith = {t = 2.5, total = 2.5, age = 0, held = not not (c.fire and c.fire ~= 0 and c.fire ~= "")}
			end
		end
	end

	-- A wall this side of the body, the whole height of the chest?
	M.Fighter.prototype.wallBeside = function(self, dir)
		local l = (if (dir or 0/0) > 0 then (self.x or 0/0) + 5 else (self.x or 0/0) - 5 - 2)
		return not not JS.truthy(self:hits(l, (self.y or 0/0) - 24, (l or 0/0) + 2, (self.y or 0/0) - 8))
	end

	-- On to a wall (players only: the bots' routes don't know about it), and off it when it's no longer there or something
	-- else has taken over.
	M.Fighter.prototype.updateWall = function(self, c, reeling)
		local taken
		do
			local _t1 = (self.onGround or self.onLadder) or self.roll
			local _t2 = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else self.lunge)
			local _t3 = (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then _t2 else reeling)
			local _t4 = (if _t3 and _t3 ~= 0 and _t3 ~= "" and _t3 == _t3 then _t3 else (self.deflect and self.deflect.phase) == "dash")
			local _t5 = (if _t4 and _t4 ~= 0 and _t4 ~= "" and _t4 == _t4 then _t4 else (self.chidori and self.chidori.phase) == "lunge")
			local _t6 = (if _t5 and _t5 ~= 0 and _t5 ~= "" and _t5 == _t5 then _t5 else (self.chidori and self.chidori.phase) == "stab")
			taken = (if _t6 and _t6 ~= 0 and _t6 ~= "" and _t6 == _t6 then _t6 else (self.blaze and self.blaze.phase) == "dash")
		end
		if self.wall then
			if taken and taken ~= 0 and taken ~= "" or not self:wallBeside(self.wall.dir) then
				self.wall = nil
			end
			return
		end
		local dir = math.sign(((if c.move ~= nil then c.move else 0) or 0/0))
		if taken and taken ~= 0 and taken ~= "" or self.bot and self.bot ~= 0 and self.bot ~= "" or not (dir and dir ~= 0 and dir == dir) or (self.wallGrabs or 0/0) <= 0 or (self.vy or 0/0) < (-40) or self.crouch or not self.alive or not self:wallBeside(dir) then
			return
		end
		if JS.truthy(self:hits((self.x or 0/0) - 5, self.y, (self.x or 0/0) + 5, (self.y or 0/0) + 10)) then
			return
		end
		self.wall = {dir = dir, dust = 0}
		self.wallGrabs = (self.wallGrabs or 0/0) - 1
		self.airJumps = 1
		self.vy = math.max(0, math.min((self.vy or 0/0), 20))
		self.flipT = -1
		self:bounce(40)
		self.game.fx:dust((self.x or 0/0) + dir * 5, (self.y or 0/0) - 10, 4)
	end

	-- The skill in use: their own, or one they've taken off someone (skill thief).
	M.Fighter.prototype.get_usingSkill = function(self)
		local _t1 = self.stolen and self.stolen.skill
		return (if _t1 ~= nil then _t1 else self.skill)
	end

	-- Anything of a skill still going on - to the very end of it (the bow still there a moment after it's loosed, the
	-- time unseen after a shadow clone): a skill taken isn't handed back till all of it's done with, or what's left of
	-- it would be left with nothing to finish it.
	M.Fighter.prototype.get_skillBusy = function(self)
		return not not (self.cloak or self.decoy and self.decoy ~= 0 and self.decoy ~= "" or self.veil or self.lunge or self.bow or self.mura or self.blaze or self.gal or self.summon or self.batCast or self.wraith or self.chidori and self.chidori ~= 0 and self.chidori ~= "" or self.octo or self.deflect and self.deflect ~= 0 and self.deflect ~= "" or self.sande and self.sande ~= 0 and self.sande ~= "" or self.lockOn or self.barrier or self.card or self.hackCast or self.hook and self.hook ~= 0 and self.hook ~= "" or self.swordsOut or self.steal or self.phase or self.fang or self.aurum or self.reap and self.reap ~= 0 and self.reap ~= "" or self.ea or self.xc or self.jc or self.adaptCast or self.roarCast or self.truck and self.truck ~= 0 and self.truck ~= "" or self.guan)
	end

	-- ---------- golden fangs (skill, Q) ----------
	-- Q: five gold daggers fanned out the way you aim, like a shotgun's shot - each sticks in the first foe it finds (or
	-- the wall). Q again, or FANG_TIME, and they all come flying home to you - through walls, through anyone in the way,
	-- tearing out of whoever they were in. (The daggers themselves: see main.js, throwFangs.) The wait starts once
	-- they're all back.
	M.Fighter.prototype.updateFang = function(self, dt, c)
		local m = self.fang
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
				self.fang = {t = 0, back = false}
				if self.game.throwFangs then
					self.game.throwFangs(self.game, self)
				end
				self.game.fx:vfx("spikes", self:get_shoulder().x, self:get_shoulder().y, {r = 26, n = 6, pal = "holy", a = self.aim, spread = 0.9, dur = 0.25})
			end
			return
		end
		m.t = (m.t or 0/0) + (dt or 0/0)
		local mark = (if JS.truthy(m.mark and m.mark.alive) and not (m.mark.vanish and m.mark.vanish ~= 0 and m.mark.vanish ~= "") then m.mark else nil)
		if not m.back and c.skill and c.skill ~= 0 and c.skill ~= "" and (m.t or 0/0) > 0.25 and mark and mark ~= 0 and mark ~= "" then
			-- to whoever's marked: as long as the way there takes, and the five come home in exactly that time
			local to = self:fangDashTo(mark)
			local d = JS.hypot((to.x or 0/0) - (self.x or 0/0), (to.y or 0/0) - (self.y or 0/0))
			m.dash = {t = 0, dur = math.max(0.22, math.min(0.6, d / 640)), x0 = self.x, y0 = self.y, x1 = to.x, y1 = to.y}
			m.back = true
			self.roll = nil
			self.onLadder = false
			if self.game.recallFangs then
				self.game.recallFangs(self.game, self, m.dash.dur)
			end
		elseif not m.back and (c.skill and c.skill ~= 0 and c.skill ~= "" and (m.t or 0/0) > 0.25 or (m.t or 0/0) >= 3) then
			m.back = true
			if self.game.recallFangs then
				self.game.recallFangs(self.game, self)
			end
		end
		if (m.t or 0/0) > 7 then
			self.fang = nil
			self.skillCD = 12
		end
	end

	-- where the dash ends: right where they stand
	M.Fighter.prototype.fangDashTo = function(self, v) return {x = v.x, y = v.y} end

	-- the dash: straight there, through anything, quick in and quick out; arriving, the cut (main.js: fangDash)
	M.Fighter.prototype.fangDashStep = function(self, dt)
		local m = self.fang
		local d = m.dash
		d.t = JS.add(d.t, dt)
		local v = (if JS.truthy(m.mark and m.mark.alive) then m.mark else nil)
		if v and v ~= 0 and v ~= "" then
			local to = self:fangDashTo(v)
			d.x1 = to.x
			d.y1 = to.y
		end
		local k = math.min(1, (d.t or 0/0) / (d.dur or 0/0))
		local e = (if k < 0.5 then 2 * k * k else 1 - 2 * (1 - k) * (1 - k))
		local px = self.x
		self.x = (d.x0 or 0/0) + ((d.x1 or 0/0) - (d.x0 or 0/0)) * e
		self.y = (d.y0 or 0/0) + ((d.y1 or 0/0) - (d.y0 or 0/0)) * e
		if math.abs((self.x or 0/0) - (px or 0/0)) > 0.2 then
			self.facing = math.sign((self.x or 0/0) - (px or 0/0))
		end
		self.vx = 0
		self.vy = 0
		self.onGround = false
		if k < 1 then
			return
		end
		m.dash = nil
		m.mark = nil
		-- (out of anything it's ended up in)
		do
			local i = 0
			while i < 40 and JS.truthy(self:hits((self.x or 0/0) - 5, (self.y or 0/0) - 28, (self.x or 0/0) + 5, self.y)) do
				do
					self.y = (self.y or 0/0) - 1
				end
				i = i + 1
			end
		end
		if v and v ~= 0 and v ~= "" then
			do
				local _t1 = math.sign((v.x or 0/0) - (self.x or 0/0))
				self.facing = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else self.facing)
			end
			if self.game.fangDash then
				self.game.fangDash(self.game, self, v)
			end
		end
	end

	-- ---------- aurum (skill, Q) ----------
	-- Q: a gold sniper, violet light running in its lines, builds itself in the hands out of nothing - whatever gun you
	-- had goes away meanwhile. Five shots, each a heavy round that goes through people, a violet streak behind it. All
	-- fired, Q again, or AURUM_TIME, and it comes apart and your own gun's back. (The swap: main.js, aurumOn / aurumOff.)
	M.Fighter.prototype.updateAurum = function(self, dt, c)
		local m = self.aurum
		if not m then
			if c.skill and c.skill ~= 0 and c.skill ~= "" and (self.skillCD or 0/0) <= 0 and self.alive and not (self.roll and self.roll ~= 0 and self.roll ~= "") then
				self.aurum = {t = 0}
				if self.game.aurumOn then
					self.game.aurumOn(self.game, self)
				end
				self.game.fx:vfx("glitter", self.x, (self.y or 0/0) - 18, {r = 22, n = 12, pal = "holy", size = 5, dur = 0.55})
			end
			return
		end
		m.t = (m.t or 0/0) + (dt or 0/0)
		if c.skill and c.skill ~= 0 and c.skill ~= "" and (m.t or 0/0) > 0.8500000000000001 then
			m.quit = true
		end
	end

	M.Fighter.prototype.drawAurum = function(self, ctx, t)
		local m = self.aurum
		if not m or self.slot ~= 2 or self.roll and self.roll ~= 0 and self.roll ~= "" or (self.flipT or 0/0) >= 0 or self.onLadder or self:get_hidden() and not self:get_seesThrough() then
			return
		end
		-- (along the gun as it's drawn - tipped up coming out, kicked by a shot - from a little behind the grip)
		local g = self:gunPose()
		local x = (g.x or 0/0) - math.cos((g.a or 0/0)) * 9
		local y = (g.y or 0/0) - math.sin((g.a or 0/0)) * 9
		if (m.t or 0/0) < 0.55 then
			M_arena_goldfx.drawAurumCast(nil, ctx, x, y, g.a, (m.t or 0/0) / 0.55, t)
		else
			M_arena_goldfx.drawAurumHum(nil, ctx, x, y, g.a, t, 1 - (m.t or 0/0) / 12)
		end
	end
end
local function run()

end
return hoist, run
end
