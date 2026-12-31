function(self, ctx, p, side, pray)
	local floor, G, CV = math.floor, M.G, JS.CV
	M.bone(nil, ctx, p.sx, p.sy, p.ex, p.ey, 7, 6)
	M.bone(nil, ctx, p.ex, p.ey, p.hx, p.hy, 6, 5)
	ctx:drawImage(CV.keep("guanShoulder", 12, 12, function(g) M.discPaint(nil, g, 6, 6, 4, G[6]); M.discPaint(nil, g, 6, 6, 3, G[3]); M.discPaint(nil, g, 5, 5, 1, G[1]) end), floor(p.sx + 0.5) - 6, floor(p.sy + 0.5) - 6)
	ctx:drawImage(CV.keep("guanElbow", 12, 12, function(g) M.discPaint(nil, g, 6, 6, 4, G[6]); M.discPaint(nil, g, 6, 6, 3, G[4]); M.discPaint(nil, g, 6, 6, 1, G[2]) end), floor(p.ex + 0.5) - 6, floor(p.ey + 0.5) - 6)
	if pray and p.w < 0.2 then M.prayHand(nil, ctx, p.hx, p.hy, side) else M.hand(nil, ctx, p.hx, p.hy, p.ha, p.spread, p.curl, side) end
end
