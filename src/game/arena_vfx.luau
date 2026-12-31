-- arena/vfx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/vfx.js"]
local function hoist()
	-- ---------- the glow: soft light added over the pixels ----------
	-- (x, y), radius r, a palette's colour i at strength a; sq squashes it up and down; ring: a band round r0 instead of
	-- a disc.
	M.glow = function(self, ctx, x, y, r, pal, i, a, sq, r0)
		if sq == nil then
			sq = 1
		end
		if r0 == nil then
			r0 = -1
		end
		if (a or 0/0) <= 0.01 or (r or 0/0) < 1 then
			return
		end
		local col = (if M.TRIPLE[pal] ~= nil then M.TRIPLE[pal] else M.TRIPLE.volt)[i]
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		ctx:translate(x, y)
		if sq ~= 1 then
			ctx:scale(1, sq)
		end
		local g
		if (r0 or 0/0) >= 0 then
			g = ctx:createRadialGradient(0, 0, math.max(0, (r0 or 0/0) - (r or 0/0)), 0, 0, (r0 or 0/0) + (r or 0/0))
			g:addColorStop(0, "rgba(" .. JS.str(col) .. ", 0)")
			g:addColorStop(0.5, "rgba(" .. JS.str(col) .. ", " .. JS.str(a) .. ")")
			g:addColorStop(1, "rgba(" .. JS.str(col) .. ", 0)")
			ctx.fillStyle = g
			ctx:fillRect(-((r0 or 0/0) + (r or 0/0) or 0/0), -((r0 or 0/0) + (r or 0/0) or 0/0), ((r0 or 0/0) + (r or 0/0) or 0/0) * 2, ((r0 or 0/0) + (r or 0/0) or 0/0) * 2)
		else
			g = ctx:createRadialGradient(0, 0, 0, 0, 0, r)
			g:addColorStop(0, "rgba(" .. JS.str(col) .. ", " .. JS.str(a) .. ")")
			g:addColorStop(0.35, "rgba(" .. JS.str(col) .. ", " .. JS.str((a or 0/0) * 0.45) .. ")")
			g:addColorStop(1, "rgba(" .. JS.str(col) .. ", 0)")
			ctx.fillStyle = g
			ctx:fillRect(-(r or 0/0), -(r or 0/0), (r or 0/0) * 2, (r or 0/0) * 2)
		end
		ctx:restore()
	end

	M.buffer = function(self, W)
		local b = M.bufs:get(W)
		if not (b and b ~= 0 and b ~= "") then
			local c = G.document:createElement("canvas")
			do
				local _t1 = W
				c.height = _t1
				c.width = _t1
			end
			local g = c:getContext("2d")
			local img = g:createImageData(W, W)
			b = {c = c, g = g, img = img, u = G.Uint32Array.new(img.data.buffer), W = W}
			M.bufs:set(W, b)
			if (M.bufs.size or 0/0) > 40 then
				M.bufs:delete(M.bufs:keys():next().value)
			end
		end
		b.u:fill(0)
		return b
	end

	M.put = function(self, ctx, b, x, y)
		b.g:putImageData(b.img, 0, 0)
		ctx:drawImage(b.c, math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5))
	end

	-- ---------- blast ----------
	-- A seeded run of random numbers (each blast its own).
	M.rng = function(self, seed)
		local s
		do
			local _t1 = JS.int((seed or 0/0) * 1000000)
			s = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		return function(_)
			s = JS.int(JS.imul(JS.bxor(s, JS.shr(s, 15)), 2246822507) + 2654435769)
			s = JS.bxor(s, JS.shr(s, 13))
			return math.fmod(JS.shr(s, 0), 100000) / 100000
		end
	end

	M.initBlast = function(self, e)
		local R_ = e.r
		local D = e.dur
		local r = M.rng(nil, e.seed)
		local parts = {fire = JS.arr({length = 0}), smoke = JS.arr({length = 0}), streak = JS.arr({length = 0}), ember = JS.arr({length = 0})}
		-- the heart of it: a few big billows, hardly moving, the hottest
		for i = 0, 3 do
			parts.fire:push({
						a = (r(nil) or 0/0) * 6.28,
						sp = (R_ or 0/0) * (r(nil) or 0/0) * 0.6,
						r0 = (R_ or 0/0) * (0.3 + 0.12 * (r(nil) or 0/0)),
						grow = 1.5,
						life = (D or 0/0) * (0.3 + 0.1 * (r(nil) or 0/0)),
						delay = 0,
						drag = 4,
						up = (R_ or 0/0) * 1.1,
					})
		end
		-- the fireball: billows thrown out every way, mostly up and out, swelling as they go
		local nf = math.floor(14 + (R_ or 0/0) * 0.45 + 0.5)
		for i = 0, nf - 1e-9 do
			local a = (-1.5707963267948966) + ((r(nil) or 0/0) - 0.5) * 3.141592653589793 * 1.9
			parts.fire:push({
						a = a,
						sp = (R_ or 0/0) * (1.6 + 3 * (r(nil) or 0/0)),
						r0 = (R_ or 0/0) * (0.13 + 0.17 * (r(nil) or 0/0)),
						grow = 1.5 + (r(nil) or 0/0),
						life = (D or 0/0) * (0.2 + 0.24 * (r(nil) or 0/0)),
						delay = (r(nil) or 0/0) * 0.05,
						drag = 3.4,
						up = (R_ or 0/0) * (0.9 + (r(nil) or 0/0) or 0/0),
					})
		end
		-- the smoke after it: slower, bigger, rising, staying
		local ns = math.floor(9 + (R_ or 0/0) * 0.3 + 0.5)
		for i = 0, ns - 1e-9 do
			local a = (-1.5707963267948966) + ((r(nil) or 0/0) - 0.5) * 3.141592653589793 * 1.4
			parts.smoke:push({
						a = a,
						sp = (R_ or 0/0) * (0.8 + 1.8 * (r(nil) or 0/0)),
						r0 = (R_ or 0/0) * (0.2 + 0.16 * (r(nil) or 0/0)),
						grow = 2 + (r(nil) or 0/0),
						life = (D or 0/0) * (0.6 + 0.4 * (r(nil) or 0/0)),
						delay = 0.04 + (r(nil) or 0/0) * 0.14,
						drag = 2.2,
						up = (R_ or 0/0) * (0.7 + 0.6 * (r(nil) or 0/0)),
					})
		end
		-- sparks streaking off, falling
		local nk = math.floor(10 + (R_ or 0/0) * 0.45 + 0.5)
		for i = 0, nk - 1e-9 do
			local a = (-1.5707963267948966) + ((r(nil) or 0/0) - 0.5) * 3.141592653589793 * 1.7
			parts.streak:push({a = a, sp = (R_ or 0/0) * (7 + 9 * (r(nil) or 0/0)), life = 0.22 + 0.4 * (r(nil) or 0/0), delay = (r(nil) or 0/0) * 0.04, drag = 1.4, g = 520})
		end
		-- embers: little glowing bits drifting about and down, a long while
		local ne = math.floor(8 + (R_ or 0/0) * 0.3 + 0.5)
		for i = 0, ne - 1e-9 do
			local a = (-1.5707963267948966) + ((r(nil) or 0/0) - 0.5) * 3.141592653589793 * 1.6
			parts.ember:push({
						a = a,
						sp = (R_ or 0/0) * (2 + 3.5 * (r(nil) or 0/0)),
						life = (D or 0/0) * (0.5 + 0.5 * (r(nil) or 0/0)),
						delay = (r(nil) or 0/0) * 0.1,
						drag = 2.5,
						g = 40 + 60 * (r(nil) or 0/0),
						wob = (r(nil) or 0/0) * 6.28,
					})
		end
		return parts
	end

	-- a billow's place and size at t (null before it's begun or after it's done)
	M.billow = function(self, p, t)
		local tl = (t or 0/0) - (p.delay or 0/0)
		if tl < 0 or tl > (p.life or 0/0) then
			return nil
		end
		local q = tl / (p.life or 0/0)
		local vx = math.cos((p.a or 0/0)) * (p.sp or 0/0)
		local vy = math.sin((p.a or 0/0)) * (p.sp or 0/0)
		return {x = M.at(nil, vx, 0, p.drag, tl), y = M.at(nil, vy * 0.8, -(p.up or 0/0), p.drag, tl), r = (p.r0 or 0/0) * (1 + ((p.grow or 0/0) - 1) * (M.ease(nil, q * 1.4) or 0/0)), q = q}
	end

	M.drawBlast = function(self, ctx, e, k)
	-- (as in the original, its closures written out: this is a few million pixels to a book of them)
	local CV = JS.CV
	local floor, ceil, max, min, sqrt = math.floor, math.ceil, math.max, math.min, math.sqrt
	local readu32, writeu32 = buffer.readu32, buffer.writeu32
	local R, t = e.r, e.t
	local pal = e.pal or "fire"
	local P = M.RGB[pal] or M.RGB.fire
	local S = if e.smoke then M.RGB.smoke else nil
	if not e.parts then e.parts = M.initBlast(nil, e) end
	local function strong(v) return max(0, min(1, v)) end
	M.glow(nil, ctx, e.x, e.y, R * 4, pal, 1, 0.9 * strong(1 - t / 0.14))
	M.glow(nil, ctx, e.x, e.y - R * 0.3 * k, R * (1.8 + k), pal, 3, 0.55 * strong(1 - k * 1.6) ^ 2)
	local W = M.size(nil, R * 2.9)
	local c = W // 2
	local buf = buffer.create(W * W * 4)
	-- the colours as plain rgb words
	local pc, sc = {}, {}
	for i = 0, 6 do pc[i] = P[i] % 16777216; sc[i] = if S then S[i] % 16777216 else 0 end
	local function put(q, A, col)   -- (the stronger of the two: what's in front, mostly)
		if A >= readu32(buf, q) // 16777216 then writeu32(buf, q, A * 16777216 + col) end
	end
	local function edges(b, r)
		return max(-c, floor(b - r)), min(c - 1, ceil(b + r))
	end
	-- the smoke, behind
	for _, p in JS.of(e.parts.smoke) do
		local s = M.billow(nil, p, t)
		if s then
			local fade = 255 * (1 - s.q) ^ 0.7 * 0.9 * min(1, (t - p.delay) / 0.12)
			local bx, by, br = s.x, s.y, s.r
			local r2, inv, young = br * br, 1 / br, s.q < 0.3
			local ya, yb = edges(by, br)
			local xa, xb = edges(bx, br)
			for y = ya, yb do
				local dy = y - by
				local q = ((c + y) * W + c + xa) * 4
				for x = xa, xb do
					local dx = x - bx
					local d2 = dx * dx + dy * dy
					if d2 <= r2 then
						local dd = d2 * inv * inv
						local A = floor(fade * (1 - dd * dd) + 0.5)
						if A >= 10 then
							local lit = -(dx * 0.5 + dy * 0.85) * inv
							local shade = 0.5 + lit * 0.4 - sqrt(dd) * 0.2
							if S then
								if young and lit < -0.25 then put(q, A, pc[5]) else put(q, A, sc[max(1, min(6, floor(5.5 - shade * 4)))]) end
							else put(q, A, pc[max(3, min(6, floor(6.5 - shade * 3)))]) end
						end
					end
					q += 4
				end
			end
		end
	end
	-- the fire: hottest at the heart of each billow, cooling as it goes
	for _, p in JS.of(e.parts.fire) do
		local s = M.billow(nil, p, t)
		if s then
			local heat = 1 - s.q
			local hot, A0 = heat * heat * 0.85 - 0.12, if s.q < 0.65 then 255 else 255 * (1 - (s.q - 0.65) / 0.35)
			local A1, A2, rim = floor(A0 + 0.5), floor(A0 * 0.55 + 0.5), 0.95 - s.q * 0.55
			local bx, by, br = s.x, s.y, s.r
			local r2, inv = br * br, 1 / br
			local ya, yb = edges(by, br)
			local xa, xb = edges(bx, br)
			for y = ya, yb do
				local dy = y - by
				local q = ((c + y) * W + c + xa) * 4
				for x = xa, xb do
					local dx = x - bx
					local d2 = dx * dx + dy * dy
					if d2 <= r2 then
						local d = sqrt(d2) * inv
						local A = if d > 0.88 then A2 else A1
						if A >= 10 then
							local lit = -(dx * 0.5 + dy * 0.85) * inv
							local l = hot + (1 - d) * 0.35 + lit * 0.15
							if S and (l < 0.2 or d > rim) then put(q, A, sc[max(2, min(5, floor(4.5 - lit * 1.5)))])
							elseif l < 0.12 then put(q, A, pc[5])
							else put(q, A, pc[max(0, min(5, floor((1 - l) * 5 + 0.5)))]) end
						end
					end
					q += 4
				end
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, W, buf), floor(e.x - c + 0.5), floor(e.y - c + 0.5))
	if not (JS.flips and JS.flips.baking) then M.blastBits(nil, ctx, e, t, pal) end
