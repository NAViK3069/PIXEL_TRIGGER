-- arena/guanyin.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/guanyin.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local M_engine_pixel = R["engine/pixel.js"]
local function hoist()
	-- An arm at rest (n: which), the avatar's foot at (x, y): { sx, sy (shoulder), ex, ey (elbow), hx, hy (wrist), ha (the
	-- way the hand points) } - swaying a little as it breathes (t), and spread out only as far as `spread` (0: folded down
	-- its sides .. 1). (The praying pair: always in prayer, and still.)
	M.armRest = function(self, n, x, y, t, spread)
		if spread == nil then
			spread = 1
		end
		local A = M.GUAN_ARMS[n]
		local k = (if A.pray and A.pray ~= 0 and A.pray ~= "" then 1 else M.ease(nil, spread))
		local sw = (if A.pray and A.pray ~= 0 and A.pray ~= "" then 0 else math.sin(((t or 0/0) * 1.3 + (A.i or 0/0) * 0.9 + (A.s or 0/0) or 0/0)) * 0.05)
		local a1 = 1.4 + ((A.a1 or 0/0) - 1.4) * (k or 0/0) + sw
		local a2 = 1.5 + ((A.a2 or 0/0) - 1.5) * (k or 0/0) + sw * 1.6
		local dir = function(_, a)
				return (if (A.s or 0/0) > 0 then JS.arr({[0] = math.cos((a or 0/0)), (math.sin((a or 0/0))), length = 2}) else JS.arr({[0] = -math.cos((a or 0/0)), (math.sin((a or 0/0))), length = 2}))
			end
		local ux, uy
		do
			local _t1 = dir(nil, a1)
			ux = _t1[0]
			uy = _t1[1]
		end
		local fx, fy
		do
			local _t2 = dir(nil, a2)
			fx = _t2[0]
			fy = _t2[1]
		end
		local sx = JS.add(x, A.sx)
		local sy = JS.add(y, A.sy)
		local ex = (sx or 0/0) + (ux or 0/0) * (A.l1 or 0/0)
		local ey = (sy or 0/0) + (uy or 0/0) * (A.l1 or 0/0)
		return {
			sx = sx,
			sy = sy,
			ex = ex,
			ey = ey,
			hx = (ex or 0/0) + (fx or 0/0) * (A.l2 or 0/0),
			hy = (ey or 0/0) + (fy or 0/0) * (A.l2 or 0/0),
			ha = (if A.ha ~= nil then A.ha else math.atan2((fy or 0/0), (fx or 0/0))),
		}
	end

	-- Where its hand is at a.t (a: { t, tx, ty }), from its place at rest (r: armRest's): { x, y, open (0 closed .. 1
	-- spread), w (how far it's out of its pose at rest: 0 .. 1 - its hand turns from its own way to along the forearm) }.
	M.guanHand = function(self, a, r)
		local rest = {x = r.hx, y = r.hy}
		local back = {x = (r.hx or 0/0) - ((r.hx or 0/0) - (r.sx or 0/0)) * 0.35, y = (r.hy or 0/0) - ((r.hy or 0/0) - (r.sy or 0/0)) * 0.35 - 14}
		local lerp = function(_, p, q, k) return {x = (p.x or 0/0) + ((q.x or 0/0) - (p.x or 0/0)) * (k or 0/0), y = (p.y or 0/0) + ((q.y or 0/0) - (p.y or 0/0)) * (k or 0/0)} end
		local t = a.t
		if (t or 0/0) < 0.12 then
			local k = M.ease(nil, (t or 0/0) / 0.12)
			return JS.assign({}, lerp(nil, rest, back, k), {open = 0.2, w = k})
		end
		t = (t or 0/0) - 0.12
		if (t or 0/0) < 0.12 then
			local k = M.easeIn(nil, (t or 0/0) / 0.12)
			return JS.assign({}, lerp(nil, back, {x = a.tx, y = a.ty}, k), {open = 0.2 + 0.8 * (k or 0/0), w = 1})
		end
		t = (t or 0/0) - 0.12
		if (t or 0/0) < 0.14 then
			local j = (1 - (t or 0/0) / 0.14) * 2
			return {x = (a.tx or 0/0) + math.sin((t or 0/0) * 90) * j, y = (a.ty or 0/0) + math.cos((t or 0/0) * 70) * j, open = 1, w = 1}
		end
		t = (t or 0/0) - 0.14
		local k = M.ease(nil, (t or 0/0) / 0.3)
		return JS.assign({}, lerp(nil, {x = a.tx, y = a.ty}, rest, k), {open = 1 - 0.8 * (k or 0/0), w = 1 - (k or 0/0)})
	end

	-- The elbow, for a hand at (hx, hy) from the shoulder (sx, sy): two bones (the arm's own lengths, stretched if it has to
	-- reach further), bending to the side `bend` (+1 / -1) as that arm does at rest.
	M.reachElbow = function(self, n, sx, sy, hx, hy, bend)
		local A = M.GUAN_ARMS[n]
		local dx = (hx or 0/0) - (sx or 0/0)
		local dy = (hy or 0/0) - (sy or 0/0)
		local d
		do
			local _t1 = JS.hypot(dx, dy)
			d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local sc = math.max(1, d / ((JS.add(A.l1, A.l2) or 0/0) * 0.94))
		local l1 = (A.l1 or 0/0) * sc
		local l2 = (A.l2 or 0/0) * sc
		local along = (d * d + l1 * l1 - l2 * l2) / (2 * d)
		local off = math.sqrt(math.max(0, l1 * l1 - along * along))
		local ux = dx / d
		local uy = dy / d
		return {ex = ((sx or 0/0) + ux * along or 0/0) - uy * off * (bend or 0/0), ey = ((sy or 0/0) + uy * along or 0/0) + ux * off * (bend or 0/0)}
	end

	-- ---------- drawing the arms ----------
	M.seg = function(self, ctx, x0, y0, x1, y1, w0, w1, col)
		ctx.fillStyle = col
		local n = math.ceil(JS.hypot((x1 or 0/0) - (x0 or 0/0), (y1 or 0/0) - (y0 or 0/0)))
		for i = 0, n do
			local k = i / math.max(1, n)
			local w = math.max(1, math.floor(((w0 or 0/0) + ((w1 or 0/0) - (w0 or 0/0)) * k or 0/0) + 0.5))
			ctx:fillRect(math.floor(((x0 or 0/0) + ((x1 or 0/0) - (x0 or 0/0)) * k or 0/0) - w / 2 + 0.5), math.floor(((y0 or 0/0) + ((y1 or 0/0) - (y0 or 0/0)) * k or 0/0) - w / 2 + 0.5), w, w)
		end
	end

	M.disc = function(self, ctx, x, y, r, col)
		local c = G.hostKeep(nil, "disc" .. JS.str(r) .. JS.str(col), 12, 12, function(_, g) return M.discPaint(nil, g, 6, 6, r, col) end)
		ctx:drawImage(c, math.floor((x or 0/0) + 0.5) - 6, math.floor((y or 0/0) + 0.5) - 6)
	end

	M.discPaint = function(self, ctx, x, y, r, col)
		ctx.fillStyle = col
		for j = -(r or 0/0), (r or 0/0) do
			local w = math.floor(math.sqrt(math.max(0, (r or 0/0) * (r or 0/0) - j * j + (r or 0/0) * 0.6)) + 0.5)
			ctx:fillRect(math.floor((x or 0/0) - w + 0.5), math.floor(((y or 0/0) + j or 0/0) + 0.5), w * 2 + 1, 1)
		end
	end

	-- A bone of the arm: gold, lined dark, ridged across like plates of it, lit along one edge
	M.bone = function(self, ctx, x0, y0, x1, y1, w0, w1)
	-- Each a picture, made for one of sixteen ways it can lie (so that the light's on the right side of it) and how long
	-- it is, and turned the rest of the way: by the graphics card, where it's going straight to the screen.
	if not M.bonePic then return M.bonePaint(nil, ctx, x0, y0, x1, y1, w0, w1) end
	local floor, CV = math.floor, JS.CV
	local dx, dy = x1 - x0, y1 - y0
	local ang, len = math.atan2(dy, dx), floor(math.sqrt(dx * dx + dy * dy) / 2 + 0.5)
	local screen = ctx.canvas._route
	if screen then len = math.floor(len / 2 + 0.5) * 2 end
	local ways = if screen then 16 else 120
	local way = floor(ang / 6.2831853 * ways + 0.5) % ways
	local t, S = M.bonePic(nil, ways, way, len, w0, w1)
	if not screen then ctx:drawImage(t.c, floor((x0 + x1) / 2 + 0.5) - S + t.x, floor((y0 + y1) / 2 + 0.5) - S + t.y) return end
	t.c._fine = true
	ctx:save()
	ctx:translate((x0 + x1) / 2, (y0 + y1) / 2)
	ctx:rotate(ang - way / ways * 6.2831853)
	ctx.imageSmoothingEnabled = false
	ctx:drawImage(t.c, t.x - S, t.y - S)
	ctx:restore()
end

	M.bonePaint = function(self, ctx, x0, y0, x1, y1, w0, w1)
		M.seg(nil, ctx, x0, y0, x1, y1, (w0 or 0/0) + 2, (w1 or 0/0) + 2, M.G[6])
		M.seg(nil, ctx, x0, y0, x1, y1, w0, w1, M.G[3])
		local dx = (x1 or 0/0) - (x0 or 0/0)
		local dy = (y1 or 0/0) - (y0 or 0/0)
		local d
		do
			local _t1 = JS.hypot(dx, dy)
			d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local nx = dy / d
		local ny = -dx / d
		local s = (if ny > 0 then -1 else 1)
		M.seg(nil, ctx, (x0 or 0/0) + nx * s * (w0 or 0/0) * 0.3, (y0 or 0/0) + ny * s * (w0 or 0/0) * 0.3, (x1 or 0/0) + nx * s * (w1 or 0/0) * 0.3, (y1 or 0/0) + ny * s * (w1 or 0/0) * 0.3, math.max(1, (w0 or 0/0) * 0.3), math.max(1, (w1 or 0/0) * 0.3), M.G[1])
		M.seg(nil, ctx, (x0 or 0/0) - nx * s * (w0 or 0/0) * 0.38, (y0 or 0/0) - ny * s * (w0 or 0/0) * 0.38, (x1 or 0/0) - nx * s * (w1 or 0/0) * 0.38, (y1 or 0/0) - ny * s * (w1 or 0/0) * 0.38, 1, 1, M.G[4])
		ctx.fillStyle = M.G[5]
		for k = 7, d - 4 - 1e-9, 7 do
			local cx = (x0 or 0/0) + dx * k / d
			local cy = (y0 or 0/0) + dy * k / d
			local w = ((w0 or 0/0) + ((w1 or 0/0) - (w0 or 0/0)) * (k / d) or 0/0) / 2 - 0.5
			M_arena_pixfx.pixLine(nil, ctx, (cx or 0/0) - nx * w, (cy or 0/0) - ny * w, (cx or 0/0) + nx * w, (cy or 0/0) + ny * w)
		end
	end

	-- A hand at the wrist (hx, hy), pointing the way ha: a palm, four fingers of two joints each, a thumb (on the side
	-- `side` puts it). spread: how far the fingers fan; curl: how far they're curled in (0: straight).
	M.hand = function(self, ctx, hx, hy, ha, spread, curl, side)
		local a = math.floor((ha or 0/0) * 8 + 0.5)
		local s = math.floor((M.clamp(nil, spread) or 0/0) * 3 + 0.5)
		local u = math.floor((M.clamp(nil, curl) or 0/0) * 3 + 0.5)
		local c = G.hostKeep(nil, "hand" .. JS.str(a) .. "," .. JS.str(s) .. "," .. JS.str(u) .. "," .. JS.str(side), 64, 64, function(_, g) return M.handPaint(nil, g, 32, 32, a / 8, s / 3, u / 3, side) end)
		ctx:drawImage(c, math.floor((hx or 0/0) + 0.5) - 32, math.floor((hy or 0/0) + 0.5) - 32)
	end

	M.handPaint = function(self, ctx, hx, hy, ha, spread, curl, side)
		local ux = math.cos((ha or 0/0))
		local uy = math.sin((ha or 0/0))
		local vx = -uy * (side or 0/0)
		local vy = ux * (side or 0/0)
		local at = function(_, u, v)
				return JS.arr({[0] = ((hx or 0/0) + ux * (u or 0/0) or 0/0) + vx * (v or 0/0), (((hy or 0/0) + uy * (u or 0/0) or 0/0) + vy * (v or 0/0)), length = 2})
			end
		local b0x, b0y
		do
			local _t1 = at(nil, -2, -4)
			b0x = _t1[0]
			b0y = _t1[1]
		end
		local b1x, b1y
		do
			local _t2 = at(nil, -2, 4)
			b1x = _t2[0]
			b1y = _t2[1]
		end
		M.seg(nil, ctx, b0x, b0y, b1x, b1y, 3, 3, M.G[6])
		M.seg(nil, ctx, b0x, b0y, b1x, b1y, 1, 1, M.G[0])
		local palm = JS.arr({[0] = at(nil, 0, -4), at(nil, 10, -5), at(nil, 11, 5), (at(nil, 0, 4)), length = 4})
		local xs = palm:map(function(_, p) return p[0] end)
		local ys = palm:map(function(_, p) return p[1] end)
		ctx.fillStyle = M.G[2]
		do
			local y = math.floor(G.Math:min(JS.unpack(ys))) - 1
			while y <= math.ceil(G.Math:max(JS.unpack(ys))) + 1 do
				do
					do
						local x = math.floor(G.Math:min(JS.unpack(xs))) - 1
						while x <= math.ceil(G.Math:max(JS.unpack(xs))) + 1 do
							do
								local inside = false
								do
									local i = 0
									local j = 3
									while i < 4 do
										do
											local xi, yi
											do
												local _t3 = palm[i]
												xi = _t3[0]
												yi = _t3[1]
											end
											local xj, yj
											do
												local _t4 = palm[j]
												xj = _t4[0]
												yj = _t4[1]
											end
											if ((yi or 0/0) > y + 0.5) ~= ((yj or 0/0) > y + 0.5) and x + 0.5 < (((xj or 0/0) - (xi or 0/0)) * (y + 0.5 - (yi or 0/0)) / ((yj or 0/0) - (yi or 0/0)) + (xi or 0/0) or 0/0) then
												inside = not inside
											end
										end
										do
											local _t5 = i
											i = _t5 + 1
											j = _t5
										end
									end
								end
								if inside then
									ctx:fillRect(x, y, 1, 1)
								end
							end
							x = x + 1
						end
					end
				end
				y = y + 1
			end
		end
		do
			for i = 0, 3 do
				local p0x, p0y
				do
					local _t5 = palm[i]
					p0x = _t5[0]
					p0y = _t5[1]
				end
				local p1x, p1y
				do
					local _t6 = palm[math.fmod(i + 1, 4)]
					p1x = _t6[0]
					p1y = _t6[1]
				end
				M.seg(nil, ctx, p0x, p0y, p1x, p1y, 1, 1, M.G[5])
			end
		end
		local sp = M.clamp(nil, spread)
		local cu = M.clamp(nil, curl)
		;(JS.arr({[0] = JS.arr({[0] = -4, 6, 5, length = 3}), JS.arr({[0] = -1.3, 7, 5, length = 3}), JS.arr({[0] = 1.3, 7, 5, length = 3}), (JS.arr({[0] = 4, 5, 4, length = 3})), length = 4})):forEach(function(_, _p1)
				local v, l1, l2 = _p1[0], _p1[1], _p1[2]
				local bx, by
				do
					local _t1 = at(nil, 10.5, v)
					bx = _t1[0]
					by = _t1[1]
				end
				local a1 = (ha or 0/0) + (side or 0/0) * ((v or 0/0) / 4 * 0.34 * (sp or 0/0) + (cu or 0/0) * 1.2)
				local a2 = (a1 or 0/0) + (side or 0/0) * (cu or 0/0) * 1.4
				local jx = (bx or 0/0) + math.cos((a1 or 0/0)) * (l1 or 0/0)
				local jy = (by or 0/0) + math.sin((a1 or 0/0)) * (l1 or 0/0)
				local tx = (jx or 0/0) + math.cos((a2 or 0/0)) * (l2 or 0/0)
				local ty = (jy or 0/0) + math.sin((a2 or 0/0)) * (l2 or 0/0)
				M.seg(nil, ctx, bx, by, jx, jy, 4, 4, M.G[6])
				M.seg(nil, ctx, jx, jy, tx, ty, 4, 3, M.G[6])
				M.seg(nil, ctx, bx, by, jx, jy, 2, 2, M.G[2])
				M.seg(nil, ctx, jx, jy, tx, ty, 2, 2, M.G[2])
				ctx.fillStyle = M.G[4]
				ctx:fillRect(math.floor((jx or 0/0) + 0.5), math.floor((jy or 0/0) + 0.5), 1, 1)
				ctx.fillStyle = M.G[0]
				ctx:fillRect(math.floor((tx or 0/0) + 0.5), math.floor((ty or 0/0) + 0.5), 1, 1)
			end)
		local qx, qy
		do
			local _t5 = at(nil, 3, -5)
			qx = _t5[0]
			qy = _t5[1]
		end
		local ta = (ha or 0/0) - (side or 0/0) * (0.9 + 0.4 * (sp or 0/0) - (cu or 0/0) * 0.9)
		local kx = (qx or 0/0) + math.cos(ta) * 6
		local ky = (qy or 0/0) + math.sin(ta) * 6
		local ta2 = ta + (side or 0/0) * ((cu or 0/0) * 1 + 0.2)
		local t2x = (kx or 0/0) + math.cos(ta2) * 4
		local t2y = (ky or 0/0) + math.sin(ta2) * 4
		M.seg(nil, ctx, qx, qy, kx, ky, 5, 4, M.G[6])
		M.seg(nil, ctx, kx, ky, t2x, t2y, 4, 3, M.G[6])
		M.seg(nil, ctx, qx, qy, kx, ky, 3, 2, M.G[2])
		M.seg(nil, ctx, kx, ky, t2x, t2y, 2, 2, M.G[2])
	end

	-- A hand in prayer, its wrist at (hx, hy), standing straight up, its palm pressed to the other's along the middle (the
	-- side of it toward the middle: side -1 the left hand, 1 the right): the heel of the palm, the palm, four fingers held
	-- together - the lines between them, the joints across them - tapering up to the tips, the thumb laid up the front of
	-- it by the seam, a bracelet at the wrist. Together, the two make the joined hands.
	M.prayHand = function(self, ctx, hx, hy, side)
	local c = JS.CV.keep(if side < 0 then "prayL" else "prayR", 32, 40, function(g) M.prayPaint(nil, g, 16 + side * 4, 34, side) end)
	ctx:drawImage(c, math.floor(hx - side * 4 + 0.5) - 16, math.floor(hy + 0.5) - 34)
end

	M.prayPaint = function(self, ctx, hx, hy, side)
		local cx = math.floor((hx or 0/0) - (side or 0/0) * 4 + 0.5)
		local y0 = math.floor((hy or 0/0) + 0.5)
		local at = function(_, col, dx, dy)
				ctx.fillStyle = col
				ctx:fillRect(cx + (side or 0/0) * (dx or 0/0), y0 - (dy or 0/0), 1, 1)
			end
		-- how wide it is, row by row up from the wrist
		local W = JS.arr({[0] = 5, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 5, 5, 5, 5, 5, 4, 4, 3, 2, 1, length = 21})
		W:forEach(function(_, w, dy)
				for dx = 0, (w or 0/0) do
					at(nil, (if dx == 0 then M.G[5] else (if dx == w then M.G[4] else (if (side or 0/0) < 0 then M.G[2] else M.G[3]))), dx, dy)
				end
				at(nil, M.G[6], (w or 0/0) + 1, dy)
			end)
		at(nil, M.G[6], 0, W.length)
		at(nil, M.G[6], 1, W.length)
		-- the light down its outer side, the fingers' lines, the joints across them
		for dy = 2, 17 do
			at(nil, M.G[1], (W[dy] or 0/0) - 1, dy)
		end
		for dy = 11, 18 do
			if (W[dy] or 0/0) > 3 then
				at(nil, M.G[5], 2, dy)
			end
			if (W[dy] or 0/0) > 4 then
				at(nil, M.G[5], 4, dy)
			end
		end
		for dx = 1, 5 do
			at(nil, M.G[1], dx, 10)
			at(nil, M.G[4], dx, 15)
		end
		-- the thumb, up the front by the seam
		for dy = 2, 9 do
			at(nil, M.G[1], 1, dy)
			at(nil, (if dy == 9 then M.G[1] else M.G[2]), 2, dy)
		end
		at(nil, M.G[5], 3, 4)
		at(nil, M.G[5], 3, 6)
		at(nil, M.G[5], 3, 8)
		at(nil, M.G[0], 1, 9)
		-- the bracelet at the wrist
		for dx = 0, 6 do
			at(nil, M.G[6], dx, -1)
			at(nil, (if JS.truthy(math.fmod(dx, 2)) then M.G[0] else M.G[2]), dx, -2)
		end
	end

	-- Arm n as it is now (strike: its strike, if it's out on one), its foot at (x, y): the shoulder, the elbow, the wrist,
	-- the hand's way and its fingers. Out, the elbow's found by reaching; the hand turns from its own way at rest to along
	-- the forearm, its fingers from how they rest to spread as it lands.
	M.armNow = function(self, n, x, y, t, spread, strike)
		local A = M.GUAN_ARMS[n]
		local r = M.armRest(nil, n, x, y, t, spread)
		local rs = (if A.pray and A.pray ~= 0 and A.pray ~= "" then JS.arr({[0] = 0, 0, length = 2}) else JS.arr({[0] = 0.55 + 0.1 * math.sin(((t or 0/0) * 2 + (n or 0/0) or 0/0)), 0.25, length = 2}))
		if not (strike and strike ~= 0 and strike ~= "") then
			return JS.assign({}, r, {spread = rs[0], curl = rs[1], w = 0})
		end
		local h = M.guanHand(nil, strike, r)
		local e = M.reachElbow(nil, n, r.sx, r.sy, h.x, h.y, M.bendOf(nil, r))
		local along = math.atan2((h.y or 0/0) - (e.ey or 0/0), (h.x or 0/0) - (e.ex or 0/0))
		return {
			sx = r.sx,
			sy = r.sy,
			ex = e.ex,
			ey = e.ey,
			hx = h.x,
			hy = h.y,
			ha = M.turn(nil, r.ha, along, h.w),
			spread = (rs[0] or 0/0) + ((h.open or 0/0) - (rs[0] or 0/0)) * (h.w or 0/0),
			curl = (rs[1] or 0/0) + ((1 - (h.open or 0/0)) * 0.9 - (rs[1] or 0/0)) * (h.w or 0/0),
			open = h.open,
			w = h.w,
		}
	end

	M.drawArm = function(self, ctx, p, side, pray)
	local floor, G, CV = math.floor, M.G, JS.CV
	M.bone(nil, ctx, p.sx, p.sy, p.ex, p.ey, 7, 6)
	M.bone(nil, ctx, p.ex, p.ey, p.hx, p.hy, 6, 5)
	ctx:drawImage(CV.keep("guanShoulder", 12, 12, function(g) M.discPaint(nil, g, 6, 6, 4, G[6]); M.discPaint(nil, g, 6, 6, 3, G[3]); M.discPaint(nil, g, 5, 5, 1, G[1]) end), floor(p.sx + 0.5) - 6, floor(p.sy + 0.5) - 6)
	ctx:drawImage(CV.keep("guanElbow", 12, 12, function(g) M.discPaint(nil, g, 6, 6, 4, G[6]); M.discPaint(nil, g, 6, 6, 3, G[4]); M.discPaint(nil, g, 6, 6, 1, G[2]) end), floor(p.ex + 0.5) - 6, floor(p.ey + 0.5) - 6)
	if pray and p.w < 0.2 then M.prayHand(nil, ctx, p.hx, p.hy, side) else M.hand(nil, ctx, p.hx, p.hy, p.ha, p.spread, p.curl, side) end
end

	-- Its arms (the avatar's foot at x, y), behind the body (front false) or the praying pair in front of it (front true) -
	-- those out striking (strikes: arm number -> its strike) drawn where they've got to, on the same side of the body as
	-- ever. spread: how far unfolded.
	M.drawGuanArms = function(self, ctx, x, y, t, spread, strikes, front, fade)
	-- An arm at rest only sways: a picture for each of nine places along that, kept. And all of those at rest are one
	-- picture, put together again 15 times a second (or when one strikes out or comes back). Those out striking are drawn
	-- as they are, over them.
	fade = fade or 1
	if spread <= 0 or fade <= 0 then return end
	local CV, arms, floor = JS.CV, M.GUAN_ARMS, math.floor
	local out, state = {}, if front then "f" else "b"
	for n = arms.length - 1, 0, -1 do
		if not not arms[n].front == front and JS.truthy(strikes:has(n)) then out[#out + 1] = n; state ..= "," .. n end
	end
	local X, Y = floor(x + 0.5), floor(y + 0.5)
	local cx, cy = 160, 260
	-- (which of the pictures is this one's: they're told apart by where they were last time)
	local all = M._armsOf
	if not all then all = {}; M._armsOf = all end
	local now, slot, best = CV.frame(), nil, 40
	for i, s in all do
		if s.now ~= now and s.front == front then
			local d = if now - s.now > 90 then 39 else math.abs(s.x - X) + math.abs(s.y - Y)
			if d < best then slot, best = s, d end
		end
	end
	if not slot then slot = { front = front, id = #all + 1 }; all[#all + 1] = slot end
	slot.now, slot.x, slot.y = now, X, Y
	local c = CV.hold("guan" .. slot.id, 320, 300, state .. ";" .. floor(t * (if spread < 1 then 30 else 15)), function(g)
		for n = arms.length - 1, 0, -1 do
			local A = arms[n]
			if not not A.front == front and not table.find(out, n) then
				if spread < 1 then M.drawArm(nil, g, M.armNow(nil, n, cx, cy, t, spread, nil), A.s, A.pray)
				else
					local q = if A.pray then 0 else floor(math.sin(t * 1.3 + A.i * 0.9 + A.s) * 4 + 0.5)
					local a = M.restArm(nil, n, q)
					g:drawImage(a.c, floor(cx + A.sx + 0.5) - 100 + a.x, floor(cy + A.sy + 0.5) - 100 + a.y)
				end
			end
		end
	end)
	local was = ctx.globalAlpha
	ctx.globalAlpha = 0.95 * fade
	ctx:drawImage(c, X - cx, Y - cy)
	for _, n in out do M.drawArm(nil, ctx, M.armNow(nil, n, x, y, t, spread, strikes:get(n)), arms[n].s, arms[n].pray) end
	ctx.globalAlpha = was
end

	-- The light of an arm out striking (after the lighting): round its hand, running down it, flashing off the hand as it
	-- lands.
	M.drawGuanStrikeGlow = function(self, ctx, x, y, a, t)
		local p = M.armNow(nil, a.slot, x, y, t, 1, a)
		M_arena_pixfx.glowAt(nil, ctx, p.hx, p.hy, 26 + 22 * (p.open or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 220, 120, 0.45)", length = 2}), (JS.arr({[0] = 1, "rgba(255, 170, 50, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 0.35
				ctx.fillStyle = M.G[1]
				for i = 0, 5 do
					local k = math.fmod((t or 0/0) * 3 + i / 6, 1)
					local up = k < 0.5
					local kk = (if up then k * 2 else (k - 0.5) * 2)
					local px = (if up then (p.sx or 0/0) + ((p.ex or 0/0) - (p.sx or 0/0)) * kk else (p.ex or 0/0) + ((p.hx or 0/0) - (p.ex or 0/0)) * kk)
					local py = (if up then (p.sy or 0/0) + ((p.ey or 0/0) - (p.sy or 0/0)) * kk else (p.ey or 0/0) + ((p.hy or 0/0) - (p.ey or 0/0)) * kk)
					ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor((py or 0/0) - 1 + 0.5), 2, 2)
				end
				if (p.open or 0/0) > 0.9 then
					ctx.globalAlpha = 0.6
					ctx.fillStyle = M.G[0]
					for i = 0, 7 do
						local b = i / 8 * 3.141592653589793 * 2 + (M.hash(nil, i, 1, a.seed) or 0/0)
						M_arena_pixfx.pixLine(nil, ctx, (p.hx or 0/0) + math.cos((b or 0/0)) * 12, (p.hy or 0/0) + math.sin((b or 0/0)) * 12, (p.hx or 0/0) + math.cos((b or 0/0)) * (18 + (M.hash(nil, i, 2, a.seed) or 0/0) * 8), (p.hy or 0/0) + math.sin((b or 0/0)) * (18 + (M.hash(nil, i, 2, a.seed) or 0/0) * 8))
					end
				end
			end)
	end

	M.body = function(self)
		if M.BODY and M.BODY ~= 0 and M.BODY ~= "" then
			return M.BODY
		end
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, 120, 214)
			c = _t1[0]
			g = _t1[1]
		end
		local cx = 60
		local Y = 214
		local px = function(_, col, x, y, w, h)
				if w == nil then
					w = 1
				end
				if h == nil then
					h = 1
				end
				g.fillStyle = col
				g:fillRect(math.floor((cx + (x or 0/0) or 0/0) + 0.5), math.floor((Y + (y or 0/0) or 0/0) + 0.5), w, h)
			end
		local sg = function(_, x0, y0, x1, y1, w0, w1, col)
				local n = math.ceil(JS.hypot((x1 or 0/0) - (x0 or 0/0), (y1 or 0/0) - (y0 or 0/0)))
				for i = 0, n do
					local k = i / math.max(1, n)
					local w = math.max(1, math.floor(((w0 or 0/0) + ((w1 or 0/0) - (w0 or 0/0)) * k or 0/0) + 0.5))
					px(nil, col, ((x0 or 0/0) + ((x1 or 0/0) - (x0 or 0/0)) * k or 0/0) - w / 2, ((y0 or 0/0) + ((y1 or 0/0) - (y0 or 0/0)) * k or 0/0) - w / 2, w, w)
				end
			end
		local dsc = function(_, x, y, r, col)
				for j = -(r or 0/0), (r or 0/0) do
					for i = -(r or 0/0), (r or 0/0) do
						if i * i + j * j <= (r or 0/0) * (r or 0/0) + (r or 0/0) * 0.6 then
							px(nil, col, (x or 0/0) + i, (y or 0/0) + j)
						end
					end
				end
			end
		local oval = function(_, x, y, rx, ry, col)
				for j = -(ry or 0/0), (ry or 0/0) do
					local w = math.floor((rx or 0/0) * math.sqrt(math.max(0, 1 - (j / (ry or 0/0)) ^ 2)) + 0.5)
					px(nil, col, (x or 0/0) - w, (y or 0/0) + j, w * 2 + 1, 1)
				end
			end
		local poly = function(_, pts, col)
				local xs = pts:map(function(_, p) return p[0] end)
				local ys = pts:map(function(_, p) return p[1] end)
				do
					local y = math.floor(G.Math:min(JS.unpack(ys)))
					while y <= math.ceil(G.Math:max(JS.unpack(ys))) do
						do
							do
								local x = math.floor(G.Math:min(JS.unpack(xs)))
								while x <= math.ceil(G.Math:max(JS.unpack(xs))) do
									do
										local inside = false
										do
											local i = 0
											local j = (JS.len(pts) or 0/0) - 1
											while i < (JS.len(pts) or 0/0) do
												do
													local xi, yi
													do
														local _t1 = JS.iterable(pts[i])
														xi = _t1[0]
														yi = _t1[1]
													end
													local xj, yj
													do
														local _t2 = JS.iterable(pts[j])
														xj = _t2[0]
														yj = _t2[1]
													end
													if ((yi or 0/0) > y + 0.5) ~= ((yj or 0/0) > y + 0.5) and x + 0.5 < (((xj or 0/0) - (xi or 0/0)) * (y + 0.5 - (yi or 0/0)) / ((yj or 0/0) - (yi or 0/0)) + (xi or 0/0) or 0/0) then
														inside = not inside
													end
												end
												do
													local _t3 = i
													i = _t3 + 1
													j = _t3
												end
											end
										end
										if inside then
											px(nil, col, x, y)
										end
									end
									x = x + 1
								end
							end
						end
						y = y + 1
					end
				end
			end
		-- ---- the throne: a plinth, a row of lotus petals round it, a slab on top ----
		poly(nil, JS.arr({[0] = JS.arr({[0] = -40, -11, length = 2}), JS.arr({[0] = 40, -11, length = 2}), JS.arr({[0] = 42, 0, length = 2}), (JS.arr({[0] = -42, 0, length = 2})), length = 4}), M.G[4])
		sg(nil, -41, -10, 41, -10, 1, 1, M.G[2])
		sg(nil, -42, -4, 42, -4, 1, 1, M.G[5])
		poly(nil, JS.arr({[0] = JS.arr({[0] = -36, -27, length = 2}), JS.arr({[0] = 36, -27, length = 2}), JS.arr({[0] = 38, -11, length = 2}), (JS.arr({[0] = -38, -11, length = 2})), length = 4}), M.G[5])
		for i = 0, 5 do
			local x0 = (-36) + i * 12.4
			local mid = x0 + 6
			-- a petal: a rounded arch, a ridge down it, its edge lit
			poly(nil, JS.arr({[0] = JS.arr({[0] = x0 + 0.5, -11, length = 2}), JS.arr({[0] = x0 + 0.5, -18, length = 2}), JS.arr({[0] = x0 + 2, -23, length = 2}), JS.arr({[0] = mid, -26, length = 2}), JS.arr({[0] = x0 + 10, -23, length = 2}), JS.arr({[0] = x0 + 11.5, -18, length = 2}), (JS.arr({[0] = x0 + 11.5, -11, length = 2})), length = 7}), M.G[3])
			poly(nil, JS.arr({[0] = JS.arr({[0] = x0 + 2.5, -12, length = 2}), JS.arr({[0] = x0 + 2.5, -18, length = 2}), JS.arr({[0] = x0 + 4, -21, length = 2}), JS.arr({[0] = mid, -23, length = 2}), JS.arr({[0] = x0 + 8, -21, length = 2}), JS.arr({[0] = x0 + 9.5, -18, length = 2}), (JS.arr({[0] = x0 + 9.5, -12, length = 2})), length = 7}), M.G[4])
			sg(nil, mid, -22, mid, -13, 1, 1, M.G[3])
			sg(nil, x0 + 2, -22, mid, -25, 1, 1, M.G[1])
		end
		poly(nil, JS.arr({[0] = JS.arr({[0] = -37, -33, length = 2}), JS.arr({[0] = 37, -33, length = 2}), JS.arr({[0] = 36, -27, length = 2}), (JS.arr({[0] = -36, -27, length = 2})), length = 4}), M.G[3])
		sg(nil, -37, -33, 37, -33, 1, 1, M.G[1])
		sg(nil, -36, -28, 36, -28, 1, 1, M.G[5])
		-- ribbons of light off its shoulders, flowing down and out round it to the throne
		for _, s in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
			local lx = (s or 0/0) * 14
			local ly = -150
			for k = 1, 24 do
				local nx = (s or 0/0) * (14 + math.sin(k * 0.26) * 9 + k * 0.9)
				local ny = (-150) + k * 4.9
				sg(nil, lx, ly, nx, ny, 3, 3, M.G[3])
				sg(nil, lx - (s or 0/0), ly, nx - (s or 0/0), ny, 1, 1, M.G[1])
				lx = nx
				ly = ny
			end
		end
		-- the robe: down from the waist, widening, draped over the slab in heavy folds
		poly(nil, JS.arr({[0] = JS.arr({[0] = -13, -112, length = 2}), JS.arr({[0] = 13, -112, length = 2}), JS.arr({[0] = 22, -84, length = 2}), JS.arr({[0] = 28, -56, length = 2}), JS.arr({[0] = 31, -38, length = 2}), JS.arr({[0] = 27, -30, length = 2}), JS.arr({[0] = 18, -33, length = 2}), JS.arr({[0] = 9, -29, length = 2}), JS.arr({[0] = 0, -32, length = 2}), JS.arr({[0] = -9, -29, length = 2}), JS.arr({[0] = -18, -33, length = 2}), JS.arr({[0] = -27, -30, length = 2}), JS.arr({[0] = -31, -38, length = 2}), JS.arr({[0] = -28, -56, length = 2}), (JS.arr({[0] = -22, -84, length = 2})), length = 15}), M.G[3])
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -9, -14, M.G[4], length = 3}), JS.arr({[0] = -4, -6, M.G[4], length = 3}), JS.arr({[0] = 4, 4, M.G[4], length = 3}), JS.arr({[0] = 9, 13, M.G[4], length = 3}), JS.arr({[0] = -12, -22, M.G[2], length = 3}), (JS.arr({[0] = 12, 22, M.G[2], length = 3})), length = 6}), -1 do
			local x0, x1, col = _v[0], _v[1], _v[2]
			local lx = x0
			local ly = -110
			for k = 1, 10 do
				local yy = (-110) + k * 7.8
				local xx = ((x0 or 0/0) + ((x1 or 0/0) - (x0 or 0/0)) * (k / 10) or 0/0) + math.sin(k * 0.7) * 1.5
				sg(nil, lx, ly, xx, yy, 1, 1, col)
				lx = xx
				ly = yy
			end
		end
		-- (the hem's folds hanging over the slab's edge)
		for _, x in JS.nextItem, JS.arr({[0] = -24, -13, -4, 5, 14, 23, length = 6}), -1 do
			sg(nil, x, -36, (x or 0/0) + 1, -29, 3, 2, M.G[3])
			sg(nil, (x or 0/0) - 1, -36, x, -30, 1, 1, M.G[1])
		end
		sg(nil, 0, -112, 0, -40, 4, 3, M.G[4])
		sg(nil, -1, -112, -1, -42, 1, 1, M.G[1])
		-- the body: shoulders to waist, the ribs of it across the chest
		poly(nil, JS.arr({[0] = JS.arr({[0] = -17, -160, length = 2}), JS.arr({[0] = 17, -160, length = 2}), JS.arr({[0] = 13, -110, length = 2}), (JS.arr({[0] = -13, -110, length = 2})), length = 4}), M.G[2])
		sg(nil, -17, -160, -13, -110, 2, 2, M.G[3])
		sg(nil, 17, -160, 13, -110, 2, 2, M.G[3])
		for i = 0, 5 do
			local yy = (-152) + i * 6.5
			local w = 14 - i * 0.6
			for x = -w, w do
				px(nil, M.G[4], x, yy + math.floor(x * x / 60 + 0.5))
			end
			for x = -w + 1, w - 1e-9 do
				px(nil, M.G[1], x, yy - 1 + math.floor(x * x / 60 + 0.5))
			end
		end
		sg(nil, 0, -158, 0, -114, 2, 2, M.G[4])
		dsc(nil, 0, -115, 2, M.G[1])
		-- the neck, ringed; the head: long ears, the face, closed eyes, the mark on the brow, a small smile
		for i = 0, 2 do
			px(nil, M.G[2], -4, (-170) + i * 3, 9, 2)
			px(nil, M.G[4], -4, (-168) + i * 3, 9, 1)
		end
		for _, s in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
			sg(nil, (s or 0/0) * 10, -186, (s or 0/0) * 11, -173, 3, 2, M.G[3])
			px(nil, M.G[1], (s or 0/0) * 10, -175, 1, 2)
		end
		oval(nil, 0, -182, 10, 12, M.G[3])
		oval(nil, 0, -181, 9, 11, M.G[2])
		oval(nil, -3, -184, 3, 4, M.G[1])
		for _, s in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
			px(nil, M.G[5], (s or 0/0) * 4 - 2, -181, 4, 1)
			px(nil, M.G[5], (s or 0/0) * 4 - (if (s or 0/0) > 0 then 2 else 1), -180, 3, 1)
			px(nil, M.G[4], (s or 0/0) * 4 - 2, -185, 4, 1)
		end
		sg(nil, 0, -182, 0, -176, 1, 1, M.G[4])
		px(nil, M.G[5], -2, -173, 5, 1)
		px(nil, M.G[5], -3, -174, 1, 1)
		px(nil, M.G[5], 3, -174, 1, 1)
		px(nil, M.G[0], 0, -188, 1, 1)
		px(nil, M.G[3], -1, -188, 1, 1)
		px(nil, M.G[3], 1, -188, 1, 1)
		-- the crown: tall, hooding the head, a band of jewels, a jewel at its peak, lappets down either side
		poly(nil, JS.arr({[0] = JS.arr({[0] = -13, -186, length = 2}), JS.arr({[0] = -12, -196, length = 2}), JS.arr({[0] = -7, -205, length = 2}), JS.arr({[0] = 0, -211, length = 2}), JS.arr({[0] = 7, -205, length = 2}), JS.arr({[0] = 12, -196, length = 2}), JS.arr({[0] = 13, -186, length = 2}), JS.arr({[0] = 9, -190, length = 2}), JS.arr({[0] = 0, -193, length = 2}), (JS.arr({[0] = -9, -190, length = 2})), length = 10}), M.G[3])
		for _, s in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
			sg(nil, (s or 0/0) * 12, -188, (s or 0/0) * 14, -168, 3, 2, M.G[3])
		end
		sg(nil, -11, -191, 11, -191, 2, 2, M.G[2])
		for x = -9, 9, 3 do
			px(nil, M.G[0], x, -191)
		end
		sg(nil, 0, -209, 0, -196, 2, 1, M.G[2])
		dsc(nil, 0, -200, 2, M.G[1])
		px(nil, M.G[0], 0, -201)
		-- the line round all of it, dark gold
		local d = g:getImageData(0, 0, 120, 214)
		local p = d.data
		local line = JS.arr({length = 0})
		for y = 0, 213 do
			for x = 0, 119 do
				if JS.truthy(p[(y * 120 + x) * 4 + 3]) then
					continue
				end
				if (JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, 1, length = 2}), (JS.arr({[0] = 0, -1, length = 2})), length = 4})):some(function(_, _p1)
							local dx, dy = _p1[0], _p1[1]
							local X = x + (dx or 0/0)
							local Y2 = y + (dy or 0/0)
							return (X or 0/0) >= 0 and (Y2 or 0/0) >= 0 and (X or 0/0) < 120 and (Y2 or 0/0) < 214 and p[((Y2 or 0/0) * 120 + (X or 0/0) or 0/0) * 4 + 3]
						end) then
					line:push(x, y)
				end
			end
		end
		do
			for i = 0, line.length - 1, 2 do
				local q = ((line[i + 1] or 0/0) * 120 + (line[i] or 0/0) or 0/0) * 4
				JS.set(p, q, 58)
				do
					local _t2 = q + 1
					JS.set(p, _t2, 34)
				end
				do
					local _t2 = q + 2
					JS.set(p, _t2, 8)
				end
				do
					local _t2 = q + 3
					JS.set(p, _t2, 255)
				end
			end
		end
		g:putImageData(d, 0, 0)
		M.BODY = c
		return c
	end

	-- The body (its foot at x, y). k: 0 .. 1 of it risen into being (it builds from the foot up); fade: going.
	M.drawGuanBody = function(self, ctx, x, y, k, fade)
		if fade == nil then
			fade = 1
		end
		local B = M.body(nil)
		local X = math.floor((x or 0/0) - 60 + 0.5)
		local Y = math.floor((y or 0/0) - 214 + 0.5)
		local h = math.floor(214 * (M.ease(nil, k) or 0/0) + 0.5)
		if h <= 0 or (fade or 0/0) <= 0 then
			return
		end
		ctx:save()
		ctx.globalAlpha = 0.95 * (fade or 0/0)
		ctx:drawImage(B, 0, 214 - h, 120, h, X, Y + 214 - h, 120, h)
		ctx:restore()
	end

	-- What shines (after the lighting): the light of it, the halo behind the head turning, rays off it, motes rising -
	-- and as it rises, a bright line where it's building.
	M.drawGuanGlow = function(self, ctx, x, y, k, t, seed, fade)
		if fade == nil then
			fade = 1
		end
		local B = M.body(nil)
		local e = M.ease(nil, k)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local hx = X
		local hy = Y - 186
		M_arena_pixfx.glowAt(nil, ctx, X, Y - 120, 170 * (e or 0/0) * (fade or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 220, 120, " .. JS.str(0.15 * (fade or 0/0)) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(255, 180, 60, " .. JS.str(0.06 * (fade or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 150, 40, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				local h = math.floor(214 * (e or 0/0) + 0.5)
				ctx.globalAlpha = (0.06 + 0.03 * math.sin((t or 0/0) * 3)) * (fade or 0/0)
				if h > 0 then
					ctx:drawImage(B, 0, 214 - h, 120, h, X - 60, Y - h, 120, h)
				end
				if (k or 0/0) < 1 then
					local ly = Y - h
					ctx.globalAlpha = fade
					ctx.fillStyle = M.G[0]
					ctx:fillRect(X - 34, ly, 68, 1)
					ctx.fillStyle = M.G[2]
					ctx:fillRect(X - 46, ly + 1, 92, 1)
					for i = 0, 19 do
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.G[2] else M.G[0])
						ctx:fillRect(math.floor(X - 44 + (M.hash(nil, i, math.floor((t or 0/0) * 20), seed) or 0/0) * 88 + 0.5), ly - math.floor((M.hash(nil, i, 3, seed) or 0/0) * 10 + 0.5), 1, 1)
					end
				end
				if (e or 0/0) < 0.75 then
					return
				end
				local a = (fade or 0/0) * (M.ease(nil, ((e or 0/0) - 0.75) / 0.25) or 0/0)
				-- the halo: rings round the head, turning; rays out from it
				ctx.globalAlpha = a
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 22, 0.4, M.G[2], 28, length = 4}), (JS.arr({[0] = 26, -0.25, M.G[3], 18, length = 4})), length = 2}), -1 do
					local r, sp, col, n = _v[0], _v[1], _v[2], _v[3]
					ctx.fillStyle = col
					for i = 0, (n or 0/0) - 1e-9 do
						local b = (t or 0/0) * (sp or 0/0) + i / (n or 0/0) * 3.141592653589793 * 2
						ctx:fillRect(math.floor(hx + math.cos(b) * (r or 0/0) + 0.5), math.floor(hy + math.sin(b) * (r or 0/0) + 0.5), 2, 2)
					end
				end
				ctx.fillStyle = M.G[1]
				for i = 0, 11 do
					local b = (t or 0/0) * 0.15 + i / 12 * 3.141592653589793 * 2
					local L = 40 + 12 * math.sin((t or 0/0) * 2 + i)
					ctx.globalAlpha = a * (0.3 + 0.2 * math.sin((t or 0/0) * 3 + i * 1.7))
					M_arena_pixfx.pixLine(nil, ctx, hx + math.cos(b) * 30, hy + math.sin(b) * 30, hx + math.cos(b) * L * 1.6, hy + math.sin(b) * L * 1.6)
				end
				-- motes of gold drifting up off it
				for i = 0, 25 do
					local ph = math.fmod(((t or 0/0) * 0.35 + (M.hash(nil, i, 1, seed) or 0/0) or 0/0), 1)
					local mx = X + ((M.hash(nil, i, 2, seed) or 0/0) - 0.5) * 130
					local my = Y - ph * 210
					ctx.globalAlpha = a * math.sin(3.141592653589793 * ph)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 4)) then M.G[2] else M.G[0])
					ctx:fillRect(math.floor(mx + math.sin((t or 0/0) * 2 + i) * 3 + 0.5), math.floor(my + 0.5), 1, 1)
				end
			end)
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
	M.clamp = function(_, v, a, b)
			if a == nil then
				a = 0
			end
			if b == nil then
				b = 1
			end
			return math.max((a or 0/0), math.min((b or 0/0), (v or 0/0)))
		end
	M.ease = function(_, k) return 1 - (1 - (M.clamp(nil, k) or 0/0)) ^ 3 end
	M.easeIn = function(_, k) return ((M.clamp(nil, k) or 0/0)) ^ 2.2 end
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
	M.turn = function(_, a, b, k) return (a or 0/0) + math.atan2(math.sin((b or 0/0) - (a or 0/0)), math.cos((b or 0/0) - (a or 0/0))) * (k or 0/0) end
	-- gold, light to dark
	M.G = JS.arr({[0] = "#ffffff", "#fff6d0", "#ffe08a", "#ffc23a", "#d88a1a", "#8a5410", "#3a2208", length = 7})
	-- ---------- the arms: where they are ----------
	-- Fourteen spread round it, seven a side, top to bottom: the shoulder (from its foot), the upper arm's and the forearm's
	-- way at rest (radians, on the right side - the left's mirrored), their lengths; then its own two, in prayer: down from
	-- the shoulders to the elbows, in to the middle of the chest, the hands turned up (ha) and joined. front: drawn in front
	-- of the body (the praying pair) - the others are behind it.
	M.A1 = JS.arr({[0] = -1.38, -0.95, -0.42, -0.08, 0.26, 0.6, 0.95, length = 7})
	M.A2 = JS.arr({[0] = -1.62, -1.48, -1.02, -0.12, -0.5, 0.16, 0.55, length = 7})
	M.L1 = JS.arr({[0] = 34, 32, 31, 30, 29, 27, 25, length = 7})
	M.L2 = JS.arr({[0] = 31, 29, 28, 28, 27, 25, 23, length = 7})
	M.GUAN_ARMS = JS.arr({length = 0})
	for _, s in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
		for i = 0, 6 do
			M.GUAN_ARMS:push(JS.ordered({
							s = s,
							i = i,
							sx = (s or 0/0) * (15 - i * 0.4),
							sy = (-157) + i * 6.5,
							a1 = M.A1[i],
							a2 = M.A2[i],
							l1 = M.L1[i],
							l2 = M.L2[i],
						}, {"s", "i", "sx", "sy", "a1", "a2", "l1", "l2"}))
		end
	end
	for _, s in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
		M.GUAN_ARMS:push(JS.ordered({
					s = s,
					i = 7,
					sx = (s or 0/0) * 15,
					sy = -156,
					a1 = 1.25,
					a2 = -2.47,
					l1 = 26,
					l2 = 24,
					ha = -1.5707963267948966,
					pray = true,
					front = true,
				}, {"s", "i", "sx", "sy", "a1", "a2", "l1", "l2", "ha", "pray", "front"}))
	end
	-- ---------- the striking ----------
	-- An arm's strike: drawn back (wind), thrown out to the spot (go: quickening - the slap lands at the end of it), held
	-- there a moment, drawn back in to where it was.
	M.ARM_WIND = 0.12
	M.ARM_GO = 0.12
	M.ARM_HOLD = 0.14
	M.ARM_BACK = 0.3
	M.ARM_T = 0.6799999999999999
	-- which way an arm bends (from its place at rest)
	M.bendOf = function(_, r)
			local _t1 = math.sign(((r.ex or 0/0) - (r.sx or 0/0)) * ((r.hy or 0/0) - (r.sy or 0/0)) - ((r.ey or 0/0) - (r.sy or 0/0)) * ((r.hx or 0/0) - (r.sx or 0/0))) * (-1)
			return (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
	-- ---------- the body ----------
	M.GUAN_W = 120
	M.GUAN_H = 214
	M.BODY = nil
end
return hoist, run
end
