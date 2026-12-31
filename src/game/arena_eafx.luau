-- arena/eafx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/eafx.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- ---------- the sword ----------
	-- In the current transform: the main hand's grip at (0, 0), the blade along +x. Drawn as fine as the melee weapons
	-- are (two of its pixels to a world pixel). spin: how far round the cylinders have turned (each its own way); heat
	-- 0..1: the red in its lines.
	M.drawEaSword = function(self, ctx, spin, heat)
		ctx:save()
		ctx:scale(0.5, 0.5)
		local r = function(_, X, Y, w, h, c)
				ctx.fillStyle = c
				ctx:fillRect(X, Y, w, h)
			end
		-- the hilt: a gold pommel; the grip bound in dark red with gold diamonds across it (both hands on it, a katana's
		-- length); a gold guard, narrow, with a red stone; a gold collar
		r(nil, -15, -3, 3, 6, M.C.goldLo)
		r(nil, -15, -3, 3, 1, M.C.goldHi)
		r(nil, -14, -2, 1, 4, M.C.gold)
		for x = -12, 3 do
			for y = -2, 2 do
				r(nil, x, y, 1, 1, (if math.fmod(x + y + 40, 4) < 2 then "#4a1018" else (if math.fmod(x - y + 40, 4) < 2 then M.C.gold else "#2a080c")))
			end
		end
		r(nil, 4, -7, 2, 15, M.C.goldLo)
		r(nil, 4, -7, 2, 1, M.C.goldHi)
		r(nil, 4, -6, 1, 13, M.C.gold)
		r(nil, 4, -1, 2, 3, (if (heat or 0/0) > 0.2 then "#ff4a4a" else "#b0202a"))
		r(nil, 6, -3, 3, 7, M.C.gold)
		r(nil, 6, -3, 3, 1, M.C.goldHi)
		-- the three cylinders, each a little narrower than the one before: [from, length, rows above the middle, below]
		local segs = JS.arr({[0] = JS.arr({[0] = 9, 18, 5, 5, length = 4}), JS.arr({[0] = 27, 16, 4, 5, length = 4}), (JS.arr({[0] = 43, 15, 4, 4, length = 4})), length = 3})
		local lc = (if (heat or 0/0) > 0.66 then "#ff7a5a" else (if (heat or 0/0) > 0.25 then "#ff2a3a" else "#9a1424"))
		segs:forEach(function(_, _p1, i)
				local sx, len, up, dn = _p1[0], _p1[1], _p1[2], _p1[3]
				local top = -(up or 0/0)
				local h = (up or 0/0) + (dn or 0/0)
				r(nil, sx, top, len, h, "#26242e")
				r(nil, sx, top, len, 1, "#8a8696")
				r(nil, sx, top + 1, len, 1, "#3e3c48")
				r(nil, sx, (top + (h or 0/0) or 0/0) - 1, len, 1, "#0c0a10")
				r(nil, sx, (top + (h or 0/0) or 0/0) - 2, len, 1, "#17151c")
				if (heat or 0/0) > 0.4 then
					r(nil, sx, 0, len, 1, (if (heat or 0/0) > 0.8 then "#ff9a7a" else "#a81828"))
				end
				-- the red lines round it: they run round as it turns (this one this way, the next the other)
				local dir = (if JS.truthy(math.fmod((i or 0/0), 2)) then -1 else 1)
				local at = math.fmod((math.fmod((spin or 0/0) * dir * (3 + (i or 0/0) or 0/0), (len or 0/0)) + (len or 0/0) or 0/0), (len or 0/0))
				for _, k in JS.nextItem, JS.arr({[0] = 0, (len or 0/0) / 3, (len or 0/0) * 2 / 3, length = 3}), -1 do
					local lx = (sx or 0/0) + math.floor(math.fmod((at + (k or 0/0) or 0/0), (len or 0/0)))
					r(nil, lx, top, 1, h, lc)
					if (heat or 0/0) > 0.5 then
						r(nil, lx, top - 1, 1, 1, "#ff2a3a")
						r(nil, lx, top + (h or 0/0), 1, 1, "#ff2a3a")
					end
				end
				r(nil, sx, top, 1, h, M.C.goldLo)
			end)
		-- the point: tapering to nothing
		for i = 0, 7 do
			local hh = 4 - math.floor(i / 2)
			r(nil, 58 + i, -hh + 1, 1, hh * 2 - 1, (if i > 5 and (heat or 0/0) > 0.5 then "#ff7a5a" else (if JS.truthy(math.fmod(i, 2)) then "#3e3c48" else "#26242e")))
		end
		ctx:restore()
	end

	-- ---------- coming out of the gold ----------
	-- The ripple it's drawn from, at (x, y), k 0..1 through it: rings of gold going out, shimmering, then gone.
	M.drawEaRipple = function(self, ctx, x, y, k, t)
		M.lit(nil, ctx, function(_)
				for i = 0, 3 do
					local q = (k or 0/0) * 1.4 - i * 0.18
					if q <= 0 or q >= 1 then
						continue
					end
					local rx = 5 + q * 20
					local ry = 2 + q * 6
					ctx.globalAlpha = 1 - q
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.C.goldHi else M.C.gold)
					M_arena_pixfx.pixArc(nil, ctx, x, y, rx, ry, 0, (t or 0/0) * 3 + i, (t or 0/0) * 3 + i + 5.340707511102648)
				end
				ctx.globalAlpha = 1
				-- glints flicking off it
				for i = 0, 7 do
					local on = (M.there(nil, 0.5 * (1 - (k or 0/0)) + 0.3 - (M.flow(nil, i, (t or 0/0) * 9) or 0/0)) or 0/0) * math.min(1, (1 - (k or 0/0)) * 4)
					if on <= 0 then
						continue
					end
					ctx.globalAlpha = on
					local a = (M.hash(nil, i, 3) or 0/0) * 3.141592653589793 * 2
					local d = 3 + (M.hash(nil, i, 5) or 0/0) * 14 * (k or 0/0)
					ctx.fillStyle = (if (M.hash(nil, i, 7) or 0/0) > 0.5 then M.C.goldHi else "#ffffff")
					ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * d or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin(a) * d * 0.4 or 0/0) + 0.5), 1, 1)
				end
			end)
		M_arena_pixfx.glowAt(nil, ctx, x, y, 14 + 10 * (1 - (k or 0/0)), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 210, 110, " .. JS.str(0.4 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 210, 110, 0)", length = 2})), length = 2}))
	end

	-- ---------- the charge ----------
	-- The sword held up, its point at (tx, ty), the grip at (gx, gy); k 0..1 through the charge. Round the blade, rings of
	-- wind (red, turning, more of them and faster as it goes); sparks drawn in round it to the point; the air above torn
	-- upward in streaks; at the point, red light growing; dust pulled in along the ground to the feet at (fx, fy).
	M.drawEaCharge = function(self, ctx, tx, ty, gx, gy, fx, fy, k, t, seed)
		local e = (k or 0/0) * (k or 0/0)
		M.lit(nil, ctx, function(_)
				-- the rings of wind, up the blade and over it
				local n = 4 + math.floor((k or 0/0) * 6)
				for i = 0, n - 1e-9 do
					local h = math.fmod(i / n + (t or 0/0) * (0.6 + (k or 0/0) * 1.4), 1)
					local y = ((gy or 0/0) + ((ty or 0/0) - (gy or 0/0)) * 1.3 * h or 0/0) - 6 * h
					local w = 6 + 16 * math.sin(h * 3.141592653589793) * (0.5 + (k or 0/0) or 0/0)
					local spin = (t or 0/0) * (8 + (k or 0/0) * 18) * (if JS.truthy(math.fmod(i, 2)) then -1 else 1) + i
					ctx.globalAlpha = math.sin(h * 3.141592653589793) * (0.5 + 0.5 * (k or 0/0))
					ctx.fillStyle = (if math.fmod(i, 3) == 0 then M.C.hot else M.C.red)
					M_arena_pixfx.pixArc(nil, ctx, (gx or 0/0) + ((tx or 0/0) - (gx or 0/0)) * h, y, w, w * 0.32, 0, spin, spin + 3.141592653589793 * (0.8 + (k or 0/0) * 0.7))
					ctx.fillStyle = M.C.dark
					M_arena_pixfx.pixArc(nil, ctx, (gx or 0/0) + ((tx or 0/0) - (gx or 0/0)) * h, y + 1, w + 2, w * 0.36, 0, spin + 3.141592653589793, spin + 4.71238898038469)
				end
				ctx.globalAlpha = 1
				-- sparks drawn in round it, into the point
				local sparks = 10 + math.floor((k or 0/0) * 26)
				for i = 0, sparks - 1e-9 do
					local life = 0.55
					local ph = math.fmod(((t or 0/0) + (M.hash(nil, i, seed) or 0/0) * life or 0/0), life) / life
					local a0 = (M.hash(nil, i, seed, 1) or 0/0) * 3.141592653589793 * 2 + (t or 0/0) * 4
					local r = (1 - ph) * (26 + 22 * (M.hash(nil, i, 2) or 0/0)) * (0.6 + (k or 0/0) * 0.6)
					local a = a0 + ph * 3.2
					local px = (tx or 0/0) + math.cos(a) * r
					local py = ((ty or 0/0) + math.sin(a) * r * 0.7 or 0/0) + (1 - ph) * 6
					ctx.fillStyle = (if ph > 0.8 then M.C.core else (if (M.hash(nil, i, 4) or 0/0) > 0.5 then M.C.hot else M.C.red))
					ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor((py or 0/0) + 0.5), 1, 1)
					if (k or 0/0) > 0.5 and ph > 0.3 then
						ctx:fillRect(math.floor((px or 0/0) - math.cos(a + 1.57) * 1.5 + 0.5), math.floor((py or 0/0) - math.sin(a + 1.57) + 0.5), 1, 1)
					end
				end
				-- the air over the point torn upward: a pillar of red wind going up into the sky, wider and higher as it builds
				local streaks = 10 + math.floor((k or 0/0) * 50)
				local pw = 2 + 7 * (k or 0/0)
				local top = 60 + 160 * (k or 0/0)
				for i = 0, streaks - 1e-9 do
					local sp = 1.2 + (M.hash(nil, i, 9) or 0/0) * 1.6
					local ph = math.fmod(((t or 0/0) * sp + (M.hash(nil, i, seed, 8) or 0/0) or 0/0), 1)
					local off = ((M.hash(nil, i, 6) or 0/0) - 0.5) * 2
					local sx = ((tx or 0/0) + off * pw * (1 + ph * 0.8) or 0/0) + math.sin((t or 0/0) * 9 + i + ph * 6) * 1.5
					local sy = (ty or 0/0) - 4 - ph * top
					local len = 3 + math.floor((M.hash(nil, i, 10) or 0/0) * 10 * (0.4 + (k or 0/0) or 0/0))
					ctx.globalAlpha = (1 - ph) * (0.45 + 0.55 * (k or 0/0))
					ctx.fillStyle = (if math.abs(off) < 0.3 and (k or 0/0) > 0.5 then M.C.pale else (if JS.truthy(math.fmod(i, 3)) then M.C.red else M.C.hot))
					ctx:fillRect(math.floor((sx or 0/0) + 0.5), math.floor(sy + 0.5), 1, len)
				end
				ctx.globalAlpha = 1
				-- red rising off the body, and a ring of wind round the feet
				for i = 0, 6 + (k or 0/0) * 14 - 1e-9 do
					local ph = math.fmod(((t or 0/0) * (1.4 + (M.hash(nil, i, 14) or 0/0) or 0/0) + (M.hash(nil, i, seed, 15) or 0/0) or 0/0), 1)
					local sx = (fx or 0/0) + ((M.hash(nil, i, 16) or 0/0) - 0.5) * 16
					local sy = (fy or 0/0) - 2 - ph * (30 + 14 * (k or 0/0))
					ctx.globalAlpha = (1 - ph) * (0.3 + 0.6 * (k or 0/0))
					ctx.fillStyle = (if (M.hash(nil, i, 17) or 0/0) > 0.5 then M.C.red else M.C.dark)
					ctx:fillRect(math.floor(((sx or 0/0) + math.sin((t or 0/0) * 7 + i) * 2 or 0/0) + 0.5), math.floor(sy + 0.5), 1, 2)
				end
				ctx.globalAlpha = 0.35 + 0.5 * (k or 0/0)
				ctx.fillStyle = M.C.red
				M_arena_pixfx.pixArc(nil, ctx, fx, (fy or 0/0) - 1, 10 + 14 * (k or 0/0), 2 + 2 * (k or 0/0), 0, (t or 0/0) * 9, (t or 0/0) * 9 + 3.7699111843077517)
				ctx.fillStyle = M.C.hot
				M_arena_pixfx.pixArc(nil, ctx, fx, (fy or 0/0) - 1, 7 + 10 * (k or 0/0), 1.5 + 1.5 * (k or 0/0), 0, -(t or 0/0) * 12, -(t or 0/0) * 12 + 3.141592653589793)
				ctx.globalAlpha = 1
				-- the dust and the wind along the ground, pulled in to the feet
				for i = 0, 6 + (k or 0/0) * 10 - 1e-9 do
					local ph = math.fmod(((t or 0/0) * 1.6 + (M.hash(nil, i, seed, 2) or 0/0) or 0/0), 1)
					local side = (if JS.truthy(math.fmod(i, 2)) then 1 else -1)
					local d = (1 - ph) * (30 + 30 * (M.hash(nil, i, 11) or 0/0))
					ctx.globalAlpha = ph * (0.4 + 0.5 * (k or 0/0))
					ctx.fillStyle = (if (M.hash(nil, i, 12) or 0/0) > 0.6 then M.C.red else "#8a5a4a")
					ctx:fillRect(math.floor(((fx or 0/0) + side * d or 0/0) + 0.5), math.floor((fy or 0/0) - 1 - (M.hash(nil, i, 13) or 0/0) * 3 * ph + 0.5), math.max(1, math.floor(3 * (1 - ph) + 0.5)), 1)
				end
				ctx.globalAlpha = 1
				-- crackles of red at the point, once it's well along
				if (k or 0/0) > 0.45 then
					for j = 0, 1 do
						if (M.hash(nil, j, math.floor((t or 0/0) * 18), seed) or 0/0) > (k or 0/0) * 0.8 then
							continue
						end
						local x = tx
						local y = ty
						local a = (M.hash(nil, j, math.floor((t or 0/0) * 18), 3) or 0/0) * 3.141592653589793 * 2
						ctx.fillStyle = (if j and j ~= 0 and j == j then M.C.pale else M.C.hot)
						for s = 0, 6 + (k or 0/0) * 6 - 1e-9 do
							a = a + ((M.hash(nil, j, s, math.floor((t or 0/0) * 18)) or 0/0) - 0.5) * 1.6
							x = (x or 0/0) + math.cos(a) * 1.6
							y = (y or 0/0) + math.sin(a) * 1.6
							ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5), 1, 1)
						end
					end
				end
			end)
		-- the light at the point, swelling, and a pulse to it near the end
		local pulse = (if (k or 0/0) > 0.7 then 0.5 + 0.5 * math.sin((t or 0/0) * 40) else 0)
		M_arena_pixfx.glowAt(nil, ctx, tx, ty, 12 + 44 * e + pulse * 8, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 120, 90, " .. JS.str(0.25 + 0.5 * e) .. ")", length = 2}), JS.arr({[0] = 0.4, "rgba(220, 20, 40, " .. JS.str(0.25 * e + 0.1) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(160, 0, 20, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				local R_ = math.floor(1 + (k or 0/0) * 3 + pulse + 0.5)
				ctx.fillStyle = M.C.red
				ctx:fillRect(math.floor((tx or 0/0) + 0.5) - R_, math.floor((ty or 0/0) + 0.5) - 1, R_ * 2 + 1, 3)
				ctx:fillRect(math.floor((tx or 0/0) + 0.5) - 1, math.floor((ty or 0/0) + 0.5) - R_, 3, R_ * 2 + 1)
				ctx.fillStyle = M.C.core
				ctx:fillRect(math.floor((tx or 0/0) + 0.5) - 1, math.floor((ty or 0/0) + 0.5) - 1, 2, 2)
			end)
	end

	M.drawEaBeam = function(self, ctx, ox, oy, a, len, wk, t, seed)
		if (wk or 0/0) <= 0.02 then
			return
		end
		local W = 17 * (wk or 0/0)
		local R_ = W * 1.9
		local VR = 15 * math.min(1, (wk or 0/0) * 1.4)
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local ex = (ox or 0/0) + ux * (len or 0/0)
		local ey = (oy or 0/0) + uy * (len or 0/0)
		-- the part of the world on screen (the beam runs on well off it)
		local inv = ctx:getTransform():inverse()
		local cw = ctx.canvas.width
		local ch = ctx.canvas.height
		local c0 = inv:transformPoint({x = 0, y = 0})
		local c1 = inv:transformPoint({x = cw, y = ch})
		local x0 = math.max(math.floor(math.min((ox or 0/0), (ex or 0/0)) - R_ - VR), math.floor(math.min((c0.x or 0/0), (c1.x or 0/0))))
		local x1 = math.min(math.ceil(math.max((ox or 0/0), (ex or 0/0)) + R_ + VR), math.ceil(math.max((c0.x or 0/0), (c1.x or 0/0))))
		local y0 = math.max(math.floor(math.min((oy or 0/0), (ey or 0/0)) - R_ - VR), math.floor(math.min((c0.y or 0/0), (c1.y or 0/0))))
		local y1 = math.min(math.ceil(math.max((oy or 0/0), (ey or 0/0)) + R_ + VR), math.ceil(math.max((c0.y or 0/0), (c1.y or 0/0))))
		local bw = x1 - x0
		local bh = y1 - y0
		if bw <= 0 or bh <= 0 then
			return
		end
		if not (M.scratch and M.scratch ~= 0 and M.scratch ~= "") or (M.scratch.width or 0/0) < bw or (M.scratch.height or 0/0) < bh then
			M.scratch = G.document:createElement("canvas")
			M.scratch.width = math.max(bw, (M.scratch and M.scratch.width) or 0)
			M.scratch.height = math.max(bh, (M.scratch and M.scratch.height) or 0)
			M.scratchG = M.scratch:getContext("2d")
		end
		if not (M.buf and M.buf ~= 0 and M.buf ~= "") or M.buf.width ~= bw or M.buf.height ~= bh then
			M.buf = M.scratchG:createImageData(bw, bh)
		end
		local d = M.buf.data
		d:fill(0)
		local put = function(_, i, c)
				JS.set(d, i, c[0])
				do
					local _t1 = (i or 0/0) + 1
					JS.set(d, _t1, c[1])
				end
				do
					local _t1 = (i or 0/0) + 2
					JS.set(d, _t1, c[2])
				end
				do
					local _t1 = (i or 0/0) + 3
					JS.set(d, _t1, 255)
				end
			end
		local flow = (t or 0/0) * 760
		local helix = (t or 0/0) * 30 + (seed or 0/0)
		local wave = (t or 0/0) * 26 + (seed or 0/0)
		for j = 0, bh - 1e-9 do
			local py = y0 + j + 0.5
			local ry = py - (oy or 0/0)
			-- (the run of this row near the beam's line: |perpendicular| within R - and near the whirl at the sword)
			local ia = 0
			local ib = bw
			if math.abs(uy) > 0.001 then
				local xa = (ox or 0/0) + (ux * ry - R_) / uy
				local xb = (ox or 0/0) + (ux * ry + R_) / uy
				ia = math.max(0, math.floor(math.min((xa or 0/0), (xb or 0/0)) - x0) - 1)
				ib = math.min(bw, math.ceil(math.max((xa or 0/0), (xb or 0/0)) - x0) + 1)
			elseif math.abs(ry) > R_ and math.abs(ry) > VR then
				continue
			end
			if math.abs(ry) < VR then
				ia = math.min(ia, math.max(0, math.floor((ox or 0/0) - VR - x0)))
				ib = math.max(ib, math.min(bw, math.ceil(((ox or 0/0) + VR or 0/0) - x0)))
			end
			for i = ia, ib - 1e-9 do
				local px = x0 + i + 0.5
				local rx = px - (ox or 0/0)
				local s = rx * ux + ry * uy
				local q = -rx * uy + ry * ux
				local o = (j * bw + i) * 4
				local by = M.BAYER[JS.band(y0 + j, 3) * 4 + JS.band(x0 + i, 3)]
				-- the whirl at the sword's point: arms of red and black turning
				local rr = JS.hypot(rx, ry)
				if rr < VR then
					local arm = math.fmod(math.fmod(math.atan2(ry, rx) * 3 - rr * 0.45 + (t or 0/0) * 16, 6.283185307179586) + 6.283185307179586, 6.283185307179586)
					local k = rr / VR
					if k < 0.22 then
						put(nil, o, M.RGB.core)
						continue
					end
					if arm < 1.3 then
						put(nil, o, (if k < 0.5 then M.RGB.hot else (if k < 0.8 then M.RGB.red else M.RGB.dark)))
						continue
					end
					if arm < 2.1 and (by or 0/0) > k then
						put(nil, o, (if k < 0.6 then M.RGB.deep else M.RGB.ink))
						continue
					end
				end
				if s < (-1) or s > (len or 0/0) then
					continue
				end
				-- how wide here: narrower right at the sword, a round head, a ripple running along it
				local hw = W * math.min(1, 0.5 + s / 36) * (1 + 0.13 * math.sin(s * 0.06 - (wave or 0/0)))
				if s > (len or 0/0) - W then
					hw = hw * math.sqrt(math.max(0, 1 - ((s - ((len or 0/0) - W)) / W) ^ 2))
				end
				local ad = math.abs(q) / math.max(0.5, hw)
				if ad <= 1 then
					if ad > 0.82 and (by or 0/0) < (ad - 0.82) / 0.18 then
						continue
					end
					-- the two strands twisting round it - the one in front light, the one behind dark
					local ph = s * 0.11 - (helix or 0/0)
					local strand = nil
					for k = 0, 1 do
						local off = math.sin(ph + k * 3.141592653589793) * hw * 0.62
						if math.abs(q - off) < 1.2 then
							local front = math.cos(ph + k * 3.141592653589793) > 0
							if front then
								strand = M.RGB.pale
								break
							end
							strand = M.RGB.ink
						end
					end
					if strand and ad > 0.2 then
						put(nil, o, strand)
						continue
					end
					-- the bands, out from the white heart; streaks running down it
					local n = M.hash(nil, math.floor((s - flow) / 5), math.floor(q / 2) + 50)
					local band = (if ad < 0.16 then 0 else (if ad < 0.38 then 1 else (if ad < 0.66 then 2 else 3)))
					if band >= 2 and (n or 0/0) < 0.18 then
						band = band + 1
					elseif band >= 1 and (n or 0/0) > 0.92 then
						band = band - 1
					end
					put(nil, o, (JS.arr({[0] = M.RGB.core, M.RGB.hot, M.RGB.red, M.RGB.dark, M.RGB.deep, length = 5}))[band])
				elseif ad < 1.9 then
					-- the wind still turning outside it: thin spirals going down its length
					local v = math.fmod(math.fmod(s * 0.07 - (t or 0/0) * 20 + (if q > 0 then 0 else 3.141592653589793) + ad * 2.4, 6.283185307179586) + 6.283185307179586, 6.283185307179586)
					if v < 0.32 and (by or 0/0) < 1.2 - ad * 0.5 then
						put(nil, o, (if ad < 1.35 then M.RGB.red else M.RGB.wind))
					elseif v > 3 and v < 3.18 and (by or 0/0) < 0.4 then
						put(nil, o, M.RGB.deep)
					end
				end
			end
		end
		M.scratchG:putImageData(M.buf, 0, 0)
		local smooth = ctx.imageSmoothingEnabled
		ctx.imageSmoothingEnabled = false
		ctx:drawImage(M.scratch, 0, 0, bw, bh, x0, y0, bw, bh)
		ctx.imageSmoothingEnabled = smooth
		-- a red light thrown round it, soft (the lights do the rest)
		for s = 0, (len or 0/0) - 1e-9, 90 do
			M_arena_pixfx.glowAt(nil, ctx, (ox or 0/0) + ux * s, (oy or 0/0) + uy * s, 40 * (wk or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 40, 40, " .. JS.str(0.22 * (wk or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 0, 0, 0)", length = 2})), length = 2}))
		end
	end

	-- The moment it goes: a flash at the point, a ring of red thrown out, k 0..1 through it.
	M.drawEaBlast = function(self, ctx, x, y, k, t)
		M_arena_pixfx.glowAt(nil, ctx, x, y, 30 + 60 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 230, 210, " .. JS.str(0.7 * (1 - (k or 0/0))) .. ")", length = 2}), JS.arr({[0] = 0.3, "rgba(255, 40, 40, " .. JS.str(0.45 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(160, 0, 0, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 1 - (k or 0/0)
				ctx.fillStyle = M.C.hot
				M_arena_pixfx.pixArc(nil, ctx, x, y, 8 + 46 * (k or 0/0), 8 + 46 * (k or 0/0), 0, 0, 6.283185307179586)
				ctx.fillStyle = M.C.red
				M_arena_pixfx.pixArc(nil, ctx, x, y, 5 + 30 * (k or 0/0), 3 + 12 * (k or 0/0), 0, (t or 0/0) * 6, (t or 0/0) * 6 + 6.283185307179586)
				ctx.globalAlpha = 1
			end)
	end

	-- a number 0..1 for each a and c, wandering as q goes on (a new one at every whole q, smoothly from one to the next)
	M.flow = function(self, a, q, c)
		if c == nil then
			c = 0
		end
		local n = math.floor((q or 0/0))
		local f = (q or 0/0) - n
		return (M.hash(nil, a, n, c) or 0/0) * (1 - f) + (M.hash(nil, a, n + 1, c) or 0/0) * f
	end

	-- how much of something's there, for how far over (0) it is
	M.there = function(self, v) return math.max(0, math.min(1, (v or 0/0) * 4)) end
