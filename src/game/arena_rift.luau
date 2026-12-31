-- arena/rift.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/rift.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- One rift, its foot at (x, y). k: 0 .. 1 opened; fade: going.
	M.drawRiftPortal = function(self, ctx, x, y, k, t, seed, fade)
		if fade == nil then
			fade = 1
		end
		local s = (M.ease(nil, k) or 0/0) * (fade or 0/0)
		local rx = 7 * s
		local ry = 15 * s
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) - 15 + 0.5)
		if ry < 1 then
			return
		end
		local tick = math.floor((t or 0/0) * 20)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 34 * s, JS.arr({[0] = JS.arr({[0] = 0, "rgba(170, 90, 255, " .. JS.str(0.45 * (fade or 0/0)) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(110, 50, 230, " .. JS.str(0.2 * (fade or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 20, 160, 0)", length = 2})), length = 3}))
		-- the black of it, and the stars in it
		ctx:save()
		ctx.globalAlpha = fade
		for dy = -math.floor(ry), math.floor(ry) do
			local w = math.floor(rx * math.sqrt(math.max(0, 1 - dy / ry * (dy / ry))) + 0.5)
			ctx.fillStyle = (if math.abs(dy) > ry * 0.7 then M.V.void else M.V.ink)
			ctx:fillRect(X - w, Y + dy, w * 2 + 1, 1)
		end
		ctx:restore()
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = fade
				for i = 0, 8 do
					local sx = ((M.hash(nil, i, 1, seed) or 0/0) - 0.5) * rx * 1.4
					local sy = ((M.hash(nil, i, 2, seed) or 0/0) - 0.5) * ry * 1.6 + math.sin((t or 0/0) * 1.5 + i) * 2
					local on = M.there(nil, (M.flow(nil, i, (t or 0/0) * 6, seed) or 0/0) - 0.2)
					if (on or 0/0) <= 0 then
						continue
					end
					ctx.globalAlpha = (fade or 0/0) * (on or 0/0)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.V.light else M.V.white)
					ctx:fillRect(math.floor(X + sx + 0.5), math.floor(Y + sy + 0.5), 1, 1)
				end
				ctx.globalAlpha = fade
				-- the rim: rings of light turning round it, one way and the other
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 1, 2.4, M.V.mid, 3, length = 5}), JS.arr({[0] = 1.15, 1.08, -1.8, M.V.pink, 2, length = 5}), (JS.arr({[0] = 0.75, 0.82, 3.2, M.V.light, 2, length = 5})), length = 3}), -1 do
					local kx, ky, sp, col, parts = _v[0], _v[1], _v[2], _v[3], _v[4]
					ctx.fillStyle = col
					for i = 0, (parts or 0/0) - 1e-9 do
						local a = (t or 0/0) * (sp or 0/0) + i * 3.141592653589793 * 2 / (parts or 0/0)
						M_arena_pixfx.pixArc(nil, ctx, X, Y, rx * (kx or 0/0), ry * (ky or 0/0), 0, a, a + 1.7)
					end
				end
				ctx.fillStyle = M.V.white
				M_arena_pixfx.pixArc(nil, ctx, X, Y, rx, ry, 0, (t or 0/0) * 4, (t or 0/0) * 4 + 0.5)
				-- sparks of it crackling off the rim
				for i = 0, 2 do
					local a = (M.hash(nil, tick, i, seed) or 0/0) * 6.28
					local sx = X + math.cos(a) * rx
					local sy = Y + math.sin(a) * ry
					local px = sx
					local py = sy
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.V.pink else M.V.light)
					for j = 1, 3 do
						local b = a + ((M.hash(nil, tick, i * 5 + j, seed) or 0/0) - 0.5) * 1.6
						local nx = px + math.cos(b) * 3
						local ny = py + math.sin(b) * 3
						M_arena_pixfx.pixLine(nil, ctx, px, py, nx, ny)
						px = nx
						py = ny
					end
				end
				-- motes drawn into it
				for i = 0, 13 do
					local ph = math.fmod((t or 0/0) * 1.2 + i / 14, 1)
					local a = i / 14 * 6.28 + (t or 0/0) * 2
					local d = (1 - ph) * 16 + 1
					ctx.globalAlpha = ph * (fade or 0/0)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.V.light else M.V.white)
					ctx:fillRect(math.floor(X + math.cos(a) * (rx + d) + 0.5), math.floor(Y + math.sin(a) * (ry + d * 0.8) + 0.5), 1, 1)
				end
			end)
	end

	-- The first rift before the other end's open: only a crack in the air, foot at (x, y) - a jagged split of light stood up
	-- on end, forks off it, light leaking out round it, widening and closing a little as it pulses. Nothing goes through
	-- yet. k: 0 .. 1 of it tearing.
	M.drawRiftCrack = function(self, ctx, x, y, k, t, seed)
		local X = math.floor((x or 0/0) + 0.5)
		local top = math.floor((y or 0/0) - 30 + 0.5)
		local tick = math.floor((t or 0/0) * 12)
		local grow = M.ease(nil, k)
		local H = 28 * (grow or 0/0)
		if H < 2 then
			return
		end
		M_arena_pixfx.glowAt(nil, ctx, X, math.floor((y or 0/0) - 15 + 0.5), 18, JS.arr({[0] = JS.arr({[0] = 0, "rgba(170, 90, 255, " .. JS.str(0.35 * (grow or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 20, 160, 0)", length = 2})), length = 2}))
		-- the split itself: a zigzag down from the top, a fixed shape that only shivers
		local pts = JS.arr({length = 0})
		for i = 0, 7 do
			local q = i / 7
			local jx = ((M.hash(nil, i, 1, seed) or 0/0) - 0.5) * 6 + ((M.hash(nil, i, tick, seed) or 0/0) - 0.5) * 1
			pts:push(JS.arr({[0] = X + jx * math.sin(q * 3.141592653589793), top + 2 + (30 - H) / 2 + q * H, length = 2}))
		end
		local wide = 0.5 + 0.5 * math.sin((t or 0/0) * 6)
		ctx:save()
		ctx.fillStyle = M.V.ink
		for i = 1, pts.length - 1 do
			for _, o in JS.nextItem, JS.arr({[0] = -1, 0, 1, length = 3}), -1 do
				M_arena_pixfx.pixLine(nil, ctx, (pts[i - 1][0] or 0/0) + (o or 0/0) * wide, pts[i - 1][1], (pts[i][0] or 0/0) + (o or 0/0) * wide, pts[i][1])
			end
		end
		ctx:restore()
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = grow
				for i = 1, pts.length - 1 do
					ctx.fillStyle = M.V.mid
					M_arena_pixfx.pixLine(nil, ctx, (pts[i - 1][0] or 0/0) - 1 - wide, pts[i - 1][1], (pts[i][0] or 0/0) - 1 - wide, pts[i][1])
					M_arena_pixfx.pixLine(nil, ctx, ((pts[i - 1][0] or 0/0) + 1 or 0/0) + wide, pts[i - 1][1], ((pts[i][0] or 0/0) + 1 or 0/0) + wide, pts[i][1])
					ctx.fillStyle = (if JS.truthy(math.fmod(i + tick, 3)) then M.V.light else M.V.white)
					M_arena_pixfx.pixLine(nil, ctx, pts[i - 1][0], pts[i - 1][1], pts[i][0], pts[i][1])
				end
				-- forks off it
				for i = 1, pts.length - 1 - 1e-9 do
					if (M.hash(nil, i, 3, seed) or 0/0) < 0.45 then
						continue
					end
					local side = (if (M.hash(nil, i, 4, seed) or 0/0) > 0.5 then 1 else -1)
					local len = 3 + (M.hash(nil, i, 5, seed) or 0/0) * 4
					ctx.fillStyle = M.V.pink
					M_arena_pixfx.pixLine(nil, ctx, pts[i][0], pts[i][1], (pts[i][0] or 0/0) + side * len, (pts[i][1] or 0/0) - len * 0.6)
				end
				-- light leaking out of it
				for i = 0, 9 do
					local ph = math.fmod(((t or 0/0) * 1.3 + (M.hash(nil, i, 6, seed) or 0/0) or 0/0), 1)
					local p = pts[math.floor((M.hash(nil, i, 7, seed) or 0/0) * pts.length)]
					local side = (if JS.truthy(math.fmod(i, 2)) then 1 else -1)
					ctx.globalAlpha = (1 - ph) * (grow or 0/0)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.V.light else M.V.white)
					ctx:fillRect(math.floor(((p[0] or 0/0) + side * (2 + ph * 8) or 0/0) + 0.5), math.floor((p[1] or 0/0) - ph * 4 + 0.5), 1, 1)
				end
			end)
	end

	-- The path between them: dots of violet, light running along it from the first rift to the second.
	M.drawRiftPath = function(self, ctx, path, t, fade)
		if fade == nil then
			fade = 1
		end
		if (JS.len(path) or 0/0) < 2 then
			return
		end
		local run = math.fmod((t or 0/0) * 40, ((JS.len(path) or 0/0) + 12 or 0/0))
		M.lit(nil, ctx, function(_)
				for i = 0, (JS.len(path) or 0/0) - 1 do
					local p = path[i]
					local d = math.abs(i - run)
					local hot = d < 4
					if not hot and JS.truthy(math.fmod(i, 2)) then
						continue
					end
					ctx.globalAlpha = (if hot then 1 - d / 4 else 0.6) * (fade or 0/0)
					ctx.fillStyle = (if hot then (if d < 1.5 then M.V.white else M.V.pink) else M.V.mid)
					ctx:fillRect(math.floor((p.x or 0/0) + 0.5), math.floor((p.y or 0/0) - 14 + 0.5), 1, 1)
				end
			end)
	end

	-- The one laying the rift, in the other place: a violet ghost of themselves, torn into slices that jump aside now and
	-- then, with the void coming off them. c: their own 64 px canvas (feet at 32, 50); mine: theirs to see (clearer).
	M.drawPhased = function(self, ctx, c, x, y, t, mine)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local tick = math.floor((t or 0/0) * 24)
		M_arena_pixfx.glowAt(nil, ctx, X, Y - 14, 26, JS.arr({[0] = JS.arr({[0] = 0, "rgba(160, 90, 255, " .. JS.str((if mine and mine ~= 0 and mine ~= "" then 0.3 else 0.2)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(80, 30, 200, 0)", length = 2})), length = 2}))
		ctx:save()
		for r = 0, 63, 2 do
			local off = (if (M.hash(nil, r, tick, 3) or 0/0) > 0.86 then math.floor(((M.hash(nil, r, tick, 4) or 0/0) - 0.5) * 8 + 0.5) else 0)
			ctx.globalAlpha = (if mine and mine ~= 0 and mine ~= "" then 0.75 else 0.5) * (0.75 + 0.25 * math.sin((t or 0/0) * 9 + r))
			ctx:drawImage(c, 0, r, 64, 2, X - 32 + off, Y - 50 + r, 64, 2)
		end
		ctx:restore()
		M.lit(nil, ctx, function(_)
				for i = 0, 11 do
					local ph = math.fmod(((t or 0/0) * 1.1 + (M.hash(nil, i, 1, 7) or 0/0) or 0/0), 1)
					local a = (M.hash(nil, i, 2, 7) or 0/0) * 6.28
					ctx.globalAlpha = (1 - ph) * 0.9
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.V.mid else M.V.pink)
					ctx:fillRect(math.floor(X + math.cos(a) * (6 + ph * 10) + 0.5), math.floor(Y - 14 + math.sin(a) * (10 + ph * 6) - ph * 8 + 0.5), 1, 1)
				end
			end)
	end

	-- Someone going through: a streak of light at (x, y), along trail (newest first).
	M.drawRiftTraveller = function(self, ctx, x, y, trail, t)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 20, JS.arr({[0] = JS.arr({[0] = 0, "rgba(230, 200, 255, 0.7)", length = 2}), JS.arr({[0] = 0.4, "rgba(160, 90, 255, 0.35)", length = 2}), (JS.arr({[0] = 1, "rgba(80, 30, 200, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				for i = 1, (JS.len(trail) or 0/0) - 1 do
					local a = trail[i - 1]
					local b = trail[i]
					local q = i / (JS.len(trail) or 0/0)
					ctx.globalAlpha = 1 - q
					ctx.fillStyle = (if q < 0.25 then M.V.white else (if q < 0.6 then M.V.pink else M.V.mid))
					M_arena_pixfx.pixLine(nil, ctx, a.x, a.y, b.x, b.y)
					if q < 0.5 then
						M_arena_pixfx.pixLine(nil, ctx, a.x, (a.y or 0/0) + 1, b.x, (b.y or 0/0) + 1)
						M_arena_pixfx.pixLine(nil, ctx, (a.x or 0/0) + 1, a.y, (b.x or 0/0) + 1, b.y)
					end
				end
				ctx.globalAlpha = 1
				ctx.fillStyle = M.V.white
				ctx:fillRect(X - 1, Y - 1, 3, 3)
				ctx.fillStyle = M.V.pink
				for i = 0, 5 do
					local a = (t or 0/0) * 9 + i * 3.141592653589793 / 3
					ctx:fillRect(math.floor(X + math.cos(a) * 4 + 0.5), math.floor(Y + math.sin(a) * 4 + 0.5), 1, 1)
				end
			end)
	end

	-- A rift opening or someone coming out of one: a ring going out, a flash. k: 0 .. 1.
	M.drawRiftBurst = function(self, ctx, x, y, k)
		local e = M.ease(nil, k)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 36 * (1 - (k or 0/0)) + 6, JS.arr({[0] = JS.arr({[0] = 0, "rgba(220, 180, 255, " .. JS.str(0.7 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(100, 40, 220, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 1 - (k or 0/0)
				ctx.fillStyle = M.V.white
				M_arena_pixfx.pixArc(nil, ctx, X, Y, 4 + (e or 0/0) * 24, 6 + (e or 0/0) * 30, 0, 0, 6.283185307179586)
				ctx.fillStyle = M.V.mid
				M_arena_pixfx.pixArc(nil, ctx, X, Y, 2 + (e or 0/0) * 14, 3 + (e or 0/0) * 18, 0, 0, 6.283185307179586)
				for i = 0, 7 do
					local a = i * 3.141592653589793 / 4 + 0.3
					local r0 = 4 + (e or 0/0) * 8
					local r1 = r0 + (if JS.truthy(math.fmod(i, 2)) then 6 else 12) * (1 - (k or 0/0) * 0.5)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.V.pink else M.V.light)
					M_arena_pixfx.pixLine(nil, ctx, X + math.cos(a) * r0, Y + math.sin(a) * r0 * 1.3, X + math.cos(a) * r1, Y + math.sin(a) * r1 * 1.3)
				end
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
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	M.ease = function(_, k) return 1 - (1 - math.min(1, math.max(0, (k or 0/0)))) ^ 3 end
	M.V = JS.ordered({
			white = "#ffffff",
			pink = "#ff9af0",
			light = "#d0a8ff",
			mid = "#a05aff",
			deep = "#5a2ad0",
			ink = "#0b0418",
			void = "#1a0a33",
		}, {"white", "pink", "light", "mid", "deep", "ink", "void"})
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
end
return hoist, run
end
