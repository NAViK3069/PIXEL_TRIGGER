-- combat/gunart.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["combat/gunart.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_combat_gunbuild = R["combat/gunbuild.js"]
local M_combat_catalog = R["combat/catalog.js"]
local M_combat_customguns = R["combat/customguns.js"]
local function hoist()
	-- A part sprite with an automatic outline. Returns { img, w, h } where img is
	-- 2px bigger than the rows (1px outline all round). res: what resolution the
	-- rows are drawn at (gun parts: RES).
	M.part = function(self, rows, pal, res)
		if pal == nil then
			pal = M.GUN_PAL
		end
		if res == nil then
			res = 1
		end
		local w = G.Math:max(JS.unpack(rows:map(function(_, r) return JS.len(r) end)))
		local h = JS.len(rows)
		local W = w + 2
		local H = (h or 0/0) + 2
		local at = function(_, x, y)
				local _t2
				if (x or 0/0) >= 0 and (y or 0/0) >= 0 and (x or 0/0) < w and (y or 0/0) < (h or 0/0) then
					local _t1 = JS.S.charAt(rows[y], x)
					_t2 = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else ".")
				else
					_t2 = "."
				end
				return _t2
			end
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, W, H)
			c = _t1[0]
			g = _t1[1]
		end
		for y = -1, (h or 0/0) do
			for x = -1, w do
				local ch = at(nil, x, y)
				local color = (if ch ~= "." then pal[ch] else nil)
				if not (color and color ~= 0 and color ~= "") and (JS.arr({[0] = JS.arr({[0] = 1, 0, length = 2}), JS.arr({[0] = -1, 0, length = 2}), JS.arr({[0] = 0, 1, length = 2}), (JS.arr({[0] = 0, -1, length = 2})), length = 4})):some(function(_, _p1)
								local dx, dy = _p1[0], _p1[1]
								return at(nil, x + (dx or 0/0), y + (dy or 0/0)) ~= "."
							end) then
					color = M.K
				end
				if color and color ~= 0 and color ~= "" then
					g.fillStyle = color
					g:fillRect(x + 1, y + 1, 1, 1)
				end
			end
		end
		if res ~= 1 then
			c.res = res
		end
		return JS.ordered({img = c, w = w, h = h}, {"img", "w", "h"})
	end

	-- The aurum skill's gold sniper, redrawn on the long gun's frame (so the hands and the muzzle are where they were): a
	-- long gold shroud the length of the barrel with three violet slots let into it glowing; a gold receiver with a dark
	-- band through it and a violet line lit along that; a gold stock with dark violet strokes cut across it like
	-- lightning; a gold brake with violet vents; a grip, a guard, a mag of dark violet with gold on them. And a gold scope.
	M.aurumArt = function(self, parts)
		local grid = function(_, w, h, ch)
				if ch == nil then
					ch = "."
				end
				return G.Array:from({length = h}, function(_) return G.Array(nil, w):fill(ch) end)
			end
		local rows = function(_, g) return g:map(function(_, r) return r:join("") end) end
		local fill = function(_, g, x0, y0, x1, y1, ch)
				for y = (y0 or 0/0), (y1 or 0/0) do
					for x = (x0 or 0/0), (x1 or 0/0) do
						if (g[y] and g[y][x]) ~= nil then
							JS.set(g[y], x, ch)
						end
					end
				end
			end
		-- the shroud, over the barrel to the brake: 36 across
		local W = 36
		local sh = grid(nil, W, 8, "J")
		fill(nil, sh, 0, 0, W - 1, 0, "N")
		fill(nil, sh, 0, 1, W - 1, 1, "M")
		fill(nil, sh, 1, 2, W - 2, 4, "p")
		do
			for _, x0 in JS.nextItem, JS.arr({[0] = 3, 13, 23, length = 3}), -1 do
				fill(nil, sh, x0, 3, (x0 or 0/0) + 8, 3, "m")
				do
					local _t1 = (x0 or 0/0) + 8
					JS.set(sh[3], _t1, "z")
					JS.set(sh[3], x0, "z")
				end
				fill(nil, sh, (x0 or 0/0) + 3, 3, (x0 or 0/0) + 5, 3, "L")
				fill(nil, sh, (x0 or 0/0) + 1, 2, (x0 or 0/0) + 7, 2, "X")
				fill(nil, sh, (x0 or 0/0) + 1, 4, (x0 or 0/0) + 7, 4, "X")
			end
		end
		fill(nil, sh, 0, 5, W - 1, 5, "J")
		fill(nil, sh, 0, 6, W - 1, 6, "H")
		fill(nil, sh, 0, 7, W - 1, 7, "G")
		do
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 2, 6, length = 2}), JS.arr({[0] = 12, 4, length = 2}), (JS.arr({[0] = 20, 8, length = 2})), length = 3}), -1 do
				local x0, len = _v[0], _v[1]
				fill(nil, sh, x0, 6, (x0 or 0/0) + (len or 0/0), 6, "X")
				do
					local _t1 = ((x0 or 0/0) + (len or 0/0) or 0/0) + 1
					JS.set(sh[5], _t1, "X")
				end
			end
		end
		if parts.handguard and parts.handguard ~= 0 and parts.handguard ~= "" then
			parts.handguard.rows = rows(nil, sh)
			parts.handguard.y = 2
		end
		if parts.barrel and parts.barrel ~= 0 and parts.barrel ~= "" then
			parts.barrel.rows = JS.S.slice(rows(nil, sh), 2, 5)
			parts.barrel.y = 4
			do
				local _t1 = parts.handguard and parts.handguard.x
				parts.barrel.x = (if _t1 ~= nil then _t1 else parts.barrel.x)
			end
		end
		if parts.gas and parts.gas ~= 0 and parts.gas ~= "" then
			parts.gas.rows = JS.arr({[0] = ".", length = 1})
		end
		if parts.brake and parts.brake ~= 0 and parts.brake ~= "" then
			local b = grid(nil, 6, 7, "J")
			fill(nil, b, 0, 0, 5, 0, "N")
			for y = 1, 5 do
				for _, x in JS.nextItem, JS.arr({[0] = 1, 3, length = 2}), -1 do
					JS.set(b[y], x, (if JS.truthy(math.fmod(y, 2)) then "X" else "z"))
				end
			end
			fill(nil, b, 5, 1, 5, 5, "H")
			fill(nil, b, 0, 6, 5, 6, "G")
			parts.brake.rows = rows(nil, b)
		end
		if parts.receiver and parts.receiver ~= 0 and parts.receiver ~= "" then
			local r = grid(nil, 20, 8, "J")
			fill(nil, r, 0, 0, 19, 0, "N")
			fill(nil, r, 0, 1, 19, 1, "M")
			fill(nil, r, 2, 2, 17, 4, "p")
			fill(nil, r, 3, 3, 16, 3, "z")
			fill(nil, r, 8, 3, 10, 3, "m")
			for _, x in JS.nextItem, JS.arr({[0] = 5, 6, 13, 14, length = 4}), -1 do
				JS.set(r[5], x, "X")
			end
			JS.set(r[6], 13, "X")
			JS.set(r[6], 6, "X")
			fill(nil, r, 0, 6, 19, 6, "H")
			JS.set(r[6], 13, "X")
			JS.set(r[6], 6, "X")
			fill(nil, r, 0, 7, 19, 7, "G")
			parts.receiver.rows = rows(nil, r)
		end
		if parts.bolt and parts.bolt ~= 0 and parts.bolt ~= "" then
			parts.bolt.rows = parts.bolt.rows:map(function(_, row, y) return JS.concat(row):map(function(_) return (if y == 0 then "m" else (if y == 1 then "X" else "p")) end):join("") end)
		end
		if parts.stock and parts.stock ~= 0 and parts.stock ~= "" then
			-- its own shape (the thumbhole, the butt), repainted: gold, and dark violet strokes across it on the slant
			parts.stock.rows = parts.stock.rows:map(function(_, row, y)
					return JS.concat(row):map(function(_, ch, x)
						if ch == "." then
							return ch
						end
						if ch == "k" or ch == "f" then
							return (if y == 0 then "N" else "p")
						end
						if y == 0 then
							return "N"
						end
						local d = math.fmod(((x or 0/0) + (y or 0/0) * 1.4 or 0/0), 9)
						if (x or 0/0) > 4 and (y or 0/0) > 0 and (y or 0/0) < 9 and d < 1.2 then
							return "p"
						end
						if (x or 0/0) > 4 and (y or 0/0) > 0 and (y or 0/0) < 9 and d < 2.2 then
							return "z"
						end
						return (if y == 1 then "M" else (if (y or 0/0) >= 9 then (if y == (JS.len(parts.stock.rows) or 0/0) - 1 then "G" else "H") else "J"))
					end):join("")
				end)
		end
		if parts.cheek and parts.cheek ~= 0 and parts.cheek ~= "" then
			parts.cheek.rows = parts.cheek.rows:map(function(_, row, y) return JS.S.replace(row, JS.regex("/[^.]/g"), (if y and y ~= 0 and y ~= "" then "M" else "N")) end)
		end
		if parts.rail and parts.rail ~= 0 and parts.rail ~= "" then
			parts.rail.rows = parts.rail.rows:map(function(_, row, y)
					return JS.concat(row):map(function(_, ch, x) return (if ch == "." then ch else (if y == 0 then "M" else (if math.fmod((x or 0/0), 3) == 2 then "G" else "H"))) end):join("")
				end)
		end
		if parts.handle and parts.handle ~= 0 and parts.handle ~= "" then
			parts.handle.rows = parts.handle.rows:map(function(_, row, y) return JS.S.replace(row, JS.regex("/[^.]/g"), (if y and y ~= 0 and y ~= "" then "J" else "N")) end)
		end
		local dark = function(_, row, y, top)
				if top == nil then
					top = "J"
				end
				return JS.concat(row):map(function(_, ch) return (if ch == "." then ch else (if y == 0 then top else (if ch == "p" or ch == "k" or ch == "h" then "p" else "X"))) end):join("")
			end
		if parts.grip and parts.grip ~= 0 and parts.grip ~= "" then
			parts.grip.rows = parts.grip.rows:map(function(_, row, y) return dark(nil, row, y) end)
		end
		if parts.guard and parts.guard ~= 0 and parts.guard ~= "" then
			parts.guard.rows = parts.guard.rows:map(function(_, row) return JS.S.replace(row, JS.regex("/[^.]/g"), "X") end)
		end
		if parts.trigger and parts.trigger ~= 0 and parts.trigger ~= "" then
			parts.trigger.rows = parts.trigger.rows:map(function(_, row) return JS.S.replace(row, JS.regex("/[^.]/g"), "m") end)
		end
		if parts.mag and parts.mag ~= 0 and parts.mag ~= "" then
			parts.mag.rows = parts.mag.rows:map(function(_, row, y, all)
					return JS.concat(row):map(function(_, ch, x)
						return (if ch == "." then ch else (if y == (JS.len(all) or 0/0) - 1 then "M" else (if y == 3 then "J" else (if x == (JS.len(row) or 0/0) - 1 then "z" else "X"))))
					end):join("")
				end)
		end
	end

	-- A gun drawn before the art went finer (res 1): every pixel becomes RES x RES.
	M.upscale = function(self, gun)
		local k = 2 / ((if gun.res ~= nil then gun.res else 1) or 0/0)
		if k == 1 then
			return gun
		end
		local pt = function(_, p)
				return (if p and p ~= 0 and p ~= "" and JS.typeof(p) == "object" then JS.assign(JS.ordered({}, {}), p, JS.ordered({x = (p.x or 0/0) * k, y = (p.y or 0/0) * k}, {"x", "y"})) else p)
			end
		local map = function(_, o, f)
				return (if o and o ~= 0 and o ~= "" and o == o then G.Object:fromEntries(G.Object:entries(o):map(function(_, _p1)
						local n, v = _p1[0], _p1[1]
						return JS.arr({[0] = n, (f(nil, v)), length = 2})
					end)) else o)
			end
		local out = JS.assign(JS.ordered({}, {}), gun, {res = 2})
		out.parts = map(nil, gun.parts, function(_, p)
				return JS.assign(JS.ordered({}, {}), p, JS.ordered({x = (p.x or 0/0) * k, y = (p.y or 0/0) * k, rows = p.rows:flatMap(function(_, r) return G.Array(nil, k):fill(JS.concat(r):map(function(_, ch) return JS.S.rep(ch, k) end):join("")) end)}, {"x", "y", "rows"}))
			end)
		out.points = map(nil, gun.points, pt)
		out.slots = map(nil, gun.slots, pt)
		for _, m in JS.nextItem, JS.arr({[0] = "bolt", "slide", "pump", length = 3}), -1 do
			if gun[m] and gun[m] ~= 0 and gun[m] ~= "" then
				out[m] = JS.assign(JS.ordered({}, {}), gun[m], {travel = (gun[m].travel or 0/0) * k})
			end
		end
		if gun.hinge and gun.hinge ~= 0 and gun.hinge ~= "" then
			out.hinge = pt(nil, gun.hinge)
		end
		if gun.lever and gun.lever ~= 0 and gun.lever ~= "" then
			out.lever = JS.assign(JS.ordered({}, {}), gun.lever, {pivot = pt(nil, gun.lever.pivot)})
		end
		return out
	end

	-- Build (or rebuild) one gun's art from its source: { parts: { name: { x, y, rows } },
	-- order, points, slots, ... , pal? } in gun pixels - parts keep their rows and
	-- `src` the source as given (the gun editor reads them).
	M.buildGunArt = function(self, key, gun)
		gun = M.upscale(nil, JS.assign(JS.ordered({}, {}), gun, {res = (if gun.res ~= nil then gun.res else 2)}))
		local pal = (if gun.pal and gun.pal ~= 0 and gun.pal ~= "" then JS.assign(JS.ordered({}, {}), M.GUN_PAL, gun.pal) else M.GUN_PAL)
		-- every gun takes a light / laser on its side rail, just under where its light point is
		local lp = gun.points.light
		if gun.slots == nil then
			gun.slots = {}
		end
		if not (gun.noRail and gun.noRail ~= 0 and gun.noRail ~= "") and lp and lp ~= 0 and lp ~= "" then
			if gun.slots.side == nil then
				gun.slots.side = JS.ordered({x = math.floor((lp.x or 0/0) + 0.5), y = math.ceil((lp.y or 0/0))}, {"x", "y"})
			end
		end
		local parts = {}
		for name, p in JS.entriesOf(gun.parts) do
			if not JS.truthy(p.rows and JS.len(p.rows)) then
				continue
			end
			parts[name] = JS.assign(JS.ordered({}, {}), JS.ordered({x = p.x, y = p.y, rows = p.rows}, {"x", "y", "rows"}), M.part(nil, p.rows, pal, 2))
		end
		-- where the off hand grabs to rack it: the charging handle, else the slide (gun pixels)
		local ph = gun.parts.handle
		local ps = gun.parts.slide
		local rack = (if gun.points.handle ~= nil then gun.points.handle else (if JS.truthy(ph and ph.rows and JS.len(ph.rows)) then JS.ordered({x = (ph.x or 0/0) + 2, y = (ph.y or 0/0) + 1}, {"x", "y"}) else (if JS.truthy(ps and ps.rows and JS.len(ps.rows)) then JS.ordered({x = (ps.x or 0/0) + 3, y = (ps.y or 0/0) + 2}, {"x", "y"}) else nil)))
		if rack and rack ~= 0 and rack ~= "" then
			gun.points = JS.assign(JS.ordered({}, {}), gun.points, {handle = rack})
		end
		-- gun pixels -> world pixels for everything the holding code reads
		local w = function(_, p)
				return (if p and p ~= 0 and p ~= "" and JS.typeof(p) == "object" then JS.assign(JS.ordered({}, {}), p, JS.ordered({x = (p.x or 0/0) / 2, y = (p.y or 0/0) / 2}, {"x", "y"})) else p)
			end
		local map = function(_, o)
				return (if o and o ~= 0 and o ~= "" and o == o then G.Object:fromEntries(G.Object:entries(o):map(function(_, _p1)
						local n, v = _p1[0], _p1[1]
						return JS.arr({[0] = n, (w(nil, v)), length = 2})
					end)) else o)
			end
		local travel = function(_, m) return (if m and m ~= 0 and m ~= "" and m == m then JS.assign(JS.ordered({}, {}), m, {travel = (m.travel or 0/0) / 2}) else m) end
		JS.set(M.GUN_ART, key, JS.assign(JS.ordered({}, {}), gun, JS.ordered({
				src = gun,
				parts = parts,
				order = (if gun.order ~= nil then gun.order else G.Object:keys(parts)):filter(function(_, n) return parts[n] end),
				points = map(nil, gun.points),
				slots = map(nil, gun.slots),
				hinge = w(nil, gun.hinge),
				lever = (if gun.lever and gun.lever ~= 0 and gun.lever ~= "" and gun.lever == gun.lever then JS.assign(JS.ordered({}, {}), gun.lever, {pivot = w(nil, gun.lever.pivot)}) else gun.lever),
				bolt = travel(nil, gun.bolt),
				slide = travel(nil, gun.slide),
				pump = travel(nil, gun.pump),
			}, {"src", "parts", "order", "points", "slots", "hinge", "lever", "bolt", "slide", "pump"})))
		return M.GUN_ART[key]
	end

	-- Draw a gun on its own grid (gun pixels), grip point at the origin. state as drawGun, in gun pixels.
	M.drawGunFine = function(self, ctx, key, state)
		local gun = M.GUN_ART[key]
		local src = gun.src
		local grip
		do
			local _t1 = src.points
			grip = _t1.grip
		end
		local a = (if state.attach ~= nil then state.attach else {})
		local ox = -(grip.x or 0/0)
		local oy = -(grip.y or 0/0)
		local swap = JS.ordered({mag = (if a.mag and a.mag ~= 0 and a.mag ~= "" and a.mag == a.mag then M.ATTACH_ART[a.mag] else a.mag), stock = (if a.stock and a.stock ~= 0 and a.stock ~= "" and a.stock == a.stock then M.ATTACH_ART[a.stock] else a.stock)}, {"mag", "stock"})
		do
			for _, name in JS.of(gun.order) do
				local p = gun.parts[name]
				local img = p.img
				local x = p.x
				local y = p.y
				if name == "mag" then
					if JS.get(state, "magDrop", "get_magDrop") == nil then
						continue
					end
					if swap.mag and swap.mag ~= 0 and swap.mag ~= "" then
						img = swap.mag.img
					end
					do
						local _t2 = JS.get(state, "magDrop", "get_magDrop")
						y = (y or 0/0) + ((if _t2 ~= nil then _t2 else 0) or 0/0) * ((if gun.magDir ~= nil then gun.magDir else 1) or 0/0)
					end
				end
				if name == "stock" and swap.stock and swap.stock ~= 0 and swap.stock ~= "" then
					img = swap.stock.img
				end
				if name == "sight" and a.sight and a.sight ~= 0 and a.sight ~= "" then
					continue
				end
				if name == "bolt" then
					x = (x or 0/0) - ((if state.bolt ~= nil then state.bolt else 0) or 0/0)
				end
				if name == "handle" then
					x = (x or 0/0) - (JS.add((if state.handle ~= nil then state.handle else 0), (if gun.handleRides and gun.handleRides ~= 0 and gun.handleRides ~= "" then (if state.bolt ~= nil then state.bolt else 0) else 0)) or 0/0)
				end
				if name == "bolt" and src.port and src.port ~= 0 and src.port ~= "" then
					local pr = src.port
					ctx:save()
					ctx:beginPath()
					ctx:rect(ox + (pr.x or 0/0), oy + (pr.y or 0/0), pr.w, JS.get(pr, "h", "get_h"))
					ctx:clip()
					ctx:drawImage(img, (ox + (x or 0/0) or 0/0) - 1, (oy + (y or 0/0) or 0/0) - 1)
					ctx:restore()
					continue
				end
				if name == "slide" then
					x = (x or 0/0) - ((if state.slide ~= nil then state.slide else 0) or 0/0)
				end
				if name == "pump" then
					x = (x or 0/0) - ((if state.pump ~= nil then state.pump else 0) or 0/0)
				end
				if name == "trigger" then
					x = (x or 0/0) - ((if state.trigger ~= nil then state.trigger else 0) or 0/0)
				end
				-- parts that swing on a pivot: the barrels of a break action, a loop lever
				local pivot = (if state.open and state.open ~= 0 and state.open ~= "" and JS.truthy(gun.breakParts and JS.S.includes(gun.breakParts, name)) then JS.arr({[0] = src.hinge, state.open, length = 2}) else (if state.lever and state.lever ~= 0 and state.lever ~= "" and name == "lever" then JS.arr({[0] = src.lever.pivot, state.lever, length = 2}) else nil))
				if pivot then
					local at, ang
					do
						at = pivot[0]
						ang = pivot[1]
					end
					ctx:save()
					ctx:translate(ox + (at.x or 0/0), oy + (at.y or 0/0))
					ctx:rotate(ang)
					ctx:drawImage(img, (x or 0/0) - (at.x or 0/0) - 1, (y or 0/0) - (at.y or 0/0) - 1)
					ctx:restore()
					continue
				end
				ctx:drawImage(img, (ox + (x or 0/0) or 0/0) - 1, (oy + (y or 0/0) or 0/0) - 1)
			end
		end
		for _, slot in JS.nextItem, JS.arr({[0] = "under", "side", "muzzle", "sight", length = 4}), -1 do
			local k = a[slot]
			local s = src.slots[slot]
			if not (k and k ~= 0 and k ~= "") or not (s and s ~= 0 and s ~= "") then
				continue
			end
			local art = M.ATTACH_ART[k]
			ctx:drawImage(art.img, (ox + (s.x or 0/0) or 0/0) - (art.anchor.x or 0/0) - 1, (oy + (s.y or 0/0) or 0/0) - (art.anchor.y or 0/0) - 1)
		end
	end

	-- Draw a gun with its grip point at the origin, in world pixels. state (all optional):
	--   attach: { slot: attachmentKey }, bolt: px back, slide: px back,
	--   pump: px back, magDrop: px (null = no mag), trigger: px pulled,
	--   open: radians a break action is hinged open, lever: radians a lever is swung down
	M.drawGun = function(self, ctx, key, state)
	-- Put together once for each way its parts can be, at its own fine grain, and kept: then it's one picture to turn,
	-- not ten turned each on its own.
	local CV = JS.CV
	state = state or {}
	local function fine(v) return if v == nil then nil else math.floor(v * 2 + 0.5) end
	local function turn(v) return if v == nil or v == false then 0 else math.floor(v * 24 + 0.5) end   -- (a hinge: in steps of about 2 degrees)
	local bolt, slide, pump, handle, trigger = fine(state.bolt) or 0, fine(state.slide) or 0, fine(state.pump) or 0, fine(state.handle) or 0, fine(state.trigger) or 0
	local magDrop, open, lever = fine(JS.get(state, "magDrop", "get_magDrop")), turn(state.open), turn(state.lever)
	local a = state.attach or {}
	local id = "gun" .. key .. "|" .. bolt .. "|" .. slide .. "|" .. pump .. "|" .. handle .. "|" .. trigger .. "|" .. (if magDrop == nil then "-" else tostring(magDrop)) .. "|" .. open .. "|" .. lever
	for _, s in { "mag", "stock", "sight", "under", "side", "muzzle" } do id ..= "|" .. tostring(a[s] or "") end
	local W, H = 200, 96
	local grip = M.GUN_ART[key].src.points.grip
	local GX, GY = 40 + grip.x, 24 + grip.y
	local c = CV.keep(id, W, H, function(g)
		g:translate(GX, GY)
		M.drawGunFine(nil, g, key, { attach = a, bolt = bolt, slide = slide, pump = pump, handle = handle, trigger = trigger, magDrop = magDrop, open = if open ~= 0 then open / 24 else 0, lever = if lever ~= 0 then lever / 24 else 0 })
	end)
	local box = c._box
	if not box then
		-- the part of it that's drawn on
		local buf, x0, y0, x1, y1 = CV.pixels(c), W, H, -1, -1
		for y = 0, H - 1 do for x = 0, W - 1 do
			if buffer.readu32(buf, (y * W + x) * 4) >= 16777216 then
				if x < x0 then x0 = x end
				if x > x1 then x1 = x end
				if y < y0 then y0 = y end
				y1 = y
			end
		end end
		if x1 < 0 then x0, y0, x1, y1 = 0, 0, 0, 0 end
		local w, h = x1 - x0 + 1, y1 - y0 + 1
		local cut = buffer.create(w * h * 4)
		for y = 0, h - 1 do buffer.copy(cut, y * w * 4, buf, ((y0 + y) * W + x0) * 4, w * 4) end
		box = { c = CV.fromBuffer(w, h, cut), x = (x0 - GX) / 2, y = (y0 - GY) / 2, w = w / 2, h = h / 2 }
		box.c.res = 2
		c._box = box
	end
	ctx:drawImage(box.c, box.x, box.y, box.w, box.h)
