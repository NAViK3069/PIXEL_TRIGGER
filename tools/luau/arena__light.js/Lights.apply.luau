function(self, ctx, r, time, extra)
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
