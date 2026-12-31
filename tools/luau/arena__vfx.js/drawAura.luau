function(self, ctx, e, k)
	-- (as in the original, its tongues going from one height to the next rather than jumping there, their tips fainter
	-- rather than broken)
	local CV = JS.CV
	local floor, ceil, max, min, abs = math.floor, math.ceil, math.max, math.min, math.abs
	local pal, w, seed = e.pal or "blood", e.r or 12, e.seed
	local P = M.RGB[pal] or M.RGB.blood
	local H = (e.h or 40) * math.sin(math.pi * min(1, k * 1.4))
	if H < 1 then return end
	M.glow(nil, ctx, e.x, e.y - H * 0.4, w + H * 0.5, pal, 2, 0.45 * (1 - k))
	local A = min(1, (1 - k) * 1.6) * 255
	local tick = floor(e.t * 14)
	local on = e.t * 14 - tick
	local W, T = w * 2 + 1, ceil(H) + 5
	local buf = buffer.create(W * T * 4)
	for x = -w, w do
		local edge = abs(x) / w
		local wild = M.hash(nil, x, tick, seed) * (1 - on) + M.hash(nil, x, tick + 1, seed) * on
		local tall = H * (1 - edge * edge * 0.7) * (0.55 + 0.45 * wild) + math.sin(x * 0.9 + e.t * 18) * 3
		local inner = 1 - edge
		for y = 0, min(T - 1, ceil(tall)) do
			local q = y / max(1, tall)
			if q <= 1 then
				local i = if q > 0.85 then 4 elseif q > 0.6 then 3 elseif inner > 0.6 and q < 0.4 then 0 elseif inner > 0.3 then 1 else 2
				local al = A * (if q > 0.6 then 1 - (q - 0.6) * 1.6 else 1)
				buffer.writeu32(buf, ((T - 1 - y) * W + x + w) * 4, floor(al / 8 + 0.5) * 8 // 1.004 * 16777216 + P[i] % 16777216)
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, T, buf), floor(e.x + 0.5) - w, floor(e.y + 0.5) - T + 1)
end
