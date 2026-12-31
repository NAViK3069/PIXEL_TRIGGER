-- arena/swords.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/swords.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- ---------- a sword ----------
	-- Lying along +x, the point at +13, the pommel at -11.
	M.paintSword = function(self, g)
		M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = -3, -2.3, length = 2}), JS.arr({[0] = 9, -2.3, length = 2}), JS.arr({[0] = 13.2, 0, length = 2}), JS.arr({[0] = 9, 2.3, length = 2}), (JS.arr({[0] = -3, 2.3, length = 2})), length = 5}), M.S.blue)
		M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = -3, -1.6, length = 2}), JS.arr({[0] = 9.2, -1.6, length = 2}), JS.arr({[0] = 12.2, 0, length = 2}), JS.arr({[0] = 9.2, 1.6, length = 2}), (JS.arr({[0] = -3, 1.6, length = 2})), length = 5}), M.S.sky)
		M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = -3, -0.8, length = 2}), JS.arr({[0] = 9.6, -0.8, length = 2}), JS.arr({[0] = 11, 0, length = 2}), JS.arr({[0] = 9.6, 0.8, length = 2}), (JS.arr({[0] = -3, 0.8, length = 2})), length = 5}), M.S.white)
		for _, s in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
			-- the guard's wings, swept up along the blade
			M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = -5.4, (s or 0/0) * 0.8, length = 2}), JS.arr({[0] = -5.8, (s or 0/0) * 3.2, length = 2}), JS.arr({[0] = -4.6, (s or 0/0) * 5.2, length = 2}), JS.arr({[0] = -1.2, (s or 0/0) * 6.8, length = 2}), JS.arr({[0] = -2.8, (s or 0/0) * 4.2, length = 2}), JS.arr({[0] = -2.8, (s or 0/0) * 1.6, length = 2}), (JS.arr({[0] = -3.4, (s or 0/0) * 0.8, length = 2})), length = 7}), M.S.blue)
			M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = -5, (s or 0/0) * 1, length = 2}), JS.arr({[0] = -5.1, (s or 0/0) * 3, length = 2}), JS.arr({[0] = -4.1, (s or 0/0) * 4.4, length = 2}), JS.arr({[0] = -2.6, (s or 0/0) * 5.3, length = 2}), JS.arr({[0] = -3.5, (s or 0/0) * 3.6, length = 2}), (JS.arr({[0] = -3.5, (s or 0/0) * 1, length = 2})), length = 6}), M.S.ice)
		end
		g.fillStyle = M.S.deep
		g:fillRect(-9.2, -0.9, 4.6, 1.8)
		g.fillStyle = M.S.sky
		for _, x in JS.nextItem, JS.arr({[0] = -8.6, -7.2, -5.8, length = 3}), -1 do
			g:fillRect(x, -0.9, 0.6, 1.8)
		end
		M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = -11.4, 0, length = 2}), JS.arr({[0] = -9.8, -1.6, length = 2}), JS.arr({[0] = -8.6, 0, length = 2}), (JS.arr({[0] = -9.8, 1.6, length = 2})), length = 4}), M.S.ice)
		g.fillStyle = M.S.deep
		g:beginPath()
		g:arc(-4.2, 0, 2, 0, 6.283185307179586)
		g:fill()
		g.fillStyle = M.S.white
		g:beginPath()
		g:arc(-4.2, 0, 1.2, 0, 6.283185307179586)
		g:fill()
	end

	-- A sword with its middle at (x, y), pointing along a. Coming into being or going: scale, alpha; hot: flaring up.
	M.drawSword = function(self, ctx, gl, x, y, a, t, seed, _p8)
		if seed == nil then
			seed = 0
		end
		if _p8 == nil then
			_p8 = {}
		end
		local scale = _p8.scale
		if scale == nil then
			scale = 1
		end
		local alpha = _p8.alpha
		if alpha == nil then
			alpha = 1
		end
		local hot = _p8.hot
		if hot == nil then
			hot = 0
		end
		local pulse = 0.8 + 0.2 * math.sin(((t or 0/0) * 5 + (seed or 0/0) or 0/0))
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		-- the glow: long, along the blade
		gl:save()
		gl.globalCompositeOperation = "lighter"
		gl:translate((x or 0/0) + ux * 3 * (scale or 0/0), (y or 0/0) + uy * 3 * (scale or 0/0))
		gl:rotate(a)
		gl:scale(1, 0.34)
		local R_ = 19 * (scale or 0/0) * (1 + (hot or 0/0) * 0.4)
		local gr = gl:createRadialGradient(0, 0, 0, 0, 0, R_)
		gr:addColorStop(0, "rgba(150, 225, 255, " .. JS.str((0.55 * pulse + 0.4 * (hot or 0/0)) * (alpha or 0/0)) .. ")")
		gr:addColorStop(0.55, "rgba(70, 160, 255, " .. JS.str((0.26 * pulse + 0.2 * (hot or 0/0)) * (alpha or 0/0)) .. ")")
		gr:addColorStop(1, "rgba(40, 110, 255, 0)")
		gl.fillStyle = gr
		gl:fillRect(-R_, -R_, R_ * 2, R_ * 2)
		gl:restore()
		local n = math.floor((a or 0/0) / 0.05235987755982988 + 0.5)
		local cache = M.turned:get(n)
		if not (cache and cache ~= 0 and cache ~= "") then
			do
				local _t2 = M.turned
				local _t3 = n
				local _t1 = {}
				cache = _t1
				_t2:set(_t3, _t1)
			end
		end
		if scale == 1 and alpha == 1 then
			M_arena_pixfx.drawPixels(nil, ctx, x, y, 34, M.LIGHT, function(_, g)
					g:rotate(n * 0.05235987755982988)
					M.paintSword(nil, g)
				end, cache, n)
		else
			ctx:save()
			ctx:translate(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5))
			ctx:scale(scale, scale)
			ctx.globalAlpha = (ctx.globalAlpha or 0/0) * (alpha or 0/0)
			M_arena_pixfx.drawPixels(nil, ctx, 0, 0, 34, M.LIGHT, function(_, g)
					g:rotate(n * 0.05235987755982988)
					M.paintSword(nil, g)
				end, cache, n)
			ctx:restore()
		end
		if (alpha or 0/0) < 0.5 then
			return
		end
		-- a glint running up the blade, now and again
		local run = math.fmod(((t or 0/0) * 0.55 + (M.hash(nil, seed, 1, 2) or 0/0) or 0/0), 1)
		if run < 0.3 then
			local at = (-3) + run / 0.3 * 16
			gl:save()
			gl.globalCompositeOperation = "lighter"
			gl.fillStyle = "rgba(255, 255, 255, 0.9)"
			local gx = math.floor(((x or 0/0) + ux * at * (scale or 0/0) or 0/0) + 0.5)
			local gy = math.floor(((y or 0/0) + uy * at * (scale or 0/0) or 0/0) + 0.5)
			gl:fillRect(gx - 1, gy, 3, 1)
			gl:fillRect(gx, gy - 1, 1, 3)
			gl:restore()
		end
		-- motes of light coming off it, drifting up
		gl:save()
		gl.globalCompositeOperation = "lighter"
		for i = 0, 3 do
			local ph = math.fmod(((t or 0/0) * (0.5 + (M.hash(nil, i, seed, 3) or 0/0) * 0.4) + (M.hash(nil, i, seed, 4) or 0/0) or 0/0), 1)
			local along = (-6) + (M.hash(nil, i, seed, 5) or 0/0) * 18
			gl.globalAlpha = math.sin(ph * 3.141592653589793) * 0.85 * (alpha or 0/0)
			gl.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.S.sky else M.S.white)
			gl:fillRect(math.floor((((x or 0/0) + ux * along or 0/0) + ((M.hash(nil, i, seed, 6) or 0/0) - 0.5) * 6 or 0/0) + 0.5), math.floor(((y or 0/0) + uy * along or 0/0) - ph * 9 + 0.5), 1, 1)
		end
		gl:restore()
	end

	-- The streak behind a sword in flight: (x, y) its middle, flying along a.
	M.drawSwordTrail = function(self, gl, x, y, a)
		local L = 44
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local nx = -uy
		local ny = ux
		gl:save()
		gl.globalCompositeOperation = "lighter"
		for i = 0, L - 1e-9 do
			local q = i / L
			local px = (x or 0/0) - ux * i
			local py = (y or 0/0) - uy * i
			local w = (if q < 0.4 then 2 else (if q < 0.75 then 1 else 0))
			gl.fillStyle = (if q < 0.4 then "rgba(255, 255, 255, " .. JS.str(JS.S.toFixed((0.85 - q), 2)) .. ")" else "rgba(90, 180, 255, " .. JS.str(JS.S.toFixed((0.6 * (1 - q)), 2)) .. ")")
			gl:fillRect(math.floor(px + 0.5), math.floor(py + 0.5), 1, 1)
			for j = 1, w do
				gl.fillStyle = "rgba(80, 170, 255, " .. JS.str(JS.S.toFixed((0.5 * (1 - q)), 2)) .. ")"
				gl:fillRect(math.floor(px + nx * j + 0.5), math.floor(py + ny * j + 0.5), 1, 1)
				gl:fillRect(math.floor(px - nx * j + 0.5), math.floor(py - ny * j + 0.5), 1, 1)
			end
		end
		gl:restore()
	end

	-- ---------- the magic circle ----------
	-- Upright behind the caster: a double ring with marks round it turning one way, a star and an inner ring turning
	-- the other, five blades of light pointing out from the heart. Opens out from nothing (k: 0 .. 1), and fades (alpha).
	M.drawSwordCircle = function(self, ctx, gl, x, y, k, t, alpha)
		if alpha == nil then
			alpha = 1
		end
		local r = 31 * (M.ease(nil, math.min(1, (k or 0/0) * 1.5)) or 0/0)
		if r < 1 then
			return
		end
		M_arena_pixfx.glowAt(nil, gl, x, y, r * 1.8, JS.arr({[0] = JS.arr({[0] = 0, "rgba(150, 215, 255, " .. JS.str(0.16 * (alpha or 0/0)) .. ")", length = 2}), JS.arr({[0] = 0.55, "rgba(70, 150, 255, " .. JS.str(0.14 * (alpha or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 90, 255, 0)", length = 2})), length = 3}))
		M_arena_pixfx.drawPixels(nil, ctx, x, y, 84, M.LIGHT, function(_, g)
				g.globalAlpha = alpha
				g:save()
				g:rotate((t or 0/0) * 0.6)
				g.strokeStyle = M.S.blue
				g.lineWidth = 1.8
				g:beginPath()
				g:arc(0, 0, r, 0, 6.283185307179586)
				g:stroke()
				g.strokeStyle = M.S.ice
				g.lineWidth = 0.7
				g:beginPath()
				g:arc(0, 0, r * 0.91, 0, 6.283185307179586)
				g:stroke()
				for i = 0, 19 do
					g:save()
					g:rotate(i / 20 * 3.141592653589793 * 2)
					g.fillStyle = (if JS.truthy(math.fmod(i, 5)) then M.S.sky else M.S.white)
					if JS.truthy(math.fmod(i, 5)) then
						g:fillRect(r * 0.78, -0.5, 1.8, 1)
					else
						M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = r + 3.6, 0, length = 2}), JS.arr({[0] = r + 0.6, 1.8, length = 2}), JS.arr({[0] = r - 1.6, 0, length = 2}), (JS.arr({[0] = r + 0.6, -1.8, length = 2})), length = 4}), M.S.white)
					end
					g:restore()
				end
				g:restore()
				g:save()
				g:rotate(-(t or 0/0) * 0.9)
				g.strokeStyle = M.S.sky
				g.lineWidth = 0.9
				g:beginPath()
				for i = 0, 5 do
					local a = (-1.5707963267948966) + i * 2 * 6.283185307179586 / 5
					if i and i ~= 0 and i == i then
						g:lineTo(math.cos(a) * r * 0.72, math.sin(a) * r * 0.72)
					else
						g:moveTo(math.cos(a) * r * 0.72, math.sin(a) * r * 0.72)
					end
				end
				g:stroke()
				g.strokeStyle = M.S.deep
				g.lineWidth = 1.2
				g:beginPath()
				g:arc(0, 0, r * 0.72, 0, 6.283185307179586)
				g:stroke()
				g:restore()
				g:save()
				g:rotate((t or 0/0) * 1.4)
				for i = 0, 4 do
					g:save()
					g:rotate(i / 5 * 3.141592653589793 * 2)
					M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = r * 0.14, 0, length = 2}), JS.arr({[0] = r * 0.26, 1.3, length = 2}), JS.arr({[0] = r * 0.54, 0, length = 2}), (JS.arr({[0] = r * 0.26, -1.3, length = 2})), length = 4}), M.S.ice)
					g:restore()
				end
				g.fillStyle = M.S.white
				g:beginPath()
				g:arc(0, 0, r * 0.1, 0, 6.283185307179586)
				g:fill()
				g:restore()
			end)
		-- motes of light drawn in to it, from all round
		gl:save()
		gl.globalCompositeOperation = "lighter"
		for i = 0, 17 do
			local ph = math.fmod((t or 0/0) * 0.9 + i / 18, 1)
			local a = i / 18 * 3.141592653589793 * 2 + (t or 0/0) * 0.4
			local d = r * (1.6 - ph * 1.3)
			gl.globalAlpha = math.sin(ph * 3.141592653589793) * (alpha or 0/0)
			gl.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.S.sky else M.S.white)
			gl:fillRect(math.floor(((x or 0/0) + math.cos(a) * d or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin(a) * d or 0/0) + 0.5), 1, 1)
		end
		gl:restore()
	end

	-- ---------- where a sword goes in ----------
	-- All along the line it came (ax, ay): a white flash in a long four-pointed star, a ring of light spreading, lines
	-- of force shooting on ahead, the blade's light shattering into splinters. k: 0 .. 1 over its life.
	M.drawStab = function(self, ctx, gl, x, y, k, t, seed, ax, ay)
		if ax == nil then
			ax = 1
		end
		if ay == nil then
			ay = 0
		end
		local e = M.ease(nil, k)
		local flash = 1 - (M.span(nil, k, 0, 0.3) or 0/0)
		local ang = math.atan2((ay or 0/0), (ax or 0/0))
		M_arena_pixfx.glowAt(nil, gl, x, y, 46, JS.arr({[0] = JS.arr({[0] = 0, "rgba(210, 245, 255, " .. JS.str(0.7 * flash + 0.15 * (1 - (k or 0/0))) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(70, 160, 255, " .. JS.str(0.25 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 100, 255, 0)", length = 2})), length = 3}))
		M_arena_pixfx.drawPixels(nil, ctx, x, y, 90, M.LIGHT, function(_, g)
				g:save()
				g:rotate(ang)
				g.globalAlpha = 1 - (M.span(nil, k, 0.35, 1) or 0/0)
				g.strokeStyle = M.S.blue
				g.lineWidth = 2.4 * (1 - (k or 0/0)) + 0.6
				g:beginPath()
				g:ellipse(0, 0, 5 + (e or 0/0) * 20, 5 + (e or 0/0) * 24, 0, 0, 6.283185307179586)
				g:stroke()
				g.globalAlpha = 1
				for i = 0, 8 do
					local a = i / 9 * 3.141592653589793 * 2 + (M.hash(nil, i, 4, seed) or 0/0) * 0.5
					local fwd = math.max(0, math.cos(a))
					local d0 = 6 + (e or 0/0) * (12 + fwd * 18)
					local len = (5 + fwd * 12) * (1 - (k or 0/0))
					if len < 1 then
						continue
					end
					g.strokeStyle = (if JS.truthy(math.fmod(i, 2)) then M.S.sky else M.S.white)
					g.lineWidth = 1
					g:beginPath()
					g:moveTo(math.cos(a) * d0, math.sin(a) * d0)
					g:lineTo(math.cos(a) * (d0 + len), math.sin(a) * (d0 + len))
					g:stroke()
				end
				local keep = 1 - (M.span(nil, k, 0.05, 0.42) or 0/0)
				if keep > 0 then
					for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 34, 5, M.S.blue, length = 3}), JS.arr({[0] = 28, 3.2, M.S.ice, length = 3}), (JS.arr({[0] = 20, 1.6, M.S.white, length = 3})), length = 3}), -1 do
						local L, w, col = _v[0], _v[1], _v[2]
						M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = (L or 0/0) * keep, 0, length = 2}), JS.arr({[0] = 2, (w or 0/0) * keep, length = 2}), JS.arr({[0] = -(L or 0/0) * 0.32 * keep, 0, length = 2}), (JS.arr({[0] = 2, -(w or 0/0) * keep, length = 2})), length = 4}), col)
						M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = 2, (L or 0/0) * 0.52 * keep, length = 2}), JS.arr({[0] = 2 + (w or 0/0) * keep, 0, length = 2}), JS.arr({[0] = 2, -(L or 0/0) * 0.52 * keep, length = 2}), (JS.arr({[0] = 2 - (w or 0/0) * keep, 0, length = 2})), length = 4}), col)
					end
				end
				g:restore()
				for i = 0, 8 do
					local a = ang + ((M.hash(nil, i, 2, seed) or 0/0) - 0.5) * 2.6
					local d = 4 + (e or 0/0) * (18 + (M.hash(nil, i, 3, seed) or 0/0) * 20)
					local s = (1.8 + (M.hash(nil, i, 7, seed) or 0/0) * 1.8) * (1 - (k or 0/0) * 0.6)
					local r = a + (t or 0/0) * 8 + i
					g:save()
					g:translate(math.cos(a) * d, math.sin(a) * d + (e or 0/0) * (e or 0/0) * 5)
					g:rotate(r)
					g.globalAlpha = 1 - (M.span(nil, k, 0.55, 1) or 0/0)
					M.poly(nil, g, JS.arr({[0] = JS.arr({[0] = s * 1.6, 0, length = 2}), JS.arr({[0] = 0, s * 0.5, length = 2}), JS.arr({[0] = -s * 1.6, 0, length = 2}), (JS.arr({[0] = 0, -s * 0.5, length = 2})), length = 4}), (if JS.truthy(math.fmod(i, 2)) then M.S.ice else M.S.sky))
					g:restore()
				end
			end)
	end
end
local function run()
	M.S = JS.ordered({white = "#ffffff", ice = "#d6f6ff", sky = "#8fe0ff", blue = "#43a6ff", deep = "#1f62dc", ink = "#123a9a"}, {"white", "ice", "sky", "blue", "deep", "ink"})
	M.LIGHT = M_arena_pixfx.palette(nil, G.Object:values(M.S))
	M.hash = function(_, a, b, c)
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	M.span = function(_, k, a, b) return math.max(0, math.min(1, ((k or 0/0) - (a or 0/0)) / ((b or 0/0) - (a or 0/0)))) end
	M.ease = function(_, k) return 1 - (1 - (k or 0/0)) ^ 3 end
	M.poly = function(_, g, pts, col)
			g:beginPath()
			pts:forEach(function(_, _p1, i)
					local x, y = _p1[0], _p1[1]
					return (if i and i ~= 0 and i ~= "" then g:lineTo(x, y) else g:moveTo(x, y))
				end)
			g:closePath()
			g.fillStyle = col
			g:fill()
		end
	M.STEP = 0.05235987755982988
	M.turned = G.Map.new()
end
return hoist, run
end
