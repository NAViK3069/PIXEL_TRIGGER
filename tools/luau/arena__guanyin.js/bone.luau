function(self, ctx, x0, y0, x1, y1, w0, w1)
	-- Each a picture, made for one of sixteen ways it can lie (so that the light's on the right side of it) and how long
	-- it is, and turned the rest of the way: by the graphics card, where it's going straight to the screen.
	if not M.bonePic then return M.bonePaint(nil, ctx, x0, y0, x1, y1, w0, w1) end
	local floor, CV = math.floor, JS.CV
	local dx, dy = x1 - x0, y1 - y0
	local ang, len = math.atan2(dy, dx), floor(math.sqrt(dx * dx + dy * dy) / 2 + 0.5)
	local screen = ctx.canvas._route
	if screen then len = math.floor(len / 2 + 0.5) * 2 end
	local ways = if screen then 16 else 120
	local way = floor(ang / 6.2831853 * ways + 0.5) % ways
	local t, S = M.bonePic(nil, ways, way, len, w0, w1)
	if not screen then ctx:drawImage(t.c, floor((x0 + x1) / 2 + 0.5) - S + t.x, floor((y0 + y1) / 2 + 0.5) - S + t.y) return end
	t.c._fine = true
	ctx:save()
	ctx:translate((x0 + x1) / 2, (y0 + y1) / 2)
	ctx:rotate(ang - way / ways * 6.2831853)
	ctx.imageSmoothingEnabled = false
	ctx:drawImage(t.c, t.x - S, t.y - S)
	ctx:restore()
end
