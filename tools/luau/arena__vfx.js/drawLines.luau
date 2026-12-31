function(self, ctx, e, k)
	-- (as in the original, but every pixel once: the brightest of what's on it)
	local CV = JS.CV
	local floor, ceil, max = math.floor, math.ceil, math.max
	local pal, R, n, dir, seed = e.pal or "blood", e.r, e.n or 28, e.dir or 0, e.seed
	local P = M.RGB[pal] or M.RGB.blood
	local c = ceil(R) + 8
	local W = c * 2 + 1
	local buf = buffer.create(W * W * 4)
	for i = 0, n - 1 do
		local h = M.hash(nil, i, seed)
		local a = if dir ~= 0 then (if dir > 0 then 0 else math.pi) + (h - 0.5) * math.pi * (if M.hash(nil, i, seed, 5) < 0.75 then 1.1 else 2) else h * math.pi * 2
		local fw, delay = if dir ~= 0 then max(0, math.cos(a) * dir) else 1, M.hash(nil, i, seed, 1) * 0.25
		local q = (k - delay) / (1 - delay)
		if q <= 0 or q >= 1 then continue end
		local r0, L, ux, uy = 6 + R * M.ease(nil, q) * (0.5 + 0.5 * fw), (8 + 22 * fw) * (1 - q * 0.6), math.cos(a), math.sin(a) * 0.85
		local A = floor((1 - q) ^ 0.8 * 255 + 0.5)
		for j = 0, ceil(L) - 1 do
			local p = ((floor(uy * (r0 - j) + 0.5) + c) * W + floor(ux * (r0 - j) + 0.5) + c) * 4
			if A > buffer.readu32(buf, p) // 16777216 then buffer.writeu32(buf, p, A * 16777216 + P[if j < 2 then 0 elseif j < L * 0.4 then 1 elseif j < L * 0.75 then 2 else 3] % 16777216) end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, W, buf), floor(e.x + 0.5) - c, floor(e.y + 0.5) - c)
end
