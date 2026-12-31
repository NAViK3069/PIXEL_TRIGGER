--!optimize 2
-- The layers (see Runtime.layers), as Roblox's own interface things: labels and frames the graphics card draws, moves
-- and turns. Only what's different from the last frame is set.
return function(gui: ScreenGui, CV)
	local B = {}
	local K, W, H = 1, 1, 1          -- device pixels to one of the game's; the game's picture
	local ox, oy = 0, 0
	local PIX, SMOOTH = Enum.ResamplerMode.Pixelated, Enum.ResamplerMode.Default
	local MID = Vector2.new(0.5, 0.5)
	local floor, V2, C3, off = math.floor, Vector2.new, Color3.new, UDim2.fromOffset
	local abs = math.abs
	local function max1(v) return if v < 1 then 1 else v end
	local BASE = nil                 -- what's over what (from layers.luau)
	function B.order(o) BASE = o end
	local made = 0
	local function label(z)
		made += 1
		local l = Instance.new("ImageLabel")
		l.BackgroundTransparency, l.BorderSizePixel, l.ResampleMode, l.Visible, l.ZIndex, l.Active = 1, 0, PIX, false, z, false
		l.Parent = gui
		return l
	end
	function B.size(k, w, h) K, W, H = k, w, h end
	function B.scale() return K end   -- (B.fine: a phone's screen, where these pixels are each several of the real ones)
	-- The card has only the pictures that are on a label. One that's on none is let go of at once, and there's nothing to be
	-- seen for a frame or two when it's next wanted, however long ago it was made: a book's frames, taking turns on one
	-- label, went on and off. (Measured in Studio: put up the frame it's made or comes back, blank every time; on another
	-- label since before, never, and that may be a hidden one, that's not drawn.) So each has a hidden label of its own for as
	-- long as there's the picture. And one that's had it for less than HELD frames is copied to a page that's always there,
	-- and seen from that.
	local HELD = 1
	local contents, spareL, frameN = {}, {}, 0
	local function hold(img)
		local r = contents[img]
		if r then return r end
		local l = table.remove(spareL)
		if not l then l = label(1); l.Size = off(1, 1) end
		r = { c = Content.fromObject(img), l = l, since = frameN }
		l.ImageContent = r.c
		contents[img] = r
		return r
	end
	local function contentOf(img) return hold(img).c end
	function CV.dropped(img)
		local r = img and contents[img]
		if not r then return end
		contents[img] = nil
		r.l.ImageContent = Content.none
		spareL[#spareL + 1] = r.l
	end
	local PW, PH = 1024, 512       -- (room for two of the screen's own canvases)
	local page, copied = nil, {}
	-- its places, in rows: { y, h, x: how far along it's taken, f: when anything in it was last on the screen }. One that was on
	-- the screen in the last few frames isn't given to another picture: the card may take what's in the page now for the
	-- frame before, and that picture would be there for a moment where the first was.
	local rows, row = {}, nil
	local SET = Enum.ImageCombineType.Overwrite
	B.stats = { copied = 0, blank = 0, early = 0, what = "" }
	local function place(w, h)
		if w > PW or h > PH then return nil end
		if not row or row.x + w > PW or h > row.h then
			local y = if row then row.y + row.h else 0
			if y + h > PH then y = 0 end
			for _, q in rows do if q.y < y + h and y < q.y + q.h and q.f > frameN - 2 then return nil end end
			for i = #rows, 1, -1 do local q = rows[i]; if q.y < y + h and y < q.y + q.h then table.remove(rows, i) end end
			row = { y = y, h = h, x = 0, f = frameN }
			rows[#rows + 1] = row
		end
		local x = row.x
		row.x += w
		return x, row.y, row
	end
	-- what to show for img (its canvas c): itself, or the page and where on it
	local function shown(img, c)
		local r = hold(img)
		if r.ok then return img, 0, 0 end
		if frameN - r.since >= HELD then r.ok = true; return img, 0, 0 end
		local at = copied[img]
		if not at then
			local pi = page and CV.image(page)
			if not pi or not hold(pi).ok then B.stats.early += 1; return img, 0, 0 end      -- (the first frames of all)
			-- (four of the shared ones side by side, as they are; a gap round the rest)
			local w, h = c._w, c._h
			local gap = if w == 256 and h == 256 then 0 else 2
			local x, y, q = place(w + gap, h + gap)
			if not x then
				B.stats.blank += 1
				if #B.stats.what < 600 then B.stats.what ..= ` {w}x{h}@{frameN}` end
				return img, 0, 0
			end
			at = { x = x, y = y, row = q }
			copied[img] = at
		end
		at.f, at.row.f = frameN, frameN
		if at.ver ~= c._ver then
			at.ver = c._ver
			page._img:DrawImage(V2(at.x, at.y), img, SET)
			B.stats.copied += 1
		end
		return page._img, at.x, at.y
	end
	function B.begin(x, y)
		frameN += 1
		-- (where there's less room for pictures, half of it)
		local _, limit = CV.holding()
		local want = if limit < 4200000 then math.max(260, H + 6) else math.max(512, H * 2 + 12)
		if not page or want < PH then
			if page then CV.free(page) end
			PH = want
			page = CV.canvasFor(PW, PH)
			page.pinned, page._name = true, "page"
			table.clear(rows); table.clear(copied)
			row = nil
		end
		local pi = CV.image(page)
		if pi then local r = hold(pi); r.ok = frameN - r.since >= HELD end
		for img, at in copied do if at.f < frameN - 1 then copied[img] = nil end end
		ox, oy = floor(x * K + 0.5), floor(y * K + 0.5)
	end
	-- (is it there to be seen, if it's put up now? If not it will be soon, for having been asked about)
	function B.ready(c)
		local img = CV.image(c)
		if not img then return false end
		return frameN - hold(img).since >= HELD
	end

	-- (the same for one of the screen's layers, if there is one: it's not to be made for this)
	function B.hold(c) if c._img then hold(c._img) end end
	-- one that'll be on the screen in a frame or two
	function B.warm(c)
		local img = CV.image(c)
		if img then hold(img) end
	end

	------------------------------------------------------------ canvases, the size of the screen
	local canvases = {}
	function B.canvas(name, c, scrolls, r, g, b)
		local o = canvases[name]
		if not c then if o and o.on then o.on = false; o.l.Visible = false end return end
		if not o then o = { l = label(BASE[name]), on = false }; canvases[name] = o end
		local img = CV.image(c)
		if not img then return end
		local dx, dy, own = 0, 0, img
		img, dx, dy = shown(img, c)
		if o.img ~= img then o.img = img; o.l.ImageContent = contentOf(img) end
		if img ~= own or o.cut then
			o.cut = img ~= own
			o.l.ImageRectOffset, o.l.ImageRectSize = V2(dx, dy), if o.cut then V2(c._w, c._h) else Vector2.zero
		end
		local x, y = if scrolls then -ox else 0, if scrolls then -oy else 0
		local w, h = floor(c._w * K + 0.5), floor(c._h * K + 0.5)
		if o.x ~= x or o.y ~= y then o.x, o.y = x, y; o.l.Position = off(x, y) end
		if o.w ~= w or o.h ~= h then o.w, o.h = w, h; o.l.Size = off(w, h) end
		if o.r ~= r or o.g ~= g or o.b ~= b then o.r, o.g, o.b = r, g, b; o.l.ImageColor3 = C3(r, g, b) end
		if not o.on then o.on = true; o.l.Visible = true end
	end

	------------------------------------------------------------ the level's squares
	local walls, wallN = {}, 0
	local function square(o, c, z, x, y, w, h, r, g, b, clear)
		local img = CV.image(c)
		if not img then return end
		if not o.l then o.l = label(z) end
		local x0, y0 = floor(x * K + 0.5) - ox, floor(y * K + 0.5) - oy
		local w0, h0 = floor((x + w) * K + 0.5) - ox - x0, floor((y + h) * K + 0.5) - oy - y0
		if o.img ~= img then o.img = img; o.l.ImageContent = contentOf(img) end
		if o.x ~= x0 or o.y ~= y0 then o.x, o.y = x0, y0; o.l.Position = off(x0, y0) end
		if o.w ~= w0 or o.h ~= h0 then o.w, o.h = w0, h0; o.l.Size = off(w0, h0) end
		if o.r ~= r or o.g ~= g or o.b ~= b then o.r, o.g, o.b = r, g, b; o.l.ImageColor3 = C3(r, g, b) end
		if o.clear ~= clear then o.clear = clear; o.l.ImageTransparency = clear end
		if not o.on then o.on = true; o.l.Visible = true end
	end
	local function hide(o) if o.on then o.on = false; o.l.Visible = false end end
	function B.wall(i, c, grey, k, x, y, w, h, r, g, b)
		local o = walls[i]
		if not o then o = { a = {}, b = {} }; walls[i] = o end
		if not c then hide(o.a) else square(o.a, c, BASE.wall, x, y, w, h, r, g, b, 0) end
		if grey then square(o.b, grey, BASE.wall + 1, x, y, w, h, r, g, b, 1 - k) else hide(o.b) end
	end
	function B.walls(n)
		for i = n + 1, wallN do hide(walls[i].a); hide(walls[i].b) end
		wallN = n
	end

	------------------------------------------------------------ pictures and rectangles
	local pools = {}
	function B.pool(p, scrolls)
		local s = pools[p.name]
		if not s then s = { n = 0 }; pools[p.name] = s end
		local z = BASE[p.name]
		local sx, sy = if scrolls then ox else 0, if scrolls then oy else 0
		local soft = p.name == "lamps" or p.name == "halo" or p.name == "backhalo"
		for i = 1, p.n do
			local o, v = p[i], s[i]
			if not v then v = {}; s[i] = v end
			local x, y, w, h
			if o.turn == 0 then
				local x0, y0 = floor((o.x - o.w / 2) * K + 0.5), floor((o.y - o.h / 2) * K + 0.5)
				w, h = math.max(1, floor((o.x + o.w / 2) * K + 0.5) - x0), math.max(1, floor((o.y + o.h / 2) * K + 0.5) - y0)
				x, y = x0 - sx, y0 - sy
			else
				w, h = math.max(1, floor(o.w * K + 0.5)), math.max(1, floor(o.h * K + 0.5))
				x, y = floor(o.x * K - w / 2 + 0.5) - sx, floor(o.y * K - h / 2 + 0.5) - sy
			end
			local t
			if o.img then
				local img = CV.image(o.img)
				if not img then continue end
				local dx, dy
				img, dx, dy = shown(img, o.img)
				local rx, ry = o.rx + dx, o.ry + dy
				t = v.label
				if not t then
					t = { l = label(z + i) }
					if soft then t.l.ResampleMode = SMOOTH end
					v.label = t
				end
				if v.frame and v.frame.on then v.frame.on = false; v.frame.l.Visible = false end
				local l = t.l
				if t.img ~= img then t.img = img; l.ImageContent = contentOf(img) end
				if t.rx ~= rx or t.ry ~= ry then t.rx, t.ry = rx, ry; l.ImageRectOffset = V2(rx, ry) end
				if t.rw ~= o.rw or t.rh ~= o.rh then t.rw, t.rh = o.rw, o.rh; l.ImageRectSize = V2(o.rw, o.rh) end
				local r, g, b = floor(o.r * 64 + 0.5), floor(o.g * 64 + 0.5), floor(o.b * 64 + 0.5)
				if t.r ~= r or t.g ~= g or t.b ~= b then t.r, t.g, t.b = r, g, b; l.ImageColor3 = C3(r / 64, g / 64, b / 64) end
				if t.a ~= o.alpha then t.a = o.alpha; l.ImageTransparency = 1 - o.alpha end
				-- (an effect finer than the screen: a pixel left out here and there would show, and shimmer as it moves)
				local fine = o.fx and abs(w) < abs(o.rw) * 1.3 or false
				if not soft and t.fine ~= fine then t.fine = fine; l.ResampleMode = if fine then SMOOTH else PIX end
			else
				t = v.frame
				if not t then
					made += 1
					local f = Instance.new("Frame")
					f.BorderSizePixel, f.ZIndex, f.Visible = 0, z + i, false
					f.Parent = gui
					t = { l = f }
					v.frame = t
				end
				if v.label and v.label.on then v.label.on = false; v.label.l.Visible = false end
				if t.r ~= o.r or t.g ~= o.g or t.b ~= o.b then t.r, t.g, t.b = o.r, o.g, o.b; t.l.BackgroundColor3 = C3(o.r, o.g, o.b) end
				if t.a ~= o.alpha then t.a = o.alpha; t.l.BackgroundTransparency = 1 - o.alpha end
			end
			local l = t.l
			if t.x ~= x or t.y ~= y then t.x, t.y = x, y; l.Position = off(x, y) end
			if t.w ~= w or t.h ~= h then t.w, t.h = w, h; l.Size = off(w, h) end
			if t.turn ~= o.turn then t.turn = o.turn; l.Rotation = o.turn end
			if not t.on then t.on = true; l.Visible = true end
		end
		for i = p.n + 1, s.n do
			local v = s[i]
			if v.label and v.label.on then v.label.on = false; v.label.l.Visible = false end
			if v.frame and v.frame.on then v.frame.on = false; v.frame.l.Visible = false end
		end
		s.n = p.n
	end
	------------------------------------------------------------ what's on the screen itself: boxes, words, pictures, in order
	local slots, slotN = {}, 0
	local function thing(class, z)
		made += 1
		local l = Instance.new(class)
		l.BorderSizePixel, l.Visible, l.ZIndex, l.Active = 0, false, z, false
		if class ~= "Frame" then l.BackgroundTransparency = 1 end
		if class == "ImageLabel" then l.ResampleMode = PIX end
		l.Parent = gui
		return { l = l, on = false }
	end
	local KINDS = { "box", "nine", "ring", "img" }
	-- a stepped corner's picture, stretched by its middle: the box itself, or the line round it
	local function nine(t, o, line, x, y, w, h, r, g, b, a)
		local l, R = t.l, o.R + line
		local key = R * 1000 + line * 2 + (if o.round then 1 else 0)
		-- (asked for every frame: what isn't is let go of, and it'd be gone from the screen)
		local img = CV.image(CV.pixels2.box(o.R, o.round, line))
		if not img then return end
		if t.img ~= img then t.img = img; l.ImageContent = contentOf(img) end
		if t.key ~= key then
			t.key = key
			l.ScaleType = Enum.ScaleType.Slice
			l.SliceCenter = Rect.new(R, R, R + 1, R + 1)
		end
		if t.P ~= o.P then t.P = o.P; l.SliceScale = o.P end
		if t.r ~= r or t.g ~= g or t.b ~= b then t.r, t.g, t.b = r, g, b; l.ImageColor3 = C3(r, g, b) end
		if t.a ~= a then t.a = a; l.ImageTransparency = 1 - a end
		if t.x ~= x or t.y ~= y then t.x, t.y = x, y; l.Position = off(x, y) end
		if t.w ~= w or t.h ~= h then t.w, t.h = w, h; l.Size = off(w, h) end
		if not t.on then t.on = true; l.Visible = true end
	end
	local function rest(s, a, b)   -- (what the slot isn't now)
		for _, k in KINDS do if k ~= a and k ~= b then local q = s[k]; if q and q.on then q.on = false; q.l.Visible = false end end end
	end
	function B.ui(list)
		local z0 = BASE.ui
		for i = 1, list.n do
			local o, s = list[i], slots[i]
			if not s then s = {}; slots[i] = s end
			local x, y, w, h
			if o.kind == "box" then
				x, y = floor(o.x * K + 0.5), floor(o.y * K + 0.5)
				w, h = max1(floor((o.x + o.w) * K + 0.5) - x), max1(floor((o.y + o.h) * K + 0.5) - y)
				local fill = if not (o.a > 0) then nil elseif o.R > 0 then "nine" else "box"
				local line = o.t > 0
				rest(s, fill, if line then "ring" else nil)
				if fill == "nine" then
					if not s.nine then s.nine = thing("ImageLabel", z0 + i) end
					nine(s.nine, o, 0, x, y, w, h, o.r, o.g, o.b, o.a)
				elseif fill then
					local t = s.box
					if not t then t = thing("Frame", z0 + i); s.box = t end
					local l = t.l
					if t.r ~= o.r or t.g ~= o.g or t.b ~= o.b then t.r, t.g, t.b = o.r, o.g, o.b; l.BackgroundColor3 = C3(o.r, o.g, o.b) end
					if t.a ~= o.a then t.a = o.a; l.BackgroundTransparency = 1 - o.a end
					if t.x ~= x or t.y ~= y then t.x, t.y = x, y; l.Position = off(x, y) end
					if t.w ~= w or t.h ~= h then t.w, t.h = w, h; l.Size = off(w, h) end
					if not t.on then t.on = true; l.Visible = true end
				end
				if line then
					if not s.ring then s.ring = thing("ImageLabel", z0 + i) end
					local d = floor(o.t * o.P + 0.5)
					nine(s.ring, o, o.t, x - d, y - d, w + 2 * d, h + 2 * d, o.lr, o.lg, o.lb, o.la)
				end
			else
				local p = o.pic
				local img = CV.image(p.img)
				if not img then rest(s); continue end
				local dx, dy
				img, dx, dy = shown(img, p.img)
				local rx, ry = p.rx + dx, p.ry + dy
				rest(s, "img")
				local t = s.img
				if not t then t = thing("ImageLabel", z0 + i); s.img = t end
				local l = t.l
				x, y = floor((p.x - p.w / 2) * K + 0.5), floor((p.y - p.h / 2) * K + 0.5)
				w, h = max1(floor((p.x + p.w / 2) * K + 0.5) - x), max1(floor((p.y + p.h / 2) * K + 0.5) - y)
				if t.img ~= img then t.img = img; l.ImageContent = contentOf(img) end
				if t.rx ~= rx or t.ry ~= ry then t.rx, t.ry = rx, ry; l.ImageRectOffset = V2(rx, ry) end
				if t.rw ~= p.rw or t.rh ~= p.rh then t.rw, t.rh = p.rw, p.rh; l.ImageRectSize = V2(p.rw, p.rh) end
				if t.r ~= p.r or t.g ~= p.g or t.b ~= p.b then t.r, t.g, t.b = p.r, p.g, p.b; l.ImageColor3 = C3(p.r, p.g, p.b) end
				if t.a ~= p.alpha then t.a = p.alpha; l.ImageTransparency = 1 - p.alpha end
				-- (made smaller than it is, a pixel left out here and there would show: smoothed instead)
				local small = w < abs(p.rw)
				if t.small ~= small then t.small = small; l.ResampleMode = if small then SMOOTH else PIX end
				if t.x ~= x or t.y ~= y then t.x, t.y = x, y; l.Position = off(x, y) end
				if t.w ~= w or t.h ~= h then t.w, t.h = w, h; l.Size = off(w, h) end
				if not t.on then t.on = true; l.Visible = true end
			end
		end
		for i = list.n + 1, slotN do for _, k in KINDS do local q = slots[i][k]; if q and q.on then q.on = false; q.l.Visible = false end end end
		slotN = list.n
	end
	function B.made() return made end
	return B
end
