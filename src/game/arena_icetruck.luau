-- arena/icetruck.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/icetruck.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- (dir: the way it'll be drawn facing - it's drawn turned round for -1, so then its lettering's put on back to front,
	-- to come out the right way round)
	M.truckSprite = function(self, dir)
		if dir == nil then
			dir = 1
		end
		if M.SPRITE[dir] and M.SPRITE[dir] ~= 0 and M.SPRITE[dir] ~= "" then
			return M.SPRITE[dir]
		end
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, 88, 46)
			c = _t1[0]
			g = _t1[1]
		end
		local r = function(_, col, x, y, w, h)
				if w == nil then
					w = 1
				end
				if h == nil then
					h = 1
				end
				g.fillStyle = col
				g:fillRect(x, y, w, h)
			end
		local W1 = "#f6f9fc"
		local W2 = "#e2e9f1"
		local W3 = "#bcc8d6"
		local W4 = "#8e9cae"
		local BL = "#2a74d8"
		local BD = "#1a4a9a"
		local BLL = "#7ab8ff"
		-- the box on the back: insulated white panels, seams, a blue band, frost along the top
		r(nil, W2, 3, 3, 52, 33)
		r(nil, W1, 3, 3, 52, 2)
		r(nil, W3, 3, 3, 2, 33)
		r(nil, W3, 53, 3, 2, 33)
		r(nil, W3, 3, 34, 52, 2)
		for _, x in JS.nextItem, JS.arr({[0] = 16, 29, 42, length = 3}), -1 do
			r(nil, W3, x, 5, 1, 29)
		end
		r(nil, BL, 5, 25, 48, 3)
		r(nil, BD, 5, 28, 48, 1)
		r(nil, BLL, 5, 25, 48, 1)
		-- its mark: a snowflake, and ICE in blue letters
		for i = -4, 4 do
			r(nil, BL, 11 + i, 15)
			r(nil, BL, 11, 15 + i)
			if math.abs(i) < 4 then
				r(nil, BL, 11 + i, 15 + i)
				r(nil, BL, 11 + i, 15 - i)
			end
		end
		r(nil, BLL, 11, 15)
		r(nil, BLL, 7, 15)
		r(nil, BLL, 15, 15)
		r(nil, BLL, 11, 11)
		r(nil, BLL, 11, 19)
		local LET = {I = JS.arr({[0] = "###", ".#.", ".#.", ".#.", ".#.", ".#.", "###", length = 7}), C = JS.arr({[0] = ".###", "#...", "#...", "#...", "#...", "#...", ".###", length = 7}), E = JS.arr({[0] = "####", "#...", "#...", "###.", "#...", "#...", "####", length = 7})}
		local wc, wg
		do
			local _t2 = M_engine_pixel.makeCanvas(nil, 17, 8)
			wc = _t2[0]
			wg = _t2[1]
		end
		local lx = 0
		for _, ch in JS.of("ICE") do
			LET[ch]:forEach(function(_, row, y)
						return JS.concat(row):forEach(function(_, p, x)
							if p == "#" then
								wg.fillStyle = BD
								wg:fillRect(((lx or 0/0) + (x or 0/0) or 0/0) + 1, (y or 0/0) + 1, 1, 1)
								wg.fillStyle = BL
								wg:fillRect((lx or 0/0) + (x or 0/0), y, 1, 1)
							end
						end)
					end)
			lx = (lx or 0/0) + ((JS.len(LET[ch][0]) or 0/0) + 2 or 0/0)
		end
		g:save()
		if (dir or 0/0) < 0 then
			g:translate(57, 0)
			g:scale(-1, 1)
		end
		g:drawImage(wc, 20, 12)
		g:restore()
		-- three ice cubes stacked by the mark
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 38, 17, length = 2}), JS.arr({[0] = 44, 17, length = 2}), (JS.arr({[0] = 41, 12, length = 2})), length = 3}), -1 do
			local x, y = _v[0], _v[1]
			r(nil, "#cfeeff", x, y, 5, 5)
			r(nil, "#ffffff", x, y, 5, 1)
			r(nil, "#ffffff", x, y, 1, 5)
			r(nil, "#6aa8e8", (x or 0/0) + 4, (y or 0/0) + 1, 1, 4)
			r(nil, "#6aa8e8", (x or 0/0) + 1, (y or 0/0) + 4, 4, 1)
		end
		for x = 3, 54 do
			if (M.hash(nil, x, 1) or 0/0) < 0.55 then
				r(nil, (if (M.hash(nil, x, 2) or 0/0) < 0.5 then "#ffffff" else M.I.frost), x, 3 + (if (M.hash(nil, x, 3) or 0/0) < 0.3 then 1 else 0))
			end
		end
		-- the back: hinges, a tail light
		for _, y in JS.nextItem, JS.arr({[0] = 8, 20, 31, length = 3}), -1 do
			r(nil, W4, 4, y, 1, 2)
		end
		r(nil, "#e8343a", 3, 30, 2, 4)
		r(nil, "#ff8a8a", 3, 30, 1, 1)
		-- the fairing over the cab, up on the front of the box (white, shaded underneath)
		local fair = JS.arr({[0] = JS.arr({[0] = 8, 46, 52, length = 3}), JS.arr({[0] = 9, 46, 55, length = 3}), JS.arr({[0] = 10, 46, 57, length = 3}), JS.arr({[0] = 11, 46, 59, length = 3}), JS.arr({[0] = 12, 46, 60, length = 3}), JS.arr({[0] = 13, 46, 61, length = 3}), JS.arr({[0] = 14, 48, 62, length = 3}), (JS.arr({[0] = 15, 51, 62, length = 3})), length = 8})
		for _, _v in JS.nextItem, fair, -1 do
			local y, x0, x1 = _v[0], _v[1], _v[2]
			r(nil, W1, x0, y, (x1 or 0/0) - (x0 or 0/0) + 1, 1)
			r(nil, W3, (x1 or 0/0) - 1, y, 2, 1)
		end
		r(nil, W3, 51, 15, 12, 1)
		-- the cab: roof, the windscreen sloping down to the bonnet, the bonnet out to the front
		for y = 16, 36 do
			local x1 = (if y < 27 then math.floor(68 + (y - 16) * 0.7 + 0.5) else 85)
			r(nil, (if y > 32 then W3 else (if y == 16 or y == 27 then W1 else W2)), 55, y, x1 - 55 + 1, 1)
		end
		-- the side window (dark glass, a streak of light across it), the windscreen's edge
		do
			local y = M.WINDOW[1]
			while (y or 0/0) < ((M.WINDOW[1] or 0/0) + (M.WINDOW[3] or 0/0) or 0/0) do
				do
					local x1 = math.floor(66 + ((y or 0/0) - 18) * 0.7 + 0.5)
					r(nil, "#24384e", 58, y, x1 - 58 + 1, 1)
					r(nil, "#5a86b0", x1 + 1, y, 1, 1)
				end
				y = (y or 0/0) + 1
			end
		end
		for i = 0, 5 do
			r(nil, "#4a6e94", 59 + i, 25 - i)
		end
		r(nil, "#9ac8f0", 58, 18, 9, 1)
		-- the door: its line, its handle; the mirror
		r(nil, W3, 57, 18, 1, 15)
		r(nil, W3, 72, 27, 1, 6)
		r(nil, W3, 57, 32, 16, 1)
		r(nil, "#3a424e", 60, 28, 4, 1)
		r(nil, "#1c2026", 70, 21, 2, 3)
		-- the front: bumper, grille, the headlight
		r(nil, "#1c2026", 73, 33, 13, 4)
		r(nil, "#3a424e", 73, 33, 13, 1)
		r(nil, "#2a3038", 82, 28, 3, 4)
		for _, y in JS.nextItem, JS.arr({[0] = 29, 31, length = 2}), -1 do
			r(nil, "#c8d0da", 82, y, 3, 1)
		end
		r(nil, "#fff6c8", 79, 27, 5, 2)
		r(nil, "#ffffff", 80, 27, 2, 1)
		-- underneath: the chassis, the steps (chrome), the wheel arches
		r(nil, "#16181c", 6, 36, 74, 3)
		r(nil, "#c8d0da", 28, 37, 12, 1)
		r(nil, "#8a94a4", 28, 38, 12, 1)
		r(nil, "#c8d0da", 28, 36, 1, 2)
		r(nil, "#c8d0da", 39, 36, 1, 2)
		for _, _v in JS.nextItem, M.WHEELS, -1 do
			local wx, wy = _v[0], _v[1]
			for y = (wy or 0/0) - 9, (wy or 0/0) do
				for x = (wx or 0/0) - 9, ((wx or 0/0) + 9 or 0/0) do
					if (x - (wx or 0/0)) ^ 2 + (y - (wy or 0/0)) ^ 2 <= 81 then
						r(nil, "#0d0f12", x, y)
					end
				end
			end
		end
		-- icicles hanging off the bottom of the box
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 8, 4, length = 2}), JS.arr({[0] = 11, 2, length = 2}), JS.arr({[0] = 24, 3, length = 2}), JS.arr({[0] = 44, 5, length = 2}), (JS.arr({[0] = 48, 2, length = 2})), length = 5}), -1 do
			local x, len = _v[0], _v[1]
			r(nil, "#a8dcff", x, 36, 1, len)
			r(nil, "#ffffff", x, 36, 1, 1)
		end
		-- the black line round all of it
		local d = g:getImageData(0, 0, 88, 46)
		local p = d.data
		local line = JS.arr({length = 0})
		for y = 0, 45 do
			for x = 0, 87 do
				if JS.truthy(p[(y * 88 + x) * 4 + 3]) then
					continue
				end
				local near = (JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, 1, length = 2}), (JS.arr({[0] = 0, -1, length = 2})), length = 4})):some(function(_, _p1)
								local dx, dy = _p1[0], _p1[1]
								local X = x + (dx or 0/0)
								local Y = y + (dy or 0/0)
								return (X or 0/0) >= 0 and (Y or 0/0) >= 0 and (X or 0/0) < 88 and (Y or 0/0) < 46 and p[((Y or 0/0) * 88 + (X or 0/0) or 0/0) * 4 + 3]
							end)
				if near then
					line:push(x, y)
				end
			end
		end
		do
			for i = 0, line.length - 1, 2 do
				local q = ((line[i + 1] or 0/0) * 88 + (line[i] or 0/0) or 0/0) * 4
				JS.set(p, q, 6)
				do
					local _t3 = q + 1
					JS.set(p, _t3, 8)
				end
				do
					local _t3 = q + 2
					JS.set(p, _t3, 12)
				end
				do
					local _t3 = q + 3
					JS.set(p, _t3, 255)
				end
			end
		end
		g:putImageData(d, 0, 0)
		JS.set(M.SPRITE, dir, c)
		return c
	end

	-- a wheel: the tyre, a steel rim with five spokes turned to `a`
	M.drawWheel = function(self, ctx, x, y, a)
		for dy = -7, 7 do
			for dx = -7, 7 do
				local d2 = dx * dx + dy * dy
				if d2 > 51 then
					continue
				end
				ctx.fillStyle = (if d2 > 30 then (if d2 > 44 then "#08090b" else "#22262c") else (if d2 > 12 then "#c8d0da" else "#8a94a4"))
				ctx:fillRect((x or 0/0) + dx, (y or 0/0) + dy, 1, 1)
			end
		end
		ctx.fillStyle = "#3a424e"
		for i = 0, 4 do
			local b = (a or 0/0) + i * 3.141592653589793 * 2 / 5
			M_arena_pixfx.pixLine(nil, ctx, x, y, (x or 0/0) + math.cos((b or 0/0)) * 3.4, (y or 0/0) + math.sin((b or 0/0)) * 3.4)
		end
		ctx.fillStyle = "#eef4ff"
		ctx:fillRect(x, y, 1, 1)
	end

	-- The truck, its middle at x, its wheels on y, facing dir, tipped by tilt; spin: how far the wheels have turned. head:
	-- the driver's head (a fighter's head part, or none). clipX: only what's out past that line, on the side it faces (its
	-- way out of the gate). white: 0..1 of a white flash over it.
	M.drawIceTruck = function(self, ctx, x, y, dir, tilt, spin, head, t, clipX, white)
		if clipX == nil then
			clipX = nil
		end
		if white == nil then
			white = 0
		end
		local S = M.truckSprite(nil, (if (dir or 0/0) < 0 then -1 else 1))
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		ctx:save()
		if clipX ~= nil then
			ctx:beginPath()
			if (dir or 0/0) > 0 then
				ctx:rect(math.floor((clipX or 0/0) + 0.5), Y - 80, 200, 120)
			else
				ctx:rect(math.floor((clipX or 0/0) + 0.5) - 200, Y - 80, 200, 120)
			end
			ctx:clip()
		end
		ctx:translate(X, Y)
		if tilt and tilt ~= 0 and tilt ~= "" then
			ctx:rotate(math.floor((tilt or 0/0) * (dir or 0/0) * 10 + 0.5) / 10)
		end
		ctx:scale(dir, 1)
		ctx:translate(-44, -46)
		-- a bump in the ride: the body bobs on the wheels
		local bob = (if math.sin((t or 0/0) * 22) > 0.6 then -1 else 0)
		ctx:drawImage(S, 0, bob)
		if head and head ~= 0 and head ~= "" then
			-- the driver, in the window - and the glass over them, a streak of light across it
			ctx:save()
			ctx:beginPath()
			ctx:rect(M.WINDOW[0], (M.WINDOW[1] or 0/0) + bob, (M.WINDOW[2] or 0/0) - 1, M.WINDOW[3])
			ctx:clip()
			ctx:drawImage(head, 45, 5 + bob)
			ctx.fillStyle = "rgba(36, 56, 78, 0.3)"
			ctx:fillRect(M.WINDOW[0], (M.WINDOW[1] or 0/0) + bob, M.WINDOW[2], M.WINDOW[3])
			ctx.fillStyle = "rgba(168, 212, 255, 0.55)"
			for i = 0, 3 do
				ctx:fillRect(((M.WINDOW[0] or 0/0) + 6 or 0/0) + i, (((M.WINDOW[1] or 0/0) + bob or 0/0) + 3 or 0/0) - i, 1, 1)
			end
			ctx:restore()
		end
		for _, _v in JS.nextItem, M.WHEELS, -1 do
			local wx, wy = _v[0], _v[1]
			M.drawWheel(nil, ctx, wx, wy, spin)
		end
		if (white or 0/0) > 0 then
			ctx.globalCompositeOperation = "source-atop"
			ctx.globalAlpha = math.min(1, (white or 0/0))
			ctx.fillStyle = "#e8f8ff"
			ctx:fillRect(0, 0, 88, 46)
		end
		ctx:restore()
	end

	-- What glows on it (after the lighting): the headlight's beam out in front, the cold coming off the box.
	M.drawIceTruckGlow = function(self, ctx, x, y, dir, t, k)
		if k == nil then
			k = 1
		end
		local hx = math.floor(((x or 0/0) + (dir or 0/0) * 38 or 0/0) + 0.5)
		local hy = math.floor((y or 0/0) - 18 + 0.5)
		M_arena_pixfx.glowAt(nil, ctx, hx, hy, 18 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 246, 200, " .. JS.str(0.7 * (k or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 240, 180, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				-- the beam: a widening cone of light ahead
				for i = 0, 25 do
					local w = 1 + i * 0.35
					ctx.globalAlpha = 0.22 * (k or 0/0) * (1 - i / 26)
					ctx.fillStyle = "#fff3c4"
					ctx:fillRect(math.floor(hx + (dir or 0/0) * i * 2 + 0.5), math.floor(hy - w / 2 + 0.5), 2, math.max(1, math.floor(w + 0.5)))
				end
				-- cold mist curling up off the box
				for i = 0, 9 do
					local ph = math.fmod(((t or 0/0) * 0.8 + (M.hash(nil, i, 5) or 0/0) or 0/0), 1)
					local mx = (x or 0/0) - (dir or 0/0) * (40 - (M.hash(nil, i, 6) or 0/0) * 46)
					local my = (y or 0/0) - 36 - ph * 14
					ctx.globalAlpha = 0.35 * (k or 0/0) * math.sin(3.141592653589793 * ph)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.I.light else M.I.white)
					ctx:fillRect(math.floor(mx + math.sin((t or 0/0) * 3 + i) * 2 + 0.5), math.floor(my + 0.5), 2, 1)
				end
			end)
	end

	-- ---------- the flare ----------
	-- Going up: from (x0, y0) up FLARE_UP (k: 0 .. 1 of the way), a white-hot core, a long trail of sparks falling off it.
	M.drawFlareRise = function(self, ctx, x0, y0, up, k, t, seed)
		local e = M.ease(nil, k)
		local x = math.floor(((x0 or 0/0) + math.sin(((seed or 0/0) + (k or 0/0) * 3 or 0/0)) * 4 * (k or 0/0) or 0/0) + 0.5)
		local y = math.floor((y0 or 0/0) - (up or 0/0) * (e or 0/0) + 0.5)
		M_arena_pixfx.glowAt(nil, ctx, x, y, 26, JS.arr({[0] = JS.arr({[0] = 0, "rgba(220, 245, 255, 0.85)", length = 2}), JS.arr({[0] = 0.4, "rgba(90, 170, 255, 0.35)", length = 2}), (JS.arr({[0] = 1, "rgba(40, 90, 220, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				-- the trail: a line of light behind it, thinning, and sparks drifting off it
				local len = math.min((up or 0/0) * (e or 0/0), 60)
				for i = 0, len - 1e-9 do
					ctx.globalAlpha = 1 - i / len
					ctx.fillStyle = (if i < 6 then M.I.white else (if i < 20 then M.I.light else M.I.mid))
					ctx:fillRect(x - (if i > 30 then math.floor(math.sin(i * 0.3 + (t or 0/0) * 9) + 0.5) else 0), y + i, 1, 1)
				end
				for i = 0, 17 do
					local ph = math.fmod(((t or 0/0) * 2.2 + (M.hash(nil, i, 1, seed) or 0/0) or 0/0), 1)
					local sx = x + ((M.hash(nil, i, 2, seed) or 0/0) - 0.5) * 14 * ph
					local sy = y + 4 + ph * 34
					ctx.globalAlpha = 1 - ph
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.I.light else M.I.white)
					ctx:fillRect(math.floor(sx + 0.5), math.floor(sy + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
				ctx.fillStyle = M.I.white
				ctx:fillRect(x - 1, y - 1, 3, 3)
				ctx.fillStyle = M.I.light
				ctx:fillRect(x - 2, y, 1, 1)
				ctx:fillRect(x + 2, y, 1, 1)
				ctx:fillRect(x, y - 2, 1, 1)
				ctx:fillRect(x, y + 2, 1, 1)
			end)
	end

	-- Burst, its light hanging in the sky at (x, y), drifting down (s: seconds since), flickering - a star of light with
	-- rays turning, the light thrown wide.
	M.drawFlareLight = function(self, ctx, x, y, s, t, seed, fade)
		if fade == nil then
			fade = 1
		end
		local X = math.floor(((x or 0/0) + math.sin(((s or 0/0) * 1.3 + (seed or 0/0) or 0/0)) * 3 or 0/0) + 0.5)
		local Y = math.floor(((y or 0/0) + (s or 0/0) * 6 or 0/0) + 0.5)
		local fl = 0.85 + 0.15 * math.sin(((t or 0/0) * 31 + (seed or 0/0) or 0/0))
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 120 * (fade or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(200, 235, 255, " .. JS.str(0.35 * fl * (fade or 0/0)) .. ")", length = 2}), JS.arr({[0] = 0.3, "rgba(90, 170, 255, " .. JS.str(0.16 * (fade or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 90, 220, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = fade
				ctx.fillStyle = M.I.light
				for i = 0, 3 do
					local a = (t or 0/0) * 0.8 + i * 3.141592653589793 / 2
					local L = 9 + 3 * math.sin((t or 0/0) * 6 + i)
					M_arena_pixfx.pixLine(nil, ctx, X, Y, X + math.cos(a) * L, Y + math.sin(a) * L)
				end
				ctx.fillStyle = M.I.white
				for i = 0, 3 do
					local a = -(t or 0/0) * 1.3 + i * 3.141592653589793 / 2 + 0.78
					M_arena_pixfx.pixLine(nil, ctx, X, Y, X + math.cos(a) * 5, Y + math.sin(a) * 5)
				end
				ctx:fillRect(X - 1, Y - 1, 3, 3)
				-- its little parachute of smoke over it
				ctx.globalAlpha = 0.5 * (fade or 0/0)
				ctx.fillStyle = "#c8dcf0"
				M_arena_pixfx.pixArc(nil, ctx, X, Y - 9, 5, 3, 0, 3.141592653589793, 6.283185307179586)
				M_arena_pixfx.pixLine(nil, ctx, X - 5, Y - 9, X, Y - 1)
				M_arena_pixfx.pixLine(nil, ctx, X + 5, Y - 9, X, Y - 1)
			end)
	end

	-- which slot a lean of (dx, dy) is toward
	M.truckToward = function(self, slots, dx, dy)
		local a = math.atan2((dy or 0/0), (dx or 0/0))
		local best = -1
		local bd = 9
		slots:forEach(function(_, s, i)
				local d = math.abs(math.atan2(math.sin(a - (s or 0/0)), math.cos(a - (s or 0/0))))
				if d < bd then
					bd = d
					best = i
				end
			end)
		return best
	end

	-- The ring round (x, y): frost turning, and out on it each foe's face in a frame of ice - the one leant to drawn bigger,
	-- lit red, a sight on it, a line out to it. Gone (dead since): grey, crossed out. k: seconds open.
	M.drawTruckFan = function(self, ctx, x, y, k, slots, foes, hover, t)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local open = M.ease(nil, (k or 0/0) / 0.25)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 60 * (open or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(" .. JS.str((if (hover or 0/0) >= 0 then "255, 90, 110" else "120, 200, 255")) .. ", 0.28)", length = 2}), (JS.arr({[0] = 1, "rgba(0, 0, 0, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.fillStyle = M.I.light
				for i = 0, 5 do
					local a = (t or 0/0) * 0.7 + i * 3.141592653589793 / 3
					ctx.globalAlpha = 0.6 * (open or 0/0)
					M_arena_pixfx.pixArc(nil, ctx, X, Y, 46 * (open or 0/0), 46 * (open or 0/0), 0, a, a + 0.6)
				end
				ctx.fillStyle = M.I.white
				for i = 0, 11 do
					local a = -(t or 0/0) * 1.4 + i * 3.141592653589793 / 6
					ctx.globalAlpha = 0.5 * (open or 0/0)
					ctx:fillRect(math.floor(X + math.cos(a) * 40 * (open or 0/0) + 0.5), math.floor(Y + math.sin(a) * 40 * (open or 0/0) + 0.5), 1, 1)
				end
				-- a snowflake in the middle
				ctx.globalAlpha = open
				ctx.fillStyle = M.I.light
				for i = 0, 2 do
					local a = (t or 0/0) * 0.5 + i * 3.141592653589793 / 3
					M_arena_pixfx.pixLine(nil, ctx, X - math.cos(a) * 5, Y - math.sin(a) * 5, X + math.cos(a) * 5, Y + math.sin(a) * 5)
				end
			end)
		ctx:save()
		slots:forEach(function(_, a, i)
				local f = foes[i]
				if not (f and f ~= 0 and f ~= "") then
					return
				end
				local on = i == hover
				local gone = not (f.alive and f.alive ~= 0 and f.alive ~= "")
				local deal = M.ease(nil, ((k or 0/0) - (i or 0/0) * 0.05) / 0.2)
				if (deal or 0/0) <= 0 then
					return
				end
				local R_ = 32 * (deal or 0/0) + (if on then 6 else 0)
				local cx = math.floor(X + math.cos((a or 0/0)) * R_ + 0.5)
				local cy = math.floor(Y + math.sin((a or 0/0)) * R_ + 0.5)
				local s = (if on then 22 else 16)
				-- the line out to it
				ctx.globalAlpha = 0.7 * (deal or 0/0)
				ctx.fillStyle = (if on then "#ff6a7a" else "#5aa8ff")
				for j = 6, R_ - s / 2 - 1e-9, 3 do
					ctx:fillRect(math.floor(X + math.cos((a or 0/0)) * j + 0.5), math.floor(Y + math.sin((a or 0/0)) * j + 0.5), 1, 1)
				end
				-- the frame: ice round it, dark inside
				ctx.globalAlpha = deal
				local x0 = cx - s / 2
				local y0 = cy - s / 2
				ctx.fillStyle = "#05080a"
				ctx:fillRect(x0 - 2, y0 - 2, s + 4, s + 4)
				ctx.fillStyle = (if on then "#ff4a5a" else "#5aa8ff")
				ctx:fillRect(x0 - 1, y0 - 1, s + 2, s + 2)
				ctx.fillStyle = (if on then "#3a0a14" else "#0c1a33")
				ctx:fillRect(x0, y0, s, s)
				ctx.fillStyle = (if on then "#ffd0d8" else "#e0f4ff")
				ctx:fillRect(x0 - 1, y0 - 1, s + 2, 1)
				-- the face: their head, the hair and eyes of it
				local head = f.parts and f.parts.head
				if head and head ~= 0 and head ~= "" then
					ctx:save()
					ctx:beginPath()
					ctx:rect(x0, y0, s, s)
					ctx:clip()
					if gone then
						ctx.filter = "grayscale(1) brightness(0.6)"
					end
					local sc = (if on then 1 else 0.75)
					local w = 22 * sc
					ctx:drawImage(head, 5, 0, 22, 22, math.floor(cx - w / 2 + 0.5), math.floor(cy - w / 2 + 1 + 0.5), math.floor(w + 0.5), math.floor(w + 0.5))
					ctx:restore()
				end
				if gone then
					ctx.fillStyle = "#ff4a5a"
					M_arena_pixfx.pixLine(nil, ctx, x0, y0, x0 + s, y0 + s)
					M_arena_pixfx.pixLine(nil, ctx, x0 + s, y0, x0, y0 + s)
				end
				if on then
					-- the sight on it: brackets in the corners, closing in
					local g = 3 + math.floor(2 * (1 + math.sin((t or 0/0) * 10)) / 2 + 0.5)
					ctx.fillStyle = "#ffffff"
					for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -1, -1, length = 2}), JS.arr({[0] = 1, -1, length = 2}), JS.arr({[0] = -1, 1, length = 2}), (JS.arr({[0] = 1, 1, length = 2})), length = 4}), -1 do
						local sx, sy = _v[0], _v[1]
						local bx = cx + (sx or 0/0) * (s / 2 + g)
						local by = cy + (sy or 0/0) * (s / 2 + g)
						ctx:fillRect(math.floor(bx - (if (sx or 0/0) > 0 then 3 else 0) + 0.5), math.floor(by + 0.5), 4, 1)
						ctx:fillRect(math.floor(bx + 0.5), math.floor(by - (if (sy or 0/0) > 0 then 3 else 0) + 0.5), 1, 4)
					end
				end
			end)
		ctx:restore()
	end

	-- The sight on whoever it's locked on to: red brackets round them turning, closing in, a dot on them.
	M.drawTruckLock = function(self, ctx, x, y, t, k)
		if k == nil then
			k = 1
		end
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) - 15 + 0.5)
		local g = 14 + math.floor(3 * math.sin((t or 0/0) * 8) + 0.5)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 30 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 60, 80, " .. JS.str(0.25 * (k or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 40, 60, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = k
				ctx.fillStyle = "#ff4a5a"
				for i = 0, 3 do
					local a = (t or 0/0) * 2 + i * 3.141592653589793 / 2
					M_arena_pixfx.pixArc(nil, ctx, X, Y, g, g, 0, a, a + 0.7)
				end
				ctx.fillStyle = "#ffffff"
				for i = 0, 3 do
					local a = i * 3.141592653589793 / 2
					M_arena_pixfx.pixLine(nil, ctx, X + math.cos(a) * (g + 2), Y + math.sin(a) * (g + 2), X + math.cos(a) * (g + 6), Y + math.sin(a) * (g + 6))
				end
				ctx:fillRect(X, Y, 1, 1)
			end)
	end

	-- ---------- the gate ----------
	-- The gate of ice it comes out of, its foot at (x, y): a tall oval torn in the air, deep blue inside with snow whirling in
	-- it, a rim of frost light turning, shards of ice standing out round it. k: 0 .. 1 opened; fade: closing.
	M.drawIceGate = function(self, ctx, x, y, k, t, seed, fade)
		if fade == nil then
			fade = 1
		end
		local s = (M.ease(nil, k) or 0/0) * (fade or 0/0)
		local rx = 14 * s
		local ry = 30 * s
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) - 30 + 0.5)
		if ry < 1 then
			return
		end
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 70 * s, JS.arr({[0] = JS.arr({[0] = 0, "rgba(150, 215, 255, " .. JS.str(0.5 * (fade or 0/0)) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(60, 130, 255, " .. JS.str(0.22 * (fade or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(30, 60, 200, 0)", length = 2})), length = 3}))
		ctx:save()
		ctx.globalAlpha = fade
		for dy = -math.floor(ry), math.floor(ry) do
			local w = math.floor(rx * math.sqrt(math.max(0, 1 - dy / ry * (dy / ry))) + 0.5)
			ctx.fillStyle = (if math.abs(dy) > ry * 0.75 then M.I.ink else M.I.night)
			ctx:fillRect(X - w, Y + dy, w * 2 + 1, 1)
		end
		ctx:restore()
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = fade
				-- snow whirling in it
				for i = 0, 21 do
					local a = (t or 0/0) * (1.5 + (M.hash(nil, i, 1, seed) or 0/0) or 0/0) + i
					local d = M.hash(nil, i, 2, seed)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 4)) then M.I.light else M.I.white)
					ctx:fillRect(math.floor(X + math.cos(a) * rx * 0.8 * (d or 0/0) + 0.5), math.floor(Y + math.sin(a) * ry * 0.85 * (d or 0/0) + 0.5), 1, 1)
				end
				-- the rim: rings of frost light, turning one way and the other
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 1, 2.2, M.I.mid, 3, length = 5}), JS.arr({[0] = 1.12, 1.06, -1.6, M.I.light, 2, length = 5}), (JS.arr({[0] = 0.8, 0.85, 3, M.I.frost, 2, length = 5})), length = 3}), -1 do
					local kx, ky, sp, col, parts = _v[0], _v[1], _v[2], _v[3], _v[4]
					ctx.fillStyle = col
					for i = 0, (parts or 0/0) - 1e-9 do
						local a = (t or 0/0) * (sp or 0/0) + i * 3.141592653589793 * 2 / (parts or 0/0)
						M_arena_pixfx.pixArc(nil, ctx, X, Y, rx * (kx or 0/0), ry * (ky or 0/0), 0, a, a + 1.6)
					end
				end
				ctx.fillStyle = M.I.white
				M_arena_pixfx.pixArc(nil, ctx, X, Y, rx, ry, 0, (t or 0/0) * 3.5, (t or 0/0) * 3.5 + 0.6)
				-- shards of ice standing out round the rim
				for i = 0, 8 do
					local a = i / 9 * 3.141592653589793 * 2 + (seed or 0/0)
					local L = (4 + (M.hash(nil, i, 3, seed) or 0/0) * 7) * s
					local bx = X + math.cos((a or 0/0)) * rx
					local by = Y + math.sin((a or 0/0)) * ry
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.I.light else M.I.frost)
					M_arena_pixfx.pixLine(nil, ctx, bx, by, bx + math.cos((a or 0/0)) * L, by + math.sin((a or 0/0)) * L)
				end
				-- frost blowing out of it, the way the truck comes
				for i = 0, 11 do
					local ph = math.fmod((t or 0/0) * 1.4 + i / 12, 1)
					ctx.globalAlpha = (1 - ph) * (fade or 0/0) * 0.8
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.I.light else M.I.white)
					ctx:fillRect(math.floor(X + math.cos(i * 2.4) * ph * 30 + 0.5), math.floor(Y + math.sin(i * 1.7) * ry * 0.9 + 0.5), 1, 1)
				end
			end)
	end

	-- ---------- the ice road ----------
	-- Under the truck as it goes: a slab of ice along the way it's come (newest brightest), crystals standing up off it.
	M.drawIceRoad = function(self, ctx, road, t, fade)
		if fade == nil then
			fade = 1
		end
		if (JS.len(road) or 0/0) < 2 then
			return
		end
		M.lit(nil, ctx, function(_)
				for i = 1, (JS.len(road) or 0/0) - 1 do
					local a = road[i - 1]
					local b = road[i]
					local k = i / (JS.len(road) or 0/0) * (fade or 0/0)
					ctx.globalAlpha = 0.85 * k
					ctx.fillStyle = M.I.mid
					M_arena_pixfx.pixLine(nil, ctx, a.x, (a.y or 0/0) + 1, b.x, (b.y or 0/0) + 1)
					ctx.fillStyle = M.I.light
					M_arena_pixfx.pixLine(nil, ctx, a.x, a.y, b.x, b.y)
					ctx.globalAlpha = 0.5 * k
					ctx.fillStyle = M.I.white
					M_arena_pixfx.pixLine(nil, ctx, a.x, (a.y or 0/0) - 1, b.x, (b.y or 0/0) - 1)
					if math.fmod(i, 3) == 0 then
						local h = 2 + math.floor((M.hash(nil, i, 4) or 0/0) * 4 + 0.5)
						ctx.globalAlpha = 0.8 * k
						ctx.fillStyle = M.I.frost
						ctx:fillRect(math.floor((b.x or 0/0) + 0.5), math.floor((b.y or 0/0) - h + 0.5), 1, h)
					end
				end
			end)
	end

	-- ---------- the frozen ----------
	-- A block of ice round someone, their feet at (x, y): see-through blue, the light catching its edges, frost on it -
	-- cracks spreading through it as it's about to go (k: 0 .. 1 of the time it holds them).
	M.drawIceBlock = function(self, ctx, x, y, k, t, seed)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local x0 = X - 12
		local y0 = Y - 36
		local w = 25
		local h = 37
		ctx:save()
		ctx.globalAlpha = 0.42
		ctx.fillStyle = "#7ec4ff"
		ctx:fillRect(x0, y0, w, h)
		ctx.globalAlpha = 0.85
		ctx.fillStyle = "#e0f4ff"
		ctx:fillRect(x0, y0, w, 1)
		ctx:fillRect(x0, y0, 1, h)
		ctx.fillStyle = "#2a62d8"
		ctx:fillRect(x0, y0 + h - 1, w, 1)
		ctx:fillRect(x0 + w - 1, y0, 1, h)
		ctx.fillStyle = "#ffffff"
		for i = 0, 4 do
			ctx:fillRect(x0 + 3 + i, y0 + 3 + i * 2, 1, 2)
		end
		for i = 0, 2 do
			ctx:fillRect(x0 + 15 + i, y0 + 20 + i * 2, 1, 2)
		end
		-- frost creeping on it
		ctx.fillStyle = "#e0f4ff"
		for i = 0, 15 do
			if (M.hash(nil, i, 7, seed) or 0/0) < 0.7 then
				ctx:fillRect(x0 + math.floor((M.hash(nil, i, 8, seed) or 0/0) * w), y0 + h - 1 - math.floor((M.hash(nil, i, 9, seed) or 0/0) * 8), 1, 1)
			end
		end
		-- the cracks, as it's going
		if (k or 0/0) > 0.55 then
			local c = ((k or 0/0) - 0.55) / 0.45
			ctx.fillStyle = "#ffffff"
			for j = 0, 3 do
				local px = x0 + w / 2
				local py = y0 + h / 2
				local steps = math.floor(c * 8 + 0.5)
				for s = 0, steps - 1e-9 do
					local a = j * 1.6 + ((M.hash(nil, j, s, seed) or 0/0) - 0.5) * 1.4
					local nx = px + math.cos(a) * 3
					local ny = py + math.sin(a) * 3
					M_arena_pixfx.pixLine(nil, ctx, px, py, nx, ny)
					px = nx
					py = ny
				end
			end
		end
		ctx:restore()
		M_arena_pixfx.glowAt(nil, ctx, X, Y - 18, 32, JS.arr({[0] = JS.arr({[0] = 0, "rgba(140, 210, 255, " .. JS.str(0.25 + 0.1 * math.sin((t or 0/0) * 7)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 130, 255, 0)", length = 2})), length = 2}))
	end

	-- ---------- the wreck ----------
	-- The truck in pieces: its picture cut up, the bits thrown out from where it hit (dir: the way it was going), turning,
	-- falling, fading - and the ice it carried, cubes of it everywhere. (x, y): where it was (its middle, its wheels). s:
	-- seconds since; life: how long it all lasts.
	M.pieces = function(self)
		if M.PIECES and M.PIECES ~= 0 and M.PIECES ~= "" then
			return M.PIECES
		end
		local S = M.truckSprite(nil)
		local out = JS.arr({length = 0})
		local P_ = 11
		do
			local y = 0
			while y < 46 do
				do
					do
						local x = 0
						while x < 88 do
							do
								local c, g
								do
									local _t1 = M_engine_pixel.makeCanvas(nil, P_, P_)
									c = _t1[0]
									g = _t1[1]
								end
								g:drawImage(S, x, y, P_, P_, 0, 0, P_, P_)
								local d = g:getImageData(0, 0, P_, P_).data
								local n = 0
								for i = 3, (JS.len(d) or 0/0) - 1, 4 do
									if d[i] and d[i] ~= 0 and d[i] ~= "" then
										n = n + 1
									end
								end
								if n > 10 then
									out:push({c = c, x = x + P_ / 2 - 44, y = y + P_ / 2 - 46})
								end
							end
							x = x + P_
						end
					end
				end
				y = y + P_
			end
		end
		M.PIECES = out
		return out
	end

	M.drawTruckWreck = function(self, ctx, x, y, dir, s, life, seed)
		local fade = math.max(0, 1 - math.max(0, (s or 0/0) - (life or 0/0) * 0.55) / ((life or 0/0) * 0.45))
		local G_ = 520
		ctx:save()
		ctx.globalAlpha = fade
		M.pieces(nil):forEach(function(_, p, i)
				local vx = ((p.x or 0/0) * 6 + (dir or 0/0) * (120 + (M.hash(nil, i, 1, seed) or 0/0) * 160)) * (0.6 + (M.hash(nil, i, 2, seed) or 0/0) * 0.6)
				local vy = (-160) - (M.hash(nil, i, 3, seed) or 0/0) * 220 + (p.y or 0/0) * 3
				local px = ((x or 0/0) + (p.x or 0/0) * (dir or 0/0) or 0/0) + vx * (s or 0/0) * (dir or 0/0) * (if (p.x or 0/0) * (dir or 0/0) > 0 then 1 else 0.5)
				local py = ((JS.add(y, p.y) or 0/0) + vy * (s or 0/0) or 0/0) + 0.5 * G_ * (s or 0/0) * (s or 0/0)
				ctx:save()
				ctx:translate(math.floor((px or 0/0) + 0.5), math.floor((py or 0/0) + 0.5))
				ctx:rotate(math.floor(((M.hash(nil, i, 4, seed) or 0/0) - 0.5) * 14 * (s or 0/0) * 4 + 0.5) / 4)
				ctx:scale(dir, 1)
				ctx:drawImage(p.c, -5, -5)
				ctx:restore()
			end)
		-- the ice it carried, cubes of it scattering
		for i = 0, 25 do
			local a = (-1.5707963267948966) + ((M.hash(nil, i, 5, seed) or 0/0) - 0.5) * 2.6
			local v = 120 + (M.hash(nil, i, 6, seed) or 0/0) * 260
			local sz = 2 + math.floor((M.hash(nil, i, 7, seed) or 0/0) * 3)
			local px = (((x or 0/0) + (dir or 0/0) * 20 or 0/0) + math.cos(a) * v * (s or 0/0) or 0/0) + (dir or 0/0) * 60 * (s or 0/0)
			local py = (y or 0/0) - 24 + math.sin(a) * v * (s or 0/0) + 0.5 * G_ * (s or 0/0) * (s or 0/0)
			ctx.fillStyle = "#cfeeff"
			ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor(py + 0.5), sz, sz)
			ctx.fillStyle = "#ffffff"
			ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor(py + 0.5), sz, 1)
		end
		ctx:restore()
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
	M.ease = function(_, k) return 1 - (1 - math.min(1, math.max(0, (k or 0/0)))) ^ 3 end
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
	M.I = JS.ordered({
			white = "#ffffff",
			frost = "#e0f4ff",
			light = "#a8dcff",
			mid = "#5aa8ff",
			deep = "#2a62d8",
			ink = "#14307a",
			night = "#081438",
		}, {"white", "frost", "light", "mid", "deep", "ink", "night"})
	-- ---------- the truck ----------
	M.TRUCK_W = 88
	M.TRUCK_H = 46
	M.WHEELS = JS.arr({[0] = JS.arr({[0] = 20, 39, length = 2}), (JS.arr({[0] = 70, 39, length = 2})), length = 2})
	M.WHEEL_R = 7
	M.WINDOW = JS.arr({[0] = 58, 18, 10, 9, length = 4})
	M.SPRITE = {}
	M.PIECES = nil
	-- ---------- the pick: every foe's face round the mouse ----------
	M.TRUCK_LEAN = 6
	M.TRUCK_PICK = 22
	M.TRUCK_SLOT_R = 32
end
return hoist, run
end
