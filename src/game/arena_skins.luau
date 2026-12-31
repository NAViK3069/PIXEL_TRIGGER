-- arena/skins.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/skins.js"]
local M_engine_pixel = R["engine/pixel.js"]
local function hoist()
	M.hsl = function(self, h, s, l)
		h = math.fmod(math.fmod((h or 0/0), 360) + 360, 360) / 360
		l = math.max(0, math.min(1, (l or 0/0)))
		local q = (if (l or 0/0) < 0.5 then (l or 0/0) * (1 + (s or 0/0) or 0/0) else (JS.add(l, s) or 0/0) - (l or 0/0) * (s or 0/0))
		local p = 2 * (l or 0/0) - q
		local ch = function(_, t)
				t = math.fmod(((t or 0/0) + 1 or 0/0), 1)
				return 255 * (if (t or 0/0) < 0.16666666666666666 then p + (q - p) * 6 * (t or 0/0) else (if (t or 0/0) < 0.5 then q else (if (t or 0/0) < 0.6666666666666666 then p + (q - p) * (0.6666666666666666 - (t or 0/0)) * 6 else p)))
			end
		return M.hex(nil, ch(nil, (h or 0/0) + 0.3333333333333333), ch(nil, h), ch(nil, (h or 0/0) - 0.3333333333333333))
	end

	M.parseMy = function(self, key)
		local f = JS.S.split(JS.S.slice(key, 3), ".")
		if JS.len(f) ~= 6 or not JS.truthy(M.PARTS.head[f[0]]) or not JS.truthy(M.PARTS.body[f[1]]) or not JS.truthy(M.PARTS.legs[f[2]]) then
			return nil
		end
		local col = function(_, v) return (if JS.regex("/^[0-9a-f]{6}$/"):test(v) then "#" .. JS.str(v) else nil) end
		return JS.ordered({head = f[0], body = f[1], legs = f[2], hair = col(nil, f[3]), eye = col(nil, f[4]), top = col(nil, f[5])}, {"head", "body", "legs", "hair", "eye", "top"})
	end

	-- what any look is made of, as the wardrobe sees it (a look drawn as recolours of the art: the art's own parts)
	M.lookOf = function(self, key)
		if JS.truthy(key and JS.S.startsWith(key, "my:")) then
			local m = M.parseMy(nil, key)
			if m then
				return m
			end
		end
		local art
		do
			local _t1 = M.SKINS:find(function(_, s) return s.key == key end)
			art = (_t1 and _t1.art) or JS.ordered({head = "crimson", body = "jacket", legs = "night"}, {"head", "body", "legs"})
		end
		return JS.assign(JS.ordered({}, {}), art, JS.ordered({hair = nil, eye = nil, top = nil}, {"hair", "eye", "top"}))
	end

	M.skinOf = function(self, key)
		if JS.typeof(key) == "string" and JS.S.startsWith(key, "my:") then
			if not M.MINE:has(key) then
				local m = M.parseMy(nil, key)
				M.MINE:set(key, m and JS.ordered({key = key, name = "CUSTOM", art = JS.ordered({head = m.head, body = m.body, legs = m.legs}, {"head", "body", "legs"}), tint = JS.ordered({hair = m.hair, eye = m.eye, top = m.top}, {"hair", "eye", "top"})}, {"key", "name", "art", "tint"}))
			end
			return M.MINE:get(key)
		end
		return (M.SKINS:find(function(_, s) return s.key == key and (if s.hair and s.hair ~= 0 and s.hair ~= "" and s.hair == s.hair then s.hair else s.art) end)) or nil
	end

	-- The art's parts in a skin: each a canvas. teamHue: in TEAMS, the jacket's in your side's colour (the rest is yours).
	M.skinParts = function(self, images, skin, teamHue)
		if skin.art and skin.art ~= 0 and skin.art ~= "" then
			return M.artParts(nil, images, skin, teamHue)
		end
		local hair = M.ramp(nil, skin.hair)
		local hairOf = G.Map.new(M.HAIR:map(function(_, c, i) return JS.arr({[0] = c, hair[i], length = 2}) end))
		local jacket = (if teamHue == nil then skin.jacket else JS.arr({[0] = teamHue, 0.62, 0.3, 1.5, length = 4}))
		local shirt = (if teamHue == nil then skin.shirt else M.hsl(nil, teamHue, 0.9, 0.62))
		local cloth = function(_, _p1, L)
				local h, s, l, k = _p1[0], _p1[1], _p1[2], _p1[3]
				return M.hsl(nil, h, s, (l or 0/0) + ((L or 0/0) - 0.15) * (k or 0/0))
			end
		local out = {}
		do
			for k, src in JS.entriesOf(M.PART_FILES) do
				local img = images[src]
				if not (img and img ~= 0 and img ~= "") then
					continue
				end
				local c, g
				do
					local _t1 = M_engine_pixel.makeCanvas(nil, img.width, img.height)
					c = _t1[0]
					g = _t1[1]
				end
				g:drawImage(img, 0, 0)
				local d = g:getImageData(0, 0, c.width, c.height)
				local p = d.data
				do
					for i = 0, (JS.len(p) or 0/0) - 1, 4 do
						if not JS.truthy(p[i + 3]) then
							continue
						end
						local was = M.hex(nil, p[i], p[i + 1], p[i + 2])
						if M.KEEP:has(was) then
							continue
						end
						local to = nil
						if M.HEAD:has(k) then
							to = hairOf:get(was) or (if was == M.IRIS then skin.eye else nil)
						elseif M.BODY:has(k) then
							to = (if was == M.SHIRT then shirt else cloth(nil, jacket, M.lightOf(nil, p[i], p[i + 1], p[i + 2])))
						elseif skin.pants and skin.pants ~= 0 and skin.pants ~= "" then
							to = cloth(nil, skin.pants, M.lightOf(nil, p[i], p[i + 1], p[i + 2]))
						end
						if not (to and to ~= 0 and to ~= "") then
							continue
						end
						do
							local _t2 = M.rgbOf(nil, to)
							JS.set(p, i, _t2[0])
							local _t3 = i + 1
							JS.set(p, _t3, _t2[1])
							local _t4 = i + 2
							JS.set(p, _t4, _t2[2])
						end
					end
				end
				g:putImageData(d, 0, 0)
				out[k] = c
			end
		end
		if skin.band and skin.band ~= 0 and skin.band ~= "" then
			M.headband(nil, out, skin.band)
		end
		if skin.ears and skin.ears ~= 0 and skin.ears ~= "" then
			M.catEars(nil, out, hair, skin.ears)
		end
		if skin.tail and skin.tail ~= 0 and skin.tail ~= "" then
			M.ponytail(nil, out, hair, skin.tail)
		end
		return out
	end

	-- A look put together from drawn parts: each of the rig's parts, the right view of its head, body or legs. In TEAMS
	-- its top's in your side's colour, each shade as light as it was (the outline, the whites and any colour the head
	-- has too - skin, hair - left as they are).
	M.artParts = function(self, images, skin, teamHue)
		local out = {}
		do
			for k, _v1 in JS.entriesOf(M.ART_VIEWS) do
				local kind, view = _v1[0], _v1[1]
				local sheet = images[JS.str(kind) .. ":" .. JS.str(skin.art[kind])]
				if not (sheet and sheet ~= 0 and sheet ~= "") then
					return {}
				end
				local c, g
				do
					local _t1 = M_engine_pixel.makeCanvas(nil, 32, 32)
					c = _t1[0]
					g = _t1[1]
				end
				g:drawImage(sheet, (view or 0/0) * 32, 0, 32, 32, 0, 0, 32, 32)
				out[k] = c
			end
		end
		if skin.tint and skin.tint ~= 0 and skin.tint ~= "" then
			M.tintLook(nil, out, skin.tint)
		end
		if teamHue ~= nil then
			do
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "body", "head", length = 2}), (JS.arr({[0] = "backBody", "backHead", length = 2})), length = 2}), -1 do
					local k, head = _v[0], _v[1]
					local hd = out[head]:getContext("2d"):getImageData(0, 0, 32, 32).data
					local own = G.Set.new()
					for i = 0, (JS.len(hd) or 0/0) - 1, 4 do
						if JS.truthy(hd[i + 3]) then
							own:add(M.hex(nil, hd[i], hd[i + 1], hd[i + 2]))
						end
					end
					local g = out[k]:getContext("2d")
					local d = g:getImageData(0, 0, 32, 32)
					local p = d.data
					do
						for i = 0, (JS.len(p) or 0/0) - 1, 4 do
							if not JS.truthy(p[i + 3]) then
								continue
							end
							local was = M.hex(nil, p[i], p[i + 1], p[i + 2])
							local L = M.lightOf(nil, p[i], p[i + 1], p[i + 2])
							if own:has(was) or (L or 0/0) < 0.12 or (L or 0/0) > 0.9 then
								continue
							end
							do
								local _t1 = M.rgbOf(nil, M.hsl(nil, teamHue, 0.62, 0.3 + ((L or 0/0) - 0.15) * 1.5))
								JS.set(p, i, _t1[0])
								local _t2 = i + 1
								JS.set(p, _t2, _t1[1])
								local _t3 = i + 2
								JS.set(p, _t3, _t1[2])
							end
						end
					end
					g:putImageData(d, 0, 0)
				end
			end
		end
		return out
	end

	M.lookIcon = function(self, images, look, what)
		local P_ = M.artParts(nil, images, JS.ordered({art = JS.ordered({head = look.head, body = look.body, legs = look.legs}, {"head", "body", "legs"}), tint = JS.ordered({hair = look.hair, eye = look.eye, top = look.top}, {"hair", "eye", "top"})}, {"art", "tint"}))
		if not (P_.head and P_.head ~= 0 and P_.head ~= "") then
			return nil
		end
		local x, y, w, h
		do
			local _t1 = JS.iterable(M.ICON_BOX[what])
			x = _t1[0]
			y = _t1[1]
			w = _t1[2]
			h = _t1[3]
		end
		local c, g
		do
			local _t2 = M_engine_pixel.makeCanvas(nil, w, h)
			c = _t2[0]
			g = _t2[1]
		end
		for _, k in JS.nextItem, (if what == "legs" then JS.arr({[0] = "legL", "legR", length = 2}) else (if what == "body" then JS.arr({[0] = "body", length = 1}) else JS.arr({[0] = "head", length = 1}))), -1 do
			g:drawImage(P_[k], -(x or 0/0), -(y or 0/0))
		end
		return c
	end

	-- Pixels (indexes into their data) brought round to a colour: its hue, its saturation, and each one's own light
	-- moved by as much as the lot of them have to move - so the shading stays as it's drawn, only lighter or darker.
	M.retone = function(self, p, idx, to)
		if not (JS.len(idx) and JS.len(idx) ~= 0 and JS.len(idx) ~= "") then
			return
		end
		local th, ts, tl
		do
			local _t1 = M.hslOf(nil, JS.unpack(M.rgbOf(nil, to)))
			th = _t1[0]
			ts = _t1[1]
			tl = _t1[2]
		end
		local Ls = idx:map(function(_, i) return M.hslOf(nil, p[i], p[(i or 0/0) + 1], p[(i or 0/0) + 2])[2] end)
		local mean = (Ls:reduce(function(_, a, b) return JS.add(a, b) end, 0) or 0/0) / (JS.len(Ls) or 0/0)
		idx:forEach(function(_, i, n)
				local d = (Ls[n] or 0/0) - mean
				do
					local _t1 = M.rgbOf(nil, M.hsl(nil, (th or 0/0) - d * 30, ts, math.max(0.04, math.min(0.97, ((tl or 0/0) + d * 1.1 or 0/0)))))
					JS.set(p, i, _t1[0])
					local _t2 = (i or 0/0) + 1
					JS.set(p, _t2, _t1[1])
					local _t3 = (i or 0/0) + 2
					JS.set(p, _t3, _t1[2])
				end
			end)
	end

	M.tintLook = function(self, out, tint)
		local at = function(_, x, y) return ((y or 0/0) * 32 + (x or 0/0) or 0/0) * 4 end
		if tint.hair and tint.hair ~= 0 and tint.hair ~= "" then
			-- the hair: anything on the head that isn't the line, the eyes' whites and irises or the face's own skin (the
			-- cheeks under the eyes give its tones)
			local hd = out.head:getContext("2d"):getImageData(0, 0, 32, 32).data
			local skin = JS.arr({length = 0})
			for x = 13, 21 do
				for _, y in JS.nextItem, JS.arr({[0] = 17, 18, length = 2}), -1 do
					local i = at(nil, x, y)
					if JS.truthy(hd[(i or 0/0) + 3]) and not M.isLine(nil, hd, i) then
						skin:push(JS.arr({[0] = hd[i], hd[(i or 0/0) + 1], hd[(i or 0/0) + 2], length = 3}))
					end
				end
			end
			local skinny = function(_, p, i)
					return skin:some(function(_, _p1)
						local r, g, b = _p1[0], _p1[1], _p1[2]
						return ((p[i] or 0/0) - (r or 0/0)) ^ 2 + ((p[(i or 0/0) + 1] or 0/0) - (g or 0/0)) ^ 2 + ((p[(i or 0/0) + 2] or 0/0) - (b or 0/0)) ^ 2 < 1600
					end)
				end
			for _, k in JS.nextItem, JS.arr({[0] = "head", "backHead", length = 2}), -1 do
				local g = out[k]:getContext("2d")
				local d = g:getImageData(0, 0, 32, 32)
				local p = d.data
				local idx = JS.arr({length = 0})
				for i = 0, (JS.len(p) or 0/0) - 1, 4 do
					if not JS.truthy(p[i + 3]) or M.isLine(nil, p, i) or math.min((p[i] or 0/0), (p[i + 1] or 0/0), (p[i + 2] or 0/0)) >= 235 or skinny(nil, p, i) then
						continue
					end
					if k == "head" and M.EYE_AT:some(function(_, _p1)
									local x, y = _p1[0], _p1[1]
									return i == at(nil, x, y) or i == at(nil, x, (y or 0/0) - 1)
								end) then
						continue
					end
					idx:push(i)
				end
				M.retone(nil, p, idx, tint.hair)
				g:putImageData(d, 0, 0)
			end
		end
		if tint.eye and tint.eye ~= 0 and tint.eye ~= "" then
			local g = out.head:getContext("2d")
			local d = g:getImageData(0, 0, 32, 32)
			local p = d.data
			local r, gg, b
			do
				local _t1 = M.rgbOf(nil, tint.eye)
				r = _t1[0]
				gg = _t1[1]
				b = _t1[2]
			end
			do
				for _, _v in JS.nextItem, M.EYE_AT, -1 do
					local x, y = _v[0], _v[1]
					local i = at(nil, x, y)
					if JS.truthy(p[(i or 0/0) + 3]) then
						do
							local _t2 = JS.arr({[0] = r, gg, b, length = 3})
							JS.set(p, i, _t2[0])
							local _t3 = (i or 0/0) + 1
							JS.set(p, _t3, _t2[1])
							local _t4 = (i or 0/0) + 2
							JS.set(p, _t4, _t2[2])
						end
					end
				end
			end
			g:putImageData(d, 0, 0)
		end
		if tint.top and tint.top ~= 0 and tint.top ~= "" then
			do
				for _, k in JS.nextItem, JS.arr({[0] = "body", "backBody", length = 2}), -1 do
					-- the top's main colour (the most of it, by hue - or near black, grey or near white, whatever its tinge): that,
					-- not its trim or what's under it
					local g = out[k]:getContext("2d")
					local d = g:getImageData(0, 0, 32, 32)
					local p = d.data
					local bins = G.Map.new()
					do
						for i = 0, (JS.len(p) or 0/0) - 1, 4 do
							if not JS.truthy(p[i + 3]) or M.isLine(nil, p, i) then
								continue
							end
							local h, s, l
							do
								local _t2 = M.hslOf(nil, p[i], p[i + 1], p[i + 2])
								h = _t2[0]
								s = _t2[1]
								l = _t2[2]
							end
							local bin = (if (l or 0/0) < 0.24 then "dark" else (if (l or 0/0) > 0.82 then "light" else (if (s or 0/0) < 0.18 then "grey" else math.fmod(math.floor((h or 0/0) / 30 + 0.5), 12))))
							if not bins:has(bin) then
								bins:set(bin, JS.arr({length = 0}))
							end
							bins:get(bin):push(i)
						end
					end
					do
						local _t3 = p
						local _t2 = JS.concat(bins:values()):sort(function(_, a, b) return (JS.len(b) or 0/0) - (JS.len(a) or 0/0) end)[0]
						M.retone(nil, _t3, (if _t2 ~= nil then _t2 else JS.arr({length = 0})), tint.top)
					end
					g:putImageData(d, 0, 0)
				end
			end
		end
	end

	-- ---- the pixels added on ----
	-- Pixels [x, y, colour] put onto a part. behind: only where there's nothing yet (tucked behind what's drawn).
	-- Then the art's black line round them, wherever they'd meet thin air.
	M.paint = function(self, c, px, _p3)
		if _p3 == nil then
			_p3 = {}
		end
		local behind = _p3.behind
		if behind == nil then
			behind = false
		end
		local line = _p3.line
		if line == nil then
			line = true
		end
		local g = c:getContext("2d")
		local d = g:getImageData(0, 0, c.width, c.height)
		local p = d.data
		local W = c.width
		local H = c.height
		local at = function(_, x, y) return ((y or 0/0) * (W or 0/0) + (x or 0/0) or 0/0) * 4 end
		local inside = function(_, x, y) return (x or 0/0) >= 0 and (y or 0/0) >= 0 and (x or 0/0) < (W or 0/0) and (y or 0/0) < (H or 0/0) end
		local put = JS.arr({length = 0})
		do
			for _, _v in JS.of(px) do
				local x, y, col = _v[0], _v[1], _v[2]
				if not inside(nil, x, y) or behind and JS.truthy(p[(at(nil, x, y) or 0/0) + 3]) then
					continue
				end
				local r, gg, b
				do
					local _t1 = M.rgbOf(nil, col)
					r = _t1[0]
					gg = _t1[1]
					b = _t1[2]
				end
				local i = at(nil, x, y)
				JS.set(p, i, r)
				do
					local _t2 = (i or 0/0) + 1
					JS.set(p, _t2, gg)
				end
				do
					local _t2 = (i or 0/0) + 2
					JS.set(p, _t2, b)
				end
				do
					local _t2 = (i or 0/0) + 3
					JS.set(p, _t2, 255)
				end
				put:push(JS.arr({[0] = x, y, length = 2}))
			end
		end
		if line then
			do
				for _, _v in JS.nextItem, put, -1 do
					local x, y = _v[0], _v[1]
					do
						for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, 1, length = 2}), (JS.arr({[0] = 0, -1, length = 2})), length = 4}), -1 do
							local dx, dy = _v[0], _v[1]
							local nx = (x or 0/0) + (dx or 0/0)
							local ny = (y or 0/0) + (dy or 0/0)
							if not inside(nil, nx, ny) or JS.truthy(p[(at(nil, nx, ny) or 0/0) + 3]) then
								continue
							end
							local i = at(nil, nx, ny)
							do
								local _t1 = (i or 0/0) + 1
								local _t2 = (i or 0/0) + 2
								JS.set(p, _t2, 0)
								JS.set(p, _t1, 0)
								JS.set(p, i, 0)
							end
							do
								local _t1 = (i or 0/0) + 3
								JS.set(p, _t1, 255)
							end
						end
					end
				end
			end
		end
		g:putImageData(d, 0, 0)
	end

	-- recolour the hair of rows y0..y1 (the black line left as it is)
	M.band = function(self, c, rows)
		local g = c:getContext("2d")
		local d = g:getImageData(0, 0, c.width, c.height)
		local p = d.data
		do
			for _, _v in JS.of(rows) do
				local y, col = _v[0], _v[1]
				local r, gg, b
				do
					local _t1 = M.rgbOf(nil, col)
					r = _t1[0]
					gg = _t1[1]
					b = _t1[2]
				end
				do
					for x = 0, (c.width or 0/0) - 1e-9 do
						local i = ((y or 0/0) * (c.width or 0/0) + x) * 4
						if not JS.truthy(p[i + 3]) or (p[i] or 0/0) < 8 and (p[i + 1] or 0/0) < 8 and (p[i + 2] or 0/0) < 8 then
							continue
						end
						JS.set(p, i, r)
						do
							local _t2 = i + 1
							JS.set(p, _t2, gg)
						end
						do
							local _t2 = i + 2
							JS.set(p, _t2, b)
						end
					end
				end
			end
		end
		g:putImageData(d, 0, 0)
	end

	-- A headband round the brow, its two tails streaming out behind - and from behind, the knot and the tails hanging.
	M.headband = function(self, out, _p2)
		local col, hi = _p2[0], _p2[1]
		M.band(nil, out.head, JS.arr({[0] = JS.arr({[0] = 9, hi, length = 2}), (JS.arr({[0] = 10, col, length = 2})), length = 2}))
		M.paint(nil, out.head, JS.arr({[0] = JS.arr({[0] = 4, 9, col, length = 3}), JS.arr({[0] = 3, 9, col, length = 3}), JS.arr({[0] = 2, 8, col, length = 3}), JS.arr({[0] = 1, 8, hi, length = 3}), JS.arr({[0] = 4, 10, col, length = 3}), JS.arr({[0] = 3, 11, col, length = 3}), JS.arr({[0] = 2, 11, col, length = 3}), (JS.arr({[0] = 1, 12, hi, length = 3})), length = 8}))
		M.band(nil, out.backHead, JS.arr({[0] = JS.arr({[0] = 9, hi, length = 2}), (JS.arr({[0] = 10, col, length = 2})), length = 2}))
		M.paint(nil, out.backHead, JS.arr({[0] = JS.arr({[0] = 15, 9, hi, length = 3}), JS.arr({[0] = 16, 9, hi, length = 3}), JS.arr({[0] = 15, 10, hi, length = 3}), JS.arr({[0] = 16, 10, hi, length = 3}), JS.arr({[0] = 15, 11, col, length = 3}), JS.arr({[0] = 14, 12, col, length = 3}), JS.arr({[0] = 14, 13, col, length = 3}), JS.arr({[0] = 13, 14, hi, length = 3}), JS.arr({[0] = 16, 11, col, length = 3}), JS.arr({[0] = 17, 12, col, length = 3}), JS.arr({[0] = 17, 13, col, length = 3}), (JS.arr({[0] = 18, 14, hi, length = 3})), length = 12}), {line = false})
	end

	-- Cat ears up on top, pink inside (from behind, just the backs of them).
	M.catEars = function(self, out, hair, inner)
		local ear = function(_, rows, pink, col)
				return rows:flatMap(function(_, _p1)
					local y, x0, x1 = _p1[0], _p1[1], _p1[2]
					return G.Array:from({length = (x1 or 0/0) - (x0 or 0/0) + 1}, function(_, __, i)
						return JS.arr({[0] = (x0 or 0/0) + (i or 0/0), y, ((if JS.truthy(pink:some(function(_, _p1)
							local px, py = _p1[0], _p1[1]
							return px == (x0 or 0/0) + (i or 0/0) and py == y
						end)) then inner else col)), length = 3})
					end)
				end)
			end
		M.paint(nil, out.head, JS.concat(ear(nil, JS.arr({[0] = JS.arr({[0] = 0, 9, 9, length = 3}), JS.arr({[0] = 1, 9, 10, length = 3}), JS.arr({[0] = 2, 9, 11, length = 3}), (JS.arr({[0] = 3, 10, 12, length = 3})), length = 4}), JS.arr({[0] = JS.arr({[0] = 10, 2, length = 2}), JS.arr({[0] = 10, 3, length = 2}), (JS.arr({[0] = 11, 3, length = 2})), length = 3}), hair[3]), ear(nil, JS.arr({[0] = JS.arr({[0] = 0, 22, 22, length = 3}), JS.arr({[0] = 1, 21, 22, length = 3}), JS.arr({[0] = 2, 20, 22, length = 3}), (JS.arr({[0] = 3, 20, 23, length = 3})), length = 4}), JS.arr({[0] = JS.arr({[0] = 21, 2, length = 2}), JS.arr({[0] = 21, 3, length = 2}), (JS.arr({[0] = 22, 3, length = 2})), length = 3}), hair[2])))
		M.paint(nil, out.backHead, JS.concat(ear(nil, JS.arr({[0] = JS.arr({[0] = 0, 11, 11, length = 3}), JS.arr({[0] = 1, 11, 12, length = 3}), (JS.arr({[0] = 2, 11, 13, length = 3})), length = 3}), JS.arr({[0] = JS.arr({[0] = 12, 2, length = 2}), length = 1}), hair[3]), ear(nil, JS.arr({[0] = JS.arr({[0] = 0, 20, 20, length = 3}), JS.arr({[0] = 1, 19, 20, length = 3}), (JS.arr({[0] = 2, 18, 20, length = 3})), length = 3}), JS.arr({[0] = JS.arr({[0] = 19, 2, length = 2}), length = 1}), hair[3])):map(function(_, _p1)
				local x, y, c = _p1[0], _p1[1], _p1[2]
				return JS.arr({[0] = x, y, ((if c == inner then hair[4] else c)), length = 3})
			end))
	end

	-- A ponytail tied high at the back, a ribbon round it: from the side hanging down behind the head, from behind
	-- falling down the middle of the back.
	M.ponytail = function(self, out, hair, _p3)
		local rib, ribDk = _p3[0], _p3[1]
		local side = JS.arr({length = 0})
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 5, 4, 6, length = 3}), JS.arr({[0] = 6, 3, 6, length = 3}), JS.arr({[0] = 7, 2, 6, length = 3}), JS.arr({[0] = 8, 1, 5, length = 3}), JS.arr({[0] = 9, 1, 4, length = 3}), JS.arr({[0] = 10, 1, 4, length = 3}), JS.arr({[0] = 11, 1, 4, length = 3}), JS.arr({[0] = 12, 1, 4, length = 3}), JS.arr({[0] = 13, 1, 4, length = 3}), JS.arr({[0] = 14, 2, 4, length = 3}), JS.arr({[0] = 15, 2, 4, length = 3}), JS.arr({[0] = 16, 2, 4, length = 3}), JS.arr({[0] = 17, 3, 4, length = 3}), JS.arr({[0] = 18, 3, 4, length = 3}), (JS.arr({[0] = 19, 4, 4, length = 3})), length = 15}), -1 do
			local y, x0, x1 = _v[0], _v[1], _v[2]
			for x = (x0 or 0/0), (x1 or 0/0) do
				side:push(JS.arr({[0] = x, y, ((if x == x0 then hair[3] else (if x == x1 then hair[4] else (if math.fmod(((x or 0/0) + (y or 0/0) or 0/0), 3) == 0 then hair[1] else hair[2])))), length = 3}))
			end
		end
		M.paint(nil, out.head, side, {behind = true})
		M.paint(nil, out.head, JS.arr({[0] = JS.arr({[0] = 5, 4, rib, length = 3}), JS.arr({[0] = 6, 4, rib, length = 3}), JS.arr({[0] = 4, 5, rib, length = 3}), JS.arr({[0] = 5, 5, ribDk, length = 3}), JS.arr({[0] = 6, 5, rib, length = 3}), JS.arr({[0] = 7, 5, rib, length = 3}), JS.arr({[0] = 5, 6, rib, length = 3}), JS.arr({[0] = 6, 6, ribDk, length = 3}), JS.arr({[0] = 4, 7, rib, length = 3}), (JS.arr({[0] = 3, 8, ribDk, length = 3})), length = 10}))
		local back = JS.arr({length = 0})
		for y = 6, 24 do
			local x0 = (if y > 21 then 15 else 14)
			local x1 = (if y > 22 then 16 else 17)
			for x = x0, x1 do
				back:push(JS.arr({[0] = x, y, ((if x == x0 or x == x1 then hair[5] else (if math.fmod(x + y, 3) == 0 then hair[0] else hair[1]))), length = 3}))
			end
		end
		M.paint(nil, out.backHead, back, {line = false})
		M.paint(nil, out.backHead, JS.arr({[0] = JS.arr({[0] = 13, 3, rib, length = 3}), JS.arr({[0] = 18, 3, rib, length = 3}), JS.arr({[0] = 13, 4, rib, length = 3}), JS.arr({[0] = 14, 4, rib, length = 3}), JS.arr({[0] = 15, 4, ribDk, length = 3}), JS.arr({[0] = 16, 4, ribDk, length = 3}), JS.arr({[0] = 17, 4, rib, length = 3}), JS.arr({[0] = 18, 4, rib, length = 3}), JS.arr({[0] = 14, 5, rib, length = 3}), JS.arr({[0] = 15, 5, ribDk, length = 3}), JS.arr({[0] = 16, 5, ribDk, length = 3}), (JS.arr({[0] = 17, 5, rib, length = 3})), length = 12}), {line = false})
		-- (the tail below the head, out in the air: lined)
		M.paint(nil, out.backHead, back:filter(function(_, _p1)
				local y = _p1[1]
				return (y or 0/0) >= 20
			end), {behind = false})
	end
