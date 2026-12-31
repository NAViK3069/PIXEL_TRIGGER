function(self, ctx, x, y, rx, ry, tilt, a0, a1)
	local route = JS.CV.route
	if route and ctx.canvas._route and route.arc(ctx, x, y, rx, ry, tilt, a0, a1) then return end
	local floor, cos, sin = math.floor, math.cos, math.sin
	local n, c, s = math.max(2, math.ceil(math.abs(a1 - a0) * math.max(rx, ry))), cos(tilt), sin(tilt)
	if n ~= n or n > 20000 then return end
	local lx, ly = nil, nil     -- (a pixel twice over would be brighter than the rest, when it's faint)
	for i = 0, n do
		local a = a0 + (a1 - a0) * i / n
		local ex, ey = cos(a) * rx, sin(a) * ry
		local px, py = floor(x + ex * c - ey * s + 0.5), floor(y + ex * s + ey * c + 0.5)
		if px ~= lx or py ~= ly then lx, ly = px, py; ctx:fillRect(px, py, 1, 1) end
	end
end
