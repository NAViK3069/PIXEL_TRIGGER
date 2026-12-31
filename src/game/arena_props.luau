-- arena/props.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/props.js"]
local M_engine_pixel = R["engine/pixel.js"]
local function hoist()
	M.art = function(self, kind)
		if M.ART[kind] and M.ART[kind] ~= 0 and M.ART[kind] ~= "" then
			return M.ART[kind]
		end
		local w, h, draw
		do
			local _t1 = JS.iterable(M.KINDS[kind])
			w = _t1[0]
			h = _t1[1]
			draw = _t1[5]
		end
		local c, g
		do
			local _t2 = M_engine_pixel.makeCanvas(nil, w, (h or 0/0) + 1)
			c = _t2[0]
			g = _t2[1]
		end
		g:translate(0, 1)
		draw(nil, g, w, h)
		local wc, wg
		do
			local _t3 = M_engine_pixel.makeCanvas(nil, w, (h or 0/0) + 1)
			wc = _t3[0]
			wg = _t3[1]
		end
		wg:drawImage(c, 0, 0)
		wg.globalCompositeOperation = "source-atop"
		wg.fillStyle = "#ffffff"
		wg:fillRect(0, 0, w, (h or 0/0) + 1)
		local _t4 = JS.arr({[0] = c, wc, length = 2})
		JS.set(M.ART, kind, _t4)
		return _t4
	end

	M.Prop = JS.class("Prop")
	M.Prop.ctor = function(self, kind, x, y)
		local w, h, hp, material, block
		do
			local _t1 = JS.iterable((if M.KINDS[kind] ~= nil then M.KINDS[kind] else M.KINDS.crate))
			w = _t1[0]
			h = _t1[1]
			hp = _t1[2]
			material = _t1[3]
			block = _t1[4]
		end
		G.Object:assign(self, {
				kind = kind,
				x = x,
				y = y,
				w = w,
				h = h,
				hp = hp,
				maxHp = hp,
				material = material,
				solid = block,
				block = block,
				vx = 0,
				vy = 0,
				rot = 0,
				flash = 0,
				fuse = -1,
				dead = false,
				resting = false,
			})
		self.explosive = kind == "barrel"
	end

	M.Prop.prototype.get_box = function(self)
		return {l = (self.x or 0/0) - (self.w or 0/0) / 2, r = (self.x or 0/0) + (self.w or 0/0) / 2, t = (self.y or 0/0) - (JS.get(self, "h", "get_h") or 0/0), b = self.y}
	end

	M.Prop.prototype.contains = function(self, px, py)
		return (px or 0/0) >= (self.x or 0/0) - (self.w or 0/0) / 2 and (px or 0/0) <= ((self.x or 0/0) + (self.w or 0/0) / 2 or 0/0) and (py or 0/0) >= (self.y or 0/0) - (JS.get(self, "h", "get_h") or 0/0) and (py or 0/0) <= (self.y or 0/0)
	end

	-- Knocked about (a blast, a hard hit): a shove, a hop up.
	M.Prop.prototype.push = function(self, vx, vy)
		local k = (if self.block and self.block ~= 0 and self.block ~= "" then 0.5 else 1)
		self.vx = (self.vx or 0/0) + (vx or 0/0) * k
		self.vy = (self.vy or 0/0) + (vy or 0/0) * k
		self.resting = false
	end

	-- Falls, slides, lands on floors, catwalks and other props.
	M.Prop.prototype.update = function(self, dt, level, props)
		self.flash = (self.flash or 0/0) - (dt or 0/0)
		if self.resting and math.abs((self.vx or 0/0)) < 1 then
			-- still resting on something? (the crate under it may have broken)
			if self:support(level, props, self.y, (self.y or 0/0) + 1) ~= nil then
				return
			end
			self.resting = false
		end
		self.vy = math.min(500, ((self.vy or 0/0) + 900 * (dt or 0/0) or 0/0))
		self.vx = (self.vx or 0/0) * math.exp(-(if self:support(level, props, self.y, (self.y or 0/0) + 1) ~= nil then 6 else 0.5) * (dt or 0/0))
		-- sideways: walls stop it
		local nx = (self.x or 0/0) + (self.vx or 0/0) * (dt or 0/0)
		local side = (nx or 0/0) + math.sign((self.vx or 0/0)) * (self.w or 0/0) / 2
		if self.vx and self.vx ~= 0 and self.vx == self.vx and (JS.truthy(level:solidAt(side, (self.y or 0/0) - 2)) or JS.truthy(level:solidAt(side, (self.y or 0/0) - (JS.get(self, "h", "get_h") or 0/0) + 1))) then
			self.vx = (self.vx or 0/0) * (-0.3)
		else
			self.x = nx
		end
		-- down: onto whatever's under it
		local ny = (self.y or 0/0) + (self.vy or 0/0) * (dt or 0/0)
		local top = (if (self.vy or 0/0) > 0 then self:support(level, props, self.y, ny) else nil)
		if top ~= nil then
			self.y = top
			if (self.vy or 0/0) > 220 then
				self.vy = (self.vy or 0/0) * (-0.2)
				self.landed = self.vy
			else
				self.vy = 0
				if math.abs((self.vx or 0/0)) < 4 then
					self.vx = 0
					self.resting = true
				end
			end
		else
			self.y = ny
		end
		if (self.y or 0/0) > (JS.get(level, "h", "get_h") or 0/0) * 16 + 64 then
			self.dead = true
		end
		if level:get(math.floor((self.x or 0/0) / 16), math.floor(((self.y or 0/0) - 1) / 16)) == 4 then
			self.dissolve = true
		end
	end

	-- The top of what holds it up, crossed going from feet y0 down to y1 (or null).
	M.Prop.prototype.support = function(self, level, props, y0, y1)
		for cy = math.floor((y0 or 0/0) / 16), math.floor((y1 or 0/0) / 16) do
			local top = cy * 16
			if top < (y0 or 0/0) - 0.5 or top > (y1 or 0/0) then
				continue
			end
			for _, px in JS.nextItem, JS.arr({[0] = (self.x or 0/0) - (self.w or 0/0) / 2 + 2, self.x, ((self.x or 0/0) + (self.w or 0/0) / 2 or 0/0) - 2, length = 3}), -1 do
				local v = level:get(math.floor((px or 0/0) / 16), cy)
				if v == 1 or v == 2 then
					return top
				end
			end
		end
		for _, p in JS.of(props) do
			if p == self or p.dead and p.dead ~= 0 and p.dead ~= "" or not (p.block and p.block ~= 0 and p.block ~= "") or math.abs((p.x or 0/0) - (self.x or 0/0)) > (JS.add(p.w, self.w) or 0/0) / 2 - 2 then
				continue
			end
			local top = (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0)
			if top >= (y0 or 0/0) - 0.5 and top <= (y1 or 0/0) then
				return top
			end
		end
		return nil
	end

	M.Prop.prototype.draw = function(self, ctx)
		local img, white
		do
			local _t1 = JS.iterable(M.art(nil, self.kind))
			img = _t1[0]
			white = _t1[1]
		end
		ctx:save()
		ctx:translate(math.floor((self.x or 0/0) + 0.5), math.floor((self.y or 0/0) + 0.5))
		if self.rot and self.rot ~= 0 and self.rot ~= "" then
			ctx:rotate(self.rot)
		end
		ctx:drawImage((if (self.flash or 0/0) > 0 then white else img), -math.floor((self.w or 0/0) / 2 + 0.5), -(JS.get(self, "h", "get_h") or 0/0) - 1)
		-- cracks once it's taken a beating
		local dmg = 1 - (self.hp or 0/0) / (self.maxHp or 0/0)
		if dmg > 0.35 then
			ctx.fillStyle = "rgba(10, 8, 6, 0.6)"
			local n = (if dmg > 0.7 then 4 else 2)
			for i = 0, n - 1e-9 do
				local cx = -(self.w or 0/0) / 2 + 2 + JS.int((M.hash(nil, i, self.w) or 0/0) * ((self.w or 0/0) - 4))
				local cy = -(JS.get(self, "h", "get_h") or 0/0) + 2 + JS.int((M.hash(nil, JS.get(self, "h", "get_h"), i) or 0/0) * ((JS.get(self, "h", "get_h") or 0/0) - 4))
				for s = 0, 3 do
					ctx:fillRect(cx, cy, 1, 1)
					cx = cx + (if (M.hash(nil, i, s) or 0/0) < 0.5 then 1 else -1)
					cy = cy + 1
				end
			end
		end
		ctx:restore()
	end

	-- Lay out a map's props: anything placed overlapping one placed before it sits on top of it.
	-- (level: given, nothing's left hanging over a ladder - it's shifted off it,
	-- so whoever climbs up through the hole doesn't hit their head on it)
	M.placeProps = function(self, list, level)
		if level == nil then
			level = nil
		end
		local props = JS.arr({length = 0})
		for _, d in JS.of(list) do
			local p = M.Prop.new(d.kind, d.x, d.y)
			if level and level ~= 0 and level ~= "" then
				for tries = 0, 3 do
					local b = p:get_box()
					local row = math.floor(((p.y or 0/0) - 0.5) / 16) + 1
					local lad = nil
					do
						local cx = math.floor((b.l or 0/0) / 16)
						while cx <= math.floor(((b.r or 0/0) - 0.01) / 16) and lad == nil do
							do
								for cy = math.floor((b.t or 0/0) / 16), row do
									if level:get(cx, cy) == 3 then
										lad = cx
										break
									end
								end
							end
							cx = cx + 1
						end
					end
					if lad == nil then
						break
					end
					p.x = (if (p.x or 0/0) > ((lad or 0/0) + 0.5 or 0/0) * 16 then ((lad or 0/0) + 1 or 0/0) * 16 + (p.w or 0/0) / 2 + 1 else (lad or 0/0) * 16 - (p.w or 0/0) / 2 - 1)
				end
			end
			local moved = true
			while moved do
				moved = false
				for _, q in JS.nextItem, props, -1 do
					if q.block and q.block ~= 0 and q.block ~= "" and math.abs((q.x or 0/0) - (p.x or 0/0)) < (JS.add(q.w, p.w) or 0/0) / 2 - 1 and (p.y or 0/0) > (q.y or 0/0) - (JS.get(q, "h", "get_h") or 0/0) and (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) < (q.y or 0/0) then
						p.y = (q.y or 0/0) - (JS.get(q, "h", "get_h") or 0/0)
						moved = true
					end
				end
			end
			props:push(p)
		end
		return props
	end
end
local function run()
	M.K = "#0b100f"
	M.hash = function(_, x, y)
			local h = JS.int(JS.imul((x or 0/0), 374761393) + JS.imul((y or 0/0), 668265263))
			h = JS.imul(JS.bxor(h, JS.shr(h, 13)), 1274126177)
			return JS.shr(JS.bxor(h, JS.shr(h, 16)), 0) / 4294967296
		end
	-- what flies off when it breaks
	M.DEBRIS = JS.ordered({wood = JS.arr({[0] = "#6e4426", "#93613a", "#4a2f19", "#b37a4a", length = 4}), metal = JS.arr({[0] = "#4d5d55", "#6e7f76", "#36433d", "#8a9690", length = 4}), glass = JS.arr({[0] = "#a8e6fb", "#e8f8ff", "#6cd0f2", "#2a3a40", length = 4}), cloth = JS.arr({[0] = "#8a7a5a", "#a8946a", "#6a5a40", "#c8b48a", length = 4}), plastic = JS.arr({[0] = "#d8dce0", "#a8b0b8", "#6cd0f2", "#e8ecf0", length = 4}), red = JS.arr({[0] = "#a8322a", "#d2503e", "#6e1e18", "#e8c040", length = 4})}, {"wood", "metal", "glass", "cloth", "plastic", "red"})
	-- kind: [w, h, hp, material, block, draw(g, w, h)]
	M.KINDS = JS.ordered({
			crate = JS.arr({[0] = 14, 14, 90, "metal", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 14, 14)
			M_engine_pixel.rect(nil, g, "#4d5d55", 1, 1, 12, 12)
			M_engine_pixel.rect(nil, g, "#6e7f76", 1, 1, 12, 2)
			M_engine_pixel.rect(nil, g, "#36433d", 1, 11, 12, 2)
			for i = 0, 11, 3 do
				M_engine_pixel.rect(nil, g, (if JS.truthy(math.fmod(i / 3, 2)) then "#1b1f1c" else "#c9a83a"), 1 + i, 6, 3, 2)
			end
			M_engine_pixel.rect(nil, g, "#8a9690", 2, 3, 1, 1)
			M_engine_pixel.rect(nil, g, "#8a9690", 11, 3, 1, 1)
			M_engine_pixel.rect(nil, g, "#2b3632", 2, 9, 10, 1)
		end, length = 6}),
			wcrate = JS.arr({[0] = 14, 14, 40, "wood", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 14, 14)
			M_engine_pixel.rect(nil, g, "#93613a", 1, 1, 12, 12)
			for j = 1, 12, 4 do
				M_engine_pixel.rect(nil, g, "#6e4426", 1, j + 3, 12, 1)
				M_engine_pixel.rect(nil, g, "#b37a4a", 1, j, 12, 1)
			end
			M_engine_pixel.rect(nil, g, "#4a2f19", 1, 1, 2, 12)
			M_engine_pixel.rect(nil, g, "#4a2f19", 11, 1, 2, 12)
			for i = 0, 9 do
				M_engine_pixel.rect(nil, g, "#5a3a20", 2 + i, 2 + i, 1, 1)
			end
			M_engine_pixel.rect(nil, g, "#c8a070", 4, 5, 6, 3)
			M_engine_pixel.rect(nil, g, "#4a2f19", 5, 6, 4, 1)
		end, length = 6}),
			barrel = JS.arr({[0] = 12, 16, 28, "red", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 1, 0, 10, 16)
			M_engine_pixel.rect(nil, g, M.K, 0, 1, 12, 14)
			M_engine_pixel.rect(nil, g, "#a8322a", 1, 1, 10, 14)
			M_engine_pixel.rect(nil, g, "#d2503e", 2, 1, 2, 14)
			M_engine_pixel.rect(nil, g, "#6e1e18", 1, 4, 10, 1)
			M_engine_pixel.rect(nil, g, "#6e1e18", 1, 11, 10, 1)
			M_engine_pixel.rect(nil, g, "#e8c040", 4, 6, 4, 4)
			M_engine_pixel.rect(nil, g, "#1b1f1c", 5, 7, 2, 2)
			M_engine_pixel.rect(nil, g, "#c8cfc9", 3, 0, 6, 1)
		end, length = 6}),
			table = JS.arr({[0] = 30, 12, 70, "metal", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 30, 4)
			M_engine_pixel.rect(nil, g, "#b8c4c0", 1, 1, 28, 1)
			M_engine_pixel.rect(nil, g, "#7a8884", 1, 2, 28, 1)
			M_engine_pixel.rect(nil, g, M.K, 2, 3, 3, 9)
			M_engine_pixel.rect(nil, g, "#6a7874", 3, 4, 1, 8)
			M_engine_pixel.rect(nil, g, M.K, 25, 3, 3, 9)
			M_engine_pixel.rect(nil, g, "#6a7874", 26, 4, 1, 8)
			M_engine_pixel.rect(nil, g, M.K, 2, 7, 26, 2)
			M_engine_pixel.rect(nil, g, "#4a5652", 3, 7, 24, 1)
			M_engine_pixel.rect(nil, g, "#3df07a", 8, 0, 2, 1)
			M_engine_pixel.rect(nil, g, "#d8e0dc", 14, -1, 4, 1)
		end, length = 6}),
			desk = JS.arr({[0] = 30, 13, 55, "wood", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 30, 4)
			M_engine_pixel.rect(nil, g, "#a8784a", 1, 1, 28, 2)
			M_engine_pixel.rect(nil, g, "#c8986a", 1, 1, 28, 1)
			M_engine_pixel.rect(nil, g, M.K, 18, 3, 11, 10)
			M_engine_pixel.rect(nil, g, "#8a603a", 19, 4, 9, 8)
			M_engine_pixel.rect(nil, g, M.K, 19, 7, 9, 1)
			M_engine_pixel.rect(nil, g, "#d8c8a8", 23, 5, 2, 1)
			M_engine_pixel.rect(nil, g, "#d8c8a8", 23, 9, 2, 1)
			M_engine_pixel.rect(nil, g, M.K, 1, 3, 3, 10)
			M_engine_pixel.rect(nil, g, "#7a5232", 2, 4, 1, 9)
		end, length = 6}),
			chair = JS.arr({[0] = 10, 14, 18, "plastic", false, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 4, 9)
			M_engine_pixel.rect(nil, g, "#3a4a6a", 1, 1, 2, 7)
			M_engine_pixel.rect(nil, g, M.K, 0, 7, 10, 3)
			M_engine_pixel.rect(nil, g, "#4a5a7a", 1, 8, 8, 1)
			M_engine_pixel.rect(nil, g, M.K, 4, 9, 2, 4)
			M_engine_pixel.rect(nil, g, M.K, 1, 12, 8, 2)
			M_engine_pixel.rect(nil, g, "#2a2a2a", 2, 13, 1, 1)
			M_engine_pixel.rect(nil, g, "#2a2a2a", 7, 13, 1, 1)
		end, length = 6}),
			locker = JS.arr({[0] = 14, 30, 120, "metal", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 14, 30)
			M_engine_pixel.rect(nil, g, "#5a6a7a", 1, 1, 12, 28)
			M_engine_pixel.rect(nil, g, "#7a8a9a", 1, 1, 12, 1)
			M_engine_pixel.rect(nil, g, M.K, 7, 1, 1, 28)
			for j = 3, 8, 2 do
				M_engine_pixel.rect(nil, g, "#2a3a4a", 2, j, 4, 1)
				M_engine_pixel.rect(nil, g, "#2a3a4a", 9, j, 4, 1)
			end
			M_engine_pixel.rect(nil, g, "#c8d0d8", 5, 14, 1, 3)
			M_engine_pixel.rect(nil, g, "#c8d0d8", 9, 14, 1, 3)
		end, length = 6}),
			cabinet = JS.arr({[0] = 12, 20, 80, "metal", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 12, 20)
			M_engine_pixel.rect(nil, g, "#6a7072", 1, 1, 10, 18)
			M_engine_pixel.rect(nil, g, "#8a9092", 1, 1, 10, 1)
			for j = 1, 18, 6 do
				M_engine_pixel.rect(nil, g, M.K, 1, j + 5, 10, 1)
				M_engine_pixel.rect(nil, g, "#c8ccd0", 4, j + 2, 4, 1)
			end
		end, length = 6}),
			bookshelf = JS.arr({[0] = 26, 30, 70, "wood", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 26, 30)
			M_engine_pixel.rect(nil, g, "#6e4426", 1, 1, 24, 28)
			local cols = JS.arr({[0] = "#a83a2a", "#3a6aa8", "#3a8a4a", "#c8a03a", "#7a3a8a", "#d8d0c0", length = 6})
			for j = 2, 27, 9 do
				M_engine_pixel.rect(nil, g, "#4a2f19", 1, j + 7, 24, 1)
				for i = 2, 23, 2 do
					if (M.hash(nil, i, j) or 0/0) < 0.85 then
						M_engine_pixel.rect(nil, g, cols[JS.int((M.hash(nil, j, i) or 0/0) * 6)], i, j + 1 + JS.int((M.hash(nil, i, i + j) or 0/0) * 2), 2, 6 - JS.int((M.hash(nil, i, i + j) or 0/0) * 2))
					end
				end
			end
		end, length = 6}),
			monitor = JS.arr({[0] = 12, 9, 10, "glass", false, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 12, 8)
			M_engine_pixel.rect(nil, g, "#2a3438", 1, 1, 10, 6)
			M_engine_pixel.rect(nil, g, "#2a6a8a", 2, 2, 8, 4)
			M_engine_pixel.rect(nil, g, "#8ae0f8", 2, 2, 3, 1)
			M_engine_pixel.rect(nil, g, M.K, 5, 7, 2, 2)
			M_engine_pixel.rect(nil, g, M.K, 3, 8, 6, 1)
		end, length = 6}),
			pallet = JS.arr({[0] = 22, 4, 30, "wood", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 22, 4)
			M_engine_pixel.rect(nil, g, "#a87a4a", 1, 0, 20, 1)
			M_engine_pixel.rect(nil, g, "#7a5232", 1, 1, 20, 1)
			for _, x in JS.nextItem, JS.arr({[0] = 1, 10, 19, length = 3}), -1 do
				M_engine_pixel.rect(nil, g, "#93613a", x, 2, 2, 2)
			end
		end, length = 6}),
			sandbags = JS.arr({[0] = 24, 10, 220, "cloth", true, function(_, g)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0, 4, length = 2}), JS.arr({[0] = 8, 4, length = 2}), JS.arr({[0] = 16, 4, length = 2}), JS.arr({[0] = 4, 0, length = 2}), (JS.arr({[0] = 12, 0, length = 2})), length = 5}), -1 do
				local x, y = _v[0], _v[1]
				M_engine_pixel.rect(nil, g, M.K, x, y, 8, 6)
				M_engine_pixel.rect(nil, g, "#a8946a", (x or 0/0) + 1, (y or 0/0) + 1, 6, 4)
				M_engine_pixel.rect(nil, g, "#c8b48a", (x or 0/0) + 1, (y or 0/0) + 1, 6, 1)
				M_engine_pixel.rect(nil, g, "#6a5a40", (x or 0/0) + 3, (y or 0/0) + 4, 2, 1)
			end
		end, length = 6}),
			ac = JS.arr({[0] = 22, 16, 140, "metal", true, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 0, 22, 16)
			M_engine_pixel.rect(nil, g, "#8a9094", 1, 1, 20, 14)
			M_engine_pixel.rect(nil, g, "#a8b0b4", 1, 1, 20, 1)
			M_engine_pixel.rect(nil, g, M.K, 3, 3, 10, 10)
			M_engine_pixel.rect(nil, g, "#3a4044", 4, 4, 8, 8)
			for i = 0, 3 do
				M_engine_pixel.rect(nil, g, "#6a7074", 5 + i * 2, 5, 1, 6)
			end
			for j = 4, 12, 2 do
				M_engine_pixel.rect(nil, g, "#5a6064", 15, j, 5, 1)
			end
		end, length = 6}),
			cooler = JS.arr({[0] = 9, 22, 20, "plastic", false, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 1, 0, 7, 9)
			M_engine_pixel.rect(nil, g, "#6cc0e8", 2, 1, 5, 7)
			M_engine_pixel.rect(nil, g, "#a8e6fb", 2, 1, 2, 5)
			M_engine_pixel.rect(nil, g, M.K, 0, 9, 9, 13)
			M_engine_pixel.rect(nil, g, "#e8ecf0", 1, 10, 7, 11)
			M_engine_pixel.rect(nil, g, "#3a6ac8", 3, 12, 1, 2)
			M_engine_pixel.rect(nil, g, "#c83a3a", 5, 12, 1, 2)
		end, length = 6}),
			pipes = JS.arr({[0] = 30, 8, 300, "metal", true, function(_, g)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0, 4, length = 2}), JS.arr({[0] = 10, 4, length = 2}), JS.arr({[0] = 20, 4, length = 2}), JS.arr({[0] = 5, 0, length = 2}), (JS.arr({[0] = 15, 0, length = 2})), length = 5}), -1 do
				local x, y = _v[0], _v[1]
				M_engine_pixel.rect(nil, g, M.K, x, y, 10, 4)
				M_engine_pixel.rect(nil, g, "#6a7276", (x or 0/0) + 1, (y or 0/0) + 1, 8, 2)
				M_engine_pixel.rect(nil, g, "#9aa2a6", (x or 0/0) + 1, (y or 0/0) + 1, 8, 1)
				M_engine_pixel.rect(nil, g, "#2a2e30", x, (y or 0/0) + 1, 1, 2)
			end
		end, length = 6}),
			toolbox = JS.arr({[0] = 12, 7, 30, "red", false, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 2, 12, 5)
			M_engine_pixel.rect(nil, g, "#c83a2a", 1, 3, 10, 3)
			M_engine_pixel.rect(nil, g, "#e85a4a", 1, 3, 10, 1)
			M_engine_pixel.rect(nil, g, M.K, 4, 0, 4, 3)
			M_engine_pixel.rect(nil, g, "#8a8a8a", 5, 1, 2, 1)
		end, length = 6}),
		}, {"crate", "wcrate", "barrel", "table", "desk", "chair", "locker", "cabinet", "bookshelf", "monitor", "pallet", "sandbags", "ac", "cooler", "pipes", "toolbox"})
	M.PROP_KINDS = G.Object:keys(M.KINDS)
	M.ART = {}
end
return hoist, run
end
