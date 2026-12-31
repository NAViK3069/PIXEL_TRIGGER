-- arena/level.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/level.js"]
local M_engine_pixel = R["engine/pixel.js"]
local function hoist()
	M.Level = JS.class("Level")
	M.Level.ctor = function(self, map)
		self.map = map
		self.name = map.name
		self.w = map.w
		self.h = JS.get(map, "h", "get_h")
		do
			local _t1 = M.THEMES[map.theme]
			self.theme = (if _t1 ~= nil then _t1 else M.THEMES.lab)
		end
		self.themeKey = map.theme
		self.openBottom = not not (map.openBottom and map.openBottom ~= 0 and map.openBottom ~= "")
		self.ambient = self.theme.ambient
		self.grid = G.Uint8Array.new((self.w or 0/0) * (self.h or 0/0))
		self.walls = (if self.theme.back == "sky" then G.Uint8Array.new((self.w or 0/0) * (self.h or 0/0)) else nil)
		self.lamps = JS.arr({length = 0})
		self.deco = JS.arr({length = 0})
		self.props = JS.arr({length = 0})
		self.spawns = JS.arr({length = 0})
		self.racks = JS.arr({length = 0})
		self.dummies = JS.arr({length = 0})
		self.signs = JS.arr({length = 0})
		self.wardrobe = JS.arr({length = 0})
		self.pads = JS.arr({length = 0})
		self.flags = JS.arr({length = 0})
		map:build(self)
		self:padTop((if map.pad ~= nil then map.pad else 4))
		self:render()
	end

	-- Headroom: rows added above the map once it's built - solid roof indoors,
	-- open sky outdoors - so the camera can show the top floor below the
	-- fighters' cards along the top of the screen. Everything moves down with it.
	M.Level.prototype.padTop = function(self, pad)
		if (pad or 0/0) <= 0 then
			return
		end
		local w, h
		do
			w = self.w
			h = JS.get(self, "h", "get_h")
		end
		local grid = G.Uint8Array.new((w or 0/0) * (JS.add(h, pad) or 0/0))
		local roof = (if self.theme.back == "sky" then 0 else 1)
		grid:fill(roof, 0, (w or 0/0) * (pad or 0/0))
		grid:set(self.grid, (w or 0/0) * (pad or 0/0))
		self.grid = grid
		if self.walls then
			local walls = G.Uint8Array.new((w or 0/0) * (JS.add(h, pad) or 0/0))
			walls:set(self.walls, (w or 0/0) * (pad or 0/0))
			self.walls = walls
		end
		self.h = JS.add(h, pad)
		self.pad = pad
		for _, l in JS.nextItem, self.lamps, -1 do
			l.cy = JS.add(l.cy, pad)
		end
		for _, d in JS.nextItem, self.deco, -1 do
			if d.y ~= nil then
				d.y = JS.add(d.y, pad)
			end
		end
		for _, s in JS.nextItem, self.signs, -1 do
			s.y = JS.add(s.y, pad)
		end
		for _, d in JS.nextItem, self.dummies, -1 do
			d.y = JS.add(d.y, pad)
		end
		for _, d in JS.nextItem, self.wardrobe, -1 do
			d.y = JS.add(d.y, pad)
		end
		for _, p in JS.nextItem, self.props, -1 do
			p.y = (p.y or 0/0) + (pad or 0/0) * 16
		end
		for _, s in JS.nextItem, self.spawns, -1 do
			s.y = (s.y or 0/0) + (pad or 0/0) * 16
		end
		for _, p in JS.nextItem, self.pads, -1 do
			p.cy = JS.add(p.cy, pad)
		end
		for _, f in JS.nextItem, self.flags, -1 do
			f.y = (f.y or 0/0) + (pad or 0/0) * 16
		end
	end

	M.Level.prototype.get = function(self, x, y)
		if (x or 0/0) < 0 or (x or 0/0) >= (self.w or 0/0) then
			return 1
		end
		if (y or 0/0) < 0 then
			return 0
		end
		if (y or 0/0) >= (self.h or 0/0) then
			return (if self.openBottom then 0 else 1)
		end
		return self.grid[(y or 0/0) * (self.w or 0/0) + (x or 0/0)]
	end

	M.Level.prototype.set = function(self, x, y, v)
		if (x or 0/0) >= 0 and (y or 0/0) >= 0 and (x or 0/0) < (self.w or 0/0) and (y or 0/0) < (self.h or 0/0) then
			do
				local _t1 = (y or 0/0) * (self.w or 0/0) + (x or 0/0)
				self.grid[_t1] = v
			end
		end
	end

	M.Level.prototype.fill = function(self, x0, y0, x1, y1, v)
		for y = (y0 or 0/0), (y1 or 0/0) do
			for x = (x0 or 0/0), (x1 or 0/0) do
				self:set(x, y, v)
			end
		end
	end

	M.Level.prototype.solidAt = function(self, px, py)
		local v = self:get(math.floor((px or 0/0) / 16), math.floor((py or 0/0) / 16))
		return v == 1 or v == 5 and math.fmod(math.fmod((py or 0/0), 16) + 16, 16) < 6
	end

	-- ---- for the map builders ----
	M.Level.prototype.row = function(self, y, x0, x1, v)
		if v == nil then
			v = 1
		end
		self:fill(x0, y, x1, y, v)
	end

	M.Level.prototype.shell = function(self)
		self:fill(0, 0, (self.w or 0/0) - 1, 0, 1)
		self:fill(0, (self.h or 0/0) - 1, (self.w or 0/0) - 1, (self.h or 0/0) - 1, 1)
		self:fill(0, 0, 0, (self.h or 0/0) - 1, 1)
		self:fill((self.w or 0/0) - 1, 0, (self.w or 0/0) - 1, (self.h or 0/0) - 1, 1)
	end

	M.Level.prototype.ladder = function(self, x, y0, y1) self:fill(x, y0, x, y1, 3) end

	M.Level.prototype.lamp = function(self, cx, cy, pole)
		if pole == nil then
			pole = false
		end
		self.lamps:push({cx = cx, cy = cy, pole = pole})
	end

	M.Level.prototype.wall = function(self, x0, y0, x1, y1)
		if not self.walls then
			return
		end
		do
			for y = (y0 or 0/0), (y1 or 0/0) do
				do
					for x = (x0 or 0/0), (x1 or 0/0) do
						if (x or 0/0) >= 0 and (y or 0/0) >= 0 and (x or 0/0) < (self.w or 0/0) and (y or 0/0) < (self.h or 0/0) then
							do
								local _t1 = (y or 0/0) * (self.w or 0/0) + (x or 0/0)
								self.walls[_t1] = 1
							end
						end
					end
				end
			end
		end
	end

	M.Level.prototype.isWall = function(self, cx, cy)
		return not self.walls or (cx or 0/0) >= 0 and (cy or 0/0) >= 0 and (cx or 0/0) < (self.w or 0/0) and (cy or 0/0) < (self.h or 0/0) and self.walls[(cy or 0/0) * (self.w or 0/0) + (cx or 0/0)] == 1
	end

	-- a prop standing on the floor whose top is row `floor`, at cell column cx (+ dx px)
	M.Level.prototype.prop = function(self, kind, cx, floor, dx, lift)
		if dx == nil then
			dx = 0
		end
		if lift == nil then
			lift = 0
		end
		self.props:push({kind = kind, x = ((cx or 0/0) + 0.5 or 0/0) * 16 + (dx or 0/0), y = (floor or 0/0) * 16 - (lift or 0/0)})
	end

	M.Level.prototype.spawn = function(self, cx, floor) self.spawns:push({x = ((cx or 0/0) + 0.5 or 0/0) * 16, y = (floor or 0/0) * 16}) end

	M.Level.prototype.pad = function(self, cx, floor) self.pads:push({cx = cx, cy = (floor or 0/0) - 1}) end

	M.Level.prototype.flag = function(self, team, cx, floor) self.flags:push({team = team, x = ((cx or 0/0) + 0.5 or 0/0) * 16, y = (floor or 0/0) * 16}) end

	-- is someone with their feet at (px, py) standing on a jump pad?
	M.Level.prototype.padAt = function(self, px, py)
		local cx = math.floor((px or 0/0) / 16)
		local cy = math.floor(((py or 0/0) - 1) / 16)
		return self.pads:some(function(_, p) return p.cx == cx and p.cy == cy end)
	end

	-- ---------- art ----------
	M.Level.prototype.render = function(self)
		local PW = (self.w or 0/0) * 16
		local PH = (self.h or 0/0) * 16
		local back, bg
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, PW, PH)
			back = _t1[0]
			bg = _t1[1]
		end
		bg.fillStyle = "#05080a"
		bg:fillRect(0, 0, PW, PH)
		if self.theme.back == "sky" then
			self:drawSky(bg, PW, PH)
		end
		for cy = 0, (self.h or 0/0) - 1e-9 do
			for cx = 0, (self.w or 0/0) - 1e-9 do
				if self:isWall(cx, cy) then
					self:drawBack(bg, cx, cy)
				end
			end
		end
		for _, d in JS.nextItem, self.deco, -1 do
			self:drawDeco(bg, d)
		end
		for _, s in JS.nextItem, self.signs, -1 do
			self:drawSign(bg, s)
		end
		for cy = 0, (self.h or 0/0) - 1e-9 do
			for cx = 0, (self.w or 0/0) - 1e-9 do
				if self:get(cx, cy) == 3 then
					self:drawLadder(bg, cx, cy)
				end
			end
		end
		self.back = back
		local front = back
		local ft = bg
		for cy = 0, (self.h or 0/0) - 1e-9 do
			for cx = 0, (self.w or 0/0) - 1e-9 do
				local v = self:get(cx, cy)
				if v == 1 then
					self:drawSolid(ft, cx, cy)
				elseif v == 2 then
					self:drawPlat(ft, cx, cy)
				elseif v == 5 then
					-- the top of a solid block, with an underside
					ft:save()
					ft:beginPath()
					ft:rect(cx * 16, cy * 16, 16, 6)
					ft:clip()
					self:drawSolid(ft, cx, cy)
					ft:restore()
					M_engine_pixel.rect(nil, ft, self.theme.solid[4], cx * 16, cy * 16 + 6 - 3, 16, 1)
					M_engine_pixel.rect(nil, ft, "#141c1b", cx * 16, cy * 16 + 6 - 2, 16, 2)
				end
			end
		end
		for _, p in JS.nextItem, self.pads, -1 do
			self:drawPad(ft, p.cx, p.cy)
		end
		self.front = front
	end

	-- a jump pad: a steel plate on the floor, its lit chevrons pointing up
	M.Level.prototype.drawPad = function(self, g, cx, cy)
		local x = (cx or 0/0) * 16
		local y = (cy or 0/0) * 16 + 16
		M_engine_pixel.rect(nil, g, "#0e1413", x, y - 5, 16, 5)
		M_engine_pixel.rect(nil, g, "#4a5a5c", x + 1, y - 4, 14, 4)
		M_engine_pixel.rect(nil, g, "#7ef0e0", x + 2, y - 4, 12, 1)
		for _, dy in JS.nextItem, JS.arr({[0] = 7, 10, length = 2}), -1 do
			for i = 0, 3 do
				M_engine_pixel.rect(nil, g, "#7ef0e0", x + 7 - i, y - (dy or 0/0) - 3 + i, 1, 1)
				M_engine_pixel.rect(nil, g, "#7ef0e0", x + 8 + i, y - (dy or 0/0) - 3 + i, 1, 1)
			end
		end
	end

	-- Outdoors: the sky (a gradient, stars or clouds, the moon or the sun) and a city skyline far off.
	M.Level.prototype.drawSky = function(self, g, PW, PH)
		local th = self.theme
		local a, b, c
		do
			local _t1 = JS.iterable(th.sky)
			a = _t1[0]
			b = _t1[1]
			c = _t1[2]
		end
		local gr = g:createLinearGradient(0, 0, 0, PH)
		gr:addColorStop(0, a)
		gr:addColorStop(0.6, b)
		gr:addColorStop(1, c)
		g.fillStyle = gr
		g:fillRect(0, 0, PW, PH)
		if th.night and th.night ~= 0 and th.night ~= "" then
			for i = 0, 159 do
				M_engine_pixel.rect(nil, g, (if (M.hash(nil, i, 7) or 0/0) < 0.15 then "#ffffff" else "#9aa4c8"), JS.int((M.hash(nil, i, 1) or 0/0) * (PW or 0/0)), JS.int((M.hash(nil, i, 2) or 0/0) * (PH or 0/0) * 0.6), 1, 1)
			end
			-- the moon
			g.fillStyle = "rgba(255, 250, 220, 0.12)"
			g:beginPath()
			g:arc((PW or 0/0) * 0.78, 70, 34, 0, 6.283185307179586)
			g:fill()
			M_engine_pixel.rect(nil, g, "#f2eed8", (PW or 0/0) * 0.78 - 12, 58, 24, 24)
			M_engine_pixel.rect(nil, g, "#f2eed8", (PW or 0/0) * 0.78 - 14, 62, 28, 16)
			M_engine_pixel.rect(nil, g, "#d8d2b8", (PW or 0/0) * 0.78 - 4, 64, 5, 4)
		else
			-- a low sun and long clouds
			g.fillStyle = "rgba(255, 230, 160, 0.25)"
			g:beginPath()
			g:arc((PW or 0/0) * 0.25, (PH or 0/0) * 0.62, 60, 0, 6.283185307179586)
			g:fill()
			M_engine_pixel.rect(nil, g, "#ffe8a0", (PW or 0/0) * 0.25 - 18, (PH or 0/0) * 0.62 - 18, 36, 36)
			for i = 0, 11 do
				local x = JS.int((M.hash(nil, i, 11) or 0/0) * (PW or 0/0))
				local y = 20 + JS.int((M.hash(nil, i, 12) or 0/0) * (PH or 0/0) * 0.4)
				local w = 40 + JS.int((M.hash(nil, i, 13) or 0/0) * 120)
				M_engine_pixel.rect(nil, g, "rgba(255, 225, 200, 0.35)", x, y, w, 4)
				M_engine_pixel.rect(nil, g, "rgba(255, 240, 220, 0.25)", x + 10, y - 3, w * 0.6, 3)
			end
		end
		-- a skyline, two layers deep
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0, (if th.night and th.night ~= 0 and th.night ~= "" then "#141a32" else "#6a5a72"), ((if th.night and th.night ~= 0 and th.night ~= "" then "#e8c860" else nil)), length = 3}), (JS.arr({[0] = 1, (if th.night and th.night ~= 0 and th.night ~= "" then "#0a0e1e" else "#4a3e52"), ((if th.night and th.night ~= 0 and th.night ~= "" then "#ffd870" else "#2a2234")), length = 3})), length = 2}), -1 do
			local layer, col, win = _v[0], _v[1], _v[2]
			local x = -10
			while x < (PW or 0/0) do
				local w = 24 + JS.int((M.hash(nil, x, layer, 3) or 0/0) * 50)
				local h = (if layer and layer ~= 0 and layer ~= "" then 90 else 140) + JS.int((M.hash(nil, x, layer, 4) or 0/0) * (if layer and layer ~= 0 and layer ~= "" then 120 else 160))
				M_engine_pixel.rect(nil, g, col, x, (PH or 0/0) - h, w, h)
				if (M.hash(nil, x, layer, 5) or 0/0) < 0.3 then
					M_engine_pixel.rect(nil, g, col, x + w / 2 - 1, (PH or 0/0) - h - 14, 2, 14)
				end
				if win and win ~= 0 and win ~= "" then
					for wy = (PH or 0/0) - h + 6, (PH or 0/0) - 4 - 1e-9, 7 do
						for wx = x + 3, x + w - 3 - 1e-9, 5 do
							if (M.hash(nil, wx, wy, layer) or 0/0) < (if th.night and th.night ~= 0 and th.night ~= "" then 0.22 else 0.5) then
								M_engine_pixel.rect(nil, g, win, wx, wy, 2, 3)
							end
						end
					end
				end
				x = x + (w + JS.int((M.hash(nil, x, layer, 6) or 0/0) * 8))
			end
		end
		-- (by the sea: the water, up to the quay)
		if th.sea and th.sea ~= 0 and th.sea ~= "" then
			M_engine_pixel.rect(nil, g, th.sea, 0, (PH or 0/0) - 48, PW, 48)
			for i = 0, 119 do
				M_engine_pixel.rect(nil, g, "rgba(160, 200, 230, 0.22)", JS.int((M.hash(nil, i, 21) or 0/0) * (PW or 0/0)), (PH or 0/0) - 48 + JS.int((M.hash(nil, i, 22) or 0/0) * 16 * 3), 6 + JS.int((M.hash(nil, i, 23) or 0/0) * 20), 1)
			end
		end
	end

	M.Level.prototype.drawBack = function(self, g, cx, cy)
		local x = (cx or 0/0) * 16
		local y = (cy or 0/0) * 16
		local kind = self.theme.back
		if kind == "lab" then
			-- big lab wall panels: 2x2 tiles each, seams, rivets, the odd grime streak
			local light = math.fmod(JS.sar((cx or 0/0), 1) + JS.sar((cy or 0/0), 1), 2)
			local range = self.themeKey == "range"
			M_engine_pixel.rect(nil, g, (if range then (if light and light ~= 0 and light == light then "#253238" else "#222e34") else (if light and light ~= 0 and light == light then "#1b2a28" else "#192624")), x, y, 16, 16)
			if math.fmod((cx or 0/0), 2) == 0 then
				M_engine_pixel.rect(nil, g, "#121c1a", x, y, 1, 16)
			end
			if math.fmod((cy or 0/0), 2) == 0 then
				M_engine_pixel.rect(nil, g, "#121c1a", x, y, 16, 1)
			end
			if math.fmod((cx or 0/0), 2) == 0 and math.fmod((cy or 0/0), 2) == 0 then
				M_engine_pixel.rect(nil, g, "#2a3c38", x + 2, y + 2, 1, 1)
				M_engine_pixel.rect(nil, g, "#2a3c38", x + 13, y + 2, 1, 1)
			end
			if (M.hash(nil, cx, cy, 3) or 0/0) < 0.06 then
				M_engine_pixel.rect(nil, g, "rgba(10, 16, 14, 0.5)", x + 4, y, 3, 16)
			end
		elseif kind == "tin" then
			-- corrugated metal walls: ribs every few pixels, rust streaks, a steel frame every 4 tiles
			M_engine_pixel.rect(nil, g, "#2e2c28", x, y, 16, 16)
			for i = 0, 15, 4 do
				M_engine_pixel.rect(nil, g, "#3a3732", x + i, y, 2, 16)
				M_engine_pixel.rect(nil, g, "#24221f", x + i + 3, y, 1, 16)
			end
			if (M.hash(nil, cx, cy, 5) or 0/0) < 0.12 then
				M_engine_pixel.rect(nil, g, "rgba(110, 60, 30, 0.35)", x + 5, y, 2, 16)
			end
			if math.fmod((cx or 0/0), 4) == 0 then
				M_engine_pixel.rect(nil, g, "#1a1916", x, y, 3, 16)
				M_engine_pixel.rect(nil, g, "#44403a", x + 1, y, 1, 16)
			end
			if math.fmod((cy or 0/0), 6) == 0 then
				M_engine_pixel.rect(nil, g, "#1a1916", x, y, 16, 2)
			end
		elseif kind == "office" then
			-- painted plaster, a skirting board at the floor, a ceiling strip under each floor
			M_engine_pixel.rect(nil, g, (if JS.truthy(math.fmod(JS.sar((cx or 0/0), 2), 2)) then "#5e5a5a" else "#625e5c"), x, y, 16, 16)
			if (M.hash(nil, cx, cy, 9) or 0/0) < 0.08 then
				M_engine_pixel.rect(nil, g, "rgba(40, 36, 36, 0.25)", x + 6, y + 3, 2, 2)
			end
			if self:get(cx, (cy or 0/0) + 1) == 1 then
				M_engine_pixel.rect(nil, g, "#3a3434", x, y + 12, 16, 4)
				M_engine_pixel.rect(nil, g, "#7a706a", x, y + 12, 16, 1)
			end
			if self:get(cx, (cy or 0/0) - 1) == 1 then
				M_engine_pixel.rect(nil, g, "#c8c4bc", x, y, 16, 3)
				M_engine_pixel.rect(nil, g, "#8a8680", x, y + 3, 16, 1)
			end
		elseif kind == "tile" then
			-- a station's wall: small tiles, a coloured band along it
			M_engine_pixel.rect(nil, g, (if JS.truthy(math.fmod((JS.add(cx, cy) or 0/0), 2)) then "#465054" else "#434c50"), x, y, 16, 16)
			M_engine_pixel.rect(nil, g, "#343c40", x, y, 16, 1)
			M_engine_pixel.rect(nil, g, "#343c40", x, y, 1, 16)
			if math.fmod((cy or 0/0), 8) == 3 then
				M_engine_pixel.rect(nil, g, "#b8863a", x, y + 5, 16, 6)
			end
		elseif kind == "rock" then
			-- bare rock, dug out
			M_engine_pixel.rect(nil, g, "#241d17", x, y, 16, 16)
			for i = 0, 2 do
				M_engine_pixel.rect(nil, g, (if (M.hash(nil, cx, cy, i) or 0/0) < 0.5 then "#2e251d" else "#1a1510"), x + JS.int((M.hash(nil, cx, cy, i + 3) or 0/0) * 12), y + JS.int((M.hash(nil, cx, cy, i + 6) or 0/0) * 14), 2 + JS.int((M.hash(nil, cx, cy, i + 9) or 0/0) * 5), 2)
			end
		else
			-- outdoors, a building's wall behind: brick, the odd dark window
			M_engine_pixel.rect(nil, g, (if self.theme.brick ~= nil then self.theme.brick else (if self.themeKey == "site" then "#4a3e38" else "#3a2a28")), x, y, 16, 16)
			for j = 0, 15, 4 do
				M_engine_pixel.rect(nil, g, "rgba(0, 0, 0, 0.25)", x, y + j, 16, 1)
				M_engine_pixel.rect(nil, g, "rgba(0, 0, 0, 0.25)", x + (if JS.truthy(math.fmod((j / 4 + (cy or 0/0) or 0/0), 2)) then 7 else 0), y + j, 1, 4)
			end
			if math.fmod((cx or 0/0), 3) == 1 and math.fmod((cy or 0/0), 3) == 1 then
				M_engine_pixel.rect(nil, g, "#14181e", x + 3, y + 3, 10, 10)
				M_engine_pixel.rect(nil, g, (if self.theme.night and self.theme.night ~= 0 and self.theme.night ~= "" and (M.hash(nil, cx, cy) or 0/0) < 0.4 then "#d8b860" else "#2a3442"), x + 4, y + 4, 8, 8)
				M_engine_pixel.rect(nil, g, "#14181e", x + 7, y + 4, 1, 8)
			end
		end
		-- a hazard band along the bottom of the wall, indoors
		if kind ~= "sky" and kind ~= "office" and kind ~= "tile" and kind ~= "rock" and self:get(cx, (cy or 0/0) + 1) == 1 and self:get(cx, cy) ~= 1 then
			M_engine_pixel.rect(nil, g, "#14201e", x, y + 12, 16, 4)
			for i = 0, 15, 4 do
				M_engine_pixel.rect(nil, g, (if JS.truthy(math.fmod((i / 4 + (cx or 0/0) or 0/0), 2)) then "#c9a83a" else "#1b1f1c"), x + i, y + 13, 4, 2)
			end
		end
	end

	M.Level.prototype.drawSolid = function(self, g, cx, cy)
		local x = (cx or 0/0) * 16
		local y = (cy or 0/0) * 16
		local open = function(_, ox, oy)
				local v = self:get(JS.add(cx, ox), JS.add(cy, oy))
				return v ~= 1 and v ~= 5
			end
		local body, low, top, topHi, topLo
		do
			local _t1 = JS.iterable(self.theme.solid)
			body = _t1[0]
			low = _t1[1]
			top = _t1[2]
			topHi = _t1[3]
			topLo = _t1[4]
		end
		-- outdoors the ground is dirt, buildings are brick under a concrete parapet
		local ground = (if self.theme.ground and self.theme.ground ~= 0 and self.theme.ground ~= "" and self.theme.ground == self.theme.ground then (cy or 0/0) >= (self.h or 0/0) - 2 else self.theme.ground)
		if ground then
			do
				local _t2 = self.theme.ground
				body = _t2[0]
				low = _t2[1]
				top = _t2[2]
				topHi = _t2[3]
				topLo = _t2[4]
			end
		end
		M_engine_pixel.rect(nil, g, body, x, y, 16, 16)
		M_engine_pixel.rect(nil, g, low, x, y + 8, 16, 8)
		if self.themeKey == "roof" and not open(nil, 0, -1) then
			-- a building's face: brick with lit windows
			for j = 0, 15, 4 do
				M_engine_pixel.rect(nil, g, "rgba(0, 0, 0, 0.22)", x, y + j, 16, 1)
				M_engine_pixel.rect(nil, g, "rgba(0, 0, 0, 0.22)", x + (if JS.truthy(math.fmod((j / 4 + (cy or 0/0) or 0/0), 2)) then 7 else 0), y + j, 1, 4)
			end
			if math.fmod((cx or 0/0), 2) == 0 and math.fmod((cy or 0/0), 2) == 0 then
				M_engine_pixel.rect(nil, g, "#141418", x + 3, y + 3, 9, 10)
				M_engine_pixel.rect(nil, g, (if (M.hash(nil, cx, cy, 2) or 0/0) < 0.45 then "#e8c870" else "#2a3040"), x + 4, y + 4, 7, 8)
			end
		elseif self.themeKey == "site" and not ground then
			-- red steel girders: an I-beam's flanges and web, rivets
			M_engine_pixel.rect(nil, g, "#5a1e16", x, y + 4, 16, 8)
			M_engine_pixel.rect(nil, g, body, x, y + 6, 16, 4)
			for i = 2, 15, 6 do
				M_engine_pixel.rect(nil, g, "#e8a088", x + i, y + 1, 1, 1)
			end
		elseif ground then
			for i = 0, 3 do
				M_engine_pixel.rect(nil, g, (if (M.hash(nil, cx, cy, i) or 0/0) < 0.5 then low else topLo), x + JS.int((M.hash(nil, cx, cy, i + 4) or 0/0) * 14), y + 4 + JS.int((M.hash(nil, cx, cy, i + 8) or 0/0) * 10), 2, 1)
			end
		elseif math.fmod((JS.add(cx, cy) or 0/0), 3) == 0 then
			M_engine_pixel.rect(nil, g, topLo, x + 3, y + 4, 2, 2)
		end
		if open(nil, 0, -1) then
			M_engine_pixel.rect(nil, g, top, x, y, 16, 3)
			M_engine_pixel.rect(nil, g, topHi, x, y, 16, 1)
			M_engine_pixel.rect(nil, g, topLo, x, y + 3, 16, 1)
			if math.fmod((cx or 0/0), 4) == 0 then
				M_engine_pixel.rect(nil, g, topLo, x, y, 1, 3)
			end
			if self.themeKey == "office" then
				M_engine_pixel.rect(nil, g, "#6a5a50", x, y, 16, 3)
				M_engine_pixel.rect(nil, g, "#8a7a6a", x, y, 16, 1)
			end
		end
		if open(nil, 0, 1) then
			M_engine_pixel.rect(nil, g, "#141c1b", x, y + 14, 16, 2)
			M_engine_pixel.rect(nil, g, topLo, x, y + 13, 16, 1)
		end
		if open(nil, -1, 0) then
			M_engine_pixel.rect(nil, g, topLo, x, y, 2, 16)
			M_engine_pixel.rect(nil, g, "#141c1b", x, y, 1, 16)
		end
		if open(nil, 1, 0) then
			M_engine_pixel.rect(nil, g, "#1a2321", x + 14, y, 2, 16)
			M_engine_pixel.rect(nil, g, "#0e1413", x + 15, y, 1, 16)
		end
	end

	M.Level.prototype.drawPlat = function(self, g, cx, cy)
		local x = (cx or 0/0) * 16
		local y = (cy or 0/0) * 16
		local edge, edgeLo, mesh
		do
			local _t1 = JS.iterable(self.theme.plat)
			edge = _t1[0]
			edgeLo = _t1[1]
			mesh = _t1[2]
		end
		if self.themeKey == "site" then
			-- scaffold boards: planks with their ends and a scaffold tube under them
			M_engine_pixel.rect(nil, g, "#0e1413", x, y, 16, 1)
			M_engine_pixel.rect(nil, g, edge, x, y + 1, 16, 3)
			M_engine_pixel.rect(nil, g, "#d8a86a", x, y + 1, 16, 1)
			M_engine_pixel.rect(nil, g, edgeLo, x, y + 4, 16, 1)
			if math.fmod((cx or 0/0), 2) == 0 then
				M_engine_pixel.rect(nil, g, edgeLo, x, y + 1, 1, 3)
			end
			M_engine_pixel.rect(nil, g, "#8a9096", x, y + 6, 16, 1)
			if math.fmod((cx or 0/0), 3) == 0 then
				M_engine_pixel.rect(nil, g, "#8a9096", x + 7, y + 6, 1, 8)
			end
			return
		end
		-- a steel grating catwalk: coloured edge, see-through mesh, struts underneath
		M_engine_pixel.rect(nil, g, "#0e1413", x, y, 16, 1)
		M_engine_pixel.rect(nil, g, edge, x, y + 1, 16, 2)
		M_engine_pixel.rect(nil, g, edgeLo, x, y + 3, 16, 1)
		for i = 0, 15, 3 do
			M_engine_pixel.rect(nil, g, mesh, x + i, y + 4, 2, 2)
		end
		M_engine_pixel.rect(nil, g, "#2b3632", x, y + 6, 16, 1)
		if math.fmod((cx or 0/0), 3) == 0 then
			M_engine_pixel.rect(nil, g, "#3b4a44", x + 7, y + 6, 2, 5)
			M_engine_pixel.rect(nil, g, "#2b3632", x + 5, y + 10, 6, 1)
		end
	end

	M.Level.prototype.drawLadder = function(self, g, cx, cy)
		local x = (cx or 0/0) * 16
		local y = (cy or 0/0) * 16
		M_engine_pixel.rect(nil, g, "#0e1413", x + 2, y, 3, 16)
		M_engine_pixel.rect(nil, g, "#0e1413", x + 11, y, 3, 16)
		M_engine_pixel.rect(nil, g, "#8a9690", x + 3, y, 1, 16)
		M_engine_pixel.rect(nil, g, "#8a9690", x + 12, y, 1, 16)
		for i = 2, 15, 5 do
			M_engine_pixel.rect(nil, g, "#0e1413", x + 3, y + i - 1, 10, 3)
			M_engine_pixel.rect(nil, g, "#b8c4bc", x + 4, y + i, 8, 1)
		end
	end

	M.Level.prototype.drawSign = function(self, g, s)
		-- a stencilled tip on the wall (training)
		local x = (s.x or 0/0) * 16
		local y = (s.y or 0/0) * 16
		local w = (JS.len(s.text) or 0/0) * 4 + 6
		M_engine_pixel.rect(nil, g, "#0b100f", x - 1, y - 1, w + 2, 11)
		M_engine_pixel.rect(nil, g, "#2a3a3e", x, y, w, 9)
		M_engine_pixel.rect(nil, g, "#c9a83a", x, y, w, 1)
		M.drawStencil(nil, g, s.text, x + 3, y + 2, "#e8e2d0")
	end

	M.Level.prototype.drawDeco = function(self, g, d)
		local x = (d.x or 0/0) * 16
		local y = (d.y or 0/0) * 16
		local K = "#0b100f"
		do
			local _t1 = d.kind
			if _t1 == "monitors" then
				for i = 0, 2 do
					M_engine_pixel.rect(nil, g, K, x + i * 15, y, 14, 11)
					M_engine_pixel.rect(nil, g, "#1d2f2e", x + i * 15 + 1, y + 1, 12, 9)
					M_engine_pixel.rect(nil, g, "#0a2a28", x + i * 15 + 2, y + 2, 10, 6)
				end
				M_engine_pixel.rect(nil, g, K, x - 2, y + 12, 48, 4)
				M_engine_pixel.rect(nil, g, "#2f403c", x - 1, y + 13, 46, 2)
			elseif _t1 == "server" then
				M_engine_pixel.rect(nil, g, K, x, y, 28, 88)
				M_engine_pixel.rect(nil, g, "#16201f", x + 1, y + 1, 26, 86)
				for j = 4, 83, 6 do
					M_engine_pixel.rect(nil, g, "#22302e", x + 3, y + j, 22, 4)
					M_engine_pixel.rect(nil, g, (if (M.hash(nil, d.x, j) or 0/0) < 0.5 then "#3df07a" else "#1a4a2a"), x + 21, y + j + 1, 2, 1)
				end
			elseif _t1 == "tank" then
				M_engine_pixel.rect(nil, g, K, x, y, 26, 72)
				M_engine_pixel.rect(nil, g, "#3a4a46", x + 1, y + 1, 24, 6)
				M_engine_pixel.rect(nil, g, "#3a4a46", x + 1, y + 65, 24, 6)
				M_engine_pixel.rect(nil, g, "#0f3a2c", x + 2, y + 7, 22, 58)
				M_engine_pixel.rect(nil, g, "#145a40", x + 3, y + 10, 20, 54)
				M_engine_pixel.rect(nil, g, "#1e7a54", x + 3, y + 10, 3, 54)
				for i = 0, 6 do
					M_engine_pixel.rect(nil, g, "#6ef0a8", x + 6 + JS.int((M.hash(nil, i, d.x) or 0/0) * 14), y + 14 + i * 7, 1, 1)
				end
				M_engine_pixel.rect(nil, g, "#0c2a1e", x + 9, y + 26, 8, 10)
				M_engine_pixel.rect(nil, g, "#0c2a1e", x + 10, y + 21, 6, 6)
				M_engine_pixel.rect(nil, g, "#0c2a1e", x + 8, y + 36, 3, 12)
				M_engine_pixel.rect(nil, g, "#0c2a1e", x + 15, y + 36, 3, 12)
				M_engine_pixel.rect(nil, g, "#9be8c0", x + 11, y + 23, 1, 1)
				M_engine_pixel.rect(nil, g, "#9be8c0", x + 14, y + 23, 1, 1)
			elseif _t1 == "reactor" then
				M_engine_pixel.rect(nil, g, K, x, y, 96, 70)
				M_engine_pixel.rect(nil, g, "#1d2a28", x + 1, y + 1, 94, 68)
				for i = 0, 3 do
					M_engine_pixel.rect(nil, g, "#0f1615", x + 6 + i * 22, y + 8, 18, 50)
					M_engine_pixel.rect(nil, g, "#123a3a", x + 8 + i * 22, y + 12, 14, 42)
					M_engine_pixel.rect(nil, g, "#3a4c48", x + 6 + i * 22, y + 30, 18, 2)
				end
				M_engine_pixel.rect(nil, g, "#c9a83a", x + 4, y + 62, 88, 2)
			elseif _t1 == "sign" then
				local w = (JS.len(d.text) or 0/0) * 4 + 8
				M_engine_pixel.rect(nil, g, K, x, y, w, 11)
				M_engine_pixel.rect(nil, g, "#c9a83a", x + 1, y + 1, w - 2, 9)
				M.drawStencil(nil, g, d.text, x + 4, y + 3, "#1b1f1c")
			elseif _t1 == "vent" then
				M_engine_pixel.rect(nil, g, K, x, y, 22, 14)
				M_engine_pixel.rect(nil, g, "#2f403c", x + 1, y + 1, 20, 12)
				for j = 3, 11, 3 do
					M_engine_pixel.rect(nil, g, "#141c1b", x + 3, y + j, 16, 1)
				end
			elseif _t1 == "window" then
				M_engine_pixel.rect(nil, g, K, x, y, 46, 30)
				M_engine_pixel.rect(nil, g, "#3a4c46", x + 1, y + 1, 44, 28)
				M_engine_pixel.rect(nil, g, "#081412", x + 3, y + 3, 40, 24)
				M_engine_pixel.rect(nil, g, "#0e2420", x + 3, y + 18, 40, 9)
				M_engine_pixel.rect(nil, g, "#1d4a3e", x + 6, y + 5, 2, 10)
				M_engine_pixel.rect(nil, g, "#3a4c46", x + 22, y + 3, 2, 24)
			elseif _t1 == "citywindow" then
				-- an office window onto the city at night
				local w = ((if d.w ~= nil then d.w else 3) or 0/0) * 16
				local h
				do
					local _t2 = JS.get(d, "h", "get_h")
					h = ((if _t2 ~= nil then _t2 else 2) or 0/0) * 16
				end
				M_engine_pixel.rect(nil, g, K, x, y, w, h)
				M_engine_pixel.rect(nil, g, "#9a9490", x + 1, y + 1, w - 2, h - 2)
				M_engine_pixel.rect(nil, g, "#0e1428", x + 3, y + 3, w - 6, h - 6)
				for i = 0, 5 do
					local bx = x + 4 + JS.int((M.hash(nil, i, d.x) or 0/0) * (w - 16))
					local bh = 6 + JS.int((M.hash(nil, i, d.y) or 0/0) * (h - 12))
					M_engine_pixel.rect(nil, g, "#1a2036", bx, y + h - 3 - bh, 8, bh)
					for wy = y + h - bh, y + h - 4 - 1e-9, 3 do
						if (M.hash(nil, bx, wy) or 0/0) < 0.4 then
							M_engine_pixel.rect(nil, g, "#e8c860", bx + 2, wy, 1, 1)
						end
					end
				end
				for i = 1, ((if d.w ~= nil then d.w else 3) or 0/0) - 1e-9 do
					M_engine_pixel.rect(nil, g, "#9a9490", x + i * 16, y + 1, 2, h - 2)
				end
			elseif _t1 == "door" then
				M_engine_pixel.rect(nil, g, K, x, y, 22, 32)
				M_engine_pixel.rect(nil, g, "#2f403c", x + 1, y + 1, 20, 31)
				M_engine_pixel.rect(nil, g, "#1d2a28", x + 3, y + 4, 7, 26)
				M_engine_pixel.rect(nil, g, "#1d2a28", x + 12, y + 4, 7, 26)
				M_engine_pixel.rect(nil, g, "#c23a2e", x + 9, y + 1, 4, 2)
			elseif _t1 == "rollup" then
				-- a warehouse roll-up door
				M_engine_pixel.rect(nil, g, K, x, y, 48, 48)
				M_engine_pixel.rect(nil, g, "#5a5650", x + 1, y + 1, 46, 47)
				for j = 3, 46, 4 do
					M_engine_pixel.rect(nil, g, "#3a3732", x + 1, y + j, 46, 1)
				end
				M_engine_pixel.rect(nil, g, "#c9a83a", x + 1, y + 44, 46, 3)
			elseif _t1 == "shelves" then
				-- tall steel shelving loaded with boxes
				local w = ((if d.w ~= nil then d.w else 4) or 0/0) * 16
				local h
				do
					local _t2 = JS.get(d, "h", "get_h")
					h = ((if _t2 ~= nil then _t2 else 5) or 0/0) * 16
				end
				M_engine_pixel.rect(nil, g, "#1a1d1c", x, y, 2, h)
				M_engine_pixel.rect(nil, g, "#1a1d1c", x + w - 2, y, 2, h)
				for j = 10, h - 1e-9, 22 do
					M_engine_pixel.rect(nil, g, "#c86a2a", x, y + j, w, 2)
					for i = 3, w - 6 - 1e-9, 9 do
						if (M.hash(nil, i, j, d.x) or 0/0) < 0.75 then
							local bw = 6 + JS.int((M.hash(nil, i, j) or 0/0) * 4)
							local bh = 8 + JS.int((M.hash(nil, j, i) or 0/0) * 8)
							M_engine_pixel.rect(nil, g, "#3a2a18", x + i, y + j - bh, bw, bh)
							M_engine_pixel.rect(nil, g, "#9a7448", x + i + 1, y + j - bh + 1, bw - 2, bh - 1)
							M_engine_pixel.rect(nil, g, "#c8a070", x + i + 1, y + j - bh + 1, bw - 2, 1)
						end
					end
				end
			elseif _t1 == "forklift" then
				M_engine_pixel.rect(nil, g, K, x, y, 34, 28)
				M_engine_pixel.rect(nil, g, "#d8a83a", x + 1, y + 8, 22, 14)
				M_engine_pixel.rect(nil, g, "#1a1a1a", x + 4, y + 1, 2, 9)
				M_engine_pixel.rect(nil, g, "#1a1a1a", x + 16, y + 1, 2, 9)
				M_engine_pixel.rect(nil, g, "#1a1a1a", x + 4, y + 1, 14, 2)
				M_engine_pixel.rect(nil, g, "#2a2a2a", x + 24, y, 3, 28)
				M_engine_pixel.rect(nil, g, "#5a5a5a", x + 27, y + 22, 7, 2)
				M_engine_pixel.rect(nil, g, "#111111", x + 3, y + 20, 7, 7)
				M_engine_pixel.rect(nil, g, "#111111", x + 15, y + 20, 7, 7)
			elseif _t1 == "pipes" then
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 3, "#34463f", length = 2}), (JS.arr({[0] = 8, "#3d3226", length = 2})), length = 2}), -1 do
					local oy, col = _v[0], _v[1]
					M_engine_pixel.rect(nil, g, K, 16, ((d.y or 0/0) * 16 + (oy or 0/0) or 0/0) - 1, ((self.w or 0/0) - 2) * 16, 5)
					M_engine_pixel.rect(nil, g, col, 16, (d.y or 0/0) * 16 + (oy or 0/0), ((self.w or 0/0) - 2) * 16, 3)
					M_engine_pixel.rect(nil, g, "#55685f", 16, (d.y or 0/0) * 16 + (oy or 0/0), ((self.w or 0/0) - 2) * 16, 1)
					for i = 2, (self.w or 0/0) - 2 - 1e-9, 7 do
						M_engine_pixel.rect(nil, g, K, i * 16, ((d.y or 0/0) * 16 + (oy or 0/0) or 0/0) - 1, 3, 5)
					end
				end
			elseif _t1 == "whiteboard" then
				M_engine_pixel.rect(nil, g, K, x, y, 40, 24)
				M_engine_pixel.rect(nil, g, "#e8ece8", x + 1, y + 1, 38, 22)
				M_engine_pixel.rect(nil, g, "#3a6ac8", x + 4, y + 5, 18, 1)
				M_engine_pixel.rect(nil, g, "#c83a3a", x + 6, y + 10, 24, 1)
				M_engine_pixel.rect(nil, g, "#3a3a3a", x + 4, y + 15, 14, 1)
				M_engine_pixel.rect(nil, g, "#8a8680", x + 2, y + 23, 36, 2)
			elseif _t1 == "plantpot" then
				M_engine_pixel.rect(nil, g, K, x + 3, y + 18, 12, 14)
				M_engine_pixel.rect(nil, g, "#8a5a3a", x + 4, y + 19, 10, 12)
				for i = 0, 8 do
					M_engine_pixel.rect(nil, g, (if JS.truthy(math.fmod(i, 2)) then "#3a8a4a" else "#2a6a3a"), x + 2 + JS.int((M.hash(nil, i, d.x) or 0/0) * 12), y + JS.int((M.hash(nil, d.y, i) or 0/0) * 18), 3, 5)
				end
			elseif _t1 == "clock" then
				M_engine_pixel.rect(nil, g, K, x + 2, y + 2, 14, 14)
				M_engine_pixel.rect(nil, g, "#e8e4dc", x + 3, y + 3, 12, 12)
				M_engine_pixel.rect(nil, g, "#1a1a1a", x + 8, y + 5, 1, 4)
				M_engine_pixel.rect(nil, g, "#1a1a1a", x + 8, y + 9, 4, 1)
			elseif _t1 == "elevator" then
				M_engine_pixel.rect(nil, g, K, x, y, 48, 32)
				M_engine_pixel.rect(nil, g, "#8a8e94", x + 1, y + 1, 46, 31)
				M_engine_pixel.rect(nil, g, "#6a6e74", x + 4, y + 4, 19, 28)
				M_engine_pixel.rect(nil, g, "#6a6e74", x + 25, y + 4, 19, 28)
				M_engine_pixel.rect(nil, g, "#3df07a", x + 22, y - 6, 4, 3)
			elseif _t1 == "crane" then
				-- a tower crane's mast and jib against the sky, its hook hanging
				do
					local _t2 = JS.get(d, "h", "get_h")
					for j = 0, ((if _t2 ~= nil then _t2 else 18) or 0/0) * 16 - 1e-9, 8 do
						M_engine_pixel.rect(nil, g, "#c8a03a", x, y + j, 2, 8)
						M_engine_pixel.rect(nil, g, "#c8a03a", x + 10, y + j, 2, 8)
						M_engine_pixel.rect(nil, g, "#a8802a", x + (if JS.truthy(math.fmod(j, 16)) then 2 else 0), y + j + 3, 10, 1)
					end
				end
				M_engine_pixel.rect(nil, g, "#c8a03a", x - 120, y, 220, 3)
				M_engine_pixel.rect(nil, g, "#a8802a", x - 120, y + 6, 220, 2)
				for i = -120, 99, 10 do
					M_engine_pixel.rect(nil, g, "#a8802a", x + i, y + 2, 1, 5)
				end
				M_engine_pixel.rect(nil, g, "#3a3a3a", x + 70, y + 8, 1, 90)
				M_engine_pixel.rect(nil, g, "#2a2a2a", x + 66, y + 98, 9, 6)
				M_engine_pixel.rect(nil, g, "#5a5a5a", x - 40, y - 8, 30, 8)
			elseif _t1 == "watertower" then
				M_engine_pixel.rect(nil, g, "#2a201a", x + 4, y + 30, 3, 34)
				M_engine_pixel.rect(nil, g, "#2a201a", x + 37, y + 30, 3, 34)
				M_engine_pixel.rect(nil, g, "#2a201a", x + 20, y + 30, 3, 34)
				M_engine_pixel.rect(nil, g, K, x, y, 44, 32)
				M_engine_pixel.rect(nil, g, "#6a4a32", x + 1, y + 1, 42, 30)
				for i = 4, 43, 6 do
					M_engine_pixel.rect(nil, g, "#5a3e2a", x + i, y + 1, 1, 30)
				end
				M_engine_pixel.rect(nil, g, "#3a2a20", x + 1, y + 8, 42, 2)
				M_engine_pixel.rect(nil, g, "#3a2a20", x + 1, y + 22, 42, 2)
				M_engine_pixel.rect(nil, g, "#4a3424", x - 2, y - 6, 48, 6)
				M_engine_pixel.rect(nil, g, "#5a4434", x + 10, y - 12, 24, 6)
			elseif _t1 == "billboard" then
				M_engine_pixel.rect(nil, g, K, x, y, 112, 46)
				M_engine_pixel.rect(nil, g, "#d84a3a", x + 2, y + 2, 108, 42)
				M_engine_pixel.rect(nil, g, "#ffd25a", x + 8, y + 8, 60, 10)
				M_engine_pixel.rect(nil, g, "#fff3e0", x + 8, y + 22, 40, 6)
				M_engine_pixel.rect(nil, g, "#fff3e0", x + 8, y + 32, 52, 6)
				M_engine_pixel.rect(nil, g, "#1a1a1a", x + 80, y + 8, 22, 30)
				M_engine_pixel.rect(nil, g, "#e8c870", x + 84, y + 12, 14, 10)
				M_engine_pixel.rect(nil, g, "#2a2a2a", x + 20, y + 46, 3, 24)
				M_engine_pixel.rect(nil, g, "#2a2a2a", x + 88, y + 46, 3, 24)
			elseif _t1 == "antenna" then
				do
					local _t3 = g
					local _t4 = x + 7
					local _t5 = y
					local _t2 = JS.get(d, "h", "get_h")
					M_engine_pixel.rect(nil, _t3, "#2a2a2e", _t4, _t5, 2, ((if _t2 ~= nil then _t2 else 4) or 0/0) * 16)
				end
				do
					local _t2 = JS.get(d, "h", "get_h")
					for j = 4, ((if _t2 ~= nil then _t2 else 4) or 0/0) * 16 - 1e-9, 10 do
						M_engine_pixel.rect(nil, g, "#2a2a2e", x + 3, y + j, 10, 1)
					end
				end
				M_engine_pixel.rect(nil, g, "#ff3a3a", x + 7, y - 2, 2, 2)
			elseif _t1 == "cones" then
				M_engine_pixel.rect(nil, g, "#e86a2a", x + 2, y + 8, 6, 8)
				M_engine_pixel.rect(nil, g, "#fff0e0", x + 3, y + 11, 4, 2)
				M_engine_pixel.rect(nil, g, "#e86a2a", x + 4, y + 4, 2, 4)
			elseif _t1 == "rack" then
				-- the training armory's gun rack: a pegboard with brackets
				do
					local _t3 = g
					local _t4 = K
					local _t5 = x
					local _t6 = y
					local _t7 = ((if d.w ~= nil then d.w else 12) or 0/0) * 16
					local _t2 = JS.get(d, "h", "get_h")
					M_engine_pixel.rect(nil, _t3, _t4, _t5, _t6, _t7, ((if _t2 ~= nil then _t2 else 6) or 0/0) * 16)
				end
				do
					local _t3 = g
					local _t4 = x + 1
					local _t5 = y + 1
					local _t6 = ((if d.w ~= nil then d.w else 12) or 0/0) * 16 - 2
					local _t2 = JS.get(d, "h", "get_h")
					M_engine_pixel.rect(nil, _t3, "#3a3226", _t4, _t5, _t6, ((if _t2 ~= nil then _t2 else 6) or 0/0) * 16 - 2)
				end
				do
					local _t2 = JS.get(d, "h", "get_h")
					for j = 4, ((if _t2 ~= nil then _t2 else 6) or 0/0) * 16 - 1e-9, 6 do
						for i = 4, ((if d.w ~= nil then d.w else 12) or 0/0) * 16 - 1e-9, 6 do
							M_engine_pixel.rect(nil, g, "#2a2418", x + i, y + j, 1, 1)
						end
					end
				end
			elseif _t1 == "gunlocker" then
				-- training's gun locker: a steel cabinet, two glass doors, guns racked behind them
				local W = (d.w or 0/0) * 16
				local H = (JS.get(d, "h", "get_h") or 0/0) * 16
				local dw = (W - 6) / 2
				M_engine_pixel.rect(nil, g, K, x, y, W, H)
				M_engine_pixel.rect(nil, g, "#3a4446", x + 1, y + 1, W - 2, H - 2)
				M_engine_pixel.rect(nil, g, "#2a3234", x + 1, y + 1, W - 2, 8)
				M.drawStencil(nil, g, "ARMS", x + W / 2 - 8, y + 2, "#d2b048")
				for _, dx in JS.nextItem, JS.arr({[0] = 2, 4 + dw, length = 2}), -1 do
					local gx = x + (dx or 0/0)
					local gy = y + 11
					local gh = H - 17
					M_engine_pixel.rect(nil, g, "#55626a", gx, gy, dw, gh)
					M_engine_pixel.rect(nil, g, "#121a1c", (gx or 0/0) + 2, gy + 2, dw - 4, gh - 4)
					for r = 0, 3 do
						-- a gun's silhouette on its pegs: stock, receiver and grip, barrel
						local ry = gy + 6 + r * 10
						local len = 18 + JS.int((M.hash(nil, (d.x or 0/0) + (dx or 0/0), r) or 0/0) * 14)
						local sx = (gx or 0/0) + 5
						M_engine_pixel.rect(nil, g, "#2e3c3e", sx, ry, 6, 3)
						M_engine_pixel.rect(nil, g, "#34444a", (sx or 0/0) + 6, ry, 10, 3)
						M_engine_pixel.rect(nil, g, "#2e3c3e", (sx or 0/0) + 9, ry + 3, 2, 3)
						M_engine_pixel.rect(nil, g, "#2e3c3e", (sx or 0/0) + 16, ry + 1, len - 16, 1)
						M_engine_pixel.rect(nil, g, "#55626a", (sx or 0/0) + 2, ry - 2, 1, 2)
						M_engine_pixel.rect(nil, g, "#55626a", ((sx or 0/0) + len or 0/0) - 6, ry - 2, 1, 2)
					end
					for i = 0, 8 do
						M_engine_pixel.rect(nil, g, "#2a3e42", ((gx or 0/0) + 6 or 0/0) + i, gy + 14 - i, 1, 1)
					end
					for i = 0, 5 do
						M_engine_pixel.rect(nil, g, "#2a3e42", ((gx or 0/0) + 10 or 0/0) + i, gy + 14 - i, 1, 1)
					end
				end
				M_engine_pixel.rect(nil, g, "#c8d0d4", x + W / 2 - 3, y + 26, 1, 8)
				M_engine_pixel.rect(nil, g, "#c8d0d4", x + W / 2 + 2, y + 26, 1, 8)
				M_engine_pixel.rect(nil, g, "#1c2224", x, y + H - 4, W, 4)
			elseif _t1 == "skillbay" then
				-- training's skill bay: a console with a screen (what's on it glows - see light.js)
				local W = (d.w or 0/0) * 16
				local H = (JS.get(d, "h", "get_h") or 0/0) * 16
				M_engine_pixel.rect(nil, g, K, x, y, W, H)
				M_engine_pixel.rect(nil, g, "#22303a", x + 1, y + 1, W - 2, H - 2)
				M_engine_pixel.rect(nil, g, "#2a6a80", x + 3, y + 3, W - 6, 2)
				for j = 12, H - 16 - 1e-9, 3 do
					M_engine_pixel.rect(nil, g, "#1a242c", x + 2, y + j, 3, 1)
					M_engine_pixel.rect(nil, g, "#1a242c", x + W - 5, y + j, 3, 1)
				end
				M_engine_pixel.rect(nil, g, "#3a5868", x + 7, y + 9, W - 14, 28)
				M_engine_pixel.rect(nil, g, "#071a22", x + 8, y + 10, W - 16, 26)
				M_engine_pixel.rect(nil, g, "#2e3e48", x + 4, y + 41, W - 8, 9)
				M_engine_pixel.rect(nil, g, "#46606e", x + 4, y + 41, W - 8, 1)
				for i = 0, 5 do
					M_engine_pixel.rect(nil, g, (if i == 2 then "#ffd25a" else "#4a6070"), x + 9 + i * 8, y + 44, 5, 3)
				end
				M_engine_pixel.rect(nil, g, "#141c22", x + 8, y + 50, W - 16, H - 54)
				M_engine_pixel.rect(nil, g, "#1c2224", x, y + H - 4, W, 4)
			elseif _t1 == "medcab" then
				-- training's med cabinet - a first-aid cupboard over a counter - and a drinks fridge beside it
				local W = (d.w or 0/0) * 16
				local H = (JS.get(d, "h", "get_h") or 0/0) * 16
				local fx = x + W - 32
				M_engine_pixel.rect(nil, g, K, x + 2, y + 4, 40, 30)
				M_engine_pixel.rect(nil, g, "#d8dcd8", x + 3, y + 5, 38, 28)
				M_engine_pixel.rect(nil, g, "#b4bab4", x + 22, y + 5, 1, 28)
				M_engine_pixel.rect(nil, g, "#d2302a", x + 19, y + 10, 7, 18)
				M_engine_pixel.rect(nil, g, "#d2302a", x + 13, y + 16, 19, 6)
				M_engine_pixel.rect(nil, g, "#9aa29c", x + 3, y + 31, 38, 2)
				M_engine_pixel.rect(nil, g, K, x, y + 40, 46, H - 40)
				M_engine_pixel.rect(nil, g, "#7a8480", x + 1, y + 41, 44, H - 42)
				M_engine_pixel.rect(nil, g, "#b8c0bc", x + 1, y + 41, 44, 2)
				for _, dy in JS.nextItem, JS.arr({[0] = 47, 55, length = 2}), -1 do
					M_engine_pixel.rect(nil, g, "#5e6864", x + 3, y + (dy or 0/0), 40, 1)
					M_engine_pixel.rect(nil, g, "#c8d0cc", x + 20, (y + (dy or 0/0) or 0/0) + 2, 6, 1)
				end
				-- the fridge: glass front, three shelves of cans (it glows - see light.js)
				M_engine_pixel.rect(nil, g, K, fx, y, 32, H)
				M_engine_pixel.rect(nil, g, "#c8ccd0", fx + 1, y + 1, 30, H - 2)
				M_engine_pixel.rect(nil, g, "#3ad0ff", fx + 3, y + 3, 26, 3)
				M_engine_pixel.rect(nil, g, "#10181c", fx + 3, y + 8, 26, H - 14)
				local CANS = JS.arr({[0] = "#2a9ad8", "#e8c040", "#d2302a", "#3ad06a", "#e8ece6", length = 5})
				for s = 0, 2 do
					local sy = y + 20 + s * 15
					M_engine_pixel.rect(nil, g, "#4a5a60", fx + 3, sy, 26, 1)
					for i = 0, 4 do
						M_engine_pixel.rect(nil, g, CANS[math.fmod(i + s * 2, 5)], fx + 4 + i * 5, sy - 7, 4, 7)
						M_engine_pixel.rect(nil, g, "#c8d0d4", fx + 4 + i * 5, sy - 7, 4, 1)
					end
				end
				M_engine_pixel.rect(nil, g, "#9aa29c", fx + 27, y + 24, 1, 14)
				M_engine_pixel.rect(nil, g, "#1c2224", x, y + H - 4, W, 4)
			elseif _t1 == "closet" then
				-- training's wardrobe: a tall wooden cupboard, one door ajar on a rail of clothes in every colour
				local W = (d.w or 0/0) * 16
				local H = (JS.get(d, "h", "get_h") or 0/0) * 16
				local dw = math.floor((W - 6) / 2)
				M_engine_pixel.rect(nil, g, K, x, y, W, H)
				M_engine_pixel.rect(nil, g, "#5a3e2a", x + 1, y + 1, W - 2, H - 2)
				M_engine_pixel.rect(nil, g, "#7a5638", x + 1, y + 1, W - 2, 5)
				M_engine_pixel.rect(nil, g, "#3a281c", x + 1, y + 6, W - 2, 1)
				local ix = x + 3
				local iy = y + 9
				local ih = H - 17
				M_engine_pixel.rect(nil, g, "#1a120c", ix, iy, dw, ih)
				M_engine_pixel.rect(nil, g, "#8a8e98", ix + 1, iy + 3, dw - 2, 1)
				local CLOTHES = JS.arr({[0] = "#d42a3a", "#3a6ae8", "#e8c040", "#3aa84a", "#eceef2", "#7a42c8", "#f07a2a", "#2ab8b0", length = 8})
				do
					local i = 0
					while ix + 2 + i * 3 < ix + dw - 2 do
						do
							local c = CLOTHES[math.fmod(i, CLOTHES.length)]
							local len = 14 + JS.int((M.hash(nil, i, d.x) or 0/0) * 10)
							M_engine_pixel.rect(nil, g, c, ix + 2 + i * 3, iy + 5, 2, len)
							M_engine_pixel.rect(nil, g, "#000000", ix + 4 + i * 3, iy + 5, 1, len)
						end
						i = i + 1
					end
				end
				local rx = ix + dw + 1
				M_engine_pixel.rect(nil, g, "#6e4c32", rx, iy, dw, ih)
				M_engine_pixel.rect(nil, g, "#3a281c", rx, iy, 1, ih)
				M_engine_pixel.rect(nil, g, "#9ab4c0", rx + 3, iy + 4, dw - 6, ih - 20)
				M_engine_pixel.rect(nil, g, "#c8dce4", rx + 4, iy + 6, 2, 8)
				M_engine_pixel.rect(nil, g, "#c8dce4", rx + 7, iy + 5, 1, 4)
				M_engine_pixel.rect(nil, g, "#d2b048", rx + 2, iy + ih / 2 + 4, 1, 4)
				M_engine_pixel.rect(nil, g, "#1c2224", x, y + H - 4, W, 4)
			elseif _t1 == "target" then
				-- a range target board
				M_engine_pixel.rect(nil, g, K, x, y, 20, 28)
				M_engine_pixel.rect(nil, g, "#e8e2d0", x + 1, y + 1, 18, 26)
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 8, "#c83a2a", length = 2}), JS.arr({[0] = 5, "#e8e2d0", length = 2}), (JS.arr({[0] = 3, "#c83a2a", length = 2})), length = 3}), -1 do
					local r, c = _v[0], _v[1]
					M_engine_pixel.rect(nil, g, c, x + 10 - (r or 0/0), y + 12 - (r or 0/0), (r or 0/0) * 2, (r or 0/0) * 2)
				end
			end
		end
	end

	M.drawStencil = function(self, g, text, x, y, color)
		g.fillStyle = color
		for _, ch in JS.of(JS.S.toUpperCase(G.String(nil, text))) do
			local bits = (if M.GLYPHS[ch] ~= nil then M.GLYPHS[ch] else M.GLYPHS[" "])
			for i = 0, 14 do
				if JS.S.charAt(bits, i) == "1" then
					g:fillRect((x or 0/0) + math.fmod(i, 3), (y or 0/0) + JS.int(i / 3), 1, 1)
				end
			end
			x = (x or 0/0) + 4
		end
	end
