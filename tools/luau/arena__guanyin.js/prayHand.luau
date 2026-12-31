function(self, ctx, hx, hy, side)
	local c = JS.CV.keep(if side < 0 then "prayL" else "prayR", 32, 40, function(g) M.prayPaint(nil, g, 16 + side * 4, 34, side) end)
	ctx:drawImage(c, math.floor(hx - side * 4 + 0.5) - 16, math.floor(hy + 0.5) - 34)
end