end
local function run()
	M.hash = function(_, a, b, c)
			if c == nil then
				c = 0
			end
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	M.BAYER = (JS.arr({[0] = 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5, length = 16})):map(function(_, v) return ((v or 0/0) + 0.5 or 0/0) / 16 end)
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
	M.C = JS.ordered({
			ink = "#120006",
			deep = "#3a0010",
			dark = "#7a0616",
			red = "#e0182a",
			hot = "#ff5a3a",
			pale = "#ffb08a",
			core = "#fff2e6",
			wind = "#b0101e",
			gold = "#d8a42a",
			goldHi = "#ffe08a",
			goldLo = "#7a5410",
		}, {"ink", "deep", "dark", "red", "hot", "pale", "core", "wind", "gold", "goldHi", "goldLo"})
	M.EA_LEN = 33
	M.EA_SUPPORT = -4.5
	-- ---------- the beam ----------
	-- From (ox, oy) along a, len long; wk 0..1 how wide it is (it comes up at once, and goes thin at the end). Worked out a
	-- pixel at a time over the part of it on screen, on a canvas of its own a world pixel to a pixel, and put down over it.
	M.BEAM_W = 17
	M.VORTEX_R = 15
	M.RGB = G.Object:fromEntries(G.Object:entries(M.C):map(function(_, _p1)
			local k, h = _p1[0], _p1[1]
			return JS.arr({[0] = k, (JS.arr({[0] = G.parseInt(nil, JS.S.slice(h, 1, 3), 16), G.parseInt(nil, JS.S.slice(h, 3, 5), 16), (G.parseInt(nil, JS.S.slice(h, 5, 7), 16)), length = 3})), length = 2})
		end))
	M.scratch = nil
	M.scratchG = nil
	M.buf = nil
end
return hoist, run
end