end

	M.blastBits = function(self, ctx, e, t, pal)
	-- The sparks are little pictures, made once for each way they can fly (in 48) and how long they are.
	local CV = JS.CV
	local floor, exp, sqrt, sin, cos = math.floor, math.exp, math.sqrt, math.sin, math.cos
	local Pc = M.PAL[pal] or M.PAL.fire
	if not M.PAL[pal] then pal = "fire" end
	local ex0, ey0 = e.x, e.y
	local was, all, min = ctx.globalCompositeOperation, ctx.globalAlpha, math.min
	ctx.globalCompositeOperation = "lighter"
	for _, p in JS.of(e.parts.streak) do
		local tl = t - p.delay
		if tl >= 0 and tl <= p.life then
			local dr, vx, vy = p.drag, cos(p.a) * p.sp, sin(p.a) * p.sp
			local k = exp(-dr * tl)
			local gg = p.g / dr
			local x, y = ex0 + vx / dr * (1 - k), ey0 + vy / dr * (1 - k) + gg * (tl - (1 - k) / dr)
			local cx, cy = vx * k, vy * k + gg * (1 - k)
			local sp = sqrt(cx * cx + cy * cy)
			local L = floor(math.min(14, sp * 0.03) / 2 + 0.5) * 2
			local young = if tl / p.life < 0.5 then 0 else 1
			local way = floor(math.atan2(cy, cx) / 6.2831853 * 48 + 0.5) % 48
			local c = CV.keep("spark" .. pal .. way .. "," .. L .. "," .. young, 32, 32, function(g)
				local ux, uy = cos(way / 48 * 6.2831853), sin(way / 48 * 6.2831853)
				for i = L, 0, -1 do
					g.fillStyle = if i < 2 then Pc[young] elseif i < L * 0.5 then Pc[2] else Pc[4]
					g:fillRect(16 - floor(ux * i + 0.5), 16 - floor(uy * i + 0.5), 1, 1)
				end
			end)
			ctx.globalAlpha = all * min(1, (1 - tl / p.life) * 3)      -- (gone gradually)
			ctx:drawImage(c, floor(x + 0.5) - 16, floor(y + 0.5) - 16)
		end
	end
	for _, p in JS.of(e.parts.ember) do
		local tl = t - p.delay
		if tl >= 0 and tl <= p.life then
			local q = tl / p.life
			-- (glowing and dimming as it drifts, less and less of it)
			local tick = floor(tl * 9)
			local on = tl * 9 - tick
			local lit = M.ph(nil, tick, p.wob * 100, e.seed) * (1 - on) + M.ph(nil, tick + 1, p.wob * 100, e.seed) * on
			ctx.globalAlpha = all * min(1, (1 - q) * 2.2) * (0.55 + 0.45 * lit)
			do
				local dr = p.drag
				local k = 1 - exp(-dr * tl)
				local x = ex0 + cos(p.a) * p.sp / dr * k + sin(tl * 5 + p.wob) * 3
				local y = ey0 + sin(p.a) * p.sp / dr * k + p.g / dr * (tl - k / dr)
				ctx.fillStyle = Pc[if q < 0.4 then 1 elseif q < 0.7 then 2 else 3]
				ctx:fillRect(floor(x + 0.5), floor(y + 0.5), 1, 1)
			end
		end
	end
	ctx.globalCompositeOperation, ctx.globalAlpha = was, all