end

	-- How far an attachment moves the muzzle forward (suppressors are long), in world pixels.
	M.muzzleOffset = function(self, attach)
		local k = attach and JS.get(attach, "muzzle", "get_muzzle")
		return (if k and k ~= 0 and k ~= "" then ((M.ATTACH_ART[k].w or 0/0) - (M.ATTACH_ART[k].anchor.x or 0/0)) / 2 else 0)
	end

	-- A finished picture of a gun (for cases, the HUD and the inventory), at gun resolution.
	M.gunIcon = function(self, key, attach)
	-- (one picture for each gun as it's fitted out, however many of them there are)
	local CV = JS.CV
	local id = key
	if attach then
		local l = {}
		for k, v in attach do if type(v) == "string" then l[#l + 1] = k .. "=" .. v end end
		table.sort(l)
		id ..= ";" .. table.concat(l, ";")
	end
	local all = M._icons
	if not all then all = {}; M._icons = all end
	if all[id] then return all[id] end
	local R = M.RES
	local t = CV.keepTrim("gun:" .. id, 80 * R, 32 * R, function(g)
		local p = M.GUN_ART[key].src.points.grip
		g:translate(16 * R + p.x, 12 * R + p.y)
		M.drawGunFine(nil, g, key, { attach = attach or {} })
	end)
	t.c.res = R
	all[id] = t.c
	return t.c
end
end
local function run()
	M.RES = 2
	-- The size of a picture in world pixels (gun art is drawn finer than 1:1).
	M.artW = function(_, img) return (img.width or 0/0) / ((if img.res ~= nil then img.res else 1) or 0/0) end
	M.artH = function(_, img) return (img.height or 0/0) / ((if img.res ~= nil then img.res else 1) or 0/0) end
	M.K = "#000000"
	-- gunmetal greys (darkest to lightest), plus furniture and details
	M.GUN_PAL = JS.ordered({
			h = "#111316",
			f = "#1c2221",
			g = "#2b2e2f",
			e = "#343a3a",
			d = "#4c5455",
			c = "#657575",
			l = "#8d9c9c",
			S = "#c3cdcd",
			Z = "#e6eded",
			q = "#20262a",
			k = "#0b0c0d",
			o = "#3f4a24",
			O = "#5a6a33",
			P = "#73843f",
			Q = "#8a9a50",
			V = "#3a2412",
			v = "#4a2f19",
			w = "#6e4426",
			W = "#93613a",
			x = "#b37a4a",
			u = "#5e4e33",
			t = "#857150",
			T = "#a8936a",
			U = "#c2ad82",
			R = "#9e2128",
			a = "#c4561f",
			A = "#ec8a34",
			G = "#5a3a0a",
			H = "#9a6a12",
			J = "#d8a42a",
			M = "#f5d25a",
			N = "#fff3b0",
			p = "#24083e",
			X = "#4a1a86",
			z = "#7a3ae0",
			m = "#c09aff",
			r = "#d7313d",
			y = "#e8b84a",
			Y = "#f5d27a",
			n = "#a8822e",
			L = "#fff3c4",
			b = "#7fb7d9",
			B = "#2f5f80",
			s = "#c23a2e",
		}, {"h", "f", "g", "e", "d", "c", "l", "S", "Z", "q", "k", "o", "O", "P", "Q", "V", "v", "w", "W", "x", "u", "t", "T", "U", "R", "a", "A", "G", "H", "J", "M", "N", "p", "X", "z", "m", "r", "y", "Y", "n", "L", "b", "B", "s"})
	-- Skin for the hands that hold the guns (matches the player's face).
	M.SKIN = JS.ordered({i = "#efc6ba", I = "#f9e2db", j = "#d9ada0"}, {"i", "I", "j"})
	-- Trigger hand: a fist round the grip with the index finger along the trigger guard.
	M.HAND_TRIGGER = M.part(nil, JS.arr({[0] = "iiII.", "iiiiI", "jiij.", ".jj..", length = 4}), M.SKIN)
	-- Support hand: a half fist wrapped under the handguard / round a mag.
	M.HAND_SUPPORT = M.part(nil, JS.arr({[0] = "IiiI", "jiij", ".jj.", length = 3}), M.SKIN)
	-- Open hand: a relaxed, rounded hand - fetching a mag or a shell, coming
	-- back from the charging handle, the free hand with a one-handed weapon.
	M.HAND_OPEN = M.part(nil, JS.arr({[0] = ".iII.", "iiiIi", "jiiij", ".jjj.", length = 4}), M.SKIN)
	-- Grab: an upright fist, closed round the charging handle / slide / bolt
	-- knob while it's pulled back (stands across the gun, like a short cylinder).
	M.HAND_GRAB = M.part(nil, JS.arr({[0] = "IiI", "iij", "iij", "iij", "jjj", length = 5}), M.SKIN)
	-- Each hand and the pixel of it that sits on the point it holds.
	M.HANDS = JS.ordered({trigger = JS.assign(JS.ordered({}, {}), M.HAND_TRIGGER, {at = JS.ordered({x = 2, y = 1}, {"x", "y"})}), support = JS.assign(JS.ordered({}, {}), M.HAND_SUPPORT, {at = JS.ordered({x = 2.5, y = 1.5}, {"x", "y"})}), open = JS.assign(JS.ordered({}, {}), M.HAND_OPEN, {at = JS.ordered({x = 2.5, y = 2}, {"x", "y"})}), grab = JS.assign(JS.ordered({}, {}), M.HAND_GRAB, {at = JS.ordered({x = 1.5, y = 2.5}, {"x", "y"})})}, {"trigger", "support", "open", "grab"})
	-- --- guns --------------------------------------------------------------------
	-- parts: name -> { x, y, rows } (x, y = top-left of the rows in gun pixels)
	-- order: back to front
	-- points: where things attach (gun pixels):
	--   grip (trigger hand + rotation pivot), support (second hand), magwell,
	--   muzzle, light, port (ejection port centre), trigger
	-- slots: where attachments go: { sight, muzzle, under, mag, stock } -> { x, y }
	-- moving parts: bolt (in the port), handle (charging handle), slide, pump
	-- Every gun in the catalog is built from its spec (gunbuild.js).
	M.GUNS = {}
	-- --- attachments ---------------------------------------------------------------
	-- slot: which slot it fits; anchor: which of its pixels sits on the slot point;
	-- replaces: default part it hides (mag/stock attachments swap the part out).
	-- Drawn on the gun grid like the guns.
	M.sketch = function(_, fn)
			local s = M_combat_gunbuild.Sketch.new()
			fn(nil, s)
			return s:part().rows
		end
	M.ATTACH = JS.ordered({
			redDot = JS.ordered({
			slot = "sight",
			anchor = JS.ordered({x = 4, y = 7}, {"x", "y"}),
			rows = M.sketch(nil, function(_, s)
			s:rect(1, 0, 7, 1, "d"):rect(0, 1, 9, 4, "e"):rect(0, 1, 9, 1, "c")
			s:rect(7, 1, 2, 4, "g"):rect(1, 2, 6, 2, "B"):rect(2, 2, 2, 1, "b"):set(5, 2, "r")
			s:rect(0, 5, 9, 1, "f"):rect(2, 6, 5, 2, "g"):rect(2, 6, 5, 1, "e")
		end),
		}, {"slot", "anchor", "rows"}),
			holo = JS.ordered({
			slot = "sight",
			anchor = JS.ordered({x = 5, y = 8}, {"x", "y"}),
			rows = M.sketch(nil, function(_, s)
			s:rect(0, 0, 11, 1, "d"):rect(0, 0, 1, 6, "e"):rect(10, 0, 1, 6, "g")
			s:set(5, 3, "r")
			s:rect(0, 5, 11, 2, "g"):rect(0, 5, 11, 1, "e"):rect(8, 5, 2, 1, "b")
			s:rect(2, 7, 7, 2, "f"):rect(2, 7, 7, 1, "e")
		end),
		}, {"slot", "anchor", "rows"}),
			scope = JS.ordered({
			slot = "sight",
			anchor = JS.ordered({x = 10, y = 9}, {"x", "y"}),
			rows = M.sketch(nil, function(_, s)
			s:rect(5, 2, 12, 5, "e"):rect(5, 2, 12, 1, "c"):rect(5, 3, 12, 1, "d"):rect(5, 6, 12, 1, "g")
			s:rect(0, 1, 6, 7, "e"):rect(0, 1, 6, 1, "d"):rect(0, 7, 6, 1, "f"):rect(0, 2, 1, 5, "B")
			s:rect(16, 0, 7, 9, "e"):rect(16, 0, 7, 1, "d"):rect(16, 8, 7, 1, "f"):rect(22, 1, 1, 7, "B"):set(22, 2, "b"):set(22, 3, "L")
			s:rect(9, 0, 4, 2, "d"):set(10, 0, "c")
			s:rect(6, 7, 3, 2, "f"):rect(13, 7, 3, 2, "f"):rect(6, 9, 10, 1, "g")
		end),
		}, {"slot", "anchor", "rows"}),
			suppressor = JS.ordered({
			slot = "muzzle",
			anchor = JS.ordered({x = 0, y = 3}, {"x", "y"}),
			rows = M.sketch(nil, function(_, s)
			s:rect(0, 0, 16, 7, "g"):rect(0, 0, 16, 1, "d"):rect(0, 1, 16, 1, "e"):rect(0, 6, 16, 1, "f")
			for _, i in JS.nextItem, JS.arr({[0] = 3, 8, 13, length = 3}), -1 do
				s:rect(i, 1, 1, 5, "f")
			end
			s:rect(15, 1, 1, 5, "e"):set(15, 3, "h")
		end),
		}, {"slot", "anchor", "rows"}),
			compensator = JS.ordered({
			slot = "muzzle",
			anchor = JS.ordered({x = 0, y = 2}, {"x", "y"}),
			rows = M.sketch(nil, function(_, s)
			s:rect(0, 0, 7, 5, "e"):rect(0, 0, 7, 1, "c"):rect(0, 4, 7, 1, "f")
			s:rect(2, 0, 1, 2, "h"):rect(4, 0, 1, 2, "h"):set(6, 2, "h")
		end),
		}, {"slot", "anchor", "rows"}),
			vgrip = JS.ordered({
			slot = "under",
			anchor = JS.ordered({x = 2, y = 0}, {"x", "y"}),
			rows = M.sketch(nil, function(_, s)
			s:rect(0, 0, 6, 2, "f"):rect(0, 0, 6, 1, "e")
			s:rect(1, 2, 4, 8, "g"):rect(1, 2, 1, 8, "e"):rect(4, 2, 1, 8, "f")
			for j = 4, 9, 2 do
				s:set(2, j, "f")
			end
			s:rect(1, 10, 4, 1, "f")
		end),
		}, {"slot", "anchor", "rows"}),
			agrip = JS.ordered({
			slot = "under",
			anchor = JS.ordered({x = 4, y = 0}, {"x", "y"}),
			rows = M.sketch(nil, function(_, s)
			s:rect(0, 0, 9, 2, "f"):rect(0, 0, 9, 1, "e")
			for j = 2, 6 do
				s:rect(j - 1, j, 10 - j, 1, (if j == 2 then "e" else "g")):set(8, j, "f")
			end
		end),
		}, {"slot", "anchor", "rows"}),
			extMag = JS.ordered({slot = "mag", rows = M.sketch(nil, function(_, s) return M_combat_gunbuild.paintMag(nil, s, "straight", 0, 0, 8, JS.arr({[0] = "e", "d", "c", length = 3})) end)}, {"slot", "rows"}),
			drumMag = JS.ordered({slot = "mag", rows = M.sketch(nil, function(_, s) return M_combat_gunbuild.paintMag(nil, s, "drum", 0, 0, 5, JS.arr({[0] = "e", "d", "c", length = 3})) end)}, {"slot", "rows"}),
			heavyStock = JS.ordered({slot = "stock", rows = M.sketch(nil, function(_, s) return M_combat_gunbuild.paintStock(nil, s, "solid", 12, 2, 8, M_combat_gunbuild.FURN.olive, M_combat_gunbuild.BODY.olive, 0, "olive") end)}, {"slot", "rows"}),
			flashlight = JS.ordered({slot = "side", anchor = JS.ordered({x = 9, y = 0}, {"x", "y"}), rows = M.sketch(nil, function(_, s) return s:rect(0, 0, 9, 4, "e"):rect(0, 0, 9, 1, "c"):rect(0, 3, 9, 1, "f"):rect(2, 1, 1, 2, "g"):rect(9, 0, 1, 4, "L"):set(9, 0, "Y") end)}, {"slot", "anchor", "rows"}),
			laser = JS.ordered({slot = "side", anchor = JS.ordered({x = 5, y = 0}, {"x", "y"}), rows = M.sketch(nil, function(_, s) return s:rect(0, 0, 5, 3, "e"):rect(0, 0, 5, 1, "c"):rect(0, 2, 5, 1, "f"):rect(5, 0, 1, 3, "h"):set(5, 1, "r") end)}, {"slot", "anchor", "rows"}),
			laserLight = JS.ordered({
			slot = "side",
			anchor = JS.ordered({x = 9, y = 0}, {"x", "y"}),
			rows = M.sketch(nil, function(_, s)
			return s:rect(0, 0, 9, 5, "e"):rect(0, 0, 9, 1, "c"):rect(0, 4, 9, 1, "f"):rect(9, 0, 1, 3, "L"):rect(9, 3, 1, 2, "h"):set(9, 3, "r"):rect(3, 1, 3, 1, "g")
		end),
		}, {"slot", "anchor", "rows"}),
		}, {"redDot", "holo", "scope", "suppressor", "compensator", "vgrip", "agrip", "extMag", "drumMag", "heavyStock", "flashlight", "laser", "laserLight"})
	M.GOLD_METAL = JS.ordered({f = "G", g = "H", e = "J", d = "M", c = "N"}, {"f", "g", "e", "d", "c"})
	M.ATTACH.goldScope = JS.assign(JS.ordered({}, {}), M.ATTACH.scope, {rows = M.ATTACH.scope.rows:map(function(_, r) return JS.concat(r):map(function(_, ch) return (if M.GOLD_METAL[ch] ~= nil then M.GOLD_METAL[ch] else ch) end):join("") end)})
	M.ATTACH_ART = {}
	for k, a in JS.entriesOf(M.ATTACH) do
		M.ATTACH_ART[k] = JS.assign(JS.ordered({}, {}), a, M.part(nil, a.rows, M.GUN_PAL, 2))
	end
	-- The catalog is generated from specs (gunbuild.js).
	do
		for _, _v in JS.nextItem, M_combat_catalog.CATALOG, -1 do
			local key = _v[0]
			local spec = _v[4]
			do
				local _t3
				if spec.hand == "long" then
					_t3 = M_combat_gunbuild.longGun(nil, spec)
				else
					local _t2 = spec
					local _t1 = JS.get(spec, "box", "get_box")
					_t3 = M_combat_gunbuild.handgun(nil, JS.assign(JS.ordered({}, {}), _t2, {box = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else spec.hand == "box")}))
				end
				JS.set(M.GUNS, key, _t3)
			end
			if spec.aurum and spec.aurum ~= 0 and spec.aurum ~= "" then
				M.aurumArt(nil, M.GUNS[key].parts)
			end
		end
	end
	-- Guns from the gun editor (assets/guns/*.json): new ones, or redrawn built-ins.
	do
		for _, c in JS.nextItem, M_combat_customguns.CUSTOM_GUNS, -1 do
			do
				local _t1 = c.key
				local _t3 = c.art
				local _t2 = (if c.art.res ~= nil then c.art.res else c.res)
				JS.set(M.GUNS, _t1, M.upscale(nil, JS.assign(JS.ordered({}, {}), _t3, JS.ordered({res = (if _t2 ~= nil then _t2 else 1), pal = c.pal}, {"res", "pal"}))))
			end
		end
	end
	M.GUN_ART = {}
	for k, gun in JS.entriesOf(M.GUNS) do
		M.buildGunArt(nil, k, gun)
	end
end
return hoist, run
end
