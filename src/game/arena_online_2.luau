-- arena/online.js, part 2 of 2: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/online.js"]
local M_arena_net = R["arena/net.js"]
local M_arena_skillfx = R["arena/skillfx.js"]
local M_ui_kit = R["ui/kit.js"]
local function hoist()
	-- (a phone: the list, and three big buttons under it)
	M.drawLobbyTouch = function(self, k, u, W, H)
		local L = M.N.lobby
		local list
		do
			local _t1 = L and L.list
			list = (if _t1 ~= nil then _t1 else JS.arr({length = 0}))
		end
		local pw = math.min((k.room or 0/0) - 8 * (u or 0/0), 440 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local y = 4 * (u or 0/0)
		local foot = 26 * (u or 0/0)
		local ph = (H or 0/0) - y - foot - 8 * (u or 0/0)
		local rowH = 24 * (u or 0/0)
		local rows = math.max(1, math.floor((ph - 34 * (u or 0/0)) / rowH))
		local pages = math.max(1, math.ceil((JS.len(list) or 0/0) / rows))
		local asking = (G.performance:now() or 0/0) - (M.N.listAsked or 0/0) < 500
		M.N.listPages = pages
		local page = math.min(pages - 1, ((if M.N.listPage ~= nil then M.N.listPage else 0) or 0/0))
		local cy = k:panel(px, y, pw, ph, {title = "FIND A ROOM", keep = 150 * (u or 0/0)})
		k:button("refresh", px + pw - 70 * (u or 0/0), y + 3 * (u or 0/0), 64 * (u or 0/0), 17 * (u or 0/0), (if asking then "WAIT..." else "REFRESH"), {size = 0.85, disabled = asking})
		if pages > 1 then
			k:button("list-page", px + pw - 140 * (u or 0/0), y + 3 * (u or 0/0), 64 * (u or 0/0), 17 * (u or 0/0), "PAGE " .. JS.str(page + 1) .. "/" .. JS.str(pages), {size = 0.85})
		end
		local col = {name = px + 22 * (u or 0/0), mode = px + pw * 0.47, map = px + pw * 0.59, n = px + pw * 0.77, st = px + pw * 0.86}
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "name", "ROOM NAME", length = 2}), JS.arr({[0] = "mode", "MODE", length = 2}), JS.arr({[0] = "map", "MAP", length = 2}), JS.arr({[0] = "n", "IN IT", length = 2}), (JS.arr({[0] = "st", "STATE", length = 2})), length = 5}), -1 do
			local key, label = _v[0], _v[1]
			k:text(label, col[key], (cy or 0/0) + 3 * (u or 0/0), {small = true, color = M_ui_kit.K.faint})
		end
		do
			for i = 0, rows - 1e-9 do
				local r = list[page * rows + i]
				local ry = ((cy or 0/0) + 11 * (u or 0/0) or 0/0) + i * rowH
				local ty = (ry or 0/0) + (rowH - 9 * (u or 0/0)) / 2
				k:rect(px + 5 * (u or 0/0), ry, pw - 10 * (u or 0/0), rowH - 2 * (u or 0/0), (if r and r ~= 0 and r ~= "" then M_ui_kit.K.tile else "rgba(0, 0, 0, 0.15)"))
				if not (r and r ~= 0 and r ~= "") then
					continue
				end
				local full = (r.n or 0/0) >= (r.max or 0/0)
				local st = (if full then "WATCH" else (if r.playing and r.playing ~= 0 and r.playing ~= "" then "PLAYING" else "JOIN"))
				if r.lock and r.lock ~= 0 and r.lock ~= "" then
					M.drawLock(nil, k, u, px + 11 * (u or 0/0), ty)
				end
				k:text(JS.S.slice(G.String(nil, r.name), 0, 20), col.name, ty, {color = M_ui_kit.K.text, max = pw * 0.4})
				do
					local _t2 = k
					local _t1 = M.MODE_NAME[r.mode]
					_t2:text((if _t1 ~= nil then _t1 else r.mode), col.mode, ty, {color = M_ui_kit.K.muted, max = pw * 0.11})
				end
				k:text(JS.S.slice(JS.S.toUpperCase(G.String(nil, r.map)), 0, 9), col.map, ty, {color = M_ui_kit.K.muted, max = pw * 0.17})
				k:text(JS.str(r.n) .. "/" .. JS.str(r.max), col.n, ty, {color = (if full then M_ui_kit.K.red else M_ui_kit.K.green)})
				k:text(st, col.st, ty, {color = (if st == "WATCH" then M_ui_kit.K.gold else (if st == "JOIN" then M_ui_kit.K.green else M_ui_kit.K.red)), max = pw * 0.12})
				k:hit("room:" .. JS.str(r.host), px + 5 * (u or 0/0), ry, pw - 10 * (u or 0/0), rowH - 2 * (u or 0/0))
			end
		end
		if not (JS.len(list) and JS.len(list) ~= 0 and JS.len(list) ~= "") then
			k:text("NO ROOMS YET - MAKE THE FIRST ONE", (W or 0/0) / 2, ((cy or 0/0) + 11 * (u or 0/0) or 0/0) + rowH * 1.4, {color = M_ui_kit.K.muted, align = "center", max = pw - 20 * (u or 0/0)})
		end
		local bw = math.floor((pw - 12 * (u or 0/0)) / 3)
		local by = y + ph + 4 * (u or 0/0)
		k:button("servers", px, by, bw, foot, "BACK", {kind = "danger"})
		k:button("quick", px + bw + 6 * (u or 0/0), by, bw, foot, "QUICK JOIN")
		k:button("create", px + (bw + 6 * (u or 0/0)) * 2, by, bw, foot, "CREATE ROOM", {kind = "primary"})
		if M.N.creating and M.N.creating ~= 0 and M.N.creating ~= "" then
			M.drawCreateBox(nil, k, u, W, H)
		elseif M.N.joinAsk and M.N.joinAsk ~= 0 and M.N.joinAsk ~= "" then
			M.drawPassBox(nil, k, u, W, H)
		end
	end

	M.drawRoomTouch = function(self, k, u, W, H)
		local host = M.N.mode == "host"
		local me = M.N.members:find(function(_, m) return m.id == M_arena_net.myId(nil) end)
		local settings = (if host then M.A.settings else (if M.N.hostSettings ~= nil then M.N.hostSettings else M.A.settings))
		local teams = settings.mode == "teams"
		local pw = math.min((k.room or 0/0) - 8 * (u or 0/0), 440 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local gap = 4 * (u or 0/0)
		local foot = 26 * (u or 0/0)
		local y = 4 * (u or 0/0)
		local ph = (H or 0/0) - y - foot - 8 * (u or 0/0)
		local colW = math.floor((pw - 16 * (u or 0/0) - gap) / 2)
		local opts = M.A.OPTIONS:map(function(_, o, i) return JS.arr({[0] = o, i, length = 2}) end):filter(function(_, _p1)
				local o = _p1[0]
				return o[0] ~= "bots" and o[0] ~= "myskill" and o[0] ~= "skin"
			end)
		local head = (if host then 23 * (u or 0/0) else 0)
		local rows = math.max(1, math.floor((ph - 26 * (u or 0/0) - head) / (20 * (u or 0/0))))
		local rowH = math.min(24 * (u or 0/0), (ph - 26 * (u or 0/0) - head) / rows)
		local tabs = JS.arr({[0] = "PLAYERS", length = 1})
		do
			local i = 0
			while i * rows * 2 < (JS.len(opts) or 0/0) do
				do
					tabs:push((if i and i ~= 0 and i == i then "MORE" else "RULES"))
				end
				i = i + 1
			end
		end
		M.roomPage = math.min(M.roomPage, tabs.length - 1)
		local tw = 56 * (u or 0/0)
		local cy = (k:panel(px, y, pw, ph, {title = M.N.roomName, keep = tabs.length * (tw + 3 * (u or 0/0))}) or 0/0) + 3 * (u or 0/0)
		tabs:forEach(function(_, label, i)
				return k:button("rp:" .. JS.str(i), px + pw - 5 * (u or 0/0) - (tabs.length - (i or 0/0)) * (tw + 3 * (u or 0/0)) + 3 * (u or 0/0), y + 3 * (u or 0/0), tw, 17 * (u or 0/0), label, {size = 0.85, kind = (if i == M.roomPage then "primary" else "normal")})
			end)
		if M.roomPage > 0 then
			if host then
				local hw = math.floor((pw - 16 * (u or 0/0) - gap) / 2)
				if M.N.edit == "room" then
					M.field(nil, k, u, "room", px + 8 * (u or 0/0), cy, hw, 19 * (u or 0/0), M.N.roomName, true)
				else
					k:button("rename", px + 8 * (u or 0/0), cy, hw, 19 * (u or 0/0), "RENAME ROOM", {size = 0.85})
				end
				if M.N.edit == "pass" then
					M.field(nil, k, u, "pass", px + 8 * (u or 0/0) + hw + gap, cy, hw, 19 * (u or 0/0), M.N.pass, true)
				else
					k:button("roompass", px + 8 * (u or 0/0) + hw + gap, cy, hw, 19 * (u or 0/0), (if M.N.pass and M.N.pass ~= "" then "PASSWORD: " .. JS.str(M.N.pass) else "PASSWORD: NONE"), {size = 0.85, selected = not not (M.N.pass and M.N.pass ~= "")})
				end
			end
			local shown = JS.S.slice(opts, (M.roomPage - 1) * rows * 2, M.roomPage * rows * 2)
			local deep = math.ceil((JS.len(shown) or 0/0) / 2)
			shown:forEach(function(_, _p1, n)
					local _t1 = _p1[0]
					local key, label, vals = _t1[0], _t1[1], _t1[2]
					local oi = _p1[1]
					local shown
					do
						local _t2 = vals:find(function(_, _p1)
							local v = _p1[0]
							return v == settings[key]
						end)
						local _t3 = _t2 and _t2[1]
						shown = (if _t3 ~= nil then _t3 else "?")
					end
					local ox = px + 8 * (u or 0/0) + math.floor((n or 0/0) / deep) * (colW + gap)
					local oy = ((cy or 0/0) + head or 0/0) + math.fmod((n or 0/0), deep) * rowH
					local h = rowH - 2 * (u or 0/0)
					if key == "botskill" then
						k:select("pick-botskill", ox, oy, colW, h, label, (if settings.skills and settings.skills ~= 0 and settings.skills ~= "" then shown else "OFF"), {enabled = host and (not not (settings.skills and settings.skills ~= 0 and settings.skills ~= ""))})
					elseif key == "map" then
						k:select("pick-map", ox, oy, colW, h, label, shown, {enabled = host})
					elseif key == "banGuns" or key == "banSkills" then
						k:select("pick-ban:" .. JS.str(key), ox, oy, colW, h, label, M.A:banShown(settings[key]), {enabled = host})
					else
						k:stepper("opt:" .. JS.str(oi), ox, oy, colW, h, label, shown, {enabled = host})
					end
				end)
		else
			M.drawSeatsTouch(nil, k, u, W, px, cy, pw, y + ph - 4 * (u or 0/0) - (cy or 0/0), colW, gap, host, teams)
		end
		-- your skill; ready / start; leave
		local by = y + ph + 4 * (u or 0/0)
		local info = M.A.SKILL_INFO:find(function(_, x) return x.key == M.N.skill end)
		local sk = (if JS.truthy(JS.S.includes((if settings.banSkills ~= nil then settings.banSkills else JS.arr({length = 0})), M.N.skill)) then "BANNED" else M.A:skillName(M.N.skill))
		local sw = math.floor(pw * 0.4)
		local lw = math.floor(pw * 0.2)
		local bx = px + sw + 6 * (u or 0/0)
		local bw = pw - sw - lw - 12 * (u or 0/0)
		local allReady = M.seated(nil):every(function(_, m) return m.ready end)
		k:select("pick-skill", px, by, sw, foot, "SKILL", (if settings.skills and settings.skills ~= 0 and settings.skills ~= "" then sk else "OFF"), {img = (if settings.skills and settings.skills ~= 0 and settings.skills ~= "" then info and info.img else nil)})
		if host then
			k:button("start", bx, by, bw, foot, (if allReady then "START" else "NOT ALL READY"), {kind = "primary", disabled = not allReady})
		elseif M.N.playing and M.N.out then
			k:button((if M.canJoin(nil) then "watch-join" else "watch-match"), bx, by, bw, foot, (if M.canJoin(nil) then "JOIN" else "WATCH THE MATCH"), {kind = "primary"})
		elseif (M.seatOf(nil, M_arena_net.myId(nil)) or 0/0) < 0 then
			k:button("ready", bx, by, bw, foot, "WATCHING", {disabled = true})
		else
			k:button("ready", bx, by, bw, foot, (if JS.truthy(me and me.ready) then "READY!" else "READY"), {kind = (if JS.truthy(me and me.ready) then "normal" else "primary"), selected = not not JS.truthy(me and me.ready)})
		end
		k:button("leave", px + pw - lw, by, lw, foot, "LEAVE", {kind = "danger"})
	end

	-- the eight places, four down each side
	M.drawSeatsTouch = function(self, k, u, W, px, y0, pw, h, colW, gap, host, teams)
		local watch = M.watchers(nil)
		local slotH = math.min(32 * (u or 0/0), ((h or 0/0) - 28 * (u or 0/0)) / 4)
		local mySide = (if (M.seatOf(nil, M_arena_net.myId(nil)) or 0/0) >= 0 then M.teamOf(nil, M.seatOf(nil, M_arena_net.myId(nil))) else -1)
		local sides = JS.arr({[0] = JS.arr({[0] = "BLUE TEAM", M_ui_kit.K.blue, "rgba(59, 120, 255, 0.25)", length = 3}), (JS.arr({[0] = "RED TEAM", M_ui_kit.K.red, "rgba(255, 90, 114, 0.22)", length = 3})), length = 2})
		if teams and teams ~= 0 and teams ~= "" then
			sides:forEach(function(_, _p1, t)
					local label, c, tint = _p1[0], _p1[1], _p1[2]
					local cx = ((px or 0/0) + 8 * (u or 0/0) or 0/0) + (t or 0/0) * (JS.add(colW, gap) or 0/0)
					local n = M.N.slots:filter(function(_, x, j) return M.teamOf(nil, j) == t and (x.k == "p" or x.k == "bot") end).length
					k:box(cx, y0, colW, 16 * (u or 0/0), tint, 4 * (u or 0/0))
					local lw = k:text(label, (cx or 0/0) + 6 * (u or 0/0), (y0 or 0/0) + 4.5 * (u or 0/0), {color = c})
					k:text(JS.str(n) .. "/4", JS.add((cx or 0/0) + 12 * (u or 0/0), lw), (y0 or 0/0) + 5.5 * (u or 0/0), {small = true, color = M_ui_kit.K.muted})
					if mySide == t then
						k:text("YOUR SIDE", (JS.add(cx, colW) or 0/0) - 6 * (u or 0/0), (y0 or 0/0) + 5.5 * (u or 0/0), {small = true, color = c, align = "right"})
					elseif M.N.slots:some(function(_, x, j) return M.teamOf(nil, j) == t and x.k == "open" end) then
						k:button("team:" .. JS.str(t), (JS.add(cx, colW) or 0/0) - 62 * (u or 0/0), y0, 62 * (u or 0/0), 16 * (u or 0/0), "JOIN", {size = 0.85})
					end
				end)
		else
			local n = M.N.slots:filter(function(_, x) return x.k == "p" or x.k == "bot" end).length
			k:box((px or 0/0) + 8 * (u or 0/0), y0, (pw or 0/0) - 16 * (u or 0/0), 16 * (u or 0/0), "rgba(255, 184, 74, 0.16)", 4 * (u or 0/0))
			local lw = k:text("FREE FOR ALL", (px or 0/0) + 14 * (u or 0/0), (y0 or 0/0) + 4.5 * (u or 0/0), {color = M_ui_kit.K.gold})
			k:text(JS.str(n) .. "/8", JS.add((px or 0/0) + 20 * (u or 0/0), lw), (y0 or 0/0) + 5.5 * (u or 0/0), {small = true, color = M_ui_kit.K.muted})
		end
		local cy = (y0 or 0/0) + 19 * (u or 0/0)
		do
			for i = 0, 7 do
				local c = math.floor(i / 4)
				local sx = ((px or 0/0) + 8 * (u or 0/0) or 0/0) + c * (JS.add(colW, gap) or 0/0)
				local sy = (cy or 0/0) + math.fmod(i, 4) * slotH
				local x = (if M.N.slots[i] ~= nil then M.N.slots[i] else {k = "closed"})
				local mine = x.k == "p" and x.id == M_arena_net.myId(nil)
				local sh = slotH - 3 * (u or 0/0)
				local side = (if teams and teams ~= 0 and teams ~= "" then (if c and c ~= 0 and c == c then M_ui_kit.K.red else M_ui_kit.K.blue) else nil)
				local isHost = x.k == "p" and (M.N.room and M.N.room.hostId) == x.id
				local person = (if x.k == "p" then M.N.members:find(function(_, o) return o.id == x.id end) else nil)
				k:box(sx, sy, colW, sh, (if mine then "rgba(255, 184, 74, 0.2)" else (if x.k == "closed" then "rgba(0, 0, 0, 0.25)" else M_ui_kit.K.tile)), 4 * (u or 0/0))
				k:box(sx, sy, 3 * (u or 0/0), sh, (if x.k == "p" or x.k == "bot" then side or (if mine then M_ui_kit.K.gold else M.LOOKS[i].color) else M_ui_kit.K.edge), u)
				-- the host's buttons, at the right (KICK and HOST ask SURE? first)
				local right = (JS.add(sx, colW) or 0/0) - 3 * (u or 0/0)
				local acts = (if not (host and host ~= 0 and host ~= "") then JS.arr({length = 0}) else (if x.k == "p" then (if isHost or M.N.playing then JS.arr({length = 0}) else JS.arr({[0] = JS.arr({[0] = "mkhost:" .. JS.str(i), "HOST", length = 2}), (JS.arr({[0] = "kick:" .. JS.str(i), "KICK", length = 2})), length = 2})) else (if x.k == "open" then JS.arr({[0] = JS.arr({[0] = "set:" .. JS.str(i) .. ":closed", "CLOSE", length = 2}), (JS.arr({[0] = "set:" .. JS.str(i) .. ":bot", "ADD BOT", length = 2})), length = 2}) else (if x.k == "closed" then JS.arr({[0] = JS.arr({[0] = "set:" .. JS.str(i) .. ":open", "OPEN", length = 2}), (JS.arr({[0] = "set:" .. JS.str(i) .. ":bot", "ADD BOT", length = 2})), length = 2}) else JS.arr({[0] = JS.arr({[0] = "set:" .. JS.str(i) .. ":closed", "CLOSE", length = 2}), (JS.arr({[0] = "set:" .. JS.str(i) .. ":open", "REMOVE", length = 2})), length = 2})))))
				for _, _v in JS.nextItem, acts, -1 do
					local id, label = _v[0], _v[1]
					local ask = x.k == "p" and M.asking(nil, id)
					local t = (if ask then "SURE?" else label)
					local bw = (k:width(t, {small = true, weight = 2}) or 0/0) + 13 * (u or 0/0)
					k:button(id, right - (bw or 0/0), (sy or 0/0) + 3 * (u or 0/0), bw, sh - 6 * (u or 0/0), t, {small = true, kind = (if ask or label == "KICK" then "danger" else "normal")})
					right = right - ((bw or 0/0) + 3 * (u or 0/0) or 0/0)
				end
				local tx = (sx or 0/0) + 8 * (u or 0/0)
				local room = right - (tx or 0/0) - 3 * (u or 0/0)
				local mid = (sy or 0/0) + (sh - 7 * (u or 0/0)) / 2
				if x.k == "p" then
					local tag = (if isHost then "HOST" else (if JS.truthy(person and person.ready) then "READY" else "NOT READY"))
					local nw = k:text((if person and person ~= 0 and person ~= "" then JS.add(G.hostClan:tag(person.id), person.name) else "..."), tx, ((sy or 0/0) + sh / 2 or 0/0) - 9.5 * (u or 0/0), {color = "#ffffff", max = room - (if isHost then 11 * (u or 0/0) else 0)})
					if isHost then
						M.drawCrown(nil, k, u, (JS.add(tx, nw) or 0/0) + 4 * (u or 0/0), ((sy or 0/0) + sh / 2 or 0/0) - 9.5 * (u or 0/0))
					end
					local gw = k:text(tag, tx, ((sy or 0/0) + sh / 2 or 0/0) + 2 * (u or 0/0), {small = true, weight = 2, color = (if isHost then M_ui_kit.K.gold else (if JS.truthy(person and person.ready) then M_ui_kit.K.green else M_ui_kit.K.red))})
					do
						local _t2 = k
						local _t1 = M.SKILLS:find(function(_, _p1)
							local s = _p1[0]
							return s == (person and person.skill)
						end)
						_t2:text((_t1 and _t1[1]) or "NO SKILL", (JS.add(tx, gw) or 0/0) + 6 * (u or 0/0), ((sy or 0/0) + sh / 2 or 0/0) + 2 * (u or 0/0), {small = true, color = M_ui_kit.K.teal, max = math.max((u or 0/0), room - (gw or 0/0) - 6 * (u or 0/0))})
					end
				else
					local bots = M.N.slots:slice(0, i):filter(function(_, o) return o.k == "bot" end).length
					k:text((if x.k == "bot" then "BOT " .. JS.str(M.BOT_NAMES[bots]) else (if x.k == "open" then (if host and host ~= 0 and host ~= "" or (mySide or 0/0) < 0 then "OPEN" else "OPEN - CLICK TO MOVE") else "CLOSED")), tx, mid, {color = (if x.k == "bot" then M_ui_kit.K.text else (if x.k == "open" then M_ui_kit.K.muted else M_ui_kit.K.faint)), max = room})
				end
				k:hit("slot:" .. JS.str(i), sx, sy, colW, sh)
			end
		end
		local line = (if watch.length and watch.length ~= 0 and watch.length == watch.length then "WATCHING: " .. JS.str(watch:map(function(_, m) return m.name end):join(", ")) else (if host and host ~= 0 and host ~= "" then "" else (if M.N.playing then "A MATCH IS GOING ON" else "WAITING FOR THE HOST TO START")))
		if line and line ~= "" then
			k:text(line, (W or 0/0) / 2, JS.add((cy or 0/0) + 4 * slotH, u), {small = true, color = M_ui_kit.K.muted, align = "center", max = (pw or 0/0) - 20 * (u or 0/0)})
		end
	end

	M.drawLobby = function(self, k, u, W, H)
		if k.touch and k.touch ~= 0 and k.touch ~= "" then
			return M.drawLobbyTouch(nil, k, u, W, H)
		end
		local L = M.N.lobby
		local list
		do
			local _t1 = L and L.list
			list = (if _t1 ~= nil then _t1 else JS.arr({length = 0}))
		end
		local pw = math.min((W or 0/0) - 16 * (u or 0/0), 440 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local y = 10 * (u or 0/0)
		k:text("FIND A ROOM", (W or 0/0) / 2, y, {size = 2, color = "#ffffff", align = "center"})
		y = y + 19 * (u or 0/0)
		local p = (if M.N.server and M.N.server ~= 0 and M.N.server ~= "" and M.N.server == M.N.server then M.N.pings[M.N.server.key] else M.N.server)
		do
			local _t2 = k
			local _t1 = L and L.online
			_t2:text(JS.str((if _t1 ~= nil then _t1 else 1)) .. " ONLINE      YOU: " .. JS.str(M.N.name), (W or 0/0) / 2, y, {small = true, color = "#dfe7fa", align = "center"})
		end
		y = y + 10 * (u or 0/0)
		local rowH = 13 * (u or 0/0)
		local rows = math.max(4, math.min(10, math.floor(((H or 0/0) - y - 26 * (u or 0/0) - 14 * (u or 0/0) - 46 * (u or 0/0)) / rowH)))
		local ph = 26 * (u or 0/0) + 12 * (u or 0/0) + rows * rowH
		local cy = k:panel(px, y, pw, ph, {title = "ROOMS", note = (if JS.len(list) and JS.len(list) ~= 0 and JS.len(list) ~= "" then JS.str(JS.len(list)) .. " ROOM" .. JS.str((if (JS.len(list) or 0/0) > 1 then "S" else "")) else "NONE YET")})
		-- REFRESH (it refreshes by itself too), and how long since word last came in
		local asking = (G.performance:now() or 0/0) - (M.N.listAsked or 0/0) < 500
		local ago = (if L and L ~= 0 and L ~= "" then math.floor(((G.performance:now() or 0/0) - (L.listAt or 0/0)) / 1000) else 0)
		k:button("refresh", px + pw - 58 * (u or 0/0), y + 3 * (u or 0/0), 52 * (u or 0/0), 11 * (u or 0/0), (if asking then "REFRESHING" else "REFRESH"), {small = true, disabled = asking})
		k:text((if ago < 1 then "UPDATED JUST NOW" else "UPDATED " .. JS.str(ago) .. "S AGO"), px + pw - 62 * (u or 0/0), y + 5 * (u or 0/0), {small = true, color = M_ui_kit.K.faint, align = "right"})
		local col = {no = px + 8 * (u or 0/0), name = px + 38 * (u or 0/0), mode = px + pw * 0.52, map = px + pw * 0.63, n = px + pw * 0.79, st = px + pw * 0.88}
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "no", "NO", length = 2}), JS.arr({[0] = "name", "ROOM NAME", length = 2}), JS.arr({[0] = "mode", "MODE", length = 2}), JS.arr({[0] = "map", "MAP", length = 2}), JS.arr({[0] = "n", "PLAYERS", length = 2}), (JS.arr({[0] = "st", "STATE", length = 2})), length = 6}), -1 do
			local key, label = _v[0], _v[1]
			k:text(label, col[key], cy, {small = true, color = M_ui_kit.K.faint})
		end
		local ry0 = (cy or 0/0) + 10 * (u or 0/0)
		do
			for i = 0, rows - 1e-9 do
				local r = list[i]
				local ry = (ry0 or 0/0) + i * rowH
				local id = (if r and r ~= 0 and r ~= "" then "room:" .. JS.str(r.host) else nil)
				k:rect(px + 4 * (u or 0/0), ry, pw - 8 * (u or 0/0), rowH - (u or 0/0), (if id and id ~= "" and k.hover == id then M_ui_kit.K.row else (if JS.truthy(math.fmod(i, 2)) then M_ui_kit.K.rowAlt else "rgba(0, 0, 0, 0.15)")))
				if not (r and r ~= 0 and r ~= "") then
					continue
				end
				local full = (r.n or 0/0) >= (r.max or 0/0)
				local shut = full
				local ty = (ry or 0/0) + 3 * (u or 0/0)
				k:text(JS.S.padStart(G.String(nil, i + 1), 3, "0"), col.no, ty, {color = M_ui_kit.K.faint})
				if r.lock and r.lock ~= 0 and r.lock ~= "" then
					M.drawLock(nil, k, u, (col.name or 0/0) - 10 * (u or 0/0), ty)
				end
				k:text(JS.S.slice(G.String(nil, r.name), 0, 20), col.name, ty, {color = (if k.hover == id then "#ffffff" else (if shut then M_ui_kit.K.muted else M_ui_kit.K.text))})
				do
					local _t2 = k
					local _t1 = M.MODE_NAME[r.mode]
					_t2:text((if _t1 ~= nil then _t1 else r.mode), col.mode, ty, {color = M_ui_kit.K.muted})
				end
				k:text(JS.S.slice(JS.S.toUpperCase(G.String(nil, r.map)), 0, 7), col.map, ty, {color = M_ui_kit.K.muted})
				k:text(JS.str(r.n) .. "/" .. JS.str(r.max) .. JS.str((if r.w and r.w ~= 0 and r.w ~= "" then " +" .. JS.str(r.w) else "")), col.n, ty, {color = (if full then M_ui_kit.K.red else M_ui_kit.K.green)})
				local st = (if k.hover == id and full then "WATCH" else (if k.hover == id then "JOIN" else (if r.playing and r.playing ~= 0 and r.playing ~= "" then "PLAYING" else (if full then "FULL" else "OPEN"))))
				k:text(st, col.st, ty, {color = (if st == "WATCH" then M_ui_kit.K.gold else (if st == "JOIN" then M_ui_kit.K.green else (if r.playing and r.playing ~= 0 and r.playing ~= "" then M_ui_kit.K.red else (if full then M_ui_kit.K.muted else M_ui_kit.K.teal))))})
				k:hit(id, px + 4 * (u or 0/0), ry, pw - 8 * (u or 0/0), rowH - (u or 0/0))
			end
		end
		if not (JS.len(list) and JS.len(list) ~= 0 and JS.len(list) ~= "") then
			k:text("NO ROOMS YET - MAKE THE FIRST ONE", (W or 0/0) / 2, (ry0 or 0/0) + rowH * 1.5, {small = true, color = M_ui_kit.K.muted, align = "center"})
		end
		y = y + (ph + 8 * (u or 0/0))
		local bw = math.floor((pw - 16 * (u or 0/0)) / 3)
		-- back out at the left (red), on at the right
		k:button("servers", px, y, bw, 18 * (u or 0/0), "BACK TO THE LOBBY", {kind = "danger"})
		k:button("quick", px + bw + 8 * (u or 0/0), y, bw, 18 * (u or 0/0), "QUICK JOIN")
		k:button("create", px + (bw + 8 * (u or 0/0)) * 2, y, bw, 18 * (u or 0/0), "CREATE ROOM", {kind = "primary"})
		k:hints("CLICK A ROOM  JOIN (FULL: WATCH)      R  REFRESH      C  CREATE      ENTER  QUICK JOIN      M  BACK")
		if M.N.creating and M.N.creating ~= 0 and M.N.creating ~= "" then
			M.drawCreateBox(nil, k, u, W, H)
		elseif M.N.joinAsk and M.N.joinAsk ~= 0 and M.N.joinAsk ~= "" then
			M.drawPassBox(nil, k, u, W, H)
		end
	end

	-- a little padlock (a room with a password), 7 font-pixels tall
	M.drawLock = function(self, k, u, x, y, c)
		if c == nil then
			c = M_ui_kit.K.gold
		end
		k:rect(JS.add(x, u), y, 4 * (u or 0/0), u, c)
		k:rect(JS.add(x, u), y, u, 3 * (u or 0/0), c)
		k:rect((x or 0/0) + 4 * (u or 0/0), y, u, 3 * (u or 0/0), c)
		k:rect(x, (y or 0/0) + 3 * (u or 0/0), 6 * (u or 0/0), 4 * (u or 0/0), c)
		k:rect((x or 0/0) + 2.5 * (u or 0/0), (y or 0/0) + 4 * (u or 0/0), u, 2 * (u or 0/0), M_ui_kit.K.ink)
	end

	-- a little crown (whose room it is), 7 font-pixels wide and tall
	M.drawCrown = function(self, k, u, x, y, c)
		if c == nil then
			c = M_ui_kit.K.gold
		end
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0, 1, 1, 3, length = 4}), JS.arr({[0] = 3, 0, 1, 3, length = 4}), JS.arr({[0] = 6, 1, 1, 3, length = 4}), JS.arr({[0] = 1, 3, 1, 2, length = 4}), JS.arr({[0] = 2, 2, 1, 3, length = 4}), JS.arr({[0] = 4, 2, 1, 3, length = 4}), JS.arr({[0] = 5, 3, 1, 2, length = 4}), (JS.arr({[0] = 0, 4, 7, 1, length = 4})), length = 8}), -1 do
			local dx, dy, w, h = _v[0], _v[1], _v[2], _v[3]
			k:rect((x or 0/0) + (dx or 0/0) * (u or 0/0), (y or 0/0) + (dy or 0/0) * (u or 0/0), (w or 0/0) * (u or 0/0), (h or 0/0) * (u or 0/0), c)
		end
		k:rect(x, (y or 0/0) + 6 * (u or 0/0), 7 * (u or 0/0), u, c)
		k:rect((x or 0/0) + 3 * (u or 0/0), (y or 0/0) + 4 * (u or 0/0), u, u, M_ui_kit.K.red)
	end

	-- a box over the lobby (only it can be clicked while it's up)
	M.dialog = function(self, k, u, W, H, title, h)
		k.hits = JS.arr({length = 0})
		k:shade(0.55)
		local pw = math.min((W or 0/0) - 16 * (u or 0/0), 260 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.floor((H or 0/0) / 2 - (h or 0/0) / 2 + 0.5)
		return {px = px, pw = pw, y = k:panel(px, py, pw, h, {title = title})}
	end

	M.drawCreateBox = function(self, k, u, W, H)
		local c = M.N.creating
		local px, pw, y
		do
			local _t1 = M.dialog(nil, k, u, W, H, "CREATE ROOM", 26 * (u or 0/0) + (if k.touch and k.touch ~= 0 and k.touch ~= "" then 102 else 94) * (u or 0/0))
			px = _t1.px
			pw = _t1.pw
			y = _t1.y
		end
		local cy = y
		k:text("ROOM NAME", (px or 0/0) + 8 * (u or 0/0), cy, {small = true, color = M_ui_kit.K.muted})
		M.field(nil, k, u, "crname", (px or 0/0) + 8 * (u or 0/0), (cy or 0/0) + 8 * (u or 0/0), (pw or 0/0) - 16 * (u or 0/0), 16 * (u or 0/0), c.name, M.N.edit == "crname")
		cy = (cy or 0/0) + 30 * (u or 0/0)
		k:text("PASSWORD (OPTIONAL)", (px or 0/0) + 8 * (u or 0/0), cy, {small = true, color = M_ui_kit.K.muted})
		M.field(nil, k, u, "crpass", (px or 0/0) + 8 * (u or 0/0), (cy or 0/0) + 8 * (u or 0/0), (pw or 0/0) - 16 * (u or 0/0), 16 * (u or 0/0), (if c.pass and c.pass ~= 0 and c.pass ~= "" and c.pass == c.pass then c.pass else (if M.N.edit == "crpass" then "" else "NONE")), M.N.edit == "crpass")
		k:text("LETTERS AND NUMBERS, 8 AT MOST - LEAVE IT EMPTY AND ANYONE CAN JOIN", (px or 0/0) + 8 * (u or 0/0), (cy or 0/0) + 27 * (u or 0/0), {small = true, color = M_ui_kit.K.faint, max = (pw or 0/0) - 16 * (u or 0/0)})
		cy = (cy or 0/0) + 40 * (u or 0/0)
		local bw = math.floor(((pw or 0/0) - 22 * (u or 0/0)) / 2)
		k:button("cr-go", (px or 0/0) + 8 * (u or 0/0), cy, bw, (if k.touch and k.touch ~= 0 and k.touch ~= "" then 26 else 18) * (u or 0/0), "CREATE", {kind = "primary"})
		k:button("cr-cancel", ((px or 0/0) + 14 * (u or 0/0) or 0/0) + bw, cy, bw, (if k.touch and k.touch ~= 0 and k.touch ~= "" then 26 else 18) * (u or 0/0), "CANCEL")
	end

	M.drawPassBox = function(self, k, u, W, H)
		local px, pw, y
		do
			local _t1 = M.dialog(nil, k, u, W, H, "PASSWORD", 26 * (u or 0/0) + (if k.touch and k.touch ~= 0 and k.touch ~= "" then 68 else 60) * (u or 0/0))
			px = _t1.px
			pw = _t1.pw
			y = _t1.y
		end
		k:text(JS.str(M.N.joinAsk.name) .. " HAS A PASSWORD", (W or 0/0) / 2, y, {small = true, color = M_ui_kit.K.text, align = "center"})
		M.field(nil, k, u, "jpass", (px or 0/0) + 8 * (u or 0/0), (y or 0/0) + 10 * (u or 0/0), (pw or 0/0) - 16 * (u or 0/0), 16 * (u or 0/0), M.N.joinPass, M.N.edit == "jpass")
		local bw = math.floor(((pw or 0/0) - 22 * (u or 0/0)) / 2)
		k:button("jp-go", (px or 0/0) + 8 * (u or 0/0), (y or 0/0) + 34 * (u or 0/0), bw, (if k.touch and k.touch ~= 0 and k.touch ~= "" then 26 else 18) * (u or 0/0), "JOIN", {kind = "primary"})
		k:button("jp-cancel", ((px or 0/0) + 14 * (u or 0/0) or 0/0) + bw, (y or 0/0) + 34 * (u or 0/0), bw, (if k.touch and k.touch ~= 0 and k.touch ~= "" then 26 else 18) * (u or 0/0), "CANCEL")
	end

	M.drawRoom = function(self, k, u, W, H)
		if k.touch and k.touch ~= 0 and k.touch ~= "" then
			return M.drawRoomTouch(nil, k, u, W, H)
		end
		local host = M.N.mode == "host"
		local me = M.N.members:find(function(_, m) return m.id == M_arena_net.myId(nil) end)
		local settings = (if host then M.A.settings else (if M.N.hostSettings ~= nil then M.N.hostSettings else M.A.settings))
		local teams = settings.mode == "teams"
		local pw = math.min((W or 0/0) - 16 * (u or 0/0), 440 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local gap = 4 * (u or 0/0)
		-- the room's name (the host can rename it), where, how it stands
		local y = 4 * (u or 0/0)
		if M.N.edit == "room" then
			M.field(nil, k, u, "room", (W or 0/0) / 2 - 110 * (u or 0/0), y, 220 * (u or 0/0), 18 * (u or 0/0), M.N.roomName, true)
		else
			k:text(M.N.roomName, (W or 0/0) / 2, y + 2 * (u or 0/0), {size = 2, color = "#ffffff", align = "center"})
			if host then
				k:hit("roomname", (W or 0/0) / 2 - 120 * (u or 0/0), y, 240 * (u or 0/0), 18 * (u or 0/0))
			end
		end
		y = y + (if (H or 0/0) < 300 * (u or 0/0) then 18 else 22) * (u or 0/0)
		if host then
			-- RENAME, and the password (or NONE) - click to set it
			local pass = M.N.edit == "pass"
			local bw = 92 * (u or 0/0)
			local pwid = 128 * (u or 0/0)
			local x0 = (W or 0/0) / 2 - (bw + 6 * (u or 0/0) + pwid) / 2
			k:button("rename", x0, y - (u or 0/0), bw, 12 * (u or 0/0), "RENAME ROOM", {size = 1})
			if pass then
				M.field(nil, k, u, "pass", x0 + bw + 6 * (u or 0/0), y - (u or 0/0), pwid, 12 * (u or 0/0), M.N.pass, true)
			else
				k:button("roompass", x0 + bw + 6 * (u or 0/0), y - (u or 0/0), pwid, 12 * (u or 0/0), (if M.N.pass and M.N.pass ~= "" then "PASSWORD: " .. JS.str(M.N.pass) else "PASSWORD: NONE"), {size = 1, selected = not not (M.N.pass and M.N.pass ~= "")})
				if M.N.pass and M.N.pass ~= "" then
					M.drawLock(nil, k, u, x0 + bw + 10 * (u or 0/0), y + 2 * (u or 0/0))
				end
			end
			y = y + 14 * (u or 0/0)
		else
			local status = JS.str((if M.N.locked and M.N.locked ~= 0 and M.N.locked ~= "" then "LOCKED ROOM   -   " else "")) .. JS.str((if M.N.playing then "A MATCH IS GOING ON" else "WAITING FOR THE HOST TO START")) .. JS.str((if JS.truthy(M.N.room and M.N.room.ping) then "   -   PING " .. JS.str(M.N.room.ping) .. " MS" else ""))
			k:text(status, (W or 0/0) / 2, y, {small = true, color = "#dfe7fa", align = "center"})
			y = y + 10 * (u or 0/0)
		end
		-- the slots: two columns of four (BLUE and RED, in TEAMS)
		local colW = math.floor((pw - 16 * (u or 0/0) - gap) / 2)
		local playing = M.N.slots:filter(function(_, x) return x.k == "p" end).length
		local watch = M.watchers(nil)
		-- (the settings' rows squeezed a little when the screen's too short for it all - the buttons at the foot stay on it)
		local opts = M.A.OPTIONS:map(function(_, o, i) return JS.arr({[0] = o, i, length = 2}) end):filter(function(_, _p1)
				local o = _p1[0]
				return o[0] ~= "bots" and o[0] ~= "myskill" and o[0] ~= "skin"
			end)
		local rows = math.ceil((JS.len(opts) or 0/0) / 2)
		local need = function(_, rh, sh)
				return y + 26 * (u or 0/0) + 16 * (u or 0/0) + 4 * (sh or 0/0) + (if watch.length and watch.length ~= 0 and watch.length == watch.length then 10 * (u or 0/0) else 0) + gap + 26 * (u or 0/0) + rows * (rh or 0/0) + gap + 18 * (u or 0/0) + 12 * (u or 0/0)
			end
		local slotH = 18 * (u or 0/0)
		local rowH = 10 * (u or 0/0)
		while (need(nil, rowH, slotH) or 0/0) > (H or 0/0) and rowH > 8 * (u or 0/0) do
			rowH = rowH - (u or 0/0)
		end
		while (need(nil, rowH, slotH) or 0/0) > (H or 0/0) and slotH > 16 * (u or 0/0) do
			slotH = slotH - (u or 0/0)
		end
		local sh = 26 * (u or 0/0) + 16 * (u or 0/0) + 4 * slotH + (if watch.length and watch.length ~= 0 and watch.length == watch.length then 10 * (u or 0/0) else 0)
		local cy = k:panel(px, y, pw, sh, {title = (if teams then "TEAMS" else "PLAYERS"), note = JS.str(playing) .. " / " .. JS.str(M.roomSize(nil)) .. " PLAYERS" .. JS.str((if host then "   -   CLICK A SLOT BUTTON TO OPEN, CLOSE OR ADD A BOT" else ""))})
		if teams then
			-- each side's banner: its name, how many, a button to go over to it
			local mySide = (if (M.seatOf(nil, M_arena_net.myId(nil)) or 0/0) >= 0 then M.teamOf(nil, M.seatOf(nil, M_arena_net.myId(nil))) else -1)
			;(JS.arr({[0] = JS.arr({[0] = "BLUE TEAM", M_ui_kit.K.blue, "rgba(106, 216, 255, ", length = 3}), (JS.arr({[0] = "RED TEAM", M_ui_kit.K.red, "rgba(255, 106, 90, ", length = 3})), length = 2})):forEach(function(_, _p1, t)
					local label, c, tint = _p1[0], _p1[1], _p1[2]
					local cx = px + 8 * (u or 0/0) + (t or 0/0) * (colW + gap)
					local n = M.N.slots:filter(function(_, x, j) return M.teamOf(nil, j) == t and (x.k == "p" or x.k == "bot") end).length
					k:rect(cx, cy, colW, 13 * (u or 0/0), JS.str(tint) .. "0.22)")
					k:rect(cx, cy, colW, u, c)
					k:rect(cx - (u or 0/0), (cy or 0/0) + 14 * (u or 0/0), colW + 2 * (u or 0/0), 4 * slotH, JS.str(tint) .. "0.06)")
					local lw = k:text(label, cx + 5 * (u or 0/0), (cy or 0/0) + 3 * (u or 0/0), {color = c})
					k:text(JS.str(n) .. "/4", (cx + 5 * (u or 0/0) + (lw or 0/0) or 0/0) + 6 * (u or 0/0), (cy or 0/0) + 4 * (u or 0/0), {small = true, color = M_ui_kit.K.muted})
					if mySide == t then
						k:text("YOUR SIDE", cx + colW - 5 * (u or 0/0), (cy or 0/0) + 4 * (u or 0/0), {small = true, color = c, align = "right"})
					elseif M.N.slots:some(function(_, x, j) return M.teamOf(nil, j) == t and x.k == "open" end) then
						k:button("team:" .. JS.str(t), cx + colW - 52 * (u or 0/0), (cy or 0/0) + 2 * (u or 0/0), 50 * (u or 0/0), 9 * (u or 0/0), "JOIN", {size = 1})
					end
				end)
			cy = (cy or 0/0) + 16 * (u or 0/0)
		else
			-- FREE FOR ALL: the same row, one banner across both columns
			local bw = pw - 16 * (u or 0/0)
			local playing = M.N.slots:filter(function(_, x) return x.k == "p" or x.k == "bot" end).length
			k:rect(px + 8 * (u or 0/0), cy, bw, 13 * (u or 0/0), "rgba(255, 210, 90, 0.14)")
			k:rect(px + 8 * (u or 0/0), cy, bw, u, M_ui_kit.K.gold)
			local lw = k:text("FREE FOR ALL", px + 13 * (u or 0/0), (cy or 0/0) + 3 * (u or 0/0), {color = M_ui_kit.K.gold})
			k:text(JS.str(playing) .. "/8", (px + 13 * (u or 0/0) + (lw or 0/0) or 0/0) + 6 * (u or 0/0), (cy or 0/0) + 4 * (u or 0/0), {small = true, color = M_ui_kit.K.muted})
			k:text("EVERYONE FOR THEMSELVES", px + 8 * (u or 0/0) + bw - 5 * (u or 0/0), (cy or 0/0) + 4 * (u or 0/0), {small = true, color = M_ui_kit.K.muted, align = "right"})
			cy = (cy or 0/0) + 16 * (u or 0/0)
		end
		do
			for i = 0, 7 do
				local c = math.floor(i / 4)
				local r = math.fmod(i, 4)
				local sx = px + 8 * (u or 0/0) + c * (colW + gap)
				local sy = (cy or 0/0) + r * slotH
				local x = (if M.N.slots[i] ~= nil then M.N.slots[i] else {k = "closed"})
				local id = "slot:" .. JS.str(i)
				local mine = x.k == "p" and x.id == M_arena_net.myId(nil)
				local hot = x.k == "open" and k.hover == id
				local h = slotH - 3 * (u or 0/0)
				k:rect(sx, sy, colW, h, (if mine then "rgba(255, 210, 90, 0.16)" else (if hot then "rgba(126, 240, 224, 0.12)" else (if x.k == "closed" then "rgba(0, 0, 0, 0.35)" else "rgba(255, 255, 255, 0.04)"))))
				local side = (if teams then (if JS.truthy(M.teamOf(nil, i)) then M_ui_kit.K.red else M_ui_kit.K.blue) else nil)
				k:rect(sx, sy, 2 * (u or 0/0), h, (if x.k == "p" or x.k == "bot" then side or (if mine then M_ui_kit.K.gold else M.LOOKS[i].color) else (if hot then M_ui_kit.K.teal else (if side and side ~= "" then JS.str(side) .. "55" else M_ui_kit.K.edge))))
				if mine then
					k:rect(sx + colW - (u or 0/0), sy, u, h, M_ui_kit.K.gold)
				end
				k:text(i + 1, sx + 6 * (u or 0/0), (sy or 0/0) + 4 * (u or 0/0), {small = true, color = M_ui_kit.K.faint})
				if x.k == "p" then
					local m = M.N.members:find(function(_, o) return o.id == x.id end)
					local isHost = (M.N.room and M.N.room.hostId) == x.id
					local nw = k:text((if m and m ~= 0 and m ~= "" then JS.add(G.hostClan:tag(m.id), m.name) else "..."), sx + 14 * (u or 0/0), (sy or 0/0) + 1.5 * (u or 0/0), {color = "#ffffff", size = 0.85, max = colW - (if host and not isHost and not M.N.playing then 120 else 74) * (u or 0/0)})
					if isHost then
						M.drawCrown(nil, k, u, (sx + 14 * (u or 0/0) + (nw or 0/0) or 0/0) + 4 * (u or 0/0), (sy or 0/0) + 2 * (u or 0/0))
					end
					do
						local _t2 = k
						local _t1 = M.SKILLS:find(function(_, _p1)
							local s = _p1[0]
							return s == (m and m.skill)
						end)
						_t2:text((_t1 and _t1[1]) or "NO SKILL", sx + 14 * (u or 0/0), (sy or 0/0) + 9 * (u or 0/0), {small = true, color = M_ui_kit.K.teal})
					end
					local tag = (if isHost then "HOST" else (if JS.truthy(m and m.ready) then "READY" else "NOT READY"))
					local tx = sx + colW - 5 * (u or 0/0)
					-- the host's buttons on everyone else's slot: KICK, MAKE HOST (each asks SURE? first)
					if host and not isHost and not M.N.playing then
						for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "mkhost", "HOST", length = 2}), (JS.arr({[0] = "kick", "KICK", length = 2})), length = 2}), -1 do
							local act, label = _v[0], _v[1]
							local bid = JS.str(act) .. ":" .. JS.str(i)
							local ask = M.asking(nil, bid)
							local t = (if ask then "SURE?" else label)
							local bw = (k:width(t, {small = true}) or 0/0) + 10 * (u or 0/0)
							tx = tx - (bw or 0/0)
							k:button(bid, tx + 3 * (u or 0/0), (sy or 0/0) + 3 * (u or 0/0), (bw or 0/0) - 2 * (u or 0/0), h - 6 * (u or 0/0), t, {kind = (if act == "kick" or ask then "danger" else "normal"), small = true})
							tx = tx - 2 * (u or 0/0)
						end
						tx = tx - 3 * (u or 0/0)
					end
					k:text(tag, tx, (sy or 0/0) + 4 * (u or 0/0), {color = (if isHost then M_ui_kit.K.gold else (if JS.truthy(m and m.ready) then M_ui_kit.K.green else M_ui_kit.K.red)), align = "right", small = (host and (not isHost)) and (not M.N.playing)})
				else
					local bots = M.N.slots:slice(0, i):filter(function(_, o) return o.k == "bot" end).length
					local label = (if x.k == "bot" then "BOT  " .. JS.str(M.BOT_NAMES[bots]) else (if x.k == "open" then (if hot then "CLICK TO MOVE HERE" else "OPEN") else "CLOSED"))
					k:text(label, sx + 14 * (u or 0/0), (sy or 0/0) + 4 * (u or 0/0), {color = (if x.k == "bot" then M_ui_kit.K.text else (if x.k == "open" then (if hot then M_ui_kit.K.teal else M_ui_kit.K.muted) else M_ui_kit.K.faint))})
					if host then
						-- two buttons: what else the slot can be
						local acts = (if x.k == "open" then JS.arr({[0] = JS.arr({[0] = "bot", "ADD BOT", length = 2}), (JS.arr({[0] = "closed", "CLOSE", length = 2})), length = 2}) else (if x.k == "closed" then JS.arr({[0] = JS.arr({[0] = "bot", "ADD BOT", length = 2}), (JS.arr({[0] = "open", "OPEN", length = 2})), length = 2}) else JS.arr({[0] = JS.arr({[0] = "open", "REMOVE", length = 2}), (JS.arr({[0] = "closed", "CLOSE", length = 2})), length = 2})))
						local bx = sx + colW - 2 * (u or 0/0)
						for _, _v in JS.nextItem, acts:reverse(), -1 do
							local kind, label = _v[0], _v[1]
							local bw = (k:width(label, {small = true}) or 0/0) + 10 * (u or 0/0)
							bx = bx - (bw or 0/0)
							k:button("set:" .. JS.str(i) .. ":" .. JS.str(kind), bx, (sy or 0/0) + 3 * (u or 0/0), bw, h - 6 * (u or 0/0), label, {small = true})
							bx = bx - 3 * (u or 0/0)
						end
					end
				end
				k:hit(id, sx, sy, colW, h)
			end
		end
		if watch.length and watch.length ~= 0 and watch.length == watch.length then
			k:text("WATCHING (" .. JS.str(watch.length) .. "): " .. JS.str(watch:map(function(_, m) return m.name end):join(", ")) .. "  -  THEY GET A SLOT WHEN ONE IS OPEN", px + 10 * (u or 0/0), ((cy or 0/0) + 4 * slotH or 0/0) + 2 * (u or 0/0), {small = true, color = M_ui_kit.K.muted})
		end
		y = y + (sh + gap)
		-- the room's settings, in two columns (the host changes them)
		local oh = 26 * (u or 0/0) + rows * rowH
		cy = k:panel(px, y, pw, oh, {title = "ROOM SETTINGS", note = (if host then "CLICK A SIDE TO CHANGE" else "THE HOST SETS THESE")})
		opts:forEach(function(_, _p1, n)
				local _t1 = _p1[0]
				local key, label, vals = _t1[0], _t1[1], _t1[2]
				local oi = _p1[1]
				local c = math.floor((n or 0/0) / rows)
				local r = math.fmod((n or 0/0), rows)
				local shown
				do
					local _t2 = vals:find(function(_, _p1)
						local v = _p1[0]
						return v == settings[key]
					end)
					local _t3 = _t2 and _t2[1]
					shown = (if _t3 ~= nil then _t3 else "?")
				end
				local ox = px + 8 * (u or 0/0) + c * (colW + gap)
				local oy = (cy or 0/0) + r * rowH
				if key == "botskill" then
					k:select("pick-botskill", ox, oy, colW, rowH - (u or 0/0), label, (if settings.skills and settings.skills ~= 0 and settings.skills ~= "" then shown else "OFF"), {enabled = host and (not not (settings.skills and settings.skills ~= 0 and settings.skills ~= ""))})
				elseif key == "map" then
					k:select("pick-map", ox, oy, colW, rowH - (u or 0/0), label, shown, {enabled = host})
				elseif key == "banGuns" or key == "banSkills" then
					k:select("pick-ban:" .. JS.str(key), ox, oy, colW, rowH - (u or 0/0), label, M.A:banShown(settings[key]), {enabled = host})
				else
					k:stepper("opt:" .. JS.str(oi), ox, oy, colW, rowH - (u or 0/0), label, shown, {enabled = host})
				end
			end)
		y = y + (oh + gap)
		-- your skill; ready / start; leave
		local sk = (if JS.truthy(JS.S.includes((if settings.banSkills ~= nil then settings.banSkills else JS.arr({length = 0})), M.N.skill)) then "BANNED - PICK ANOTHER" else M.A:skillName(M.N.skill))
		local info = M.A.SKILL_INFO:find(function(_, x) return x.key == M.N.skill end)
		k:select("pick-skill", px, y, colW + 8 * (u or 0/0), 18 * (u or 0/0), "YOUR SKILL", (if settings.skills and settings.skills ~= 0 and settings.skills ~= "" then sk else "SKILLS OFF"), {img = (if settings.skills and settings.skills ~= 0 and settings.skills ~= "" then info and info.img else nil)})
		local rx = px + colW + 8 * (u or 0/0) + gap
		local rw = pw - (colW + 8 * (u or 0/0) + gap)
		local allReady = M.seated(nil):every(function(_, m) return m.ready end)
		local bw = math.floor(rw * 0.64 + 0.5)
		if host then
			k:button("start", rx, y, bw, 18 * (u or 0/0), (if allReady then "START" else "NOT ALL READY"), {kind = "primary", disabled = not allReady})
		elseif M.N.playing and M.N.out then
			if M.canJoin(nil) then
				k:button("watch-join", rx, y, bw, 18 * (u or 0/0), "JOIN", {kind = "primary"})
			else
				k:button("watch-match", rx, y, bw, 18 * (u or 0/0), "WATCH THE MATCH", {kind = "primary"})
			end
		elseif (M.seatOf(nil, M_arena_net.myId(nil)) or 0/0) < 0 then
			k:button("ready", rx, y, bw, 18 * (u or 0/0), "WATCHING", {disabled = true})
		else
			k:button("ready", rx, y, bw, 18 * (u or 0/0), (if JS.truthy(me and me.ready) then "READY!" else "READY"), {kind = (if JS.truthy(me and me.ready) then "normal" else "primary"), selected = not not JS.truthy(me and me.ready)})
		end
		k:button("leave", rx + bw + 6 * (u or 0/0), y, rw - bw - 6 * (u or 0/0), 18 * (u or 0/0), "LEAVE", {kind = "danger"})
		k:hints((if host then "CLICK AN OPEN SLOT  MOVE THERE      KICK / HOST  CLICK TWICE      ENTER  START      M  LEAVE" else (if M.N.playing and M.N.out then (if M.canJoin(nil) then "A MATCH IS GOING ON - JOIN: WATCH UNTIL THE ROUND ENDS, THEN PLAY      M  LEAVE" else "THE ROOM IS FULL - WATCH THE MATCH, OR WAIT FOR THE NEXT ONE      M  LEAVE") else "CLICK AN OPEN SLOT  MOVE THERE      ENTER  READY      Q  SKILL      M  LEAVE")))
	end

	-- In a game, over the HUD: the ping, what's happening, and the menu (M).
	M.drawNetOverlay = function(self, ctx, u, W, H)
		local k = M.A.kit
		if M.N.mode == "client" and JS.truthy(M.N.room and M.N.room.ping) then
			k:text("PING " .. JS.str(M.N.room.ping) .. " MS", 6 * (u or 0/0), (H or 0/0) - 10 * (u or 0/0), {small = true, color = (if (M.N.room.ping or 0/0) > 120 then M_ui_kit.K.red else M_ui_kit.K.faint)})
		end
		if M.N.mode == "client" and not M.N.gotSnap then
			k:text("WAITING FOR THE HOST...", (W or 0/0) / 2, (H or 0/0) * 0.5, {color = M_ui_kit.K.teal, align = "center"})
		end
		if M.N.watching and M.N.gotSnap and M.A.state ~= "match" and M.A.player and M.A.player ~= 0 and M.A.player ~= "" then
			local f = M.A.player
			local name = "WATCHING  " .. JS.str(f.name)
			local w = math.max((k:width(name) or 0/0), (k:width("A / D  OR  CLICK  -  SWITCH PLAYER", {small = true}) or 0/0)) + 20 * (u or 0/0)
			local bx = (W or 0/0) / 2 - w / 2
			local by = (H or 0/0) - 30 * (u or 0/0)
			k:box(bx, by, w, 22 * (u or 0/0), "rgba(10, 14, 30, 0.62)", 8 * (u or 0/0), M.A:tagColor(f), u)
			k:text(name, (W or 0/0) / 2, by + 4 * (u or 0/0), {color = M.A:tagColor(f), align = "center"})
			k:text("A / D  OR  CLICK  -  SWITCH PLAYER", (W or 0/0) / 2, by + 14 * (u or 0/0), {small = true, color = M_ui_kit.K.muted, align = "center"})
			-- a place to play from the next round: JOIN (taken: waiting for it)
			if (M.seatOf(nil, M_arena_net.myId(nil)) or 0/0) >= 0 then
				k:text("YOU PLAY FROM THE NEXT ROUND", (W or 0/0) / 2, by - 12 * (u or 0/0), {color = M_ui_kit.K.green, align = "center"})
			elseif M.N.slots:some(function(_, x) return x.k == "open" end) then
				k:button("net-join", (W or 0/0) / 2 - 40 * (u or 0/0), by - 22 * (u or 0/0), 80 * (u or 0/0), 18 * (u or 0/0), "JOIN", {kind = "primary"})
			end
		end
		if M.N.back and M.N.back ~= 0 and M.N.back ~= "" then
			k:text(M.N.busy, (W or 0/0) / 2, (H or 0/0) * 0.5, {color = M_ui_kit.K.teal, align = "center"})
		end
		if M.N.hud and M.N.hud ~= 0 and M.N.hud ~= "" then
			local t = M.N.stats
			local lines = JS.arr({[0] = "OUT " .. JS.str((if t.outMsgs ~= nil then t.outMsgs else 0)) .. "/S " .. JS.str((if t.outKB ~= nil then t.outKB else 0)) .. "KB  IN " .. JS.str((if t.inMsgs ~= nil then t.inMsgs else 0)) .. "/S " .. JS.str((if t.inKB ~= nil then t.inKB else 0)) .. "KB", ((if M.N.mode == "client" then "ROBLOX" .. "  HOST " .. JS.str((if t.rtt ~= nil then t.rtt else 0)) .. "MS  BEHIND " .. JS.str((if t.behindMs ~= nil then t.behindMs else 0)) .. "MS  JITTER " .. JS.str((if t.jitterMs ~= nil then t.jitterMs else 0)) .. "MS  UNHEARD " .. JS.str((if t.waiting ~= nil then t.waiting else 0)) .. "  FIX " .. JS.str((if t.fixPx ~= nil then t.fixPx else 0)) .. "PX" else "HOST  DIRECT " .. JS.str((if t.direct ~= nil then t.direct else "0/0")))), length = 2})
			lines:forEach(function(_, l, i) return k:text(l, 6 * (u or 0/0), (H or 0/0) - (22 + (i or 0/0) * 10) * (u or 0/0), {small = true, color = M_ui_kit.K.teal}) end)
		end
		if (M.N.msgT or 0/0) > 0 then
			k:toast(M.N.msg)
		end
		if not M.N.menu then
			return
		end
		k:big(function(_, b) return M.drawNetMenu(nil, k, b, W, H) end)
	end

	M.drawNetMenu = function(self, k, u, W, H)
		k:shade(0.65)
		local bh = (if k.touch and k.touch ~= 0 and k.touch ~= "" then 25 else 18) * (u or 0/0)
		local host = M.N.mode == "host"
		local reset = M.canReset(nil)
		local pw = (if k.touch and k.touch ~= 0 and k.touch ~= "" then 280 else 220) * (u or 0/0)
		local ph = 26 * (u or 0/0) + 16 * (u or 0/0) + (if reset and reset ~= 0 and reset ~= "" then 5 else 4) * (bh + 5 * (u or 0/0)) + 10 * (u or 0/0)
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.floor((H or 0/0) / 2 - ph / 2 + 0.5)
		local y = k:panel(px, py, pw, ph, {title = JS.S.slice(M.N.roomName, 0, 20)})
		k:text("THE GAME GOES ON WHILE THIS IS OPEN", (W or 0/0) / 2, y, {small = true, color = M_ui_kit.K.muted, align = "center"})
		y = (y or 0/0) + 14 * (u or 0/0)
		k:button("net-resume", px + 8 * (u or 0/0), y, pw - 16 * (u or 0/0), bh, "BACK TO THE GAME", {kind = "primary"})
		y = (y or 0/0) + (bh + 5 * (u or 0/0))
		if reset and reset ~= 0 and reset ~= "" then
			k:button("net-kill", px + 8 * (u or 0/0), y, pw - 16 * (u or 0/0), bh, "RESET CHARACTER (DIE) - K")
			y = (y or 0/0) + (bh + 5 * (u or 0/0))
		end
		k:button("net-sound", px + 8 * (u or 0/0), y, pw - 16 * (u or 0/0), bh, "SOUND")
		y = (y or 0/0) + (bh + 5 * (u or 0/0))
		k:button("net-room", px + 8 * (u or 0/0), y, pw - 16 * (u or 0/0), bh, (if host then "END THE MATCH - ALL TO THE ROOM" else "BACK TO THE ROOM"))
		y = (y or 0/0) + (bh + 5 * (u or 0/0))
		local ask = M.asking(nil, "net-leave")
		k:button("net-leave", px + 8 * (u or 0/0), y, pw - 16 * (u or 0/0), bh, (if host then (if ask then "SURE? CLICK AGAIN TO CLOSE IT" else "CLOSE THE ROOM") else "LEAVE THE ROOM"), {kind = "danger"})
		y = (y or 0/0) + (bh + 3 * (u or 0/0))
		k:text((if host then "CLOSING THE ROOM SENDS EVERYONE BACK TO THE LOBBY" else "BACK TO THE ROOM: OUT FOR NOW - JOIN AGAIN FROM THERE"), (W or 0/0) / 2, y, {small = true, color = M_ui_kit.K.faint, align = "center"})
	end
