-- arena/cloakfx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/cloakfx.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local M_ui_font = R["ui/font.js"]
local function hoist()
	-- Going into the cloak or coming back out of it: little stars of light winking round the body - four-pointed, white at
	-- the heart - most of them as it's halfway, rising a little as they go. k: 0 .. 1 of it; rgb the colour of it.
	M.drawSparkle = function(self, ctx, x, y, k, t, seed, rgb)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local amount = math.sin(3.141592653589793 * math.min(1, (k or 0/0) * 1.1))
		M.lit(nil, ctx, function(_)
				for i = 0, 13 do
					local ph = math.fmod(((k or 0/0) * 1.4 + (M.hash(nil, i, 1, seed) or 0/0) or 0/0), 1)
					local on = math.sin(ph * 3.141592653589793)
					if on <= 0.05 then
						continue
					end
					local sx = X + math.floor(((M.hash(nil, i, 2, seed) or 0/0) - 0.5) * 22 + 0.5)
					local sy = Y - 3 - math.floor((M.hash(nil, i, 3, seed) or 0/0) * 30 + ph * 6 + 0.5)
					local big = (M.hash(nil, i, 4, seed) or 0/0) > 0.6
					ctx.globalAlpha = on * amount
					ctx.fillStyle = "rgb(" .. JS.str(rgb) .. ")"
					ctx:fillRect(sx - (if big then 2 else 1), sy, (if big then 5 else 3), 1)
					ctx:fillRect(sx, sy - (if big then 2 else 1), 1, (if big then 5 else 3))
					ctx.fillStyle = M.P.white
					ctx:fillRect(sx, sy, 1, 1)
				end
			end)
	end

	-- One foe near you, while you're cloaked with the stab to use: (x, y) their chest, face the way they look, d how far
	-- you are, R your stab's reach, behind: you're at their back now, sees: nothing solid between.
	M.drawStabRing = function(self, ctx, x, y, face, d, R_, behind, sees, t)
		local far = 230
		local k = math.max(0, math.min(1, (far - (d or 0/0)) / (far - (R_ or 0/0))))
		local inReach = (d or 0/0) <= (R_ or 0/0) and sees
		if k <= 0 then
			return
		end
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local pulse = 0.5 + 0.5 * math.sin((t or 0/0) * 9)
		local vis = (0.3 + 0.7 * k) * (if sees and sees ~= 0 and sees ~= "" then 1 else 0.45)
		local back0 = (if (face or 0/0) > 0 then 1.5707963267948966 else -1.5707963267948966)
		local back1 = back0 + 3.141592653589793
		local atBack = function(_, px) return ((px or 0/0) - X) * (face or 0/0) < 0 end
		-- the back half, shaded in: a dither of violet over the ground
		ctx:save()
		ctx.globalAlpha = vis * (if inReach and inReach ~= 0 and inReach ~= "" then 0.28 + 0.1 * pulse else 0.14)
		ctx.fillStyle = M.P.mid
		for dy = -(R_ or 0/0), (R_ or 0/0), 2 do
			for dx = -(R_ or 0/0) + JS.band(dy / 2, 1), (R_ or 0/0), 2 do
				if dx * dx + dy * dy > (R_ or 0/0) * (R_ or 0/0) or not atBack(nil, X + dx) then
					continue
				end
				ctx:fillRect(X + dx, Y + dy, 1, 1)
			end
		end
		-- a dark edge round it all, so it reads on anything
		ctx.globalAlpha = vis * 0.6
		ctx.fillStyle = M.P.ink
		M_arena_pixfx.pixArc(nil, ctx, X, Y, (R_ or 0/0) + 1, (R_ or 0/0) + 1, 0, 0, 6.283185307179586)
		M_arena_pixfx.pixArc(nil, ctx, X, Y, (R_ or 0/0) - 2, (R_ or 0/0) - 2, back0, back0, back1)
		ctx:restore()
		if inReach and inReach ~= 0 and inReach ~= "" then
			M_arena_pixfx.glowAt(nil, ctx, X - (face or 0/0) * 18, Y, (R_ or 0/0) * 0.9, JS.arr({[0] = JS.arr({[0] = 0, "rgba(170, 110, 255, " .. JS.str((if behind and behind ~= 0 and behind ~= "" then 0.32 else 0.16) * (0.7 + 0.3 * pulse)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(110, 50, 255, 0)", length = 2})), length = 2}))
		end
		M.lit(nil, ctx, function(_)
				-- the reach: the back half thick and bright, the front a thin red line
				ctx.globalAlpha = vis
				ctx.fillStyle = (if inReach and inReach ~= 0 and inReach ~= "" then M.P.pale else M.P.mid)
				M_arena_pixfx.pixArc(nil, ctx, X, Y, R_, R_, 0, back0, back1)
				M_arena_pixfx.pixArc(nil, ctx, X, Y, (R_ or 0/0) - 1, (R_ or 0/0) - 1, 0, back0, back1)
				ctx.globalAlpha = vis * 0.55
				ctx.fillStyle = M.P.red
				M_arena_pixfx.pixArc(nil, ctx, X, Y, R_, R_, 0, back1, back0 + 6.283185307179586)
				-- runners going round the back half
				ctx.globalAlpha = vis
				ctx.fillStyle = M.P.white
				for i = 0, 2 do
					local a = back0 + math.fmod((t or 0/0) * 0.35 + i / 3, 1) * 3.141592653589793
					M_arena_pixfx.pixArc(nil, ctx, X, Y, R_, R_, 0, a, a + 0.12)
				end
				-- their back: three chevrons pointing in to it, running in
				ctx.globalAlpha = vis
				for i = 0, 2 do
					local ph = math.fmod((t or 0/0) * 1.6 + i / 3, 1)
					local ax = X - (face or 0/0) * (30 - ph * 14)
					local ay = Y - 2
					ctx.globalAlpha = vis * math.sin(ph * 3.141592653589793)
					ctx.fillStyle = (if behind and behind ~= 0 and behind ~= "" and inReach and inReach ~= 0 and inReach ~= "" then M.P.gold else M.P.pale)
					M_arena_pixfx.pixLine(nil, ctx, ax, ay, ax - (face or 0/0) * 4, ay - 4)
					M_arena_pixfx.pixLine(nil, ctx, ax, ay, ax - (face or 0/0) * 4, ay + 4)
					M_arena_pixfx.pixLine(nil, ctx, ax + (face or 0/0), ay, ax - (face or 0/0) * 3, ay - 4)
					M_arena_pixfx.pixLine(nil, ctx, ax + (face or 0/0), ay, ax - (face or 0/0) * 3, ay + 4)
				end
			end)
		-- in reach, at their back: what the stab will do
		if inReach and inReach ~= 0 and inReach ~= "" and behind and behind ~= 0 and behind ~= "" then
			local s = "BACKSTAB X4.5"
			local tx = math.floor(X - (M_ui_font.textWidth(nil, s) or 0/0) / 2 + 0.5)
			local ty = math.floor(Y - (R_ or 0/0) * 0.55 - 10 + 0.5)
			M_ui_font.drawText(nil, ctx, s, tx, ty, 1, (if math.sin((t or 0/0) * 14) > (-0.3) then M.P.gold else "#fff6c8"), "#12081e")
		end
	end

	-- The cloak's stab going in at (x, y), along a: a flash, a slash of violet light through them - crossed with a second,
	-- gold, on a backstab - shards flying on the way it went, a ring going out. k: 0 .. 1 of it.
	M.drawStabBurst = function(self, ctx, x, y, a, k, back, seed)
		local e = M.ease(nil, k)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local grow = M.ease(nil, math.min(1, (k or 0/0) / 0.12))
		local fade = 1 - (k or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, (if back and back ~= 0 and back ~= "" then 46 else 32) * fade + 6, JS.arr({[0] = JS.arr({[0] = 0, ((if back and back ~= 0 and back ~= "" then "rgba(255, 220, 140, " .. JS.str(0.6 * fade) .. ")" else "rgba(200, 160, 255, " .. JS.str(0.6 * fade) .. ")")), length = 2}), JS.arr({[0] = 0.5, "rgba(140, 80, 255, " .. JS.str(0.3 * fade) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(80, 30, 200, 0)", length = 2})), length = 3}))
		M.lit(nil, ctx, function(_)
				local slash = function(_, b, len, cols)
						local ux = math.cos((b or 0/0))
						local uy = math.sin((b or 0/0))
						local nx = -uy
						local ny = ux
						local L = (len or 0/0) * (grow or 0/0)
						for _, _v in JS.of(cols) do
							local o, col = _v[0], _v[1]
							ctx.fillStyle = col
							for i = -L * 0.45, L * 0.55 - 1e-9 do
								local q = (i + L * 0.45) / L
								local w = math.sin(q * 3.141592653589793) * 2.2
								local bend = math.sin(q * 3.141592653589793) * 3
								if math.abs((o or 0/0)) > w then
									continue
								end
								ctx:fillRect(math.floor(X + ux * i + nx * ((o or 0/0) + bend or 0/0) + 0.5), math.floor(Y + uy * i + ny * ((o or 0/0) + bend or 0/0) + 0.5), 1, 1)
							end
						end
					end
				ctx.globalAlpha = fade
				slash(nil, a, 40, JS.arr({[0] = JS.arr({[0] = -2, M.P.deep, length = 2}), JS.arr({[0] = 2, M.P.deep, length = 2}), JS.arr({[0] = -1, M.P.mid, length = 2}), JS.arr({[0] = 1, M.P.mid, length = 2}), (JS.arr({[0] = 0, M.P.white, length = 2})), length = 5}))
				if back and back ~= 0 and back ~= "" then
					slash(nil, (a or 0/0) + 1.1, 34, JS.arr({[0] = JS.arr({[0] = -1, "#c89a3a", length = 2}), JS.arr({[0] = 1, "#c89a3a", length = 2}), (JS.arr({[0] = 0, "#fff6c8", length = 2})), length = 3}))
				end
				-- a ring going out
				ctx.fillStyle = (if back and back ~= 0 and back ~= "" then M.P.gold else M.P.pale)
				M_arena_pixfx.pixArc(nil, ctx, X, Y, 3 + (e or 0/0) * (if back and back ~= 0 and back ~= "" then 26 else 18), 3 + (e or 0/0) * (if back and back ~= 0 and back ~= "" then 26 else 18), 0, 0, 6.283185307179586)
				-- shards on the way it went
				do
					local i = 0
					while i < (if back and back ~= 0 and back ~= "" then 22 else 14) do
						do
							local b = (a or 0/0) + ((M.hash(nil, i, 1, seed) or 0/0) - 0.5) * 1.6
							local d = 3 + (e or 0/0) * (10 + (M.hash(nil, i, 2, seed) or 0/0) * 26)
							ctx.fillStyle = (if math.fmod(i, 4) == 0 then M.P.white else (if back and back ~= 0 and back ~= "" and math.fmod(i, 3) == 0 then M.P.gold else M.P.mid))
							ctx:fillRect(math.floor(X + math.cos((b or 0/0)) * d + 0.5), math.floor(Y + math.sin((b or 0/0)) * d + (e or 0/0) * (e or 0/0) * 6 + 0.5), (if JS.truthy(math.fmod(i, 3)) then 1 else 2), 1)
						end
						i = i + 1
					end
				end
				if (k or 0/0) < 0.1 then
					ctx.globalAlpha = 1 - (k or 0/0) / 0.1
					ctx.fillStyle = M.P.white
					ctx:fillRect(X - 2, Y - 2, 5, 5)
				end
			end)
	end
end
local function run()
	M.hash = function(_, a, b, c)
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	M.ease = function(_, k) return 1 - (1 - math.min(1, math.max(0, (k or 0/0)))) ^ 3 end
	M.P = JS.ordered({
			white = "#f4eeff",
			pale = "#d0b8ff",
			mid = "#a07aff",
			deep = "#5a34b8",
			ink = "#120a22",
			red = "#ff5a6a",
			gold = "#ffd25a",
		}, {"white", "pale", "mid", "deep", "ink", "red", "gold"})
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
end
return hoist, run
end
