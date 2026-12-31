-- arena/holyfx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/holyfx.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- ---------- the sword ----------
	-- In the current transform: the main hand's grip at (0, 0), the blade along +x, as fine as the melee weapons (two of
	-- its pixels to a world pixel). light 0..1: how much of the gathered light is in the blade.
	M.drawExSword = function(self, ctx, light, t)
		ctx:save()
		ctx:scale(0.5, 0.5)
		local r = function(_, X, Y, w, h, c)
				ctx.fillStyle = c
				ctx:fillRect(X, Y, w, h)
			end
		-- the pommel: gold, a blue stone in it
		r(nil, -16, -3, 4, 6, M.C.amber)
		r(nil, -16, -3, 4, 1, M.C.goldHi)
		r(nil, -15, -2, 2, 4, M.C.gold)
		r(nil, -15, -1, 2, 2, M.C.blueHi)
		-- the grip: blue, bound in gold wire on the slant
		for x = -12, 3 do
			for y = -2, 2 do
				r(nil, x, y, 1, 1, (if math.fmod(x - y + 40, 4) == 0 then M.C.goldHi else (if y == -2 then "#3a5ad0" else (if y == 2 then M.C.blueLo else M.C.blue))))
			end
		end
		-- the guard: wide, gold, the ends swept forward, blue at the heart
		r(nil, 4, -9, 3, 19, M.C.amber)
		r(nil, 4, -9, 2, 18, M.C.gold)
		r(nil, 4, -9, 1, 1, M.C.goldHi)
		r(nil, 6, -10, 2, 2, M.C.goldHi)
		r(nil, 6, 9, 2, 2, M.C.gold)
		r(nil, 4, -2, 3, 5, M.C.blue)
		r(nil, 5, -1, 1, 2, M.C.blueHi)
		-- the blade: bright steel, the top catching the light, the gold line down the middle, tapering to a point
		local L = 58
		local x0 = 7
		for i = 0, L - 1e-9 do
			local x = x0 + i
			local k = math.max(0, i - (L - 12)) / 12
			local hh = math.max(1, math.floor(3.4 * (1 - k * k) + 0.5))
			for y = -hh, hh do
				local c = (if y == -hh then M.C.steelHi else (if y == hh then M.C.steelLo else (if y < 0 then M.C.steel else "#a8b2c0")))
				if (y == 0 or y == -1) and i > 1 and i < L - 14 then
					c = (if math.fmod(i, 6) == 0 then M.C.goldHi else M.C.gold)
				end
				-- the light gathered: running up the blade from the guard, the steel going pale gold, then white
				if (light or 0/0) > 0 then
					local lv = (light or 0/0) * 1.3 - i / L * 0.5 + 0.12 * math.sin((t or 0/0) * 18 - i * 0.4)
					if lv > 0.85 then
						c = (if y == 0 or y == -1 then M.C.core else M.C.pale)
					elseif lv > 0.5 then
						c = (if c == M.C.steelLo then M.C.gold else (if c == M.C.gold then M.C.pale else M.C.goldHi))
					elseif lv > 0.25 and c ~= M.C.gold then
						c = (if c == M.C.steelLo then M.C.steel else M.C.steelHi)
					end
				end
				r(nil, x, y, 1, 1, c)
			end
		end
		ctx:restore()
		-- lit: a gold edge of light round the blade, flickering
		if (light or 0/0) > 0.3 then
			M.lit(nil, ctx, function(_)
					ctx:save()
					ctx:scale(0.5, 0.5)
					ctx.globalAlpha = math.min(1, ((light or 0/0) - 0.3) / 0.5) * (0.6 + 0.4 * math.sin((t or 0/0) * 30))
					ctx.fillStyle = M.C.goldHi
					local all = ctx.globalAlpha
					for i = 0, L - 1e-9 do
						local on = M.there(nil, 0.62 - (M.flow(nil, i, (t or 0/0) * 14) or 0/0))
						if (on or 0/0) <= 0 then
							continue
						end
						ctx.globalAlpha = (all or 0/0) * (on or 0/0)
						local k = math.max(0, i - (L - 12)) / 12
						local hh = math.max(1, math.floor(3.4 * (1 - k * k) + 0.5))
						r(nil, x0 + i, -hh - 1 - (if (M.hash(nil, i, 3) or 0/0) > 0.7 then 1 else 0), 1, 1, M.C.goldHi)
						r(nil, x0 + i, hh + 1, 1, 1, M.C.gold)
					end
					ctx:restore()
				end)
		end
	end

	-- ---------- unveiled ----------
	-- The wind wrapped round the sword (the blade along a from (gx, gy)) coming apart: ribbons of white and pale blue round
	-- it, turning, thrown off wider and fainter as k goes 0..1.
	M.drawExVeil = function(self, ctx, gx, gy, a, k, t, seed)
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		M.lit(nil, ctx, function(_)
				for i = 0, 6 do
					local s = 4 + i / 6 * 32
					local px = (gx or 0/0) + ux * s
					local py = (gy or 0/0) + uy * s
					local spin = (t or 0/0) * 14 * (if JS.truthy(math.fmod(i, 2)) then -1 else 1) + i * 1.3 + (seed or 0/0)
					local w = 4 + (k or 0/0) * (10 + (M.hash(nil, i, seed) or 0/0) * 14)
					ctx.globalAlpha = math.max(0, 1 - (k or 0/0) * 1.1) * 0.9
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.C.sky else M.C.core)
					M_arena_pixfx.pixArc(nil, ctx, px, py, w, w * 0.35, (a or 0/0) + 1.5707963267948966, spin, (spin or 0/0) + 3.141592653589793 * (1.4 - (k or 0/0) * 0.6))
				end
				-- flecks of wind blown off it
				for i = 0, 17 do
					local ph = math.min(1, (k or 0/0) * 1.2 + (M.hash(nil, i, 2) or 0/0) * 0.2)
					local s = (M.hash(nil, i, seed, 3) or 0/0) * 34
					local side = (if (M.hash(nil, i, 4) or 0/0) > 0.5 then 1 else -1)
					local d = 3 + ph * (18 + 20 * (M.hash(nil, i, 5) or 0/0))
					ctx.globalAlpha = 1 - ph
					ctx.fillStyle = (if (M.hash(nil, i, 6) or 0/0) > 0.5 then M.C.sky else M.C.core)
					ctx:fillRect(math.floor(((gx or 0/0) + ux * s or 0/0) - uy * d * side + 0.5), math.floor((((gy or 0/0) + uy * s or 0/0) + ux * d * side or 0/0) + 0.5), (if (M.hash(nil, i, 7) or 0/0) > 0.6 then 2 else 1), 1)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- ---------- the charge ----------
	-- The sword held up, its point at (tx, ty), the grip at (gx, gy), the feet at (fx, fy); k 0..1 through the charge.
	M.drawExCharge = function(self, ctx, tx, ty, gx, gy, fx, fy, k, t, seed)
		local e = (k or 0/0) * (k or 0/0)
		-- the column of light let down from the sky onto the blade
		M.lit(nil, ctx, function(_)
				local cw = 2 + math.floor(9 * (k or 0/0) + 0.5)
				local top = (ty or 0/0) - 260
				for x = -cw, cw do
					local edge = math.abs(x) / (cw + 1)
					local a = (0.08 + 0.26 * (k or 0/0)) * (1 - edge * edge) * (0.75 + 0.25 * math.sin((t or 0/0) * 9 + x * 1.7))
					ctx.globalAlpha = a
					ctx.fillStyle = (if math.abs(x) < cw * 0.35 then M.C.pale else M.C.goldHi)
					ctx:fillRect(math.floor((tx or 0/0) + 0.5) + x, math.floor(top + 0.5), 1, math.floor((ty or 0/0) - top + 0.5))
				end
				-- motes coming down it
				for i = 0, 6 + (k or 0/0) * 16 - 1e-9 do
					local ph = math.fmod(((t or 0/0) * (1.2 + (M.hash(nil, i, 1) or 0/0) or 0/0) + (M.hash(nil, i, seed, 2) or 0/0) or 0/0), 1)
					ctx.globalAlpha = 0.5 + 0.5 * (k or 0/0)
					ctx.fillStyle = (if (M.hash(nil, i, 3) or 0/0) > 0.5 then M.C.core else M.C.pale)
					ctx:fillRect(math.floor(((tx or 0/0) + ((M.hash(nil, i, 4) or 0/0) - 0.5) * cw * 2 or 0/0) + 0.5), math.floor(top + ph * ((ty or 0/0) - top) + 0.5), 1, 2 + math.floor((M.hash(nil, i, 5) or 0/0) * 3))
				end
				ctx.globalAlpha = 1
			end)
		M.lit(nil, ctx, function(_)
				-- light rising off the ground all round, and drawn up in a spiral into the blade
				local n = 16 + math.floor((k or 0/0) * 56)
				for i = 0, n - 1e-9 do
					local life = 1.1
					local ph = math.fmod(((t or 0/0) + (M.hash(nil, i, seed) or 0/0) * life or 0/0), life) / life
					local q = ph * ph * (3 - 2 * ph)
					local sx = (fx or 0/0) + ((M.hash(nil, i, seed, 1) or 0/0) - 0.5) * (90 + 60 * (k or 0/0))
					local sy = (fy or 0/0) - 1
					local ex = (gx or 0/0) + ((tx or 0/0) - (gx or 0/0)) * (M.hash(nil, i, 8) or 0/0)
					local ey = (gy or 0/0) + ((ty or 0/0) - (gy or 0/0)) * (M.hash(nil, i, 8) or 0/0)
					local sp = (1 - q) * (8 + 10 * (M.hash(nil, i, 9) or 0/0))
					local ang = (t or 0/0) * 6 + i
					local px = ((sx or 0/0) + ((ex or 0/0) - (sx or 0/0)) * q or 0/0) + math.cos(ang) * sp
					local py = sy + ((ey or 0/0) - sy) * q + math.sin(ang) * sp * 0.3
					ctx.globalAlpha = math.min(1, ph * 4) * (0.5 + 0.5 * (k or 0/0))
					ctx.fillStyle = (if ph > 0.85 then M.C.core else (if (M.hash(nil, i, 10) or 0/0) > 0.4 then M.C.goldHi else M.C.pale))
					ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor(py + 0.5), 1, 1)
					if (M.hash(nil, i, 11) or 0/0) > 0.7 then
						ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor(py + 0.5) + 1, 1, 1)
					end
				end
				-- halos up the blade, gold, pulsing
				for i = 0, 2 do
					local h = (i + 1) / 4
					local cy = (gy or 0/0) + ((ty or 0/0) - (gy or 0/0)) * h
					local w = 5 + 4 * i * 0.5 + 6 * (k or 0/0) + math.sin((t or 0/0) * 8 + i * 2) * 1.5
					ctx.globalAlpha = 0.35 + 0.55 * (k or 0/0)
					ctx.fillStyle = (if i == 1 then M.C.pale else M.C.goldHi)
					M_arena_pixfx.pixArc(nil, ctx, (gx or 0/0) + ((tx or 0/0) - (gx or 0/0)) * h, cy, w, w * 0.28, 0, 0, 6.283185307179586)
				end
				-- a great halo over the point, turning, as it nears full
				if (k or 0/0) > 0.3 then
					ctx.globalAlpha = math.min(1, ((k or 0/0) - 0.3) / 0.4)
					ctx.fillStyle = M.C.goldHi
					local R_ = 9 + 10 * (k or 0/0)
					for j = 0, 7 do
						local a0 = (t or 0/0) * 2 + j * 3.141592653589793 / 4
						M_arena_pixfx.pixArc(nil, ctx, tx, (ty or 0/0) - 3, R_, R_ * 0.32, 0, a0, a0 + 0.5)
					end
					ctx.fillStyle = M.C.pale
					M_arena_pixfx.pixArc(nil, ctx, tx, (ty or 0/0) - 3, R_ - 3, (R_ - 3) * 0.32, 0, 0, 6.283185307179586)
				end
				-- the ring of light at the feet: two of them, turning their own ways, with marks round them
				ctx.globalAlpha = 0.4 + 0.5 * (k or 0/0)
				local RX = 16 + 26 * (k or 0/0)
				local RY = 3 + 3 * (k or 0/0)
				ctx.fillStyle = M.C.goldHi
				for j = 0, 5 do
					local a0 = (t or 0/0) * 1.5 + j * 3.141592653589793 / 3
					M_arena_pixfx.pixArc(nil, ctx, fx, (fy or 0/0) - 1, RX, RY, 0, a0, a0 + 0.75)
				end
				ctx.fillStyle = M.C.pale
				M_arena_pixfx.pixArc(nil, ctx, fx, (fy or 0/0) - 1, RX * 0.7, RY * 0.7, 0, -(t or 0/0) * 2, -(t or 0/0) * 2 + 5.026548245743669)
				ctx.fillStyle = M.C.core
				for j = 0, 11 do
					local a0 = j / 12 * 3.141592653589793 * 2 - (t or 0/0) * 1.5
					ctx:fillRect(math.floor(((fx or 0/0) + math.cos(a0) * RX * 0.85 or 0/0) + 0.5), math.floor((fy or 0/0) - 1 + math.sin(a0) * RY * 0.85 + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
				-- the star at the point, its arms growing
				local S = math.floor(2 + 7 * e + (if (k or 0/0) > 0.8 then 2 * math.sin((t or 0/0) * 40) else 0) + 0.5)
				ctx.fillStyle = M.C.pale
				ctx:fillRect(math.floor((tx or 0/0) + 0.5) - S, math.floor((ty or 0/0) + 0.5), S * 2 + 1, 1)
				ctx:fillRect(math.floor((tx or 0/0) + 0.5), math.floor((ty or 0/0) + 0.5) - S, 1, S * 2 + 1)
				ctx.fillStyle = M.C.core
				ctx:fillRect(math.floor((tx or 0/0) + 0.5) - 1, math.floor((ty or 0/0) + 0.5) - 1, 3, 3)
			end)
		M_arena_pixfx.glowAt(nil, ctx, tx, ty, 14 + 46 * e, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 250, 220, " .. JS.str(0.3 + 0.5 * e) .. ")", length = 2}), JS.arr({[0] = 0.4, "rgba(255, 200, 80, " .. JS.str(0.2 + 0.25 * e) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 180, 40, 0)", length = 2})), length = 3}))
		M_arena_pixfx.glowAt(nil, ctx, fx, (fy or 0/0) - 4, 30 + 30 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 220, 120, " .. JS.str(0.12 + 0.2 * (k or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 200, 80, 0)", length = 2})), length = 2}))
	end

	-- The stroke down: a crescent of gold left behind the blade, from angle a0 to a1 round (gx, gy), k 0..1 how far gone.
	M.drawExSlash = function(self, ctx, gx, gy, a0, a1, k)
		if (k or 0/0) >= 1 then
			return
		end
		M.lit(nil, ctx, function(_)
				for j = 0, 4 do
					local R_ = 32 - j * 2.5
					ctx.globalAlpha = (1 - (k or 0/0)) * (1 - j * 0.15)
					ctx.fillStyle = (if j == 0 then M.C.core else (if j < 3 then M.C.pale else M.C.goldHi))
					M_arena_pixfx.pixArc(nil, ctx, gx, gy, R_, R_, 0, math.min((a0 or 0/0), (a1 or 0/0)), math.max((a0 or 0/0), (a1 or 0/0)))
				end
				ctx.globalAlpha = 1
			end)
	end

	M.drawExWave = function(self, ctx, ox, oy, a, len, wk, t, seed, full)
		if (wk or 0/0) <= 0.02 then
			return
		end
		local W = 24 * (wk or 0/0)
		local R_ = W * 1.9
		local BR = 20 * math.min(1, (wk or 0/0) * 1.3)
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local ex = (ox or 0/0) + ux * (len or 0/0)
		local ey = (oy or 0/0) + uy * (len or 0/0)
		local inv = ctx:getTransform():inverse()
		local cw = ctx.canvas.width
		local ch = ctx.canvas.height
		local c0 = inv:transformPoint({x = 0, y = 0})
		local c1 = inv:transformPoint({x = cw, y = ch})
		local x0 = math.max(math.floor(math.min((ox or 0/0), (ex or 0/0)) - R_ - BR), math.floor(math.min((c0.x or 0/0), (c1.x or 0/0))))
		local x1 = math.min(math.ceil(math.max((ox or 0/0), (ex or 0/0)) + R_ + BR), math.ceil(math.max((c0.x or 0/0), (c1.x or 0/0))))
		local y0 = math.max(math.floor(math.min((oy or 0/0), (ey or 0/0)) - R_ - BR), math.floor(math.min((c0.y or 0/0), (c1.y or 0/0))))
		local y1 = math.min(math.ceil(math.max((oy or 0/0), (ey or 0/0)) + R_ + BR), math.ceil(math.max((c0.y or 0/0), (c1.y or 0/0))))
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
		local flow = (t or 0/0) * 1400
		local wave = (t or 0/0) * 20 + (seed or 0/0)
		local head = (if full and full ~= 0 and full ~= "" then 0 else 30)
		for j = 0, bh - 1e-9 do
			local py = y0 + j + 0.5
			local ry = py - (oy or 0/0)
			local ia = 0
			local ib = bw
			if math.abs(uy) > 0.001 then
				local xa = (ox or 0/0) + (ux * ry - R_) / uy
				local xb = (ox or 0/0) + (ux * ry + R_) / uy
				ia = math.max(0, math.floor(math.min((xa or 0/0), (xb or 0/0)) - x0) - 1)
				ib = math.min(bw, math.ceil(math.max((xa or 0/0), (xb or 0/0)) - x0) + 1)
			elseif math.abs(ry) > R_ and math.abs(ry) > BR then
				continue
			end
			if math.abs(ry) < BR then
				ia = math.min(ia, math.max(0, math.floor((ox or 0/0) - BR - x0)))
				ib = math.max(ib, math.min(bw, math.ceil(((ox or 0/0) + BR or 0/0) - x0)))
			end
			for i = ia, ib - 1e-9 do
				local px = x0 + i + 0.5
				local rx = px - (ox or 0/0)
				local s = rx * ux + ry * uy
				local q = -rx * uy + ry * ux
				local o = (j * bw + i) * 4
				local by = M.BAYER[JS.band(y0 + j, 3) * 4 + JS.band(x0 + i, 3)]
				-- the burst at the sword's point: a star of light, its rays turning slowly
				local rr = JS.hypot(rx, ry)
				if rr < BR then
					local ray = (math.abs(math.sin(math.atan2(ry, rx) * 4 + (t or 0/0) * 3))) ^ 6
					local k = rr / BR
					if k < 0.25 or ray > k * 1.1 then
						put(nil, o, (if k < 0.4 then M.RGB.core else (if k < 0.7 then M.RGB.pale else M.RGB.goldHi)))
						continue
					end
				end
				if s < (-1) or s > (len or 0/0) then
					continue
				end
				local hw = W * math.min(1, 0.4 + s / 50) * (1 + 0.06 * math.sin(s * 0.04 - (wave or 0/0)))
				-- the front: a swell, and round
				if head and head ~= 0 and head == head and s > (len or 0/0) - head then
					hw = hw * (1 + 0.4 * ((s - ((len or 0/0) - head)) / head))
				end
				if s > (len or 0/0) - hw then
					hw = hw * math.sqrt(math.max(0, 1 - ((s - ((len or 0/0) - hw)) / math.max(1, hw)) ^ 2))
				end
				local ad = math.abs(q) / math.max(0.5, hw)
				if ad <= 1 then
					if ad > 0.86 and (by or 0/0) < (ad - 0.86) / 0.14 then
						continue
					end
					if head and head ~= 0 and head == head and s > (len or 0/0) - 7 and ad < 0.95 then
						put(nil, o, M.RGB.core)
						continue
					end
					local n = M.hash(nil, math.floor((s - flow) / 9), math.floor(q / 1.5) + 70)
					local band = (if ad < 0.25 then 0 else (if ad < 0.5 then 1 else (if ad < 0.75 then 2 else (if ad < 0.93 then 3 else 4))))
					if (n or 0/0) > 0.9 and band > 0 then
						band = band - 1
					elseif (n or 0/0) < 0.07 and band < 4 and band > 0 then
						band = band + 1
					end
					put(nil, o, M.BANDS[band])
				elseif ad < 1.75 then
					-- a halo of light round it, thin at once; and rays thrown off its sides, a pixel wide, flickering
					local ray = (M.hash(nil, math.floor(s + (t or 0/0) * 40), (if q > 0 then 3 else 4), math.floor((t or 0/0) * 12)) or 0/0) > 0.93
					if ray and ad < 1.2 + 0.5 * (M.hash(nil, math.floor(s), 5) or 0/0) then
						put(nil, o, (if ad < 1.3 then M.RGB.goldHi else M.RGB.gold))
						continue
					end
					if ad < 1.25 and (by or 0/0) < (1.25 - ad) * 1.2 then
						put(nil, o, M.RGB.gold)
					end
				end
			end
		end
		M.scratchG:putImageData(M.buf, 0, 0)
		local smooth = ctx.imageSmoothingEnabled
		ctx.imageSmoothingEnabled = false
		ctx:drawImage(M.scratch, 0, 0, bw, bh, x0, y0, bw, bh)
		ctx.imageSmoothingEnabled = smooth
		-- glints over it, twinkling: small crosses of white
		M.lit(nil, ctx, function(_)
				for i = 0, 25 do
					local s = (M.hash(nil, i, seed, 1) or 0/0) * (len or 0/0)
					local q = ((M.hash(nil, i, 2) or 0/0) - 0.5) * W * 3
					local tw = math.sin((t or 0/0) * (10 + (M.hash(nil, i, 3) or 0/0) * 10) + i * 3)
					if tw < 0.3 then
						continue
					end
					local x = math.floor(((ox or 0/0) + ux * s or 0/0) - uy * q + 0.5)
					local y = math.floor((((oy or 0/0) + uy * s or 0/0) + ux * q or 0/0) + 0.5)
					local L = (if tw > 0.85 then 2 else 1)
					ctx.fillStyle = M.C.core
					ctx:fillRect(x - L, y, L * 2 + 1, 1)
					ctx:fillRect(x, y - L, 1, L * 2 + 1)
				end
			end)
		for s = 0, (len or 0/0) - 1e-9, 90 do
			M_arena_pixfx.glowAt(nil, ctx, (ox or 0/0) + ux * s, (oy or 0/0) + uy * s, 50 * (wk or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 230, 140, " .. JS.str(0.24 * (wk or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 200, 80, 0)", length = 2})), length = 2}))
		end
	end

	-- The moment it goes: a flash and a ring of gold thrown out from the point, k 0..1 through it.
	M.drawExBlast = function(self, ctx, x, y, k, t)
		M_arena_pixfx.glowAt(nil, ctx, x, y, 40 + 80 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 255, 240, " .. JS.str(0.8 * (1 - (k or 0/0))) .. ")", length = 2}), JS.arr({[0] = 0.3, "rgba(255, 210, 90, " .. JS.str(0.5 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 180, 40, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 1 - (k or 0/0)
				ctx.fillStyle = M.C.pale
				M_arena_pixfx.pixArc(nil, ctx, x, y, 10 + 60 * (k or 0/0), 10 + 60 * (k or 0/0), 0, 0, 6.283185307179586)
				ctx.fillStyle = M.C.goldHi
				M_arena_pixfx.pixArc(nil, ctx, x, y, 6 + 40 * (k or 0/0), 2 + 12 * (k or 0/0), 0, 0, 6.283185307179586)
				ctx.globalAlpha = 1
			end)
	end

	-- After it: gold dust drifting up all along where it went, k 0..1 as it fades.
	M.drawExAfter = function(self, ctx, ox, oy, a, len, k, t, seed)
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		M.lit(nil, ctx, function(_)
				for i = 0, 89 do
					local s = (M.hash(nil, i, seed, 7) or 0/0) * (len or 0/0)
					local q = ((M.hash(nil, i, 8) or 0/0) - 0.5) * 24 * 1.6
					local rise = (k or 0/0) * (10 + (M.hash(nil, i, 9) or 0/0) * 26)
					ctx.globalAlpha = (1 - (k or 0/0)) * (0.4 + 0.6 * (M.hash(nil, i, 10) or 0/0))
					ctx.fillStyle = (if (M.hash(nil, i, 11) or 0/0) > 0.6 then M.C.pale else M.C.goldHi)
					ctx:fillRect(math.floor(((ox or 0/0) + ux * s or 0/0) - uy * q + math.sin((t or 0/0) * 3 + i) * 2 + 0.5), math.floor((((oy or 0/0) + uy * s or 0/0) + ux * q or 0/0) - rise + 0.5), 1, 1)
				end
				-- the line of it, fading: a thin band of gold where it ran
				ctx.globalAlpha = (1 - (k or 0/0)) * 0.5
				ctx.fillStyle = M.C.goldHi
				for s = 0, (len or 0/0) - 1e-9, 2 do
					if (M.hash(nil, math.floor(s / 2), seed) or 0/0) > (k or 0/0) then
						ctx:fillRect(math.floor(((ox or 0/0) + ux * s or 0/0) + 0.5), math.floor(((oy or 0/0) + uy * s or 0/0) + 0.5), 1, 1)
					end
				end
				ctx.globalAlpha = 1
			end)
	end

	-- The warning before the stroke: a thread of light run out down the aim to `len` (its head a bright glint), stars
	-- twinkling on and off along it and out to the wave's edges - where it's going, k 0..1 through the warning; fade 1..0
	-- as it dies away once the wave's gone.
	M.drawExGuide = function(self, ctx, ox, oy, a, len, k, t, seed, fade)
		if fade == nil then
			fade = 1
		end
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local W = 24
		local star = function(_, x, y, r, c)
				ctx.fillStyle = c
				ctx:fillRect(x, y, 1, 1)
				if (r or 0/0) > 0 then
					ctx:fillRect((x or 0/0) - (r or 0/0), y, r, 1)
					ctx:fillRect((x or 0/0) + 1, y, r, 1)
					ctx:fillRect(x, (y or 0/0) - (r or 0/0), 1, r)
					ctx:fillRect(x, (y or 0/0) + 1, 1, r)
				end
			end
		M.lit(nil, ctx, function(_)
				-- the thread: unbroken, pale gold, bright beads of light crawling along it
				local run = math.fmod((t or 0/0) * 260, 8)
				for s = 0, (len or 0/0) - 1e-9 do
					local bead = math.fmod(s - run + 800, 8) < 2
					ctx.globalAlpha = (fade or 0/0) * (if bead then 1 else 0.55 + 0.3 * (k or 0/0))
					ctx.fillStyle = (if bead then M.C.core else M.C.goldHi)
					ctx:fillRect(math.floor(((ox or 0/0) + ux * s or 0/0) + 0.5), math.floor(((oy or 0/0) + uy * s or 0/0) + 0.5), 1, 1)
				end
				-- its edges: as wide as the wave will be, a dotted gold line either side, firming up as it comes
				ctx.fillStyle = M.C.goldHi
				for s = math.fmod((t or 0/0) * 120, 6), (len or 0/0) - 1e-9, 6 do
					for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
						ctx.globalAlpha = (fade or 0/0) * (0.3 + 0.45 * (k or 0/0))
						ctx:fillRect(math.floor(((ox or 0/0) + ux * s or 0/0) - uy * W * (side or 0/0) + 0.5), math.floor((((oy or 0/0) + uy * s or 0/0) + ux * W * (side or 0/0) or 0/0) + 0.5), 1, 1)
					end
				end
				-- the twinkling: each star blinks on its own beat, more of them as it comes
				local n = math.floor((len or 0/0) / 8)
				for i = 0, n - 1e-9 do
					local beat = math.sin((t or 0/0) * (9 + (M.hash(nil, i, seed) or 0/0) * 8) + (M.hash(nil, i, 3) or 0/0) * 6.3)
					if beat < 0.2 then
						continue
					end
					local s = (M.hash(nil, i, seed, 1) or 0/0) * (len or 0/0)
					local q = ((M.hash(nil, i, seed, 2) or 0/0) - 0.5) * 2 * W * (0.3 + 0.7 * (k or 0/0))
					ctx.globalAlpha = (fade or 0/0) * math.min(1, beat)
					star(nil, math.floor(((ox or 0/0) + ux * s or 0/0) - uy * q + 0.5), math.floor((((oy or 0/0) + uy * s or 0/0) + ux * q or 0/0) + 0.5), (if beat > 0.85 then 2 else (if beat > 0.5 then 1 else 0)), (if (M.hash(nil, i, 4) or 0/0) > 0.5 then M.C.core else M.C.pale))
				end
				-- the head of it, racing out
				if (len or 0/0) > 4 then
					local hx = math.floor(((ox or 0/0) + ux * (len or 0/0) or 0/0) + 0.5)
					local hy = math.floor(((oy or 0/0) + uy * (len or 0/0) or 0/0) + 0.5)
					ctx.globalAlpha = fade
					star(nil, hx, hy, 3, M.C.core)
					ctx.fillStyle = M.C.goldHi
					ctx:fillRect(hx - 1, hy - 1, 3, 3)
				end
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
			ink = "#1a1206",
			amber = "#8a5410",
			gold = "#d89a1a",
			goldHi = "#ffd24a",
			pale = "#fff0a8",
			core = "#ffffff",
			sky = "#cfeaff",
			blue = "#1e3a9a",
			blueHi = "#5a8aff",
			blueLo = "#101e52",
			steel = "#c4ccd8",
			steelHi = "#f4f8ff",
			steelLo = "#6a7484",
		}, {"ink", "amber", "gold", "goldHi", "pale", "core", "sky", "blue", "blueHi", "blueLo", "steel", "steelHi", "steelLo"})
	M.EX_LEN = 34
	M.EX_SUPPORT = -4.5
	-- ---------- the wave ----------
	-- From (ox, oy) along a, len long; wk 0..1 how wide it is. Worked out a pixel at a time over the part of it on screen.
	M.WAVE_W = 24
	M.BURST_R = 20
	M.RGB = G.Object:fromEntries(G.Object:entries(M.C):map(function(_, _p1)
			local k, h = _p1[0], _p1[1]
			return JS.arr({[0] = k, (JS.arr({[0] = G.parseInt(nil, JS.S.slice(h, 1, 3), 16), G.parseInt(nil, JS.S.slice(h, 3, 5), 16), (G.parseInt(nil, JS.S.slice(h, 5, 7), 16)), length = 3})), length = 2})
		end))
	M.BANDS = JS.arr({[0] = M.RGB.core, M.RGB.pale, M.RGB.goldHi, M.RGB.gold, M.RGB.amber, length = 5})
	M.scratch = nil
	M.scratchG = nil
	M.buf = nil
end
return hoist, run
end
