-- arena/fx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/fx.js"]
local M_arena_vfx = R["arena/vfx.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_combat_gunart = R["combat/gunart.js"]
local function hoist()
	M.Fx = JS.class("Fx")
	M.Fx.ctor = function(self, level)
		self.level = level
		self.items = JS.arr({length = 0})
		self.stains = JS.arr({length = 0})
		self.scorches = JS.arr({length = 0})
		self.sheet = M_arena_vfx.VfxList.new()
	end

	-- One of those: a blast, a ring, a star, glitter, a slash, a bolt, spikes (vfx.js says what each takes).
	M.Fx.prototype.vfx = function(self, kind, x, y, o)
		if o == nil then
			o = {}
		end
		self.sheet:add(kind, x, y, o)
	end

	M.Fx.prototype.add = function(self, p)
		self.items:push(JS.assign({}, {
				grav = 0,
				drag = 2,
				bounce = 0.3,
				size = 1,
				alpha = 1,
				glow = false,
				rot = 0,
				vrot = 0,
			}, p, {max = p.life}))
		if self.items.length > 900 then
			self.items:splice(0, self.items.length - 900)
		end
	end

	-- ---------- kinds ----------
	M.Fx.prototype.dust = function(self, x, y, n)
		if n == nil then
			n = 4
		end
		for i = 0, (n or 0/0) - 1e-9 do
			self:add({
						x = JS.add(x, M.rand(nil, -4, 4)),
						y = (y or 0/0) - 1,
						vx = M.rand(nil, -40, 40),
						vy = M.rand(nil, -30, -5),
						life = M.rand(nil, 0.3, 0.6),
						color = M.pick(nil, JS.arr({[0] = "#5a6a60", "#6e7f76", "#4a5850", length = 3})),
						size = 2,
						drag = 4,
						kind = "smoke",
					})
		end
	end

	M.Fx.prototype.puff = function(self, x, y)
		for i = 0, 5 do
			self:add({
						x = JS.add(x, M.rand(nil, -3, 3)),
						y = y,
						vx = M.rand(nil, -50, 50),
						vy = M.rand(nil, 10, 40),
						life = M.rand(nil, 0.25, 0.45),
						color = "#c8d2cc",
						size = 2,
						drag = 5,
						kind = "smoke",
						alpha = 0.7,
					})
		end
	end

	-- A burst of dark mist rolling out from a body (x, y: its feet) - the shadow clone.
	-- (`only`: a fighter - just that one sees it, as with the shadow clone being cast)
	M.Fx.prototype.mist = function(self, x, y, n, only)
		if only == nil then
			only = nil
		end
		for i = 0, (n or 0/0) - 1e-9 do
			local a = M.rand(nil, 0, 6.283185307179586)
			local s = M.rand(nil, 20, 75)
			self:add({
						x = JS.add(x, M.rand(nil, -5, 5)),
						y = (y or 0/0) - (M.rand(nil, 2, 26) or 0/0),
						vx = math.cos((a or 0/0)) * (s or 0/0),
						vy = math.sin((a or 0/0)) * (s or 0/0) * 0.5 - 12,
						life = M.rand(nil, 0.7, 1.4),
						color = M.pick(nil, JS.arr({[0] = "#262a36", "#363c4e", "#4a5470", "#6a7896", length = 4})),
						size = M.pick(nil, JS.arr({[0] = 3, 4, 5, 6, length = 4})),
						drag = 2.6,
						kind = "smoke",
						alpha = 0.75,
						only = only,
					})
		end
	end

	-- Black and red smoke rolling off a vampire's wraith form, with an ember or two in it (x, y: its feet).
	M.Fx.prototype.wraith = function(self, x, y, n, wide, thrown)
		if wide == nil then
			wide = 7
		end
		if thrown == nil then
			thrown = 20
		end
		for i = 0, (n or 0/0) - 1e-9 do
			local a = M.rand(nil, 0, 6.283185307179586)
			local s = M.rand(nil, 0, thrown)
			self:add({
						x = JS.add(x, M.rand(nil, -(wide or 0/0), wide)),
						y = (y or 0/0) - (M.rand(nil, 0, 28) or 0/0),
						vx = math.cos((a or 0/0)) * (s or 0/0),
						vy = math.sin((a or 0/0)) * (s or 0/0) * 0.6 - (M.rand(nil, 8, 26) or 0/0),
						life = M.rand(nil, 0.45, 1.05),
						color = M.pick(nil, JS.arr({[0] = "#0a0306", "#14050a", "#240610", "#44081a", "#761022", length = 5})),
						size = M.pick(nil, JS.arr({[0] = 2, 2, 3, 4, length = 4})),
						drag = 2.4,
						kind = "smoke",
						alpha = 0.85,
					})
			if math.random() < 0.2 then
				self:add({
							x = JS.add(x, M.rand(nil, -(wide or 0/0), wide)),
							y = (y or 0/0) - (M.rand(nil, 2, 26) or 0/0),
							vx = M.rand(nil, -20, 20),
							vy = M.rand(nil, -55, -20),
							life = M.rand(nil, 0.25, 0.6),
							color = M.pick(nil, JS.arr({[0] = "#ff2a40", "#ff6a7a", length = 2})),
							size = 1,
							drag = 1.5,
							glow = true,
							kind = "spark",
						})
			end
		end
	end

	-- A wisp of shadow curling up off a shadow clone.
	M.Fx.prototype.wisp = function(self, x, y, only)
		if only == nil then
			only = nil
		end
		self:add({
				x = x,
				y = y,
				vx = M.rand(nil, -6, 6),
				vy = M.rand(nil, -22, -10),
				life = M.rand(nil, 0.5, 0.8),
				color = M.pick(nil, JS.arr({[0] = "#2a3044", "#3c4660", length = 2})),
				size = M.pick(nil, JS.arr({[0] = 2, 3, length = 2})),
				drag = 1.5,
				kind = "smoke",
				alpha = 0.45,
				only = only,
			})
	end

	-- Motes of light drifting up off a body (x, y: its feet) - the cloak going on or off.
	M.Fx.prototype.motes = function(self, x, y, n, colors, only)
		if only == nil then
			only = nil
		end
		for i = 0, (n or 0/0) - 1e-9 do
			self:add({
						x = JS.add(x, M.rand(nil, -6, 6)),
						y = (y or 0/0) - (M.rand(nil, 2, 28) or 0/0),
						vx = M.rand(nil, -14, 14),
						vy = M.rand(nil, -45, -15),
						life = M.rand(nil, 0.4, 0.85),
						color = M.pick(nil, colors),
						size = (if math.random() < 0.25 then 2 else 1),
						drag = 2,
						grav = -25,
						glow = true,
						kind = "spark",
						only = only,
					})
		end
	end

	-- Running: a footfall kicks a puff of dust up behind the heel (dir: the way it's running).
	M.Fx.prototype.runDust = function(self, x, y, dir)
		for i = 0, 4 do
			self:add({
						x = (x or 0/0) - (dir or 0/0) * (M.rand(nil, 2, 7) or 0/0),
						y = (y or 0/0) - (M.rand(nil, 1, 3) or 0/0),
						vx = -(dir or 0/0) * (M.rand(nil, 15, 50) or 0/0),
						vy = M.rand(nil, -26, -6),
						life = M.rand(nil, 0.45, 0.8),
						color = M.pick(nil, JS.arr({[0] = "#b4bab2", "#9aa29a", "#d6d8ce", length = 3})),
						size = M.pick(nil, JS.arr({[0] = 2, 3, 3, 4, length = 4})),
						drag = 3,
						kind = "smoke",
						alpha = 0.9,
					})
		end
	end

	M.Fx.prototype.step = function(self, x, y)
		if math.random() < 0.5 then
			self:add({
					x = x,
					y = (y or 0/0) - 1,
					vx = M.rand(nil, -15, 15),
					vy = M.rand(nil, -12, -2),
					life = 0.3,
					color = "#5a6a60",
					size = 1,
					drag = 4,
					kind = "smoke",
					alpha = 0.6,
				})
		end
	end

	-- A spent case out of the ejection port along dir (gun space turned into the world), like the main game.
	M.Fx.prototype.casing = function(self, p, dir, look, power)
		if power == nil then
			power = 1
		end
		local shotgun = not not (look and look ~= 0 and look ~= "") and look.color ~= "#e8b84a" and (JS.get(look, "h", "get_h") or 0/0) > 1
		self:add({
				x = p.x,
				y = p.y,
				vx = ((dir.x or 0/0) * (M.rand(nil, 35, 60) or 0/0) + (M.rand(nil, -6, 6) or 0/0) or 0/0) * (power or 0/0),
				vy = math.min(-60, (dir.y or 0/0) * (M.rand(nil, 110, 160) or 0/0)) * (power or 0/0),
				life = 10,
				color = (if shotgun then look.color else "#e8b84a"),
				base = "#b8892e",
				w = (if shotgun then 4 else 3),
				h = (if shotgun then 2 else 1),
				grav = 640,
				bounce = 0.4,
				drag = 0.6,
				vrot = M.rand(nil, -22, 22),
				kind = "casing",
			})
	end

	-- The empty mag (its sprite) dropping out of the gun.
	M.Fx.prototype.dropMag = function(self, img, x, y, facing)
		self:add({
				x = x,
				y = y,
				vx = (facing or 0/0) * (M.rand(nil, 5, 20) or 0/0),
				vy = M.rand(nil, -20, 10),
				life = 10,
				img = img,
				grav = 680,
				bounce = 0.25,
				drag = 1,
				vrot = M.rand(nil, -6, 6),
				kind = "debris",
			})
	end

	M.Fx.prototype.blood = function(self, x, y, n, dx, dy)
		for i = 0, (n or 0/0) - 1e-9 do
			self:add({
						x = x,
						y = y,
						vx = (dx or 0/0) * (M.rand(nil, 40, 160) or 0/0) + (M.rand(nil, -50, 50) or 0/0),
						vy = (dy or 0/0) * (M.rand(nil, 40, 140) or 0/0) + (M.rand(nil, -80, 20) or 0/0),
						life = M.rand(nil, 0.6, 1.4),
						color = M.pick(nil, JS.arr({[0] = "#8a1414", "#a8201c", "#6e0e0e", length = 3})),
						size = (if math.random() < 0.3 then 2 else 1),
						grav = 600,
						drag = 1,
						kind = "blood",
					})
		end
	end

	M.Fx.prototype.sparks = function(self, x, y, n, dx, dy, color)
		if color == nil then
			color = "#ffd27a"
		end
		for i = 0, (n or 0/0) - 1e-9 do
			self:add({
						x = x,
						y = y,
						vx = (dx or 0/0) * (M.rand(nil, 60, 200) or 0/0) + (M.rand(nil, -90, 90) or 0/0),
						vy = (dy or 0/0) * (M.rand(nil, 60, 200) or 0/0) + (M.rand(nil, -90, 40) or 0/0),
						life = M.rand(nil, 0.12, 0.35),
						color = (if math.random() < 0.4 then "#ffffff" else color),
						size = 1,
						grav = 500,
						drag = 2,
						glow = true,
						kind = "spark",
					})
		end
	end

	-- A bullet hitting something hard, as in the main game: a white flash and a spray of sparks back out.
	M.Fx.prototype.impact = function(self, x, y, nx, ny, count)
		if count == nil then
			count = 6
		end
		self:add({
				x = x,
				y = y,
				vx = 0,
				vy = 0,
				life = 0.06,
				color = "#fff6c8",
				size = 4,
				glow = true,
				kind = "spark",
			})
		for i = 0, (count or 0/0) - 1e-9 do
			local a = math.atan2((ny or 0/0), (nx or 0/0)) + (M.rand(nil, -1.1, 1.1) or 0/0)
			local s = M.rand(nil, 40, 110)
			self:add({
						x = x,
						y = y,
						vx = math.cos((a or 0/0)) * (s or 0/0),
						vy = math.sin((a or 0/0)) * (s or 0/0),
						life = M.rand(nil, 0.12, 0.28),
						color = M.pick(nil, JS.arr({[0] = "#fff6c8", "#ffd85a", "#ff9a3c", length = 3})),
						size = (if math.random() < 0.3 then 2 else 1),
						grav = 200,
						drag = 7,
						glow = true,
						kind = "spark",
					})
		end
		self:add({
				x = x,
				y = y,
				vx = (nx or 0/0) * 15,
				vy = (ny or 0/0) * 15 - 8,
				life = 0.4,
				color = "#7a8a80",
				size = 2,
				drag = 4,
				kind = "smoke",
				alpha = 0.5,
			})
	end

	-- A little puff of gun smoke drifting off the muzzle.
	M.Fx.prototype.gunSmoke = function(self, x, y, dx, dy, n)
		for i = 0, (n or 0/0) - 1e-9 do
			self:add({
						x = x,
						y = y,
						vx = (dx or 0/0) * (M.rand(nil, 10, 30) or 0/0) + (M.rand(nil, -6, 6) or 0/0),
						vy = (dy or 0/0) * (M.rand(nil, 10, 30) or 0/0) - (M.rand(nil, 6, 16) or 0/0),
						life = M.rand(nil, 0.3, 0.6),
						color = M.pick(nil, JS.arr({[0] = "#7c8077", "#5d6159", "#9a9d94", length = 3})),
						size = math.floor((M.rand(nil, 2, 4) or 0/0) + 0.5),
						drag = 3,
						kind = "smoke",
						alpha = 0.45,
					})
		end
	end

	M.Fx.prototype.debris = function(self, x, y, n, colors, power)
		if power == nil then
			power = 1
		end
		for i = 0, (n or 0/0) - 1e-9 do
			self:add({
						x = JS.add(x, M.rand(nil, -6, 6)),
						y = JS.add(y, M.rand(nil, -8, 0)),
						vx = (M.rand(nil, -140, 140) or 0/0) * (power or 0/0),
						vy = (M.rand(nil, -260, -60) or 0/0) * (power or 0/0),
						life = M.rand(nil, 3, 6),
						color = M.pick(nil, colors),
						w = JS.int(2 + math.random() * 4),
						h = 2,
						grav = 700,
						bounce = 0.3,
						drag = 0.6,
						vrot = M.rand(nil, -14, 14),
						kind = "debris",
					})
		end
	end

	M.Fx.prototype.smoke = function(self, x, y, n, dark)
		if dark == nil then
			dark = false
		end
		for i = 0, (n or 0/0) - 1e-9 do
			self:add({
						x = JS.add(x, M.rand(nil, -8, 8)),
						y = JS.add(y, M.rand(nil, -8, 4)),
						vx = M.rand(nil, -30, 30),
						vy = M.rand(nil, -70, -20),
						life = M.rand(nil, 0.8, 1.8),
						color = (if dark then M.pick(nil, JS.arr({[0] = "#1c201e", "#2a2e2c", length = 2})) else M.pick(nil, JS.arr({[0] = "#5e6662", "#727a76", "#4c5450", length = 3}))),
						size = JS.int(3 + math.random() * 4),
						drag = 1.5,
						kind = "smoke",
						alpha = 0.65,
					})
		end
	end

	M.Fx.prototype.fire = function(self, x, y, n)
		for i = 0, (n or 0/0) - 1e-9 do
			local a = M.rand(nil, 0, 6.283185307179586)
			local s = M.rand(nil, 40, 220)
			self:add({
						x = x,
						y = y,
						vx = math.cos((a or 0/0)) * (s or 0/0),
						vy = math.sin((a or 0/0)) * (s or 0/0) - 60,
						life = M.rand(nil, 0.2, 0.55),
						color = M.pick(nil, JS.arr({[0] = "#fff3c4", "#ffd25a", "#ff9a3a", "#e8542c", length = 4})),
						size = JS.int(2 + math.random() * 3),
						drag = 3,
						glow = true,
						kind = "fire",
					})
		end
	end

	-- A gun flung away when it's empty (or its owner dies): spins off and clatters down.
	M.Fx.prototype.thrownGun = function(self, f, w)
		local img = JS.get(w, "icon", "get_icon")
		self:add({
				x = f.x,
				y = (f.y or 0/0) - 14,
				vx = (f.facing or 0/0) * (M.rand(nil, 30, 80) or 0/0) + (f.vx or 0/0) * 0.5,
				vy = M.rand(nil, -180, -110),
				life = 6,
				img = img,
				grav = 700,
				bounce = 0.3,
				drag = 0.6,
				vrot = M.rand(nil, -12, 12),
				kind = "debris",
			})
	end

	-- A burn mark round (x, y): a dark smudge, there a while and then fading away.
	M.Fx.prototype.scorch = function(self, x, y, r)
		r = math.ceil((r or 0/0))
		local img, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, (r or 0/0) * 2, (r or 0/0) * 2)
			img = _t1[0]
			g = _t1[1]
		end
		local grad = g:createRadialGradient(r, r, 2, r, r, r)
		grad:addColorStop(0, "rgba(8, 8, 6, 0.75)")
		grad:addColorStop(1, "rgba(8, 8, 6, 0)")
		g.fillStyle = grad
		g:fillRect(0, 0, (r or 0/0) * 2, (r or 0/0) * 2)
		self.scorches:push({img = img, x = math.floor((x or 0/0) + 0.5) - (r or 0/0), y = math.floor((y or 0/0) + 0.5) - (r or 0/0), t = 0})
		if self.scorches.length > 40 then
			self.scorches:shift()
		end
	end

	-- (with the scorches, under everything else)
	M.Fx.prototype.drawStains = function(self, ctx)
		for _, s in JS.nextItem, self.stains, -1 do
			ctx.globalAlpha = 0.85 * (if (s.t or 0/0) < 6 then 1 else 1 - ((s.t or 0/0) - 6) / 8)
			ctx.fillStyle = s.color
			ctx:fillRect(s.x, s.y, s.w, JS.get(s, "h", "get_h"))
		end
		ctx.globalAlpha = 1
	end

	M.Fx.prototype.drawScorches = function(self, ctx)
		for _, s in JS.nextItem, self.scorches, -1 do
			ctx.globalAlpha = (if (s.t or 0/0) < 6 then 1 else 1 - ((s.t or 0/0) - 6) / 5)
			ctx:drawImage(s.img, s.x, s.y)
		end
		ctx.globalAlpha = 1
	end

	-- ---------- each frame ----------
	M.Fx.prototype.update = function(self, dt)
		self.sheet:update(dt)
		for _, s in JS.nextItem, self.scorches, -1 do
			s.t = JS.add(s.t, dt)
		end
		self.scorches = self.scorches:filter(function(_, s) return (s.t or 0/0) < 11 end)
		for _, s in JS.nextItem, self.stains, -1 do
			s.t = JS.add(s.t, dt)
		end
		self.stains = self.stains:filter(function(_, s) return (s.t or 0/0) < 14 end)
		local L = self.level
		local solid = function(_, x, y) return L:solidAt(x, y) end
		local floorAt = function(_, x, y0, y1)
				-- a catwalk top or a solid top crossed going down
				for cy = math.floor((y0 or 0/0) / 16), math.floor((y1 or 0/0) / 16) do
					local v = L:get(math.floor((x or 0/0) / 16), cy)
					if (v == 2 or v == 1 or v == 4) and cy * 16 >= (y0 or 0/0) - 0.5 and cy * 16 <= (y1 or 0/0) then
						return cy * 16
					end
				end
				return nil
			end
		for _, p in JS.nextItem, self.items, -1 do
			p.life = (p.life or 0/0) - (dt or 0/0)
			local drag = math.exp(-(p.drag or 0/0) * (dt or 0/0))
			p.vx = (p.vx or 0/0) * drag
			if not (p.grav and p.grav ~= 0 and p.grav ~= "") then
				p.vy = (p.vy or 0/0) * drag
			end
			p.vy = (p.vy or 0/0) + (p.grav or 0/0) * (dt or 0/0)
			p.rot = (p.rot or 0/0) + (p.vrot or 0/0) * (dt or 0/0)
			local nx = (p.x or 0/0) + (p.vx or 0/0) * (dt or 0/0)
			if p.grav and p.grav ~= 0 and p.grav ~= "" and JS.truthy(solid(nil, nx, p.y)) then
				p.vx = (p.vx or 0/0) * -(p.bounce or 0/0)
				nx = p.x
				if p.kind == "blood" then
					self:stick(p)
					continue
				end
			end
			p.x = nx
			local ny = (p.y or 0/0) + (p.vy or 0/0) * (dt or 0/0)
			if p.grav and p.grav ~= 0 and p.grav ~= "" and (p.vy or 0/0) > 0 then
				local top = floorAt(nil, p.x, p.y, ny)
				if top ~= nil then
					if p.kind == "blood" then
						p.y = top
						self:stick(p)
						continue
					end
					p.y = (top or 0/0) - 0.5
					if math.abs((p.vy or 0/0)) > 60 then
						p.vy = (p.vy or 0/0) * -(p.bounce or 0/0)
					else
						p.vy = 0
						p.vrot = (p.vrot or 0/0) * 0.5
						p.vx = (p.vx or 0/0) * 0.7
						p.rest = true
					end
					continue
				end
			elseif p.grav and p.grav ~= 0 and p.grav ~= "" and (p.vy or 0/0) < 0 and JS.truthy(solid(nil, p.x, ny)) then
				p.vy = 0
				if p.kind == "blood" then
					self:stick(p)
					continue
				end
			end
			p.y = ny
		end
		self.items = self.items:filter(function(_, p) return (p.life or 0/0) > 0 and not (p.stuck and p.stuck ~= 0 and p.stuck ~= "") end)
	end

	-- Blood that hits something stays on it, for a while.
	M.Fx.prototype.stick = function(self, p)
		p.stuck = true
		self.stains:push({x = math.floor((p.x or 0/0) + 0.5), y = math.floor((p.y or 0/0) + 0.5) - 1, w = (p.size or 0/0) + (if math.random() < 0.4 then 1 else 0), h = p.size, color = p.color, t = 0})
		if self.stains.length > 3000 then
			self.stains:shift()
		end
	end

	M.Fx.prototype.draw = function(self, ctx)
		for _, p in JS.nextItem, self.items, -1 do
			if p.glow and p.glow ~= 0 and p.glow ~= "" or p.only and p.only ~= 0 and p.only ~= "" and p.only ~= self.viewer then
				continue
			end
			local a = math.min(1, (p.life or 0/0) / math.min(0.3, (p.max or 0/0))) * (p.alpha or 0/0)
			ctx.globalAlpha = a
			if p.img and p.img ~= 0 and p.img ~= "" then
				ctx:save()
				ctx:translate(math.floor((p.x or 0/0) + 0.5), math.floor((p.y or 0/0) + 0.5))
				ctx:rotate(math.floor((p.rot or 0/0) / 0.39269908169872414 + 0.5) * 0.39269908169872414)
				ctx:drawImage(p.img, -math.floor((M_combat_gunart.artW(nil, p.img) or 0/0) / 2 + 0.5), -math.floor((M_combat_gunart.artH(nil, p.img) or 0/0) / 2 + 0.5), M_combat_gunart.artW(nil, p.img), M_combat_gunart.artH(nil, p.img))
				ctx:restore()
			elseif p.w and p.w ~= 0 and p.w ~= "" then
				ctx:save()
				ctx:translate(math.floor((p.x or 0/0) + 0.5), math.floor((p.y or 0/0) + 0.5))
				ctx:rotate((if p.rest and p.rest ~= 0 and p.rest ~= "" then 0 else math.floor((p.rot or 0/0) / 0.7853981633974483 + 0.5) * 0.7853981633974483))
				if p.kind == "casing" then
					-- the main game's case sprite: no outline, the base a darker brass
					ctx.fillStyle = p.color
					ctx:fillRect(-math.ceil((p.w or 0/0) / 2), -0.5, p.w, JS.get(p, "h", "get_h"))
					ctx.fillStyle = p.base
					ctx:fillRect(-math.ceil((p.w or 0/0) / 2), -0.5, 1, JS.get(p, "h", "get_h"))
				else
					ctx.fillStyle = "#10140d"
					ctx:fillRect(-math.ceil((p.w or 0/0) / 2) - 0.5, -1, (p.w or 0/0) + 1, (JS.get(p, "h", "get_h") or 0/0) + 1)
					ctx.fillStyle = p.color
					ctx:fillRect(-math.ceil((p.w or 0/0) / 2), -0.5, p.w, JS.get(p, "h", "get_h"))
				end
				ctx:restore()
			else
				ctx.fillStyle = p.color
				local s = (if p.kind == "smoke" then math.max(1, math.floor((p.size or 0/0) * (0.6 + 0.6 * (1 - (p.life or 0/0) / (p.max or 0/0))) + 0.5)) else p.size)
				ctx:fillRect(math.floor((p.x or 0/0) - (s or 0/0) / 2 + 0.5), math.floor((p.y or 0/0) - (s or 0/0) / 2 + 0.5), s, s)
			end
		end
		ctx.globalAlpha = 1
	end

	-- The bright ones, after the lighting.
	M.Fx.prototype.drawGlow = function(self, ctx)
		self.sheet:draw(ctx)
		for _, p in JS.nextItem, self.items, -1 do
			if not (p.glow and p.glow ~= 0 and p.glow ~= "") or p.only and p.only ~= 0 and p.only ~= "" and p.only ~= self.viewer then
				continue
			end
			ctx.globalAlpha = math.min(1, (p.life or 0/0) / math.min(0.15, (p.max or 0/0)))
			ctx.fillStyle = p.color
			ctx:fillRect(math.floor((p.x or 0/0) - (p.size or 0/0) / 2 + 0.5), math.floor((p.y or 0/0) - (p.size or 0/0) / 2 + 0.5), p.size, p.size)
		end
		ctx.globalAlpha = 1
	end
end
local function run()
	M.rand = function(_, a, b) return (a or 0/0) + math.random() * ((b or 0/0) - (a or 0/0)) end
	M.SCORCH_HOLD = 6
	M.SCORCH_FADE = 5
	M.BLOOD_HOLD = 6
	M.BLOOD_FADE = 8
	M.BLOOD_MAX = 3000
	M.pick = function(_, l) return l[JS.int(math.random() * (JS.len(l) or 0/0))] end
end
return hoist, run
end