end
local function run()
	M.T = 16
	M.EMPTY = 0
	M.SOLID = 1
	M.PLAT = 2
	M.LADDER = 3
	M.ACID = 4
	M.LOW = 5
	M.LOW_H = 6
	M.HEADROOM = 4
	M.hash = function(_, x, y, s)
			if s == nil then
				s = 0
			end
			local h = JS.int(JS.imul((x or 0/0), 374761393) + JS.imul((y or 0/0), 668265263) + JS.imul((s or 0/0), 1442695041))
			h = JS.imul(JS.bxor(h, JS.shr(h, 13)), 1274126177)
			return JS.shr(JS.bxor(h, JS.shr(h, 16)), 0) / 4294967296
		end
	-- What each theme looks like: the back wall, the blocks' faces and walkable
	-- tops, the catwalks; the light (ambient: how bright it is away from lamps).
	M.THEMES = JS.ordered({
			lab = JS.ordered({boost = 1.35, ambient = "#7a8494", back = "lab", solid = JS.arr({[0] = "#2b3a37", "#253331", "#a9b8ae", "#d6e0d6", "#6e7f76", length = 5}), plat = JS.arr({[0] = "#d2b048", "#7a6526", "#55625b", length = 3})}, {"boost", "ambient", "back", "solid", "plat"}),
			range = JS.ordered({boost = 1.2, ambient = "#8a94a0", back = "lab", solid = JS.arr({[0] = "#2e3a3e", "#283336", "#b0bcc0", "#e0e8ea", "#74828a", length = 5}), plat = JS.arr({[0] = "#d2b048", "#7a6526", "#55625b", length = 3})}, {"boost", "ambient", "back", "solid", "plat"}),
			warehouse = JS.ordered({boost = 1.3, ambient = "#8a8478", back = "tin", solid = JS.arr({[0] = "#4a4640", "#3e3a35", "#8d8676", "#bdb4a0", "#6a645a", length = 5}), plat = JS.arr({[0] = "#c8a23a", "#6e5a22", "#5a5850", length = 3})}, {"boost", "ambient", "back", "solid", "plat"}),
			office = JS.ordered({boost = 1.1, ambient = "#9a968c", back = "office", solid = JS.arr({[0] = "#4e4a52", "#423e46", "#7a6a5e", "#a08c7a", "#5e5048", length = 5}), plat = JS.arr({[0] = "#9aa0a8", "#5a6068", "#6a7078", length = 3})}, {"boost", "ambient", "back", "solid", "plat"}),
			roof = JS.ordered({
			boost = 1.3,
			ambient = "#7c88a8",
			back = "sky",
			sky = JS.arr({[0] = "#0d1430", "#2a2350", "#5a3a62", length = 3}),
			night = true,
			solid = JS.arr({[0] = "#5a3a30", "#4a302a", "#7e7a72", "#a8a49a", "#5a5650", length = 5}),
			plat = JS.arr({[0] = "#7a8288", "#3a4046", "#4a5056", length = 3}),
		}, {"boost", "ambient", "back", "sky", "night", "solid", "plat"}),
			site = JS.ordered({
			ambient = "#c8b8a4",
			back = "sky",
			sky = JS.arr({[0] = "#3a5a8a", "#c87a5a", "#f2b070", length = 3}),
			night = false,
			solid = JS.arr({[0] = "#9a3a2a", "#7a2e22", "#b84a36", "#e06a4a", "#6a2a20", length = 5}),
			plat = JS.arr({[0] = "#b8864a", "#6a4a26", "#8a6a42", length = 3}),
			ground = JS.arr({[0] = "#6a5238", "#5a4430", "#8a6e4a", "#a8885a", "#4a3a28", length = 5}),
		}, {"ambient", "back", "sky", "night", "solid", "plat", "ground"}),
			metro = JS.ordered({boost = 1.15, ambient = "#8e9298", back = "tile", solid = JS.arr({[0] = "#3c4248", "#32383e", "#8c9298", "#c4c8cc", "#5c6268", length = 5}), plat = JS.arr({[0] = "#c8a23a", "#6e5a22", "#5a5850", length = 3})}, {"boost", "ambient", "back", "solid", "plat"}),
			mine = JS.ordered({boost = 1.4, ambient = "#6a6258", back = "rock", solid = JS.arr({[0] = "#3e342a", "#342b22", "#6e5e48", "#8e7c60", "#4e4234", length = 5}), plat = JS.arr({[0] = "#8a6a42", "#4a3620", "#5a4630", length = 3})}, {"boost", "ambient", "back", "solid", "plat"}),
			sand = JS.ordered({
			ambient = "#d0bc9c",
			back = "sky",
			sky = JS.arr({[0] = "#4a86b8", "#a8c8d0", "#f0d8a8", length = 3}),
			night = false,
			brick = "#6a553c",
			solid = JS.arr({[0] = "#a88a5e", "#927650", "#c8aa78", "#e4cc9c", "#7e6644", length = 5}),
			plat = JS.arr({[0] = "#8a6a42", "#4a3620", "#6a5030", length = 3}),
			ground = JS.arr({[0] = "#b89a68", "#a88a5a", "#d8bc84", "#ecd6a4", "#8e744c", length = 5}),
		}, {"ambient", "back", "sky", "night", "brick", "solid", "plat", "ground"}),
			harbor = JS.ordered({
			boost = 1.35,
			ambient = "#7c88a8",
			back = "sky",
			sky = JS.arr({[0] = "#0a1228", "#1a2648", "#34466a", length = 3}),
			night = true,
			sea = "#12304a",
			brick = "#2a3038",
			solid = JS.arr({[0] = "#2a3a4e", "#223040", "#6a7a88", "#94a4b0", "#4a5a68", length = 5}),
			plat = JS.arr({[0] = "#c8783a", "#6a3e20", "#4a4640", length = 3}),
		}, {"boost", "ambient", "back", "sky", "night", "sea", "brick", "solid", "plat"}),
		}, {"lab", "range", "warehouse", "office", "roof", "site", "metro", "mine", "sand", "harbor"})
	-- A tiny 3x5 stencil font for signs baked into the level art.
	M.GLYPHS = JS.ordered({
			A = "010101111101101",
			B = "110101110101110",
			C = "011100100100011",
			D = "110101101101110",
			E = "111100110100111",
			F = "111100110100100",
			G = "011100101101011",
			H = "101101111101101",
			I = "111010010010111",
			J = "001001001101010",
			K = "101101110101101",
			L = "100100100100111",
			M = "101111111101101",
			N = "110101101101101",
			O = "010101101101010",
			P = "110101110100100",
			Q = "010101101110011",
			R = "110101110101101",
			S = "011100010001110",
			T = "111010010010010",
			U = "101101101101111",
			V = "101101101101010",
			W = "101101111111101",
			X = "101101010101101",
			Y = "101101010010010",
			Z = "111001010100111",
			["0"] = "111101101101111",
			["1"] = "010110010010111",
			["2"] = "111001111100111",
			["3"] = "111001111001111",
			["4"] = "101101111001001",
			["5"] = "111100111001111",
			["6"] = "111100111101111",
			["7"] = "111001010010010",
			["8"] = "111101111101111",
			["9"] = "111101111001111",
			["-"] = "000000111000000",
			["+"] = "000010111010000",
			["/"] = "001001010100100",
			["!"] = "010010010000010",
			[" "] = "000000000000000",
			["."] = "000000000000010",
		}, {"A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "-", "+", "/", "!", " ", "."})
end
return hoist, run
end
