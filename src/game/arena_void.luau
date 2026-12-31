-- arena/void.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/void.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	M.drawVoidGlitter = function(self, ctx, o, t, fade)
		local seed = (if o.seed ~= nil then o.seed else 0)
		local ux = math.cos((o.a or 0/0))
		local uy = math.sin((o.a or 0/0))
		local len = JS.hypot((o.x or 0/0) - (o.x0 or 0/0), (o.y or 0/0) - (o.y0 or 0/0))
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		-- down the beam: crosses twinkling on and off, a few at a time, more near the orb
		for i = 0, 39 do
			local s = len * math.sqrt((M.gh(nil, i, 1, seed) or 0/0))
			local q = ((M.gh(nil, i, 2, seed) or 0/0) - 0.5) * 34
			local tw = math.sin((t or 0/0) * (12 + 10 * (M.gh(nil, i, 3) or 0/0)) + i * 2.3)
			if tw < 0.2 then
				continue
			end
			local x = math.floor(((o.x0 or 0/0) + ux * s or 0/0) - uy * q + 0.5)
			local y = math.floor((((o.y0 or 0/0) + uy * s or 0/0) + ux * q or 0/0) + 0.5)
			local L = (if tw > 0.8 then 2 else 1)
			ctx.globalAlpha = (fade or 0/0) * (0.4 + 0.6 * tw)
			ctx.fillStyle = (if math.fmod(i, 3) == 0 then "#ffffff" else (if math.fmod(i, 3) == 1 then "#ff9ae8" else "#c89aff"))
			ctx:fillRect(x - L, y, L * 2 + 1, 1)
			ctx:fillRect(x, y - L, 1, L * 2 + 1)
		end
		if (o.done or 0/0) < 0 then
			-- motes round the orb on a tilted ring
			for i = 0, 23 do
				local a = (M.gh(nil, i, 4, seed) or 0/0) * 6.283 + (t or 0/0) * (5 + 3 * (M.gh(nil, i, 5) or 0/0))
				local rr = 20 + 8 * (M.gh(nil, i, 6) or 0/0)
				local near = math.sin(a) > 0
				ctx.globalAlpha = (if near then 1 else 0.4)
				ctx.fillStyle = (if near then "#ffffff" else "#b060ff")
				ctx:fillRect(math.floor(((o.x or 0/0) + math.cos(a) * rr or 0/0) + 0.5), math.floor(((o.y or 0/0) + math.sin(a) * rr * 0.35 or 0/0) - math.cos(a) * rr * 0.2 + 0.5), (if near then 2 else 1), 1)
			end
			-- rings thrown off it
			for j = 0, 2 do
				local ph = math.fmod((t or 0/0) * 2.4 + j / 3, 1)
				ctx.globalAlpha = (1 - ph) * 0.8
				ctx.fillStyle = (if JS.truthy(math.fmod(j, 2)) then "#e0b0ff" else "#ff9ae8")
				M_arena_pixfx.pixArc(nil, ctx, o.x, o.y, 16 + ph * 26, 16 + ph * 26, 0, 0, 6.283185307179586)
			end
		end
		ctx:restore()
	end

	-- An orb of radius R at (x, y) in palette P (one of ORB); t: time, for the turning.
	M.drawOrb = function(self, ctx, x, y, R_, P_, t)
		if (R_ or 0/0) <= 0.3 then
			return
		end
		local cx = math.floor((x or 0/0) + 0.5)
		local cy = math.floor((y or 0/0) + 0.5)
		local box = math.ceil(((R_ or 0/0) + 3 or 0/0))
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		local gr = ctx:createRadialGradient(cx, cy, 0, cx, cy, (R_ or 0/0) * 3.2)
		gr:addColorStop(0, "rgba(" .. JS.str(P_.glow) .. ", 0.55)")
		gr:addColorStop(0.45, "rgba(" .. JS.str(P_.glow) .. ", 0.22)")
		gr:addColorStop(1, "rgba(" .. JS.str(P_.glow) .. ", 0)")
		ctx.fillStyle = gr
		ctx:fillRect(cx - (R_ or 0/0) * 3.2, cy - (R_ or 0/0) * 3.2, (R_ or 0/0) * 6.4, (R_ or 0/0) * 6.4)
		ctx:restore()
		for j = -box, box do
			for i = -box, box do
				local d = JS.hypot(i, j)
				if d > ((R_ or 0/0) + 1.3 or 0/0) then
					continue
				end
				local a = math.atan2(j, i)
				local lit = math.cos(a - (t or 0/0) * 7) > 0.55
				local col
				if d <= (R_ or 0/0) - 1.6 then
					col = (if d > (R_ or 0/0) - 2.8 and lit then P_.rim else P_.core)
				elseif d <= (R_ or 0/0) then
					col = (if lit then P_.hi else P_.rim)
				else
					ctx.globalAlpha = 0.75
					col = P_.hi
				end
				ctx.fillStyle = col
				ctx:fillRect(cx + i, cy + j, 1, 1)
				ctx.globalAlpha = 1
			end
		end
		-- motes spiralling in
		ctx.fillStyle = P_.hi
		for k = 0, 7 do
			local ph = math.fmod((t or 0/0) * 1.8 + k / 8, 1)
			local ang = (t or 0/0) * 6 + k * 0.785 + ph * 3
			local r = ((R_ or 0/0) + 2 or 0/0) + (1 - ph) * (R_ or 0/0) * 0.9
			ctx.globalAlpha = ph
			ctx:fillRect(math.floor(cx + math.cos(ang) * (r or 0/0) + 0.5), math.floor(cy + math.sin(ang) * (r or 0/0) + 0.5), 1, 1)
		end
		ctx.globalAlpha = 1
	end

	-- Lightning crackling round an orb: n bolts, re-formed many times a second
	-- and flickering on and off - some arcing tight over its surface, some forking
	-- out into the air. Each a one-pixel white-lavender line with a soft purple
	-- glow round it (added on, so it lights what it's over).
	M.drawBolts = function(self, ctx, x, y, R_, n, t, reach)
		if reach == nil then
			reach = 14
		end
		local jag
		local r = M.rng(nil, math.floor((t or 0/0) * 18) * 7919 + math.floor((x or 0/0) * 0.1 + 0.5) * 31)
		-- a jagged line from a to b: its middle pushed off to one side, then each half the same, and again
		jag = function(_, a, b, depth)
				if depth == 0 then
					return JS.arr({[0] = a, b, length = 2})
				end
				local mx = (JS.add(a[0], b[0]) or 0/0) / 2
				local my = (JS.add(a[1], b[1]) or 0/0) / 2
				local len
				do
					local _t1 = JS.hypot((b[0] or 0/0) - (a[0] or 0/0), (b[1] or 0/0) - (a[1] or 0/0))
					len = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
				end
				local off = ((r(nil) or 0/0) - 0.5) * len * 0.45
				local m = JS.arr({[0] = mx - ((b[1] or 0/0) - (a[1] or 0/0)) / len * off, my + ((b[0] or 0/0) - (a[0] or 0/0)) / len * off, length = 2})
				return JS.concat(JS.S.slice(jag(nil, a, m, (depth or 0/0) - 1), 0, -1), jag(nil, m, b, (depth or 0/0) - 1))
			end
		local bolts = JS.arr({length = 0})
		for b = 0, (n or 0/0) - 1e-9 do
			if (r(nil) or 0/0) < 0.22 then
				continue
			end
			local a0 = (r(nil) or 0/0) * 3.141592653589793 * 2
			if (r(nil) or 0/0) < 0.5 then
				-- an arc over the surface
				local span = 0.6 + (r(nil) or 0/0) * 0.9
				local rr = ((R_ or 0/0) + 1 or 0/0) + (r(nil) or 0/0) * 2
				local pts = JS.arr({length = 0})
				for k = 0, 6 do
					local a = a0 + span * k / 6
					local d = (rr or 0/0) + (if JS.truthy(math.fmod(k, 2)) then 1 else -0.5) * (0.5 + (r(nil) or 0/0) * 1.5)
					pts:push(JS.arr({[0] = (x or 0/0) + math.cos(a) * (d or 0/0), ((y or 0/0) + math.sin(a) * (d or 0/0)), length = 2}))
				end
				bolts:push(pts)
			else
				-- a fork reaching out, with a branch off it
				local s0 = JS.arr({[0] = (x or 0/0) + math.cos(a0) * (R_ or 0/0), ((y or 0/0) + math.sin(a0) * (R_ or 0/0)), length = 2})
				local len = (reach or 0/0) * (0.6 + (r(nil) or 0/0) * 0.5)
				local a1 = a0 + ((r(nil) or 0/0) - 0.5) * 0.6
				local end_ = JS.arr({[0] = (s0[0] or 0/0) + math.cos(a1) * len, (s0[1] or 0/0) + math.sin(a1) * len, length = 2})
				local main = jag(nil, s0, end_, 3)
				bolts:push(main)
				local at = main[3 + math.floor((r(nil) or 0/0) * 3)]
				local a2 = a1 + (if (r(nil) or 0/0) < 0.5 then -1 else 1) * (0.5 + (r(nil) or 0/0) * 0.5)
				local bl = len * 0.45
				bolts:push(jag(nil, at, JS.arr({[0] = (at[0] or 0/0) + math.cos(a2) * bl, (at[1] or 0/0) + math.sin(a2) * bl, length = 2}), 2))
			end
		end
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		ctx.lineJoin = "round"
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 4, "rgba(150, 60, 255, 0.22)", length = 2}), (JS.arr({[0] = 2, "rgba(200, 140, 255, 0.4)", length = 2})), length = 2}), -1 do
			local w, col = _v[0], _v[1]
			ctx.strokeStyle = col
			ctx.lineWidth = w
			for _, pts in JS.nextItem, bolts, -1 do
				ctx:beginPath()
				ctx:moveTo(pts[0][0], pts[0][1])
				for _, p in JS.of(JS.S.slice(pts, 1)) do
					ctx:lineTo(p[0], p[1])
				end
				ctx:stroke()
			end
		end
		ctx:restore()
		do
			for _, pts in JS.nextItem, bolts, -1 do
				do
					for s = 1, (JS.len(pts) or 0/0) - 1 do
						local x0, y0
						do
							local _t1 = JS.iterable(pts[s - 1])
							x0 = _t1[0]
							y0 = _t1[1]
						end
						local x1, y1
						do
							local _t2 = JS.iterable(pts[s])
							x1 = _t2[0]
							y1 = _t2[1]
						end
						local m = math.max(1, math.ceil(JS.hypot((x1 or 0/0) - (x0 or 0/0), (y1 or 0/0) - (y0 or 0/0))))
						ctx.fillStyle = (if s < (JS.len(pts) or 0/0) / 2 then "#ffffff" else "#e6d0ff")
						for k = 0, m do
							ctx:fillRect(math.floor(((x0 or 0/0) + ((x1 or 0/0) - (x0 or 0/0)) * k / m or 0/0) + 0.5), math.floor(((y0 or 0/0) + ((y1 or 0/0) - (y0 or 0/0)) * k / m or 0/0) + 0.5), 1, 1)
						end
					end
				end
			end
		end
	end

	M.drawVoidHole = function(self, ctx, gl, x, y, R_, t, seed, cache)
		if seed == nil then
			seed = 0
		end
		if cache == nil then
			cache = nil
		end
		if (R_ or 0/0) <= 0.5 then
			return
		end
		M_arena_pixfx.glowAt(nil, gl, x, y, (R_ or 0/0) * 3.4, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 240, 255, 0.55)", length = 2}), JS.arr({[0] = 0.25, "rgba(200, 120, 255, 0.35)", length = 2}), JS.arr({[0] = 0.6, "rgba(140, 60, 240, 0.14)", length = 2}), (JS.arr({[0] = 1, "rgba(90, 20, 200, 0)", length = 2})), length = 4}))
		t = math.floor((t or 0/0) * 20) / 20
		local size = math.ceil((R_ or 0/0) * 5.4)
		M_arena_pixfx.drawPixels(nil, ctx, x, y, size, M.PURPLE, function(_, g)
				local step = 0.5
				local tick = math.floor((t or 0/0) * 20)
				local lim = math.floor(((R_ or 0/0) + 1 or 0/0) / step) * step
				-- the rays: a few long ones bursting out past its edge, flickering
				for i = 0, 8 do
					if (M.ih(nil, i + tick * 3, 7) or 0/0) < 0.3 then
						continue
					end
					local a = (M.ih(nil, i, 11 + math.floor((t or 0/0) * 4)) or 0/0) * 3.141592653589793 * 2 + (t or 0/0) * 0.6
					local len = (R_ or 0/0) * (1.4 + (M.ih(nil, i, tick) or 0/0) * 1.3)
					g.strokeStyle = (if JS.truthy(math.fmod(i, 3)) then "#d8a8ff" else "#ffffff")
					g.lineWidth = 0.6 + (M.ih(nil, i, 5) or 0/0) * 0.6
					g:beginPath()
					g:moveTo(math.cos(a) * (R_ or 0/0) * 0.3, math.sin(a) * (R_ or 0/0) * 0.3)
					g:lineTo(math.cos(a) * len, math.sin(a) * len)
					g:stroke()
				end
				-- the sphere, pixel by pixel
				do
					local py = -lim
					while py <= lim do
						do
							do
								local px = -lim
								while px <= lim do
									do
										local r = JS.hypot(px, py)
										local d = r / (R_ or 0/0)
										if d > 1 then
											px = px + step
											continue
										end
										local th = math.atan2(py, px)
										local core = (math.max(0, 1 - d)) ^ 1.1 * 1.4
										local rim = math.max(0, 1 - math.abs(d - 0.93) / 0.08) * 0.32
										local rays = (math.max(0, math.sin(((th * 7 + (seed or 0/0) or 0/0) + (t or 0/0) * 1.5 or 0/0)))) ^ 12 * (1 - d) * 0.6
										local speck = (if (M.ih(nil, math.floor(px * 2 + 0.5) + tick * 131, math.floor(py * 2 + 0.5) + 17) or 0/0) > 0.975 then 0.5 else 0)
										g.fillStyle = M.heatCol(nil, 0.26 + core + rim + rays + speck - d * 0.08)
										g:fillRect(px, py, step, step)
									end
									px = px + step
								end
							end
						end
						py = py + step
					end
				end
			end, cache, JS.str(t) .. "|" .. JS.str(JS.S.toFixed(R_, 1)))
	end
