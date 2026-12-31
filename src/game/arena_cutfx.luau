-- arena/cutfx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/cutfx.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- The cuts across the sphere (radius R) n of them, one every `every` from the start, `since` that start: each where it
	-- goes across and how old it is (the same on every screen, from the seed).
	M.jcCutList = function(self, seed, R_, n, every, since)
		local out = JS.arr({length = 0})
		for i = 0, (n or 0/0) - 1e-9 do
			local o = ((M.hash(nil, i, seed, 2) or 0/0) - 0.5) * (R_ or 0/0) * 1.3
			out:push({t = (since or 0/0) - i * (every or 0/0), a = (M.hash(nil, i, seed, 1) or 0/0) * 3.141592653589793 + (if JS.truthy(math.fmod(i, 2)) then 0.4 else -0.4), o = o, len = 2 * math.sqrt(math.max(0, (R_ or 0/0) * (R_ or 0/0) - o * o)) * 1.1})
		end
		return out
	end

	-- ---------- the mark ----------
	-- Where it's going, (x, y), the sphere's radius R; k 0..1 through the stance: a ring closing in, its ticks, the middle.
	M.drawJcMark = function(self, ctx, x, y, R_, k, t)
		M.lit(nil, ctx, function(_)
				local r = (R_ or 0/0) * (1.7 - 0.7 * (k or 0/0))
				local a = 0.35 + 0.55 * (k or 0/0)
				ctx.globalAlpha = a
				ctx.fillStyle = M.C.cyan
				for j = 0, 7 do
					local a0 = (t or 0/0) * 3 + j * 3.141592653589793 / 4
					M_arena_pixfx.pixArc(nil, ctx, x, y, r, r, 0, a0, a0 + 0.42)
				end
				ctx.fillStyle = M.C.blue
				M_arena_pixfx.pixArc(nil, ctx, x, y, r * 0.75, r * 0.75, 0, -(t or 0/0) * 4, -(t or 0/0) * 4 + 4.39822971502571)
				ctx.fillStyle = M.C.pale
				for j = 0, 3 do
					local a0 = j * 3.141592653589793 / 2 + 0.7853981633974483
					local c = math.cos(a0)
					local s = math.sin(a0)
					M_arena_pixfx.pixLine(nil, ctx, (x or 0/0) + c * (r + 2), (y or 0/0) + s * (r + 2), (x or 0/0) + c * (r + 7), (y or 0/0) + s * (r + 7))
				end
				ctx.fillStyle = M.C.core
				ctx:fillRect(math.floor((x or 0/0) + 0.5) - 3, math.floor((y or 0/0) + 0.5), 7, 1)
				ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5) - 3, 1, 7)
				ctx.globalAlpha = 1
			end)
	end

	M.jcSphere = function(self, ctx, x, y, R_, open, t, seed)
		local r = math.max(2, (R_ or 0/0) * math.min(1, (open or 0/0)))
		local cx = math.floor((x or 0/0) + 0.5)
		local cy = math.floor((y or 0/0) + 0.5)
		local ri = math.ceil(r)
		-- gone dark and blue inside, flecked
		for j = -ri, ri do
			local w = math.floor(math.sqrt(math.max(0, r * r - j * j)) + 0.5)
			if w <= 0 then
				continue
			end
			ctx.fillStyle = "rgba(8, 18, 60, 0.55)"
			ctx:fillRect(cx - w, cy + j, w * 2, 1)
			for i = -w, w - 1e-9 do
				local by = M.BAYER[JS.band(cy + j, 3) * 4 + JS.band(cx + i, 3)]
				local d = JS.hypot(i, j) / r
				local n = M.hash(nil, i + math.floor((t or 0/0) * 30), j, seed)
				if (n or 0/0) > 0.985 then
					ctx.fillStyle = M.C.pale
					ctx:fillRect(cx + i, cy + j, 1, 1)
				elseif d > 0.82 and (by or 0/0) < (d - 0.82) * 4 then
					ctx.fillStyle = M.C.navy
					ctx:fillRect(cx + i, cy + j, 1, 1)
				elseif (n or 0/0) < 0.04 then
					ctx.fillStyle = M.C.void
					ctx:fillRect(cx + i, cy + j, 1, 1)
				end
			end
		end
		M.lit(nil, ctx, function(_)
				-- the rim: cyan, broken, jittering
				for j = 0, 9 do
					local a0 = j / 10 * 3.141592653589793 * 2 + (t or 0/0) * 1.5
					local jit = ((M.hash(nil, j, math.floor((t or 0/0) * 20), seed) or 0/0) - 0.5) * 2
					ctx.fillStyle = (if JS.truthy(math.fmod(j, 3)) then M.C.cyan else M.C.pale)
					M_arena_pixfx.pixArc(nil, ctx, cx, cy, r + jit, r + jit, 0, a0, a0 + 0.5)
				end
				ctx.globalAlpha = 0.5
				ctx.fillStyle = M.C.blue
				M_arena_pixfx.pixArc(nil, ctx, cx, cy, r + 3, r + 3, 0, -(t or 0/0) * 2, -(t or 0/0) * 2 + 3.7699111843077517)
				ctx.globalAlpha = 1
			end)
	end

	M.drawJcSphere = function(self, ctx, x, y, R_, open, t, seed, cuts)
		local r = math.max(2, (R_ or 0/0) * math.min(1, (open or 0/0)))
		local cx = math.floor((x or 0/0) + 0.5)
		local cy = math.floor((y or 0/0) + 0.5)
		local ri = math.ceil(r)
		M.jcSphere(nil, ctx, x, y, R_, open, t, seed)
		M.lit(nil, ctx, function(_)
				-- the cuts across it
				for _, q in JS.of(cuts) do
					local LIFE = 0.3
					if (q.t or 0/0) < 0 then
						continue
					end
					local ux = math.cos((q.a or 0/0))
					local uy = math.sin((q.a or 0/0))
					local nx = -uy
					local ny = ux
					local half = (q.len or 0/0) / 2
					if (q.t or 0/0) > LIFE then
						-- what it leaves: a crack across it, faint, flickering - the whole sphere crazed like glass by the end
						local ax = ((x or 0/0) + nx * (q.o or 0/0) or 0/0) - ux * half * 0.92
						local ay = ((y or 0/0) + ny * (q.o or 0/0) or 0/0) - uy * half * 0.92
						ctx.globalAlpha = 0.3 + 0.2 * math.sin((t or 0/0) * 25 + (q.a or 0/0) * 9)
						ctx.fillStyle = M.C.pale
						M_arena_pixfx.pixLine(nil, ctx, ax, ay, ax + ux * (q.len or 0/0) * 0.92, ay + uy * (q.len or 0/0) * 0.92)
						continue
					end
					local grow = math.min(1, (q.t or 0/0) / 0.035)
					local fade = 1 - math.max(0, (q.t or 0/0) - 0.06) / (LIFE - 0.06)
					local ax = ((x or 0/0) + nx * (q.o or 0/0) or 0/0) - ux * half
					local ay = ((y or 0/0) + ny * (q.o or 0/0) or 0/0) - uy * half
					local bx = ax + ux * (q.len or 0/0) * grow
					local by = ay + uy * (q.len or 0/0) * grow
					ctx.globalAlpha = fade
					if (q.t or 0/0) < 0.09 then
						ctx.fillStyle = M.C.cyan
						M_arena_pixfx.pixLine(nil, ctx, ax + nx, ay + ny, bx + nx, by + ny)
						M_arena_pixfx.pixLine(nil, ctx, ax - nx, ay - ny, bx - nx, by - ny)
					end
					ctx.fillStyle = (if (q.t or 0/0) < 0.09 then M.C.core else M.C.pale)
					M_arena_pixfx.pixLine(nil, ctx, ax, ay, bx, by)
					-- sparks thrown off where it comes out
					if (q.t or 0/0) < 0.06 then
						for s = 0, 3 do
							local d = 2 + (M.hash(nil, s, (q.a or 0/0) * 10) or 0/0) * 8
							local side = (if JS.truthy(math.fmod(s, 2)) then 1 else -1)
							ctx.fillStyle = M.C.pale
							ctx:fillRect(math.floor(bx + ux * d + nx * side * (M.hash(nil, s, 3) or 0/0) * 4 + 0.5), math.floor(by + uy * d + ny * side * (M.hash(nil, s, 3) or 0/0) * 4 + 0.5), 1, 1)
						end
					end
				end
				ctx.globalAlpha = 1
			end)
		M_arena_pixfx.glowAt(nil, ctx, x, y, r * 1.6, JS.arr({[0] = JS.arr({[0] = 0, "rgba(60, 140, 255, 0.18)", length = 2}), (JS.arr({[0] = 1, "rgba(40, 90, 255, 0)", length = 2})), length = 2}))
	end

	-- All round you as it cuts: rings of wind turning about the body at (x, y), leaning this way and that; the cuts in it -
	-- one each cut (n of them, one every `every`; since: how long it's been cutting), a crescent of white and cyan slashed
	-- round you somewhere and gone in a moment; and flecks of the wind thrown off, spiralling out.
	M.drawJcWind = function(self, ctx, x, y, since, t, seed, n, every, until_)
		-- (the rings: up at once, held while it cuts, fading slowly after `until`)
		local fade = math.min(1, (since or 0/0) / 0.06) * math.max(0, math.min(1, 1 - ((since or 0/0) - (until_ or 0/0)) / 0.6))
		M.lit(nil, ctx, function(_)
				for j = 0, 2 do
					local rx = 20 + j * 7
					local ry = 6 + j * 2.5
					local tilt = (j - 1) * 0.3
					local spin = (t or 0/0) * (13 - j * 3) * (if JS.truthy(math.fmod(j, 2)) then -1 else 1) + (seed or 0/0)
					ctx.globalAlpha = (0.55 - j * 0.12) * fade
					ctx.fillStyle = (if j == 0 then M.C.pale else M.C.cyan)
					for d = 0, 3 do
						local a0 = (spin or 0/0) + d * 1.57
						M_arena_pixfx.pixArc(nil, ctx, x, y, rx, ry, tilt, a0, (a0 or 0/0) + 0.75)
					end
				end
				for i = 0, (n or 0/0) - 1e-9 do
					local age = (since or 0/0) - i * (every or 0/0)
					local LIFE = 0.7
					if age < 0 or age >= LIFE then
						continue
					end
					local phi = (M.hash(nil, i, seed, 5) or 0/0) * 3.141592653589793 * 2
					local r = 15 + (M.hash(nil, i, seed, 6) or 0/0) * 13
					local tilt = ((M.hash(nil, i, 7) or 0/0) - 0.5) * 1.4
					local ry = r * (0.3 + 0.3 * (M.hash(nil, i, 8) or 0/0))
					local grow = math.min(1, age / 0.035)
					local a0 = phi - 1.2
					local a1 = a0 + 2.4 * grow
					ctx.globalAlpha = (1 - age / LIFE) ^ 1.6
					for j = 0, 2 do
						ctx.fillStyle = (if j == 0 then M.C.core else (if j == 1 then M.C.pale else M.C.cyan))
						M_arena_pixfx.pixArc(nil, ctx, x, y, r - j * 1.5, ry - j * 0.6, tilt, a0 + j * 0.15, a1 - j * 0.1)
					end
				end
				for i = 0, 25 do
					local ph = math.fmod(((t or 0/0) * 1.6 + (M.hash(nil, i, seed, 9) or 0/0) or 0/0), 1)
					local a = (M.hash(nil, i, 10) or 0/0) * 3.141592653589793 * 2 + ph * 3.5
					local d = 10 + ph * 40
					local px = (x or 0/0) + math.cos(a) * d
					local py = (y or 0/0) + math.sin(a) * d * 0.45
					ctx.globalAlpha = (1 - ph) * 0.8 * fade
					ctx.fillStyle = (if (M.hash(nil, i, 11) or 0/0) > 0.5 then M.C.pale else M.C.cyan)
					ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor((py or 0/0) + 0.5), 2, 1)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- The ring the blade's point leaves as it spins: its points newest first, each with its age k (0..1), fading off behind.
	M.drawJcTrail = function(self, ctx, tips)
		M.lit(nil, ctx, function(_)
				for j = 0, (JS.len(tips) or 0/0) - 1 - 1e-9 do
					local k = tips[j].k
					if JS.hypot((tips[j + 1].x or 0/0) - (tips[j].x or 0/0), (tips[j + 1].y or 0/0) - (tips[j].y or 0/0)) > 30 then
						continue
					end
					ctx.globalAlpha = (1 - (k or 0/0)) ^ 1.4 * 0.95
					ctx.fillStyle = (if (k or 0/0) < 0.12 then M.C.core else (if (k or 0/0) < 0.45 then M.C.pale else M.C.cyan))
					M_arena_pixfx.pixLine(nil, ctx, tips[j].x, tips[j].y, tips[j + 1].x, tips[j + 1].y)
					if (k or 0/0) < 0.35 then
						ctx.fillStyle = M.C.cyan
						M_arena_pixfx.pixLine(nil, ctx, (tips[j].x or 0/0) * 0.92 + (tips[j + 1].x or 0/0) * 0.08, (tips[j].y or 0/0) + 1, tips[j + 1].x, (tips[j + 1].y or 0/0) + 1)
					end
				end
				ctx.globalAlpha = 1
			end)
	end

	-- Snapped shut, at the scabbard's mouth (hx, hy): a sharp star of light and a ring off it, k 0..1 as it goes.
	M.drawJcShut = function(self, ctx, hx, hy, face, k, t)
		if (k or 0/0) >= 1 or (k or 0/0) < 0 then
			return
		end
		M_arena_pixfx.glowAt(nil, ctx, hx, hy, 10 + 20 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(220, 245, 255, " .. JS.str(0.7 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(90, 190, 255, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				local L = math.floor(3 + 9 * (1 - (k or 0/0)) * math.min(1, (k or 0/0) * 8) + 0.5)
				local x = math.floor((hx or 0/0) + 0.5)
				local y = math.floor((hy or 0/0) + 0.5)
				ctx.globalAlpha = 1 - (k or 0/0)
				ctx.fillStyle = M.C.core
				ctx:fillRect(x - L, y, L * 2 + 1, 1)
				ctx:fillRect(x, y - math.floor(L * 0.6 + 0.5), 1, math.floor(L * 1.2 + 0.5) + 1)
				ctx.fillStyle = M.C.cyan
				M_arena_pixfx.pixArc(nil, ctx, hx, hy, 3 + 16 * (k or 0/0), 2 + 7 * (k or 0/0), 0, 0, 6.283185307179586)
				ctx.globalAlpha = 1
			end)
	end

	-- The stance's air: a cyan glint at the scabbard's mouth (hx, hy), and wisps of blue rising off the body at (x, y).
	M.drawJcAura = function(self, ctx, x, y, hx, hy, k, t, seed)
		M.lit(nil, ctx, function(_)
				for i = 0, 8 + (k or 0/0) * 10 - 1e-9 do
					local ph = math.fmod(((t or 0/0) * (1.1 + (M.hash(nil, i, 1) or 0/0) or 0/0) + (M.hash(nil, i, seed, 2) or 0/0) or 0/0), 1)
					local sx = ((x or 0/0) + ((M.hash(nil, i, 3) or 0/0) - 0.5) * 14 or 0/0) + math.sin((t or 0/0) * 5 + i) * 1.5
					local sy = (y or 0/0) - 2 - ph * 30
					ctx.globalAlpha = (1 - ph) * 0.6 * (k or 0/0)
					ctx.fillStyle = (if (M.hash(nil, i, 4) or 0/0) > 0.5 then M.C.cyan else M.C.blue)
					ctx:fillRect(math.floor((sx or 0/0) + 0.5), math.floor(sy + 0.5), 1, 2)
				end
				local g = (if math.sin((t or 0/0) * 22) > 0 then 3 else 2)
				ctx.globalAlpha = 0.5 + 0.5 * (k or 0/0)
				ctx.fillStyle = M.C.pale
				ctx:fillRect(math.floor((hx or 0/0) + 0.5) - g, math.floor((hy or 0/0) + 0.5), g * 2 + 1, 1)
				ctx:fillRect(math.floor((hx or 0/0) + 0.5), math.floor((hy or 0/0) + 0.5) - g, 1, g * 2 + 1)
				ctx.globalAlpha = 1
			end)
	end

	-- ---------- the break ----------
	-- The sphere at (x, y), radius R, breaking: k 0..1 through it. Shards of it flung out and falling, turning, fading;
	-- a flash, and a ring of white going out.
	M.tri = function(self, ctx, ax, ay, bx, by, cx, cy)
		-- (a triangle filled a row of pixels at a time)
		local ys = JS.arr({[0] = ay, by, cy, length = 3})
		local y0 = math.floor(G.Math:min(JS.unpack(ys)) + 0.5)
		local y1 = math.floor(G.Math:max(JS.unpack(ys)) + 0.5)
		local E = JS.arr({[0] = JS.arr({[0] = ax, ay, bx, by, length = 4}), JS.arr({[0] = bx, by, cx, cy, length = 4}), (JS.arr({[0] = cx, cy, ax, ay, length = 4})), length = 3})
		for y = y0, y1 do
			local lo = math.huge
			local hi = -(math.huge or 0/0)
			for _, _v in JS.nextItem, E, -1 do
				local x0, yA, x1, yB = _v[0], _v[1], _v[2], _v[3]
				if y < math.min((yA or 0/0), (yB or 0/0)) - 0.5 or y > math.max((yA or 0/0), (yB or 0/0)) + 0.5 or yA == yB then
					continue
				end
				local k = math.max(0, math.min(1, (y - (yA or 0/0)) / ((yB or 0/0) - (yA or 0/0))))
				local xx = (x0 or 0/0) + ((x1 or 0/0) - (x0 or 0/0)) * k
				lo = math.min((lo or 0/0), (xx or 0/0))
				hi = math.max(hi, (xx or 0/0))
			end
			if (lo or 0/0) <= hi then
				ctx:fillRect(math.floor((lo or 0/0) + 0.5), y, math.max(1, math.floor(hi + 0.5) - math.floor((lo or 0/0) + 0.5) + 1), 1)
			end
		end
	end

	M.drawJcShatter = function(self, ctx, x, y, R_, k, t, seed)
		local T = (k or 0/0) * 0.7
		M_arena_pixfx.glowAt(nil, ctx, x, y, (R_ or 0/0) * (1.2 + 2 * (k or 0/0)), JS.arr({[0] = JS.arr({[0] = 0, "rgba(230, 250, 255, " .. JS.str(0.8 * (1 - (k or 0/0)) ^ 2) .. ")", length = 2}), JS.arr({[0] = 0.4, "rgba(90, 190, 255, " .. JS.str(0.4 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 90, 255, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				-- the ring going out, and white streaks flung out from the middle
				ctx.globalAlpha = math.max(0, 1 - (k or 0/0) * 1.6)
				ctx.fillStyle = M.C.core
				M_arena_pixfx.pixArc(nil, ctx, x, y, (R_ or 0/0) + (k or 0/0) * 70, (R_ or 0/0) + (k or 0/0) * 70, 0, 0, 6.283185307179586)
				ctx.fillStyle = M.C.cyan
				M_arena_pixfx.pixArc(nil, ctx, x, y, (R_ or 0/0) * 0.8 + (k or 0/0) * 50, (R_ or 0/0) * 0.8 + (k or 0/0) * 50, 0, 0, 6.283185307179586)
				for i = 0, 15 do
					local a = (M.hash(nil, i, seed) or 0/0) * 3.141592653589793 * 2
					local d0 = (R_ or 0/0) * 0.3 + (k or 0/0) * (R_ or 0/0) * 1.6
					local d1 = d0 + 10 + 16 * (M.hash(nil, i, 2) or 0/0)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.C.pale else M.C.core)
					M_arena_pixfx.pixLine(nil, ctx, (x or 0/0) + math.cos(a) * d0, (y or 0/0) + math.sin(a) * d0, (x or 0/0) + math.cos(a) * d1, (y or 0/0) + math.sin(a) * d1)
				end
				ctx.globalAlpha = 1
			end)
		-- the shards
		for i = 0, 25 do
			local a = (M.hash(nil, i, seed, 1) or 0/0) * 3.141592653589793 * 2
			local d = math.sqrt((M.hash(nil, i, seed, 2) or 0/0)) * (R_ or 0/0) * 0.9
			local sp = 70 + 150 * (M.hash(nil, i, 3) or 0/0)
			local px = (x or 0/0) + math.cos(a) * (d + sp * T)
			local py = ((y or 0/0) + math.sin(a) * (d + sp * T) or 0/0) + 160 * T * T
			local size = 3 + (M.hash(nil, i, 4) or 0/0) * 6
			local rot = (M.hash(nil, i, 5) or 0/0) * 6 + T * (6 + (M.hash(nil, i, 6) or 0/0) * 10) * (if JS.truthy(math.fmod(i, 2)) then 1 else -1)
			local pts = (JS.arr({[0] = 0, 1, 2, length = 3})):map(function(_, j)
						local q = rot + (j or 0/0) * 2.1 + (M.hash(nil, i, (j or 0/0) + 7) or 0/0) * 0.8
						local s = size * (0.6 + 0.4 * (M.hash(nil, i, (j or 0/0) + 10) or 0/0))
						return JS.arr({[0] = (px or 0/0) + math.cos(q) * s, (py or 0/0) + math.sin(q) * s * 0.8, length = 2})
					end)
			ctx.globalAlpha = math.max(0, 1 - (k or 0/0) * (k or 0/0))
			ctx.fillStyle = (if math.fmod(i, 3) == 0 then "rgba(20, 40, 110, 0.9)" else (if math.fmod(i, 3) == 1 then "rgba(90, 200, 255, 0.75)" else "rgba(190, 240, 255, 0.8)"))
			M.tri(nil, JS.unpack(JS.concat(JS.arr({[0] = ctx, length = 1}), pts[0], pts[1], pts[2])))
			ctx.fillStyle = M.C.core
			M_arena_pixfx.pixLine(nil, JS.unpack(JS.concat(JS.arr({[0] = ctx, length = 1}), pts[0], pts[1])))
			if math.sin((t or 0/0) * 20 + i * 3) > 0.6 then
				ctx:fillRect(math.floor((pts[2][0] or 0/0) + 0.5), math.floor((pts[2][1] or 0/0) + 0.5), 1, 1)
			end
		end
		ctx.globalAlpha = 1
	end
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
	M.C = JS.ordered({void = "#060a1e", navy = "#14245a", blue = "#2a5ad8", cyan = "#5ad8ff", pale = "#bff4ff", core = "#ffffff"}, {"void", "navy", "blue", "cyan", "pale", "core"})
	M.JC_SHARDS = 26
	-- ---------- the cut sphere ----------
	-- The sphere at (x, y), radius R, open (k 0..1 how far it's come: it opens fast), the cuts across it: each { t (its
	-- age), a (across at), o (off the middle), len }.
	M.grab = nil
	M.grabG = nil
end
return hoist, run
end
