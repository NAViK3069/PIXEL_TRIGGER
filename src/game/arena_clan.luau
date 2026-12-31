-- arena/clan.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/clan.js"]
local M_ui_kit = R["ui/kit.js"]
local function hoist()
	M.openClan = function(self)
		M.page.edit = nil
		M.page.top = 0
		M.page.sure = nil
		M.page.tab = "who"
		G.hostClan:fresh()
	end

	M.done = function(self, what)
		M.page.edit = nil
		JS.set(M.page, what, JS.S.trim(M.page[what]))
		if what == "find" then
			M.page.top = 0
			if #M.page.find >= 2 then
				G.hostClan:ask("find", M.page.find)
			else
				G.hostClan.found = nil
			end
		end
	end

	M.edit = function(self, what, touch)
		M.page.edit = what
		if not (touch and touch ~= 0 and touch ~= "") then
			return
		end
		-- (a phone: Roblox's own box, with its keyboard)
		local v = G.prompt(nil, M.WORDS[what], M.page[what])
		if v ~= nil then
			JS.set(M.page, what, M.letters(nil, what, v))
		end
		M.done(nil, what)
	end

	-- typing into a box: true while the keys are its
	M.typing = function(self, input, click)
		local what = M.page.edit
		if not (what and what ~= 0 and what ~= "") then
			return false
		end
		for _, code in JS.of(input.pressed) do
			if code == "Enter" then
				M.done(nil, what)
				if what == "tag" then
					M.page.edit = "name"
				end
				return true
			end
			if code == "Escape" then
				M.page.edit = nil
				return true
			end
			if code == "Tab" then
				M.done(nil, what)
				if what ~= "find" then
					M.page.edit = (if what == "tag" then "name" else "tag")
				end
				return true
			end
			if code == "Backspace" then
				JS.set(M.page, what, JS.S.slice(M.page[what], 0, -1))
			elseif (JS.len(M.page[what]) or 0/0) < (M.LIMIT[what] or 0/0) then
				if JS.truthy(JS.S.startsWith(code, "Key")) then
					JS.set(M.page, what, JS.add(M.page[what], JS.S.slice(code, 3)))
				elseif JS.truthy(JS.S.startsWith(code, "Digit")) then
					JS.set(M.page, what, JS.add(M.page[what], JS.S.slice(code, 5)))
				elseif what == "name" and code == "Space" then
					JS.set(M.page, what, JS.str(M.page[what]) .. " ")
				elseif what == "name" and code == "Minus" then
					JS.set(M.page, what, JS.str(M.page[what]) .. "-")
				elseif what == "name" and code == "Quote" then
					JS.set(M.page, what, JS.str(M.page[what]) .. "'")
				end
			end
		end
		if click and click ~= 0 and click ~= "" and click ~= "clan:f:" .. JS.str(what) then
			M.done(nil, what)
			return false
		end
		return true
	end

	M.twice = function(self, id)
		if M.sure(nil, id) then
			M.page.sure = nil
			return true
		end
		M.page.sure = id
		M.page.sureT = G.performance:now()
		return false
	end

	-- 'close' when it's to go
	M.clanInput = function(self, kit, input)
		G.hostClan:watch()
		local c = kit.click
		local m = G.hostClan.mine
		local v = M.page.view
		if M.typing(nil, input, c) then
			return nil
		end
		if c == "clan:close" or JS.truthy(input:wasPressed("Escape", "KeyE")) then
			return "close"
		end
		local step = (if input.wheel and input.wheel ~= 0 and input.wheel ~= "" then math.sign((input.wheel or 0/0)) else 0) + (if c == "clan:up" or JS.truthy(input:wasPressed("KeyW", "ArrowUp")) then -1 else (if c == "clan:down" or JS.truthy(input:wasPressed("KeyS", "ArrowDown")) then 1 else 0))
		if v and v ~= 0 and v ~= "" then
			M.page.top = math.max(0, math.min((v.all or 0/0) - (v.rows or 0/0), ((M.page.top or 0/0) + step or 0/0)))
		end
		if not JS.truthy(c and JS.S.startsWith(c, "clan:")) then
			return nil
		end
		local what, a
		do
			local _t1 = JS.iterable(JS.S.split(c, ":"))
			what = _t1[1]
			a = _t1[2]
		end
		if what == "f" then
			M.edit(nil, a, kit.touch)
			return nil
		end
		if what == "all" then
			M.page.find = ""
			G.hostClan.found = nil
			M.page.top = 0
			return nil
		end
		if what == "tab" then
			M.page.tab = a
			M.page.top = 0
			return nil
		end
		if G.hostClan.busy and G.hostClan.busy ~= 0 and G.hostClan.busy ~= "" then
			return nil
		end
		if what == "make" and #M.page.tag >= 2 and #M.page.name >= 3 then
			G.hostClan:ask("create", M.page.tag, M.page.name)
		elseif what == "join" then
			G.hostClan:ask("join", a)
		elseif m and m ~= 0 and m ~= "" and what == "leave" then
			if M.twice(nil, c) then
				G.hostClan:ask("leave")
				M.page.top = 0
			end
		elseif m and m ~= 0 and m ~= "" and what == "open" then
			G.hostClan:ask("open", not (m.open and m.open ~= 0 and m.open ~= ""))
		elseif m and m ~= 0 and m ~= "" and (what == "accept" or what == "refuse") then
			G.hostClan:ask(what, JS.num(a))
		elseif m and m ~= 0 and m ~= "" and (what == "kick" or what == "lead") then
			if M.twice(nil, c) then
				G.hostClan:ask(what, JS.num(a))
			end
		end
		return nil
	end

	M.drawClan = function(self, kit, u, W, H)
		kit:shade(0.6)
		local t = kit.touch
		local m = G.hostClan.mine
		local pw = math.min((kit.room or 0/0) - 12 * (u or 0/0), 440 * (u or 0/0))
		local ph = math.min((H or 0/0) - 12 * (u or 0/0), 262 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.floor((H or 0/0) / 2 - ph / 2 + 0.5)
		local y0 = (kit:panel(px, py, pw, ph, {title = (if m and m ~= 0 and m ~= "" then "[" .. JS.str(m.tag) .. "] " .. JS.str(m.name) else "CLANS"), keep = 36 * (u or 0/0)}) or 0/0) + 6 * (u or 0/0)
		if t and t ~= 0 and t ~= "" then
			kit:shut("clan:close", px, py, pw)
		else
			kit:button("clan:close", px + pw - 24 * (u or 0/0), py + 4 * (u or 0/0), 18 * (u or 0/0), 16 * (u or 0/0), "X", {kind = "danger"})
		end
		local x = px + 8 * (u or 0/0)
		local w = pw - 16 * (u or 0/0)
		local foot = py + ph - 8 * (u or 0/0)
		if not (G.hostClan.ready and G.hostClan.ready ~= 0 and G.hostClan.ready ~= "") or G.hostClan.bad and G.hostClan.bad ~= 0 and G.hostClan.bad ~= "" then
			kit:text((if G.hostClan.ready and G.hostClan.ready ~= 0 and G.hostClan.ready ~= "" then "CLANS CANNOT BE READ JUST NOW - TRY LATER" else "ONE MOMENT..."), (W or 0/0) / 2, py + ph / 2, {color = M_ui_kit.K.muted, align = "center", max = w})
		elseif m and m ~= 0 and m ~= "" then
			M.drawMine(nil, kit, u, m, x, y0, w, foot)
		else
			M.drawNone(nil, kit, u, x, y0, w, foot)
		end
		if (G.performance:now() or 0/0) / 1000 - (G.hostClan.noteAt or 0/0) < 3.5 then
			kit:toast(G.hostClan.note, (if G.hostClan.good and G.hostClan.good ~= 0 and G.hostClan.good ~= "" then M_ui_kit.K.green else M_ui_kit.K.red))
		end
	end

	-- a list of rows, as many as fit: draw(row, x, y, w, h)
	M.list = function(self, kit, u, x, y, w, foot, draw, none)
		local l = M.rowsOf(nil)
		local h = (if kit.touch and kit.touch ~= 0 and kit.touch ~= "" then 27 else 21) * (u or 0/0)
		local gap = 3 * (u or 0/0)
		local rows = math.max(1, math.floor(((foot or 0/0) - (y or 0/0) + gap) / (h + gap)))
		local all = JS.len(l)
		local bar = (if (all or 0/0) > rows then 10 * (u or 0/0) else 0)
		M.page.view = {rows = math.min(rows, (all or 0/0)), all = all}
		M.page.top = math.max(0, math.min((all or 0/0) - math.min(rows, (all or 0/0)), (M.page.top or 0/0)))
		if not (all and all ~= 0 and all ~= "") then
			kit:text(none, (x or 0/0) + (w or 0/0) / 2, (y or 0/0) + 14 * (u or 0/0), {small = true, color = M_ui_kit.K.muted, align = "center", max = w})
		end
		for i = 0, math.min(rows, (all or 0/0)) - 1e-9 do
			local ry = (y or 0/0) + i * (h + gap)
			kit:box(x, ry, (w or 0/0) - bar, h, M_ui_kit.K.tile, 4 * (u or 0/0))
			kit:surface(x, ry, (w or 0/0) - bar, h, true)
			draw(nil, l[(M.page.top or 0/0) + i], x, ry, (w or 0/0) - bar, h)
		end
		if bar and bar ~= 0 and bar == bar then
			kit:scrollbar("clan", (JS.add(x, w) or 0/0) - 6 * (u or 0/0), y, rows * (h + gap) - gap, M.page.top, rows, all)
		end
	end

	M.drawNone = function(self, kit, u, x, y, w, foot)
		local t = kit.touch
		local fh = (if t and t ~= 0 and t ~= "" then 23 else 19) * (u or 0/0)
		local left = math.floor((w or 0/0) * 0.4)
		local wait = G.hostClan.busy
		-- make one
		kit:box(x, y, left, (foot or 0/0) - (y or 0/0), M_ui_kit.K.panelHi, 6 * (u or 0/0))
		kit:surface(x, y, left, (foot or 0/0) - (y or 0/0), true)
		local ix = (x or 0/0) + 7 * (u or 0/0)
		local iw = left - 14 * (u or 0/0)
		local cy = (y or 0/0) + 7 * (u or 0/0)
		kit:text("MAKE A CLAN", ix, cy, {weight = 3, max = iw})
		cy = (cy or 0/0) + 14 * (u or 0/0)
		for _, what in JS.nextItem, JS.arr({[0] = "tag", "name", length = 2}), -1 do
			kit:text(M.WORDS[what], ix, cy, {small = true, color = M_ui_kit.K.muted, max = iw})
			kit:field("clan:f:" .. JS.str(what), ix, (cy or 0/0) + 7 * (u or 0/0), iw, fh, M.page[what], M.page.edit == what)
			cy = (cy or 0/0) + (11 * (u or 0/0) + fh)
		end
		local ok = #M.page.tag >= 2 and #JS.S.trim(M.page.name) >= 3
		kit:button("clan:make", ix, JS.add(cy, u), iw, (if t and t ~= 0 and t ~= "" then 25 else 20) * (u or 0/0), (if wait and wait ~= 0 and wait ~= "" then "ONE MOMENT..." else "MAKE IT"), {kind = "primary", disabled = not ok or wait})
		cy = (cy or 0/0) + (if t and t ~= 0 and t ~= "" then 32 else 28) * (u or 0/0)
		if (foot or 0/0) - (cy or 0/0) > 16 * (u or 0/0) then
			JS.S.slice(kit:wrap("YOUR TAG GOES BEFORE YOUR NAME, FOR EVERYONE TO SEE", iw), 0, math.floor(((foot or 0/0) - (cy or 0/0)) / (7 * (u or 0/0)))):forEach(function(_, s, i) return kit:text(s, ix, (cy or 0/0) + (i or 0/0) * 7 * (u or 0/0), {small = true, color = M_ui_kit.K.faint, max = iw}) end)
		end
		-- or go into one
		local rx = ((x or 0/0) + left or 0/0) + 8 * (u or 0/0)
		local rw = (w or 0/0) - left - 8 * (u or 0/0)
		local bw = 42 * (u or 0/0)
		kit:field("clan:f:find", rx, y, rw - (if G.hostClan.found and G.hostClan.found ~= 0 and G.hostClan.found ~= "" then bw + 4 * (u or 0/0) else 0), fh, (if M.page.edit == "find" or M.page.find and M.page.find ~= "" then M.page.find else M.WORDS.find), M.page.edit == "find")
		if G.hostClan.found and G.hostClan.found ~= 0 and G.hostClan.found ~= "" then
			kit:button("clan:all", ((rx or 0/0) + rw or 0/0) - bw, y, bw, fh, "ALL", {size = 0.85})
		end
		M.list(nil, kit, u, rx, ((y or 0/0) + fh or 0/0) + 5 * (u or 0/0), rw, foot, function(_, c, cx, ry, cw, h)
				local label = (if c.open and c.open ~= 0 and c.open ~= "" then "JOIN" else "ASK")
				local jw = 46 * (u or 0/0)
				local full = (c.n or 0/0) >= 30
				kit:button("clan:join:" .. JS.str(c.tag), (JS.add(cx, cw) or 0/0) - jw - 2 * (u or 0/0), (ry or 0/0) + 2 * (u or 0/0), jw, (h or 0/0) - 4 * (u or 0/0), (if full then "FULL" else label), {kind = (if c.open and c.open ~= 0 and c.open ~= "" then "primary" else "normal"), size = 0.85, disabled = full or wait})
				local nw = kit:text(JS.str(c.n) .. "/30", (JS.add(cx, cw) or 0/0) - jw - 7 * (u or 0/0), ((ry or 0/0) + (h or 0/0) / 2 or 0/0) - 2.4 * (u or 0/0), {small = true, color = M_ui_kit.K.muted, align = "right"})
				local gw = kit:text("[" .. JS.str(c.tag) .. "]", (cx or 0/0) + 6 * (u or 0/0), ((ry or 0/0) + (h or 0/0) / 2 or 0/0) - 3.5 * (u or 0/0), {color = M_ui_kit.K.gold})
				kit:text(c.name, JS.add((cx or 0/0) + 11 * (u or 0/0), gw), ((ry or 0/0) + (h or 0/0) / 2 or 0/0) - 3.5 * (u or 0/0), {max = (cw or 0/0) - jw - (nw or 0/0) - (gw or 0/0) - 26 * (u or 0/0)})
			end, (if wait and wait ~= 0 and wait ~= "" then "LOOKING..." else "NO CLANS YET - MAKE THE FIRST ONE"))
	end

	M.drawMine = function(self, kit, u, m, x, y, w, foot)
		local t = kit.touch
		local bh = (if t and t ~= 0 and t ~= "" then 23 else 18) * (u or 0/0)
		local wait = G.hostClan.busy
		local many = JS.len(m.asks)
		-- along the top: who's in it, who's asking; how it's come into, the way out
		local lw = 52 * (u or 0/0)
		kit:button("clan:leave", (JS.add(x, w) or 0/0) - lw, y, lw, bh, (if M.sure(nil, "clan:leave") then "SURE?" else "LEAVE"), {kind = "danger", size = 0.85, disabled = wait})
		local ow = 82 * (u or 0/0)
		if m.lead and m.lead ~= 0 and m.lead ~= "" then
			kit:button("clan:open", (JS.add(x, w) or 0/0) - lw - ow - 4 * (u or 0/0), y, ow, bh, (if m.open and m.open ~= 0 and m.open ~= "" then "OPEN TO ALL" else "ASK FIRST"), {size = 0.85, disabled = wait})
		else
			kit:text((if m.open and m.open ~= 0 and m.open ~= "" then "OPEN TO ALL" else "ASK FIRST"), (JS.add(x, w) or 0/0) - lw - 8 * (u or 0/0), ((y or 0/0) + bh / 2 or 0/0) - 2.4 * (u or 0/0), {small = true, color = M_ui_kit.K.muted, align = "right"})
		end
		if m.lead and m.lead ~= 0 and m.lead ~= "" then
			if M.page.tab == "asks" and not (many and many ~= 0 and many ~= "") then
				M.page.tab = "who"
			end
			local label = "MEMBERS " .. JS.str(JS.len(m.who)) .. "/" .. JS.str(m.most)
			local a = (kit:width(label, {size = 0.85}) or 0/0) + 14 * (u or 0/0)
			kit:button("clan:tab:who", x, y, a, bh, label, {size = 0.85, selected = M.page.tab == "who"})
			if many and many ~= 0 and many ~= "" then
				local s = "ASKING " .. JS.str(many)
				kit:button("clan:tab:asks", (JS.add(x, a) or 0/0) + 4 * (u or 0/0), y, (kit:width(s, {size = 0.85}) or 0/0) + 14 * (u or 0/0), bh, s, {size = 0.85, selected = M.page.tab == "asks", kind = (if M.page.tab == "asks" then "normal" else "primary")})
			end
		else
			kit:text(JS.str(JS.len(m.who)) .. "/" .. JS.str(m.most) .. " MEMBERS", (x or 0/0) + 2 * (u or 0/0), ((y or 0/0) + bh / 2 or 0/0) - 3.5 * (u or 0/0), {color = M_ui_kit.K.text})
		end
		local asks = (if m.lead and m.lead ~= 0 and m.lead ~= "" and m.lead == m.lead then M.page.tab == "asks" else m.lead)
		M.list(nil, kit, u, x, ((y or 0/0) + bh or 0/0) + 5 * (u or 0/0), w, foot, function(_, p, cx, ry, cw, h)
				local right = (JS.add(cx, cw) or 0/0) - 2 * (u or 0/0)
				local acts = (if asks then JS.arr({[0] = JS.arr({[0] = "refuse", "NO", "danger", length = 3}), (JS.arr({[0] = "accept", "LET IN", "primary", length = 3})), length = 2}) else (if m.lead and m.lead ~= 0 and m.lead ~= "" and not (p.me and p.me ~= 0 and p.me ~= "") then JS.arr({[0] = JS.arr({[0] = "kick", "KICK", "danger", length = 3}), (JS.arr({[0] = "lead", "MAKE LEADER", "normal", length = 3})), length = 2}) else JS.arr({length = 0})))
				for _, _v in JS.nextItem, acts, -1 do
					local what, label, kind = _v[0], _v[1], _v[2]
					local id = "clan:" .. JS.str(what) .. ":" .. JS.str(p.id)
					local s = (if M.sure(nil, id) then "SURE?" else label)
					local bw = (kit:width(label, {size = 0.8}) or 0/0) + 14 * (u or 0/0)
					kit:button(id, right - (bw or 0/0), (ry or 0/0) + 2 * (u or 0/0), bw, (h or 0/0) - 4 * (u or 0/0), s, {kind = kind, size = 0.8, disabled = wait})
					right = right - ((bw or 0/0) + 3 * (u or 0/0) or 0/0)
				end
				local mid = (ry or 0/0) + (h or 0/0) / 2
				if not asks then
					kit:box((cx or 0/0) + 6 * (u or 0/0), (mid or 0/0) - 2 * (u or 0/0), 4 * (u or 0/0), 4 * (u or 0/0), (if p.here and p.here ~= 0 and p.here ~= "" then "#4be08a" else "#3a4670"), 2 * (u or 0/0))
				end
				local nx = (cx or 0/0) + (if asks then 6 else 15) * (u or 0/0)
				local nw = kit:text(p.name, nx, (mid or 0/0) - 3.5 * (u or 0/0), {color = (if p.me and p.me ~= 0 and p.me ~= "" then "#ffd86b" else M_ui_kit.K.text), max = right - (nx or 0/0) - 44 * (u or 0/0)})
				if p.lead and p.lead ~= 0 and p.lead ~= "" then
					kit:text("LEADER", (JS.add(nx, nw) or 0/0) + 6 * (u or 0/0), (mid or 0/0) - 2.4 * (u or 0/0), {small = true, weight = 2, color = M_ui_kit.K.gold})
				elseif p.here and p.here ~= 0 and p.here ~= "" and not asks then
					kit:text("HERE", (JS.add(nx, nw) or 0/0) + 6 * (u or 0/0), (mid or 0/0) - 2.4 * (u or 0/0), {small = true, color = M_ui_kit.K.green})
				end
			end, "NOBODY")
	end
end
local function run()
	M.page = JS.ordered({
			tag = "",
			name = "",
			find = "",
			edit = nil,
			top = 0,
			view = nil,
			tab = "who",
			sure = nil,
			sureT = 0,
		}, {"tag", "name", "find", "edit", "top", "view", "tab", "sure", "sureT"})
	M.LIMIT = JS.ordered({tag = 4, name = 16, find = 4}, {"tag", "name", "find"})
	M.WORDS = JS.ordered({tag = "TAG (2 TO 4 LETTERS)", name = "CLAN NAME", find = "FIND A CLAN BY ITS TAG"}, {"tag", "name", "find"})
	M.letters = function(_, what, s)
			return JS.S.slice(JS.S.replace(JS.S.toUpperCase(s), (if what == "name" then JS.regex("/[^A-Z0-9 '-]/g") else JS.regex("/[^A-Z0-9]/g")), ""), 0, M.LIMIT[what])
		end
	-- (what can't be taken back is asked twice)
	M.sure = function(_, id) return M.page.sure == id and (G.performance:now() or 0/0) - (M.page.sureT or 0/0) < 3000 end
	M.rowsOf = function(_)
			local m = G.hostClan.mine
			return (if m and m ~= 0 and m ~= "" then (if M.page.tab == "asks" and m.lead and m.lead ~= 0 and m.lead ~= "" then m.asks else m.who) else (if G.hostClan.found ~= nil then G.hostClan.found else G.hostClan.list))
		end
end
return hoist, run
end
