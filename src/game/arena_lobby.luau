-- arena/lobby.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/lobby.js"]
local M_arena_level = R["arena/level.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_ui_font = R["ui/font.js"]
local M_ui_kit = R["ui/kit.js"]
local function hoist()
	M.LobbyLevel = JS.class("LobbyLevel", M_arena_level.Level)
	M.LobbyLevel.ctor = function(self) M_arena_level.Level.ctor(self, M.MAP) end

	M.LobbyLevel.prototype.drawPad = function(self, g, cx, cy)
		local x = (cx or 0/0) * 16
		local y = (cy or 0/0) * 16 + 16
		M_engine_pixel.rect(nil, g, "#2a5bd0", x, y - 3, 16, 3)
		M_engine_pixel.rect(nil, g, "#5a90ff", x + 1, y - 4, 14, 2)
		for _, dy in JS.nextItem, JS.arr({[0] = 8, 12, length = 2}), -1 do
			for i = 0, 3 do
				M_engine_pixel.rect(nil, g, "#3b78ff", x + 7 - i, y - (dy or 0/0) + i, 1, 1)
				M_engine_pixel.rect(nil, g, "#3b78ff", x + 8 + i, y - (dy or 0/0) + i, 1, 1)
			end
		end
	end

	M.LobbyLevel.prototype.render = function(self)
		local PW = (self.w or 0/0) * 16
		local PH = (self.h or 0/0) * 16
		local F = 320
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, PW, PH)
			c = _t1[0]
			g = _t1[1]
		end
		-- the night sky, stars and a moon, a town far off with its lights on, hills and trees nearer
		local sky = g:createLinearGradient(0, 0, 0, F)
		sky:addColorStop(0, "#070a1c")
		sky:addColorStop(0.55, "#141a42")
		sky:addColorStop(1, "#40306b")
		g.fillStyle = sky
		g:fillRect(0, 0, PW, F)
		for i = 0, 259 do
			local x = math.floor((M.hash(nil, i, 11) or 0/0) * PW)
			local y = math.floor((M.hash(nil, i, 12) or 0/0) ^ 1.4 * F * 0.72)
			local b = M.hash(nil, i, 13)
			M_engine_pixel.rect(nil, g, "rgba(" .. JS.str((if (b or 0/0) < 0.2 then "180, 200, 255" else (if (b or 0/0) < 0.3 then "255, 220, 190" else "255, 255, 255"))) .. ", " .. JS.str(JS.S.toFixed((0.25 + (M.hash(nil, i, 14) or 0/0) * 0.65), 2)) .. ")", x, y, 1, 1)
			if (b or 0/0) > 0.94 then
				M_engine_pixel.rect(nil, g, "rgba(200, 215, 255, 0.35)", x - 1, y, 3, 1)
				M_engine_pixel.rect(nil, g, "rgba(200, 215, 255, 0.35)", x, y - 1, 1, 3)
				M_engine_pixel.rect(nil, g, "#ffffff", x, y, 1, 1)
			end
		end
		local disc = function(_, cx, cy, r, col)
				for j = -(r or 0/0), (r or 0/0) - 1e-9 do
					local q = math.floor(math.sqrt((r or 0/0) * (r or 0/0) - (j + 0.5) * (j + 0.5)) + 0.5)
					M_engine_pixel.rect(nil, g, col, (cx or 0/0) - q, (cy or 0/0) + j, q * 2, 1)
				end
			end
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 46, 0.04, length = 2}), JS.arr({[0] = 36, 0.05, length = 2}), (JS.arr({[0] = 27, 0.07, length = 2})), length = 3}), -1 do
			local r, a = _v[0], _v[1]
			disc(nil, 742, 64, r, "rgba(190, 205, 255, " .. JS.str(a) .. ")")
		end
		disc(nil, 742, 64, 18, "#e6ebff")
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -6, -5, 4, length = 3}), JS.arr({[0] = 5, 3, 5, length = 3}), JS.arr({[0] = -4, 8, 3, length = 3}), (JS.arr({[0] = 8, -8, 2, length = 3})), length = 4}), -1 do
			local dx, dy, r = _v[0], _v[1], _v[2]
			disc(nil, 742 + (dx or 0/0), 64 + (dy or 0/0), r, "#c3cdf2")
		end
		for i = 0, 8 do
			local x = math.floor((M.hash(nil, i, 1) or 0/0) * PW) - 30
			local y = 34 + math.floor((M.hash(nil, i, 2) or 0/0) * 130)
			local w = 50 + math.floor((M.hash(nil, i, 3) or 0/0) * 70)
			M_engine_pixel.rect(nil, g, "rgba(96, 112, 180, 0.16)", x, y + 6, w, 6)
			M_engine_pixel.rect(nil, g, "rgba(96, 112, 180, 0.2)", x + 8, y, w - 22, 7)
		end
		local x = -8
		do
			local i = 0
			while x < PW do
				do
					local w = 22 + math.floor((M.hash(nil, i, 5) or 0/0) * 30)
					local h = 60 + math.floor((M.hash(nil, i, 6) or 0/0) * 90)
					M_engine_pixel.rect(nil, g, "#141a3c", x, F - h, w, h)
					M_engine_pixel.rect(nil, g, "#202855", x, F - h, 2, h)
					M_engine_pixel.rect(nil, g, "#202855", x, F - h, w, 1)
					if h > 128 then
						M_engine_pixel.rect(nil, g, "#202855", x + w / 2, F - h - 12, 1, 12)
						M_engine_pixel.rect(nil, g, "#ff5a72", x + w / 2, F - h - 13, 1, 2)
					end
					for wy = F - h + 7, F - 30 - 1e-9, 9 do
						for wx = x + 6, x + w - 5 - 1e-9, 7 do
							local v = M.hash(nil, wx, wy)
							M_engine_pixel.rect(nil, g, (if (v or 0/0) < 0.24 then "#ffd27a" else (if (v or 0/0) < 0.32 then "#8fd4ff" else (if (v or 0/0) < 0.36 then "#ff9ad0" else "#1b2249"))), wx, wy, 3, 4)
						end
					end
					x = x + (w + math.floor((M.hash(nil, i, 7) or 0/0) * 10))
				end
				i = i + 1
			end
		end
		for i = 0, PW - 1e-9, 2 do
			local h = 26 + math.sin(i * 0.011) * 12 + math.sin(i * 0.027 + 2) * 6
			M_engine_pixel.rect(nil, g, "#10243a", i, F - h, 2, h)
			M_engine_pixel.rect(nil, g, "#1b3a52", i, F - h, 2, 1)
		end
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 18, 1, length = 2}), JS.arr({[0] = 160, 1.2, length = 2}), JS.arr({[0] = 196, 0.9, length = 2}), JS.arr({[0] = 352, 1.1, length = 2}), JS.arr({[0] = 430, 0.9, length = 2}), JS.arr({[0] = 650, 1, length = 2}), JS.arr({[0] = 700, 1.2, length = 2}), JS.arr({[0] = 892, 1, length = 2}), JS.arr({[0] = 930, 1.15, length = 2}), JS.arr({[0] = 1066, 1, length = 2}), JS.arr({[0] = 1104, 0.9, length = 2}), (JS.arr({[0] = 1256, 1.1, length = 2})), length = 12}), -1 do
			local tx, s = _v[0], _v[1]
			self:tree(g, tx, F, s)
		end
		-- the ground: dark stone, a lit kerb
		M_engine_pixel.rect(nil, g, "#1f2748", 0, F, PW, PH - F)
		for cy = 0, 3 do
			for cx = 0, (self.w or 0/0) - 1e-9 do
				local bx = cx * 16
				local by = F + cy * 16
				if cy and cy ~= 0 and cy == cy then
					M_engine_pixel.rect(nil, g, (if cy == 1 then "#1a213e" else (if cy == 2 then "#161c36" else "#12172d")), bx, by, 16, 16)
				end
				if math.fmod(cx + cy, 2) == 0 then
					M_engine_pixel.rect(nil, g, "#0f1428", bx, by + (if cy and cy ~= 0 and cy == cy then 0 else 6), 1, 16 - (if cy and cy ~= 0 and cy == cy then 0 else 6))
				end
				if cy and cy ~= 0 and cy == cy then
					M_engine_pixel.rect(nil, g, "#0f1428", bx, by, 16, 1)
				end
			end
		end
		M_engine_pixel.rect(nil, g, "#6d82c6", 0, F, PW, 1)
		M_engine_pixel.rect(nil, g, "#3b4880", 0, F + 1, PW, 3)
		M_engine_pixel.rect(nil, g, "#141a33", 0, F + 4, PW, 1)
		-- the middle: a ring of tiles in the game's colours
		for i = 0, 15 do
			M_engine_pixel.rect(nil, g, (if JS.truthy(math.fmod(i, 2)) then "#3b78ff" else "#7fd8ff"), 416 + i * 16, F + 1, 16, 2)
		end
		for _, s in JS.nextItem, M.STATIONS, -1 do
			self:booth(g, s, F)
		end
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 176, 62, length = 2}), JS.arr({[0] = 386, 62, length = 2}), JS.arr({[0] = 676, 62, length = 2}), JS.arr({[0] = 912, 62, length = 2}), (JS.arr({[0] = 1084, 62, length = 2})), length = 5}), -1 do
			local lx, h = _v[0], _v[1]
			self:post(g, lx, F, h)
		end
		for _, bx in JS.nextItem, JS.arr({[0] = 350, 700, length = 2}), -1 do
			self:bench(g, bx, F)
		end
		for cy = 0, 19 do
			for cx = 0, (self.w or 0/0) - 1e-9 do
				if self:get(cx, cy) == 2 then
					self:deck(g, cx, cy)
				end
			end
		end
		for _, p in JS.nextItem, self.pads, -1 do
			self:drawPad(g, p.cx, p.cy)
		end
		self.back = c
		self.front = c
	end

	M.LobbyLevel.prototype.tree = function(self, g, x, F, s)
		local h = math.floor(46 * (s or 0/0) + 0.5)
		local w = math.floor(30 * (s or 0/0) + 0.5)
		M_engine_pixel.rect(nil, g, "#3a2c3c", (x or 0/0) - 2, (F or 0/0) - h + 16, 4, h - 16)
		M_engine_pixel.rect(nil, g, "#574058", (x or 0/0) - 2, (F or 0/0) - h + 16, 1, h - 16)
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = -w / 2, 0, w, 20, "#1f5a58", length = 5}), JS.arr({[0] = -w / 2 + 4, -7, w - 8, 10, "#2b7468", length = 5}), JS.arr({[0] = -w / 2 - 3, 6, w + 6, 9, "#184846", length = 5}), (JS.arr({[0] = -w / 2 + 6, -5, 7, 3, "#3f9680", length = 5})), length = 4}), -1 do
			local dx, dy, ww, hh, col = _v[0], _v[1], _v[2], _v[3], _v[4]
			M_engine_pixel.rect(nil, g, col, math.floor((JS.add(x, dx) or 0/0) + 0.5), math.floor(((F or 0/0) - h + (dy or 0/0) or 0/0) + 0.5), math.floor((ww or 0/0) + 0.5), hh)
		end
		M_engine_pixel.rect(nil, g, "#2b3560", (x or 0/0) - 9, (F or 0/0) - 6, 18, 6)
		M_engine_pixel.rect(nil, g, "#4c5c98", (x or 0/0) - 10, (F or 0/0) - 7, 20, 2)
	end

	M.LobbyLevel.prototype.post = function(self, g, x, F, h)
		-- its light: a pool round the lamp and one on the ground
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 40, 0.04, length = 2}), JS.arr({[0] = 30, 0.05, length = 2}), JS.arr({[0] = 21, 0.07, length = 2}), (JS.arr({[0] = 13, 0.1, length = 2})), length = 4}), -1 do
			local r, a = _v[0], _v[1]
			for j = -(r or 0/0), (r or 0/0) - 1e-9 do
				local q = math.floor(math.sqrt((r or 0/0) * (r or 0/0) - (j + 0.5) * (j + 0.5)) + 0.5)
				M_engine_pixel.rect(nil, g, "rgba(255, 214, 140, " .. JS.str(a) .. ")", (x or 0/0) - q, (F or 0/0) - (h or 0/0) - 4 + j, q * 2, 1)
			end
		end
		for j = 0, (h or 0/0) - 1 - 1e-9 do
			local q = 5 + math.floor(j * 0.5 + 0.5)
			M_engine_pixel.rect(nil, g, "rgba(255, 214, 140, 0.055)", (x or 0/0) - q, (F or 0/0) - (h or 0/0) + 1 + j, q * 2 + 1, 1)
		end
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 40, 0.1, length = 2}), JS.arr({[0] = 30, 0.12, length = 2}), (JS.arr({[0] = 18, 0.16, length = 2})), length = 3}), -1 do
			local q, a = _v[0], _v[1]
			M_engine_pixel.rect(nil, g, "rgba(255, 214, 140, " .. JS.str(a) .. ")", (x or 0/0) - (q or 0/0), F, (q or 0/0) * 2, 4)
		end
		M_engine_pixel.rect(nil, g, "#2f3a68", (x or 0/0) - 1, (F or 0/0) - (h or 0/0), 3, h)
		M_engine_pixel.rect(nil, g, "#52639f", (x or 0/0) - 1, (F or 0/0) - (h or 0/0), 1, h)
		M_engine_pixel.rect(nil, g, "#2f3a68", (x or 0/0) - 4, (F or 0/0) - 3, 9, 3)
		M_engine_pixel.rect(nil, g, "#2f3a68", (x or 0/0) - 6, (F or 0/0) - (h or 0/0) - 9, 13, 10)
		M_engine_pixel.rect(nil, g, "#ffdf9a", (x or 0/0) - 5, (F or 0/0) - (h or 0/0) - 8, 11, 8)
		M_engine_pixel.rect(nil, g, "#ffffff", (x or 0/0) - 4, (F or 0/0) - (h or 0/0) - 7, 4, 6)
	end

	M.LobbyLevel.prototype.bench = function(self, g, x, F)
		M_engine_pixel.rect(nil, g, "#6b4a58", x, (F or 0/0) - 10, 40, 3)
		M_engine_pixel.rect(nil, g, "#92697a", x, (F or 0/0) - 10, 40, 1)
		M_engine_pixel.rect(nil, g, "#6b4a58", x, (F or 0/0) - 18, 40, 3)
		M_engine_pixel.rect(nil, g, "#92697a", x, (F or 0/0) - 18, 40, 1)
		for _, d in JS.nextItem, JS.arr({[0] = 3, 35, length = 2}), -1 do
			M_engine_pixel.rect(nil, g, "#52639f", (x or 0/0) + (d or 0/0), (F or 0/0) - 18, 2, 18)
		end
	end

	M.LobbyLevel.prototype.deck = function(self, g, cx, cy)
		local x = (cx or 0/0) * 16
		local y = (cy or 0/0) * 16
		local l = self:get((cx or 0/0) - 1, cy) ~= 2
		local r = self:get((cx or 0/0) + 1, cy) ~= 2
		M_engine_pixel.rect(nil, g, "#6d82c6", x, y, 16, 1)
		M_engine_pixel.rect(nil, g, "#45548f", x, y + 1, 16, 3)
		M_engine_pixel.rect(nil, g, "#2b3560", x, y + 4, 16, 2)
		M_engine_pixel.rect(nil, g, "#1f2748", x + (if l then 2 else 0), y + 6, 16 - (if l then 2 else 0) - (if r then 2 else 0), 2)
		if l or r then
			M_engine_pixel.rect(nil, g, "#1f5a58", x + (if l then 1 else 9), y + 8, 6, 4)
			M_engine_pixel.rect(nil, g, "#2b7468", x + (if l then 2 else 10), y + 12, 3, 4)
			M_engine_pixel.rect(nil, g, "#1f5a58", x + (if l then 3 else 11), y + 16, 1, 3)
		end
	end

	-- a stall: a striped awning, its name on a board, what it's about inside
	M.LobbyLevel.prototype.booth = function(self, g, s, F)
		local x = s.x0
		local w = (s.x1 or 0/0) - (s.x0 or 0/0)
		local H = 74
		local y = (F or 0/0) - H
		local cx = (x or 0/0) + w / 2
		M_engine_pixel.rect(nil, g, "rgba(0, 0, 0, 0.35)", (x or 0/0) - 2, (F or 0/0) - 2, w + 4, 2)
		-- (the light from in it, on the ground and the air about)
		g.globalAlpha = 0.05
		for _, d in JS.nextItem, JS.arr({[0] = 22, 15, 8, length = 3}), -1 do
			M_engine_pixel.rect(nil, g, s.c, (x or 0/0) - (d or 0/0), y - (d or 0/0) + 4, w + 2 * (d or 0/0), (H + (d or 0/0) or 0/0) - 4)
		end
		g.globalAlpha = 0.28
		M_engine_pixel.rect(nil, g, s.c, (x or 0/0) - 6, F, w + 12, 4)
		g.globalAlpha = 1
		M_engine_pixel.rect(nil, g, "#222b50", (x or 0/0) + 3, y + 10, w - 6, H - 10)
		M_engine_pixel.rect(nil, g, "#2c3764", (x or 0/0) + 3, y + 10, w - 6, 14)
		g.globalAlpha = 0.16
		M_engine_pixel.rect(nil, g, s.c, (x or 0/0) + 4, y + 19, w - 8, H - 19)
		g.globalAlpha = 1
		M_engine_pixel.rect(nil, g, s.c2, x, y + 8, 4, H - 8)
		M_engine_pixel.rect(nil, g, s.c2, ((x or 0/0) + w or 0/0) - 4, y + 8, 4, H - 8)
		M_engine_pixel.rect(nil, g, s.c, x, y + 8, 2, H - 8)
		M_engine_pixel.rect(nil, g, s.c, ((x or 0/0) + w or 0/0) - 4, y + 8, 2, H - 8)
		-- inside
		self:inside(g, s, (x or 0/0) + 6, y + 26, w - 12, H - 26)
		-- the awning
		for i = 0, w + 8 - 1e-9, 8 do
			local col = (if JS.truthy(math.fmod(i / 8, 2)) then "#d5def8" else s.c)
			M_engine_pixel.rect(nil, g, col, (x or 0/0) - 4 + i, y + 4, 8, 13)
			M_engine_pixel.rect(nil, g, col, (x or 0/0) - 3 + i, y + 17, 6, 2)
		end
		M_engine_pixel.rect(nil, g, "rgba(10, 14, 36, 0.3)", (x or 0/0) - 4, y + 14, w + 8, 3)
		M_engine_pixel.rect(nil, g, s.c2, (x or 0/0) - 4, y + 2, w + 8, 2)
		-- the board
		local u = (if s.go == "rooms" then 2 else 1)
		local tw = M_ui_font.bigWidth(nil, s.name, u)
		local bw = (tw or 0/0) + 14
		local bh = 7 * u + 8
		local by = y - bh + 1
		g.globalAlpha = 0.09
		for _, d in JS.nextItem, JS.arr({[0] = 9, 6, 3, length = 3}), -1 do
			M_engine_pixel.rect(nil, g, s.c, (cx or 0/0) - (bw or 0/0) / 2 - (d or 0/0), by - (d or 0/0), (bw or 0/0) + 2 * (d or 0/0), bh + 2 * (d or 0/0))
		end
		g.globalAlpha = 1
		M_engine_pixel.rect(nil, g, s.c2, (cx or 0/0) - (bw or 0/0) / 2, by, bw, bh)
		M_engine_pixel.rect(nil, g, s.c, (cx or 0/0) - (bw or 0/0) / 2, by, bw, bh - 2)
		M_engine_pixel.rect(nil, g, "rgba(255, 255, 255, 0.35)", (cx or 0/0) - (bw or 0/0) / 2, by, bw, 1)
		M_ui_font.drawBig(nil, g, s.name, math.floor((cx or 0/0) - (tw or 0/0) / 2 + 0.5), by + 3, u, "#ffffff", s.c2)
	end

	M.LobbyLevel.prototype.inside = function(self, g, s, x, y, w, h)
		local F = JS.add(y, h)
		local mid = (x or 0/0) + (w or 0/0) / 2
		if s.go == "training" then
			-- a target, a rack of guns
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 15, "#ff5a6e", length = 2}), JS.arr({[0] = 11, "#ffffff", length = 2}), JS.arr({[0] = 7, "#ff5a6e", length = 2}), (JS.arr({[0] = 3, "#ffffff", length = 2})), length = 4}), -1 do
				local r, c = _v[0], _v[1]
				for j = -(r or 0/0), (r or 0/0) - 1e-9 do
					local q = math.floor(math.sqrt((r or 0/0) * (r or 0/0) - (j + 0.5) * (j + 0.5)) + 0.5)
					M_engine_pixel.rect(nil, g, c, ((x or 0/0) + 24 or 0/0) - q, ((y or 0/0) + 19 or 0/0) + j, q * 2, 1)
				end
			end
			M_engine_pixel.rect(nil, g, "#52639f", (x or 0/0) + 23, (y or 0/0) + 34, 2, (h or 0/0) - 34)
			for i = 0, 2 do
				M_engine_pixel.rect(nil, g, "#45548f", (x or 0/0) + 46, ((y or 0/0) + 8 or 0/0) + i * 12, 32, 2)
				local im = M.MAP.art and M.MAP.art[i]
				if im and im ~= 0 and im ~= "" then
					local k = math.min(30 / (im.width or 0/0), 9 / (im.height or 0/0))
					g:drawImage(im, (x or 0/0) + 47, (((y or 0/0) + 7 or 0/0) + i * 12 or 0/0) - (im.height or 0/0) * k, (im.width or 0/0) * k, (im.height or 0/0) * k)
				end
			end
		elseif s.go == "closet" then
			-- a rail of clothes, a mirror
			M_engine_pixel.rect(nil, g, "#52639f", (x or 0/0) + 4, (y or 0/0) + 6, 58, 2)
			M_engine_pixel.rect(nil, g, "#52639f", (x or 0/0) + 4, (y or 0/0) + 6, 2, (h or 0/0) - 6)
			M_engine_pixel.rect(nil, g, "#52639f", (x or 0/0) + 60, (y or 0/0) + 6, 2, (h or 0/0) - 6)
			;(JS.arr({[0] = "#ff5a6e", "#ffc53d", "#3b78ff", "#12b886", "#845ef7", length = 5})):forEach(function(_, c, i)
					local cx = ((x or 0/0) + 10 or 0/0) + (i or 0/0) * 10
					M_engine_pixel.rect(nil, g, "#52639f", (cx or 0/0) + 3, (y or 0/0) + 8, 1, 2)
					M_engine_pixel.rect(nil, g, c, cx, (y or 0/0) + 10, 8, 15)
					M_engine_pixel.rect(nil, g, c, (cx or 0/0) - 1, (y or 0/0) + 11, 10, 5)
					M_engine_pixel.rect(nil, g, "rgba(255, 255, 255, 0.35)", (cx or 0/0) + 1, (y or 0/0) + 11, 1, 13)
				end)
			M_engine_pixel.rect(nil, g, "#f06595", (x or 0/0) + 72, (y or 0/0) + 4, 22, (h or 0/0) - 4)
			M_engine_pixel.rect(nil, g, "#3d5a86", (x or 0/0) + 74, (y or 0/0) + 6, 18, (h or 0/0) - 9)
			M_engine_pixel.rect(nil, g, "#9ec4ee", (x or 0/0) + 77, (y or 0/0) + 9, 3, 20)
			M_engine_pixel.rect(nil, g, "#9ec4ee", (x or 0/0) + 82, (y or 0/0) + 9, 1, 14)
		elseif s.go == "rooms" then
			-- a big screen: a map of who's where
			M_engine_pixel.rect(nil, g, "#0b1020", (x or 0/0) + 4, y, (w or 0/0) - 8, 36)
			M_engine_pixel.rect(nil, g, "#141d44", (x or 0/0) + 6, (y or 0/0) + 2, (w or 0/0) - 12, 32)
			for i = 0, 2 do
				M_engine_pixel.rect(nil, g, "#22306a", (x or 0/0) + 12, ((y or 0/0) + 6 or 0/0) + i * 9, (w or 0/0) - 24, 7)
				for j = 0, 3 do
					M_engine_pixel.rect(nil, g, (if j < 3 - i + (if i == 2 then 2 else 0) then "#4be08a" else "#51659f"), ((x or 0/0) + 16 or 0/0) + j * 7, ((y or 0/0) + 8 or 0/0) + i * 9, 4, 3)
				end
				M_engine_pixel.rect(nil, g, "#8fb4ff", (x or 0/0) + 50, ((y or 0/0) + 8 or 0/0) + i * 9, 34 - i * 6, 3)
				M_engine_pixel.rect(nil, g, (if i == 1 then "#ffc53d" else "#3b78ff"), (JS.add(x, w) or 0/0) - 36, ((y or 0/0) + 7 or 0/0) + i * 9, 20, 5)
			end
			M_engine_pixel.rect(nil, g, "#323e70", (x or 0/0) + 12, (F or 0/0) - 10, (w or 0/0) - 24, 10)
			M_engine_pixel.rect(nil, g, "#6d82c6", (x or 0/0) + 10, (F or 0/0) - 12, (w or 0/0) - 20, 3)
		elseif s.go == "shop" then
			-- shelves of skills
			local icons = (if M.MAP.icons ~= nil then M.MAP.icons else JS.arr({length = 0}))
			for r = 0, 1 do
				for i = 0, 4 do
					local bx = ((x or 0/0) + 2 or 0/0) + i * 20
					local by = ((y or 0/0) + 1 or 0/0) + r * 21
					M_engine_pixel.rect(nil, g, "#0b1020", bx, by, 17, 17)
					local im = icons[r * 5 + i]
					if im and im ~= 0 and im ~= "" then
						g.imageSmoothingEnabled = false
						g:drawImage(im, (bx or 0/0) + 1, (by or 0/0) + 1, 15, 15)
					end
				end
				M_engine_pixel.rect(nil, g, "#a8743c", (x or 0/0) - 1, ((y or 0/0) + 18 or 0/0) + r * 21, (w or 0/0) + 2, 2)
			end
		elseif s.go == "clan" then
			-- three banners, a shield on a stand between
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = (x or 0/0) + 6, "#3b78ff", "#2a5bd0", length = 3}), (JS.arr({[0] = (JS.add(x, w) or 0/0) - 24, "#12b886", "#0c9a70", length = 3})), length = 2}), -1 do
				local bx, c, d = _v[0], _v[1], _v[2]
				M_engine_pixel.rect(nil, g, "#52639f", (bx or 0/0) - 2, (y or 0/0) + 3, 22, 2)
				M_engine_pixel.rect(nil, g, c, bx, (y or 0/0) + 5, 18, 26)
				M_engine_pixel.rect(nil, g, d, (bx or 0/0) + 14, (y or 0/0) + 5, 4, 26)
				for i = 0, 8 do
					M_engine_pixel.rect(nil, g, c, bx, (y or 0/0) + 31, 9 - i, i + 1)
					M_engine_pixel.rect(nil, g, d, ((bx or 0/0) + 9 or 0/0) + i, (y or 0/0) + 31, 9 - i, i + 1)
				end
				M_engine_pixel.rect(nil, g, "#ffffff", (bx or 0/0) + 6, (y or 0/0) + 13, 6, 2)
				M_engine_pixel.rect(nil, g, "#ffffff", (bx or 0/0) + 8, (y or 0/0) + 11, 2, 8)
			end
			M_engine_pixel.rect(nil, g, "#45548f", (mid or 0/0) - 2, (y or 0/0) + 30, 4, (h or 0/0) - 30)
			M_engine_pixel.rect(nil, g, "#6d82c6", (mid or 0/0) - 10, (F or 0/0) - 3, 20, 3)
			for j = 0, 29 do
				local q = (if j < 16 then 14 else math.floor(14 * math.sqrt(1 - ((j - 16) / 14) ^ 2) + 0.5))
				if q and q ~= 0 and q == q then
					M_engine_pixel.rect(nil, g, "#ffc53d", (mid or 0/0) - q, ((y or 0/0) + 3 or 0/0) + j, q * 2, 1)
					if j > 1 and j < 27 and q > 3 then
						M_engine_pixel.rect(nil, g, "#ff5a6e", (mid or 0/0) - q + 2, ((y or 0/0) + 3 or 0/0) + j, q - 2, 1)
						M_engine_pixel.rect(nil, g, "#d23a50", mid, ((y or 0/0) + 3 or 0/0) + j, q - 2, 1)
					end
				end
			end
			M_engine_pixel.rect(nil, g, "#ffffff", (mid or 0/0) - 2, (y or 0/0) + 9, 4, 16)
			M_engine_pixel.rect(nil, g, "#ffffff", (mid or 0/0) - 7, (y or 0/0) + 14, 14, 4)
		else
			-- two arcade machines
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = (mid or 0/0) - 34, "#845ef7", "#4be0ff", length = 3}), (JS.arr({[0] = (mid or 0/0) + 6, "#ff5a6e", "#ffc53d", length = 3})), length = 2}), -1 do
				local mx, c, sc = _v[0], _v[1], _v[2]
				M_engine_pixel.rect(nil, g, c, mx, (y or 0/0) + 4, 28, (h or 0/0) - 4)
				M_engine_pixel.rect(nil, g, "rgba(255, 255, 255, 0.3)", mx, (y or 0/0) + 4, 2, (h or 0/0) - 4)
				M_engine_pixel.rect(nil, g, "#0b1020", (mx or 0/0) + 4, (y or 0/0) + 9, 20, 15)
				M_engine_pixel.rect(nil, g, sc, (mx or 0/0) + 7, (y or 0/0) + 13, 5, 5)
				M_engine_pixel.rect(nil, g, "#ffffff", (mx or 0/0) + 15, (y or 0/0) + 17, 5, 3)
				M_engine_pixel.rect(nil, g, "#ffffff", (mx or 0/0) + 2, (y or 0/0) + 28, 24, 4)
				M_engine_pixel.rect(nil, g, "#ff5a6e", (mx or 0/0) + 6, (y or 0/0) + 26, 3, 3)
				M_engine_pixel.rect(nil, g, "#ffc53d", (mx or 0/0) + 17, (y or 0/0) + 27, 2, 2)
			end
		end
	end

	M.initLobby = function(self, api) M.A = api end

	M.lobbyPeople = function(self, dt)
		local game_ = M.A.game
		local r = M.A.renderer
		local me = M.A.player
		local seen = G.Set.new()
		local list = JS.arr({length = 0})
		G.hostHere:people():forEach(function(_, p)
				seen:add(p.nr)
				local o = M.others:get(p.nr)
				local skin = (if p.look ~= nil then p.look else "crimson")
				if not (o and o ~= 0 and o ~= "") or o.id ~= p.id then
					o = {id = p.id, f = M.A:makeOther(p.name, skin), skin = skin}
					M.others:set(p.nr, o)
				end
				if o.skin ~= skin then
					o.skin = skin
					o.f:setSkin(skin)
				end
				o.p = p
				local f = o.f
				if not (p.heard and p.heard ~= 0 and p.heard ~= "") then
					return
				end
				-- (not on the screen: nothing's done for them - however many there are, only those you see cost anything)
				if (p.x or 0/0) < (r.left or 0/0) - 30 or (p.x or 0/0) > ((JS.add(r.left, r.viewW) or 0/0) + 30 or 0/0) or (p.y or 0/0) < (r.top or 0/0) - 10 or (p.y or 0/0) > ((JS.add(r.top, r.viewH) or 0/0) + 60 or 0/0) then
					o.seen = false
					return
				end
				f.x = p.x
				f.y = p.y
				f.vx = p.vx
				f.vy = p.vy
				f.aim = p.aim
				f.facing = (if JS.truthy(math.fmod((p.flags or 0/0), 2)) then 1 else -1)
				local ground = math.fmod(math.floor((p.flags or 0/0) / 2), 2) == 1
				if ground and not (f.onGround and f.onGround ~= 0 and f.onGround ~= "") then
					if f.bounce then
						f.bounce(f, 20)
					end
				end
				f.onGround = ground
				f.crouch = math.fmod(math.floor((p.flags or 0/0) / 4), 2) == 1
				f.sprinting = math.fmod(math.floor((p.flags or 0/0) / 8), 2) == 1
				f:coast(dt, true, false)
				o.seen = true
				list:push(f)
			end)
		for _, nr in JS.nextItem, JS.concat(M.others:keys()), -1 do
			if not seen:has(nr) then
				M.others:delete(nr)
			end
		end
		list:push(me)
		game_.fighters = list
		G.hostHere:say(me.x, me.y, me.vx, me.vy, me.aim, (if (me.facing or 0/0) > 0 then 1 else 0) + (if me.onGround and me.onGround ~= 0 and me.onGround ~= "" then 2 else 0) + (if me.crouch and me.crouch ~= 0 and me.crouch ~= "" then 4 else 0) + (if me.sprinting and me.sprinting ~= 0 and me.sprinting ~= "" then 8 else 0))
	end

	-- names over heads, and what each is up to; the sign over the stall you're at
	M.drawLobbyOver = function(self, kit, u, W, H, open)
		local r = M.A.renderer
		local me = M.A.player
		local at = function(_, x, y)
				return JS.arr({[0] = ((x or 0/0) - (r.left or 0/0)) * (r.scale or 0/0), (((y or 0/0) - (r.top or 0/0)) * (r.scale or 0/0)), length = 2})
			end
		local name = function(_, f, text, col, sub)
				local x, y
				do
					local _t1 = at(nil, f.x, (f.y or 0/0) - 38)
					x = _t1[0]
					y = _t1[1]
				end
				local w = (kit:width(text, {size = 0.8}) or 0/0) + 10 * (u or 0/0)
				local h = 10 * (u or 0/0)
				kit:box((x or 0/0) - (w or 0/0) / 2, (y or 0/0) - h, w, h, M_ui_kit.K.pill, h / 2)
				kit:text(text, x, (y or 0/0) - 7.8 * (u or 0/0), {size = 0.8, color = col, align = "center", raw = true, edge = false})
				if sub and sub ~= 0 and sub ~= "" then
					local sw = (kit:width(sub, {small = true}) or 0/0) + 10 * (u or 0/0)
					kit:box((x or 0/0) - (sw or 0/0) / 2, (y or 0/0) - h - 11 * (u or 0/0), sw, 9 * (u or 0/0), M_ui_kit.K.blue, 4.5 * (u or 0/0))
					kit:text(sub, x, (y or 0/0) - h - 8.8 * (u or 0/0), {small = true, color = "#ffffff", align = "center", raw = true, edge = false, weight = 2})
				end
			end
		for _, o in JS.of(M.others:values()) do
			if o.seen and o.seen ~= 0 and o.seen ~= "" and o.p and o.p ~= 0 and o.p ~= "" then
				name(nil, o.f, JS.add(G.hostClan:tag(o.p.id), o.p.name), "#ffffff", M.DOES[o.p.doing])
			end
		end
		name(nil, me, JS.add(G.hostClan:tag(M.A:myId()), M.A:myName()), "#ffd86b", nil)
		if not (open and open ~= 0 and open ~= "") then
			return
		end
		local s = M.nearStation(nil, me)
		if s then
			local x, y
			do
				local _t1 = at(nil, ((s.x0 or 0/0) + (s.x1 or 0/0) or 0/0) / 2, 212 - (if s.go == "rooms" then 8 else 0))
				x = _t1[0]
				y = _t1[1]
			end
			local label = (if M.A.touch and M.A.touch ~= 0 and M.A.touch ~= "" then s.does else "E   " .. JS.str(s.does))
			local w = (kit:width(label) or 0/0) + 22 * (u or 0/0)
			local b = math.sin((G.performance:now() or 0/0) / 260) * (u or 0/0)
			kit:button("go:" .. JS.str(s.go), (x or 0/0) - (w or 0/0) / 2, math.max((if M.A.touch and M.A.touch ~= 0 and M.A.touch ~= "" then 66 else 34) * (u or 0/0), (y or 0/0) - 16 * (u or 0/0) + b), w, 18 * (u or 0/0), label, {kind = "primary"})
		end
	end

	-- the bar along the top: what you have, where to go
	M.drawLobbyBar = function(self, kit, u, W, H, inset)
		if kit.touch and kit.touch ~= 0 and kit.touch ~= "" then
			return M.drawLobbyTop(nil, kit, u, W, inset)
		end
		local y = 6 * (u or 0/0)
		local h = 20 * (u or 0/0)
		local tabs = JS.arr({[0] = JS.arr({[0] = "rooms", "PLAY", length = 2}), JS.arr({[0] = "shop", "SKILLS", length = 2}), JS.arr({[0] = "closet", "WARDROBE", length = 2}), JS.arr({[0] = "training", "TRAINING", length = 2}), JS.arr({[0] = "bots", "VS BOTS", length = 2}), (JS.arr({[0] = "clan", "CLAN", length = 2})), length = 6})
		local right = (W or 0/0) - 31 * (u or 0/0)
		local cw = M.drawCoins(nil, kit, u, right, y, true)
		right = right - ((cw or 0/0) + 5 * (u or 0/0) or 0/0)
		local ws = tabs:map(function(_, _p1)
				local l = _p1[1]
				return (kit:width(l, {size = 0.95}) or 0/0) + 18 * (u or 0/0)
			end)
		local gap = 4 * (u or 0/0)
		local all = ws:reduce(function(_, a, b) return (JS.add(a, b) or 0/0) + gap end, -gap)
		local left = math.max(6 * (u or 0/0), (inset or 0/0))
		local x = math.max(left, math.min(right - (all or 0/0), (W or 0/0) / 2 - (all or 0/0) / 2))
		tabs:forEach(function(_, _p1, i)
				local go, label = _p1[0], _p1[1]
				kit:button("go:" .. JS.str(go), x, y, ws[i], h, label, {kind = (if i and i ~= 0 and i == i then "normal" else "primary"), size = 0.95})
				x = (x or 0/0) + ((ws[i] or 0/0) + gap or 0/0)
			end)
		-- how many are about
		local n = G.hostHere:count()
		local t = JS.str(n) .. " IN THIS SERVER"
		local tw = (kit:width(t, {small = true}) or 0/0) + 20 * (u or 0/0)
		local ty = y + h + 5 * (u or 0/0)
		local tx = (W or 0/0) - 6 * (u or 0/0) - (tw or 0/0)
		kit:box(tx, ty, tw, 11 * (u or 0/0), M_ui_kit.K.pill, 5.5 * (u or 0/0))
		kit:box(tx + 6 * (u or 0/0), ty + 3.5 * (u or 0/0), 4 * (u or 0/0), 4 * (u or 0/0), "#4be08a", 2 * (u or 0/0))
		kit:text(t, tx + 14 * (u or 0/0), ty + 3.1 * (u or 0/0), {small = true, color = "#ffffff", raw = true, edge = false, weight = 2})
		local since = (G.performance:now() or 0/0) / 1000 - (G.hostWallet.gotAt or 0/0)
		if since < 4 then
			kit:toast("+" .. JS.str(G.hostWallet.got) .. " COINS", "#ffc53d")
		end
	end

	-- (a phone: what you have along the very top, beside Roblox's own buttons; where to go in a row of its own under it, big
	-- enough for a thumb, and clear of the chat's button at its left)
	M.drawLobbyTop = function(self, kit, u, W, inset)
		local edge = 6 * (u or 0/0) + (G.hostSafe(nil, 1) or 0/0)
		local tabs = JS.arr({[0] = JS.arr({[0] = "rooms", "PLAY", length = 2}), JS.arr({[0] = "shop", "SKILLS", length = 2}), JS.arr({[0] = "closet", "WARDROBE", length = 2}), JS.arr({[0] = "training", "TRAINING", length = 2}), JS.arr({[0] = "bots", "VS BOTS", length = 2}), (JS.arr({[0] = "clan", "CLAN", length = 2})), length = 6})
		local right = (W or 0/0) - (edge or 0/0) - 31 * (u or 0/0)
		right = right - ((M.drawCoins(nil, kit, u, right, 5 * (u or 0/0), true, 22 * (u or 0/0)) or 0/0) + 6 * (u or 0/0) or 0/0)
		local n = G.hostHere:count()
		local t = JS.str(n) .. " HERE"
		local tw = (kit:width(t, {small = true, weight = 2}) or 0/0) + 19 * (u or 0/0)
		if right - (tw or 0/0) > (inset or 0/0) then
			kit:box(right - (tw or 0/0), 9 * (u or 0/0), tw, 14 * (u or 0/0), M_ui_kit.K.pill, 7 * (u or 0/0))
			kit:box(right - (tw or 0/0) + 6 * (u or 0/0), 14 * (u or 0/0), 4 * (u or 0/0), 4 * (u or 0/0), "#4be08a", 2 * (u or 0/0))
			kit:text(t, right - (tw or 0/0) + 13 * (u or 0/0), 13.6 * (u or 0/0), {small = true, color = "#ffffff", raw = true, edge = false, weight = 2})
		end
		local left = (JS.add(G.hostSafe(nil, -1), G.hostTalk(nil)) or 0/0) + 6 * (u or 0/0)
		local room = (W or 0/0) - (edge or 0/0) - (left or 0/0)
		local gap = 4 * (u or 0/0)
		local words = tabs:map(function(_, _p1)
				local l = _p1[1]
				return kit:width(l)
			end)
		local all = (words:reduce(function(_, a, b) return JS.add(a, b) end, 0) or 0/0) + gap * (tabs.length - 1)
		local pad = math.max(6 * (u or 0/0), math.min(24 * (u or 0/0), (room - (all or 0/0)) / tabs.length))
		local wide = (all or 0/0) + pad * tabs.length
		local x = math.max((left or 0/0), math.min((W or 0/0) - (edge or 0/0) - (wide or 0/0), (W or 0/0) / 2 - (wide or 0/0) / 2))
		tabs:forEach(function(_, _p1, i)
				local go, label = _p1[0], _p1[1]
				kit:button("go:" .. JS.str(go), x, 34 * (u or 0/0), (words[i] or 0/0) + pad, 27 * (u or 0/0), label, {kind = (if i and i ~= 0 and i == i then "normal" else "primary")})
				x = (x or 0/0) + (((words[i] or 0/0) + pad or 0/0) + gap or 0/0)
			end)
		if (G.performance:now() or 0/0) / 1000 - (G.hostWallet.gotAt or 0/0) < 4 then
			kit:toast("+" .. JS.str(G.hostWallet.got) .. " COINS", "#ffc53d")
		end
	end

	-- your coins, in a pill; (x, y): its right end, or its left. How wide it is.
	M.drawCoins = function(self, kit, u, x, y, right, h)
		if right == nil then
			right = false
		end
		if h == nil then
			h = 20 * (u or 0/0)
		end
		local t = (if G.hostWallet.ready and G.hostWallet.ready ~= 0 and G.hostWallet.ready ~= "" then G.String(nil, G.hostWallet.coins) else "...")
		local w = (kit:width(t) or 0/0) + 26 * (u or 0/0)
		local x0 = (if right then (x or 0/0) - (w or 0/0) else x)
		kit:box(x0, y, w, h, M_ui_kit.K.tile, (h or 0/0) / 2, M_ui_kit.K.edge, u)
		M.coin(nil, kit, u, (x0 or 0/0) + 5 * (u or 0/0), ((y or 0/0) + (h or 0/0) / 2 or 0/0) - 5.5 * (u or 0/0), 11 * (u or 0/0))
		kit:text(t, (x0 or 0/0) + 20 * (u or 0/0), ((y or 0/0) + (h or 0/0) / 2 or 0/0) - 3.5 * (u or 0/0), {color = "#ffffff", raw = true, edge = false, weight = 3})
		return w
	end

	M.coin = function(self, kit, u, x, y, s)
		kit:box(x, y, s, s, "#ffc53d", (s or 0/0) / 2, "#e89a00", math.max(1, (s or 0/0) * 0.09))
		kit:box((x or 0/0) + (s or 0/0) * 0.4, (y or 0/0) + (s or 0/0) * 0.24, (s or 0/0) * 0.2, (s or 0/0) * 0.52, "#e89a00", (s or 0/0) * 0.08)
	end

	M.openShop = function(self, key)
		if key == nil then
			key = nil
		end
		local at = M.goods(nil):findIndex(function(_, s) return s.key == (if key ~= nil then key else M.A:mySkill()) end)
		M.shop.sel = math.max(0, (at or 0/0))
		M.shop.top = (if M.shop.view and M.shop.view ~= 0 and M.shop.view ~= "" then math.max(0, math.min((M.shop.view.all or 0/0) - (M.shop.view.rows or 0/0), math.floor((M.shop.sel or 0/0) / (M.shop.view.cols or 0/0)) - 1)) else 0)
		M.shop.sure = nil
	end

	-- what's come of it: 'close', 'wear', 'try' (and which)
	M.shopInput = function(self, kit, input)
		local l = M.goods(nil)
		local n = JS.len(l)
		local c = kit.click
		local v = M.shop.view
		local cols
		do
			local _t1 = v and v.cols
			cols = (if _t1 ~= nil then _t1 else 5)
		end
		local was = M.shop.sel
		if c == "shop:close" or JS.truthy(input:wasPressed("Escape", "KeyE")) then
			return {["do"] = "close"}
		end
		if JS.truthy(input:wasPressed("KeyA", "ArrowLeft")) then
			M.shop.sel = math.max(0, (M.shop.sel or 0/0) - 1)
		end
		if JS.truthy(input:wasPressed("KeyD", "ArrowRight")) then
			M.shop.sel = math.min((n or 0/0) - 1, ((M.shop.sel or 0/0) + 1 or 0/0))
		end
		if JS.truthy(input:wasPressed("KeyW", "ArrowUp")) then
			M.shop.sel = math.max(0, (M.shop.sel or 0/0) - (cols or 0/0))
		end
		if JS.truthy(input:wasPressed("KeyS", "ArrowDown")) then
			M.shop.sel = math.min((n or 0/0) - 1, ((M.shop.sel or 0/0) + (cols or 0/0) or 0/0))
		end
		if v and v ~= 0 and v ~= "" then
			local step = (if input.wheel and input.wheel ~= 0 and input.wheel ~= "" then math.sign((input.wheel or 0/0)) else 0) + (if c == "shop:up" then -1 else (if c == "shop:down" then 1 else 0))
			local row = math.floor((M.shop.sel or 0/0) / (cols or 0/0))
			if M.shop.sel ~= was then
				M.shop.top = math.max(math.min((M.shop.top or 0/0), row), row - (v.rows or 0/0) + 1)
			end
			M.shop.top = math.max(0, math.min((v.all or 0/0) - (v.rows or 0/0), ((M.shop.top or 0/0) + step or 0/0)))
		end
		if JS.truthy(c and JS.S.startsWith(c, "shop:it:")) then
			M.shop.sel = JS.num(JS.S.slice(c, 8))
		end
		if M.shop.sel ~= was then
			M.shop.sure = nil
		end
		local s = l[M.shop.sel]
		local enter = input:wasPressed("Enter", "Space")
		if c == "shop:try" then
			return {["do"] = "try", key = s.key}
		end
		if c == "shop:go" or enter and enter ~= 0 and enter ~= "" then
			if JS.truthy(G.hostWallet:has(s.key)) then
				return {["do"] = "wear", key = s.key}
			end
			if (G.hostWallet.coins or 0/0) < (G.hostWallet:price(s.key) or 0/0) then
				return nil
			end
			-- (once to ask, once more to buy)
			if M.shop.sure == s.key and (G.performance:now() or 0/0) - (M.shop.sureT or 0/0) < 4000 then
				M.shop.sure = nil
				G.hostWallet:buy(s.key)
			else
				M.shop.sure = s.key
				M.shop.sureT = G.performance:now()
			end
		end
		return nil
	end

	M.drawShop = function(self, kit, u, W, H)
		kit:shade(0.6)
		local l = M.goods(nil)
		local mine = M.A:mySkill()
		local s = l[M.shop.sel]
		local t = kit.touch
		local pw = math.min((kit.room or 0/0) - 12 * (u or 0/0), 470 * (u or 0/0))
		local ph = math.min((H or 0/0) - 12 * (u or 0/0), 268 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.floor((H or 0/0) / 2 - ph / 2 + 0.5)
		local y0 = (kit:panel(px, py, pw, ph, {title = "SKILL SHOP"}) or 0/0) + 6 * (u or 0/0)
		if t and t ~= 0 and t ~= "" then
			kit:shut("shop:close", px, py, pw)
		else
			kit:button("shop:close", px + pw - 24 * (u or 0/0), py + 4 * (u or 0/0), 18 * (u or 0/0), 16 * (u or 0/0), "X", {kind = "danger"})
		end
		M.drawCoins(nil, kit, u, px + pw - (if t and t ~= 0 and t ~= "" then 36 else 30) * (u or 0/0), py + (if t and t ~= 0 and t ~= "" then 3 else 4) * (u or 0/0), true, 16 * (u or 0/0))
		-- the skills
		local side = math.min(158 * (u or 0/0), pw * 0.36)
		local gw = pw - side - 26 * (u or 0/0)
		local gap = 4 * (u or 0/0)
		local cols = math.max(3, math.floor((gw + gap) / (56 * (u or 0/0))))
		local tw = math.floor((gw - gap * (cols - 1)) / cols)
		local least = 48 * (u or 0/0)
		local room = py + ph - 8 * (u or 0/0) - (y0 or 0/0)
		local all = math.ceil((JS.len(l) or 0/0) / cols)
		local rows = math.max(1, math.min(all, math.floor((room + gap) / (least + gap))))
		local th = math.min(60 * (u or 0/0), (room + gap) / rows - gap)
		local dy = (th - least) / 2
		M.shop.view = {cols = cols, rows = rows, all = all}
		M.shop.top = math.max(0, math.min(all - rows, (M.shop.top or 0/0)))
		l:forEach(function(_, k, i)
				local r = math.floor((i or 0/0) / cols) - (M.shop.top or 0/0)
				if r < 0 or r >= rows then
					return
				end
				local x = px + 8 * (u or 0/0) + math.fmod((i or 0/0), cols) * (tw + gap)
				local y = (y0 or 0/0) + r * (th + gap)
				local id = "shop:it:" .. JS.str(i)
				local own = G.hostWallet:has(k.key)
				local on = k.key == mine
				kit:card(x, y, tw, th, i == M.shop.sel, kit.hover == id)
				kit:pic(k.img, x + (tw - 24 * (u or 0/0)) / 2, ((y or 0/0) + dy or 0/0) + 4 * (u or 0/0), 24 * (u or 0/0), M.tier(nil, k.key)[2])
				kit:text(k.name, x + tw / 2, ((y or 0/0) + dy or 0/0) + 31 * (u or 0/0), {small = true, weight = 2, align = "center", max = tw - 2 * (u or 0/0), color = M_ui_kit.K.text})
				if on then
					kit:text("IN USE", x + tw / 2, ((y or 0/0) + dy or 0/0) + 39 * (u or 0/0), {small = true, weight = 2, align = "center", color = "#8fb0ff"})
				elseif own and own ~= 0 and own ~= "" then
					kit:text("OWNED", x + tw / 2, ((y or 0/0) + dy or 0/0) + 39 * (u or 0/0), {small = true, align = "center", color = M_ui_kit.K.green})
				else
					local t = G.String(nil, G.hostWallet:price(k.key))
					local w = (kit:width(t, {small = true, weight = 2}) or 0/0) + 8 * (u or 0/0)
					M.coin(nil, kit, u, x + tw / 2 - (w or 0/0) / 2, ((y or 0/0) + dy or 0/0) + 38.6 * (u or 0/0), 5.6 * (u or 0/0))
					kit:text(t, x + tw / 2 - (w or 0/0) / 2 + 8 * (u or 0/0), ((y or 0/0) + dy or 0/0) + 39 * (u or 0/0), {small = true, weight = 2, color = (if (G.hostWallet.coins or 0/0) >= (G.hostWallet:price(k.key) or 0/0) then M_ui_kit.K.gold else M_ui_kit.K.red)})
				end
				kit:hit(id, x, y, tw, th)
			end)
		kit:scrollbar("shop", px + pw - side - 14 * (u or 0/0), y0, rows * (th + gap) - gap, M.shop.top, rows, all)
		-- the one picked
		local x = px + pw - side - 6 * (u or 0/0)
		local sh = py + ph - 8 * (u or 0/0) - (y0 or 0/0)
		local own = G.hostWallet:has(s.key)
		local price = G.hostWallet:price(s.key)
		local rank, rc
		do
			local _t1 = M.tier(nil, s.key)
			rank = _t1[1]
			rc = _t1[2]
		end
		kit:box(x, y0, side, sh, M_ui_kit.K.panelHi, 6 * (u or 0/0))
		kit:surface(x, y0, side, sh, true)
		local big = math.min(44 * (u or 0/0), sh * 0.24)
		kit:pic(s.img, x + 8 * (u or 0/0), (y0 or 0/0) + 8 * (u or 0/0), big, rc)
		JS.S.slice(kit:wrap(s.name, (side - big - 20 * (u or 0/0)) * 0.62), 0, 2):forEach(function(_, t, i)
				return kit:text(t, x + big + 14 * (u or 0/0), (y0 or 0/0) + (10 + (i or 0/0) * 10) * (u or 0/0), {weight = 3, max = side - big - 20 * (u or 0/0)})
			end)
		kit:text(rank, x + big + 14 * (u or 0/0), (y0 or 0/0) + 32 * (u or 0/0), {small = true, weight = 2, color = rc, max = side - big - 20 * (u or 0/0)})
		kit:text("READY EVERY " .. JS.str(JS.num(JS.S.toFixed(M.A:cooldown(s.key), 1))) .. " S", x + big + 14 * (u or 0/0), (y0 or 0/0) + 40 * (u or 0/0), {small = true, color = M_ui_kit.K.muted, max = side - big - 20 * (u or 0/0)})
		local foot = ((y0 or 0/0) + sh or 0/0) - (if t and t ~= 0 and t ~= "" then 56 else 45) * (u or 0/0)
		local lines = kit:wrap(s.desc, side - 16 * (u or 0/0))
		local most = math.floor((foot - (((y0 or 0/0) + big or 0/0) + 16 * (u or 0/0) or 0/0)) / (7 * (u or 0/0)))
		JS.S.slice(lines, 0, most):forEach(function(_, t, i)
				return kit:text(t, x + 8 * (u or 0/0), (((y0 or 0/0) + big or 0/0) + 16 * (u or 0/0) or 0/0) + (i or 0/0) * 7 * (u or 0/0), {small = true, color = M_ui_kit.K.text})
			end)
		kit:button("shop:try", x + 8 * (u or 0/0), foot + 2 * (u or 0/0), side - 16 * (u or 0/0), (if t and t ~= 0 and t ~= "" then 21 else 15) * (u or 0/0), "TRY IT IN TRAINING", {size = 0.8})
		local sure = M.shop.sure == s.key and (G.performance:now() or 0/0) - (M.shop.sureT or 0/0) < 4000
		local label = (if mine == s.key then "IN USE" else (if own and own ~= 0 and own ~= "" then "USE THIS SKILL" else (if G.hostWallet.busy and G.hostWallet.busy ~= 0 and G.hostWallet.busy ~= "" then "ONE MOMENT..." else (if (G.hostWallet.coins or 0/0) < (price or 0/0) then JS.str((price or 0/0) - (G.hostWallet.coins or 0/0)) .. " MORE COINS" else (if sure then "SURE? CLICK AGAIN" else "BUY   " .. JS.str(price))))))
		kit:button("shop:go", x + 8 * (u or 0/0), foot + (if t and t ~= 0 and t ~= "" then 27 else 21) * (u or 0/0), side - 16 * (u or 0/0), (if t and t ~= 0 and t ~= "" then 25 else 18) * (u or 0/0), label, {kind = "primary", disabled = mine == s.key or (not (own and own ~= 0 and own ~= "") and (if G.hostWallet.busy and G.hostWallet.busy ~= 0 and G.hostWallet.busy ~= "" and G.hostWallet.busy == G.hostWallet.busy then G.hostWallet.busy else (G.hostWallet.coins or 0/0) < (price or 0/0)))})
		if (G.performance:now() or 0/0) / 1000 - (G.hostWallet.noteAt or 0/0) < 3 then
			kit:toast(G.hostWallet.note)
		end
	end
end
local function run()
	M_arena_level.THEMES.lobby = JS.ordered({ambient = "#eceeff", back = "sky", sky = JS.arr({[0] = "#070a1c", "#141a42", "#3a2a5e", length = 3}), solid = JS.arr({[0] = "#1c2342", "#171d38", "#5f74b8", "#5f74b8", "#232b50", length = 5}), plat = JS.arr({[0] = "#6d82c6", "#333f70", "#1f2748", length = 3})}, {"ambient", "back", "sky", "solid", "plat"})
	M.FLOOR = 20
	-- what there is to walk up to: x0..x1 px; go: what it opens (see openStation)
	M.STATIONS = JS.arr({[0] = JS.ordered({
			go = "training",
			name = "TRAINING",
			does = "TRY EVERY GUN AND SKILL",
			x0 = 40,
			x1 = 136,
			c = "#12b886",
			c2 = "#0c9a70",
		}, {"go", "name", "does", "x0", "x1", "c", "c2"}), JS.ordered({
			go = "closet",
			name = "WARDROBE",
			does = "CHANGE YOUR LOOK",
			x0 = 216,
			x1 = 328,
			c = "#f06595",
			c2 = "#d6487a",
		}, {"go", "name", "does", "x0", "x1", "c", "c2"}), JS.ordered({
			go = "rooms",
			name = "FIND A ROOM",
			does = "PLAY WITH OTHERS",
			x0 = 464,
			x1 = 624,
			c = "#3b78ff",
			c2 = "#2a5bd0",
		}, {"go", "name", "does", "x0", "x1", "c", "c2"}), JS.ordered({
			go = "shop",
			name = "SKILL SHOP",
			does = "BUY NEW SKILLS",
			x0 = 760,
			x1 = 872,
			c = "#ff9f1c",
			c2 = "#e07f00",
		}, {"go", "name", "does", "x0", "x1", "c", "c2"}), JS.ordered({
			go = "bots",
			name = "VS BOTS",
			does = "A MATCH OF YOUR OWN",
			x0 = 952,
			x1 = 1048,
			c = "#845ef7",
			c2 = "#6741d9",
		}, {"go", "name", "does", "x0", "x1", "c", "c2"}), (JS.ordered({
			go = "clan",
			name = "CLANS",
			does = "MAKE OR JOIN A CLAN",
			x0 = 1128,
			x1 = 1232,
			c = "#ff5a6e",
			c2 = "#d23a50",
		}, {"go", "name", "does", "x0", "x1", "c", "c2"})), length = 6})
	M.MAP = JS.ordered({
			name = "LOBBY",
			w = 80,
			h = 24,
			theme = "lobby",
			pad = 0,
			build = function(self, L)
			L:fill(0, 20, (L.w or 0/0) - 1, (JS.get(L, "h", "get_h") or 0/0) - 1, 1)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 17, 10, 12, length = 3}), JS.arr({[0] = 14, 9, 11, length = 3}), JS.arr({[0] = 11, 13, 20, length = 3}), JS.arr({[0] = 17, 22, 24, length = 3}), JS.arr({[0] = 14, 25, 27, length = 3}), JS.arr({[0] = 8, 29, 38, length = 3}), JS.arr({[0] = 14, 40, 42, length = 3}), JS.arr({[0] = 17, 43, 45, length = 3}), JS.arr({[0] = 11, 47, 55, length = 3}), JS.arr({[0] = 17, 56, 58, length = 3}), JS.arr({[0] = 14, 57, 59, length = 3}), JS.arr({[0] = 8, 60, 64, length = 3}), JS.arr({[0] = 8, 4, 8, length = 3}), JS.arr({[0] = 14, 66, 68, length = 3}), (JS.arr({[0] = 11, 71, 76, length = 3})), length = 15}), -1 do
				local y, a, b = _v[0], _v[1], _v[2]
				L:row(y, a, b, 2)
			end
			L:pad(28, 20)
			L:pad(40, 20)
			L:spawn(31, 20)
			L:spawn(33, 20)
			L:spawn(35, 20)
			L:spawn(37, 20)
			L:spawn(29, 20)
			L:spawn(39, 20)
		end,
		}, {"name", "w", "h", "theme", "pad", "build"})
	M.hash = function(_, i, s)
			if s == nil then
				s = 0
			end
			local v = math.sin((i or 0/0) * 127.1 + (s or 0/0) * 311.7) * 43758.5453
			return v - math.floor(v)
		end
	M.lobbyArt = function(_, icons, guns)
			M.MAP.icons = icons
			M.MAP.art = guns
		end
	-- ---------- who's in it ----------
	M.A = nil
	M.others = G.Map.new()
	M.nearStation = function(_, f)
			return (if math.abs((f.y or 0/0) - 320) < 6 then (M.STATIONS:find(function(_, s) return (f.x or 0/0) > (s.x0 or 0/0) - 6 and (f.x or 0/0) < ((s.x1 or 0/0) + 6 or 0/0) end)) or nil else nil)
		end
	M.lobbyClear = function(_) return M.others:clear() end
	-- ---------- what's over it ----------
	M.DOES = JS.ordered({rooms = "LOOKING FOR A ROOM", room = "IN A ROOM"}, {"rooms", "room"})
	-- ---------- the skill shop ----------
	M.TIERS = JS.arr({[0] = JS.arr({[0] = 0, "YOURS FROM THE START", "#52639f", length = 3}), JS.arr({[0] = 450, "COMMON", "#12b886", length = 3}), JS.arr({[0] = 800, "RARE", "#3b78ff", length = 3}), JS.arr({[0] = 1300, "EPIC", "#845ef7", length = 3}), (JS.arr({[0] = 1000000000, "LEGENDARY", "#ff9f1c", length = 3})), length = 5})
	M.tier = function(_, k)
			return M.TIERS:find(function(_, _p1)
				local most = _p1[0]
				return (G.hostWallet:price(k) or 0/0) <= (most or 0/0)
			end)
		end
	M.shop = JS.ordered({sel = 0, top = 0, view = nil, sure = nil, sureT = 0}, {"sel", "top", "view", "sure", "sureT"})
	M.goods = function(_)
			if M.shop.list == nil then
				M.shop.list = JS.concat(M.A.SKILL_INFO):map(function(_, s, i) return {s = s, i = i} end):sort(function(_, a, b)
					local _t1 = (G.hostWallet:price(a.s.key) or 0/0) - (G.hostWallet:price(b.s.key) or 0/0)
					return (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else (a.i or 0/0) - (b.i or 0/0))
				end):map(function(_, q) return q.s end)
			end
			local _t1 = M.shop.list
			return _t1
		end
end
return hoist, run
end
