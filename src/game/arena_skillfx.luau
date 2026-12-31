-- arena/skillfx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/skillfx.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local M_ui_font = R["ui/font.js"]
local function hoist()
	-- k: how much of it's left (hp) 0 .. 1; hit: 1 as it's struck .. 0; age: seconds up; left: seconds left.
	M.drawShieldBubble = function(self, ctx, x, y, k, hit, age, left, t)
		local open = M.ease(nil, (age or 0/0) / 0.2)
		local fade = math.min(1, (left or 0/0) / 0.2)
		local R_ = 25 * (open or 0/0)
		local pop = 1 + (1 - (M.ease(nil, (age or 0/0) / 0.3) or 0/0)) * 0.25
		if R_ < 2 then
			return
		end
		local low = (k or 0/0) < 0.35
		local flick = (if low and math.sin((t or 0/0) * 34) > 0.3 then 0.55 else 1)
		-- the light it throws, and the pool of it on the ground
		M_arena_pixfx.glowAt(nil, ctx, x, y, R_ * 2.1, JS.arr({[0] = JS.arr({[0] = 0, "rgba(50, 130, 255, 0)", length = 2}), JS.arr({[0] = 0.42, "rgba(60, 150, 255, " .. JS.str((0.2 + (hit or 0/0) * 0.3) * fade * flick) .. ")", length = 2}), JS.arr({[0] = 0.62, "rgba(90, 190, 255, " .. JS.str((0.34 + (hit or 0/0) * 0.4) * fade * flick) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(30, 90, 255, 0)", length = 2})), length = 4}))
		M.lit(nil, ctx, function(_)
				ctx:save()
				ctx:translate(x, (y or 0/0) + 14)
				ctx:scale(1, 0.2)
				local g0 = ctx:createRadialGradient(0, 0, 2, 0, 0, R_ * 1.2)
				g0:addColorStop(0, "rgba(120, 210, 255, " .. JS.str(0.5 * fade) .. ")")
				g0:addColorStop(1, "rgba(40, 110, 255, 0)")
				ctx.fillStyle = g0
				ctx:fillRect(-R_ * 1.2, -R_ * 1.2, R_ * 2.4, R_ * 2.4)
				ctx:restore()
				-- the skin of it: thin blue across the middle, thick at the edge, a white sheen over the top left
				local sk = ctx:createRadialGradient((x or 0/0) - R_ * 0.3, (y or 0/0) - R_ * 0.35, R_ * 0.1, x, y, R_)
				sk:addColorStop(0, "rgba(190, 235, 255, " .. JS.str(0.2 * fade * flick) .. ")")
				sk:addColorStop(0.55, "rgba(50, 130, 255, " .. JS.str(0.1 * fade * flick) .. ")")
				sk:addColorStop(0.92, "rgba(70, 170, 255, " .. JS.str((0.34 + (hit or 0/0) * 0.4) * fade * flick) .. ")")
				sk:addColorStop(1, "rgba(120, 210, 255, 0)")
				ctx.fillStyle = sk
				ctx:beginPath()
				ctx:arc(x, y, R_, 0, 6.283185307179586)
				ctx:fill()
			end)
		M_arena_pixfx.drawPixels(nil, ctx, x, y, 78, M.BLUE, function(_, g)
				g:scale(pop, pop)
				-- the plates: hexagons over the sphere, curving in toward its edge, a wave of light passing through them
				local size = 5.2
				local wave = math.fmod((t or 0/0) * 1.1, 1.4)
				for q = -6, 6 do
					for r = -6, 6 do
						local px = q * size * 1.5
						local py = (r + q / 2) * size * 1.73
						local d = JS.hypot(px, py)
						local n = d / R_
						if n > 0.97 then
							continue
						end
						if (M.hash(nil, q, r, 5) or 0/0) > 0.3 + (k or 0/0) * 0.7 then
							continue
						end
						local lift = 1 - n * n
						local bend = 1 / math.sqrt(math.max(0.2, lift)) * 0.62
						local sx = px * math.min(1.12, bend)
						local sy = py * math.min(1.12, bend)
						local crest = math.max(0, 1 - math.abs(n - wave) * 5) + (hit or 0/0)
						g.globalAlpha = fade * flick * math.min(1, 0.3 + n * 0.35 + (crest or 0/0) * 0.75)
						g.strokeStyle = (if (crest or 0/0) > 0.35 then M.S.white else (if n > 0.6 then M.S.ice else M.S.sky))
						g.lineWidth = (if (crest or 0/0) > 0.35 then 0.9 else 0.55)
						g:beginPath()
						M.hexAt(nil, sx, sy, size * (0.74 + lift * 0.14)):forEach(function(_, _p1, i)
										local a, b = _p1[0], _p1[1]
										return (if i and i ~= 0 and i == i then g:lineTo(a, b) else g:moveTo(a, b))
									end)
						g:closePath()
						g:stroke()
					end
				end
				-- the rim: a thick band, a bright line in it, and a white crescent of sheen
				g.globalAlpha = fade * flick
				g.strokeStyle = M.S.blue
				g.lineWidth = 3
				g:beginPath()
				g:arc(0, 0, R_ - 0.5, 0, 6.283185307179586)
				g:stroke()
				g.strokeStyle = (if low and math.sin((t or 0/0) * 34) > 0 then M.S.white else M.S.ice)
				g.lineWidth = 1.1
				g:beginPath()
				g:arc(0, 0, R_ - 0.5, 0, 6.283185307179586)
				g:stroke()
				g.strokeStyle = M.S.white
				g.lineWidth = 1.6
				g:beginPath()
				g:arc(0, 0, R_ - 3.4, -2.6, -1.5)
				g:stroke()
				-- three runners going round the rim, each with a tail
				for i = 0, 2 do
					local a = (t or 0/0) * 3 + i * 3.141592653589793 * 2 / 3
					g.strokeStyle = M.S.white
					g.lineWidth = 1.6
					g:beginPath()
					g:arc(0, 0, R_ + 2, a, a + 0.65)
					g:stroke()
					g.fillStyle = M.S.white
					g:fillRect(math.cos(a + 0.65) * (R_ + 2) - 1.2, math.sin(a + 0.65) * (R_ + 2) - 1.2, 2.4, 2.4)
				end
				-- cracks, as it wears down: forked, white, from the rim in
				if (k or 0/0) < 0.75 then
					g.strokeStyle = M.S.white
					g.lineWidth = 0.9
					local n = math.ceil((0.75 - (k or 0/0)) * 11)
					for i = 0, n - 1e-9 do
						local a = (M.hash(nil, i, 8, 1) or 0/0) * 6.28
						local cx = math.cos(a) * R_
						local cy = math.sin(a) * R_
						g:beginPath()
						g:moveTo(cx, cy)
						for j = 0, 3 do
							local b = a + 3.141592653589793 + ((M.hash(nil, i, j, 2) or 0/0) - 0.5) * 1.4
							cx = cx + math.cos(b) * 4.5
							cy = cy + math.sin(b) * 4.5
							g:lineTo(cx, cy)
						end
						g:stroke()
					end
				end
				if (hit or 0/0) > 0 then
					g.globalAlpha = hit
					g.strokeStyle = M.S.white
					g.lineWidth = 3 * (hit or 0/0) + 1
					g:beginPath()
					g:arc(0, 0, R_ + (1 - (hit or 0/0)) * 6, 0, 6.283185307179586)
					g:stroke()
				end
			end)
		-- sparks of it, rising off the top
		M.lit(nil, ctx, function(_)
				for i = 0, 7 do
					local ph = math.fmod((t or 0/0) * 0.9 + i / 8, 1)
					local a = (-1.57) + ((M.hash(nil, i, 3, 1) or 0/0) - 0.5) * 2.6
					ctx.globalAlpha = math.sin(ph * 3.141592653589793) * fade
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ffffff" else "#7ad8ff")
					ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * R_ or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin(a) * R_ or 0/0) - ph * 12 + 0.5), 1, 2)
				end
			end)
	end

	-- Just after it goes, nothing can touch you for a moment: a shell of bright pixels round you, blinking.
	M.drawGuard = function(self, ctx, x, y, left, t)
		if (left or 0/0) < 0.15 and math.sin((t or 0/0) * 60) < 0 then
			return
		end
		M.lit(nil, ctx, function(_)
				for i = 0, 1 do
					ctx.fillStyle = (if i and i ~= 0 and i == i then "rgba(255, 255, 255, 0.95)" else "rgba(120, 215, 255, 0.85)")
					local a = (t or 0/0) * (if i and i ~= 0 and i == i then -5 else 7)
					for j = 0, 5 do
						M_arena_pixfx.pixArc(nil, ctx, x, (y or 0/0) - 14, 15 + i * 2, 18 + i * 2, 0, a + j * 3.141592653589793 / 3, a + j * 3.141592653589793 / 3 + 0.55)
					end
				end
			end)
	end

	-- It goes: a flash, a ring going out, the plates flying. k: 0 .. 1.
	M.drawShieldBurst = function(self, ctx, x, y, k, t, seed, R_)
		if R_ == nil then
			R_ = 72
		end
		local e = M.ease(nil, k)
		local flash = 1 - (M.span(nil, k, 0, 0.3) or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, x, y, (R_ or 0/0) * 1.2, JS.arr({[0] = JS.arr({[0] = 0, "rgba(200, 240, 255, " .. JS.str(0.7 * flash) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(70, 160, 255, " .. JS.str(0.35 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 110, 255, 0)", length = 2})), length = 3}))
		M_arena_pixfx.drawPixels(nil, ctx, x, y, math.ceil((R_ or 0/0) * 2.6), M.BLUE, function(_, g)
				g.globalAlpha = 1 - (k or 0/0)
				g.strokeStyle = M.S.ice
				g.lineWidth = 3 * (1 - (k or 0/0)) + 0.6
				g:beginPath()
				g:arc(0, 0, 10 + (e or 0/0) * ((R_ or 0/0) - 10), 0, 6.283185307179586)
				g:stroke()
				g.strokeStyle = M.S.blue
				g.lineWidth = 1.5
				g:beginPath()
				g:arc(0, 0, math.max(1, 4 + (e or 0/0) * ((R_ or 0/0) - 26)), 0, 6.283185307179586)
				g:stroke()
				for i = 0, 15 do
					local a = (M.hash(nil, i, 1, seed) or 0/0) * 6.28
					local d = 8 + (e or 0/0) * ((R_ or 0/0) * 0.5 + (M.hash(nil, i, 2, seed) or 0/0) * (R_ or 0/0) * 0.5)
					local r = (2 + (M.hash(nil, i, 3, seed) or 0/0) * 2.5) * (1 - (k or 0/0) * 0.6)
					g:save()
					g:translate(math.cos(a) * d, math.sin(a) * d + (e or 0/0) * (e or 0/0) * 6)
					g:rotate((t or 0/0) * 6 + i)
					M.poly(nil, g, M.hexAt(nil, 0, 0, r), (if JS.truthy(math.fmod(i, 3)) then M.S.sky else M.S.white))
					g:restore()
				end
			end)
	end

	-- How far a buff card's ring reaches, round (x, y): a faint dashed circle in the card's colour, turning, little
	-- diamonds riding on it - k: how strong (fainter while it's on).
	M.drawCardRange = function(self, ctx, x, y, R_, kind, t, k)
		if k == nil then
			k = 1
		end
		local col
		do
			local _t1 = M.CARDS[kind] and M.CARDS[kind].a
			col = (if _t1 ~= nil then _t1 else "#ffd25a")
		end
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 0.22 * (k or 0/0)
				ctx.fillStyle = col
				for j = 0, 23 do
					local a0 = j / 24 * 3.141592653589793 * 2 + (t or 0/0) * 0.4
					M_arena_pixfx.pixArc(nil, ctx, x, y, R_, R_, 0, a0, a0 + 0.13)
				end
				ctx.globalAlpha = 0.5 * (k or 0/0)
				for j = 0, 3 do
					local a = (t or 0/0) * 0.4 + j * 3.141592653589793 / 2
					local px = math.floor(((x or 0/0) + math.cos(a) * (R_ or 0/0) or 0/0) + 0.5)
					local py = math.floor(((y or 0/0) + math.sin(a) * (R_ or 0/0) or 0/0) + 0.5)
					ctx:fillRect(px, py - 2, 1, 5)
					ctx:fillRect(px - 2, py, 5, 1)
					ctx:fillRect(px - 1, py - 1, 3, 3)
				end
				ctx.globalAlpha = 1
			end)
	end

	-- As a card lands (k 0..1): its ring going out from (x, y) to R in its colour - a white edge to it, glitter all round,
	-- little diamonds flung out with it - and a line of sparkles out to each one in it (links: allies, and foes it stung).
	M.drawCardBurst = function(self, ctx, x, y, R_, kind, k, t, seed, links)
		if links == nil then
			links = JS.arr({length = 0})
		end
		local c = (if M.CARDS[kind] ~= nil then M.CARDS[kind] else M.CARDS.joker)
		local e = 1 - (1 - math.min(1, (k or 0/0) * 1.6)) ^ 3
		local r = 8 + ((R_ or 0/0) - 8) * e
		local fade = 1 - (k or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, x, y, r * 1.1, JS.arr({[0] = JS.arr({[0] = 0, "rgba(" .. JS.str(c.rgb) .. ", " .. JS.str(0.25 * fade) .. ")", length = 2}), JS.arr({[0] = 0.8, "rgba(" .. JS.str(c.rgb) .. ", " .. JS.str(0.12 * fade) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(" .. JS.str(c.rgb) .. ", 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				-- the ring: a white edge, the card's colour behind it, a thinner ring inside
				ctx.globalAlpha = fade
				ctx.fillStyle = "#ffffff"
				M_arena_pixfx.pixArc(nil, ctx, x, y, r, r, 0, 0, 6.283185307179586)
				ctx.fillStyle = c.a
				M_arena_pixfx.pixArc(nil, ctx, x, y, r - 2, r - 2, 0, 0, 6.283185307179586)
				ctx.globalAlpha = fade * 0.6
				M_arena_pixfx.pixArc(nil, ctx, x, y, r * 0.7, r * 0.7, 0, (t or 0/0) * 3, (t or 0/0) * 3 + 4.71238898038469)
				-- glitter on it and inside it, twinkling
				for i = 0, 39 do
					local a = (M.hash(nil, i, 1, seed) or 0/0) * 3.141592653589793 * 2
					local d = r * (0.3 + 0.75 * (M.hash(nil, i, 2, seed) or 0/0))
					local tw = math.sin((t or 0/0) * (14 + 8 * (M.hash(nil, i, 3, seed) or 0/0)) + i * 2.1)
					if tw < 0.1 then
						continue
					end
					local px = math.floor(((x or 0/0) + math.cos(a) * d or 0/0) + 0.5)
					local py = math.floor(((y or 0/0) + math.sin(a) * d or 0/0) + 0.5)
					local L = (if tw > 0.8 then 2 else 1)
					ctx.globalAlpha = fade * tw
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#ffffff" else c.a)
					ctx:fillRect(px - L, py, L * 2 + 1, 1)
					ctx:fillRect(px, py - L, 1, L * 2 + 1)
				end
				-- diamonds flung out with it
				for i = 0, 9 do
					local a = i / 10 * 3.141592653589793 * 2 + (seed or 0/0)
					local d = r * (0.85 + 0.2 * (M.hash(nil, i, 4, seed) or 0/0))
					local px = math.floor(((x or 0/0) + math.cos((a or 0/0)) * d or 0/0) + 0.5)
					local py = math.floor(((y or 0/0) + math.sin((a or 0/0)) * d or 0/0) + 0.5)
					ctx.globalAlpha = fade
					ctx.fillStyle = c.a
					ctx:fillRect(px, py - 2, 1, 5)
					ctx:fillRect(px - 1, py - 1, 3, 3)
					ctx:fillRect(px - 2, py, 5, 1)
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(px, py, 1, 1)
				end
				-- out to each one it reached: a line of sparkles running out along it
				for _, l in JS.nextItem, links, -1 do
					local dx = (l.x or 0/0) - (x or 0/0)
					local dy = (l.y or 0/0) - (y or 0/0)
					local L = JS.hypot(dx, dy)
					if L < 2 then
						continue
					end
					local reach = math.min(1, (k or 0/0) * 2.4) * L
					for s = 0, reach - 1e-9, 3 do
						local on = M.there(nil, 0.8 - (M.flow(nil, math.floor(s), (t or 0/0) * 9, seed) or 0/0))
						if (on or 0/0) <= 0 then
							continue
						end
						ctx.globalAlpha = (on or 0/0) * fade * (0.4 + 0.6 * (s / L))
						ctx.fillStyle = (if l.foe and l.foe ~= 0 and l.foe ~= "" then (if kind == "blue" then "#5ac8ff" else (if kind == "purple" then "#c88aff" else "#ff5a48")) else (if s / L > 0.8 then "#ffffff" else c.a))
						ctx:fillRect(math.floor(((x or 0/0) + dx * s / L or 0/0) + 0.5), math.floor(((y or 0/0) + dy * s / L or 0/0) + 0.5), 1, 1)
					end
					if (k or 0/0) > 0.35 then
						ctx.globalAlpha = fade
						ctx.fillStyle = "#ffffff"
						M_arena_pixfx.pixArc(nil, ctx, l.x, l.y, 6 + 6 * (k or 0/0), 6 + 6 * (k or 0/0), 0, 0, 6.283185307179586)
					end
				end
				ctx.globalAlpha = 1
			end)
	end

	M.cardFace = function(self, ctx, kind, x, y)
		local c = M.CARDS[kind]
		local r = function(_, cx, cy, w, h, col)
				ctx.fillStyle = col
				ctx:fillRect(JS.add(x, cx), JS.add(y, cy), w, h)
			end
		r(nil, -7, -10, 14, 20, "#ece6d4")
		r(nil, -6, -9, 12, 18, c.b)
		r(nil, -6, -9, 12, 1, c.a)
		r(nil, -6, 8, 12, 1, c.a)
		r(nil, -6, -9, 1, 18, c.a)
		r(nil, 5, -9, 1, 18, c.a)
		if kind == "red" then
			r(nil, -1, -6, 2, 2, "#fff")
			r(nil, -2, -4, 4, 2, "#ffd25a")
			r(nil, -3, -2, 6, 3, c.a)
			r(nil, -2, 1, 4, 2, c.a)
			r(nil, -1, 3, 2, 1, "#fff")
		elseif kind == "green" then
			r(nil, -1, -5, 2, 10, "#fff")
			r(nil, -4, -1, 8, 2, "#fff")
			r(nil, -1, -5, 1, 10, c.a)
			r(nil, -4, -1, 8, 1, c.a)
		elseif kind == "blue" then
			for i = 0, 1 do
				for j = 0, 3 do
					r(nil, (-4) + i * 4 + j, (-4) + j, 2, 1, (if i and i ~= 0 and i == i then "#fff" else c.a))
					r(nil, (-4) + i * 4 + j, 3 - j, 2, 1, (if i and i ~= 0 and i == i then "#fff" else c.a))
				end
			end
		elseif kind == "joker" then
			r(nil, -1, -5, 2, 10, c.a)
			r(nil, -5, -1, 10, 2, c.a)
			r(nil, -2, -2, 4, 4, c.a)
			r(nil, -1, -1, 2, 2, "#fff")
			r(nil, -4, -7, 2, 2, M.CARDS.red.a)
			r(nil, 3, -7, 2, 2, M.CARDS.blue.a)
			r(nil, -4, 5, 2, 2, M.CARDS.green.a)
			r(nil, 3, 5, 2, 2, M.CARDS.purple.a)
		else
			r(nil, -4, -1, 8, 2, c.a)
			r(nil, -3, -3, 6, 1, c.a)
			r(nil, -3, 2, 6, 1, c.a)
			r(nil, -1, -1, 2, 2, "#fff")
			r(nil, -5, 0, 1, 1, c.a)
			r(nil, 4, 0, 1, 1, c.a)
		end
	end

	M.cardBack = function(self, ctx, x, y, t)
		local r = function(_, cx, cy, w, h, col)
				ctx.fillStyle = col
				ctx:fillRect(JS.add(x, cx), JS.add(y, cy), w, h)
			end
		r(nil, -7, -10, 14, 20, "#d8b860")
		r(nil, -6, -9, 12, 18, "#1a1430")
		for i = -4, 4 do
			for j = -7, 7 do
				if math.fmod(i + j, 3) == 0 then
					r(nil, i, j, 1, 1, "#3a2c70")
				end
			end
		end
		for i = 0, 4 do
			r(nil, -i, (-4) + i, i * 2 + 1, 1, "#d8b860")
			r(nil, -i, 4 - i, i * 2 + 1, 1, "#d8b860")
		end
		r(nil, -1, -1, 3, 3, (if math.sin((t or 0/0) * 8) > 0 then "#fff" else "#ffe08a"))
	end

	-- The fan, round (x, y): a ring of light turning, the cards dealt out of the middle one after another and turning face up,
	-- a dotted line out to each; the one the mouse leans toward lifts out, lit in its colour, its name over it. k: seconds open.
	M.drawCardFan = function(self, ctx, x, y, k, hover, t, mine, joker)
		if joker == nil then
			joker = nil
		end
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local open = M.ease(nil, (k or 0/0) / 0.2)
		local face = function(_, slot) return (if slot == joker then "joker" else slot) end
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 52 * (open or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(" .. JS.str((if hover and hover ~= 0 and hover ~= "" then M.CARDS[face(nil, hover)].rgb else "255, 220, 120")) .. ", 0.3)", length = 2}), (JS.arr({[0] = 1, "rgba(0, 0, 0, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				-- the rings: an outer one of dashes turning one way, ticks going the other, a bright core
				ctx.fillStyle = "#ffe08a"
				for i = 0, 7 do
					local a = (t or 0/0) * 0.9 + i * 3.141592653589793 / 4
					ctx.globalAlpha = 0.55 * (open or 0/0)
					M_arena_pixfx.pixArc(nil, ctx, X, Y, 40 * (open or 0/0), 40 * (open or 0/0), 0, a, a + 0.42)
				end
				for i = 0, 15 do
					local a = -(t or 0/0) * 1.6 + i * 3.141592653589793 / 8
					local r = 33 * (open or 0/0)
					ctx.globalAlpha = (if JS.truthy(math.fmod(i, 2)) then 0.4 else 0.8) * (open or 0/0)
					ctx:fillRect(math.floor(X + math.cos(a) * r + 0.5), math.floor(Y + math.sin(a) * r + 0.5), 1, 1)
				end
				ctx.globalAlpha = open
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(X - 1, Y, 3, 1)
				ctx:fillRect(X, Y - 1, 1, 3)
				ctx.fillStyle = "#ffe08a"
				M_arena_pixfx.pixArc(nil, ctx, X, Y, 5 + math.sin((t or 0/0) * 6), 5 + math.sin((t or 0/0) * 6), 0, 0, 6.283185307179586)
				-- a line of dots out to each card, running outward; the one being leant toward, bright and solid
				for kind, _v1 in JS.entriesOf(M.CARD_SPOT) do
					local ox, oy = _v1[0], _v1[1]
					local on = kind == hover
					local d = JS.hypot((ox or 0/0), (oy or 0/0))
					local ux = (ox or 0/0) / d
					local uy = (oy or 0/0) / d
					ctx.fillStyle = M.CARDS[face(nil, kind)].a
					do
						local q = 7
						while q < d - 10 do
							do
								ctx.globalAlpha = (open or 0/0) * (if on then 0.95 else 0.35 + 0.35 * (if math.fmod(math.fmod(q - (t or 0/0) * 30, 6) + 6, 6) < 2 then 1 else 0))
								ctx:fillRect(math.floor(X + ux * q + 0.5), math.floor(Y + uy * q + 0.5), 1, 1)
							end
							q = q + (if on then 1 else 3)
						end
					end
				end
			end)
		-- the cards, dealt out one after another
		G.Object:entries(M.CARD_SPOT):forEach(function(_, _p1, i)
				local slot = _p1[0]
				local _t1 = _p1[1]
				local ox, oy = _t1[0], _t1[1]
				local deal = M.ease(nil, ((k or 0/0) - (i or 0/0) * 0.05) / 0.2)
				if (deal or 0/0) <= 0 then
					return
				end
				local kind = face(nil, slot)
				local on = slot == hover
				local lift = (if on then 4 else 0)
				local d = JS.hypot((ox or 0/0), (oy or 0/0))
				-- the joker: gold, glittering, before it's even leant toward
				if kind == "joker" then
					M_arena_pixfx.glowAt(nil, ctx, math.floor(X + (ox or 0/0) * (deal or 0/0) + 0.5), math.floor(Y + (oy or 0/0) * (deal or 0/0) + 0.5), 20, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 210, 90, " .. JS.str(0.3 + 0.15 * math.sin((t or 0/0) * 8)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(0, 0, 0, 0)", length = 2})), length = 2}))
					M.lit(nil, ctx, function(_)
							for j = 0, 5 do
								local ph = math.fmod((t or 0/0) * 1.5 + j / 6, 1)
								local a = j * 2.1 + (t or 0/0)
								local rr = 9 + ph * 8
								ctx.globalAlpha = math.sin(ph * 3.141592653589793) * (deal or 0/0)
								ctx.fillStyle = (JS.arr({[0] = "#ffffff", M.CARDS.red.a, M.CARDS.blue.a, M.CARDS.green.a, M.CARDS.purple.a, "#ffd25a", length = 6}))[j]
								local sx = math.floor(X + (ox or 0/0) * (deal or 0/0) + math.cos((a or 0/0)) * rr + 0.5)
								local sy = math.floor(Y + (oy or 0/0) * (deal or 0/0) + math.sin((a or 0/0)) * rr * 1.2 + 0.5)
								ctx:fillRect(sx - 1, sy, 3, 1)
								ctx:fillRect(sx, sy - 1, 1, 3)
							end
						end)
				end
				local cx = math.floor(X + (ox or 0/0) * (deal or 0/0) + (ox or 0/0) / d * lift + 0.5)
				local cy = math.floor(Y + (oy or 0/0) * (deal or 0/0) + (oy or 0/0) / d * lift + (if on then 0 else math.sin(((t or 0/0) * 3 + (i or 0/0) or 0/0)) * 1) + 0.5)
				if on then
					M_arena_pixfx.glowAt(nil, ctx, cx, cy, 26, JS.arr({[0] = JS.arr({[0] = 0, "rgba(" .. JS.str(M.CARDS[kind].rgb) .. ", 0.55)", length = 2}), (JS.arr({[0] = 1, "rgba(0, 0, 0, 0)", length = 2})), length = 2}))
					M.lit(nil, ctx, function(_)
							ctx.fillStyle = M.CARDS[kind].a
							for j = 0, 3 do
								local a = (t or 0/0) * 4 + j * 3.141592653589793 / 2
								ctx:fillRect(math.floor(cx + math.cos(a) * 14 + 0.5), math.floor(cy + math.sin(a) * 16 + 0.5), 2, 2)
							end
						end)
				end
				ctx:save()
				ctx.globalAlpha = (if hover and hover ~= 0 and hover ~= "" and not on then 0.5 else 1)
				ctx:translate(cx, cy)
				ctx:scale(math.max(0.08, math.abs(math.cos((1 - (deal or 0/0)) * 3.141592653589793 * 0.5))), 1)
				M.cardFace(nil, ctx, kind, 0, 0)
				if on then
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(-8, -11, 16, 1)
					ctx:fillRect(-8, 10, 16, 1)
					ctx:fillRect(-8, -11, 1, 22)
					ctx:fillRect(7, -11, 1, 22)
				end
				ctx:restore()
				if on then
					local nm = M.CARDS[kind].name
					local ty = (if (oy or 0/0) > 0 then cy + 13 else cy - 19)
					M_ui_font.drawText(nil, ctx, nm, math.floor(cx - (M_ui_font.textWidth(nil, nm) or 0/0) / 2 + 0.5), ty, 1, M.CARDS[kind].a, "#08080c")
				end
				if kind == "joker" and not on and (deal or 0/0) >= 1 then
					-- (and what it is, always, under it)
					local nm = "JOKER"
					local ty = (if (oy or 0/0) > 0 then cy + 13 else cy - 19)
					if math.sin((t or 0/0) * 6) > (-0.5) then
						M_ui_font.drawText(nil, ctx, nm, math.floor(cx - (M_ui_font.textWidth(nil, nm) or 0/0) / 2 + 0.5), ty, 1, "#ffd25a", "#08080c")
					end
				end
			end)
		if mine and mine ~= 0 and mine ~= "" and not (hover and hover ~= 0 and hover ~= "") and (k or 0/0) > 0.3 then
			M_ui_font.drawText(nil, ctx, "DRAG TO A CARD", math.floor(X - (M_ui_font.textWidth(nil, "DRAG TO A CARD") or 0/0) / 2 + 0.5), Y + 44, 1, "#ffe08a", "#08080c")
		end
	end

	-- The one picked, flying from the fan up over the head (x1, y1) and turning as it goes, its colour streaming behind it;
	-- the other three going to pieces where they were. (x, y): the fan's middle; k: 0 .. 1 of the flight.
	M.drawCardFly = function(self, ctx, x, y, kind, x1, y1, k, t, seed, slot, joker)
		if slot == nil then
			slot = kind
		end
		if joker == nil then
			joker = nil
		end
		local ox, oy
		do
			local _t1 = JS.iterable(M.CARD_SPOT[slot])
			ox = _t1[0]
			oy = _t1[1]
		end
		local x0 = JS.add(x, ox)
		local y0 = JS.add(y, oy)
		local e = M.ease(nil, k)
		local c = M.CARDS[kind]
		local at = function(_, q)
				return {x = (x0 or 0/0) + ((x1 or 0/0) - (x0 or 0/0)) * (q or 0/0), y = ((y0 or 0/0) + ((y1 or 0/0) - (y0 or 0/0)) * (q or 0/0) or 0/0) - math.sin((q or 0/0) * 3.141592653589793) * 18}
			end
		M.lit(nil, ctx, function(_)
				for i = 1, 12 do
					local q = math.max(0, (e or 0/0) - i * 0.035)
					local p = at(nil, q)
					ctx.globalAlpha = (1 - i / 12) * 0.9
					ctx.fillStyle = (if i < 3 then "#ffffff" else c.a)
					ctx:fillRect(math.floor((p.x or 0/0) + 0.5) - 1, math.floor((p.y or 0/0) + 0.5), 3 - (if i > 6 then 1 else 0), 2)
				end
				-- the rest, coming apart
				for other, _v1 in JS.entriesOf(M.CARD_SPOT) do
					local px, py = _v1[0], _v1[1]
					if other == slot then
						continue
					end
					for i = 0, 9 do
						local a = (M.hash(nil, i, #other, seed) or 0/0) * 6.28
						local d = 2 + (e or 0/0) * (8 + (M.hash(nil, i, 2, seed) or 0/0) * 16)
						ctx.globalAlpha = 1 - (e or 0/0)
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.CARDS[(if other == joker then "joker" else other)].a else "#ece6d4")
						ctx:fillRect(math.floor((((x or 0/0) + (px or 0/0) or 0/0) + math.cos(a) * d or 0/0) + 0.5), math.floor(((((y or 0/0) + (py or 0/0) or 0/0) + math.sin(a) * d or 0/0) + (e or 0/0) * (e or 0/0) * 8 or 0/0) + 0.5), 2, 1)
					end
				end
			end)
		local p = at(nil, e)
		M_arena_pixfx.glowAt(nil, ctx, p.x, p.y, 22, JS.arr({[0] = JS.arr({[0] = 0, "rgba(" .. JS.str(c.rgb) .. ", 0.45)", length = 2}), (JS.arr({[0] = 1, "rgba(0, 0, 0, 0)", length = 2})), length = 2}))
		ctx:save()
		ctx:translate(math.floor((p.x or 0/0) + 0.5), math.floor((p.y or 0/0) + 0.5))
		ctx:scale(math.max(0.15, math.abs(math.cos((e or 0/0) * 3.141592653589793 * 2))), 1)
		M.cardFace(nil, ctx, kind, 0, 0)
		ctx:restore()
	end

	-- The card over the head, its lowest point at (x, bottom). phase: seconds since it came; flipAt .. flipEnd: it turns over. left: of the buff.
	M.drawCard = function(self, ctx, x, bottom, kind, phase, flipAt, flipEnd, t, buffK, hold)
		if buffK == nil then
			buffK = 1
		end
		if hold == nil then
			hold = 1.3
		end
		local rise = M.ease(nil, (phase or 0/0) / 0.25)
		local bob = math.sin((t or 0/0) * 3) * 1
		local small = (if kind and kind ~= 0 and kind ~= "" and (phase or 0/0) > ((flipEnd or 0/0) + (hold or 0/0) or 0/0) then math.max(0.45, 1 - ((phase or 0/0) - (flipEnd or 0/0) - (hold or 0/0)) / 0.3 * 0.55) else 1)
		local cy = math.floor((bottom or 0/0) - 3 - 10 * small + (1 - (rise or 0/0)) * 8 + bob + 0.5)
		local cx = math.floor((x or 0/0) + 0.5)
		local c = (if kind and kind ~= 0 and kind ~= "" then M.CARDS[kind] else nil)
		local turn = M.span(nil, phase, flipAt, flipEnd)
		local width = math.abs(math.cos((turn or 0/0) * 3.141592653589793))
		local shown = (if kind and kind ~= 0 and kind ~= "" and kind == kind then (turn or 0/0) >= 0.5 else kind)
		local burst = (if shown then 1 - (M.span(nil, phase, flipEnd, (flipEnd or 0/0) + 0.4) or 0/0) else 0)
		M_arena_pixfx.glowAt(nil, ctx, cx, cy, (if shown then 22 + burst * 26 else 16) * small, JS.arr({[0] = JS.arr({[0] = 0, "rgba(" .. JS.str((if c and c ~= 0 and c ~= "" and shown then c.rgb else "220, 190, 110")) .. ", " .. JS.str(0.28 + burst * 0.5) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(0, 0, 0, 0)", length = 2})), length = 2}))
		ctx:save()
		ctx:translate(cx, cy)
		ctx:scale(math.max(0.08, width) * small, small * (rise or 0/0))
		if shown then
			M.cardFace(nil, ctx, kind, 0, 0)
		else
			M.cardBack(nil, ctx, 0, 0, t)
		end
		ctx:restore()
		if burst > 0 then
			M.lit(nil, ctx, function(_)
					local cols = (if kind == "joker" then JS.arr({[0] = M.CARDS.red.a, M.CARDS.blue.a, M.CARDS.green.a, "#ffd25a", length = 4}) else JS.arr({[0] = c.a, length = 1}))
					for i = 0, 13 do
						local a = i / 14 * 6.28 + 0.3
						local d = 8 + (1 - burst) * 30
						ctx.globalAlpha = burst
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#fff" else cols[math.fmod(i, cols.length)])
						ctx:fillRect(math.floor(cx + math.cos(a) * d + 0.5), math.floor(cy + math.sin(a) * d + 0.5), 2, 2)
					end
					-- two rings going out, and four long rays
					for j = 0, 1 do
						ctx.globalAlpha = burst * (if j and j ~= 0 and j == j then 0.5 else 0.9)
						ctx.fillStyle = (if j and j ~= 0 and j == j then "#ffffff" else cols[0])
						local rr = 6 + (1 - burst) * (40 - j * 14)
						M_arena_pixfx.pixArc(nil, ctx, cx, cy, rr, rr * 0.8, 0, 0, 6.283185307179586)
					end
					ctx.globalAlpha = burst
					ctx.fillStyle = "#ffffff"
					local L = math.floor(6 + 20 * burst + 0.5)
					ctx:fillRect(cx - L, cy, L * 2 + 1, 1)
					ctx:fillRect(cx, cy - L, 1, L * 2 + 1)
				end)
		end
		if kind and kind ~= 0 and kind ~= "" and shown and (phase or 0/0) < ((flipEnd or 0/0) + (hold or 0/0) or 0/0) then
			M_ui_font.drawText(nil, ctx, c.name, math.floor(cx - (M_ui_font.textWidth(nil, c.name) or 0/0) / 2 + 0.5), cy - 18, 1, c.a, "#08080c")
		end
		-- what's left of it, a thin bar under the card
		if kind and kind ~= 0 and kind ~= "" and shown and (phase or 0/0) > ((flipEnd or 0/0) + 0.5 or 0/0) then
			ctx.fillStyle = "#08080c"
			ctx:fillRect(cx - 8, cy + math.floor(11 * small + 0.5) + 1, 16, 2)
			ctx.fillStyle = c.a
			ctx:fillRect(cx - 8, cy + math.floor(11 * small + 0.5) + 1, math.floor(16 * (buffK or 0/0) + 0.5), 2)
		end
	end

	-- What a card does, on whoever has it (feet at (x, y)).
	M.drawCardAura = function(self, ctx, x, y, kind, t, seed, vx, face)
		if seed == nil then
			seed = 0
		end
		if vx == nil then
			vx = 0
		end
		if face == nil then
			face = 1
		end
		local c = M.CARDS[kind]
		if kind == "red" then
			M_arena_pixfx.glowAt(nil, ctx, x, (y or 0/0) - 12, 26, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 90, 50, " .. JS.str(0.22 + math.sin((t or 0/0) * 14) * 0.06) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 50, 20, 0)", length = 2})), length = 2}))
			M.lit(nil, ctx, function(_)
					-- embers and tongues of fire rising off the body
					for i = 0, 11 do
						local ph = math.fmod(((t or 0/0) * (1 + (M.hash(nil, i, 1, seed) or 0/0) or 0/0) + (M.hash(nil, i, 2, seed) or 0/0) or 0/0), 1)
						local ox = ((M.hash(nil, i, 3, seed) or 0/0) - 0.5) * 16
						local w = math.sin(ph * 9 + i) * 2
						ctx.globalAlpha = (1 - ph) * 0.9
						ctx.fillStyle = (if ph < 0.3 then "#fff0a0" else (if ph < 0.6 then "#ffa030" else "#ff4a30"))
						ctx:fillRect(math.floor((((x or 0/0) + ox or 0/0) + w or 0/0) + 0.5), math.floor((y or 0/0) - 2 - ph * 34 + 0.5), (if ph < 0.4 then 2 else 1), (if ph < 0.4 then 2 else 1))
					end
				end)
		elseif kind == "green" then
			M_arena_pixfx.glowAt(nil, ctx, x, (y or 0/0) - 12, 26, JS.arr({[0] = JS.arr({[0] = 0, "rgba(80, 255, 130, " .. JS.str(0.16 + math.sin((t or 0/0) * 4) * 0.05) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 255, 100, 0)", length = 2})), length = 2}))
			M.lit(nil, ctx, function(_)
					-- little crosses rising, a ring of light climbing the body
					for i = 0, 5 do
						local ph = math.fmod((t or 0/0) * 0.7 + i / 6, 1)
						local ox = ((M.hash(nil, i, 3, seed) or 0/0) - 0.5) * 22
						local px = math.floor(((x or 0/0) + ox or 0/0) + 0.5)
						local py = math.floor((y or 0/0) - 2 - ph * 34 + 0.5)
						ctx.globalAlpha = math.sin(ph * 3.141592653589793)
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#c8ffd8" else "#5aff8a")
						ctx:fillRect(px - 1, py, 3, 1)
						ctx:fillRect(px, py - 1, 1, 3)
					end
					local ry = (y or 0/0) - math.fmod((t or 0/0) * 0.9, 1) * 30
					ctx.globalAlpha = 0.55
					ctx.fillStyle = "#7affa0"
					M_arena_pixfx.pixArc(nil, ctx, x, ry, 11, 3, 0, 0, 6.283185307179586)
				end)
		elseif kind == "blue" then
			-- wind going round the body, always the same way at the same pace: bands of streaks, one over another and leaning
			-- into the turn, each a bright head and a long tail of pixels - dim behind the body, bright in front - with a
			-- turning scatter of light rising through it, and a ring of dust kicked up at the feet.
			local spin = 8.5
			local cy = (y or 0/0) - 15
			M.lit(nil, ctx, function(_)
					for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -12, 15, 3, 3, 0, 0.1, length = 6}), JS.arr({[0] = -4, 13, 4, 4, 1.1, -0.12, length = 6}), JS.arr({[0] = 5, 14, 4, 3, 2.3, 0.14, length = 6}), (JS.arr({[0] = 13, 10, 3, 2, 3.7, -0.1, length = 6})), length = 4}), -1 do
						local hy, rx, ry, n, off, lean = _v[0], _v[1], _v[2], _v[3], _v[4], _v[5]
						for i = 0, (n or 0/0) - 1e-9 do
							local head = ((t or 0/0) * spin + (off or 0/0) or 0/0) + i * 3.141592653589793 * 2 / (n or 0/0)
							local py = cy - (hy or 0/0) + math.sin(((t or 0/0) * 2.2 + (off or 0/0) or 0/0)) * 1.2
							for j = 0, 15 do
								local a = (head or 0/0) - j * 0.12
								local front = math.sin(a) > 0
								local k = (1 - j / 16) ^ 1.4 * (if front then 1 else 0.34)
								local ex = math.cos(a) * (rx or 0/0)
								local px = math.floor(((x or 0/0) + ex or 0/0) + 0.5)
								local qy = math.floor(py + math.sin(a) * (ry or 0/0) + ex * (lean or 0/0) + 0.5)
								ctx.globalAlpha = k
								ctx.fillStyle = (if j < 2 then "#ffffff" else (if j < 6 then "#c8f4ff" else (if j < 11 then "#6ad0ff" else "#2a7cff")))
								ctx:fillRect(px, qy, 1, (if j < 5 then 2 else 1))
							end
						end
					end
					-- light rising up through the middle of it, going round
					for i = 0, 9 do
						local ph = math.fmod((t or 0/0) * 0.8 + i / 10, 1)
						local a = (t or 0/0) * spin * 0.6 + i * 2.1
						local r = 7 + math.sin(ph * 3.141592653589793) * 8
						ctx.globalAlpha = math.sin(ph * 3.141592653589793) * (if math.sin(a) > 0 then 1 else 0.35)
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#8fe0ff" else "#ffffff")
						ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * r or 0/0) + 0.5), math.floor((y or 0/0) - 1 - ph * 32 + math.sin(a) * 2 + 0.5), 1, 1)
					end
					-- dust round the feet
					ctx.fillStyle = "#a8e4ff"
					for i = 0, 11 do
						local a = (t or 0/0) * spin * 0.8 + i / 12 * 3.141592653589793 * 2
						ctx.globalAlpha = (if JS.truthy(math.fmod(i, 2)) then 0.55 else 0.28) * (if math.sin(a) > 0 then 1 else 0.4)
						ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * 12 or 0/0) + 0.5), math.floor((y or 0/0) - 1 + math.sin(a) * 2 + 0.5), 1, 1)
					end
				end)
		elseif kind == "joker" then
			M_arena_pixfx.glowAt(nil, ctx, x, (y or 0/0) - 12, 28, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 210, 90, " .. JS.str(0.22 + math.sin((t or 0/0) * 7) * 0.06) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 170, 40, 0)", length = 2})), length = 2}))
			M.lit(nil, ctx, function(_)
					for i = 0, 13 do
						local ph = math.fmod((t or 0/0) * 0.9 + i / 14, 1)
						local a = (t or 0/0) * 5 + i * 0.9
						local r = 9 + math.sin(ph * 3.141592653589793) * 5
						ctx.globalAlpha = math.sin(ph * 3.141592653589793) * (if math.sin(a) > 0 then 1 else 0.4)
						ctx.fillStyle = (JS.arr({[0] = M.CARDS.red.a, "#ffd25a", M.CARDS.green.a, "#ffffff", M.CARDS.blue.a, length = 5}))[math.fmod(i, 5)]
						local sx = math.floor(((x or 0/0) + math.cos(a) * r or 0/0) + 0.5)
						local sy = math.floor((y or 0/0) - 2 - ph * 32 + 0.5)
						ctx:fillRect(sx, sy, 1, 1)
						if math.fmod(i, 4) == 0 then
							ctx:fillRect(sx - 1, sy, 3, 1)
							ctx:fillRect(sx, sy - 1, 1, 3)
						end
					end
				end)
		elseif kind == "purple" then
			M.lit(nil, ctx, function(_)
					for i = 0, 8 do
						local ph = math.fmod((t or 0/0) * 0.8 + i / 9, 1)
						local a = i * 2.4 + (t or 0/0)
						ctx.globalAlpha = math.sin(ph * 3.141592653589793) * 0.8
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#e8ccff" else c.a)
						ctx:fillRect(math.floor(((x or 0/0) + math.cos((a or 0/0)) * 12 * (1 - ph) or 0/0) + 0.5), math.floor((y or 0/0) - 12 + math.sin((a or 0/0)) * 18 * (1 - ph) + 0.5), 1, 1)
					end
				end)
		end
	end

	-- ---------- the charge out of a shadow clone ----------
	-- Dark blue fire round the weapon arm, for whoever's next hit will count double.
	M.drawPowered = function(self, ctx, x, y, t, seed)
		if seed == nil then
			seed = 0
		end
		M_arena_pixfx.glowAt(nil, ctx, x, y, 15, JS.arr({[0] = JS.arr({[0] = 0, "rgba(120, 140, 255, " .. JS.str(0.42 + math.sin((t or 0/0) * 16) * 0.12) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(50, 60, 255, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				for i = 0, 9 do
					local ph = math.fmod((t or 0/0) * 1.6 + i / 10, 1)
					local a = i * 2.4 + (seed or 0/0)
					ctx.globalAlpha = (1 - ph) * 0.95
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#8a9aff" else "#f0f2ff")
					ctx:fillRect(math.floor(((x or 0/0) + math.cos((a or 0/0)) * (3 + ph * 7) or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin((a or 0/0)) * 3 or 0/0) - ph * 12 + 0.5), 1, (if ph < 0.4 then 2 else 1))
				end
			end)
	end

	-- While it's being sent: a ring of signal round the hand, code going up.
	M.drawHackCast = function(self, ctx, x, y, k, t)
		local r = 6 + 10 * (k or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, x, y, 20 + (k or 0/0) * 16, JS.arr({[0] = JS.arr({[0] = 0, "rgba(60, 255, 140, " .. JS.str(0.2 + (k or 0/0) * 0.4) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(20, 200, 90, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.fillStyle = "#7affb0"
				for i = 0, 2 do
					local a = (t or 0/0) * 7 + i * 2.09
					M_arena_pixfx.pixArc(nil, ctx, x, y, r, r, 0, a, a + 1.2)
				end
				for i = 0, 11 do
					local ph = math.fmod((t or 0/0) * 1.5 + i / 12, 1)
					local a = i / 12 * 6.28
					ctx.globalAlpha = (1 - ph) * (k or 0/0)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#3aff8a" else "#fff")
					ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * r or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin(a) * r or 0/0) - ph * 16 + 0.5), 1, 2)
				end
			end)
	end

	-- The wave going out from (x, y): rings of broken signal, code flung along them, and a line of it into each it finds.
	M.drawHackWave = function(self, ctx, x, y, k, t, seed, R_, links)
		if links == nil then
			links = JS.arr({length = 0})
		end
		local e = M.ease(nil, k)
		local rr = 8 + (e or 0/0) * (R_ or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, x, y, rr * 1.15, JS.arr({[0] = JS.arr({[0] = 0, "rgba(60, 255, 140, " .. JS.str(0.32 * (1 - (k or 0/0))) .. ")", length = 2}), JS.arr({[0] = 0.7, "rgba(40, 230, 120, " .. JS.str(0.14 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(20, 200, 90, 0)", length = 2})), length = 3}))
		M_arena_pixfx.drawPixels(nil, ctx, x, y, math.ceil((R_ or 0/0) * 2.5), M.CODE, function(_, g)
				g.globalAlpha = 1 - (k or 0/0) * (k or 0/0)
				g.strokeStyle = M.H.green
				g.lineWidth = 2.2 * (1 - (k or 0/0)) + 0.6
				local segs = 18
				for i = 0, segs - 1e-9 do
					local on = M.there(nil, (M.flow(nil, i, (t or 0/0) * 8, seed) or 0/0) - 0.15)
					if (on or 0/0) <= 0 then
						continue
					end
					local a = i / segs * 6.28
					g.globalAlpha = (1 - (k or 0/0) * (k or 0/0)) * (on or 0/0)
					g:beginPath()
					g:arc(0, 0, rr, a, a + 6.28 / segs * 0.78)
					g:stroke()
				end
				g.globalAlpha = 1 - (k or 0/0) * (k or 0/0)
				g.strokeStyle = M.H.mint
				g.lineWidth = 1
				g:beginPath()
				g:arc(0, 0, math.max(1, rr - 9), 0, 6.283185307179586)
				g:stroke()
				-- blocks of code flung out on it
				for i = 0, 33 do
					local a = (M.hash(nil, i, 1, seed) or 0/0) * 6.28
					local d = rr * (0.45 + (M.hash(nil, i, 2, seed) or 0/0) * 0.6)
					g.fillStyle = (if math.fmod(i, 4) == 0 then M.H.white else M.H.green)
					g:fillRect(math.cos(a) * d, math.sin(a) * d, 1 + math.fmod(i, 3), 1)
				end
			end)
		M.lit(nil, ctx, function(_)
				if (k or 0/0) > 0.75 then
					return
				end
				ctx.globalAlpha = 1 - (k or 0/0) / 0.75
				for _, l in JS.nextItem, links, -1 do
					if not (l and l ~= 0 and l ~= "") then
						continue
					end
					ctx.fillStyle = "#7affb0"
					local px = x
					local py = y
					for i = 1, 6 do
						local nx = (if i == 6 then l.x else ((x or 0/0) + ((l.x or 0/0) - (x or 0/0)) * i / 6 or 0/0) + ((M.hash(nil, i, math.floor((t or 0/0) * 30), seed) or 0/0) - 0.5) * 12)
						local ny = (if i == 6 then l.y else ((y or 0/0) + ((l.y or 0/0) - (y or 0/0)) * i / 6 or 0/0) + ((M.hash(nil, i, math.floor((t or 0/0) * 30), (seed or 0/0) + 1) or 0/0) - 0.5) * 12)
						M_arena_pixfx.pixLine(nil, ctx, px, py, nx, ny)
						px = nx
						py = ny
					end
				end
			end)
	end

	-- Someone it's got: x, y: feet; left: seconds; total; top: where over the head its label starts, HACKED_H high.
	-- Green code running down them, slices of static, a broken lock over the head.
	M.drawHacked = function(self, ctx, x, y, left, total, t, seed, top)
		if seed == nil then
			seed = 0
		end
		if top == nil then
			top = (y or 0/0) - 66
		end
		local flick = math.floor((t or 0/0) * 24)
		M.lit(nil, ctx, function(_)
				M_arena_pixfx.glowAt(nil, ctx, x, (y or 0/0) - 14, 24, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 50, 80, 0.12)", length = 2}), JS.arr({[0] = 0.6, "rgba(50, 255, 130, 0.12)", length = 2}), (JS.arr({[0] = 1, "rgba(20, 200, 90, 0)", length = 2})), length = 3}))
				-- bars of static across the body
				for i = 0, 4 do
					if (M.hash(nil, i, flick, seed) or 0/0) < 0.45 then
						continue
					end
					local by = (y or 0/0) - 2 - (M.hash(nil, i, flick, (seed or 0/0) + 1) or 0/0) * 26
					local w = 8 + (M.hash(nil, i, flick, (seed or 0/0) + 2) or 0/0) * 18
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "rgba(60, 255, 140, 0.55)" else "rgba(255, 60, 90, 0.5)")
					ctx:fillRect(math.floor((x or 0/0) - w / 2 + ((M.hash(nil, i, flick, (seed or 0/0) + 3) or 0/0) - 0.5) * 8 + 0.5), math.floor(by + 0.5), math.floor(w + 0.5), 1)
				end
				-- the code, coming down
				for i = 0, 8 do
					local col = (x or 0/0) - 12 + i * 3
					local ph = math.fmod(((t or 0/0) * (1 + (M.hash(nil, i, 1, seed) or 0/0) or 0/0) + (M.hash(nil, i, 2, seed) or 0/0) or 0/0), 1)
					for j = 0, 2 do
						ctx.globalAlpha = (1 - j / 3) * 0.85
						ctx.fillStyle = (if j and j ~= 0 and j == j then "#3aff8a" else "#d8ffe8")
						ctx:fillRect(math.floor(col + 0.5), math.floor((y or 0/0) - 32 + ph * 32 - j * 4 + 0.5), 1, 2)
					end
				end
			end)
		-- the word, the lock under it (shaking), the time left under that
		local lx = math.floor(((x or 0/0) + ((M.hash(nil, flick, 1, seed) or 0/0) - 0.5) * 2 or 0/0) + 0.5)
		local ly = math.floor((top or 0/0) + 0.5) + 13
		if math.fmod(flick, 12) < 9 then
			M_ui_font.drawText(nil, ctx, "HACKED", math.floor((x or 0/0) - (M_ui_font.textWidth(nil, "HACKED") or 0/0) / 2 + 0.5), math.floor((top or 0/0) + 0.5), 1, (if JS.truthy(math.fmod(flick, 4)) then "#3aff8a" else "#ff5a70"), "#08120c")
		end
		ctx.fillStyle = "#08120c"
		ctx:fillRect(lx - 5, ly - 1, 11, 9)
		ctx.fillStyle = (if math.fmod(flick, 8) < 5 then "#ff3a55" else "#3aff8a")
		ctx:fillRect(lx - 4, ly, 9, 7)
		ctx.fillStyle = "#08120c"
		ctx:fillRect(lx - 1, ly + 2, 3, 3)
		ctx.fillStyle = (if math.fmod(flick, 8) < 5 then "#ff8a9a" else "#a8ffc8")
		ctx:fillRect(lx - 3, ly - 4, 1, 4)
		ctx:fillRect(lx + 3, ly - 4, 1, 3)
		ctx:fillRect(lx - 3, ly - 5, 5, 1)
		ctx.fillStyle = "#08120c"
		ctx:fillRect(lx - 9, ly + 9, 19, 2)
		ctx.fillStyle = "#3aff8a"
		ctx:fillRect(lx - 9, ly + 9, math.floor(19 * math.max(0, (left or 0/0) / (total or 0/0)) + 0.5), 2)
	end

	-- The world, for as long as it lasts: drained of colour, a sick green over it, split at the edges, dark at the corners,
	-- a ring going out from whoever set it off. k: 0 .. 1 how far in; age: seconds since it started.
	M.drawSandeScreen = function(self, ctx, canvas, k, age, t, ox, oy)
		if ox == nil then
			ox = 0
		end
		if oy == nil then
			oy = 0
		end
		if (k or 0/0) <= 0 then
			return
		end
		local W = canvas.width
		local H = canvas.height
		ctx:save()
		ctx:setTransform(1, 0, 0, 1, 0, 0)
		ctx.imageSmoothingEnabled = false
		-- colour draining out
		ctx.globalCompositeOperation = "saturation"
		ctx.globalAlpha = 0.78 * (k or 0/0)
		ctx.fillStyle = "#808080"
		ctx:fillRect(0, 0, W, H)
		-- the colours coming apart at the edges: the picture again, either side, thin and bright
		local split = math.floor((W or 0/0) / 300 + 0.5) + math.floor(math.sin((t or 0/0) * 19) * 1 + 0.5)
		ctx.globalCompositeOperation = "lighter"
		ctx.globalAlpha = 0.09 * (k or 0/0)
		ctx:drawImage(canvas, split, 0)
		ctx:drawImage(canvas, -split, 0)
		-- the wash
		ctx.globalCompositeOperation = "multiply"
		ctx.globalAlpha = k
		ctx.fillStyle = "#b4ffd2"
		ctx:fillRect(0, 0, W, H)
		ctx.globalCompositeOperation = "source-over"
		-- dark round the edges
		local g = ctx:createRadialGradient((W or 0/0) / 2, (H or 0/0) / 2, math.min((W or 0/0), (H or 0/0)) * 0.32, (W or 0/0) / 2, (H or 0/0) / 2, math.max((W or 0/0), (H or 0/0)) * 0.72)
		g:addColorStop(0, "rgba(0, 20, 12, 0)")
		g:addColorStop(1, "rgba(0, 24, 14, " .. JS.str(0.72 * (k or 0/0)) .. ")")
		ctx.globalAlpha = 1
		ctx.fillStyle = g
		ctx:fillRect(0, 0, W, H)
		-- the ring going out
		if (age or 0/0) < 0.55 then
			local q = (age or 0/0) / 0.55
			local R_ = (M.ease(nil, q) or 0/0) * math.max((W or 0/0), (H or 0/0)) * 0.8
			ctx.globalCompositeOperation = "lighter"
			ctx.globalAlpha = 1 - q
			-- (blocks the size of the game's pixels, round the ring)
			local px = math.max(2, math.floor((W or 0/0) / 260 + 0.5))
			local n = math.ceil(R_ * 6.28 / px)
			ctx.fillStyle = "rgba(190, 255, 225, 0.85)"
			for i = 0, n - 1e-9 do
				local a = i / n * 3.141592653589793 * 2
				ctx:fillRect(math.floor(((ox or 0/0) + math.cos(a) * R_ or 0/0) / px + 0.5) * px, math.floor(((oy or 0/0) + math.sin(a) * R_ or 0/0) / px + 0.5) * px, px, px)
			end
			ctx.fillStyle = "rgba(190, 255, 225, " .. JS.str(0.25 * (1 - q)) .. ")"
			ctx:fillRect(0, 0, W, H)
		end
		ctx:restore()
	end

	-- ---------- the vampire's bats ----------
	-- The streak a bat leaves, along where it's flown (newest first): a red line, bright and doubled at the bat, thinning
	-- and darkening back along it.
	M.drawBatTrail = function(self, ctx, pts)
		M.lit(nil, ctx, function(_)
				for i = 1, (JS.len(pts) or 0/0) - 1 do
					local a = pts[i - 1]
					local b = pts[i]
					local q = i / (JS.len(pts) or 0/0)
					ctx.globalAlpha = (1 - q) * 0.9
					ctx.fillStyle = (if q < 0.2 then "#ff6a7a" else (if q < 0.5 then "#e01a34" else "#8a0a1c"))
					M_arena_pixfx.pixLine(nil, ctx, a.x, a.y, b.x, b.y)
					if q < 0.4 then
						M_arena_pixfx.pixLine(nil, ctx, a.x, (a.y or 0/0) + 1, b.x, (b.y or 0/0) + 1)
					end
				end
			end)
	end

	-- One bat: dark, red-eyed, red along its wings, beating; a little red going off behind. (x, y): its middle; flying along a.
	M.drawBat = function(self, ctx, x, y, a, t, seed)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local up = math.sin((t or 0/0) * 34 + (seed or 0/0) * 9) > 0
		local dir = (if math.cos((a or 0/0)) >= 0 then 1 else -1)
		M.lit(nil, ctx, function(_)
				for i = 1, 5 do
					ctx.globalAlpha = (1 - i / 6) * 0.6
					ctx.fillStyle = (if i < 3 then "#ff4a5a" else "#8a1020")
					ctx:fillRect(math.floor((x or 0/0) - math.cos((a or 0/0)) * i * 2 + 0.5), math.floor((y or 0/0) - math.sin((a or 0/0)) * i * 2 + 0.5), 1, 1)
				end
			end)
		local r = function(_, cx, cy, w, h, col)
				ctx.fillStyle = col
				ctx:fillRect(X + ((if dir > 0 then cx else -(cx or 0/0) - (w or 0/0) + 1) or 0/0), Y + (cy or 0/0), w, h)
			end
		local INK = "#12040a"
		local RIM = "#c01a30"
		-- the wings, up or down
		if up then
			r(nil, -5, -3, 2, 1, INK)
			r(nil, -6, -4, 1, 1, RIM)
			r(nil, -3, -2, 2, 2, INK)
			r(nil, -5, -2, 2, 1, RIM)
			r(nil, 2, -2, 2, 2, INK)
			r(nil, 4, -3, 2, 1, INK)
			r(nil, 6, -4, 1, 1, RIM)
			r(nil, 4, -2, 2, 1, RIM)
		else
			r(nil, -3, -1, 2, 2, INK)
			r(nil, -5, 0, 2, 2, INK)
			r(nil, -6, 2, 1, 1, RIM)
			r(nil, -4, 2, 2, 1, RIM)
			r(nil, 2, -1, 2, 2, INK)
			r(nil, 4, 0, 2, 2, INK)
			r(nil, 6, 2, 1, 1, RIM)
			r(nil, 4, 2, 2, 1, RIM)
		end
		-- the body, the ears, the eyes
		r(nil, -1, -2, 3, 4, INK)
		r(nil, -1, -3, 1, 1, INK)
		r(nil, 1, -3, 1, 1, INK)
		r(nil, 0, -1, 2, 1, "#ff5a6a")
	end

	-- A drop of blood on its way back: bright at its head, a bead of a tail curving after it.
	M.drawBlood = function(self, ctx, x, y, vx, vy, t)
		local sp
		do
			local _t1 = JS.hypot((vx or 0/0), (vy or 0/0))
			sp = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local ux = (vx or 0/0) / sp
		local uy = (vy or 0/0) / sp
		M.lit(nil, ctx, function(_)
				for i = 1, 6 do
					ctx.globalAlpha = (1 - i / 7) * 0.85
					ctx.fillStyle = (if i < 3 then "#ff5a6a" else "#b01828")
					ctx:fillRect(math.floor((x or 0/0) - ux * i * 2 + 0.5), math.floor((y or 0/0) - uy * i * 2 + 0.5), 1, 1)
				end
			end)
		ctx.fillStyle = "#8a0a1c"
		ctx:fillRect(math.floor((x or 0/0) + 0.5) - 1, math.floor((y or 0/0) + 0.5) - 1, 3, 3)
		ctx.fillStyle = "#ff3a4a"
		ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5) - 1, 1, 3)
		ctx:fillRect(math.floor((x or 0/0) + 0.5) - 1, math.floor((y or 0/0) + 0.5), 3, 1)
		ctx.fillStyle = "#ffd0d4"
		ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5), 1, 1)
	end

	-- The calling of them: a blood-red moon behind the caster, a ring of pixels drawing in, wings starting up out of it.
	M.drawBatCast = function(self, ctx, x, y, k, t)
		local r = 8 + 18 * (M.ease(nil, k) or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, x, y, r * 1.8, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 40, 60, " .. JS.str(0.2 + (k or 0/0) * 0.3) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(120, 0, 30, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.fillStyle = "#d0142c"
				M_arena_pixfx.pixArc(nil, ctx, x, y, r, r, 0, 0, 6.283185307179586)
				ctx.fillStyle = "#ff6a7a"
				M_arena_pixfx.pixArc(nil, ctx, x, y, r - 3, r - 3, 0, (t or 0/0) * 3, (t or 0/0) * 3 + 2)
				M_arena_pixfx.pixArc(nil, ctx, x, y, r - 3, r - 3, 0, (t or 0/0) * 3 + 3.14, (t or 0/0) * 3 + 5.14)
				for i = 0, 13 do
					local a = i / 14 * 6.28 - (t or 0/0)
					local d = r + 10 * (1 - (k or 0/0))
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ff4a5a" else "#ffc8cc")
					ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * d or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin(a) * d or 0/0) + 0.5), 1, 1)
				end
			end)
	end

	-- A hexagon of pixels round (x, y), r across, turned by a.
	M.hexLine = function(self, ctx, x, y, r, a)
		for i = 0, 5 do
			local a0 = (a or 0/0) + i * 3.141592653589793 / 3
			local a1 = (a0 or 0/0) + 1.0471975511965976
			M_arena_pixfx.pixLine(nil, ctx, (x or 0/0) + math.cos((a0 or 0/0)) * (r or 0/0), (y or 0/0) + math.sin((a0 or 0/0)) * (r or 0/0), (x or 0/0) + math.cos((a1 or 0/0)) * (r or 0/0), (y or 0/0) + math.sin((a1 or 0/0)) * (r or 0/0))
		end
	end

	-- The hack going on: threads of it from the hand (x0, y0) out to them (x1, y1), drawing tighter as it takes - one bright,
	-- two fainter strung either side like silk - pulses of light running along them into them, bits of it flaking off; a
	-- ring of hexes at the hand; on them, a hexagon turning, brackets closing in, the hack's progress going round, and how far.
	-- k: 0 .. 1 of the hack.
	M.drawStealTether = function(self, ctx, x0, y0, x1, y1, k, t, seed, textY)
		if textY == nil then
			textY = (y1 or 0/0) - 30
		end
		local tick = math.floor((t or 0/0) * 24)
		local d
		do
			local _t1 = JS.hypot((x1 or 0/0) - (x0 or 0/0), (y1 or 0/0) - (y0 or 0/0))
			d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local ux = ((x1 or 0/0) - (x0 or 0/0)) / d
		local uy = ((y1 or 0/0) - (y0 or 0/0)) / d
		local nx = -uy
		local ny = ux
		M_arena_pixfx.glowAt(nil, ctx, x1, y1, 26 + (k or 0/0) * 18, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 90, 220, " .. JS.str(0.22 + (k or 0/0) * 0.3) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(160, 60, 255, 0)", length = 2})), length = 2}))
		M_arena_pixfx.glowAt(nil, ctx, x0, y0, 14, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 110, 230, 0.4)", length = 2}), (JS.arr({[0] = 1, "rgba(160, 60, 255, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				-- the threads: hanging slack at first, drawn tight as it takes
				local sag = (1 - (k or 0/0)) * 16 + 2
				do
					for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0, M.STEAL.hot, 1, length = 3}), JS.arr({[0] = (-5) * (1 - (k or 0/0)) - 1, M.STEAL.mid, 0.6, length = 3}), (JS.arr({[0] = 5 * (1 - (k or 0/0)) + 1, M.STEAL.mid, 0.6, length = 3})), length = 3}), -1 do
						local off, col, a = _v[0], _v[1], _v[2]
						local pt = function(_, q)
								local w = math.sin((q or 0/0) * 3.141592653589793)
								local j = (if (M.hash(nil, tick, math.floor((q or 0/0) * 9), JS.add(seed, off)) or 0/0) < 0.12 then ((M.hash(nil, tick, 3, seed) or 0/0) - 0.5) * 4 else 0)
								return JS.arr({[0] = ((x0 or 0/0) + ((x1 or 0/0) - (x0 or 0/0)) * (q or 0/0) or 0/0) + nx * ((off or 0/0) * w + j), (((y0 or 0/0) + ((y1 or 0/0) - (y0 or 0/0)) * (q or 0/0) or 0/0) + ny * ((off or 0/0) * w + j) or 0/0) + sag * w, length = 2})
							end
						ctx.globalAlpha = a
						ctx.fillStyle = col
						local px, py
						do
							local _t1 = pt(nil, 0)
							px = _t1[0]
							py = _t1[1]
						end
						local n = math.max(6, math.ceil(d / 6))
						do
							for i = 1, n do
								local qx, qy
								do
									local _t2 = pt(nil, i / n)
									qx = _t2[0]
									qy = _t2[1]
								end
								M_arena_pixfx.pixLine(nil, ctx, px, py, qx, qy)
								if off == 0 then
									M_arena_pixfx.pixLine(nil, ctx, px, (py or 0/0) + 1, qx, (qy or 0/0) + 1)
								end
								px = qx
								py = qy
							end
						end
						-- pulses running along it, into them
						if off == 0 then
							do
								for i = 0, 5 do
									local q = math.fmod((t or 0/0) * 1.6 + i / 6, 1)
									local qx, qy
									do
										local _t2 = pt(nil, q)
										qx = _t2[0]
										qy = _t2[1]
									end
									ctx.globalAlpha = 1
									ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.STEAL.white else M.STEAL.cyan)
									ctx:fillRect(math.floor((qx or 0/0) + 0.5) - 1, math.floor((qy or 0/0) + 0.5) - 1, 3, 2)
								end
							end
						end
					end
				end
				-- bits flaking off it
				for i = 0, 9 do
					local q = M.hash(nil, i, 1, seed)
					local ph = math.fmod(((t or 0/0) * 1.3 + (M.hash(nil, i, 2, seed) or 0/0) or 0/0), 1)
					local w = math.sin((q or 0/0) * 3.141592653589793)
					ctx.globalAlpha = (1 - ph) * 0.8
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.STEAL.hot else M.STEAL.cyan)
					ctx:fillRect(math.floor((((x0 or 0/0) + ((x1 or 0/0) - (x0 or 0/0)) * (q or 0/0) or 0/0) + nx * (ph * 8 - 4) or 0/0) + 0.5), math.floor((((y0 or 0/0) + ((y1 or 0/0) - (y0 or 0/0)) * (q or 0/0) or 0/0) + sag * w or 0/0) - ph * 10 + 0.5), 1, 1)
				end
				-- the hand: hexes going round it
				ctx.globalAlpha = 0.9
				ctx.fillStyle = M.STEAL.hot
				for i = 0, 5 do
					local a = (t or 0/0) * 4 + i * 3.141592653589793 / 3
					ctx:fillRect(math.floor(((x0 or 0/0) + math.cos(a) * 6 or 0/0) + 0.5), math.floor(((y0 or 0/0) + math.sin(a) * 6 or 0/0) + 0.5), 1, 1)
				end
				-- on them: the hexagon, the brackets closing in, the progress going round
				ctx.globalAlpha = 1
				ctx.fillStyle = M.STEAL.mid
				M.hexLine(nil, ctx, x1, y1, 14 - (k or 0/0) * 3, (t or 0/0) * 2)
				ctx.fillStyle = M.STEAL.hot
				M.hexLine(nil, ctx, x1, y1, 9, -(t or 0/0) * 3)
				local B = 20 - (k or 0/0) * 6
				local L = 5
				ctx.fillStyle = M.STEAL.white
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -1, -1, length = 2}), JS.arr({[0] = 1, -1, length = 2}), JS.arr({[0] = 1, 1, length = 2}), (JS.arr({[0] = -1, 1, length = 2})), length = 4}), -1 do
					local sx, sy = _v[0], _v[1]
					M_arena_pixfx.pixLine(nil, ctx, (x1 or 0/0) + (sx or 0/0) * B, (y1 or 0/0) + (sy or 0/0) * B, (x1 or 0/0) + (sx or 0/0) * (B - L), (y1 or 0/0) + (sy or 0/0) * B)
					M_arena_pixfx.pixLine(nil, ctx, (x1 or 0/0) + (sx or 0/0) * B, (y1 or 0/0) + (sy or 0/0) * B, (x1 or 0/0) + (sx or 0/0) * B, (y1 or 0/0) + (sy or 0/0) * (B - L))
				end
				ctx.fillStyle = M.STEAL.cyan
				M_arena_pixfx.pixArc(nil, ctx, x1, y1, 17, 17, 0, -1.5707963267948966, (-1.5707963267948966) + (k or 0/0) * 3.141592653589793 * 2)
			end)
		local pct = "HACKING " .. JS.str(math.floor((k or 0/0) * 100 + 0.5)) .. "%"
		M_ui_font.drawText(nil, ctx, pct, math.floor((x1 or 0/0) - (M_ui_font.textWidth(nil, pct) or 0/0) / 2 + 0.5), math.floor((textY or 0/0) + 0.5), 1, (if math.fmod(tick, 6) == 0 then M.STEAL.cyan else M.STEAL.hot), "#12041a")
	end

	-- On someone the skill thief could hack, round (x, y) their chest: brackets, a hexagon turning in them. The one Q would
	-- go for now (picked) bright, the hexagon double and brackets in white, pulsing; the rest faint. Cooling down, all faint.
	M.drawStealMark = function(self, ctx, x, y, picked, ready, t)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local on = (if picked and picked ~= 0 and picked ~= "" and picked == picked then ready else picked)
		local pulse = 0.5 + 0.5 * math.sin((t or 0/0) * 7)
		if on and on ~= 0 and on ~= "" then
			M_arena_pixfx.glowAt(nil, ctx, X, Y, 22, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 90, 220, " .. JS.str(0.16 + pulse * 0.12) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(160, 60, 255, 0)", length = 2})), length = 2}))
		end
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = (if on and on ~= 0 and on ~= "" then 1 else (if ready and ready ~= 0 and ready ~= "" then 0.55 else 0.3))
				local B = (if on and on ~= 0 and on ~= "" then 15 - pulse else 15)
				local L = (if on and on ~= 0 and on ~= "" then 5 else 3)
				ctx.fillStyle = (if on and on ~= 0 and on ~= "" then M.STEAL.white else M.STEAL.mid)
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -1, -1, length = 2}), JS.arr({[0] = 1, -1, length = 2}), JS.arr({[0] = 1, 1, length = 2}), (JS.arr({[0] = -1, 1, length = 2})), length = 4}), -1 do
					local sx, sy = _v[0], _v[1]
					M_arena_pixfx.pixLine(nil, ctx, X + (sx or 0/0) * B, Y + (sy or 0/0) * B, X + (sx or 0/0) * (B - L), Y + (sy or 0/0) * B)
					M_arena_pixfx.pixLine(nil, ctx, X + (sx or 0/0) * B, Y + (sy or 0/0) * B, X + (sx or 0/0) * B, Y + (sy or 0/0) * (B - L))
				end
				ctx.fillStyle = (if on and on ~= 0 and on ~= "" then M.STEAL.hot else M.STEAL.mid)
				M.hexLine(nil, ctx, X, Y, (if on and on ~= 0 and on ~= "" then 9 else 7), (t or 0/0) * (if on and on ~= 0 and on ~= "" then 2.4 else 1))
				if on and on ~= 0 and on ~= "" then
					ctx.fillStyle = M.STEAL.cyan
					M.hexLine(nil, ctx, X, Y, 5, -(t or 0/0) * 3)
				end
			end)
	end

	-- It's taken: on them, hexagons bursting out, glitched bars of colour, and a stream of what was theirs pouring back along
	-- the line to (x0, y0) - the thief. k: 0 .. 1 of it.
	M.drawStealBurst = function(self, ctx, x, y, x0, y0, k, seed)
		local e = M.ease(nil, k)
		local tick = math.floor((k or 0/0) * 30)
		M_arena_pixfx.glowAt(nil, ctx, x, y, 60 * (1 - (k or 0/0)) + 12, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 100, 230, " .. JS.str(0.7 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(120, 40, 255, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 1 - (k or 0/0)
				ctx.fillStyle = M.STEAL.white
				M.hexLine(nil, ctx, x, y, 6 + (e or 0/0) * 40, seed)
				ctx.fillStyle = M.STEAL.hot
				M.hexLine(nil, ctx, x, y, 4 + (e or 0/0) * 26, (seed or 0/0) + 0.5)
				ctx.fillStyle = M.STEAL.cyan
				M.hexLine(nil, ctx, x, y, 2 + (e or 0/0) * 14, (seed or 0/0) + 1)
				-- glitched bars
				for i = 0, 8 do
					local on = M.there(nil, (M.flow(nil, i, (k or 0/0) * 14, seed) or 0/0) - 0.25)
					if (on or 0/0) <= 0 then
						continue
					end
					ctx.globalAlpha = (1 - (k or 0/0)) * (on or 0/0)
					ctx.fillStyle = (if math.fmod(i, 3) == 0 then M.STEAL.cyan else (if math.fmod(i, 3) == 1 then M.STEAL.hot else M.STEAL.white))
					ctx:fillRect(math.floor(((x or 0/0) + ((M.hash(nil, i, 1, seed) or 0/0) - 0.5) * 34 * (0.5 + (e or 0/0) or 0/0) or 0/0) + 0.5), math.floor(((y or 0/0) + ((M.hash(nil, i, 2, seed) or 0/0) - 0.5) * 30 or 0/0) + 0.5), math.floor(4 + (M.hash(nil, i, 3, seed) or 0/0) * 14 + 0.5), 1)
				end
				ctx.globalAlpha = 1 - (k or 0/0)
				-- the stream home
				for i = 0, 15 do
					local q = math.min(1, (e or 0/0) * 1.4 - i / 16 * 0.5)
					if q <= 0 then
						continue
					end
					local px = (x or 0/0) + ((x0 or 0/0) - (x or 0/0)) * q
					local py = ((y or 0/0) + ((y0 or 0/0) - (y or 0/0)) * q or 0/0) - math.sin(q * 3.141592653589793) * 12 + ((M.hash(nil, i, 4, seed) or 0/0) - 0.5) * 6
					ctx.globalAlpha = (1 - q * 0.6) * math.min(1, (1 - (k or 0/0)) * 4)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.STEAL.hot else M.STEAL.white)
					ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor(py + 0.5), 2, 2)
				end
			end)
	end

	-- The skill just taken, over the thief's head (top at (x, y), clear of the name): its name, in its colour, a glitch of
	-- it beside it. k: seconds since. And for as long as it's held unused, a few motes of the thief's colour going round
	-- the head (headY).
	M.drawStolen = function(self, ctx, x, y, name, color, k, t, headY)
		if (k or 0/0) < 1.8 then
			local a = math.min(1, (1.8 - (k or 0/0)) / 0.4)
			local rise = math.min(1, (k or 0/0) / 0.2) * 3
			local text = "STOLEN: " .. JS.str(name)
			local tx = math.floor((x or 0/0) - (M_ui_font.textWidth(nil, text) or 0/0) / 2 + 0.5)
			local ty = math.floor(((y or 0/0) + 3 or 0/0) - rise + 0.5)
			ctx:save()
			ctx.globalAlpha = a
			if math.fmod(math.floor((t or 0/0) * 18), 4) == 0 then
				M_ui_font.drawText(nil, ctx, text, tx + 1, ty, 1, M.STEAL.cyan, nil)
			end
			M_ui_font.drawText(nil, ctx, text, tx, ty, 1, (if color ~= nil then color else M.STEAL.hot), "#12041a")
			ctx:restore()
		end
		M.lit(nil, ctx, function(_)
				for i = 0, 4 do
					local a = (t or 0/0) * 2.6 + i * 3.141592653589793 * 2 / 5
					ctx.globalAlpha = 0.5 + 0.5 * math.sin((t or 0/0) * 5 + i)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then M.STEAL.hot else M.STEAL.cyan)
					ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * 11 or 0/0) + 0.5), math.floor(((headY or 0/0) + math.sin(a) * 3 or 0/0) + 0.5), 1, 1)
				end
			end)
	end

	-- ---------- chidori ----------
	-- One crack of lightning out of (x, y) along a: a few jagged steps, now and then a fork off it. Two passes - a wide
	-- blue one under, a thin white one over - so it burns. (Same seed, same shape: it's redrawn many times a second anyway.)
	M.zap = function(self, ctx, x, y, a, len, seed, steps, fork)
		if steps == nil then
			steps = 5
		end
		if fork == nil then
			fork = true
		end
		local pts = JS.arr({[0] = JS.arr({[0] = x, y, length = 2}), length = 1})
		local px = x
		local py = y
		local b = a
		for i = 1, (steps or 0/0) do
			b = (a or 0/0) + ((M.hash(nil, seed, i, 1) or 0/0) - 0.5) * 1.4
			px = (px or 0/0) + math.cos((b or 0/0)) * ((len or 0/0) / (steps or 0/0))
			py = (py or 0/0) + math.sin((b or 0/0)) * ((len or 0/0) / (steps or 0/0))
			pts:push(JS.arr({[0] = px, py, length = 2}))
		end
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "#2a62ff", 1, 0, length = 3}), JS.arr({[0] = "#2a62ff", 0, 1, length = 3}), (JS.arr({[0] = "#9fe6ff", 0, 0, length = 3})), length = 3}), -1 do
			local col, ox, oy = _v[0], _v[1], _v[2]
			ctx.fillStyle = col
			for i = 1, pts.length - 1 do
				M_arena_pixfx.pixLine(nil, ctx, JS.add(pts[i - 1][0], ox), JS.add(pts[i - 1][1], oy), JS.add(pts[i][0], ox), JS.add(pts[i][1], oy))
			end
		end
		ctx.fillStyle = "#ffffff"
		for i = 1, math.min(3, pts.length) - 1e-9 do
			M_arena_pixfx.pixLine(nil, ctx, pts[i - 1][0], pts[i - 1][1], pts[i][0], pts[i][1])
		end
		if fork then
			for i = 2, pts.length - 1 - 1e-9 do
				if (M.hash(nil, seed, i, 3) or 0/0) < 0.35 then
					M.zap(nil, ctx, pts[i][0], pts[i][1], (b or 0/0) + ((M.hash(nil, seed, i, 4) or 0/0) - 0.5) * 2, (len or 0/0) * 0.38, (seed or 0/0) * 7 + i, 2, false)
				end
			end
		end
	end

	-- Chidori, in the hand at (x, y): a white-hot knot crackling with forks of lightning, flickering chirps of light round it,
	-- bolts cracking down to the floor (feetY) beside it, and a ribbon of it dragged out behind along `trail` as it runs.
	-- k: how far it's gathered (0 .. 1); charge: still gathering - streaks of it pulled in from all round.
	M.drawChidori = function(self, ctx, x, y, k, t, charge, trail, feetY, dash)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local tick = math.floor((t or 0/0) * 28)
		local flick = 0.8 + 0.2 * (M.hash(nil, tick, 1, 9) or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, (18 + 30 * (k or 0/0)) * flick * (if dash and dash ~= 0 and dash ~= "" then 1.4 else 1), JS.arr({[0] = JS.arr({[0] = 0, "rgba(200, 240, 255, " .. JS.str(0.6 * (k or 0/0)) .. ")", length = 2}), JS.arr({[0] = 0.35, "rgba(90, 170, 255, " .. JS.str(0.3 * (k or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 90, 255, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				-- dragged out behind it: a jagged ribbon along where the hand's been
				for i = 1, (JS.len(trail) or 0/0) - 1 do
					local a = trail[i - 1]
					local b = trail[i]
					local j = ((M.hash(nil, tick, i, 6) or 0/0) - 0.5) * 5
					local q = 1 - i / (JS.len(trail) or 0/0)
					ctx.globalAlpha = q
					ctx.fillStyle = (if i < 3 then "#ffffff" else (if JS.truthy(math.fmod(i, 2)) then "#9fe6ff" else "#4a8aff"))
					M_arena_pixfx.pixLine(nil, ctx, a.x, a.y, b.x, (b.y or 0/0) + j)
					if math.fmod(i, 3) == 0 then
						ctx.fillStyle = "#2a62ff"
						M_arena_pixfx.pixLine(nil, ctx, a.x, (a.y or 0/0) + 1, b.x, ((b.y or 0/0) + 1 or 0/0) - j)
					end
				end
				ctx.globalAlpha = 1
				-- gathering: streaks pulled in from all round
				if charge and charge ~= 0 and charge ~= "" then
					for i = 0, 13 do
						local a = (M.hash(nil, i, 2, 9) or 0/0) * 6.28
						local ph = math.fmod(((t or 0/0) * 2.6 + (M.hash(nil, i, 3, 9) or 0/0) or 0/0), 1)
						local d = (1 - ph) * 34 + 3
						ctx.globalAlpha = ph
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#9fe6ff" else "#ffffff")
						M_arena_pixfx.pixLine(nil, ctx, X + math.cos(a) * d, Y + math.sin(a) * d, X + math.cos(a) * (d + 5), Y + math.sin(a) * (d + 5))
					end
				end
				ctx.globalAlpha = 1
				-- the forks
				local n = (if charge and charge ~= 0 and charge ~= "" then 3 + math.floor(7 * (k or 0/0) + 0.5) else (if dash and dash ~= 0 and dash ~= "" then 14 else 11))
				for i = 0, n - 1e-9 do
					local a = (M.hash(nil, tick, i, 3) or 0/0) * 6.28
					local len = (7 + (M.hash(nil, tick, i, 4) or 0/0) * 17) * (k or 0/0) * (if dash and dash ~= 0 and dash ~= "" then 1.5 else 1)
					ctx.globalAlpha = 0.6 + 0.4 * (M.hash(nil, tick, i, 5) or 0/0)
					M.zap(nil, ctx, X, Y, a, len, tick * 13 + i, 4, true)
				end
				ctx.globalAlpha = 1
				-- a bolt cracking down to the floor
				if not (charge and charge ~= 0 and charge ~= "") and (feetY or 0/0) - Y < 34 and (M.hash(nil, tick, 7, 7) or 0/0) < 0.45 then
					local fx = X + ((M.hash(nil, tick, 8, 7) or 0/0) - 0.5) * 22
					M.zap(nil, ctx, X, Y, math.atan2((feetY or 0/0) - Y, fx - X), JS.hypot((feetY or 0/0) - Y, fx - X), tick * 5 + 1, 3, false)
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(math.floor(fx + 0.5) - 2, math.floor((feetY or 0/0) + 0.5) - 1, 5, 1)
					ctx.fillStyle = "#9fe6ff"
					for i = 0, 3 do
						ctx:fillRect(math.floor(fx + ((M.hash(nil, tick, i, 8) or 0/0) - 0.5) * 10 + 0.5), math.floor((feetY or 0/0) + 0.5) - 2 - math.floor((M.hash(nil, tick, i, 9) or 0/0) * 4 + 0.5), 1, 1)
					end
				end
				-- the chirping: points of light winking in and out round it
				for i = 0, 15 do
					local a = (M.hash(nil, i, JS.sar(tick, 1), 5) or 0/0) * 6.28
					local r = (4 + (M.hash(nil, i, JS.sar(tick, 1), 6) or 0/0) * 13) * (k or 0/0)
					ctx.globalAlpha = M.hash(nil, i, tick, 7)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ffffff" else "#bfefff")
					ctx:fillRect(math.floor(X + math.cos(a) * r + 0.5), math.floor(Y + math.sin(a) * r + 0.5), 1, 1)
				end
				ctx.globalAlpha = 1
				-- the knot itself
				local r = 2 + 2.5 * (k or 0/0)
				ctx.fillStyle = "#4a8aff"
				M_arena_pixfx.pixArc(nil, ctx, X, Y, r + 1, r + 1, 0, 0, 6.283185307179586)
				ctx.fillStyle = "#bfefff"
				M_arena_pixfx.pixArc(nil, ctx, X, Y, r, r, 0, 0, 6.283185307179586)
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(X - 1, Y - 1, 3, 3)
				ctx:fillRect(X - 2, Y, 5, 1)
				ctx:fillRect(X, Y - 2, 1, 5)
			end)
	end

	-- One spike of lightning from (x, y) along a: a long thin blade, len long and w wide at the root, its two edges jagged
	-- with a notch or two so it's lightning, not glass. Filled pixel by pixel: dark blue at the edges, pale through it,
	-- white down the spine.
	M.spike = function(self, ctx, x, y, a, len, w, seed, tick)
		if (len or 0/0) < 2 then
			return
		end
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local nx = -uy
		local ny = ux
		-- the outline in its own frame (along, across): root, jagged edge out to the point, back down the other edge
		local j = function(_, i, s) return ((M.hash(nil, seed, i, (s or 0/0) + math.fmod((tick or 0/0), 3)) or 0/0) - 0.5) * (w or 0/0) * 0.7 end
		local edge = function(_, sgn)
				return JS.arr({[0] = JS.arr({[0] = 0, ((sgn or 0/0) * (w or 0/0)), length = 2}), JS.arr({[0] = 0.32, ((sgn or 0/0) * ((w or 0/0) * 0.62 + (j(nil, 1, sgn) or 0/0) or 0/0)), length = 2}), JS.arr({[0] = 0.38, (sgn or 0/0) * (w or 0/0) * 0.95, length = 2}), JS.arr({[0] = 0.66, ((sgn or 0/0) * ((w or 0/0) * 0.32 + (j(nil, 2, sgn) or 0/0) * 0.5)), length = 2}), (JS.arr({[0] = 0.71, (sgn or 0/0) * (w or 0/0) * 0.55, length = 2})), length = 5})
			end
		local outline = JS.concat(edge(nil, 1), JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), length = 1}), edge(nil, -1):reverse()):map(function(_, _p1)
				local q, o = _p1[0], _p1[1]
				return JS.arr({[0] = (q or 0/0) * (len or 0/0), o, length = 2})
			end)
		local inside = function(_, p, o)
				local c = false
				do
					local i = 0
					local k = outline.length - 1
					while i < outline.length do
						do
							local pi, oi
							do
								local _t1 = outline[i]
								pi = _t1[0]
								oi = _t1[1]
							end
							local pk, ok
							do
								local _t2 = outline[k]
								pk = _t2[0]
								ok = _t2[1]
							end
							if ((oi or 0/0) > (o or 0/0)) ~= ((ok or 0/0) > (o or 0/0)) and (p or 0/0) < (((pk or 0/0) - (pi or 0/0)) * ((o or 0/0) - (oi or 0/0)) / ((ok or 0/0) - (oi or 0/0)) + (pi or 0/0) or 0/0) then
								c = not c
							end
						end
						do
							local _t3 = i
							i = _t3 + 1
							k = _t3
						end
					end
				end
				return c
			end
		local R_ = math.ceil(((JS.add(len, w) or 0/0) + 2 or 0/0))
		for dy = -R_, R_ do
			for dx = -R_, R_ do
				local p = dx * ux + dy * uy
				local o = dx * nx + dy * ny
				if p < (-1) or p > ((len or 0/0) + 1 or 0/0) or math.abs(o) > ((w or 0/0) + 1 or 0/0) or not inside(nil, p, o) then
					continue
				end
				local half = math.abs(o) / math.max(1, (w or 0/0) * (1 - p / (len or 0/0) * 0.9))
				ctx.fillStyle = (if math.abs(o) < 0.8 then "#ffffff" else (if half > 0.7 then "#2a62ff" else (if half > 0.4 then "#7ac8ff" else "#d8f4ff")))
				ctx:fillRect(math.floor((x or 0/0) + 0.5) + dx, math.floor((y or 0/0) + 0.5) + dy, 1, 1)
			end
		end
	end

	-- The moment it goes in, the hand at (x, y) inside them, along a. k: 0 .. 1 of the moment. First a white flash and lines
	-- of speed bursting out round it; then sharp spikes of lightning bursting out of their back, a few smaller ones back
	-- out where it went in, sparks streaming off them the way it's going.
	M.drawChidoriStab = function(self, ctx, x, y, a, k, t, seed)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local tick = math.floor((t or 0/0) * 30)
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local hit = math.max(0, 1 - (k or 0/0) / 0.22)
		local grow = M.ease(nil, math.min(1, (k or 0/0) / 0.16))
		local fade = (if (k or 0/0) > 0.82 then (1 - (k or 0/0)) / 0.18 else 1)
		M_arena_pixfx.glowAt(nil, ctx, X + ux * 24, Y + uy * 24, 34 + hit * 22, JS.arr({[0] = JS.arr({[0] = 0, "rgba(170, 225, 255, " .. JS.str(0.28 + hit * 0.3) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(70, 140, 255, " .. JS.str(0.14 * fade) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 90, 255, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				-- the burst of it going in: speed lines all round, a flash
				if hit > 0 then
					for i = 0, 27 do
						local b = i / 28 * 6.28 + (M.hash(nil, i, 1, seed) or 0/0) * 0.2
						local r0 = 12 + (M.hash(nil, i, 2, seed) or 0/0) * 10 + (1 - hit) * 20
						local len = 14 + (M.hash(nil, i, 3, seed) or 0/0) * 34
						ctx.globalAlpha = hit * (if JS.truthy(math.fmod(i, 3)) then 0.7 else 1)
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 4)) then "#bfefff" else "#ffffff")
						M_arena_pixfx.pixLine(nil, ctx, X + math.cos(b) * r0, Y + math.sin(b) * r0, X + math.cos(b) * (r0 + len), Y + math.sin(b) * (r0 + len))
					end
					ctx.globalAlpha = hit
					ctx.fillStyle = "#ffffff"
					local r = math.floor(4 + (1 - hit) * 10 + 0.5)
					M_arena_pixfx.pixArc(nil, ctx, X, Y, r, r, 0, 0, 6.283185307179586)
					if hit > 0.6 then
						ctx:fillRect(X - 2, Y - 2, 5, 5)
					end
				end
				-- out of their back: a burst of spikes of lightning, sharp as glass - the longest straight on, the rest fanned out
				-- round it - each a jagged blade, white down its spine, shivering in length as it crackles
				local L = 40 + 16 * (grow or 0/0)
				ctx.globalAlpha = fade
				for i = 0, 6 do
					local side = (if i == 0 then 0 else (if JS.truthy(math.fmod(i, 2)) then 1 else -1) * math.ceil(i / 2))
					local b = (a or 0/0) + side * (0.34 + (M.hash(nil, i, 1, seed) or 0/0) * 0.12)
					local len = L * (grow or 0/0) * (if i == 0 then 1 else 0.72 - math.abs(side) * 0.13 + (M.hash(nil, i, 2, seed) or 0/0) * 0.12) * (0.9 + 0.1 * (M.hash(nil, tick, i, seed) or 0/0))
					local w = (if i == 0 then 6 else 4.5 - math.abs(side) * 0.6) * (0.85 + 0.15 * (grow or 0/0))
					M.spike(nil, ctx, X + ux * 6, Y + uy * 6, b, len, w, (seed or 0/0) * 3 + i, tick)
				end
				-- smaller ones the other way, out of where it went in
				for i = 0, 2 do
					local b = ((a or 0/0) + 3.141592653589793 or 0/0) + (i - 1) * 0.55
					M.spike(nil, ctx, X, Y, b, (10 + (M.hash(nil, i, 3, seed) or 0/0) * 6) * (grow or 0/0), 3, (seed or 0/0) * 5 + i, tick)
				end
				-- sparks streaming off it
				for i = 0, 15 do
					local ph = math.fmod(((k or 0/0) * 3 + (M.hash(nil, i, 4, seed) or 0/0) or 0/0), 1)
					local q = M.hash(nil, i, 5, seed)
					local d = L * (q or 0/0) + ph * 30
					local side = ((M.hash(nil, i, 6, seed) or 0/0) - 0.5) * 16 * ph
					ctx.globalAlpha = fade * (1 - ph)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#9fe6ff" else "#ffffff")
					ctx:fillRect(math.floor(X + ux * d - uy * side + 0.5), math.floor(Y + uy * d + ux * side + ph * ph * 6 + 0.5), 1, 1)
				end
			end)
	end

	-- Someone with it through them: their body lit up and jolting, blue-white, with sparks jumping across it.
	-- paint: (tint, rgb) -> their own 64 px canvas, feet at (32, 50).
	M.drawShocked = function(self, ctx, x, y, t, k, paint)
		-- (every other frame: a blue outline of them jolted a pixel aside - the body itself still seen through it)
		local tick = math.floor((t or 0/0) * 30)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local jx = math.floor(((M.hash(nil, tick, 1, 3) or 0/0) - 0.5) * 4 + 0.5)
		if math.fmod(tick, 2) == 0 then
			local c
			do
				local _t1 = JS.iterable(paint(nil, 1, "110, 190, 255"))
				c = _t1[0]
			end
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			ctx.globalAlpha = 0.42 * (if (k or 0/0) > 0.82 then (1 - (k or 0/0)) / 0.18 else 1)
			ctx:drawImage(c, X - 32 + jx, Y - 50)
			ctx:restore()
		end
		M.lit(nil, ctx, function(_)
				for i = 0, 3 do
					local sx = X + ((M.hash(nil, tick, i, 4) or 0/0) - 0.5) * 12
					local sy = Y - 4 - (M.hash(nil, tick, i, 5) or 0/0) * 22
					M.zap(nil, ctx, sx, sy, (M.hash(nil, tick, i, 6) or 0/0) * 6.28, 5 + (M.hash(nil, tick, i, 7) or 0/0) * 7, tick * 3 + i, 2, false)
				end
			end)
	end

	-- Driven through someone, at (x, y), along a: a white flash and a ring going out, lightning bursting out the far side of
	-- them in a fan, a little spat back the way it came, sparks. k: 0 .. 1 of it.
	M.drawChidoriHit = function(self, ctx, x, y, a, k, seed)
		local e = M.ease(nil, k)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local tick = math.floor((k or 0/0) * 18)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, 70 * (1 - (k or 0/0)) + 10, JS.arr({[0] = JS.arr({[0] = 0, "rgba(220, 245, 255, " .. JS.str(0.9 * (1 - (k or 0/0))) .. ")", length = 2}), JS.arr({[0] = 0.4, "rgba(90, 170, 255, " .. JS.str(0.45 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 90, 255, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 1 - (k or 0/0)
				ctx.fillStyle = "#ffffff"
				M_arena_pixfx.pixArc(nil, ctx, X, Y, 6 + (e or 0/0) * 44, 6 + (e or 0/0) * 44, 0, 0, 6.283185307179586)
				ctx.fillStyle = "#7ac8ff"
				M_arena_pixfx.pixArc(nil, ctx, X, Y, 4 + (e or 0/0) * 30, 3 + (e or 0/0) * 18, a, 0, 6.283185307179586)
				for i = 0, 7 do
					M.zap(nil, ctx, X, Y, (a or 0/0) + ((M.hash(nil, seed, i, 1) or 0/0) - 0.5) * 1.1, (26 + (M.hash(nil, seed, i, 2) or 0/0) * 44) * (0.5 + (e or 0/0) * 0.7), (seed or 0/0) * 3 + i * 11 + tick, 6, true)
				end
				for i = 0, 3 do
					M.zap(nil, ctx, X, Y, ((a or 0/0) + 3.141592653589793 or 0/0) + ((M.hash(nil, seed, i, 3) or 0/0) - 0.5) * 1.6, (10 + (M.hash(nil, seed, i, 4) or 0/0) * 14) * (0.5 + (e or 0/0) or 0/0), (seed or 0/0) * 5 + i + tick, 3, false)
				end
				for i = 0, 17 do
					local b = (a or 0/0) + ((M.hash(nil, seed, i, 5) or 0/0) - 0.5) * 2.4
					local d = 4 + (e or 0/0) * (20 + (M.hash(nil, seed, i, 6) or 0/0) * 40)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#9fe6ff" else "#ffffff")
					ctx:fillRect(math.floor(X + math.cos((b or 0/0)) * d + 0.5), math.floor(Y + math.sin((b or 0/0)) * d + (e or 0/0) * (e or 0/0) * 10 + 0.5), 2, 1)
				end
				if (k or 0/0) < 0.15 then
					ctx.globalAlpha = 1 - (k or 0/0) / 0.15
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(X - 9, Y - 9, 19, 19)
				end
			end)
	end

	-- ---------- wraith form ----------
	-- A blood sigil, standing behind the one in wraith form, round (x, y): two rings with runes running between them,
	-- turning, a pentagram turning the other way inside, a bat at each quarter.
	-- r: how big; k: how much of it there is (opening, going).
	M.bloodSigil = function(self, ctx, x, y, r, k, t)
		if (r or 0/0) < 3 then
			return
		end
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local flick = 0.85 + 0.15 * math.sin((t or 0/0) * 23) * math.sin((t or 0/0) * 7)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, (r or 0/0) * 1.7, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 30, 60, " .. JS.str(0.3 * (k or 0/0) * flick) .. ")", length = 2}), JS.arr({[0] = 0.6, "rgba(140, 0, 30, " .. JS.str(0.16 * (k or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 0, 20, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = (k or 0/0) * flick
				-- the rings
				ctx.fillStyle = "#ff3a4a"
				M_arena_pixfx.pixArc(nil, ctx, X, Y, r, r, 0, 0, 6.283185307179586)
				ctx.fillStyle = "#b01628"
				M_arena_pixfx.pixArc(nil, ctx, X, Y, (r or 0/0) - 3, (r or 0/0) - 3, 0, 0, 6.283185307179586)
				ctx.fillStyle = "#8a1024"
				M_arena_pixfx.pixArc(nil, ctx, X, Y, (r or 0/0) * 0.38, (r or 0/0) * 0.38, 0, 0, 6.283185307179586)
				-- runes between them, going round
				for i = 0, 15 do
					local a = (t or 0/0) * 0.6 + i * 3.141592653589793 / 8
					local rx = X + math.cos(a) * ((r or 0/0) - 1.5)
					local ry = Y + math.sin(a) * ((r or 0/0) - 1.5)
					local n = math.fmod(i, 4)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ff6a7a" else "#e01a34")
					if n == 0 then
						ctx:fillRect(math.floor(rx + 0.5), math.floor(ry + 0.5) - 1, 1, 2)
					elseif n == 1 then
						ctx:fillRect(math.floor(rx + 0.5) - 1, math.floor(ry + 0.5), 2, 1)
					else
						ctx:fillRect(math.floor(rx + 0.5), math.floor(ry + 0.5), 1, 1)
					end
				end
				-- the pentagram, the other way
				local pts = G.Array:from({length = 5}, function(_, __, i)
						local a = -(t or 0/0) * 0.8 - 1.5707963267948966 + (i or 0/0) * 3.141592653589793 * 2 / 5
						return JS.arr({[0] = X + math.cos(a) * ((r or 0/0) - 4), (Y + math.sin(a) * ((r or 0/0) - 4)), length = 2})
					end)
				ctx.fillStyle = "#ff2a40"
				do
					for i = 0, 4 do
						local ax, ay
						do
							local _t1 = pts[i]
							ax = _t1[0]
							ay = _t1[1]
						end
						local bx, by
						do
							local _t2 = pts[math.fmod(i + 2, 5)]
							bx = _t2[0]
							by = _t2[1]
						end
						M_arena_pixfx.pixLine(nil, ctx, ax, ay, bx, by)
					end
				end
				ctx.fillStyle = "#ffd0d6"
				for _, _v in JS.nextItem, pts, -1 do
					local px, py = _v[0], _v[1]
					ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor((py or 0/0) + 0.5), 1, 1)
				end
				-- a bat at each quarter, on the outer ring
				for q = 0, 3 do
					local a = (t or 0/0) * 0.6 + q * 3.141592653589793 / 2 + 0.7853981633974483
					local bx = math.floor(X + math.cos(a) * (r or 0/0) + 0.5)
					local by = math.floor(Y + math.sin(a) * (r or 0/0) + 0.5)
					local up = (if math.sin((t or 0/0) * 12 + q) > 0 then 1 else 0)
					ctx.fillStyle = "#1a0610"
					ctx:fillRect(bx - 1, by - 1, 3, 3)
					ctx.fillStyle = "#ff3a4a"
					ctx:fillRect(bx - 4, by - up, 3, 1)
					ctx:fillRect(bx + 2, by - up, 3, 1)
					ctx:fillRect(bx - 3, by + 1 - up, 1, 1)
					ctx:fillRect(bx + 3, by + 1 - up, 1, 1)
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(bx, by, 1, 1)
				end
				-- the heart of it: a slow pulse
				ctx.globalAlpha = (k or 0/0) * (0.5 + 0.5 * math.sin((t or 0/0) * 5))
				ctx.fillStyle = "#ff6a7a"
				ctx:fillRect(X - 1, Y, 3, 1)
				ctx:fillRect(X, Y - 1, 1, 3)
			end)
	end

	-- Wraith form: the body gone to black smoke with a red edge to it, coming apart towards the feet, smoke pouring off it
	-- and streaming behind, a blood sigil turning behind it, and the eyes. (x, y): the feet; eyeY: the eyes'
	-- height; paint(tint, rgb): the fighter on its own canvas (feet at 32, 50) washed in that colour.
	M.drawWraith = function(self, ctx, x, y, eyeY, f, age, left, t, vx, paint)
		local open = M.ease(nil, (age or 0/0) / 0.22)
		local k = (open or 0/0) * math.min(1, (left or 0/0) / 0.2)
		local run = math.max(-1, math.min(1, (vx or 0/0) / 160))
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local tick = math.floor((t or 0/0) * 24)
		M_arena_pixfx.glowAt(nil, ctx, X, Y - 16, 46, JS.arr({[0] = JS.arr({[0] = 0, "rgba(230, 20, 50, " .. JS.str(0.34 * k) .. ")", length = 2}), JS.arr({[0] = 0.5, "rgba(120, 6, 30, " .. JS.str(0.2 * k) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 0, 20, 0)", length = 2})), length = 3}))
		local shade = JS.arr({[0] = "#050204", "#12040a", "#240610", "#3e0914", "#6a0c1c", length = 5})
		ctx:save()
		-- the smoke behind: billowing up, thrown back the way it's come
		for i = 0, 53 do
			local ph = math.fmod(((t or 0/0) * (0.7 + (M.hash(nil, i, 1, 4) or 0/0) * 0.8) + (M.hash(nil, i, 2, 4) or 0/0) or 0/0), 1)
			local a = (M.hash(nil, i, 3, 4) or 0/0) * 6.28
			local size = math.ceil((1 - ph) * 3) + 1
			local px = X + math.cos(a) * (4 + (M.hash(nil, i, 4, 4) or 0/0) * 9) - run * ph * 26 + math.sin((t or 0/0) * 3 + i) * 2
			local py = Y - 1 - (M.hash(nil, i, 5, 4) or 0/0) * 26 - ph * 16
			ctx.globalAlpha = k * (1 - ph) * 0.95
			ctx.fillStyle = shade[math.fmod(i, 5)]
			ctx:fillRect(math.floor(px + 0.5), math.floor(py + 0.5), size, size)
		end
		-- the sigil, behind it all, a little behind the back
		M.bloodSigil(nil, ctx, X - (f or 0/0) * 3, Y - 19, 22 * (open or 0/0), k, t)
		-- the body, row by row: rippling, more and more towards the feet, where it comes apart. First in red, for the edge.
		local rows = function(_, c, ox, alpha)
				for r = 12, 51 do
					local low = math.max(0, (r - 22) / 28)
					local off = math.floor(math.sin(r * 0.55 + (t or 0/0) * 11) * (0.5 + low * 3) + 0.5) - math.floor(run * low * 3 + 0.5)
					local on = (if low > 0.55 then M.there(nil, (M.flow(nil, r, (t or 0/0) * 9, 6) or 0/0) - (low - 0.55) * 1.9 + 0.12) else 1)
					if (on or 0/0) <= 0 then
						continue
					end
					ctx.globalAlpha = (on or 0/0) * k * (alpha or 0/0) * (1 - math.max(0, low - 0.6))
					ctx:drawImage(c, 0, r, 64, 1, X - 32 + off + (ox or 0/0), Y - 50 + r, 64, 1)
				end
			end
		local red
		do
			local _t1 = JS.iterable(paint(nil, 0.97, "215, 18, 44"))
			red = _t1[0]
		end
		rows(nil, red, -1, 0.9)
		rows(nil, red, 1, 0.9)
		local dark
		do
			local _t2 = JS.iterable(paint(nil, 0.95, "10, 3, 6"))
			dark = _t2[0]
		end
		rows(nil, dark, 0, 1)
		-- smoke over it, drifting across the front
		for i = 0, 15 do
			local ph = math.fmod(((t or 0/0) * 0.9 + (M.hash(nil, i, 7, 4) or 0/0) or 0/0), 1)
			ctx.globalAlpha = k * math.sin(ph * 3.141592653589793) * 0.8
			ctx.fillStyle = shade[math.fmod(i, 3)]
			ctx:fillRect(math.floor(X + ((M.hash(nil, i, 8, 4) or 0/0) - 0.5) * 18 - run * ph * 8 + 0.5), math.floor(Y - 2 - ph * 18 - (M.hash(nil, i, 9, 4) or 0/0) * 6 + 0.5), 2 + math.fmod(i, 3), 2)
		end
		ctx:restore()
		M.lit(nil, ctx, function(_)
				-- the eyes: burning, with a thread of light off them
				local ey = math.floor((eyeY or 0/0) + 0.5) + 1
				ctx.globalAlpha = k
				for _, e in JS.nextItem, JS.arr({[0] = 2, 7, length = 2}), -1 do
					local ex = X + (f or 0/0) * (e or 0/0)
					ctx.fillStyle = "#ff1a34"
					ctx:fillRect(ex, ey - 1, 2, 2)
					ctx.fillStyle = "#ffffff"
					ctx:fillRect(ex, ey - 1, 1, 1)
				end
				for i = 1, 8 do
					ctx.globalAlpha = k * (1 - i / 9)
					ctx.fillStyle = "#ff2a40"
					ctx:fillRect(X + (f or 0/0) * 8 - (f or 0/0) * i * 2 - math.floor(run * i + 0.5), ey + math.floor(math.sin((t or 0/0) * 9 + i) * (i * 0.2) + 0.5) - math.floor(i * 0.25 + 0.5), 2, 1)
				end
				-- embers going up
				for i = 0, 17 do
					local ph = math.fmod(((t or 0/0) * (0.8 + (M.hash(nil, i, 10, 4) or 0/0) or 0/0) + (M.hash(nil, i, 11, 4) or 0/0) or 0/0), 1)
					ctx.globalAlpha = k * (1 - ph)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 4)) then "#ff2a40" else "#ffc0c0")
					ctx:fillRect(math.floor(X + ((M.hash(nil, i, 12, 4) or 0/0) - 0.5) * 30 + math.sin(ph * 9 + i) * 2 - run * ph * 18 + 0.5), math.floor(Y - (M.hash(nil, i, 13, 4) or 0/0) * 8 - ph * 44 + 0.5), 1, 1 + math.fmod(i, 2))
				end
				-- now and then a thread of red lightning through it
				if (M.hash(nil, JS.sar(tick, 1), 14, 4) or 0/0) < 0.14 then
					local a = (M.hash(nil, JS.sar(tick, 1), 15, 4) or 0/0) * 6.28
					local px = X
					local py = Y - 16
					ctx.globalAlpha = k * 0.85
					ctx.fillStyle = "#ff6a7a"
					for i = 1, 4 do
						local b = a + ((M.hash(nil, JS.sar(tick, 1), i, 16) or 0/0) - 0.5) * 1.1
						local nx = X + math.cos(b) * i * 6
						local ny = Y - 16 + math.sin(b) * i * 6
						M_arena_pixfx.pixLine(nil, ctx, px, py, nx, ny)
						px = nx
						py = ny
					end
				end
				-- going in: a ring and a flare
				if (age or 0/0) < 0.3 then
					local e = M.ease(nil, (age or 0/0) / 0.3)
					ctx.globalAlpha = 1 - (e or 0/0)
					ctx.fillStyle = "#ff4a5a"
					M_arena_pixfx.pixArc(nil, ctx, X, Y - 16, 8 + (e or 0/0) * 40, 8 + (e or 0/0) * 40, 0, 0, 6.283185307179586)
					ctx.fillStyle = "#ffffff"
					M_arena_pixfx.pixArc(nil, ctx, X, Y - 16, 4 + (e or 0/0) * 30, 4 + (e or 0/0) * 30, 0, 0, 6.283185307179586)
				end
			end)
	end

	-- The field: the katana's still at the hip and it's all in the air round the body - light going up off the ground, rings
	-- of it turning at three angles, a broken shell at its edge, motes drawn in to the heart, a thread of lightning now and
	-- then. Where a shot's met it, that part of the shell flares and throws out a star. All in pixels. (x, y): the chest.
	M.drawDeflectField = function(self, ctx, x, y, age, left, t, ripples)
		if ripples == nil then
			ripples = JS.arr({length = 0})
		end
		local grow = M.ease(nil, (age or 0/0) / 0.28)
		local R_ = 26 * (grow or 0/0)
		local fade = math.min(1, (left or 0/0) / 0.15)
		local feet = (y or 0/0) + 14
		if R_ < 2 then
			return
		end
		local breathe = 0.8 + 0.2 * math.sin((t or 0/0) * 6)
		M_arena_pixfx.glowAt(nil, ctx, x, (y or 0/0) - 2, R_ * 1.7, JS.arr({[0] = JS.arr({[0] = 0, "rgba(90, 255, 190, " .. JS.str(0.3 * fade * breathe) .. ")", length = 2}), JS.arr({[0] = 0.55, "rgba(40, 220, 150, " .. JS.str(0.16 * fade) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(20, 160, 110, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = fade
				-- going up off the ground, all round: the tall flames of it
				for i = 0, 33 do
					local a = (M.hash(nil, i, 1, 2) or 0/0) * 6.28
					local sp = 0.7 + (M.hash(nil, i, 2, 2) or 0/0) * 0.8
					local ph = math.fmod(((t or 0/0) * sp + (M.hash(nil, i, 3, 2) or 0/0) or 0/0), 1)
					local px = ((x or 0/0) + math.cos(a) * (9 + (M.hash(nil, i, 4, 2) or 0/0) * 9) or 0/0) + math.sin(ph * 8 + i) * 1.2
					local py = (feet or 0/0) - ph * (36 + (M.hash(nil, i, 5, 2) or 0/0) * 16)
					ctx.globalAlpha = fade * (1 - ph) * (if math.sin(a) > 0 then 1 else 0.45) * (grow or 0/0)
					ctx.fillStyle = (if ph < 0.25 then "#ffffff" else (if ph < 0.6 then "#7affd0" else "#22b880"))
					ctx:fillRect(math.floor((px or 0/0) + 0.5), math.floor(py + 0.5), 1, (if ph < 0.5 then 3 else 2))
				end
				-- the rings: arcs of pixels turning, each with a bright runner
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0.5, 0.42, 3.4, 3, "#a8ffe0", length = 5}), JS.arr({[0] = -0.5, 0.42, -2.7, 3, "#5af0b8", length = 5}), (JS.arr({[0] = 0, 0.28, 4.3, 4, "#d8fff0", length = 5})), length = 3}), -1 do
					local tilt, ry, speed, parts, col = _v[0], _v[1], _v[2], _v[3], _v[4]
					for i = 0, (parts or 0/0) - 1e-9 do
						local a0 = (t or 0/0) * (speed or 0/0) + i * 3.141592653589793 * 2 / (parts or 0/0)
						local len = 1.2
						ctx.globalAlpha = 0.9 * fade
						ctx.fillStyle = col
						M_arena_pixfx.pixArc(nil, ctx, x, y, R_ * 0.92, R_ * (ry or 0/0), tilt, a0, a0 + len)
						local c0 = math.cos((tilt or 0/0))
						local s0 = math.sin((tilt or 0/0))
						local ex = math.cos(a0 + len) * R_ * 0.92
						local ey = math.sin(a0 + len) * R_ * (ry or 0/0)
						ctx.globalAlpha = fade
						ctx.fillStyle = "#ffffff"
						ctx:fillRect(math.floor(((x or 0/0) + ex * c0 or 0/0) - ey * s0 + 0.5) - 1, math.floor((((y or 0/0) + ex * s0 or 0/0) + ey * c0 or 0/0) + 0.5) - 1, 3, 3)
					end
				end
				-- the shell at its edge: broken, flickering
				local segs = 22
				local tick = math.floor((t or 0/0) * 14)
				ctx.fillStyle = "#3ae8a0"
				for i = 0, segs - 1e-9 do
					local on = M.there(nil, (M.flow(nil, i, (t or 0/0) * 7, 7) or 0/0) - 0.35)
					if (on or 0/0) <= 0 then
						continue
					end
					local a = i / segs * 6.28 + (t or 0/0) * 0.4
					ctx.globalAlpha = 0.65 * fade * (on or 0/0)
					M_arena_pixfx.pixArc(nil, ctx, x, y, R_, R_, 0, a, a + 0.2)
				end
				-- motes drawn in to the heart
				for i = 0, 15 do
					local ph = math.fmod((t or 0/0) * 1.1 + i / 16, 1)
					local a = i / 16 * 6.28 - (t or 0/0) * 1.4
					local d = (R_ + 6) * (1 - ph)
					ctx.globalAlpha = fade * ph
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#a8ffe0" else "#ffffff")
					ctx:fillRect(math.floor(((x or 0/0) + math.cos(a) * d or 0/0) + 0.5), math.floor(((y or 0/0) + math.sin(a) * d or 0/0) + 0.5), 1, 1)
				end
				-- a thread of lightning out to the shell, now and then
				local flick = math.floor((t or 0/0) * 18)
				if (M.hash(nil, flick, 9, 1) or 0/0) < 0.5 then
					local a = (M.hash(nil, flick, 2, 1) or 0/0) * 6.28
					local px = (x or 0/0) + math.cos(a) * 5
					local py = (y or 0/0) + math.sin(a) * 5
					ctx.globalAlpha = 0.9 * fade
					ctx.fillStyle = "#e8fff4"
					for i = 1, 4 do
						local d = 5 + (R_ - 5) * (i / 4)
						local j = a + ((M.hash(nil, flick, i, 3) or 0/0) - 0.5) * 0.9
						local nx = (x or 0/0) + math.cos(j) * d
						local ny = (y or 0/0) + math.sin(j) * d
						M_arena_pixfx.pixLine(nil, ctx, px, py, nx, ny)
						px = nx
						py = ny
					end
				end
				-- where a shot's been turned: that part of the shell flares, a ring and a star going out from it
				for _, r in JS.nextItem, ripples, -1 do
					local k = math.max(0, (r.t or 0/0))
					local sx = (x or 0/0) + math.cos((r.a or 0/0)) * R_
					local sy = (y or 0/0) + math.sin((r.a or 0/0)) * R_
					local e = 1 - k
					ctx.globalAlpha = k
					ctx.fillStyle = "#ffffff"
					for _, dr in JS.nextItem, JS.arr({[0] = 0, 1, 2, length = 3}), -1 do
						M_arena_pixfx.pixArc(nil, ctx, x, y, R_ + (dr or 0/0), R_ + (dr or 0/0), 0, (r.a or 0/0) - 0.6 * k - 0.1, ((r.a or 0/0) + 0.6 * k or 0/0) + 0.1)
					end
					ctx.fillStyle = "#7affd0"
					M_arena_pixfx.pixArc(nil, ctx, sx, sy, 2 + e * 12, 2 + e * 12, 0, 0, 6.283185307179586)
					for i = 0, 7 do
						local b = (r.a or 0/0) + i / 8 * 6.28
						local d = 2 + e * (if JS.truthy(math.fmod(i, 2)) then 16 else 10)
						ctx.fillStyle = (if JS.truthy(math.fmod(i, 2)) then "#ffffff" else "#7affd0")
						ctx:fillRect(math.floor(((sx or 0/0) + math.cos((b or 0/0)) * d or 0/0) + 0.5), math.floor(((sy or 0/0) + math.sin((b or 0/0)) * d or 0/0) + 0.5), 2, 2)
					end
				end
			end)
	end

	-- Which way it all goes - the shots turned back, and the dash: chevrons running out from the field along the aim, and
	-- (for you and your side: len > 0) dots on along the line as far as the dash reaches, a mark where it would end.
	M.drawDeflectAim = function(self, ctx, x, y, a, age, t, spark, len)
		local grow = M.ease(nil, (age or 0/0) / 0.28)
		local ux = math.cos((a or 0/0))
		local uy = math.sin((a or 0/0))
		local R_ = 26 * (grow or 0/0)
		M.lit(nil, ctx, function(_)
				for i = 0, 2 do
					local ph = math.fmod((t or 0/0) * 1.6 + i / 3, 1)
					local d = R_ + 4 + ph * 18
					local size = 5 - i * 0.5
					local tx = (x or 0/0) + ux * d
					local ty = (y or 0/0) + uy * d
					ctx.globalAlpha = (grow or 0/0) * (1 - ph * 0.6)
					ctx.fillStyle = (if (spark or 0/0) > 0 then "#ffffff" else "#a8ffe0")
					for _, side in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
						M_arena_pixfx.pixLine(nil, ctx, tx, ty, (tx or 0/0) + math.cos(((a or 0/0) + (side or 0/0) * 2.45 or 0/0)) * size, (ty or 0/0) + math.sin(((a or 0/0) + (side or 0/0) * 2.45 or 0/0)) * size)
					end
				end
				if (len or 0/0) <= R_ + 24 then
					return
				end
				for d = R_ + 26, (len or 0/0) - 1e-9, 8 do
					ctx.globalAlpha = (grow or 0/0) * 0.75 * (1 - d / (len or 0/0) * 0.55)
					ctx.fillStyle = "#7affd0"
					ctx:fillRect(math.floor(((x or 0/0) + ux * d or 0/0) + 0.5), math.floor(((y or 0/0) + uy * d or 0/0) + 0.5), 2, 2)
				end
				local ex = math.floor(((x or 0/0) + ux * (len or 0/0) or 0/0) + 0.5)
				local ey = math.floor(((y or 0/0) + uy * (len or 0/0) or 0/0) + 0.5)
				ctx.globalAlpha = (grow or 0/0) * 0.9
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(ex - 3, ey, 7, 1)
				ctx:fillRect(ex, ey - 3, 1, 7)
			end)
	end

	-- How near the draw is, over the head: a sliver that fills as the stance runs out, dim until Q can call the dash.
	M.drawDeflectBar = function(self, ctx, x, y, k, ready)
		local w = 14
		local l = math.floor((x or 0/0) - w / 2 + 0.5)
		ctx.fillStyle = "rgba(6, 16, 12, 0.8)"
		ctx:fillRect(l - 1, (y or 0/0) - 1, w + 2, 3)
		ctx.fillStyle = (if (k or 0/0) > 0.8 then "#ffffff" else (if ready and ready ~= 0 and ready ~= "" then "#5af0b8" else "#2a8a68"))
		ctx:fillRect(l, y, math.floor(w * (k or 0/0) + 0.5), 1)
	end

	-- The dash: a band of light where it's been, widest at the body, along the line.
	M.drawDeflectDash = function(self, ctx, trail, a)
		local nx = -math.sin((a or 0/0))
		local ny = math.cos((a or 0/0))
		M.lit(nil, ctx, function(_)
				trail:forEach(function(_, q, i)
						local k = 1 - (i or 0/0) / (JS.len(trail) or 0/0)
						local wide = math.ceil(k * 4)
						for o = -wide, wide do
							ctx.globalAlpha = k * (if o == 0 then 1 else 0.75 - math.abs(o) * 0.14)
							ctx.fillStyle = (if o == 0 then "#ffffff" else (if math.abs(o) < 2 then "#a8ffe0" else "#2ac88a"))
							ctx:fillRect(math.floor(((q.x or 0/0) + nx * o or 0/0) + 0.5), math.floor(((q.y or 0/0) + ny * o or 0/0) + 0.5), 2, 1)
						end
					end)
			end)
	end

	-- The cut, left in the air behind it, all along the line: a flash of white that thins to nothing, shards coming off it.
	M.drawDeflectCut = function(self, ctx, x0, y0, x1, y1, k, seed)
		local a = math.atan2((y1 or 0/0) - (y0 or 0/0), (x1 or 0/0) - (x0 or 0/0))
		local L = JS.hypot((x1 or 0/0) - (x0 or 0/0), (y1 or 0/0) - (y0 or 0/0)) + 28
		local ux = math.cos(a)
		local uy = math.sin(a)
		local nx = -uy
		local ny = ux
		local sx = (x0 or 0/0) - ux * 14
		local sy = (y0 or 0/0) - uy * 14
		local thick = math.max(0, 1 - (k or 0/0) * 1.6) * 3
		M.lit(nil, ctx, function(_)
				for i = 0, L do
					local q = i / L
					local taper = math.sin(q * 3.141592653589793)
					local w = math.ceil(thick * taper)
					local px = sx + ux * i
					local py = sy + uy * i
					for o = -w, w do
						ctx.globalAlpha = (1 - (k or 0/0)) * (if o == 0 then 1 else 0.7)
						ctx.fillStyle = (if math.abs(o) < 2 then "#ffffff" else "#7affd0")
						ctx:fillRect(math.floor(px + nx * o + 0.5), math.floor(py + ny * o + 0.5), 1, 1)
					end
				end
				-- shards flying off it, either side
				for i = 0, 19 do
					local q = M.hash(nil, i, 1, seed)
					local side = (if JS.truthy(math.fmod(i, 2)) then 1 else -1)
					local d = (M.ease(nil, k) or 0/0) * (6 + (M.hash(nil, i, 2, seed) or 0/0) * 22)
					local px = sx + ux * L * (q or 0/0) + nx * side * d
					local py = sy + uy * L * (q or 0/0) + ny * side * d + (k or 0/0) * (k or 0/0) * 6
					ctx.globalAlpha = 1 - (k or 0/0)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then "#7affd0" else "#ffffff")
					ctx:fillRect(math.floor(px + 0.5), math.floor(py + 0.5), (if JS.truthy(math.fmod(i, 4)) then 1 else 2), 1)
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
	M.span = function(_, k, a, b) return math.max(0, math.min(1, ((k or 0/0) - (a or 0/0)) / ((b or 0/0) - (a or 0/0)))) end
	M.ease = function(_, k) return 1 - (1 - math.min(1, math.max(0, (k or 0/0)))) ^ 3 end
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
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
	M.hexAt = function(_, cx, cy, r)
			return G.Array:from({length = 6}, function(_, __, i)
				return JS.arr({[0] = (cx or 0/0) + math.cos((i or 0/0) * 3.141592653589793 / 3) * (r or 0/0), ((cy or 0/0) + math.sin((i or 0/0) * 3.141592653589793 / 3) * (r or 0/0)), length = 2})
			end)
		end
	-- ---------- the blue shield ----------
	M.S = JS.ordered({white = "#ffffff", ice = "#c8f4ff", sky = "#6ad8ff", blue = "#2a8cff", deep = "#1650c8"}, {"white", "ice", "sky", "blue", "deep"})
	M.BLUE = M_arena_pixfx.palette(nil, G.Object:values(M.S))
	-- ---------- the buff cards ----------
	M.CARDS = JS.ordered({red = JS.ordered({name = "RAPID FIRE", a = "#ff5a48", b = "#7a1410", rgb = "255, 80, 60"}, {"name", "a", "b", "rgb"}), green = JS.ordered({name = "REGENERATION", a = "#5aff8a", b = "#0e5a2c", rgb = "80, 255, 130"}, {"name", "a", "b", "rgb"}), blue = JS.ordered({name = "SWIFT", a = "#5ac8ff", b = "#103c7a", rgb = "80, 190, 255"}, {"name", "a", "b", "rgb"}), purple = JS.ordered({name = "PHANTOM", a = "#c88aff", b = "#3c1470", rgb = "180, 110, 255"}, {"name", "a", "b", "rgb"}), joker = JS.ordered({name = "JOKER", a = "#ffd25a", b = "#2a1a40", rgb = "255, 210, 90"}, {"name", "a", "b", "rgb"})}, {"red", "green", "blue", "purple", "joker"})
	-- The four laid out round the mouse: where each sits from the middle (world px), and which is where. A drag that way picks it.
	M.CARD_SPOT = JS.ordered({red = JS.arr({[0] = 0, -27, length = 2}), blue = JS.arr({[0] = 27, 0, length = 2}), green = JS.arr({[0] = 0, 27, length = 2}), purple = JS.arr({[0] = -27, 0, length = 2})}, {"red", "blue", "green", "purple"})
	M.CARD_KINDS = JS.arr({[0] = "red", "blue", "green", "purple", length = 4})
	M.CARD_LEAN = 6
	M.CARD_PICK = 20
	M.cardToward = function(_, dx, dy)
			return (if math.abs((dx or 0/0)) > math.abs((dy or 0/0)) then (if (dx or 0/0) > 0 then "blue" else "purple") else (if (dy or 0/0) < 0 then "red" else "green"))
		end
	M.CARD_HOLD = 1.3
	-- ---------- the hack ----------
	M.H = JS.ordered({white = "#ffffff", mint = "#b8ffd8", green = "#3aff8a", teal = "#10b868", red = "#ff3a55"}, {"white", "mint", "green", "teal", "red"})
	M.CODE = M_arena_pixfx.palette(nil, G.Object:values(M.H))
	M.HACKED_H = 25
	-- ---------- Sandevistan ----------
	-- (after images, as Edgerunners has them: hard-edged copies of the body strung out behind it, going round the colours)
	M.SANDE_HUES = JS.arr({[0] = "70, 255, 160", "60, 235, 255", "90, 140, 255", "255, 90, 210", "255, 150, 70", "255, 235, 90", length = 6})
	-- ---------- skill thief ----------
	M.STEAL = JS.ordered({hot = "#ff6ad8", mid = "#c05aff", deep = "#6a2ac8", white = "#ffe8ff", cyan = "#6af0ff"}, {"hot", "mid", "deep", "white", "cyan"})
	-- ---------- deflect ----------
	M.DEFLECT_R = 26
end
return hoist, run
end
