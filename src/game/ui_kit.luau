-- ui/kit.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["ui/kit.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_ui_font = R["ui/font.js"]
local function hoist()
	M.parse = function(self, c)
		local p = M.parsed:get(c)
		if p and p ~= 0 and p ~= "" then
			return p
		end
		if JS.truthy(JS.S.startsWith(c, "#")) then
			local h = (if (JS.len(c) or 0/0) < 6 then JS.concat(JS.S.slice(c, 1)):map(function(_, q) return JS.add(q, q) end):join("") else JS.S.slice(c, 1))
			p = {r = G.parseInt(nil, JS.S.slice(h, 0, 2), 16), g = G.parseInt(nil, JS.S.slice(h, 2, 4), 16), b = G.parseInt(nil, JS.S.slice(h, 4, 6), 16), a = (if (JS.len(h) or 0/0) > 6 then (G.parseInt(nil, JS.S.slice(h, 6, 8), 16) or 0/0) / 255 else 1)}
		else
			local n = JS.S.split(JS.S.slice(c, (JS.S.indexOf(c, "(") or 0/0) + 1, JS.S.indexOf(c, ")")), ","):map(function(_, q) return G.parseFloat(nil, q) end)
			p = {r = n[0], g = n[1], b = n[2], a = (if (JS.len(n) or 0/0) > 3 then n[3] else 1)}
		end
		p.l = ((p.r or 0/0) * 0.299 + (p.g or 0/0) * 0.587 + (p.b or 0/0) * 0.114) / 255
		p.s = (math.max((p.r or 0/0), (p.g or 0/0), (p.b or 0/0)) - math.min((p.r or 0/0), (p.g or 0/0), (p.b or 0/0))) / 255
		M.parsed:set(c, p)
		return p
	end

	-- words of this colour, on a card or on the game: never too dark to read
	M.inkOn = function(self, c, card)
		local key = JS.str((if card and card ~= 0 and card ~= "" then "c" else "g")) .. JS.str(c)
		local out = M.inks:get(key)
		if out and out ~= 0 and out ~= "" then
			return out
		end
		local p = M.parse(nil, c)
		local least = (if card and card ~= 0 and card ~= "" then 0.44 else 0.6)
		local to = (if card and card ~= 0 and card ~= "" then 0.6 else 0.68)
		out = c
		if (p.l or 0/0) < least then
			if (p.s or 0/0) < 0.32 then
				out = (if card and card ~= 0 and card ~= "" then M.K.muted else "#dfe7fa")
			else
				local k = math.min(1, (to - (p.l or 0/0)) / (1 - (p.l or 0/0)))
				out = M.rgba(nil, (p.r or 0/0) + (255 - (p.r or 0/0)) * k, (p.g or 0/0) + (255 - (p.g or 0/0)) * k, (p.b or 0/0) + (255 - (p.b or 0/0)) * k, p.a)
			end
		end
		M.inks:set(key, out)
		return out
	end

	-- a box of this colour, on a card or on the game
	M.fillOn = function(self, c, card)
		local key = JS.str((if card and card ~= 0 and card ~= "" then "c" else "g")) .. JS.str(c)
		local out = M.fills:get(key)
		if out and out ~= 0 and out ~= "" then
			return out
		end
		local p = M.parse(nil, c)
		out = c
		if (p.s or 0/0) < 0.25 and (p.l or 0/0) < 0.45 then
			if card and card ~= 0 and card ~= "" then
				out = (if (p.a or 0/0) < 0.95 then M.rgba(nil, 6, 9, 22, (p.a or 0/0) * 0.8) else M.SOFT)
			elseif (p.l or 0/0) < 0.3 then
				out = M.rgba(nil, 10, 14, 30, math.min(0.78, (p.a or 0/0) * 0.85))
			end
		end
		M.fills:set(key, out)
		return out
	end

	M.gearPicture = function(self)
		if M.gearIs and M.gearIs ~= 0 and M.gearIs ~= "" then
			return M.gearIs
		end
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, 11, 11)
			c = _t1[0]
			g = _t1[1]
		end
		g.fillStyle = "#eef2ff"
		M.GEAR:forEach(function(_, row, y)
				for x = 0, 10 do
					if JS.charAt(row, x) == "#" then
						g:fillRect(x, y, 1, 1)
					end
				end
			end)
		local _t2 = c
		M.gearIs = _t2
		return _t2
	end

	M.Kit = JS.class("Kit")
	M.Kit.ctor = function(self)
		self.hits = JS.arr({length = 0})
		self.on = JS.arr({length = 0})
		self.hover = nil
		self.click = nil
	end

	-- ---- input (before the frame's drawing): what the mouse is over, what was clicked ----
	M.Kit.prototype.pointer = function(self, input, dpr)
		self.click = nil
		if not JS.truthy(JS.get(input.mouse, "active", "get_active")) then
			return
		end
		local mx = (input.mouse.x or 0/0) * (dpr or 0/0)
		local my = (input.mouse.y or 0/0) * (dpr or 0/0)
		local h = self.hits:find(function(_, q) return mx >= (q.x0 or 0/0) and mx < (q.x1 or 0/0) and my >= (q.y0 or 0/0) and my < (q.y1 or 0/0) end)
		-- (slack, on a phone: a tap that just misses a button is for the nearest one - not for something the size of the
		-- screen behind it, like a list's "anywhere else closes it")
		local big = function(_, q) return ((q.x1 or 0/0) - (q.x0 or 0/0)) * ((q.y1 or 0/0) - (q.y0 or 0/0)) > (self.W or 0/0) * (self.H or 0/0) * 0.25 end
		if self.slack and self.slack ~= 0 and self.slack ~= "" and (not (h and h ~= 0 and h ~= "") or big(nil, h)) then
			local bd = self.slack
			for _, q in JS.nextItem, self.hits, -1 do
				if big(nil, q) then
					continue
				end
				local d = JS.hypot(math.max((q.x0 or 0/0) - mx, 0, mx - (q.x1 or 0/0)), math.max((q.y0 or 0/0) - my, 0, my - (q.y1 or 0/0)))
				if d < (bd or 0/0) then
					bd = d
					h = q
				end
			end
		end
		local id
		do
			local _t1 = h and h.id
			id = (if _t1 ~= nil then _t1 else nil)
		end
		self.hover = (if self.touch and self.touch ~= 0 and self.touch ~= "" and not (input.mouse.down and input.mouse.down ~= 0 and input.mouse.down ~= "") then nil else id)
		if JS.truthy(input:wasPressed("Mouse0")) then
			self.click = id
		end
	end

	-- ---- drawing ----
	-- (a phone: touch; room: how much of the screen's width is clear of its notch, with the middle still in the middle;
	-- menuU: how big what's opened over a fight is drawn - bigger than the fight's own, for a thumb)
	M.Kit.prototype.begin = function(self, ctx, u, W, H, touch, menuU)
		if touch == nil then
			touch = false
		end
		if menuU == nil then
			menuU = u
		end
		G.Object:assign(self, {
				ctx = ctx,
				u = u,
				W = W,
				H = H,
				touch = touch,
				menuU = menuU,
				room = (W or 0/0) - 2 * (G.hostSafe(nil, 0) or 0/0),
			})
		G.hostUnit(nil, u)
		self.hits = JS.arr({length = 0})
		self.on = JS.arr({length = 0})
	end

	-- f(u), drawn as big as the menus are
	M.Kit.prototype.big = function(self, f)
		local was = self.u
		self.u = self.menuU
		G.hostUnit(nil, self.u)
		f(nil, self.u)
		self.u = was
		G.hostUnit(nil, was)
	end

	M.Kit.prototype.hit = function(self, id, x, y, w, h)
		if id and id ~= 0 and id ~= "" then
			self.hits:push({id = id, x0 = x, y0 = y, x1 = JS.add(x, w), y1 = JS.add(y, h)})
		end
	end

	-- what's at (x, y): a card (true) or the game, or something plain over it (false)
	M.Kit.prototype.light = function(self, x, y)
		for i = self.on.length - 1, 0, -1 do
			local s = self.on[i]
			if (x or 0/0) >= (s.x0 or 0/0) and (x or 0/0) < (s.x1 or 0/0) and (y or 0/0) >= (s.y0 or 0/0) and (y or 0/0) < (s.y1 or 0/0) then
				return s.light
			end
		end
		return false
	end

	M.Kit.prototype.surface = function(self, x, y, w, h, light) self.on:push({x0 = x, y0 = y, x1 = JS.add(x, w), y1 = JS.add(y, h), light = light}) end

	-- a box in just this colour, its corners round (r), an edge round it (line, lw thick)
	M.Kit.prototype.box = function(self, x, y, w, h, fill, r, line, lw)
		if r == nil then
			r = 0
		end
		if line == nil then
			line = nil
		end
		if lw == nil then
			lw = 0
		end
		local ctx = self.ctx
		r = math.min((r or 0/0), (w or 0/0) / 2, (h or 0/0) / 2)
		if JS.truthy(G.hostBox(nil, ctx, x, y, w, h, fill, r, line, (if lw and lw ~= 0 and lw == lw then lw else self.u))) then
			return
		end
		local put = function(_, bx, by, bw, bh, br, c)
				ctx.fillStyle = c
				local n = math.floor((br or 0/0))
				ctx:fillRect(math.floor((bx or 0/0) + 0.5), math.floor(((by or 0/0) + n or 0/0) + 0.5), math.floor((bw or 0/0) + 0.5), math.floor((bh or 0/0) - 2 * n + 0.5))
				for j = 0, n - 1e-9 do
					local i = (br or 0/0) - math.sqrt(math.max(0, (br or 0/0) * (br or 0/0) - ((br or 0/0) - j - 0.5) * ((br or 0/0) - j - 0.5)))
					ctx:fillRect(math.floor(((bx or 0/0) + i or 0/0) + 0.5), math.floor(((by or 0/0) + j or 0/0) + 0.5), math.floor((bw or 0/0) - 2 * i + 0.5), 1)
					ctx:fillRect(math.floor(((bx or 0/0) + i or 0/0) + 0.5), math.floor((JS.add(by, bh) or 0/0) - j - 1 + 0.5), math.floor((bw or 0/0) - 2 * i + 0.5), 1)
				end
			end
		local l = (if lw and lw ~= 0 and lw == lw then lw else self.u)
		if line and line ~= 0 and line ~= "" then
			put(nil, (x or 0/0) - (l or 0/0), (y or 0/0) - (l or 0/0), (w or 0/0) + 2 * (l or 0/0), (h or 0/0) + 2 * (l or 0/0), (if r and r ~= 0 and r == r then (r or 0/0) + (l or 0/0) else 0), line)
		end
		if fill and fill ~= 0 and fill ~= "" then
			put(nil, x, y, w, h, r, fill)
		end
	end

	-- a box in a colour made to suit what it's on
	M.Kit.prototype.rect = function(self, x, y, w, h, color)
		if not ((w or 0/0) > 0 and (h or 0/0) > 0) then
			return
		end
		local u = self.u
		local light = self:light((x or 0/0) + (w or 0/0) / 2, (y or 0/0) + (h or 0/0) / 2)
		if color == M.K.ink and (w or 0/0) > 7 * (u or 0/0) and (h or 0/0) > 7 * (u or 0/0) then
			return
		end
		local c = M.fillOn(nil, color, light)
		local big = (w or 0/0) > 40 * (u or 0/0) and (h or 0/0) > 12 * (u or 0/0)
		self:box(x, y, w, h, c, (if (h or 0/0) >= 7 * (u or 0/0) and (w or 0/0) >= 7 * (u or 0/0) then 3 * (u or 0/0) else 0))
		if not (light and light ~= 0 and light ~= "") and big and (M.parse(nil, c).a or 0/0) > 0.4 and (M.parse(nil, c).l or 0/0) < 0.4 then
			self:surface(x, y, w, h, false)
		end
	end

	-- words: as tall as 7 (or 5, small) of u a letter; align left / center / right of x; max: made smaller to go in that
	M.Kit.prototype.text = function(self, s, x, y, _p4)
		if _p4 == nil then
			_p4 = {}
		end
		local size = _p4.size
		if size == nil then
			size = 1
		end
		local color = _p4.color
		if color == nil then
			color = M.K.text
		end
		local align = _p4.align
		if align == nil then
			align = "left"
		end
		local small = _p4.small
		if small == nil then
			small = false
		end
		local weight = _p4.weight
		if weight == nil then
			weight = 0
		end
		local max = _p4.max
		if max == nil then
			max = 0
		end
		local raw = _p4.raw
		if raw == nil then
			raw = false
		end
		local edge = _p4.edge
		if edge == nil then
			edge = nil
		end
		s = G.String(nil, s)
		if self.touch and self.touch ~= 0 and self.touch ~= "" and JS.truthy(JS.S.includes(s, "CLICK")) then
			s = JS.S.replace(s, "CLICK", "TAP")
		end
		local u = self.u
		local cap = (if small then 4.8 else 7 * (size or 0/0)) * (u or 0/0)
		local w = self:wide(s, cap, (if weight and weight ~= 0 and weight == weight then weight else (if small then 1 else (if (size or 0/0) > 1.4 then 3 else 2))))
		local wt = (if weight and weight ~= 0 and weight == weight then weight else (if small then 1 else (if (size or 0/0) > 1.4 then 3 else 2)))
		local full = cap
		-- (too wide: smaller, down to what can still be read - and after that, only as much of it as goes in)
		while max and max ~= 0 and max == max and (w or 0/0) > (max or 0/0) and cap > 4.2 * (u or 0/0) do
			cap = cap * 0.9
			w = self:wide(s, cap, wt)
		end
		while max and max ~= 0 and max == max and (w or 0/0) > (max or 0/0) and (JS.len(s) or 0/0) > 1 do
			s = JS.S.slice(s, 0, -1)
			w = self:wide(s, cap, wt)
		end
		y = (y or 0/0) + (full - cap) / 2
		local tx = (if align == "center" then (x or 0/0) - (w or 0/0) / 2 else (if align == "right" then (x or 0/0) - (w or 0/0) else x))
		local light = self:light((tx or 0/0) + (w or 0/0) / 2, (y or 0/0) + cap / 2)
		local col = (if raw then color else M.inkOn(nil, color, light))
		if JS.truthy(G.hostText(nil, self.ctx, s, tx, y, cap, col, "left", wt, (if edge ~= nil then edge else not (light and light ~= 0 and light ~= "") and not raw))) then
			return w
		end
		-- (drawn: the original's letters)
		if small then
			M_ui_font.drawText(nil, self.ctx, s, math.floor((tx or 0/0) + 0.5), math.floor((y or 0/0) + 0.5), math.max(1, math.floor(cap / 5 + 0.5)), col, nil)
		else
			M_ui_font.drawBig(nil, self.ctx, s, math.floor((tx or 0/0) + 0.5), math.floor((y or 0/0) + 0.5), math.max(1, math.floor(cap / 7 + 0.5)), col, nil)
		end
		return w
	end

	M.Kit.prototype.wide = function(self, s, cap, weight)
		local _t1 = G.hostTextWidth(nil, s, cap, weight)
		return (if _t1 ~= nil then _t1 else (if (cap or 0/0) < 6 * (self.u or 0/0) then (M_ui_font.textWidth(nil, s, 1) or 0/0) * (cap or 0/0) / 5 else (M_ui_font.bigWidth(nil, s, 1) or 0/0) * (cap or 0/0) / 7))
	end

	M.Kit.prototype.width = function(self, s, _p2)
		if _p2 == nil then
			_p2 = {}
		end
		local size = _p2.size
		if size == nil then
			size = 1
		end
		local small = _p2.small
		if small == nil then
			small = false
		end
		local weight = _p2.weight
		if weight == nil then
			weight = 0
		end
		return self:wide(G.String(nil, s), (if small then 4.8 else 7 * (size or 0/0)) * (self.u or 0/0), (if weight and weight ~= 0 and weight == weight then weight else (if small then 1 else (if (size or 0/0) > 1.4 then 3 else 2))))
	end

	-- the game behind: dimmed, evenly
	M.Kit.prototype.shade = function(self, alpha)
		if alpha == nil then
			alpha = 0.72
		end
		self:box(0, 0, self.W, self.H, M.rgba(nil, 4, 6, 16, math.min(0.66, (alpha or 0/0) * 0.9)))
		self:surface(0, 0, self.W, self.H, false)
	end

	M.Kit.prototype.hazard = function(self)
	end

	-- a card: its title along the top (a note at its right). Returns where its contents start.
	M.Kit.prototype.panel = function(self, x, y, w, h, _p5)
		if _p5 == nil then
			_p5 = {}
		end
		local title = _p5.title
		if title == nil then
			title = ""
		end
		local note = _p5.note
		if note == nil then
			note = ""
		end
		local accent = _p5.accent
		if accent == nil then
			accent = M.K.blue
		end
		local noteColor = _p5.noteColor
		if noteColor == nil then
			noteColor = M.K.muted
		end
		local keep = _p5.keep
		if keep == nil then
			keep = 0
		end
		local u = self.u
		self:box(x, (y or 0/0) + 2 * (u or 0/0), w, h, "rgba(0, 0, 0, 0.35)", 8 * (u or 0/0))
		self:box(x, y, w, h, M.K.panel, 8 * (u or 0/0), M.K.edge, u)
		self:surface(x, y, w, h, true)
		if not (title and title ~= "") then
			return (y or 0/0) + 6 * (u or 0/0)
		end
		local a = (if accent == M.K.gold then M.K.blue else accent)
		-- (up at the top of a phone's screen: clear of Roblox's own buttons, which are over its corner; keep: room for what
		-- goes at the right of it)
		local tx = (if self.touch and self.touch ~= 0 and self.touch ~= "" and (y or 0/0) < 24 * (u or 0/0) then math.max(((x or 0/0) + 8 * (u or 0/0) or 0/0), math.min(((G.hostInset(nil) or 0/0) + 5 * (u or 0/0) or 0/0), ((x or 0/0) + (w or 0/0) * 0.5 or 0/0))) else (x or 0/0) + 8 * (u or 0/0))
		self:box(tx, (y or 0/0) + 6 * (u or 0/0), 3 * (u or 0/0), 8 * (u or 0/0), a, 1.5 * (u or 0/0))
		local tw = self:text(title, (tx or 0/0) + 7 * (u or 0/0), (y or 0/0) + 6.5 * (u or 0/0), {color = M.K.text, weight = 3, max = (if keep and keep ~= 0 and keep == keep then (JS.add(x, w) or 0/0) - (tx or 0/0) - 12 * (u or 0/0) - (keep or 0/0) else 0)})
		if note and note ~= "" then
			self:text(note, (JS.add(x, w) or 0/0) - 8 * (u or 0/0), (y or 0/0) + 7.6 * (u or 0/0), {small = true, color = noteColor, align = "right", max = (JS.add(x, w) or 0/0) - (tx or 0/0) - (tw or 0/0) - 22 * (u or 0/0) - (keep or 0/0)})
		end
		return (y or 0/0) + 20 * (u or 0/0)
	end

	-- a button: primary (blue), normal, danger; hover lights it; disabled greys it and it can't be clicked
	M.Kit.prototype.button = function(self, id, x, y, w, h, label, _p7)
		if _p7 == nil then
			_p7 = {}
		end
		local kind = _p7.kind
		if kind == nil then
			kind = "normal"
		end
		local disabled = _p7.disabled
		if disabled == nil then
			disabled = false
		end
		local selected = _p7.selected
		if selected == nil then
			selected = false
		end
		local size = _p7.size
		if size == nil then
			size = 1
		end
		local sub = _p7.sub
		if sub == nil then
			sub = ""
		end
		local small = _p7.small
		if small == nil then
			small = false
		end
		local img = _p7.img
		if img == nil then
			img = nil
		end
		local u = self.u
		local hot = not disabled and self.hover == id
		local r = math.min(5 * (u or 0/0), (h or 0/0) * 0.36)
		local prim = kind == "primary" and not disabled
		local fill = (if disabled then "#1d2542" else (if prim then (if hot then "#5a90ff" else M.K.blue) else (if kind == "danger" then (if hot then "#6b2b43" else "#472038") else (if hot or selected then M.SOFT_HOT else (if JS.truthy(self:light((x or 0/0) + (w or 0/0) / 2, (y or 0/0) + (h or 0/0) / 2)) then M.SOFT else M.K.tile)))))
		if (h or 0/0) > 11 * (u or 0/0) then
			self:box(x, JS.add(y, u), w, h, (if prim then "#2450b8" else "rgba(5, 8, 20, 0.7)"), r)
		end
		self:box(x, y, w, h, fill, r, (if selected and not prim then M.K.blue else nil), u)
		self:surface(x, y, w, h, not prim)
		local col = (if disabled then M.K.faint else (if prim then "#ffffff" else (if kind == "danger" then "#ff93a4" else (if hot or selected then "#ffffff" else M.K.text))))
		local iw = (if img and img ~= 0 and img ~= "" then (h or 0/0) - 4 * (u or 0/0) else 0)
		local th = (if small then 4.8 else 7 * (size or 0/0)) * (u or 0/0)
		local ty = (if sub and sub ~= "" then (y or 0/0) + ((h or 0/0) - th - 8 * (u or 0/0)) / 2 else (y or 0/0) + ((h or 0/0) - th) / 2)
		if img and img ~= 0 and img ~= "" then
			self:icon(img, (x or 0/0) + 3 * (u or 0/0), (y or 0/0) + 2 * (u or 0/0), (h or 0/0) - 4 * (u or 0/0))
		end
		self:text(label, ((x or 0/0) + (w or 0/0) / 2 or 0/0) + iw / 2, ty, {
				size = size,
				color = col,
				align = "center",
				small = small,
				max = (w or 0/0) - 6 * (u or 0/0) - iw,
				raw = true,
				edge = false,
			})
		if sub and sub ~= "" then
			self:text(sub, (x or 0/0) + (w or 0/0) / 2, ((ty or 0/0) + th or 0/0) + 3 * (u or 0/0), {small = true, color = (if prim then "#dfe9ff" else (if disabled then M.K.faint else M.K.muted)), align = "center", max = (w or 0/0) - 8 * (u or 0/0), raw = true, edge = false})
		end
		if not disabled then
			self:hit(id, x, y, w, h)
		end
	end

	-- the settings: a gear (Roblox keeps ESC for itself)
	M.Kit.prototype.gear = function(self, id, x, y, s)
		local u = self.u
		local hot = self.hover == id
		local r = 5 * (u or 0/0)
		self:box(x, JS.add(y, u), s, s, "rgba(5, 8, 20, 0.7)", r)
		self:box(x, y, s, s, (if hot then M.K.blue else M.K.tile), r, M.K.edge, u)
		self:surface(x, y, s, s, true)
		local g = M.gearPicture(nil)
		local d = (s or 0/0) * 0.62
		self.ctx:drawImage(g, (x or 0/0) + ((s or 0/0) - d) / 2, (y or 0/0) + ((s or 0/0) - d) / 2, d, d)
		self:hit(id, x, y, s, s)
	end

	-- an arrow in a little button
	M.Kit.prototype.arrow = function(self, x, y, s, dir, hot)
		self:box(x, y, s, s, (if hot and hot ~= 0 and hot ~= "" then M.K.blue else M.SOFT_HOT), (s or 0/0) * 0.3)
		self:text((if (dir or 0/0) < 0 then "<" else ">"), (x or 0/0) + (s or 0/0) / 2, ((y or 0/0) + (s or 0/0) / 2 or 0/0) - (s or 0/0) * 0.3, {size = (s or 0/0) * 0.6 / (7 * (self.u or 0/0)), color = (if hot and hot ~= 0 and hot ~= "" then "#ffffff" else "#8fb0ff"), align = "center", raw = true, edge = false, weight = 3})
	end

	-- a setting: its name at the left, its value at the right between arrows (clickable when it can be changed)
	M.Kit.prototype.stepper = function(self, id, x, y, w, h, label, value, _p8)
		if _p8 == nil then
			_p8 = {}
		end
		local enabled = _p8.enabled
		if enabled == nil then
			enabled = true
		end
		local selected = _p8.selected
		if selected == nil then
			selected = false
		end
		local u = self.u
		local lo = self.hover == JS.str(id) .. ":-1"
		local hi = self.hover == JS.str(id) .. ":1"
		local hot = enabled and ((selected or lo) or hi)
		self:box(x, y, w, h, (if hot then M.SOFT_HOT else M.K.tile), math.min(4 * (u or 0/0), (h or 0/0) * 0.35))
		local ty = (y or 0/0) + ((h or 0/0) - 7 * (u or 0/0)) / 2
		local s = math.min((h or 0/0) - 2 * (u or 0/0), (if self.touch and self.touch ~= 0 and self.touch ~= "" then 14 else 9) * (u or 0/0))
		local lw = self:text(label, (x or 0/0) + 5 * (u or 0/0), JS.add(ty, u), {small = true, color = M.K.muted, weight = 2})
		local right = (JS.add(x, w) or 0/0) - 3 * (u or 0/0) - (if enabled then s + 3 * (u or 0/0) else 0)
		local vw = self:text(value, right, (ty or 0/0) + 0.6 * (u or 0/0), {size = 0.85, color = M.K.text, align = "right", max = (w or 0/0) - (lw or 0/0) - 18 * (u or 0/0) - (if enabled then 2 * s else 0)})
		if not enabled then
			return
		end
		self:arrow(right + 3 * (u or 0/0), (y or 0/0) + ((h or 0/0) - s) / 2, s, 1, hi)
		self:arrow(right - (vw or 0/0) - s - 3 * (u or 0/0), (y or 0/0) + ((h or 0/0) - s) / 2, s, -1, lo)
		self:hit(JS.str(id) .. ":-1", x, y, (w or 0/0) / 2, h)
		self:hit(JS.str(id) .. ":1", (x or 0/0) + (w or 0/0) / 2, y, (w or 0/0) / 2, h)
	end

	-- a setting picked from a list: its name at the left, the value at the right; a click on it opens the list (see choices)
	M.Kit.prototype.select = function(self, id, x, y, w, h, label, value, _p8)
		if _p8 == nil then
			_p8 = {}
		end
		local enabled = _p8.enabled
		if enabled == nil then
			enabled = true
		end
		local img = _p8.img
		if img == nil then
			img = nil
		end
		local u = self.u
		local hot = enabled and self.hover == id
		self:box(x, y, w, h, (if hot then M.SOFT_HOT else M.K.tile), math.min(4 * (u or 0/0), (h or 0/0) * 0.35))
		self:surface(x, y, w, h, true)
		local ty = (y or 0/0) + ((h or 0/0) - 7 * (u or 0/0)) / 2
		local lw = self:text(label, (x or 0/0) + 5 * (u or 0/0), JS.add(ty, u), {small = true, color = M.K.muted, weight = 2})
		local right = (JS.add(x, w) or 0/0) - 5 * (u or 0/0)
		if enabled then
			for i = 0, 2 do
				self:box(right - 5 * (u or 0/0) + i * (u or 0/0), ((ty or 0/0) + 2.5 * (u or 0/0) or 0/0) + i * (u or 0/0), (5 - i * 2) * (u or 0/0), u, "#8fb0ff")
			end
			right = right - 9 * (u or 0/0)
		end
		local vw = self:text(value, right, (ty or 0/0) + 0.6 * (u or 0/0), {size = 0.85, color = (if enabled then M.K.text else M.K.muted), align = "right", max = (w or 0/0) - (lw or 0/0) - (if img and img ~= 0 and img ~= "" then 34 else 22) * (u or 0/0)})
		if img and img ~= 0 and img ~= "" then
			self:pic(img, right - (vw or 0/0) - 3 * (u or 0/0) - ((h or 0/0) - 2 * (u or 0/0)), JS.add(y, u), (h or 0/0) - 2 * (u or 0/0))
		end
		if enabled then
			self:hit(id, x, y, w, h)
		end
	end

	-- a box to type in
	M.Kit.prototype.field = function(self, id, x, y, w, h, value, editing)
		local u = self.u
		local hot = (if editing and editing ~= 0 and editing ~= "" and editing == editing then editing else self.hover == id)
		self:box(x, y, w, h, (if editing and editing ~= 0 and editing ~= "" then M.K.night else (if hot and hot ~= 0 and hot ~= "" then M.SOFT_HOT else M.SOFT)), math.min(5 * (u or 0/0), (h or 0/0) * 0.36), (if editing and editing ~= 0 and editing ~= "" then M.K.blue else M.K.edge), u)
		self:surface(x, y, w, h, true)
		local caret = (if editing and editing ~= 0 and editing ~= "" and JS.truthy(math.fmod(math.floor((G.performance:now() or 0/0) / 400), 2)) then "|" else "")
		self:text(JS.str(value) .. JS.str(caret), (x or 0/0) + 6 * (u or 0/0), (y or 0/0) + ((h or 0/0) - 7 * (u or 0/0)) / 2, {color = M.K.text, max = (w or 0/0) - 12 * (u or 0/0)})
		self:hit(id, x, y, w, h)
	end

	-- a picture (a canvas) scaled up by whole pixels to fit a box `size` across, centred in it
	M.Kit.prototype.icon = function(self, img, x, y, size) self:fit(img, x, y, size, size) end

	-- (in w by h: whole pixels if it'll go up, shrunk if not)
	M.Kit.prototype.fit = function(self, img, x, y, w, h, alpha)
		if alpha == nil then
			alpha = 1
		end
		local res = (if img.res ~= nil then img.res else 1)
		local iw = (img.width or 0/0) / (res or 0/0)
		local ih = (img.height or 0/0) / (res or 0/0)
		local f = math.min((w or 0/0) / iw, (h or 0/0) / ih)
		local sc = (if f >= 1 then math.floor(f) else f)
		self.ctx.globalAlpha = alpha
		self.ctx:drawImage(img, math.floor(((x or 0/0) + ((w or 0/0) - iw * sc) / 2 or 0/0) + 0.5), math.floor(((y or 0/0) + ((h or 0/0) - ih * sc) / 2 or 0/0) + 0.5), math.floor(iw * sc + 0.5), math.floor(ih * sc + 0.5))
		self.ctx.globalAlpha = 1
	end

	-- a picture on a dark tile of its own (the pictures were made to be seen on dark), edged in its colour
	M.Kit.prototype.pic = function(self, img, x, y, size, color, dim)
		if color == nil then
			color = nil
		end
		if dim == nil then
			dim = false
		end
		local u = self.u
		self:box(x, y, size, size, M.NIGHT, math.min(5 * (u or 0/0), (size or 0/0) * 0.24), color, u)
		if img and img ~= 0 and img ~= "" then
			self:fit(img, (x or 0/0) + 0.08 * (size or 0/0), (y or 0/0) + 0.08 * (size or 0/0), (size or 0/0) * 0.84, (size or 0/0) * 0.84, (if dim then 0.35 else 1))
		else
			self:text("?", (x or 0/0) + (size or 0/0) / 2, (y or 0/0) + (size or 0/0) * 0.28, {size = (size or 0/0) * 0.44 / (7 * (u or 0/0)), color = (if color ~= nil then color else "#c3cfec"), align = "center", raw = true, edge = false})
		end
	end

	-- words split into lines no wider than w (the small letters)
	M.Kit.prototype.wrap = function(self, s, w)
		local out = JS.arr({length = 0})
		local line = ""
		for _, word in JS.nextItem, JS.S.split(G.String(nil, s), " "), -1 do
			local t = (if line and line ~= "" then JS.str(line) .. " " .. JS.str(word) else word)
			if line and line ~= "" and (self:width(t, {small = true}) or 0/0) > (w or 0/0) then
				out:push(line)
				line = word
			else
				line = t
			end
		end
		if line and line ~= "" then
			out:push(line)
		end
		return out
	end

	-- (a list's rows too many for the screen: as many as fit, from `top` - a bar down the right showing where in it you
	-- are; a click on the bar above the handle or below it scrolls a row. Ids `${id}:up`, `${id}:down`.)
	M.Kit.prototype.scrollbar = function(self, id, x, y, h, top, rows, all)
		local u = self.u
		if (all or 0/0) <= (rows or 0/0) then
			return
		end
		self:box(x, y, 3 * (u or 0/0), h, M.SOFT, 1.5 * (u or 0/0))
		local th = math.max(8 * (u or 0/0), (h or 0/0) * (rows or 0/0) / (all or 0/0))
		local ty = (y or 0/0) + ((h or 0/0) - th) * (top or 0/0) / math.max(1, (all or 0/0) - (rows or 0/0))
		self:box(x, ty, 3 * (u or 0/0), th, "#4f66ad", 1.5 * (u or 0/0))
		self:hit(JS.str(id) .. ":up", (x or 0/0) - 3 * (u or 0/0), y, 9 * (u or 0/0), (ty or 0/0) - (y or 0/0))
		self:hit(JS.str(id) .. ":down", (x or 0/0) - 3 * (u or 0/0), (ty or 0/0) + th, 9 * (u or 0/0), (JS.add(y, h) or 0/0) - (ty or 0/0) - th)
	end

	-- how many rows of a list fit, and from which to show them: `top` asked for (or, not asked, the picked one in the
	-- middle), kept in range
	M.Kit.rowsIn = function(self, all, fit, top, sel, cols)
		local rows = math.max(1, math.min((all or 0/0), (fit or 0/0)))
		local want = (if top ~= nil then top else math.floor(math.max(0, (sel or 0/0)) / (cols or 0/0)) - math.floor(rows / 2))
		return {rows = rows, top = math.max(0, math.min((all or 0/0) - rows, (want or 0/0)))}
	end

	-- (a phone: what shuts a list, at its corner)
	M.Kit.prototype.shut = function(self, id, px, py, pw)
		if self.touch and self.touch ~= 0 and self.touch ~= "" then
			self:button(id, (JS.add(px, pw) or 0/0) - 30 * (self.u or 0/0), JS.add(py, self.u), 28 * (self.u or 0/0), 19 * (self.u or 0/0), "X", {kind = "danger"})
		end
	end

	-- a card to pick: lit when it's the one picked, or under the mouse
	M.Kit.prototype.card = function(self, x, y, w, h, on, hot, bad)
		if bad == nil then
			bad = false
		end
		local u = self.u
		self:box(x, y, w, h, (if bad then "#40203a" else (if on and on ~= 0 and on ~= "" then M.K.on else (if hot and hot ~= 0 and hot ~= "" then M.SOFT_HOT else M.K.tile))), 5 * (u or 0/0), (if on and on ~= 0 and on ~= "" then M.K.blue else (if bad then "#a8405c" else nil)), u)
		self:surface(x, y, w, h, true)
	end

	-- A list to pick from, over everything else (a dropdown made big): a card for each choice
	-- - its picture, its name, a line or two about it, a note at its corner - the one picked now lit.
	-- Only these can be clicked while it's up: `${id}:<n>`, or `${id}:close` outside it. More than the screen
	-- holds: as many rows as fit, from `top` (scrolled: the wheel, a drag, the bar). Gives back { cols, rows, top, all }.
	M.Kit.prototype.choices = function(self, id, title, items, current, sel, top)
		if sel == nil then
			sel = -1
		end
		if top == nil then
			top = nil
		end
		local u, W, H
		do
			u = self.u
			W = self.W
			H = self.H
		end
		self:shade(0.6)
		self.hits = JS.arr({length = 0})
		local room = self.room
		local cols = (if (room or 0/0) >= (if self.touch and self.touch ~= 0 and self.touch ~= "" then 380 else 440) * (u or 0/0) then 3 else 2)
		local gap = 5 * (u or 0/0)
		local ch = 34 * (u or 0/0)
		local cw = math.min(150 * (u or 0/0), math.floor(((room or 0/0) - 28 * (u or 0/0) - gap * (cols - 1)) / cols))
		local all = math.ceil((JS.len(items) or 0/0) / cols)
		local view = M.Kit:rowsIn(all, math.floor(((H or 0/0) - 12 * (u or 0/0) - 30 * (u or 0/0) + gap) / (ch + gap)), top, sel, cols)
		local rows = view.rows
		local pw = cols * cw + (cols - 1) * gap + 16 * (u or 0/0)
		local ph = 26 * (u or 0/0) + (rows or 0/0) * (ch + gap) + 2 * (u or 0/0)
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.max(6 * (u or 0/0), math.floor((H or 0/0) / 2 - ph / 2 + 0.5))
		local y0 = self:panel(px, py, pw, ph, {title = title})
		self:shut(JS.str(id) .. ":close", px, py, pw)
		local cards = JS.arr({length = 0})
		items:forEach(function(_, it, i)
				local r = math.floor((i or 0/0) / cols) - (view.top or 0/0)
				if r < 0 or r >= (rows or 0/0) then
					return
				end
				local x = px + 8 * (u or 0/0) + math.fmod((i or 0/0), cols) * (cw + gap)
				local y = (y0 or 0/0) + r * (ch + gap)
				local hid = JS.str(id) .. ":" .. JS.str(i)
				local on = it.key == current
				local hot = self.hover == hid or sel == i
				self:card(x, y, cw, ch, on, hot)
				self:pic(it.img, x + 4 * (u or 0/0), (y or 0/0) + 5 * (u or 0/0), 24 * (u or 0/0), (if it.color ~= nil then it.color else nil), not not (it.lock and it.lock ~= 0 and it.lock ~= ""))
				local nw = (if it.note and it.note ~= 0 and it.note ~= "" then self:text(it.note, x + cw - 5 * (u or 0/0), (y or 0/0) + 5 * (u or 0/0), {small = true, color = M.K.faint, align = "right"}) else 0)
				self:text(it.label, x + 32 * (u or 0/0), (y or 0/0) + 4 * (u or 0/0), {color = (if on then "#a9c3ff" else M.K.text), max = cw - 40 * (u or 0/0) - (nw or 0/0), size = 0.9})
				self:wrap((if it.lock and it.lock ~= 0 and it.lock ~= "" then "IN THE SKILL SHOP" else (if it.desc ~= nil then it.desc else "")), cw - 37 * (u or 0/0)):slice(0, 3):forEach(function(_, l, j)
						return self:text(l, x + 32 * (u or 0/0), ((y or 0/0) + 13 * (u or 0/0) or 0/0) + (j or 0/0) * 6.6 * (u or 0/0), {small = true, color = (if it.lock and it.lock ~= 0 and it.lock ~= "" then M.K.gold else M.K.muted)})
					end)
				cards:push(JS.arr({[0] = hid, x, y, cw, ch, length = 5}))
			end)
		self:scrollbar(id, px + pw - 5 * (u or 0/0), y0, (rows or 0/0) * (ch + gap) - gap, view.top, rows, all)
		for _, c in JS.nextItem, cards, -1 do
			self:hit(JS.unpack(c))
		end
		self:hit(JS.str(id) .. ":none", px, py, pw, ph)
		self:hit(JS.str(id) .. ":close", 0, 0, W, H)
		return {cols = cols, rows = rows, top = view.top, all = all}
	end

	-- A list to ban things in: a small card for each (its picture, its name), the banned ones in red. A click bans one or
	-- lets it back - the list stays open - with ALLOW ALL, BAN ALL and DONE under it. items: { label, img, color, off }.
	M.Kit.prototype.toggles = function(self, id, title, items, sel, top)
		if sel == nil then
			sel = -1
		end
		if top == nil then
			top = nil
		end
		local u, W, H
		do
			u = self.u
			W = self.W
			H = self.H
		end
		self:shade(0.6)
		self.hits = JS.arr({length = 0})
		local room = self.room
		local foot = (if self.touch and self.touch ~= 0 and self.touch ~= "" then 20 * (u or 0/0) else 14 * (u or 0/0))
		local gap = 3 * (u or 0/0)
		local ch = 20 * (u or 0/0)
		local cols = math.max(2, math.min(6, math.floor(((room or 0/0) - 28 * (u or 0/0) + gap) / (90 * (u or 0/0) + gap))))
		local cw = math.min(104 * (u or 0/0), math.floor(((room or 0/0) - 28 * (u or 0/0) - gap * (cols - 1)) / cols))
		local all = math.ceil((JS.len(items) or 0/0) / cols)
		local view = M.Kit:rowsIn(all, math.floor(((H or 0/0) - 12 * (u or 0/0) - 38 * (u or 0/0) - foot + gap) / (ch + gap)), top, sel, cols)
		local rows = view.rows
		local pw = cols * cw + (cols - 1) * gap + 16 * (u or 0/0)
		local ph = 26 * (u or 0/0) + (rows or 0/0) * (ch + gap) + 12 * (u or 0/0) + foot
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.max(6 * (u or 0/0), math.floor((H or 0/0) / 2 - ph / 2 + 0.5))
		local n = JS.len(items:filter(function(_, it) return it.off end))
		local y0 = self:panel(px, py, pw, ph, {title = title, note = (if n and n ~= 0 and n ~= "" then JS.str(n) .. " BANNED" else "CLICK ONE TO BAN IT"), noteColor = (if n and n ~= 0 and n ~= "" then M.K.red else M.K.muted)})
		local cards = JS.arr({length = 0})
		items:forEach(function(_, it, i)
				local r = math.floor((i or 0/0) / cols) - (view.top or 0/0)
				if r < 0 or r >= (rows or 0/0) then
					return
				end
				local x = px + 8 * (u or 0/0) + math.fmod((i or 0/0), cols) * (cw + gap)
				local y = (y0 or 0/0) + r * (ch + gap)
				local hid = JS.str(id) .. ":" .. JS.str(i)
				local off = not not (it.off and it.off ~= 0 and it.off ~= "")
				local hot = self.hover == hid or sel == i
				self:card(x, y, cw, ch, false, hot, off)
				local bw = 38 * (u or 0/0)
				local bh = ch - 4 * (u or 0/0)
				self:box(x + 2 * (u or 0/0), (y or 0/0) + 2 * (u or 0/0), bw, bh, M.NIGHT, 4 * (u or 0/0))
				if it.img and it.img ~= 0 and it.img ~= "" then
					self:fit(it.img, x + 4 * (u or 0/0), (y or 0/0) + 3 * (u or 0/0), bw - 4 * (u or 0/0), bh - 2 * (u or 0/0), (if off then 0.3 else 1))
				end
				self:text(it.label, x + 43 * (u or 0/0), (y or 0/0) + 5 * (u or 0/0), {small = true, weight = 2, color = (if off then M.K.red else M.K.text), max = cw - 46 * (u or 0/0)})
				self:text((if off then "BANNED" else "ALLOWED"), x + 43 * (u or 0/0), (y or 0/0) + 11.5 * (u or 0/0), {small = true, color = (if off then M.K.red else M.K.faint)})
				cards:push(JS.arr({[0] = hid, x, y, cw, ch, length = 5}))
			end)
		local by = ((y0 or 0/0) + (rows or 0/0) * (ch + gap) or 0/0) + 4 * (u or 0/0)
		local bw = 70 * (u or 0/0)
		self:button(JS.str(id) .. ":clear", px + 8 * (u or 0/0), by, bw, foot, "ALLOW ALL", {disabled = not (n and n ~= 0 and n ~= "")})
		self:button(JS.str(id) .. ":all", px + 14 * (u or 0/0) + bw, by, bw, foot, "BAN ALL", {kind = "danger", disabled = n == JS.len(items)})
		self:button(JS.str(id) .. ":done", px + pw - 8 * (u or 0/0) - bw, by, bw, foot, "DONE", {kind = "primary"})
		self:scrollbar(id, px + pw - 5 * (u or 0/0), y0, (rows or 0/0) * (ch + gap) - gap, view.top, rows, all)
		for _, c in JS.nextItem, cards, -1 do
			self:hit(JS.unpack(c))
		end
		self:hit(JS.str(id) .. ":none", px, py, pw, ph)
		self:hit(JS.str(id) .. ":done", 0, 0, W, H)
		return {cols = cols, rows = rows, top = view.top, all = all}
	end

	-- The same, for the maps: a card for each with a picture of it (it.thumb, a canvas, when it's ready), its name and a
	-- line about it, as many across as fit the screen. Gives back how many across, for the arrow keys.
	-- (a phone: three across, scrolled, and it gives back { cols, rows, top, all }.)
	M.Kit.prototype.mapChoices = function(self, id, title, items, current, sel, top)
		if sel == nil then
			sel = -1
		end
		if top == nil then
			top = nil
		end
		local u, W, H, ctx
		do
			u = self.u
			W = self.W
			H = self.H
			ctx = self.ctx
		end
		self:shade(0.6)
		self.hits = JS.arr({length = 0})
		-- (as many across as make the pictures biggest, on this shape of screen)
		local gap = 5 * (u or 0/0)
		local TEXT = 24 * (u or 0/0)
		local best = nil
		for n = 2, 6 do
			local r = math.ceil((JS.len(items) or 0/0) / n)
			local w = math.min(180 * (u or 0/0), math.floor(((W or 0/0) - 28 * (u or 0/0) - gap * (n - 1)) / n))
			local h = math.min(math.floor(w / 2.3 + 0.5) + TEXT, math.floor(((H or 0/0) - 42 * (u or 0/0)) / r) - gap)
			local size = math.min(w - 4 * (u or 0/0), (h - TEXT) * 2.6)
			if not best or size > (best.size or 0/0) then
				best = {cols = n, rows = r, cw = w, ch = h, size = size}
			end
		end
		local view = nil
		if self.touch and self.touch ~= 0 and self.touch ~= "" then
			local w = math.min(150 * (u or 0/0), math.floor(((self.room or 0/0) - 28 * (u or 0/0) - gap * 2) / 3))
			local h = math.floor(w / 2.3 + 0.5) + TEXT
			local all = math.ceil((JS.len(items) or 0/0) / 3)
			view = M.Kit:rowsIn(all, math.floor(((H or 0/0) - 34 * (u or 0/0) + gap) / (h + gap)), top, sel, 3)
			best = {cols = 3, rows = view.rows, cw = w, ch = h}
		end
		local cols, rows, cw, ch
		do
			cols = best.cols
			rows = best.rows
			cw = best.cw
			ch = best.ch
		end
		local pw = (cols or 0/0) * (cw or 0/0) + ((cols or 0/0) - 1) * gap + 16 * (u or 0/0)
		local ph = 26 * (u or 0/0) + (rows or 0/0) * ((ch or 0/0) + gap or 0/0) + 2 * (u or 0/0)
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.max(6 * (u or 0/0), math.floor((H or 0/0) / 2 - ph / 2 + 0.5))
		local y0 = self:panel(px, py, pw, ph, {title = title})
		self:shut(JS.str(id) .. ":close", px, py, pw)
		local cards = JS.arr({length = 0})
		items:forEach(function(_, it, i)
				local r = math.floor((i or 0/0) / (cols or 0/0)) - ((if view then view.top else 0) or 0/0)
				if r < 0 or r >= (rows or 0/0) then
					return
				end
				local x = px + 8 * (u or 0/0) + math.fmod((i or 0/0), (cols or 0/0)) * ((cw or 0/0) + gap or 0/0)
				local y = (y0 or 0/0) + r * ((ch or 0/0) + gap or 0/0)
				local hid = JS.str(id) .. ":" .. JS.str(i)
				local on = it.key == current
				local hot = self.hover == hid or sel == i
				local tw = (cw or 0/0) - 6 * (u or 0/0)
				local th = (ch or 0/0) - TEXT
				self:card(x, y, cw, ch, on, hot)
				-- the picture: the whole map, as big as it goes in its box
				self:box(x + 3 * (u or 0/0), (y or 0/0) + 3 * (u or 0/0), tw, th, M.NIGHT, 3 * (u or 0/0))
				if it.thumb and it.thumb ~= 0 and it.thumb ~= "" then
					local sc = math.min(tw / (it.thumb.width or 0/0), th / (it.thumb.height or 0/0))
					local dw = math.floor((it.thumb.width or 0/0) * sc + 0.5)
					local dh = math.floor((it.thumb.height or 0/0) * sc + 0.5)
					local smooth = ctx.imageSmoothingEnabled
					ctx.imageSmoothingEnabled = true
					ctx:drawImage(it.thumb, math.floor(x + 3 * (u or 0/0) + (tw - dw) / 2 + 0.5), math.floor((((y or 0/0) + 3 * (u or 0/0) or 0/0) + (th - dh) / 2 or 0/0) + 0.5), dw, dh)
					ctx.imageSmoothingEnabled = smooth
				elseif it.key == "random" then
					self:text("?", x + (cw or 0/0) / 2, ((y or 0/0) + 3 * (u or 0/0) or 0/0) + (th - 14 * (u or 0/0)) / 2, {size = 2, color = "#ffffff", align = "center", raw = true, edge = false})
				end
				self:text(it.label, x + 4 * (u or 0/0), ((y or 0/0) + th or 0/0) + 5.5 * (u or 0/0), {color = (if on then "#a9c3ff" else M.K.text), size = 0.8, max = (cw or 0/0) - 8 * (u or 0/0)})
				self:text((self:wrap((if it.desc ~= nil then it.desc else ""), (cw or 0/0) - 8 * (u or 0/0))[0]) or "", x + 4 * (u or 0/0), ((y or 0/0) + th or 0/0) + 14 * (u or 0/0), {small = true, color = M.K.muted})
				cards:push(JS.arr({[0] = hid, x, y, cw, ch, length = 5}))
			end)
		if view then
			self:scrollbar(id, px + pw - 5 * (u or 0/0), y0, (rows or 0/0) * ((ch or 0/0) + gap or 0/0) - gap, view.top, rows, view.all)
		end
		for _, c in JS.nextItem, cards, -1 do
			self:hit(JS.unpack(c))
		end
		if view then
			self:hit(JS.str(id) .. ":none", px, py, pw, ph)
		end
		self:hit(JS.str(id) .. ":close", 0, 0, W, H)
		return {cols = cols, rows = rows, top = (if view then view.top else 0), all = (if view then view.all else rows)}
	end

	-- the keys, at the bottom of the screen (a phone has none)
	M.Kit.prototype.hints = function(self, s)
		local u, W, H
		do
			u = self.u
			W = self.W
			H = self.H
		end
		if self.slack and self.slack ~= 0 and self.slack ~= "" then
			return
		end
		self:text(s, (W or 0/0) / 2, (H or 0/0) - 8 * (u or 0/0), {small = true, color = M.K.faint, align = "center", max = (W or 0/0) - 12 * (u or 0/0)})
	end

	-- a message, in a pill above the hints
	M.Kit.prototype.toast = function(self, s, color)
		if color == nil then
			color = M.K.red
		end
		local u, W, H
		do
			u = self.u
			W = self.W
			H = self.H
		end
		local w = math.min((W or 0/0) - 12 * (u or 0/0), ((self:width(s) or 0/0) + 24 * (u or 0/0) or 0/0))
		local x = (W or 0/0) / 2 - w / 2
		local y = (H or 0/0) - 32 * (u or 0/0)
		self:box(x, y, w, 16 * (u or 0/0), "rgba(10, 14, 30, 0.94)", 8 * (u or 0/0))
		self:surface(x, y, w, 16 * (u or 0/0), false)
		self:box(x + 6 * (u or 0/0), y + 6 * (u or 0/0), 4 * (u or 0/0), 4 * (u or 0/0), color, 2 * (u or 0/0))
		self:text(s, (W or 0/0) / 2 + 4 * (u or 0/0), y + 4.5 * (u or 0/0), {color = "#ffffff", align = "center", max = w - 22 * (u or 0/0), edge = false})
	end
end
local function run()
	M.K = JS.ordered({
			gold = "#ffb84a",
			goldDim = "#7a5a24",
			teal = "#4cc4ff",
			red = "#ff5a72",
			green = "#3ddc97",
			blue = "#3b78ff",
			text = "#eef2ff",
			muted = "#9ba8d0",
			faint = "#707eac",
			ink = "#070a16",
			panel = "#131930",
			panelHi = "#1a2140",
			edge = "#303c66",
			row = "rgba(59, 120, 255, 0.22)",
			rowAlt = "rgba(255, 255, 255, 0.035)",
			tile = "#1b2341",
			on = "#24376f",
			soft = "#232c4f",
			hot = "#30407a",
			night = "#0b1020",
			pill = "rgba(10, 14, 30, 0.72)",
		}, {"gold", "goldDim", "teal", "red", "green", "blue", "text", "muted", "faint", "ink", "panel", "panelHi", "edge", "row", "rowAlt", "tile", "on", "soft", "hot", "night", "pill"})
	M.SOFT = M.K.soft
	M.SOFT_HOT = M.K.hot
	M.NIGHT = M.K.night
	M.parsed = G.Map.new()
	M.rgba = function(_, r, g, b, a)
			return "rgba(" .. JS.str(math.floor((r or 0/0) + 0.5)) .. ", " .. JS.str(math.floor((g or 0/0) + 0.5)) .. ", " .. JS.str(math.floor((b or 0/0) + 0.5)) .. ", " .. JS.str(a) .. ")"
		end
	M.inks = G.Map.new()
	M.fills = G.Map.new()
	M.GEAR = JS.arr({[0] = "....###....", ".##.###.##.", ".#########.", "..#######..", "####...####", "####...####", "####...####", "..#######..", ".#########.", ".##.###.##.", "....###....", length = 11})
	M.gearIs = nil
end
return hoist, run
end
