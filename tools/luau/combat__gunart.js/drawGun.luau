function(self, ctx, key, state)
	-- Put together once for each way its parts can be, at its own fine grain, and kept: then it's one picture to turn,
	-- not ten turned each on its own.
	local CV = JS.CV
	state = state or {}
	local function fine(v) return if v == nil then nil else math.floor(v * 2 + 0.5) end
	local function turn(v) return if v == nil or v == false then 0 else math.floor(v * 24 + 0.5) end   -- (a hinge: in steps of about 2 degrees)
	local bolt, slide, pump, handle, trigger = fine(state.bolt) or 0, fine(state.slide) or 0, fine(state.pump) or 0, fine(state.handle) or 0, fine(state.trigger) or 0
	local magDrop, open, lever = fine(JS.get(state, "magDrop", "get_magDrop")), turn(state.open), turn(state.lever)
	local a = state.attach or {}
	local id = "gun" .. key .. "|" .. bolt .. "|" .. slide .. "|" .. pump .. "|" .. handle .. "|" .. trigger .. "|" .. (if magDrop == nil then "-" else tostring(magDrop)) .. "|" .. open .. "|" .. lever
	for _, s in { "mag", "stock", "sight", "under", "side", "muzzle" } do id ..= "|" .. tostring(a[s] or "") end
	local W, H = 200, 96
	local grip = M.GUN_ART[key].src.points.grip
	local GX, GY = 40 + grip.x, 24 + grip.y
	local c = CV.keep(id, W, H, function(g)
		g:translate(GX, GY)
		M.drawGunFine(nil, g, key, { attach = a, bolt = bolt, slide = slide, pump = pump, handle = handle, trigger = trigger, magDrop = magDrop, open = if open ~= 0 then open / 24 else 0, lever = if lever ~= 0 then lever / 24 else 0 })
	end)
	local box = c._box
	if not box then
		-- the part of it that's drawn on
		local buf, x0, y0, x1, y1 = CV.pixels(c), W, H, -1, -1
		for y = 0, H - 1 do for x = 0, W - 1 do
			if buffer.readu32(buf, (y * W + x) * 4) >= 16777216 then
				if x < x0 then x0 = x end
				if x > x1 then x1 = x end
				if y < y0 then y0 = y end
				y1 = y
			end
		end end
		if x1 < 0 then x0, y0, x1, y1 = 0, 0, 0, 0 end
		local w, h = x1 - x0 + 1, y1 - y0 + 1
		local cut = buffer.create(w * h * 4)
		for y = 0, h - 1 do buffer.copy(cut, y * w * 4, buf, ((y0 + y) * W + x0) * 4, w * 4) end
		box = { c = CV.fromBuffer(w, h, cut), x = (x0 - GX) / 2, y = (y0 - GY) / 2, w = w / 2, h = h / 2 }
		box.c.res = 2
		c._box = box
	end
	ctx:drawImage(box.c, box.x, box.y, box.w, box.h)
end
