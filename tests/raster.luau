-- A stand-in for the graphics card: puts the layers together into one picture, K pixels to one of the game's.
return function(CV, W, H, K)
	local B = {}
	local w, h = W * K, H * K
	local out = buffer.create(w * h * 4)
	local ox, oy = 0, 0
	local floor = math.floor
	local ops = {}
	local order = nil
	function B.order(o) order = o end
	local function quad(z, img, rx, ry, rw, rh, x, y, qw, qh, turn, r, g, b, alpha) ops[#ops + 1] = { z, #ops, img, rx, ry, rw, rh, x, y, qw, qh, turn, r, g, b, alpha } end
	function B.begin(x, y) ops = {}; ox, oy = floor(x * K + 0.5), floor(y * K + 0.5) end
	function B.canvas(name, c, scrolls, r, g, b) if c then quad(order[name], c, 0, 0, c._w, c._h, c._w * K / 2 - (if scrolls then ox else 0), c._h * K / 2 - (if scrolls then oy else 0), c._w * K, c._h * K, 0, r, g, b, 1) end end
	function B.wall(_, c, grey, k, x, y, ww, hh, r, g, b)
		quad(1, c, 0, 0, c._w, c._h, (x + ww / 2) * K - ox, (y + hh / 2) * K - oy, ww * K, hh * K, 0, r, g, b, 1)
		if grey then quad(2, grey, 0, 0, c._w, c._h, (x + ww / 2) * K - ox, (y + hh / 2) * K - oy, ww * K, hh * K, 0, r, g, b, k) end
	end
	function B.walls() end
	function B.pool(p, scrolls)
		for i = 1, p.n do
			local o = p[i]
			quad(order[p.name] + i, o.img, o.rx, o.ry, o.rw, o.rh, o.x * K - (if scrolls then ox else 0), o.y * K - (if scrolls then oy else 0), o.w * K, o.h * K, o.turn, o.r, o.g, o.b, o.alpha)
		end
	end
	function B.scale() return K end
	function B.ui(list)
		local z = order.ui
		-- (a small picture stretched by its middle, its corners P to a pixel)
		local function nine(at, img, m, x, y, bw, bh, P, r, g, b, a)
			local e = m * P
			for iy, ys in { { 0, m, y, e }, { m, 1, y + e, bh - 2 * e }, { m + 1, m, y + bh - e, e } } do for ix, xs in { { 0, m, x, e }, { m, 1, x + e, bw - 2 * e }, { m + 1, m, x + bw - e, e } } do
				if xs[2] > 0 and ys[2] > 0 and xs[4] > 0 and ys[4] > 0 then quad(at, img, xs[1], ys[1], xs[2], ys[2], xs[3] + xs[4] / 2, ys[3] + ys[4] / 2, xs[4], ys[4], 0, r, g, b, a) end
			end end
		end
		for i = 1, list.n do
			local o = list[i]
			if o.kind == "box" then
				local x, y = floor(o.x * K + 0.5), floor(o.y * K + 0.5)
				local bw, bh = math.max(1, floor((o.x + o.w) * K + 0.5) - x), math.max(1, floor((o.y + o.h) * K + 0.5) - y)
				if o.a > 0 then
					if o.R > 0 then nine(z + i, CV.pixels2.box(o.R, o.round, 0), o.R, x, y, bw, bh, o.P, o.r, o.g, o.b, o.a)
					else quad(z + i, nil, 0, 0, 1, 1, x + bw / 2, y + bh / 2, bw, bh, 0, o.r, o.g, o.b, o.a) end
				end
				if o.t > 0 then local d = floor(o.t * o.P + 0.5); nine(z + i, CV.pixels2.box(o.R, o.round, o.t), o.R + o.t, x - d, y - d, bw + 2 * d, bh + 2 * d, o.P, o.lr, o.lg, o.lb, o.la) end
			else
				local p = o.pic
				quad(z + i, p.img, p.rx, p.ry, p.rw, p.rh, p.x * K, p.y * K, p.w * K, p.h * K, 0, p.r, p.g, p.b, p.alpha)
			end
		end
	end
	function B.paint()
		table.sort(ops, function(a, b) return if a[1] ~= b[1] then a[1] < b[1] else a[2] < b[2] end)
		buffer.fill(out, 0, 0)
		for i = 3, w * h * 4 - 1, 4 do buffer.writeu8(out, i, 255) end
		for _, q in ops do
			local z, img, rx, ry, rw, rh, x, y, qw, qh, turn, r, g, b, alpha = q[1], table.unpack(q, 3, 16)
			local co, si = math.cos(math.rad(turn)), math.sin(math.rad(turn))
			local ex, ey = (math.abs(co) * qw + math.abs(si) * qh) / 2, (math.abs(si) * qw + math.abs(co) * qh) / 2
			local buf, bw = nil, 0
			if img then buf, bw = CV.pixels(img), img._w end
			for py = math.max(0, floor(y - ey)), math.min(h - 1, floor(y + ey)) do for px = math.max(0, floor(x - ex)), math.min(w - 1, floor(x + ex)) do
				local dx, dy = px + 0.5 - x, py + 0.5 - y
				local u, v = (dx * co + dy * si) / qw + 0.5, (dy * co - dx * si) / qh + 0.5
				if u >= 0 and u < 1 and v >= 0 and v < 1 then
					local pr, pg, pb, pa = 255, 255, 255, 255
					if img then
						local sx, sy = floor(rx + u * rw), floor(ry + v * rh)
						if sx < 0 or sy < 0 or sx >= bw or sy >= img._h then if not B.told then B.told = true; print('!! outside its picture', z, img._w, img._h, rx, ry, rw, rh) end continue end
						local s = buffer.readu32(buf, (sy * bw + sx) * 4)
						pr, pg, pb, pa = s % 256, s // 256 % 256, s // 65536 % 256, s // 16777216
					end
					local k = pa / 255 * alpha
					if k > 0 then
						local at = (py * w + px) * 4
						local d = buffer.readu32(out, at)
						local function mix(o, c, t) return floor(o + (c * t - o) * k + 0.5) end
						buffer.writeu32(out, at, mix(d % 256, pr, r) + mix(d // 256 % 256, pg, g) * 256 + mix(d // 65536 % 256, pb, b) * 65536 + 4278190080)
					end
				end
			end end
		end
		return CV.fromBuffer(w, h, out)
	end
	return B
end
