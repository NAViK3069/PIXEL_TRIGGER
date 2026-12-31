function(self, ctx, e, k)
	-- (as in the original, each pixel once: one over another, faint, would be brighter than the rest)
	local CV = JS.CV
	local floor, ceil, max, abs = math.floor, math.ceil, math.max, math.abs
	local function round(v) return floor(v + 0.5) end
	local R, pal, seed = e.r, e.pal or "ice", e.seed
	local P = M.RGB[pal] or M.RGB.ice
	local n = e.n or 8
	local spread = e.spread or math.pi * 2
	local a0 = (e.a or 0) - spread / 2
	local out, fade = M.ease(nil, k / 0.3), max(0, math.min(1, (k - 0.35) / 0.65))
	M.glow(nil, ctx, e.x, e.y, R * 0.9, pal, 2, 0.5 * (1 - k))
	local c = ceil(R) + 5
	local W = c * 2 + 1
	local buf = buffer.create(W * W * 4)
	local A = round(255 * (1 - fade)) * 16777216
	local col = {}
	for i = 0, 5 do col[i] = P[i] % 16777216 + A end
	for i = 0, n - 1 do
		local a = a0 + spread * (i + M.hash(nil, i, seed) * 0.6) / n
		local L, base = R * (0.55 + 0.45 * M.hash(nil, i, seed, 1)) * out, max(1, (2 + M.hash(nil, i, seed, 2) * 2) * (1 - fade))
		local ux, uy = math.cos(a), math.sin(a)
		local s = R * 0.15 * out
		while s < L do
			local q = s / L
			local half = round(base * (1 - q))
			for j = -half, half do
				local x, y = round(ux * s - uy * j), round(uy * s + ux * j)
				buffer.writeu32(buf, ((y + c) * W + x + c) * 4, if abs(j) == half and half > 0 then col[4] elseif q > 0.75 then col[0] elseif j < 0 then col[1] else col[2])
			end
			s += 1
		end
	end
	ctx:drawImage(CV.fromBuffer(W, W, buf), round(e.x) - c, round(e.y) - c)
end
