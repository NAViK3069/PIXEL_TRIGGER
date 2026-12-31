-- arena/shadefx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/shadefx.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	M.rimOf = function(self, img)
		if not (M.rimC and M.rimC ~= 0 and M.rimC ~= "") then
			M.rimC = G.document:createElement("canvas")
			M.rimC.height = 64
			M.rimC.width = 64
		end
		local g = M.rimC:getContext("2d")
		g.globalCompositeOperation = "source-over"
		g:clearRect(0, 0, 64, 64)
		g:drawImage(img, 0, 0)
		g.globalCompositeOperation = "source-atop"
		g.fillStyle = M.P.mid
		g:fillRect(0, 0, 64, 64)
		g.globalCompositeOperation = "source-over"
		return M.rimC
	end

	-- One shadow, its feet at (x, y), facing dir (img faces face): the violet rim a pixel out all round, the black body,
	-- two red eyes.
	M.shade = function(self, ctx, img, rim, x, y, dir, face, a, ghost)
		if ghost == nil then
			ghost = false
		end
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local flip = dir ~= face
		ctx:save()
		ctx:translate((if flip then X + 1 else X), Y)
		if flip then
			ctx:scale(-1, 1)
		end
		if not ghost then
			-- (the rim: the violet copy a pixel out behind the body, only where the body doesn't cover it)
			ctx.globalAlpha = (a or 0/0) * 0.9
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), (JS.arr({[0] = 0, -1, length = 2})), length = 3}), -1 do
				local dx, dy = _v[0], _v[1]
				ctx:drawImage(rim, (-32) + (dx or 0/0), (-50) + (dy or 0/0))
			end
		end
		ctx.globalAlpha = a
		ctx:drawImage(img, -32, -50)
		ctx:restore()
		if ghost then
			return
		end
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = a
				ctx.fillStyle = M.P.red
				ctx:fillRect(X + (dir or 0/0) * 2, Y - 22, 2, 1)
				ctx.fillStyle = "#ffd0d8"
				ctx:fillRect(X + (dir or 0/0) * 3, Y - 22, 1, 1)
			end)
	end

	M.drawReapDraw = function(self, ctx, x, y, ey, face, k, t, seed, mx, my, a, pull)
		local X = math.floor((x or 0/0) + 0.5)
		local f = face
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		M.lit(nil, ctx, function(_)
				-- red light seeping from the mouth, sparks going up off it and off the body
				local leak = math.min(1, (k or 0/0) / 0.45)
				for i = 0, 9 do
					local ph = math.fmod(((t or 0/0) * 2.4 + (M.hash(nil, i, 1, seed) or 0/0) or 0/0), 1)
					local near = i < 5
					local sx = (if near then (mx or 0/0) + ((M.hash(nil, i, 2, seed) or 0/0) - 0.5) * 6 else (x or 0/0) + ((M.hash(nil, i, 2, seed) or 0/0) - 0.5) * 16)
					local sy = (if near then my else (y or 0/0) - 4 - (M.hash(nil, i, 4, seed) or 0/0) * 20)
					ctx.globalAlpha = leak * math.sin(ph * 3.141592653589793)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#ff2a4a" else "#ffd0d8")
					ctx:fillRect(math.floor((sx or 0/0) + 0.5), math.floor((sy or 0/0) - ph * 16 + 0.5), 1, (if JS.truthy(math.fmod(i, 2)) then 2 else 1))
				end
				-- the steel out of the scabbard: from the mouth back along the blade toward the hilt, white-hot at the edge
				if (pull or 0/0) > 0 then
					for i = 0, ((pull or 0/0) + 1 or 0/0) do
						local px = (mx or 0/0) - ux * i
						local py = (my or 0/0) - uy * i
						ctx.globalAlpha = 1
						ctx.fillStyle = "#ffffff"
						ctx:fillRect(math.floor(px + 0.5), math.floor(py + 0.5), 1, 1)
						ctx.fillStyle = "#ff2a4a"
						ctx:fillRect(math.floor(px - uy + 0.5), math.floor(py + ux + 0.5), 1, 1)
					end
					-- a glint running along it, now and then
					local g = math.fmod((t or 0/0) * 2.5, 1) * ((pull or 0/0) + 2 or 0/0)
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(math.floor((mx or 0/0) - ux * g + 0.5) - 1, math.floor((my or 0/0) - uy * g + 0.5), 3, 1)
					ctx:fillRect(math.floor((mx or 0/0) - ux * g + 0.5), math.floor((my or 0/0) - uy * g + 0.5) - 1, 1, 3)
				end
				-- the click: a star of light at the mouth, a ring out from it
				local cl = ((k or 0/0) - 0.5) / 0.22
				if cl > 0 and cl < 1 then
					local s = math.floor(9 * math.sin(3.141592653589793 * math.min(1, cl * 1.6)) + 0.5)
					ctx.globalAlpha = 1 - cl * 0.5
					ctx.fillStyle = "#ff8a9a"
					ctx:fillRect(math.floor((mx or 0/0) + 0.5) - s, math.floor((my or 0/0) + 0.5), s * 2 + 1, 1)
					ctx:fillRect(math.floor((mx or 0/0) + 0.5), math.floor((my or 0/0) + 0.5) - math.floor(s * 0.6 + 0.5), 1, math.floor(s * 1.2 + 0.5) + 1)
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(math.floor((mx or 0/0) + 0.5) - 1, math.floor((my or 0/0) + 0.5) - 1, 3, 3)
					ctx.globalAlpha = 1 - cl
					ctx.fillStyle = "#ff2a4a"
					M_arena_pixfx.pixArc(nil, ctx, math.floor((mx or 0/0) + 0.5), math.floor((my or 0/0) + 0.5), 3 + cl * 16, 2 + cl * 8, 0, 0, 6.283185307179586)
				end
				-- the eye: lit red, a streak of it flaring back, two rows thick near it, flickering
				local eyeOn = math.min(1, (k or 0/0) / 0.12)
				local ex = X + (f or 0/0) * 3
				local EY = math.floor((ey or 0/0) + 0.5)
				if eyeOn > 0 then
					local flick = (if JS.truthy(math.fmod(math.floor((t or 0/0) * 40), 5)) then 1 else 0.7)
					local len = math.floor(4 + 14 * (M.ease3(nil, (k or 0/0) / 0.3) or 0/0) + 0.5)
					for i = 0, len do
						local al = eyeOn * flick * (1 - i / (len + 1))
						local lift = (if i > len * 0.6 then 1 else 0)
						ctx.globalAlpha = al
						ctx.fillStyle = (if i < 2 then "#ffffff" else (if i < 5 then "#ff8a9a" else "#ff2a4a"))
						ctx:fillRect(math.floor(ex - (f or 0/0) * i + 0.5), EY - lift, 1, 1)
						if i < len * 0.55 then
							ctx.globalAlpha = al * 0.8
							ctx.fillStyle = "#ff2a4a"
							ctx:fillRect(math.floor(ex - (f or 0/0) * i + 0.5), EY + 1, 1, 1)
						end
					end
					ctx.globalAlpha = eyeOn
					ctx.fillStyle = "#ffffff"
					ctx:fillRect((if (f or 0/0) > 0 then ex else ex - 1), EY, 2, 1)
					ctx.fillStyle = "#ff2a4a"
					ctx:fillRect((if (f or 0/0) > 0 then ex else ex - 1), EY + 1, 2, 1)
					local fl = (k or 0/0) / 0.18
					if fl > 0.2 and fl < 1 then
						local s = math.floor(5 * math.sin(3.141592653589793 * fl) + 0.5)
						ctx.globalAlpha = 1
						ctx.fillStyle = "#ff6a7a"
						ctx:fillRect(ex - s, EY, s * 2 + 1, 1)
						ctx:fillRect(ex, EY - s, 1, s * 2 + 1)
						ctx.fillStyle = "#ffffff"
						ctx:fillRect(ex, EY, 1, 1)
					end
				end
			end)
		M_arena_pixfx.glowAt(nil, ctx, mx, my, 10 + 10 * math.max(0, math.min(1, ((k or 0/0) - 0.5) / 0.2)), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 60, 90, " .. JS.str(0.1 + 0.25 * math.min(1, (k or 0/0) / 0.5)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(160, 0, 40, 0)", length = 2})), length = 2}))
		M_arena_pixfx.glowAt(nil, ctx, X + (f or 0/0) * 3, ey, 7, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 50, 80, " .. JS.str(math.min(1, (k or 0/0) / 0.12) * 0.5) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(160, 0, 40, 0)", length = 2})), length = 2}))
	end

	-- Going into shadow: k 0 .. 1. img: the dark picture of the fighter, feet at (x, y); (tx, ty) whoever it's going for.
	-- A white flash, and the body torn into slices flung apart; a pillar of violet light shooting up through where it
	-- stood, a ring of it going out along the floor; four shadows of it bursting off every way; shards; and streaks of
	-- light zipping off to whoever it's going for, one after another.
	M.drawReapIn = function(self, ctx, img, x, y, k, t, seed, tx, ty, face)
		if face == nil then
			face = 1
		end
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local rim = M.rimOf(nil, img)
		local e = M.ease3(nil, k)
		local fade = 1 - (k or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, X, Y - 14, 60 * fade + 10, JS.arr({[0] = JS.arr({[0] = 0, "rgba(220, 160, 255, " .. JS.str(0.6 * fade) .. ")", length = 2}), JS.arr({[0] = 0.4, "rgba(140, 50, 255, " .. JS.str(0.3 * fade) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 0, 140, 0)", length = 2})), length = 3}))
		-- the shadows bursting off every way
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -0.7, -0.5, length = 2}), (JS.arr({[0] = 0.7, -0.5, length = 2})), length = 4}), -1 do
			local dx, dy = _v[0], _v[1]
			local d = 10 + (e or 0/0) * 46
			M.shade(nil, ctx, img, rim, X + (dx or 0/0) * d, Y + (dy or 0/0) * d, (if (dx or 0/0) > 0 then 1 else -1), face, 0.55 * fade, true)
		end
		-- the body itself, coming apart in slices flung sideways
		for r = 0, 63, 2 do
			local off = math.floor(((M.hash(nil, r, 1, seed) or 0/0) - 0.5) * 80 * (e or 0/0) + 0.5)
			local up = math.floor((M.hash(nil, r, 2, seed) or 0/0) * 14 * (e or 0/0) + 0.5)
			if (M.hash(nil, r, 3, seed) or 0/0) < (k or 0/0) then
				continue
			end
			ctx.globalAlpha = 1 - (k or 0/0) * 0.5
			ctx:drawImage(img, 0, r, 64, 2, X - 32 + off, Y - 50 + r - up, 64, 2)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			ctx.globalAlpha = 0.8 * fade
			ctx:drawImage(rim, 0, r, 64, 1, X - 32 + off, Y - 50 + r - up, 64, 1)
			ctx:restore()
		end
		ctx.globalAlpha = 1
		M.lit(nil, ctx, function(_)
				-- the flash: a star of white at the heart of it
				if (k or 0/0) < 0.3 then
					local f = 1 - (k or 0/0) / 0.3
					local s = math.floor(22 * f + 4 + 0.5)
					ctx.globalAlpha = f
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(X - s, Y - 15, s * 2 + 1, 2)
					ctx:fillRect(X - 1, Y - 14 - s, 2, s * 2)
					ctx.fillStyle = M.P.pale
					ctx:fillRect(X - 3, Y - 17, 7, 6)
				end
				-- the pillar: up through where it stood, narrowing to a thread, motes running up it
				local w = math.floor(3 * fade + 0.5)
				local top = Y - 20 - (e or 0/0) * 70
				ctx.globalAlpha = fade
				ctx.fillStyle = M.P.mid
				ctx:fillRect(X - w - 1, math.floor(top + 0.5), w * 2 + 3, Y - math.floor(top + 0.5))
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(X - math.max(0, w - 1), math.floor(top + 0.5), math.max(1, w * 2 - 1), Y - math.floor(top + 0.5))
				for i = 0, 9 do
					local ph = math.fmod(((k or 0/0) * 1.5 + (M.hash(nil, i, 4, seed) or 0/0) or 0/0), 1)
					ctx.globalAlpha = fade * math.sin(ph * 3.141592653589793)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.P.core else M.P.mid)
					ctx:fillRect(X + math.floor(((M.hash(nil, i, 5, seed) or 0/0) - 0.5) * 12 + 0.5), math.floor(Y - ph * 80 + 0.5), 1, 3)
				end
				-- the ring along the floor, two of them
				ctx.globalAlpha = fade
				ctx.fillStyle = M.P.pale
				M_arena_pixfx.pixArc(nil, ctx, X, Y, 4 + (e or 0/0) * 48, 2 + (e or 0/0) * 9, 0, 0, 6.283185307179586)
				ctx.fillStyle = M.P.mid
				M_arena_pixfx.pixArc(nil, ctx, X, Y, 2 + (e or 0/0) * 30, 1 + (e or 0/0) * 6, 0, 0, 6.283185307179586)
				-- shards out every way
				for i = 0, 19 do
					local b = (M.hash(nil, i, 6, seed) or 0/0) * 3.141592653589793 * 2
					local d = 4 + (e or 0/0) * (16 + (M.hash(nil, i, 7, seed) or 0/0) * 40)
					ctx.globalAlpha = fade
					ctx.fillStyle = (if math.fmod(i, 4) == 0 then "#ffffff" else (if math.fmod(i, 3) == 0 then M.P.red else M.P.mid))
					local sx = X + math.cos(b) * d
					local sy = Y - 14 + math.sin(b) * d * 0.7
					ctx:fillRect(math.floor(sx + 0.5), math.floor(sy + 0.5), 1, 1)
					ctx:fillRect(math.floor(sx - math.cos(b) * 2 + 0.5), math.floor(sy - math.sin(b) * 1.4 + 0.5), 1, 1)
				end
				-- the streaks of light zipping off to them
				if tx ~= nil then
					local dx = (tx or 0/0) - X
					local dy = (ty or 0/0) - (Y - 14)
					local L
					do
						local _t1 = JS.hypot(dx, dy)
						L = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
					end
					local nx = -dy / L
					local ny = dx / L
					for i = 0, 5 do
						local st = (M.hash(nil, i, 8, seed) or 0/0) * 0.4
						local ph = ((k or 0/0) - st) / 0.5
						if ph <= 0 or ph >= 1.3 then
							continue
						end
						local head = math.min(1, ph)
						local tail = math.max(0, ph - 0.35)
						local o = ((M.hash(nil, i, 9, seed) or 0/0) - 0.5) * 18 * (1 - head * 0.6)
						ctx.globalAlpha = math.min(1, 1.3 - ph)
						ctx.fillStyle = (if math.fmod(i, 3) == 0 then "#ffffff" else (if math.fmod(i, 3) == 1 then M.P.pale else M.P.mid))
						M_arena_pixfx.pixLine(nil, ctx, X + dx * tail + nx * o, Y - 14 + dy * tail + ny * o, X + dx * head + nx * o * 0.3, Y - 14 + dy * head + ny * o * 0.3)
					end
				end
			end)
	end

	-- A star of light winking: four arms (size long) round a white heart. a: how bright.
	M.twinkle = function(self, ctx, x, y, size, a, col)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		ctx.globalAlpha = a
		ctx.fillStyle = col
		ctx:fillRect(X - (size or 0/0), Y, (size or 0/0) * 2 + 1, 1)
		ctx:fillRect(X, Y - (size or 0/0), 1, (size or 0/0) * 2 + 1)
		ctx.fillStyle = "#ffffff"
		ctx:fillRect(X, Y, 1, 1)
		if (size or 0/0) > 1 then
			ctx.globalAlpha = (a or 0/0) * 0.6
			ctx:fillRect(X - 1, Y, 3, 1)
			ctx:fillRect(X, Y - 1, 1, 3)
		end
	end

	-- Over whoever's being cut: a ring of violet at the feet, turning, broken; stars of light winking round them; a red
	-- mark over the head, blinking. k: how far it's come in (0 .. 1).
	M.drawReapMarks = function(self, ctx, targets, t, k)
		if k == nil then
			k = 1
		end
		M.lit(nil, ctx, function(_)
				for _, v in JS.of(targets) do
					for i = 0, 6 do
						local ph = math.fmod(((t or 0/0) * 1.7 + (M.hash(nil, i, 1, 3) or 0/0) or 0/0), 1)
						local on = math.sin(ph * 3.141592653589793)
						local a = (t or 0/0) * 1.3 + i / 7 * 3.141592653589793 * 2
						M.twinkle(nil, ctx, (v.x or 0/0) + math.cos(a) * (14 + (M.hash(nil, i, 2, 3) or 0/0) * 8), (v.y or 0/0) - 14 + math.sin(a) * 14 - ph * 6, (if (M.hash(nil, i, 3, 3) or 0/0) > 0.6 then 2 else 1), on * 0.9 * (k or 0/0), (if JS.truthy(math.fmod(i, 3)) then M.P.pale else M.P.mid))
					end
				end
			end)
		M.lit(nil, ctx, function(_)
				for _, v in JS.of(targets) do
					local X = math.floor((v.x or 0/0) + 0.5)
					local Y = math.floor((v.y or 0/0) + 0.5)
					ctx.globalAlpha = 0.9 * (k or 0/0)
					ctx.fillStyle = M.P.mid
					for i = 0, 2 do
						local a = (t or 0/0) * 5 + i * 3.141592653589793 * 2 / 3
						M_arena_pixfx.pixArc(nil, ctx, X, Y, 15, 3.5, 0, a, a + 1.3)
					end
					ctx.fillStyle = M.P.pale
					M_arena_pixfx.pixArc(nil, ctx, X, Y, 10, 2.5, 0, -(t or 0/0) * 7, -(t or 0/0) * 7 + 0.9)
					if math.sin((t or 0/0) * 18) > (-0.4) then
						local my = math.floor((v.y or 0/0) - 40 + 0.5)
						ctx.fillStyle = M.P.red
						M_arena_pixfx.pixLine(nil, ctx, X - 3, my - 3, X + 3, my + 3)
						M_arena_pixfx.pixLine(nil, ctx, X + 3, my - 3, X - 3, my + 3)
						ctx.fillStyle = "#ffd0d8"
						ctx:fillRect(X, my, 1, 1)
					end
				end
			end)
	end

	M.blade = function(self, ctx, q, tail, head, w, a)
		local dx = (q.x1 or 0/0) - (q.x0 or 0/0)
		local dy = (q.y1 or 0/0) - (q.y0 or 0/0)
		local L
		do
			local _t1 = JS.hypot(dx, dy)
			L = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local ux = dx / L
		local uy = dy / L
		local nx = -uy
		local ny = ux
		local px = G.Map.new()
		local put = function(_, x, y, col)
				local k = ((x or 0/0) + 2048 or 0/0) * 4096 + ((y or 0/0) + 2048 or 0/0)
				local was = px:get(k)
				if not (was and was ~= 0 and was ~= "") or (M.RANK[was[2]] or 0/0) < (M.RANK[col] or 0/0) then
					px:set(k, JS.arr({[0] = x, y, col, length = 3}))
				end
			end
		for i = (tail or 0/0) * L, (head or 0/0) * L, 0.5 do
			local s = i / L
			local hw = (w or 0/0) * (math.sin(3.141592653589793 * s)) ^ 1.1
			local off = ((if q.b ~= nil then q.b else 0) or 0/0) * math.sin(3.141592653589793 * s)
			local cx = ((q.x0 or 0/0) + ux * i or 0/0) + nx * off
			local cy = ((q.y0 or 0/0) + uy * i or 0/0) + ny * off
			local red = s > 0.25 and s < 0.75
			do
				local j = -hw
				while j <= hw + (if red then 1 else 0) do
					do
						local r = math.abs(j) / math.max(0.01, hw)
						local col = (if j > hw then "#ff2a4a" else (if r < 0.4 then "#ffffff" else (if r < 0.75 then M.P.pale else M.P.mid)))
						put(nil, math.floor(((cx or 0/0) + nx * j or 0/0) + 0.5), math.floor(((cy or 0/0) + ny * j or 0/0) + 0.5), col)
					end
					j = j + 0.5
				end
			end
		end
		ctx:save()
		ctx.globalAlpha = a
		for _, _v in JS.of(px:values()) do
			local x, y, col = _v[0], _v[1], _v[2]
			ctx.fillStyle = col
			ctx:fillRect(x, y, 1, 1)
		end
		ctx:restore()
	end

	-- The shadows going through, and their cuts. cuts: [{ x0, y0, x1, y1 (the cut, across the chest), b (its bow), t, s }]
	-- Each: a tear in the air where the shadow comes out; the shadow across in a blink, speed lines streaming off it; the
	-- cut drawn after it as a blade of light, a burst of light where it goes through them - long rays, a ring, shards
	-- flung on - then the cut thinning to a hair and drawing in from its tail till it's gone.
	M.drawShades = function(self, ctx, img, cuts, t, face)
		if face == nil then
			face = 1
		end
		local rim = M.rimOf(nil, img)
		-- the cuts, then the shadows, then the bursts of light over it all
		for _, q in JS.of(cuts) do
			local head = 1 - (1 - math.min(1, (q.t or 0/0) / 0.07)) ^ 2
			local tail = math.max(0, math.min(1, ((q.t or 0/0) - 0.07 - 0.05) / 0.2))
			if tail >= head then
				continue
			end
			local thin = math.max(0, 1 - math.max(0, (q.t or 0/0) - 0.07) / 0.27)
			local mx = (JS.add(q.x0, q.x1) or 0/0) / 2
			local my = (JS.add(q.y0, q.y1) or 0/0) / 2
			M_arena_pixfx.glowAt(nil, ctx, mx, my, 28 * thin + 6, JS.arr({[0] = JS.arr({[0] = 0, "rgba(200, 140, 255, " .. JS.str(0.4 * thin) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(120, 40, 255, 0)", length = 2})), length = 2}))
			M.blade(nil, ctx, q, tail, head, 0.3 + 1.5 * thin ^ 0.6, math.min(1, 0.35 + thin))
		end
		do
			for _, q in JS.of(cuts) do
				if (q.t or 0/0) >= 0.15000000000000002 then
					continue
				end
				local k = math.min(1, (q.t or 0/0) / 0.07)
				local dir
				do
					local _t1 = math.sign((q.x1 or 0/0) - (q.x0 or 0/0))
					dir = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
				end
				local at = function(_, j)
						return JS.arr({[0] = (q.x0 or 0/0) + ((q.x1 or 0/0) - (q.x0 or 0/0)) * (j or 0/0), ((q.y0 or 0/0) + ((q.y1 or 0/0) - (q.y0 or 0/0)) * (j or 0/0)), length = 2})
					end
				local dx = (q.x1 or 0/0) - (q.x0 or 0/0)
				local dy = (q.y1 or 0/0) - (q.y0 or 0/0)
				local L
				do
					local _t1 = JS.hypot(dx, dy)
					L = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
				end
				local ux = dx / L
				local uy = dy / L
				local nx = -uy
				local ny = ux
				local gone = (if (q.t or 0/0) < 0.07 then 1 else math.max(0, 1 - ((q.t or 0/0) - 0.07) / 0.08))
				-- the tear it comes out of: a slit of violet stood up in the air, closing
				if (q.t or 0/0) < 0.07 then
					M.lit(nil, ctx, function(_)
							local f = 1 - (q.t or 0/0) / 0.07
							local X = math.floor((q.x0 or 0/0) + 0.5)
							local Y = math.floor((q.y0 or 0/0) + 0.5)
							local hh = math.floor(16 * f + 3 + 0.5)
							ctx.globalAlpha = f
							ctx.fillStyle = M.P.mid
							ctx:fillRect(X - 1, Y - hh, 3, hh * 2)
							ctx.fillStyle = "#ffffff"
							ctx:fillRect(X, Y - hh + 2, 1, hh * 2 - 4)
						end)
				end
				-- speed lines streaming back off it
				M.lit(nil, ctx, function(_)
						local hx, hy
						do
							local _t1 = at(nil, k)
							hx = _t1[0]
							hy = _t1[1]
						end
						for i = 0, 6 do
							local o = ((M.hash(nil, i, 5, q.s) or 0/0) - 0.5) * 26
							local len = (0.35 + (M.hash(nil, i, 6, q.s) or 0/0) * 0.65) * L * k
							ctx.globalAlpha = gone * (0.35 + 0.45 * (M.hash(nil, i, 7, q.s) or 0/0))
							ctx.fillStyle = (if math.abs(o) < 5 then "#ffffff" else M.P.mid)
							M_arena_pixfx.pixLine(nil, ctx, ((hx or 0/0) + nx * o or 0/0) - ux * len, ((hy or 0/0) + ny * o or 0/0) - uy * len, ((hx or 0/0) + nx * o or 0/0) - ux * 4, ((hy or 0/0) + ny * o or 0/0) - uy * 4)
						end
					end)
				-- two dark afterimages, then the shadow itself (its feet 14 under the chest)
				do
					for _, j in JS.nextItem, JS.arr({[0] = 0.45, 0.22, length = 2}), -1 do
						if k - (j or 0/0) > 0 then
							local sx, sy
							do
								local _t1 = at(nil, k - (j or 0/0))
								sx = _t1[0]
								sy = _t1[1]
							end
							M.shade(nil, ctx, img, rim, sx, (sy or 0/0) + 14, dir, face, gone * 0.3, true)
						end
					end
				end
				local sx, sy
				do
					local _t1 = at(nil, k)
					sx = _t1[0]
					sy = _t1[1]
				end
				M.shade(nil, ctx, img, rim, sx, (sy or 0/0) + 14, dir, face, gone)
			end
		end
		M.lit(nil, ctx, function(_)
				do
					for _, q in JS.of(cuts) do
						local since = (q.t or 0/0) - 0.03150000000000001
						if since < 0 then
							continue
						end
						local dx = (q.x1 or 0/0) - (q.x0 or 0/0)
						local dy = (q.y1 or 0/0) - (q.y0 or 0/0)
						local L
						do
							local _t1 = JS.hypot(dx, dy)
							L = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
						end
						local ux = dx / L
						local uy = dy / L
						local nx = -uy
						local ny = ux
						local mx = math.floor((JS.add(q.x0, q.x1) or 0/0) / 2 + 0.5)
						local my = math.floor((JS.add(q.y0, q.y1) or 0/0) / 2 + 0.5)
						-- the flash, and the rays: two long along the cut, two across, four short on the slant
						if since < 0.14 then
							local k = since / 0.14
							local f = 1 - k
							ctx.globalAlpha = f
							if since < 0.05 then
								ctx.fillStyle = "#ffffff"
								ctx:fillRect(mx - 4, my - 1, 9, 3)
								ctx:fillRect(mx - 1, my - 4, 3, 9)
							end
							for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = ux, uy, 34, length = 3}), JS.arr({[0] = -ux, -uy, 34, length = 3}), JS.arr({[0] = nx, ny, 16, length = 3}), JS.arr({[0] = -nx, -ny, 16, length = 3}), JS.arr({[0] = (ux + nx) * 0.7, (uy + ny) * 0.7, 9, length = 3}), JS.arr({[0] = (ux - nx) * 0.7, (uy - ny) * 0.7, 9, length = 3}), JS.arr({[0] = (-ux + nx) * 0.7, (-uy + ny) * 0.7, 9, length = 3}), (JS.arr({[0] = (-ux - nx) * 0.7, (-uy - ny) * 0.7, 9, length = 3})), length = 8}), -1 do
								local ax, ay, len = _v[0], _v[1], _v[2]
								local n = math.floor((len or 0/0) * (0.4 + 0.6 * f) + 0.5)
								for i = 1, n do
									ctx.fillStyle = (if i < n * 0.4 then "#ffffff" else (if i < n * 0.75 then M.P.pale else M.P.mid))
									ctx:fillRect(math.floor(mx + (ax or 0/0) * i + 0.5), math.floor(my + (ay or 0/0) * i + 0.5), 1, 1)
								end
							end
							-- a ring going out
							ctx.globalAlpha = f * 0.9
							ctx.fillStyle = M.P.pale
							M_arena_pixfx.pixArc(nil, ctx, mx, my, 4 + k * 18, 3 + k * 12, math.atan2(uy, ux), 0, 6.283185307179586)
						end
						-- stars of light winking along the cut, one after another, rising a little - still there as it goes
						for i = 0, 9 do
							local ph = (since - (M.hash(nil, i, 8, q.s) or 0/0) * 0.14) / 0.2
							if ph <= 0 or ph >= 1 then
								continue
							end
							local sa = M.hash(nil, i, 9, q.s)
							local off = ((M.hash(nil, i, 10, q.s) or 0/0) - 0.5) * 12 + ((if q.b ~= nil then q.b else 0) or 0/0) * math.sin(3.141592653589793 * (sa or 0/0))
							M.twinkle(nil, ctx, ((q.x0 or 0/0) + dx * (sa or 0/0) or 0/0) + nx * off, (((q.y0 or 0/0) + dy * (sa or 0/0) or 0/0) + ny * off or 0/0) - ph * 5, (if (M.hash(nil, i, 11, q.s) or 0/0) > 0.55 then 2 else 1), math.sin(ph * 3.141592653589793), (if math.fmod(i, 4) == 0 then "#ffb0c0" else (if JS.truthy(math.fmod(i, 2)) then M.P.pale else M.P.mid)))
						end
						-- shards flung on, the way the cut went: short streaks, white, violet, red
						if since < 0.32 then
							for i = 0, 11 do
								local side = ((M.hash(nil, i, 3, q.s) or 0/0) - 0.5) * 1.6
								local sp = 70 + (M.hash(nil, i, 1, q.s) or 0/0) * 170
								local dirx = ux + nx * side
								local diry = uy + ny * side
								local r = since * sp
								local x = mx + dirx * r
								local y = my + diry * r + since * since * 90
								ctx.globalAlpha = math.max(0, 1 - since / 0.32)
								ctx.fillStyle = (if math.fmod(i, 4) == 0 then "#ffffff" else (if math.fmod(i, 3) == 0 then M.P.red else M.P.pale))
								local tl = (if JS.truthy(math.fmod(i, 2)) then 3 else 2)
								for j = 0, tl - 1e-9 do
									ctx:fillRect(math.floor(x - dirx * j + 0.5), math.floor(y - diry * j + 0.5), 1, 1)
								end
							end
						end
					end
				end
			end)
	end

	-- The last cut, across (x, y): the fighter's back out of the shadows. k: 0 .. 1 of it.
	M.drawReapFinish = function(self, ctx, x, y, face, k, t, seed)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local e = 1 - (1 - math.min(1, (k or 0/0) * 2.2)) ^ 3
		local fade = 1 - (k or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 48 * fade + 8, JS.arr({[0] = JS.arr({[0] = 0, "rgba(220, 170, 255, " .. JS.str(0.55 * fade) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(130, 40, 255, " .. JS.str(0.25 * fade) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 0, 120, 0)", length = 2})), length = 3}))
		-- a dark ring going out
		ctx:save()
		ctx.globalAlpha = 0.6 * fade
		ctx.fillStyle = M.P.ink
		M_arena_pixfx.pixArc(nil, ctx, X, Y, 6 + e * 46, 4 + e * 20, 0, 0, 6.283185307179586)
		ctx:restore()
		M.lit(nil, ctx, function(_)
				-- the crescent: swept round in front of the fighter, thick, white at the heart
				local a0 = (if (face or 0/0) > 0 then 3.141592653589793 else 0)
				local sweep = 2.4 * e
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 24, M.P.deep, 0.8, length = 3}), JS.arr({[0] = 23, M.P.mid, 1, length = 3}), JS.arr({[0] = 22, M.P.mid, 1, length = 3}), JS.arr({[0] = 21, M.P.pale, 1, length = 3}), JS.arr({[0] = 20, M.P.core, 1, length = 3}), (JS.arr({[0] = 19, M.P.mid, 0.7, length = 3})), length = 6}), -1 do
					local r, col, a = _v[0], _v[1], _v[2]
					ctx.globalAlpha = (a or 0/0) * fade
					ctx.fillStyle = col
					M_arena_pixfx.pixArc(nil, ctx, X, Y, r, (r or 0/0) * 0.7, 0, a0 - (face or 0/0) * (sweep / 2) - (face or 0/0) * 0.2, a0 + (face or 0/0) * (sweep / 2) - (face or 0/0) * 0.2)
				end
				-- one thin white line right across, a flare at its middle
				local L = 18 + e * 70
				ctx.globalAlpha = fade
				ctx.fillStyle = M.P.core
				ctx:fillRect(X - math.floor(L + 0.5), Y, math.floor(L * 2 + 0.5), 1)
				ctx.fillStyle = M.P.mid
				ctx:fillRect(X - math.floor(L * 0.7 + 0.5), Y - 1, math.floor(L * 1.4 + 0.5), 1)
				ctx:fillRect(X - math.floor(L * 0.7 + 0.5), Y + 1, math.floor(L * 1.4 + 0.5), 1)
				if (k or 0/0) < 0.25 then
					ctx.globalAlpha = 1 - (k or 0/0) / 0.25
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(X - 1, Y - 6, 3, 13)
					ctx:fillRect(X - 6, Y - 1, 13, 3)
				end
				-- shards
				for i = 0, 17 do
					local b = (M.hash(nil, i, 1, seed) or 0/0) * 3.141592653589793 * 2
					local d = 4 + e * (12 + (M.hash(nil, i, 2, seed) or 0/0) * 34)
					ctx.globalAlpha = fade
					ctx.fillStyle = (if math.fmod(i, 4) == 0 then M.P.core else (if math.fmod(i, 3) == 0 then M.P.red else M.P.mid))
					ctx:fillRect(math.floor(X + math.cos(b) * d + 0.5), math.floor(Y + math.sin(b) * d * 0.6 + e * e * 8 + 0.5), (if JS.truthy(math.fmod(i, 3)) then 1 else 2), 1)
				end
			end)
	end
