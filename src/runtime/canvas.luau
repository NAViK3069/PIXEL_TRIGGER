--!optimize 2
-- The browser's 2D canvas, as much of it as the game uses, on Roblox's EditableImage.
--
-- Every canvas has its pixels in one or both of two places: a buffer (rgba, 4 bytes a pixel), which anything can be
-- drawn into here in Luau, and an EditableImage, which the engine draws into much faster - but only plain things:
-- a rectangle of one colour, one image over another at its own size. Big canvases (the screen, the level's layers)
-- are drawn into by the engine wherever it can do what's asked; little ones by the buffer, and they're sent to the
-- engine once, the first time they're drawn on the screen. A turned, flipped, scaled or see-through copy of an image
-- is made here once and kept (`variant`).
--
-- Without an engine (the tests, run with the luau command) everything's done in buffers.

local floor, ceil, abs, min, max, sqrt, cos, sin, huge = math.floor, math.ceil, math.abs, math.min, math.max, math.sqrt, math.cos, math.sin, math.huge
local band, rshift, lshift, bor = bit32.band, bit32.rshift, bit32.lshift, bit32.bor
local readu32, writeu32, readu8, writeu8, copy = buffer.readu32, buffer.writeu32, buffer.readu8, buffer.writeu8, buffer.copy

return function(JS, G)
	local CV = {}
	local engine = nil          -- { create(w, h) }: set by the host (see host.client.luau)
	local BIG = 40000           -- pixels: canvases from this size on are the engine's
	local frame = 0             -- (for letting go of copies not used for a while)
	local V2, C3 = nil, nil     -- Vector2.new, Color3.fromRGB
	local OVER, ADD, SET, MUL
	CV.stats = { native = 0, soft = 0, made = 0, upload = 0, patch = 0 }
	local stats = CV.stats

	function CV.useEngine(e)
		engine = e
		V2, C3 = Vector2.new, Color3.fromRGB
		OVER, ADD, SET, MUL = Enum.ImageCombineType.BlendSourceOver, Enum.ImageCombineType.Add, Enum.ImageCombineType.Overwrite, Enum.ImageCombineType.Multiply
	end

	------------------------------------------------------------ colours

	local colours, colourN = {}, 0
	local function colour(s)   -- { r, g, b, a (0..1), Color3 }
		local c = colours[s]
		if c then return c end
		local r, g, b, a = 0, 0, 0, 1
		if type(s) ~= "string" then s = "#000000" end
		if string.byte(s) == 35 then
			local n = #s
			if n == 4 then
				r, g, b = tonumber(string.sub(s, 2, 2), 16) or 0, tonumber(string.sub(s, 3, 3), 16) or 0, tonumber(string.sub(s, 4, 4), 16) or 0
				r, g, b = r * 17, g * 17, b * 17
			else
				local v = tonumber(string.sub(s, 2, 7), 16) or 0
				r, g, b = rshift(v, 16), band(rshift(v, 8), 255), band(v, 255)
				if n == 9 then a = (tonumber(string.sub(s, 8, 9), 16) or 255) / 255 end
			end
		else
			local x, y, z, w = string.match(s, "^rgba?%(%s*([%d.e+-]+)[%s,]+([%d.e+-]+)[%s,]+([%d.e+-]+)[%s,/]*([%d.e+-]*)%s*%)")
			if x then
				r, g, b = tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0
				if w ~= "" then a = tonumber(w) or 1 end
			elseif s == "white" then r, g, b = 255, 255, 255
			elseif s == "transparent" then a = 0
			elseif string.find(s, "NaN") then a = 0 end
			r, g, b = max(0, min(255, floor(r + 0.5))), max(0, min(255, floor(g + 0.5))), max(0, min(255, floor(b + 0.5)))
			a = max(0, min(1, a))
		end
		c = { r, g, b, a, if C3 then C3(r, g, b) else nil }
		colourN += 1
		if colourN > 6000 then colours = {}; colourN = 0 end
		colours[s] = c
		return c
	end
	CV.colour = colour

	------------------------------------------------------------ one pixel over another
	-- d: what's there (a word, abgr), then the colour and its alpha, 0..255. Not premultiplied, as canvases read out.

	local function mix(op, d, r, g, b, a)
		local da = rshift(d, 24)
		local dr, dg, db = band(d, 255), band(rshift(d, 8), 255), band(rshift(d, 16), 255)
		if op == "source-over" then
			if a >= 255 or da == 0 then return r + g * 256 + b * 65536 + floor(a + 0.5) * 16777216 end
			if da == 255 then
				local k = a / 255
				return floor(dr + (r - dr) * k + 0.5) + floor(dg + (g - dg) * k + 0.5) * 256 + floor(db + (b - db) * k + 0.5) * 65536 + 4278190080
			end
			local o = a + da * (1 - a / 255)
			if o <= 0 then return 0 end
			local k = a / o
			return floor(dr + (r - dr) * k + 0.5) + floor(dg + (g - dg) * k + 0.5) * 256 + floor(db + (b - db) * k + 0.5) * 65536 + floor(o + 0.5) * 16777216
		elseif op == "lighter" then
			local o = min(255, a + da)
			if o <= 0 then return 0 end
			return min(255, floor((r * a + dr * da) / o + 0.5)) + min(255, floor((g * a + dg * da) / o + 0.5)) * 256 + min(255, floor((b * a + db * da) / o + 0.5)) * 65536 + floor(o + 0.5) * 16777216
		elseif op == "multiply" or op == "color-dodge" or op == "saturation" then
			local xr, xg, xb
			if op == "multiply" then xr, xg, xb = r * dr / 255, g * dg / 255, b * db / 255
			elseif op == "color-dodge" then
				xr = if dr == 0 then 0 elseif r >= 255 then 255 else min(255, dr * 255 / (255 - r))
				xg = if dg == 0 then 0 elseif g >= 255 then 255 else min(255, dg * 255 / (255 - g))
				xb = if db == 0 then 0 elseif b >= 255 then 255 else min(255, db * 255 / (255 - b))
			else   -- the saturation of r, g, b on what's there
				local s = max(r, g, b) - min(r, g, b)
				local mx, mn = max(dr, dg, db), min(dr, dg, db)
				local lum = 0.3 * dr + 0.59 * dg + 0.11 * db
				if mx > mn then xr, xg, xb = (dr - mn) * s / (mx - mn), (dg - mn) * s / (mx - mn), (db - mn) * s / (mx - mn) else xr, xg, xb = 0, 0, 0 end
				local l = lum - (0.3 * xr + 0.59 * xg + 0.11 * xb)
				xr, xg, xb = max(0, min(255, xr + l)), max(0, min(255, xg + l)), max(0, min(255, xb + l))
			end
			local kb = da / 255
			return mix("source-over", d, floor(r + (xr - r) * kb + 0.5), floor(g + (xg - g) * kb + 0.5), floor(b + (xb - b) * kb + 0.5), a)
		elseif op == "destination-out" then
			return band(d, 16777215) + floor(da * (1 - a / 255) + 0.5) * 16777216
		elseif op == "destination-in" then
			return band(d, 16777215) + floor(da * a / 255 + 0.5) * 16777216
		elseif op == "source-atop" then
			local k = a / 255
			return floor(dr + (r - dr) * k + 0.5) + floor(dg + (g - dg) * k + 0.5) * 256 + floor(db + (b - db) * k + 0.5) * 65536 + da * 16777216
		elseif op == "source-in" then
			return r + g * 256 + b * 65536 + floor(a * da / 255 + 0.5) * 16777216
		elseif op == "copy" then
			return r + g * 256 + b * 65536 + floor(a + 0.5) * 16777216
		end
		error("canvas: no " .. tostring(op))
	end
	-- these change what's outside the shape too
	local WHOLE = { copy = true, ["source-in"] = true, ["destination-in"] = true }

	------------------------------------------------------------ what the engine's holding
	-- Roblox gives a game only so much room for EditableImages (64 MB on a computer, less where there's less). So every
	-- one is written down here with whose it is, and when it gets full the ones not drawn for longest go: each can be
	-- made again from its buffer, or from what it was a copy of.
	--   owner: a table with the image in its `img` (or, for a canvas, `_img`) and the frame it was last used in, `at`

	local LIMIT = 6000000          -- pixels (4 bytes each)
	function CV.limit(n) LIMIT = n end
	local owners, total = {}, 0    -- [owner] = pixels
	CV.dropped = nil               -- (told of each image that goes: gui.luau)
	local function drop(o)
		local n = owners[o]
		if not n then return end
		owners[o] = nil
		total -= n
		if CV.dropped then CV.dropped(o._img or o.img) end
		if o._clean and o._clean == o._ver then      -- (one of the screen's layers with nothing on it: nothing to keep)
			o._img:Destroy()
			o._img, o._buf, o._inImg, o._inBuf, o._blank = nil, nil, false, false, true
			if o._dots then o._dots.was0, o._dots.was1 = huge, -1 end
		elseif o._w then
			if not o._inBuf then o._buf = o._img:ReadPixelsBuffer(Vector2.zero, o._img.Size); o._inBuf = true end
			o._img:Destroy()
			o._img, o._inImg = nil, false
		else o.img:Destroy(); o.img = nil end
	end
	-- (Not what's been drawn from in the last few frames, even if that leaves more here than there should be: it's on the
	-- screen, and one made again isn't always there to be seen by the end of the frame. `before`: only when there's no
	-- other way, what was last used before then.)
	local function makeRoom(goal, before, walls)
		local must = before ~= nil     -- (the engine's said no)
		before = before or frame - 4
		local l = {}
		for o in owners do if (o.at or 0) < (if o._wall and not walls then frame - 4 else before) and (not o.pinned or must and o._ver == o._clean) then l[#l + 1] = o end end
		-- (the screen's own layers, with nothing on them just now, only if they must and after the rest: one may be wanted
		-- again in a moment, and wouldn't be there for its first frame)
		table.sort(l, function(a, b)
			if (a.pinned or false) ~= (b.pinned or false) then return not a.pinned end
			return (a.at or 0) < (b.at or 0)
		end)
		for _, o in l do
			if total <= goal then break end
			drop(o)
		end
	end
	-- (room made ahead of its being wanted, a few a frame: all at once it would be a frame lost)
	local going, goingN, goingAt = {}, 0, 0
	local function thin()
		if total < LIMIT * 0.88 then goingN = 0; return end
		if goingAt >= goingN then
			if goingN > 0 and frame % 30 ~= 0 then return end
			going, goingN, goingAt = {}, 0, 0
			-- (the screen's own layers later than the rest: an effect may want one again any moment)
			for o in owners do if (o.at or 0) < (if o.pinned then frame - 1200 else frame - 120) and (not o.pinned or o._ver == o._clean) then goingN += 1; going[goingN] = o end end
			local at = {}
			for _, o in going do at[o] = o.at or 0 end
			table.sort(going, function(a, b) return at[a] < at[b] end)
			return
		end
		local t0, reads = os.clock(), 0
		while goingAt < goingN and total > LIMIT * 0.8 and reads < 2 and os.clock() - t0 < 0.0004 do
			goingAt += 1
			local o = going[goingAt]
			if owners[o] and (o.at or 0) < frame - 120 then
				if o._w and not o._inBuf then reads += 1 end
				drop(o)
			end
		end
	end
	-- (CV.cap: for trying out what happens on a device with room for only so many)
	local function create(w, h)
		if CV.cap and total + w * h > CV.cap then return nil end
		return engine.create(w, h)
	end
	local function take(o, w, h)
		local n = w * h
		if total + n > LIMIT then makeRoom(min(LIMIT * 0.97, LIMIT - n)) end
		local img = create(w, h)
		if not img then   -- (there's less room than we thought)
			LIMIT = max(1500000, min(LIMIT, total * 0.95))
			CV.full = (CV.full or 0) + 1
			makeRoom(min(LIMIT * 0.75, LIMIT - n))
			img = create(w, h)
			if not img then makeRoom(max(0, total - n * 2), frame); img = create(w, h) end
			if not img then makeRoom(max(0, total - n * 2), frame + 1); img = create(w, h) end
			if not img then makeRoom(0, frame + 1); img = create(w, h) end
			if not img then makeRoom(max(0, total - n * 2), frame + 1, true); img = create(w, h) end
			if not img then CV.none = (CV.none or 0) + 1; return nil end
		end
		owners[o] = n
		total += n
		o.at = frame
		return img
	end
	-- (hardly room for what a busy screen takes: whatever can be done with less is)
	function CV.tight() return LIMIT < 3600000 end
	function CV.holding() return total, LIMIT end
	function CV.whose()   -- what's in it: by name or size, how many, how many pixels, how many of them drawn in the last second
		local t = {}
		for o, n in owners do

			local k = o._name or (o._held and "held " or "") .. (o._w or o.w or 0) .. "x" .. (o._h or o.h or 0)
			local e = t[k] or { k, 0, 0, 0 }; t[k] = e
			e[2] += 1; e[3] += n; if (o.at or 0) > frame - 20 then e[4] += n end
		end
		local l = {}
		for _, e in t do l[#l + 1] = e end
		table.sort(l, function(a, b) return a[3] > b[3] end)
		for i, e in l do l[i] = if i <= 40 then string.format("%s: %d, %.2fM, now %.2fM", e[1], e[2], e[3] / 1e6, e[4] / 1e6) else nil end
		return table.concat(l, "\n")
	end

	------------------------------------------------------------ canvases

	local Canvas = {}
	Canvas.__index = Canvas
	local CMT = { __index = Canvas, class = G.HTMLCanvasElement }
	G.HTMLCanvasElement = { prototype = Canvas, name = "HTMLCanvasElement" }
	G.HTMLImageElement = { prototype = {}, name = "HTMLImageElement" }
	CMT.class = G.HTMLCanvasElement
	local Ctx = {}
	local CTX = { __index = Ctx }
	G.CanvasRenderingContext2D = { prototype = Ctx, name = "CanvasRenderingContext2D" }
	CTX.class = G.CanvasRenderingContext2D

	-- width and height are plain fields (the game sets them); `_w`, `_h` are what the pixels are, brought up to date by `ready`
	function CV.new(w, h)
		return setmetatable({ width = w or 300, height = h or 150, _w = -1, _h = -1, _ver = 0, _inBuf = true, _inImg = false }, CMT)
	end
	local function ready(c)
		if c._w == c.width and c._h == c.height then return end
		c._w, c._h = c.width, c.height
		c._ver += 1
		c._variants = nil
		if c._img then c._inBuf = true; drop(c) end
		c._big = engine ~= nil and not c._soft and c._w * c._h >= BIG and c._w <= 1024 and c._h <= 1024
		c._buf = nil
		if c._big then
			c._img = take(c, c._w, c._h)
			if not c._img then c._big = false end
		end
		if not c._big then c._buf = buffer.create(c._w * c._h * 4) end
		c._inBuf, c._inImg = not c._big, c._big
		c._opaque = c._solid or false
		if c._ctx then c._ctx:_reset() end
	end
	CV.ready = ready
	-- its pixels in its buffer, up to date
	local function pixels(c)
		ready(c)
		if c._blank then
			c._buf, c._inBuf = buffer.create(c._w * c._h * 4), true
		elseif not c._inBuf then
			c._buf = c._img:ReadPixelsBuffer(Vector2.zero, c._img.Size)
			c._inBuf = true
		end
		return c._buf
	end
	CV.pixels = pixels
	-- (its buffer's been written in by hand)
	function CV.wrote(c)
		c._ver += 1
		c._inBuf, c._inImg, c._opaque = true, false, c._solid or false
		if c._big then CV.image(c) end
	end
	-- ... and in its EditableImage
	local function image(c)
		ready(c)
		if not c._inImg then
			if not c._img then
				c._img = take(c, c._w, c._h)
				if not c._img then return nil end
			end
			if c._blank and not c._inBuf then c._img:DrawRectangle(Vector2.zero, c._img.Size, Color3.new(), 1, SET)
			else c._img:WritePixelsBuffer(Vector2.zero, c._img.Size, c._buf); stats.upload += 1 end
			c._blank = false
			c._inImg = true
		end
		c.at = frame
		return c._img
	end
	CV.image = image
	function Canvas:getContext(_, opts)
		if opts and opts.alpha == false then self._solid = true end
		ready(self)   -- (now: a canvas getting its pixels later would forget the colour that's been set)
		if not self._ctx then
			self._ctx = setmetatable({ canvas = self }, CTX)
			self._ctx:_reset()
		end
		return self._ctx
	end
	for _, k in { "requestFullscreen", "setPointerCapture", "releasePointerCapture", "focus" } do Canvas[k] = function() end end

	------------------------------------------------------------ drawing into a buffer
	-- buf holds a part of the canvas: its corner at (ox, oy), W wide. All of these have been cut to it already.

	local rowFill = buffer.create(4096 * 4)
	local rowWord = nil
	local function softRect(buf, W, ox, oy, x0, y0, x1, y1, r, g, b, a, op)
		local n = x1 - x0
		if op == "source-over" and a >= 255 or op == "copy" then
			local w = r + g * 256 + b * 65536 + floor(a + 0.5) * 16777216
			if n < 6 then
				for y = y0 - oy, y1 - oy - 1 do
					local p = (y * W + x0 - ox) * 4
					for i = p, p + (n - 1) * 4, 4 do writeu32(buf, i, w) end
				end
				return
			end
			if rowWord ~= w then
				for i = 0, 63 do writeu32(rowFill, i * 4, w) end
				local have = 64
				while have < 4096 do copy(rowFill, have * 4, rowFill, 0, have * 4); have *= 2 end
				rowWord = w
			end
			for y = y0 - oy, y1 - oy - 1 do copy(buf, (y * W + x0 - ox) * 4, rowFill, 0, n * 4) end
			return
		end
		if a <= 0 and not WHOLE[op] then return end
		local was, now = -1, 0
		for y = y0 - oy, y1 - oy - 1 do
			local p = (y * W + x0 - ox) * 4
			for i = p, p + (n - 1) * 4, 4 do
				local d = readu32(buf, i)
				if d ~= was then was = d; now = mix(op, d, r, g, b, a) end
				writeu32(buf, i, now)
			end
		end
	end
	-- a picture (sb, sw wide) at its own size: the part from (sx, sy), n x m, to (x, y)
	local function softBlit(buf, W, ox, oy, sb, sw, sx, sy, x, y, n, m, op)
		if op == "copy" then
			for j = 0, m - 1 do copy(buf, ((y + j - oy) * W + x - ox) * 4, sb, ((sy + j) * sw + sx) * 4, n * 4) end
			return
		end
		local over = op == "source-over"
		for j = 0, m - 1 do
			local p, q = ((y + j - oy) * W + x - ox) * 4, ((sy + j) * sw + sx) * 4
			for i = 0, (n - 1) * 4, 4 do
				local s = readu32(sb, q + i)
				if over and s >= 4278190080 then writeu32(buf, p + i, s)
				elseif s >= 16777216 or op == "destination-in" or op == "source-in" then
					writeu32(buf, p + i, mix(op, readu32(buf, p + i), band(s, 255), band(rshift(s, 8), 255), band(rshift(s, 16), 255), rshift(s, 24)))
				end
			end
		end
	end

	-- Something the engine can't do, on a canvas of its: the part it's in is read out, drawn on here and put back.
	-- f(buf, W, ox, oy)
	local function patch(c, x0, y0, x1, y1, f, why)
		if not c._big then
			f(c._buf, c._w, 0, 0)
			c._inImg = false
			c._ver += 1
			return
		end
		if not c._img then image(c) end
		c.at = frame
		stats.patch += 1
		if CV.why then CV.why("patch", why or "?", (x1 - x0) * (y1 - y0)) end
		local at, size = V2(x0, y0), V2(x1 - x0, y1 - y0)
		local buf = c._img:ReadPixelsBuffer(at, size)
		f(buf, x1 - x0, x0, y0)
		c._img:WritePixelsBuffer(at, size, buf)
		c._inBuf = false
		c._ver += 1
	end

	------------------------------------------------------------ rectangles

	-- (which squares of 32 of a layer have been drawn on)
	-- (and whether with anything but light: `_dark`)
	local function mark(c, x0, y0, x1, y1, op)
		local cells = c._cells
		if op ~= "lighter" then c._dark = true end
		for v = y0 // 32, (y1 - 1) // 32 do for u = x0 // 32, (x1 - 1) // 32 do cells[v * 64 + u] = true end end
	end
	-- a rectangle of one colour, in whole pixels; a is 0..1
	local function rectangle(c, clip, x0, y0, x1, y1, col, a, op)
		if clip then
			if clip.rows then
				for y = max(y0, clip[2]), min(y1, clip[4]) - 1 do
					local r = clip.rows[y]
					if r then for i = 1, #r, 2 do
						local xa, xb = max(x0, r[i]), min(x1, r[i + 1])
						if xa < xb then rectangle(c, nil, xa, y, xb, y + 1, col, a, op) end
					end end
				end
				return
			end
			x0, y0, x1, y1 = max(x0, clip[1]), max(y0, clip[2]), min(x1, clip[3]), min(y1, clip[4])
		end
		if x0 < 0 then x0 = 0 end
		if y0 < 0 then y0 = 0 end
		if x1 > c._w then x1 = c._w end
		if y1 > c._h then y1 = c._h end
		if x0 >= x1 or y0 >= y1 then return end
		if c._cells and op ~= "copy" then mark(c, x0, y0, x1, y1, op) end
		if x0 == 0 and y0 == 0 and x1 == c._w and y1 == c._h and not c._solid then   -- (all of it: is it see-through anywhere now?)
			if a >= 1 and (op == "source-over" or op == "copy") then c._opaque = true elseif op == "copy" then c._opaque = false end
		elseif op == "copy" and a < 1 and not c._solid then c._opaque = false end
		if c._big then
			local how = if op == "source-over" then OVER elseif op == "lighter" and c._opaque then ADD elseif op == "copy" then SET else nil
			if not c._img then image(c) end
			c.at = frame
			if how then
				stats.native += 1
				if how == OVER and a >= 1 then how = SET end
				c._img:DrawRectangle(V2(x0, y0), V2(x1 - x0, y1 - y0), col[5], 1 - a, how)
				c._inBuf = false
				c._ver += 1
				return
			end
			if op == "multiply" and (a >= 1 or c._opaque) then   -- (fainter: by a colour nearer white)
				c._img:DrawRectangle(V2(x0, y0), V2(x1 - x0, y1 - y0), if a >= 1 then col[5] else C3(255 - (255 - col[1]) * a, 255 - (255 - col[2]) * a, 255 - (255 - col[3]) * a), 0, MUL)
				c._inBuf = false
				c._ver += 1
				return
			end
		end
		stats.soft += 1
		patch(c, x0, y0, x1, y1, function(buf, W, ox, oy) softRect(buf, W, ox, oy, x0, y0, x1, y1, col[1], col[2], col[3], a * 255, op) end, CV.why and "rect " .. op)
	end

	------------------------------------------------------------ images

	-- A copy of part of an image, turned, scaled, faded, in a buffer of its own: { buf, w, h, ox, oy } - (ox, oy) is where
	-- its corner goes, from where the part's own corner would. (a, b, c, d): from the part's pixels to the canvas's.
	local function transformed(src, sx, sy, sw, sh, a, b, c, d, alpha, smooth, filter)
		local sb, W, H = pixels(src), src._w, src._h
		local xs0, xs1 = min(0, a * sw, c * sh, a * sw + c * sh), max(0, a * sw, c * sh, a * sw + c * sh)
		local ys0, ys1 = min(0, b * sw, d * sh, b * sw + d * sh), max(0, b * sw, d * sh, b * sw + d * sh)
		local ox, oy = floor(xs0 + 0.5), floor(ys0 + 0.5)
		if b ~= 0 or c ~= 0 then ox, oy = floor(xs0), floor(ys0) end
		local w, h = max(1, ceil(xs1 - 0.5) - ox), max(1, ceil(ys1 - 0.5) - oy)
		if b ~= 0 or c ~= 0 then w, h = ceil(xs1) - ox, ceil(ys1) - oy end
		w, h = min(w, 1024), min(h, 1024)
		local out = buffer.create(w * h * 4)
		local det = a * d - b * c
		if det == 0 then return { buf = out, w = w, h = h, ox = ox, oy = oy } end
		local ia, ib, ic, id = d / det, -b / det, -c / det, a / det
		local straight = b == 0 and c == 0
		for y = 0, h - 1 do
			local py = y + oy + 0.5
			local u, v = ia * (ox + 0.5) + ic * py, ib * (ox + 0.5) + id * py
			local q = y * w * 4
			for x = 0, w - 1 do
				local fx, fy = floor(u), floor(v)
				if straight then   -- (its edges can fall a hair outside)
					if fx < 0 then fx = 0 elseif fx >= sw then fx = ceil(sw) - 1 end
					if fy < 0 then fy = 0 elseif fy >= sh then fy = ceil(sh) - 1 end
				end
				if fx >= 0 and fy >= 0 and fx < sw and fy < sh then
					fx = floor(fx + sx)
					fy = floor(fy + sy)
					if fx >= 0 and fy >= 0 and fx < W and fy < H then
						if smooth then
							-- between the four nearest
							local gx, gy = u - 0.5, v - 0.5
							local x0, y0 = floor(gx), floor(gy)
							local kx, ky = gx - x0, gy - y0
							local R, GG, B, A = 0, 0, 0, 0
							for j = 0, 1 do for i = 0, 1 do
								local xx, yy = max(0, min(W - 1, x0 + i + floor(sx))), max(0, min(H - 1, y0 + j + floor(sy)))
								local p = readu32(sb, (yy * W + xx) * 4)
								local k = (if i == 0 then 1 - kx else kx) * (if j == 0 then 1 - ky else ky) * rshift(p, 24)
								R += band(p, 255) * k; GG += band(rshift(p, 8), 255) * k; B += band(rshift(p, 16), 255) * k; A += k
							end end
							if A > 0 then writeu32(out, q, floor(R / A + 0.5) + floor(GG / A + 0.5) * 256 + floor(B / A + 0.5) * 65536 + floor(A * alpha + 0.5) * 16777216) end
						else
							local p = readu32(sb, (fy * W + fx) * 4)
							if p >= 16777216 then
								if alpha < 1 then p = band(p, 16777215) + floor(rshift(p, 24) * alpha + 0.5) * 16777216 end
								writeu32(out, q, p)
							end
						end
					end
				end
				u += ia; v += ib; q += 4
			end
		end
		if filter then filter(out, w * h) end
		return { buf = out, w = w, h = h, ox = ox, oy = oy }
	end

	-- css filters (looks are coloured with them, once each)
	local function filterFor(s)
		if s == nil or s == "none" or s == "" then return nil end
		local steps = {}
		for name, v, unit in string.gmatch(s, "([%a-]+)%(([%d.e+-]+)(%a*)%)") do
			v = tonumber(v) or 0
			local m
			if name == "hue-rotate" then
				local t = math.rad(v)
				local co, si = cos(t), sin(t)
				m = { 0.213 + co * 0.787 - si * 0.213, 0.715 - co * 0.715 - si * 0.715, 0.072 - co * 0.072 + si * 0.928,
					0.213 - co * 0.213 + si * 0.143, 0.715 + co * 0.285 + si * 0.140, 0.072 - co * 0.072 - si * 0.283,
					0.213 - co * 0.213 - si * 0.787, 0.715 - co * 0.715 + si * 0.715, 0.072 + co * 0.928 + si * 0.072 }
			elseif name == "saturate" or name == "grayscale" then
				if name == "grayscale" then v = 1 - v end
				m = { 0.213 + 0.787 * v, 0.715 - 0.715 * v, 0.072 - 0.072 * v, 0.213 - 0.213 * v, 0.715 + 0.285 * v, 0.072 - 0.072 * v, 0.213 - 0.213 * v, 0.715 - 0.715 * v, 0.072 + 0.928 * v }
			elseif name == "brightness" then m = { v, 0, 0, 0, v, 0, 0, 0, v }
			elseif name == "sepia" then
				local k = 1 - v
				m = { 0.393 + 0.607 * k, 0.769 - 0.769 * k, 0.189 - 0.189 * k, 0.349 - 0.349 * k, 0.686 + 0.314 * k, 0.168 - 0.168 * k, 0.272 - 0.272 * k, 0.534 - 0.534 * k, 0.131 + 0.869 * k }
			end
			if m then steps[#steps + 1] = m end
		end
		return function(buf, n)
			for i = 0, (n - 1) * 4, 4 do
				local p = readu32(buf, i)
				if p >= 16777216 then
					local r, g, b = band(p, 255), band(rshift(p, 8), 255), band(rshift(p, 16), 255)
					for _, m in steps do
						r, g, b = max(0, min(255, m[1] * r + m[2] * g + m[3] * b)), max(0, min(255, m[4] * r + m[5] * g + m[6] * b)), max(0, min(255, m[7] * r + m[8] * g + m[9] * b))
					end
					writeu32(buf, i, floor(r + 0.5) + floor(g + 0.5) * 256 + floor(b + 0.5) * 65536 + rshift(p, 24) * 16777216)
				end
			end
		end
	end

	local kept, keptN = {}, 0      -- every variant that's being kept, to go through when there are too many
	local function newImage(e, w, h, buf)   -- (e: whose it'll be)
		local img = take(e, w, h)
		if not img then return nil end
		img:WritePixelsBuffer(Vector2.zero, V2(w, h), buf)
		stats.upload += 1
		return img
	end
	local letGo = drop
	local function variant(src, sx, sy, sw, sh, a, b, c, d, alpha, smooth, filter)
		ready(src)
		local vs = src._variants
		if not vs or src._variantsVer ~= src._ver then
			if vs then for _, e in vs do letGo(e); e.gone = true end end
			vs = {}
			src._variants, src._variantsVer = vs, src._ver
		end
		-- (kept by what it is, to about a hundredth: an arm turning makes a new one only every degree or so)
		local qa, qb, qc, qd, qk = floor(a * 48 + 0.5), floor(b * 48 + 0.5), floor(c * 48 + 0.5), floor(d * 48 + 0.5), floor(alpha * 24 + 0.5)
		if b == 0 and c == 0 then qa, qd = floor(a * sw * 4 + 0.5), floor(d * sh * 4 + 0.5) end
		if qk == 0 then qk = 1 end
		local k1 = ((qa + 32768) * 65536 + qb + 32768) * 32 + qk
		local k2 = ((qc + 32768) * 65536 + qd + 32768) * 2 + (if smooth then 1 else 0)
		local whole = sx == 0 and sy == 0 and sw == src._w and sh == src._h
		local key = if whole and not filter then k1 .. ":" .. k2 else k1 .. ":" .. k2 .. ":" .. sx .. "," .. sy .. "," .. sw .. "," .. sh .. (filter or "")
		local e = vs[key]
		if e and (e.img or e.buf) then e.at = frame; return e end
		if engine and whole and not filter and a == 1 and d == 1 and b == 0 and c == 0 and sw * sh > 600 and sw <= 1024 and sh <= 1024 then
			-- only fainter: the engine does that
			e = { w = sw, h = sh, ox = 0, oy = 0, at = frame }
			local from = image(src)
			local img = from and take(e, sw, sh)
			if img then
				e.img = img
				local size = V2(sw, sh)
				img:DrawImage(Vector2.zero, from, SET)
				img:DrawRectangle(Vector2.zero, size, C3(255, 255, 255), 1 - min(1, qk / 24), MUL)
				stats.made += 1
				vs[key] = e
				keptN += 1
				kept[keptN] = { e, vs, key }
				return e
			end
		end
		if b ~= 0 or c ~= 0 then a, b, c, d = qa / 48, qb / 48, qc / 48, qd / 48 end
		e = transformed(src, sx, sy, sw, sh, a, b, c, d, if qk >= 24 then 1 else qk / 24, smooth, filterFor(filter))
		stats.made += 1
		e.at = frame
		vs[key] = e
		keptN += 1
		kept[keptN] = { e, vs, key }
		return e
	end
	function CV.endFrame()
		frame += 1
		if engine then thin() end
		if frame % 120 ~= 0 then return end
		if CV.sweep then CV.sweep() end
		local n = 0
		local lim = if keptN > 2500 then 60 else 900
		for i = 1, keptN do
			local k = kept[i]
			local e = k[1]
			if e.gone or frame - e.at > lim then
				if not e.gone then letGo(e); k[2][k[3]] = nil; e.gone = true end
			else n += 1; kept[n] = k end
		end
		for i = n + 1, keptN do kept[i] = nil end
		keptN = n
	end
	function CV.keeping() return keptN end
	function CV.frame() return frame end

	-- An image too big for one EditableImage (a level), as tiles of them: only the ones in view are drawn.
	local TILE = 256
	local function tiles(src)
		local t = src._tiles
		if t and src._tilesVer == src._ver then return t end
		if t then for _, e in t do letGo(e) end end
		t = {}
		local W, H = src._w, src._h
		for y = 0, H - 1, TILE do for x = 0, W - 1, TILE do
			local w, h = min(TILE, W - x), min(TILE, H - y)
			t[#t + 1] = { x = x, y = y, w = w, h = h }   -- (its image made when it's first in view)
		end end
		src._tiles, src._tilesVer = t, src._ver
		return t
	end
	function CV.freeTiles(src) if src._tiles then for _, e in src._tiles do letGo(e) end src._tiles = nil end end
	local function drawTiles(c, src, x, y, k, how)
		if not c._img then image(c) end
		c.at = frame
		for _, e in tiles(src) do
			local ex, ey = x + e.x * k, y + e.y * k
			if ex < c._w and ey < c._h and ex + e.w * k > 0 and ey + e.h * k > 0 then
				e.at = frame
				if not e.img then
					local buf, sb = buffer.create(e.w * e.h * 4), pixels(src)
					for j = 0, e.h - 1 do copy(buf, j * e.w * 4, sb, ((e.y + j) * src._w + e.x) * 4, e.w * 4) end
					e.img = newImage(e, e.w, e.h, buf)
					if not e.img then continue end
				end
				stats.native += 1
				if k == 1 then c._img:DrawImage(V2(ex, ey), e.img, how)
				else c._img:DrawImageTransformed(V2(ex, ey), V2(k, k), 0, e.img, { CombineType = how, SamplingMode = Enum.ResamplerMode.Pixelated, PivotPoint = Vector2.zero }) end
			end
		end
		c._inBuf = false
		c._ver += 1
	end

	-- (buf, w, h) drawn at (x, y) at its own size, cut to the clip
	local function place(c, clip, e, x, y, op)
		local w, h = e.w, e.h
		if x >= c._w or y >= c._h or x + w <= 0 or y + h <= 0 then return end
		if clip then
			if x >= clip[3] or y >= clip[4] or x + w <= clip[1] or y + h <= clip[2] then return end
			if not clip.rows and x >= clip[1] and y >= clip[2] and x + w <= clip[3] and y + h <= clip[4] then clip = nil end
		end
		if c._cells then mark(c, max(0, x), max(0, y), min(c._w, x + w), min(c._h, y + h), op) end
		if c._big and not clip then
			local how = if op == "source-over" then (if e.canvas and e.canvas._opaque then SET else OVER) elseif op == "lighter" and c._opaque then ADD elseif op == "multiply" and c._opaque then MUL elseif op == "copy" then SET else nil
			if how then
				local img = e.img
				if not img then
					img = if e.canvas then image(e.canvas) else newImage(e, w, h, e.buf)
					if not e.canvas then e.img = img end
				end
				if img then
					if not c._img then image(c) end
					c.at = frame
					stats.native += 1
					c._img:DrawImage(V2(x, y), img, how)
					c._inBuf = false
					c._ver += 1
					return
				end
			end
		end
		stats.soft += 1
		if not e.buf and not e.canvas then e.buf = e.img:ReadPixelsBuffer(Vector2.zero, e.img.Size) end
		local sb = e.buf or pixels(e.canvas)
		local x0, y0, x1, y1 = max(0, x), max(0, y), min(c._w, x + w), min(c._h, y + h)
		if clip then x0, y0, x1, y1 = max(x0, clip[1]), max(y0, clip[2]), min(x1, clip[3]), min(y1, clip[4]) end
		if x0 >= x1 or y0 >= y1 then return end
		patch(c, x0, y0, x1, y1, function(buf, W, ox, oy)
			if clip and clip.rows then
				for yy = y0, y1 - 1 do
					local r = clip.rows[yy]
					if r then for i = 1, #r, 2 do
						local xa, xb = max(x0, r[i]), min(x1, r[i + 1])
						if xa < xb then softBlit(buf, W, ox, oy, sb, w, xa - x, yy - y, xa, yy, xb - xa, 1, op) end
					end end
				end
			else softBlit(buf, W, ox, oy, sb, w, x0 - x, y0 - y, x0, y0, x1 - x0, y1 - y0, op) end
		end, CV.why and "image " .. op .. (if clip then (if clip.rows then " clip rows" else " clip") else ""))
	end

	------------------------------------------------------------ paths

	-- Lists of points -> the runs of pixels inside: rows[y] = { x0, x1, x0, x1, ... } (x1 not in it), in order.
	local function addRun(rows, y, x0, x1)
		if x0 >= x1 then return end
		local r = rows[y]
		if not r then r = {}; rows[y] = r end
		r[#r + 1] = x0
		r[#r + 1] = x1
		if y < rows.top then rows.top = y end
		if y > rows.bottom then rows.bottom = y end
	end
	local function newRows() return { top = huge, bottom = -huge } end
	local function tidy(rows)   -- runs in a row that touch or overlap made into one
		if rows.top == huge then return rows end
		for y = rows.top, rows.bottom do
			local r = rows[y]
			if r and #r > 2 then
				local n = #r / 2
				local l = table.create(n)
				for i = 1, n do l[i] = { r[i * 2 - 1], r[i * 2] } end
				table.sort(l, function(a, b) return a[1] < b[1] end)
				local out, m = { l[1][1], l[1][2] }, 2
				for i = 2, n do
					local s = l[i]
					if s[1] <= out[m] then if s[2] > out[m] then out[m] = s[2] end else out[m + 1] = s[1]; out[m + 2] = s[2]; m += 2 end
				end
				rows[y] = out
			end
		end
		return rows
	end
	-- polys: lists { x, y, x, y, ... } in canvas pixels, each closed; anything they wind round is in
	local function fillRows(rows, polys, y0lim, y1lim)
		local lo, hi = huge, -huge
		for _, p in polys do for i = 2, #p, 2 do local y = p[i]; if y < lo then lo = y end if y > hi then hi = y end end end
		if lo == huge or lo ~= lo then return rows end
		for y = max(y0lim, ceil(lo - 0.5)), min(y1lim - 1, floor(hi - 0.5)) do
			local yc = y + 0.5
			local xs, n = {}, 0
			for _, p in polys do
				local m = #p
				local ax, ay = p[m - 1], p[m]
				for i = 1, m, 2 do
					local bx, by = p[i], p[i + 1]
					if (ay <= yc) ~= (by <= yc) then
						n += 1
						xs[n] = { ax + (yc - ay) * (bx - ax) / (by - ay), if by > ay then 1 else -1 }
					end
					ax, ay = bx, by
				end
			end
			if n > 1 then
				if n > 2 then table.sort(xs, function(a, b) return a[1] < b[1] end) elseif xs[1][1] > xs[2][1] then xs[1], xs[2] = xs[2], xs[1] end
				local w = 0
				for i = 1, n - 1 do
					w += xs[i][2]
					if w ~= 0 then addRun(rows, y, ceil(xs[i][1] - 0.5), ceil(xs[i + 1][1] - 0.5)) end
				end
			end
		end
		return rows
	end
	local function strokeRows(rows, subs, width, round, H)
		local hw = width / 2
		for _, s in subs do
			local n = #s / 2
			local last = if s.closed then n else n - 1
			if width < 1.6 then
				-- a line a pixel wide
				for i = 1, last do
					local j = i % n + 1
					local x0, y0, x1, y1 = s[i * 2 - 1], s[i * 2], s[j * 2 - 1], s[j * 2]
					local dx, dy = x1 - x0, y1 - y0
					local m = max(1, ceil(max(abs(dx), abs(dy))))
					if m < 4000 then
						local run, from, to = nil, 0, 0
						for k = 0, m - 1 do
							local px, py = floor(x0 + dx * (k + 0.5) / m), floor(y0 + dy * (k + 0.5) / m)
							if run == py then if px < from then from = px end if px >= to then to = px + 1 end
							else if run and run >= 0 and run < H then addRun(rows, run, from, to) end run, from, to = py, px, px + 1 end
						end
						if run and run >= 0 and run < H then addRun(rows, run, from, to) end
					end
				end
			else
				local quads = {}
				for i = 1, last do
					local j = i % n + 1
					local x0, y0, x1, y1 = s[i * 2 - 1], s[i * 2], s[j * 2 - 1], s[j * 2]
					local dx, dy = x1 - x0, y1 - y0
					local len = sqrt(dx * dx + dy * dy)
					if len > 1e-6 then
						local ux, uy = dx / len * hw, dy / len * hw
						if n > 2 and not round and not (i == 1 and not s.closed) then x0 -= ux * 0.5; y0 -= uy * 0.5 end   -- (joins: near enough a mitre)
						fillRows(rows, { { x0 - uy, y0 + ux, x1 - uy, y1 + ux, x1 + uy, y1 - ux, x0 + uy, y0 - ux } }, 0, H)
					end
				end
				if round then
					for i = 1, n do
						local cx, cy = s[i * 2 - 1], s[i * 2]
						for y = max(0, ceil(cy - hw - 0.5)), min(H - 1, floor(cy + hw - 0.5)) do
							local dy = y + 0.5 - cy
							local dx = sqrt(max(0, hw * hw - dy * dy))
							addRun(rows, y, ceil(cx - dx - 0.5), ceil(cx + dx - 0.5))
						end
					end
				end
				quads = nil
			end
		end
		return rows
	end

	------------------------------------------------------------ gradients

	local Grad = {}
	local GRAD = { __index = Grad }
	function Grad:addColorStop(o, s)
		local c = colour(s)
		local n = #self
		-- (kept in order)
		local at = n + 1
		while at > 1 and self[at - 1][1] > o do at -= 1 end
		table.insert(self, at, { o, c[1], c[2], c[3], c[4] })
	end
	local function gradAt(g, t)   -- r, g, b, a (0..1)
		local n = #g
		if n == 0 or t ~= t then return 0, 0, 0, 0 end
		if t <= g[1][1] then local s = g[1]; return s[2], s[3], s[4], s[5] end
		for i = 2, n do
			local s = g[i]
			if t <= s[1] then
				local q = g[i - 1]
				local k = if s[1] > q[1] then (t - q[1]) / (s[1] - q[1]) else 1
				-- (premultiplied, as they're mixed in a browser)
				local a = q[5] + (s[5] - q[5]) * k
				if a <= 0 then return s[2], s[3], s[4], 0 end
				local qa, sa = q[5] * (1 - k) / a, s[5] * k / a
				return q[2] * qa + s[2] * sa, q[3] * qa + s[3] * sa, q[4] * qa + s[4] * sa, a
			end
		end
		local s = g[n]
		return s[2], s[3], s[4], s[5]
	end
	local function gradT(g, x, y)   -- how far along it a point is (its own coordinates)
		if g.linear then
			local dx, dy = g.x1 - g.x0, g.y1 - g.y0
			local l = dx * dx + dy * dy
			return if l == 0 then 0 / 0 else ((x - g.x0) * dx + (y - g.y0) * dy) / l
		end
		-- between two circles; nearly always round one point
		if g.x0 == g.x1 and g.y0 == g.y1 then
			local dx, dy = x - g.x0, y - g.y0
			return if g.r1 == g.r0 then 0 / 0 else (sqrt(dx * dx + dy * dy) - g.r0) / (g.r1 - g.r0)
		end
		local cx, cy, cr = g.x1 - g.x0, g.y1 - g.y0, g.r1 - g.r0
		local px, py = x - g.x0, y - g.y0
		local A = cx * cx + cy * cy - cr * cr
		local B, C = px * cx + py * cy + g.r0 * cr, px * px + py * py - g.r0 * g.r0
		if abs(A) < 1e-9 then return C / (2 * B) end
		local disc = B * B - A * C
		if disc < 0 then return 0 / 0 end
		return (B + sqrt(disc)) / A
	end
	local gradCache, gradN = {}, 0
	-- a gradient over a rectangle (its own coordinates), as a small image to be stretched over it
	local function gradImage(g, x, y, w, h, alpha)
		local N = 48
		local nw, nh = min(N, max(1, ceil(w))), min(N, max(1, ceil(h)))
		if g.linear then if g.x0 == g.x1 then nw = 1 elseif g.y0 == g.y1 then nh = 1 end end
		local parts = { nw, nh, if g.linear then "l" else "r" }
		local function q(v) parts[#parts + 1] = floor(v * 96 + 0.5) end
		q((g.x0 - x) / w); q((g.y0 - y) / h); q((g.x1 - x) / w); q((g.y1 - y) / h)
		if not g.linear then q(g.r0 / w); q(g.r1 / w); q(h / w) end
		for i = 1, #g do
			local s = g[i]
			local n = #parts
			parts[n + 1], parts[n + 2], parts[n + 3] = floor(s[1] * 64 + 0.5), s[2] * 65536 + s[3] * 256 + s[4], floor(s[5] * alpha * 40 + 0.5)
		end
		local key = table.concat(parts, ",")
		local e = gradCache[key]
		if e then
			e.at = frame
			if not e.img and engine then e.img = newImage(e, e.w, e.h, e.buf) end
			return e
		end
		local buf = buffer.create(nw * nh * 4)
		for j = 0, nh - 1 do for i = 0, nw - 1 do
			local r, gg, b, a = gradAt(g, gradT(g, x + (i + 0.5) * w / nw, y + (j + 0.5) * h / nh))
			writeu32(buf, (j * nw + i) * 4, floor(r + 0.5) + floor(gg + 0.5) * 256 + floor(b + 0.5) * 65536 + floor(a * alpha * 255 + 0.5) * 16777216)
		end end
		stats.made += 1
		e = { w = nw, h = nh, at = frame, buf = buf }
		if engine then e.img = newImage(e, nw, nh, buf) end
		gradN += 1
		if gradN > 700 then
			for k, o in gradCache do if frame - o.at > 30 then letGo(o); gradCache[k] = nil; gradN -= 1 end end
		end
		gradCache[key] = e
		return e
	end

	-- ... and at the size it's wanted, made by the engine: drawing one of those is ten times as quick as stretching it.
	-- (Not until it's asked for a second time: many are never the same twice. But a plain round glow, one colour fading
	-- to nothing, is the same soft shape every time, coloured and faded: made straight away, its strength in 24 steps.)
	local fulls, fullN, soft = {}, 0, nil
	local ZERO = nil
	local function gradFull(g, x, y, w, h, alpha, pw, ph)
		if pw * ph > 700000 or pw > 1024 or ph > 1024 then return nil end
		ZERO = ZERO or V2(0, 0)
		local a, b = g[1], g[2]
		local glow = not g.linear and #g == 2 and g.r0 == 0 and g.x0 == g.x1 and g.y0 == g.y1 and a[1] == 0 and b[1] == 1 and b[5] == 0
			and abs(g.x0 - g.r1 - x) < 1 and abs(g.y0 - g.r1 - y) < 1 and abs(w - g.r1 * 2) < 2 and abs(h - g.r1 * 2) < 2
		if glow then
			local k = floor(min(1, a[5] * alpha) * 24 + 0.5)
			if k <= 0 then return false end
			local key = ((pw * 1024 + ph) * 32 + k) * 16777216 + a[2] * 65536 + a[3] * 256 + a[4]
			local e = fulls[key]
			if e and e.img then e.at = frame; return e end
			if not soft then
				local m = CV.new(64, 64)
				ready(m)
				for j = 0, 63 do for i = 0, 63 do
					local d = sqrt((i - 31.5) ^ 2 + (j - 31.5) ^ 2) / 32
					writeu32(m._buf, (j * 64 + i) * 4, 16777215 + floor(max(0, 1 - d) * 255 + 0.5) * 16777216)
				end end
				soft = m
			end
			e = { w = pw, h = ph, at = frame }
			local mask = image(soft)
			local img = mask and take(e, pw, ph)
			if not img then return nil end
			e.img = img
			local size = V2(pw, ph)
			img:DrawRectangle(ZERO, size, C3(0, 0, 0), 1, SET)
			img:DrawImageTransformed(ZERO, V2(pw / 64, ph / 64), 0, mask, { CombineType = SET, SamplingMode = Enum.ResamplerMode.Default, PivotPoint = ZERO })
			img:DrawRectangle(ZERO, size, C3(a[2], a[3], a[4]), 1 - k / 24, MUL)
			stats.made += 1
			fulls[key] = e
			fullN += 1
			return e
		end
		local small = gradImage(g, x, y, w, h, alpha)
		if not small.img then return nil end
		local key = pw * 4096 + ph
		local f = small.full
		if f and f.key == key and f.img then f.at = frame; return f end
		if small.asked ~= key then small.asked = key; return nil end
		if f then letGo(f) end
		f = { w = pw, h = ph, at = frame, key = key }
		local img = take(f, pw, ph)
		if not img then return nil end
		f.img = img
		img:DrawRectangle(ZERO, V2(pw, ph), C3(0, 0, 0), 1, SET)
		img:DrawImageTransformed(ZERO, V2(pw / small.w, ph / small.h), 0, small.img, { CombineType = SET, SamplingMode = Enum.ResamplerMode.Default, PivotPoint = ZERO })
		small.full = f
		fulls[f] = f
		fullN += 1
		return f
	end

	-- Colour drained out of all of canvas c by k. The change is worked out for every other pixel each way (an eye doesn't
	-- see colour any finer), as what to keep of each of red, green and blue and what to add, and the engine puts it down.
	local halfC, keepC, addC = nil, nil, nil
	function CV.drain(c, k)
		local w, h = ceil(c._w / 2), ceil(c._h / 2)
		if not halfC or halfC.width ~= w or halfC.height ~= h then
			for _, o in { halfC or false, keepC or false, addC or false } do if o then drop(o) end end
			halfC, keepC, addC = CV.new(w, h), CV.new(w, h), CV.new(w, h)
			for _, o in { halfC, keepC, addC } do ready(o); o._buf = o._buf or buffer.create(w * h * 4) end
		end
		local to, from = image(halfC), image(c)
		if not to or not from then return end
		local O = Vector2.zero
		to:DrawImageTransformed(O, V2(0.5, 0.5), 0, from, { CombineType = SET, SamplingMode = Enum.ResamplerMode.Pixelated, PivotPoint = O })
		local src, keep, add = to:ReadPixelsBuffer(O, to.Size), keepC._buf, addC._buf
		local last, lk, la = -1, 0, 0
		for p = 0, w * h * 4 - 4, 4 do
			local v = readu32(src, p) % 16777216
			if v ~= last then
				last = v
				local r, g, b = v % 256, v // 256 % 256, v // 65536
				local l = (0.3 * r + 0.59 * g + 0.11 * b) * k
				local r2, g2, b2 = r + l - r * k, g + l - g * k, b + l - b * k
				lk, la = 4278190080, 4278190080
				if r2 < r then lk += r2 * 255 // r else lk += 255; la += (r2 - r) // 1 end
				if g2 < g then lk += g2 * 255 // g * 256 else lk += 65280; la += (g2 - g) // 1 * 256 end
				if b2 < b then lk += b2 * 255 // b * 65536 else lk += 16711680; la += (b2 - b) // 1 * 65536 end
			end
			writeu32(keep, p, lk)
			writeu32(add, p, la)
		end
		for i, o in { keepC, addC } do
			o._inBuf, o._inImg = true, false
			local img = image(o)
			if img then from:DrawImageTransformed(O, V2(2, 2), 0, img, { CombineType = if i == 1 then MUL else ADD, SamplingMode = Enum.ResamplerMode.Pixelated, PivotPoint = O }) end
		end
		c._inBuf = false
		c._ver += 1
	end

	function CV.sweep()
		for k, e in fulls do if frame - e.at > 240 then letGo(e); fulls[k] = nil; fullN -= 1 end end
		for o in owners do if frame - (o.at or 0) > 1200 and not o.pinned then drop(o) end end
	end

	------------------------------------------------------------ the context

	function Ctx:_reset()
		self.fillStyle, self.strokeStyle = "#000000", "#000000"
		self.globalAlpha, self.globalCompositeOperation = 1, "source-over"
		self.lineWidth, self.lineCap, self.lineJoin = 1, "butt", "miter"
		self.imageSmoothingEnabled, self.filter = true, "none"
		self._a, self._b, self._c, self._d, self._e, self._f = 1, 0, 0, 1, 0, 0
		self._clip = nil
		self._stack, self._depth = {}, 0
		self._path = {}
		self._sub = nil
	end
	function Ctx:save()
		local n = self._depth + 1
		self._depth = n
		self._stack[n] = { self.fillStyle, self.strokeStyle, self.globalAlpha, self.globalCompositeOperation, self.lineWidth, self.lineCap, self.lineJoin, self.imageSmoothingEnabled, self.filter, self._a, self._b, self._c, self._d, self._e, self._f, self._clip or false }
	end
	function Ctx:restore()
		local n = self._depth
		if n == 0 then return end
		local s = self._stack[n]
		self._stack[n] = nil
		self._depth = n - 1
		self.fillStyle, self.strokeStyle, self.globalAlpha, self.globalCompositeOperation, self.lineWidth, self.lineCap, self.lineJoin, self.imageSmoothingEnabled, self.filter = s[1], s[2], s[3], s[4], s[5], s[6], s[7], s[8], s[9]
		self._a, self._b, self._c, self._d, self._e, self._f = s[10], s[11], s[12], s[13], s[14], s[15]
		self._clip = s[16] or nil
	end
	function Ctx:translate(x, y)
		self._e += self._a * x + self._c * y
		self._f += self._b * x + self._d * y
	end
	function Ctx:scale(x, y)
		self._a *= x; self._b *= x; self._c *= y; self._d *= y
	end
	function Ctx:rotate(t)
		local co, si = cos(t), sin(t)
		local a, b, c, d = self._a, self._b, self._c, self._d
		self._a, self._b, self._c, self._d = a * co + c * si, b * co + d * si, c * co - a * si, d * co - b * si
	end
	function Ctx:transform(a, b, c, d, e, f)
		local A, B, C, D = self._a, self._b, self._c, self._d
		self._e += A * e + C * f
		self._f += B * e + D * f
		self._a, self._b, self._c, self._d = A * a + C * b, B * a + D * b, A * c + C * d, B * c + D * d
	end
	function Ctx:setTransform(a, b, c, d, e, f)
		if type(a) == "table" then a, b, c, d, e, f = a.a, a.b, a.c, a.d, a.e, a.f end
		self._a, self._b, self._c, self._d, self._e, self._f = a, b, c, d, e, f
	end
	function Ctx:resetTransform() self:setTransform(1, 0, 0, 1, 0, 0) end
	local Matrix = {}
	local function matrix(a, b, c, d, e, f) return setmetatable({ a = a, b = b, c = c, d = d, e = e, f = f }, { __index = Matrix }) end
	function Matrix:transformPoint(p) return { x = self.a * p.x + self.c * p.y + self.e, y = self.b * p.x + self.d * p.y + self.f } end
	function Matrix:inverse()
		local det = self.a * self.d - self.b * self.c
		return matrix(self.d / det, -self.b / det, -self.c / det, self.a / det, (self.c * self.f - self.d * self.e) / det, (self.b * self.e - self.a * self.f) / det)
	end
	function Ctx:getTransform() return matrix(self._a, self._b, self._c, self._d, self._e, self._f) end

	function Ctx:createRadialGradient(x0, y0, r0, x1, y1, r1) return setmetatable({ x0 = x0, y0 = y0, r0 = r0, x1 = x1, y1 = y1, r1 = r1 }, GRAD) end
	function Ctx:createLinearGradient(x0, y0, x1, y1) return setmetatable({ linear = true, x0 = x0, y0 = y0, x1 = x1, y1 = y1 }, GRAD) end

	-- rows of pixels in a style (one colour, or a gradient)
	local function paintRows(self, rows, style, fade)
		if rows.top == huge then return end
		local c, clip, op = self.canvas, self._clip, self.globalCompositeOperation
		if c._over and c._big and op == "lighter" and type(style) ~= "table" then op = "source-over" end
		local alpha = max(0, min(1, self.globalAlpha)) * fade
		if type(style) ~= "table" then
			local col = colour(style)
			local a = col[4] * alpha
			if a <= 0 then return end
			if c._place then
				local x0, x1 = huge, -huge
				for y = rows.top, rows.bottom do local r = rows[y]; if r then if r[1] < x0 then x0 = r[1] end if r[#r] > x1 then x1 = r[#r] end end end
				if x1 > x0 then c = c._place(x0, rows.top, x1, rows.bottom + 1) end
			end
			-- (rows the same as the one above go down together)
			local y = rows.top
			while y <= rows.bottom do
				local r = rows[y]
				if r then
					local n = 1
					if #r == 2 then while true do local s = rows[y + n]; if s and #s == 2 and s[1] == r[1] and s[2] == r[2] then n += 1 else break end end end
					for i = 1, #r, 2 do rectangle(c, clip, r[i], y, r[i + 1], y + n, col, a, op) end
					y += n
				else y += 1 end
			end
			return
		end
		local x0, x1 = huge, -huge
		for y = rows.top, rows.bottom do local r = rows[y]; if r then if r[1] < x0 then x0 = r[1] end if r[#r] > x1 then x1 = r[#r] end end end
		if c._place then c = c._place(x0, rows.top, x1, rows.bottom + 1) end
		x0, x1 = max(0, x0), min(c._w, x1)
		local y0, y1 = max(0, rows.top), min(c._h, rows.bottom + 1)
		if clip then x0, y0, x1, y1 = max(x0, clip[1]), max(y0, clip[2]), min(x1, clip[3]), min(y1, clip[4]) end
		if x0 >= x1 or y0 >= y1 then return end
		if c._cells then mark(c, x0, y0, x1, y1, op) end
		local A, B, C, D, E, F = self._a, self._b, self._c, self._d, self._e, self._f
		local det = A * D - B * C
		if det == 0 then return end
		stats.soft += 1
		patch(c, x0, y0, x1, y1, function(buf, W, ox, oy)
			for y = y0, y1 - 1 do
				local r = rows[y]
				if r then for i = 1, #r, 2 do
					for x = max(x0, r[i]), min(x1, r[i + 1]) - 1 do
						local px, py = x + 0.5 - E, y + 0.5 - F
						local R, GG, BB, a = gradAt(style, gradT(style, (D * px - C * py) / det, (A * py - B * px) / det))
						a *= alpha
						if a > 0.002 then
							local p = ((y - oy) * W + x - ox) * 4
							writeu32(buf, p, mix(op, readu32(buf, p), floor(R + 0.5), floor(GG + 0.5), floor(BB + 0.5), a * 255))
						end
					end
				end end
			end
		end, CV.why and "gradient " .. op)
	end

	function Ctx:fillRect(x, y, w, h)
		local c = self.canvas
		if c._w ~= c.width or c._h ~= c.height then ready(c) end
		local A, B, C, D = self._a, self._b, self._c, self._d
		local style, op = self.fillStyle, self.globalCompositeOperation
		if c._over then   -- (one of the layers the screen's in: see layers.luau)
			if c._rect(self, x, y, w, h) then return end
			if op == "lighter" and c._big then op = "source-over" end
		end
		if B == 0 and C == 0 then
			local x0, y0, x1, y1 = A * x + self._e, D * y + self._f, A * (x + w) + self._e, D * (y + h) + self._f
			if x0 > x1 then x0, x1 = x1, x0 end
			if y0 > y1 then y0, y1 = y1, y0 end
			if x1 <= 0 or y1 <= 0 or x0 >= c._w or y0 >= c._h then if not WHOLE[op] then return end end
			if not (x0 == x0 and y0 == y0 and x1 == x1 and y1 == y1) then return end   -- (NaN: nothing, as in a browser)
			local alpha = self.globalAlpha
			if alpha > 1 then alpha = 1 end
			local X0, Y0, X1, Y1 = floor(x0 + 0.5), floor(y0 + 0.5), floor(x1 + 0.5), floor(y1 + 0.5)
			if c._place then c = c._place(X0, Y0, max(X0 + 1, X1), max(Y0 + 1, Y1)) end
			if type(style) ~= "table" then
				-- thinner than a pixel: a pixel, fainter
				if X0 == X1 then if x1 <= x0 then return end X0 = floor((x0 + x1) / 2); X1 = X0 + 1; alpha *= x1 - x0 end
				if Y0 == Y1 then if y1 <= y0 then return end Y0 = floor((y0 + y1) / 2); Y1 = Y0 + 1; alpha *= y1 - y0 end
				local col = colours[style] or colour(style)
				local a = col[4] * alpha
				if c._over and (op == "saturation" or op == "multiply") and X0 <= 0 and Y0 <= 0 and X1 >= c._w - 1 and Y1 >= c._h - 1 and c._wash(self, op, col, a) then return end
				if op == "saturation" and c._big and c._opaque and not self._clip and X0 <= 0 and Y0 <= 0 and X1 >= c._w and Y1 >= c._h and col[1] == col[2] and col[2] == col[3] then
					if a > 0 then CV.drain(c, a) end
					return
				end
				if a > 0 or op == "copy" then rectangle(c, self._clip, X0, Y0, X1, Y1, col, a, op) end
				return
			end
			if X0 >= X1 or Y0 >= Y1 then return end
			if c._cells then mark(c, max(0, X0), max(0, Y0), min(c._w, X1), min(c._h, Y1), op) end
			if c._big and not (self._clip and self._clip.rows) and (op == "source-over" or op == "lighter" and c._opaque) and #style > 0 and A > 0 and D > 0 then
				local clip = self._clip
				if not clip or X0 >= clip[1] and Y0 >= clip[2] and X1 <= clip[3] and Y1 <= clip[4] then
					if not c._img then image(c) end
					c.at = frame
					local full = gradFull(style, x, y, w, h, max(0, alpha), X1 - X0, Y1 - Y0)
					if full == false then return end
					if full then
						stats.native += 1
						c._img:DrawImage(V2(X0, Y0), full.img, if op == "lighter" then ADD else OVER)
						c._inBuf = false
						c._ver += 1
						return
					end
					local e = gradImage(style, x, y, w, h, max(0, alpha))
					if e.img then
						stats.native += 1
						c._img:DrawImageTransformed(V2(X0, Y0), V2((X1 - X0) / e.w, (Y1 - Y0) / e.h), 0, e.img, { CombineType = if op == "lighter" then ADD else OVER, SamplingMode = Enum.ResamplerMode.Default, PivotPoint = Vector2.zero })
						c._inBuf = false
						c._ver += 1
						return
					end
				end
			end
			local rows = newRows()
			for yy = max(0, Y0), min(c._h, Y1) - 1 do addRun(rows, yy, max(0, X0), min(c._w, X1)) end
			paintRows(self, rows, style, 1)
			return
		end
		local E, F = self._e, self._f
		local function X(px, py) return A * px + C * py + E end
		local function Y(px, py) return B * px + D * py + F end
		local rows = newRows()
		-- a thin one that's turned is a line
		local long, thin = max(abs(w), abs(h)), min(abs(w), abs(h))
		local s = sqrt(abs(A * D - B * C))
		if thin * s < 1.6 then
			local sub
			if abs(w) >= abs(h) then sub = { X(x, y + h / 2), Y(x, y + h / 2), X(x + w, y + h / 2), Y(x + w, y + h / 2) } else sub = { X(x + w / 2, y), Y(x + w / 2, y), X(x + w / 2, y + h), Y(x + w / 2, y + h) } end
			if long == long and sub[1] == sub[1] and sub[2] == sub[2] then strokeRows(rows, { sub }, 1, false, c._h) end
			paintRows(self, tidy(rows), style, min(1, thin * s))
			return
		end
		fillRows(rows, { { X(x, y), Y(x, y), X(x + w, y), Y(x + w, y), X(x + w, y + h), Y(x + w, y + h), X(x, y + h), Y(x, y + h) } }, 0, c._h)
		paintRows(self, rows, style, 1)
	end
	function Ctx:clearRect(x, y, w, h)
		local c = self.canvas
		ready(c)
		c._blank = nil
		local x0, y0, x1, y1 = self._a * x + self._e, self._d * y + self._f, self._a * (x + w) + self._e, self._d * (y + h) + self._f
		rectangle(c, self._clip, floor(min(x0, x1) + 0.5), floor(min(y0, y1) + 0.5), floor(max(x0, x1) + 0.5), floor(max(y0, y1) + 0.5), colour("transparent"), 0, "copy")
	end
	function Ctx:strokeRect(x, y, w, h) self:beginPath(); self:rect(x, y, w, h); self:stroke() end

	function Ctx:beginPath() self._path = {}; self._sub, self._from = nil, nil end
	function Ctx:closePath()
		local s = self._sub
		if s and #s > 0 then s.closed = true; self._sub = nil; self._from = { s[1], s[2] } end
	end
	function Ctx:moveTo(x, y)
		local s = { self._a * x + self._c * y + self._e, self._b * x + self._d * y + self._f }
		self._sub = s
		self._path[#self._path + 1] = s
	end
	local function point(self, x, y)
		local s = self._sub
		if not s then
			s = {}
			if self._from then s[1], s[2] = self._from[1], self._from[2]; self._from = nil end
			self._sub = s
			self._path[#self._path + 1] = s
		end
		local n = #s
		s[n + 1] = self._a * x + self._c * y + self._e
		s[n + 2] = self._b * x + self._d * y + self._f
	end
	function Ctx:lineTo(x, y) point(self, x, y) end
	function Ctx:rect(x, y, w, h)
		self:moveTo(x, y)
		point(self, x + w, y); point(self, x + w, y + h); point(self, x, y + h)
		self:closePath()
	end
	function Ctx:ellipse(x, y, rx, ry, tilt, a0, a1, ccw)
		if not (a0 == a0 and a1 == a1 and rx == rx) then return end
		local d = a1 - a0
		local full = 2 * math.pi
		if ccw then
			if d <= -full then d = -full elseif d > 0 then d = d % full - full end
		else
			if d >= full then d = full elseif d < 0 then d = d % full end
		end
		local s = sqrt(abs(self._a * self._d - self._b * self._c))
		local n = max(3, min(96, ceil(abs(d) * (1.5 + sqrt(max(rx, ry) * s) * 0.9))))
		local ct, st = cos(tilt), sin(tilt)
		for i = 0, n do
			local t = a0 + d * i / n
			local ex, ey = cos(t) * rx, sin(t) * ry
			point(self, x + ex * ct - ey * st, y + ex * st + ey * ct)
		end
	end
	function Ctx:arc(x, y, r, a0, a1, ccw) self:ellipse(x, y, r, r, 0, a0, a1, ccw) end
	function Ctx:quadraticCurveTo(cx, cy, x, y)
		local s = self._sub
		if not s then self:moveTo(cx, cy); s = self._sub end
		local px, py = s[#s - 1], s[#s]
		local ax, ay = self._a * cx + self._c * cy + self._e, self._b * cx + self._d * cy + self._f
		local bx, by = self._a * x + self._c * y + self._e, self._b * x + self._d * y + self._f
		for i = 1, 10 do
			local t = i / 10
			local u = 1 - t
			local n = #s
			s[n + 1] = u * u * px + 2 * u * t * ax + t * t * bx
			s[n + 2] = u * u * py + 2 * u * t * ay + t * t * by
		end
	end
	function Ctx:fill()
		local c = self.canvas
		ready(c)
		paintRows(self, tidy(fillRows(newRows(), self._path, 0, c._h)), self.fillStyle, 1)
	end
	function Ctx:stroke()
		local c = self.canvas
		ready(c)
		if c._over and c._stroke(self) then return end
		local w = self.lineWidth * sqrt(abs(self._a * self._d - self._b * self._c))
		if not (w > 0) then return end
		paintRows(self, tidy(strokeRows(newRows(), self._path, w, self.lineCap == "round" or self.lineJoin == "round", c._h)), self.strokeStyle, min(1, w))
	end
	function Ctx:clip()
		local c = self.canvas
		ready(c)
		local old, p = self._clip, self._path
		local new
		-- one upright rectangle?
		local s = p[1]
		if #p == 1 and #s == 8 and s[2] == s[4] and s[3] == s[5] and s[6] == s[8] and s[1] == s[7] then
			new = { floor(min(s[1], s[3]) + 0.5), floor(min(s[2], s[6]) + 0.5), floor(max(s[1], s[3]) + 0.5), floor(max(s[2], s[6]) + 0.5) }
		else
			local rows = tidy(fillRows(newRows(), p, 0, c._h))
			local x0, x1 = huge, -huge
			if rows.top == huge then new = { 0, 0, 0, 0 } else
				for y = rows.top, rows.bottom do local r = rows[y]; if r then x0 = min(x0, r[1]); x1 = max(x1, r[#r]) end end
				new = { x0, rows.top, x1, rows.bottom + 1, rows = rows }
			end
		end
		if old then
			new[1], new[2], new[3], new[4] = max(new[1], old[1]), max(new[2], old[2]), min(new[3], old[3]), min(new[4], old[4])
			if old.rows then   -- (both with rows: what's in the two)
				if not new.rows then new.rows = old.rows else
					local rows = newRows()
					for y = new[2], new[4] - 1 do
						local a, b = new.rows[y], old.rows[y]
						if a and b then for i = 1, #a, 2 do for j = 1, #b, 2 do addRun(rows, y, max(a[i], b[j]), min(a[i + 1], b[j + 1])) end end end
					end
					new.rows = rows
				end
			end
		end
		self._clip = new
	end

	local direct = {}   -- a canvas as it is, as something to `place`
	function Ctx:drawImage(img, sx, sy, sw, sh, dx, dy, dw, dh)
		local c = self.canvas
		if c._w ~= c.width or c._h ~= c.height then ready(c) end
		if img == nil then error("drawImage: no image", 2) end
		if img._route then c._blank = true return end   -- (the screen itself: there's no one picture of it to look at)
		if img._blank then return end
		if img._w ~= img.width or img._h ~= img.height then ready(img) end
		local W, H = img._w, img._h
		if dx == nil then
			if sw == nil then dx, dy, dw, dh = sx, sy, W, H else dx, dy, dw, dh = sx, sy, sw, sh end
			sx, sy, sw, sh = 0, 0, W, H
		else
			-- the part of it asked for, kept inside it
			if sx < 0 then dx -= sx * dw / sw; dw += sx * dw / sw; sw += sx; sx = 0 end
			if sy < 0 then dy -= sy * dh / sh; dh += sy * dh / sh; sh += sy; sy = 0 end
			if sx + sw > W then dw *= (W - sx) / sw; sw = W - sx end
			if sy + sh > H then dh *= (H - sy) / sh; sh = H - sy end
			if not (sw > 0 and sh > 0) then return end
		end
		local alpha, op, filter = self.globalAlpha, self.globalCompositeOperation, self.filter
		if alpha > 1 then alpha = 1 end
		if not (alpha > 0) and not WHOLE[op] then return end
		local A, B, C, D = self._a, self._b, self._c, self._d
		local kx, ky = dw / sw, dh / sh
		local a, b, cc, d = A * kx, B * kx, C * ky, D * ky
		local e, f = A * dx + C * dy + self._e, B * dx + D * dy + self._f
		if not (e == e and f == f and a == a and d == d) then return end
		if filter == "none" then filter = nil end
		if c._over then
			if cc == 0 and b == 0 and (e >= c._w or f >= c._h or e + a * sw <= 0 and a > 0 or f + d * sh <= 0 and d > 0) then return end
			if c._image(self, img, sx, sy, sw, sh, a, b, cc, d, e, f, alpha, op) then return end
			if op == "lighter" and c._big then op = "source-over" end
		end
		if op == "copy" and a == 1 and d == 1 and b == 0 and cc == 0 and alpha >= 1 and not filter and not self._clip and not c._big and e == 0 and f == 0 and sw == c._w and sh == c._h and W == sw and H == sh then
			copy(c._buf, 0, pixels(img), 0, W * H * 4)
			c._inImg = false
			c._ver += 1
			return
		end
		if WHOLE[op] and op ~= "copy" or op == "copy" then
			-- (what's outside the image goes too)
			local t = CV.new(c._w, c._h)
			ready(t)
			local v = transformed(img, sx, sy, sw, sh, a, b, cc, d, alpha, self.imageSmoothingEnabled and (abs(a) ~= 1 or abs(d) ~= 1), filterFor(filter))
			place(t, nil, v, floor(e + 0.5) + v.ox, floor(f + 0.5) + v.oy, "source-over")
			place(c, self._clip, { canvas = t, w = t._w, h = t._h }, 0, 0, op)
			return
		end
		-- off the edge altogether?
		local cx, cy, rx, ry = e + (a * sw + cc * sh) / 2, f + (b * sw + d * sh) / 2, (abs(a) * sw + abs(cc) * sh) / 2, (abs(b) * sw + abs(d) * sh) / 2
		if cx + rx < 0 or cy + ry < 0 or cx - rx > c._w or cy - ry > c._h then return end
		if c._place then c = c._place(floor(cx - rx), floor(cy - ry), ceil(cx + rx), ceil(cy + ry)) end
		if c._big and sw == W and sh == H and b == 0 and cc == 0 and a == d and a > 0 and alpha >= 1 and not filter and not self._clip and (W > 1024 or H > 1024 or a ~= 1 and W * H >= BIG) then
			local how = if op == "source-over" then (if img._opaque then SET else OVER) elseif op == "lighter" and c._opaque then ADD elseif op == "multiply" and c._opaque then MUL else nil
			if how then drawTiles(c, img, floor(e + 0.5), floor(f + 0.5), a, how) return end
		end
		if a == 1 and d == 1 and b == 0 and cc == 0 and alpha >= 1 and not filter then
			local x, y = floor(e + 0.5), floor(f + 0.5)
			if sw == W and sh == H then
				direct.canvas, direct.w, direct.h, direct.buf, direct.img = img, W, H, nil, nil
				place(c, self._clip, direct, x, y, op)
				return
			end
			if not c._big then   -- a part of one, buffer to buffer
				local clip = { max(0, x), max(0, y), min(c._w, x + floor(sw + 0.5)), min(c._h, y + floor(sh + 0.5)) }
				local cl = self._clip
				if cl then clip[1], clip[2], clip[3], clip[4] = max(clip[1], cl[1]), max(clip[2], cl[2]), min(clip[3], cl[3]), min(clip[4], cl[4]); clip.rows = cl.rows end
				direct.canvas, direct.w, direct.h, direct.buf, direct.img = img, W, H, nil, nil
				place(c, clip, direct, x - floor(sx + 0.5), y - floor(sy + 0.5), op)
				return
			end
		end
		local smooth = self.imageSmoothingEnabled and (abs(a) ~= 1 or abs(d) ~= 1 or b ~= 0)
		local v = variant(img, sx, sy, sw, sh, a, b, cc, d, alpha, smooth, filter)
		place(c, self._clip, v, floor(e + 0.5) + v.ox, floor(f + 0.5) + v.oy, op)
	end

	------------------------------------------------------------ pixels in and out
	-- An ImageData's data is an array of numbers, r g b a r g b a. `new Uint32Array(img.data.buffer)` gives one of words.

	local function imageData(w, h, buf)
		local n = w * h * 4
		local t = table.create(max(0, n - 1), 0)
		if buf then for i = 1, n - 1 do t[i] = readu8(buf, i) end end
		if n > 0 then t[0] = if buf then readu8(buf, 0) else 0 end
		t.length = n
		local d = { width = w, height = h, data = JS.arr(t) }
		t.buffer = { of = d, words = w * h }
		return d
	end
	local U32 = G.Uint32Array.new
	G.Uint32Array.new = function(n)
		if type(n) == "table" and n.of then
			local t = table.create(n.words, 0)
			t[0], t[n.words] = 0, nil
			t.length = n.words
			n.of.words = JS.arr(t)
			return t
		end
		return U32(n)
	end
	function Ctx:createImageData(w, h) return imageData(w, h, nil) end
	function Ctx:getImageData(x, y, w, h)
		local c = self.canvas
		local src = pixels(c)
		if x == 0 and y == 0 and w == c._w and h == c._h then return imageData(w, h, src) end
		local buf = buffer.create(w * h * 4)
		for j = 0, h - 1 do
			local yy = y + j
			if yy >= 0 and yy < c._h then
				local x0, x1 = max(0, x), min(c._w, x + w)
				if x0 < x1 then copy(buf, (j * w + x0 - x) * 4, src, (yy * c._w + x0) * 4, (x1 - x0) * 4) end
			end
		end
		return imageData(w, h, buf)
	end
	function Ctx:putImageData(d, x, y)
		local c = self.canvas
		ready(c)
		local w, h = d.width, d.height
		local buf = buffer.create(w * h * 4)
		if d.words then
			local u = d.words
			for i = 0, w * h - 1 do local v = u[i]; if v ~= 0 then writeu32(buf, i * 4, v % 4294967296) end end
		else
			local t = d.data
			for i = 0, w * h * 4 - 1 do local v = t[i]; if v ~= 0 then writeu8(buf, i, if v >= 255 then 255 elseif v > 0 then floor(v + 0.5) else 0) end end
		end
		CV.putBuffer(c, buf, w, h, x, y)
	end
	function CV.putBuffer(c, buf, w, h, x, y)
		ready(c)
		local x0, y0, x1, y1 = max(0, x), max(0, y), min(c._w, x + w), min(c._h, y + h)
		if x0 >= x1 or y0 >= y1 then return end
		if x == 0 and y == 0 and w == c._w and h == c._h then c._buf = buf; CV.wrote(c); return end
		patch(c, x0, y0, x1, y1, function(b, W, ox, oy) softBlit(b, W, ox, oy, buf, w, x0 - x, y0 - y, x0, y0, x1 - x0, y1 - y0, "copy") end)
	end

	-- a canvas made from pixels that came with the game
	function CV.fromBuffer(w, h, buf)
		local c = CV.new(w, h)
		c._w, c._h, c._buf, c._inBuf, c._inImg, c._big = w, h, buf, true, false, false
		return c
	end

	-- Pictures made once and kept by name, let go of when they've not been asked for in a while.
	--   CV.keep(key, w, h, paint(ctx)) -> canvas
	local named, namedN = {}, 0
	function CV.keep(key, w, h, paint)
		local e = named[key]
		if e then e.at = frame; return e.c end
		if namedN > 900 then
			for k, o in named do if frame - o.at > 240 then CV.free(o.c); named[k] = nil; namedN -= 1 end end
		end
		local c = CV.new(w, h)
		local buf = paint(c:getContext("2d"), c)
		if buf then c = CV.fromBuffer(w, h, buf) end   -- (or it's given the pixels, done)
		named[key] = { c = c, at = frame }
		namedN += 1
		return c
	end
	-- ... and with only the part that's drawn on: { c, x, y } (its corner in what it was painted as)
	local trims = {}
	function CV.keepTrim(key, w, h, paint)
		local t = trims[key]
		if t then return t end
		local c = CV.new(w, h)
		paint(c:getContext("2d"), c)
		local buf = pixels(c)
		local x0, y0, x1, y1 = w, h, -1, -1
		for y = 0, h - 1 do
			local p = y * w * 4
			local a = 0
			while a < w and readu32(buf, p + a * 4) < 16777216 do a += 1 end
			if a < w then
				local b = w - 1
				while b > x1 and readu32(buf, p + b * 4) < 16777216 do b -= 1 end
				if a < x0 then x0 = a end
				if b > x1 then x1 = b end
				if y < y0 then y0 = y end
				y1 = y
			end
		end
		if x1 < 0 then x0, y0, x1, y1 = 0, 0, 0, 0 end
		local tw, th = x1 - x0 + 1, y1 - y0 + 1
		local cut = buffer.create(tw * th * 4)
		for y = 0, th - 1 do copy(cut, y * tw * 4, buf, ((y0 + y) * w + x0) * 4, tw * 4) end
		t = { c = CV.fromBuffer(tw, th, cut), x = x0, y = y0 }
		trims[key] = t
		return t
	end
	function CV.putTrim(key, w, h, x, y, buf) trims[key] = trims[key] or { c = CV.fromBuffer(w, h, buf), x = x, y = y } end
	CV.trims = trims
	-- One that's painted again when `state` isn't what it was (something moving, but not needing to every frame).
	local held, heldN = {}, 0
	function CV.hold(key, w, h, state, paint)
		local e = held[key]
		if not e then
			if heldN > 24 then for k, o in held do if frame - o.at > 60 then CV.free(o.c); held[k] = nil; heldN -= 1 end end end
			e = { c = CV.canvasFor(w, h) }
			e.c._held = true
			held[key] = e
			heldN += 1
		end
		e.at = frame
		if e.state ~= state then
			e.state = state
			CV.clear(e.c)
			local g = e.c:getContext("2d")
			g:_reset()
			g.imageSmoothingEnabled = false
			paint(g)
		end
		return e.c
	end
	function CV.free(c)
		CV.freeTiles(c)
		if c._variants then for _, e in c._variants do letGo(e); e.gone = true end c._variants = nil end
		if c._img then drop(c) end
	end
	-- for the layers: a canvas that's the engine's whatever its size; pixels written into one; one wiped; one shaded by another
	function CV.canvasFor(w, h)
		local c = CV.new(w, h)
		c._w, c._h, c._big = w, h, engine ~= nil
		if c._big then
			c._img = take(c, w, h)
			if c._img then c._img:DrawRectangle(Vector2.zero, V2(w, h), C3(0, 0, 0), 1, SET) else c._big = false end
		end
		if not c._big then c._buf = buffer.create(w * h * 4) end
		c._inBuf, c._inImg = not c._big, c._big
		return c
	end
	function CV.write(c, x, y, w, h, buf)
		if c._big then
			if not c._img then image(c) end
			c.at = frame
			c._img:WritePixelsBuffer(V2(x, y), V2(w, h), buf)
			stats.upload += 1
			c._inBuf = false
		else
			for j = 0, h - 1 do copy(c._buf, ((y + j) * c._w + x) * 4, buf, j * w * 4, w * 4) end
			c._inImg = false
		end
		c._ver += 1
	end
	function CV.clear(c) rectangle(c, nil, 0, 0, c._w, c._h, colour("transparent"), 0, "copy") end
	-- (multiplied by a picture, k times its size: what's see-through stays so)
	function CV.shade(c, by, x, y, k)
		if c._big then
			local img = image(by)
			if not img then return end
			if not c._img then image(c) end
			if k == 1 then c._img:DrawImage(V2(x, y), img, MUL)
			else c._img:DrawImageTransformed(V2(x, y), V2(k, k), 0, img, { CombineType = MUL, SamplingMode = Enum.ResamplerMode.Pixelated, PivotPoint = Vector2.zero }) end
			c._inBuf = false
			c._ver += 1
			return
		end
		local src, sw = pixels(by), by._w
		for j = max(0, y), min(c._h, y + by._h * k) - 1 do for i = max(0, x), min(c._w, x + sw * k) - 1 do
			local p = (j * c._w + i) * 4
			local v = readu32(c._buf, p)
			if v >= 16777216 then
				local l = readu32(src, ((j - y) // k * sw + (i - x) // k) * 4)
				writeu32(c._buf, p, band(v, 255) * band(l, 255) // 255 + band(rshift(v, 8), 255) * band(rshift(l, 8), 255) // 255 * 256 + band(rshift(v, 16), 255) * band(rshift(l, 16), 255) // 255 * 65536 + band(v, 4278190080))
			end
		end end
		c._ver += 1
	end
	JS.CV = CV
	CV.colour, CV.gradAt = colour, gradAt
	CV.mix, CV.place, CV.variant, CV.rectangle, CV.patch = mix, place, variant, rectangle, patch
	return CV
end