end

	-- ---------- ring ----------
	M.drawRing = function(self, ctx, e, k)
	-- (as in the original, only looking at the pixels it's on, its edges as faint as the bit of a pixel they cover: it goes
	-- out smoothly, however slowly)
	local CV = JS.CV
	local floor, ceil, max, min, sqrt = math.floor, math.ceil, math.max, math.min, math.sqrt
	local R, pal, sq = e.r, e.pal or "volt", e.sq or 1
	local P = M.RGB[pal] or M.RGB.volt
	local r = R * (0.12 + 0.88 * M.ease(nil, k))
	local th = max(1, (e.w or R * 0.2) * (1 - k) ^ 1.4)
	M.glow(nil, ctx, e.x, e.y, max(3, th * 2.2), pal, 2, 0.5 * (1 - k) ^ 1.5, sq, r - th / 2)
	local ex, ey = ceil(r + th) + 1, ceil((r + th) * sq) + 1
	local W, H = ex * 2 + 2, ey * 2 + 2
	local out2, inner = (r + 1) ^ 2, max(0, r - th - 1) ^ 2
	local A = 255 * (1 - k) ^ 0.75
	local col = {}
	for i = 0, 5 do for q = 1, 4 do col[i * 4 + q] = P[i] % 16777216 + floor(A * q / 4 + 0.5) * 16777216 end end
	local buf = buffer.create(W * H * 4)
	for y = -ey, ey do
		local yy = (y / sq) ^ 2
		if yy <= out2 then
			local far = floor(sqrt(out2 - yy))
			local near = if yy < inner then ceil(sqrt(inner - yy)) else 0
			for x = near, far do
				local d = sqrt(x * x + yy)
				local cover = floor(min(1, r + 0.5 - d, d - (r - th) + 0.5) * 4 + 0.5)
				if cover < 1 then continue end
				local depth = (r - d) / th
				local i = if k < 0.1 then 0 elseif depth < 0.35 then floor(k * 2 + 0.5) else 1 + floor(depth * 1.5 + k * 2.5 + 0.5)
				local v = col[max(0, min(5, i)) * 4 + cover]
				local p = ((ey + y) * W + ex) * 4
				buffer.writeu32(buf, p + x * 4, v)
				buffer.writeu32(buf, p - x * 4, v)
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, H, buf), floor(e.x + 0.5) - ex, floor(e.y + 0.5) - ey)
end

	-- ---------- star ----------
	M.drawStar = function(self, ctx, e, k)
		local pal = (if e.pal ~= nil then e.pal else "volt")
		local P_ = (if M.PAL[pal] ~= nil then M.PAL[pal] else M.PAL.volt)
		local x = math.floor((e.x or 0/0) + 0.5)
		local y = math.floor((e.y or 0/0) + 0.5)
		local f = math.sin(3.141592653589793 * (M.clamp(nil, k) or 0/0))
		local L = math.floor((e.r or 0/0) * f + 0.5)
		local d = math.floor((e.r or 0/0) * 0.45 * f * (1 - (k or 0/0)) + 0.5)
		M.glow(nil, ctx, x, y, (e.r or 0/0) * 1.6, pal, 2, 0.55 * f)
		if L < 1 then
			ctx.fillStyle = P_[2]
			ctx:fillRect(x, y, 1, 1)
			return
		end
		-- the long cross: white at the heart, the colour toward its tips
		for i = -L, L do
			local q = math.abs(i) / L
			ctx.fillStyle = (if q < 0.35 then P_[0] else (if q < 0.7 then P_[1] else P_[3]))
			ctx:fillRect(x + i, y, 1, 1)
			ctx:fillRect(x, y + i, 1, 1)
		end
		ctx.fillStyle = P_[2]
		for i = 1, d do
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 1, length = 2}), JS.arr({[0] = 1, -1, length = 2}), JS.arr({[0] = -1, 1, length = 2}), (JS.arr({[0] = -1, -1, length = 2})), length = 4}), -1 do
				local sx, sy = _v[0], _v[1]
				ctx:fillRect(x + (sx or 0/0) * i, y + (sy or 0/0) * i, 1, 1)
			end
		end
		if L > 3 then
			ctx.fillStyle = P_[0]
			ctx:fillRect(x - 1, y - 1, 3, 3)
		end
		if L > 6 and (k or 0/0) < 0.5 then
			ctx.fillStyle = P_[1]
			ctx:fillRect(x - 2, y, 5, 1)
			ctx:fillRect(x, y - 2, 1, 5)
		end
	end

	-- ---------- slash ----------
	M.drawSlash = function(self, ctx, e, k)
	-- (as in the original, only looking at the pixels it's on)
	local CV = JS.CV
	local floor, ceil, max, min, sqrt, atan2, sin, pi = math.floor, math.ceil, math.max, math.min, math.sqrt, math.atan2, math.sin, math.pi
	local R, pal, dir, sweep, tilt = e.r, e.pal or "steel", e.dir or 1, e.sweep or 2.2, e.tilt or 1
	local w = e.w or R * 0.4
	local P = M.RGB[pal] or M.RGB.steel
	local head, tail = M.ease(nil, k / 0.35), max(0, min(1, (k - 0.2) / 0.8)) ^ 1.3
	if head <= tail then return end
	local a0 = (e.a or 0) - dir * sweep / 2
	local mid = a0 + dir * sweep * (head + tail) / 2
	M.glow(nil, ctx, e.x + math.cos(mid) * R * 0.75, e.y + sin(mid) * R * 0.75 * tilt, R * 0.9, pal, 2, 0.45 * (1 - k))
	local ex = ceil(R + 2)
	local W = ex * 2 + 1
	local out2, inner = (R + 1) ^ 2, max(0, R - w - 1) ^ 2
	local A = floor(255 * (if k < 0.45 then 1 else 1 - (k - 0.45) / 0.55) + 0.5) * 16777216
	local col, more = {}, floor(k * 2.2 + 0.5)
	for i = 0, 3 do col[i] = P[max(0, min(5, i + more))] % 16777216 + A end
	local buf = buffer.create(W * W * 4)
	for y = -ex, ex do
		local gy = y / tilt
		local yy = gy * gy
		if yy <= out2 then
			local far = min(ex, floor(sqrt(out2 - yy)))
			for x = -far, far do
				local d2 = x * x + yy
				if d2 >= inner then
					local s = ((atan2(gy, x) - a0) * dir) % (pi * 2) / sweep
					if s <= 1 and s >= tail and s <= head then
						local thick = w * sin(pi * (s - tail) / (head - tail)) ^ 0.8 * (1 - tail * 0.6)
						local depth = (R - sqrt(d2)) / max(1, thick)
						if depth >= 0 and depth <= 1 then
							buffer.writeu32(buf, ((y + ex) * W + x + ex) * 4, col[if depth < 0.45 then 0 elseif depth < 0.68 then 1 elseif depth < 0.86 then 2 else 3])
						end
					end
				end
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, W, buf), floor(e.x + 0.5) - ex, floor(e.y + 0.5) - ex)
end

	-- ---------- bolt ----------
	M.boltPoints = function(self, x0, y0, x1, y1, seed, tick, rough)
		local pts = JS.arr({[0] = JS.arr({[0] = x0, y0, length = 2}), (JS.arr({[0] = x1, y1, length = 2})), length = 2})
		local L = JS.hypot((x1 or 0/0) - (x0 or 0/0), (y1 or 0/0) - (y0 or 0/0))
		do
			local lvl = 0
			local amp = L * 0.22 * (rough or 0/0)
			while lvl < 4 do
				do
					local nx = JS.arr({length = 0})
					do
						for i = 0, pts.length - 1 - 1e-9 do
							local ax, ay
							do
								local _t1 = pts[i]
								ax = _t1[0]
								ay = _t1[1]
							end
							local bx, by
							do
								local _t2 = pts[i + 1]
								bx = _t2[0]
								by = _t2[1]
							end
							local dx = (bx or 0/0) - (ax or 0/0)
							local dy = (by or 0/0) - (ay or 0/0)
							local l
							do
								local _t3 = JS.hypot(dx, dy)
								l = (if _t3 and _t3 ~= 0 and _t3 == _t3 then _t3 else 1)
							end
							local o = ((M.hash(nil, i + lvl * 31, seed, tick) or 0/0) - 0.5) * 2 * amp
							nx:push(pts[i], JS.arr({[0] = (JS.add(ax, bx) or 0/0) / 2 - dy / l * o, (JS.add(ay, by) or 0/0) / 2 + dx / l * o, length = 2}))
						end
					end
					nx:push(pts[pts.length - 1])
					pts = nx
				end
				lvl = lvl + 1
				amp = amp * 0.5
			end
		end
		return pts
	end

	M.strokePts = function(self, ctx, pts, col, wide, keep)
		if keep == nil then
			keep = function(_) return true end
		end
		ctx.fillStyle = col
		do
			for i = 0, (JS.len(pts) or 0/0) - 1 - 1e-9 do
				local ax, ay
				do
					local _t1 = JS.iterable(pts[i])
					ax = _t1[0]
					ay = _t1[1]
				end
				local bx, by
				do
					local _t2 = JS.iterable(pts[i + 1])
					bx = _t2[0]
					by = _t2[1]
				end
				local n = math.max(1, math.ceil(math.max(math.abs((bx or 0/0) - (ax or 0/0)), math.abs((by or 0/0) - (ay or 0/0)))))
				for j = 0, n do
					local x = math.floor(((ax or 0/0) + ((bx or 0/0) - (ax or 0/0)) * j / n or 0/0) + 0.5)
					local y = math.floor(((ay or 0/0) + ((by or 0/0) - (ay or 0/0)) * j / n or 0/0) + 0.5)
					if not keep(nil, x, y, i) then
						continue
					end
					if wide and wide ~= 0 and wide ~= "" then
						ctx:fillRect(x - 1, y - 1, 3, 3)
					else
						ctx:fillRect(x, y, 1, 1)
					end
				end
			end
		end
	end

	M.drawBolt = function(self, ctx, e, k)
		local pal = (if e.pal ~= nil then e.pal else "volt")
		local P_ = (if M.PAL[pal] ~= nil then M.PAL[pal] else M.PAL.volt)
		local tick = math.floor((e.t or 0/0) / 0.045)
		local seed = e.seed
		M.glow(nil, ctx, (JS.add(e.x, e.x1) or 0/0) / 2, (JS.add(e.y, e.y1) or 0/0) / 2, JS.hypot((e.x1 or 0/0) - (e.x or 0/0), (e.y1 or 0/0) - (e.y or 0/0)) * 0.7 + 8, pal, 3, 0.4 * (1 - (k or 0/0)))
		local pts = M.boltPoints(nil, e.x, e.y, e.x1, e.y1, seed, (if (k or 0/0) < 0.45 then tick else 0), (if (k or 0/0) < 0.45 then 1 else 1.6))
		if (k or 0/0) < 0.45 then
			M.strokePts(nil, ctx, pts, P_[3], true)
			M.strokePts(nil, ctx, pts, (if (k or 0/0) < 0.2 then P_[0] else P_[1]), false)
			-- a fork or two off it
			do
				for f = 0, ((if e.fork ~= nil then e.fork else 2) or 0/0) - 1e-9 do
					local i = 2 + math.floor((M.hash(nil, f, seed, tick) or 0/0) * (pts.length - 4))
					local sx, sy
					do
						local _t1 = pts[i]
						sx = _t1[0]
						sy = _t1[1]
					end
					local a = math.atan2((e.y1 or 0/0) - (e.y or 0/0), (e.x1 or 0/0) - (e.x or 0/0)) + ((M.hash(nil, f, seed, 9) or 0/0) - 0.5) * 2.2
					local L = JS.hypot((e.x1 or 0/0) - (e.x or 0/0), (e.y1 or 0/0) - (e.y or 0/0)) * (0.2 + 0.25 * (M.hash(nil, f, seed, 3) or 0/0))
					local br = M.boltPoints(nil, sx, sy, (sx or 0/0) + math.cos(a) * L, (sy or 0/0) + math.sin(a) * L, (seed or 0/0) + f * 7, tick, 1)
					M.strokePts(nil, ctx, br, P_[3], false)
				end
			end
		else
			-- (left curling there, dying away)
			ctx:save()
			ctx.globalAlpha = 1 - ((k or 0/0) - 0.45) / 0.55
			M.strokePts(nil, ctx, pts, (if (k or 0/0) < 0.7 then P_[3] else P_[4]), false)
			ctx:restore()
		end
		if (k or 0/0) < 0.25 then
			ctx.fillStyle = P_[0]
			ctx:fillRect(math.floor((e.x1 or 0/0) + 0.5) - 2, math.floor((e.y1 or 0/0) + 0.5) - 2, 5, 5)
		end
	end

	-- ---------- spikes ----------
	M.drawSpikes = function(self, ctx, e, k)
	-- (as in the original, each pixel once: one over another, faint, would be brighter than the rest)
	local CV = JS.CV
	local floor, ceil, max, abs = math.floor, math.ceil, math.max, math.abs
	local function round(v) return floor(v + 0.5) end
	local R, pal, seed = e.r, e.pal or "ice", e.seed
	local P = M.RGB[pal] or M.RGB.ice
	local n = e.n or 8
	local spread = e.spread or math.pi * 2
	local a0 = (e.a or 0) - spread / 2
	local out, fade = M.ease(nil, k / 0.3), max(0, math.min(1, (k - 0.35) / 0.65))
	M.glow(nil, ctx, e.x, e.y, R * 0.9, pal, 2, 0.5 * (1 - k))
	local c = ceil(R) + 5
	local W = c * 2 + 1
	local buf = buffer.create(W * W * 4)
	local A = round(255 * (1 - fade)) * 16777216
	local col = {}
	for i = 0, 5 do col[i] = P[i] % 16777216 + A end
	for i = 0, n - 1 do
		local a = a0 + spread * (i + M.hash(nil, i, seed) * 0.6) / n
		local L, base = R * (0.55 + 0.45 * M.hash(nil, i, seed, 1)) * out, max(1, (2 + M.hash(nil, i, seed, 2) * 2) * (1 - fade))
		local ux, uy = math.cos(a), math.sin(a)
		local s = R * 0.15 * out
		while s < L do
			local q = s / L
			local half = round(base * (1 - q))
			for j = -half, half do
				local x, y = round(ux * s - uy * j), round(uy * s + ux * j)
				buffer.writeu32(buf, ((y + c) * W + x + c) * 4, if abs(j) == half and half > 0 then col[4] elseif q > 0.75 then col[0] elseif j < 0 then col[1] else col[2])
			end
			s += 1
		end
	end
	ctx:drawImage(CV.fromBuffer(W, W, buf), round(e.x) - c, round(e.y) - c)
