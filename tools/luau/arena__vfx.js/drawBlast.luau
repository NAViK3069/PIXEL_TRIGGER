function(self, ctx, e, k)
	-- (as in the original, its closures written out: this is a few million pixels to a book of them)
	local CV = JS.CV
	local floor, ceil, max, min, sqrt = math.floor, math.ceil, math.max, math.min, math.sqrt
	local readu32, writeu32 = buffer.readu32, buffer.writeu32
	local R, t = e.r, e.t
	local pal = e.pal or "fire"
	local P = M.RGB[pal] or M.RGB.fire
	local S = if e.smoke then M.RGB.smoke else nil
	if not e.parts then e.parts = M.initBlast(nil, e) end
	local function strong(v) return max(0, min(1, v)) end
	M.glow(nil, ctx, e.x, e.y, R * 4, pal, 1, 0.9 * strong(1 - t / 0.14))
	M.glow(nil, ctx, e.x, e.y - R * 0.3 * k, R * (1.8 + k), pal, 3, 0.55 * strong(1 - k * 1.6) ^ 2)
	local W = M.size(nil, R * 2.9)
	local c = W // 2
	local buf = buffer.create(W * W * 4)
	-- the colours as plain rgb words
	local pc, sc = {}, {}
	for i = 0, 6 do pc[i] = P[i] % 16777216; sc[i] = if S then S[i] % 16777216 else 0 end
	local function put(q, A, col)   -- (the stronger of the two: what's in front, mostly)
		if A >= readu32(buf, q) // 16777216 then writeu32(buf, q, A * 16777216 + col) end
	end
	local function edges(b, r)
		return max(-c, floor(b - r)), min(c - 1, ceil(b + r))
	end
	-- the smoke, behind
	for _, p in JS.of(e.parts.smoke) do
		local s = M.billow(nil, p, t)
		if s then
			local fade = 255 * (1 - s.q) ^ 0.7 * 0.9 * min(1, (t - p.delay) / 0.12)
			local bx, by, br = s.x, s.y, s.r
			local r2, inv, young = br * br, 1 / br, s.q < 0.3
			local ya, yb = edges(by, br)
			local xa, xb = edges(bx, br)
			for y = ya, yb do
				local dy = y - by
				local q = ((c + y) * W + c + xa) * 4
				for x = xa, xb do
					local dx = x - bx
					local d2 = dx * dx + dy * dy
					if d2 <= r2 then
						local dd = d2 * inv * inv
						local A = floor(fade * (1 - dd * dd) + 0.5)
						if A >= 10 then
							local lit = -(dx * 0.5 + dy * 0.85) * inv
							local shade = 0.5 + lit * 0.4 - sqrt(dd) * 0.2
							if S then
								if young and lit < -0.25 then put(q, A, pc[5]) else put(q, A, sc[max(1, min(6, floor(5.5 - shade * 4)))]) end
							else put(q, A, pc[max(3, min(6, floor(6.5 - shade * 3)))]) end
						end
					end
					q += 4
				end
			end
		end
	end
	-- the fire: hottest at the heart of each billow, cooling as it goes
	for _, p in JS.of(e.parts.fire) do
		local s = M.billow(nil, p, t)
		if s then
			local heat = 1 - s.q
			local hot, A0 = heat * heat * 0.85 - 0.12, if s.q < 0.65 then 255 else 255 * (1 - (s.q - 0.65) / 0.35)
			local A1, A2, rim = floor(A0 + 0.5), floor(A0 * 0.55 + 0.5), 0.95 - s.q * 0.55
			local bx, by, br = s.x, s.y, s.r
			local r2, inv = br * br, 1 / br
			local ya, yb = edges(by, br)
			local xa, xb = edges(bx, br)
			for y = ya, yb do
				local dy = y - by
				local q = ((c + y) * W + c + xa) * 4
				for x = xa, xb do
					local dx = x - bx
					local d2 = dx * dx + dy * dy
					if d2 <= r2 then
						local d = sqrt(d2) * inv
						local A = if d > 0.88 then A2 else A1
						if A >= 10 then
							local lit = -(dx * 0.5 + dy * 0.85) * inv
							local l = hot + (1 - d) * 0.35 + lit * 0.15
							if S and (l < 0.2 or d > rim) then put(q, A, sc[max(2, min(5, floor(4.5 - lit * 1.5)))])
							elseif l < 0.12 then put(q, A, pc[5])
							else put(q, A, pc[max(0, min(5, floor((1 - l) * 5 + 0.5)))]) end
						end
					end
					q += 4
				end
			end
		end
	end
	ctx:drawImage(CV.fromBuffer(W, W, buf), floor(e.x - c + 0.5), floor(e.y - c + 0.5))
	if not (JS.flips and JS.flips.baking) then M.blastBits(nil, ctx, e, t, pal) end
end
