-- arena/light.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/light.js"]
local M_engine_pixel = R["engine/pixel.js"]
local function hoist()
	-- One lamp's light, per pixel. floor: px below the bulb where the floor is.
	M.lampSprite = function(self, floor)
		local w = 440
		local h = math.min(220, ((floor or 0/0) + 24 or 0/0)) + 24
		local bx = 220
		local by = 24
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, w, h)
			c = _t1[0]
			g = _t1[1]
		end
		local img = g:createImageData(w, h)
		local d = img.data
		do
			for y = 0, h - 1e-9 do
				do
					for x = 0, w - 1e-9 do
						local dx = x - bx
						local dy = y - by
						local dist = JS.hypot(dx, dy)
						-- falls off smoothly all the way out to REACH
						local fall = (math.max(0, 1 - dist / 220)) ^ 1.25
						-- the beam: full straight down, easing to nothing past its edge
						local ang = math.atan2(math.abs(dx), math.max(0.01, dy))
						local cone = (if dy > (-2) then 1 - (M.smoothstep(nil, 0.53, 1.28, ang) or 0/0) else 0)
						-- a glow round the bulb that lights the ceiling and wall behind it a little
						local halo = (math.max(0, 1 - dist / 70)) ^ 2 * 0.55
						local k = cone * fall * 1.35 + halo
						-- into the floor: fades out over its top few pixels
						if dy > (floor or 0/0) then
							k = k * math.exp(-(dy - (floor or 0/0)) / 4)
						end
						-- and none through the ceiling it hangs from (9 px up)
						if dy < (-9) then
							k = k * math.exp((dy + 9) / 3)
						end
						k = math.min(1, k)
						local i = (y * w + x) * 4
						JS.set(d, i, (M.WARM[0] or 0/0) * k)
						do
							local _t2 = i + 1
							JS.set(d, _t2, (M.WARM[1] or 0/0) * k)
						end
						do
							local _t2 = i + 2
							JS.set(d, _t2, (M.WARM[2] or 0/0) * k)
						end
						do
							local _t2 = i + 3
							JS.set(d, _t2, 255)
						end
					end
				end
			end
		end
		g:putImageData(img, 0, 0)
		return {img = c, ox = bx, oy = by}
	end

	M.stillTiles = function(self, lights, what, x, y, w, h, draw)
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

	M.acidOf = function(self, L)
		if not (L._acid and L._acid ~= 0 and L._acid ~= "") then
			L._acid = JS.arr({length = 0})
			for cx = 0, (L.w or 0/0) - 1e-9 do
				for cy = 0, (JS.get(L, "h", "get_h") or 0/0) - 1e-9 do
					if L:get(cx, cy) == 4 then
						L._acid:push(JS.arr({[0] = cx, cy, length = 2}))
					end
				end
			end
		end
		return L._acid
	end

	M.Lights = JS.class("Lights")
	M.Lights.ctor = function(self, level)
		self.level = level
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, 1, 1)
			self.c = _t1[0]
			self.g = _t1[1]
		end
		self.flashes = JS.arr({length = 0})
		-- each lamp shines down to the first thing under it
		self.ambient = M.lifted(nil, (if level.ambient ~= nil then level.ambient else M.AMBIENT))
		-- (the darker maps' own colours are too dark for the ambient alone to help: the whole scene's brought up by this first - see apply)
		do
			local _t1 = level.theme and level.theme.boost
			self.boost = (if _t1 ~= nil then _t1 else 1)
		end
		self.lamps = level.lamps:map(function(_, l)
				-- hanging under a ceiling, or (outdoors) up on a pole standing on the floor below its cell
				local x = ((l.cx or 0/0) + 0.5 or 0/0) * 16
				local y = (if l.pole and l.pole ~= 0 and l.pole ~= "" then ((l.cy or 0/0) - 2) * 16 + 4 else (l.cy or 0/0) * 16 + 9)
				local cy = (l.cy or 0/0) + 1
				while (cy or 0/0) < (JS.get(level, "h", "get_h") or 0/0) and not (JS.arr({[0] = 1, 2, 5, length = 3})):includes(level:get(l.cx, cy)) do
					cy = (cy or 0/0) + 1
				end
				local floor = (cy or 0/0) * 16
				return {
					x = x,
					y = y,
					floor = floor,
					pole = l.pole,
					on = true,
					swing = math.random() * 6,
					broke = 0,
					spark = 0,
					sprite = M.Lights:sprite(floor - y),
				}
			end)
	end

	-- sprites are shared by lamps that hang the same height over their floor
	M.Lights.sprite = function(self, drop)
		if M.Lights.cache == nil then
			M.Lights.cache = G.Map.new()
		end
		if not JS.truthy(M.Lights.cache:has(drop)) then
			M.Lights.cache:set(drop, M.lampSprite(nil, drop))
		end
		return M.Lights.cache:get(drop)
	end

	M.Lights.prototype.flash = function(self, x, y, r, color, t) self.flashes:push({x = x, y = y, r = r, color = color, t = t, max = t}) end

	M.Lights.prototype.update = function(self, dt)
		for _, f in JS.nextItem, self.flashes, -1 do
			f.t = (f.t or 0/0) - (dt or 0/0)
		end
		self.flashes = self.flashes:filter(function(_, f) return (f.t or 0/0) > 0 end)
		for _, l in JS.of(self.lamps) do
			l.swing = JS.add(l.swing, dt)
			l.broke = (l.broke or 0/0) - (dt or 0/0)
			l.spark = (l.spark or 0/0) - (dt or 0/0)
			if not JS.truthy(JS.get(l, "on", "get_on")) and math.random() < (dt or 0/0) * 0.4 then
				l.spark = 0.08
				self.sparked = l
			end
		end
	end

	-- A shot passing the bulb breaks it.
	M.Lights.prototype.hitLamp = function(self, x, y)
		for _, l in JS.of(self.lamps) do
			if JS.truthy(JS.get(l, "on", "get_on")) and math.abs((x or 0/0) - (l.x or 0/0)) < 3.5 and math.abs((y or 0/0) - ((l.y or 0/0) - 3)) < 3 then
				l.on = false
				l.broke = 0.25
				return l
			end
		end
		return nil
	end

	-- Build the light map for the view and multiply it over the scene.
	-- extra: more lights this frame, [{ x, y, r, rgb, k }]
	M.Lights.prototype.apply = function(self, ctx, r, time, extra)
	-- What doesn't move - the ambient, the lamps, the tanks' and screens' glow - is drawn once into pictures of the
	-- whole level, 512 px square; each frame's light map starts as a copy of those, with only the lights that come and
	-- go added. Bringing the scene up first (boost) is done to the light instead: the same, but for where it's full on.
	local L, b = self.level, self.boost or 1
	local w, h, ox, oy = math.ceil(r.viewW) + 2, math.ceil(r.viewH) + 2, math.floor(r.left), math.floor(r.top)
	if self.c.width ~= w or self.c.height ~= h then self.c.width = w; self.c.height = h end
	local g = self.g
	g:setTransform(1, 0, 0, 1, 0, 0)
	g.globalCompositeOperation, g.globalAlpha = "source-over", 1
	if not self.dim then
		local v = {}
		for i = 0, 2 do v[i + 1] = math.min(255, (tonumber(string.sub(self.ambient, 2 + i * 2, 3 + i * 2), 16) or 0) * b) end
		self.dim = string.format("#%02x%02x%02x", v[1], v[2], v[3])
	end
	if JS.CV.route then   -- (the screen in layers: the still light's on the wall already)
		JS.CV.route.light(self, r, extra, function(what, x, y, tw, th, f) M.stillTiles(nil, self, what, x, y, tw, th, function(_, _, _, _, t) f(t) end) end)
		G.hostPhase(nil, "glow")
		return
	end
	g.fillStyle = self.dim
	g:fillRect(0, 0, w, h)
	M.stillTiles(nil, self, "light", ox, oy, w, h, function(_, c, x, y) g:drawImage(c, x - ox, y - oy) end)
	g.globalCompositeOperation = "lighter"
	local function radial(x, y, rad, rgb, k)
		if x + rad < ox or x - rad > ox + w or y + rad < oy or y - rad > oy + h or not (k > 0) then return end
		local gr = g:createRadialGradient(x - ox, y - oy, 0, x - ox, y - oy, rad)
		gr:addColorStop(0, "rgba(" .. rgb .. ", " .. k .. ")")
		gr:addColorStop(1, "rgba(" .. rgb .. ", 0)")
		g.fillStyle = gr
		g:fillRect(x - ox - rad, y - oy - rad, rad * 2, rad * 2)
	end
	for _, l in JS.of(self.lamps) do if not l.on then radial(l.x, l.y, 34, "255, 60, 40", (0.2 + (if l.spark > 0 then 0.5 else 0)) * b) end end
	for _, f in JS.of(self.flashes) do radial(f.x, f.y, f.r, f.color, math.min(1, f.t / f.max) * 1.1 * b) end
	if extra then for _, e in JS.of(extra) do radial(e.x, e.y, e.r, e.rgb, (e.k or 0) * b) end end
	ctx:save()
	ctx.globalCompositeOperation = "multiply"
	ctx.imageSmoothingEnabled = false
	ctx:drawImage(self.c, ox, oy)
	ctx:restore()
end

	-- The glowing things, after the lighting.
	M.Lights.prototype.glow = function(self, ctx, time, r)
		local L = self.level
		self.at = {x = r.left, y = r.top, w = r.viewW, h = r.viewH}
		-- a faint haze hanging in each beam (the same soft shape as its light)
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		M.stillTiles(nil, self, "haze", self.at.x, self.at.y, self.at.w, self.at.h, function(_, c, x, y) return ctx:drawImage(c, x, y) end)
		ctx:restore()
		-- lamp fittings: a shade on a cable, a bulb (or a broken one)
		for _, l in JS.of(self.lamps) do
			local x = math.floor((l.x or 0/0) + 0.5)
			local y = math.floor((l.y or 0/0) + 0.5)
			local top = math.floor((l.y or 0/0) / 16) * 16
			ctx.fillStyle = "#0b100f"
			if l.pole and l.pole ~= 0 and l.pole ~= "" then
				ctx:fillRect(x - 1, y - 4, 2, (l.floor or 0/0) - y + 4)
				ctx:fillRect(x - 3, (l.floor or 0/0) - 2, 6, 2)
			else
				ctx:fillRect(x, top, 1, y - 5 - top)
			end
			ctx:fillRect(x - 5, y - 6, 11, 4)
			ctx.fillStyle = "#3a4c46"
			ctx:fillRect(x - 4, y - 5, 9, 2)
			ctx.fillStyle = (if JS.truthy(JS.get(l, "on", "get_on")) then "#fffbe6" else (if (l.spark or 0/0) > 0 then "#ffd27a" else "#5a1a14"))
			ctx:fillRect(x - 2, y - 2, 5, 2)
			if JS.truthy(JS.get(l, "on", "get_on")) then
				ctx.fillStyle = "rgba(255, 240, 200, 0.5)"
				ctx:fillRect(x - 3, y - 2, 7, 3)
			end
		end
		-- the acid
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		for _, _v in JS.of(M.acidOf(nil, L)) do
			local cx, cy = _v[0], _v[1]
			local x = (cx or 0/0) * 16
			local y = (cy or 0/0) * 16
			ctx.fillStyle = "rgba(80, 230, 90, 0.55)"
			ctx:fillRect(x, y + 2, 16, 14)
			ctx.fillStyle = "#c8ff8a"
			local wv = math.floor(math.sin(((time or 0/0) * 4 + (cx or 0/0) or 0/0)) * 1.5 + 0.5)
			ctx:fillRect(x, y + 1 + wv, 16, 1)
			if math.sin((time or 0/0) * 3 + (cx or 0/0) * 7) > 0.8 then
				ctx:fillRect(x + math.fmod((cx or 0/0) * 5, 12), y - 1 - JS.int(math.fmod(((time or 0/0) * 10 + (cx or 0/0) or 0/0), 3)), 2, 2)
			end
		end
		ctx:restore()
	end

	-- The glowing fittings on the back wall - screens, coolant, the tanks' fluid,
	-- the cabinets - after the lighting. (Drawn on a layer of their own, so
	-- whoever stands in front of them hides them: see main.js.)
	M.Lights.prototype.glowDeco = function(self, ctx, time)
		local L = self.level
		ctx:save()
		ctx.globalCompositeOperation = "lighter"
		for _, d in JS.of(L.deco) do
			local x = (d.x or 0/0) * 16
			local y = (d.y or 0/0) * 16
			if d.kind == "monitors" then
				for i = 0, 2 do
					ctx.fillStyle = "rgba(70, 200, 210, 0.5)"
					ctx:fillRect(x + i * 15 + 2, y + 2, 10, 6)
					ctx.fillStyle = "#b8fff4"
					for j = 0, 2 do
						if math.sin((time or 0/0) * 2 + i * 3 + j) > (-0.3) then
							ctx:fillRect(x + i * 15 + 3, y + 3 + j * 2, 3 + math.fmod(i * 3 + j * 5, 6), 1)
						end
					end
				end
			end
			if d.kind == "reactor" then
				for i = 0, 3 do
					local k = 0.35 + 0.15 * math.sin((time or 0/0) * 2 + i)
					ctx.fillStyle = "rgba(60, 200, 220, " .. JS.str(k) .. ")"
					ctx:fillRect(x + 8 + i * 22, y + 12, 14, 42)
				end
			end
			if d.kind == "tank" then
				ctx.fillStyle = "rgba(60, 220, 140, 0.18)"
				ctx:fillRect(x + 3, y + 10, 20, 54)
				ctx.fillStyle = "rgba(160, 255, 200, 0.7)"
				for i = 0, 3 do
					ctx:fillRect(x + 6 + math.fmod((i * 7 + (d.x or 0/0) or 0/0), 14), y + 60 - JS.int(math.fmod((time or 0/0) * 18 + i * 13, 48)), 1, 1)
				end
			end
			if d.kind == "skillbay" then
				-- the skill bay's screen: a line shot out to a hook, a Q, a scan line running down it
				local sx = x + 8
				local sy = y + 10
				local sw = (d.w or 0/0) * 16 - 16
				ctx.fillStyle = "rgba(40, 140, 170, 0.35)"
				ctx:fillRect(sx, sy, sw, 26)
				ctx.fillStyle = "#8ff0ff"
				for i = 0, 21 do
					ctx:fillRect(sx + 12 + i, sy + 20 - math.floor(i * 0.5 + 0.5), 1, 1)
				end
				ctx:fillRect(sx + 33, sy + 8, 3, 3)
				ctx.fillStyle = "#d8fbff"
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = 0, 1, length = 2}), JS.arr({[0] = 2, 1, length = 2}), JS.arr({[0] = 0, 2, length = 2}), JS.arr({[0] = 2, 2, length = 2}), JS.arr({[0] = 1, 3, length = 2}), (JS.arr({[0] = 2, 4, length = 2})), length = 7}), -1 do
					local i, j = _v[0], _v[1]
					ctx:fillRect(sx + 4 + (i or 0/0), sy + 3 + (j or 0/0), 1, 1)
				end
				ctx.fillStyle = "rgba(140, 240, 255, 0.25)"
				ctx:fillRect(sx, sy + math.floor(math.fmod((time or 0/0) * 14, 26)), sw, 1)
			end
			if d.kind == "medcab" then
				ctx.fillStyle = "rgba(120, 200, 240, 0.16)"
				ctx:fillRect(x + (d.w or 0/0) * 16 - 29, y + 8, 26, (JS.get(d, "h", "get_h") or 0/0) * 16 - 14)
			end
			if d.kind == "server" then
				for j = 4, 83, 6 do
					if math.sin((time or 0/0) * 5 + j) > 0 then
						ctx.fillStyle = "#3df07a"
						ctx:fillRect(x + 21, y + j + 1, 2, 1)
					end
				end
			end
		end
		ctx:restore()
	end
end
local function run()
	M.AMBIENT = "#7a8494"
	M.AMBIENT_LIFT = 0.35
	M.REACH = 220
	M.CONE = 0.78
	M.SOFT = 0.5
	M.WARM = JS.arr({[0] = 255, 238, 210, length = 3})
	M.lifted = function(_, hex)
			return "#" .. JS.str((JS.arr({[0] = 1, 3, 5, length = 3})):map(function(_, i)
				local v = G.parseInt(nil, JS.S.slice(hex, i, (i or 0/0) + 2), 16)
				return JS.S.padStart(JS.S.toString(math.floor(((v or 0/0) + (255 - (v or 0/0)) * 0.35 or 0/0) + 0.5), 16), 2, "0")
			end):join(""))
		end
	M.smoothstep = function(_, a, b, x)
			local t = math.max(0, math.min(1, ((x or 0/0) - (a or 0/0)) / ((b or 0/0) - (a or 0/0))))
			return t * t * (3 - 2 * t)
		end
end
return hoist, run
end
