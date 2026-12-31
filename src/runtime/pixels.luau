-- What the screens over the game are made of, in pixels: the words (the original's two little fonts, their letters only
-- as wide as they are) and the boxes' stepped corners. Each is a small white picture, coloured by whoever shows it.
return function(CV)
	local P = {}
	local floor, max, min, abs = math.floor, math.max, math.min, math.abs
	local FONTS = {}                 -- [rows] = { [letter] = { w = , [y] = { x, x.. } } }
	-- (the letters: from the game's own font.js, when it's there)
	-- (it's asked for before the game's modules have run: when there's nothing yet, again at the first words)
	local from
	function P.fonts(M)
		from = M
		if not (M and M.GLYPHS and M.GLYPHS7) then return end
		local more = {
			[5] = { ["'"] = "010010000000000", ["_"] = "000000000000111", ["&"] = "010101010101011", ["|"] = "010010010010010", ['"'] = "101101000000000" },
			[7] = { ["|"] = "00100001000010000100001000010000100", ["$"] = "00100011111010001110001011111000100", ['"'] = "01010010100101000000000000000000000", ["\\"] = "00000100000100000100000100000100000", [";"] = "00000011000110000000011000010001000" },
		}
		for rows, t in { [5] = M.GLYPHS, [7] = M.GLYPHS7 } do
			local cols, font = if rows == 5 then 3 else 5, {}
			local function put(ch, bits)
				local x0, x1 = cols, -1
				for i = 0, rows * cols - 1 do if string.byte(bits, i + 1) == 49 then x0 = min(x0, i % cols); x1 = max(x1, i % cols) end end
				if x1 < 0 then font[ch] = { w = if rows == 5 then 2 else 3 }; return end
				if string.find(ch, "[%d%-+=]") then x0, x1 = 0, cols - 1 end   -- (numbers all take the same room: they change where they stand)
				local g = { w = x1 - x0 + 1 }
				for i = 0, rows * cols - 1 do if string.byte(bits, i + 1) == 49 then g[#g + 1] = i // cols * 8 + i % cols - x0 end end
				font[ch] = g
			end
			for k, bits in t do if type(bits) == "string" then put(tostring(k), (string.gsub(bits, " ", ""))) end end
			for i = 0, 9 do local b = t[i]; if type(b) == "string" then put(tostring(i), (string.gsub(b, " ", ""))) end end
			for k, bits in more[rows] do if not font[k] then put(k, bits) end end
			-- (in three pixels an M, an N and a W all look the same: these get the room they need)
			if rows == 5 then
				for ch, bits in { M = "1000111011101011000110001", N = "10011101101110011001", W = "1000110001101011010101010", Q = "01101001100110110111" } do
					local n = #bits // 5
					local g = { w = n }
					for i = 0, #bits - 1 do if string.byte(bits, i + 1) == 49 then g[#g + 1] = i // n * 8 + i % n end end
					font[ch] = g
				end
			end
			FONTS[rows] = font
		end
		P.ready = true
	end
	function P.can() if not P.ready then P.fonts(from) end return P.ready end
	-- capitals `cap` of the screen's pixels tall: which font, and how many pixels to one of its own
	-- (whole ones, so every one's as big as the next; fine: a phone's screen has several to each, and needs no such care)
	local fits = {}
	function P.fit(cap, fine)
		if fine then return 7, max(0.8, cap / 7) end
		local key = floor(cap * 8 + 0.5)
		local f = fits[key]
		if not f then
			local best = math.huge
			f = { 7, 1 }
			for _, rows in { 7, 5 } do for pix = 1, 24 do
				local off = abs(math.log(rows * pix / cap)) + (if rows == 5 then 0.16 else 0) + (if pix == 1 then 0.15 else 0)
				if off < best then best = off; f = { rows, pix } end
			end end
			fits[key] = f
		end
		return f[1], f[2]
	end
	local wide = { [5] = {}, [7] = {} }
	local wideN = 0
	function P.width(text, rows)
		local w = wide[rows][text]
		if w then return w end
		local font, n = FONTS[rows], 0
		for i = 1, #text do local g = font[string.sub(text, i, i)] or font["?"]; n += g.w + 1 end
		if wideN > 4000 then table.clear(wide[5]); table.clear(wide[7]); wideN = 0 end
		wide[rows][text] = max(0, n - 1); wideN += 1
		return max(0, n - 1)
	end
	-- the words, white; edge: a dark line round them (which stays dark, whatever they're coloured), a pixel more each way
	function P.text(text, rows, edge)
		local e = if edge then 1 else 0
		local w, h = P.width(text, rows) + 2 * e, rows + 2 * e
		return CV.keep((if edge then "pe" else "pt") .. rows .. text, max(1, w), h, function(g)
			local font = FONTS[rows]
			local buf = buffer.create(max(1, w) * h * 4)
			for pass = if edge then 1 else 2, 2 do
				local at = e
				for i = 1, #text do
					local l = font[string.sub(text, i, i)] or font["?"]
					for _, q in ipairs(l) do
						local x, y = at + q % 8, e + q // 8
						if pass == 2 then buffer.writeu32(buf, (y * w + x) * 4, 0xffffffff)
						else for dy = -1, 1 do for dx = -1, 1 do buffer.writeu32(buf, ((y + dy) * w + x + dx) * 4, 0xe0160c08) end end end
					end
					at += l.w + 1
				end
			end
			return buf
		end)
	end
	-- how far in each row of a corner starts
	local STEPS = { { 1 }, { 2, 1 }, { 3, 1, 1 } }
	local function insets(R, circle)
		if not circle then return STEPS[R] or {} end
		local t = {}
		for j = 0, R - 1 do t[j + 1] = floor(R - math.sqrt(R * R - (R - j - 0.5) ^ 2) + 0.5) end
		return t
	end
	local made = {}
	-- a box of R rows of corner, a pixel of middle, R more (stretched by the middle); line: how thick, only the line round it
	function P.box(R, circle, line)
		local key = R * 16 + line * 2 + (if circle then 1 else 0)
		local c = made[key]
		if c then return c end
		local n = 2 * R + 1
		local N, t = n + 2 * line, insets(R, circle)
		local at = {}
		for y = 0, n - 1 do
			local i = t[min(y, n - 1 - y) + 1] or 0
			for x = i, n - 1 - i do at[(y + line) * N + x + line] = 1 end
		end
		for pass = 1, line do
			local new = {}
			for p in at do for _, d in { 1, -1, N, -N } do if not at[p + d] then new[p + d] = 2 end end end
			for p in new do at[p] = 2 end
		end
		local buf = buffer.create(N * N * 4)
		for p, k in at do if line == 0 or k == 2 then buffer.writeu32(buf, p * 4, 0xffffffff) end end
		c = CV.fromBuffer(N, N, buf)
		made[key] = c
		return c
	end
	return P
end
