-- arena/objfx.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/objfx.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- ---------- capture the flag ----------
	-- A side's stand, its feet at (x, y): a stepped plinth, a ring of its colour turning over it while its flag's at home.
	M.drawFlagBase = function(self, ctx, x, y, col, t, home)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		M.px(nil, ctx, X - 9, Y - 3, 19, 3, "#1a1f22")
		M.px(nil, ctx, X - 8, Y - 3, 17, 1, "#4a5458")
		M.px(nil, ctx, X - 6, Y - 5, 13, 2, "#2a3236")
		M.px(nil, ctx, X - 5, Y - 5, 11, 1, M.shade(nil, col, 0.2))
		if home and home ~= 0 and home ~= "" then
			M.lit(nil, ctx, function(_)
					ctx.globalAlpha = 0.7
					ctx.fillStyle = col
					for i = 0, 2 do
						local a = (t or 0/0) * 2 + i * 3.141592653589793 * 2 / 3
						M_arena_pixfx.pixArc(nil, ctx, X, Y - 3, 12, 3, 0, a, a + 1.4)
					end
				end)
		end
	end

	-- A flag on its pole, the pole's foot at (x, y), flying the way `dir` says (1 right, -1 left), its cloth rippling.
	M.drawFlag = function(self, ctx, x, y, col, t, dir, h)
		if dir == nil then
			dir = 1
		end
		if h == nil then
			h = 22
		end
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		M.px(nil, ctx, X, Y - (h or 0/0), 1, h, "#c8ccd0")
		M.px(nil, ctx, X + (if (dir or 0/0) > 0 then 1 else -1), Y - (h or 0/0), 1, h, "#5a6066")
		M.px(nil, ctx, X - 1, Y - (h or 0/0) - 2, 3, 2, "#ffd25a")
		local dark = M.shade(nil, col, -0.35)
		local lite = M.shade(nil, col, 0.35)
		for i = 1, 11 do
			local wave = math.floor(math.sin((t or 0/0) * 9 - i * 0.7) * (i / 11) * 1.6 + 0.5)
			local cx = X + (dir or 0/0) * i
			local top = Y - (h or 0/0) + 1 + wave
			for j = 0, 6 do
				M.px(nil, ctx, cx, top + j, 1, 1, (if j == 0 then lite else (if j == 6 then dark else (if math.fmod(i + j, 5) == 0 then lite else col))))
			end
		end
		-- a star on it
		local sx = X + (dir or 0/0) * 5
		local sy = Y - (h or 0/0) + 4 + math.floor(math.sin((t or 0/0) * 9 - 3.5) * 0.7 + 0.5)
		M.px(nil, ctx, sx - 1, sy, 3, 1, "#ffffff")
		M.px(nil, ctx, sx, sy - 1, 1, 3, "#ffffff")
	end

	-- Its glow, after the lighting.
	M.drawFlagGlow = function(self, ctx, x, y, rgb, k)
		if k == nil then
			k = 1
		end
		M_arena_pixfx.glowAt(nil, ctx, (x or 0/0) + 4, (y or 0/0) - 16, 22, JS.arr({[0] = JS.arr({[0] = 0, "rgba(" .. JS.str(rgb) .. ", " .. JS.str(0.35 * (k or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(0, 0, 0, 0)", length = 2})), length = 2}))
	end

	-- ---------- dog tags ----------
	-- A tag on its chain, at (x, y), turning as it bobs, the dead one's side's colour on it.
	M.drawTag = function(self, ctx, x, y, col, t, seed)
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor(((y or 0/0) + math.sin(((t or 0/0) * 3 + (seed or 0/0) or 0/0)) * 1.5 or 0/0) + 0.5)
		local w = (if math.abs(math.cos(((t or 0/0) * 2 + (seed or 0/0) or 0/0))) > 0.35 then 5 else 2)
		M.px(nil, ctx, X - 1, Y - 6, 1, 1, "#9aa4a8")
		M.px(nil, ctx, X, Y - 7, 1, 1, "#9aa4a8")
		M.px(nil, ctx, X + 1, Y - 6, 1, 1, "#9aa4a8")
		M.px(nil, ctx, X - math.floor(w / 2) - 1, Y - 5, w + 2, 8, "#14181a")
		M.px(nil, ctx, X - math.floor(w / 2), Y - 4, w, 6, "#c8d0d4")
		if w > 2 then
			M.px(nil, ctx, X - 2, Y - 4, 5, 2, col)
			M.px(nil, ctx, X - 1, Y - 1, 3, 1, "#7a8488")
			M.px(nil, ctx, X - 1, Y + 1, 2, 1, "#7a8488")
		end
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 0.5 + 0.5 * math.sin(((t or 0/0) * 6 + (seed or 0/0) or 0/0))
				M.px(nil, ctx, X + 1, Y - 3, 1, 1, "#ffffff")
			end)
	end
end
local function run()
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
	M.px = function(_, ctx, x, y, w, h, col)
			ctx.fillStyle = col
			ctx:fillRect(math.floor((x or 0/0) + 0.5), math.floor((y or 0/0) + 0.5), w, h)
		end
	-- a side's colour, darker and lighter
	M.shade = function(_, hex, k)
			local n = G.parseInt(nil, JS.S.slice(hex, 1), 16)
			local r = JS.band(JS.sar((n or 0/0), 16), 255)
			local g = JS.band(JS.sar((n or 0/0), 8), 255)
			local b = JS.band((n or 0/0), 255)
			local f = function(_, v)
					return math.max(0, math.min(255, math.floor(((if (k or 0/0) < 0 then (v or 0/0) * (1 + (k or 0/0) or 0/0) else (v or 0/0) + (255 - (v or 0/0)) * (k or 0/0)) or 0/0) + 0.5)))
				end
			return "rgb(" .. JS.str(f(nil, r)) .. ", " .. JS.str(f(nil, g)) .. ", " .. JS.str(f(nil, b)) .. ")"
		end
end
return hoist, run
end
