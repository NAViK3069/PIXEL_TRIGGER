-- ui/font.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["ui/font.js"]
local function hoist()
	M.textWidth = function(self, text, size)
		if size == nil then
			size = 1
		end
		return (JS.len(text) or 0/0) * 4 * (size or 0/0) - (size or 0/0)
	end

	-- Draws text with its top-left at (x, y); `u` is the screen size of one font pixel.
	M.drawText = function(self, ctx, text, x, y, u, color, shadow)
	-- (the same words come up frame after frame: each is drawn once, and kept as a picture)
	if shadow == nil then shadow = "#050604" end
	text = JS.S.toUpperCase(G.String(nil, text))
	if text == "" or not (u > 0) then return end
	if not shadow or shadow == "" then shadow = "-" end
	do   -- (on the screen itself: Roblox's own letters, no wider than these are)
		local cap, room = 5 * u, (#text * 4 - 1) * u
		local w = G.hostTextWidth(nil, text, cap, 2)
		local k = if w and w > room then math.max(0.72, room / w) else 1
		if w and G.hostText(nil, ctx, text, x + (room - w * k) / 2 * (if k > 0.72 then 0 else 1), y + cap * (1 - k) / 2, cap * k, color, "left", 2, shadow ~= "-") then return end
	end
	local c = JS.CV.keep("t" .. u .. color .. shadow .. text, math.ceil(#text * 4 * u), math.ceil(6 * u), function(g)
		for pass = if shadow == "-" then 2 else 1, 2 do
			g.fillStyle = if pass == 1 then shadow else color
			local oy = if pass == 1 then u else 0
			for n = 1, #text do
				local ch = string.sub(text, n, n)
				local bits = M.GLYPHS[ch] or M.GLYPHS[tonumber(ch) or " "] or M.GLYPHS[" "]
				for i = 0, 14 do
					if string.byte(bits, i + 1) == 49 then g:fillRect((n - 1) * 4 * u + i % 3 * u, oy + i // 3 * u, u, u) end
				end
			end
		end
	end)
	ctx.fillStyle = color
	ctx:drawImage(c, x, y)
end

	M.bigWidth = function(self, text, size)
		if size == nil then
			size = 1
		end
		return #G.String(nil, text) * 6 * (size or 0/0) - (size or 0/0)
	end

	-- The big font, top-left at (x, y); `u` is the screen size of one font pixel.
	M.drawBig = function(self, ctx, text, x, y, u, color, shadow)
	-- (the same words come up frame after frame: each is drawn once, and kept as a picture)
	if shadow == nil then shadow = "#050604" end
	text = JS.S.toUpperCase(G.String(nil, text))
	if text == "" or not (u > 0) then return end
	if not shadow or shadow == "" then shadow = "-" end
	do   -- (on the screen itself: Roblox's own letters, no wider than these are)
		local cap, room = 7 * u, (#text * 6 - 1) * u
		local w = G.hostTextWidth(nil, text, cap, 2)
		local k = if w and w > room then math.max(0.72, room / w) else 1
		if w and G.hostText(nil, ctx, text, x + (room - w * k) / 2 * (if k > 0.72 then 0 else 1), y + cap * (1 - k) / 2, cap * k, color, "left", 2, shadow ~= "-") then return end
	end
	local c = JS.CV.keep("b" .. u .. color .. shadow .. text, math.ceil(#text * 6 * u), math.ceil(8 * u), function(g)
		for pass = if shadow == "-" then 2 else 1, 2 do
			g.fillStyle = if pass == 1 then shadow else color
			local oy = if pass == 1 then u else 0
			for n = 1, #text do
				local ch = string.sub(text, n, n)
				local bits = M.GLYPHS7[ch] or M.GLYPHS7[tonumber(ch) or " "] or M.GLYPHS7[" "]
				for i = 0, 34 do
					if string.byte(bits, i + 1) == 49 then g:fillRect((n - 1) * 6 * u + i % 5 * u, oy + i // 5 * u, u, u) end
				end
			end
		end
	end)
	ctx.fillStyle = color
	ctx:drawImage(c, x, y)
end
end
local function run()
	-- Tiny 3x5 pixel font for the HUD. Each glyph is 15 bits, row by row.
	M.GLYPHS = JS.ordered({
			["0"] = "111101101101111",
			["1"] = "010110010010111",
			["2"] = "111001111100111",
			["3"] = "111001111001111",
			["4"] = "101101111001001",
			["5"] = "111100111001111",
			["6"] = "111100111101111",
			["7"] = "111001010010010",
			["8"] = "111101111101111",
			["9"] = "111101111001111",
			A = "010101111101101",
			B = "110101110101110",
			C = "011100100100011",
			D = "110101101101110",
			E = "111100110100111",
			F = "111100110100100",
			G = "011100101101011",
			H = "101101111101101",
			I = "111010010010111",
			J = "001001001101010",
			K = "101101110101101",
			L = "100100100100111",
			M = "101111111101101",
			N = "110101101101101",
			O = "010101101101010",
			P = "110101110100100",
			Q = "010101101110011",
			R = "110101110101101",
			S = "011100010001110",
			T = "111010010010010",
			U = "101101101101111",
			V = "101101101101010",
			W = "101101111111101",
			X = "101101010101101",
			Y = "101101010010010",
			Z = "111001010100111",
			["/"] = "001001010100100",
			["\\"] = "100100010001001",
			["$"] = "011110010011110",
			["-"] = "000000111000000",
			[":"] = "000010000010000",
			["."] = "000000000000010",
			["["] = "110100100100110",
			["]"] = "011001001001011",
			["!"] = "010010010000010",
			["+"] = "000010111010000",
			[" "] = "000000000000000",
			["?"] = "111001011000010",
			["%"] = "101001010100101",
			[">"] = "100010001010100",
			["<"] = "001010100010001",
			["="] = "000111000111000",
			[","] = "000000000010100",
			["("] = "010100100100010",
			[")"] = "010001001001010",
			["#"] = "101111101111101",
			["*"] = "000101010101000",
		}, {"0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", "/", "\\", "$", "-", ":", ".", "[", "]", "!", "+", " ", "?", "%", ">", "<", "=", ",", "(", ")", "#", "*"})
	M.GLYPH_W = 3
	M.GLYPH_H = 5
	-- A bigger 5x7 font, for menus and headings - easier to read than the tiny
	-- one. Each glyph is seven rows of five bits, top to bottom.
	M.GLYPHS7 = JS.ordered({
			A = "01110 10001 10001 11111 10001 10001 10001",
			B = "11110 10001 10001 11110 10001 10001 11110",
			C = "01110 10001 10000 10000 10000 10001 01110",
			D = "11100 10010 10001 10001 10001 10010 11100",
			E = "11111 10000 10000 11110 10000 10000 11111",
			F = "11111 10000 10000 11110 10000 10000 10000",
			G = "01110 10001 10000 10111 10001 10001 01111",
			H = "10001 10001 10001 11111 10001 10001 10001",
			I = "01110 00100 00100 00100 00100 00100 01110",
			J = "00111 00010 00010 00010 00010 10010 01100",
			K = "10001 10010 10100 11000 10100 10010 10001",
			L = "10000 10000 10000 10000 10000 10000 11111",
			M = "10001 11011 10101 10101 10001 10001 10001",
			N = "10001 10001 11001 10101 10011 10001 10001",
			O = "01110 10001 10001 10001 10001 10001 01110",
			P = "11110 10001 10001 11110 10000 10000 10000",
			Q = "01110 10001 10001 10001 10101 10010 01101",
			R = "11110 10001 10001 11110 10100 10010 10001",
			S = "01111 10000 10000 01110 00001 00001 11110",
			T = "11111 00100 00100 00100 00100 00100 00100",
			U = "10001 10001 10001 10001 10001 10001 01110",
			V = "10001 10001 10001 10001 10001 01010 00100",
			W = "10001 10001 10001 10101 10101 10101 01010",
			X = "10001 10001 01010 00100 01010 10001 10001",
			Y = "10001 10001 10001 01010 00100 00100 00100",
			Z = "11111 00001 00010 00100 01000 10000 11111",
			[0] = "01110 10001 10011 10101 11001 10001 01110",
			[1] = "00100 01100 00100 00100 00100 00100 01110",
			[2] = "01110 10001 00001 00010 00100 01000 11111",
			[3] = "11111 00010 00100 00010 00001 10001 01110",
			[4] = "00010 00110 01010 10010 11111 00010 00010",
			[5] = "11111 10000 11110 00001 00001 10001 01110",
			[6] = "00110 01000 10000 11110 10001 10001 01110",
			[7] = "11111 00001 00010 00100 01000 01000 01000",
			[8] = "01110 10001 10001 01110 10001 10001 01110",
			[9] = "01110 10001 10001 01111 00001 00010 01100",
			[" "] = "00000 00000 00000 00000 00000 00000 00000",
			["."] = "00000 00000 00000 00000 00000 01100 01100",
			[","] = "00000 00000 00000 00000 01100 00100 01000",
			[":"] = "00000 01100 01100 00000 01100 01100 00000",
			["-"] = "00000 00000 00000 11111 00000 00000 00000",
			["+"] = "00000 00100 00100 11111 00100 00100 00000",
			["/"] = "00000 00001 00010 00100 01000 10000 00000",
			["!"] = "00100 00100 00100 00100 00100 00000 00100",
			["?"] = "01110 10001 00001 00010 00100 00000 00100",
			["'"] = "01100 00100 01000 00000 00000 00000 00000",
			["("] = "00010 00100 01000 01000 01000 00100 00010",
			[")"] = "01000 00100 00010 00010 00010 00100 01000",
			["<"] = "00010 00100 01000 10000 01000 00100 00010",
			[">"] = "01000 00100 00010 00001 00010 00100 01000",
			["%"] = "11000 11001 00010 00100 01000 10011 00011",
			["#"] = "01010 01010 11111 01010 11111 01010 01010",
			["*"] = "00000 00100 10101 01110 10101 00100 00000",
			["="] = "00000 00000 11111 00000 11111 00000 00000",
			["["] = "01110 01000 01000 01000 01000 01000 01110",
			["]"] = "01110 00010 00010 00010 00010 00010 01110",
			_ = "00000 00000 00000 00000 00000 00000 11111",
			["&"] = "01100 10010 10100 01000 10101 10010 01101",
		}, {"A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, " ", ".", ",", ":", "-", "+", "/", "!", "?", "'", "(", ")", "<", ">", "%", "#", "*", "=", "[", "]", "_", "&"})
	for _, k in JS.keyList(M.GLYPHS7) do
		M.GLYPHS7[k] = JS.S.replace(M.GLYPHS7[k], JS.regex("/ /g"), "")
	end
	M.BIG_W = 5
	M.BIG_H = 7
end
return hoist, run
end
