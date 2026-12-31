function(self, ctx, x0, y0, x1, y1)
	local route = JS.CV.route
	if route and ctx.canvas._route and route.line(ctx, x0, y0, x1, y1) then return end
	local floor = math.floor
	local n = math.max(1, math.ceil(math.max(math.abs(x1 - x0), math.abs(y1 - y0))))
	if n ~= n or n > 4096 then return end
	for i = 0, n do ctx:fillRect(floor(x0 + (x1 - x0) * i / n + 0.5), floor(y0 + (y1 - y0) * i / n + 0.5), 1, 1) end
end
