function(self, ctx, e, k)
	-- (as in the original, only looking at the pixels it's on)
	local CV = JS.CV
	local floor, ceil, max, min, sqrt, atan2, sin, pi = math.floor, math.ceil, math.max, math.min, math.sqrt, math.atan2, math.sin, math.pi
	local R, pal, dir, sweep, tilt = e.r, e.pal or "steel", e.dir or 1, e.sweep or 2.2, e.tilt or 1
	local w = e.w or R * 0.4
	local P = M.RGB[pal] or M.RGB.steel
	local head, tail = M.ease(nil, k / 0.35), max(0, min(1, (k - 0.2) / 0.8)) ^ 1.3
	if head <= tail then return end
	local a0 = (e.a or 0) - dir * sweep / 2
	local mid = a0 + dir * sweep * (head + tail) / 2
	M.glow(nil, ctx, e.x + math.cos(mid) * R * 0.75, e.y + sin(mid) * R * 0.75 * tilt, R * 0.9, pal, 2, 0.45 * (1 - k))
	local ex = ceil(R + 2)
	local W = ex * 2 + 1
	local out2, inner = (R + 1) ^ 2, max(0, R - w - 1) ^ 2
	local A = floor(255 * (if k < 0.45 then 1 else 1 - (k - 0.45) / 0.55) + 0.5) * 16777216
	local col, more = {}, floor(k * 2.2 + 0.5)
	for i = 0, 3 do col[i] = P[max(0, min(5, i + more))] % 16777216 + A end
	local buf = buffer.create(W * W * 4)
	for y = -ex, ex do
		local gy = y / tilt
		local yy = gy * gy
		if yy <= out2 then
			local far = min(ex, floor(sqrt(out2 - yy)))
			for x = -far, far do
				local d2 = x * x + yy
				if d2 >= inner then
					local s = ((atan2(gy, x) - a0) * dir) % (pi * 2) / sweep
					if s <= 1 and s >= tail and s <= head then
						local thick = w * sin(pi * (s - tail) / (head - tail)) ^ 0.8 * (1 - tail * 0.6)
						local depth = (R - sqrt(d2)) / max(1, thick)
						if depth >= 0 and depth <= 1 then
							buffer.writeu32(buf, ((y + ex) * W + x + ex) * 4, col[if depth < 0.45 then 0 elseif depth < 0.68 then 1 elseif depth < 0.86 then 2 else 3])
						end
					end
				end
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, W, buf), floor(e.x + 0.5) - ex, floor(e.y + 0.5) - ex)
end