end
local function run()
	-- Murasaki's glitter, over the orb `o` and the way it's come (fade 0..1: going out): sparks of pink, violet and white
	-- twinkling all down the beam, motes going round the orb on a tilted ring, rings of violet thrown off it now and then.
	M.gh = function(_, a, b, c)
			if c == nil then
				c = 0
			end
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	M.ORB = JS.ordered({red = JS.ordered({core = "#12000a", rim = "#ff2a3a", hi = "#ffb0b0", glow = "255, 60, 70"}, {"core", "rim", "hi", "glow"}), blue = JS.ordered({core = "#000a1c", rim = "#2a8aff", hi = "#b8e4ff", glow = "60, 150, 255"}, {"core", "rim", "hi", "glow"}), purple = JS.ordered({core = "#0c0018", rim = "#a43aff", hi = "#ecc8ff", glow = "170, 70, 255"}, {"core", "rim", "hi", "glow"})}, {"red", "blue", "purple"})
	-- a little seeded random, so lightning holds its shape for a frame or two
	M.rng = function(_, seed)
			return function(_)
				seed = JS.shr((seed or 0/0) * 1664525 + 1013904223, 0)
				return (seed or 0/0) / 4294967296
			end
		end
	-- ---------- the hollow purple ----------
	-- The purple, once red and blue have made it: a sphere of violet light of
	-- radius R at (x, y), in pixels (see pixfx.js) - deep purple through violet
	-- and lilac to a blaze of white at its heart, a bright rim round its edge,
	-- rays of white light bursting out from the middle and on past its edge,
	-- flickering, and specks of light glittering all through it. Drawn on ctx,
	-- its glow on gl. `cache`: an object of the caller's to keep its pixels in
	-- between (they're worked out 20 times a second).
	M.PURPLE = M_arena_pixfx.palette(nil, JS.arr({[0] = "#14042a", "#3a0f78", "#6a22c0", "#a24ef0", "#d8a8ff", "#f6eaff", "#ffffff", length = 7}))
	M.PHEAT = JS.arr({[0] = JS.arr({[0] = 0.86, "#ffffff", length = 2}), JS.arr({[0] = 0.72, "#f6eaff", length = 2}), JS.arr({[0] = 0.56, "#d8a8ff", length = 2}), JS.arr({[0] = 0.4, "#a24ef0", length = 2}), JS.arr({[0] = 0.24, "#6a22c0", length = 2}), (JS.arr({[0] = 0.1, "#3a0f78", length = 2})), length = 6})
	M.heatCol = function(_, h)
			for _, _v in JS.nextItem, M.PHEAT, -1 do
				local k, c = _v[0], _v[1]
				if (h or 0/0) >= (k or 0/0) then
					return c
				end
			end
			return "#14042a"
		end
	M.ih = function(_, x, y)
			local h = JS.int(JS.imul((x or 0/0), 374761393) + JS.imul((y or 0/0), 668265263))
			h = JS.imul(JS.bxor(h, JS.shr(h, 13)), 1274126177)
			return JS.shr(JS.bxor(h, JS.shr(h, 16)), 0) / 4294967296
		end
end
return hoist, run
end
