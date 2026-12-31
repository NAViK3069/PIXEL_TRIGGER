--!optimize 2
-- The screen as separate things for the graphics card to put together, rather than one picture painted here.
--
--   the wall     the level, as squares with its still light already on them: they only slide about
--   the lamps    soft patches of light that come and go
--   under        stains, shadows, the glowing fittings (a see-through canvas, one pixel to a world pixel)
--   back         what's behind everyone but lit up of its own (a black hole), and the soft light round it
--   sprites      everyone, their guns, crates, things lying about: each picture its own, turned by the graphics card at
--                the screen's own fineness, coloured by the light where it is
--   lit, glow    sparks, smoke, the skills' effects: see-through canvases, in the game's pixels as they always were
--   halo         soft round lights that go with those: each a picture, stretched by the graphics card
--   top          what's turned or drawn finer than those pixels, after the lighting (shots, flashes). Something drawn on
--                the canvas after one of these, over it, goes on another canvas over that: up to four of each (see `over`)
--   post         whoever's drawn over a skill that changes the whole screen
--   tags, hud    words and bars; the hud is only drawn again when something on it changes
--
-- The game goes on drawing on "the screen": `phase` says which of these that is for now. A canvas nothing was drawn on
-- isn't shown, or sent anywhere.
--
-- backend: { label(pool, i, atlas, rx, ry, rw, rh, x, y, w, h, turn, r, g, b, alpha), frame(...), rest(pool, n), canvas(name, c or nil), wash(...) }
-- (see src/client/gui.luau, and tests/raster.luau for a stand-in)

local floor, ceil, abs, min, max, sqrt, atan2, cos, sin, huge = math.floor, math.ceil, math.abs, math.min, math.max, math.sqrt, math.atan2, math.cos, math.sin, math.huge
local readu32, copy = buffer.readu32, buffer.copy

-- what's over what (pools have room after them for as many as they can have)
local ORDER = { wall = 1, lamps = 40, under = 300, underdots = 301, marks = 302, backhalo = 610, back = 911, sprites = 912, lit = 3500, litdots = 3501, halo = 3502, glow = 3803, glowdots = 3804, top = 3805,
	glow2 = 4603, glowdots2 = 4604, top2 = 4605, bloom = 4606, glow3 = 5403, glowdots3 = 5404, top3 = 5405, glow4 = 6203, glowdots4 = 6204, top4 = 6205, post = 7100, tags = 7900, veil = 7901, hud1 = 7910, ui = 8000 }

