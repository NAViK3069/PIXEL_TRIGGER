-- arena/goldfx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/goldfx.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	M.daggerCell = function(self, kind, s, j)
		local aj = math.abs((j or 0/0))
		if kind == "mark" then
			if (s or 0/0) < (-6.5) then
				local r = JS.hypot(((s or 0/0) + 8 or 0/0), (j or 0/0))
				return (if r > 0.7 and r < 1.9 then (if (j or 0/0) < 0 then M.G.lite else M.K.ring) else nil)
			end
			if (s or 0/0) < (-2.5) then
				return (if aj <= 0.8 then (if JS.truthy(math.fmod(math.floor((s or 0/0) * 2 + 0.5), 2)) then M.K.redLo else M.K.red) else nil)
			end
			if (s or 0/0) < (-1.5) then
				return (if aj <= 2.1 then (if aj > 1.5 then M.G.deep else M.G.mid) else nil)
			end
			local w = (if (s or 0/0) < 3 then 1.1 + ((s or 0/0) + 1.5 or 0/0) * 0.42 else 3 * (1 - ((s or 0/0) - 3) / 7.5))
			if aj > w then
				return nil
			end
			if aj > w - 0.55 then
				return (if (j or 0/0) < 0 then M.G.glint else M.G.mid)
			end
			if aj < 0.5 and (s or 0/0) > (-1) and (s or 0/0) < 6 then
				return M.K.red
			end
			return (if (j or 0/0) < 0 then M.K.steelHi else M.K.steel)
		end
		if (s or 0/0) < (-5.5) then
			return (if aj <= 0.9 then "#b88aff" else nil)
		end
		if (s or 0/0) < (-2) then
			return (if aj <= 0.7 then (if JS.truthy(math.fmod(math.floor((s or 0/0) * 2 + 0.5), 2)) then M.G.wrap else M.G.grip) else nil)
		end
		if (s or 0/0) < (-0.75) then
			return (if aj <= 2.8 and not (aj > 1.6 and (s or 0/0) > (-1.25)) then (if aj > 2 then M.G.deep else (if (s or 0/0) < (-1.5) then M.G.mid else M.G.lite)) else nil)
		end
		local w = 1.5 * (1 - (s or 0/0) / 11.5) + 0.2 + 0.25 * math.sin((s or 0/0) / 11 * 3.141592653589793)
		if aj > w then
			return nil
		end
		if aj > w - 0.4 and (j or 0/0) < 0 then
			return "#ffffff"
		end
		if aj < 0.35 and (s or 0/0) > 0.5 and (s or 0/0) < 8 then
			return "#9a5aff"
		end
		return (if (j or 0/0) > 0 then M.G.deep else M.G.mid)
	end

	M.daggerCanvas = function(self, kind, i)
		local art = M.fangArt[kind]
		if art[i] and art[i] ~= 0 and art[i] ~= "" then
			return art[i]
		end
		local c = G.document:createElement("canvas")
		c.height = 29
		c.width = 29
		local g = c:getContext("2d")
		local a = (i or 0/0) / 32 * 3.141592653589793 * 2
		local ux = math.cos(a)
		local uy = math.sin(a)
		local nx = -uy
		local ny = ux
		local mid = 14
		local cells = G.Map.new()
		for s = -10, 11.01, 0.25 do
			for j = -3.25, 3.26, 0.25 do
				local col = M.daggerCell(nil, kind, s, j)
				if not (col and col ~= "") then
					continue
				end
				local x = math.floor(mid + ux * s + nx * j + 0.5)
				local y = math.floor(mid + uy * s + ny * j + 0.5)
				cells:set(JS.str(x) .. "," .. JS.str(y), JS.arr({[0] = x, y, col, length = 3}))
			end
		end
		g.fillStyle = M.G.ink
		for _, _v in JS.of(cells:values()) do
			local x, y = _v[0], _v[1]
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, 1, length = 2}), (JS.arr({[0] = 0, -1, length = 2})), length = 4}), -1 do
				local dx, dy = _v[0], _v[1]
				if not cells:has(JS.str((x or 0/0) + (dx or 0/0)) .. "," .. JS.str((y or 0/0) + (dy or 0/0))) then
					g:fillRect((x or 0/0) + (dx or 0/0), (y or 0/0) + (dy or 0/0), 1, 1)
				end
			end
		end
		for _, _v in JS.of(cells:values()) do
			local x, y, col = _v[0], _v[1], _v[2]
			g.fillStyle = col
			g:fillRect(x, y, 1, 1)
		end
		local _t1 = c
		JS.set(art, i, _t1)
		return _t1
	end

	M.drawFang = function(self, ctx, x, y, a, kind)
		if kind == nil then
			kind = "fang"
		end
		local i = math.fmod(math.fmod(math.floor((a or 0/0) / 6.283185307179586 * 32 + 0.5), 32) + 32, 32)
		ctx:drawImage(M.daggerCanvas(nil, kind, i), math.floor((x or 0/0) - 14 + 0.5), math.floor((y or 0/0) - 14 + 0.5))
	end

	-- The glint running down the blade now and then, and a soft gold light round it (after the lighting).
	M.drawFangGlow = function(self, ctx, x, y, a, t, seed, back)
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		M_arena_pixfx.glowAt(nil, ctx, (x or 0/0) + ux * 2, (y or 0/0) + uy * 2, (if back and back ~= 0 and back ~= "" then 16 else 11), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 210, 90, " .. JS.str((if back and back ~= 0 and back ~= "" then 0.4 else 0.26)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 170, 40, 0)", length = 2})), length = 2}))
		local ph = math.fmod(((t or 0/0) * 1.6 + (seed or 0/0) or 0/0), 1)
		if ph < 0.3 then
			M.lit(nil, ctx, function(_)
					local s = (-1) + ph / 0.3 * 9
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(math.floor(((x or 0/0) + ux * s or 0/0) + 0.5), math.floor(((y or 0/0) + uy * s or 0/0) + 0.5), 1, 1)
					ctx.globalAlpha = 0.6
					ctx:fillRect(math.floor(((x or 0/0) + ux * s or 0/0) + 0.5) - 1, math.floor(((y or 0/0) + uy * s or 0/0) + 0.5), 3, 1)
					ctx:fillRect(math.floor(((x or 0/0) + ux * s or 0/0) + 0.5), math.floor(((y or 0/0) + uy * s or 0/0) + 0.5) - 1, 1, 3)
				end)
		end
	end

	-- Behind one in flight: a streak of gold along where it's been (pts: newest first), thinning and breaking up into
	-- motes toward the end - brighter and longer on the way home.
	M.drawFangTrail = function(self, ctx, pts, back, seed, mark)
		if mark == nil then
			mark = false
		end
		if not (pts and pts ~= 0 and pts ~= "") or (JS.len(pts) or 0/0) < 2 then
			return
		end
		local total = 0
		for i = 1, (JS.len(pts) or 0/0) - 1 do
			total = total + math.max(1, math.ceil(JS.hypot((pts[i].x or 0/0) - (pts[i - 1].x or 0/0), (pts[i].y or 0/0) - (pts[i - 1].y or 0/0))))
		end
		local second = (if mark then "#ff3a4a" else "#9a5aff")
		M.lit(nil, ctx, function(_)
				local n = 0
				for i = 1, (JS.len(pts) or 0/0) - 1 do
					local p = pts[i - 1]
					local q = pts[i]
					local d = JS.hypot((q.x or 0/0) - (p.x or 0/0), (q.y or 0/0) - (p.y or 0/0))
					local steps = math.max(1, math.ceil(d))
					local nx = -((q.y or 0/0) - (p.y or 0/0)) / (if d and d ~= 0 and d == d then d else 1)
					local ny = ((q.x or 0/0) - (p.x or 0/0)) / (if d and d ~= 0 and d == d then d else 1)
					do
						local s = 0
						while s < steps do
							do
								local k = 1 - n / (total + 1)
								if k <= 0 then
									return
								end
								local x = (p.x or 0/0) + ((q.x or 0/0) - (p.x or 0/0)) * s / steps
								local y = (p.y or 0/0) + ((q.y or 0/0) - (p.y or 0/0)) * s / steps
								if k < 0.4 and (M.hash(nil, n, 3, seed) or 0/0) > k * 2.2 then
									s = s + 1
									n = n + 1
									continue
								end
								-- two strands wound round the line of it, the gold over, the other under
								local w = math.sin((n * 0.35 + (seed or 0/0) or 0/0)) * (1.6 * k + 0.4)
								ctx.globalAlpha = k * (if back and back ~= 0 and back ~= "" then 1 else 0.85)
								ctx.fillStyle = (if k > 0.8 then "#ffffff" else (if k > 0.45 then "#ffd25a" else "#c8861a"))
								ctx:fillRect(math.floor(((x or 0/0) + nx * w or 0/0) + 0.5), math.floor(((y or 0/0) + ny * w or 0/0) + 0.5), 1, 1)
								ctx.globalAlpha = k * 0.75
								ctx.fillStyle = second
								ctx:fillRect(math.floor((x or 0/0) - nx * w + 0.5), math.floor((y or 0/0) - ny * w + 0.5), 1, 1)
								if k > 0.55 and (M.hash(nil, n, 7, (seed or 0/0) + math.floor(n / 9)) or 0/0) > 0.86 then
									ctx.globalAlpha = k
									ctx.fillStyle = "#ffffff"
									ctx:fillRect(math.floor(((x or 0/0) + nx * 3 or 0/0) + 0.5) - 1, math.floor(((y or 0/0) + ny * 3 or 0/0) + 0.5), 3, 1)
									ctx:fillRect(math.floor(((x or 0/0) + nx * 3 or 0/0) + 0.5), math.floor(((y or 0/0) + ny * 3 or 0/0) + 0.5) - 1, 1, 3)
								end
							end
							s = s + 1
							n = n + 1
						end
					end
				end
			end)
	end

	-- Thrown: a flash of gold out of the hand
	M.drawFangFlash = function(self, ctx, x, y, a, k)
		if (k or 0/0) >= 1 then
			return
		end
		M_arena_pixfx.glowAt(nil, ctx, x, y, 26 * (1 - (k or 0/0)) + 4, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 236, 160, " .. JS.str(0.7 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 170, 40, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 1 - (k or 0/0)
				ctx.fillStyle = "#fff6c8"
				for i = -2, 2 do
					local b = (a or 0/0) + i * 0.155
					local r = 4 + (k or 0/0) * 22
					ctx:fillRect(math.floor(((x or 0/0) + math.cos((b or 0/0)) * r or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin((b or 0/0)) * r or 0/0) + 0.5), 2, 1)
				end
			end)
	end

	-- The mark on whoever the sixth dagger's in: a gold diamond over them, turning, its corners flicking out, a violet
	-- heart to it.
	-- (on them all over: x, feet - a ring of gold turning at their feet, motes rising, a crimson glow)
	M.drawFangMarked = function(self, ctx, x, feet, t)
		M_arena_pixfx.glowAt(nil, ctx, x, (feet or 0/0) - 14, 22, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 60, 80, " .. JS.str(0.18 + 0.08 * math.sin((t or 0/0) * 8)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 40, 60, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				for j = 0, 5 do
					local a0 = (t or 0/0) * 2 + j * 3.141592653589793 / 3
					ctx.fillStyle = (if JS.truthy(math.fmod(j, 2)) then "#ffd85a" else "#ff6a7a")
					for q = 0, 5 do
						local a = a0 + q * 0.09
						ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * 11 or 0/0) + 0.5), math.floor((feet or 0/0) - 1 + math.sin(a) * 2.5 + 0.5), 1, 1)
					end
				end
				for i = 0, 5 do
					local ph = math.fmod((t or 0/0) * 1.3 + i / 6, 1)
					ctx.globalAlpha = 1 - ph
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ffd85a" else "#ff6a7a")
					ctx:fillRect(math.floor(((x or 0/0) + math.sin(i * 2.3 + (t or 0/0) * 3) * 7 or 0/0) + 0.5), math.floor((feet or 0/0) - 2 - ph * 26 + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- The way to whoever's marked, for the one who marked them: a faint dashed line of gold out to them, floating, still.
	M.drawFangGuide = function(self, ctx, x0, y0, x1, y1, t)
		local dx = (x1 or 0/0) - (x0 or 0/0)
		local dy = (y1 or 0/0) - (y0 or 0/0)
		local L = JS.hypot(dx, dy)
		if L < 16 then
			return
		end
		local ux = dx / L
		local uy = dy / L
		local bob = math.sin((t or 0/0) * 2.5) * 1.2
		M.lit(nil, ctx, function(_)
				ctx.fillStyle = "#ffd85a"
				for s = 12, L - 10 - 1e-9 do
					if math.fmod(s, 6) > 2 then
						continue
					end
					ctx.globalAlpha = 0.3 * math.min(1, s / 30, (L - 10 - s) / 30)
					ctx:fillRect(math.floor(((x0 or 0/0) + ux * s or 0/0) + 0.5), math.floor((((y0 or 0/0) + uy * s or 0/0) + bob or 0/0) + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- Behind a thrown dagger, as behind the gold sniper's shot: a long tail of gold, white near the blade, wavering,
	-- thinning and breaking up toward its end, motes shed off it (the kunai's: gold and crimson).
	M.drawGoldShot = function(self, ctx, x, y, dx, dy, len, t, seed, mark)
		if mark == nil then
			mark = false
		end
		local nx = -(dy or 0/0)
		local ny = dx
		local L = math.max(1, math.floor((len or 0/0) + 0.5))
		M.lit(nil, ctx, function(_)
				for i = 4, L do
					local k = 1 - i / L
					local px = (x or 0/0) - (dx or 0/0) * i
					local py = (y or 0/0) - (dy or 0/0) * i
					local wob = math.sin((i * 0.28 - (t or 0/0) * 30 + (seed or 0/0) or 0/0)) * (1 - k) * 1.4
					if k < 0.3 and (M.hash(nil, i, 1, seed) or 0/0) > k * 3 then
						continue
					end
					ctx.globalAlpha = 0.2 + 0.8 * k
					ctx.fillStyle = (if k > 0.8 then "#ffffff" else (if k > 0.5 then "#fff6c8" else (if k > 0.25 then "#ffd25a" else (if mark then "#ff4a5a" else "#c8861a"))))
					ctx:fillRect(math.floor(px + nx * wob + 0.5), math.floor(py + (ny or 0/0) * wob + 0.5), 1, 1)
					if k > 0.6 then
						ctx.globalAlpha = (k - 0.6) * 1.2
						ctx.fillStyle = (if mark then "#ff6a7a" else "#ffd25a")
						ctx:fillRect(math.floor(px + nx * (wob + 1) + 0.5), math.floor(py + (ny or 0/0) * (wob + 1) + 0.5), 1, 1)
						ctx:fillRect(math.floor(px - nx * (1 - wob) + 0.5), math.floor(py - (ny or 0/0) * (1 - wob) + 0.5), 1, 1)
					end
					if (M.hash(nil, i, 2, seed) or 0/0) > 0.95 then
						ctx.globalAlpha = k
						ctx.fillStyle = "#ffffff"
						ctx:fillRect(math.floor(px + nx * 3 * ((M.hash(nil, i, 3, seed) or 0/0) - 0.5) * 2 + 0.5), math.floor(py + (ny or 0/0) * 3 * ((M.hash(nil, i, 3, seed) or 0/0) - 0.5) * 2 + 0.5), 1, 1)
					end
				end
				ctx.globalAlpha = 1
			end)
	end

	M.drawFangMark = function(self, ctx, x, y, t)
		M.lit(nil, ctx, function(_)
				local R_ = 5 + math.sin((t or 0/0) * 6) * 0.8
				local a = (t or 0/0) * 2.5
				for j = 0, 3 do
					local q = a + j * 3.141592653589793 / 2
					local cx = math.floor(((x or 0/0) + math.cos(q) * R_ or 0/0) + 0.5)
					local cy = math.floor(((y or 0/0) + math.sin(q) * R_ * 0.6 or 0/0) + 0.5)
					ctx.fillStyle = (if JS.truthy(math.fmod(j, 2)) then "#ffd85a" else "#fff6c8")
					ctx:fillRect(cx, cy, 1, 1)
					ctx:fillRect(cx + math.floor(math.cos(q) * 2 + 0.5), cy + math.floor(math.sin(q) * 1.2 + 0.5), 1, 1)
				end
				ctx.fillStyle = "#b88aff"
				ctx:fillRect(math.floor((x or 0/0) + 0.5) - 1, math.floor((y or 0/0) + 0.5) - 1, 3, 3)
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5), 1, 1)
				-- a line of gold dropping from it to them, flickering
				ctx.globalAlpha = 0.5 + 0.5 * math.sin((t or 0/0) * 14)
				ctx.fillStyle = "#ffd85a"
				for i = 4, 9, 2 do
					ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5) + i, 1, 1)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- The dash, from (x0, y0) to where you are (x, y), k 0..1 through it: a streak of gold the way you went, white near
	-- you, glinting, and broken up behind.
	M.drawFangDash = function(self, ctx, x0, y0, x, y, k, t)
		local dx = (x or 0/0) - (x0 or 0/0)
		local dy = (y or 0/0) - (y0 or 0/0)
		local L = JS.hypot(dx, dy)
		if L < 1 then
			return
		end
		local ux = dx / L
		local uy = dy / L
		local nx = -uy
		local ny = ux
		M.lit(nil, ctx, function(_)
				for i = 0, L do
					local q = i / L
					local on = (if q < 0.6 then M.there(nil, q * 1.7 - (M.flow(nil, i, (t or 0/0) * 9, 3) or 0/0)) else 1)
					if (on or 0/0) <= 0 then
						continue
					end
					ctx.globalAlpha = (on or 0/0) * (0.25 + 0.75 * q)
					ctx.fillStyle = (if q > 0.85 then "#ffffff" else (if q > 0.5 then "#fff6c8" else "#ffd85a"))
					for _, j in JS.nextItem, (if q > 0.7 then JS.arr({[0] = -1, 0, 1, length = 3}) else JS.arr({[0] = 0, length = 1})), -1 do
						ctx:fillRect(math.floor((((x0 or 0/0) + ux * i or 0/0) + nx * (j or 0/0) or 0/0) + 0.5), math.floor((((y0 or 0/0) + uy * i or 0/0) + ny * (j or 0/0) or 0/0) + 0.5), 1, 1)
					end
				end
				for i = 0, 7 do
					local s = (M.hash(nil, i, 5, math.floor((t or 0/0) * 12)) or 0/0) * L
					local j = ((M.hash(nil, i, 6) or 0/0) - 0.5) * 12
					ctx.globalAlpha = 0.8
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ffd85a" else "#b88aff")
					ctx:fillRect(math.floor((((x0 or 0/0) + ux * s or 0/0) + nx * j or 0/0) + 0.5), math.floor((((y0 or 0/0) + uy * s or 0/0) + ny * j or 0/0) + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- The cut as the dash gets there: a crescent of gold across them, white at its edge, k 0..1.
	M.drawFangCut = function(self, ctx, x, y, a, k, seed)
		if (k or 0/0) >= 1 then
			return
		end
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 1 - (k or 0/0)
				for j = 0, 3 do
					local R_ = 14 - j * 2 + (k or 0/0) * 6
					ctx.fillStyle = (if j == 0 then "#ffffff" else (if j < 2 then "#fff6c8" else "#ffd85a"))
					for i = 0, 24 do
						local q = (a or 0/0) - 1.2 + 2.4 * i / 24
						ctx:fillRect(math.floor(((x or 0/0) + math.cos(q) * R_ * 0.6 or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin(q) * R_ or 0/0) + 0.5), 1, 1)
					end
				end
				ctx.globalAlpha = 1
			end)
		M_arena_pixfx.glowAt(nil, ctx, x, y, 22, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 220, 140, " .. JS.str(0.5 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 200, 90, 0)", length = 2})), length = 2}))
	end

	-- Being built: ahead of the scan, a violet wireframe of the gun, flickering; the scan, a bar of white-violet light
	-- going out along it; motes of violet coming in to it from all round. k: 0 .. 1 of it.
	M.drawAurumCast = function(self, ctx, sx, sy, aim, k, t)
		local ux = math.cos((aim or 0/0))
		local uy = math.sin((aim or 0/0))
		local nx = -uy
		local ny = ux
		local at = function(_, s, j)
				return JS.arr({[0] = math.floor((((sx or 0/0) + ux * (s or 0/0) or 0/0) + nx * (j or 0/0) or 0/0) + 0.5), (math.floor((((sy or 0/0) + uy * (s or 0/0) or 0/0) + ny * (j or 0/0) or 0/0) + 0.5)), length = 2})
			end
		local scan = (-4) + (k or 0/0) * 48
		M.lit(nil, ctx, function(_)
				-- the wireframe: the outline of a long gun - stock, body, barrel - dotted, ahead of the scan
				ctx.fillStyle = M.V.mid
				do
					for s = -6, 42 do
						if s < scan then
							continue
						end
						local half = (if s < 13 then 3.5 else (if s < 22 then 2.5 else 2))
						ctx.globalAlpha = (if JS.truthy(math.fmod(math.floor((t or 0/0) * 30 + s), 3)) then 0.75 else 0.35)
						if JS.band(s, 1) == 0 then
							local x, y
							do
								local _t1 = at(nil, s, -half)
								x = _t1[0]
								y = _t1[1]
							end
							ctx:fillRect(x, y, 1, 1)
							local x2, y2
							do
								local _t2 = at(nil, s, half)
								x2 = _t2[0]
								y2 = _t2[1]
							end
							ctx:fillRect(x2, y2, 1, 1)
						end
						if math.fmod(s, 6) == 0 then
							do
								for j = -half, half do
									local x, y
									do
										local _t3 = at(nil, s, j)
										x = _t3[0]
										y = _t3[1]
									end
									ctx:fillRect(x, y, 1, 1)
								end
							end
						end
					end
				end
				-- the scan: a bar across it, white at the heart
				if scan <= 42 then
					do
						for j = -5, 5 do
							local x, y
							do
								local _t1 = at(nil, scan, j)
								x = _t1[0]
								y = _t1[1]
							end
							ctx.globalAlpha = 1 - math.abs(j) / 6
							ctx.fillStyle = (if math.abs(j) < 2 then "#ffffff" else M.V.lite)
							ctx:fillRect(x, y, 1, 1)
						end
					end
				end
				-- motes coming in
				do
					for i = 0, 11 do
						local s = (M.hash(nil, i, 1, 5) or 0/0) * 42
						local r = (1 - (k or 0/0)) * (8 + (M.hash(nil, i, 2, 5) or 0/0) * 22)
						local b = (M.hash(nil, i, 3, 5) or 0/0) * 3.141592653589793 * 2
						local x, y
						do
							local _t1 = at(nil, s, 0)
							x = _t1[0]
							y = _t1[1]
						end
						ctx.globalAlpha = 0.4 + 0.6 * (k or 0/0)
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.V.lite else "#ffd85a")
						ctx:fillRect(math.floor(((x or 0/0) + math.cos(b) * r or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin(b) * r or 0/0) + 0.5), 1, 1)
					end
				end
			end)
		local gx, gy
		do
			local _t1 = at(nil, math.min(scan, 42), 0)
			gx = _t1[0]
			gy = _t1[1]
		end
		M_arena_pixfx.glowAt(nil, ctx, gx, gy, 18, JS.arr({[0] = JS.arr({[0] = 0, "rgba(190, 140, 255, 0.45)", length = 2}), (JS.arr({[0] = 1, "rgba(120, 60, 255, 0)", length = 2})), length = 2}))
	end

	-- Built: now and then a pulse of violet light running down its lines to the muzzle, a mote or two coming off it, a
	-- faint violet glow at the end. left: 1 .. 0 of the time it's got.
	M.drawAurumHum = function(self, ctx, sx, sy, aim, t, left)
		local ux = math.cos((aim or 0/0))
		local uy = math.sin((aim or 0/0))
		local nx = -uy
		local ny = ux
		local ph = math.fmod((t or 0/0) * 1.5, 1)
		local s = (-4) + ph * 46
		M.lit(nil, ctx, function(_)
				if ph < 0.8 then
					for _, j in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
						ctx.globalAlpha = 0.9
						ctx.fillStyle = M.V.lite
						ctx:fillRect(math.floor((((sx or 0/0) + ux * s or 0/0) + nx * (j or 0/0) or 0/0) + 0.5), math.floor((((sy or 0/0) + uy * s or 0/0) + ny * (j or 0/0) or 0/0) + 0.5), 1, 1)
						ctx.globalAlpha = 0.4
						ctx:fillRect(math.floor((((sx or 0/0) + ux * (s - 1) or 0/0) + nx * (j or 0/0) or 0/0) + 0.5), math.floor((((sy or 0/0) + uy * (s - 1) or 0/0) + ny * (j or 0/0) or 0/0) + 0.5), 1, 1)
					end
				end
				for i = 0, 1 do
					local q = math.fmod((t or 0/0) * 0.9 + i * 0.5, 1)
					local d = (M.hash(nil, math.floor((t or 0/0) * 0.9 + i * 0.5), i, 9) or 0/0) * 42
					ctx.globalAlpha = (1 - q) * 0.8
					ctx.fillStyle = (if i and i ~= 0 and i == i then "#ffd85a" else M.V.lite)
					ctx:fillRect(math.floor((((sx or 0/0) + ux * d or 0/0) + nx * 2 or 0/0) + 0.5), math.floor((((sy or 0/0) + uy * d or 0/0) + ny * 2 or 0/0) - q * 7 + 0.5), 1, 1)
				end
			end)
		-- the slots in the shroud: pulsing violet, one after another (where they are along it, from the back)
		for i = 0, 2 do
			local s = 20.5 + i * 5
			local p = 0.5 + 0.5 * math.sin((t or 0/0) * 7 - i * 1.3)
			local x = (sx or 0/0) + ux * s
			local y = (sy or 0/0) + uy * s
			if (left or 0/0) <= 0.15 and math.sin((t or 0/0) * 30) < 0 then
				continue
			end
			M_arena_pixfx.glowAt(nil, ctx, x, y, 3 + p * 2, JS.arr({[0] = JS.arr({[0] = 0, "rgba(200, 150, 255, " .. JS.str(0.12 + 0.18 * p) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(140, 70, 255, 0)", length = 2})), length = 2}))
		end
	end

	-- Off the muzzle at (x, y) as it fires along a (k 0..1): rings of violet and gold thrown forward along the shot, each
	-- further out and wider, thinning out; a flash; sparks of gold.
	M.drawVioletMuzzle = function(self, ctx, x, y, a, k, t, seed)
		if (k or 0/0) >= 1 then
			return
		end
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local nx = -uy
		local ny = ux
		M_arena_pixfx.glowAt(nil, ctx, x, y, 14 + 10 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(230, 200, 255, " .. JS.str(0.7 * (1 - (k or 0/0)) ^ 2) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(160, 90, 255, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				for j = 0, 2 do
					local q = math.min(1, (k or 0/0) * 1.6 + j * 0.1)
					local d = 3 + j * 7 + q * (8 + j * 6)
					local w = 3 + j * 1.5 + q * (5 + j * 3)
					ctx.globalAlpha = (1 - (k or 0/0)) * (1 - j * 0.2)
					ctx.fillStyle = (if j == 0 then "#ffffff" else (if j == 1 then M.V.lite else "#ffd85a"))
					-- (a ring seen edge on: a thin ellipse across the line of the shot)
					for i = 0, 27 do
						local b = i / 28 * 3.141592653589793 * 2
						local ex = math.cos(b) * (1 + q)
						local ey = math.sin(b) * w
						ctx:fillRect(math.floor((((x or 0/0) + ux * (d + ex) or 0/0) + nx * ey or 0/0) + 0.5), math.floor((((y or 0/0) + uy * (d + ex) or 0/0) + ny * ey or 0/0) + 0.5), 1, 1)
					end
				end
				for i = 0, 9 do
					local s = 2 + (M.hash(nil, i, 1, seed) or 0/0) * 26 * math.min(1, (k or 0/0) * 2)
					local j = ((M.hash(nil, i, 2, seed) or 0/0) - 0.5) * 14 * (k or 0/0)
					ctx.globalAlpha = 1 - (k or 0/0)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ffd85a" else M.V.pale)
					ctx:fillRect(math.floor((((x or 0/0) + ux * s or 0/0) + nx * j or 0/0) + 0.5), math.floor((((y or 0/0) + uy * s or 0/0) + ny * j or 0/0) + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- The line a shot leaves from (x0, y0) to where it stopped (x1, y1), lingering, k 0..1 as it goes: a thin violet line
	-- with gold glints running along it, breaking up into motes as it fades.
	M.drawVioletTrace = function(self, ctx, x0, y0, x1, y1, k, t, seed)
		local dx = (x1 or 0/0) - (x0 or 0/0)
		local dy = (y1 or 0/0) - (y0 or 0/0)
		local L = JS.hypot(dx, dy)
		if L < 2 or (k or 0/0) >= 1 then
			return
		end
		local ux = dx / L
		local uy = dy / L
		M.lit(nil, ctx, function(_)
				for i = 0, L - 1e-9 do
					if (M.hash(nil, math.floor(i / 2), 4, seed) or 0/0) < (k or 0/0) * 1.2 then
						continue
					end
					ctx.globalAlpha = (1 - (k or 0/0)) * 0.55
					ctx.fillStyle = M.V.mid
					ctx:fillRect(math.floor(((x0 or 0/0) + ux * i or 0/0) + 0.5), math.floor(((y0 or 0/0) + uy * i or 0/0) + 0.5), 1, 1)
				end
				for i = 0, 17 do
					local s = math.fmod(((M.hash(nil, i, 5, seed) or 0/0) + (t or 0/0) * 0.6 or 0/0), 1) * L
					local tw = math.sin((t or 0/0) * 20 + i * 3)
					if tw < 0 then
						continue
					end
					local x = math.floor(((x0 or 0/0) + ux * s or 0/0) + 0.5)
					local y = math.floor(((y0 or 0/0) + uy * s or 0/0) - (k or 0/0) * 8 * (M.hash(nil, i, 6, seed) or 0/0) + 0.5)
					ctx.globalAlpha = (1 - (k or 0/0)) * tw
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#ffd85a" else "#ffffff")
					ctx:fillRect(x - 1, y, 3, 1)
					ctx:fillRect(x, y - 1, 1, 3)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- Its shot at (x, y), going (dx, dy) (unit): a white-hot round, a violet tail len long behind it - wavering, thinning
	-- and breaking up toward its end, motes shed off it.
	M.drawVioletShot = function(self, ctx, x, y, dx, dy, len, t, seed)
		local nx = -(dy or 0/0)
		local ny = dx
		local L = math.max(1, math.floor((len or 0/0) + 0.5))
		M.lit(nil, ctx, function(_)
				for i = 0, L do
					local k = 1 - i / L
					local px = (x or 0/0) - (dx or 0/0) * i
					local py = (y or 0/0) - (dy or 0/0) * i
					local wob = math.sin((i * 0.3 - (t or 0/0) * 30 + (seed or 0/0) or 0/0)) * (1 - k) * 1.6
					if k < 0.3 and (M.hash(nil, i, 1, seed) or 0/0) > k * 3 then
						continue
					end
					ctx.globalAlpha = 0.2 + 0.8 * k
					ctx.fillStyle = M.V.mid
					ctx:fillRect(math.floor(px + nx * (wob - 1) + 0.5), math.floor(py + (ny or 0/0) * (wob - 1) + 0.5), 1, 1)
					ctx:fillRect(math.floor(px + nx * (wob + 1) + 0.5), math.floor(py + (ny or 0/0) * (wob + 1) + 0.5), 1, 1)
					ctx.fillStyle = (if k > 0.85 then "#ffffff" else (if k > 0.5 then M.V.pale else M.V.lite))
					ctx:fillRect(math.floor(px + nx * wob + 0.5), math.floor(py + (ny or 0/0) * wob + 0.5), 1, 1)
					if k > 0.6 and k < 0.95 then
						ctx.globalAlpha = 0.25 * k
						ctx.fillStyle = M.V.deep
						ctx:fillRect(math.floor(px + nx * (wob - 2) + 0.5), math.floor(py + (ny or 0/0) * (wob - 2) + 0.5), 1, 1)
						ctx:fillRect(math.floor(px + nx * (wob + 2) + 0.5), math.floor(py + (ny or 0/0) * (wob + 2) + 0.5), 1, 1)
					end
				end
				-- motes coming off the tail
				for j = 0, 5 do
					local i = math.floor((M.hash(nil, j, 2, seed) or 0/0) * L)
					local k = 1 - i / L
					local off = ((M.hash(nil, j, 3, seed) or 0/0) - 0.5) * 10 * (1 - k) + math.sign((M.hash(nil, j, 4, seed) or 0/0) - 0.5) * 2
					ctx.globalAlpha = 0.7 * k
					ctx.fillStyle = (if JS.truthy(math.fmod(j, 2)) then M.V.pale else "#ffd85a")
					ctx:fillRect(math.floor((x or 0/0) - (dx or 0/0) * i + nx * off + 0.5), math.floor((y or 0/0) - (dy or 0/0) * i + (ny or 0/0) * off + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(math.floor((x or 0/0) - 1 + 0.5), math.floor((y or 0/0) - 1 + 0.5), 3, 3)
				ctx.fillStyle = M.V.pale
				ctx:fillRect(math.floor((x or 0/0) - 2 + 0.5), math.floor((y or 0/0) + 0.5), 1, 1)
				ctx:fillRect(math.floor(((x or 0/0) + 2 or 0/0) + 0.5), math.floor((y or 0/0) + 0.5), 1, 1)
				ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) - 2 + 0.5), 1, 1)
				ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor(((y or 0/0) + 2 or 0/0) + 0.5), 1, 1)
			end)
		M_arena_pixfx.glowAt(nil, ctx, x, y, 14, JS.arr({[0] = JS.arr({[0] = 0, "rgba(200, 150, 255, 0.5)", length = 2}), (JS.arr({[0] = 1, "rgba(120, 50, 255, 0)", length = 2})), length = 2}))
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
	M.G = JS.ordered({
			ink = "#1e1004",
			deep = "#8a5a0a",
			mid = "#e0a820",
			lite = "#ffd85a",
			glint = "#fff6c8",
			grip = "#3a1450",
			wrap = "#7a3aa8",
			gem = "#e07aff",
		}, {"ink", "deep", "mid", "lite", "glint", "grip", "wrap", "gem"})
	M.V = JS.ordered({deep = "#3a0a7a", mid = "#7a3aff", lite = "#b88aff", pale = "#e8d8ff"}, {"deep", "mid", "lite", "pale"})
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
	-- ---------- golden fangs ----------
	-- The two daggers, pointing along a (the middle at x, y): each drawn once for each of 32 ways it can point, kept.
	-- A fang: long and slender, a gold blade sweeping to a point with a white edge and a violet line down it, a swept
	-- guard, a wrapped grip, a violet stone at the pommel. The mark: a kunai - a leaf of dark steel edged in gold with a
	-- crimson heart, a short grip bound in red, a gold ring at its end.
	M.FANG_TURNS = 32
	M.FANG_SIZE = 29
	M.fangArt = JS.ordered({fang = JS.arr({length = 0}), mark = JS.arr({length = 0})}, {"fang", "mark"})
	M.K = JS.ordered({steel = "#2a2430", steelHi = "#5a5068", red = "#ff3a4a", redLo = "#8a1020", ring = "#ffd25a"}, {"steel", "steelHi", "red", "redLo", "ring"})
	-- ---------- aurum ----------
	M.GUN_LEN = 42
end
return hoist, run
end
