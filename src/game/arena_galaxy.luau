-- arena/galaxy.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/galaxy.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- ---------- the magic circle ----------
	-- An outer blue ring with eight diamond studs round it, turning one way; an
	-- inner cyan ring with eight small notches in it, turning the other. Opens
	-- out from nothing (k: 0 .. 1), and fades (alpha).
	M.drawCircle = function(self, ctx, gl, x, y, R_, k, t, alpha)
		if alpha == nil then
			alpha = 1
		end
		local r = (R_ or 0/0) * (M.ease(nil, math.min(1, (k or 0/0) * 1.6)) or 0/0)
		if r < 1 then
			return
		end
		M_arena_pixfx.glowAt(nil, gl, x, y, r * 1.7, JS.arr({[0] = JS.arr({[0] = 0, "rgba(90, 160, 255, " .. JS.str(0.22 * (alpha or 0/0)) .. ")", length = 2}), JS.arr({[0] = 0.6, "rgba(110, 90, 255, " .. JS.str(0.12 * (alpha or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(80, 60, 255, 0)", length = 2})), length = 3}))
		M_arena_pixfx.drawPixels(nil, ctx, x, y, math.ceil((R_ or 0/0) * 2.6), M.CIRCLE, function(_, g)
				g.globalAlpha = alpha
				-- the outer ring and its studs
				g:save()
				g:rotate((t or 0/0) * 0.7)
				g.strokeStyle = "#5ab4ff"
				g.lineWidth = 1.6
				g:beginPath()
				g:arc(0, 0, r, 0, 6.283185307179586)
				g:stroke()
				for i = 0, 7 do
					g:save()
					g:rotate(i / 8 * 3.141592653589793 * 2)
					g:beginPath()
					g:moveTo(r + 3.6, 0)
					g:lineTo(r, 2.6)
					g:lineTo(r - 2.6, 0)
					g:lineTo(r, -2.6)
					g:closePath()
					g.fillStyle = "#6a4aff"
					g:fill()
					g.strokeStyle = "#5ab4ff"
					g.lineWidth = 0.6
					g:stroke()
					g:restore()
				end
				g:restore()
				-- the inner ring, its notches between the studs
				local ri = r * 0.78
				g:save()
				g:rotate(-(t or 0/0) * 1.1 + 0.39269908169872414)
				g.strokeStyle = "#7af0ff"
				g.lineWidth = 1.1
				g:beginPath()
				g:arc(0, 0, ri, 0, 6.283185307179586)
				g:stroke()
				g.fillStyle = "#c8fbff"
				for i = 0, 7 do
					g:save()
					g:rotate(i / 8 * 3.141592653589793 * 2)
					g:beginPath()
					g:moveTo(ri - 2.2, 0)
					g:lineTo(ri + 0.8, -1.6)
					g:lineTo(ri + 0.8, 1.6)
					g:closePath()
					g:fill()
					g:restore()
				end
				g:restore()
				-- a faint third ring of dots inside, turning slowly
				g.fillStyle = "#4a5aff"
				for i = 0, 23 do
					local a = i / 24 * 3.141592653589793 * 2 + (t or 0/0) * 0.4
					g:fillRect(math.cos(a) * r * 0.55 - 0.5, math.sin(a) * r * 0.55 - 0.5, 1, 1)
				end
			end)
	end

	-- ---------- the black hole ----------
	-- k: 0 .. 1 over its life (before the blast). R: the sphere's size (its rim reaches past it).
	M.drawHole = function(self, ctx, gl, x, y, R_, k, t, seed)
		local s = M.ease(nil, M.span(nil, k, 0.1, 0.3))
		local r = (R_ or 0/0) * (0.35 + 0.65 * (s or 0/0)) * (1 + 0.03 * math.sin((t or 0/0) * 9))
		local open = M.span(nil, k, 0.08, 0.14)
		M_arena_pixfx.glowAt(nil, gl, x, y, (R_ or 0/0) * 2.8, JS.arr({[0] = JS.arr({[0] = 0, "rgba(150, 100, 255, " .. JS.str(0.12 + 0.3 * (open or 0/0)) .. ")", length = 2}), JS.arr({[0] = 0.45, "rgba(90, 120, 255, " .. JS.str(0.14 * (open or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 40, 255, 0)", length = 2})), length = 3}))
		M_arena_pixfx.drawPixels(nil, ctx, x, y, math.ceil((R_ or 0/0) * 4.6), M.SPACE, function(_, g)
				-- the star it starts as: a glint, then a four-pointed star the hole opens in, gone as it fills out
				local st = (M.span(nil, k, 0, 0.12) or 0/0) * (1 - (M.span(nil, k, 0.2, 0.32) or 0/0))
				if st > 0 then
					M.star(nil, g, 4 + (R_ or 0/0) * 1.5 * st, 0.4, st)
				end
				if (open or 0/0) <= 0 then
					return
				end
				-- light drawn in: streaks of it spiralling down into the rim
				for i = 0, 21 do
					local ph = math.fmod(((t or 0/0) * 0.8 + (M.hash(nil, i, 1, seed) or 0/0) or 0/0), 1)
					local a = (M.hash(nil, i, 2, seed) or 0/0) * 6.28 + (t or 0/0) * 1.6 + ph * 2.2
					local d = r * (1.1 + (1 - ph) * 1.6)
					g.strokeStyle = (JS.arr({[0] = M.C.cyan, M.C.violet, M.C.blue, M.C.white, length = 4}))[math.fmod(i, 4)]
					g.lineWidth = 0.8
					g.globalAlpha = math.sin(ph * 3.141592653589793) * (open or 0/0)
					g:beginPath()
					g:arc(0, 0, d, a, a + 0.25 + 0.2 * ph)
					g:stroke()
				end
				g.globalAlpha = open
				M.sphere(nil, g, r, t, seed)
				M.blade(nil, g, (-0.42), r * 1.65, r * 0.17, 0, t, seed, JS.arr({[0] = M.C.violet, M.C.cyan, M.C.white, length = 3}))
				g.globalAlpha = 1
			end)
	end

	-- Over the hole (k 0..1 through it): a disc of light going round it, tilted, the near side over it bright, the far
	-- side dim; a thin ring of light bent round its rim, flickering; stars twinkling round it, some being drawn in.
	M.drawHoleShine = function(self, ctx, x, y, R_, k, t, seed)
		local open = math.min(1, math.max(0, ((k or 0/0) - 0.08) / 0.12))
		local r = (R_ or 0/0) * (0.35 + 0.65 * math.min(1, math.max(0, ((k or 0/0) - 0.1) / 0.2)))
		if open <= 0 then
			return
		end
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		-- the disc: grains of light on tilted orbits, quicker nearer in
		for i = 0, 89 do
			local rr = r * (1.25 + 1.4 * (M.hash(nil, i, 31, seed) or 0/0))
			local sp = 3.2 * (r / rr) ^ 1.5
			local a = (M.hash(nil, i, 32, seed) or 0/0) * 6.283 + (t or 0/0) * sp
			local px = (x or 0/0) + math.cos(a) * rr
			local py = ((y or 0/0) + math.sin(a) * rr * 0.28 or 0/0) - math.cos(a) * rr * 0.12
			local near = math.sin(a) > 0
			ctx.globalAlpha = open * (if near then 0.95 else 0.35) * (0.5 + 0.5 * (M.hash(nil, i, 33) or 0/0))
			ctx.fillStyle = (if rr < r * 1.7 then (if near then M.C.white else M.C.cyan) else (if JS.truthy(math.fmod(i, 3)) then M.C.violet else M.C.blue))
			ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor(py + 0.5), (if rr < r * 1.5 and near then 2 else 1), 1)
		end
		-- the bent light: a thin ring hugging the rim, broken and flickering
		for j = 0, 11 do
			local a0 = j / 12 * 6.283 - (t or 0/0) * 2
			local on = M.there(nil, (M.flow(nil, j, (t or 0/0) * 8, seed) or 0/0) - 0.15)
			if (on or 0/0) <= 0 then
				continue
			end
			ctx.globalAlpha = open * 0.8 * (on or 0/0)
			ctx.fillStyle = (if JS.truthy(math.fmod(j, 2)) then M.C.cyan else M.C.white)
			M_arena_pixfx.pixArc(nil, ctx, x, y, r * 1.32, r * 1.32, 0, a0, a0 + 0.38)
		end
		-- stars round it: crosses twinkling; the nearer ones being drawn in, stretched toward it
		for i = 0, 15 do
			local ph = math.fmod(((t or 0/0) * 0.5 + (M.hash(nil, i, 41, seed) or 0/0) or 0/0), 1)
			local a = (M.hash(nil, i, 42, seed) or 0/0) * 6.283 + ph * 1.5
			local d = r * (4.2 - 2.6 * ph)
			local sx = math.floor(((x or 0/0) + math.cos(a) * d or 0/0) + 0.5)
			local sy = math.floor(((y or 0/0) + math.sin(a) * d or 0/0) + 0.5)
			local tw = math.sin((t or 0/0) * (8 + 6 * (M.hash(nil, i, 43) or 0/0)) + i * 2)
			ctx.globalAlpha = open * math.sin(ph * 3.141592653589793) * (0.5 + 0.5 * math.max(0, tw))
			ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.C.white else M.C.cyan)
			local L = (if tw > 0.7 then 2 else 1)
			ctx:fillRect(sx - L, sy, L * 2 + 1, 1)
			ctx:fillRect(sx, sy - L, 1, L * 2 + 1)
			ctx.fillStyle = M.C.violet
			ctx:fillRect(math.floor(sx - math.cos(a) * 3 + 0.5), math.floor(sy - math.sin(a) * 3 + 0.5), 1, 1)
		end
		ctx:restore()
	end

	-- the sphere: a churning rim of violet, blue and cyan round a deep indigo heart with a galaxy turning in it
	M.sphere = function(self, g, r, t, seed)
		M.ragged(nil, g, (r or 0/0) * 1.14, (r or 0/0) * 0.07, M.C.violet, t, seed, 1)
		M.ragged(nil, g, (r or 0/0) * 1, (r or 0/0) * 0.05, M.C.blue, t, seed, 2)
		M.ragged(nil, g, (r or 0/0) * 0.74, (r or 0/0) * 0.04, M.C.core, t, seed, 3)
		g.lineCap = "round"
		-- the galaxy's arms, inside: blue crescents turning
		for i = 0, 2 do
			local a0 = (t or 0/0) * 1.4 + i * 2.09
			g.strokeStyle = M.C.blue
			g.lineWidth = (r or 0/0) * 0.09
			g:beginPath()
			g:arc(0, 0, (r or 0/0) * (0.48 + 0.08 * i), a0, a0 + 1.1)
			g:stroke()
		end
		-- the rim, churning: streaks of every colour running round it at their own speeds
		for i = 0, 29 do
			local rr = (r or 0/0) * (0.76 + (M.hash(nil, i, 3, seed) or 0/0) * 0.36)
			local a0 = (M.hash(nil, i, 4, seed) or 0/0) * 6.28 + (t or 0/0) * (0.9 + (M.hash(nil, i, 5, seed) or 0/0) * 1.4)
			local pick = M.hash(nil, i, 6, seed)
			g.strokeStyle = (if (pick or 0/0) < 0.34 then M.C.cyan else (if (pick or 0/0) < 0.68 then M.C.violet else (if (pick or 0/0) < 0.92 then M.C.blue else M.C.white)))
			g.lineWidth = (r or 0/0) * (0.05 + (M.hash(nil, i, 7, seed) or 0/0) * 0.07)
			g:beginPath()
			g:arc(0, 0, rr, a0, a0 + 0.35 + (M.hash(nil, i, 8, seed) or 0/0) * 0.9)
			g:stroke()
		end
		g.lineCap = "butt"
	end

	-- a disc of radius r whose edge is torn and flickering (by up to amp)
	M.ragged = function(self, g, r, amp, col, t, seed, layer)
		local n = 44
		local tick = math.floor((t or 0/0) * 12)
		g.fillStyle = col
		g:beginPath()
		for i = 0, n - 1e-9 do
			local a = i / n * 3.141592653589793 * 2
			local d = ((r or 0/0) + ((M.hash(nil, i, tick + (layer or 0/0) * 31, seed) or 0/0) - 0.5) * 2 * (amp or 0/0) or 0/0) + math.sin((a * 3 + (t or 0/0) * 4 + (layer or 0/0) or 0/0)) * (amp or 0/0) * 0.6
			if i and i ~= 0 and i == i then
				g:lineTo(math.cos(a) * (d or 0/0), math.sin(a) * (d or 0/0))
			else
				g:moveTo(math.cos(a) * (d or 0/0), math.sin(a) * (d or 0/0))
			end
		end
		g:closePath()
		g:fill()
	end

	-- a four-pointed star (size: to its points), cyan with a white heart and a violet edge
	M.star = function(self, g, size, turn, k)
		local pts = JS.arr({length = 0})
		for i = 0, 7 do
			local a = (turn or 0/0) + i / 8 * 3.141592653589793 * 2
			local d = (if JS.truthy(math.fmod(i, 2)) then (size or 0/0) * 0.2 else size)
			pts:push(JS.arr({[0] = math.cos((a or 0/0)) * (d or 0/0), (math.sin((a or 0/0)) * (d or 0/0)), length = 2}))
		end
		local path = function(_, sc)
				g:beginPath()
				pts:forEach(function(_, _p1, i)
						local px, py = _p1[0], _p1[1]
						return (if i and i ~= 0 and i == i then g:lineTo((px or 0/0) * (sc or 0/0), (py or 0/0) * (sc or 0/0)) else g:moveTo((px or 0/0) * (sc or 0/0), (py or 0/0) * (sc or 0/0)))
					end)
				g:closePath()
			end
		g.globalAlpha = math.min(1, (k or 0/0) * 2)
		path(nil, 1.18)
		g.fillStyle = M.C.violet
		g:fill()
		path(nil, 1)
		g.fillStyle = M.C.cyan
		g:fill()
		path(nil, 0.5)
		g.fillStyle = M.C.white
		g:fill()
		g.globalAlpha = 1
	end

	-- The blade of light along angle a: `len` to each end, `w` half-across at its
	-- middle, tapering to points, its edges torn; layered in `cols` (outermost
	-- first). gap: how far its two halves have been pulled apart.
	M.blade = function(self, g, a, len, w, gap, t, seed, cols)
		if (len or 0/0) < 1 then
			return
		end
		g:save()
		g:rotate(a)
		local tick = math.floor((t or 0/0) * 14)
		local N = 13
		for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
			cols:forEach(function(_, col, li)
						local ww = (w or 0/0) * (1 + ((JS.len(cols) or 0/0) - 1 - (li or 0/0)) * 0.45)
						g:beginPath()
						for s = 0, N do
							local u = s / N
							local e = (w or 0/0) * 0.7 * ((M.hash(nil, s, tick + (li or 0/0) * 7, (seed or 0/0) + (side or 0/0)) or 0/0) - 0.5)
							g:lineTo((side or 0/0) * ((gap or 0/0) + u * (len or 0/0) or 0/0), -(ww * (1 - u) ^ 0.7 + e))
						end
						for s = N, 0, -1 do
							local u = s / N
							local e = (w or 0/0) * 0.7 * ((M.hash(nil, s + 40, tick + (li or 0/0) * 7, (seed or 0/0) + (side or 0/0)) or 0/0) - 0.5)
							g:lineTo((side or 0/0) * ((gap or 0/0) + u * (len or 0/0) or 0/0), ww * (1 - u) ^ 0.7 + e)
						end
						g:closePath()
						g.fillStyle = col
						g:fill()
					end)
		end
		g:restore()
	end

	-- ---------- the blast ----------
	-- k: 0 .. 1 over the blast: a flash, the whirlpool, then the ring and the crescents.
	M.drawBoom = function(self, ctx, gl, x, y, R_, k, t, seed)
		local flash = 1 - (M.span(nil, k, 0, 0.14) or 0/0)
		M_arena_pixfx.glowAt(nil, gl, x, y, (R_ or 0/0) * (3 + (k or 0/0) * 2), JS.arr({[0] = JS.arr({[0] = 0, "rgba(190, 170, 255, " .. JS.str(0.55 * flash + 0.18 * (1 - (k or 0/0))) .. ")", length = 2}), JS.arr({[0] = 0.45, "rgba(90, 120, 255, " .. JS.str(0.2 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 40, 255, 0)", length = 2})), length = 3}))
		M_arena_pixfx.drawPixels(nil, ctx, x, y, math.ceil((R_ or 0/0) * 6), M.SPACE, function(_, g)
				local whirl = M.span(nil, k, 0.06, 0.55)
				local after = M.span(nil, k, 0.42, 1)
				if (k or 0/0) < 0.1 then
					-- the flash: the sphere swelling, lit right up
					M.sphere(nil, g, (R_ or 0/0) * (1 + (k or 0/0) or 0/0), t, seed)
					g.globalAlpha = flash
					g.fillStyle = M.C.cyan
					g:beginPath()
					g:arc(0, 0, (R_ or 0/0) * 0.74 * (1 + (k or 0/0) or 0/0), 0, 6.283185307179586)
					g:fill()
					g.globalAlpha = 1
				end
				if (whirl or 0/0) > 0 and (whirl or 0/0) < 1 then
					g.globalAlpha = 1 - (M.span(nil, k, 0.4, 0.55) or 0/0)
					M.whirlpool(nil, g, (R_ or 0/0) * (1 + 0.3 * (whirl or 0/0)), whirl, t, seed)
					g.globalAlpha = 1
				end
				if (after or 0/0) > 0 and (after or 0/0) < 1 then
					M.remains(nil, g, R_, after, t, seed)
				end
				-- the blade: whole for a blink, then shattered - shards of it flung every which way, spinning, going out
				if (k or 0/0) < 0.06 then
					M.blade(nil, g, (-0.42), (R_ or 0/0) * 1.7, (R_ or 0/0) * 0.19, 0, t, seed, JS.arr({[0] = M.C.violet, M.C.cyan, M.C.white, length = 3}))
				else
					M.shards(nil, g, (R_ or 0/0) * 1.7, (R_ or 0/0) * 0.17, M.span(nil, k, 0.06, 1), t, seed)
				end
			end)
	end

	-- The blade broken up: each piece of it (thicker toward its middle, as it
	-- was) thrown off - out along it and to either side - spinning, shrinking,
	-- cooling from white through cyan and violet to blue, and dithering away.
	M.shards = function(self, g, len, w, q, t, seed)
		local N = 20
		local e = M.ease(nil, q)
		g:save()
		g:rotate((-0.42))
		g.globalAlpha = 1 - (M.span(nil, q, 0.5, 1) or 0/0)
		local cols = (if (q or 0/0) < 0.25 then JS.arr({[0] = M.C.cyan, M.C.white, length = 2}) else (if (q or 0/0) < 0.5 then JS.arr({[0] = M.C.violet, M.C.cyan, length = 2}) else JS.arr({[0] = M.C.blue, M.C.violet, length = 2})))
		for i = 0, N - 1e-9 do
			local u = (i + 0.5) / N * 2 - 1
			local thick = (w or 0/0) * (1 - math.abs(u)) ^ 0.7 + 0.8
			local side = (if (M.hash(nil, i, 20, seed) or 0/0) < 0.5 then -1 else 1)
			local x = u * (len or 0/0) + u * (0.3 + (M.hash(nil, i, 21, seed) or 0/0) * 0.7) * (e or 0/0) * (len or 0/0) * 0.9
			local y = side * (0.15 + (M.hash(nil, i, 22, seed) or 0/0) * 0.85) * (e or 0/0) * (len or 0/0) * 0.8
			local size = 1 - 0.65 * (q or 0/0)
			local L = (len or 0/0) / N * (1.1 + (M.hash(nil, i, 25, seed) or 0/0) * 0.6) * size
			local h = thick * size
			g:save()
			g:translate(x, y)
			g:rotate(((M.hash(nil, i, 23, seed) or 0/0) - 0.5) * 9 * (e or 0/0))
			local piece = function(_, sc)
						g:beginPath()
						g:moveTo(-L * (sc or 0/0), ((M.hash(nil, i, 26, seed) or 0/0) - 0.5) * h * (sc or 0/0))
						g:lineTo(-L * 0.2 * (sc or 0/0), -h * (sc or 0/0))
						g:lineTo(L * (sc or 0/0), -h * 0.3 * (sc or 0/0))
						g:lineTo(L * 0.6 * (sc or 0/0), h * 0.8 * (sc or 0/0))
						g:lineTo(-L * 0.4 * (sc or 0/0), h * (sc or 0/0))
						g:closePath()
					end
			piece(nil, 1.35)
			g.fillStyle = cols[0]
			g:fill()
			piece(nil, 0.8)
			g.fillStyle = cols[1]
			g:fill()
			g:restore()
		end
		g:restore()
		g.globalAlpha = 1
	end

	-- the whirlpool: the sphere wound up - a churning mass of thick arms spiralling in, a deep heart with cyan crescents round it
	M.whirlpool = function(self, g, r, w, t, seed)
		M.ragged(nil, g, (r or 0/0) * 1.12, (r or 0/0) * 0.12, M.C.blue, t, seed, 4)
		M.ragged(nil, g, (r or 0/0) * 0.9, (r or 0/0) * 0.1, M.C.deep, t, seed, 5)
		g.lineCap = "round"
		local arms = JS.arr({[0] = M.C.core, M.C.blue, M.C.violet, M.C.deep, M.C.blue, M.C.violet, M.C.core, M.C.blue, M.C.violet, M.C.deep, length = 10})
		arms:forEach(function(_, col, i)
				local a0 = (i or 0/0) / arms.length * 3.141592653589793 * 2 + (t or 0/0) * 5 + (w or 0/0) * 4
				g.strokeStyle = col
				g.lineWidth = (r or 0/0) * (0.24 - 0.08 * (w or 0/0)) * (0.7 + 0.3 * (M.hash(nil, i, 9, seed) or 0/0))
				g:beginPath()
				for s = 0, 14 do
					local u = s / 14
					local a = a0 + u * 2.4
					local d = (r or 0/0) * (1.15 - 0.75 * u)
					if s and s ~= 0 and s == s then
						g:lineTo(math.cos(a) * d, math.sin(a) * d)
					else
						g:moveTo(math.cos(a) * d, math.sin(a) * d)
					end
				end
				g:stroke()
			end)
		g.fillStyle = M.C.core
		g:beginPath()
		g:arc(0, 0, (r or 0/0) * 0.42, 0, 6.283185307179586)
		g:fill()
		g.strokeStyle = M.C.cyan
		g.lineWidth = (r or 0/0) * 0.09
		local a = (t or 0/0) * 6
		g:beginPath()
		g:arc(0, 0, (r or 0/0) * 0.4, a, a + 2)
		g:stroke()
		g:beginPath()
		g:arc(0, 0, (r or 0/0) * 0.3, a + 3.141592653589793, a + 3.141592653589793 + 1.5)
		g:stroke()
		g.lineCap = "butt"
	end

	-- what's left: a small ring of cyan (violet flecks on it, indigo in it), and crescents spinning away and thinning out
	M.remains = function(self, g, r, q, t, seed)
		g.globalAlpha = 1 - (M.span(nil, q, 0.5, 1) or 0/0)
		g.lineCap = "round"
		for i = 0, 7 do
			local rr = (r or 0/0) * (0.6 + (M.hash(nil, i, 10, seed) or 0/0) * 0.7) * (1 + (q or 0/0) * 0.9)
			local a0 = (M.hash(nil, i, 11, seed) or 0/0) * 6.28 + (t or 0/0) * 3
			g.strokeStyle = (JS.arr({[0] = M.C.deep, M.C.blue, M.C.core, length = 3}))[math.fmod(i, 3)]
			g.lineWidth = (r or 0/0) * 0.17 * (1 - 0.4 * (q or 0/0))
			g:beginPath()
			g:arc(0, 0, rr, a0, a0 + 0.45 + (M.hash(nil, i, 12, seed) or 0/0) * 0.4)
			g:stroke()
		end
		g.lineCap = "butt"
		local rr = (r or 0/0) * 0.3 * (1 - 0.4 * (q or 0/0))
		g.fillStyle = M.C.core
		g:beginPath()
		g:arc(0, 0, rr, 0, 6.283185307179586)
		g:fill()
		g.strokeStyle = M.C.cyan
		g.lineWidth = (r or 0/0) * 0.12
		g:stroke()
		g.strokeStyle = M.C.violet
		g.lineWidth = (r or 0/0) * 0.07
		for i = 0, 2 do
			local a = (t or 0/0) * 4 + i * 2.1
			g:beginPath()
			g:arc(0, 0, rr + (r or 0/0) * 0.06, a, a + 0.6)
			g:stroke()
		end
		g.globalAlpha = 1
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
	M.CIRCLE = M_arena_pixfx.palette(nil, JS.arr({[0] = "#ffffff", "#c8fbff", "#7af0ff", "#5ab4ff", "#4a5aff", "#6a4aff", "#b67aff", "#3a1aa0", length = 8}))
	M.C = JS.ordered({white = "#ffffff", cyan = "#66f0fd", violet = "#bd7afe", blue = "#4654eb", core = "#330294", deep = "#1e0866"}, {"white", "cyan", "violet", "blue", "core", "deep"})
	M.SPACE = M_arena_pixfx.palette(nil, G.Object:values(M.C))
	M.SLASH_A = -0.42
	M.hash = function(_, a, b, c)
			if c == nil then
				c = 0
			end
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	M.span = function(_, k, a, b) return math.max(0, math.min(1, ((k or 0/0) - (a or 0/0)) / ((b or 0/0) - (a or 0/0)))) end
	M.ease = function(_, k) return 1 - (1 - (k or 0/0)) ^ 3 end
end
return hoist, run
end
