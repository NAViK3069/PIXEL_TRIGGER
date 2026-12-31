function(self, ctx, text, x, y, u, color, shadow)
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
