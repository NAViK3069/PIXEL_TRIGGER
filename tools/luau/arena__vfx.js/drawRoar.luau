function(self, ctx, e, k)
	-- (as in the original, but every pixel once, and a wave's edges as faint as the bit of a pixel they're on: they go out
	-- and thin away smoothly)
	local CV = JS.CV
	local floor, ceil, max, min, sqrt, atan2 = math.floor, math.ceil, math.max, math.min, math.sqrt, math.atan2
	local readu32, writeu32 = buffer.readu32, buffer.writeu32
	local pal, R, n, dir = e.pal or "blood", e.r, e.n or 4, e.dir or 1
	local P = M.RGB[pal] or M.RGB.blood
	local x0, y0 = floor(e.x + 0.5), floor(e.y + 0.5)
	M.glow(nil, ctx, x0 + dir * 10, y0, R * 0.6, pal, 2, 0.5 * (1 - k) ^ 2)
	local ex, ey = ceil(R) + 3, ceil(R * 0.85) + 3
	local W, H = ex * 2 + 1, ey * 2 + 1
	local buf = buffer.create(W * H * 4)
	for w = 0, n - 1 do
		local q = (k - w * 0.11) / (1 - (n - 1) * 0.11)
		if q <= 0 or q >= 1 then continue end
		local r, fade, th = 8 + (R - 8) * M.ease(nil, q), (1 - q) ^ 1.2, max(1, (5 - w) * (1 - q) + 1)
		M.glow(nil, ctx, x0, y0, max(3, th * 2.5), pal, 2, 0.35 * fade, 0.85, r)
		local out, inner = r + 1, max(0, r - th - 2.5)
		for y = max(-ey, floor(-out * 0.85)), min(ey, ceil(out * 0.85)) do
			local yy = y / 0.85
			for x = -min(ex, ceil(out)), min(ex, ceil(out)) do
				local d = sqrt(x * x + yy * yy)
				if d <= out and d >= inner and d > 0 then
					local fw = x / d * dir       -- (1 straight ahead .. -1 straight behind)
					local t = if fw > 0.2 then th else 1
					local cover = min(1, r + 0.5 - d, d - (r - t) + 0.5)
					local col, al = if fw > 0.75 then P[if q < 0.4 then 0 else 1] elseif fw > 0.2 then P[2] else P[3], fade
					if fw < -0.3 then      -- (behind it: broken, faint)
						local dash = (atan2(yy, x) + w * 0.05) / 6.2831853 * 72 % 1
						cover = min(cover, max(0, min(1, (0.25 - math.abs(dash - 0.5)) * d * 0.08 + 0.5)))
					elseif cover <= 0 and fw >= 0.4 then     -- (the air between the waves: a dark band just inside the bright one)
						cover, col, al = min(1, r - th - 0.5 - d + 1, d - (r - th - 1.5) + 0.5), P[5], fade * 0.5
					end
					if cover > 0 then
						local A = floor((1 - (1 - al) ^ 1.5) * floor(cover * 4 + 0.5) / 4 * 255 + 0.5)
						local p = ((y + ey) * W + x + ex) * 4
						if A > readu32(buf, p) // 16777216 then writeu32(buf, p, A * 16777216 + col % 16777216) end
					end
				end
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, H, buf), x0 - ex, y0 - ey)
end
