-- combat/gunbuild.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["combat/gunbuild.js"]
local function hoist()
	-- Procedural gun art. Builds the structure every gun uses (parts as palette
	-- rows, attachment points, slots, moving parts) from a short spec, so the
	-- whole catalog shares one look and every gun still has its own bolt, mag,
	-- trigger and charging handle that move.
	--
	-- Guns are drawn on a fine grid: 2 gun pixels to a world pixel (see RES in
	-- gunart.js), so there's room for real detail - shading top to bottom so
	-- parts read round or flat, ejection ports, rail teeth, vent holes, pins,
	-- grip stippling, mag ribs and baseplates, wood grain, buttpads, sights.
	-- Spec numbers (stock / receiver / handguard / barrel lengths, mag rows...)
	-- are still given in world pixels and doubled here.
	--
	-- Parts are painted in absolute gun pixels on a sketch and trimmed to their
	-- bounding box afterwards. Guns point right.
	--
	-- Long guns (rifles, SMGs, shotguns, snipers, LMGs):
	--   stock | receiver (grip, trigger, mag, port) | handguard | barrel
	-- Handguns: slide over a frame, mag in the grip; revolvers; machine pistols.
	M.Sketch = JS.class("Sketch")
	M.Sketch.ctor = function(self) self.m = G.Map.new() end

	M.Sketch.prototype.set = function(self, x, y, ch)
		if ch and ch ~= 0 and ch ~= "" and ch ~= "." and ch ~= " " then
			self.m:set(JS.str(x) .. "," .. JS.str(y), ch)
		end
		return self
	end

	M.Sketch.prototype.get = function(self, x, y)
		local _t1 = self.m:get(JS.str(x) .. "," .. JS.str(y))
		return (if _t1 ~= nil then _t1 else nil)
	end

	M.Sketch.prototype.clear = function(self, x, y)
		self.m:delete(JS.str(x) .. "," .. JS.str(y))
		return self
	end

	M.Sketch.prototype.rect = function(self, x, y, w, h, ch)
		for j = 0, (h or 0/0) - 1e-9 do
			for i = 0, (w or 0/0) - 1e-9 do
				self:set((x or 0/0) + i, (y or 0/0) + j, ch)
			end
		end
		return self
	end

	M.Sketch.prototype.hole = function(self, x, y, w, h)
		for j = 0, (h or 0/0) - 1e-9 do
			for i = 0, (w or 0/0) - 1e-9 do
				self:clear((x or 0/0) + i, (y or 0/0) + j)
			end
		end
		return self
	end

	-- a block lit from above: light top row, dark bottom rows
	M.Sketch.prototype.shade = function(self, x, y, w, h, _p5, dark)
		local lo, mid, hi = _p5[0], _p5[1], _p5[2]
		if dark == nil then
			dark = 1
		end
		self:rect(x, y, w, h, mid)
		self:rect(x, y, w, 1, hi)
		if (h or 0/0) > 2 then
			self:rect(x, (JS.add(y, h) or 0/0) - (dark or 0/0), w, dark, lo)
		end
		return self
	end

	M.Sketch.prototype.rows = function(self, x, y, rows)
		rows:forEach(function(_, r, j) return JS.concat(r):forEach(function(_, ch, i) return self:set((x or 0/0) + (i or 0/0), JS.add(y, j), ch) end) end)
		return self
	end

	-- recolour what's already painted in a box (only cells that are set)
	M.Sketch.prototype.tint = function(self, x, y, w, h, ch)
		for j = 0, (h or 0/0) - 1e-9 do
			for i = 0, (w or 0/0) - 1e-9 do
				if JS.truthy(self:get((x or 0/0) + i, (y or 0/0) + j)) then
					self:set((x or 0/0) + i, (y or 0/0) + j, ch)
				end
			end
		end
		return self
	end

	M.Sketch.prototype.get_empty = function(self) return self.m.size == 0 end

	-- Light from above: every cell with open air over it goes a shade lighter,
	-- with open air under it a shade darker - a rim of light and shadow round
	-- every part so it reads as a solid thing, not a flat cut-out.
	M.Sketch.prototype.bevel = function(self)
		local up = JS.arr({length = 0})
		local down = JS.arr({length = 0})
		do
			for k, ch in JS.mapPairs(self.m) do
				local x, y
				do
					local _t1 = JS.iterable(JS.S.split(k, ","):map(G.Number))
					x = _t1[0]
					y = _t1[1]
				end
				if not self.m:has(JS.str(x) .. "," .. JS.str((y or 0/0) - 1)) then
					up:push(JS.arr({[0] = k, ch, length = 2}))
				elseif not self.m:has(JS.str(x) .. "," .. JS.str((y or 0/0) + 1)) then
					down:push(JS.arr({[0] = k, ch, length = 2}))
				end
			end
		end
		for _, _v in JS.nextItem, up, -1 do
			local k, ch = _v[0], _v[1]
			self.m:set(k, (if M.LIGHTER[ch] ~= nil then M.LIGHTER[ch] else ch))
		end
		for _, _v in JS.nextItem, down, -1 do
			local k, ch = _v[0], _v[1]
			self.m:set(k, (if M.DARKER[ch] ~= nil then M.DARKER[ch] else ch))
		end
		return self
	end

	M.Sketch.prototype.part = function(self, bevel)
		if bevel == nil then
			bevel = true
		end
		if bevel then
			self:bevel()
		end
		local x0 = math.huge
		local y0 = math.huge
		local x1 = -(math.huge or 0/0)
		local y1 = -(math.huge or 0/0)
		do
			for _, k in JS.of(self.m:keys()) do
				local x, y
				do
					local _t1 = JS.iterable(JS.S.split(k, ","):map(G.Number))
					x = _t1[0]
					y = _t1[1]
				end
				x0 = math.min((x0 or 0/0), (x or 0/0))
				y0 = math.min((y0 or 0/0), (y or 0/0))
				x1 = math.max(x1, (x or 0/0))
				y1 = math.max(y1, (y or 0/0))
			end
		end
		local rows = JS.arr({length = 0})
		do
			for y = (y0 or 0/0), y1 do
				local s = ""
				do
					for x = (x0 or 0/0), x1 do
						do
							local _t1 = self.m:get(JS.str(x) .. "," .. JS.str(y))
							s = JS.str(s) .. JS.str((if _t1 ~= nil then _t1 else "."))
						end
					end
				end
				rows:push(s)
			end
		end
		return JS.ordered({x = x0, y = y0, rows = rows}, {"x", "y", "rows"})
	end

	-- The wood grain / stipple on a furniture fill: speckle some cells darker.
	M.texture = function(self, sk, x, y, w, h, furn, seed)
		local g = (if M.GRAIN[furn] ~= nil then M.GRAIN[furn] else "f")
		for j = 1, (h or 0/0) - 1 - 1e-9 do
			for i = 0, (w or 0/0) - 1e-9 do
				if not JS.truthy(sk:get((x or 0/0) + i, (y or 0/0) + j)) then
					continue
				end
				if (if furn == "wood" then (M.hash(nil, JS.sar(((x or 0/0) + i or 0/0), 2), (y or 0/0) + j, seed) or 0/0) < 0.22 and (M.hash(nil, (x or 0/0) + i, (y or 0/0) + j, (seed or 0/0) + 1) or 0/0) < 0.7 else (M.hash(nil, (x or 0/0) + i, (y or 0/0) + j, seed) or 0/0) < 0.12) then
					sk:set((x or 0/0) + i, (y or 0/0) + j, g)
				end
			end
		end
	end

	-- --- magazines (top-left at the magwell; n = world rows) ---
	M.paintMag = function(self, sk, type_, x, y, n, _p6)
		local m, e, b = _p6[0], _p6[1], _p6[2]
		local L = (n or 0/0) * 2
		local row = function(_, j, off, w)
				sk:set(JS.add(x, off), JS.add(y, j), M.dk(nil, m))
				sk:rect((JS.add(x, off) or 0/0) + 1, JS.add(y, j), (w or 0/0) - 2, 1, m)
				sk:set((JS.add(JS.add(x, off), w) or 0/0) - 1, JS.add(y, j), e)
			end
		do
			local _t1 = type_
			if _t1 == "stanag" or _t1 == "curve" then
				local bend = (if type_ == "curve" then 2.6 else 1.2)
				for j = 0, L - 1e-9 do
					local off = math.floor((j / L) ^ 2 * bend * 2)
					row(nil, j, off, 6)
					-- ribs pressed into the mag body
					if j > 1 and j < L - 2 and math.fmod(j, 5) == 3 then
						sk:rect(((x or 0/0) + off or 0/0) + 1, (y or 0/0) + j, 4, 1, M.dk(nil, m))
					end
				end
				local off = math.floor(bend * 2 * 0.9)
				sk:rect(((x or 0/0) + off or 0/0) - 1, (y or 0/0) + L, 7, 1, b):rect(((x or 0/0) + off or 0/0) - 1, ((y or 0/0) + L or 0/0) + 1, 7, 1, M.dk(nil, b))
				return
			elseif _t1 == "straight" or _t1 == "box" then
				local w = (if type_ == "box" then 8 else 6)
				for j = 0, L - 1e-9 do
					row(nil, j, 0, w)
				end
				for j = 3, L - 1 - 1e-9, 4 do
					sk:rect((x or 0/0) + 1, (y or 0/0) + j, w - 2, 1, M.dk(nil, m))
				end
				sk:rect(x, (y or 0/0) + L, w, 1, b):rect(x, ((y or 0/0) + L or 0/0) + 1, w, 1, M.dk(nil, b))
				return
			elseif _t1 == "pistol" then
				for j = 0, L - 1e-9 do
					row(nil, j, 0, 4)
				end
				sk:rect((x or 0/0) - 1, (y or 0/0) + L, 6, 2, b):rect((x or 0/0) - 1, ((y or 0/0) + L or 0/0) + 1, 6, 1, M.dk(nil, b))
				return
			elseif _t1 == "drum" or _t1 == "bigdrum" then
				-- a round drum, a little shine top left, the feed neck on top
				-- (the centre on a whole pixel: the drum's cells are set at cx + i, cy + j)
				local r = (if type_ == "drum" then 5 else 6.5)
				local cx = (x or 0/0) + (if type_ == "drum" then 5 else 6)
				local cy = ((y or 0/0) + math.ceil(r) or 0/0) + 2
				sk:rect((cx or 0/0) - 2, y, 4, 3, m)
				for j = -math.ceil(r), math.ceil(r) do
					for i = -math.ceil(r), math.ceil(r) do
						local d = JS.hypot(i + 0.5, j + 0.5)
						if d > r then
							continue
						end
						sk:set((cx or 0/0) + i, (cy or 0/0) + j, (if d > r - 1.2 then M.dk(nil, m) else (if i + j < -r * 0.6 then e else m)))
					end
				end
				sk:rect((cx or 0/0) - 1, (cy or 0/0) - 1, 2, 2, "c"):set(cx, cy, "l")
				return
			elseif _t1 == "beltbox" then
				sk:shade(x, y, 12, 9, JS.arr({[0] = M.dk(nil, m), m, e, length = 3}))
				sk:rect(x, (y or 0/0) + 9, 12, 1, b)
				sk:rect((x or 0/0) + 2, (y or 0/0) + 3, 8, 1, M.dk(nil, m)):rect((x or 0/0) + 2, (y or 0/0) + 6, 8, 1, M.dk(nil, m))
				sk:rect((x or 0/0) + 9, (y or 0/0) + 2, 2, 2, "c")
				return
			end
		end
	end

	-- --- stocks (x 0..S-1, from row top, H rows tall; all in gun px) ---
	M.paintStock = function(self, sk, type_, S, top, H, F, B, drop, furn)
		local fd, fm, fl, fh
		do
			fd = F[0]
			fm = F[1]
			fl = F[2]
			fh = F[3]
		end
		if type_ == "solid" or type_ == "wood" then
			-- butt taller than the wrist; optional drop at the back (AK); a rubber buttpad
			for x = 0, (S or 0/0) - 1e-9 do
				local back = 1 - x / (S or 0/0)
				local d = math.floor((drop or 0/0) * 2 * back + 0.5)
				local y0 = (top or 0/0) + d
				local y1 = (JS.add(top, H) or 0/0) - 1 + (if x < (S or 0/0) * 0.45 then 2 else 0) + d - (if x >= (S or 0/0) - 3 then 2 else 0)
				for y = (y0 or 0/0), y1 do
					sk:set(x, y, (if y == y0 then fh else (if y == (y0 or 0/0) + 1 then fl else (if (y or 0/0) >= y1 - 1 then fd else fm))))
				end
			end
			M.texture(nil, sk, 0, top, S, (H or 0/0) + 4, furn, 3)
			for y = (top or 0/0) - 1, ((JS.add(top, H) or 0/0) + 4 or 0/0) - 1e-9 do
				if JS.truthy(sk:get(0, y)) then
					sk:set(0, y, "k")
					sk:set(1, y, "k")
				end
			end
			-- sling swivel under the butt
			sk:set(math.floor((S or 0/0) * 0.35 + 0.5), ((JS.add(top, H) or 0/0) + 2 or 0/0) + math.floor((drop or 0/0) * 2 * 0.65 + 0.5), "c")
		elseif type_ == "skel" then
			-- skeleton stock: a frame round an empty middle, pad at the back
			sk:rect(0, top, S, 2, fm):rect(0, top, S, 1, fl)
			sk:rect(0, top, 3, (H or 0/0) + 1, fm):rect(0, top, 2, (H or 0/0) + 1, "k")
			sk:rect(0, (JS.add(top, H) or 0/0) - 1, 6, 2, fm)
			for j = 2, (H or 0/0) - 1e-9 do
				local xx = math.floor((S or 0/0) - 2 - (j - 2) * ((S or 0/0) - 6) / math.max(1, (H or 0/0) - 3) + 0.5)
				sk:rect(xx, (top or 0/0) + j, 2, 1, fd)
			end
		elseif type_ == "tube" then
			-- buffer tube with a collapsible stock on it
			sk:rect(4, (top or 0/0) + 2, (S or 0/0) - 4, 3, B[1]):rect(4, (top or 0/0) + 2, (S or 0/0) - 4, 1, B[3])
			-- the stock body: tall at the butt, sloping down to the tube
			for x = 0, 8 do
				local y0 = (top or 0/0) + math.max(0, math.floor((x - 3) * 0.5 + 0.5))
				local y1 = ((JS.add(top, H) or 0/0) + 1 or 0/0) - math.floor(x * 0.7 + 0.5)
				for y = (y0 or 0/0), y1 do
					sk:set(x, y, (if x < 2 then "k" else (if y == y0 then fl else (if (y or 0/0) >= y1 - 1 then fd else fm))))
				end
			end
			sk:rect(3, (top or 0/0) + 4, 4, 1, fd):rect(3, (top or 0/0) + 6, 3, 1, fd)
			sk:rect((S or 0/0) - 3, (top or 0/0) + 1, 2, 5, B[2])
		elseif type_ == "fold" then
			-- folding wire stock: two struts and a pad
			sk:rect(0, top, S, 2, fm):rect(0, top, S, 1, fl)
			sk:rect(0, (JS.add(top, H) or 0/0) - 3, S, 2, fm):rect(0, (JS.add(top, H) or 0/0) - 3, S, 1, fl)
			sk:rect(0, top, 2, (H or 0/0) - 1, "k")
			sk:rect((S or 0/0) - 2, top, 2, (H or 0/0) - 1, fd)
		elseif type_ == "thumb" then
			-- precision stock with a thumbhole and an adjustable butt
			sk:rect(0, top, S, (H or 0/0) + 2, fm)
			sk:rect(0, top, S, 1, fh):rect(0, (top or 0/0) + 1, S, 1, fl)
			sk:rect(0, (JS.add(top, H) or 0/0) + 1, S, 1, fd)
			sk:hole(5, (top or 0/0) + 3, 4, (H or 0/0) - 3)
			sk:rect(0, top, 2, (H or 0/0) + 6, "k"):rect(0, (JS.add(top, H) or 0/0) + 2, 6, 4, fm):rect(0, (JS.add(top, H) or 0/0) + 5, 6, 1, fd)
			M.texture(nil, sk, 0, top, S, (H or 0/0) + 6, furn, 5)
		elseif type_ == "bullpup" then
			sk:shade(0, top, S, (H or 0/0) + 2, JS.arr({[0] = fd, fm, fl, length = 3}), 2)
			sk:rect(0, top, S, 1, fh)
			sk:rect(0, top, 2, (H or 0/0) + 2, "k")
			sk:rect(4, (top or 0/0) + 3, math.max(0, (S or 0/0) - 8), 1, fd)
			M.texture(nil, sk, 0, top, S, (H or 0/0) + 2, furn, 7)
		elseif type_ == "pad" then
			sk:rect(0, (top or 0/0) + 2, S, 4, fm):rect(0, (top or 0/0) + 2, S, 1, fl):rect(0, (top or 0/0) + 2, 2, 4, "k")
		end
	end

	-- --- handguards (x hx..hx+G-1, rows top..top+H-1; gun px) ---
	M.paintHandguard = function(self, sk, type_, hx, G_, top, H, F, B, furn)
		local fd, fm, fl, fh
		do
			fd = F[0]
			fm = F[1]
			fl = F[2]
			fh = F[3]
		end
		if type_ == "rail" then
			-- quad rail: teeth on top and bottom, cooling slots down the side
			sk:rect(hx, top, G_, H, "g")
			for i = 0, (G_ or 0/0) - 1e-9 do
				sk:set((hx or 0/0) + i, top, (if math.fmod(i, 3) == 2 then "e" else "d"))
				sk:set((hx or 0/0) + i, (JS.add(top, H) or 0/0) - 1, (if math.fmod(i, 3) == 2 then "f" else "e"))
			end
			sk:rect(hx, (top or 0/0) + 1, G_, 1, "e")
			for i = 2, (G_ or 0/0) - 2 - 1e-9, 5 do
				sk:rect((hx or 0/0) + i, (top or 0/0) + 3, 3, math.max(1, (H or 0/0) - 5), "h")
			end
			sk:rect((JS.add(hx, G_) or 0/0) - 1, (top or 0/0) + 1, 1, (H or 0/0) - 2, "f")
		elseif type_ == "ak" then
			sk:rect(hx, top, (G_ or 0/0) - 2, 2, "e"):rect(hx, top, (G_ or 0/0) - 2, 1, "d")
			sk:rect(hx, (top or 0/0) + 2, (G_ or 0/0) - 4, 2, fl):rect(hx, (top or 0/0) + 2, (G_ or 0/0) - 4, 1, fh)
			sk:rect(hx, (top or 0/0) + 4, G_, (H or 0/0) - 4, fm):rect(hx, (JS.add(top, H) or 0/0) - 1, G_, 1, fd)
			for i = 4, (G_ or 0/0) - 2 - 1e-9, 5 do
				sk:set((hx or 0/0) + i, (JS.add(top, H) or 0/0) - 2, fd)
			end
			M.texture(nil, sk, hx, (top or 0/0) + 2, G_, (H or 0/0) - 2, furn, 9)
		elseif type_ == "wood" then
			sk:rect(hx, (top or 0/0) + 2, G_, (H or 0/0) - 2, fm):rect(hx, (top or 0/0) + 2, G_, 1, fh):rect(hx, (top or 0/0) + 3, G_, 1, fl):rect(hx, (JS.add(top, H) or 0/0) - 1, G_, 1, fd)
			M.texture(nil, sk, hx, (top or 0/0) + 2, G_, (H or 0/0) - 2, furn, 11)
		elseif type_ == "slim" then
			sk:rect(hx, (top or 0/0) + 2, G_, (H or 0/0) - 3, fm):rect(hx, (top or 0/0) + 2, G_, 1, fl):rect(hx, (JS.add(top, H) or 0/0) - 2, G_, 1, fd)
			for i = 3, (G_ or 0/0) - 2 - 1e-9, 4 do
				sk:set((hx or 0/0) + i, (top or 0/0) + 4, fd):set(((hx or 0/0) + i or 0/0) + 1, (top or 0/0) + 4, fd)
			end
		elseif type_ == "vent" then
			-- shotgun / M60: a vented top rib over a solid handguard
			sk:rect(hx, top, G_, 1, fl)
			for i = 0, (G_ or 0/0) - 1e-9 do
				if math.fmod(i, 3) ~= 1 then
					sk:set((hx or 0/0) + i, (top or 0/0) + 1, fm)
				end
			end
			sk:rect(hx, (top or 0/0) + 2, G_, (H or 0/0) - 3, fm):rect(hx, (top or 0/0) + 2, G_, 1, fl):rect(hx, (JS.add(top, H) or 0/0) - 1, G_, 1, fd)
		elseif type_ == "shroud" then
			-- perforated barrel jacket
			sk:rect(hx, top, G_, H, "e"):rect(hx, top, G_, 1, "d"):rect(hx, (JS.add(top, H) or 0/0) - 1, G_, 1, "f")
			for i = 1, (G_ or 0/0) - 2 - 1e-9, 4 do
				for j = 2, (H or 0/0) - 2 - 1e-9, 3 do
					sk:rect((hx or 0/0) + i, (top or 0/0) + j, 2, 2, "h")
				end
			end
		elseif type_ == "body" then
			-- the receiver just carries on (bullpups, boxy SMGs)
			sk:rect(hx, top, G_, H, B[2]):rect(hx, top, G_, 1, B[4]):rect(hx, (top or 0/0) + 1, G_, 1, B[3]):rect(hx, (JS.add(top, H) or 0/0) - 2, G_, 2, B[1])
			for i = 3, (G_ or 0/0) - 2 - 1e-9, 6 do
				sk:set((hx or 0/0) + i, (JS.add(top, H) or 0/0) - 3, B[1])
			end
		end
	end

	-- The bolt carrier seen through the ejection port (px, py, w x h): it fills
	-- the port and runs on behind it by its travel, so as it slides back the
	-- front of the port opens up dark (it's clipped to the port when drawn).
	-- A dark line near its front is the bolt face; a glint runs along the top.
	M.carrier = function(self, sk, px, py, w, h, travel)
		sk:rect((px or 0/0) - (travel or 0/0), py, JS.add(w, travel), h, "d"):rect((px or 0/0) - (travel or 0/0), py, JS.add(w, travel), 1, "c")
		sk:rect((JS.add(px, w) or 0/0) - 2, py, 1, h, "f")
		sk:set((px or 0/0) + 1, py, "l")
	end

	-- Long gun from a spec. See the catalog for what the fields mean.
	M.longGun = function(self, o)
		local furn = (if o.furn ~= nil then o.furn else "black")
		local F = M.FURN[furn]
		local B = M.BODY[(if o.body ~= nil then o.body else "black")]
		local b0, b1, b2, b3, b4
		do
			b0 = B[0]
			b1 = B[1]
			b2 = B[2]
			b3 = B[3]
			b4 = B[4]
		end
		local H = M.W2(nil, (if o.recH ~= nil then o.recH else 4))
		local top = 2
		local bot = top + (H or 0/0)
		local shotgun = not not (o.shotgun and o.shotgun ~= 0 and o.shotgun ~= "")
		local cy = (if shotgun then top + 1 else top + 2)
		local S = (if o.stock == "none" then 0 else M.W2(nil, (if o.stockLen ~= nil then o.stockLen else 6)))
		local R_ = M.W2(nil, (if o.rec ~= nil then o.rec else 9))
		local G_ = (if o.hg == "none" then 0 else M.W2(nil, (if o.hgLen ~= nil then o.hgLen else 8)))
		local rx = S
		local hx = (rx or 0/0) + (R_ or 0/0)
		local bx = (hx or 0/0) + (G_ or 0/0)
		local mx = (bx or 0/0) + (M.W2(nil, (if o.bar ~= nil then o.bar else 3)) or 0/0)
		local P_ = {}
		local sk = function(_, n)
				if P_[n] == nil then
					JS.set(P_, n, M.Sketch.new())
				end
				local _t1 = P_[n]
				return _t1
			end
		local portX = (if o.bullpup and o.bullpup ~= 0 and o.bullpup ~= "" then math.max(4, math.floor((S or 0/0) * 0.6 + 0.5)) else (rx or 0/0) + math.floor((R_ or 0/0) * 0.55 + 0.5))
		-- receiver: lit top edge, body, darker belly; pins and a magwell lip
		local rec = sk(nil, "receiver")
		rec:rect(rx, top, R_, H, b2)
		rec:rect(rx, top, R_, 1, b4):rect(rx, top + 1, R_, 1, b3)
		rec:rect(rx, (top + (H or 0/0) or 0/0) - 2, R_, 1, b1):rect(rx, (top + (H or 0/0) or 0/0) - 1, R_, 1, b0)
		rec:rect((rx or 0/0) + 2, top + 2, math.max(2, math.floor((R_ or 0/0) * 0.3 + 0.5)), 1, b3)
		if (R_ or 0/0) > 10 then
			rec:set((rx or 0/0) + 4, (top + (H or 0/0) or 0/0) - 4, b4):set(((rx or 0/0) + (R_ or 0/0) or 0/0) - 5, (top + (H or 0/0) or 0/0) - 4, b4)
			rec:rect((rx or 0/0) + 3, (top + (H or 0/0) or 0/0) - 3, math.min(6, (R_ or 0/0) - 6), 1, b1)
		end
		-- modern guns: a seam between the upper and lower receiver
		if not (o.classic and o.classic ~= 0 and o.classic ~= "") and not shotgun and o.grip ~= "wrist" and (H or 0/0) >= 8 then
			rec:rect((rx or 0/0) + 1, (top + (H or 0/0) or 0/0) - 3, (R_ or 0/0) - 2, 1, b0)
		end
		-- the ejection port (the bolt shows in it)
		local hasBolt = not (o.pump and o.pump ~= 0 and o.pump ~= "") and not (o.double and o.double ~= 0 and o.double ~= "")
		if hasBolt and not (o.lever and o.lever ~= 0 and o.lever ~= "") then
			rec:rect((portX or 0/0) - 3, cy, 7, 3, "h"):rect((portX or 0/0) - 3, cy + 3, 7, 1, b3)
		end
		-- a flat-top rail on modern rifles
		if o.topRail and o.topRail ~= 0 and o.topRail ~= "" then
			for i = 0, (R_ or 0/0) - 2 - 1e-9 do
				sk(nil, "rail"):set(((rx or 0/0) + 1 or 0/0) + i, top - 1, (if math.fmod(i, 3) == 2 then "f" else "e"))
			end
			sk(nil, "rail"):rect((rx or 0/0) + 1, top - 2, (R_ or 0/0) - 2, 1, "d")
		end
		-- barrel (runs through the handguard), double barrels, or a fat suppressor
		local thick = (if o.thick ~= nil then o.thick else 2)
		if o.supp and o.supp ~= 0 and o.supp ~= "" then
			local L = M.W2(nil, (if o.bar ~= nil then o.bar else 8))
			local s = sk(nil, "barrel"):rect(bx, cy - 2, L, 7, "g"):rect(bx, cy - 2, L, 1, "d"):rect(bx, cy - 1, L, 1, "e"):rect(bx, cy + 4, L, 1, "f")
			for i = 4, (L or 0/0) - 2 - 1e-9, 6 do
				s:rect((bx or 0/0) + i, cy - 1, 1, 5, "f")
			end
			s:rect(((bx or 0/0) + (L or 0/0) or 0/0) - 1, cy, 1, 3, "h")
			mx = (bx or 0/0) + (L or 0/0)
		elseif o.double and o.double ~= 0 and o.double ~= "" then
			-- two barrels side by side, a rib between
			local b = sk(nil, "barrel"):rect(hx, cy, (mx or 0/0) - (hx or 0/0), 7, "d")
			b:rect(hx, cy, (mx or 0/0) - (hx or 0/0), 1, "l"):rect(hx, cy + 1, (mx or 0/0) - (hx or 0/0), 1, "c"):rect(hx, cy + 3, (mx or 0/0) - (hx or 0/0), 1, "f")
			b:rect(hx, cy + 4, (mx or 0/0) - (hx or 0/0), 1, "c"):rect(hx, cy + 6, (mx or 0/0) - (hx or 0/0), 1, "e")
			b:rect((mx or 0/0) - 1, cy + 1, 1, 2, "h"):rect((mx or 0/0) - 1, cy + 4, 1, 2, "h")
		else
			local t = (if thick == 1 then 2 else (if thick == 2 then 3 else 5))
			local ty = (if (thick or 0/0) > 2 then cy - 1 else cy)
			local b = sk(nil, "barrel"):rect(hx, ty, (mx or 0/0) - (hx or 0/0), t, (if shotgun then "d" else "e"))
			b:rect(hx, ty, (mx or 0/0) - (hx or 0/0), 1, (if shotgun then "l" else "c"))
			if t > 2 then
				b:rect(hx, ty + t - 1, (mx or 0/0) - (hx or 0/0), 1, "f")
			end
			b:set((mx or 0/0) - 1, ty + math.floor(t / 2), "h")
			-- gas block / front sight base where the handguard ends (rifles)
			if not shotgun and (G_ or 0/0) > 0 and o.hg ~= "body" and (mx or 0/0) - (bx or 0/0) > 4 then
				sk(nil, "gas"):shade((bx or 0/0) + 1, ty - 1, 3, t + 2, JS.arr({[0] = "f", "e", "d", length = 3}))
			end
		end
		local barrelEnd = mx
		if not (o.brake and o.brake ~= 0 and o.brake ~= "") and not (o.supp and o.supp ~= 0 and o.supp ~= "") and not (o.double and o.double ~= 0 and o.double ~= "") and not shotgun and o.flash ~= false and (thick or 0/0) < 3 then
			sk(nil, "brake"):rect(mx, cy - 1, 5, 5, "g"):rect(mx, cy - 1, 5, 1, "d"):rect((mx or 0/0) + 1, cy, 1, 3, "h"):rect((mx or 0/0) + 3, cy, 1, 3, "h")
			mx = (mx or 0/0) + 5
		end
		if o.brake and o.brake ~= 0 and o.brake ~= "" then
			sk(nil, "brake"):shade(mx, cy - 2, 6, 7, JS.arr({[0] = "f", "e", "c", length = 3})):rect((mx or 0/0) + 1, cy - 1, 1, 5, "h"):rect((mx or 0/0) + 3, cy - 1, 1, 5, "h")
			mx = (mx or 0/0) + 6
		end
		-- handguard / tube mag / pump
		if (G_ or 0/0) > 0 then
			M.paintHandguard(nil, sk(nil, "handguard"), (if o.hg ~= nil then o.hg else "rail"), hx, G_, top + (if shotgun then 2 else 0), (H or 0/0) - (if shotgun then 2 else 0), F, B, furn)
		end
		if shotgun and not (o.double and o.double ~= 0 and o.double ~= "") and o.mag == "tube" then
			local L = math.max(8, (mx or 0/0) - (hx or 0/0) - 6)
			sk(nil, "tube"):rect(hx, cy + 4, L, 3, "e"):rect(hx, cy + 4, L, 1, "d"):rect(((hx or 0/0) + L or 0/0) - 2, cy + 4, 2, 3, "c")
		end
		if o.pump and o.pump ~= 0 and o.pump ~= "" then
			local n = M.W2(nil, (if o.pumpLen ~= nil then o.pumpLen else 6))
			local px = (hx or 0/0) + (M.W2(nil, (if o.pumpAt ~= nil then o.pumpAt else 1)) or 0/0)
			local p = sk(nil, "pump"):rect(px, cy + 3, n, 6, F[1]):rect(px, cy + 3, n, 1, F[3]):rect(px, cy + 4, n, 1, F[2]):rect(px, cy + 8, n, 1, F[0])
			for i = 1, (n or 0/0) - 1 - 1e-9, 2 do
				p:rect((px or 0/0) + i, cy + 5, 1, 3, F[0])
			end
		end
		-- stock
		if (S or 0/0) > 0 then
			M.paintStock(nil, sk(nil, "stock"), (if o.stock ~= nil then o.stock else "solid"), S, top, H, F, B, (if o.drop ~= nil then o.drop else 0), furn)
		end
		-- sights: front post on the handguard's end or out at the muzzle, rear sight, carry handle, bead
		local postX = (if o.postAtMuzzle and o.postAtMuzzle ~= 0 and o.postAtMuzzle ~= "" or G_ == 0 then (barrelEnd or 0/0) - 5 else (bx or 0/0) - 3)
		if o.post ~= false and not (o.carry and o.carry ~= 0 and o.carry ~= "") then
			sk(nil, "post"):rows(postX, top - 3, JS.arr({[0] = ".f.", ".f.", "fef", length = 3}))
		end
		if o.bead and o.bead ~= 0 and o.bead ~= "" then
			sk(nil, "post"):rect((barrelEnd or 0/0) - 3, cy - 1, 2, 1, "L")
		end
		if o.irons and o.irons ~= 0 and o.irons ~= "" then
			sk(nil, "sight"):rows((rx or 0/0) + 4, top - 3, JS.arr({[0] = "ff.ff", "fe.ef", "eeeee", length = 3}))
		end
		if o.carry and o.carry ~= 0 and o.carry ~= "" then
			local L = M.W2(nil, (if o.carryLen ~= nil then o.carryLen else ((if o.rec ~= nil then o.rec else 9) or 0/0) - 2))
			local c = sk(nil, "carry"):rect((rx or 0/0) + 2, top - 4, L, 2, b2):rect((rx or 0/0) + 2, top - 4, L, 1, b4)
			c:rect((rx or 0/0) + 2, top - 2, 2, 2, b2):rect((rx or 0/0) + (L or 0/0), top - 2, 2, 2, b2)
			c:rect((rx or 0/0) + 4, top - 2, 3, 1, "h")
			if o.post ~= false then
				sk(nil, "post"):rows((bx or 0/0) - 4, top - 4, JS.arr({[0] = ".f.", ".f.", ".f.", "fef", length = 4}))
			end
		end
		-- grip (stippled), trigger, guard
		local gx = (rx or 0/0) + (M.W2(nil, (if o.gripAt ~= nil then o.gripAt else 1)) or 0/0)
		local gf = (if o.gripFurn ~= nil then o.gripFurn else furn)
		local fd, fm, fl, fh
		do
			local _t1 = JS.iterable(M.FURN[gf])
			fd = _t1[0]
			fm = _t1[1]
			fl = _t1[2]
			fh = _t1[3]
		end
		if o.grip == "wrist" then
			-- classic guns: the stock's wrist runs down to the trigger
			sk(nil, "grip"):rows((gx or 0/0) - 2, bot, JS.arr({[0] = JS.add(JS.add(JS.add(JS.add(JS.add(fh, fl), fl), fm), fm), fm), JS.add(JS.add(JS.add(JS.add(JS.add(fd, fm), fm), fm), fm), fd), "." .. JS.str(fd) .. JS.str(fm) .. JS.str(fm) .. JS.str(fd) .. ".", ".." .. JS.str(fd) .. JS.str(fd) .. "..", length = 4}))
			M.texture(nil, sk(nil, "grip"), (gx or 0/0) - 2, bot, 6, 4, gf, 13)
		else
			local g = sk(nil, "grip")
			for j = 0, 7 do
				local off = math.floor(j * 0.5)
				g:set(((gx or 0/0) + off or 0/0) - 1, (bot or 0/0) + j, fl):rect((gx or 0/0) + off, (bot or 0/0) + j, 3, 1, fm):set(((gx or 0/0) + off or 0/0) + 3, (bot or 0/0) + j, fd)
				if j > 1 and j < 7 and math.fmod(j + off, 2) == 0 then
					g:set(((gx or 0/0) + off or 0/0) + 1, (bot or 0/0) + j, fd)
				end
			end
			g:rect((gx or 0/0) + 3, (bot or 0/0) + 7, 2, 1, fd)
		end
		sk(nil, "trigger"):rows((gx or 0/0) + 6, bot, JS.arr({[0] = "h", "h", ".h", length = 3}))
		if o.lever and o.lever ~= 0 and o.lever ~= "" then
			sk(nil, "lever"):rows((gx or 0/0) + 2, bot, JS.arr({[0] = ".ffffff.", "f......f", "f......f", ".ffffff.", length = 4}))
		else
			sk(nil, "guard"):rows((gx or 0/0) + 4, bot, JS.arr({[0] = ".....ff", "......f", "f.....f", ".fffff.", length = 4}))
		end
		-- magazine
		local magType = (if o.mag ~= nil then o.mag else "stanag")
		local magwell = nil
		local mpal = (if o.magPal ~= nil then o.magPal else JS.arr({[0] = "e", "d", "c", length = 3}))
		if magType == "top" then
			-- lies along the top of the receiver (P90)
			local L = M.W2(nil, (if o.magLen ~= nil then o.magLen else ((if o.rec ~= nil then o.rec else 9) or 0/0) + 4))
			local x0 = (if o.bullpup and o.bullpup ~= 0 and o.bullpup ~= "" then 4 else rx)
			sk(nil, "mag"):rect(x0, top - 3, L, 3, "B"):rect(x0, top - 3, L, 1, "b"):rect(x0, top - 3, 2, 3, "c")
			for i = 4, (L or 0/0) - 2 - 1e-9, 3 do
				sk(nil, "mag"):set((x0 or 0/0) + i, top - 1, "y")
			end
			magwell = JS.ordered({x = (x0 or 0/0) + (L or 0/0) / 2, y = top - 2}, {"x", "y"})
		elseif magType == "helical" then
			sk(nil, "mag"):rect(hx, bot, G_, 5, "e"):rect(hx, bot, G_, 1, "d"):rect(hx, (bot or 0/0) + 4, (G_ or 0/0) - 2, 1, "f")
			for i = 3, (G_ or 0/0) - 2 - 1e-9, 3 do
				sk(nil, "mag"):set((hx or 0/0) + i, (bot or 0/0) + 2, "f")
			end
			magwell = JS.ordered({x = (hx or 0/0) + (G_ or 0/0) / 2, y = bot}, {"x", "y"})
		elseif magType == "grip" then
			M.paintMag(nil, sk(nil, "mag"), "pistol", (gx or 0/0) + 1, (bot or 0/0) + 2, (if o.magN ~= nil then o.magN else 4), mpal)
			magwell = JS.ordered({x = (gx or 0/0) + 3, y = (bot or 0/0) + 4}, {"x", "y"})
		elseif magType ~= "tube" and magType ~= "none" then
			local mgx = (if o.bullpup and o.bullpup ~= 0 and o.bullpup ~= "" then math.max(2, (rx or 0/0) - (M.W2(nil, (if o.magBack ~= nil then o.magBack else 5)) or 0/0)) else (rx or 0/0) + (M.W2(nil, (if o.magAt ~= nil then o.magAt else 6)) or 0/0))
			local wide = magType == "beltbox" or magType == "bigdrum"
			M.paintMag(nil, sk(nil, "mag"), magType, (mgx or 0/0) - (if wide then 2 else 0), (bot or 0/0) + 2, (if o.magN ~= nil then o.magN else 5), mpal)
			if not wide and magType ~= "beltbox" then
				sk(nil, "magwell"):rect((mgx or 0/0) - 1, bot, 8, 3, b1):rect((mgx or 0/0) - 1, bot, 8, 1, b2):set((mgx or 0/0) + 6, (bot or 0/0) + 1, b3)
			end
			magwell = JS.ordered({x = (mgx or 0/0) + 2, y = (bot or 0/0) + 2}, {"x", "y"})
			if magType == "beltbox" then
				local belt = sk(nil, "belt")
				for i = 0, 3 do
					belt:rect(((mgx or 0/0) + 3 or 0/0) + i * 2, (bot or 0/0) - 3, 1, 3, (if JS.truthy(math.fmod(i, 2)) then "n" else "y")):set(((mgx or 0/0) + 3 or 0/0) + i * 2, (bot or 0/0) - 3, "Y")
				end
			end
		end
		if magwell == nil then
			magwell = JS.ordered({x = (gx or 0/0) + 8, y = bot}, {"x", "y"})
		end
		-- fixed foregrip, bipod, cheek riser
		local fgx = (hx or 0/0) + (M.W2(nil, (if o.fgripAt ~= nil then o.fgripAt else 2)) or 0/0)
		if o.fgrip and o.fgrip ~= 0 and o.fgrip ~= "" then
			sk(nil, "fgrip"):shade(fgx, bot, 4, 8, JS.arr({[0] = F[0], F[1], F[2], length = 3})):rect((fgx or 0/0) + 3, bot, 1, 8, F[0])
		end
		if o.bipod and o.bipod ~= 0 and o.bipod ~= "" then
			local bx0 = (mx or 0/0) - (M.W2(nil, (if o.bipodBack ~= nil then o.bipodBack else 9)) or 0/0)
			local by = (bot or 0/0) - 2 + (if (G_ or 0/0) > 0 then 2 else 0)
			sk(nil, "bipod"):rect(bx0, by, 12, 2, "f"):rect(bx0, by, 12, 1, "e"):rect(bx0 + 10, by - 1, 3, 4, "g")
		end
		if o.cheek and o.cheek ~= 0 and o.cheek ~= "" and (S or 0/0) > 0 then
			sk(nil, "cheek"):rect(4, top - 2, (S or 0/0) - 6, 2, F[2]):rect(4, top - 2, (S or 0/0) - 6, 1, F[3])
		end
		-- action: bolt carrier in the port + charging handle; a bolt handle for bolt guns
		local bolt = nil
		local handlePt = nil
		if o.action == "bolt" then
			sk(nil, "bolt"):rect((portX or 0/0) - 3, cy, 7, 2, "l"):rect((portX or 0/0) - 3, cy, 7, 1, "S")
			sk(nil, "bolt"):rect((portX or 0/0) + 2, cy + 2, 1, (H or 0/0) - 1, "c"):rect((portX or 0/0) + 1, top + (H or 0/0), 4, 3, "d"):rect((portX or 0/0) + 1, top + (H or 0/0), 4, 1, "l")
			handlePt = JS.ordered({x = (portX or 0/0) + 3, y = (top + (H or 0/0) or 0/0) + 3}, {"x", "y"})
			bolt = JS.ordered({travel = 8, manual = true}, {"travel", "manual"})
		elseif o.lever and o.lever ~= 0 and o.lever ~= "" then
			sk(nil, "bolt"):rect((portX or 0/0) - 2, cy, 6, 2, "l"):rect((portX or 0/0) - 2, cy, 6, 1, "S")
			bolt = JS.ordered({travel = 6, manual = true}, {"travel", "manual"})
		elseif hasBolt then
			local travel = M.W2(nil, (if o.boltTravel ~= nil then o.boltTravel else 2))
			M.carrier(nil, sk(nil, "bolt"), (portX or 0/0) - 3, cy, 7, 3, travel)
			bolt = {travel = travel}
			-- a side charging handle (AK, HK, MP5...) sticks out of the carrier just behind the port and rides with it;
			-- otherwise a T-handle at the back of the receiver's top
			if o.handle == "side" then
				sk(nil, "handle"):rect((portX or 0/0) - 7, cy, 4, 3, "d"):rect((portX or 0/0) - 7, cy, 4, 1, "l"):set((portX or 0/0) - 7, cy + 2, "e")
			elseif o.handle ~= "none" then
				sk(nil, "handle"):rect((if o.bullpup and o.bullpup ~= 0 and o.bullpup ~= "" then 2 else rx), top - 2, 5, 2, "c"):rect((if o.bullpup and o.bullpup ~= 0 and o.bullpup ~= "" then 2 else rx), top - 2, 5, 1, "l")
			end
		end
		-- a top mag (P90) lies on the receiver, so it has to go over it
		local order = (JS.arr({[0] = "barrel", "gas", "tube", (if magType == "top" then nil else "mag"), "magwell", "stock", "cheek", "handguard", "post", "brake", "receiver", "rail", "belt", "grip", "guard", "trigger", "lever", "fgrip", "bipod", "carry", "bolt", "handle", "sight", "pump", ((if magType == "top" then "mag" else nil)), length = 25})):filter(function(_, n)
				local _t1 = (if n and n ~= 0 and n ~= "" and n == n then P_[n] else n)
				return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not JS.truthy(JS.get(P_[n], "empty", "get_empty")) else _t1)
			end)
		local parts = {}
		for _, n in JS.nextItem, order, -1 do
			parts[n] = P_[n]:part()
		end
		local gripPt = (if o.grip == "wrist" then JS.ordered({x = (gx or 0/0) + 2, y = (bot or 0/0) + 1}, {"x", "y"}) else JS.ordered({x = (gx or 0/0) + 2, y = (bot or 0/0) + 2}, {"x", "y"}))
		local support = (if o.pump and o.pump ~= 0 and o.pump ~= "" then JS.ordered({x = ((hx or 0/0) + (M.W2(nil, (if o.pumpAt ~= nil then o.pumpAt else 1)) or 0/0) or 0/0) + (M.W2(nil, (if o.pumpLen ~= nil then o.pumpLen else 6)) or 0/0) / 2, y = cy + 7}, {"x", "y"}) else (if o.fgrip and o.fgrip ~= 0 and o.fgrip ~= "" then JS.ordered({x = (fgx or 0/0) + 2, y = (bot or 0/0) + 3}, {"x", "y"}) else JS.ordered({x = (if (G_ or 0/0) > 0 then (hx or 0/0) + (G_ or 0/0) * 0.55 else (hx or 0/0) + 2), y = (bot or 0/0) + 1}, {"x", "y"})))
		local sightY = (if o.carry and o.carry ~= 0 and o.carry ~= "" then top - 6 else (if o.topRail and o.topRail ~= 0 and o.topRail ~= "" then top - 3 else top - 2))
		local slots = JS.ordered({sight = JS.ordered({x = (rx or 0/0) + math.min(8, (R_ or 0/0) - 4), y = sightY}, {"x", "y"}), muzzle = JS.ordered({x = mx, y = cy + (if (thick or 0/0) > 2 then 1 else 1)}, {"x", "y"})}, {"sight", "muzzle"})
		if (G_ or 0/0) >= 10 and not (o.fgrip and o.fgrip ~= 0 and o.fgrip ~= "") and not (o.pump and o.pump ~= 0 and o.pump ~= "") and not shotgun then
			slots.under = JS.ordered({x = (hx or 0/0) + 6, y = bot}, {"x", "y"})
		end
		if (JS.arr({[0] = "stanag", "curve", "straight", "box", length = 4})):includes(magType) then
			slots.mag = true
		end
		if (JS.arr({[0] = "solid", "wood", "skel", "tube", "fold", "thumb", length = 6})):includes((if o.stock ~= nil then o.stock else "solid")) and (S or 0/0) > 0 then
			slots.stock = true
		end
		if o.supp and o.supp ~= 0 and o.supp ~= "" then
			slots.muzzle = nil
		end
		-- classic guns don't take modern bolt-ons: no foregrips, rail lights, swapped
		-- stocks - and a classic shotgun no optics or muzzle devices either
		if o.noUnder and o.noUnder ~= 0 and o.noUnder ~= "" then
			slots.under = nil
		end
		if o.classic and o.classic ~= 0 and o.classic ~= "" then
			slots.under = nil
			slots.stock = nil
			if shotgun then
				slots.sight = nil
				slots.muzzle = nil
			end
		end
		local art = JS.ordered({
				parts = parts,
				order = order,
				points = JS.ordered({
				grip = gripPt,
				support = support,
				magwell = magwell,
				muzzle = JS.ordered({x = mx, y = cy + 1.5}, {"x", "y"}),
				light = JS.ordered({x = math.max((hx or 0/0), (bx or 0/0) - 2), y = (bot or 0/0) - 1}, {"x", "y"}),
				port = JS.ordered({x = portX, y = cy}, {"x", "y"}),
				trigger = JS.ordered({x = (gx or 0/0) + 6, y = bot}, {"x", "y"}),
			}, {"grip", "support", "magwell", "muzzle", "light", "port", "trigger"}),
				slots = slots,
			}, {"parts", "order", "points", "slots"})
		if handlePt then
			art.points.handle = handlePt
		end
		if bolt then
			art.bolt = bolt
		end
		if hasBolt and not (o.lever and o.lever ~= 0 and o.lever ~= "") and o.action ~= "bolt" then
			art.port = JS.ordered({x = (portX or 0/0) - 3, y = cy, w = 7, h = 3}, {"x", "y", "w", "h"})
		end
		if o.handle == "side" and P_.handle and P_.handle ~= 0 and P_.handle ~= "" then
			art.handleRides = true
		end
		if o.pump and o.pump ~= 0 and o.pump ~= "" then
			art.pump = {travel = 8}
		end
		if o.lever and o.lever ~= 0 and o.lever ~= "" then
			art.lever = {pivot = JS.ordered({x = (gx or 0/0) + 11, y = (bot or 0/0) + 1}, {"x", "y"})}
		end
		if o.double and o.double ~= 0 and o.double ~= "" then
			-- break action: the barrels swing down on a hinge under their back end
			art.hinge = JS.ordered({x = hx, y = cy + 8}, {"x", "y"})
			art.breakParts = JS.arr({[0] = "barrel", "post", length = 2})
			art.points.breech = JS.ordered({x = (hx or 0/0) + 2, y = cy + 3}, {"x", "y"})
		end
		if magType == "top" then
			art.magDir = -1
		end
		if o.classic and o.classic ~= 0 and o.classic ~= "" or o.noRail and o.noRail ~= 0 and o.noRail ~= "" then
			art.noRail = true
		end
		if shotgun then
			art.shell = JS.ordered({w = 2, h = 1, color = "#c23a2e"}, {"w", "h", "color"})
		end
		return art
	end

	-- Handgun from a spec: slide pistols, revolvers and boxy machine pistols.
	M.handgun = function(self, o)
		local L = M.W2(nil, (if o.len ~= nil then o.len else 10))
		local T = M.W2(nil, (if o.tall ~= nil then o.tall else 0))
		local P_ = {}
		local sk = function(_, n)
				if P_[n] == nil then
					JS.set(P_, n, M.Sketch.new())
				end
				local _t1 = P_[n]
				return _t1
			end
		local S = M.BODY[(if o.body ~= nil then o.body else "black")]
		local furn = (if o.furn ~= nil then o.furn else "black")
		local F = M.FURN[furn]
		local gf = (if o.gripFurn ~= nil then o.gripFurn else furn)
		local fd, fm, fl, fh
		do
			local _t1 = JS.iterable(M.FURN[gf])
			fd = _t1[0]
			fm = _t1[1]
			fl = _t1[2]
			fh = _t1[3]
		end
		local art = JS.ordered({points = {}, slots = {}}, {"points", "slots"})
		local finish = function(_, order)
				order = order:filter(function(_, n)
						return (if P_[n] and P_[n] ~= 0 and P_[n] ~= "" and P_[n] == P_[n] then not JS.truthy(JS.get(P_[n], "empty", "get_empty")) else P_[n])
					end)
				art.parts = G.Object:fromEntries(order:map(function(_, n) return JS.arr({[0] = n, (P_[n]:part()), length = 2}) end))
				art.order = order
			end
		-- a pistol grip, raked back, with panels / stippling
		local grip = function(_, x, y, n)
				if n == nil then
					n = 8
				end
				local g = sk(nil, "grip")
				for j = 0, (n or 0/0) - 1e-9 do
					local off = math.floor(j * 0.35)
					g:set((x or 0/0) - off, (y or 0/0) + j, fl):rect((x or 0/0) - off + 1, (y or 0/0) + j, 4, 1, fm):set((x or 0/0) - off + 5, (y or 0/0) + j, fd)
					if j > 0 and j < (n or 0/0) - 1 and math.fmod(j + off, 2) == 0 and gf ~= "wood" then
						g:set((x or 0/0) - off + 2, (y or 0/0) + j, fd):set((x or 0/0) - off + 4, (y or 0/0) + j, fd)
					end
				end
				if gf == "wood" then
					g:rect((x or 0/0) + 1, (y or 0/0) + 1, 3, (n or 0/0) - 3, fh)
					M.texture(nil, g, (x or 0/0) - 3, y, 9, n, "wood", 17)
					g:set((x or 0/0) + 2, (y or 0/0) + 2, "c")
				end
			end
		if o.revolver and o.revolver ~= 0 and o.revolver ~= "" then
			local bl = M.W2(nil, (if o.bar ~= nil then o.bar else 7))
			local s0, s1, s2, s3, s4
			do
				s0 = S[0]
				s1 = S[1]
				s2 = S[2]
				s3 = S[3]
				s4 = S[4]
			end
			sk(nil, "frame"):rect(2, 2, 16, 8, s2):rect(2, 2, 16, 1, s4):rect(2, 3, 16, 1, s3):rect(2, 8, 16, 2, s1):set(4, 4, s4)
			-- the cylinder: fluted, lit along the top
			local c = sk(nil, "cyl"):rect(8, 2, 10, 8, "d"):rect(8, 2, 10, 1, "l"):rect(8, 3, 10, 1, "c"):rect(8, 9, 10, 1, "f")
			for i = 9, 17, 3 do
				c:rect(i, 4, 1, 4, "f")
			end
			-- barrel with a top rib, ejector rod under it
			local b = sk(nil, "barrel"):rect(18, 2, bl, 4, s2):rect(18, 2, bl, 1, s4):rect(18, 3, bl, 1, s3):rect(18, 5, bl, 1, s1)
			b:rect(18, 6, (bl or 0/0) - 4, 2, s1):rect(18, 6, (bl or 0/0) - 4, 1, s3):set(17 + (bl or 0/0), 0, "f"):set(17 + (bl or 0/0), 1, "f"):set(17 + (bl or 0/0), 3, "h")
			sk(nil, "hammer"):rows(0, 0, JS.arr({[0] = "ff..", ".ff.", "..f.", length = 3}))
			grip(nil, 1, 10, 8)
			sk(nil, "trigger"):rows(9, 10, JS.arr({[0] = "h", "h", ".h", length = 3}))
			sk(nil, "guard"):rows(6, 10, JS.arr({[0] = ".....ff", "......f", "f.....f", ".fffff.", length = 4}))
			finish(nil, JS.arr({[0] = "grip", "frame", "barrel", "cyl", "hammer", "guard", "trigger", length = 7}))
			G.Object:assign(art.points, JS.ordered({
					grip = JS.ordered({x = 3, y = 12}, {"x", "y"}),
					support = JS.ordered({x = 3, y = 17}, {"x", "y"}),
					magwell = JS.ordered({x = 12, y = 8}, {"x", "y"}),
					muzzle = JS.ordered({x = 18 + (bl or 0/0), y = 3.5}, {"x", "y"}),
					light = JS.ordered({x = 16 + (bl or 0/0), y = 7}, {"x", "y"}),
					port = JS.ordered({x = 12, y = 2}, {"x", "y"}),
					trigger = JS.ordered({x = 9, y = 10}, {"x", "y"}),
				}, {"grip", "support", "magwell", "muzzle", "light", "port", "trigger"}))
			art.slots = {sight = JS.ordered({x = 12, y = 0}, {"x", "y"})}
			art.revolver = true
			-- top-break: barrel and cylinder tip down on a hinge at the front of the frame
			art.hinge = JS.ordered({x = 17, y = 9}, {"x", "y"})
			art.breakParts = JS.arr({[0] = "barrel", "cyl", length = 2})
			art.points.breech = JS.ordered({x = 8, y = 5}, {"x", "y"})
			return art
		end
		if JS.truthy(JS.get(o, "box", "get_box")) then
			-- machine pistol: a boxy stamped receiver with the bolt on top, mag in the grip (or ahead of it)
			local s0, s1, s2, s3, s4
			do
				s0 = S[0]
				s1 = S[1]
				s2 = S[2]
				s3 = S[3]
				s4 = S[4]
			end
			local r = sk(nil, "receiver"):rect(0, 0, L, 10, s2):rect(0, 0, L, 1, s4):rect(0, 1, L, 1, s3):rect(0, 8, L, 2, s1)
			r:rect(2, 4, (L or 0/0) - 6, 1, s1):set(3, 6, s4):set((L or 0/0) - 4, 6, s4)
			r:rect(math.floor((L or 0/0) * 0.55 + 0.5) - 2, 2, 6, 3, "h")
			local bl = M.W2(nil, (if o.bar ~= nil then o.bar else 3))
			if o.shroud and o.shroud ~= 0 and o.shroud ~= "" then
				local n = M.W2(nil, o.shroud)
				sk(nil, "barrel"):rect(L, 2, (n or 0/0) + (bl or 0/0), 4, "e"):rect(L, 2, (n or 0/0) + (bl or 0/0), 1, "c"):set((((L or 0/0) + (n or 0/0) or 0/0) + (bl or 0/0) or 0/0) - 1, 3, "h")
				local s = sk(nil, "shroud"):rect(L, 0, n, 8, "e"):rect(L, 0, n, 1, "d"):rect(L, 7, n, 1, "f")
				for i = 1, (n or 0/0) - 1 - 1e-9, 3 do
					s:rect((L or 0/0) + i, 2, 2, 2, "h"):rect((L or 0/0) + i, 5, 2, 1, "h")
				end
			else
				sk(nil, "barrel"):rect(L, 2, bl, 3, "e"):rect(L, 2, bl, 1, "c"):set(((L or 0/0) + (bl or 0/0) or 0/0) - 1, 3, "h")
			end
			local mx = ((L or 0/0) + (M.W2(nil, (if o.shroud ~= nil then o.shroud else 0)) or 0/0) or 0/0) + (bl or 0/0)
			grip(nil, 3, 10, 8)
			sk(nil, "trigger"):rows(9, 10, JS.arr({[0] = "h", "h", ".h", length = 3}))
			sk(nil, "guard"):rows(6, 10, JS.arr({[0] = ".....ff", "......f", "f.....f", ".fffff.", length = 4}))
			local front = not not (o.magFront and o.magFront ~= 0 and o.magFront ~= "")
			if front then
				M.paintMag(nil, sk(nil, "mag"), "straight", 10, 10, (if o.magN ~= nil then o.magN else 5), JS.arr({[0] = "e", "d", "c", length = 3}))
			else
				M.paintMag(nil, sk(nil, "mag"), "pistol", 3, 12, 4, JS.arr({[0] = "e", "d", "c", length = 3}))
			end
			M.carrier(nil, sk(nil, "bolt"), math.floor((L or 0/0) * 0.55 + 0.5) - 2, 2, 6, 3, 4)
			sk(nil, "handle"):rect(3, -2, 4, 2, "c"):rect(3, -2, 4, 1, "l")
			art.port = JS.ordered({x = math.floor((L or 0/0) * 0.55 + 0.5) - 2, y = 2, w = 6, h = 3}, {"x", "y", "w", "h"})
			if o.stub and o.stub ~= 0 and o.stub ~= "" then
				sk(nil, "stock"):rect(-4, 2, 4, 4, F[1]):rect(-4, 2, 4, 1, F[2])
			end
			finish(nil, JS.arr({[0] = "mag", "barrel", "stock", "receiver", "shroud", "grip", "guard", "trigger", "bolt", "handle", length = 10}))
			G.Object:assign(art.points, JS.ordered({
					grip = JS.ordered({x = 4, y = 12}, {"x", "y"}),
					support = (if front then JS.ordered({x = 13, y = 15}, {"x", "y"}) else JS.ordered({x = 4, y = 17}, {"x", "y"})),
					magwell = (if front then JS.ordered({x = 12, y = 10}, {"x", "y"}) else JS.ordered({x = 4, y = 16}, {"x", "y"})),
					muzzle = JS.ordered({x = mx, y = 3.5}, {"x", "y"}),
					light = JS.ordered({x = (L or 0/0) - 2, y = 9}, {"x", "y"}),
					port = JS.ordered({x = math.floor((L or 0/0) * 0.55 + 0.5), y = 2}, {"x", "y"}),
					trigger = JS.ordered({x = 9, y = 10}, {"x", "y"}),
				}, {"grip", "support", "magwell", "muzzle", "light", "port", "trigger"}))
			art.slots = JS.ordered({sight = JS.ordered({x = math.floor((L or 0/0) / 2 + 0.5), y = -2}, {"x", "y"}), muzzle = JS.ordered({x = mx, y = 2}, {"x", "y"}), mag = true}, {"sight", "muzzle", "mag"})
			art.bolt = {travel = 4}
			return art
		end
		-- slide pistol: serrations at the back, an ejection port, sights front and back
		local s0, s1, s2, s3, s4
		do
			s0 = S[0]
			s1 = S[1]
			s2 = S[2]
			s3 = S[3]
			s4 = S[4]
		end
		local SH = 6 + (T or 0/0)
		local sl = sk(nil, "slide"):rect(0, 0, L, SH, s2):rect(0, 0, L, 1, s4):rect(0, 1, L, 1, s3):rect(0, (SH or 0/0) - 1, L, 1, s1)
		for i = 1, 6, 2 do
			sl:rect(i, 2, 1, (SH or 0/0) - 3, s1)
		end
		if o.port ~= false then
			sl:rect(math.floor((L or 0/0) * 0.55 + 0.5), 1, 5, 2, "h")
		end
		sl:rows(1, -1, JS.arr({[0] = "f.f", length = 1})):set((L or 0/0) - 3, -1, (if o.dot and o.dot ~= 0 and o.dot ~= "" then "r" else "f"))
		if o.dot and o.dot ~= 0 and o.dot ~= "" then
			sl:set(2, -1, "L")
		end
		sl:rect((L or 0/0) - 2, 2, 1, (SH or 0/0) - 3, s1)
		local fy = SH
		local fr = sk(nil, "frame"):rect(4, fy, (L or 0/0) - 4, 3, F[1]):rect(4, fy, (L or 0/0) - 4, 1, F[2]):rect((L or 0/0) - 2, fy, 2, 3, F[0])
		if o.rail and o.rail ~= 0 and o.rail ~= "" then
			for i = 0, 5 do
				fr:set((L or 0/0) - 9 + i, (fy or 0/0) + 2, (if JS.truthy(math.fmod(i, 2)) then F[0] else "h"))
			end
		end
		sk(nil, "barrel"):rect((L or 0/0) - 2, (SH or 0/0) - 4, 4, 3, "d"):rect((L or 0/0) - 2, (SH or 0/0) - 4, 4, 1, "c"):set((L or 0/0) + 1, (SH or 0/0) - 3, "h")
		-- (on back under the slide, down to the frame: with the slide held open it's one long barrel, no gap showing)
		sk(nil, "barrel"):rect((L or 0/0) - 8, (SH or 0/0) - 4, 8, 4, "d"):rect((L or 0/0) - 8, (SH or 0/0) - 4, 6, 1, "c"):rect((L or 0/0) - 8, (SH or 0/0) - 1, 8, 1, "f")
		if o.comp and o.comp ~= 0 and o.comp ~= "" then
			sk(nil, "comp"):shade(L, -1, 6, (SH or 0/0) + 1, JS.arr({[0] = "e", "d", "c", length = 3})):rect((L or 0/0) + 2, 1, 2, 2, "h")
		end
		grip(nil, 2, (fy or 0/0) + 3, (if o.gripN and o.gripN ~= 0 and o.gripN ~= "" then (o.gripN or 0/0) * 2 else 8))
		if o.hammer and o.hammer ~= 0 and o.hammer ~= "" then
			sk(nil, "hammer"):rows(-2, 1, JS.arr({[0] = "ff", "ff", ".f", length = 3}))
		end
		sk(nil, "trigger"):rows(10, (fy or 0/0) + 3, JS.arr({[0] = "h", "h", ".h", length = 3}))
		sk(nil, "guard"):rows(7, (fy or 0/0) + 3, JS.arr({[0] = ".....ff", "......f", "f.....f", ".fffff.", length = 4}))
		M.paintMag(nil, sk(nil, "mag"), "pistol", 2, (fy or 0/0) + 6, ((if o.magN ~= nil then o.magN else 3) or 0/0) + 1, JS.arr({[0] = "e", "d", "c", length = 3}))
		finish(nil, JS.arr({[0] = "mag", "barrel", "frame", "grip", "guard", "trigger", "hammer", "slide", "comp", length = 9}))
		local mx = ((L or 0/0) + 2 or 0/0) + (if o.comp and o.comp ~= 0 and o.comp ~= "" then 6 else 0)
		G.Object:assign(art.points, JS.ordered({
				grip = JS.ordered({x = 4, y = (fy or 0/0) + 5}, {"x", "y"}),
				support = JS.ordered({x = 4, y = (fy or 0/0) + 10}, {"x", "y"}),
				magwell = JS.ordered({x = 4, y = (fy or 0/0) + 9}, {"x", "y"}),
				muzzle = JS.ordered({x = mx, y = (SH or 0/0) - 2.5}, {"x", "y"}),
				light = JS.ordered({x = (L or 0/0) - 1, y = (fy or 0/0) + 3}, {"x", "y"}),
				port = JS.ordered({x = math.floor((L or 0/0) * 0.55 + 0.5) + 2, y = 1}, {"x", "y"}),
				trigger = JS.ordered({x = 10, y = (fy or 0/0) + 3}, {"x", "y"}),
			}, {"grip", "support", "magwell", "muzzle", "light", "port", "trigger"}))
		art.slots = JS.ordered({sight = JS.ordered({x = math.floor((L or 0/0) / 2 + 0.5), y = -1}, {"x", "y"}), mag = true}, {"sight", "mag"})
		if not (o.comp and o.comp ~= 0 and o.comp ~= "") then
			art.slots.muzzle = JS.ordered({x = mx, y = (SH or 0/0) - 4}, {"x", "y"})
		end
		art.slide = {travel = 6}
		return art
	end
end
local function run()
	M.hash = function(_, x, y, s)
			if s == nil then
				s = 0
			end
			local h = JS.int(JS.imul((x or 0/0), 374761393) + JS.imul((y or 0/0), 668265263) + JS.imul((s or 0/0), 1442695041))
			h = JS.imul(JS.bxor(h, JS.shr(h, 13)), 1274126177)
			return JS.shr(JS.bxor(h, JS.shr(h, 16)), 0) / 4294967296
		end
	M.W2 = function(_, v) return math.floor((v or 0/0) * 2 + 0.5) end
	-- furniture: [dark, mid, light, highlight]
	M.FURN = JS.ordered({
			black = JS.arr({[0] = "g", "e", "d", "c", length = 4}),
			grey = JS.arr({[0] = "e", "d", "c", "l", length = 4}),
			olive = JS.arr({[0] = "o", "O", "P", "Q", length = 4}),
			wood = JS.arr({[0] = "v", "w", "W", "x", length = 4}),
			tan = JS.arr({[0] = "u", "t", "T", "U", length = 4}),
			red = JS.arr({[0] = "v", "R", "r", "r", length = 4}),
			violet = JS.arr({[0] = "p", "X", "z", "m", length = 4}),
			gold = JS.arr({[0] = "G", "H", "J", "M", length = 4}),
		}, {"black", "grey", "olive", "wood", "tan", "red", "violet", "gold"})
	M.GRAIN = JS.ordered({
			wood = "V",
			olive = "o",
			tan = "u",
			black = "f",
			grey = "e",
			red = "v",
			violet = "p",
			gold = "H",
		}, {"wood", "olive", "tan", "black", "grey", "red", "violet", "gold"})
	-- receiver metal: [deep shadow, shadow, body, light, highlight]
	M.BODY = JS.ordered({black = JS.arr({[0] = "f", "g", "e", "d", "c", length = 5}), steel = JS.arr({[0] = "f", "e", "d", "c", "l", length = 5}), tan = JS.arr({[0] = "v", "u", "t", "T", "U", length = 5}), olive = JS.arr({[0] = "q", "o", "O", "P", "Q", length = 5}), silver = JS.arr({[0] = "e", "c", "l", "S", "Z", length = 5}), gold = JS.arr({[0] = "G", "H", "J", "M", "N", length = 5})}, {"black", "steel", "tan", "olive", "silver", "gold"})
	-- a mag's colours: [main, front edge, baseplate]; darker version of each colour
	M.DARKER = JS.ordered({
			Z = "S",
			S = "l",
			l = "c",
			c = "d",
			d = "e",
			e = "g",
			g = "f",
			f = "h",
			h = "h",
			P = "O",
			O = "o",
			o = "q",
			T = "t",
			t = "u",
			u = "v",
			W = "w",
			w = "v",
			v = "V",
			b = "B",
			y = "n",
			U = "T",
			Q = "P",
			x = "W",
			N = "M",
			M = "J",
			J = "H",
			H = "G",
			G = "p",
			m = "z",
			z = "X",
			X = "p",
			p = "h",
		}, {"Z", "S", "l", "c", "d", "e", "g", "f", "h", "P", "O", "o", "T", "t", "u", "W", "w", "v", "b", "y", "U", "Q", "x", "N", "M", "J", "H", "G", "m", "z", "X", "p"})
	M.dk = function(_, c) return (if M.DARKER[c] ~= nil then M.DARKER[c] else c) end
	M.LIGHTER = JS.ordered({
			h = "f",
			f = "g",
			g = "e",
			e = "d",
			d = "c",
			c = "l",
			l = "S",
			S = "Z",
			q = "g",
			k = "f",
			o = "O",
			O = "P",
			P = "Q",
			V = "v",
			v = "w",
			w = "W",
			W = "x",
			u = "t",
			t = "T",
			T = "U",
			B = "b",
			R = "r",
			n = "y",
			y = "Y",
			G = "H",
			H = "J",
			J = "M",
			M = "N",
			p = "X",
			X = "z",
			z = "m",
		}, {"h", "f", "g", "e", "d", "c", "l", "S", "q", "k", "o", "O", "P", "V", "v", "w", "W", "u", "t", "T", "B", "R", "n", "y", "G", "H", "J", "M", "p", "X", "z"})
end
return hoist, run
end