end
local function run()
	M.hash = function(_, a, b, c)
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	M.P = JS.ordered({ink = "#0a0412", deep = "#3a0a5a", mid = "#9a3aff", pale = "#d8b0ff", core = "#ffe8ff", red = "#ff2a4a"}, {"ink", "deep", "mid", "pale", "core", "red"})
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
	M.DASH = 0.07
	M.CUT_LIFE = 0.34
	-- the shadow's violet rim: the same picture, violet (one canvas, done over for each)
	M.rimC = nil
	-- Before it all, the sword drawn - just a little, a click of it out of the scabbard (the sword and the hands: the
	-- fighter's own, as deflect's). Feet at (x, y), eyes at height ey, facing face; k 0 .. 1 of it; (mx, my) the
	-- scabbard's mouth, a the way the scabbard points, pull how far the blade's out. The eye lights red, a streak of it
	-- flaring back; red light seeps from the mouth, sparks rising; at the click, a flash there and a thin red slit of
	-- steel showing, a glint running along it.
	M.ease3 = function(_, k) return 1 - (1 - math.min(1, math.max(0, (k or 0/0)))) ^ 3 end
	-- One cut as a blade of light: from tail to head along it (0 .. 1), bowed by q.b, widest (w) in the middle and down to
	-- a fine point at both ends - white at the heart, pale violet, violet at its edges, a red one down one side.
	-- Each pixel the once, the brightest that falls on it.
	M.RANK = {["#ff2a4a"] = 1, [M.P.mid] = 2, [M.P.pale] = 3, ["#ffffff"] = 4}
end
return hoist, run
end