end
local function run()
	M.val = function(_, v) return (if v == G.hostNull then nil else v) end
	-- (settings that can be null: '-' on the way)
	M.CAN_BE_NULL = JS.arr({[0] = "myskill", "botskill", length = 2})
	M.packed = function(_, s)
			local o = JS.assign({}, s)
			for _, k in JS.nextItem, M.CAN_BE_NULL, -1 do
				if o[k] == nil or o[k] == nil then
					o[k] = "-"
				end
			end
			return o
		end
	M.unpacked = function(_, s)
			local o = JS.assign({}, s)
			for _, k in JS.nextItem, M.CAN_BE_NULL, -1 do
				if o[k] == "-" then
					o[k] = nil
				end
			end
			return o
		end
	M.takeSettings = function(_, s)
			local o = M.unpacked(nil, s)
			for _, k in JS.nextItem, M.CAN_BE_NULL, -1 do
				M.A.settings[k] = nil
			end
			G.Object:assign(M.A.settings, o)
		end
	M.A = nil
	M.STEP = 0.016666666666666666
	M.CTL_STALE = 0.35
	M.MAX_REWIND = 0.25
	M.MAX_BANK = 1.6
	M.MAX_PENDING = 120
	-- (a full room says less, often: Photon asks for under 500 messages a second in a room, in and out)
	M.snapEvery = function(_) return (if M.N.members.length > 4 then 0.03333333333333333 else 0.016666666666666666) end
	M.ctlEvery = function(_)
			local _t2
			if M.N.room then
				local _t1 = M.N.room.links:get(M.N.room.hostId)
				_t2 = _t1 and _t1.open
			end
			return (if _t2 and _t2 ~= 0 and _t2 ~= "" then 0.016666666666666666 else (if M.N.members.length > 4 then 0.03333333333333333 else 0.016666666666666666))
		end
	-- A room's 8 slots, in two columns of 4 (in TEAMS: the left BLUE, the right RED). Each is open
	-- (anyone joining takes the first), closed (not there), a bot, or a player.
	M.SLOTS = 8
	M.LOOKS = JS.arr({[0] = JS.ordered({color = "#e8e2d0", hue = 0, sat = 1}, {"color", "hue", "sat"}), JS.ordered({color = "#ff6a5a", hue = 150, sat = 1.3}, {"color", "hue", "sat"}), JS.ordered({color = "#6ad8ff", hue = 210, sat = 1.2}, {"color", "hue", "sat"}), JS.ordered({color = "#c8ff5a", hue = 290, sat = 1.1}, {"color", "hue", "sat"}), JS.ordered({color = "#ffb84a", hue = 40, sat = 1.2}, {"color", "hue", "sat"}), JS.ordered({color = "#e07aff", hue = 250, sat = 1.3}, {"color", "hue", "sat"}), JS.ordered({color = "#7affc8", hue = 100, sat = 1.2}, {"color", "hue", "sat"}), (JS.ordered({color = "#ff9ad8", hue = 320, sat = 1.2}, {"color", "hue", "sat"})), length = 8})
	M.BOT_NAMES = JS.arr({[0] = "VEX", "KORA", "DUKE", "ROOK", "NYX", "ZED", "IVO", "MOX", length = 8})
	M.BOT_SKINS = JS.arr({[0] = "raven", "mint", "blaze", "rook", "punk", "drift", "haze", "ace", length = 8})
	M.DELAY_MIN = 0.025
	M.DELAY_MAX = 0.3
	M.teamOf = function(_, i) return (if (i or 0/0) < 4 then 0 else 1) end
	M.TEAM_LOOKS = JS.arr({[0] = JS.ordered({color = "#6ad8ff", hue = 210, sat = 1.2, teamHue = 215}, {"color", "hue", "sat", "teamHue"}), (JS.ordered({color = "#ff6a5a", hue = 8, sat = 1.7, teamHue = 356}, {"color", "hue", "sat", "teamHue"})), length = 2})
	M.MAX_WATCH = 8
	M.SEAT_HOLD = 20
	M.LEFT_SHOW = 1.2
	M.SKILLS = JS.arr({[0] = JS.arr({[0] = "grapple", "GRAPPLE", length = 2}), JS.arr({[0] = "cloak", "CLOAK", length = 2}), JS.arr({[0] = "decoy", "SHADOW CLONE", length = 2}), JS.arr({[0] = "archery", "ARCHERY", length = 2}), JS.arr({[0] = "murasaki", "MURASAKI", length = 2}), JS.arr({[0] = "blaze", "FLAME FIST", length = 2}), JS.arr({[0] = "galaxy", "GALAXY", length = 2}), JS.arr({[0] = "demon", "FLYING SWORDS", length = 2}), JS.arr({[0] = "lock", "TARGET LOCK", length = 2}), JS.arr({[0] = "shield", "BLUE SHIELD", length = 2}), JS.arr({[0] = "cards", "BUFF CARDS", length = 2}), JS.arr({[0] = "hack", "HACK", length = 2}), JS.arr({[0] = "sande", "SANDEVISTAN", length = 2}), JS.arr({[0] = "vampire", "VAMPIRE", length = 2}), JS.arr({[0] = "deflect", "DEFLECT", length = 2}), JS.arr({[0] = "chidori", "CHIDORI", length = 2}), JS.arr({[0] = "octo", "OCTO ARMS", length = 2}), JS.arr({[0] = "steal", "SKILL THIEF", length = 2}), JS.arr({[0] = "jumper", "JUMPER", length = 2}), JS.arr({[0] = "fang", "GOLDEN FANGS", length = 2}), JS.arr({[0] = "aurum", "AURUM", length = 2}), JS.arr({[0] = "reap", "SHADOW KILL", length = 2}), JS.arr({[0] = "ea", "ENUMA ELISH", length = 2}), JS.arr({[0] = "excal", "EXCALIBUR", length = 2}), JS.arr({[0] = "judge", "JUDGEMENT CUT", length = 2}), JS.arr({[0] = "adapt", "ADAPTATION", length = 2}), JS.arr({[0] = "roar", "ROAR", length = 2}), JS.arr({[0] = "truck", "ICE TRUCK", length = 2}), JS.arr({[0] = "guanyin", "100-TYPE GUANYIN", length = 2}), (JS.arr({[0] = nil, "NO SKILL", length = 2})), length = 30})
	M.N = JS.ordered({
			name = "",
			skill = "grapple",
			edit = nil,
			draft = "",
			server = nil,
			lobby = nil,
			room = nil,
			mode = nil,
			roomName = "",
			made = 0,
			members = JS.arr({length = 0}),
			slots = JS.arr({length = 0}),
			playing = false,
			msg = "",
			msgT = 0,
			busy = "",
			sel = -1,
			pings = {},
			pingT = 0,
			watching = false,
			match = nil,
			deadT = 0,
			pass = "",
			creating = nil,
			joinAsk = nil,
			joinPass = "",
			confirm = nil,
			banned = G.Map.new(),
			out = false,
			offset = nil,
			heirPass = "",
			heirSent = nil,
			back = nil,
			gap = 0.03333333333333333,
			jit = 0,
			delay = nil,
			statN = {t = 0},
			stats = {},
			ctl = G.Map.new(),
			sendT = 0,
			snaps = JS.arr({length = 0}),
			gotSnap = false,
			menu = false,
			saved = nil,
			fighters = G.Map.new(),
			props = G.Map.new(),
			nextNid = 100,
			propIds = 0,
			benched = G.Map.new(),
			joiners = G.Set.new(),
			listAsked = 0,
			sent = G.WeakMap.new(),
			listSent = {},
			hdrSent = {},
			propLive = G.Set.new(),
			newShots = JS.arr({length = 0}),
			liveShots = G.Set.new(),
			uids = 0,
			sentRound = -1,
			snapN = 0,
			seq = 0,
			ack = 0,
			pending = JS.arr({length = 0}),
			out_ = JS.arr({length = 0}),
			latch = {},
			acc = 0,
			ghost = nil,
			auth = {},
			authNew = false,
			err = JS.ordered({x = 0, y = 0}, {"x", "y"}),
			prev = nil,
			ctlT = 0,
			ctlAgo = 0,
			combatSeq = 0,
			deferred = {},
			shots = JS.arr({length = 0}),
			["local"] = JS.arr({length = 0}),
			predicted = G.Set.new(),
			later = JS.arr({length = 0}),
			pickups = G.Map.new(),
			trk = G.Map.new(),
		}, {"name", "skill", "edit", "draft", "server", "lobby", "room", "mode", "roomName", "made", "members", "slots", "playing", "msg", "msgT", "busy", "sel", "pings", "pingT", "watching", "match", "deadT", "pass", "creating", "joinAsk", "joinPass", "confirm", "banned", "out", "offset", "heirPass", "heirSent", "back", "gap", "jit", "delay", "statN", "stats", "ctl", "sendT", "snaps", "gotSnap", "menu", "saved", "fighters", "props", "nextNid", "propIds", "benched", "joiners", "listAsked", "sent", "listSent", "hdrSent", "propLive", "newShots", "liveShots", "uids", "sentRound", "snapN", "seq", "ack", "pending", "out_", "latch", "acc", "ghost", "auth", "authNew", "err", "prev", "ctlT", "ctlAgo", "combatSeq", "deferred", "shots", "local", "predicted", "later", "pickups", "trk"})
	do
		local _ok1, _s1, _v1 = JS.pcall(function()
			do
				local _t2 = G.localStorage:getItem("arena.name")
				M.N.name = (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then _t2 else "")
			end
			M.N.skill = G.localStorage:getItem("arena.skill") or "grapple"
		end)
		if not _ok1 then
			JS.caught(_s1)
			_ok1, _s1, _v1 = JS.pcall(function()
			end)
		end
		if not _ok1 then error(_s1, 0) end
		if _s1 == 1 then return _v1 end
	end
	if not (M.N.name and M.N.name ~= "") then
		M.N.name = "PLAYER" .. JS.str(math.floor(100 + math.random() * 900))
	end
	if M.N.skill == "null" then
		M.N.skill = nil
	end
	M.mySkin = function(_)
			local _t1 = (if M.N.saved ~= nil then M.N.saved else M.A.settings).skin
			return (if _t1 ~= nil then _t1 else "crimson")
		end
	M.saveMe = function(_)
			do
				local _ok1, _s1, _v1 = JS.pcall(function()
					G.localStorage:setItem("arena.name", M.N.name)
					G.localStorage:setItem("arena.skill", M.N.skill or "null")
				end)
				if not _ok1 then
					JS.caught(_s1)
					_ok1, _s1, _v1 = JS.pcall(function()
					end)
				end
				if not _ok1 then error(_s1, 0) end
				if _s1 == 1 then return _v1 end
			end
		end
	M.say = function(_, msg, t)
			if t == nil then
				t = 3
			end
			M.N.msg = msg
			M.N.msgT = t
		end
	M.online = JS.accessors(JS.ordered({
			tabButtons = M.tabButtons,
			drawCrown = M.drawCrown,
			sendBuy = function(_, kind, key) return M.N.room and M.N.room:send({t = "buy", kind = kind, key = key}, M.N.room.hostId) end,
			sendPick = function(_, key) return M.N.room and M.N.room:send({t = "pick", skill = key}) end,
			roleOf = function(_, id) return M.roleOf(nil, id) end,
			me = function(_) return M_arena_net.myId(nil) end,
			setSkill = function(_, k) return M.setMySkill(nil, k) end,
			openTrainRoom = function(_, key) return M.openTrainRoom(nil, key) end,
			joinTrainRoom = function(_, code) return M.joinTrainRoom(nil, code) end,
			leaveTrain = function(_) return M.leaveRoom(nil) end,
			trainKick = function(_, id) return M.kick(nil, id) end,
			setRole = M.setRole,
			renewCode = M.renewCode,
			shareTrain = function(_) return M.shareTrain(nil) end,
			sendTake = function(_, kind, key) return M.N.room and M.N.room:send({t = "take", kind = kind, key = key}, M.N.room.hostId) end,
			sendAct = function(_, m) return M.N.room and M.N.room:send(JS.assign({}, {t = "tact"}, m), M.N.room.hostId) end,
			isScreen = function(_, state) return state == "net-servers" or state == "net-lobby" or state == "net-room" end,
		}, {"tabButtons", "drawCrown", "sendBuy", "sendPick", "roleOf", "me", "setSkill", "openTrainRoom", "joinTrainRoom", "leaveTrain", "trainKick", "setRole", "renewCode", "shareTrain", "sendTake", "sendAct", "isScreen"}), {active = function(self) return not not (M.N.mode and M.N.mode ~= 0 and M.N.mode ~= "") end, isHost = function(self) return M.N.mode == "host" end, isClient = function(self) return M.N.mode == "client" end, menuOpen = function(self) return M.N.menu end, watching = function(self) return M.N.watching end, netStats = function(self) return M.N.stats end, debug = function(self) return M.N end, watcherRows = function(self)
			return M.N.members:filter(function(_, m) return not JS.truthy(M.A.game.fighters:some(function(_, f) return f.peer == m.id end)) end):map(function(_, m) return {id = m.id, name = m.name, next = (M.seatOf(nil, m.id) or 0/0) >= 0} end)
		end, tabOpen = function(self)
			local _t1 = M.N.mode == "host" and M.A.input:down("Tab")
			return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then (JS.arr({[0] = "intro", "fight", "end", length = 3})):includes(M.A.state) else _t1)
		end, hostId = function(self)
			local _t1 = M.N.room and M.N.room.hostId
			return (if _t1 ~= nil then _t1 else nil)
		end, training = function(self) return not not (M.N.training and M.N.training ~= 0 and M.N.training ~= "") end, trainCode = function(self) return (if M.N.code ~= nil then M.N.code else "") end, trainMembers = function(self) return (if M.N.training and M.N.training ~= 0 and M.N.training ~= "" then M.N.members else JS.arr({length = 0})) end, myRole = function(self) return M.roleOf(nil, M_arena_net.myId(nil)) end, busyText = function(self) return M.N.busy end, toast = function(self) return (if (M.N.msgT or 0/0) > 0 then M.N.msg else "") end, servers = function(self) return M_arena_net.SERVERS end, serverKey = function(self)
			local _t1 = M.N.server and M.N.server.key
			return (if _t1 ~= nil then _t1 else nil)
		end, skill = function(self) return M.N.skill end}, {})
	-- ---------- the effects, passed along ----------
	-- On the host, every effect that's set off (outside another one) is noted
	-- down, to go out with the next state of the game; the others set them off
	-- on their own screens the same way. Each says whose doing it was, if a player's:
	-- their own steps and shots they've shown already.
	M.FX_CALLS = JS.arr({[0] = "dust", "puff", "mist", "wisp", "motes", "runDust", "step", "casing", "blood", "sparks", "impact", "gunSmoke", "debris", "smoke", "fire", "scorch", "vfx", length = 17})
	M.OWN_MOVES = G.Set.new(JS.arr({[0] = "dust", "puff", "step", "runDust", length = 4}))
	M.noted = nil
	M.depth = 0
	M.fxBy = 0
	M.fxShot = 0
	-- ---------- the state of the game, as plain data ----------
	-- Fighters, props and weapons go by reference ({$f: id}, {$p: id}, a weapon by
	-- its key and its state); canvases, caches and the like are left out, and so is anything of ours
	-- that starts with _ (screens' own notes), bar a gun's spare rounds.
	M.SKIP = G.Set.new(JS.arr({[0] = "game", "images", "parts", "hands", "selfCanvas", "rollCanvas", "rollGhost", "pix", "art", "def", "ammoSource", "events", "level", "nav", "img", "staminaA", "staminaSeen", "staminaT", "rw", "sq", "rewind", "preyHint", "shotSeed", length = 23}))
	M.nidOf = function(_, f)
			if f.nid == nil then
				M.N.nextNid = (M.N.nextNid or 0/0) + 1
				local _t1 = M.N.nextNid
				f.nid = _t1
			end
			local _t2 = f.nid
			return _t2
		end
	M.meleeKey = function(_, m) return m.def.key end
	-- How each field's sent. (After its first time, which is always all of it.)
	-- - up: runs on upward by itself on each screen - only sent when it starts over
	-- - down: runs out by itself on each screen - only sent when it's set again
	-- - once: worked out on each screen for itself - never again
	-- - run: a progress (a reload, a swing) running on by itself: sent when it starts, stops or starts over
	-- - a number: only sent when it's changed by that much (rounded to it)
	-- Timers that run on down past nothing are cut off at nothing, so they don't look changed for ever.
	M.F_RULES = JS.ordered({
			flipT = "run",
			exposeT = 0.1,
			hurtT = "up",
			lastFireT = "up",
			beamT = "up",
			deadT = "up",
			flash = "down",
			throwT = "run",
			pose = "once",
			animT = "once",
			frame = "once",
			state = "once",
			sq = "once",
			sqV = "once",
			settle = "once",
			tilt = "once",
			blinkIn = "once",
			blinkLeft = "once",
			climbT = "once",
			aimTarget = "once",
			pickupPressed = "once",
			trail = "once",
			triggerHeld = "once",
			hp = 1,
			stamina = 1,
			skillCD = 0.1,
			shield = 0.1,
			grenadeCD = 0.1,
			respawnT = 0.1,
			staminaRest = 0.02,
			coyote = 0.01,
			hookGap = 0.02,
			padT = 0.02,
			jumpBuf = 0.01,
			dropT = 0.01,
			ladderCool = 0.01,
			rollCool = 0.01,
			rollCrouch = 0.01,
			boostT = 0.1,
			jamT = "down",
		}, {"flipT", "exposeT", "hurtT", "lastFireT", "beamT", "deadT", "flash", "throwT", "pose", "animT", "frame", "state", "sq", "sqV", "settle", "tilt", "blinkIn", "blinkLeft", "climbT", "aimTarget", "pickupPressed", "trail", "triggerHeld", "hp", "stamina", "skillCD", "shield", "grenadeCD", "respawnT", "staminaRest", "coyote", "hookGap", "padT", "jumpBuf", "dropT", "ladderCool", "rollCool", "rollCrouch", "boostT", "jamT"})
	M.GUN_RULES = JS.ordered({
			waitTotal = "once",
			cooldown = "down",
			recoil = "down",
			climb = "down",
			flash = "down",
			heat = "down",
			cycleT = "down",
			drawT = "down",
			acting = "down",
			actDelay = "down",
			reload = "run",
		}, {"waitTotal", "cooldown", "recoil", "climb", "flash", "heat", "cycleT", "drawT", "acting", "actDelay", "reload"})
	M.MELEE_RULES = JS.ordered({
			t = "run",
			sinceHit = "once",
			climb = "once",
			engage = 0.25,
			holdT = "once",
			recoil = "once",
			chain = "once",
			drawT = "down",
			cooldown = "down",
			sawing = "down",
			reload = "run",
		}, {"t", "sinceHit", "climb", "engage", "holdT", "recoil", "chain", "drawT", "cooldown", "sawing", "reload"})
	M.PROP_RULES = JS.ordered({flash = "down", rot = 0.05, landed = "once", dissolve = "once"}, {"flash", "rot", "landed", "dissolve"})
	M.PICKUP_RULES = JS.ordered({life = "once", bob = "once", noGrab = "once", beam = "once", uid = "once"}, {"life", "bob", "noGrab", "beam", "uid"})
	M.FAST = G.Set.new(JS.arr({[0] = "x", "y", "vx", "vy", "aim", "facing", "onGround", "onLadder", "crouch", "gun", "melee", "decoy", "aimTarget", length = 13}))
	M.CLAMPED = G.Set.new(JS.arr({[0] = "exposeT", "hookGap", "padT", "skillCD", "shield", "grenadeCD", "respawnT", "staminaRest", "coyote", "jumpBuf", "dropT", "ladderCool", "rollCool", "rollCrouch", "boostT", "jamT", length = 16}))
	-- Lists sent whole, while there's anything in them and it's changed (things few and short-lived)
	M.LISTS = JS.arr({[0] = JS.arr({[0] = "gr", "grenades", length = 2}), JS.arr({[0] = "th", "thrown", length = 2}), JS.arr({[0] = "ar", "arrows", length = 2}), JS.arr({[0] = "vo", "voids", length = 2}), JS.arr({[0] = "ga", "galaxies", length = 2}), JS.arr({[0] = "de", "swordSets", length = 2}), JS.arr({[0] = "ba", "bats", length = 2}), JS.arr({[0] = "bo", "bloods", length = 2}), JS.arr({[0] = "ri", "rifts", length = 2}), JS.arr({[0] = "fa", "fangs", length = 2}), JS.arr({[0] = "mi", "missiles", length = 2}), (JS.arr({[0] = "tg", "tags", length = 2})), length = 12})
	-- Things that happen once and run their course on each screen: sent the once
	M.ONCE = JS.arr({[0] = JS.arr({[0] = "nu", "numbers", length = 2}), JS.arr({[0] = "bl", "blasts", length = 2}), JS.arr({[0] = "pu", "punches", length = 2}), JS.arr({[0] = "bu", "bursts", length = 2}), JS.arr({[0] = "fi", "fists", length = 2}), (JS.arr({[0] = "fe", "feed", length = 2})), length = 6})
	M.LIFE = JS.ordered({numbers = 0.9, blasts = 0.35, punches = 0.45, bursts = 0.7, fists = 0.6}, {"numbers", "blasts", "punches", "bursts", "fists"})
	M.uidOf = function(_, o)
			if o.uid == nil then
				M.N.uids = (M.N.uids or 0/0) + 1
				local _t1 = M.N.uids
				o.uid = _t1
			end
			local _t2 = o.uid
			return _t2
		end
	M.fastOf = function(_, f)
			return JS.arr({[0] = M.ser(nil, f.x), M.ser(nil, f.y), math.floor((f.vx or 0/0) + 0.5), math.floor((f.vy or 0/0) + 0.5), math.floor((f.aim or 0/0) * 1000 + 0.5) / 1000, (JS.bor(JS.bor(JS.bor((if f.onGround and f.onGround ~= 0 and f.onGround ~= "" then 1 else 0), (if f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" then 2 else 0)), (if f.crouch and f.crouch ~= 0 and f.crouch ~= "" then 4 else 0)), (if (f.facing or 0/0) > 0 then 8 else 0))), length = 6})
		end
	M.trackAge = 0
	-- What of a fighter is ours to say, when it's our own:
	-- where it is, and how its feet stand (the stand-in has those; the host's word goes to it - see reconcile)
	M.AUTH_KEYS = JS.arr({[0] = "padT", "coyote", "jumpBuf", "dropT", "airJumps", "wallGrabs", "wall", "airRoll", "ladderCool", "rollCool", "rollCrouch", "stamina", "staminaRest", "winded", "boostT", "roll", "sprinting", length = 17})
	-- its skill (the stand-in has that as well, and the fighter shows it)
	M.SKILL_KEYS = JS.arr({[0] = "charges", "hookGap", "swordsOut", "cloak", "lunge", "veil", "decoy", "decoyLife", "bow", "mura", "blaze", "gal", "summon", "lockOn", "barrier", "guardT", "card", "allyCard", "powered", "hackCast", "hackedT", "heldT", "adaptCast", "adapted", "lastHarm", "adaptTurns", "adaptPop", "roarCast", "fearT", "fearX", "sande", "batCast", "wraith", "chidori", "octo", "steal", "stolen", "phase", "jump", "riftCool", "deflect", "hook", "skillCD", "fang", "aurum", "reap", "ea", "xc", "jc", "truck", "iceT", "iceDir", "guan", length = 53})
	-- what's in hand (the fighter itself has those, run here at once - see stepOwn; the host's word
	-- waits till it's heard about everything we've done with them)
	M.HAND_KEYS = JS.arr({[0] = "slot", "quick", "gun", "melee", "grenades", "throwT", "lastFireT", length = 7})
	M.GUN_LOOKS = JS.arr({[0] = "recoil", "climb", "flash", "cycleT", "heat", "cooldown", "acting", "actDelay", "spent", "burstLeft", "reloadQueued", "drawT", "cycle", "spentIn", "magless", "waitTotal", length = 16})
	M.MELEE_LOOKS = JS.arr({[0] = "side", "move", "step", "hand", "cooldown", "drawT", "t", "hits", "climb", "engage", "holdT", "recoil", "sinceHit", "chain", "sawing", length = 15})
	-- A command, as it goes over the wire: its number, the keys held as bits, the aim, what's aimed at.
	M.BITS = JS.arr({[0] = "up", "down", "jump", "jumpHeld", "fire", "reload", "sprint", "roll", "melee", "meleeHeld", "skill", "crouch", "drop", "throwWeapon", "pickup", "grenade", length = 16})
	M.PRESSES = JS.arr({[0] = "jump", "reload", "roll", "melee", "skill", "drop", "throwWeapon", "pickup", "grenade", length = 9})
	-- (the ice truck's pick: the face leant to and the one taken, as places round the ring 0..7 - or none)
	M.truckCode = function(_, c)
			local ok = function(_, i) return (if G.Number:isInteger(i) and (i or 0/0) >= 0 and (i or 0/0) < 8 then (i or 0/0) + 1 else 0) end
			return (ok(nil, c.truckHover) or 0/0) + 16 * (ok(nil, c.truckPick) or 0/0)
		end
	M.cardCode = function(_, c)
			return ((M_arena_skillfx.CARD_KINDS:indexOf(c.cardHover) or 0/0) + 1 or 0/0) + 5 * ((M_arena_skillfx.CARD_KINDS:indexOf(c.cardPick) or 0/0) + 1 or 0/0)
		end
	-- The shots: those from the host, carried on from where it said, a straight line at the time we're drawing
	-- (hidden till then, so they come out of the gun as it's drawn firing, and stopped as far as they got);
	-- our own, fired here at once and flying through the level as we have it.
	-- (a judgement cut's sphere, as the host has it: shots into it are gone - here too, so they're not seen going through)
	M.JC_SPHERE_R = 46
	M.cutAway = function(_, b)
			return M.A.game.fighters:some(function(_, f)
				return ((if f.jc and f.jc ~= 0 and f.jc ~= "" and f.jc == f.jc then f.jc.phase == "cut" or f.jc.phase == "end" and not (f.jc.broke and f.jc.broke ~= 0 and f.jc.broke ~= "") else f.jc)) and (JS.hypot((b.x or 0/0) - (f.jc.x or 0/0), (b.y or 0/0) - (f.jc.y or 0/0)) < 46)
			end)
		end
	-- Grenades, things thrown, arrows, orbs: from the host's last word on where each was and how it was going, on to
	-- the time we're drawing (ours to now), and eased to there so a new word doesn't jump.
	M.FALLS = JS.ordered({grenades = 700, thrown = 800}, {"grenades", "thrown"})
	-- Our own fighter, ours at once. The stand-in runs its movement - exactly as the host will, from the same commands
	-- at the same step - and the fighter runs what's in its hand, in a game of its own where shots are only shown
	-- and hits don't count. Drawn between the stand-in's last two steps, at this frame's moment.
	M.MOVE_COPY = JS.arr({[0] = "x", "y", "vx", "vy", "aim", "onGround", "onLadder", "wall", "crouch", "facing", "roll", "pose", "sq", "sqV", "settle", "state", "animT", "frame", "climbT", "blinkLeft", "flipT", "flipDir", "sprinting", "stamina", "winded", "boostT", "rollCool", length = 27})
	M.SKILL_SHARE = JS.concat(M.SKILL_KEYS, JS.arr({[0] = "fade", "trail", length = 2}))
	M.GHOST_LOOKS = JS.arr({[0] = "animT", "frame", "state", "sq", "sqV", "settle", "climbT", "blinkIn", "blinkLeft", "pose", "flash", "hurtT", "grenadeCD", "lastFireT", "fade", "trail", "flipT", "flipDir", length = 18})
	M.handGame = nil
	M.NO_PRESS = JS.assign(JS.ordered({}, {}), G.Object:fromEntries(M.PRESSES:map(function(_, k) return JS.arr({[0] = k, false, length = 2}) end)), JS.ordered({slot = 0, cycle = 0}, {"slot", "cycle"}))
	-- (the host) everything goes out whole next time
	M.againAt = -1000000000
	M.againDue = false
	-- ---------- rooms ----------
	-- how many can play in the room: its slots that aren't closed or bots
	M.roomSize = function(_) return M.N.slots:filter(function(_, x) return x.k == "open" or x.k == "p" end).length end
	-- who's in a slot (to play), who's only watching
	M.seatOf = function(_, id) return M.N.slots:findIndex(function(_, x) return x.k == "p" and x.id == id end) end
	M.seated = function(_) return M.N.members:filter(function(_, m) return (M.seatOf(nil, m.id) or 0/0) >= 0 end) end
	M.watchers = function(_) return M.N.members:filter(function(_, m) return (M.seatOf(nil, m.id) or 0/0) < 0 end) end
	-- A button that does something drastic asks first: the first click arms it (SURE?), a second within 2.5 s does it.
	M.asking = function(_, id) return (M.N.confirm and M.N.confirm.id) == id and (G.performance:now() or 0/0) - (M.N.confirm.at or 0/0) < 2500 end
	M.wrong = G.Map.new()
	-- ---------- TRAINING, together ----------
	-- A training room has no lobby list and no slots. Its host opens it from training itself and gets a code - the first
	-- letter the server, the rest at random - and anyone else in training types the code in (TAB, ROOM) and is brought
	-- into the host's: the host's training goes on as it was, with them in it. Who's who: the host is ROOT and can make
	-- others ADMIN, who can change the room's settings and its bots too (main.js: trainAct says who may do what).
	M.CODE_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	M.REGION_LETTER = JS.ordered({asia = "S", hk = "H", jp = "J", kr = "K", ["in"] = "I", eu = "E"}, {"asia", "hk", "jp", "kr", "in", "eu"})
	M.TRAIN_MAX = 8
	M.newCode = function(_, server)
			return JS.str(M.REGION_LETTER[server.key]) .. JS.str(G.Array:from({length = 4}, function(_) return JS.charAt(M.CODE_CHARS, math.floor(math.random() * #M.CODE_CHARS)) end):join(""))
		end
	M.sleep = function(_, ms) return G.Promise.new(function(_, done) return G.setTimeout(nil, done, ms) end) end
	M.roleOf = function(_, id)
			local _t3
			if not (M.N.mode and M.N.mode ~= 0 and M.N.mode ~= "") then
				_t3 = "root"
			else
				local _t1 = M.N.members:find(function(_, m) return m.id == id end)
				local _t2 = _t1 and _t1.role
				_t3 = (if _t2 ~= nil then _t2 else "player")
			end
			return _t3
		end
	-- typing a name in: letters, digits, a few marks; ENTER done, M back out (a click elsewhere: done)
	M.isPass = function(_, what) return what == "pass" or what == "crpass" or what == "jpass" end
	M.LIMIT = JS.ordered({name = 12, room = 20, crname = 20}, {"name", "room", "crname"})
	-- the room's settings as they stand: yours if it's your room, the host's if not
	M.roomSettings = function(_) return (if M.N.mode == "host" then M.A.settings else (if M.N.hostSettings ~= nil then M.N.hostSettings else M.A.settings)) end
	-- is there a place for us in a match going on?
	M.canJoin = function(_) return ((M.seatOf(nil, M_arena_net.myId(nil)) or 0/0) >= 0) or M.N.slots:some(function(_, x) return x.k == "open" end) end
	M.canReset = function(_) return M.A.state == "fight" and not M.N.watching and M.A.player and M.A.player.alive end
	-- signal bars for a ping: four for a near one down to one for a far one
	M.pingBars = function(_, ms) return (if (ms or 0/0) < 60 then 4 else (if (ms or 0/0) < 110 then 3 else (if (ms or 0/0) < 180 then 2 else 1))) end
	M.pingColor = function(_, ms) return (if (ms or 0/0) < 110 then M_ui_kit.K.green else (if (ms or 0/0) < 180 then M_ui_kit.K.gold else M_ui_kit.K.red)) end
	M.MODE_NAME = JS.ordered({ffa = "FFA", teams = "TEAMS"}, {"ffa", "teams"})
	-- (a phone: who's in it, and its rules, a page each - as many of the rules' as they take)
	M.roomPage = 0
end
return hoist, run
end
