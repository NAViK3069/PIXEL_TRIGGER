-- arena/dragonfx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/dragonfx.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- a set of world pixels, each with its colour; drawn added on, its edge lit, scan lines running down it
	M.pixels = function(self)
		local cells = G.Map.new()
		return {
			set = function(self, x, y, col) cells:set(JS.str(x) .. "," .. JS.str(y), JS.arr({[0] = x, y, col, length = 3})) end,
			draw = function(self, ctx, alpha, t, edge)
			if edge == nil then
				edge = true
			end
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			local scan = math.floor((t or 0/0) * 30)
			local flick = 0.82 + 0.18 * math.sin((t or 0/0) * 37) * math.sin((t or 0/0) * 11)
			for _, _v in JS.of(cells:values()) do
				local x, y, col = _v[0], _v[1], _v[2]
				local rim = edge and ((JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, 1, length = 2}), (JS.arr({[0] = 0, -1, length = 2})), length = 4})):some(function(_, _p1)
								local dx, dy = _p1[0], _p1[1]
								return not cells:has(JS.str((x or 0/0) + (dx or 0/0)) .. "," .. JS.str((y or 0/0) + (dy or 0/0)))
							end))
				ctx.globalAlpha = (alpha or 0/0) * flick * (if math.fmod(((y or 0/0) + scan or 0/0), 4) == 0 then 0.4 else (if rim then 1 else 0.7))
				ctx.fillStyle = (if rim then M.H.edge else col)
				ctx:fillRect(x, y, 1, 1)
			end
			ctx:restore()
		end,
		}
	end

	-- The whole dragon: its head at (hx, hy) going along a, its body back along pts (newest first - where it's been);
	-- fade 0..1 how much of it there is.
	M.drawDragon = function(self, ctx, hx, hy, a, pts, t, fade, seed)
		if (fade or 0/0) <= 0.02 then
			return
		end
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local top = (if math.cos((a or 0/0)) >= 0 then -1 else 1)
		local nx = -uy * top
		local ny = ux * top
		-- ---- the body: back along the way it came, flowing gently, tapering ----
		local body = JS.arr({length = 0})
		local acc = 0
		do
			for i = 1, (JS.len(pts) or 0/0) - 1 do
				local p = pts[i - 1]
				local q = pts[i]
				local d = JS.hypot((q.x or 0/0) - (p.x or 0/0), (q.y or 0/0) - (p.y or 0/0))
				do
					for s = 0, d - 1e-9 do
						do
						local _t1 = acc
						acc = _t1 + 1
							if math.fmod(_t1, 3) == 0 then
								body:push({x = (p.x or 0/0) + ((q.x or 0/0) - (p.x or 0/0)) * s / d, y = (p.y or 0/0) + ((q.y or 0/0) - (p.y or 0/0)) * s / d})
							end
						end
					end
				end
			end
		end
		local N = math.min(body.length, 80)
		local B = M.pixels(nil)
		for i = N - 1, 0, -1 do
			local c = body[i]
			local u = i / math.max(1, N - 1)
			local wob = math.sin((i * 0.09 - (t or 0/0) * 2.4 + (seed or 0/0) or 0/0)) * 4 * math.min(1, u * 3)
			local cx = (c.x or 0/0) - nx * wob
			local cy = (c.y or 0/0) - ny * wob
			local r = 7.5 * (1 - u * 0.72) + 0.8
			for j = -math.ceil(r), math.ceil(r) do
				for k = -math.ceil(r), math.ceil(r) do
					if k * k + j * j > r * r then
						continue
					end
					local v = (k * nx + j * ny) / r
					local col
					if v < (-0.5) then
						col = (if math.fmod(i + j, 3) == 0 then M.H.fill else M.H.belly)
					elseif v > 0.7 then
						col = M.H.hi
					else
						col = (if math.fmod(math.floor(i / 1.6 + (v + 1) * 2.6), 3) == 0 then M.H.scale else (if v > 0.2 then M.H.fill else M.H.fillLo))
					end
					B:set(math.floor(cx + 0.5) + k, math.floor(cy + 0.5) + j, col)
				end
			end
			-- fins of flame along its back
			if math.fmod(i, 5) == 0 and i > 3 then
				local h = 3 + math.floor((M.hash(nil, i, math.floor((t or 0/0) * 10), seed) or 0/0) * 4)
				for s = 1, h do
					B:set(math.floor(cx + nx * (r + s) - ux * s * 0.6 + 0.5), math.floor(cy + ny * (r + s) - uy * s * 0.6 + 0.5), (if s == h then M.H.hi else M.H.mane))
				end
			end
		end
		-- the tail: a tuft of green fire
		if N > 4 then
			local c = body[N - 1]
			for s = 0, 9 do
				for _, j in JS.nextItem, JS.arr({[0] = -1, 0, 1, length = 3}), -1 do
					B:set(math.floor((c.x or 0/0) - ux * s + nx * ((j or 0/0) + math.sin((t or 0/0) * 9 + s) * 1.5 or 0/0) + 0.5), math.floor((c.y or 0/0) - uy * s + ny * ((j or 0/0) + math.sin((t or 0/0) * 9 + s) * 1.5 or 0/0) + 0.5), (if s < 4 then M.H.hi else M.H.mane))
				end
			end
		end
		M_arena_pixfx.glowAt(nil, ctx, (hx or 0/0) - ux * 30, (hy or 0/0) - uy * 30, 70, JS.arr({[0] = JS.arr({[0] = 0, "rgba(60, 255, 150, " .. JS.str(0.16 * (fade or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(30, 200, 110, 0)", length = 2})), length = 2}))
		B:draw(ctx, fade, t)
		-- ---- the head ----
		local Hd = M.pixels(nil)
		local jaw = 0.45 + 0.35 * (0.5 + 0.5 * math.sin((t or 0/0) * 14))
		local cj = math.cos(jaw)
		local sj = math.sin(jaw)
		local at = function(_, u, w)
				return JS.arr({[0] = math.floor(((hx or 0/0) + (ux * (u or 0/0) - uy * top * (w or 0/0)) * 1.7 or 0/0) + 0.5), (math.floor(((hy or 0/0) + (uy * (u or 0/0) + ux * top * (w or 0/0)) * 1.7 or 0/0) + 0.5)), length = 2})
			end
		local step = 0.29411764705882354
		do
			local u = -9
			while u <= 15 do
				do
					do
						local w = -7
						while w <= 9 do
							do
								local col = nil
								-- the lower jaw, gaping: in its own frame, swung down about the hinge
								local lu = (u - 2) * cj - (w + 0.5) * sj
								local lw = (u - 2) * sj + (w + 0.5) * cj
								local crown = ((u + 0.5) / 6.5) ^ 2 + ((w - 1) / 4.6) ^ 2 <= 1
								local snout = u >= 3 and u <= 13 and w >= 0.2 and w <= 3.6 - (u - 3) * 0.13
								local lower = lu >= 1 and lu <= 10.5 and -lw >= 0 and -lw <= 2.4 - lu * 0.1
								if crown then
									col = (if w > 3.4 then M.H.hi else (if w < (-1.5) then M.H.belly else (if math.fmod(math.floor(u * 1.4 + w + 0.5), 3) == 0 then M.H.scale else M.H.fill)))
								elseif snout then
									col = (if w > 2.6 then M.H.hi else M.H.fill)
								elseif lower then
									col = (if -lw > 1.8 then M.H.belly else M.H.fill)
								elseif lu >= 1 and lu <= 10 and lw > 0 and w < 0.2 then
									col = M.H.mouth
								end
								-- the fangs: long ones down off the snout, up off the jaw; small teeth between
								if u > 3 and u < 13 and w < 0.4 and w > (-2.2) then
									local fu = JS.arr({[0] = 5.5, 11, length = 2})
									for _, f in JS.nextItem, fu, -1 do
										if math.abs(u - (f or 0/0)) < 0.45 and w > (-2.2) + math.abs(u - (f or 0/0)) * 2 then
											col = M.H.tooth
										end
									end
									if math.fmod(math.floor(u * 2 + 0.5), 2) == 0 and w > (-0.6) and w < 0.2 and not crown then
										col = M.H.tooth
									end
								end
								if lu > 3 and lu < 11 and lw > (-0.2) and lw < 2.2 then
									for _, f in JS.nextItem, JS.arr({[0] = 4.5, 9.5, length = 2}), -1 do
										if math.abs(lu - (f or 0/0)) < 0.45 and lw < 2.2 - math.abs(lu - (f or 0/0)) * 2 then
											col = M.H.tooth
										end
									end
								end
								if JS.hypot(u - 12, w - 2.4) < 0.6 then
									col = M.H.mouth
								end
								-- the eye, burning white, and the brow over it
								local e = JS.hypot(u - 3.5, w - 2.9)
								if e < 1.3 then
									col = M.H.eye
								elseif u > 2 and u < 6 and w > 3.6 and w < 4.6 then
									col = M.H.horn
								end
								if col and col ~= "" then
									do
										local _t1 = Hd
										_t1:set(JS.unpack(JS.concat(at(nil, u, w), JS.arr({[0] = col, length = 1}))))
									end
								end
							end
							w = w + step
						end
					end
				end
				u = u + step
			end
		end
		-- the horns: swept back
		do
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -1, 4, -12, 9, length = 4}), (JS.arr({[0] = -3, 3.2, -13.5, 5.5, length = 4})), length = 2}), -1 do
				local u0, w0, u1, w1 = _v[0], _v[1], _v[2], _v[3]
				do
					for s = 0, 1, 0.02 do
						local u = (u0 or 0/0) + ((u1 or 0/0) - (u0 or 0/0)) * s
						local w = ((w0 or 0/0) + ((w1 or 0/0) - (w0 or 0/0)) * s or 0/0) + math.sin(s * 3.141592653589793) * 1.4
						do
							local _t1 = Hd
							_t1:set(JS.unpack(JS.concat(at(nil, u, w), JS.arr({[0] = (if s > 0.85 then M.H.eye else M.H.horn), length = 1}))))
						end
						if s < 0.6 then
							do
								local _t1 = Hd
								_t1:set(JS.unpack(JS.concat(at(nil, u, (w or 0/0) - 0.5), JS.arr({[0] = M.H.horn, length = 1}))))
							end
						end
					end
				end
			end
		end
		-- the mane: green fire round the back of its head, flickering
		do
			for i = 0, 29 do
				local ang = 1.5707963267948966 + i / 30 * 3.141592653589793 * 1.1
				local L = 2 + (M.hash(nil, i, math.floor((t or 0/0) * 10), seed) or 0/0) * 5
				do
					for s = 0, L - 1e-9, 0.5 do
						local u = (-1) + math.cos(ang) * (6.5 + s)
						local w = 1 + math.sin(ang) * (4.6 + s * 0.8)
						if u > (-0.5) then
							continue
						end
						do
							local _t1 = Hd
							_t1:set(JS.unpack(JS.concat(at(nil, u, w), JS.arr({[0] = (if s > L - 1.5 then M.H.hi else M.H.mane), length = 1}))))
						end
					end
				end
			end
		end
		Hd:draw(ctx, fade, t)
		-- the whiskers: long, streaming back, waving slow
		local Wk = M.pixels(nil)
		do
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 12, 1.6, 1, length = 3}), (JS.arr({[0] = 11, 0.4, -1, length = 3})), length = 2}), -1 do
				local u0, w0, side = _v[0], _v[1], _v[2]
				do
					for s = 0, 20 - 1e-9, 0.3 do
						local u = (u0 or 0/0) - s
						local w = (w0 or 0/0) + (side or 0/0) * (math.sin((s * 0.3 - (t or 0/0) * 4 + (seed or 0/0) or 0/0)) * 1.8 + s * 0.08)
						do
							local _t1 = Wk
							_t1:set(JS.unpack(JS.concat(at(nil, u, w), JS.arr({[0] = (if s < 10 then M.H.hi else M.H.mane), length = 1}))))
						end
					end
				end
			end
		end
		Wk:draw(ctx, fade, t, false)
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
	-- the hologram's greens (drawn added on: the dark ones all but see-through, the light ones glowing)
	M.H = JS.ordered({
			edge = "#8affc0",
			fill = "#1f9e5e",
			fillLo = "#167a48",
			scale = "#4ae894",
			hi = "#c8ffe4",
			belly = "#5af0a8",
			horn = "#b0ffd4",
			mane = "#4aff9a",
			mouth = "#041a0c",
			tooth = "#f4fff8",
			eye = "#ffffff",
		}, {"edge", "fill", "fillLo", "scale", "hi", "belly", "horn", "mane", "mouth", "tooth", "eye"})
	M.S = 1.7
end
return hoist, run
end
