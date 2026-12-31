function(self, ctx, e, k)
	-- (as in the original, only looking at the pixels it's on, its edges as faint as the bit of a pixel they cover: it goes
	-- out smoothly, however slowly)
	local CV = JS.CV
	local floor, ceil, max, min, sqrt = math.floor, math.ceil, math.max, math.min, math.sqrt
	local R, pal, sq = e.r, e.pal or "volt", e.sq or 1
	local P = M.RGB[pal] or M.RGB.volt
	local r = R * (0.12 + 0.88 * M.ease(nil, k))
	local th = max(1, (e.w or R * 0.2) * (1 - k) ^ 1.4)
	M.glow(nil, ctx, e.x, e.y, max(3, th * 2.2), pal, 2, 0.5 * (1 - k) ^ 1.5, sq, r - th / 2)
	local ex, ey = ceil(r + th) + 1, ceil((r + th) * sq) + 1
	local W, H = ex * 2 + 2, ey * 2 + 2
	local out2, inner = (r + 1) ^ 2, max(0, r - th - 1) ^ 2
	local A = 255 * (1 - k) ^ 0.75
	local col = {}
	for i = 0, 5 do for q = 1, 4 do col[i * 4 + q] = P[i] % 16777216 + floor(A * q / 4 + 0.5) * 16777216 end end
	local buf = buffer.create(W * H * 4)
	for y = -ey, ey do
		local yy = (y / sq) ^ 2
		if yy <= out2 then
			local far = floor(sqrt(out2 - yy))
			local near = if yy < inner then ceil(sqrt(inner - yy)) else 0
			for x = near, far do
				local d = sqrt(x * x + yy)
				local cover = floor(min(1, r + 0.5 - d, d - (r - th) + 0.5) * 4 + 0.5)
				if cover < 1 then continue end
				local depth = (r - d) / th
				local i = if k < 0.1 then 0 elseif depth < 0.35 then floor(k * 2 + 0.5) else 1 + floor(depth * 1.5 + k * 2.5 + 0.5)
				local v = col[max(0, min(5, i)) * 4 + cover]
				local p = ((ey + y) * W + ex) * 4
				buffer.writeu32(buf, p + x * 4, v)
				buffer.writeu32(buf, p - x * 4, v)
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, H, buf), floor(e.x + 0.5) - ex, floor(e.y + 0.5) - ey)
end
