-- arena/visor.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/visor.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- The lock's drone at (x, y), facing face (up 0..1: how far out; fired: how many of its four missiles are gone; look:
	-- the way to whoever's locked): a little gunmetal box tipped toward them, a rotor spinning over it on a mast - its
	-- blades a blur, flicking - an ice-blue eye looking at them, the missiles still slung under it, a red light blinking,
	-- a down-draught of air under it.
	M.drawLockPod = function(self, ctx, x, y, face, up, fired, t, look)
		if look == nil then
			look = 0
		end
		if (up or 0/0) <= 0.02 then
			return
		end
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local lean = math.max(-1, math.min(1, math.cos((look or 0/0)))) * (face or 0/0)
		local r = function(_, dx, dy, w, h, col)
				ctx.fillStyle = col
				ctx:fillRect((if (face or 0/0) > 0 then X + (dx or 0/0) else X - (dx or 0/0) - (w or 0/0) + 1), Y + (dy or 0/0), w, h)
			end
		ctx:save()
		ctx.globalAlpha = math.min(1, (up or 0/0) * 1.5)
		-- the rotor: a blur of two blades, flicking between lengths, and the mast
		local blade = 4 + math.fmod(math.floor((t or 0/0) * 40), 3) * 2
		ctx.fillStyle = "#9aa8b0"
		ctx:fillRect(X - blade, Y - 7, blade * 2 + 1, 1)
		ctx.fillStyle = "#d8e4ea"
		ctx:fillRect(X - math.floor(blade / 2 + 0.5), Y - 7, math.floor(blade + 0.5) + 1, 1)
		ctx.globalAlpha = (ctx.globalAlpha or 0/0) * 0.5
		ctx.fillStyle = "#c8d4da"
		ctx:fillRect(X - blade + 2, Y - 8, blade * 2 - 3, 1)
		ctx.globalAlpha = math.min(1, (up or 0/0) * 1.5)
		r(nil, 0, -6, 1, 2, "#3a4248")
		-- the body: an outline, gunmetal, a light top, a dark belly - tipped toward the one it's after
		r(nil, -5, -4, 11, 7, "#0b0e10")
		r(nil, -4, -3, 9, 5, "#2a3238")
		r(nil, -4, -3, 9, 1, "#5a6a74")
		r(nil, -4, 1, 9, 1, "#1a2024")
		r(nil, (-4) + (if lean > 0.3 then 1 else 0), 2, 8, 1, "#0b0e10")
		-- its eye, ice-blue, looking at them; a red light at its tail
		r(nil, 3, -2, 2, 2, "#8fe8ff")
		r(nil, 4, -2, 1, 1, "#e8faff")
		if math.sin((t or 0/0) * 12) > 0 then
			r(nil, -4, -2, 1, 1, "#ff4a55")
		end
		-- the missiles slung under it - those still to go
		for i = 0, 3 do
			if i >= (fired or 0/0) then
				r(nil, (-3) + i * 2, 3, 1, 2, "#e8faff")
				r(nil, (-3) + i * 2, 5, 1, 1, "#ff4a55")
			end
		end
		ctx:restore()
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		ctx.globalAlpha = 0.45 * (up or 0/0)
		r(nil, 3, -2, 2, 2, "#8fe8ff")
		-- the down-draught: specks of air pushed down under the rotor
		ctx.fillStyle = "#c8e8ff"
		for i = 0, 3 do
			local ph = math.fmod((t or 0/0) * 3 + i / 4, 1)
			ctx.globalAlpha = (1 - ph) * 0.35 * (up or 0/0)
			ctx:fillRect(X - 4 + i * 3, math.floor(Y + 4 + ph * 10 + 0.5), 1, 1)
		end
		ctx:restore()
	end

	-- The lock's little missile `m` ({ x, y, a, t, seed }): a body of white and ice-blue a few pixels long, a red tip, fins,
	-- a flickering flame out of the back and a short tail of light; a red line ahead of it, faint, to whoever it's after.
	M.drawMissile = function(self, ctx, m, t)
		local ux = math.cos((m.a or 0/0))
		local uy = math.sin((m.a or 0/0))
		local nx = -uy
		local ny = ux
		local at = function(_, s, j)
				return JS.arr({[0] = math.floor((((m.x or 0/0) + ux * (s or 0/0) or 0/0) + nx * (j or 0/0) or 0/0) + 0.5), (math.floor((((m.y or 0/0) + uy * (s or 0/0) or 0/0) + ny * (j or 0/0) or 0/0) + 0.5)), length = 2})
			end
		local px = function(_, s, j, col)
				local x, y
				do
					local _t1 = at(nil, s, j)
					x = _t1[0]
					y = _t1[1]
				end
				ctx.fillStyle = col
				ctx:fillRect(x, y, 1, 1)
			end
		for s = -3, 1 do
			px(nil, s, 0, (if s == 1 then M.R.red else (if s > (-2) then "#e8faff" else "#8fe8ff")))
		end
		px(nil, -3, -1, "#5a8aa8")
		px(nil, -3, 1, "#5a8aa8")
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		local fl = 2 + math.floor((M.mh(nil, math.floor((t or 0/0) * 30), 1, m.seed) or 0/0) * 3)
		for s = 1, fl do
			px(nil, (-3) - s, 0, (if s == 1 then "#ffffff" else (if s == 2 then "#ffd27a" else "#ff8a3a")))
		end
		-- a tail of light behind
		for s = fl + 1, fl + 10 - 1e-9 do
			ctx.globalAlpha = 0.6 * (1 - (s - fl) / 10)
			px(nil, (-3) - s, math.floor(math.sin(s * 0.8 + (t or 0/0) * 30) * 0.6 + 0.5), "#8fe8ff")
		end
		ctx.globalAlpha = 1
		ctx:restore()
		M_arena_pixfx.glowAt(nil, ctx, (m.x or 0/0) - ux * 4, (m.y or 0/0) - uy * 4, 8, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 190, 120, 0.4)", length = 2}), (JS.arr({[0] = 1, "rgba(255, 140, 60, 0)", length = 2})), length = 2}))
	end

	-- Where one goes off, k 0..1: a white flash, a ring of orange going out, flecks of ice-blue - small.
	M.drawMissileBoom = function(self, ctx, x, y, k, seed)
		if (k or 0/0) >= 1 then
			return
		end
		M_arena_pixfx.glowAt(nil, ctx, x, y, 12 + 18 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 240, 210, " .. JS.str(0.7 * (1 - (k or 0/0))) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(255, 150, 60, " .. JS.str(0.35 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 100, 30, 0)", length = 2})), length = 3}))
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		ctx.globalAlpha = 1 - (k or 0/0)
		ctx.fillStyle = (if (k or 0/0) < 0.25 then "#ffffff" else "#ffb060")
		M_arena_pixfx.pixArc(nil, ctx, x, y, 4 + 20 * (k or 0/0), 4 + 20 * (k or 0/0), 0, 0, 6.283185307179586)
		ctx.fillStyle = "#8fe8ff"
		for i = 0, 9 do
			local a = (M.mh(nil, i, 1, seed) or 0/0) * 3.141592653589793 * 2
			local d = 3 + (k or 0/0) * (10 + (M.mh(nil, i, 2, seed) or 0/0) * 14)
			ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * d or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin(a) * d or 0/0) + 0.5), 1, 1)
		end
		ctx:restore()
	end

	-- The visor on the eyes at (x, y), looking toward `face` (1 / -1). k: seconds it's been on; left: seconds it has left.
	-- A burst of light as it boots; rings of hologram turning round the head; the band across the eyes, burning white at
	-- the middle, with a trace of light streaming off behind it; a wide screen thrown out in front, with figures and a
	-- sight on it, turned to look along `look`; a line of scan going down the body.
	M.drawVisor = function(self, ctx, x, y, face, k, left, t, feet, look)
		if feet == nil then
			feet = 18
		end
		if look == nil then
			look = (if (face or 0/0) > 0 then 0 else 3.141592653589793)
		end
		local open = (M.ease(nil, (k or 0/0) / 0.22) or 0/0) * math.min(1, (left or 0/0) / 0.25)
		if open <= 0.02 then
			return
		end
		if ((k or 0/0) < 0.28 or (left or 0/0) < 0.25) and math.sin((t or 0/0) * 90) < (-0.2) then
			return
		end
		local shine = 0.75 + 0.25 * math.sin((t or 0/0) * 7)
		local boot = 1 - math.min(1, (k or 0/0) / 0.35)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		M_arena_pixfx.glowAt(nil, ctx, X + (face or 0/0) * 3, Y, 24 + boot * 36, JS.arr({[0] = JS.arr({[0] = 0, "rgba(100, 225, 255, " .. JS.str(0.26 + boot * 0.55) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(60, 170, 255, " .. JS.str(0.1 + boot * 0.25) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 130, 255, 0)", length = 2})), length = 3}))
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		-- a ring going out as it boots
		if boot > 0 then
			ctx.globalAlpha = boot
			ctx.fillStyle = "#c8f6ff"
			local br = 8 + (1 - boot) * 32
			M_arena_pixfx.pixArc(nil, ctx, X, Y, br, br, 0, 0, 6.283185307179586)
			ctx.globalAlpha = 1
		end
		-- the rings round the head, tilted, turning opposite ways
		local ring = function(_, rx, ry, tilt, speed, parts, col)
				ctx.fillStyle = col
				for i = 0, (parts or 0/0) - 1e-9 do
					local a = (t or 0/0) * (speed or 0/0) + i * 3.141592653589793 * 2 / (parts or 0/0)
					M_arena_pixfx.pixArc(nil, ctx, X, Y, (rx or 0/0) * open, (ry or 0/0) * open, tilt, a, a + 6.283185307179586 / (parts or 0/0) * 0.62)
				end
			end
		ctx.globalAlpha = 0.85
		ring(nil, 16, 5, (-0.25) * (face or 0/0), 2.6, 3, "rgba(120, 235, 255, 0.95)")
		ring(nil, 19, 7, 0.3 * (face or 0/0), -1.8, 4, "rgba(70, 170, 255, 0.8)")
		ctx.globalAlpha = 1
		-- a line of scan going down the body and back
		local sy = Y - 6 + (math.sin((t or 0/0) * 2.6) * 0.5 + 0.5) * ((feet or 0/0) + 6 or 0/0)
		for i = -13, 12 do
			ctx.fillStyle = "rgba(170, 245, 255, " .. JS.str(JS.S.toFixed((0.75 * (1 - math.abs(i) / 13)), 2)) .. ")"
			ctx:fillRect(X + i, math.floor(sy + 0.5), 1, 1)
		end
		ctx:translate(X, Y)
		ctx:scale(face, 1)
		-- the trace off the back of the band
		for i = 0, 6 do
			local ph = math.fmod((t or 0/0) * 1.6 + i / 7, 1)
			ctx.globalAlpha = (1 - ph) * 0.8
			ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#6ae0ff" else "#ffffff")
			ctx:fillRect(math.floor((-9) - ph * 15 + 0.5), math.floor((-1) + math.sin(ph * 7 + i) * 2 - ph * 3 + 0.5), math.floor(3 * (1 - ph) + 0.5) + 1, 1)
		end
		ctx.globalAlpha = 1
		-- the band across the eyes: bright, with a white heart
		local w = math.floor(19 * open + 0.5)
		local l = -9
		ctx.fillStyle = "rgba(60, 200, 255, " .. JS.str(0.55 * shine) .. ")"
		ctx:fillRect(l, -3, w, 7)
		ctx.fillStyle = "rgba(225, 252, 255, 1)"
		ctx:fillRect(l, -4, w, 1)
		ctx:fillRect(l + 3, 0, math.max(1, w - 6), 1)
		ctx.fillStyle = "rgba(80, 210, 255, 0.95)"
		ctx:fillRect(l, 4, w, 1)
		ctx.fillStyle = "rgba(255, 255, 255, 1)"
		ctx:fillRect(l + math.floor((math.sin((t or 0/0) * 4.5) * 0.5 + 0.5) * (w - 3) + 0.5), -3, 3, 7)
		-- the sensor on its side, pulsing red
		ctx.fillStyle = (if math.sin((t or 0/0) * 10) > 0 then "rgba(255, 70, 85, 1)" else "rgba(255, 170, 170, 1)")
		ctx:fillRect(l - 2, -2, 3, 3)
		ctx:restore()
		-- the screen, thrown out from the eye along `look`: narrow there, opening wide. Worked out world pixel by world
		-- pixel, so that at any angle it's still square pixels.
		local sx = 10
		local ex = sx + 19 * open
		local h0 = 3
		local h1 = 3 + 12 * open
		local ca = math.cos((look or 0/0))
		local sa = math.sin((look or 0/0))
		local reach = math.ceil(JS.hypot(ex, h1)) + 1
		local front = open > 0.6
		local tick = math.floor((t or 0/0) * 11)
		local H = math.floor(h1 + 0.5)
		local ex0 = math.floor(ex + 0.5)
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		ctx:translate(X, Y)
		local body = (JS.arr({[0] = 0, 1, 2, 3, length = 4})):map(function(_, i) return "rgba(80, 210, 255, " .. JS.str(JS.S.toFixed(((0.5 - 0.12 * (i or 0/0)) * shine), 2)) .. ")" end)
		for wy = -reach, reach do
			for wx = -reach, reach do
				local lx = wx * ca + wy * sa
				local ly = wy * ca - wx * sa
				if lx < sx or lx > ex then
					continue
				end
				local q = (lx - sx) / math.max(1, ex - sx)
				local hh = h0 + (h1 - h0) * q
				local a = math.abs(ly)
				if a > hh then
					continue
				end
				local col = body[math.min(3, math.floor(q * 4))]
				if front and lx > ex - 1.1 then
					col = "rgba(235, 253, 255, 1)"
				elseif a > hh - 1 then
					col = "rgba(150, 240, 255, 0.8)"
				elseif front then
					-- figures running down it
					local row = (ly + H - 3) / 4
					local i = math.floor(row)
					if i >= 0 and i < 6 and row - i < 0.25 then
						local n = (math.sin(tick * 3.1 + i * 7.7) * 0.5 + 0.5) * 9
						if lx > ex - 2 - n and lx < ex - 2 then
							col = (if i == math.fmod(tick, 6) then "rgba(255, 255, 255, 1)" else "rgba(120, 235, 255, 0.85)")
						end
					end
				end
				ctx.fillStyle = col
				ctx:fillRect(wx, wy, 1, 1)
			end
		end
		if front then
			local plot = function(_, lx, ly, size, col)
					ctx.fillStyle = col
					ctx:fillRect(math.floor((lx or 0/0) * ca - (ly or 0/0) * sa + 0.5) - JS.sar((size or 0/0), 1), math.floor((lx or 0/0) * sa + (ly or 0/0) * ca + 0.5) - JS.sar((size or 0/0), 1), size, size)
				end
			-- its corners, brighter
			plot(nil, ex0, -H, 3, "rgba(235, 253, 255, 1)")
			plot(nil, ex0, H, 3, "rgba(235, 253, 255, 1)")
			-- the sight turning at its edge, a dot at its heart
			local spin = (t or 0/0) * 3.4
			for i = 0, 5 do
				plot(nil, ex0 + 8 + math.cos(spin + i * 1.05) * 5, math.sin(spin + i * 1.05) * 5, 1, "rgba(255, 90, 105, 1)")
			end
			plot(nil, ex0 + 8, 0, 2, "rgba(255, 90, 105, 1)")
			for _, at in JS.nextItem, JS.arr({[0] = 3, 4, 12, 13, length = 4}), -1 do
				plot(nil, ex0 + (at or 0/0), 0, 1, "rgba(255, 255, 255, 0.8)")
			end
		end
		ctx:restore()
	end

	-- The line from the one locking to the one locked: dashes of light running along it.
	M.drawLockBeam = function(self, ctx, x0, y0, x1, y1, t)
		local d = JS.hypot((x1 or 0/0) - (x0 or 0/0), (y1 or 0/0) - (y0 or 0/0))
		if d < 26 then
			return
		end
		local ux = ((x1 or 0/0) - (x0 or 0/0)) / d
		local uy = ((y1 or 0/0) - (y0 or 0/0)) / d
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		ctx.fillStyle = "rgba(255, 70, 85, 0.5)"
		for at = 8 + math.fmod((t or 0/0) * 70, 12), d - 18 - 1e-9, 12 do
			for i = 0, 4 do
				ctx:fillRect(math.floor(((x0 or 0/0) + ux * (at + i) or 0/0) + 0.5), math.floor(((y0 or 0/0) + uy * (at + i) or 0/0) + 0.5), 1, 1)
			end
		end
		ctx:restore()
	end

	-- The mark on whoever's locked, round (x, y). acq: seconds since it settled on them; left: seconds the lock has left.
	M.drawLockMark = function(self, ctx, gl, x, y, acq, left, t)
		local inK = M.ease(nil, (acq or 0/0) / 0.2)
		local s = 1 + (1 - (inK or 0/0)) * 1.5
		local breathe = 1 + math.sin((t or 0/0) * 8) * 0.04
		if (left or 0/0) < 0.6 and math.sin((t or 0/0) * 40) < 0 then
			return
		end
		local flash = math.max(0, 1 - (acq or 0/0) / 0.2)
		M_arena_pixfx.glowAt(nil, gl, x, y, 30 + flash * 30, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 70, 90, " .. JS.str(0.1 + flash * 0.4) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 30, 60, 0)", length = 2})), length = 2}))
		M_arena_pixfx.drawPixels(nil, ctx, x, y, 92, M.MARK, function(_, g)
				-- four brackets, snapping in
				local B = 17 * s * breathe
				local L = 6
				g.strokeStyle = M.R.white
				g.lineWidth = 1.5
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -1, -1, length = 2}), JS.arr({[0] = 1, -1, length = 2}), JS.arr({[0] = 1, 1, length = 2}), (JS.arr({[0] = -1, 1, length = 2})), length = 4}), -1 do
					local sx, sy = _v[0], _v[1]
					g:beginPath()
					g:moveTo((sx or 0/0) * B, (sy or 0/0) * (B - L))
					g:lineTo((sx or 0/0) * B, (sy or 0/0) * B)
					g:lineTo((sx or 0/0) * (B - L), (sy or 0/0) * B)
					g:stroke()
				end
				-- the broken ring, turning
				local r = 21 * s
				g.strokeStyle = M.R.red
				g.lineWidth = 1.5
				for i = 0, 2 do
					local a = (t or 0/0) * 1.8 + i * 3.141592653589793 * 2 / 3
					g:beginPath()
					g:arc(0, 0, r, a, a + 1.25)
					g:stroke()
				end
				-- the inner ring the other way, with pointers in to the heart
				g.strokeStyle = M.R.deep
				g.lineWidth = 1
				g:beginPath()
				g:arc(0, 0, 9, 0, 6.283185307179586)
				g:stroke()
				g:save()
				g:rotate(-(t or 0/0) * 2.6)
				g.fillStyle = M.R.red
				for i = 0, 3 do
					g:rotate(1.5707963267948966)
					g:beginPath()
					g:moveTo(13, 0)
					g:lineTo(9, 1.8)
					g:lineTo(9, -1.8)
					g:closePath()
					g:fill()
				end
				g:restore()
				g.fillStyle = M.R.white
				g:fillRect(-1, -1, 2, 2)
			end)
	end
end
local function run()
	M.R = JS.ordered({white = "#ffffff", pale = "#ffc8c8", red = "#ff4a55", deep = "#c0182e", ink = "#6a0a1e"}, {"white", "pale", "red", "deep", "ink"})
	M.MARK = M_arena_pixfx.palette(nil, G.Object:values(M.R))
	M.ease = function(_, k) return 1 - (1 - math.min(1, math.max(0, (k or 0/0)))) ^ 3 end
	M.mh = function(_, a, b, c)
			if c == nil then
				c = 0
			end
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
end
return hoist, run
end
