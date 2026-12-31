function(self, ctx, x, y, t, spread, strikes, front, fade)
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
