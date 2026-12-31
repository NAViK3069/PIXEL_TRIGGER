--!optimize 2
-- The effects that turn, stretch or bend: each a few pictures made beforehand (by the game's own drawing), that the
-- graphics card turns and stretches, as it does the guns - rather than worked out a pixel at a time. (See flips.luau.)
return function(JS, G, CV, R, F, open, wrap, loop)
	local floor, ceil, max, min, abs, sin, cos, sqrt, atan2, pi = math.floor, math.ceil, math.max, math.min, math.abs, math.sin, math.cos, math.sqrt, math.atan2, math.pi
	local kinds, frame, picture = F.kinds, F.frame, F.picture
	local TAU = 2 * pi
	local PX = R["arena/pixfx.js"]
	local function round(v) return floor(v + 0.5) end
	local function clamp(v) return max(0, min(1, v)) end
	-- fn(was, M) takes the place of the game's own
	local function instead(mod, name, make)
		local M = R[mod]
		local was = M[name] or error("flipkinds: no " .. mod .. " " .. name)
		local new = make(was, M)
		M[name] = function(self, ...) if F.baking then return was(self, ...) end return new(self, ...) end
	end

	------------------------------------------------------------ Ea's beam: lengths of it, end to end, and the whirl at the sword
	instead("arena/eafx.js", "drawEaBeam", function(_, M)
		local L, W = 105, 17
		local K, N = TAU / 105, 19
		local half = ceil(W * 1.13 * 1.9) + 1
		kinds["@eaBeam"] = function(w)
			local part = w[2]
			return { W = L + 8, H = half * 2 + 4, n = N, whole = true, paint = function(g, i)
				local p, C, B = i / N, M.C, M.BAYER
				local flow, helix, wave, wind = p * 105 * 5, p * 3 * TAU, p * 3 * TAU, p * 2 * TAU
				for ix = 0, L - 1 do
					local s = ix + 0.5
					local hw = W * (1 + 0.13 * sin(s * K - wave))
					if part == "start" then hw *= min(1, 0.5 + s / 36) end
					if part == "end" and s > L - W then hw *= sqrt(max(0, 1 - ((s - (L - W)) / W) ^ 2)) end
					hw = max(0.5, hw)
					local ph = 2 * K * s - helix
					for iy = -half, half do
						local q = iy
						local ad = abs(q) / hw
						local by = B[(iy % 4) * 4 + ix % 4]
						local col
						if ad <= 1 then
							if not (ad > 0.82 and by < (ad - 0.82) / 0.18) then
								for k = 0, 1 do
									local off = sin(ph + k * pi) * hw * 0.62
									if ad > 0.2 and abs(q - off) < 1.2 then if cos(ph + k * pi) > 0 then col = C.pale break end col = C.ink end
								end
								if not col then
									local n = M.hash(nil, floor((s - flow) / 5) % 21, floor(q / 2) + 50)
									local band = if ad < 0.16 then 1 elseif ad < 0.38 then 2 elseif ad < 0.66 then 3 else 4
									if band >= 3 and n < 0.18 then band += 1 elseif band >= 2 and n > 0.92 then band -= 1 end
									col = ({ C.core, C.hot, C.red, C.dark, C.deep })[band]
								end
							end
						elseif ad < 1.9 then
							local v = (s * K - wind + (if q > 0 then 0 else pi) + ad * 2.4) % TAU
							if v < 0.32 and by < 1.2 - ad * 0.5 then col = if ad < 1.35 then C.red else C.wind
							elseif v > 3 and v < 3.18 and by < 0.4 then col = C.deep end
						end
						if col then g.fillStyle = col; g:fillRect(ix - L // 2, iy, 1, 1) end
					end
				end
			end }
		end
		local VR = 15
		kinds["@eaWhirl"] = function()
			return { W = VR * 2 + 4, H = VR * 2 + 4, n = 1, whole = true, paint = function(g)
				local C, B = M.C, M.BAYER
				for y = -VR, VR do for x = -VR, VR do
					local rr = sqrt(x * x + y * y)
					local k = rr / VR
					if k < 1 then
						local arm = (atan2(y, x) * 3 - rr * 0.45) % TAU
						local col
						if k < 0.22 then col = C.core
						elseif arm < 1.3 then col = if k < 0.5 then C.hot elseif k < 0.8 then C.red else C.dark
						elseif arm < 2.1 and B[(y % 4) * 4 + x % 4] > k then col = if k < 0.6 then C.deep else C.ink end
						if col then g.fillStyle = col; g:fillRect(x, y, 1, 1) end
					end
				end end
			end }
		end
		return function(_, ctx, ox, oy, a, len, wk, t, seed)
			if wk <= 0.02 then return end
			local i = floor(t * 30) % N
			ctx:save()
			ctx:translate(ox, oy)
			ctx:rotate(a)
			ctx:scale(1, wk)
			ctx.imageSmoothingEnabled = false
			local function piece(part, x, n)
				local b = open("@eaBeam;" .. part)
				local fr = frame(b, i)
				local c = picture(fr)
				c._fine, b.fine = true, true
				F.ahead(b, i)
				local sx = -L // 2 + 1 - fr.x      -- (where the piece's start is in its picture)
				local w = min(n, c._w - sx)
				if w > 0 then ctx:drawImage(c, max(0, sx), 0, w, c._h, x + max(0, -sx), fr.y, w, c._h) end
			end
			-- (what's off the screen isn't put there)
			local body = len - L
			local at = 0
			while at < body do
				local x, y = ctx._e + ctx._a * (at + L / 2), ctx._f + ctx._b * (at + L / 2)
				if x > -90 and y > -90 and x < ctx.canvas._w + 90 and y < ctx.canvas._h + 90 then piece(if at == 0 then "start" else "mid", at, min(L, body - at)) end
				at += L
			end
			piece("end", max(0, body), L)
			ctx:restore()
			F.turned(ctx, open("@eaWhirl;1"), 0, ox, oy, -t * 16 / 3, min(1, wk * 1.4), min(1, wk * 1.4))
			for s = 0, len - 1, 90 do
				PX.glowAt(nil, ctx, ox + cos(a) * s, oy + sin(a) * s, 40 * wk, JS.arr({ [0] = JS.arr({ [0] = 0, "rgba(255, 40, 40, 0.22)", length = 2 }), JS.arr({ [0] = 1, "rgba(255, 0, 0, 0)", length = 2 }), length = 2 }))
			end
		end
	end)

	------------------------------------------------------------ Excalibur's wave, and the thread it's going to run down: lengths end to end too
	-- (as many of `L` as it takes from 0 to `len`, the last of them ending there; part(i) is each one's book)
	local function lengths(ctx, L, len, i, part, first, last)
		local function piece(b, x, from, n)
			local book = open(b)
			local fr = frame(book, i)
			if not fr.w then return end
			local c = picture(fr)
			c._fine, book.fine = true, true
			F.ahead(book, i)
			local sx = -L // 2 - fr.x + from     -- (where the bit of it that's wanted starts in its picture)
			local a, z = max(0, sx), min(c._w, sx + n)
			if z > a then ctx:drawImage(c, a, 0, z - a, c._h, x + a - sx, fr.y, z - a, c._h) end
		end
		local body, at = len - L, 0
		while at < body do
			local x, y = ctx._e + ctx._a * (at + L / 2), ctx._f + ctx._b * (at + L / 2)
			if x > -L and y > -L and x < ctx.canvas._w + L and y < ctx.canvas._h + L then piece(if at == 0 then first else part, at, 0, min(L, body - at)) end
			at += L
		end
		if body >= 0 then piece(last, body, 0, L) return end
		local n = len / 2     -- (shorter than one: the start of the first, and the end of the last)
		piece(first, 0, 0, n)
		piece(last, n, L - n, n)
	end
	instead("arena/holyfx.js", "drawExWave", function(_, M)
		local L, W, N, K = 162, 24, 19, TAU / 162
		local half = ceil(W * 1.9)
		kinds["@exWave"] = function(w)
			local part = w[2]
			return { W = L + 8, H = half * 2 + 4, n = N, whole = true, paint = function(g, i)
				local p, C, B, hash = i / N, M.C, M.BAYER, M.hash
				local bands = { [0] = C.core, C.pale, C.goldHi, C.gold, C.amber }
				local flow, wave = p * L * 5, p * 2 * TAU
				for ix = 0, L - 1 do
					local s = ix + 0.5
					local hw = W * (1 + 0.06 * sin(s * K - wave))
					if part == "start" then hw *= min(1, 0.4 + s / 50) end
					if part == "front" and s > L - 30 then hw *= 1 + 0.4 * (s - (L - 30)) / 30 end
					if part == "front" or part == "end" then if s > L - hw then hw *= sqrt(max(0, 1 - ((s - (L - hw)) / max(1, hw)) ^ 2)) end end
					hw = max(0.5, hw)
					local lit = { [0] = hash(nil, ix, 3, i // 2) > 0.93, hash(nil, ix, 4, i // 2) > 0.93 }
					local reach = 1.2 + 0.5 * hash(nil, ix, 5)
					for q = -half, half do
						local ad, by, col = abs(q) / hw, B[(q % 4) * 4 + ix % 4], nil
						if ad <= 1 then
							if ad > 0.86 and by < (ad - 0.86) / 0.14 then continue end
							if part == "front" and s > L - 7 and ad < 0.95 then col = C.core
							else
								local n = hash(nil, floor((s - flow) / 9) % 18, floor(q / 1.5) + 70)
								local band = if ad < 0.25 then 0 elseif ad < 0.5 then 1 elseif ad < 0.75 then 2 elseif ad < 0.93 then 3 else 4
								if n > 0.9 and band > 0 then band -= 1 elseif n < 0.07 and band < 4 and band > 0 then band += 1 end
								col = bands[band]
							end
						elseif ad < 1.75 then
							if lit[if q > 0 then 0 else 1] and ad < reach then col = if ad < 1.3 then C.goldHi else C.gold
							elseif ad < 1.25 and by < (1.25 - ad) * 1.2 then col = C.gold end
						end
						if col then g.fillStyle = col; g:fillRect(ix - L // 2, q, 1, 1) end
					end
				end
			end }
		end
		-- the star of light at the sword's point
		local BR = 20
		kinds["@exStar"] = function()
			return { W = BR * 2 + 4, H = BR * 2 + 4, n = 1, whole = true, paint = function(g)
				local C = M.C
				for y = -BR, BR do for x = -BR, BR do
					local k = sqrt(x * x + y * y) / BR
					if k < 1 and (k < 0.25 or abs(sin(atan2(y, x) * 4)) ^ 6 > k * 1.1) then
						g.fillStyle = if k < 0.4 then C.core elseif k < 0.7 then C.pale else C.goldHi
						g:fillRect(x, y, 1, 1)
					end
				end end
			end }
		end
		return function(_, ctx, ox, oy, a, len, wk, t, seed, full)
			if wk <= 0.02 then return end
			ctx:save()
			ctx:translate(ox, oy)
			ctx:rotate(a)
			ctx:scale(1, wk)
			ctx.imageSmoothingEnabled = false
			lengths(ctx, L, len, floor(t * 30) % N, "@exWave;mid", "@exWave;start", if full then "@exWave;end" else "@exWave;front")
			ctx:restore()
			local b = min(1, wk * 1.3)
			F.turned(ctx, open("@exStar;1"), 0, ox, oy, -t * 0.75, b, b)
			local ux, uy, w, h, hash = cos(a), sin(a), ctx.canvas._w, ctx.canvas._h, M.hash
			ctx:save()
			ctx.globalCompositeOperation, ctx.fillStyle = "lighter", M.C.core
			for i = 0, 25 do
				local tw = sin(t * (10 + hash(nil, i, 3) * 10) + i * 3)
				if tw >= 0.3 then
					local s, q = hash(nil, i, seed, 1) * len, (hash(nil, i, 2) - 0.5) * W * wk * 3
					local x, y, l = round(ox + ux * s - uy * q), round(oy + uy * s + ux * q), if tw > 0.85 then 2 else 1
					ctx:fillRect(x - l, y, l * 2 + 1, 1)
					ctx:fillRect(x, y - l, 1, l * 2 + 1)
				end
			end
			ctx:restore()
			for s = 0, len - 1, 90 do
				PX.glowAt(nil, ctx, ox + ux * s, oy + uy * s, 50 * wk, JS.arr({ [0] = JS.arr({ [0] = 0, "rgba(255, 230, 140, 0.24)", length = 2 }), JS.arr({ [0] = 1, "rgba(255, 200, 80, 0)", length = 2 }), length = 2 }))
			end
		end
	end)
	instead("arena/holyfx.js", "drawExGuide", function(_, M)
		local L, W, N = 240, 24, 12
		kinds["@exGuide"] = function(w)
			local k = tonumber(w[2]) / 3
			return { W = L + 8, H = W * 2 + 4, n = N, whole = true, paint = function(g, i)
				local C = M.C
				for s = 0, L - 1 do
					local bead = (s - i * 8 / N) % 8 < 2
					g.globalAlpha, g.fillStyle = if bead then 1 else 0.55 + 0.3 * k, if bead then C.core else C.goldHi
					g:fillRect(s - L // 2, 0, 1, 1)
				end
				g.globalAlpha, g.fillStyle = 0.3 + 0.45 * k, C.goldHi
				for s = i * 4 % 6, L - 1, 6 do g:fillRect(s - L // 2, -W, 1, 1); g:fillRect(s - L // 2, W, 1, 1) end
			end }
		end
		return function(_, ctx, ox, oy, a, len, k, t, seed, fade)
			fade = fade or 1
			if fade <= 0.02 or len <= 0 then return end
			local C, hash, ux, uy = M.C, M.hash, cos(a), sin(a)
			ctx:save()
			ctx.globalAlpha = fade
			ctx:save()
			ctx:translate(ox, oy)
			ctx:rotate(a)
			ctx.imageSmoothingEnabled = false
			local b = "@exGuide;" .. round(clamp(k) * 3)
			lengths(ctx, L, len, floor(t * 30) % N, b, b, b)
			ctx:restore()
			ctx.globalCompositeOperation = "lighter"
			local function star(x, y, r, c)
				ctx.fillStyle = c
				if r == 0 then ctx:fillRect(x, y, 1, 1) return end
				ctx:fillRect(x - r, y, r * 2 + 1, 1)
				ctx:fillRect(x, y - r, 1, r)
				ctx:fillRect(x, y + 1, 1, r)
			end
			local wide, high = ctx.canvas._w, ctx.canvas._h
			local alpha = ctx.globalAlpha
			for i = 0, floor(len / 8) - 1 do
				local beat = sin(t * (9 + hash(nil, i, seed) * 8) + hash(nil, i, 3) * 6.3)
				if beat >= 0.2 then
					local s, q = hash(nil, i, seed, 1) * len, (hash(nil, i, seed, 2) - 0.5) * 2 * W * (0.3 + 0.7 * k)
					local x, y = round(ox + ux * s - uy * q), round(oy + uy * s + ux * q)
					local X, Y = x + ctx._e, y + ctx._f
					if X > -3 and Y > -3 and X < wide + 3 and Y < high + 3 then
						ctx.globalAlpha = alpha * min(1, beat)
						star(x, y, if beat > 0.85 then 2 elseif beat > 0.5 then 1 else 0, if hash(nil, i, 4) > 0.5 then C.core else C.pale)
					end
				end
			end
			if len > 4 then
				local hx, hy = round(ox + ux * len), round(oy + uy * len)
				ctx.globalAlpha = alpha
				star(hx, hy, 3, C.core)
				ctx.fillStyle = C.goldHi
				ctx:fillRect(hx - 1, hy - 1, 3, 3)
			end
			ctx:restore()
		end
	end)

	------------------------------------------------------------ the dragon: painted flying straight, its body bent along the way it's been
	instead("arena/dragonfx.js", "drawDragon", function(was)
		local BODY, RATE, SECS = 240, 20, 1.6
		kinds["@drawDragon"] = function()
			return { W = 576, H = 128, n = RATE * SECS, whole = true, paint = function(g, i)
				was(nil, g, 0, 0, 0, JS.arr({ [0] = { x = -22, y = 0 }, { x = -22 - BODY, y = 0 }, length = 2 }), (i + 0.5) / RATE, 1, 3)
			end }
		end
		return function(_, ctx, hx, hy, a, pts, t, fade, seed)
			if fade <= 0.02 then return end
			local b, i = open("@drawDragon;1"), floor(t * RATE) % (RATE * SECS)
			local fr = frame(b, i)
			local c = picture(fr)
			c._fine, b.fine = true, true
			F.ahead(b, i)
			ctx:save()
			ctx.imageSmoothingEnabled = false
			ctx.globalAlpha = fade
			local flip = if cos(a) >= 0 then 1 else -1
			local neck = -20 - fr.x               -- (in the picture: from here on it's its head)
			ctx:save()
			ctx:translate(hx, hy); ctx:rotate(a); ctx:scale(1, flip)
			ctx:drawImage(c, neck - 5, 0, c._w - neck + 5, c._h, -25, fr.y, c._w - neck + 5, c._h)
			ctx:restore()
			-- its body, a length at a time, each the way it went there: those that go the same way in one
			local total = 0
			for i = 1, pts.length - 1 do total += sqrt((pts[i].x - pts[i - 1].x) ^ 2 + (pts[i].y - pts[i - 1].y) ^ 2) end
			total = min(total, BODY)
			if total > 3 then
				local k = total / (BODY + 12)     -- (less of a way gone yet: all of it, drawn up shorter)
				local i, into = 1, 0
				local function at(step)         -- further along it, by step
					while i < pts.length do
						local p, q = pts[i - 1], pts[i]
						local d = sqrt((q.x - p.x) ^ 2 + (q.y - p.y) ^ 2)
						if into + step <= d and d > 0 then into += step; local u = into / d; return p.x + (q.x - p.x) * u, p.y + (q.y - p.y) * u end
						step -= d - into
						i += 1; into = 0
					end
					local p = pts[pts.length - 1]
					return p.x, p.y
				end
				local x0, y0 = at(0)
				local from, dir, d = 0, nil, 0
				local bx, by = x0, y0
				local px, py = x0, y0
				local function put(x1, y1, upto)
					local n = (upto - from) / k
					local sx = neck - from / k - n
					local w = min(n, neck - from / k)
					if w <= 0 or sx + w <= 0 then return end
					local cut = max(0, -sx)
					ctx:save()
					ctx:translate(bx, by); ctx:rotate(atan2(by - y1, bx - x1)); ctx:scale(k, flip)
					ctx:drawImage(c, sx + cut, 0, w - cut, c._h, -n + cut - 1.5, fr.y, w - cut + 3, c._h)
					ctx:restore()
				end
				while d < total do
					local step = min(6, total - d)
					local x, y = at(step)
					local way = atan2(py - y, px - x)
					if dir and abs((way - dir + pi) % TAU - pi) > 0.06 then put(px, py, d); from, bx, by, dir = d, px, py, way end
					dir = dir or way
					d += step
					px, py = x, y
				end
				put(px, py, d)
			end
			ctx:restore()
			-- the light round it
			for _, o in fr.halos do
				ctx:save()
				ctx.globalCompositeOperation = "lighter"
				ctx:translate(hx - cos(a) * 30, hy - sin(a) * 30)
				ctx.fillStyle, ctx.globalAlpha = o.style, fade
				ctx:translate(-o.style.x0, -o.style.y0)
				ctx:fillRect(o.x, o.y, o.w, o.h)
				ctx:restore()
				break
			end
		end
	end)

	------------------------------------------------------------ chidori going in: one, turned the way it goes
	instead("arena/skillfx.js", "drawChidoriStab", function(was)
		kinds["@drawChidoriStab"] = function(w)
			local seed = tonumber(w[2])
			return { W = 256, H = 256, n = 27, res = 2, paint = function(g, i) local k = (i + 0.5) / 27; was(nil, g, 0, 0, 0, k, k * 0.45 + seed, seed * 7 + 2) end }
		end
		return function(_, ctx, x, y, a, k, _, seed) F.turned(ctx, open("@drawChidoriStab;" .. floor(seed * 13) % 2), floor(k * 27), x, y, a) end
	end)

	------------------------------------------------------------ the void's orb, its lightning, and the beam behind it
	instead("arena/void.js", "drawVoidHole", function(was)
		kinds["@drawVoidHole"] = function(w)
			local r = tonumber(w[2])
			local wide = r * 7 + 16
			return { W = wide, H = wide, n = 32, res = 2, paint = function(g, i) was(nil, g, g, 0, 0, r, (i + 0.5) / 20, 3, nil) end }
		end
		return function(_, ctx, _, x, y, r, t)
			if r > 0.5 then F.play(ctx, open("@drawVoidHole;" .. max(1, round(r))), floor(t * 20) % 32, x, y) end
		end
	end)
	instead("arena/void.js", "drawBolts", function(was)
		local FADES = { 0.8, 1, 0.6, 0.4, 0.2, 0 }
		kinds["@drawBolts"] = function(w)
			local r, n, reach = tonumber(w[2]), tonumber(w[3]), tonumber(w[4])
			local wide = (r + reach * 1.7) * 2 + 16
			-- (each lot of them dying away as the next comes, rather than gone and there)
			return { W = wide, H = wide, n = 36, res = 2, paint = function(g, i)
				for back = 2, 0, -1 do
					local tick = i // 2 - back
					local a = FADES[back * 2 + i % 2 + 1]
					if a > 0.05 then g.globalAlpha = a; was(nil, g, 0, 0, r, n, (tick % 18 + 0.5) / 18, reach) end
				end
			end }
		end
		return function(_, ctx, x, y, r, n, t, reach)
			r, reach = round(r), round((reach or 14) / 4) * 4
			-- (growing in the hand, all three go together: one to each size, all made beforehand)
			if r >= 5 and r <= 11 and reach < 28 then local k = (r - 5) / 6; n, reach = 2 + round(k * 4), round((10 + k * 12) / 4) * 4 end
			F.play(ctx, open("@drawBolts;" .. r .. ";" .. n .. ";" .. reach), floor(t * 36) % 36, x, y)
		end
	end)
	instead("arena/main.js", "voidBeam", function(was)
		kinds["@voidBeam"] = function() return { W = 160, H = 32, n = 16, whole = true, paint = function(g, i) was(nil, g, -64, 0, 64, 0, (i + 1) / 16) end } end
		return function(_, ctx, x0, y0, x1, y1, fade)
			local l = sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
			if l > 1 then F.turned(ctx, open("@voidBeam;1"), max(0, floor(fade * 16 + 0.5) - 1), (x0 + x1) / 2, (y0 + y1) / 2, atan2(y1 - y0, x1 - x0), l / 128, 1, 1) end
		end
	end)

	------------------------------------------------------------ those that go off where they are
	wrap("arena/flame.js", "drawFireBurst", 1, { "x", "y", "k", "t", "seed" }, 0.7, 40, function() return 300 end, 1)
	instead("arena/skillfx.js", "drawHackWave", function(was, M)
		local none = JS.arr({ length = 0 })
		kinds["@drawHackWave"] = function(w)
			local r = tonumber(w[2])
			return { W = r * 2.6 + 16, H = r * 2.6 + 16, n = 28, res = 2, paint = function(g, i) local k = (i + 0.5) / 28; was(nil, g, 0, 0, k, k * 0.7, 3.7, r, none) end }
		end
		return function(_, ctx, x, y, k, t, seed, r, links)
			F.play(ctx, open("@drawHackWave;" .. round(r)), floor(k * 28), x, y)
			if k > 0.75 or not links then return end
			M.lit(nil, ctx, function()
				ctx.globalAlpha = 1 - k / 0.75
				ctx.fillStyle = "#7affb0"
				for _, l in JS.of(links) do if l then
					local px, py = x, y
					for i = 1, 6 do
						local nx, ny = l.x, l.y
						if i < 6 then
							nx = x + (l.x - x) * i / 6 + (M.hash(nil, i, floor(t * 30), seed) - 0.5) * 12
							ny = y + (l.y - y) * i / 6 + (M.hash(nil, i, floor(t * 30), seed + 1) - 0.5) * 12
						end
						PX.pixLine(nil, ctx, px, py, nx, ny)
						px, py = nx, ny
					end
				end end
			end)
		end
	end)

	instead("arena/skillfx.js", "drawChidoriHit", function(was)
		kinds["@drawChidoriHit"] = function(w)
			local seed = tonumber(w[2])
			return { W = 256, H = 256, n = 28, res = 2, paint = function(g, i) was(nil, g, 0, 0, 0, (i + 0.5) / 28, seed * 7 + 2) end }
		end
		return function(_, ctx, x, y, a, k, seed) F.turned(ctx, open("@drawChidoriHit;" .. floor(seed * 13) % 2), floor(k * 28), x, y, a) end
	end)
	instead("arena/rift.js", "drawRiftBurst", function(was)
		kinds["@drawRiftBurst"] = function() return { W = 128, H = 128, n = 28, paint = function(g, i) was(nil, g, 0, 0, (i + 0.5) / 28) end } end
		return function(_, ctx, x, y, k) F.play(ctx, open("@drawRiftBurst;1"), floor(k * 28), x, y) end
	end)

	------------------------------------------------------------ those that go round and round, once they're there (growing, or going: all of it stretched)
	instead("arena/rift.js", "drawRiftPortal", function(was)
		kinds["@drawRiftPortal"] = function(w) return { W = 128, H = 128, n = 52, paint = function(g, i) was(nil, g, 0, 15, 1, (i + 0.5) / 30, tonumber(w[2]) * 3 + 1, 1) end } end
		return function(_, ctx, x, y, k, t, seed, fade)
			fade = fade or 1
			local s = (1 - (1 - clamp(k)) ^ 3) * fade
			if s < 0.07 then return end
			local b, i = open("@drawRiftPortal;" .. floor(seed) % 2), floor(t * 30) % 52
			if s > 0.99 then F.play(ctx, b, i, x, y - 15) else F.turned(ctx, b, i, x, y - 15, 0, s, s, fade) end
		end
	end)
	for _, o in { { "arena/swords.js", "drawSwordCircle", 1.5, 84, 144, nil }, { "arena/galaxy.js", "drawCircle", 1.6, 45, 96, 20 } } do
		local fn, grow, N, wide, size = o[2], o[3], o[4], o[5], o[6]
		instead(o[1], fn, function(was)
			kinds["@" .. fn] = function()
				return { W = wide, H = wide, n = N, res = 2, paint = function(g, i)
					if size then was(nil, g, g, 0, 0, size, 1, (i + 0.5) / 20, 1) else was(nil, g, g, 0, 0, 1, (i + 0.5) / 20, 1) end
				end }
			end
			return function(_, ctx, _, x, y, ...)
				local a = { ... }
				if size then table.remove(a, 1) end
				local k, t, alpha = a[1], a[2], a[3] or 1
				local s = 1 - (1 - clamp(k * grow)) ^ 3
				if s < 0.05 or alpha <= 0 then return end
				local b, i = open("@" .. fn .. ";1"), floor(t * 20) % N
				if s > 0.99 and alpha > 0.99 then F.play(ctx, b, i, x, y) else F.turned(ctx, b, i, x, y, 0, s, s, alpha) end
			end
		end)
	end

	------------------------------------------------------------ the shield: how worn it is, in six; hit, the same all lit over it
	instead("arena/skillfx.js", "drawShieldBubble", function(was)
		local N = 42
		kinds["@drawShieldBubble"] = function(w)
			local k, hit = tonumber(w[2]) / 5, tonumber(w[3])
			return { W = 128, H = 128, n = if hit > 0 then 1 else N, res = 2, paint = function(g, i) was(nil, g, 0, 0, k, hit, 9, 9, (i + 0.5) / 20) end }
		end
		return function(_, ctx, x, y, k, hit, age, left, t)
			local open_ = 1 - (1 - clamp(age / 0.2)) ^ 3
			local s = open_ * (1 + (1 - clamp(age / 0.3)) ^ 3 * 0.25)
			if s < 0.08 then return end
			local fade, way = min(1, left / 0.2), ceil(clamp(k) * 5)
			local b = open("@drawShieldBubble;" .. way .. ";0")
			if s > 0.99 and s < 1.01 and fade >= 1 then F.play(ctx, b, floor(t * 20) % N, x, y) else F.turned(ctx, b, floor(t * 20) % N, x, y, 0, s, s, fade) end
			if hit > 0.02 then F.turned(ctx, open("@drawShieldBubble;" .. way .. ";1"), 0, x, y, 0, s, s, fade * min(1, hit)) end
		end
	end)

	------------------------------------------------------------ Excalibur's sword: by how lit it is
	instead("arena/holyfx.js", "drawExSword", function(was)
		kinds["@drawExSword"] = function(w)
			local light = tonumber(w[2]) / 10
			return { W = 160, H = 64, n = if light > 0 then 6 else 1, whole = true, paint = function(g, i) g:scale(2, 2); was(nil, g, light, (i + 0.5) / 14) end }
		end
		return function(_, ctx, light, t)
			local q = round(clamp(light) * 10)
			F.turned(ctx, open("@drawExSword;" .. q), if q > 0 then floor(t * 14) % 6 else 0, 0, 0, 0, 0.5, 0.5)
		end
	end)

	------------------------------------------------------------ the wheel of adaptation: its eight spokes come round again every eighth
	instead("arena/adapt.js", "drawWheel", function(was)
		local WAYS = 12
		kinds["@drawWheel"] = function(w)
			local r, tilt = tonumber(w[2]), tonumber(w[3]) / 100
			return { W = r * 2 + 16, H = r * 2 + 16, n = WAYS * 4, whole = true, paint = function(g, i) was(nil, g, 0, 0, r, (i % WAYS + 0.5) / WAYS * pi / 4, tilt, i // WAYS / 3) end }
		end
		return function(_, ctx, x, y, r, ang, tilt, light)
			F.play(ctx, open("@drawWheel;" .. r .. ";" .. round((tilt or 1) * 100)), floor(ang / (pi / 4) * WAYS) % WAYS + round(clamp(light or 0) * 3) * WAYS, x, y)
		end
	end)

	------------------------------------------------------------ the arms on their back: plates and joints, each a little picture
	instead("arena/octo.js", "drawOctoArms", function(_, M)
		-- (put together in one picture a fighter: each little part a list of its pixels)
		local S, H = 256, 256
		local parts = {}
		local function part(key, paint)
			local l = parts[key]
			if l then return l end
			local c = CV.new(16, 16)
			paint(c:getContext("2d"))
			local buf = CV.pixels(c)
			l = {}
			for y = 0, 15 do for x = 0, 15 do
				local v = buffer.readu32(buf, (y * 16 + x) * 4)
				if v >= 16777216 then l[#l + 1] = (y - 8) * S + x - 8; l[#l + 1] = v end
			end end
			parts[key] = l
			return l
		end
		return function(_, ctx, f)
			local root, t = M.octoRoot(nil, f), f.game.time
			local c = f._octoArms
			if not c then c = CV.fromBuffer(S, H, buffer.create(S * H * 4)); c._held = true; f._octoArms = c end
			local buf = c._buf
			buffer.fill(buf, 0, 0)
			local X, Y = round(root.x) - S // 2, round(root.y) - H // 2
			local function put(l, x, y)
				x, y = round(x) - X, round(y) - Y
				if x < 8 or y < 8 or x >= S - 8 or y >= H - 8 then return end
				local at = y * S + x
				for i = 1, #l, 2 do buffer.writeu32(buf, (at + l[i]) * 4, l[i + 1]) end
			end
			local function disc(x, y, r, col)
				local q = round(r * 5)
				put(part("d" .. q .. col, function(g) M.disc(nil, g, 8, 8, q / 5, col) end), x, y)
			end
			local rx, ry = root.x, root.y
			for i = 0, f.octo.arms.length - 1 do
				local tip = f:octoTip(i)
				local tx, ty = tip.x, tip.y
				local cx, cy = rx - f.facing * (10 + i * 3) + sin(t * 1.7 + i) * 3, ry - 20 - (i % 2) * 6 + cos(t * 1.3 + i * 2) * 2
				local len = sqrt((tx - rx) ^ 2 + (ty - ry) ^ 2) + sqrt((cx - rx) ^ 2 + (cy - ry) ^ 2) * 0.5
				if len >= 3 then
					local n = max(4, ceil(len / 2))
					for j = 0, n do
						local q = j / n
						local u = 1 - q
						disc(u * u * rx + 2 * u * q * cx + q * q * tx, u * u * ry + 2 * u * q * cy + q * q * ty, 2.2 - q * 0.9, "#0d1014")
					end
					local segs = max(2, round(len / 4.6))
					for j = 0, segs - 1 do
						local q = (j + 0.5) / segs
						local u = 1 - q
						local dx, dy = u * (cx - rx) + q * (tx - cx), u * (cy - ry) + q * (ty - cy)
						local way, h = round(atan2(dy, dx) / TAU * 48) % 48, round((3.3 - q * 1.4) * 5)
						put(part(way * 64 + h, function(g) M.plate(nil, g, 8, 8, cos(way / 48 * TAU), sin(way / 48 * TAU), 1.9, h / 5) end), u * u * rx + 2 * u * q * cx + q * q * tx, u * u * ry + 2 * u * q * cy + q * q * ty)
					end
					disc(rx, ry, 4, "#0d1014")
					disc(rx, ry, 3, "#5d6773")
				end
			end
			CV.wrote(c)
			ctx:drawImage(c, X, Y)
			ctx.fillStyle = "#b4c0cc"
			ctx:fillRect(round(rx) - 1, round(ry) - 2, 3, 1)
		end
	end)

	------------------------------------------------------------ the gleam that goes over something to be picked up
	instead("arena/main.js", "drawGlint", function(was, M)
		return function(_, ctx, img, x, y, k)
			local q = floor(k * 24)
			local l = img._glints
			if not l or img._glintVer ~= img._ver then l = {}; img._glints, img._glintVer = l, img._ver end
			local c = l[q]
			if not c then
				c = CV.new(img.width, img.height)
				c._soft = true
				c.res = img.res
				local g = c:getContext("2d")
				g.imageSmoothingEnabled = false
				-- (as the game's own has it, on a canvas of its own size)
				local s = round(-img.height + (q + 0.5) / 24 * (img.width + img.height * 2))
				local buf, src, W, H, res = c._buf, CV.pixels(img), img.width, img.height, img.res or 1
				for j = 0, H - 1 do for i = 0, W - 1 do
					local a0 = buffer.readu32(src, (j * W + i) * 4) // 16777216
					if a0 > 0 then
						local d = i + 0.5 - s + j + 0.5
						local v = if d >= -2 * res and d < 0 then { 200, 245, 255, 0.55 } elseif d >= 0 and d < 2 * res then { 255, 255, 255, 0.95 } elseif d >= 3 * res and d < 4 * res then { 255, 255, 255, 0.6 } else nil
						if v then buffer.writeu32(buf, (j * W + i) * 4, v[1] + v[2] * 256 + v[3] * 65536 + floor(v[4] * a0) * 16777216) end
					end
				end end
				CV.wrote(c)
				l[q] = c
			end
			ctx:drawImage(c, x, y, R["combat/gunart.js"].artW(nil, img), R["combat/gunart.js"].artH(nil, img))
		end
	end)

	------------------------------------------------------------ things to have ready that aren't frames
	local V = R["arena/guanyin.js"]
	-- an arm at rest, at one of the nine places along its sway
	function V.restArm(_, n, q)
		local A = V.GUAN_ARMS[n]
		return CV.keepTrim("arm" .. n .. "," .. q, 200, 200, function(h)
			V.drawArm(nil, h, V.armNow(nil, n, 100 - A.sx, 100 - A.sy, (math.asin(q / 4) - A.i * 0.9 - A.s) / 1.3, 1, nil), A.s, A.pray)
		end)
	end
	local body = V.body
	V.body = function() local c = body(nil); c._pale = true; return c end   -- (its light: the whole of it, faint)
	function V.bonePic(_, ways, way, len, w0, w1)
		local S = len + 10
		return CV.keepTrim("bone" .. ways .. "," .. way .. "," .. len .. "," .. w0 .. "," .. w1, S * 2, S * 2, function(g)
			local hx, hy = cos(way / ways * TAU) * len, sin(way / ways * TAU) * len
			V.bonePaint(nil, g, S - hx, S - hy, S + hx, S + hy, w0, w1)
		end), S
	end
	kinds["!guanBones"] = function()
		return { n = 16 * 34 * 2, run = function(i) V.bonePic(nil, 16, i // 2 % 16, i // 32 * 2 + 4, 7 - i % 2, 6 - i % 2) end }
	end
	-- the arms coming out from its sides, at the start of it: how far out, in 24
	instead("arena/guanyin.js", "drawGuanArms", function(was)
		kinds["@guanArms"] = function(w)
			local front = w[2] == "f"
			return { W = 320, H = 320, n = 24, paint = function(g, i)
				local arms, k = V.GUAN_ARMS, (i + 0.5) / 24
				for n = arms.length - 1, 0, -1 do
					local A = arms[n]
					if not not A.front == front then V.drawArm(nil, g, V.armNow(nil, n, 0, 110, 0, k, nil), A.s, A.pray) end
				end
			end }
		end
		return function(self, ctx, x, y, t, spread, strikes, front, fade)
			fade = fade or 1
			if spread > 0 and spread < 1 and fade > 0 and strikes.size == 0 then
				ctx:save()
				ctx.globalAlpha *= 0.95 * fade
				F.play(ctx, open("@guanArms;" .. (if front then "f" else "b")), floor(spread * 24), x, y - 110)
				ctx:restore()
				return
			end
			return was(self, ctx, x, y, t, spread, strikes, front, fade)
		end
	end)
	-- the vampire's sigil
	instead("arena/skillfx.js", "bloodSigil", function(was)
		kinds["@bloodSigil"] = function() return { W = 96, H = 96, n = 63, paint = function(g, i) was(nil, g, 0, 0, 22, 1, (i + 0.5) / 20) end } end
		return function(_, ctx, x, y, r, k, t)
			if r < 3 then return end
			local b, i = open("@bloodSigil;1"), floor(t * 20) % 63
			if r > 21.8 and k > 0.99 then F.play(ctx, b, i, x, y) else F.turned(ctx, b, i, round(x), round(y), 0, r / 22, r / 22, k) end
		end
	end)
	local function handOf(way, s, u, side)
		return CV.keepTrim("hand" .. way .. "," .. s .. "," .. u .. "," .. side, 64, 64, function(g) V.handPaint(nil, g, 32, 32, way / 8, s / 3, u / 3, side) end)
	end
	function V.hand(_, ctx, hx, hy, ha, spread, curl, side)
		local t = handOf((round(ha * 8) + 25) % 50 - 25, round(clamp(spread) * 3), round(clamp(curl) * 3), side)
		ctx:drawImage(t.c, round(hx) - 32 + t.x, round(hy) - 32 + t.y)
	end
	kinds["!guanArms"] = function()
		local arms = V.GUAN_ARMS
		return { n = arms.length * 9, run = function(i) V.restArm(nil, i // 9, i % 9 - 4) end }
	end
	kinds["!guanHands"] = function()
		-- (the ways a hand points: eight to a radian, all the way round)
		return { n = 50 * 16 * 2, run = function(i)
			local held = i // 2 % 16
			handOf(i // 2 // 16 - 25, held // 4, held % 4, if i % 2 == 0 then -1 else 1)
		end }
	end
	local GF = R["arena/goldfx.js"]
	kinds["!daggers"] = function()
		local list = {}
		for k in GF.fangArt do list[#list + 1] = k end
		return { n = max(1, #list * GF.FANG_TURNS), run = function(i) if #list > 0 then GF.daggerCanvas(nil, list[i // GF.FANG_TURNS + 1], i % GF.FANG_TURNS) end end }
	end
end