end

	-- ---------- roar ----------
	-- A roar going out from a mouth: waves of sound one after another, fat bright arcs thrown forward the way it faces
	-- and thinner ones round behind, each widening as it goes, thinning and fading; between them the air shimmering
	-- (bright and dark bands). o: { r (how far it carries), dir (1 / -1: the way it faces), pal, n (waves) }
	M.drawRoar = function(self, ctx, e, k)
	-- (as in the original, but every pixel once, and a wave's edges as faint as the bit of a pixel they're on: they go out
	-- and thin away smoothly)
	local CV = JS.CV
	local floor, ceil, max, min, sqrt, atan2 = math.floor, math.ceil, math.max, math.min, math.sqrt, math.atan2
	local readu32, writeu32 = buffer.readu32, buffer.writeu32
	local pal, R, n, dir = e.pal or "blood", e.r, e.n or 4, e.dir or 1
	local P = M.RGB[pal] or M.RGB.blood
	local x0, y0 = floor(e.x + 0.5), floor(e.y + 0.5)
	M.glow(nil, ctx, x0 + dir * 10, y0, R * 0.6, pal, 2, 0.5 * (1 - k) ^ 2)
	local ex, ey = ceil(R) + 3, ceil(R * 0.85) + 3
	local W, H = ex * 2 + 1, ey * 2 + 1
	local buf = buffer.create(W * H * 4)
	for w = 0, n - 1 do
		local q = (k - w * 0.11) / (1 - (n - 1) * 0.11)
		if q <= 0 or q >= 1 then continue end
		local r, fade, th = 8 + (R - 8) * M.ease(nil, q), (1 - q) ^ 1.2, max(1, (5 - w) * (1 - q) + 1)
		M.glow(nil, ctx, x0, y0, max(3, th * 2.5), pal, 2, 0.35 * fade, 0.85, r)
		local out, inner = r + 1, max(0, r - th - 2.5)
		for y = max(-ey, floor(-out * 0.85)), min(ey, ceil(out * 0.85)) do
			local yy = y / 0.85
			for x = -min(ex, ceil(out)), min(ex, ceil(out)) do
				local d = sqrt(x * x + yy * yy)
				if d <= out and d >= inner and d > 0 then
					local fw = x / d * dir       -- (1 straight ahead .. -1 straight behind)
					local t = if fw > 0.2 then th else 1
					local cover = min(1, r + 0.5 - d, d - (r - t) + 0.5)
					local col, al = if fw > 0.75 then P[if q < 0.4 then 0 else 1] elseif fw > 0.2 then P[2] else P[3], fade
					if fw < -0.3 then      -- (behind it: broken, faint)
						local dash = (atan2(yy, x) + w * 0.05) / 6.2831853 * 72 % 1
						cover = min(cover, max(0, min(1, (0.25 - math.abs(dash - 0.5)) * d * 0.08 + 0.5)))
					elseif cover <= 0 and fw >= 0.4 then     -- (the air between the waves: a dark band just inside the bright one)
						cover, col, al = min(1, r - th - 0.5 - d + 1, d - (r - th - 1.5) + 0.5), P[5], fade * 0.5
					end
					if cover > 0 then
						local A = floor((1 - (1 - al) ^ 1.5) * floor(cover * 4 + 0.5) / 4 * 255 + 0.5)
						local p = ((y + ey) * W + x + ex) * 4
						if A > readu32(buf, p) // 16777216 then writeu32(buf, p, A * 16777216 + col % 16777216) end
					end
				end
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, H, buf), x0 - ex, y0 - ey)
end

	-- ---------- lines ----------
	-- Speed lines bursting out from a point: dozens of thin streaks racing outward, white at their heads, the colour
	-- behind, more of them (and longer) the way it faces - the air itself thrown back. o: { r, dir (1 / -1, or 0: all
	-- round), pal, n }
	M.drawLines = function(self, ctx, e, k)
	-- (as in the original, but every pixel once: the brightest of what's on it)
	local CV = JS.CV
	local floor, ceil, max = math.floor, math.ceil, math.max
	local pal, R, n, dir, seed = e.pal or "blood", e.r, e.n or 28, e.dir or 0, e.seed
	local P = M.RGB[pal] or M.RGB.blood
	local c = ceil(R) + 8
	local W = c * 2 + 1
	local buf = buffer.create(W * W * 4)
	for i = 0, n - 1 do
		local h = M.hash(nil, i, seed)
		local a = if dir ~= 0 then (if dir > 0 then 0 else math.pi) + (h - 0.5) * math.pi * (if M.hash(nil, i, seed, 5) < 0.75 then 1.1 else 2) else h * math.pi * 2
		local fw, delay = if dir ~= 0 then max(0, math.cos(a) * dir) else 1, M.hash(nil, i, seed, 1) * 0.25
		local q = (k - delay) / (1 - delay)
		if q <= 0 or q >= 1 then continue end
		local r0, L, ux, uy = 6 + R * M.ease(nil, q) * (0.5 + 0.5 * fw), (8 + 22 * fw) * (1 - q * 0.6), math.cos(a), math.sin(a) * 0.85
		local A = floor((1 - q) ^ 0.8 * 255 + 0.5)
		for j = 0, ceil(L) - 1 do
			local p = ((floor(uy * (r0 - j) + 0.5) + c) * W + floor(ux * (r0 - j) + 0.5) + c) * 4
			if A > buffer.readu32(buf, p) // 16777216 then buffer.writeu32(buf, p, A * 16777216 + P[if j < 2 then 0 elseif j < L * 0.4 then 1 elseif j < L * 0.75 then 2 else 3] % 16777216) end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, W, buf), floor(e.x + 0.5) - c, floor(e.y + 0.5) - c)
end

	-- ---------- aura ----------
	-- Power flaring up off a body: tongues of light licking up round it, white at the heart, the colour outside, dark at
	-- their tips, flickering, rising and dying down. (x, y): the feet. o: { r (how wide), h (how tall), pal }
	M.drawAura = function(self, ctx, e, k)
	-- (as in the original, its tongues going from one height to the next rather than jumping there, their tips fainter
	-- rather than broken)
	local CV = JS.CV
	local floor, ceil, max, min, abs = math.floor, math.ceil, math.max, math.min, math.abs
	local pal, w, seed = e.pal or "blood", e.r or 12, e.seed
	local P = M.RGB[pal] or M.RGB.blood
	local H = (e.h or 40) * math.sin(math.pi * min(1, k * 1.4))
	if H < 1 then return end
	M.glow(nil, ctx, e.x, e.y - H * 0.4, w + H * 0.5, pal, 2, 0.45 * (1 - k))
	local A = min(1, (1 - k) * 1.6) * 255
	local tick = floor(e.t * 14)
	local on = e.t * 14 - tick
	local W, T = w * 2 + 1, ceil(H) + 5
	local buf = buffer.create(W * T * 4)
	for x = -w, w do
		local edge = abs(x) / w
		local wild = M.hash(nil, x, tick, seed) * (1 - on) + M.hash(nil, x, tick + 1, seed) * on
		local tall = H * (1 - edge * edge * 0.7) * (0.55 + 0.45 * wild) + math.sin(x * 0.9 + e.t * 18) * 3
		local inner = 1 - edge
		for y = 0, min(T - 1, ceil(tall)) do
			local q = y / max(1, tall)
			if q <= 1 then
				local i = if q > 0.85 then 4 elseif q > 0.6 then 3 elseif inner > 0.6 and q < 0.4 then 0 elseif inner > 0.3 then 1 else 2
				local al = A * (if q > 0.6 then 1 - (q - 0.6) * 1.6 else 1)
				buffer.writeu32(buf, ((T - 1 - y) * W + x + w) * 4, floor(al / 8 + 0.5) * 8 // 1.004 * 16777216 + P[i] % 16777216)
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, T, buf), floor(e.x + 0.5) - w, floor(e.y + 0.5) - T + 1)
end

	-- ---------- dust ----------
	-- A wave of dust rolling out along the floor both ways from a blast or a shout: billows riding the front, swelling,
	-- rising a little and thinning away. (x, y): where it starts, on the floor. o: { r (how far it rolls), pal }
	M.drawDust = function(self, ctx, e, k)
		local P_
		do
			local _t1 = M.RGB[(if e.pal ~= nil then e.pal else "smoke")]
			P_ = (if _t1 ~= nil then _t1 else M.RGB.smoke)
		end
		local R_ = (if e.r ~= nil then e.r else 120)
		local seed = e.seed
		local W = M.size(nil, (R_ or 0/0) + 12)
		local b = M.buffer(nil, W)
		local c = (W or 0/0) / 2
		local u = b.u
		for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
			for i = 0, 8 do
				local lag = i / 9
				local q = math.max(0, (M.ease(nil, (k or 0/0) * 1.25 - lag * 0.35) or 0/0))
				if q <= 0 then
					continue
				end
				local bx = (side or 0/0) * (6 + ((R_ or 0/0) - 6) * q * (0.55 + 0.45 * (M.hash(nil, i, seed, side) or 0/0)))
				local r = (3 + 5 * q) * (0.7 + 0.5 * (M.hash(nil, i, seed, 3) or 0/0))
				local by = -r * 0.7 - q * 6 * (M.hash(nil, i, seed, 4) or 0/0)
				local A = math.floor(220 * (1 - (k or 0/0)) ^ 0.9 * (1 - lag * 0.4) + 0.5)
				for y = math.floor(by - r), math.ceil(by + r) do
					for x = math.floor(bx - r), math.ceil(bx + r) do
						local d = JS.hypot(x - bx, (y - by) * 1.3) / r
						if d > 1 or math.abs(x) >= c or math.abs(y) >= c then
							continue
						end
						local lit = -(x - bx) * 0.2 - (y - by) * 0.6
						local col = P_[math.max(0, math.min(4, math.floor(1.5 - lit / r * 2 + d * 1.5 + 0.5)))]
						local a = math.floor(A * (1 - d * d) + 0.5)
						local i2 = (c + y) * (W or 0/0) + c + x
						if a > JS.shr((u[i2] or 0/0), 24) then
							JS.set(u, i2, M.rgba(nil, col, a))
						end
					end
				end
			end
		end
		b.g:putImageData(b.img, 0, 0)
		ctx:drawImage(b.c, math.floor((e.x or 0/0) - c + 0.5), math.floor((e.y or 0/0) - c + 0.5))
	end

	-- The live ones: a list of { kind, x, y, t, dur, ...o }.
	M.VfxList = JS.class("VfxList")
	M.VfxList.ctor = function(self) self.list = JS.arr({length = 0}) end

	M.VfxList.prototype.add = function(self, kind, x, y, o)
		if o == nil then
			o = {}
		end
		if kind == "glitter" then
			-- (a scatter of stars: each its own, coming in over the time - round the point, or along a line)
			local n = (if o.n ~= nil then o.n else 8)
			local r = (if o.r ~= nil then o.r else 30)
			local seed = math.random() * 100
			local line = o.x1 ~= nil
			do
				for i = 0, (n or 0/0) - 1e-9 do
					local sx
					local sy
					if line then
						local s = M.hash(nil, i, seed)
						local side = ((M.hash(nil, i, seed, 1) or 0/0) - 0.5) * 2 * (r or 0/0)
						local dx = (o.x1 or 0/0) - (x or 0/0)
						local dy = (o.y1 or 0/0) - (y or 0/0)
						local L
						do
							local _t1 = JS.hypot(dx, dy)
							L = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
						end
						sx = ((x or 0/0) + dx * (s or 0/0) or 0/0) - dy / L * side
						sy = ((y or 0/0) + dy * (s or 0/0) or 0/0) + dx / L * side
					else
						local a = (M.hash(nil, i, seed) or 0/0) * 3.141592653589793 * 2
						local d = (r or 0/0) * math.sqrt((M.hash(nil, i, seed, 1) or 0/0))
						sx = (x or 0/0) + math.cos(a) * d
						sy = (y or 0/0) + math.sin(a) * d * ((if o.sq ~= nil then o.sq else 1) or 0/0)
					end
					self:add("star", sx, sy, {pal = o.pal, r = ((if o.size ~= nil then o.size else 5) or 0/0) * (0.5 + (M.hash(nil, i, seed, 2) or 0/0) or 0/0), dur = ((if o.life ~= nil then o.life else 0.35) or 0/0) * (0.7 + 0.6 * (M.hash(nil, i, seed, 3) or 0/0)), delay = ((if o.dur ~= nil then o.dur else 0.4) or 0/0) * (M.hash(nil, i, seed, 4) or 0/0) * (if line then 0.6 else 1), vy = (if o.rise ~= nil then o.rise else -12)})
				end
			end
			return
		end
		if not (M.DRAW[kind] and M.DRAW[kind] ~= 0 and M.DRAW[kind] ~= "") then
			return
		end
		self.list:push(JS.assign({}, {kind = kind, x = x, y = y, seed = math.random() * 100}, o, {t = -((if o.delay ~= nil then o.delay else 0) or 0/0), dur = (if o.dur ~= nil then o.dur else M.DUR[kind])}))
		if self.list.length > 1500 then
			self.list:splice(0, self.list.length - 1500)
		end
	end

	M.VfxList.prototype.update = function(self, dt)
		for _, e in JS.nextItem, self.list, -1 do
			e.t = JS.add(e.t, dt)
			if e.vy and e.vy ~= 0 and e.vy ~= "" and (e.t or 0/0) > 0 then
				e.y = (e.y or 0/0) + (e.vy or 0/0) * (dt or 0/0)
			end
			if e.vx and e.vx ~= 0 and e.vx ~= "" and (e.t or 0/0) > 0 then
				e.x = (e.x or 0/0) + (e.vx or 0/0) * (dt or 0/0)
			end
		end
		self.list = self.list:filter(function(_, e) return (e.t or 0/0) < (e.dur or 0/0) end)
	end

	M.VfxList.prototype.draw = function(self, ctx)
	local smooth = ctx.imageSmoothingEnabled
	ctx.imageSmoothingEnabled = false
	local flips = JS.flips
	for _, e in JS.of(self.list) do
		if e.t >= 0 then
			if flips then flips.vfx(ctx, e) else M.DRAW[e.kind](M.DRAW, ctx, e, e.t / e.dur) end
		end
	end
	ctx.imageSmoothingEnabled = smooth