end
local function run()
	-- the art's own colours
	M.HAIR = JS.arr({[0] = "#ff8193", "#fa5b71", "#fc3450", "#de213b", "#c5122b", "#a1051a", length = 6})
	M.IRIS = "#b72a30"
	M.SHIRT = "#98a5be"
	M.KEEP = G.Set.new(JS.arr({[0] = "#000000", "#ffffff", "#181616", "#f9e2db", "#efc6ba", "#d9ada0", length = 6}))
	M.CLOTH_MID = 0.15
	M.HEAD = G.Set.new(JS.arr({[0] = "head", "backHead", length = 2}))
	M.BODY = G.Set.new(JS.arr({[0] = "body", "backBody", length = 2}))
	M.hex = function(_, r, g, b)
			return "#" .. JS.str((JS.arr({[0] = r, g, b, length = 3})):map(function(_, v) return JS.S.padStart(JS.S.toString(math.floor(math.max(0, math.min(255, (v or 0/0))) + 0.5), 16), 2, "0") end):join(""))
		end
	M.lightOf = function(_, r, g, b) return (math.max((r or 0/0), (g or 0/0), (b or 0/0)) + math.min((r or 0/0), (g or 0/0), (b or 0/0))) / 510 end
	M.rgbOf = function(_, c) return (JS.arr({[0] = 1, 3, 5, length = 3})):map(function(_, i) return G.parseInt(nil, JS.S.slice(c, i, (i or 0/0) + 2), 16) end) end
	-- six shades of a hair colour, light to dark (the art's own steps), the hue turning a little as it darkens
	M.STEPS = JS.arr({[0] = 0.2, 0.12, 0.05, -0.05, -0.13, -0.22, length = 6})
	M.ramp = function(_, _p1)
			local h = _p1[0]
			local s = _p1[1]
			local l = _p1[2]
			local k = _p1[3]
			if k == nil then
				k = 1
			end
			local turn = _p1[4]
			if turn == nil then
				turn = 16
			end
			return M.STEPS:map(function(_, d) return M.hsl(nil, (h or 0/0) + (d or 0/0) * (turn or 0/0), s, (l or 0/0) + (d or 0/0) * (k or 0/0)) end)
		end
	M.SKINS = JS.arr({[0] = JS.ordered({key = "crimson", name = "CRIMSON"}, {"key", "name"}), JS.ordered({key = "doc", name = "DOC", art = JS.ordered({head = "doc", body = "coat", legs = "grey"}, {"head", "body", "legs"})}, {"key", "name", "art"}), JS.ordered({key = "blaze", name = "BLAZE", art = JS.ordered({head = "blaze", body = "leather", legs = "jeans"}, {"head", "body", "legs"})}, {"key", "name", "art"}), JS.ordered({key = "mint", name = "MINT", art = JS.ordered({head = "mint", body = "hoodie", legs = "brown"}, {"head", "body", "legs"})}, {"key", "name", "art"}), JS.ordered({key = "raven", name = "RAVEN", art = JS.ordered({head = "raven", body = "mandarin", legs = "black"}, {"head", "body", "legs"})}, {"key", "name", "art"}), JS.ordered({key = "rook", name = "ROOK", art = JS.ordered({head = "rook", body = "camo", legs = "olive"}, {"head", "body", "legs"})}, {"key", "name", "art"}), JS.ordered({key = "nova", name = "NOVA", art = JS.ordered({head = "nova", body = "space", legs = "white"}, {"head", "body", "legs"})}, {"key", "name", "art"}), JS.ordered({key = "punk", name = "PUNK", art = JS.ordered({head = "punk", body = "studs", legs = "red"}, {"head", "body", "legs"})}, {"key", "name", "art"}), JS.ordered({key = "drift", name = "DRIFT", art = JS.ordered({head = "drift", body = "windbreaker", legs = "black"}, {"head", "body", "legs"})}, {"key", "name", "art"}), JS.ordered({key = "ace", name = "ACE", art = JS.ordered({head = "ace", body = "suit", legs = "navy"}, {"head", "body", "legs"})}, {"key", "name", "art"}), (JS.ordered({key = "haze", name = "HAZE", art = JS.ordered({head = "haze", body = "track", legs = "purple"}, {"head", "body", "legs"})}, {"key", "name", "art"})), length = 11})
	-- Every drawn part there is, by kind, with its name in the wardrobe (crimson, jacket and night: the art itself)
	M.PARTS = JS.ordered({
			head = JS.ordered({
			crimson = "SPIKY",
			doc = "HIME CUT",
			blaze = "SHORT SPIKES",
			mint = "BOB",
			raven = "TWIN BUNS",
			rook = "BUZZ CUT",
			nova = "WAVY",
			punk = "MOHAWK",
			drift = "CAP",
			ace = "SLICKED BACK",
			haze = "AFRO",
		}, {"crimson", "doc", "blaze", "mint", "raven", "rook", "nova", "punk", "drift", "ace", "haze"}),
			body = JS.ordered({
			jacket = "JACKET",
			coat = "LAB COAT",
			leather = "LEATHER",
			hoodie = "HOODIE",
			mandarin = "MANDARIN",
			camo = "CAMO",
			space = "SPACE SUIT",
			studs = "STUDDED VEST",
			windbreaker = "WINDBREAKER",
			suit = "SUIT",
			track = "TRACKSUIT",
		}, {"jacket", "coat", "leather", "hoodie", "mandarin", "camo", "space", "studs", "windbreaker", "suit", "track"}),
			legs = JS.ordered({
			night = "DARK",
			grey = "GREY",
			jeans = "JEANS",
			brown = "BROWN",
			black = "BLACK",
			olive = "OLIVE",
			white = "WHITE",
			red = "RED",
			navy = "NAVY",
			purple = "PURPLE",
		}, {"night", "grey", "jeans", "brown", "black", "olive", "white", "red", "navy", "purple"}),
		}, {"head", "body", "legs"})
	-- the colours the wardrobe offers (null: as it's drawn)
	M.COLOURS = JS.ordered({hair = JS.arr({[0] = JS.arr({[0] = nil, "AS DRAWN", length = 2}), JS.arr({[0] = "#26262e", "BLACK", length = 2}), JS.arr({[0] = "#5a3a26", "DARK BROWN", length = 2}), JS.arr({[0] = "#8a5a32", "BROWN", length = 2}), JS.arr({[0] = "#e8c050", "BLONDE", length = 2}), JS.arr({[0] = "#ece6d2", "PLATINUM", length = 2}), JS.arr({[0] = "#d42a3a", "RED", length = 2}), JS.arr({[0] = "#f07a2a", "ORANGE", length = 2}), JS.arr({[0] = "#ff7ab8", "PINK", length = 2}), JS.arr({[0] = "#8a4ad8", "PURPLE", length = 2}), JS.arr({[0] = "#3a6ae8", "BLUE", length = 2}), JS.arr({[0] = "#2ac8b8", "TEAL", length = 2}), JS.arr({[0] = "#4ab84a", "GREEN", length = 2}), JS.arr({[0] = "#9a9aa6", "GREY", length = 2}), (JS.arr({[0] = "#f4f4f8", "WHITE", length = 2})), length = 15}), eye = JS.arr({[0] = JS.arr({[0] = nil, "AS DRAWN", length = 2}), JS.arr({[0] = "#d03040", "RED", length = 2}), JS.arr({[0] = "#3a7aff", "BLUE", length = 2}), JS.arr({[0] = "#3ab84a", "GREEN", length = 2}), JS.arr({[0] = "#8a5a2a", "BROWN", length = 2}), JS.arr({[0] = "#f0c020", "GOLD", length = 2}), JS.arr({[0] = "#a46aff", "VIOLET", length = 2}), JS.arr({[0] = "#1ab8b0", "TEAL", length = 2}), JS.arr({[0] = "#ff5aa0", "PINK", length = 2}), JS.arr({[0] = "#8a9aa8", "GREY", length = 2}), (JS.arr({[0] = "#20202a", "BLACK", length = 2})), length = 11}), top = JS.arr({[0] = JS.arr({[0] = nil, "AS DRAWN", length = 2}), JS.arr({[0] = "#26262e", "BLACK", length = 2}), JS.arr({[0] = "#eceef2", "WHITE", length = 2}), JS.arr({[0] = "#8a8e98", "GREY", length = 2}), JS.arr({[0] = "#c42a36", "RED", length = 2}), JS.arr({[0] = "#f07a2a", "ORANGE", length = 2}), JS.arr({[0] = "#e8c040", "YELLOW", length = 2}), JS.arr({[0] = "#3aa84a", "GREEN", length = 2}), JS.arr({[0] = "#2ab8b0", "TEAL", length = 2}), JS.arr({[0] = "#3a6ae8", "BLUE", length = 2}), JS.arr({[0] = "#22305a", "NAVY", length = 2}), JS.arr({[0] = "#7a42c8", "PURPLE", length = 2}), JS.arr({[0] = "#f070b0", "PINK", length = 2}), (JS.arr({[0] = "#7a5032", "BROWN", length = 2})), length = 14})}, {"hair", "eye", "top"})
	-- A look of your own, put together in the wardrobe: 'my:<head>.<body>.<legs>.<hair>.<eye>.<top>' (each colour six hex
	-- digits, or '-' as it's drawn) - a string, so it goes in the settings and over the net as a look's key does.
	M.myKey = function(_, m)
			return "my:" .. JS.str(JS.concat(JS.arr({[0] = m.head, m.body, m.legs, length = 3}), (JS.arr({[0] = "hair", "eye", "top", length = 3})):map(function(_, k)
				local _t1 = m[k] and JS.S.slice(m[k], 1)
				return (if _t1 ~= nil then _t1 else "-")
			end)):join("."))
		end
	M.MINE = G.Map.new()
	-- every drawn part, for loadImages (as '<kind>:<name>')
	M.LOOK_ART = G.Object:fromEntries(G.Object:entries(M.PARTS):flatMap(function(_, _p1)
			local kind, names = _p1[0], _p1[1]
			return G.Object:keys(names):map(function(_, n)
				return JS.arr({[0] = JS.str(kind) .. ":" .. JS.str(n), "assets/player/parts/" .. JS.str(kind) .. "/" .. JS.str(n) .. ".png", length = 2})
			end)
		end))
	-- which view of which part each of the rig's parts is
	M.ART_VIEWS = JS.ordered({
			head = JS.arr({[0] = "head", 0, length = 2}),
			backHead = JS.arr({[0] = "head", 1, length = 2}),
			body = JS.arr({[0] = "body", 0, length = 2}),
			backBody = JS.arr({[0] = "body", 1, length = 2}),
			legL = JS.arr({[0] = "legs", 0, length = 2}),
			legR = JS.arr({[0] = "legs", 1, length = 2}),
			backLegL = JS.arr({[0] = "legs", 2, length = 2}),
			backLegR = JS.arr({[0] = "legs", 3, length = 2}),
		}, {"head", "backHead", "body", "backBody", "legL", "legR", "backLegL", "backLegR"})
	M.skinName = function(_, key)
			return (if JS.truthy(key and JS.S.startsWith(key, "my:")) then "CUSTOM" else (M.SKINS:find(function(_, s) return s.key == key end) or M.SKINS[0]).name)
		end
	M.PART_FILES = JS.ordered({
			head = "head",
			body = "body",
			legL = "legL",
			legR = "legR",
			backHead = "backHead",
			backBody = "backBody",
			backLegL = "backLegL",
			backLegR = "backLegR",
		}, {"head", "body", "legL", "legR", "backHead", "backBody", "backLegL", "backLegR"})
	-- A picture of one bit of a look (lookOf's shape), for the wardrobe: 'head', 'body', 'legs' (the pair) or 'eyes' (the
	-- face, close up) - cut to what's drawn.
	M.ICON_BOX = JS.ordered({head = JS.arr({[0] = 5, 0, 22, 22, length = 4}), body = JS.arr({[0] = 10, 18, 13, 10, length = 4}), legs = JS.arr({[0] = 10, 27, 13, 5, length = 4}), eyes = JS.arr({[0] = 11, 11, 14, 8, length = 4})}, {"head", "body", "legs", "eyes"})
	-- ---- a look's own colours (the wardrobe) ----
	M.hslOf = function(_, r, g, b)
			r = (r or 0/0) / 255
			g = (g or 0/0) / 255
			b = (b or 0/0) / 255
			local mx = math.max((r or 0/0), (g or 0/0), (b or 0/0))
			local mn = math.min((r or 0/0), (g or 0/0), (b or 0/0))
			local l = (mx + mn) / 2
			local d = mx - mn
			if not (d and d ~= 0 and d == d) then
				return JS.arr({[0] = 0, 0, l, length = 3})
			end
			local s = d / (1 - math.abs(2 * l - 1))
			local h = (if mx == r then math.fmod(((g or 0/0) - (b or 0/0)) / d, 6) else (if mx == g then ((b or 0/0) - (r or 0/0)) / d + 2 else ((r or 0/0) - (g or 0/0)) / d + 4))
			return JS.arr({[0] = math.fmod(h * 60 + 360, 360), s, l, length = 3})
		end
	M.LINE = 14
	M.isLine = function(_, p, i) return math.max((p[i] or 0/0), (p[(i or 0/0) + 1] or 0/0), (p[(i or 0/0) + 2] or 0/0)) <= 14 end
	M.EYE_AT = JS.arr({[0] = JS.arr({[0] = 16, 16, length = 2}), (JS.arr({[0] = 21, 16, length = 2})), length = 2})
end
return hoist, run
end
