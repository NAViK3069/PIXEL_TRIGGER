-- arena/flame.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/flame.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- A flame of radius r at (x, y), streaming toward (tx, ty) - straight up for
	-- something just burning, out behind for something moving fast. len: how far
	-- the tongue runs (in r). t: time; seed: so two flames don't flicker together.
	M.drawFlame = function(self, ctx, x, y, r, t, seed, tx, ty, len)
		if seed == nil then
			seed = 0
		end
		if tx == nil then
			tx = 0
		end
		if ty == nil then
			ty = -1
		end
		if len == nil then
			len = 2.2
		end
		if (r or 0/0) < 0.8 then
			return
		end
		local cx = math.floor((x or 0/0) + 0.5)
		local cy = math.floor((y or 0/0) + 0.5)
		local L = (r or 0/0) * (len or 0/0)
		local box = math.ceil(((L + (r or 0/0) or 0/0) + 1 or 0/0))
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		local gr = ctx:createRadialGradient(cx, cy, 0, cx, cy, (r or 0/0) * 3.4)
		gr:addColorStop(0, "rgba(255, 150, 50, 0.5)")
		gr:addColorStop(0.45, "rgba(255, 90, 20, 0.18)")
		gr:addColorStop(1, "rgba(255, 60, 0, 0)")
		ctx.fillStyle = gr
		ctx:fillRect(cx - (r or 0/0) * 3.4, cy - (r or 0/0) * 3.4, (r or 0/0) * 6.8, (r or 0/0) * 6.8)
		ctx:restore()
		local tick = math.floor((t or 0/0) * 24)
		for j = -box, box do
			for i = -box, box do
				local u = i * (tx or 0/0) + j * (ty or 0/0)
				local v = -i * (ty or 0/0) + j * (tx or 0/0)
				-- a teardrop: round at the root, narrowing to a point down the stream
				local w = (if u < 0 then math.sqrt(math.max(0, (r or 0/0) * (r or 0/0) - u * u)) else (r or 0/0) * (1 - u / L))
				if w <= 0.2 then
					continue
				end
				-- licking tongues: noise that runs down the stream, a wave across it
				local n = M.hash(nil, math.floor(u - (t or 0/0) * 26 + 0.5), math.floor(v * 0.8 + 0.5), (seed or 0/0) + tick * 0.13)
				local wave = math.sin(u * 0.7 - (t or 0/0) * 16 + (seed or 0/0) * 3 + v * 0.9) * 0.18
				local heat = 1 - math.abs(v) / w - math.max(0, u) / L * 0.75 + ((n or 0/0) - 0.5) * 0.55 + wave
				if heat <= 0.02 then
					continue
				end
				local col = M.HEAT[M.HEAT.length - 1][1]
				for _, _v in JS.nextItem, M.HEAT, -1 do
					local h, c = _v[0], _v[1]
					if heat >= (h or 0/0) then
						col = c
						break
					end
				end
				ctx.fillStyle = col
				ctx:fillRect(cx + i, cy + j, 1, 1)
			end
		end
	end

	M.drawBlast = function(self, ctx, x, y, k, t, seed, ax, ay)
		M_arena_pixfx.drawPixels(nil, ctx, x, y, 200, M.FIRE, function(_, g) return M.paintBlast(nil, ctx, g, math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5), k, seed, ax, ay) end)
	end

	M.paintBlast = function(self, ctx, g, rx, ry, k, seed, ax, ay)
		local rnd = function(_, i, j) return M.hash(nil, i, j, seed) end
		local span = function(_, a, b) return math.max(0, math.min(1, ((k or 0/0) - (a or 0/0)) / ((b or 0/0) - (a or 0/0)))) end
		local ang = math.atan2((ay or 0/0), (ax or 0/0))
		g:rotate(ang)
		-- the glows, smooth, on the scene itself
		local glow = function(_, gx, r, stops)
				ctx:save()
				ctx.globalCompositeOperation = "lighter"
				ctx:translate(rx, ry)
				ctx:rotate(ang)
				local gr = ctx:createRadialGradient(gx, 0, 0, gx, 0, r)
				for _, _v in JS.of(stops) do
					local o, col = _v[0], _v[1]
					gr:addColorStop(o, col)
				end
				ctx.fillStyle = gr
				ctx:fillRect((gx or 0/0) - (r or 0/0), -(r or 0/0), (r or 0/0) * 2, (r or 0/0) * 2)
				ctx:restore()
			end
		-- streaks of speed back along the line (solid, and going by getting shorter - a faded one would only dither into dots)
		local sl = 1 - (span(nil, 0.05, 0.42) or 0/0)
		do
			local i = 0
			while i < 7 and sl > 0 do
				do
					local oy = math.floor(((rnd(nil, i, 1) or 0/0) - 0.5) * 24 + 0.5)
					local len = math.floor((55 + (rnd(nil, i, 2) or 0/0) * 60) * (0.3 + 0.7 * sl) + 0.5)
					g.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#fff4dc" else "#ffa52a")
					g:fillRect(math.floor(6 + (span(nil, 0, 0.42) or 0/0) * 26 - len + 0.5), oy, len, (if JS.truthy(math.fmod(i, 2)) then 0.5 else 1))
				end
				i = i + 1
			end
		end
		-- the fireball round the fist: swells, holds, burns away (in bands, once it's snapped to the palette)
		local fb = (if (k or 0/0) < 0.1 then 0.75 + 2.5 * (k or 0/0) else 1 - (span(nil, 0.1, 0.5) or 0/0))
		if fb > 0 then
			local R_ = 4 + 15 * fb
			local cx = -4
			glow(nil, cx, R_ * 2.6, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 150, 50, " .. JS.str(0.55 * fb) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 80, 0, 0)", length = 2})), length = 2}))
			local gr = g:createRadialGradient(cx + R_ * 0.35, 0, 0, cx, 0, R_)
			gr:addColorStop(0, "#ffffff")
			gr:addColorStop(0.28, "#ffe27a")
			gr:addColorStop(0.55, "#ffa52a")
			gr:addColorStop(0.8, "#f2661a")
			gr:addColorStop(0.93, "#c8381a")
			gr:addColorStop(1, "rgba(200, 56, 26, 0)")
			g.globalAlpha = math.min(1, fb * 1.4)
			g.fillStyle = gr
			g:beginPath()
			g:arc(cx, 0, R_, 0, 6.283185307179586)
			g:fill()
			g.globalAlpha = 1
		end
		-- shock-waves: white crescents, bowed out ahead, running on and thinning out
		for i = 0, 2 do
			local kk = span(nil, i * 0.045, 0.34 + i * 0.05)
			if (kk or 0/0) <= 0 or (kk or 0/0) >= 1 then
				continue
			end
			local fade = 1 - (kk or 0/0)
			local r = 11 + i * 5 + (kk or 0/0) * 12
			M.crescent(nil, g, (-10) + (kk or 0/0) * 24 + i * 3, r, 1.05 - i * 0.12, 1.2 + 2.4 * fade, "rgba(255, 255, 255, " .. JS.str(0.95 * fade) .. ")")
		end
		-- the burst: a white star of jagged spikes, longest straight on
		local grow = span(nil, 0.05, 0.15)
		local keep = 1 - (span(nil, 0.2, 0.55) or 0/0)
		if (grow or 0/0) > 0 and keep > 0 then
			local sc = (grow or 0/0) * (0.7 + 0.3 * keep)
			local bx = 12
			glow(nil, bx, 46 * sc, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 245, 230, " .. JS.str(0.7 * keep) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(255, 150, 120, " .. JS.str(0.25 * keep) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 90, 60, 0)", length = 2})), length = 3}))
			-- a solid white body with spikes off it: each spike's tip, then the notch between it and the next
			local N = 16
			local pts = JS.arr({length = 0})
			for i = 0, N - 1e-9 do
				local a = (i + 0.5) / N * 3.141592653589793 * 2 - 3.141592653589793 + ((rnd(nil, i, 4) or 0/0) - 0.5) * 0.2
				local fwd = math.max(0, math.cos(a))
				local L = (12 + 34 * fwd ^ 2.5 + (rnd(nil, i, 5) or 0/0) * (3 + 12 * fwd)) * sc
				pts:push(JS.arr({[0] = bx + math.cos(a) * L, math.sin(a) * L * 0.8, length = 2}))
				local a2 = a + 3.141592653589793 / N
				local f2 = math.max(0, math.cos(a2))
				local l2 = (8 + 10 * f2) * sc
				pts:push(JS.arr({[0] = bx + math.cos(a2) * l2, math.sin(a2) * l2 * 0.8, length = 2}))
			end
			local shape = function(_, scale)
					g:beginPath()
					pts:forEach(function(_, _p1, i)
							local px, py = _p1[0], _p1[1]
							return JS.fcall((if i and i ~= 0 and i == i then g.lineTo else g.moveTo), g, bx + ((px or 0/0) - bx) * (scale or 0/0), (py or 0/0) * (scale or 0/0))
						end)
					g:closePath()
				end
			g.globalAlpha = keep
			shape(nil, 1)
			g.lineJoin = "miter"
			g.strokeStyle = "#ff8c7c"
			g.lineWidth = 1
			g:stroke()
			g.fillStyle = "#fff4dc"
			g:fill()
			shape(nil, 0.6)
			g.fillStyle = "#ffffff"
			g:fill()
			g.globalAlpha = 1
		end
		-- white splinters flung out of it
		local sk = span(nil, 0.07, 0.55)
		if (sk or 0/0) > 0 and (sk or 0/0) < 1 then
			for i = 0, 6 do
				local a = (if (rnd(nil, i, 6) or 0/0) < 0.5 then -1 else 1) * (0.45 + (rnd(nil, i, 7) or 0/0) * 1.7)
				local d = 12 + (sk or 0/0) * (30 + (rnd(nil, i, 8) or 0/0) * 30)
				M.shard(nil, g, 12 + math.cos(a) * d, math.sin(a) * d * 0.85, a, (9 + (rnd(nil, i, 9) or 0/0) * 6) * (1 - (sk or 0/0) * 0.4), 1 - (sk or 0/0))
			end
		end
	end

	-- A crescent bowed toward +x: the arc of a circle of radius r centred at
	-- (cx - r, 0), `span` either side, `thick` at its middle and pointed at the ends.
	M.crescent = function(self, ctx, cx, r, span, thick, color)
		local ox = (cx or 0/0) - (r or 0/0)
		ctx:beginPath()
		ctx:arc(ox, 0, r, -(span or 0/0), span)
		ctx:arc(ox - (thick or 0/0), 0, r, span, -(span or 0/0), true)
		ctx:closePath()
		ctx.fillStyle = color
		ctx:fill()
	end

	-- A splinter of white lightning at (x, y), pointing along a, length L - a red edge round it.
	M.shard = function(self, ctx, x, y, a, L, alpha)
		ctx:save()
		ctx:translate(x, y)
		ctx:rotate(a)
		ctx.globalAlpha = alpha
		ctx:beginPath()
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0, 0, length = 2}), JS.arr({[0] = (L or 0/0) * 0.5, -2.4, length = 2}), JS.arr({[0] = (L or 0/0) * 0.42, -0.4, length = 2}), JS.arr({[0] = L, 0, length = 2}), JS.arr({[0] = (L or 0/0) * 0.5, 2.4, length = 2}), (JS.arr({[0] = (L or 0/0) * 0.58, 0.4, length = 2})), length = 6}), -1 do
			local px, py = _v[0], _v[1]
			ctx:lineTo(px, py)
		end
		ctx:closePath()
		ctx.strokeStyle = "#e8463a"
		ctx.lineWidth = 1
		ctx:stroke()
		ctx.fillStyle = "#ffffff"
		ctx:fill()
		ctx:restore()
	end

	-- Charging, round the body at (x, feet y), k 0..1: two ribbons of fire spiralling up round you, turning; a ring of heat
	-- at the feet with cracks of fire running out from it; embers rising; and round the fist at (fx, fy) a turning ring of
	-- flame, tightening.
	M.drawFireSwirl = function(self, ctx, x, y, fx, fy, k, t, seed)
		M_arena_pixfx.glowAt(nil, ctx, x, (y or 0/0) - 12, 28 + 20 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 130, 40, " .. JS.str(0.15 + 0.25 * (k or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 70, 0, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				-- the ribbons, up and round
				for r = 0, 1 do
					for i = 0, 39 do
						local u = i / 40
						local a = u * 3.141592653589793 * 4 + (t or 0/0) * (7 + 3 * (k or 0/0)) + r * 3.141592653589793
						local R_ = (9 + 6 * (k or 0/0)) * (1 - u * 0.35)
						local px = (x or 0/0) + math.cos(a) * R_
						local py = (y or 0/0) - u * (30 + 10 * (k or 0/0)) + math.sin(a) * R_ * 0.25
						local front = math.sin(a) > 0
						local on = M.there(nil, 0.5 + 0.5 * (k or 0/0) - (M.flow(nil, i + r * 50, (t or 0/0) * 9) or 0/0))
						if (on or 0/0) <= 0 then
							continue
						end
						ctx.globalAlpha = (on or 0/0) * (if front then 0.9 else 0.4) * (1 - u * 0.6) * (0.3 + 0.7 * (k or 0/0))
						ctx.fillStyle = (if u < 0.3 then M.F.yellow else (if u < 0.65 then M.F.orange else M.F.red))
						ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor(py + 0.5), 1, (if front then 2 else 1))
					end
				end
				-- the ring of heat at the feet, and cracks of fire out from it
				ctx.globalAlpha = 0.4 + 0.5 * (k or 0/0)
				ctx.fillStyle = M.F.orange
				M_arena_pixfx.pixArc(nil, ctx, x, (y or 0/0) - 1, 10 + 12 * (k or 0/0), 2 + 2 * (k or 0/0), 0, (t or 0/0) * 3, (t or 0/0) * 3 + 5.026548245743669)
				ctx.fillStyle = M.F.yellow
				M_arena_pixfx.pixArc(nil, ctx, x, (y or 0/0) - 1, 7 + 8 * (k or 0/0), 1.5 + 1.5 * (k or 0/0), 0, -(t or 0/0) * 4, -(t or 0/0) * 4 + 3.141592653589793)
				for i = 0, 5 do
					local dir = (if JS.truthy(math.fmod(i, 2)) then 1 else -1)
					local L = (6 + (M.hash(nil, i, 4, seed) or 0/0) * 14) * (k or 0/0)
					for s = 0, L - 1e-9 do
						ctx.globalAlpha = (1 - s / L) * (k or 0/0)
						ctx.fillStyle = (if s < 3 then M.F.yellow else M.F.deep)
						ctx:fillRect(math.floor(((x or 0/0) + dir * (8 + s + i) or 0/0) + 0.5), math.floor((y or 0/0) - (if (M.hash(nil, i, s, seed) or 0/0) > 0.7 then 1 else 0) + 0.5), 1, 1)
					end
				end
				-- embers rising
				for i = 0, 10 + 16 * (k or 0/0) - 1e-9 do
					local ph = math.fmod(((t or 0/0) * (1 + (M.hash(nil, i, 1, seed) or 0/0) or 0/0) + (M.hash(nil, i, 2, seed) or 0/0) or 0/0), 1)
					ctx.globalAlpha = (1 - ph) * (0.4 + 0.6 * (k or 0/0))
					ctx.fillStyle = (if (M.hash(nil, i, 3, seed) or 0/0) > 0.5 then M.F.ember else M.F.orange)
					ctx:fillRect(math.floor((((x or 0/0) + ((M.hash(nil, i, 5, seed) or 0/0) - 0.5) * 30 or 0/0) + math.sin((t or 0/0) * 4 + i) * 2 or 0/0) + 0.5), math.floor((y or 0/0) - 2 - ph * 46 + 0.5), 1, 1)
				end
				-- round the fist: a ring of flame, turning, tightening
				for i = 0, 15 do
					local a = i / 16 * 3.141592653589793 * 2 + (t or 0/0) * 12
					local R_ = 9 - 4 * (k or 0/0) + math.sin((t or 0/0) * 20 + i) * 0.6
					ctx.globalAlpha = 0.5 + 0.5 * (k or 0/0)
					ctx.fillStyle = (if math.fmod(i, 4) == 0 then M.F.white else (if JS.truthy(math.fmod(i, 2)) then M.F.yellow else M.F.orange))
					ctx:fillRect(math.floor(((fx or 0/0) + math.cos(a) * R_ or 0/0) + 0.5), math.floor(((fy or 0/0) + math.sin(a) * R_ or 0/0) + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- Off: a ring of fire thrown out where the dash starts, at (x, y), k 0..1.
	M.drawFireGo = function(self, ctx, x, y, a, k)
		if (k or 0/0) >= 1 then
			return
		end
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 1 - (k or 0/0)
				ctx.fillStyle = (if (k or 0/0) < 0.3 then M.F.white else M.F.orange)
				M_arena_pixfx.pixArc(nil, ctx, x, y, 6 + 26 * (k or 0/0), 10 + 30 * (k or 0/0), a, 0, 6.283185307179586)
				ctx.fillStyle = M.F.red
				M_arena_pixfx.pixArc(nil, ctx, x, y, 4 + 18 * (k or 0/0), 7 + 20 * (k or 0/0), a, 0, 6.283185307179586)
				ctx.globalAlpha = 1
			end)
	end

	-- Behind the dash: a helix of fire wound round the way it went (pts: newest first; a: the way it's going).
	M.drawFireHelix = function(self, ctx, pts, a, t, seed)
		if not (pts and pts ~= 0 and pts ~= "") or (JS.len(pts) or 0/0) < 2 then
			return
		end
		local nx = -math.sin((a or 0/0))
		local ny = math.cos((a or 0/0))
		M.lit(nil, ctx, function(_)
				local n = 0
				for i = 1, (JS.len(pts) or 0/0) - 1 do
					local p = pts[i - 1]
					local q = pts[i]
					local d = JS.hypot((q.x or 0/0) - (p.x or 0/0), (q.y or 0/0) - (p.y or 0/0))
					local steps = math.max(1, math.ceil(d))
					do
						local s = 0
						while s < steps do
							do
								local k = 1 - (i - 1 + s / steps) / (JS.len(pts) or 0/0)
								local x = (p.x or 0/0) + ((q.x or 0/0) - (p.x or 0/0)) * s / steps
								local y = ((p.y or 0/0) + ((q.y or 0/0) - (p.y or 0/0)) * s / steps or 0/0) - 15
								for r = 0, 1 do
									local w = math.sin((n * 0.45 - (t or 0/0) * 30 + r * 3.141592653589793 + (seed or 0/0) or 0/0)) * (7 * k + 2)
									ctx.globalAlpha = k
									ctx.fillStyle = (if k > 0.7 then M.F.white else (if k > 0.4 then M.F.yellow else M.F.deep))
									ctx:fillRect(math.floor(((x or 0/0) + nx * w or 0/0) + 0.5), math.floor(y + ny * w + 0.5), 1, 1)
								end
								if (M.hash(nil, n, 8, seed) or 0/0) > 0.9 then
									ctx.globalAlpha = k
									ctx.fillStyle = M.F.ember
									ctx:fillRect(math.floor(((x or 0/0) + nx * ((M.hash(nil, n, 9, seed) or 0/0) - 0.5) * 18 or 0/0) + 0.5), math.floor(y + ny * ((M.hash(nil, n, 9, seed) or 0/0) - 0.5) * 18 + 0.5), 1, 1)
								end
							end
							s = s + 1
							n = n + 1
						end
					end
				end
				ctx.globalAlpha = 1
			end)
	end

	-- Where it lands, at (x, y), the punch going (ax, ay), k 0..1: hit hard enough to crack the world. A flash; jagged
	-- cracks of white-hot light shot out through the air from it, branching, longest ahead, burning orange at their edges;
	-- in the middle a rift torn open - dark, red at its heart, a rim of fire round it - closing as it fades; shards of the
	-- broken air flung out; a thin ring of white going out; fire blooming and embers falling.
	M.drawSpaceCrack = function(self, ctx, x, y, ax, ay, k, t, seed)
		if (k or 0/0) >= 1 then
			return
		end
		local fade = 1 - (k or 0/0)
		local grow = math.min(1, (k or 0/0) * 5)
		local aa = math.atan2((ay or 0/0), (ax or 0/0))
		M_arena_pixfx.glowAt(nil, ctx, x, y, 26 + 60 * math.min(1, (k or 0/0) * 2), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 245, 220, " .. JS.str(0.8 * fade * fade) .. ")", length = 2}), JS.arr({[0] = 0.3, "rgba(255, 140, 50, " .. JS.str(0.4 * fade) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 70, 0, 0)", length = 2})), length = 3}))
		-- the rift: dark, ragged, closing
		local R_ = (5 + 6 * math.min(1, (k or 0/0) * 4)) * (1 - math.max(0, (k or 0/0) - 0.45) / 0.55)
		if R_ > 0.6 then
			for j = -math.ceil(R_ * 1.4), math.ceil(R_ * 1.4) do
				for i = -math.ceil(R_), math.ceil(R_) do
					local d = JS.hypot(i, j * 0.72) / (R_ * (0.8 + 0.35 * (M.hash(nil, math.floor(math.atan2(j, i) * 4 + 0.5), 1, seed) or 0/0)))
					if d > 1 then
						continue
					end
					ctx.fillStyle = (if d < 0.35 then "#5a0a10" else (if d < 0.8 then "#14040a" else "#ff6a1a"))
					ctx:fillRect(math.floor((x or 0/0) + 0.5) + i, math.floor((y or 0/0) + 0.5) + j, 1, 1)
				end
			end
		end
		M.lit(nil, ctx, function(_)
				-- the cracks: jagged, branching, shot out from it
				for b = 0, 8 do
					local base = aa + b / 9 * 3.141592653589793 * 2 + ((M.hash(nil, b, 2, seed) or 0/0) - 0.5) * 0.5
					local ahead = math.max(0, math.cos(base - aa))
					local segs = math.floor((4 + 4 * (M.hash(nil, b, 3, seed) or 0/0) + 4 * ahead) * grow + 0.5)
					local px = x
					local py = y
					local a = base
					for sgm = 0, segs - 1e-9 do
						a = a + ((M.hash(nil, b, sgm, seed) or 0/0) - 0.5) * 1.1
						local L = 5 + 3 * (M.hash(nil, b, sgm + 20, seed) or 0/0)
						local qx = (px or 0/0) + math.cos(a) * L
						local qy = (py or 0/0) + math.sin(a) * L
						local far = sgm / 12
						ctx.globalAlpha = fade * (1 - far * 0.5)
						ctx.fillStyle = "#ff8a2a"
						M_arena_pixfx.pixLine(nil, ctx, (px or 0/0) + 1, py, (qx or 0/0) + 1, qy)
						M_arena_pixfx.pixLine(nil, ctx, px, (py or 0/0) + 1, qx, (qy or 0/0) + 1)
						ctx.fillStyle = (if far < 0.4 then "#ffffff" else "#ffe8a8")
						M_arena_pixfx.pixLine(nil, ctx, px, py, qx, qy)
						-- (a branch off it, now and then)
						if (M.hash(nil, b, sgm, (seed or 0/0) + 9) or 0/0) > 0.72 then
							local ba = a + (if (M.hash(nil, b, sgm, 31) or 0/0) > 0.5 then 0.8 else -0.8)
							local bx = (qx or 0/0) + math.cos(ba) * 7
							local by = (qy or 0/0) + math.sin(ba) * 7
							ctx.fillStyle = "#ffb04a"
							M_arena_pixfx.pixLine(nil, ctx, qx, qy, bx, by)
						end
						px = qx
						py = qy
					end
				end
				-- shards of the broken air, flung out
				for i = 0, 11 do
					local a = i / 12 * 3.141592653589793 * 2 + (M.hash(nil, i, 5, seed) or 0/0)
					local d = 6 + (k or 0/0) * (40 + 30 * (M.hash(nil, i, 6, seed) or 0/0))
					local sx = math.floor(((x or 0/0) + math.cos((a or 0/0)) * d or 0/0) + 0.5)
					local sy = math.floor((((y or 0/0) + math.sin((a or 0/0)) * d or 0/0) + 30 * (k or 0/0) * (k or 0/0) or 0/0) + 0.5)
					ctx.globalAlpha = fade
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#ffe8a8" else "#ffffff")
					local L = 1 + math.floor(2 * (M.hash(nil, i, 7, seed) or 0/0) + 0.5)
					M_arena_pixfx.pixLine(nil, ctx, sx, sy, sx + math.cos(((a or 0/0) + 1.2 or 0/0)) * L, sy + math.sin(((a or 0/0) + 1.2 or 0/0)) * L)
					ctx.fillStyle = "#ff6a1a"
					ctx:fillRect(sx, sy + 1, 1, 1)
				end
				-- a thin ring of white going out
				ctx.globalAlpha = fade * 0.8
				ctx.fillStyle = "#ffffff"
				M_arena_pixfx.pixArc(nil, ctx, x, y, 8 + 50 * math.min(1, (k or 0/0) * 2.5), 7 + 42 * math.min(1, (k or 0/0) * 2.5), 0, 0, 6.283185307179586)
				-- embers falling
				for i = 0, 17 do
					local a = (-1.5707963267948966) + ((M.hash(nil, i, 8, seed) or 0/0) - 0.5) * 3
					local sp = 50 + 110 * (M.hash(nil, i, 9, seed) or 0/0)
					local T = (k or 0/0) * 0.6
					ctx.globalAlpha = fade
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ffd27a" else "#ff8a2a")
					ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * sp * T or 0/0) + 0.5), math.floor((((y or 0/0) + math.sin(a) * sp * T or 0/0) + 150 * T * T or 0/0) + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
			end)
		-- fire blooming round the rift, dying down
		if (k or 0/0) < 0.6 then
			M.drawFlame(nil, ctx, x, y, 6 * (1 - (k or 0/0) / 0.6), t, seed, -(ax or 0/0) * 0.3, -1, 1.6)
		end
	end

	M.drawFireBurst = function(self, ctx, x, y, k, t, seed, R_)
		if R_ == nil then
			R_ = 84
		end
		if (k or 0/0) >= 1 then
			return
		end
		local e = 1 - (1 - (k or 0/0)) ^ 3
		local flash = math.max(0, 1 - (k or 0/0) / 0.3)
		local fade = 1 - (k or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, x, y, (R_ or 0/0) * 1.3, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 245, 210, " .. JS.str(0.85 * flash) .. ")", length = 2}), JS.arr({[0] = 0.4, "rgba(255, 140, 40, " .. JS.str(0.45 * fade) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 60, 0, 0)", length = 2})), length = 3}))
		M_arena_pixfx.drawPixels(nil, ctx, x, y, math.ceil((R_ or 0/0) * 2.7), M.FIRE, function(_, g)
				-- the fireball at the heart
				if (k or 0/0) < 0.35 then
					local fr = 6 + 22 * math.min(1, (k or 0/0) * 5)
					local q = 1 - (k or 0/0) / 0.35
					local gr = g:createRadialGradient(0, 0, 0, 0, 0, fr)
					gr:addColorStop(0, "rgba(255, 255, 255, " .. JS.str(q) .. ")")
					gr:addColorStop(0.35, "rgba(255, 226, 122, " .. JS.str(q) .. ")")
					gr:addColorStop(0.7, "rgba(242, 102, 26, " .. JS.str(0.8 * q) .. ")")
					gr:addColorStop(1, "rgba(122, 28, 18, 0)")
					g.fillStyle = gr
					g:beginPath()
					g:arc(0, 0, fr, 0, 6.283185307179586)
					g:fill()
				end
				-- the rings
				local r1 = 10 + e * ((R_ or 0/0) - 10)
				local r2 = math.max(1, 4 + e * ((R_ or 0/0) - 30))
				g.globalAlpha = fade
				g.strokeStyle = "#ffc04a"
				g.lineWidth = 5 * fade + 1
				g:beginPath()
				g:arc(0, 0, r1, 0, 6.283185307179586)
				g:stroke()
				g.strokeStyle = "#fff4dc"
				g.lineWidth = 1.6 * fade + 0.5
				g:beginPath()
				g:arc(0, 0, r1 + 1.5, 0, 6.283185307179586)
				g:stroke()
				g.strokeStyle = "#f2661a"
				g.lineWidth = 2
				g:beginPath()
				g:arc(0, 0, r2, 0, 6.283185307179586)
				g:stroke()
				-- tongues of flame licking out round the ring
				for i = 0, 17 do
					local a = i / 18 * 3.141592653589793 * 2 + (M.hash(nil, i, 1, seed) or 0/0) * 0.3
					local L = (6 + 10 * (M.hash(nil, i, 2, seed) or 0/0)) * fade * (0.6 + 0.4 * math.sin((t or 0/0) * 20 + i))
					g.strokeStyle = (if JS.truthy(math.fmod(i, 3)) then "#ffa52a" else "#ffe27a")
					g.lineWidth = 2 * fade + 0.5
					g:beginPath()
					g:moveTo(math.cos(a) * r1, math.sin(a) * r1)
					g:quadraticCurveTo(math.cos(a + 0.15) * (r1 + L * 0.6), math.sin(a + 0.15) * (r1 + L * 0.6), math.cos(a + 0.05) * (r1 + L), math.sin(a + 0.05) * (r1 + L))
					g:stroke()
				end
				-- shards of ember flung out, turning, falling
				for i = 0, 21 do
					local a = (M.hash(nil, i, 3, seed) or 0/0) * 6.28
					local d = 8 + e * ((R_ or 0/0) * 0.45 + (M.hash(nil, i, 4, seed) or 0/0) * (R_ or 0/0) * 0.6)
					local r = (2 + (M.hash(nil, i, 5, seed) or 0/0) * 2.8) * (1 - (k or 0/0) * 0.6)
					g:save()
					g:translate(math.cos(a) * d, math.sin(a) * d + e * e * 14)
					g:rotate((t or 0/0) * 7 + i)
					g.fillStyle = (if math.fmod(i, 4) == 0 then "#ffffff" else (if JS.truthy(math.fmod(i, 2)) then "#ffe27a" else "#ffa52a"))
					g:beginPath()
					M.hexPts(nil, r):forEach(function(_, _p1, j)
								local px, py = _p1[0], _p1[1]
								return (if j and j ~= 0 and j == j then g:lineTo(px, py) else g:moveTo(px, py))
							end)
					g:closePath()
					g:fill()
					g:restore()
				end
				g.globalAlpha = 1
			end)
		M.lit(nil, ctx, function(_)
				-- glitter all round, twinkling
				for i = 0, 33 do
					local a = (M.hash(nil, i, 6, seed) or 0/0) * 3.141592653589793 * 2
					local d = (R_ or 0/0) * (0.2 + 0.95 * (M.hash(nil, i, 7, seed) or 0/0)) * (0.4 + 0.6 * e)
					local tw = math.sin((t or 0/0) * (14 + 9 * (M.hash(nil, i, 8, seed) or 0/0)) + i * 2)
					if tw < 0.15 then
						continue
					end
					local px = math.floor(((x or 0/0) + math.cos(a) * d or 0/0) + 0.5)
					local py = math.floor(((y or 0/0) + math.sin(a) * d or 0/0) + 0.5)
					local L = (if tw > 0.8 then 2 else 1)
					ctx.globalAlpha = fade * tw
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#fff4dc" else "#ffe066")
					ctx:fillRect(px - L, py, L * 2 + 1, 1)
					ctx:fillRect(px, py - L, 1, L * 2 + 1)
				end
				-- embers raining down after
				for i = 0, 23 do
					local a = (-1.5707963267948966) + ((M.hash(nil, i, 9, seed) or 0/0) - 0.5) * 3.2
					local sp = 60 + 140 * (M.hash(nil, i, 10, seed) or 0/0)
					local T = (k or 0/0) * 0.7
					ctx.globalAlpha = fade
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ffd27a" else "#ff8a2a")
					ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * sp * T or 0/0) + 0.5), math.floor((((y or 0/0) + math.sin(a) * sp * T or 0/0) + 160 * T * T or 0/0) + 0.5), 1, 1)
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
	M.HEAT = JS.arr({[0] = JS.arr({[0] = 0.78, "#fffbe0", length = 2}), JS.arr({[0] = 0.6, "#ffe066", length = 2}), JS.arr({[0] = 0.42, "#ffa92a", length = 2}), JS.arr({[0] = 0.26, "#ff6a1a", length = 2}), JS.arr({[0] = 0.12, "#d8341a", length = 2}), (JS.arr({[0] = 0, "#7a1c12", length = 2})), length = 6})
	-- a hash 0..1 of three numbers (the flicker)
	M.hash = function(_, a, b, c)
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	-- Where the flame fist lands, all along the line of the punch: a great
	-- orange fireball round the fist, white-hot at its heart; white shock-waves
	-- curving out ahead of it like a bow wave; then a white burst bursting out
	-- past it - a star of jagged spikes, longest straight on - with white
	-- splinters flung out from it and streaks of speed running back along the
	-- line. k: 0 .. 1 over its life; (ax, ay): the way the punch went.
	--
	-- It's pixel art like everything else (see pixfx.js): the fire's palette, so
	-- the fireball comes out in bands. Only the soft glow behind it is smooth.
	M.FIRE = M_arena_pixfx.palette(nil, JS.arr({[0] = "#ffffff", "#fff4dc", "#ffe27a", "#ffc04a", "#ffa52a", "#f2661a", "#c8381a", "#7a1c12", "#ff8c7c", "#e8463a", length = 10}))
	-- ---------- the flame fist, grander ----------
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
	M.F = JS.ordered({white = "#fffbe0", yellow = "#ffe066", orange = "#ffa92a", deep = "#ff6a1a", red = "#d8341a", ember = "#ffd27a"}, {"white", "yellow", "orange", "deep", "red", "ember"})
	-- Where it lands, at (x, y), k 0..1, R across: the blue shield's burst, in fire and grander - a white flash and a
	-- fireball at the heart, gone quickly; a thick ring of fire going out, white at its edge, a second inside it; tongues of
	-- flame licking out round the ring; shards of ember (little hexes) flung out turning, falling; glitter all round, and
	-- embers raining down after.
	M.hexPts = function(_, r)
			return G.Array:from({length = 6}, function(_, __, i)
				return JS.arr({[0] = math.cos((i or 0/0) / 6 * 3.141592653589793 * 2) * (r or 0/0), (math.sin((i or 0/0) / 6 * 3.141592653589793 * 2) * (r or 0/0)), length = 2})
			end)
		end
end
return hoist, run
end