end
end
local function run()
	-- Skill effects: crisp pixel shapes in a few colours (white-hot first, then the colour), lit up with a soft glow laid
	-- over them additively, moving every frame - and the big ones not drawn but simulated: an explosion is dozens of
	-- billows of fire that burst out, swell, rise and cool into smoke, with sparks streaking off and embers drifting
	-- down. Everything fades smoothly at the end - smoke thinning to nothing, the fire's rim cooling to smoke first.
	--
	-- The kinds (Fx.vfx(kind, x, y, o) sets one off - fx.js; the host passes them on to everyone's screen):
	--   blast  - fire and smoke: the flash, a fireball of billows bursting out and rising, sparks and embers, a pall of
	--            smoke left drifting up. o: { r, pal, dur, smoke (grey smoke rather than the palette's own dark) }
	--   ring   - a shockwave: going out thick and white, thinning, a glow round it, eaten away. o: { r, pal, dur, w, sq }
	--   star   - a four-point star flaring and shrinking, a glow round it. o: { r, pal, dur, delay }
	--   glitter- a scatter of little stars over a while: round (x, y), r out - or along a line to (o.x1, o.y1), r either
	--            side of it. o: { r, n, pal, dur, size, sq, x1, y1 }
	--   slash  - a crescent cut: a white leading edge, the colour behind it, sweeping round then thinning away.
	--            o: { r, a (its middle), sweep, dir (1 / -1), w, pal, dur, tilt (squash, 0..1) }
	--   bolt   - lightning from (x, y) to (o.x1, o.y1): a white core in a coloured sheath, branching, then curling off
	--            into fading wisps. o: { x1, y1, pal, dur, fork }
	--   spikes - a burst of sharp shards out from the middle (a crystal crack, an impact). o: { r, n, pal, dur, a, spread }
	--   roar   - waves of sound out from a mouth, fat ahead, thin behind. o: { r, dir (1 / -1), pal, n }
	--   lines  - speed lines bursting out from a point, the way it faces most. o: { r, dir (1 / -1 / 0), pal, n }
	--   aura   - power flaring up off a body, tongues of light. (x, y): the feet. o: { r (wide), h (tall), pal }
	--   dust   - a wave of dust rolling out along the floor both ways. (x, y): on the floor. o: { r (how far), pal }
	--
	-- pal: a name from PAL (light to dark) - fire, holy, void, volt, blood, mint, violet, shade, ice, steel, smoke.
	M.PAL = JS.ordered({
			fire = JS.arr({[0] = "#ffffff", "#fff3c4", "#ffd25a", "#ff9a3a", "#e8542c", "#a8241c", "#5a0e10", length = 7}),
			holy = JS.arr({[0] = "#ffffff", "#fff6d0", "#ffe08a", "#ffc23a", "#d88a1a", "#8a5410", "#3a2208", length = 7}),
			void = JS.arr({[0] = "#ffffff", "#ffd8ff", "#e08aff", "#b04aff", "#7a1ad8", "#3a0a6a", "#16042a", length = 7}),
			volt = JS.arr({[0] = "#ffffff", "#d8fbff", "#8ff0ff", "#3ac8ff", "#1a7ae8", "#0a3a8a", "#041a40", length = 7}),
			blood = JS.arr({[0] = "#ffffff", "#ffd0d8", "#ff6a7a", "#e8243a", "#a0101e", "#4a0610", "#200206", length = 7}),
			mint = JS.arr({[0] = "#ffffff", "#d8ffef", "#7affd0", "#2ae0a0", "#109a6a", "#064a34", "#02200e", length = 7}),
			violet = JS.arr({[0] = "#ffffff", "#efe0ff", "#d0a8ff", "#a06aff", "#6a3ad8", "#2e1a6a", "#120a2e", length = 7}),
			shade = JS.arr({[0] = "#ffd8ff", "#ff6a8a", "#ff3a5a", "#9a3aff", "#5a1a9a", "#2a0a4a", "#0a0412", length = 7}),
			ice = JS.arr({[0] = "#ffffff", "#e0f4ff", "#a8dcff", "#5aa8ff", "#2a62d8", "#14307a", "#081438", length = 7}),
			steel = JS.arr({[0] = "#ffffff", "#eef4ff", "#c4ccd8", "#8a94a4", "#5a6474", "#363c48", "#181c24", length = 7}),
			smoke = JS.arr({[0] = "#d8d4cc", "#a8a49c", "#7e7a74", "#5c5954", "#43403d", "#2e2c2a", "#1a1918", length = 7}),
		}, {"fire", "holy", "void", "volt", "blood", "mint", "violet", "shade", "ice", "steel", "smoke"})
	M.RGB = {}
	M.TRIPLE = {}
	for k, l in JS.entriesOf(M.PAL) do
		M.RGB[k] = l:map(function(_, h)
					return JS.bor(JS.bor(JS.bor(JS.shl(255, 24), JS.shl((G.parseInt(nil, JS.S.slice(h, 5, 7), 16) or 0/0), 16)), JS.shl((G.parseInt(nil, JS.S.slice(h, 3, 5), 16) or 0/0), 8)), (G.parseInt(nil, JS.S.slice(h, 1, 3), 16) or 0/0))
				end)
		M.TRIPLE[k] = l:map(function(_, h)
					return JS.str(G.parseInt(nil, JS.S.slice(h, 1, 3), 16)) .. ", " .. JS.str(G.parseInt(nil, JS.S.slice(h, 3, 5), 16)) .. ", " .. JS.str(G.parseInt(nil, JS.S.slice(h, 5, 7), 16))
				end)
	end
	M.hash = function(_, a, b, c)
			if c == nil then
				c = 0
			end
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	-- (the same, quicker, for a pixel at a time: whole numbers in)
	M.ph = function(_, x, y, s)
			local h = JS.int(JS.imul(JS.int((x or 0/0)), 374761393) + JS.imul(JS.int((y or 0/0)), 668265263) + JS.imul(JS.int((s or 0/0) * 1000), 1442695041))
			h = JS.imul(JS.bxor(h, JS.shr(h, 13)), 1274126177)
			return JS.shr(JS.bxor(h, JS.shr(h, 16)), 0) / 4294967296
		end
	M.clamp = function(_, v, a, b)
			if a == nil then
				a = 0
			end
			if b == nil then
				b = 1
			end
			return math.max((a or 0/0), math.min((b or 0/0), (v or 0/0)))
		end
	-- a palette colour (as a pixel word) at alpha A (0..255)
	M.rgba = function(_, col, A) return JS.shr(JS.bor(JS.band((col or 0/0), 16777215), JS.shl(JS.band((A or 0/0), 255), 24)), 0) end
	M.ease = function(_, k) return 1 - (1 - (M.clamp(nil, k) or 0/0)) ^ 3 end
	-- A scratch canvas W x W, its pixels as 32-bit words to write into.
	M.bufs = G.Map.new()
	-- (sizes rounded up, so the scratch canvases get used again)
	M.size = function(_, r) return math.ceil((r or 0/0) / 8) * 16 + 16 end
	-- Where something thrown out at v0 is after t, slowed by drag and pulled by g (both ways): the sum of it worked out.
	M.at = function(_, v0, g, drag, t)
			local e = 1 - math.exp(-(drag or 0/0) * (t or 0/0))
			return (v0 or 0/0) / (drag or 0/0) * e + (g or 0/0) / (drag or 0/0) * ((t or 0/0) - e / (drag or 0/0))
		end
	M.DRAW = JS.ordered({
			blast = M.drawBlast,
			ring = M.drawRing,
			star = M.drawStar,
			slash = M.drawSlash,
			bolt = M.drawBolt,
			spikes = M.drawSpikes,
			roar = M.drawRoar,
			lines = M.drawLines,
			aura = M.drawAura,
			dust = M.drawDust,
		}, {"blast", "ring", "star", "slash", "bolt", "spikes", "roar", "lines", "aura", "dust"})
	M.DUR = JS.ordered({
			blast = 1.3,
			ring = 0.45,
			star = 0.35,
			slash = 0.32,
			bolt = 0.4,
			spikes = 0.45,
			roar = 0.7,
			lines = 0.5,
			aura = 0.7,
			dust = 1,
		}, {"blast", "ring", "star", "slash", "bolt", "spikes", "roar", "lines", "aura", "dust"})
end
return hoist, run
end