return function(JS, G, CV, screen, backend)
	backend.order(ORDER)
	local S = { stats = { sprites = 0, frames = 0, hud = 0, canvases = 0 } }
	local ctx = screen:getContext("2d")
	local CTX = getmetatable(ctx)
	local Ctx = CTX.__index
	local frameN = 0
	local phase = "none"
	local begun = false
	local fx, fy = 0, 0            -- how far the world's canvases are off the screen's pixels (0..1 of one)

	------------------------------------------------------------ the see-through canvases
	local layers = {}
	local function layer(name, more)
		local c = CV.new(screen.width + more, screen.height + more)
		c._over, c._route, c._more, c._name = true, true, more, name
		CV.ready(c)
		c.pinned = true
		c._clean = c._ver
		layers[#layers + 1] = c
		return c
	end
	local under, back, lit, glow, tags = layer("under", 1), layer("back", 1), layer("lit", 1), layer("glow", 1), layer("tags", 1)
	under._cells, lit._cells = {}, {}     -- (which parts of it have been drawn on: see S.light)
	local hud = layer("hud1", 0)
	local function wipe(c)
		local w, h = screen.width + c._more, screen.height + c._more
		if c.width ~= w or c.height ~= h then c.width, c.height = w, h; CV.ready(c); c._clean = c._ver
		elseif c._ver ~= c._clean then
			CV.clear(c)
			if c._cells then table.clear(c._cells) end
			c._clean = c._ver
		end
	end

	------------------------------------------------------------ specks
	-- Sparks and the like, thousands of them a few pixels across: put straight into a buffer here (a fiftieth of what
	-- asking the engine for each costs), that goes to a canvas of its own once a frame - only the rows with any in.
	local function specks(name)
		local c = layer(name, 1)
		local o = { c = c, W = 0, H = 0, y0 = huge, y1 = -1, was0 = huge, was1 = -1, on = false }
		c._dots = o
		return o
	end
	local underdots, litdots, glowdots = specks("underdots"), specks("litdots"), specks("glowdots")
	-- The skills' effects are partly on canvases and partly pictures of their own, and whatever's drawn later has to be over
	-- what's drawn before, whichever of the two each is. So there are up to four lots of them, one over another, and it's
	-- written down for every 32 x 32 of the screen which lot was last there, and whether that was a picture.
	local LOTS = 4
	local lots = { { glow = glow, dots = glowdots } }
	for i = 2, LOTS do lots[i] = { glow = layer("glow" .. i, 1), dots = specks("glowdots" .. i) } end
	local cells, mixed = {}, false      -- [cell] = its lot * 2, and 1 if it's a picture; mixed: there've been pictures
	-- the lot for something drawn on the canvas from (x0, y0) to (x1, y1)
	local function over(x0, y0, x1, y1)
		if not mixed then return lots[1] end
		local u0, v0, u1, v1 = max(0, x0 // 32), max(0, y0 // 32), min(x1 // 32, 40), min(y1 // 32, 40)
		local n = 2
		for v = v0, v1 do for u = u0, u1 do local q = cells[v * 64 + u]; if q and q > n then n = q end end end
		n = min(if CV.tight() then 2 else LOTS, (n + 1) // 2)
		if n > 1 then for v = v0, v1 do for u = u0, u1 do local q = cells[v * 64 + u]; if q and q < n * 2 then cells[v * 64 + u] = n * 2 end end end end
		return lots[n]
	end
	local function overAt(x, y)
		if not mixed then return glowdots end
		local at = y // 32 * 64 + x // 32
		local q = cells[at]
		if not q then return glowdots end
		if q % 2 == 1 and q < (if CV.tight() then 4 else LOTS * 2) then q += 1; cells[at] = q end
		return lots[q // 2].dots
	end
	local mix = CV.mix
	local function speck(o, x0, y0, x1, y1, col, a, how)
		local W, H = o.W, o.H
		if x0 < 0 then x0 = 0 end
		if y0 < 0 then y0 = 0 end
		if x1 > W then x1 = W end
		if y1 > H then y1 = H end
		if x0 >= x1 or y0 >= y1 then return end
		local buf = o.buf
		if y0 < o.y0 then o.y0 = y0 end
		if y1 > o.y1 then o.y1 = y1 end
		local r, g, b = col[1], col[2], col[3]
		local solid = a >= 0.996 and how ~= "lighter"
		local word = r + g * 256 + b * 65536 + (if a >= 0.996 then 255 else floor(a * 255 + 0.5)) * 16777216
		for y = y0, y1 - 1 do
			local p = (y * W + x0) * 4
			for _ = x0, x1 - 1 do
				if solid then buffer.writeu32(buf, p, word)
				else
					local d = readu32(buf, p)
					buffer.writeu32(buf, p, if d < 16777216 then word else mix(how, d, r, g, b, a * 255))
				end
				p += 4
			end
		end
	end
	-- One of the effects made beforehand (flips.luau), its frame kept as runs of one colour: straight into the specks, no
	-- picture made up or sent for it. (x, y): its corner on the canvas. False if it can't be done this way.
	function S.runs(self, fr, x, y, alpha)
		if phase ~= "glow" or not self.canvas._route or self._a ~= 1 or self._d ~= 1 or self._b ~= 0 or self._c ~= 0 or self._clip then return false end
		local W, H, d, w = glowdots.W, glowdots.H, fr.d, fr.w
		x, y = floor(x + self._e + 0.5), floor(y + self._f + 0.5)
		if x >= W or y >= H or x + w <= 0 or y + fr.h <= 0 then return true end
		local o = over(x, y, x + w - 1, y + fr.h - 1).dots
		local buf = o.buf
		if max(0, y) < o.y0 then o.y0 = max(0, y) end
		if min(H, y + fr.h) > o.y1 then o.y1 = min(H, y + fr.h) end
		local faint, light = alpha < 0.996, fr.light
		local how = if light then "lighter" else "source-over"
		local writeu32 = buffer.writeu32
		local at, k = 0, fr.k - fr.g
		for q = fr.g, fr.g + (fr.n - 1) * 4, 4 do
			local p = readu32(d, q)
			local n = p // 65536
			at += p % 65536
			local yy = at // w
			local x0 = at - yy * w + x
			yy += y
			at += n
			if yy >= H then break end
			if yy >= 0 and n > 0 then
				local x1 = x0 + n
				if x0 < 0 then x0 = 0 end
				if x1 > W then x1 = W end
				if x0 < x1 then
					local v = readu32(d, q + k)
					local al = v // 16777216
					if faint then al = floor(al * alpha + 0.5); v = v % 16777216 + al * 16777216 end
					local i0 = (yy * W + x0) * 4
					if al >= 255 and not light then for i = i0, i0 + (x1 - x0 - 1) * 4, 4 do writeu32(buf, i, v) end
					elseif al > 0 then
						local was, now = 0, v
						local r, g, b = v % 256, v // 256 % 256, v // 65536 % 256
						for i = i0, i0 + (x1 - x0 - 1) * 4, 4 do
							local d = readu32(buf, i)
							if d ~= was then was = d; now = if d < 16777216 then v else mix(how, d, r, g, b, al) end
							writeu32(buf, i, now)
						end
					end
				end
			end
		end
		return true
	end
	-- a line, and an arc, a pixel wide: the same way (false if it can't be). What's asked for is in dotR.. for `dot`.
	local dotO, dotR, dotG, dotB, dotA, dotWord, how = nil, 0, 0, 0, 0, 0, "source-over"
	local function pen(self)
		local style, op = self.fillStyle, self.globalCompositeOperation
		if phase ~= "glow" or type(style) ~= "string" or self._a ~= 1 or self._d ~= 1 or self._b ~= 0 or self._c ~= 0 or self._clip or op ~= "source-over" and op ~= "lighter" then return false end
		local col = CV.colour(style)
		dotO, dotR, dotG, dotB, dotA = glowdots, col[1], col[2], col[3], floor(col[4] * min(1, self.globalAlpha) * 255 + 0.5)
		how = op
		dotWord = dotR + dotG * 256 + dotB * 65536 + dotA * 16777216
		return true
	end
	local function dot(buf, W, H, x, y)
		if x < 0 or y < 0 or x >= W or y >= H then return end
		local p = (y * W + x) * 4
		if dotA < 255 or how == "lighter" then
			local d = readu32(buf, p)
			if d >= 16777216 then buffer.writeu32(buf, p, mix(how, d, dotR, dotG, dotB, dotA)) return end
		end
		buffer.writeu32(buf, p, dotWord)
	end
	local function rows(o, y0, y1)
		y0, y1 = max(0, floor(y0)), min(o.H, floor(y1) + 1)
		if y0 >= y1 then return false end
		if y0 < o.y0 then o.y0 = y0 end
		if y1 > o.y1 then o.y1 = y1 end
		return true
	end
	function S.line(self, x0, y0, x1, y1)
		if not pen(self) then return false end
		local n = max(1, ceil(max(abs(x1 - x0), abs(y1 - y0))))
		if dotA <= 0 or n ~= n or n > 4096 then return true end
		local o, e, f = dotO, self._e, self._f
		o = over(min(x0, x1) + e, min(y0, y1) + f, max(x0, x1) + e, max(y0, y1) + f).dots
		if not rows(o, min(y0, y1) + f - 1, max(y0, y1) + f + 1) then return true end
		local buf, W, H = o.buf, o.W, o.H
		local dx, dy = (x1 - x0) / n, (y1 - y0) / n
		for i = 0, n do dot(buf, W, H, floor(floor(x0 + dx * i + 0.5) + e + 0.5), floor(floor(y0 + dy * i + 0.5) + f + 0.5)) end
		return true
	end
	function S.arc(self, x, y, rx, ry, tilt, a0, a1)
		if not pen(self) then return false end
		local n, c, s = max(2, ceil(abs(a1 - a0) * max(rx, ry))), cos(tilt), sin(tilt)
		if dotA <= 0 or n ~= n or n > 20000 then return true end
		local o, e, f, r = dotO, self._e, self._f, max(abs(rx), abs(ry))
		o = over(x + e - r, y + f - r, x + e + r, y + f + r).dots
		if x + e + r < 0 or x + e - r > o.W or not rows(o, y + f - r - 1, y + f + r + 1) then return true end
		local buf, W, H = o.buf, o.W, o.H
		local step = (a1 - a0) / n
		local lx, ly = nil, nil
		for i = 0, n do
			local a = a0 + step * i
			local ex, ey = cos(a) * rx, sin(a) * ry
			-- (a pixel twice over would be brighter than the rest, when it's faint)
			local px, py = floor(floor(x + ex * c - ey * s + 0.5) + e + 0.5), floor(floor(y + ex * s + ey * c + 0.5) + f + 0.5)
			if px ~= lx or py ~= ly then lx, ly = px, py; dot(buf, W, H, px, py) end
		end
		return true
	end
	-- a little part of a picture that's to hand, at its own size
	local function dab(o, img, sx, sy, sw, sh, x, y, alpha, how)
		local src, iw, buf, W, H = img._buf, img._w, o.buf, o.W, o.H
		local x0, y0, x1, y1 = max(0, x), max(0, y), min(W, x + sw), min(H, y + sh)
		if x0 >= x1 or y0 >= y1 then return end
		if y0 < o.y0 then o.y0 = y0 end
		if y1 > o.y1 then o.y1 = y1 end
		for j = y0, y1 - 1 do
			local q, p = ((j - y + sy) * iw + x0 - x + sx) * 4, (j * W + x0) * 4
			for i = 0, (x1 - x0 - 1) * 4, 4 do
				local v = readu32(src, q + i)
				if v >= 16777216 then
					local al = v // 16777216 * alpha
					local d = readu32(buf, p + i)
					buffer.writeu32(buf, p + i, if al >= 254.5 and how ~= "lighter" then v elseif d < 16777216 then v % 16777216 + floor(al + 0.5) * 16777216 else mix(how, d, v % 256, v // 256 % 256, v // 65536 % 256, al))
				end
			end
		end
	end
	local bands = {}
	local function fresh(o)
		local W, H = screen.width + 1, screen.height + 1
		if o.W ~= W or o.H ~= H then
			o.W, o.H, o.buf = W, H, buffer.create(W * H * 4)
			wipe(o.c)
			table.clear(bands)
			o.was0, o.was1 = huge, -1
		end
		o.y0, o.y1, o.on = huge, -1, false
	end
	local function flush(o)
		o.on = o.y1 > 0
		local y0, y1 = o.y0, o.y1
		if o.on then y0, y1 = min(y0, o.was0), max(y1, o.was1) else o.c._clean = o.c._ver; return end   -- (none: it's not shown, and what's on it can stay for now)
		y0 = y0 // 32 * 32
		y1 = min(o.H, ceil(y1 / 32) * 32)
		local W, n = o.W, y1 - y0
		local t = bands[n]
		if not t then t = buffer.create(W * n * 4); bands[n] = t end
		copy(t, 0, o.buf, y0 * W * 4, W * n * 4)
		CV.write(o.c, 0, y0, W, n, t)
		buffer.fill(o.buf, y0 * W * 4, 0, W * n * 4)
		o.was0, o.was1 = o.y0, o.y1
	end

	------------------------------------------------------------ pictures, packed together
	-- Little ones that don't change share bigger ones (the card draws those in one go). One that does change gets copies.
	local A = 256
	local atlases = {}
	local nexts
	local function newAtlas()
		local a = nexts and table.remove(nexts, 1) or CV.canvasFor(A, A)
		a.epoch, a.x, a.y, a.row, a.used = 0, 0, 0, 0, frameN
		atlases[#atlases + 1] = a
		return a
	end
	-- (the next ones to be used, made ahead: see `hold` in gui.luau)
	nexts = {}
	local function another()
		if #nexts < (if select(2, CV.holding()) < 4200000 then 2 else 3) then nexts[#nexts + 1] = CV.canvasFor(A, A) end
		for _, c in nexts do c.at = CV.frame(); backend.ready(c) end
	end
	local function room(w, h)
		for i = #atlases, max(1, #atlases - 3), -1 do
			local a = atlases[i]
			if a.x + w > A then
				if a.y + a.row + h <= A and w <= A then a.x, a.y, a.row = 0, a.y + a.row, 0 else continue end
			end
			if a.y + h <= A then
				local x, y = a.x, a.y
				a.x += w + 1
				a.row = max(a.row, h + 1)
				return a, x, y
			end
		end
		-- one nothing in it's been drawn from for a while (less of one when there are many)
		for i, a in atlases do
			if frameN - a.used > (if #atlases > (if select(2, CV.holding()) < 4200000 then 8 else 12) then 12 else 600) then
				a.epoch += 1
				a.x, a.y, a.row, a.used = 0, 0, 0, frameN
				table.remove(atlases, i)
				atlases[#atlases + 1] = a
				a.x, a.row = w + 1, h + 1
				return a, 0, 0
			end
		end
		local a = newAtlas()
		a.x, a.row = w + 1, h + 1
		return a, 0, 0
	end
	local function found(img)   -- the picture it's in, and where
		if img._held then return img, 0, 0 end
		local s = img._slot
		if s and s.ver == img._ver and s.epoch == s.a.epoch then s.a.used = frameN; return s.a, s.x, s.y end
		local w, h = img._w, img._h
		if s and s.ver ~= img._ver or img._moving then
			img._slot = nil
			-- it changes: a copy of how it is now, that nothing else on the screen's using
			img._moving = true
			local l = img._snaps
			if not l then l = {}; img._snaps = l end
			local free
			for _, o in l do
				if o.ver == img._ver then o.c.at = frameN; o.used = frameN; return o.c, 0, 0 end
				if o.used < frameN then free = o end
			end
			if free and (free.c._w ~= w or free.c._h ~= h) then free = nil; table.clear(l) end
			if not free then free = { c = CV.canvasFor(w, h) }; l[#l + 1] = free end
			CV.write(free.c, 0, 0, w, h, CV.pixels(img))
			free.ver, free.used = img._ver, frameN
			return free.c, 0, 0
		end
		if w > 128 or h > 128 then
			if not s then s = { a = img, x = 0, y = 0, epoch = nil }; img._slot = s; if img.epoch then s.epoch = img.epoch end end
			s.ver = img._ver
			return img, 0, 0
		end
		-- (only the part of it there's anything on)
		local buf = CV.pixels(img)
		local x0, y0, x1, y1 = w, h, -1, -1
		for j = 0, h - 1 do for i = 0, w - 1 do
			if readu32(buf, (j * w + i) * 4) >= 16777216 then
				if i < x0 then x0 = i end
				if i > x1 then x1 = i end
				if j < y0 then y0 = j end
				y1 = j
			end
		end end
		if x1 < 0 then x0, y0, x1, y1 = 0, 0, 0, 0 end
		local tw, th = x1 - x0 + 1, y1 - y0 + 1
		if tw < w or th < h then
			local cut = buffer.create(tw * th * 4)
			for j = 0, th - 1 do copy(cut, j * tw * 4, buf, ((y0 + j) * w + x0) * 4, tw * 4) end
			buf = cut
		end
		local a, x, y = room(tw, th)
		CV.write(a, x, y, tw, th, buf)
		a.used = frameN
		img._slot = { a = a, x = x - x0, y = y - y0, ver = img._ver, epoch = a.epoch, x0 = x0, y0 = y0, x1 = x1 + 1, y1 = y1 + 1 }
		return a, x - x0, y - y0
	end

	------------------------------------------------------------ things to put on the screen
	-- Each pool's drawn in order, over the one before it.
	local function pool(name) return { name = name, n = 0 } end
	local lamps, sprites, top, post = pool("lamps"), pool("sprites"), pool("top"), pool("post")
	lots[1].top = top
	for i = 2, LOTS do lots[i].top = pool("top" .. i) end
	local shine = pool("bloom")
	local halo, backhalo = pool("halo"), pool("backhalo")
	local veil, marks = pool("veil"), pool("marks")
	local POOLS = { lamps, marks, backhalo, sprites, halo, top, lots[2].top, shine, lots[3].top, lots[4].top, post, veil }
	local uipics = pool("uipics")
	local function item(p)
		local n = p.n + 1
		p.n = n
		local o = p[n]
		if not o then o = {}; p[n] = o end
		return o
	end
	local NOTHING = {}
	-- (one that's going to be wanted in a moment: see flips.luau)
	if backend.warm then function S.warm(img) backend.warm((found(img))) end end
	-- part of a picture, by the way (a, b, c, d, e, f) has it
	local function putImage(p, img, sx, sy, sw, sh, a, b, c, d, e, f, alpha)
		local atlas, ax, ay = found(img)
		local cut = img._slot
		if cut and cut.x0 and atlas ~= img then
			local x0, y0, x1, y1 = max(sx, cut.x0), max(sy, cut.y0), min(sx + sw, cut.x1), min(sy + sh, cut.y1)
			if x0 >= x1 or y0 >= y1 then return NOTHING end
			e += a * (x0 - sx) + c * (y0 - sy)
			f += b * (x0 - sx) + d * (y0 - sy)
			sx, sy, sw, sh = x0, y0, x1 - x0, y1 - y0
		end
		local o = item(p)
		o.img, o.rx, o.ry, o.rw, o.rh, o.alpha, o.r, o.g, o.b, o.fx = atlas, ax + sx, ay + sy, sw, sh, alpha, 1, 1, 1, img._fx
		if b == 0 and c == 0 then
			local x0, x1, y0, y1 = e, e + a * sw, f, f + d * sh
			if x0 > x1 then x0, x1 = x1, x0; o.rx += sw; o.rw = -sw end
			if y0 > y1 then y0, y1 = y1, y0; o.ry += sh; o.rh = -sh end
			o.x, o.y, o.w, o.h, o.turn = (x0 + x1) / 2, (y0 + y1) / 2, x1 - x0, y1 - y0, 0
		else
			local kx = sqrt(a * a + b * b)
			local ky = (a * d - b * c) / kx
			o.x, o.y = e + (a * sw + c * sh) / 2, f + (b * sw + d * sh) / 2
			o.w, o.h, o.turn = kx * sw, abs(ky) * sh, math.deg(atan2(b, a))
			if ky < 0 then o.ry += sh; o.rh = -sh end
		end
		return o
	end
	local function putRect(p, x, y, w, h, turn, col, alpha)   -- (x, y): its middle
		local o = item(p)
		o.img, o.x, o.y, o.w, o.h, o.turn, o.alpha = false, x, y, w, h, turn, alpha
		o.r, o.g, o.b = col[1] / 255, col[2] / 255, col[3] / 255
		return o
	end
	-- the lot for a picture of its own: (cx, cy) its middle, w by h, turned by (co, si)
	local function lotFor(cx, cy, w, h, co, si)
		local n = 2
		local thin = h / 2 + 2
		local long = w / 2
		local steps = 0
		if h > 64 or si == 0 then
			local ex, ey = abs(co) * w / 2 + abs(si) * h / 2, abs(si) * w / 2 + abs(co) * h / 2
			local u0, v0, u1, v1 = max(0, (cx - ex) // 32), max(0, (cy - ey) // 32), min((cx + ex) // 32, 40), min((cy + ey) // 32, 40)
			if mixed then for v = v0, v1 do for u = u0, u1 do local q = cells[v * 64 + u]; if q and q > n then n = q end end end end
			n = n // 2
			for v = v0, v1 do for u = u0, u1 do cells[v * 64 + u] = n * 2 + 1 end end
		else
			steps = ceil(w / 24)
			for pass = 1, 2 do
				for i = 0, steps do
					local t = -long + w * i / steps
					local x, y = cx + co * t, cy + si * t
					for v = max(0, (y - thin) // 32), min((y + thin) // 32, 40) do for u = max(0, (x - thin) // 32), min((x + thin) // 32, 40) do
						if pass == 1 then local q = cells[v * 64 + u]; if q and q > n then n = q end else cells[v * 64 + u] = n * 2 + 1 end
					end end
				end
				if pass == 1 then n = n // 2 end
			end
		end
		mixed = true
		return lots[n]
	end
	local function plain(self, op) return (op == "source-over" or op == "lighter") and not self._clip and self.filter == "none" end
	local function rectInto(p, self, x, y, w, h)
		local col = CV.colour(self.fillStyle)
		local alpha = col[4] * min(1, self.globalAlpha)
		if not (alpha > 0) then return true end
		local a, b, c, d = self._a, self._b, self._c, self._d
		local cx, cy = self._e + a * (x + w / 2) + c * (y + h / 2), self._f + b * (x + w / 2) + d * (y + h / 2)
		if not (cx == cx and cy == cy) then return true end
		putRect(p, cx, cy, abs(w) * sqrt(a * a + b * b), abs(h) * sqrt(c * c + d * d), if b == 0 and c == 0 then 0 else math.deg(atan2(b, a)), col, alpha)
		return true
	end

	------------------------------------------------------------ what the drawing goes to, in each part of a frame
	local wall = nil        -- { img, e, f, k }: the level, where it was asked for
	local dots = 0
	local cur = nil
	-- (a canvas's hooks: asked first; true if they've seen to it)
	local function imageHook(self, img, sx, sy, sw, sh, a, b, c, d, e, f, alpha, op)
		if img._w * img._h >= 300000 and phase == "under" then wall = { img = img, e = e, f = f, k = a }; return true end
		if not plain(self, op) then return false end
		if phase == "back" then   -- (fainter, turned or stretched: for the graphics card to do, behind the rest of what's at the back)
			if not img._fine and alpha > 0.99 or backhalo.n >= 300 then return false end
			putImage(backhalo, img, sx, sy, sw, sh, a, b, c, d, e, f, alpha)
			return true
		end
		if phase == "under" then
			if marks.n >= 300 or op == "lighter" then return false end
			putImage(marks, img, sx, sy, sw, sh, a, b, c, d, e, f, alpha)
			return true
		end
		local fine = img._fine or img.res ~= nil and img.res > 1 or abs(a) < 0.99 and b == 0 and c == 0 or alpha < 0.99 and img._pale
		if phase == "sprites" then if op == "lighter" then return false end putImage(sprites, img, sx, sy, sw, sh, a, b, c, d, e, f, alpha)
		elseif phase == "post" then if op == "lighter" or post.n > 700 then return false end putImage(post, img, sx, sy, sw, sh, a, b, c, d, e, f, alpha)
		elseif phase == "lit" then if sprites.n > 2400 or op == "lighter" and not fine then return false end putImage(sprites, img, sx, sy, sw, sh, a, b, c, d, e, f, alpha)
		elseif phase == "glow" then
			if not fine and b == 0 and c == 0 and a == 1 and d == 1 and sw * sh <= 1200 and img._inBuf and img._buf and not img._big and sx % 1 == 0 and sy % 1 == 0 and sw % 1 == 0 and sh % 1 == 0 then
				dab(over(floor(e + 0.5), floor(f + 0.5), floor(e + 0.5) + sw - 1, floor(f + 0.5) + sh - 1).dots, img, sx, sy, sw, sh, floor(e + 0.5), floor(f + 0.5), alpha, op)
				return true
			end
			if op == "lighter" and not fine and b == 0 or not fine and (b == 0 or img._w * img._h > 20000) or top.n > 700 then return false end
			local p = halo
			if not img._under then
				local k = sqrt(a * a + b * b)
				p = lotFor(e + (a * sw + c * sh) / 2, f + (b * sw + d * sh) / 2, k * sw, sqrt(c * c + d * d) * sh, a / k, b / k).top
			end
			putImage(p, img, sx, sy, sw, sh, a, b, c, d, e, f, alpha)
		else return false end
		return true
	end
	-- a round patch of light, from what it was asked for as: a gradient round one point that's gone by its edge
	local lights, lightN = {}, 0
	local tints, tinted, lightAt = {}, {}, nil
	local fars, ramp, wides = {}, {}, {}
	-- one over the whole screen (its edges going dark): the same, for the shape of the screen
	local function wide(self, g, p)
		local n, W, H, N, most = #g, screen.width, screen.height, 64, 0
		for i = 1, n do most = max(most, g[i][5]) end
		if most <= 0 then return true end
		local key = table.concat({ W, H, floor(g.x0), floor(g.y0), floor(g.r0), floor(g.x1), floor(g.y1), floor(g.r1) }, ",")
		for i = 1, n do local s = g[i]; key ..= "," .. floor(s[1] * 32 + 0.5) .. "," .. (s[2] * 65536 + s[3] * 256 + s[4]) .. "," .. floor(s[5] / most * 16 + 0.5) end
		local img = wides[key]
		if not img then
			local buf = buffer.create(N * N * 4)
			local r0, r1 = g.r0, g.r1
			for j = 0, N - 1 do for i = 0, N - 1 do
				local x, y = (i + 0.5) / N * W - g.x0, (j + 0.5) / N * H - g.y0
				local r, gg, b, al = CV.gradAt(g, max(0, min(1, (sqrt(x * x + y * y) - r0) / (r1 - r0))))
				buffer.writeu32(buf, (j * N + i) * 4, floor(r + 0.5) + floor(gg + 0.5) * 256 + floor(b + 0.5) * 65536 + floor(al / most * 255 + 0.5) * 16777216)
			end end
			if S.wideN > 60 then table.clear(wides); S.wideN = 0 end
			S.wideN += 1
			img = CV.fromBuffer(N, N, buf)
			wides[key] = img
		end
		putImage(p, img, 0, 0, N, N, (W + 4) / N, 0, 0, (H + 4) / N, -2, -2, most * min(1, self.globalAlpha))
		return true
	end
	S.wideN = 0
	-- Lights over one another add up in the original, to white; pictures over one another don't. So it's worked out here what
	-- they'd come to where they're together, and what's missing goes over them at the end: one more round light for each lot.
	local blooms, bloomN, bloomPic = {}, 0, nil
	local function gather(cx, cy, r, s, alpha)
		local al = s[5] * alpha
		if al < 0.05 then return end
		local o
		for i = 1, bloomN do
			local q = blooms[i]
			local dx, dy, far = q.x - cx, q.y - cy, max(q.big, r) * 0.45
			if dx * dx + dy * dy < far * far then o = q break end
		end
		if not o then
			if bloomN >= 40 then return end
			bloomN += 1
			o = blooms[bloomN]
			if not o then o = {}; blooms[bloomN] = o end
			o.x, o.y, o.n, o.k, o.rk, o.big, o.xk, o.yk = cx, cy, 0, 0, 0, 0, 0, 0
			o.r, o.g, o.b, o.R, o.G, o.B = 30, 34, 34, 30, 34, 34      -- (about what's behind)
		end
		o.n += 1
		o.k += al; o.rk += al * r; o.xk += al * cx; o.yk += al * cy
		if r > o.big then o.big = r end
		o.r += al * s[2]; o.g += al * s[3]; o.b += al * s[4]
		o.R += (s[2] - o.R) * al; o.G += (s[3] - o.G) * al; o.B += (s[4] - o.B) * al
	end
	local function bloom()
		if bloomN > 0 and not bloomPic then
			local N = 48
			local buf = buffer.create(N * N * 4)
			for j = 0, N - 1 do for i = 0, N - 1 do
				local u, v = (i + 0.5) / N * 2 - 1, (j + 0.5) / N * 2 - 1
				local k = max(0, 1 - sqrt(u * u + v * v))
				buffer.writeu32(buf, (j * N + i) * 4, 16777215 + floor(k * k * (3 - 2 * k) * 255 + 0.5) * 16777216)
			end end
			bloomPic = CV.fromBuffer(N, N, buf)
		end
		for i = 1, bloomN do
			local o = blooms[i]
			-- (as it'd be a little way out from the middle, where most of it is)
			local tr, tg, tb = 30 + (o.r - 30) * 0.45, 34 + (o.g - 34) * 0.45, 34 + (o.b - 34) * 0.45
			o.R, o.G, o.B = 30 + (o.R - 30) * 0.75, 34 + (o.G - 34) * 0.75, 34 + (o.B - 34) * 0.75
			local dr, dg, db = min(255, tr) - o.R, min(255, tg) - o.G, min(255, tb) - o.B
			local most = max(dr, dg, db)
			if o.n > 1 and most > 6 then
				local al = min(0.85, most / 255 * 1.15)
				local r, x, y = o.rk / o.k * (0.9 + 0.35 * min(1, max(0, (max(tr, tg, tb) - 110) / 210))), o.xk / o.k, o.yk / o.k
				local s = r * 2 / 48
				local p = putImage(halo, bloomPic, 0, 0, 48, 48, s, 0, 0, s, x - r, y - r, al)
				local q = putImage(shine, bloomPic, 0, 0, 48, 48, s, 0, 0, s, x - r, y - r, al * al * 0.35)      -- (some of it over what's there, as light is)
				q.r, q.g, q.b = min(1, tr / 255), min(1, tg / 255), min(1, tb / 255)
				p.r, p.g, p.b = max(0, min(1, (o.R + dr / al) / 255)), max(0, min(1, (o.G + dg / al) / 255)), max(0, min(1, (o.B + db / al) / 255))
			end
		end
		bloomN = 0
	end
	local function haloHook(self, g, x, y, w, h)
		local p = if phase == "glow" then halo elseif phase == "back" or phase == "under" then backhalo else nil
		if not p or p.n >= 300 or g.linear or self._clip then return false end
		local n, r1, x0, y0 = #g, g.r1, g.x0, g.y0
		if n >= 2 and x <= 0 and y <= 0 and w >= screen.width and h >= screen.height and self._a == 1 and self._d == 1 and self._b == 0 then return wide(self, g, p) end
		if n < 2 or not (r1 > 0.5) or x0 ~= g.x1 or y0 ~= g.y1 or g[n][5] > 0.01 or g.r0 >= r1 then return false end
		if x > x0 - r1 + 1.5 or y > y0 - r1 + 1.5 or x + w < x0 + r1 - 1.5 or y + h < y0 + r1 - 1.5 then return false end
		local a, d = self._a, self._d
		local b, c = self._b, self._c
		local cx, cy, rx, ry = self._e + a * x0 + c * y0, self._f + b * x0 + d * y0, (abs(a) + abs(c)) * r1, (abs(b) + abs(d)) * r1
		if cx + rx < 0 or cy + ry < 0 or cx - rx > screen.width or cy - ry > screen.height then return true end
		local img, most = g._halo, g._most
		if not img then
			most = 0
			for i = 1, n do most = max(most, g[i][5]) end
			if most <= 0 then return true end
			local hole = floor(g.r0 / r1 * 32 + 0.5)
			local lift = if self.globalCompositeOperation == "lighter" then floor(min(1, most * self.globalAlpha) * 4 + 0.5) / 4 else 0
			local key = hole .. "+" .. lift
			for i = 1, n do local s = g[i]; key ..= "," .. floor(s[1] * 32 + 0.5) .. "," .. (s[2] * 65536 + s[3] * 256 + s[4]) .. "," .. floor(s[5] / most * 16 + 0.5) end
			img = lights[key]
			if not img then
					-- (every pixel as far from the middle as it is, worked out once: a picture's a look down a list of 128 colours)
					local N = if hole > 0 and r1 > 40 then 96 else 48
					local far = fars[N]
					if not far then
						far = buffer.create(N * N)
						for j = 0, N - 1 do for i = 0, N - 1 do
							local u, v = (i + 0.5) / N * 2 - 1, (j + 0.5) / N * 2 - 1
							buffer.writeu8(far, j * N + i, min(128, floor(sqrt(u * u + v * v) * 128)))
						end end
						fars[N] = far
					end
				local like = { r0 = hole / 32, r1 = 1, x0 = 0, y0 = 0, x1 = 0, y1 = 0 }
				for i = 1, n do local s = g[i]; like[i] = { floor(s[1] * 32 + 0.5) / 32, s[2], s[3], s[4], floor(s[5] / most * 16 + 0.5) / 16 } end
				local buf = buffer.create(N * N * 4)
					for i = 0, 127 do
						local r, gg, bb, al = CV.gradAt(like, ((i + 0.5) / 128 - like.r0) / (1 - like.r0))
						-- (light adds to light: where it's strongest it goes towards white, as it does when it's added)
						local up = (al * lift) ^ 2 * 0.6
						r += (255 - r) * up; gg += (255 - gg) * up; bb += (255 - bb) * up
						ramp[i] = floor(r + 0.5) + floor(gg + 0.5) * 256 + floor(bb + 0.5) * 65536 + floor(al * 255 + 0.5) * 16777216
					end
					ramp[128] = 0
					for i = 0, N * N - 1 do buffer.writeu32(buf, i * 4, ramp[buffer.readu8(far, i)]) end
				if lightN > 400 then lights, lightN = {}, 0 end
				img = CV.fromBuffer(N, N, buf)
				lights[key] = img
				lightN += 1
			end
			g._halo, g._most = img, most
		end
		if p == halo and self.globalCompositeOperation == "lighter" then gather(cx, cy, max(rx, ry), g[1], min(1, self.globalAlpha)) end
		local N = img._w
		local s = r1 * 2 / N
		putImage(p, img, 0, 0, N, N, a * s, b * s, c * s, d * s, cx - (a + c) * r1, cy - (b + d) * r1, most * min(1, self.globalAlpha))
		return true
	end
	local function rectHook(self, x, y, w, h)
		local style = self.fillStyle
		if type(style) == "table" then return haloHook(self, style, x, y, w, h) end
		if w <= 4 and h <= 4 and w > 0 and h > 0 and (phase == "lit" or phase == "glow" or phase == "under") and self._b == 0 and self._c == 0 and not self._clip then
			local op, a, d = self.globalCompositeOperation, self._a, self._d
			if (op == "source-over" or op == "lighter") and a > 0 and d > 0 and a <= 2 and d <= 2 then
				local col = CV.colour(style)
				local al = col[4] * min(1, self.globalAlpha)
				local x0, y0 = a * x + self._e, d * y + self._f
				local x1, y1 = x0 + a * w, y0 + d * h
				if not (al > 0 and x0 == x0 and y0 == y0) then return true end
				local X0, Y0, X1, Y1 = floor(x0 + 0.5), floor(y0 + 0.5), floor(x1 + 0.5), floor(y1 + 0.5)
				if X0 == X1 then X0 = floor((x0 + x1) / 2); X1 = X0 + 1; al *= x1 - x0 end
				if Y0 == Y1 then Y0 = floor((y0 + y1) / 2); Y1 = Y0 + 1; al *= y1 - y0 end
				if phase == "glow" then speck(overAt(max(0, X0), max(0, Y0)), X0, Y0, X1, Y1, col, al, op)
				else
					-- (in the light where it is, to the nearest 16)
					local id = X0 // 16 * 256 + Y0 // 16
					local t = tints[id]
					if not t then
						t = { lightAt((X0 // 16 * 16 + 8 - self._e) / a, (Y0 // 16 * 16 + 8 - self._f) / d) }
						tints[id] = t
					end
					tinted[1], tinted[2], tinted[3] = floor(col[1] * t[1] + 0.5), floor(col[2] * t[2] + 0.5), floor(col[3] * t[3] + 0.5)
					speck(if phase == "lit" then litdots else underdots, X0, Y0, X1, Y1, tinted, al, "source-over")
				end
				return true
			end
		end
		if phase == "under" and not wall and w >= screen.width and h >= screen.height then return true end   -- (the screen wiped before the level's drawn)
		local p = if phase == "sprites" then sprites elseif phase == "post" then post else nil
		if not p or type(self.fillStyle) == "table" or self.globalCompositeOperation ~= "source-over" or not plain(self, "source-over") then return false end
		if dots > 160 then return false end
		dots += 1
		return rectInto(p, self, x, y, w, h)
	end
	-- a straight line of one colour: at the screen's own fineness
	local function strokeHook(self)
		if phase ~= "glow" or type(self.strokeStyle) == "table" or not plain(self, self.globalCompositeOperation) or top.n > 400 then return false end
		local s = self._path[1]
		if #self._path ~= 1 or #s ~= 4 then return false end
		local dx, dy = s[3] - s[1], s[4] - s[2]
		local w = self.lineWidth * sqrt(abs(self._a * self._d - self._b * self._c))
		local l = sqrt(dx * dx + dy * dy) + (if self.lineCap == "butt" then 0 else w)
		if not (l > 0 and l < 4000 and w > 0) then return true end
		local col = CV.colour(self.strokeStyle)
		putRect(lotFor((s[1] + s[3]) / 2, (s[2] + s[4]) / 2, l, w, dx / l, dy / l).top, (s[1] + s[3]) / 2, (s[2] + s[4]) / 2, l, w, math.deg(atan2(dy, dx)), col, col[4] * min(1, self.globalAlpha))
		return true
	end
	-- (the whole screen: colour drained out of it, or a colour laid over it)
	local wash = { grey = 0, r = 1, g = 1, b = 1 }
	local function washHook(self, op, col, a)
		if op == "saturation" then wash.grey = max(wash.grey, a) return true end
		if op == "multiply" then
			wash.r *= 1 - a + col[1] / 255 * a; wash.g *= 1 - a + col[2] / 255 * a; wash.b *= 1 - a + col[3] / 255 * a
			return true
		end
		return false
	end
	for _, c in layers do c._image, c._rect, c._stroke, c._wash = imageHook, rectHook, strokeHook, washHook end
	glow._place = function(x0, y0, x1, y1) return over(x0, y0, x1 - 1, y1 - 1).glow end

	------------------------------------------------------------ the hud: what was drawn on it last time, and is it the same now?
	local tape, tapeN, was = {}, 0, 0
	local dirty = true
	local pen = setmetatable({ canvas = hud }, CTX)
	pen:_reset()
	local FIELDS = { "globalAlpha", "globalCompositeOperation", "imageSmoothingEnabled", "filter", "_a", "_b", "_c", "_d", "_e", "_f", "_clip", "fillStyle", "strokeStyle", "lineWidth", "lineCap", "lineJoin" }
	local function sameStyle(a, b)
		if a == b then return true end
		if type(a) ~= "table" or type(b) ~= "table" or #a ~= #b then return false end
		if a.x0 ~= b.x0 or a.y0 ~= b.y0 or a.x1 ~= b.x1 or a.y1 ~= b.y1 or a.r0 ~= b.r0 or a.r1 ~= b.r1 then return false end
		for i, s in ipairs(a) do local t = b[i]; for k = 1, 5 do if s[k] ~= t[k] then return false end end end
		return true
	end
	local function samePath(a, b)
		if #a ~= #b then return false end
		for i, s in ipairs(a) do
			local t = b[i]
			if #s ~= #t or s.closed ~= t.closed then return false end
			for k = 1, #s do if s[k] ~= t[k] then return false end end
		end
		return true
	end
	local raw = { fillRect = Ctx.fillRect, drawImage = Ctx.drawImage, fill = Ctx.fill, stroke = Ctx.stroke, clearRect = Ctx.clearRect }
	local function act(r)
		for i, k in FIELDS do pen[k] = r[i] end
		pen._clip = r[11] or nil
		if r.path then pen._path = r.path end
		raw[r.kind](pen, r[17], r[18], r[19], r[20], r[21], r[22], r[23], r[24], r[25])
	end
	local function redo()
		dirty = true
		S.stats.hud += 1
		wipe(hud)
	end
	local function note(kind, self, ...)
		tapeN += 1
		local r = tape[tapeN]
		local path = if kind == "fill" or kind == "stroke" then self._path else nil
		local n = select("#", ...)
		if not dirty then
			local same = r ~= nil and tapeN <= was and r.kind == kind and r.n == n
			if same then
				for i = 1, 11 do if (self[FIELDS[i]] or false) ~= r[i] then same = false break end end
				if same and kind ~= "drawImage" then
					same = sameStyle(self.fillStyle, r[12]) and (kind ~= "stroke" or sameStyle(self.strokeStyle, r[13]) and self.lineWidth == r[14] and self.lineCap == r[15])
				end
				if same then for i = 1, n do if (select(i, ...)) ~= r[16 + i] then same = false break end end end
				if same and kind == "drawImage" then same = (...)._ver == r.ver end
				if same and path then same = samePath(path, r.path) end
			end
			if same then return end
			if S.debug then print("hud", tapeN, kind, r and r.kind, r and r.n, n, r and r[17], type((...)) == "table" and (...)._ver, r and r.ver, select(2, ...), "was", r and r[18], r and r[19], self.fillStyle, r and r[12]) end
			redo()
			for i = 1, tapeN - 1 do act(tape[i]) end
		end
		if not r then r = {}; tape[tapeN] = r end
		r.kind, r.n = kind, n
		for i, k in FIELDS do r[i] = self[k] or false end
		for i = 1, 9 do r[16 + i] = nil end
		for i = 1, n do r[16 + i] = (select(i, ...)) end
		r.path = path
		if kind == "drawImage" then local img = ...; CV.ready(img); r.ver = img._ver end
		act(r)
	end
	local recorder = setmetatable({}, { __index = Ctx })
	-- (a colour over the whole screen before anything else: on its own, so that its coming and going doesn't have all of it drawn again)
	local function veiled(self, x, y, w, h)
		return tapeN <= 1 and veil.n < 4 and x <= 0 and y <= 0 and w >= screen.width and h >= screen.height and type(self.fillStyle) == "string" and self.globalCompositeOperation == "source-over"
			and self._a == 1 and self._d == 1 and not self._clip and rectInto(veil, self, -2, -2, w + 4, h + 4)
	end
	-- What's on it is mostly boxes, words and pictures: each a thing of Roblox's own (see gui.luau: B.ui), as sharp as the
	-- screen is, and only touched when it changes. In the order they're drawn, over what's left for the canvas (lines, rings).
	local uis = { n = 0 }
	local unit, PX = 1, CV.pixels2
	local function uiItem(kind)
		local n = uis.n + 1
		uis.n = n
		local o = uis[n]
		if not o then o = {}; uis[n] = o end
		o.kind = kind
		return o
	end
	local CLEAR = { 0, 0, 0, 0 }
	local function straight(self) return self._b == 0 and self._c == 0 and not self._clip and self.globalCompositeOperation == "source-over" and self.filter == "none" end
	local function uiBox(self, x, y, w, h, fill, radius, line, lw)
		local a, d = self._a, self._d
		if w < 0 then x += w; w = -w end
		if h < 0 then y += h; h = -h end
		if not (w > 0 and h > 0) then return end
		local ga = min(1, self.globalAlpha)
		local f = if fill then CV.colour(fill) else CLEAR
		local l = if line then CV.colour(line) else CLEAR
		if not (f[4] * ga > 0) and not (l[4] * ga > 0) then return end
		local o = uiItem("box")
		o.x, o.y, o.w, o.h = self._e + a * x, self._f + d * y, w * a, h * d
		o.r, o.g, o.b, o.a = f[1] / 255, f[2] / 255, f[3] / 255, f[4] * ga
		-- its corners, in steps: R of them, each P of the screen's pixels; t: the line round it, how many thick
		local K = backend.scale()
		local px = unit * K
		if not backend.fine then px = max(1, floor(px + 0.5)) end
		local rad, short = (radius or 0) * a, min(o.w, o.h)
		o.P, o.R, o.round = px, 0, false
		if rad > 0 then
			if abs(o.w - o.h) < 0.6 * unit and rad > o.w / 2 - 0.6 * unit and short * K / px >= 3 then
				o.R, o.round = floor((short * K / px - 1) / 2 + 0.5), true
				local was = o.w
				o.w = (2 * o.R + 1) * px / K; o.h = o.w
				o.x += (was - o.w) / 2; o.y += (was - o.h) / 2
			else
				o.R = max(0, min(2, floor(rad * K / px * 0.45 + 0.6), floor((short * K / px - 1) / 2)))
			end
		end
		o.t = if l[4] * ga > 0 then min(4, max(1, floor((lw or 1) * a * K / px + 0.5))) else 0
		o.lr, o.lg, o.lb, o.la = l[1] / 255, l[2] / 255, l[3] / 255, l[4] * ga
	end
	local function onHud(c) return phase == "hud" and c == ctx and straight(ctx) end
	-- a box with round corners (or an edge); words: `size` as tall as its capitals are, (x, y) their top left (or middle, or right)
	function G.hostBox(_, c, x, y, w, h, fill, radius, line, lw)
		if not onHud(c) then return false end
		uiBox(c, x, y, w, h, fill, radius, line, lw)
		return true
	end
	-- how big a pixel of the screens' is (the game's pixels)
	function G.hostUnit(_, u) unit = u end
	function G.hostTextWidth(_, text, size, weight)
		if not PX.can() then return nil end
		local rows, pix = PX.fit(size * backend.scale(), backend.fine)
		return PX.width(string.upper(text), rows) * pix / backend.scale()
	end
	function G.hostText(_, c, text, x, y, size, color, align, weight, edge)
		if not PX.can() or not onHud(c) then return false end
		local col = CV.colour(color)
		local ga = col[4] * min(1, c.globalAlpha)
		if text == "" or not (ga > 0) then return true end
		text = string.upper(text)
		local K = backend.scale()
		local rows, pix = PX.fit(size * c._d * K, backend.fine)
		local s = pix / K
		local w = PX.width(text, rows) * s
		if not (w > 0) then return true end
		local left = c._e + c._a * x - (if align == "center" then w / 2 elseif align == "right" then w else 0)
		local top = c._f + c._d * (y + size / 2) - rows * s / 2
		local e = if edge then 1 else 0
		local pic = PX.text(text, rows, edge)
		CV.ready(pic)
		if not backend.fine then left, top = floor(left * K + 0.5) / K, floor(top * K + 0.5) / K end
		local o = putImage(uipics, pic, 0, 0, pic._w, pic._h, s, 0, 0, s, left - e * s, top - e * s, ga)
		if o ~= NOTHING then
			o.r, o.g, o.b = col[1] / 255, col[2] / 255, col[3] / 255
			uiItem("img").pic = o
		end
		return true
	end
	for kind in raw do recorder[kind] = function(self, ...) if kind == "drawImage" and (...)._route or kind == "fillRect" and veiled(self, ...) then return end note(kind, self, ...) end end
	local noteRect, noteImage = recorder.fillRect, recorder.drawImage
	function recorder.fillRect(self, x, y, w, h)
		if type(self.fillStyle) ~= "string" or not straight(self) or veiled(self, x, y, w, h) then return noteRect(self, x, y, w, h) end
		uiBox(self, x, y, w, h, self.fillStyle)
	end
	function recorder.drawImage(self, img, x, y, w, h, dx, dy, dw, dh)
		if img._route or not straight(self) then return noteImage(self, img, x, y, w, h, dx, dy, dw, dh) end
		CV.ready(img)
		local sx, sy, sw, sh = 0, 0, img._w, img._h
		if dy ~= nil then sx, sy, sw, sh = x, y, w, h; x, y, w, h = dx, dy, dw, dh end
		w, h = w or sw, h or sh
		if sx < 0 or sy < 0 or sx + sw > img._w or sy + sh > img._h then   -- (only what there is of it)
			local x0, y0, x1, y1 = max(0, sx), max(0, sy), min(img._w, sx + sw), min(img._h, sy + sh)
			if x1 <= x0 or y1 <= y0 then return end
			x += (x0 - sx) * w / sw; y += (y0 - sy) * h / sh
			w, h = (x1 - x0) * w / sw, (y1 - y0) * h / sh
			sx, sy, sw, sh = x0, y0, x1 - x0, y1 - y0
		end
		if sw <= 0 or sh <= 0 then return end
		local o = putImage(uipics, img, sx, sy, sw, sh, self._a * w / sw, 0, 0, self._d * h / sh, self._e + self._a * x, self._f + self._d * y, min(1, self.globalAlpha))
		if o ~= NOTHING then uiItem("img").pic = o end
	end
	local HUDCTX = { __index = recorder, class = CTX.class }

	------------------------------------------------------------ light
	local walls = {}        -- [the level's picture] = its squares
	local soft = nil        -- a soft round patch
	local function patchOfLight()
		if soft then return soft end
		local n = 64
		local buf = buffer.create(n * n * 4)
		for y = 0, n - 1 do for x = 0, n - 1 do
			local dx, dy = (x + 0.5) / n * 2 - 1, (y + 0.5) / n * 2 - 1
			buffer.writeu32(buf, (y * n + x) * 4, 16777215 + floor(max(0, 1 - sqrt(dx * dx + dy * dy)) * 255 + 0.5) * 16777216)
		end end
		soft = CV.fromBuffer(n, n, buf)
		return soft
	end
	local T = 256
	local shown, squared = {}, 0
	-- the wall's square, with the still light and the haze on it (made when it's first seen, and when a lamp goes)
	local function square(level, t, haze)
		local key = t.x .. "," .. t.y
		local s = level[key]
		local hv = if haze then haze.c._ver else -1
		if s and s.light == t.c._ver and s.haze == hv then return s end
		-- (its light's changed: one of them a frame, the others as they were till then)
		if s and squared == frameN then return s end
		squared = frameN
		local src = level.img
		local w, h = min(t.w, src._w - t.x), min(t.h, src._h - t.y)
		if w <= 0 or h <= 0 then return nil end
		local buf, sb = buffer.create(w * h * 4), CV.pixels(src)
		for j = 0, h - 1 do copy(buf, j * w * 4, sb, ((t.y + j) * src._w + t.x) * 4, w * 4) end
		-- (the same canvas again: making one takes as long as all the rest of this)
		local c = s and s.c or CV.canvasFor(w, h)
		c._wall = true      -- (the last thing to go when there's no room: it'd be seen)
		CV.write(c, 0, 0, w, h, buf)
		c._opaque = true
		c:getContext("2d"):_reset()
		local g = c:getContext("2d")
		g.globalCompositeOperation = "multiply"
		g:drawImage(t.c, 0, 0)
		if haze then g.globalCompositeOperation = "lighter"; g:drawImage(haze.c, 0, 0) end
		s = { greyWas = s and (s.grey or s.greyWas), c = c, light = t.c._ver, haze = hv, x = t.x, y = t.y, w = w, h = h }
		level[key] = s
		level.done = false
		return s
	end
	-- the same with no colour in it, for when a skill drains it away
	-- (some rows of it at a time, ahead of when it's wanted; all: now)
	local function greyOf(s, all)
		if s.grey then return s.grey end
		if not all and s.greyWas then all = 24 end
		local n = s.w * s.h * 4
		local buf = s.greyBuf
		if not buf then
			buf = buffer.create(n)
			copy(buf, 0, CV.pixels(s.c), 0, n)
			s.greyBuf, s.greyAt = buf, 0
		end
		local from = s.greyAt
		local to = if type(all) == "number" then min(n, from + all * s.w * 4) else n
		s.greyAt = to
		for p = from, to - 4, 4 do
			local v = readu32(buf, p)
			local l = (77 * (v % 256) + 150 * (v // 256 % 256) + 29 * (v // 65536 % 256)) // 256
			buffer.writeu32(buf, p, l * 65793 + 4278190080)
		end
		if to < n then return s.greyWas end
		local c = s.greyWas or CV.canvasFor(s.w, s.h)
		CV.write(c, 0, 0, s.w, s.h, buf)
		s.grey, s.greyWas, s.greyBuf = c, nil, nil
		return c
	end
	local seen = {}         -- the still light's squares, by where they are
	local dyn, dynN = {}, 0
	local function addLight(x, y, r, rgb, k)
		if not (k > 0.01) then return end
		dynN += 1
		local o = dyn[dynN]
		if not o then o = {}; dyn[dynN] = o end
		local c = CV.colour("rgb(" .. rgb .. ")")
		o.x, o.y, o.r, o.k, o.c = x, y, r, k, c
	end
	local dimR, dimG, dimB = 1, 1, 1
	function lightAt(x, y)
		local r, g, b = dimR, dimG, dimB
		local s = seen[floor(x / T) * 4096 + floor(y / T)]
		if s then
			local px, py = floor(x) - s.x, floor(y) - s.y
			if px >= 0 and py >= 0 and px < s.w and py < s.h then
				local v = readu32(s.buf, (py * s.w + px) * 4)
				r, g, b = v % 256 / 255, v // 256 % 256 / 255, v // 65536 % 256 / 255
			end
		end
		for i = 1, dynN do
			local o = dyn[i]
			local dx, dy = o.x - x, o.y - y
			local d = dx * dx + dy * dy
			if d < o.r * o.r then
				local k = o.k * (1 - sqrt(d) / o.r) / 255
				r += o.c[1] * k; g += o.c[2] * k; b += o.c[3] * k
			end
		end
		return min(1, r), min(1, g), min(1, b)
	end
	-- (called where the light used to be laid over everything: Lights.apply)
	function S.light(lights, r, extra, tilesOf)
		local ox, oy = floor(r.left * r.scale) / r.scale, floor(r.top * r.scale) / r.scale
		local k = r.scale
		dynN = 0
		for _, f in JS.of(lights.flashes) do addLight(f.x, f.y, f.r, f.color, min(1, f.t / f.max) * 1.1) end
		if extra then for _, e in JS.of(extra) do addLight(e.x, e.y, e.r, e.rgb, e.k or 0) end end
		for _, l in JS.of(lights.lamps) do if not l.on then addLight(l.x, l.y, 34, "255, 60, 40", 0.2 + (if l.spark > 0 then 0.5 else 0)) end end
		local d = CV.colour(lights.dim)
		dimR, dimG, dimB = d[1] / 255, d[2] / 255, d[3] / 255
		table.clear(seen)
		table.clear(shown)
		local hazes = {}
		tilesOf("haze", ox, oy, r.viewW + 2, r.viewH + 2, function(t) hazes[t.x * 4096 + t.y] = t end)
		local level = nil
		if wall then
			level = walls[wall.img]
			if not level or level.ver ~= wall.img._ver then
				for img, l in walls do for _, s in l do if type(s) == "table" and s.c then CV.free(s.c); if s.grey or s.greyWas then CV.free(s.grey or s.greyWas) end end end walls[img] = nil end
				level = { img = wall.img, ver = wall.img._ver }
				walls[wall.img] = level
			end
		end
		tilesOf("light", ox, oy, r.viewW + 2, r.viewH + 2, function(t)
			if t.bufVer ~= t.c._ver then t.buf, t.bufVer = CV.pixels(t.c), t.c._ver end
			seen[t.x // T * 4096 + t.y // T] = t
			if level then
				local s = square(level, t, hazes[t.x * 4096 + t.y])
				if s then shown[#shown + 1] = s end
			end
			-- what's been drawn on the canvases so far
			local x0, y0 = floor((t.x - ox) * k + 0.5), floor((t.y - oy) * k + 0.5)
			for _, c in { under, lit } do if c._ver ~= c._clean then
				-- (in squares of 64, only the ones there's something on)
				local cells, w = c._cells, 64 * k
				for j = 0, ceil(t.h / 64) - 1 do for i = 0, ceil(t.w / 64) - 1 do
					local cx, cy = x0 + i * w, y0 + j * w
					local on = false
					for v = max(0, cy // 32), min(c._h - 1, cy + w - 1) // 32 do for u = max(0, cx // 32), min(c._w - 1, cx + w - 1) // 32 do
						if cells[v * 64 + u] then on = true break end
					end if on then break end end
					if on then
						local q = t.parts
						if not q or t.partsVer ~= t.c._ver then q = {}; t.parts, t.partsVer = q, t.c._ver end
						local s = q[j * 4 + i]
						if not s then
							local pw, ph = min(64, t.w - i * 64), min(64, t.h - j * 64)
							local b = buffer.create(pw * ph * 4)
							for l = 0, ph - 1 do copy(b, l * pw * 4, t.buf, ((j * 64 + l) * t.w + i * 64) * 4, pw * 4) end
							s = CV.fromBuffer(pw, ph, b)
							q[j * 4 + i] = s
						end
						CV.shade(c, s, cx, cy, k)
					end
				end end
			end end
		end)
		-- the squares that haven't been seen yet, one at a time, before they are
		if level and squared ~= frameN and not CV.tight() and not level.done and lights._light then
			level.done = true
			for i, t in lights._light do
				if t.c and not level[t.x .. "," .. t.y] then
					local hz
					for _, z in lights._haze or {} do if z.x == t.x and z.y == t.y and #z.lamps > 0 then hz = z; if not z.c then level.done = false; hz = false end end end
					if hz ~= false then square(level, t, hz) end
					level.done = false
					break
				elseif not t.c then level.done = false
				elseif not level[t.x .. "," .. t.y].grey then greyOf(level[t.x .. "," .. t.y], 20); level.done = false break end
			end
		end
		for i = 1, dynN do
			local o = dyn[i]
			local p = putImage(lamps, patchOfLight(), 0, 0, 64, 64, o.r * k / 32, 0, 0, o.r * k / 32, (o.x - o.r - ox) * k, (o.y - o.r - oy) * k, min(0.6, o.k * (if o.r > 250 then 0.35 else 0.55)))
			-- (what it'd do to a wall, that's dark itself: a shade of it, not the light's whole brightness)
			p.r, p.g, p.b = o.c[1] / 460, o.c[2] / 460, o.c[3] / 460
		end
		for _, p in { sprites, marks } do for i = 1, p.n do
			local o = p[i]
			local lr, lg, lb = lightAt(o.x / k + ox, o.y / k + oy)
			o.r *= lr; o.g *= lg; o.b *= lb
		end end
		S.view = { ox = ox, oy = oy, k = k }
	end

	------------------------------------------------------------ a frame
	function G.hostScroll(_, x, y)
		local X, Y = floor(x), floor(y)
		fx, fy = x - X, y - Y
		return { x = X, y = Y }
	end
	local function to(c, meta)
		cur = c
		ctx.canvas = c
		setmetatable(ctx, meta or CTX)
	end
	function G.hostPhase(_, name)
		phase = name
		if name == "start" then
			begun = true
			frameN += 1
			wall = nil
			dots = 0
			wash.grey, wash.r, wash.g, wash.b = 0, 1, 1, 1
			for _, p in POOLS do p.n = 0 end
			for _, c in { under, back, lit, tags } do wipe(c) end
			for _, l in lots do wipe(l.glow); fresh(l.dots) end
			table.clear(cells)
			mixed = false
			table.clear(tints)
			fresh(underdots)
			fresh(litdots)
			if screen.width ~= hud.width or screen.height ~= hud.height then was = 0; wipe(hud) end
			uis.n, uipics.n = 0, 0
			phase = "under"
			to(under)
		elseif name == "sprites" or name == "lit" then to(lit)
		elseif name == "glow" then to(glow)
		elseif name == "back" then to(back)
		elseif name == "post" then dots = 0; to(tags)
		elseif name == "tags" then to(if post.n > 0 then tags else glow)
		elseif name == "hud" then
			tapeN, dirty = 0, false
			ctx._clip = nil
			to(hud, HUDCTX)
		end
	end
	S.phase = function() return phase end
	function S.finish()
		if not begun then return end
		begun = false
		if phase == "hud" and tapeN ~= was then
			-- (fewer things on it than last time)
			if not dirty then redo(); for i = 1, tapeN do act(tape[i]) end end
			for i = tapeN + 1, was do tape[i] = nil end
			was = tapeN
		end
		to(under)
		bloom()
		local stats = S.stats
		stats.sprites = 0
		for _, p in POOLS do stats.sprites += p.n end
		stats.canvases = 0
		backend.begin(fx, fy)
		if backend.ready then
			another()
			for _, c in layers do backend.hold(c) end
		end
		local v = S.view
		if v and wall then
			for i, s in shown do
				local x, y = (s.x - v.ox) * v.k, (s.y - v.oy) * v.k
				local grey = if wash.grey > 0 then greyOf(s) else nil
				backend.wall(i, if grey and wash.grey >= 1 then nil else s.c, grey, wash.grey, x, y, s.w * v.k, s.h * v.k, wash.r, wash.g, wash.b)
			end
			backend.walls(#shown)
		else backend.walls(0) end
		if wash.r < 1 or wash.g < 1 or wash.b < 1 or wash.grey > 0 then
			for _, p in { sprites, lamps, marks } do for i = 1, p.n do local o = p[i]; o.r *= wash.r; o.g *= wash.g; o.b *= wash.b end end
		end
		for _, p in POOLS do backend.pool(p, true) end
		flush(underdots)
		flush(litdots)
		for _, l in lots do flush(l.dots); backend.canvas(l.glow._name, if l.glow._ver ~= l.glow._clean then l.glow else nil, true, 1, 1, 1); backend.canvas(l.dots.c._name, if l.dots.on then l.dots.c else nil, true, 1, 1, 1) end
		for _, c in { under, underdots.c, back, lit, litdots.c, tags } do
			local on = c._ver ~= c._clean
			if c == litdots.c then on = litdots.on elseif c == underdots.c then on = underdots.on end
			if on then stats.canvases += 1 end
			local w = if c == under or c == lit or c == litdots.c or c == underdots.c then wash else nil
			backend.canvas(c._name, if on then c else nil, true, if w then w.r else 1, if w then w.g else 1, if w then w.b else 1)
		end
		backend.canvas(hud._name, if hud._ver ~= hud._clean then hud else nil, false, 1, 1, 1)
		backend.ui(uis)
		stats.ui = uis.n
	end
	S.atlases = atlases
	CV.route = S
	screen._route = true
	return S
end
