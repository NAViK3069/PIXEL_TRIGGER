-- arena/pixfx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/pixfx.js"]
local function hoist()
	-- A palette: a list of '#rrggbb' colours (and the snapping worked out as it goes).
	M.palette = function(self, hexes)
		return {
			rgb = hexes:map(function(_, h)
			return JS.arr({[0] = G.parseInt(nil, JS.S.slice(h, 1, 3), 16), G.parseInt(nil, JS.S.slice(h, 3, 5), 16), (G.parseInt(nil, JS.S.slice(h, 5, 7), 16)), length = 3})
		end),
			near = G.Map.new(),
		}
	end

	-- Paint(g) draws the effect with (0, 0) at world point (x, y), in world units,
	-- within `size` world px square; it comes out over ctx as pixels in palette P.
	-- With a `cache` (an object of the caller's own) and a `key`: the pixels are
	-- kept there, and while the key's the same they're put down again as they
	-- were rather than worked out afresh.
	M.drawPixels = function(self, ctx, x, y, size, P, paint, cache, key)
	-- At twice the world's pixels, as in the original (what's bigger than the screen's own pixels is for the graphics card
	-- to put there: see layers.luau) - and only the part of it that's in view.
	local CV, min = JS.CV, math.min
	local RES = if ctx.canvas._route or math.abs(ctx._a) + math.abs(ctx._b) > 1.9 then M.RES else 1
	local rx, ry = math.floor(x + 0.5), math.floor(y + 0.5)
	local x0, y0 = -math.ceil(size / 2), -math.ceil(size / 2)
	local x1, y1 = -x0, -y0
	if cache then
		if cache.c and cache.key == key and cache.size == size and cache.res == RES then
			local smooth = ctx.imageSmoothingEnabled
			ctx.imageSmoothingEnabled = false
			ctx:drawImage(cache.c, rx + x0, ry + y0, cache.c.width / RES, cache.c.height / RES)
			ctx.imageSmoothingEnabled = smooth
			return
		end
	elseif ctx._b == 0 and ctx._c == 0 and ctx._a > 0 and ctx._d > 0 then
		CV.ready(ctx.canvas)
		local a, d, e, f = ctx._a, ctx._d, ctx._e, ctx._f
		x0 = math.max(x0, math.floor(-e / a) - rx - 1)
		y0 = math.max(y0, math.floor(-f / d) - ry - 1)
		x1 = math.min(x1, math.ceil((ctx.canvas.width - e) / a) - rx + 1)
		y1 = math.min(y1, math.ceil((ctx.canvas.height - f) / d) - ry + 1)
		if x0 >= x1 or y0 >= y1 then return end
	end
	local w, h = math.ceil((x1 - x0) * RES / 32) * 32, math.ceil((y1 - y0) * RES / 32) * 32
	local c
	if cache then
		c = cache.c
		if not c or c.width ~= w or c.height ~= h then c = CV.new(w, h) end
		c._soft = true
		cache.c, cache.key, cache.size, cache.res = c, key, size, RES
		c.res = RES
	else
		local k = (w * 4096 + h) * 4 + RES
		M._scratch = M._scratch or {}
		c = M._scratch[k]
		if not c then
			c = CV.new(w, h)
			c._soft = w * h < 90000
			c._fine, c._fx, c.res = RES > 1, RES > 1, RES
			M._scratch[k] = c
		end
	end
	local g = c:getContext("2d")
	g:_reset()
	g:clearRect(0, 0, w, h)
	g:setTransform(RES, 0, 0, RES, -x0 * RES, -y0 * RES)
	paint(nil, g)
	local buf = CV.pixels(c)
	local near = P._near
	if not near then near = {}; P._near = near end
	local readu32, writeu32 = buffer.readu32, buffer.writeu32
	local p = 0
	for j = 0, h - 1 do
		for i = 0, w - 1 do
			local v = readu32(buf, p)
			if v ~= 0 then
				-- (how see-through, in sixteen steps: the original leaves pixels out instead, which goes on and off as it fades)
				local al = (v // 16777216 + 8) // 16
				if al == 0 then writeu32(buf, p, 0)
				else
					local rgb = v % 16777216
					local q = near[rgb]
					if not q then
						local r, gg, b, best = rgb % 256, rgb // 256 % 256, rgb // 65536, math.huge
						for _, o in JS.of(P.rgb) do
							local dr, dg, db = r - o[0], gg - o[1], b - o[2]
							local dd = dr * dr * 2 + dg * dg * 4 + db * db * 3
							if dd < best then best = dd; q = o[2] * 65536 + o[1] * 256 + o[0] end
						end
						near[rgb] = q
					end
					writeu32(buf, p, q + min(255, al * 16) * 16777216)
				end
			end
			p += 4
		end
	end
	CV.wrote(c)
	local smooth = ctx.imageSmoothingEnabled
	ctx.imageSmoothingEnabled = false
	ctx:drawImage(c, rx + x0, ry + y0, w / RES, h / RES)
	ctx.imageSmoothingEnabled = smooth
end

	-- A soft glow (smooth, added on) round (x, y): stops [[0..1, 'rgba(...)'], ...].
	M.glowAt = function(self, ctx, x, y, r, stops)
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		local gr = ctx:createRadialGradient(x, y, 0, x, y, r)
		for _, _v in JS.of(stops) do
			local o, col = _v[0], _v[1]
			gr:addColorStop(o, col)
		end
		ctx.fillStyle = gr
		ctx:fillRect((x or 0/0) - (r or 0/0), (y or 0/0) - (r or 0/0), (r or 0/0) * 2, (r or 0/0) * 2)
		ctx:restore()
	end

	-- Pixels, not strokes, for an arc of an ellipse round (x, y) (tilted by tilt) from a0 to a1: in the current fillStyle.
	M.pixArc = function(self, ctx, x, y, rx, ry, tilt, a0, a1)
	local route = JS.CV.route
	if route and ctx.canvas._route and route.arc(ctx, x, y, rx, ry, tilt, a0, a1) then return end
	local floor, cos, sin = math.floor, math.cos, math.sin
	local n, c, s = math.max(2, math.ceil(math.abs(a1 - a0) * math.max(rx, ry))), cos(tilt), sin(tilt)
	if n ~= n or n > 20000 then return end
	local lx, ly = nil, nil     -- (a pixel twice over would be brighter than the rest, when it's faint)
	for i = 0, n do
		local a = a0 + (a1 - a0) * i / n
		local ex, ey = cos(a) * rx, sin(a) * ry
		local px, py = floor(x + ex * c - ey * s + 0.5), floor(y + ex * s + ey * c + 0.5)
		if px ~= lx or py ~= ly then lx, ly = px, py; ctx:fillRect(px, py, 1, 1) end
	end
end

	-- ... and for a straight line, a pixel at a time.
	M.pixLine = function(self, ctx, x0, y0, x1, y1)
	local route = JS.CV.route
	if route and ctx.canvas._route and route.line(ctx, x0, y0, x1, y1) then return end
	local floor = math.floor
	local n = math.max(1, math.ceil(math.max(math.abs(x1 - x0), math.abs(y1 - y0))))
	if n ~= n or n > 4096 then return end
	for i = 0, n do ctx:fillRect(floor(x0 + (x1 - x0) * i / n + 0.5), floor(y0 + (y1 - y0) * i / n + 0.5), 1, 1) end
end
end
local function run()
	-- Effects drawn as pixel art: the shapes are painted (with ordinary canvas
	-- paths and gradients) on a little canvas of their own at twice the world's
	-- pixels - as fine as the guns are drawn - then every pixel is snapped to the
	-- effect's palette (so a gradient comes out in bands) and anything see-through
	-- is dithered in or out rather than left faint, and that's put down over the
	-- scene. Used by the flame fist and the galaxy skills.
	M.RES = 2
	M.BAYER = (JS.arr({[0] = 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5, length = 16})):map(function(_, v) return ((v or 0/0) + 0.5 or 0/0) / 16 * 255 end)
	M.layers = G.Map.new()
end
return hoist, run
end
