--!optimize 2
-- Effects made beforehand and played back, rather than worked out a pixel at a time while a fight's on.
--
-- An effect that looks the same whenever it goes off (a ring, a blast, a slash, the black hole...) is a "book": its
-- frames, each painted once by the game's own drawing, cut down to the part that's drawn on and kept packed. Playing it
-- is one picture put down a frame. The soft light round it isn't in the pictures: it's kept as what it was asked for,
-- for the graphics card to do (see `halo` in layers.luau).
--
-- A book's name says all there is to know to make it, so the ones a fight's going to want (flipbooks.luau) can be made
-- before it starts, a little each frame (`work`). One that's wanted and isn't made yet is made as it goes: after SPEND
-- in a frame the one just before or after it may stand in for it, if that is made. An effect's never left out.
--
-- On Roblox they aren't made at all: tools/pack.js has made every one there and they come with the game (src/effects,
-- see `F.source`). Only what isn't among them is made as it goes.
--
-- Those the original paints finer than the world's pixels are too (res 2: two to one of them each way). They're never put
-- on a canvas here: always pictures of their own, for the graphics card to put down at the screen's own fineness.
--
-- A frame's picture is in `d`: either as it is (from byte r), or as n runs of one colour: from g how far on from the end
-- of the last each starts and how long it is (two bytes each), from k its colour.
return function(JS, G, CV, R)
	local F = { stats = { baked = 0, played = 0, late = 0, bytes = 0, ms = 0 } }
	local stats = F.stats
	local floor, ceil, max, min, abs, pi = math.floor, math.ceil, math.max, math.min, math.abs, math.pi
	local readu32, writeu32 = buffer.readu32, buffer.writeu32
	local SPEND = 0.0025
	F.room = 120e6               -- bytes of frames to keep
	F.most = 4e6                 -- pixels of them to have ready as pictures
	local clock = os.clock
	local now, spent = 0, 0
	local books, bookN = {}, 0
	local queue, head, tail = {}, 1, 0

	------------------------------------------------------------ making a frame
	local scratch, NONE = {}, { halos = {} }
	local halos, fineness = nil, 1
	local function board(W, H)
		local k = W * 4096 + H
		local c = scratch[k]
		if not c then
			c = CV.new(W, H)
			c._soft, c._over, c._cells = true, true, {}
			c._image, c._stroke, c._wash = function() return false end, function() return false end, function() return false end
			c._rect = function(self, x, y, w, h)
				local g = self.fillStyle
				if type(g) ~= "table" or g.linear or self._clip then return false end
				local q = fineness
				halos[#halos + 1] = { a = self._a / q, b = self._b / q, c = self._c / q, d = self._d / q, e = (self._e - W / 2) / q, f = (self._f - H / 2) / q, x = x, y = y, w = w, h = h, style = g, alpha = self.globalAlpha }
				return true
			end
			scratch[k] = c
		end
		return c
	end
	F.live = {}                      -- (what's been made while playing: ought to be next to nothing, see tools/pack.js)
	local function bake(b, i)
		local t0 = clock()
		F.live[b.key] = (F.live[b.key] or 0) + 1
		if b.run then   -- (not frames of its own: something for the drawing to have ready)
			local ok, why = pcall(b.run, i)
			if not ok then JS.report("effect " .. b.key, why) end
			b.frames[i] = NONE
			b.made += 1
			stats.baked += 1
			local d = clock() - t0
			spent += d
			stats.ms += d * 1000
			return NONE
		end
		local res = b.res or 1
		local W, H = b.W * res, b.H * res
		fineness = res
		local c = board(W, H)
		local g = c:getContext("2d")
		CV.ready(c)
		buffer.fill(c._buf, 0, 0)
		table.clear(c._cells)
		c._dark = false
		g:_reset()
		g.imageSmoothingEnabled = false
		g:translate(W / 2, H / 2)
		g:scale(res, res)
		halos = {}
		F.baking = true
		local ok, why = pcall(b.paint, g, i)
		F.baking = false
		if not ok then JS.report("effect " .. b.key, why) end
		local fr = { halos = halos, light = not c._dark, res = res }      -- (light: nothing but light in it, that adds to what's there)
		-- the part drawn on, and how many runs of one colour are in it
		local buf = c._buf
		local x0, x1, y0, y1, runs = W, -1, H, -1, 0
		local cx0, cx1, cy0, cy1 = 99, -1, 99, -1      -- (only looked for where something's been drawn)
		for q in c._cells do local u, v = q % 64, q // 64; cx0, cx1, cy0, cy1 = min(cx0, u), max(cx1, u), min(cy0, v), max(cy1, v) end
		local X0, X1 = cx0 * 32, min(W, cx1 * 32 + 32) - 1
		for y = cy0 * 32, min(H, cy1 * 32 + 32) - 1 do
			local p = y * W * 4
			local was, any = 0, false
			for x = X0, X1 do
				local v = readu32(buf, p + x * 4)
				if v >= 16777216 then
					if v ~= was then runs += 1 end
					if x < x0 then x0 = x end
					if x > x1 then x1 = x end
					any = true
				end
				was = v
			end
			if any then if y < y0 then y0 = y end y1 = y end
		end
		if x1 >= 0 then
			local w, h = x1 - x0 + 1, y1 - y0 + 1
			if w * h > 9000 then   -- (to sizes that come up again, for the pictures to be used again)
				local q = 32 * res
				w, h = min(W - x0, ceil(w / q) * q), min(H - y0, ceil(h / q) * q)
				x1, y1 = x0 + w - 1, y0 + h - 1
			end
			fr.w, fr.h, fr.x, fr.y = w, h, (x0 - W // 2) / res, (y0 - H // 2) / res
			if not b.whole and w * h > 4000 and runs * 2 < w * h then
				local all = runs + w * h // 65535 + 1
				local out, n, last = buffer.create(all * 8), 0, 0
				for y = y0, y1 do
					local p, was, from = y * W * 4, 0, 0
					for x = x0, x1 + 1 do
						local v = if x <= x1 then readu32(buf, p + x * 4) else 0
						if v < 16777216 then v = 0 end
						if v ~= was then
							if was ~= 0 then
								local at = (y - y0) * w + from - x0
								while at - last > 65535 do writeu32(out, n * 4, 65535); n += 1; last += 65535 end
								writeu32(out, n * 4, at - last + (x - from) * 65536)
								writeu32(out, (all + n) * 4, was)
								n += 1
								last = at + x - from
							end
							was, from = v, x
						end
					end
				end
				fr.d, fr.g, fr.k, fr.n = out, 0, all * 4, n
			else
				local out = buffer.create(w * h * 4)
				for y = 0, h - 1 do buffer.copy(out, y * w * 4, buf, ((y0 + y) * W + x0) * 4, w * 4) end
				fr.d, fr.r = out, 0
			end
			local size = buffer.len(fr.d)
			b.bytes += size
			stats.bytes += size
		end
		b.frames[i] = fr
		b.made += 1
		stats.baked += 1
		local d = clock() - t0
		spent += d
		stats.ms += d * 1000
		return fr
	end

	------------------------------------------------------------ playing one
	local live, livePx = {}, 0      -- frames with their picture made up just now
	local fineN = 0                 -- (how many of them are big fine ones: let go of as soon as they've been seen)
	local spare, spareN = {}, 0
	local function picture(fr)
		local c = fr.c
		if not c then
			local w, h, d = fr.w, fr.h, fr.d
			local k = w * 4096 + h
			local l = spare[k]
			c = l and table.remove(l)
			local buf = if c then c._buf else buffer.create(w * h * 4)
			if c then spareN -= 1 end
			if fr.r then buffer.copy(buf, 0, d, fr.r, w * h * 4)
			else
				if c then buffer.fill(buf, 0, 0) end
				local at, k = 0, fr.k - fr.g
				for q = fr.g, fr.g + (fr.n - 1) * 4, 4 do
					local p = readu32(d, q)
					local n = p // 65536
					at += p % 65536
					if n > 0 then
						local v = readu32(d, q + k)
						for i = at * 4, (at + n - 1) * 4, 4 do writeu32(buf, i, v) end
						at += n
					end
				end
			end
			if not c then c = CV.fromBuffer(w, h, buf) else CV.wrote(c) end
			c._fine, c._fx, c.res = fr.fine or fr.res > 1, fr.res > 1, fr.res
			-- (hardly any room for pictures: as fine as the world's pixels will have to do)
			if fr.res > 1 and CV.tight() then
				local W, H = ceil(w / 2), ceil(h / 2)
				local from, to = c._buf, buffer.create(W * H * 4)
				for y = 0, H - 1 do for x = 0, W - 1 do
					local r, g, b, a = 0, 0, 0, 0
					for j = 0, min(1, h - 1 - y * 2) do for i = 0, min(1, w - 1 - x * 2) do
						local v = readu32(from, ((y * 2 + j) * w + x * 2 + i) * 4)
						local k = v // 16777216
						if k > 0 then r += v % 256 * k; g += v // 256 % 256 * k; b += v // 65536 % 256 * k; a += k end
					end end
					if a > 0 then writeu32(to, (y * W + x) * 4, r // a + g // a * 256 + b // a * 65536 + ceil(a / 4) * 16777216) end
				end end
				c = CV.fromBuffer(W, H, to)
				c._fine, c._fx, c.res = true, true, 1
			end
			fr.c = c
			live[#live + 1] = fr
			livePx += w * h
			if fr.res > 1 and w * h > 9000 then fineN += 1 end
		end
		fr.at = now
		return c
	end
	-- frame i of b, made if need be
	local function frameOf(b, i)
		b.at = now
		stats.played += 1
		if i < 0 then i = 0 elseif i >= b.n then i = b.n - 1 end
		local fr = b.frames[i]
		if not fr then
			if not b.asked then b.asked, b.soon = true, true; if head > 1 then head -= 1; queue[head] = b else table.insert(queue, 1, b); tail += 1 end end
			if spent < SPEND then fr = bake(b, i)
			else
				stats.late += 1
				fr = b.frames[i - 1] or b.frames[i + 1] or bake(b, i)
			end
		end
		return fr
	end
	F.frame, F.picture = frameOf, picture
	-- The picture after this one, made and sent to the card before it's wanted: one that's only just been made isn't always
	-- there to be seen by the end of the frame (see `hold` in gui.luau: it's seen from a copy till it is).
	local function ahead(b, i)
		if not (CV.route and CV.route.warm) then return end
		if i == 0 and b.last == b.n - 1 then b.loops = true end
		b.last = i
		for k = 1, 2 do
			local j = i + k
			if j >= b.n then if not b.loops then return end j %= b.n end
			local fr = b.frames[j]
			if fr and fr.w then
				if b.fine then fr.fine = true end
				CV.route.warm(picture(fr))
			end
		end
	end
	F.ahead = ahead
	-- (these say for themselves how faint they are, whatever was drawn before them: the rest go by what's set)
	local OWN = { ["@bloodSigil"] = true, ["@drawChidoriHit"] = true, ["@drawChidoriStab"] = true, ["@drawDragon"] = true, ["@drawRiftBurst"] = true, ["@drawRiftPortal"] = true, ["@exGuide"] = true, aura = true, lines = true, roar = true, spikes = true }
	function F.play(ctx, b, i, x, y)
		local fr = frameOf(b, i)
		local alpha, op, style = ctx.globalAlpha, ctx.globalCompositeOperation, ctx.fillStyle
		local pa = if OWN[b.name] then 1 else alpha
		if #fr.halos > 0 then
			local A, D, E, Fy = ctx._a, ctx._d, ctx._e, ctx._f
			ctx.globalCompositeOperation = "lighter"
			for _, o in fr.halos do
				ctx._a, ctx._b, ctx._c, ctx._d, ctx._e, ctx._f = A * o.a, D * o.b, A * o.c, D * o.d, E + A * (x + o.e), Fy + D * (y + o.f)
				ctx.fillStyle, ctx.globalAlpha = o.style, alpha * o.alpha
				ctx:fillRect(o.x, o.y, o.w, o.h)
			end
			ctx._a, ctx._b, ctx._c, ctx._d, ctx._e, ctx._f = A, 0, 0, D, E, Fy
			ctx.globalAlpha, ctx.globalCompositeOperation, ctx.fillStyle = alpha, op, style
		end
		if fr.w and not (fr.n and fr.res == 1 and ctx._b == 0 and CV.route and CV.route.runs(ctx, fr, floor(x + 0.5) + fr.x, floor(y + 0.5) + fr.y, pa)) then
			local smooth = ctx.imageSmoothingEnabled
			ctx.imageSmoothingEnabled = false
			ctx.globalAlpha = pa
			if fr.res == 1 then ctx:drawImage(picture(fr), floor(x + 0.5) + fr.x, floor(y + 0.5) + fr.y)
			else local c = picture(fr); ctx:drawImage(c, floor(x + 0.5) + fr.x, floor(y + 0.5) + fr.y, c._w / c.res, c._h / c.res) end
			ctx.imageSmoothingEnabled, ctx.globalAlpha = smooth, alpha
			ahead(b, i)
		end
	end

	-- The same turned by a (and grown by sx, sy, faded): one picture, that the graphics card turns, as it does the guns.
	function F.turned(ctx, b, i, x, y, a, sx, sy, alpha)
		local fr = frameOf(b, i)
		ctx:save()
		ctx:translate(x, y)
		if a ~= 0 then ctx:rotate(a) end
		ctx:scale(sx or 1, sy or 1)
		local pa = (if OWN[b.name] then 1 else ctx.globalAlpha) * (alpha or 1)
		alpha = ctx.globalAlpha * (alpha or 1)
		ctx.globalAlpha = pa
		if fr.w then
			fr.fine = true
			local c = picture(fr)
			c._fine = true
			ctx.imageSmoothingEnabled = false
			ctx:drawImage(c, fr.x, fr.y, c._w / c.res, c._h / c.res)
			b.fine = true
			ahead(b, i)
		end
		if #fr.halos > 0 then
			ctx.globalCompositeOperation = "lighter"
			for _, o in fr.halos do
				ctx:save()
				ctx:transform(o.a, o.b, o.c, o.d, o.e, o.f)
				ctx.fillStyle, ctx.globalAlpha = o.style, alpha * o.alpha
				ctx:fillRect(o.x, o.y, o.w, o.h)
				ctx:restore()
			end
		end
		ctx:restore()
	end

	-- Whatever this match's fighters are going to want, first; with no match on, everything, if there's room for it.
	F.all = true
	local ready, list, every = {}, nil, false
	function F.prepare(skills, idle)
		if not list then return end
		local function has(k)
			if not k or ready[k] or not list.skills[k] then return end
			ready[k] = true
			F.want(list.skills[k], true)
		end
		if not ready[1] then ready[1] = true; F.want(list.common, true) end
		for _, k in skills do has(k) end
		if idle and F.all and not F.source and not every then every = true; for _, l in list.skills do F.want(l) end end
	end
	function F.list(l) list = l end

	------------------------------------------------------------ the books, by name
	local RATE, nameOf, open_
	local kinds = {}     -- [the name's first word] = function(words) -> { W, H, n, paint }
	F.kinds = kinds
	-- One made by tools/pack.js, from what it was packed as (tests/pack.luau).
	local pen = CV.new(1, 1):getContext("2d")
	local function unpack(b, d)
		local at = 0
		local function u8() at += 1; return buffer.readu8(d, at - 1) end
		local function u16() at += 2; return buffer.readu16(d, at - 2) end
		local function i16() at += 2; return buffer.readi16(d, at - 2) end
		local function u32() at += 4; return readu32(d, at - 4) end
		local function f32() at += 4; return buffer.readf32(d, at - 4) end
		local n = u16()
		if n > 0 and n ~= b.n then return end
		for i = 0, n - 1 do
			local what = u8()
			local fr = { halos = {}, light = what // 4 % 2 == 1, res = if what >= 8 then 2 else 1 }
			if what % 4 > 0 then
				fr.d, fr.x, fr.y, fr.w, fr.h = d, i16() / fr.res, i16() / fr.res, u16(), u16()
				if what % 4 == 1 then fr.r = u32() else fr.g, fr.k, fr.n = u32(), u32(), u32() end
			end
			for j = 1, u8() do
				local o = { a = f32(), b = f32(), c = f32(), d = f32(), e = f32(), f = f32(), x = f32(), y = f32(), w = f32(), h = f32(), alpha = f32() }
				local g = pen:createRadialGradient(f32(), f32(), f32(), f32(), f32(), f32())
				for q = 1, u8() do g[q] = { f32(), f32(), f32(), f32(), f32() } end
				o.style = g
				fr.halos[j] = o
			end
			b.frames[i] = fr
		end
		-- (and pictures kept by name)
		for _ = 1, u16() do
			local name = buffer.readstring(d, at + 1, u8())
			at += #name
			local x, y, w, h, from = i16(), i16(), u16(), u16(), u32()
			local buf = buffer.create(w * h * 4)
			buffer.copy(buf, 0, d, from, w * h * 4)
			CV.putTrim(name, w, h, x, y, buf)
		end
		if b.run then for i = 0, b.n - 1 do b.frames[i] = NONE end return end      -- (those were all it was for)
		b.made, b.bytes = b.n, buffer.len(d)
		stats.bytes += b.bytes
	end
	local function open(key)
		local b = books[key]
		if b == nil then
			local w = string.split(key, ";")
			local make = kinds[w[1]]
			b = make and make(w) or false
			if b then
				b.name = w[1]
				b.key, b.frames, b.made, b.bytes, b.at = key, {}, 0, 0, now
				if not b.run then b.W, b.H = ceil(b.W / 32) * 32, ceil(b.H / 32) * 32 end
				bookN += 1
				local d = F.source and F.source(key)
				if d then unpack(b, d) end
			end
			books[key] = b
		end
		return b
	end
	open_ = open
	F.open, F.nameOf = open, function(e) return if RATE[e.kind] then nameOf(e) else nil end
	F.books = books
	-- to be made when there's time (soon: before the others)
	function F.want(keys, soon)
		if F.source then   -- (already made: only to be got out)
			for _, k in keys do if books[k] == nil then tail += 1; queue[tail] = k end end
			return
		end
		if soon then
			local l, n = {}, 0
			for _, k in keys do local b = open(k); if b and b.made < b.n then b.asked, b.soon = true, true; n += 1; l[n] = b end end
			for i = head, tail do n += 1; l[n] = queue[i] end   -- (one that's there twice is found done the second time)
			queue, head, tail = l, 1, n
			return
		end
		for _, k in keys do
			local b = open(k)
			if b then b.at = now; if not b.asked and b.made < b.n then b.asked = true; tail += 1; queue[tail] = b end end
		end
	end
	function F.left() return tail - head + 1 end
	-- (fight: only what this fight's going to want; the rest can wait until it's over)
	function F.work(seconds, fight)
		local t0 = clock()
		while head <= tail do
			local b = queue[head]
			if type(b) == "string" then
				b = open(b)
				if not b or b.made >= b.n or b.run and b.frames[0] then
					queue[head] = false
					head += 1
					if clock() - t0 > seconds then break end
					continue
				end
				b.asked, b.soon = true, true
				queue[head] = b
			end
			if fight and not b.soon then return end
			local i = b.next or 0
			while i < b.n and b.frames[i] do i += 1 end
			b.next = i
			if i >= b.n then b.asked, b.soon, b.next = false, false, 0; queue[head] = false; head += 1
			else bake(b, i) end
			if clock() - t0 > seconds then break end
		end
		if head > tail then head, tail = 1, 0; table.clear(queue) end
	end
	-- (after each frame)
	function F.endFrame()
		now += 1
		spent = 0
		if livePx > F.most or now % 60 == 0 or fineN > 0 and now % 4 == 0 then
			local old = if livePx > F.most then 20 else 600
			local n = 0
			fineN = 0
			for i = 1, #live do
				local fr = live[i]
				if now - fr.at > (if fr.res > 1 and fr.w * fr.h > 9000 then 2 else old) then
					local c = fr.c
					-- (a big one's kept to be another: making and dropping them costs more than filling them in)
					if fr.w * fr.h > 9000 and c._w == fr.w and spareN < 24 and not c._variants and c._inBuf then
						local k = fr.w * 4096 + fr.h
						local l = spare[k]
						if not l then l = {}; spare[k] = l end
						l[#l + 1] = c
						spareN += 1
						c._slot, c._moving, c._snaps = nil, nil, nil
					else CV.free(c) end
					fr.c = nil; livePx -= fr.w * fr.h
				else n += 1; live[n] = fr; if fr.res > 1 and fr.w * fr.h > 9000 then fineN += 1 end end
			end
			for i = #live, n + 1, -1 do live[i] = nil end
		end
		if stats.bytes > F.room and now % 60 == 0 then
			local l = {}
			for _, b in books do if b and b.made > 0 and now - b.at > 600 and not b.asked then l[#l + 1] = b end end
			table.sort(l, function(a, b) return a.at < b.at end)
			for _, b in l do
				if stats.bytes < F.room * 0.8 then break end
				stats.bytes -= b.bytes
				books[b.key] = nil
			end
		end
	end

	------------------------------------------------------------ the effects in arena/vfx.js
	-- "ring;60;blood;..." : the kind, its size, its colours, then what's different from how it comes
	local V = R["arena/vfx.js"]
	RATE = { blast = 30, ring = 60, star = 60, slash = 60, spikes = 60, roar = 40, lines = 45, aura = 30, dust = 30 }
	local SEEDS = { blast = 2, spikes = 3, roar = 1, lines = 2, aura = 2, dust = 2 }
	local FIELD = { "n", "w", "sq", "dir", "a", "sweep", "tilt", "spread", "h", "smoke", "dur" }
	local STEP = { n = 1, w = 1, sq = 10, dir = 1, a = 24 / (2 * pi), sweep = 5, tilt = 10, spread = 5, h = 0.5, dur = 20 }
	local function near(r) return if r < 24 then floor(r + 0.5) elseif r < 60 then floor(r / 2 + 0.5) * 2 elseif r < 120 then floor(r / 4 + 0.5) * 4 else floor(r / 8 + 0.5) * 8 end
	function nameOf(e)
		local kind = e.kind
		local l = { kind, tostring(near(e.r or 12)), e.pal or "", "" }
		for _, f in FIELD do
			local v = e[f]
			if v == nil or f == "a" and (e.spread or 7) > 6.2 and kind == "spikes" then continue end
			if f == "smoke" then if v and v ~= 0 then l[#l + 1] = "smoke=1" end continue end
			if f == "a" then v = v % (2 * pi) end
			local q = floor(v * STEP[f] + 0.5)
			if f == "a" then q %= 24 end
			if f == "dur" then q = max(1, q) end
			l[#l + 1] = f .. "=" .. q
		end
		l[4] = tostring(floor(e.seed) % (SEEDS[kind] or 1))
		return table.concat(l, ";")
	end
	for kind, rate in RATE do
		kinds[kind] = function(w)
			local draw = V.DRAW[kind]
			local e = { kind = kind, r = tonumber(w[2]), x = 0, y = 0, seed = tonumber(w[4]) * 13.37 + 3.1, dur = V.DUR[kind] }
			if w[3] ~= "" then e.pal = w[3] end
			for i = 5, #w do
				local f, q = string.match(w[i], "^(%a+)=(-?%d+)$")
				if f == "smoke" then e.smoke = true elseif f then e[f] = tonumber(q) / STEP[f] end
			end
			local r, n = e.r, max(4, ceil(e.dur * rate))
			local wide, tall = r * 2 + 12, r * 2 + 12
			if kind == "blast" then wide = ceil(r * 2.9 / 8) * 16 + 16; tall = wide
			elseif kind == "ring" then local s = max(1, e.sq or 1); wide += 8; tall = tall * s + 8
			elseif kind == "slash" then local k = (e.w or r * 0.4) * 2; wide += k; tall += k
			elseif kind == "spikes" then wide += 12; tall += 12
			elseif kind == "roar" then wide += 12; tall += 12
			elseif kind == "lines" then wide += 24; tall += 24
			elseif kind == "aura" then wide += 8; tall = (e.h or 40) * 2 + 24
			elseif kind == "dust" then wide += 40; tall = 80 end
			return { W = wide, H = tall, n = n, e = e, paint = function(g, i)
				e.t = (i + 0.5) / n * e.dur
				draw(V.DRAW, g, e, e.t / e.dur)
			end }
		end
	end
	function F.vfx(ctx, e)
		if not RATE[e.kind] then return V.DRAW[e.kind](V.DRAW, ctx, e, e.t / e.dur) end
		local b = e._book
		if not b then b = open(nameOf(e)); e._book = b end
		F.play(ctx, b, floor(e.t / e.dur * b.n), e.x, e.y)
		if e.kind == "blast" then
			-- (what flies off it goes a long way, on its own)
			if not b.e.parts then b.e.parts = V.initBlast(nil, b.e) end
			e.parts = b.e.parts
			V.blastBits(nil, ctx, e, e.t, e.pal or "fire")
		end
	end

	------------------------------------------------------------ the bigger ones: a function that draws it at (x, y), k of the way through
	-- at: which argument's which (after the canvases)
	local function wrap(mod, fn, canvases, order, dur, rate, across, seeds, ways)
		local M = R[mod]
		local was = M[fn]
		if not was then error("flips: no " .. mod .. " " .. fn) end
		local ix = {}
		for i, k in order do ix[k] = i end
		kinds["@" .. fn] = function(w)
			local size, way, seed = tonumber(w[2]), tonumber(w[3]), tonumber(w[4])
			local n = max(4, ceil(dur * rate))
			local ang = way / (ways or 1) * 2 * pi
			local wide = ceil(across(size)) + 8
			return { W = wide, H = wide, n = n, res = 2, paint = function(g, i)
				local k = (i + 0.5) / n
				local v = { x = 0, y = 0, R = size, k = k, t = k * dur + seed * 5.3, seed = seed * 7.7 + 1.3, ax = math.cos(ang), ay = math.sin(ang) }
				local a = table.create(canvases, g)
				for j, name in order do a[canvases + j] = v[name] end
				was(nil, table.unpack(a, 1, canvases + #order))
			end }
		end
		M[fn] = function(self, ctx, ...)
			if F.baking then return was(self, ctx, ...) end
			local a = { select(canvases, ...) }
			local way = 0
			if ix.ax then way = floor(math.atan2(a[ix.ay] or 0, a[ix.ax] or 1) / (2 * pi) * ways + 0.5) % ways end
			local size = if ix.R then a[ix.R] or 0 else 0
			local b = open("@" .. fn .. ";" .. floor(size + 0.5) .. ";" .. way .. ";" .. floor((a[ix.seed] or 0) * 997) % seeds)
			F.play(ctx, b, floor(a[ix.k] * b.n), a[ix.x], a[ix.y])
		end
	end
	-- ... and one that goes on as long as it goes on, coming round again: secs of it (once it's fully there)
	local function loop(mod, fn, secs, rate, across)   -- fn(ctx, x, y, R, open, t, seed)
		local M = R[mod]
		local was = M[fn] or error("flips: no " .. mod .. " " .. fn)
		local n = floor(secs * rate + 0.5)
		kinds["@" .. fn] = function(w)
			local size = tonumber(w[2])
			local wide = ceil(across(size)) + 8
			return { W = wide, H = wide, n = n, paint = function(g, i) was(nil, g, 0, 0, size, 1, (i + 0.5) / rate, 3) end }
		end
		M[fn] = function(self, ctx, x, y, size, open, t, seed)
			if F.baking or open < 0.99 then return was(self, ctx, x, y, size, open, t, seed) end
			F.play(ctx, open_("@" .. fn .. ";" .. floor(size + 0.5)), floor(t * rate) % n, x, y)
		end
	end
	loop("arena/cutfx.js", "jcSphere", 1.2566, 24, function(r) return r * 2 + 12 end)
	wrap("arena/galaxy.js", "drawHole", 2, { "x", "y", "R", "k", "t", "seed" }, 1.5, 30, function(r) return r * 4.6 end, 2)
	wrap("arena/galaxy.js", "drawBoom", 2, { "x", "y", "R", "k", "t", "seed" }, 0.7, 40, function(r) return r * 6 end, 2)
	wrap("arena/flame.js", "drawBlast", 1, { "x", "y", "k", "t", "seed", "ax", "ay" }, 0.6, 40, function() return 200 end, 1, 16)
	wrap("arena/swords.js", "drawStab", 2, { "x", "y", "k", "t", "seed", "ax", "ay" }, 0.45, 40, function() return 90 end, 1, 16)
	F.more = function(f) f(JS, G, CV, R, F, open, wrap, loop) end   -- (flipkinds.luau)
	CV.flips = F
	return F
end
