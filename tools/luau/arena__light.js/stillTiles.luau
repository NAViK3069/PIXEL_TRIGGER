function(self, lights, what, x, y, w, h, draw)
	local L, CV, T = lights.level, JS.CV, 256
	if CV.route and what == "haze" and CV.route.phase() == "glow" then return end   -- (it's on the wall already)
	local set = lights["_" .. what]
	local PW, PH, b = L.w * 16, L.h * 16, lights.boost or 1
	if not set then
		set = {}
		lights["_" .. what] = set
		for ty = 0, PH - 1, T do for tx = 0, PW - 1, T do
			local t = { x = tx, y = ty, w = math.min(T, PW - tx), h = math.min(T, PH - ty), lamps = {} }
			for _, l in JS.of(lights.lamps) do
				local s = l.sprite
				local lx, ly = math.floor(l.x - s.ox + 0.5), math.floor(l.y - s.oy + 0.5)
				if lx < tx + t.w and ly < ty + t.h and lx + s.img.width > tx and ly + s.img.height > ty then t.lamps[#t.lamps + 1] = { l, lx - tx, ly - ty } end
			end
			set[#set + 1] = t
		end end
	end
	-- (a light tile put together: in steps, `rest` being where it can be left till the next frame)
	-- (one clock for all of them: a tile's left in one call and gone on with in another)
	local K = M._resting
	if not K then K = { on = false, till = 0 }; M._resting = K end
	local spare = 0.0012
	local function rest() if K.on and os.clock() > K.till then coroutine.yield(false) end end
	local function build(t)
		local c = CV.new(t.w, t.h)
		local g = c:getContext("2d")
		g:setTransform(1, 0, 0, 1, 0, 0)
		g.globalCompositeOperation, g.globalAlpha, g.imageSmoothingEnabled = "source-over", 1, false
		g.fillStyle = if what == "light" then lights.dim else "#000000"
		g:fillRect(0, 0, t.w, t.h)
		g.globalCompositeOperation = "lighter"
		for _, l in t.lamps do if l[1].on then
			if what == "light" then
				g:drawImage(l[1].sprite.img, l[2], l[3])
				if b > 1 then g.globalAlpha = b - 1; g:drawImage(l[1].sprite.img, l[2], l[3]); g.globalAlpha = 1 end
			else g.globalAlpha = 0.13; g:drawImage(l[1].sprite.img, l[2], l[3]); g.globalAlpha = 1 end
			rest()
		end end
		if what == "light" then
			local function radial(px, py, rad, rgb, k)
				px -= t.x; py -= t.y
				if px + rad < 0 or py + rad < 0 or px - rad > t.w or py - rad > t.h then return end
				local gr = g:createRadialGradient(px, py, 0, px, py, rad)
				gr:addColorStop(0, "rgba(" .. rgb .. ", " .. math.min(1, k * b) .. ")")
				gr:addColorStop(1, "rgba(" .. rgb .. ", 0)")
				g.fillStyle = gr
				g:fillRect(px - rad, py - rad, rad * 2, rad * 2)
			end
			for _, a in JS.of(M.acidOf(nil, L)) do if L:get(a[0], a[1] - 1) ~= 4 then radial((a[0] + 0.5) * 16, a[1] * 16, 56, "90, 255, 120", 0.24) end end
			for _, d in JS.of(L.deco) do
				local dx, dy = (d.x or 0) * 16, (d.y or 0) * 16   -- (pipes are only at a height)
				if d.kind == "tank" then radial(dx + 13, dy + 36, 56, "80, 240, 150", 0.32)
				elseif d.kind == "monitors" then radial(dx + 22, dy + 6, 44, "80, 220, 230", 0.28)
				elseif d.kind == "reactor" then radial(dx + 48, dy + 34, 84, "70, 200, 220", 0.3)
				elseif d.kind == "server" then radial(dx + 14, dy + 44, 34, "60, 240, 120", 0.16)
				elseif d.kind == "skillbay" then radial(dx + d.w * 8, dy + 22, 40, "80, 220, 240", 0.32)
				elseif d.kind == "medcab" then radial(dx + d.w * 16 - 16, dy + 30, 36, "180, 225, 255", 0.3)
				elseif d.kind == "gunlocker" then radial(dx + d.w * 8, dy + 30, 50, "255, 230, 180", 0.12) end
			end
		end

		t.made = c
		return true
	end
	local function step(t)
		if spare <= 0 then return false end
		local t0 = os.clock()
		K.on, K.till = true, t0 + spare
		local ok, done
		if t.first then t.first = false; ok, done = coroutine.resume(t.job, t) else ok, done = coroutine.resume(t.job) end
		K.on = false
		spare -= os.clock() - t0
		if not ok then error(done) end
		return done
	end
	local function whole(t) build(t) return t.made end
	local function finish(t) spare = 1; local d = step(t); spare = 0; return d and t.made or whole(t) end
	for _, t in set do
		if t.x < x + w and t.y < y + h and t.x + t.w > x and t.y + t.h > y and (what == "light" or #t.lamps > 0) then
			local on = 0
			for i, l in t.lamps do if l[1].on then on += 2 ^ (i - 1) end end
			if t.on ~= on then   -- (made the first time it's seen, and again when a lamp's shot out or mended)
				if not t.c then t.on = on; t.c, t.job = t.job and t.jobOn == on and finish(t) or whole(t), nil
				else
					-- (it's there already, as it was: the new one's put together over a few frames)
					if t.jobOn ~= on then t.jobOn = on; t.job = coroutine.create(build); t.first = true end
					if step(t) then t.on, t.c, t.job, t.jobOn = on, t.made, nil, nil end
				end
			end
			draw(nil, t.c, t.x, t.y, t)
		end
	end
	-- the ones that haven't been seen yet, a little each frame, so that they're there when they are
	if CV.route and spare > 0 and not lights["_done" .. what] then
		lights["_done" .. what] = true
		for _, t in set do
			if not t.c and (what == "light" or #t.lamps > 0) then
				lights["_done" .. what] = false
				local on = 0
				for i, l in t.lamps do if l[1].on then on += 2 ^ (i - 1) end end
				if t.jobOn ~= on then t.jobOn = on; t.job = coroutine.create(build); t.first = true end
				if step(t) then t.on, t.c, t.job, t.jobOn = on, t.made, nil, nil end
				break
			end
		end
	end
end
