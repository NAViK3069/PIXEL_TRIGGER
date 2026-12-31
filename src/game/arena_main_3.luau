-- arena/main.js, part 3 of 4: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/main.js"]
local M_ui_kit = R["ui/kit.js"]
local M_arena_touch = R["arena/touch.js"]
local M_engine_renderer = R["engine/renderer.js"]
local M_arena_fighter = R["arena/fighter.js"]
local M_combat_weapons = R["combat/weapons.js"]
local M_engine_input = R["engine/input.js"]
local M_arena_maps = R["arena/maps.js"]
local M_arena_level = R["arena/level.js"]
local M_arena_lobby = R["arena/lobby.js"]
local M_arena_fx = R["arena/fx.js"]
local M_arena_light = R["arena/light.js"]
local M_arena_props = R["arena/props.js"]
local M_engine_pixel = R["engine/pixel.js"]
local M_arena_skins = R["arena/skins.js"]
local M_combat_melee = R["combat/melee.js"]
local M_combat_gunart = R["combat/gunart.js"]
local M_arena_online = R["arena/online.js"]
local M_arena_skillfx = R["arena/skillfx.js"]
local M_arena_ai = R["arena/ai.js"]
local M_ui_font = R["ui/font.js"]
local M_arena_sound = R["arena/sound.js"]
local M_arena_clan = R["arena/clan.js"]
local function hoist()
	-- typing the code: letters and numbers, BACKSPACE, ENTER joins, M stops
	M.trainTyping = function(self)
		for _, code in JS.of(M.input.pressed) do
			if code == "Enter" then
				local v = M.trainEdit.draft
				M.trainEdit = nil
				M_arena_online.online:joinTrainRoom(v)
				return
			end
			if code == "Escape" then
				M.trainEdit = nil
				return
			end
			if code == "Backspace" then
				M.trainEdit.draft = JS.S.slice(M.trainEdit.draft, 0, -1)
			elseif (JS.len(M.trainEdit.draft) or 0/0) < 5 and JS.truthy(JS.S.startsWith(code, "Key")) then
				M.trainEdit.draft = JS.add(M.trainEdit.draft, JS.S.slice(code, 3))
			elseif (JS.len(M.trainEdit.draft) or 0/0) < 5 and JS.truthy(JS.S.startsWith(code, "Digit")) then
				M.trainEdit.draft = JS.add(M.trainEdit.draft, JS.S.slice(code, 5))
			end
		end
	end

	-- The clicks on a room tab (the ids its drawing gave its buttons)
	M.trainTabInput = function(self, kind)
		local c = M.kit.click
		if not JS.truthy(c and JS.S.startsWith(c, "tm:")) then
			return
		end
		local what, arg, arg2
		do
			local _t1 = JS.iterable(JS.S.split(c, ":"))
			what = _t1[1]
			arg = _t1[2]
			arg2 = _t1[3]
		end
		local admin = M.isAdmin(nil, M.myRole(nil))
		if what == "code" then
			M.trainEdit = {draft = ""}
			if M.input.touchOn and M.input.touchOn ~= 0 and M.input.touchOn ~= "" then
				local v = G.prompt(nil, "ROOM CODE", "")
				M.trainEdit = nil
				if M.touch then
					M.touch:clear()
				end
				if v and v ~= "" then
					M_arena_online.online:joinTrainRoom(v)
				end
			end
			return
		end
		if what == "join" then
			local v
			do
				local _t2 = M.trainEdit and M.trainEdit.draft
				v = (if _t2 ~= nil then _t2 else "")
			end
			M.trainEdit = nil
			M_arena_online.online:joinTrainRoom(v)
			return
		end
		if what == "srv" then
			local n = M_arena_online.online.servers.length
			M.trainServer = math.fmod(M.trainServer + JS.num(arg) + n, n)
			return
		end
		if what == "open" then
			return M_arena_online.online:openTrainRoom(M_arena_online.online.servers[M.trainServer].key)
		end
		if what == "leave" then
			if not M_arena_online.online.isHost or M.sureOf(nil, c) then
				M_arena_online.online:leaveTrain()
			end
			return
		end
		if what == "copy" then
			do
				local _ok2, _s2, _v2 = JS.pcall(function()
					if G.navigator.clipboard then
						G.navigator.clipboard:writeText(M_arena_online.online.trainCode)
					end
					M.banner = {text = "CODE COPIED", t = 1, color = "#8aff9a"}
				end)
				if not _ok2 then
					JS.caught(_s2)
					_ok2, _s2, _v2 = JS.pcall(function()
					end)
				end
				if not _ok2 then error(_s2, 0) end
				if _s2 == 1 then return _v2 end
			end
			return
		end
		if what == "newcode" then
			return M.trainDo(nil, {a = "code"})
		end
		if what == "set" and admin then
			return M.trainDo(nil, {a = "set", k = arg, v = not (M.trainCfg[arg] and M.trainCfg[arg] ~= 0 and M.trainCfg[arg] ~= "")})
		end
		if what == "reset" and admin then
			return M.trainDo(nil, {a = "reset"})
		end
		if what == "dps" then
			return M.stats:reset()
		end
		if what == "opt" then
			local vals = M.BOT_OPTS[arg]
			local i = vals:findIndex(function(_, _p1)
					local v = _p1[0]
					return v == M.trainBotOpts[arg]
				end)
			JS.set(M.trainBotOpts, arg, vals[math.fmod(((i or 0/0) + 1 or 0/0), (JS.len(vals) or 0/0))][0])
			return
		end
		if what == "addbot" and admin then
			return M.trainDo(nil, {a = "bot", o = JS.assign({}, M.trainBotOpts)})
		end
		if what == "rmbot" and admin then
			return M.trainDo(nil, {a = "unbot", n = JS.num(arg)})
		end
		if what == "rmbots" and admin then
			if M.sureOf(nil, c) then
				M.trainDo(nil, {a = "unbots"})
			end
			return
		end
		if what == "kick" then
			if M.sureOf(nil, c) then
				M.trainDo(nil, {a = "kick", id = arg})
			end
			return
		end
		if what == "role" then
			return M.trainDo(nil, {a = "role", id = arg, role = arg2})
		end
		if what == "goto" then
			return M.trainDo(nil, {a = "goto", nid = JS.num(arg)})
		end
		if (JS.arr({[0] = "spsave", "spclear", "spgo", length = 3})):includes(what) then
			return M.trainDo(nil, {a = what})
		end
		if what == "area" then
			return M.trainDo(nil, {a = "area", i = JS.num(arg)})
		end
	end

	-- One room tab's contents, in the armory's panel: (x, y) its top left, w, h, in the panel's units (u to the pixel).
	M.drawTrainTab = function(self, kind, ctx, u, x, y, w, h)
		local px = function(_, X, Y, W, H, col) return M.kit:rect((X or 0/0) * (u or 0/0), (Y or 0/0) * (u or 0/0), (W or 0/0) * (u or 0/0), (H or 0/0) * (u or 0/0), col) end
		local text = function(_, t, X, Y, col, size)
				if size == nil then
					size = 1
				end
				return M.kit:text(t, (X or 0/0) * (u or 0/0), (Y or 0/0) * (u or 0/0), {small = size == 1, size = (size or 0/0) * 0.7, color = col, weight = 2})
			end
		local btn = function(_, id, X, Y, W, H, label, o)
				if o == nil then
					o = {}
				end
				return M.kit:button(id, math.floor((X or 0/0) * (u or 0/0) + 0.5), math.floor((Y or 0/0) * (u or 0/0) + 0.5), math.floor((W or 0/0) * (u or 0/0) + 0.5), math.floor((H or 0/0) * (u or 0/0) + 0.5), label, JS.assign({}, {small = true}, o))
			end
		local admin = M.isAdmin(nil, M.myRole(nil))
		local inRoom = M_arena_online.online.training
		local me = M.player
		local note = function(_, t, X, Y, col)
				if col == nil then
					col = "#6f7a62"
				end
				return text(nil, t, X, Y, col)
			end
		local head = function(_, t, X, Y)
				text(nil, t, X, Y, "#ffd25a")
				px(nil, X, (Y or 0/0) + 8, (w or 0/0) - ((X or 0/0) - (x or 0/0)), 1, "#2a322f")
			end
		local busy = M_arena_online.online.busyText
		local toast = M_arena_online.online.toast
		if kind == "room" then
			if not inRoom then
				local cw = math.floor(((w or 0/0) - 8) / 2)
				head(nil, "OPEN YOUR OWN ROOM", x, y)
				note(nil, "OTHERS COME IN WITH ITS CODE", x, (y or 0/0) + 13)
				text(nil, "ANYONE IN THIS ROBLOX SERVER CAN COME IN", x, (y or 0/0) + 30, "#e8ecd8")
				btn(nil, "tm:open", x, (y or 0/0) + 46, cw, 18, (if busy and busy ~= "" and not (M.trainEdit and M.trainEdit ~= 0 and M.trainEdit ~= "") then "WAIT..." else "OPEN A ROOM"), {kind = "primary", disabled = not not (busy and busy ~= "")})
				local jx = ((x or 0/0) + cw or 0/0) + 8
				text(nil, "JOIN SOMEONE'S ROOM", jx, y, "#ffd25a")
				note(nil, "TYPE IN THEIR CODE", jx, (y or 0/0) + 13)
				local editing = not not (M.trainEdit and M.trainEdit ~= 0 and M.trainEdit ~= "")
				local shown = (if editing then JS.str(M.trainEdit.draft) .. JS.str((if JS.truthy(math.fmod(math.floor((G.performance:now() or 0/0) / 400), 2)) then "_" else "")) else "CLICK TO TYPE")
				px(nil, (jx or 0/0) - 1, (y or 0/0) + 25, cw + 2, 18, (if editing then "#c9a83a" else "#2a322f"))
				px(nil, jx, (y or 0/0) + 26, cw, 16, "#0b100e")
				text(nil, shown, (jx or 0/0) + 6, (y or 0/0) + 30, (if editing then "#ffffff" else "#6f7a62"), (if editing then 1 else 1))
				M.kit:hit("tm:code", math.floor((jx or 0/0) * (u or 0/0) + 0.5), math.floor(((y or 0/0) + 25 or 0/0) * (u or 0/0) + 0.5), math.floor(cw * (u or 0/0) + 0.5), math.floor(18 * (u or 0/0) + 0.5))
				btn(nil, "tm:join", jx, (y or 0/0) + 46, cw, 18, "JOIN", {kind = "primary", disabled = not not (busy and busy ~= "") or not (M.trainEdit and M.trainEdit ~= 0 and M.trainEdit ~= "") or (JS.len(M.trainEdit.draft) or 0/0) < 5})
				if busy and busy ~= "" or toast and toast ~= "" then
					text(nil, (if busy and busy ~= 0 and busy ~= "" and busy == busy then busy else toast), x, (y or 0/0) + 74, (if busy and busy ~= "" then "#8ff0ff" else "#ffb84a"))
				end
				note(nil, "A CODE IS 5 LETTERS AND NUMBERS", x, (y or 0/0) + 90)
				note(nil, "IN A ROOM: SETTINGS, PLAYERS AND BOTS ARE THE ROOM'S", x, (y or 0/0) + 100)
				return
			end
			head(nil, (if M_arena_online.online.isHost then "YOUR ROOM IS OPEN" else "IN A ROOM"), x, y)
			note(nil, "THE CODE - GIVE IT TO WHOEVER YOU WANT IN", x, (y or 0/0) + 13)
			local code = M_arena_online.online.trainCode
			text(nil, code, x, (y or 0/0) + 26, "#8aff9a", 3)
			local cx = ((x or 0/0) + (M_ui_font.textWidth(nil, code) or 0/0) * 3 or 0/0) + 10
			btn(nil, "tm:copy", cx, (y or 0/0) + 27, 50, 16, "COPY")
			if M_arena_online.online.isHost and M.myRole(nil) == "root" then
				btn(nil, "tm:newcode", (cx or 0/0) + 56, (y or 0/0) + 27, 70, 16, "NEW CODE")
			end
			note(nil, JS.str(M_arena_online.online.trainMembers.length) .. " IN THE ROOM  -  YOU ARE " .. JS.str((if M.myRole(nil) == "root" then "ROOT" else (if M.myRole(nil) == "admin" then "AN ADMIN" else "A PLAYER"))), x, (y or 0/0) + 52, "#c8cfc9")
			btn(nil, "tm:leave", x, (y or 0/0) + 66, 140, 18, (if M_arena_online.online.isHost then (if M.asked(nil, "tm:leave") then "SURE? CLOSE IT" else "CLOSE THE ROOM") else "LEAVE THE ROOM"), {kind = "danger"})
			if toast and toast ~= "" then
				text(nil, toast, x, (y or 0/0) + 92, "#ffb84a")
			end
			return
		end
		if kind == "cfg" then
			head(nil, "THE ROOM'S SETTINGS", x, y)
			note(nil, (if admin then (if inRoom then "FOR EVERYONE IN THE ROOM" else "CLICK TO CHANGE") else "ONLY ROOT AND ADMINS CAN CHANGE THESE"), x, (y or 0/0) + 13)
			local rows = JS.arr({[0] = JS.arr({[0] = "immortal", "PLAYERS CAN'T DIE", "OFF: YOU GO DOWN, AND COME BACK AT YOUR SPAWN", length = 3}), JS.arr({[0] = "endless", "ENDLESS MAG", "NEVER RELOAD", length = 3}), JS.arr({[0] = "cooldowns", "SKILL WAIT", "OFF: USE A SKILL AS OFTEN AS YOU LIKE", length = 3}), JS.arr({[0] = "shooters", "LIVE FIRE", "THE SHOOTERS IN THE BAYS FIRE BACK", length = 3}), (JS.arr({[0] = "pvp", "PLAYERS HURT EACH OTHER", "OFF: SHOTS AT EACH OTHER DO NOTHING", length = 3})), length = 5})
			rows:forEach(function(_, _p1, i)
					local k, label, desc = _p1[0], _p1[1], _p1[2]
					local ry = ((y or 0/0) + 26 or 0/0) + (i or 0/0) * 20
					text(nil, label, x, (ry or 0/0) + 2, "#e8ecd8")
					note(nil, desc, x, (ry or 0/0) + 11)
					btn(nil, "tm:set:" .. JS.str(k), (JS.add(x, w) or 0/0) - 60, ry, 60, 16, (if M.trainCfg[k] and M.trainCfg[k] ~= 0 and M.trainCfg[k] ~= "" then "ON" else "OFF"), {kind = (if M.trainCfg[k] and M.trainCfg[k] ~= 0 and M.trainCfg[k] ~= "" then "primary" else "normal"), disabled = not admin})
				end)
			local by = (((y or 0/0) + 26 or 0/0) + rows.length * 20 or 0/0) + 4
			btn(nil, "tm:reset", x, by, 130, 16, "RESET THE RANGE", {disabled = not admin})
			btn(nil, "tm:dps", (x or 0/0) + 136, by, 110, 16, "CLEAR THE DPS")
			return
		end
		if kind == "players" then
			head(nil, "WHO'S IN THE ROOM", x, y)
			if not inRoom then
				note(nil, "JUST YOU - OPEN A ROOM (ROOM TAB) TO TRAIN WITH OTHERS", x, (y or 0/0) + 14, "#c8cfc9")
				return
			end
			M_arena_online.online.trainMembers:slice(0, 8):forEach(function(_, m, i)
					local ry = ((y or 0/0) + 14 or 0/0) + (i or 0/0) * 18
					local f = M.game.fighters:find(function(_, o) return o.peer == m.id end)
					local mine = m.id == M_arena_online.online:me()
					local badge = (if m.role == "root" then JS.arr({[0] = "ROOT", "#ffd25a", length = 2}) else (if m.role == "admin" then JS.arr({[0] = "ADMIN", "#8ff0ff", length = 2}) else JS.arr({[0] = "PLAYER", "#6f7a62", length = 2})))
					px(nil, x, ry, w, 16, (if mine then "#1f2a22" else "#161b17"))
					text(nil, badge[0], (x or 0/0) + 4, (ry or 0/0) + 5, badge[1])
					text(nil, JS.str(m.name) .. JS.str((if mine then " (YOU)" else "")), (x or 0/0) + 44, (ry or 0/0) + 5, "#e8ecd8")
					local bx = (JS.add(x, w) or 0/0) - 2
					local b = function(_, id, label, bw, o)
							bx = bx - ((bw or 0/0) + 3 or 0/0)
							btn(nil, id, bx, (ry or 0/0) + 1, bw, 14, label, o)
						end
					if not mine and f and f ~= 0 and f ~= "" then
						b(nil, "tm:goto:" .. JS.str(f.nid), "GO TO", 44)
					end
					if not mine and m.role ~= "root" and (M.myRole(nil) == "root" or M.myRole(nil) == "admin" and m.role == "player") then
						b(nil, "tm:kick:" .. JS.str(m.id), (if M.asked(nil, "tm:kick:" .. JS.str(m.id)) then "SURE?" else "KICK"), 44, {kind = "danger"})
					end
					if not mine and m.role ~= "root" and M.myRole(nil) == "root" then
						b(nil, "tm:role:" .. JS.str(m.id) .. ":" .. JS.str((if m.role == "admin" then "player" else "admin")), (if m.role == "admin" then "NO ADMIN" else "MAKE ADMIN"), 70)
					end
				end)
			return
		end
		if kind == "bots" then
			head(nil, "BOTS", x, y)
			note(nil, (if admin then "SET HOW IT IS, THEN ADD IT - IT COMES IN IN FRONT OF YOU" else "ONLY ROOT AND ADMINS CAN ADD AND REMOVE BOTS"), x, (y or 0/0) + 13)
			local opts = JS.arr({[0] = JS.arr({[0] = "side", "SIDE", length = 2}), JS.arr({[0] = "fight", "MOVES", length = 2}), JS.arr({[0] = "dmg", "DAMAGE", length = 2}), JS.arr({[0] = "death", "KILLED", length = 2}), (JS.arr({[0] = "skill", "SKILL", length = 2})), length = 5})
			local ow = math.floor(((w or 0/0) - 12) / 5)
			opts:forEach(function(_, _p1, i)
					local k, label = _p1[0], _p1[1]
					local ox = (x or 0/0) + (i or 0/0) * (ow + 3)
					note(nil, label, ox, (y or 0/0) + 25)
					do
						local _t3 = "tm:opt:" .. JS.str(k)
						local _t4 = ox
						local _t5 = (y or 0/0) + 34
						local _t6 = ow
						local _t1 = M.BOT_OPTS[k]:find(function(_, _p1)
							local v = _p1[0]
							return v == M.trainBotOpts[k]
						end)
						local _t2 = _t1 and _t1[1]
						btn(nil, _t3, _t4, _t5, _t6, 16, (if _t2 ~= nil then _t2 else "?"), {disabled = not admin})
					end
				end)
			btn(nil, "tm:addbot", x, (y or 0/0) + 56, 120, 18, "ADD A BOT", {kind = "primary", disabled = not admin})
			btn(nil, "tm:rmbots", (x or 0/0) + 126, (y or 0/0) + 56, 110, 18, (if M.asked(nil, "tm:rmbots") then "SURE?" else "REMOVE ALL"), {kind = "danger", disabled = not admin})
			local list = M.game.fighters:filter(function(_, f) return f.tbot end)
			if not (list.length and list.length ~= 0 and list.length == list.length) then
				note(nil, "NONE YET", x, (y or 0/0) + 82)
			end
			list:slice(0, 6):forEach(function(_, f, i)
					local col = math.fmod((i or 0/0), 2)
					local row = math.floor((i or 0/0) / 2)
					local bw = math.floor(((w or 0/0) - 4) / 2)
					local bx = (x or 0/0) + col * (bw + 4)
					local ry = ((y or 0/0) + 80 or 0/0) + row * 18
					local o = (if f.tbot ~= nil then f.tbot else {})
					px(nil, bx, ry, bw, 16, "#161b17")
					text(nil, (if f.alive and f.alive ~= 0 and f.alive ~= "" then "UP" else "DOWN"), (bx or 0/0) + 3, (ry or 0/0) + 5, (if f.alive and f.alive ~= 0 and f.alive ~= "" then "#8aff9a" else "#a04a3a"))
					local nm = JS.str((if o.ally and o.ally ~= 0 and o.ally ~= "" then "ALLY" else "BOT")) .. " " .. JS.str((if o.n ~= nil then o.n else "")) .. " " .. JS.str((if o.fight and o.fight ~= 0 and o.fight ~= "" then "" else "STILL ")) .. JS.str((if o.dmg and o.dmg ~= 0 and o.dmg ~= "" then "" else "NO DMG ")) .. JS.str((if o.death == "never" then "CAN'T DIE" else (if o.death == "stay" then "STAYS DEAD" else "")))
					while (M_ui_font.textWidth(nil, nm) or 0/0) > bw - 70 do
						nm = JS.S.slice(nm, 0, -1)
					end
					text(nil, nm, (bx or 0/0) + 28, (ry or 0/0) + 5, "#e8ecd8")
					btn(nil, "tm:rmbot:" .. JS.str((if o.n ~= nil then o.n else 0)), ((bx or 0/0) + bw or 0/0) - 40, (ry or 0/0) + 1, 38, 14, "X", {kind = "danger", disabled = not admin})
				end)
			if list.length > 6 then
				note(nil, "AND " .. JS.str(list.length - 6) .. " MORE", x, ((y or 0/0) + 80 or 0/0) + 54)
			end
			return
		end
		if kind == "spawn" then
			head(nil, "WHERE YOU COME BACK IN", x, y)
			note(nil, (if JS.truthy(me and me.saveSpawn) then "YOUR OWN SPAWN IS SAVED" else "WHERE EVERYONE STARTS (NONE SAVED)"), x, (y or 0/0) + 13, (if JS.truthy(me and me.saveSpawn) then "#8aff9a" else "#6f7a62"))
			btn(nil, "tm:spsave", x, (y or 0/0) + 25, 130, 16, "SAVE SPAWN HERE", {kind = "primary", disabled = not JS.truthy(me and me.alive) or not (me.onGround and me.onGround ~= 0 and me.onGround ~= "")})
			btn(nil, "tm:spgo", (x or 0/0) + 136, (y or 0/0) + 25, 110, 16, "GO TO MY SPAWN")
			btn(nil, "tm:spclear", (x or 0/0) + 252, (y or 0/0) + 25, math.min(110, (w or 0/0) - 252), 16, "FORGET IT", {disabled = not JS.truthy(me and me.saveSpawn)})
			head(nil, "GO STRAIGHT TO", x, (y or 0/0) + 50)
			local areas = M.trainAreas(nil)
			local cols = 3
			local aw = math.floor(((w or 0/0) - (cols - 1) * 3) / cols)
			areas:forEach(function(_, a, i)
					return btn(nil, "tm:area:" .. JS.str(i), (x or 0/0) + math.fmod((i or 0/0), cols) * (aw + 3), ((y or 0/0) + 63 or 0/0) + math.floor((i or 0/0) / cols) * 18, aw, 16, a.name)
				end)
		end
	end

	-- the choices for a pick list: each skill (with its wait), then none - and for the bots, RANDOM first
	M.skillItems = function(self, forBots, room)
		if forBots == nil then
			forBots = false
		end
		if room == nil then
			room = M.settings
		end
		local mul = room.cd or 1
		local bans = room.banSkills or JS.arr({length = 0})
		local list = M.SKILL_INFO:filter(function(_, k) return not bans:includes(k.key) end):map(function(_, k)
				return {
					key = k.key,
					label = k.name,
					desc = k.desc,
					img = k.img,
					color = k.color,
					note = JS.str(JS.num(JS.S.toFixed(((M_arena_fighter.SKILL_CD[k.key] or 0/0) * mul), 1))) .. " S",
					lock = not forBots and not JS.truthy(G.hostWallet:has(k.key)),
				}
			end)
		if forBots then
			list:unshift({key = "random", label = "RANDOM", desc = "EACH BOT GETS ONE OF THEM AT RANDOM, NEW EVERY MATCH", color = M_ui_kit.K.gold})
		end
		list:push({key = nil, label = (if forBots then "NONE" else "NO SKILL"), desc = (if forBots then "THE BOTS GO WITHOUT" else "GO WITHOUT ONE"), img = M.NO_SKILL, color = "#c83a2a"})
		return list
	end

	M.openPicker = function(self, id, title, items, current, apply)
		M.picker = {id = id, title = title, items = items, current = current, apply = apply, sel = math.max(0, (items:findIndex(function(_, it) return it.key == current end) or 0/0))}
	end

	-- The list of guns or of skills to ban (k: banGuns / banSkills): each click bans one or lets it back; changed() after each.
	M.openBans = function(self, k, changed)
		if changed == nil then
			changed = function(_)
			end
		end
		local guns = k == "banGuns"
		local items = (if guns then M.BAN_GUNS:map(function(_, key) return {key = key, label = M_combat_weapons.WEAPONS[key].name, img = M.iconOf(nil, key)} end) else M.SKILL_INFO:map(function(_, s) return {key = s.key, label = s.name, img = s.img, color = s.color} end))
		M.picker = {id = "pk-" .. JS.str(k), title = (if guns then "BANNED GUNS" else "BANNED SKILLS"), items = items, multi = k, sel = 0, changed = changed}
	end

	M.pickerInput = function(self)
		local c = M.kit.click
		local P_ = M.picker
		local n = JS.len(P_.items)
		local cols = (if P_.cols ~= nil then P_.cols else (if (M.renderer.width or 0/0) >= 440 * (M.hudScale(nil) or 0/0) then 3 else 2))
		-- a list longer than the screen: the wheel (a drag, on a phone) or the bar scrolls it; the picked one's kept in sight
		local v = P_.view
		local ci = (if JS.truthy(c and JS.S.startsWith(c, JS.str(P_.id) .. ":")) then JS.S.slice(c, (JS.len(P_.id) or 0/0) + 1) else nil)
		if v and v ~= 0 and v ~= "" and (v.all or 0/0) > (v.rows or 0/0) then
			local step = math.sign((M.input.wheel or 0/0)) + (if ci == "down" then 1 else (if ci == "up" then -1 else 0))
			if step and step ~= 0 and step == step then
				P_.top = math.max(0, math.min((v.all or 0/0) - (v.rows or 0/0), (((if P_.top ~= nil then P_.top else v.top) or 0/0) + step or 0/0)))
			end
			if ci == "up" or ci == "down" or ci == "none" then
				return
			end
		elseif ci == "none" or ci == "up" or ci == "down" then
			return
		end
		local before = P_.sel
		local keep = function(_)
				if not (v and v ~= 0 and v ~= "") or P_.sel == before then
					return
				end
				local row = math.floor((P_.sel or 0/0) / (cols or 0/0))
				local top = (if P_.top ~= nil then P_.top else v.top)
				if row < (top or 0/0) then
					P_.top = row
				elseif row >= (JS.add(top, v.rows) or 0/0) then
					P_.top = row - (v.rows or 0/0) + 1
				end
			end
		if P_.multi and P_.multi ~= 0 and P_.multi ~= "" then
			if M.input:wasPressed("KeyA", "ArrowLeft") then
				P_.sel = math.fmod((JS.add(P_.sel, n) or 0/0) - 1, (n or 0/0))
			end
			if M.input:wasPressed("KeyD", "ArrowRight") then
				P_.sel = math.fmod(((P_.sel or 0/0) + 1 or 0/0), (n or 0/0))
			end
			if M.input:wasPressed("KeyW", "ArrowUp") then
				P_.sel = math.fmod(((P_.sel or 0/0) - (cols or 0/0) + (n or 0/0) or 0/0), (n or 0/0))
			end
			if M.input:wasPressed("KeyS", "ArrowDown") then
				P_.sel = math.fmod((JS.add(P_.sel, cols) or 0/0), (n or 0/0))
			end
			keep(nil)
			local i = (if JS.truthy(c and JS.S.startsWith(c, JS.str(P_.id) .. ":")) then JS.S.slice(c, (JS.len(P_.id) or 0/0) + 1) else nil)
			local k = P_.multi
			if i == "done" or M.input:wasPressed("Escape", "Enter") then
				M.picker = nil
				return
			end
			if i == "clear" then
				JS.set(M.settings, k, JS.arr({length = 0}))
			elseif i == "all" then
				JS.set(M.settings, k, P_.items:map(function(_, it) return it.key end))
			elseif i ~= nil and i ~= "" or M.input:wasPressed("Space") then
				local key
				do
					local _t1 = P_.items[(if i ~= nil then JS.num(i) else P_.sel)]
					key = _t1 and _t1.key
				end
				if not (key and key ~= 0 and key ~= "") then
					return
				end
				if i ~= nil then
					P_.sel = JS.num(i)
				end
				JS.set(M.settings, k, (if JS.truthy(JS.S.includes(M.settings[k], key)) then M.settings[k]:filter(function(_, x) return x ~= key end) else JS.concat(M.settings[k], JS.arr({[0] = key, length = 1}))))
			else
				return
			end
			M.saveSettings(nil)
			P_:changed()
			return
		end
		if M.input:wasPressed("KeyA", "ArrowLeft") then
			P_.sel = math.fmod((JS.add(P_.sel, n) or 0/0) - 1, (n or 0/0))
		end
		if M.input:wasPressed("KeyD", "ArrowRight") then
			P_.sel = math.fmod(((P_.sel or 0/0) + 1 or 0/0), (n or 0/0))
		end
		if M.input:wasPressed("KeyW", "ArrowUp") then
			P_.sel = math.fmod(((P_.sel or 0/0) - (cols or 0/0) + (n or 0/0) or 0/0), (n or 0/0))
		end
		if M.input:wasPressed("KeyS", "ArrowDown") then
			P_.sel = math.fmod((JS.add(P_.sel, cols) or 0/0), (n or 0/0))
		end
		keep(nil)
		local i = (if JS.truthy(c and JS.S.startsWith(c, JS.str(P_.id) .. ":")) then JS.S.slice(c, (JS.len(P_.id) or 0/0) + 1) else nil)
		if i == "close" or M.input:wasPressed("Escape") then
			M.picker = nil
		elseif i ~= nil and i ~= "" or M.input:wasPressed("Enter", "Space") then
			local it = P_.items[(if i ~= nil then JS.num(i) else P_.sel)]
			if JS.truthy(it and it.lock) then
				return
			end
			M.picker = nil
			if it and it ~= 0 and it ~= "" then
				JS.fapply(P_, it.key)
			end
		end
	end

	M.presetIcon = function(self, key)
		local s = M_arena_skins.skinOf(nil, key)
		if JS.truthy(s and s.art) then
			return M_arena_skins.lookIcon(nil, M.images, M_arena_skins.lookOf(nil, key), "head")
		end
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, 22, 22)
			c = _t1[0]
			g = _t1[1]
		end
		g:drawImage((if s and s ~= 0 and s ~= "" then M_arena_skins.skinParts(nil, M.images, s) else M.images).head, -5, 0)
		return c
	end

	M.closetTabs = function(self)
		local now = M.myLookNow(nil)
		local bit = function(_, part, value, name, icon, desc)
				return {kind = "look", part = part, value = value, name = name, img = M_arena_skins.lookIcon(nil, M.images, JS.assign({}, now, {[part] = value}), icon), desc = desc}
			end
		return JS.arr({[0] = {
			label = "LOOKS",
			items = M_arena_skins.SKINS:map(function(_, s)
			if not M.PRESET_ICONS:has(s.key) then
				M.PRESET_ICONS:set(s.key, M.presetIcon(nil, s.key))
			end
			return {kind = "look", part = "preset", value = s.key, name = s.name, img = M.PRESET_ICONS:get(s.key), desc = "A WHOLE LOOK - PUT IT ON"}
		end),
		}, {
			label = "HAIR",
			items = G.Object:entries(M_arena_skins.PARTS.head):map(function(_, _p1)
			local k, n = _p1[0], _p1[1]
			return bit(nil, "head", k, n, "head", "HAIR - THE COLOUR STAYS AS YOU PICKED IT")
		end),
		}, {
			label = "HAIR COLOUR",
			items = M_arena_skins.COLOURS.hair:map(function(_, _p1)
			local c, n = _p1[0], _p1[1]
			return bit(nil, "hair", c, n, "head", (if c and c ~= "" then "HAIR COLOUR" else "THE HAIR IN ITS OWN COLOURS"))
		end),
		}, {
			label = "EYES",
			items = M_arena_skins.COLOURS.eye:map(function(_, _p1)
			local c, n = _p1[0], _p1[1]
			return bit(nil, "eye", c, n, "eyes", (if c and c ~= "" then "EYE COLOUR" else "THE EYES IN THEIR OWN COLOUR"))
		end),
		}, {
			label = "TOP",
			items = G.Object:entries(M_arena_skins.PARTS.body):map(function(_, _p1)
			local k, n = _p1[0], _p1[1]
			return bit(nil, "body", k, n, "body", "A TOP - THE COLOUR STAYS AS YOU PICKED IT")
		end),
		}, {
			label = "TOP COLOUR",
			items = M_arena_skins.COLOURS.top:map(function(_, _p1)
			local c, n = _p1[0], _p1[1]
			return bit(nil, "top", c, n, "body", (if c and c ~= "" then "THE TOP'S MAIN COLOUR" else "THE TOP IN ITS OWN COLOURS"))
		end),
		}, {
			label = "TROUSERS",
			items = G.Object:entries(M_arena_skins.PARTS.legs):map(function(_, _p1)
			local k, n = _p1[0], _p1[1]
			return bit(nil, "legs", k, n, "legs", "TROUSERS AND SHOES")
		end),
		}, length = 7})
	end

	-- put on a look, or one bit of one - and wear it from now on
	M.wearBit = function(self, it)
		local key = (if it.part == "preset" then it.value else M_arena_skins.myKey(nil, JS.assign({}, M.myLookNow(nil), {[it.part] = it.value})))
		M.settings.skin = key
		M.saveSettings(nil)
		M.trainDo(nil, {a = "skin", k = key})
		if (M.locker and M.locker.use) == "closet" then
			M.locker.tabs = M.LOCKERS.closet:tabs()
		end
		return true
	end

	-- the cabinet the player is standing at (training only)
	M.cabinetNear = function(self)
		if M.state ~= "training" or not (M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "") then
			return nil
		end
		for _, d in JS.nextItem, M.level.deco, -1 do
			if not (d.use and d.use ~= 0 and d.use ~= "") then
				continue
			end
			local l = (d.x or 0/0) * 16
			local r = (JS.add(d.x, d.w) or 0/0) * 16
			local floor = (JS.add(d.y, JS.get(d, "h", "get_h")) or 0/0) * 16
			if (M.player.x or 0/0) > l - 4 and (M.player.x or 0/0) < r + 4 and math.abs((M.player.y or 0/0) - floor) < 6 then
				return d
			end
		end
		return nil
	end

	-- the look on show the player's standing at (training: the wardrobe)
	M.mannequinNear = function(self)
		if M.state ~= "training" or not (M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "") or not (M.game.mannequins and M.game.mannequins ~= 0 and M.game.mannequins ~= "") then
			return nil
		end
		local _t1 = M.game.mannequins:find(function(_, m) return math.abs((M.player.x or 0/0) - (m.x or 0/0)) < 10 and math.abs((M.player.y or 0/0) - (m.y or 0/0)) < 8 end)
		return (if _t1 ~= nil then _t1 else nil)
	end

	-- put it on - and wear it from now on (it's YOUR LOOK)
	M.wear = function(self, m)
		M.settings.skin = m.mannequin
		M.saveSettings(nil)
		M.trainDo(nil, {a = "skin", k = m.mannequin})
	end

	-- the wardrobe: each look on a little stand, turned to face you, its name over it ("E - WEAR" by the one you're at)
	M.drawWardrobe = function(self, ctx)
		if M.state ~= "training" or not (M.game.mannequins and M.game.mannequins ~= 0 and M.game.mannequins ~= "") then
			return
		end
		local near = not (M.locker and M.locker ~= 0 and M.locker ~= "") and M.mannequinNear(nil)
		for _, m in JS.of(M.game.mannequins) do
			m.facing = (if (M.player.x or 0/0) < (m.x or 0/0) then -1 else 1)
			local x = math.floor((m.x or 0/0) + 0.5)
			local y = math.floor((m.y or 0/0) + 0.5)
			local on = (if M.player.skin ~= nil then M.player.skin else "crimson") == m.mannequin
			ctx.fillStyle = "#1a1e28"
			ctx:fillRect(x - 7, y - 2, 15, 2)
			ctx.fillStyle = (if on then "#ffd25a" else "#5a6478")
			ctx:fillRect(x - 7, y - 2, 15, 1)
			m.y = y - 2
			m:draw(ctx)
			m.y = y
			if m == near or on then
				local t = (if m == near and not on then "E - WEAR" else m.name)
				local tx = math.floor(x - (M_ui_font.textWidth(nil, t) or 0/0) / 2 + 0.5)
				local ty = math.floor(y - 42 + (if m == near then math.sin((M.game.time or 0/0) * 4) else 0) + 0.5)
				M_ui_font.drawText(nil, ctx, t, tx, ty, 1, (if on then "#ffd25a" else "#8aff9a"))
			end
		end
	end

	M.openLocker = function(self, d)
		local tabs = M.LOCKERS[d.use]:tabs()
		local m
		do
			local _t1 = M.lockerLeft[d.use]
			m = (if _t1 ~= nil then _t1 else {tab = 0, sel = 0, scroll = 0})
		end
		local tab = math.min((m.tab or 0/0), (JS.len(tabs) or 0/0) - 1)
		local sel = math.min((m.sel or 0/0), (JS.len(tabs[tab].items) or 0/0) - 1)
		M.locker = {
				use = d.use,
				tabs = tabs,
				tab = tab,
				sel = sel,
				scroll = m.scroll,
				flash = nil,
				fresh = true,
				cols = 5,
				rows = 3,
				tabRects = JS.arr({length = 0}),
				cellRects = JS.arr({length = 0}),
			}
	end

	-- what's already yours (marked in the panel)
	M.owned = function(self, it)
		local f = M.player
		if it.kind == "gun" then
			return (f.gun and f.gun.def.key) == it.key
		end
		if it.kind == "melee" then
			return f.melee.def.key == it.key
		end
		if it.kind == "skill" then
			return (if f.skill ~= nil then f.skill else nil) == it.key
		end
		if it.kind == "nades" then
			return f.nade == it.key and (f.grenades or 0/0) > 0
		end
		if it.kind == "look" then
			return (if it.part == "preset" then (M.settings.skin or "crimson") == it.value else M.myLookNow(nil)[it.part] == it.value)
		end
		return false
	end

	M.takeItem = function(self, it, f)
		if f == nil then
			f = M.player
		end
		if it.kind == "look" then
			return f == M.player and M.wearBit(nil, it)
		end
		if f == M.player and (M.locker and M.locker.use) == "shop" then
			return M.buyItem(nil, it)
		end
		if f == M.player and M_arena_online.online.isClient then
			M_arena_online.online:sendTake(it.kind, (if it.key ~= nil then it.key else nil))
			return true
		end
		if it.kind == "cooldown" and f == M.player and not M.isAdmin(nil, M.myRole(nil)) then
			return false
		end
		if it.kind == "gun" then
			f:give(it.key, (JS.get(it.def, "magSize", "get_magSize") or 0/0) * 6)
			f:select(f:slotFor(it.def))
		elseif it.kind == "melee" then
			f:giveMelee(M_combat_melee.MELEE[it.key])
			f:select(1)
		elseif it.kind == "nades" then
			f.nade = it.key
			f.grenades = 4
		elseif it.kind == "ammo" then
			for _, w in JS.nextItem, JS.arr({[0] = f.gun, length = 1}), -1 do
				if not (w and w ~= 0 and w ~= "") then
					continue
				end
				w.ammo = JS.get(w, "magSize", "get_magSize")
				w.ammoSource:give(nil, math.max(0, (JS.get(w, "magSize", "get_magSize") or 0/0) * 6 - (JS.get(w, "reserve", "get_reserve") or 0/0)))
			end
		elseif it.kind == "skill" then
			f:uncloak()
			f:dropDecoy()
			f.bow = nil
			f.mura = nil
			f.blaze = nil
			f.gal = nil
			f.summon = nil
			f.lockOn = nil
			f.barrier = nil
			f.card = nil
			f.powered = nil
			f.hackCast = nil
			f.sande = nil
			f.batCast = nil
			f.wraith = nil
			f.chidori = nil
			if f.octo and f.octo ~= 0 and f.octo ~= "" then
				f:octoEnd()
			end
			f.steal = nil
			f.stolen = nil
			f.phase = nil
			f.deflect = nil
			f.ea = nil
			f.xc = nil
			f.jc = nil
			f.adaptCast = nil
			f.skill = it.key
			f.skillCD = 0
			f.hook = nil
		elseif it.kind == "cooldown" then
			M.trainCfg.cooldowns = not M.trainCfg.cooldowns
			f.skillCD = 0
		elseif it.kind == "heal" then
			f.hp = f.maxHp
			M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 10, 0, -1, "#8aff9a")
		elseif it.kind == "drink" then
			f.stamina = 100
			f.winded = false
			f.boostT = 15
			M.game.fx:sparks(f.x, (f.y or 0/0) - 14, 8, 0, -1, "#8ff0ff")
		else
			return false
		end
		return true
	end

	-- The panel's keys and mouse: 1-9 or a click for the tabs; arrows / WASD
	-- round the grid (the wheel scrolls it); ENTER, SPACE or a click takes it.
	M.lockerInput = function(self, dt)
		local L = M.locker
		if M.state ~= "training" and M.state ~= "lobby" and not (L.use == "shop" and M.canBuy(nil, M.player)) then
			M.locker = nil
			return
		end
		if M.paused then
			return
		end
		if L.flash and L.flash ~= 0 and L.flash ~= "" then
			L.flash.t = (L.flash.t or 0/0) - (dt or 0/0)
		end
		if L.fresh and L.fresh ~= 0 and L.fresh ~= "" then
			L.fresh = false
			return
		end
		if M.trainEdit and M.trainEdit ~= 0 and M.trainEdit ~= "" then
			M.trainTyping(nil)
			return
		end
		do
		local _t1 = L.tabs[L.tab]
			if JS.truthy(_t1 and _t1.custom) then
				M.trainTabInput(nil, L.tabs[L.tab].custom)
			end
		end
		if M.input:wasPressed("KeyE", "Mouse2", "Tab") or L.use == "shop" and M.input:wasPressed("KeyB") or M.kit.click == "lk:close" then
			M.locker = nil
			M.trainEdit = nil
			return
		end
		local setTab = function(_, i)
				if i == L.tab then
					return
				end
				L.tab = i
				L.sel = 0
				L.scroll = 0
			end
		for i = 0, math.min(9, (JS.len(L.tabs) or 0/0)) - 1e-9 do
			if M.input:wasPressed("Digit" .. JS.str(i + 1)) then
				setTab(nil, i)
			end
		end
		local items = L.tabs[L.tab].items
		local n = JS.len(items)
		if M.input:wasPressed("KeyA", "ArrowLeft") then
			L.sel = math.max(0, (L.sel or 0/0) - 1)
		end
		if M.input:wasPressed("KeyD", "ArrowRight") then
			L.sel = math.min((n or 0/0) - 1, ((L.sel or 0/0) + 1 or 0/0))
		end
		if M.input:wasPressed("KeyW", "ArrowUp") then
			L.sel = math.max(0, (L.sel or 0/0) - (L.cols or 0/0))
		end
		if M.input:wasPressed("KeyS", "ArrowDown") then
			L.sel = math.min((n or 0/0) - 1, (JS.add(L.sel, L.cols) or 0/0))
		end
		local rowsAll = math.ceil((n or 0/0) / (L.cols or 0/0))
		if M.input.wheel and M.input.wheel ~= 0 and M.input.wheel == M.input.wheel then
			L.scroll = math.max(0, math.min(rowsAll - (L.rows or 0/0), ((L.scroll or 0/0) + math.sign((M.input.wheel or 0/0)) or 0/0)))
		end
		local take = M.input:wasPressed("Enter", "Space")
		if M.input.mouse.active then
			local mx = (M.input.mouse.x or 0/0) * (M.renderer.dpr or 0/0)
			local my = (M.input.mouse.y or 0/0) * (M.renderer.dpr or 0/0)
			local sl = (if M.touch then 16 * (M.renderer.dpr or 0/0) else 0)
			local inside = function(_, r, k)
					if k == nil then
						k = sl
					end
					return mx >= (r.x0 or 0/0) - (k or 0/0) and mx < ((r.x1 or 0/0) + (k or 0/0) or 0/0) and my >= (r.y0 or 0/0) - (k or 0/0) and my < ((r.y1 or 0/0) + (k or 0/0) or 0/0)
				end
			if M.touch and M.input:wasPressed("Mouse0") and L.panel and L.panel ~= 0 and L.panel ~= "" and not inside(nil, L.panel, 0) and not (M.kit.hover and M.kit.hover ~= 0 and M.kit.hover ~= "") then
				M.locker = nil
				M.trainEdit = nil
				return
			end
			local moved = M.input.mouse.x ~= JS.statics(M.lockerInput).lx or M.input.mouse.y ~= JS.statics(M.lockerInput).ly
			JS.statics(M.lockerInput).lx = M.input.mouse.x
			JS.statics(M.lockerInput).ly = M.input.mouse.y
			local cell
			do
				local _t2 = L.cellRects:find(function(_, r) return inside(nil, r, 0) end)
				cell = (if _t2 ~= nil then _t2 else L.cellRects:find(function(_, r) return inside(nil, r) end))
			end
			if cell and cell ~= 0 and cell ~= "" and moved then
				L.sel = cell.i
			end
			if M.input:wasPressed("Mouse0") then
				local tab
				do
					local _t2 = L.tabRects:find(function(_, r) return inside(nil, r, 0) end)
					tab = (if _t2 ~= nil then _t2 else L.tabRects:find(function(_, r) return inside(nil, r) end))
				end
				if tab and tab ~= 0 and tab ~= "" then
					setTab(nil, tab.i)
				elseif cell and cell ~= 0 and cell ~= "" then
					L.sel = cell.i
					take = true
				end
			end
		end
		-- keep the pick in view
		local row = math.floor((L.sel or 0/0) / (L.cols or 0/0))
		if not (M.input.wheel and M.input.wheel ~= 0 and M.input.wheel == M.input.wheel) then
			L.scroll = math.max(math.min((L.scroll or 0/0), row), row - (L.rows or 0/0) + 1)
		end
		local it = L.tabs[L.tab].items[L.sel]
		if take and it and it ~= 0 and it ~= "" and M.takeItem(nil, it) then
			L.flash = {tab = L.tab, i = L.sel, t = 0.35}
		end
		do
			local _t2 = L.use
			JS.set(M.lockerLeft, _t2, {tab = L.tab, sel = L.sel, scroll = L.scroll})
		end
	end

	-- The panel: the cabinet's name, its tabs, a grid of what's in the open one
	-- (icon and name; yours marked green), and what the picked one is.
	M.drawLocker = function(self, ctx, hu, W, H)
		if M.locker.use == "all" then
			return M.drawLockerAt(nil, ctx, hu, W, H)
		end
		M.kit:big(function(_, b) return M.drawLockerAt(nil, ctx, b, W, H) end)
	end

	M.drawLockerAt = function(self, ctx, u, W, H)
		local L = M.locker
		local def = M.LOCKERS[L.use]
		local K = M_ui_kit.K
		local rectOf = function(_, x, y, w, h, i)
				return {i = i, x0 = (x or 0/0) * (u or 0/0), y0 = (y or 0/0) * (u or 0/0), x1 = (JS.add(x, w) or 0/0) * (u or 0/0), y1 = (JS.add(y, h) or 0/0) * (u or 0/0)}
			end
		local small = function(_, t, x, y, color, o)
				if o == nil then
					o = {}
				end
				return M.kit:text(t, (x or 0/0) * (u or 0/0), (y or 0/0) * (u or 0/0), JS.assign({}, {small = true, color = color}, o))
			end
		M.kit:shade(0.6)
		local thumb = not not M.touch
		local tabH = (if thumb then (if L.use == "all" then 17 else 20) else 13)
		local foot = (if thumb and L.use == "closet" then 8 else 32)
		local you = (if L.use == "closet" then (if thumb then 82 else 92) else 0)
		local Wd = (W or 0/0) / (u or 0/0)
		local Hd = (H or 0/0) / (u or 0/0)
		local pw = math.min((M.kit.room or 0/0) / (u or 0/0) - (if thumb then 8 else 16), 420 + you)
		local ph = math.min(Hd - (if thumb then 8 else 16), (if L.use == "all" then 276 else 246))
		local x0 = math.floor((Wd - pw) / 2 + 0.5)
		local y0 = math.floor((Hd - ph) / 2 + 0.5)
		M.kit:panel(x0 * (u or 0/0), y0 * (u or 0/0), pw * (u or 0/0), ph * (u or 0/0), {title = def.name})
		L.panel = rectOf(nil, x0, y0, pw, ph)
		if L.use == "shop" then
			M.kit:text("$ " .. JS.str((if M.player.money ~= nil then M.player.money else 0)), (x0 + pw - 34) * (u or 0/0), (y0 + 7) * (u or 0/0), {color = K.green, align = "right"})
		end
		if thumb then
			M.kit:shut("lk:close", x0 * (u or 0/0), y0 * (u or 0/0), pw * (u or 0/0))
		else
			M.kit:button("lk:close", (x0 + pw - 24) * (u or 0/0), (y0 + 4) * (u or 0/0), 18 * (u or 0/0), 15 * (u or 0/0), "X", {kind = "danger"})
		end
		-- the tabs
		local gx = x0 + 8 + you
		local tx = gx
		local ty = y0 + 23
		L.tabRects = JS.arr({length = 0})
		local words = L.tabs:reduce(function(_, a, t) return ((a or 0/0) + (M.kit:width(t.label, {small = true, weight = 2}) or 0/0) / (u or 0/0) or 0/0) + 3 end, 0)
		local tabPad = (if thumb and L.use ~= "all" then math.max(9, math.min(20, (x0 + pw - 7 - gx - (words or 0/0)) / (JS.len(L.tabs) or 0/0))) else 12)
		L.tabs:forEach(function(_, t, i)
				local on = i == L.tab
				local w = (M.kit:width(t.label, {small = true, weight = 2}) or 0/0) / (u or 0/0) + tabPad
				if tx + w > x0 + pw - 8 then
					tx = gx
					ty = ty + (tabH + (if thumb then 3 else 2))
				end
				M.kit:box(tx * (u or 0/0), ty * (u or 0/0), w * (u or 0/0), tabH * (u or 0/0), (if on then K.blue else K.soft), 6.5 * (u or 0/0))
				M.kit:text(t.label, (tx + w / 2) * (u or 0/0), (ty + 4.1 + (tabH - 13) / 2) * (u or 0/0), {small = true, weight = 2, color = (if on then "#ffffff" else K.muted), align = "center", raw = true, edge = false})
				L.tabRects:push(rectOf(nil, tx, ty, w, tabH, i))
				tx = tx + (w + 3)
			end)
		if you and you ~= 0 and you == you then
			local bh = ph - 32
			local pic = M.youNow(nil)
			M.kit:box((x0 + 8) * (u or 0/0), (y0 + 23) * (u or 0/0), (you - 8) * (u or 0/0), bh * (u or 0/0), K.tile, 6 * (u or 0/0))
			M.kit:box((x0 + 20) * (u or 0/0), (y0 + 23 + bh - 25) * (u or 0/0), (you - 32) * (u or 0/0), 6 * (u or 0/0), "rgba(0, 0, 0, 0.35)", 3 * (u or 0/0))
			local z = 2 * (u or 0/0)
			ctx:drawImage(pic, math.floor((x0 + 8 + (you - 8) / 2) * (u or 0/0) - (pic.width or 0/0) * z / 2 + 0.5), math.floor((y0 + 23 + bh - 22) * (u or 0/0) - (pic.height or 0/0) * z + 0.5), (pic.width or 0/0) * z, (pic.height or 0/0) * z)
			small(nil, M_arena_skins.skinName(nil, M.settings.skin), x0 + 8 + (you - 8) / 2, y0 + 23 + bh - 12, K.text, {align = "center", weight = 2, max = (you - 12) * (u or 0/0)})
		end
		-- a room tab (training): its own contents
		if JS.truthy(L.tabs[L.tab].custom) then
			L.cellRects = JS.arr({length = 0})
			M.drawTrainTab(nil, L.tabs[L.tab].custom, ctx, u, x0 + 8, ty + tabH + 8, pw - 16, y0 + ph - 8 - (ty + tabH + 8))
			return
		end
		-- the grid
		local items = L.tabs[L.tab].items
		local ch
		do
			local _t1 = def.cell and JS.get(def.cell, "h", "get_h")
			ch = (if _t1 ~= nil then _t1 else 36)
		end
		local imgH
		do
			local _t1 = def.cell and def.cell.img
			imgH = (if _t1 ~= nil then _t1 else 17)
		end
		local gap = 4
		local gy = ty + tabH + 5
		local gh = y0 + ph - foot - gy
		local gw = pw - 18 - you
		L.cols = math.max(1, math.floor((gw + gap) / ((if thumb and you and you ~= 0 and you == you then 64 else 76) + gap)))
		local cw = (gw - gap * ((L.cols or 0/0) - 1)) / (L.cols or 0/0)
		L.rows = math.max(1, math.floor((gh + gap) / ((ch or 0/0) + gap or 0/0)))
		local rowsAll = math.ceil((JS.len(items) or 0/0) / (L.cols or 0/0))
		L.scroll = math.max(0, math.min((L.scroll or 0/0), rowsAll - (L.rows or 0/0)))
		L.cellRects = JS.arr({length = 0})
		items:forEach(function(_, it, i)
				local r = math.floor((i or 0/0) / (L.cols or 0/0)) - (L.scroll or 0/0)
				local c = math.fmod((i or 0/0), (L.cols or 0/0))
				if r < 0 or r >= (L.rows or 0/0) then
					return
				end
				local cx = gx + c * (cw + gap)
				local cy = gy + r * ((ch or 0/0) + gap or 0/0)
				local on = i == L.sel
				local soon = it.kind == "soon"
				local have = M.owned(nil, it)
				local flash = (((if L.flash and L.flash ~= 0 and L.flash ~= "" and L.flash == L.flash then L.flash.tab == L.tab else L.flash)) and L.flash.i == i) and ((L.flash.t or 0/0) > 0)
				M.kit:box(cx * (u or 0/0), cy * (u or 0/0), cw * (u or 0/0), (ch or 0/0) * (u or 0/0), (if flash then "#1f5a48" else (if on then K.on else K.tile)), 5 * (u or 0/0), (if have then "#35c98a" else (if on then K.blue else nil)), u)
				M.kit:surface(cx * (u or 0/0), cy * (u or 0/0), cw * (u or 0/0), (ch or 0/0) * (u or 0/0), true)
				if you == 0 then
					M.kit:box((cx + 3) * (u or 0/0), (cy + 3) * (u or 0/0), (cw - 6) * (u or 0/0), ((imgH or 0/0) + 3 or 0/0) * (u or 0/0), K.night, 3 * (u or 0/0))
				end
				if it.img and it.img ~= 0 and it.img ~= "" then
					local iw = M_combat_gunart.artW(nil, it.img)
					local ih = M_combat_gunart.artH(nil, it.img)
					local res = (if it.img.res ~= nil then it.img.res else 1)
					local fits = math.min(2, (cw - 10) / (iw or 0/0), ((imgH or 0/0) - 1) / (ih or 0/0))
					local sc = (if thumb then fits else math.max(1, math.floor(fits * (u or 0/0) * (res or 0/0))) / ((u or 0/0) * (res or 0/0)))
					ctx.globalAlpha = (if soon then 0.4 else 1)
					ctx:drawImage(it.img, math.floor((cx + (cw - (iw or 0/0) * sc) / 2) * (u or 0/0) + 0.5), math.floor((cy + 4.5 + ((imgH or 0/0) - (ih or 0/0) * sc) / 2) * (u or 0/0) + 0.5), math.floor((iw or 0/0) * sc * (u or 0/0) + 0.5), math.floor((ih or 0/0) * sc * (u or 0/0) + 0.5))
					ctx.globalAlpha = 1
				else
					M.kit:text("?", (cx + cw / 2) * (u or 0/0), (cy + 8) * (u or 0/0), {color = "#c3cfec", align = "center", raw = true, edge = false})
				end
				small(nil, it.name, cx + cw / 2, (cy + (ch or 0/0) or 0/0) - 9, (if soon then K.faint else (if on then "#a9c3ff" else K.text)), {align = "center", weight = 2, max = (cw - 6) * (u or 0/0)})
				if it.price ~= nil then
					small(nil, JS.str(it.price), cx + 6, cy + 5, (if ((if M.player.money ~= nil then M.player.money else 0) or 0/0) >= (it.price or 0/0) then "#ffd25a" else "#ff8a98"), {raw = true, edge = false, weight = 2})
				end
				L.cellRects:push(rectOf(nil, cx, cy, cw, ch, i))
			end)
		if rowsAll > (L.rows or 0/0) then
			-- a bar down the right: where in the list
			local bx = x0 + pw - 6
			local k = (L.rows or 0/0) / rowsAll
			M.kit:box(bx * (u or 0/0), gy * (u or 0/0), 3 * (u or 0/0), gh * (u or 0/0), K.soft, 1.5 * (u or 0/0))
			M.kit:box(bx * (u or 0/0), (gy + gh * (L.scroll or 0/0) / rowsAll) * (u or 0/0), 3 * (u or 0/0), math.max(8, gh * k) * (u or 0/0), "#4f66ad", 1.5 * (u or 0/0))
		end
		-- what the picked one is
		local it = items[L.sel]
		if not (it and it ~= 0 and it ~= "") or foot < 32 then
			return
		end
		M.kit:text(it.name, gx * (u or 0/0), (y0 + ph - 25) * (u or 0/0), {size = 0.8, color = K.text})
		if M.owned(nil, it) then
			small(nil, "YOURS", gx + (M.kit:width(it.name, {size = 0.8}) or 0/0) / (u or 0/0) + 8, y0 + ph - 24.5, K.green, {weight = 2})
		end
		local info = (if it.desc ~= nil then it.desc else "")
		if it.kind == "gun" then
			local d = it.def
			local dmg = math.floor((JS.get(d, "damage", "get_damage") or 0/0) * 0.36 * (M_arena_fighter.gunMul(nil, d) or 0/0) * (M.settings.dmg or 0/0) + 0.5)
			do
				local _t1 = M_combat_weapons.WEAPON_CLASSES:find(function(_, c) return c.cls == d.cls end)
				info = JS.str(JS.S.toUpperCase(((_t1 and _t1.label) or d.cls))) .. "  -  DAMAGE " .. JS.str(dmg) .. JS.str((if (d.pellets or 0/0) > 1 then " X" .. JS.str(d.pellets) else "")) .. "  -  " .. JS.str(math.floor(60 / (d.fireInterval or 0/0) + 0.5)) .. " RPM" .. JS.str((if d.auto and d.auto ~= 0 and d.auto ~= "" then " AUTO" else "")) .. "  -  MAG " .. JS.str(JS.get(d, "magSize", "get_magSize"))
			end
		elseif it.kind == "melee" then
			info = "MELEE  -  DAMAGE " .. JS.str(math.floor((JS.get(it.def, "damage", "get_damage") or 0/0) * 1.5 + 0.5)) .. "  -  REACH " .. JS.str(JS.get(it.def, "reach", "get_reach")) .. "  -  " .. JS.str((if (it.def.hands or 0/0) > 1 then "TWO HANDS" else "ONE HAND"))
		end
		small(nil, info, gx, y0 + ph - 13, K.muted, {max = (pw - 16 - you) * (u or 0/0)})
	end

	M.youNow = function(self)
		if M.youFor == M.settings.skin and M.youPic and M.youPic ~= 0 and M.youPic ~= "" then
			return M.youPic
		end
		M.youFor = M.settings.skin
		local c, g
		do
			local _t1 = M_engine_pixel.makeCanvas(nil, 36, 44)
			c = _t1[0]
			g = _t1[1]
		end
		local f = M.emptyHanded(nil, "", M.settings.skin)
		f:reset(18, 43)
		f.onGround = true
		f.facing = 1
		f.aim = 0
		f.gun = nil
		f.slot = 1
		f:draw(g)
		M.youPic = c
		return c
	end

	-- "E - GUN LOCKER" over the cabinet you're at
	M.drawCabinetPrompt = function(self, ctx)
		local d = not (M.locker and M.locker ~= 0 and M.locker ~= "") and M.cabinetNear(nil)
		if not (d and d ~= 0 and d ~= "") then
			return
		end
		local t = "E - " .. JS.str(M.LOCKERS[d.use].name)
		local x = math.floor(((d.x or 0/0) + (d.w or 0/0) / 2 or 0/0) * 16 - (M_ui_font.textWidth(nil, t) or 0/0) / 2 + 0.5)
		local y = math.floor((d.y or 0/0) * 16 - 9 + math.sin((M.game.time or 0/0) * 4) + 0.5)
		M_ui_font.drawText(nil, ctx, t, x, y, 1, "#ffd25a")
	end

	-- The main game's DPS meter (top right), for training.
	M.drawMeter = function(self, ctx, u, W)
		local px = function(_, x, y, w, h, c)
				ctx.fillStyle = c
				ctx:fillRect(math.floor((x or 0/0) * (u or 0/0) + 0.5), math.floor((y or 0/0) * (u or 0/0) + 0.5), math.floor((w or 0/0) * (u or 0/0) + 0.5), math.floor((h or 0/0) * (u or 0/0) + 0.5))
			end
		local text = function(_, t, x, y, c, size)
				if size == nil then
					size = 1
				end
				return M_ui_font.drawText(nil, ctx, G.String(nil, t), math.floor((x or 0/0) * (u or 0/0) + 0.5), math.floor((y or 0/0) * (u or 0/0) + 0.5), (u or 0/0) * (size or 0/0), c)
			end
		local s = M.stats
		local w = 80
		local x = ((W or 0/0) - (G.hostSafe(nil, 1) or 0/0)) / (u or 0/0) - w - 6
		local y = (if M.touch then math.floor(106 * (M.renderer.dpr or 0/0) / (u or 0/0) + 0.5) else 52)
		local rows = (if s.hits and s.hits ~= 0 and s.hits == s.hits then JS.arr({[0] = JS.arr({[0] = "DAMAGE", (math.floor((s.burst or 0/0) + 0.5)), length = 2}), JS.arr({[0] = "TIME", JS.str(JS.S.toFixed(s.time, 1)) .. " S", length = 2}), JS.arr({[0] = "PEAK/S", (math.floor((s.peak or 0/0) + 0.5)), length = 2}), JS.arr({[0] = "HEAD", JS.str(math.floor(100 * (s.heads or 0/0) / (s.hits or 0/0) + 0.5)) .. "%", length = 2}), (JS.arr({[0] = "RANGE", JS.str(math.floor((s.dist or 0/0) + 0.5)) .. " M", length = 2})), length = 5}) else JS.arr({length = 0}))
		-- no panel: the figures on whatever's behind them, with a shadow to read by. Not in a burst, they sink back.
		local say = function(_, t, tx, ty, col, size)
				text(nil, t, (tx or 0/0) + 0.5, (ty or 0/0) + 0.5, "rgba(0, 0, 0, 0.75)", size)
				text(nil, t, tx, ty, col, size)
			end
		ctx:save()
		ctx.globalAlpha = (if s.going then 0.95 else 0.55)
		local right = function(_, t, tx, ty, col, size)
				return M.kit:text(t, (tx or 0/0) * (u or 0/0), (ty or 0/0) * (u or 0/0), {small = size == 1, size = 1.3, color = col, align = "right", weight = (if size == 1 then 2 else 3)})
			end
		right(nil, "DPS", x + w, y, "#c8d0ba", 1)
		local dps = G.String(nil, math.floor((s.dps or 0/0) + 0.5))
		right(nil, dps, x + w - 18, y - 3, (if s.going then "#ffd84a" else "#e8e2d0"), 2)
		-- how the burst's going: lit while you're at it, running out when you stop
		local k = (if s.going then math.max(0, 1 - ((G.performance:now() or 0/0) / 1000 - (s.lastT or 0/0)) / 2.5) else 0)
		if k > 0 then
			px(nil, x + w * (1 - k), y + 9, w * k, 1, "#ffd84a")
		end
		rows:forEach(function(_, _p1, i)
				local key, v = _p1[0], _p1[1]
				say(nil, key, x, y + 13 + (i or 0/0) * 7, "#aab09c")
				right(nil, v, x + w, y + 13 + (i or 0/0) * 7, "#e8e2d0", 1)
			end)
		-- what you're taking, while you are
		if (s.takenDps or 0/0) > 0 then
			local taken = G.String(nil, math.floor((s.takenDps or 0/0) + 0.5))
			local ty = y + 13 + rows.length * 7 + 1
			say(nil, "TAKING", x, ty, "#ff9a8a")
			right(nil, taken, x + w, ty, "#ff7a6a", 1)
		end
		ctx:restore()
	end

	M.pickMode = function(self, m)
		if m.key == "single" then
			M.state = "title"
			M.menuSel = M.OPTIONS.length
			return
		end
		if m.key == "training" then
			M.startTraining(nil)
			return
		end
		if m.key == "multi" then
			M_arena_online.openOnline(nil)
			return
		end
		M.soonMode = m
		M.state = "soon"
	end

	M.mainMenuInput = function(self)
		local n = M.MENU_ITEMS.length
		if M.input:wasPressed("KeyW", "ArrowUp") then
			M.modeSel = math.fmod(M.modeSel + n - 1, n)
		end
		if M.input:wasPressed("KeyS", "ArrowDown") then
			M.modeSel = math.fmod(M.modeSel + 1, n)
		end
		if JS.truthy(M.kit.hover and JS.S.startsWith(M.kit.hover, "mode:")) and (M.input.mouse.x ~= JS.statics(M.mainMenuInput).lx or M.input.mouse.y ~= JS.statics(M.mainMenuInput).ly) then
			M.modeSel = JS.num(JS.S.slice(M.kit.hover, 5))
		end
		JS.statics(M.mainMenuInput).lx = M.input.mouse.x
		JS.statics(M.mainMenuInput).ly = M.input.mouse.y
		if JS.truthy(M.kit.click and JS.S.startsWith(M.kit.click, "mode:")) then
			return M.pickMode(nil, M.MENU_ITEMS[JS.num(JS.S.slice(M.kit.click, 5))])
		end
		if M.kit.click == "open-sound" then
			M.soundPanel = true
			return
		end
		if M.input:wasPressed("Enter", "Space") then
			M.pickMode(nil, M.MENU_ITEMS[M.modeSel])
		end
	end

	M.drawMainMenu = function(self, ctx, u, W, H)
		M.kit:shade(0.5)
		-- (the title and the buttons, together in the middle of what's above the hints)
		local y = math.max(8 * (u or 0/0), math.floor(((H or 0/0) - 13 * (u or 0/0) - (78 + M.MENU_ITEMS.length * 37) * (u or 0/0)) / 2 + 0.5))
		M.kit:text("PIXEL TRIGGER", (W or 0/0) / 2, y, {size = 5, color = M_ui_kit.K.gold, align = "center"})
		y = y + 40 * (u or 0/0)
		M.kit:hazard((W or 0/0) / 2 - 130 * (u or 0/0), y, 260 * (u or 0/0), 4 * (u or 0/0))
		y = y + 10 * (u or 0/0)
		M.kit:text("LAB BRAWL", (W or 0/0) / 2, y, {size = 2, color = M_ui_kit.K.teal, align = "center"})
		y = y + 28 * (u or 0/0)
		local bw = math.min((W or 0/0) - 24 * (u or 0/0), 300 * (u or 0/0))
		local bh = 32 * (u or 0/0)
		local x = math.floor((W or 0/0) / 2 - bw / 2 + 0.5)
		M.MENU_ITEMS:forEach(function(_, m, i)
				M.kit:button("mode:" .. JS.str(i), x, y, bw, bh, m.name, {size = 2, sub = (if m.soon then "COMING SOON" else m.desc), selected = M.modeSel == i})
				y = y + (bh + 5 * (u or 0/0))
			end)
		M.kit:button("open-sound", (W or 0/0) - 70 * (u or 0/0), (H or 0/0) - 34 * (u or 0/0), 64 * (u or 0/0), 16 * (u or 0/0), "SOUND")
		M.kit:hints("W S / MOUSE  CHOOSE      ENTER / CLICK  GO")
	end

	-- A mode that isn't built yet: what it's going to be.
	M.drawSoon = function(self, ctx, u, W, H)
		M.kit:shade(0.72)
		local m = M.soonMode
		local pw = math.min((W or 0/0) - 16 * (u or 0/0), 340 * (u or 0/0))
		local ph = 26 * (u or 0/0) + (JS.len(m.soon) or 0/0) * 10 * (u or 0/0) + 30 * (u or 0/0)
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local py = math.floor((H or 0/0) / 2 - ph / 2 + 0.5)
		local y = M.kit:panel(px, py, pw, ph, {title = m.name, note = "COMING SOON", noteColor = M_ui_kit.K.red})
		m.soon:forEach(function(_, l, i)
				return M.kit:text(l, (W or 0/0) / 2, (y or 0/0) + (i or 0/0) * 10 * (u or 0/0), {small = true, color = (if i and i ~= 0 and i ~= "" then M_ui_kit.K.muted else M_ui_kit.K.text), align = "center"})
			end)
		y = (y or 0/0) + ((JS.len(m.soon) or 0/0) * 10 * (u or 0/0) + 8 * (u or 0/0))
		M.kit:button("back", (W or 0/0) / 2 - 50 * (u or 0/0), y, 100 * (u or 0/0), 18 * (u or 0/0), "BACK", {kind = "danger"})
	end

	-- ---------- online ----------
	-- (see online.js) A match over the network: everyone's fighters made from the
	-- host's list - the players, then bots - on the host's map; the host runs it,
	-- the others only draw it.
	M.startNetMatch = function(self, roster, mapKey, me, host)
		M.loadMap(nil, mapKey)
		M.game.fighters = roster:map(function(_, r, i)
				local f = M_arena_fighter.Fighter.new(M.game, M.images, r)
				f.nid = (i or 0/0) + 1
				f.team = (if r.team ~= nil then r.team else i)
				f.peer = (if r.peer ~= nil then r.peer else nil)
				return f
			end)
		do
			local _t1 = M.game.fighters:find(function(_, f) return f.peer == me end)
			M.player = (if _t1 ~= nil then _t1 else M.game.fighters[0])
		end
		for _, f in JS.nextItem, M.game.fighters, -1 do
			f.deaths = 0
			if not M.skillOK(nil, f.skill) then
				f.skill = nil
			end
		end
		if not (M.settings.skills and M.settings.skills ~= 0 and M.settings.skills == M.settings.skills) then
			for _, f in JS.nextItem, M.game.fighters, -1 do
				f.skill = nil
			end
		end
		M.bots = (if host and host ~= 0 and host ~= "" then M.game.fighters:filter(function(_, f) return f.bot end):map(function(_, f, i) return M_arena_ai.Bot.new(M.game, f, (0.9 + (i or 0/0) * 0.04) * (M.settings.skill or 0/0)) end) else JS.arr({length = 0}))
		M.matchSetup(nil)
		M.game.walkover = false
		M.game.leftMatch = JS.arr({length = 0})
		M.locker = nil
		M.paused = false
		M.startRound(nil)
	end

	-- someone coming into a match that's going on (online; the host): in for the round about to start
	M.addNetFighter = function(self, r, nid)
		local f = M_arena_fighter.Fighter.new(M.game, M.images, r)
		f.nid = nid
		f.team = r.team
		f.peer = r.peer
		f.deaths = 0
		if not (M.settings.skills and M.settings.skills ~= 0 and M.settings.skills == M.settings.skills) or not M.skillOK(nil, f.skill) then
			f.skill = nil
		end
		M.game.fighters:push(f)
	end

	-- a room setting changed in an online room (no backdrop to redo, as on the setup screen)
	M.changeNetSetting = function(self, i, dir)
		local k, vals
		do
			local _t1 = M.OPTIONS[i]
			k = _t1[0]
			vals = _t1[2]
		end
		local at = vals:findIndex(function(_, _p1)
				local v = _p1[0]
				return v == M.settings[k]
			end)
		JS.set(M.settings, k, vals[math.fmod(((JS.add(at, dir) or 0/0) + (JS.len(vals) or 0/0) or 0/0), (JS.len(vals) or 0/0))][0])
		M.saveSettings(nil)
	end

	M.frame = function(self, now)
		G.requestAnimationFrame(nil, M.frame)
		do
			local _ok1, _s1, _v1 = JS.pcall(function()
				if M.frozen then
					M.drawFrame(nil)
				elseif M_arena_online.online.active then
					M.runFor(nil, ((now or 0/0) - (M.last or 0/0)) / 1000, true)
				else
					M.tick(nil, math.min(0.03333333333333333, ((now or 0/0) - (M.last or 0/0)) / 1000))
				end
			end)
			if not _ok1 then
				JS.caught(_s1)
				_ok1, _s1, _v1 = JS.pcall(function()
					local e = JS.errorOf(_s1)
					if not (JS.statics(M.frame).errors and JS.statics(M.frame).errors ~= 0 and JS.statics(M.frame).errors ~= "") or (JS.statics(M.frame).errors or 0/0) < 5 then
						G.console:error(e)
					end
					JS.statics(M.frame).errors = ((if JS.statics(M.frame).errors ~= nil then JS.statics(M.frame).errors else 0) or 0/0) + 1
					M.input:endFrame()
				end)
			end
			if not _ok1 then error(_s1, 0) end
			if _s1 == 1 then return _v1 end
		end
		M.last = now
	end

	-- Online the game keeps to real time, however slowly the frames come (a tab in the background
	-- gets a few a second): the time since the last, in steps of 1/30 s - up to a quarter of a second of it.
	M.runFor = function(self, sec, draw)
		do
			local n = 0
			while (sec or 0/0) > 0.033334333333333334 and n < 8 do
				do
					M.tick(nil, 0.03333333333333333, false)
					sec = (sec or 0/0) - 0.03333333333333333
				end
				n = n + 1
			end
		end
		M.tick(nil, math.min(0.03333333333333333, (sec or 0/0)), draw)
	end

	-- Behind the menus: the maps, one after another, picked at random, with nobody in them (the room setup: the one picked).
	-- Back in the lobby (from anywhere): the square itself, and you in it, with nothing in your hands.
	M.enterLobby = function(self)
		M_arena_lobby.lobbyArt(nil, M.SKILL_INFO:filter(function(_, s)
				return (JS.arr({[0] = "murasaki", "galaxy", "excal", "chidori", "guanyin", "sande", "judge", "truck", "roar", "shield", length = 10})):includes(s.key)
			end):map(function(_, s) return s.img end), (JS.arr({[0] = "m4a1", "ak47", "m9", length = 3})):filter(function(_, k) return M_combat_weapons.WEAPONS[k] end):map(M.iconOf))
		M.loadMap(nil, "lobby")
		M.game.obj = nil
		M.bots = JS.arr({length = 0})
		M.decoys = JS.arr({length = 0})
		for _, name in JS.nextItem, JS.arr({[0] = "tags", "bullets", "grenades", "pickups", "thrown", "arrows", "voids", "galaxies", "swordSets", "blasts", "punches", "bursts", "bats", "bloods", "rifts", "fists", "numbers", "feed", "fangs", "missiles", length = 20}), -1 do
			M.game[name] = JS.arr({length = 0})
		end
		M.slow = 1
		M.overtime = false
		M.locker = nil
		M.game.mannequins = nil
		local s = M.pick(nil, M.level.spawns)
		M.player = M.emptyHanded(nil, "YOU", M.settings.skin)
		M.player:reset(s.x, s.y)
		M.player.gun = nil
		M.player.slot = 1
		M.player.grenades = 0
		M.game.fighters = JS.arr({[0] = M.player, length = 1})
		M.renderer.camera.x = s.x
		M.renderer.camera.y = (s.y or 0/0) - 40
	end

	M.emptyHanded = function(self, name, skin)
		local f = M_arena_fighter.Fighter.new(M.game, M.images, JS.assign({}, M.ROSTER[0], {name = name, skin = skin}))
		f.team = 0
		f:reset(0, 0)
		f.gun = nil
		f.slot = 1
		f.grenades = 0
		f.strolling = true
		return f
	end

	M.useSkill = function(self, key)
		M.settings.myskill = key
		M.saveSettings(nil)
		M_arena_online.online:setSkill(key)
	end

	M.lobbyControl = function(self)
		local c = M.playerControl(nil)
		local aim = (if M.touch then (if c.move and c.move ~= 0 and c.move == c.move then (if (c.move or 0/0) > 0 then 0 else 3.141592653589793) else (if (M.player.facing or 0/0) > 0 then 0 else 3.141592653589793)) else c.aim)
		return JS.assign({}, M.IDLE, {
			move = c.move,
			up = c.up,
			down = c.down,
			jump = c.jump,
			jumpHeld = c.jumpHeld,
			sprint = c.sprint,
			roll = c.roll,
			crouch = c.crouch,
			drop = c.drop,
			aim = aim,
			target = (if M.touch then nil else c.target),
		})
	end

	M.lobbyTick = function(self, dt)
		if M.level.themeKey ~= "lobby" then
			M.enterLobby(nil)
		end
		M.game.time = (M.game.time or 0/0) + (dt or 0/0)
		M.stateT = (M.stateT or 0/0) + (dt or 0/0)
		M.game.timeK = 1
		if M.banner and M.banner ~= 0 and M.banner ~= "" then
			M.banner.t = (M.banner.t or 0/0) - (dt or 0/0)
			if (M.banner.t or 0/0) <= 0 then
				M.banner = nil
			end
		end
		local free = M.state == "lobby" and not (M.locker and M.locker ~= 0 and M.locker ~= "") and not M.soundPanel and not (M.picker and M.picker ~= 0 and M.picker ~= "")
		if M.locker and M.locker ~= 0 and M.locker ~= "" then
			M.lockerInput(nil, dt)
		end
		if M.player.skin ~= M.settings.skin then
			M.player:setSkin(M.settings.skin)
		end
		M.player:update(dt, (if free then (if M.testControl and M.testControl ~= 0 and M.testControl ~= "" then JS.assign({}, M.IDLE, M.testControl) else M.lobbyControl(nil)) else M.IDLE))
		M.player.stamina = 100
		M.player.hp = M.player.maxHp
		if (M.player.y or 0/0) > M.PH + 40 or not (M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "") then
			M.enterLobby(nil)
		end
		M_arena_lobby.lobbyPeople(nil, dt)
		M.game.fx:update(dt)
		M.game.lights:update(dt)
		M.renderer:update(dt)
		M.updateCamera(nil, dt)
	end

	-- one of the lobby's stalls, or its button along the top
	M.openStation = function(self, go)
		M_arena_sound.sound:play("ui")
		if go == "rooms" then
			M_arena_online.openOnline(nil)
		elseif go == "shop" then
			M.state = "shop"
			M_arena_lobby.openShop(nil)
		elseif go == "clan" then
			M.state = "clan"
			M_arena_clan.openClan(nil)
		elseif go == "closet" then
			M.openLocker(nil, {use = "closet"})
		elseif go == "training" then
			M.startTraining(nil)
		elseif go == "bots" then
			M.state = "title"
			M.menuSel = M.OPTIONS.length
		end
	end

	M.lobbyInput = function(self)
		if M.locker and M.locker ~= 0 and M.locker ~= "" then
			return
		end
		if JS.truthy(M.kit.click and JS.S.startsWith(M.kit.click, "go:")) then
			return M.openStation(nil, JS.S.slice(M.kit.click, 3))
		end
		if M.kit.click == "open-sound" then
			M.soundPanel = true
			return
		end
		if M.input:wasPressed("KeyE") then
			local s = M_arena_lobby.nearStation(nil, M.player)
			if s then
				M.openStation(nil, s.go)
			end
		end
	end

	M.shopScreenInput = function(self)
		local r = M_arena_lobby.shopInput(nil, M.kit, M.input)
		if (r and r["do"]) == "close" then
			M.state = "lobby"
		elseif (r and r["do"]) == "wear" then
			M.useSkill(nil, r.key)
			M_arena_sound.sound:play("ready")
		elseif (r and r["do"]) == "try" then
			M.startTraining(nil)
			M.player.skill = r.key
			M.player.skillCD = 0
		end
	end

	M.lobbyWatch = function(self)
		local doing = (if M.state == "training" then "training" else (if (JS.arr({[0] = "intro", "fight", "end", "match", length = 4})):includes(M.state) then "match" else (if M.state == "net-room" then "room" else (if M.state == "net-lobby" then "rooms" else "lobby"))))
		G.hostHere:tell(M.settings.skin, M.mySkill(nil), doing)
		if M.state ~= "match" then
			M.paidFor = false
		elseif not M.paidFor then
			M.paidFor = true
			M_arena_online.hostWent(nil, function(_, f)
					return (if M.champion and M.champion ~= 0 and M.champion ~= "" and M.champion == M.champion then M.champion == f or (M.teamMode(nil) and M.champion.team == f.team) else M.champion)
				end)
			if not M_arena_online.online.watching and M.player and M.player ~= 0 and M.player ~= "" then
				G.hostWallet:earn(not not (M.champion and M.champion ~= 0 and M.champion ~= "") and (M.champion == M.player or (M.teamMode(nil) and M.champion.team == M.player.team)), (if M.player.kills ~= nil then M.player.kills else 0))
			end
		end
		if G.hostWallet.ready and G.hostWallet.ready ~= 0 and G.hostWallet.ready ~= "" and M.onMenu(nil) and not JS.truthy(G.hostWallet:has(M.mySkill(nil))) then
			M.useSkill(nil, "grapple")
		elseif M.onMenu(nil) and not M_arena_online.online.active and M.settings.myskill ~= M.mySkill(nil) then
			M.useSkill(nil, M.mySkill(nil))
		end
	end

	M.drawFrame = function(self)
		M.drawWorld(nil)
		M.drawHud(nil)
		if M.touch then
			M.touch:draw(M.renderer.ctx, M.renderer.dpr)
		end
	end

	M.tick = function(self, realDt, draw)
		if draw == nil then
			draw = true
		end
		M_arena_online.netUpdate(nil, realDt)
		M.lobbyWatch(nil)
		if M.touch then
			M.touch:update(realDt)
		end
		-- O: the camera closer in, P: back out, no further than the view everyone starts with. Only over a fight (the menus' backdrop stays as it is).
		local fightOn = (JS.arr({[0] = "intro", "fight", "end", "match", "training", length = 5})):includes(M.state)
		if fightOn and not M.paused and M.input:wasPressed("KeyO") then
			M.zoomSteps = math.min((M.renderer.fitScale or 0/0), M.zoomSteps + 1)
		end
		if fightOn and not M.paused and M.input:wasPressed("KeyP") then
			M.zoomSteps = math.max(0, M.zoomSteps - 1)
		end
		local zoomNow = (if fightOn then M.zoomSteps else 0)
		if M.renderer.zoom ~= zoomNow then
			M.renderer:setZoom(zoomNow)
		end
		if M.touch and M.touch:get_blocked() and not M_arena_online.online.active and (M.state == "fight" or M.state == "training") then
			M.paused = true
		end
		M.kit.slack = (if M.touch then 16 * (M.renderer.dpr or 0/0) else 0)
		M.kit:pointer(M.input, M.renderer.dpr)
		if M.kit.click and M.kit.click ~= 0 and M.kit.click ~= "" and (M.kit.click == "gear" or JS.truthy(JS.S.startsWith(M.kit.click, "pause:")) or JS.truthy(JS.S.startsWith(M.kit.click, "net-"))) then
			M.input.mouse.down = false
		end
		if M.kit.click == "gear" then
			if M.onMenu(nil) or M_arena_online.online:isScreen(M.state) then
				M.soundPanel = true
			else
				M.input.pressed:add("Escape")
			end
		end
		-- menus (a pick list open over one takes the keys and clicks)
		if not M.soundPanel and not (M.picker and M.picker ~= 0 and M.picker ~= "") and not M.paused then
			M.nextSkillInput(nil)
		end
		if not M.soundPanel and not (M.picker and M.picker ~= 0 and M.picker ~= "") then
			M.spectateInput(nil)
		end
		if M.soundPanel then
			M.soundInput(nil)
		elseif M.picker and M.picker ~= 0 and M.picker ~= "" then
			M.pickerInput(nil)
		elseif M.state == "lobby" then
			M.lobbyInput(nil)
		elseif M.state == "shop" then
			M.shopScreenInput(nil)
		elseif M.state == "clan" then
			if M_arena_clan.clanInput(nil, M.kit, M.input) == "close" then
				M.state = "lobby"
			end
		elseif M.state == "soon" then
			if M.input:wasPressed("Escape", "Enter", "Space") or M.kit.click == "back" then
				M.state = "lobby"
			end
		elseif M.state == "title" then
			M.titleInput(nil)
		elseif M_arena_online.online:isScreen(M.state) then
			M_arena_online.netScreenInput(nil)
		elseif M_arena_online.online.active and not (M_arena_online.online.training and M.state == "training") then
			M_arena_online.netGameInput(nil)
		elseif M.state == "match" then
			M.matchInput(nil)
		end
		if M.state == "intro" and not (M.locker and M.locker ~= 0 and M.locker ~= "") and not M.paused and M.canBuy(nil, M.player) and not M_arena_online.online.watching and M.input:wasPressed("KeyB") then
			M.openLocker(nil, {use = "shop"})
		end
		if M_arena_online.online.isClient and M.state == "training" and not (M.locker and M.locker ~= 0 and M.locker ~= "") and not M.paused then
			-- in someone else's training: TAB for the armory and the room, E at a cabinet
			if M.input:wasPressed("Tab") then
				M.openLocker(nil, {use = "all"})
			elseif M.input:wasPressed("KeyE") and JS.truthy(M.cabinetNear(nil)) then
				M.openLocker(nil, M.cabinetNear(nil))
			elseif M.input:wasPressed("KeyE") and JS.truthy(M.mannequinNear(nil)) then
				M.wear(nil, M.mannequinNear(nil))
			end
		end
		-- \ (ฃ / ฅ on a Thai layout): the HUD and everything over the fight off, and on again
		if M.input:wasPressed("Backslash", "IntlBackslash") and not M.onMenu(nil) and not M_arena_online.online:isScreen(M.state) and not (M.trainEdit and M.trainEdit ~= 0 and M.trainEdit ~= "") then
			M.uiHidden = not M.uiHidden
		end
		if M.locker and M.locker ~= 0 and M.locker ~= "" and not (M.trainEdit and M.trainEdit ~= 0 and M.trainEdit ~= "") and M.input:wasPressed("Escape") then
			M.locker = nil
		elseif M_arena_online.online.isClient and M.locker and M.locker ~= 0 and M.locker ~= "" then
			M.lockerInput(nil, realDt)
		elseif not (M.locker and M.locker ~= 0 and M.locker ~= "") and not M.onMenu(nil) and not M_arena_online.online:isScreen(M.state) and M.input:wasPressed("Escape") then
			M.paused = not M.paused
		elseif M.paused then
			M.pauseInput(nil)
		end
		if M.onMenu(nil) then
			M.lobbyTick(nil, realDt)
		elseif M_arena_online.online.isClient then
			-- in someone else's game: what the host sends is drawn, our controls go to it (see online.js)
			M_arena_online.clientFrame(nil, realDt)
			for _, k in JS.nextItem, M.game.feed, -1 do
				k.t = (k.t or 0/0) - (realDt or 0/0)
			end
			M.renderer:update(realDt)
			M.updateCamera(nil, realDt)
		elseif not M.paused or M_arena_online.online.active then
			local dt = (realDt or 0/0) * (M.slow or 0/0)
			-- Sandevistan: while anyone's got it going, the world's time all but stops, and only theirs goes on
			M.game.timeK = (if JS.truthy(M.sandeUsers(nil).length) then 0.06 else 1)
			local wdt = dt * (M.game.timeK or 0/0)
			local own = function(_, f) return (if JS.truthy(JS.get(f, "ownTime", "get_ownTime")) then dt else wdt) end
			M.game.time = (M.game.time or 0/0) + wdt
			M.updateRounds(nil, wdt, realDt)
			if M.banner and M.banner ~= 0 and M.banner ~= "" then
				M.banner.t = (M.banner.t or 0/0) - (realDt or 0/0)
				if (M.banner.t or 0/0) <= 0 then
					M.banner = nil
				end
			end
			local live = M.state == "fight" or M.state == "end" or M.state == "training"
			local cabinetOpen = not not (M.locker and M.locker ~= 0 and M.locker ~= "")
			if M.locker and M.locker ~= 0 and M.locker ~= "" then
				M.lockerInput(nil, realDt)
			end
			local pc = (if live and not cabinetOpen and not M_arena_online.online.menuOpen and not M.paused then (if M.testControl and M.testControl ~= 0 and M.testControl ~= "" then JS.assign({}, M.IDLE, M.testControl) else M.playerControl(nil)) else M.IDLE)
			-- E at a cabinet opens it (rather than reaching for what's on the floor)
			if pc.pickup and pc.pickup ~= 0 and pc.pickup ~= "" and JS.truthy(M.cabinetNear(nil)) then
				M.openLocker(nil, M.cabinetNear(nil))
				pc = M.IDLE
			elseif pc.pickup and pc.pickup ~= 0 and pc.pickup ~= "" and M.state == "training" and JS.truthy(M.mannequinNear(nil)) then
				M.wear(nil, M.mannequinNear(nil))
				pc = M.IDLE
			elseif M.state == "training" and not cabinetOpen and M.player.alive and M.player.alive ~= 0 and M.player.alive ~= "" and M.input:wasPressed("Tab") then
				M.openLocker(nil, {use = "all"})
				pc = M.IDLE
			end
			if M_arena_online.online.tabOpen then
				pc = JS.assign({}, pc, {fire = false, melee = false})
			end
			if pc.pickup and pc.pickup ~= 0 and pc.pickup ~= "" then
				M.player.pickupPressed = true
			end
			M.player:update(own(nil, M.player), pc)
			M_arena_online.updateRemotes(nil, dt, live)
			for _, b in JS.nextItem, M.bots, -1 do
				b.f:update(own(nil, b.f), (if live and not (b.f.still and b.f.still ~= 0 and b.f.still ~= "") then b:control(own(nil, b.f)) else M.IDLE))
			end
			M.updateDecoys(nil, wdt, live)
			M.updateBullets(nil, wdt)
			M.updateGrenades(nil, wdt)
			M.updateThrown(nil, wdt)
			M.updateArrows(nil, wdt)
			M.updateVoids(nil, wdt)
			M.updateFists(nil, wdt)
			M.updateGalaxies(nil, wdt)
			M.updateSwords(nil, wdt)
			M.updateFangs(nil, wdt)
			M.updateMissiles(nil, wdt)
			M.updateAurums(nil)
			M.updateBats(nil, wdt)
			M.updateRifts(nil, wdt, own)
			M.updateBursts(nil, wdt)
			M.updatePickups(nil, wdt)
			M.updateTraining(nil, wdt)
			for _, n in JS.nextItem, M.game.numbers, -1 do
				n.t = (n.t or 0/0) + wdt
			end
			M.game.numbers = M.game.numbers:filter(function(_, n) return (n.t or 0/0) < 0.9 end)
			-- off the bottom of an open map (the rooftops): gone
			for _, f in JS.nextItem, M.game.fighters, -1 do
				if f.alive and f.alive ~= 0 and f.alive ~= "" and (f.y or 0/0) > M.PH + 40 then
					f:die(nil, "FELL", 0, 0)
				end
			end
			for _, p in JS.nextItem, M.game.pickups, -1 do
				if (p.y or 0/0) > M.PH + 60 then
					p.life = 0
				end
			end
			for _, f in JS.nextItem, M.game.fighters, -1 do
				f.pickupPressed = false
			end
			M.game.fx:update(wdt)
			for _, b in JS.nextItem, M.game.blasts, -1 do
				b.t = (b.t or 0/0) + wdt
			end
			M.game.blasts = M.game.blasts:filter(function(_, b) return (b.t or 0/0) < 0.35 end)
			M.game.lights:update(wdt)
			if M.game.lights.sparked and M.game.lights.sparked ~= 0 and M.game.lights.sparked ~= "" then
				local l = M.game.lights.sparked
				M.game.fx:sparks(l.x, l.y, 5, 0, 1, "#ffe2a0")
				M.game.lights.sparked = nil
			end
			for _, k in JS.nextItem, M.game.feed, -1 do
				k.t = (k.t or 0/0) - (realDt or 0/0)
			end
			M.game.feed = M.game.feed:filter(function(_, k) return (k.t or 0/0) > 0 end)
			M.renderer:update(realDt)
			M.updateCamera(nil, realDt)
			M_arena_online.hostFrame(nil, realDt)
		end
		-- the system cursor on the menus (setup, results, pause); in a fight the crosshair takes its place
		local cursor = (if M.onMenu(nil) or M.picker and M.picker ~= 0 and M.picker ~= "" or M.state == "match" or M.paused or M.locker and M.locker ~= 0 and M.locker ~= "" or M_arena_online.online.menuOpen or M_arena_online.online.watching or M_arena_online.online.tabOpen then "default" else "none")
		if M.canvas.style.cursor ~= cursor then
			M.canvas.style.cursor = cursor
		end
		if draw then
			M.drawFrame(nil)
		end
		M.input:endFrame()
	end
end
local function run()
	M.rand = function(_, a, b) return (a or 0/0) + math.random() * ((b or 0/0) - (a or 0/0)) end
	M.pick = function(_, l) return l[JS.int(math.random() * (JS.len(l) or 0/0))] end
	M.canvas = G.document:getElementById("game")
	M.kit = M_ui_kit.Kit.new()
	M.renderer = M_engine_renderer.Renderer.new(M.canvas, JS.ordered({viewHeight = (if M_arena_touch.isPhone then 240 else 290), viewWidth = 500, fit = (if M_arena_touch.isPhone then "round" else "floor"), maxDpr = (if M_arena_touch.isPhone then 2 else math.huge)}, {"viewHeight", "viewWidth", "fit", "maxDpr"}))
	-- the HUD's pixel size: the world's on an ordinary screen, a step smaller on a big one
	-- The size of a font pixel on the menus and the HUD: by the screen, so they take up the same share of it on any screen
	-- (480 x 295 is what the fullest of them needs), in whole pixels so the pixel art stays sharp.
	for key, over in JS.entriesOf(M_arena_fighter.GUN_HANDLING) do
		G.Object:assign(M_combat_weapons.WEAPONS[key], over)
	end
	M.plainScale = function(_) return math.max(1, math.floor(math.min((M.renderer.width or 0/0) / 480, (M.renderer.height or 0/0) / 295))) end
	M.menuScale = function(_)
			return (if M.touch then math.max(1, math.min(1.9 * (M.renderer.dpr or 0/0), (M.renderer.height or 0/0) / 203, ((M.renderer.width or 0/0) - 2 * (G.hostSafe(nil, 0) or 0/0)) / 375)) else M.plainScale(nil))
		end
	M.hudScale = function(_)
			return (if M.touch then (if (JS.arr({[0] = "intro", "fight", "end", "match", "training", length = 5})):includes(M.state) then math.max(1, math.min(1.55 * (M.renderer.dpr or 0/0), (M.menuScale(nil) or 0/0))) else M.menuScale(nil)) else M.plainScale(nil))
		end
	M.input = M_engine_input.Input.new(M.canvas)
	-- the map being played (the main menu shows the lab behind it)
	M.level = M_arena_level.Level.new(M_arena_maps.MAPS.lab)
	M.PW = (M.level.w or 0/0) * 16
	M.PH = (M.level.h or 0/0) * 16
	M.images = JS.await(M_engine_pixel.loadImages(nil, JS.assign(JS.ordered({}, {}), JS.ordered({
			head = "assets/player/head.png",
			body = "assets/player/body.png",
			legL = "assets/player/leg_l.png",
			legR = "assets/player/leg_r.png",
			backHead = "assets/player/back_head.png",
			backBody = "assets/player/back_body.png",
			backLegL = "assets/player/back_leg_l.png",
			backLegR = "assets/player/back_leg_r.png",
		}, {"head", "body", "legL", "legR", "backHead", "backBody", "backLegL", "backLegR"}), M_arena_skins.LOOK_ART)))
	-- ---------- the modes ----------
	-- teams: two sides. respawn: back in every time, the round's won on points (score: what scores) - first to SCORE TO
	-- WIN, or ahead when the time's up (level: next point wins). oneLife: one life a round. economy: money for kills and
	-- rounds, spent in a shop before each round (BUY_TIME). rounds: rounds to win, whatever the room says. maps: the ones
	-- it plays best on (picked when the mode is).
	M.MODES = JS.ordered({
			ffa = JS.ordered({name = "FREE FOR ALL", desc = "EVERYONE FOR THEMSELVES - LAST ONE STANDING TAKES THE ROUND"}, {"name", "desc"}),
			teams = JS.ordered({name = "TEAMS", teams = true, desc = "TWO SIDES - LAST SIDE STANDING TAKES THE ROUND"}, {"name", "teams", "desc"}),
			duel = JS.ordered({name = "1 V 1", duel = true, desc = "YOU AND ONE BOT - LAST ONE STANDING TAKES THE ROUND", maps = JS.arr({[0] = "pit", length = 1})}, {"name", "duel", "desc", "maps"}),
			tdm = JS.ordered({
			name = "TEAM DEATHMATCH",
			teams = true,
			respawn = true,
			score = "kills",
			rounds = 1,
			desc = "BACK IN EVERY TIME - FIRST SIDE TO THE KILLS WINS",
			maps = JS.arr({[0] = "highway", "foundry", length = 2}),
		}, {"name", "teams", "respawn", "score", "rounds", "desc", "maps"}),
			guns = JS.ordered({
			name = "RANDOM GUNS",
			respawn = true,
			score = "kills",
			rounds = 1,
			randomGuns = true,
			desc = "A RANDOM GUN EACH LIFE, SHUFFLED EVERY 30 S - FIRST TO THE KILLS",
			maps = JS.arr({[0] = "foundry", "highway", length = 2}),
		}, {"name", "respawn", "score", "rounds", "randomGuns", "desc", "maps"}),
			tags = JS.ordered({
			name = "DOG TAGS",
			teams = true,
			respawn = true,
			score = "tags",
			rounds = 1,
			desc = "KILLS COUNT WHEN THEIR TAG IS TAKEN - TAKE YOUR SIDE'S BACK TO DENY",
			maps = JS.arr({[0] = "foundry", "highway", length = 2}),
		}, {"name", "teams", "respawn", "score", "rounds", "desc", "maps"}),
			ctf = JS.ordered({
			name = "CAPTURE THE FLAG",
			teams = true,
			respawn = true,
			score = "caps",
			rounds = 1,
			desc = "BRING THEIR FLAG BACK TO YOURS - YOURS HAS TO BE HOME",
			maps = JS.arr({[0] = "canyon", "forts", length = 2}),
		}, {"name", "teams", "respawn", "score", "rounds", "desc", "maps"}),
			buy = JS.ordered({
			name = "BUY & FIGHT",
			teams = true,
			oneLife = true,
			economy = true,
			rounds = 5,
			desc = "ONE LIFE - BUY GUNS WITH WHAT YOU EARN - FIRST SIDE TO 5 ROUNDS",
			maps = JS.arr({[0] = "forts", "canyon", "foundry", length = 3}),
		}, {"name", "teams", "oneLife", "economy", "rounds", "desc", "maps"}),
		}, {"ffa", "teams", "duel", "tdm", "guns", "tags", "ctf", "buy"})
	M.MODE_KEYS = G.Object:keys(M.MODES)
	M.CAPS = JS.ordered({[10] = 1, [20] = 3, [30] = 5, [50] = 7}, {10, 20, 30, 50})
	-- ---------- the room's settings (Superfighters style), kept between visits ----------
	M.OPTIONS = JS.arr({[0] = JS.arr({[0] = "map", "MAP", (JS.concat(M_arena_maps.MAP_KEYS:map(function(_, k) return JS.arr({[0] = k, M_arena_maps.MAPS[k].name, length = 2}) end), JS.arr({[0] = JS.arr({[0] = "random", "RANDOM", length = 2}), length = 1}))), length = 3}), JS.arr({[0] = "mode", "MODE", (M.MODE_KEYS:map(function(_, k) return JS.arr({[0] = k, M.MODES[k].name, length = 2}) end)), length = 3}), JS.arr({[0] = "bots", "BOTS", (JS.arr({[0] = JS.arr({[0] = 1, "1", length = 2}), JS.arr({[0] = 2, "2", length = 2}), JS.arr({[0] = 3, "3", length = 2}), JS.arr({[0] = 4, "4", length = 2}), JS.arr({[0] = 5, "5", length = 2}), JS.arr({[0] = 6, "6", length = 2}), (JS.arr({[0] = 7, "7", length = 2})), length = 7})), length = 3}), JS.arr({[0] = "skill", "BOT SKILL", (JS.arr({[0] = JS.arr({[0] = 0.7, "EASY", length = 2}), JS.arr({[0] = 1, "NORMAL", length = 2}), (JS.arr({[0] = 1.35, "HARD", length = 2})), length = 3})), length = 3}), JS.arr({[0] = "wins", "ROUNDS TO WIN", (JS.arr({[0] = JS.arr({[0] = 1, "1", length = 2}), JS.arr({[0] = 3, "3", length = 2}), JS.arr({[0] = 5, "5", length = 2}), (JS.arr({[0] = 7, "7", length = 2})), length = 4})), length = 3}), JS.arr({[0] = "time", "ROUND TIME", (JS.arr({[0] = JS.arr({[0] = 60, "1:00", length = 2}), JS.arr({[0] = 90, "1:30", length = 2}), JS.arr({[0] = 120, "2:00", length = 2}), JS.arr({[0] = 180, "3:00", length = 2}), JS.arr({[0] = 300, "5:00", length = 2}), (JS.arr({[0] = 0, "NO LIMIT", length = 2})), length = 6})), length = 3}), JS.arr({[0] = "goal", "SCORE TO WIN", (JS.arr({[0] = JS.arr({[0] = 10, "10", length = 2}), JS.arr({[0] = 20, "20", length = 2}), JS.arr({[0] = 30, "30", length = 2}), (JS.arr({[0] = 50, "50", length = 2})), length = 4})), length = 3}), JS.arr({[0] = "skills", "SKILLS (Q)", (JS.arr({[0] = JS.arr({[0] = 1, "ON", length = 2}), (JS.arr({[0] = 0, "OFF", length = 2})), length = 2})), length = 3}), JS.arr({[0] = "skillmode", "SKILL MODE", (JS.arr({[0] = JS.arr({[0] = "set", "AS PICKED", length = 2}), JS.arr({[0] = "random", "RANDOM EVERY LIFE", length = 2}), (JS.arr({[0] = "pick", "PICK WHEN YOU DIE", length = 2})), length = 3})), length = 3}), JS.arr({[0] = "cd", "SKILL COOLDOWN", (JS.arr({[0] = JS.arr({[0] = 0, "NONE", length = 2}), JS.arr({[0] = 0.25, "25%", length = 2}), JS.arr({[0] = 0.5, "50%", length = 2}), JS.arr({[0] = 0.75, "75%", length = 2}), JS.arr({[0] = 1, "100%", length = 2}), JS.arr({[0] = 1.5, "150%", length = 2}), JS.arr({[0] = 2, "200%", length = 2}), (JS.arr({[0] = 3, "300%", length = 2})), length = 8})), length = 3}), JS.arr({[0] = "myskill", "YOUR SKILL", (JS.arr({[0] = JS.arr({[0] = "grapple", "GRAPPLE LINE", length = 2}), JS.arr({[0] = "cloak", "CLOAK", length = 2}), JS.arr({[0] = "decoy", "SHADOW CLONE", length = 2}), JS.arr({[0] = "archery", "ARCHERY", length = 2}), JS.arr({[0] = "murasaki", "MURASAKI", length = 2}), JS.arr({[0] = "blaze", "FLAME FIST", length = 2}), JS.arr({[0] = "galaxy", "GALAXY", length = 2}), JS.arr({[0] = "demon", "FLYING SWORDS", length = 2}), JS.arr({[0] = "lock", "TARGET LOCK", length = 2}), JS.arr({[0] = "shield", "BLUE SHIELD", length = 2}), JS.arr({[0] = "cards", "BUFF CARDS", length = 2}), JS.arr({[0] = "hack", "HACK", length = 2}), JS.arr({[0] = "sande", "SANDEVISTAN", length = 2}), JS.arr({[0] = "vampire", "VAMPIRE", length = 2}), JS.arr({[0] = "deflect", "DEFLECT", length = 2}), JS.arr({[0] = "chidori", "CHIDORI", length = 2}), JS.arr({[0] = "octo", "OCTO ARMS", length = 2}), JS.arr({[0] = "steal", "SKILL THIEF", length = 2}), JS.arr({[0] = "jumper", "JUMPER", length = 2}), JS.arr({[0] = "fang", "GOLDEN FANGS", length = 2}), JS.arr({[0] = "aurum", "AURUM", length = 2}), JS.arr({[0] = "reap", "SHADOW KILL", length = 2}), JS.arr({[0] = "ea", "ENUMA ELISH", length = 2}), JS.arr({[0] = "excal", "EXCALIBUR", length = 2}), JS.arr({[0] = "judge", "JUDGEMENT CUT", length = 2}), JS.arr({[0] = "adapt", "ADAPTATION", length = 2}), JS.arr({[0] = "roar", "ROAR", length = 2}), JS.arr({[0] = "truck", "ICE TRUCK", length = 2}), JS.arr({[0] = "guanyin", "100-TYPE GUANYIN", length = 2}), (JS.arr({[0] = nil, "NO SKILL", length = 2})), length = 30})), length = 3}), JS.arr({[0] = "skin", "YOUR LOOK", (M_arena_skins.SKINS:map(function(_, k) return JS.arr({[0] = k.key, k.name, length = 2}) end)), length = 3}), JS.arr({[0] = "botskill", "BOT SKILLS", (JS.arr({[0] = JS.arr({[0] = "random", "RANDOM", length = 2}), JS.arr({[0] = "grapple", "GRAPPLE LINE", length = 2}), JS.arr({[0] = "cloak", "CLOAK", length = 2}), JS.arr({[0] = "decoy", "SHADOW CLONE", length = 2}), JS.arr({[0] = "archery", "ARCHERY", length = 2}), JS.arr({[0] = "murasaki", "MURASAKI", length = 2}), JS.arr({[0] = "blaze", "FLAME FIST", length = 2}), JS.arr({[0] = "galaxy", "GALAXY", length = 2}), JS.arr({[0] = "demon", "FLYING SWORDS", length = 2}), JS.arr({[0] = "lock", "TARGET LOCK", length = 2}), JS.arr({[0] = "shield", "BLUE SHIELD", length = 2}), JS.arr({[0] = "cards", "BUFF CARDS", length = 2}), JS.arr({[0] = "hack", "HACK", length = 2}), JS.arr({[0] = "sande", "SANDEVISTAN", length = 2}), JS.arr({[0] = "vampire", "VAMPIRE", length = 2}), JS.arr({[0] = "deflect", "DEFLECT", length = 2}), JS.arr({[0] = "chidori", "CHIDORI", length = 2}), JS.arr({[0] = "octo", "OCTO ARMS", length = 2}), JS.arr({[0] = "steal", "SKILL THIEF", length = 2}), JS.arr({[0] = "jumper", "JUMPER", length = 2}), JS.arr({[0] = "fang", "GOLDEN FANGS", length = 2}), JS.arr({[0] = "aurum", "AURUM", length = 2}), JS.arr({[0] = "reap", "SHADOW KILL", length = 2}), JS.arr({[0] = "ea", "ENUMA ELISH", length = 2}), JS.arr({[0] = "excal", "EXCALIBUR", length = 2}), JS.arr({[0] = "judge", "JUDGEMENT CUT", length = 2}), JS.arr({[0] = "adapt", "ADAPTATION", length = 2}), JS.arr({[0] = "roar", "ROAR", length = 2}), JS.arr({[0] = "truck", "ICE TRUCK", length = 2}), JS.arr({[0] = "guanyin", "100-TYPE GUANYIN", length = 2}), (JS.arr({[0] = nil, "NONE", length = 2})), length = 31})), length = 3}), JS.arr({[0] = "lives", "LIVES", (JS.arr({[0] = JS.arr({[0] = 1, "1", length = 2}), JS.arr({[0] = 2, "2", length = 2}), JS.arr({[0] = 3, "3", length = 2}), (JS.arr({[0] = 5, "5", length = 2})), length = 4})), length = 3}), JS.arr({[0] = "hp", "HEALTH", (JS.arr({[0] = JS.arr({[0] = 100, "100", length = 2}), JS.arr({[0] = 200, "200", length = 2}), JS.arr({[0] = 300, "300", length = 2}), (JS.arr({[0] = 500, "500", length = 2})), length = 4})), length = 3}), JS.arr({[0] = "dmg", "GUN DAMAGE", (JS.arr({[0] = JS.arr({[0] = 0.5, "50%", length = 2}), JS.arr({[0] = 0.75, "75%", length = 2}), JS.arr({[0] = 1, "100%", length = 2}), (JS.arr({[0] = 1.5, "150%", length = 2})), length = 4})), length = 3}), JS.arr({[0] = "start", "START WITH", (JS.arr({[0] = JS.arr({[0] = "fists", "FISTS", length = 2}), JS.arr({[0] = "pistol", "FISTS + PISTOL", length = 2}), JS.arr({[0] = "random", "FISTS + RANDOM GUN", length = 2}), (JS.arr({[0] = "knife", "KNIFE + PISTOL", length = 2})), length = 4})), length = 3}), JS.arr({[0] = "nades", "START GRENADES", (JS.arr({[0] = JS.arr({[0] = 0, "0", length = 2}), JS.arr({[0] = 1, "1", length = 2}), JS.arr({[0] = 2, "2", length = 2}), (JS.arr({[0] = 3, "3", length = 2})), length = 4})), length = 3}), JS.arr({[0] = "drops", "ITEM DROPS", (JS.arr({[0] = JS.arr({[0] = 0, "OFF", length = 2}), JS.arr({[0] = 0.5, "FEW", length = 2}), JS.arr({[0] = 1, "NORMAL", length = 2}), (JS.arr({[0] = 2, "MANY", length = 2})), length = 4})), length = 3}), JS.arr({[0] = "pool", "WEAPONS THAT DROP", (JS.arr({[0] = JS.arr({[0] = "all", "GUNS + MELEE", length = 2}), JS.arr({[0] = "guns", "GUNS ONLY", length = 2}), (JS.arr({[0] = "melee", "MELEE ONLY", length = 2})), length = 3})), length = 3}), JS.arr({[0] = "banGuns", "BANNED GUNS", (JS.arr({length = 0})), length = 3}), (JS.arr({[0] = "banSkills", "BANNED SKILLS", (JS.arr({length = 0})), length = 3})), length = 22})
	M.DEFAULTS = JS.ordered({
			goal = 20,
			map = "lab",
			mode = "ffa",
			bots = 3,
			skill = 1,
			wins = 3,
			time = 90,
			skills = 1,
			myskill = "grapple",
			skin = "crimson",
			botskill = "random",
			lives = 2,
			hp = 300,
			dmg = 1,
			start = "pistol",
			nades = 1,
			drops = 1,
			pool = "all",
			skillmode = "set",
			cd = 1,
			banGuns = JS.arr({length = 0}),
			banSkills = JS.arr({length = 0}),
		}, {"goal", "map", "mode", "bots", "skill", "wins", "time", "skills", "myskill", "skin", "botskill", "lives", "hp", "dmg", "start", "nades", "drops", "pool", "skillmode", "cd", "banGuns", "banSkills"})
	M.settings = JS.assign(JS.ordered({}, {}), M.DEFAULTS)
	do
		local _ok1, _s1, _v1 = JS.pcall(function()
			G.Object:assign(M.settings, G.JSON:parse(G.localStorage:getItem("arena.settings") or "{}"))
			for _, k in JS.nextItem, JS.arr({[0] = "myskill", "botskill", length = 2}), -1 do
				if M.settings[k] == "-" then
					M.settings[k] = nil
				end
			end
		end)
		if not _ok1 then
			JS.caught(_s1)
			_ok1, _s1, _v1 = JS.pcall(function()
			end)
		end
		if not _ok1 then error(_s1, 0) end
		if _s1 == 1 then return _v1 end
	end
	M.saveSettings = function(_)
			do
				local _ok1, _s1, _v1 = JS.pcall(function()
					G.localStorage:setItem("arena.settings", G.JSON:stringify(JS.assign({}, M.settings, {myskill = M.settings.myskill or "-", botskill = M.settings.botskill or "-"})))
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
	for _, _v in JS.nextItem, M.OPTIONS, -1 do
		local k = _v[0]
		local vals = _v[2]
		if (if JS.len(vals) and JS.len(vals) ~= 0 and JS.len(vals) == JS.len(vals) then not JS.truthy(vals:some(function(_, _p1)
					local v = _p1[0]
					return v == M.settings[k]
				end)) and not (k == "skin" and JS.truthy(M_arena_skins.skinOf(nil, M.settings[k]))) else not G.Array:isArray(M.settings[k])) then
			JS.set(M.settings, k, M.DEFAULTS[k])
		end
	end
	-- what the room has banned: those guns never turn up, those skills nobody gets (training goes by none of it)
	M.gunOK = function(_, key) return not M.settings.banGuns:includes(key) end
	M.skillOK = function(_, key) return not (key and key ~= 0 and key ~= "") or not M.settings.banSkills:includes(key) end
	M.banShown = function(_, list) return (if JS.truthy(list and JS.len(list)) then JS.str(JS.len(list)) .. " BANNED" else "NONE") end
	-- guns that get beamed in, roughly by how often
	M.GUN_POOL = JS.concat(JS.arr({[0] = "deagle", "revolver", "g18", "m1911", "mac10", length = 5}), JS.arr({[0] = "mp5", "vector", "p90", "ump45", "mp7", "mp5", "vector", length = 7}), JS.arr({[0] = "ak47", "m4a1", "scarh", "famas", "m16a4", "aug", "ak47", "m4a1", length = 8}), JS.arr({[0] = "m870", "spas12", "aa12", "dbs", "m870", length = 5}), JS.arr({[0] = "awm", "barrett", "m24", length = 3}), JS.arr({[0] = "m249", "m60", "mg42", length = 3})):filter(function(_, k) return M_combat_weapons.WEAPONS[k] end)
	-- melee weapons that get beamed in (not the chainsaw: no spare batteries in the lab)
	-- the guns that can be banned: all that turn up, and the pistol everyone starts with
	M.BAN_GUNS = JS.concat(G.Set.new(JS.concat(JS.arr({[0] = "m9", length = 1}), M.GUN_POOL))):filter(function(_, k) return M_combat_weapons.WEAPONS[k] end)
	M.MELEE_POOL = (JS.arr({[0] = "knife", "tacknife", "bat", "crowbar", "machete", "axe", "katana", "hammer", "spear", "shovel", "fireaxe", "bat", "katana", length = 13})):filter(function(_, k) return M_combat_melee.MELEE[k] end)
	M.ICONS = {}
	M.iconOf = function(_, key)
			if M.ICONS[key] == nil then
				JS.set(M.ICONS, key, M_combat_gunart.gunIcon(nil, M_combat_weapons.WEAPONS[key].art, (if M_combat_weapons.WEAPONS[key].defaultAttach ~= nil then M_combat_weapons.WEAPONS[key].defaultAttach else {})))
			end
			local _t1 = M.ICONS[key]
			return _t1
		end
	M.K = "#0b100f"
	M.MEDKIT = M.sprite(nil, 11, 9, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 1, 11, 8)
			M_engine_pixel.rect(nil, g, M.K, 3, 0, 5, 2)
			M_engine_pixel.rect(nil, g, "#e8ece6", 1, 2, 9, 6)
			M_engine_pixel.rect(nil, g, "#b8c4bc", 1, 7, 9, 1)
			M_engine_pixel.rect(nil, g, "#d2302a", 4, 3, 3, 4)
			M_engine_pixel.rect(nil, g, "#d2302a", 3, 4, 5, 2)
		end)
	M.NADES = M.sprite(nil, 11, 8, function(_, g)
			for _, ox in JS.nextItem, JS.arr({[0] = 0, 6, length = 2}), -1 do
				M_engine_pixel.rect(nil, g, M.K, ox, 2, 5, 6)
				M_engine_pixel.rect(nil, g, "#4a6a3a", (ox or 0/0) + 1, 3, 3, 4)
				M_engine_pixel.rect(nil, g, "#6e8f52", (ox or 0/0) + 1, 3, 1, 3)
				M_engine_pixel.rect(nil, g, M.K, (ox or 0/0) + 1, 0, 3, 3)
				M_engine_pixel.rect(nil, g, "#9aa49c", (ox or 0/0) + 2, 1, 1, 1)
			end
		end)
	M.NADE = M.sprite(nil, 5, 6, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 1, 5, 5)
			M_engine_pixel.rect(nil, g, "#4a6a3a", 1, 2, 3, 3)
			M_engine_pixel.rect(nil, g, "#6e8f52", 1, 2, 1, 2)
			M_engine_pixel.rect(nil, g, M.K, 1, 0, 3, 2)
			M_engine_pixel.rect(nil, g, "#9aa49c", 2, 0, 1, 1)
		end)
	M.IMPACT = M.sprite(nil, 5, 6, function(_, g)
			M_engine_pixel.rect(nil, g, M.K, 0, 1, 5, 5)
			M_engine_pixel.rect(nil, g, "#3a3e3c", 1, 2, 3, 3)
			M_engine_pixel.rect(nil, g, "#d2302a", 1, 3, 3, 1)
			M_engine_pixel.rect(nil, g, "#5a605c", 1, 2, 1, 1)
			M_engine_pixel.rect(nil, g, M.K, 1, 0, 3, 2)
			M_engine_pixel.rect(nil, g, "#ffd25a", 2, 0, 1, 1)
		end)
	M.NADE_ART = JS.ordered({frag = M.NADE, impact = M.IMPACT}, {"frag", "impact"})
	M.NADE_NAME = JS.ordered({frag = "FRAG", impact = "IMPACT"}, {"frag", "impact"})
	M.IMPACT_PAIR = M.sprite(nil, 11, 8, function(_, g)
			g:drawImage(M.IMPACT, 0, 2)
			g:drawImage(M.IMPACT, 6, 2)
		end)
	M.FIST_ICON = M.sprite(nil, 9, 7, function(_, g)
			return g:drawImage(M_combat_gunart.HANDS.open.img, 1, 0, (M_combat_gunart.HANDS.open.img.width or 0/0) * 1, (M_combat_gunart.HANDS.open.img.height or 0/0) * 1)
		end)
	-- ---------- the game ----------
	M.game = JS.accessors(JS.ordered({
			level = M.level,
			weapons = M_combat_weapons.WEAPONS,
			fighters = JS.arr({length = 0}),
			props = JS.arr({length = 0}),
			bullets = JS.arr({length = 0}),
			grenades = JS.arr({length = 0}),
			pickups = JS.arr({length = 0}),
			feed = JS.arr({length = 0}),
			blasts = JS.arr({length = 0}),
			thrown = JS.arr({length = 0}),
			numbers = JS.arr({length = 0}),
			racks = JS.arr({length = 0}),
			arrows = JS.arr({length = 0}),
			voids = JS.arr({length = 0}),
			fists = JS.arr({length = 0}),
			galaxies = JS.arr({length = 0}),
			swordSets = JS.arr({length = 0}),
			punches = JS.arr({length = 0}),
			bursts = JS.arr({length = 0}),
			bats = JS.arr({length = 0}),
			bloods = JS.arr({length = 0}),
			rifts = JS.arr({length = 0}),
			fangs = JS.arr({length = 0}),
			missiles = JS.arr({length = 0}),
			tags = JS.arr({length = 0}),
			obj = nil,
			noCooldown = function(_, f) return (if M.state == "training" then M.isTrainee(nil, f) and (not M.trainCfg.cooldowns) else M.settings.cd == 0) end,
			cdRate = function(_)
			return (if M.state == "training" or not (M.settings.cd and M.settings.cd ~= 0 and M.settings.cd == M.settings.cd) then 1 else 1 / (M.settings.cd or 0/0))
		end,
			kick = function(_, dx, dy) return M.renderer:kick(dx, dy) end,
			loose = function(_, f, targets, point) return M.loose(nil, f, targets, point) end,
			flameFist = function(_, f, x, y, a, v) return M.flameFist(nil, f, x, y, a, v) end,
			summonSwords = function(_, f, seed, n) return M.summonSwords(nil, f, seed, n) end,
			barrierBurst = function(_, f, broken, charge) return M.barrierBurst(nil, f, broken, charge) end,
			summonBats = function(_, f) return M.summonBats(nil, f) end,
			deflectEnd = function(self, f, m)
			self.bursts:push({
					kind = "cut",
					x = f.x,
					y = (f.y or 0/0) - 14,
					x0 = m.x0,
					y0 = m.y0,
					t = 0,
					seed = math.random() * 100,
				})
			self.lights:flash(f.x, (f.y or 0/0) - 14, 90, "90, 255, 190", 0.15)
			self.fx:vfx("glitter", m.x0, m.y0, {
					x1 = f.x,
					y1 = (f.y or 0/0) - 14,
					r = 7,
					n = 14,
					pal = "mint",
					size = 5,
					dur = 0.4,
				})
			if f == M.player then
				M.renderer:kick(math.cos((m.a or 0/0)) * 3, math.sin((m.a or 0/0)) * 3)
			end
		end,
			deflectCut = function(self, f, m, dmg)
			local ux = math.cos((m.a or 0/0))
			local uy = math.sin((m.a or 0/0))
			for _, v in JS.nextItem, self.fighters, -1 do
				if v == f or not (v.alive and v.alive ~= 0 and v.alive ~= "") or v.vanish and v.vanish ~= 0 and v.vanish ~= "" or not self:foes(f, v) or JS.truthy(JS.get(v, "hidden", "get_hidden")) and not JS.truthy(JS.get(v, "glimpsed", "get_glimpsed")) or JS.truthy(JS.S.includes(m.hit, v)) then
					continue
				end
				if JS.hypot((v.x or 0/0) - (f.x or 0/0), (v.y or 0/0) - 14 - ((f.y or 0/0) - 14)) > 22 then
					continue
				end
				m.hit:push(v)
				v.hitHow = "DEFLECT"
				v:hurt(dmg, f, ux * 240, -120)
				self.fx:sparks(v.x, (v.y or 0/0) - 14, 12, ux, uy, "#7affd0")
				self.fx:vfx("slash", v.x, (v.y or 0/0) - 14, {
							r = 28,
							a = (m.a or 0/0) - (if ux >= 0 then 0.4 else -0.4),
							sweep = 2.4,
							dir = (if ux >= 0 then 1 else -1),
							pal = "mint",
							tilt = 0.55,
							dur = 0.32,
						})
				self.fx:vfx("star", v.x, (v.y or 0/0) - 14, {r = 12, pal = "mint"})
				self.punches:push({x = v.x, y = (v.y or 0/0) - 14, ax = ux, ay = uy, t = 0, seed = math.random() * 100})
			end
		end,
			hackBurst = function(_, f) return M.hackBurst(nil, f) end,
			drain = function(self, f, hp)
			if not (f.alive and f.alive ~= 0 and f.alive ~= "") or (hp or 0/0) <= 0 then
				return
			end
			f.hp = math.min((f.maxHp or 0/0), (JS.add(f.hp, hp) or 0/0))
			self.numbers:push({text = "+" .. JS.str(math.floor((hp or 0/0) + 0.5)), x = JS.add(f.x, M.rand(nil, -6, 6)), y = (f.y or 0/0) - 34, t = 0, color = "#5aff7a", big = false})
		end,
			objective = function(_, f) return M.objectiveFor(nil, f) end,
			throwFangs = function(_, f) return M.throwFangs(nil, f) end,
			recallFangs = function(_, f, dur) return M.recallFangs(nil, f, dur) end,
			aurumOn = function(_, f) return M.aurumOn(nil, f) end,
			aurumOff = function(_, f) return M.aurumOff(nil, f) end,
			reapCut = function(_, f, v, dmg, ux, uy, last) return M.reapCut(nil, f, v, dmg, ux, uy, last) end,
			fangDash = function(_, f, v) return M.fangDash(nil, f, v) end,
			blazeGo = function(_, f, x, y, a) return M.game.bursts:push({kind = "blazego", x = x, y = y, a = a, t = 0}) end,
			lockMissile = function(_, f, v, x, y) return M.lockMissile(nil, f, v, x, y) end,
			eaFire = function(_, f, x, y, a) return M.eaFire(nil, f, x, y, a) end,
			eaBeam = function(_, f, x, y, a, len, wk, seed) return M.eaBeam(nil, f, x, y, a, len, wk, seed) end,
			xcFire = function(_, f, x, y, a) return M.xcFire(nil, f, x, y, a) end,
			jcOpen = function(_, f, x, y) return M.jcOpen(nil, f, x, y) end,
			jcCut = function(_, f, x, y, r, dmg, last) return M.jcCut(nil, f, x, y, r, dmg, last) end,
			xcBeam = function(_, f, x, y, a, len, wk, seed) return M.xcBeam(nil, f, x, y, a, len, wk, seed) end,
			cloakStab = function(self, f, k)
			local v = k.prey
			local near
			do
				local _t1 = v and v.alive
				near = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then JS.hypot((v.x or 0/0) - (f.x or 0/0), (v.y or 0/0) - (f.y or 0/0)) < 76 else _t1)
			end
			local x = (if near then v.x else (f.x or 0/0) + math.cos((f.aim or 0/0)) * 16)
			local y = (if near then (v.y or 0/0) - 14 else (f.y or 0/0) - 14 + math.sin((f.aim or 0/0)) * 16)
			local back = not not (near and k.backstab == v)
			self.bursts:push({
					kind = "stab",
					x = x,
					y = y,
					a = f.aim,
					back = back,
					t = 0,
					seed = math.random() * 10,
				})
			self.fx:vfx("slash", x, y, {
					r = (if back then 24 else 18),
					a = (f.aim or 0/0) - 0.5,
					sweep = 1.8,
					dir = 1,
					pal = (if back then "holy" else "violet"),
					w = (if back then 8 else 5),
					tilt = 0.6,
					dur = 0.3,
				})
			if back then
				self.fx:vfx("star", x, y, {r = 18, pal = "holy"})
			end
			self.lights:flash(x, y, (if back then 120 else 80), (if back then "255, 210, 120" else "180, 120, 255"), (if back then 0.3 else 0.18))
			if f == M.player or v == M.player then
				M.renderer:kick(math.cos((f.aim or 0/0)) * (if back then 6 else 3), math.sin((f.aim or 0/0)) * (if back then 6 else 3))
			end
		end,
			openRift = function(self, f)
			do
				local _t2 = self.rifts
				local _t1 = ((if self.riftIds ~= nil then self.riftIds else 0) or 0/0) + 1
				self.riftIds = _t1
				_t2:push({
					id = _t1,
					owner = f,
					a = {x = f.x, y = f.y},
					b = nil,
					path = JS.arr({[0] = {x = f.x, y = f.y}, length = 1}),
					t = 0,
					open = false,
					life = 14,
					seed = math.random() * 10,
				})
			end
			self.bursts:push({kind = "rift", x = f.x, y = (f.y or 0/0) - 15, t = 0})
			self.fx:vfx("ring", f.x, (f.y or 0/0) - 15, {r = 34, pal = "violet", w = 4, sq = 1.6})
			self.fx:vfx("glitter", f.x, (f.y or 0/0) - 15, {r = 24, n = 9, pal = "violet", size = 5, sq = 1.4})
			self.lights:flash(f.x, (f.y or 0/0) - 15, 110, "170, 90, 255", 0.25)
		end,
			stealHit = function(self, f, v)
			if JS.truthy(v.adaptedTo and v.adaptedTo(v, "skill:steal")) then
				f.stolen = nil
				self:onAdapted(v, "skill:steal")
				return
			end
			local info = M.SKILL_INFO:find(function(_, k) return k.key == (f.stolen and f.stolen.skill) end)
			if f.stolen and f.stolen ~= 0 and f.stolen ~= "" then
				G.Object:assign(f.stolen, {name = (info and info.name) or JS.S.toUpperCase(f.stolen.skill), color = info and info.color})
			end
			v:hacked(1.5, "skill:steal")
			self.bursts:push({
					kind = "steal",
					x = v.x,
					y = (v.y or 0/0) - 14,
					x0 = f.x,
					y0 = (f.y or 0/0) - 17,
					owner = f,
					t = 0,
					seed = math.random() * 6,
				})
			self.fx:sparks(v.x, (v.y or 0/0) - 14, 16, 0, -1, "#ff6ad8")
			self.fx:vfx("ring", v.x, (v.y or 0/0) - 14, {r = 30, pal = "void", w = 4})
			self.fx:vfx("bolt", f.x, (f.y or 0/0) - 17, {x1 = v.x, y1 = (v.y or 0/0) - 14, pal = "void", dur = 0.3, fork = 1})
			self.lights:flash(v.x, (v.y or 0/0) - 14, 130, "255, 90, 220", 0.3)
			if f == M.player or v == M.player then
				M.renderer:kick(0, -3)
			end
		end,
			chidoriStrike = function(self, f, m)
			do
				for _, o in JS.nextItem, self.fighters, -1 do
					if o == f or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or o.wraith and o.wraith ~= 0 and o.wraith ~= "" or not self:foes(f, o) or JS.truthy(JS.get(o, "hidden", "get_hidden")) and not JS.truthy(JS.get(o, "glimpsed", "get_glimpsed")) then
						continue
					end
					if math.abs((o.x or 0/0) - (f.x or 0/0)) > 15 or math.abs((o.y or 0/0) - (f.y or 0/0)) > 22 then
						continue
					end
					local dir
					do
						local _t1 = math.sign((o.x or 0/0) - (f.x or 0/0))
						dir = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else f.facing)
					end
					local a = (if m.phase == "lunge" then m.a else (if (dir or 0/0) > 0 then 0 else 3.141592653589793))
					o.hitHow = "CHIDORI"
					if not JS.truthy(o:hurt(120, f, math.cos((a or 0/0)) * 60, -30)) then
						continue
					end
					m.pin = {x = o.x, y = o.y, fx = (o.x or 0/0) - math.cos((a or 0/0)) * 12, fy = f.y}
					self.fx:sparks(o.x, (o.y or 0/0) - 14, 30, math.cos((a or 0/0)), math.sin((a or 0/0)), "#ffffff")
					self.fx:vfx("star", o.x, (o.y or 0/0) - 14, {r = 22, pal = "volt", dur = 0.3})
					for i = 0, 3 do
						local b = JS.add(a, M.rand(nil, -1.2, 1.2))
						local L = M.rand(nil, 26, 46)
						self.fx:vfx("bolt", o.x, (o.y or 0/0) - 14, {x1 = (o.x or 0/0) + math.cos((b or 0/0)) * (L or 0/0), y1 = (o.y or 0/0) - 14 + math.sin((b or 0/0)) * (L or 0/0), pal = "volt", dur = 0.35, fork = 1})
					end
					self.lights:flash(o.x, (o.y or 0/0) - 14, 200, "170, 220, 255", 0.5)
					if f == M.player or o == M.player then
						M.renderer:kick(math.cos((a or 0/0)) * 5, math.sin((a or 0/0)) * 5)
					end
					return o
				end
			end
			return nil
		end,
			chidoriHold = function(self, f, m)
			local v = m.victim
			local p = m.pin
			if not (p and p ~= 0 and p ~= "") then
				return
			end
			f.x = p.fx
			if JS.truthy(v and v.alive) then
				v.x = p.x
				v.y = p.y
				v.vy = 0
				v.vx = 0
				v.heldT = 0.1
				if (m.t or 0/0) < 0.4 then
					v.flash = 0
				end
			end
			if math.random() < 0.5 then
				self.fx:sparks(p.x, (p.y or 0/0) - 14, 1, math.cos((m.a or 0/0)), math.sin((m.a or 0/0)), "#9fe6ff")
			end
		end,
			chidoriRelease = function(self, f, m)
			local v = m.victim
			local a = m.a
			local p = (if m.pin ~= nil then m.pin else {x = f.x, y = f.y})
			if JS.truthy(v and v.alive) then
				v.vx = math.cos((a or 0/0)) * 420
				v.vy = math.sin((a or 0/0)) * 140 - 190
				v.onGround = false
			end
			f.vx = -math.cos((a or 0/0)) * 90
			self.bursts:push({kind = "chidori", x = p.x, y = (p.y or 0/0) - 14, a = a, t = 0, seed = math.random() * 100})
			self.fx:sparks(p.x, (p.y or 0/0) - 14, 24, math.cos((a or 0/0)), math.sin((a or 0/0)), "#bfefff")
			self.fx:vfx("ring", p.x, (p.y or 0/0) - 14, {r = 40, pal = "volt", w = 6})
			self.fx:vfx("spikes", p.x, (p.y or 0/0) - 14, {r = 40, n = 9, pal = "volt", a = a, spread = 2.2})
			self.lights:flash(p.x, (p.y or 0/0) - 14, 160, "150, 210, 255", 0.35)
			if f == M.player or v == M.player then
				M.renderer:kick(math.cos((a or 0/0)) * 8, math.sin((a or 0/0)) * 8)
			end
		end,
			roarBurst = function(self, f)
			local mx = (f.x or 0/0) + (f.facing or 0/0) * 6
			local my = (JS.add(f.y, f.pose.head) or 0/0) - 15
			self.fx:vfx("aura", f.x, f.y, {r = 13, h = 46, pal = "blood", dur = 0.75})
			self.fx:vfx("lines", mx, my, {r = 165, dir = f.facing, pal = "blood", n = 34, dur = 0.5})
			self.fx:vfx("roar", mx, my, {r = 172.5, dir = f.facing, pal = "blood", n = 4})
			self.fx:vfx("roar", mx, my, {r = 120, dir = f.facing, pal = "fire", n = 3, delay = 0.12})
			self.fx:vfx("dust", f.x, f.y, {r = 135, dur = 1.1})
			self.fx:vfx("star", mx, my, {r = 22, pal = "fire", dur = 0.35})
			self.fx:debris(f.x, f.y, 6, JS.arr({[0] = "#2b3a37", "#46584f", "#7a8a80", length = 3}), 0.6)
			self.fx:vfx("ring", f.x, (f.y or 0/0) - 14, {r = 150, pal = "fire", w = 7, sq = 0.7, dur = 0.55})
			self.fx:vfx("ring", f.x, (f.y or 0/0) - 14, {r = 105, pal = "blood", w = 4, sq = 0.7, dur = 0.5, delay = 0.1})
			self.fx:vfx("spikes", mx, my, {r = 34, n = 8, pal = "fire", a = (if (f.facing or 0/0) > 0 then 0 else 3.141592653589793), spread = 1.7, dur = 0.32})
			self.fx:dust((f.x or 0/0) - 12, f.y, 7)
			self.fx:dust((f.x or 0/0) + 12, f.y, 7)
			self.lights:flash(mx, my, 170, "255, 80, 40", 0.4)
			local near = math.max(0, 1 - JS.hypot((M.player.x or 0/0) - (f.x or 0/0), (M.player.y or 0/0) - (f.y or 0/0)) / 260)
			if near > 0 then
				M.renderer:kick((math.random() - 0.5) * 9 * near, (-5) * near)
			end
			for _, o in JS.nextItem, self.fighters, -1 do
				if o == f or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not self:foes(f, o) or JS.hypot((o.x or 0/0) - (f.x or 0/0), (o.y or 0/0) - (f.y or 0/0)) > 150 then
					continue
				end
				if not self:los(f.x, (f.y or 0/0) - 14, o.x, (o.y or 0/0) - 14) and not self:los(mx, my, o.x, (o.y or 0/0) - 24) then
					continue
				end
				if JS.truthy(JS.get(o, "untouchable", "get_untouchable")) then
					continue
				end
				if JS.truthy(o.adaptedTo and o.adaptedTo(o, "skill:roar")) then
					self:onAdapted(o, "skill:roar")
					continue
				end
				if o.noteHarm then
					o.noteHarm(o, "skill:roar", "roar")
				end
				o.fearT = 1.8
				o.fearX = f.x
				self.fx:vfx("star", o.x, (o.y or 0/0) - 32, {r = 9, pal = "blood", dur = 0.3})
			end
		end,
			truckFlare = function(self, f)
			local x = JS.add(f.x, f.truck.fx)
			local y = JS.add(f.y, f.truck.fy)
			self.fx:vfx("star", x, (y or 0/0) - 4, {r = 10, pal = "ice", dur = 0.25})
			self.fx:sparks(x, (y or 0/0) - 4, 8, 0, -1, "#e0f4ff")
			self.fx:puff(x, (y or 0/0) - 2)
			self.lights:flash(x, y, 70, "170, 220, 255", 0.3)
		end,
			truckBurst = function(self, f, x, y)
			self.fx:vfx("star", x, y, {r = 34, pal = "ice", dur = 0.5})
			self.fx:vfx("ring", x, y, {r = 60, pal = "ice", w = 4, dur = 0.6})
			self.fx:vfx("glitter", x, y, {r = 50, n = 26, pal = "ice", size = 4, dur = 1.2})
			self.fx:vfx("spikes", x, y, {r = 30, n = 12, pal = "ice", dur = 0.4})
			self.lights:flash(x, y, 320, "160, 215, 255", 0.45)
		end,
			truckCall = function(self, f, v)
			local m = f.truck
			self.fx:vfx("ring", m.gx, (f.y or 0/0) - 30, {r = 34, pal = "ice", w = 5, sq = 1.8, dur = 0.5})
			self.fx:vfx("spikes", m.gx, (f.y or 0/0) - 30, {r = 30, n = 10, pal = "ice", dur = 0.4})
			self.fx:vfx("glitter", m.gx, (f.y or 0/0) - 30, {r = 26, n = 14, pal = "ice", size = 4, sq = 1.6, dur = 0.8})
			self.fx:vfx("star", v.x, (v.y or 0/0) - 15, {r = 16, pal = "blood", dur = 0.35})
			self.lights:flash(m.gx, (f.y or 0/0) - 30, 160, "140, 200, 255", 0.4)
			if f == M.player then
				M.renderer:kick(0, 2)
			end
		end,
			truckBoard = function(self, f)
			self.fx:puff(f.x, (f.y or 0/0) - 6)
			self.fx:vfx("glitter", f.x, (f.y or 0/0) - 20, {r = 16, n = 8, pal = "ice", size = 3, dur = 0.4})
		end,
			truckRam = function(self, f, m)
			for _, o in JS.nextItem, self.fighters, -1 do
				if o == f or o == m.target or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not self:foes(f, o) or JS.truthy(JS.S.includes(m.hit, o)) then
					continue
				end
				if math.abs((o.x or 0/0) - (m.tx or 0/0)) > 46 or (o.y or 0/0) < (m.ty or 0/0) - 40 or (o.y or 0/0) > ((m.ty or 0/0) + 34 or 0/0) then
					continue
				end
				m.hit:push(o)
				if JS.truthy(o.adaptedTo and o.adaptedTo(o, "skill:truck")) then
					self:onAdapted(o, "skill:truck")
					continue
				end
				o.hitHow = "ICE TRUCK"
				if not JS.truthy(o:hurt(45, f, (m.dir or 0/0) * 380, -260)) then
					continue
				end
				self.fx:vfx("star", o.x, (o.y or 0/0) - 16, {r = 14, pal = "ice", dur = 0.3})
				self.fx:sparks(o.x, (o.y or 0/0) - 14, 14, m.dir, -0.5, "#e0f4ff")
				if o == M.player or f == M.player then
					M.renderer:kick((m.dir or 0/0) * 5, -3)
				end
			end
		end,
			truckCrash = function(self, f, v, m)
			local x = (m.tx or 0/0) + (m.dir or 0/0) * 84 * 0.35
			local y = (m.ty or 0/0) - 16
			self.bursts:push({
					kind = "truckwreck",
					x = m.tx,
					y = m.ty,
					dir = m.dir,
					t = 0,
					life = 1.5,
					seed = math.random() * 100,
					road = JS.S.slice(m.road, -24):map(function(_, p) return {x = p.x, y = p.y} end),
				})
			self.fx:vfx("blast", x, y, {r = 46, pal = "ice", dur = 1})
			self.fx:vfx("ring", x, y, {r = 90, pal = "ice", w = 8, sq = 0.6, dur = 0.6})
			self.fx:vfx("ring", x, y, {r = 56, pal = "steel", w = 4, sq = 0.7, dur = 0.45, delay = 0.08})
			self.fx:vfx("spikes", x, y, {r = 56, n = 16, pal = "ice", a = (if (m.dir or 0/0) > 0 then 0 else 3.141592653589793), spread = 3.2, dur = 0.5})
			self.fx:vfx("star", x, y, {r = 40, pal = "ice", dur = 0.4})
			self.fx:vfx("glitter", x, y, {r = 60, n = 30, pal = "ice", size = 5, dur = 1.3})
			self.fx:vfx("lines", x, y, {r = 120, dir = m.dir, pal = "ice", n = 30, dur = 0.45})
			self.fx:vfx("dust", x, m.ty, {r = 110, dur = 1})
			self.fx:debris(x, y, 10, JS.arr({[0] = "#e2e9f1", "#bcc8d6", "#2a74d8", "#1c2026", "#cfeeff", length = 5}), 1)
			self.fx:sparks(x, y, 30, m.dir, -0.4, "#ffffff")
			self.lights:flash(x, y, 280, "170, 225, 255", 0.6)
			local near = math.max(0, 1 - JS.hypot((M.player.x or 0/0) - (x or 0/0), (M.player.y or 0/0) - y) / 320)
			if near > 0 then
				M.renderer:kick((m.dir or 0/0) * 12 * near, (-7) * near)
			end
			for _, o in JS.nextItem, self.fighters, -1 do
				if o == f or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not self:foes(f, o) then
					continue
				end
				local hit = o == v
				local d = JS.hypot((o.x or 0/0) - (x or 0/0), (o.y or 0/0) - 14 - y)
				if not hit and d > 56 then
					continue
				end
				if JS.truthy(o.adaptedTo and o.adaptedTo(o, "skill:truck")) then
					self:onAdapted(o, "skill:truck")
					continue
				end
				o.hitHow = "ICE TRUCK"
				if not JS.truthy(o:hurt((if hit then 165 else 55), f, (m.dir or 0/0) * (if hit then 60 else 340), (if hit then -40 else -240))) then
					continue
				end
				if not hit or not (o.alive and o.alive ~= 0 and o.alive ~= "") then
					continue
				end
				o.iceT = 0.9
				o.iceDir = m.dir
				o.vy = 0
				o.vx = 0
				self.fx:vfx("spikes", o.x, (o.y or 0/0) - 18, {r = 26, n = 10, pal = "ice", dur = 0.4})
			end
		end,
			iceShatter = function(self, o)
			self.fx:vfx("spikes", o.x, (o.y or 0/0) - 18, {r = 36, n = 14, pal = "ice", dur = 0.45})
			self.fx:vfx("glitter", o.x, (o.y or 0/0) - 18, {r = 24, n = 16, pal = "ice", size = 4, dur = 0.8})
			self.fx:vfx("ring", o.x, (o.y or 0/0) - 18, {r = 34, pal = "ice", w = 4, dur = 0.4})
			self.fx:debris(o.x, (o.y or 0/0) - 18, 8, JS.arr({[0] = "#cfeeff", "#a8dcff", "#ffffff", length = 3}), 0.8)
			self.lights:flash(o.x, (o.y or 0/0) - 18, 120, "170, 225, 255", 0.35)
		end,
			guanCall = function(self, f)
			self.fx:vfx("star", f.x, (f.y or 0/0) - 20, {r = 16, pal = "holy", dur = 0.4})
			self.fx:vfx("ring", f.x, (f.y or 0/0) - 20, {r = 40, pal = "holy", w = 3, dur = 0.5})
			self.fx:vfx("aura", f.x, f.y, {r = 14, h = 40, pal = "holy", dur = 0.8})
			self.lights:flash(f.x, (f.y or 0/0) - 20, 120, "255, 220, 140", 0.3)
		end,
			guanRise = function(self, f)
			local m = f.guan
			local cy = (m.ay or 0/0) - 120
			self.fx:vfx("star", m.ax, (m.ay or 0/0) - 186, {r = 46, pal = "holy", dur = 0.6})
			self.fx:vfx("ring", m.ax, cy, {r = 150, pal = "holy", w = 8, sq = 1.1, dur = 0.8})
			self.fx:vfx("ring", m.ax, m.ay, {r = 110, pal = "holy", w = 5, sq = 0.25, dur = 0.6})
			self.fx:vfx("glitter", m.ax, cy, {r = 80, n = 40, pal = "holy", size = 5, dur = 1.4})
			self.fx:vfx("dust", m.ax, m.ay, {r = 140, dur = 1.1})
			self.fx:vfx("lines", m.ax, cy, {r = 170, dir = 0, pal = "holy", n = 36, dur = 0.6})
			self.lights:flash(m.ax, cy, 360, "255, 215, 130", 0.55)
			local near = math.max(0, 1 - JS.hypot((M.player.x or 0/0) - (f.x or 0/0), (M.player.y or 0/0) - (f.y or 0/0)) / 360)
			if near > 0 then
				M.renderer:kick((math.random() - 0.5) * 8 * near, 6 * near)
			end
		end,
			guanSlap = function(self, f, a)
			local x = a.tx
			local y = a.ty
			local m = f.guan
			local dir
			do
				local _t2 = (x or 0/0)
				local _t1 = m and m.ax
				local _t3 = math.sign(_t2 - ((if _t1 ~= nil then _t1 else f.x) or 0/0))
				dir = (if _t3 and _t3 ~= 0 and _t3 == _t3 then _t3 else f.facing)
			end
			self.fx:vfx("star", x, y, {r = 26, pal = "holy", dur = 0.3})
			self.fx:vfx("ring", x, y, {r = 54, pal = "holy", w = 6, sq = 0.8, dur = 0.45})
			self.fx:vfx("spikes", x, y, {r = 38, n = 12, pal = "holy", dur = 0.35})
			self.fx:vfx("glitter", x, y, {r = 30, n = 12, pal = "holy", size = 4, dur = 0.7})
			local floorY = math.floor(((y or 0/0) + 10 or 0/0) / 16)
			if self.level:get(math.floor((x or 0/0) / 16), floorY) == 1 then
				self.fx:vfx("dust", x, floorY * 16, {r = 60, dur = 0.8})
				self.fx:debris(x, (y or 0/0) + 6, 6, JS.arr({[0] = "#2b3a37", "#46584f", "#7a8a80", length = 3}), 0.6)
			end
			self.lights:flash(x, y, 160, "255, 215, 130", 0.4)
			local near = math.max(0, 1 - JS.hypot((M.player.x or 0/0) - (x or 0/0), (M.player.y or 0/0) - (y or 0/0)) / 260)
			if near > 0 then
				M.renderer:kick((dir or 0/0) * 5 * near, 6 * near)
			end
			for _, o in JS.nextItem, self.fighters, -1 do
				if o == f or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or not self:foes(f, o) then
					continue
				end
				if JS.hypot((o.x or 0/0) - (x or 0/0), (o.y or 0/0) - 14 - (y or 0/0)) > 36 then
					continue
				end
				if JS.truthy(o.adaptedTo and o.adaptedTo(o, "skill:guanyin")) then
					self:onAdapted(o, "skill:guanyin")
					continue
				end
				o.hitHow = "GUANYIN"
				if not JS.truthy(o:hurt(34, f, (dir or 0/0) * 330, -230)) then
					continue
				end
				self.fx:sparks(o.x, (o.y or 0/0) - 14, 16, dir, -0.5, "#fff6d0")
			end
		end,
			guanEnd = function(self, f)
			local m = (if f.guan ~= nil then f.guan else {ax = f.x, ay = f.y})
			self.fx:vfx("glitter", m.ax, (m.ay or 0/0) - 120, {r = 80, n = 34, pal = "holy", size = 4, dur = 1.2})
			self.fx:vfx("star", m.ax, (m.ay or 0/0) - 186, {r = 30, pal = "holy", dur = 0.4})
			self.lights:flash(m.ax, (m.ay or 0/0) - 120, 200, "255, 215, 130", 0.25)
		end,
			adaptStart = function(self, f)
			self.fx:vfx("ring", f.x, (f.y or 0/0) - 46, {r = 26, pal = "holy", w = 3, sq = 0.45, dur = 0.4})
			self.fx:vfx("glitter", f.x, (f.y or 0/0) - 46, {r = 14, n = 8, pal = "holy", size = 4, sq = 0.5, dur = 0.5})
			self.lights:flash(f.x, (f.y or 0/0) - 40, 90, "255, 220, 140", 0.2)
		end,
			adaptDone = function(self, f, m)
			local y = (f.y or 0/0) - 46
			self.fx:vfx("ring", f.x, y, {r = 48, pal = "holy", w = 6, dur = 0.5})
			self.fx:vfx("ring", f.x, (f.y or 0/0) - 14, {r = 70, pal = "holy", w = 4, sq = 0.6, dur = 0.6, delay = 0.05})
			self.fx:vfx("star", f.x, y, {r = 24, pal = "holy", dur = 0.45})
			self.fx:vfx("glitter", f.x, (f.y or 0/0) - 30, {r = 40, n = 18, pal = "holy", size = 6, dur = 0.6})
			self.lights:flash(f.x, y, 180, "255, 220, 140", 0.45)
			if f == M.player then
				M.renderer:kick(0, -4)
			end
		end,
			adaptNothing = function(self, f)
			if ((if f._adaptNope ~= nil then f._adaptNope else -9) or 0/0) > (self.time or 0/0) - 0.6 then
				return
			end
			f._adaptNope = self.time
			if f == M.player or f.peer and f.peer ~= 0 and f.peer ~= "" then
				self.numbers:push({text = "NOTHING TO ADAPT TO", x = f.x, y = (f.y or 0/0) - 66, t = 0, color = "#a8a090", big = false})
			end
		end,
			onAdapted = function(self, v, key)
			v.adaptFlashAt = self.time
			if ((if v._adaptSaid ~= nil then v._adaptSaid else -9) or 0/0) > (self.time or 0/0) - 0.45 then
				return
			end
			v._adaptSaid = self.time
			self.numbers:push({text = "ADAPTED", x = JS.add(v.x, M.rand(nil, -4, 4)), y = (v.y or 0/0) - 36, t = 0, color = "#ffd27a", big = false})
			self.fx:vfx("star", v.x, (v.y or 0/0) - 16, {r = 12, pal = "holy", dur = 0.3})
			self.fx:vfx("ring", v.x, (v.y or 0/0) - 16, {r = 18, pal = "holy", w = 2, dur = 0.3})
		end,
			cardPin = function(_, f)
			return (if f == M.player and M.cardPin and M.cardPin ~= 0 and M.cardPin ~= "" and not M_arena_online.online.watching then M.renderer:screenToWorld(M.cardPin.x, M.cardPin.y) else nil)
		end,
			shareCard = function(self, f, kind)
			local links = JS.arr({length = 0})
			local is = function(_, q) return kind == q or kind == "joker" end
			do
				for _, o in JS.nextItem, self.fighters, -1 do
					if o == f or not (o.alive and o.alive ~= 0 and o.alive ~= "") or o.isDecoy and o.isDecoy ~= 0 and o.isDecoy ~= "" or o.vanish and o.vanish ~= 0 and o.vanish ~= "" or JS.hypot((o.x or 0/0) - (f.x or 0/0), (o.y or 0/0) - (f.y or 0/0)) > 170 then
						continue
					end
					if self:foes(f, o) then
						if JS.truthy(o.adaptedTo and o.adaptedTo(o, "skill:cards")) then
							self:onAdapted(o, "skill:cards")
							continue
						end
						if o.noteHarm then
							o.noteHarm(o, "skill:cards", "cards")
						end
						-- the other side of the card
						local dx = (o.x or 0/0) - (f.x or 0/0)
						local dy = (o.y or 0/0) - (f.y or 0/0)
						local d
						do
							local _t1 = JS.hypot(dx, dy)
							d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
						end
						if is(nil, "red") then
							o.hitHow = "BUFF CARDS"
							o:hurt(20, f, 0, -40)
							self.fx:sparks(o.x, (o.y or 0/0) - 14, 8, 0, -1, "#ff5a48")
						end
						if is(nil, "blue") then
							o.vx = (o.vx or 0/0) + dx / d * 420
							o.vy = math.min((o.vy or 0/0), -180)
							self.fx:sparks(o.x, (o.y or 0/0) - 14, 8, dx / d, -0.3, "#5ac8ff")
						end
						if is(nil, "purple") then
							o.jamT = math.max(((if o.jamT ~= nil then o.jamT else 0) or 0/0), 1.2)
							self.fx:sparks(o.x, (o.y or 0/0) - 24, 8, 0, -1, "#c88aff")
						end
						links:push({x = o.x, y = (o.y or 0/0) - 14, foe = true})
						continue
					end
					local k = (if kind == "green" then 1 else 0.7)
					local left = (M_arena_fighter.CARD_LAST[kind] or 0/0) * k
					o.allyCard = {kind = kind, left = left, total = left}
					if o.cardLands then
						o.cardLands(o, kind, k)
					end
					if kind == "purple" then
						o.fade = {t = 0, dur = 0.3, out = true, seed = math.random() * 100, rgb = "180, 110, 255"}
					end
					self.fx:sparks(o.x, (o.y or 0/0) - 18, 8, 0, -1, "#ffe08a")
					links:push({x = o.x, y = (o.y or 0/0) - 14})
				end
			end
			self.bursts:push({
					kind = "card",
					card = kind,
					x = f.x,
					y = (f.y or 0/0) - 14,
					t = 0,
					seed = math.random() * 100,
					r = 170,
					links = links,
				})
			local cp
			do
				local _t1 = ({red = "fire", green = "mint", blue = "volt", purple = "violet", joker = "holy"})[kind]
				cp = (if _t1 ~= nil then _t1 else "holy")
			end
			self.fx:vfx("ring", f.x, (f.y or 0/0) - 14, {r = 44, pal = cp, w = 4})
			self.fx:vfx("glitter", f.x, (f.y or 0/0) - 22, {r = 30, n = 12, pal = cp, size = 6, dur = 0.5})
			do
				local _t2 = self.lights
				local _t3 = f.x
				local _t4 = (f.y or 0/0) - 14
				local _t1 = M_arena_skillfx.CARDS[kind] and M_arena_skillfx.CARDS[kind].rgb
				_t2:flash(_t3, _t4, 170, (if _t1 ~= nil then _t1 else "255, 210, 90"), 0.3)
			end
		end,
			onShieldHit = function(self, v, d)
			self.numbers:push({text = math.floor((d or 0/0) + 0.5), x = JS.add(v.x, M.rand(nil, -5, 5)), y = (v.y or 0/0) - 34, t = 0, color = "#8fdcff", big = false})
			self.fx:sparks(v.x, (v.y or 0/0) - 14, 3, 0, -1, "#8fdcff")
		end,
			galaxy = function(_, f, x, y, seed)
			return M.game.galaxies:push({
				owner = f,
				x = x,
				y = y,
				seed = seed,
				t = 0,
				boomed = false,
				burn = G.Map.new(),
			})
		end,
			hollowPurple = function(_, f, x, y, a)
			return M.game.voids:push({
				owner = f,
				x = x,
				y = y,
				x0 = x,
				y0 = y,
				a = a,
				sp = 120,
				dist = 0,
				t = 0,
				hit = G.Set.new(),
				done = -1,
			})
		end,
			loadout = function(self)
			local want
			do
				local _t3
				if M.settings.start == "fists" then
					_t3 = nil
				else
					local _t2
					if M.settings.start == "random" then
						local _t1 = M.pick(nil, M.GUN_POOL:filter(M.gunOK))
						_t2 = (if _t1 ~= nil then _t1 else nil)
					else
						_t2 = "m9"
					end
					_t3 = _t2
				end
				want = _t3
			end
			local gun = (if want and want ~= 0 and want ~= "" and M.gunOK(nil, want) then want else nil)
			return {gun = gun, ammo = (if gun and gun ~= 0 and gun ~= "" then (JS.get(M_combat_weapons.WEAPONS[gun], "magSize", "get_magSize") or 0/0) * (if gun == "m9" then 3 else 2) else 0), grenades = M.settings.nades, hp = M.settings.hp, melee = (if M.settings.start == "knife" then "knife" else nil)}
		end,
			nadeArt = function(_, kind) return (if M.NADE_ART[kind] ~= nil then M.NADE_ART[kind] else M.NADE) end,
			pickNext = function(self, f, key)
			if not M.picking(nil) or f.alive and f.alive ~= 0 and f.alive ~= "" or key ~= nil and (not (M_arena_fighter.SKILL_CD[key] and M_arena_fighter.SKILL_CD[key] ~= 0 and M_arena_fighter.SKILL_CD[key] ~= "") or not M.skillOK(nil, key)) then
				return
			end
			f.nextSkill = key
			if not (f.picked and f.picked ~= 0 and f.picked ~= "") and (f.respawnT or 0/0) > 0 then
				f.respawnT = math.max(0.4, (f.respawnT or 0/0) - 4)
			end
			f.picked = true
		end,
			foes = function(self, a, b)
			if a.vanish and a.vanish ~= 0 and a.vanish ~= "" or b.vanish and b.vanish ~= 0 and b.vanish ~= "" or a.dummy and a.dummy ~= 0 and a.dummy ~= "" and b.dummy and b.dummy ~= 0 and b.dummy ~= "" then
				return false
			end
			local ra = (if a.owner ~= nil then a.owner else a)
			local rb = (if b.owner ~= nil then b.owner else b)
			if M.state == "training" and not M.trainCfg.pvp and M.isTrainee(nil, ra) and M.isTrainee(nil, rb) then
				return false
			end
			do
			local _t4 = M.state == "training"
			if _t4 then
				local _t1 = ra.tbot and ra.tbot.ally
				local _t3 = (if _t1 ~= nil then _t1 else ra)
				local _t2 = rb.tbot and rb.tbot.ally
				_t4 = _t3 == (if _t2 ~= nil then _t2 else rb)
			end
				if _t4 then
					return false
				end
			end
			return ra ~= rb and (not M.teamMode(nil) or ra.team ~= rb.team)
		end,
			spawnDecoy = function(self, f)
			local d = M_arena_fighter.Fighter.new(self, f.images, {name = f.name, color = f.color, hue = f.hue, sat = f.sat, skin = f.skin, teamHue = f.teamHue})
			d:reset(f.x, f.y)
			G.Object:assign(d, {
					isDecoy = true,
					owner = f,
					team = f.team,
					facing = f.facing,
					aim = f.aim,
					vx = f.vx,
					vy = f.vy,
					crouch = f.crouch,
					grenades = 0,
					gun = nil,
				})
			d.maxHp = math.max(1, math.floor((f.maxHp or 0/0) / 4 + 0.5))
			d.hp = (d.maxHp or 0/0) * (f.hp or 0/0) / (f.maxHp or 0/0)
			if not (f.melee.def.fists and f.melee.def.fists ~= 0 and f.melee.def.fists ~= "") then
				d:giveMelee(f.melee.def)
			end
			if f.gun and f.gun ~= 0 and f.gun ~= "" then
				local c = d:give(f.gun.def.key, 999)
				c.ammo = f.gun.ammo
			end
			d.slot = (if JS.truthy(JS.get(f, "weapon", "get_weapon")) or f.slot == 1 then f.slot else 1)
			if not d:gunIn(d.slot) and d.slot ~= 1 then
				d.slot = 1
			end
			d.melee.drawT = 0
			self.fighters:push(d)
			M.decoys:push({f = d, bot = M_arena_ai.Bot.new(self, d, 0.55), fireT = 0.4, aim = f.aim, wispT = 0})
			return d
		end,
			dropDecoy = function(self, d)
			if d.vanish and d.vanish ~= 0 and d.vanish ~= "" then
				return
			end
			d.vanish = 0.4
			d.fade = {t = 0, dur = 0.4, out = true, seed = math.random() * 100, rgb = M_arena_fighter.SHADOW}
			self.fx:mist(d.x, d.y, 22)
		end,
			fx = M_arena_fx.Fx.new(M.level),
			lights = M_arena_light.Lights.new(M.level),
			_nav = nil,
			onHurt = function(self, v, dmg, kind, from)
			local color = (if kind == "crit" then "#ff3a2a" else (if kind == "head" then "#ffd84a" else (if kind == "blast" then "#ff8a3c" else (if kind == "melee" then "#ff6a6a" else "#f2f2ea"))))
			local n = G.String(nil, math.max(1, math.floor((dmg or 0/0) + 0.5)))
			self.numbers:push({text = (if kind == "crit" then "CRIT " .. JS.str(n) .. "!" else n), x = JS.add(v.x, M.rand(nil, -5, 5)), y = (v.y or 0/0) - 34, t = 0, color = color, big = kind == "head" or kind == "crit" or (dmg or 0/0) >= 60})
			-- training: what you (or your shadow clone) do to the dummies, what they do to you
			if (v.dummy and v.dummy ~= 0 and v.dummy ~= "" or v.sparring and v.sparring ~= 0 and v.sparring ~= "") and (from == M.player or (from and from.owner) == M.player) then
				M.stats:record(dmg, kind, JS.hypot((v.x or 0/0) - (M.player.x or 0/0), (v.y or 0/0) - (M.player.y or 0/0)) / 16)
				do
					if v._hits == nil then
						v._hits = JS.arr({length = 0})
					end
					local _t1 = v._hits
					_t1:push({d = dmg, at = (G.performance:now() or 0/0) / 1000})
				end
			end
			if v == M.player and M.state == "training" then
				M.stats:hurt(dmg)
			end
		end,
			throwWeapon = function(self, f, thing, x, y, vx, vy)
			do
				local _t7 = self.thrown
				local _t2 = thing
				local _t3 = x
				local _t4 = y
				local _t5 = vx
				local _t6 = vy
				local _t1 = math.sign((vx or 0/0))
				_t7:push(JS.assign({}, _t2, {
					x = _t3,
					y = _t4,
					vx = _t5,
					vy = _t6,
					rot = 0,
					vrot = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1) * 18,
					owner = f,
					t = 0,
					hit = G.Set.new(),
				}))
			end
		end,
			time = 0,
			los = function(self, x0, y0, x1, y1)
			local d = JS.hypot((x1 or 0/0) - (x0 or 0/0), (y1 or 0/0) - (y0 or 0/0))
			local n = math.ceil(d / 2)
			for i = 1, n - 1e-9 do
				if M.level:solidAt((x0 or 0/0) + ((x1 or 0/0) - (x0 or 0/0)) * i / n, (y0 or 0/0) + ((y1 or 0/0) - (y0 or 0/0)) * i / n) then
					return false
				end
			end
			return true
		end,
			fireBullet = function(self, f, x, y, a, speed, dmg, range, pierce, far, src, ref)
			if far == nil then
				far = 1
			end
			if src == nil then
				src = nil
			end
			if ref == nil then
				ref = nil
			end
			local s = JS.get(f, "shoulder", "get_shoulder")
			if not self:los(s.x, s.y, x, y) then
				self.fx:sparks(x, y, 3, -math.cos((a or 0/0)), -math.sin((a or 0/0)))
				return
			end
			-- (id, sq: online, how a shot's known; rw: how far behind now its shooter saw everyone - see pastOf)
			local b
			do
				local _t1 = ((if self.shotIds ~= nil then self.shotIds else 0) or 0/0) + 1
				self.shotIds = _t1
				local _t3 = x
				local _t4 = y
				local _t5 = math.cos((a or 0/0)) * (speed or 0/0)
				local _t6 = math.sin((a or 0/0)) * (speed or 0/0)
				local _t7 = speed
				local _t8 = f
				local _t9 = dmg
				local _t10 = range
				local _t11 = pierce
				local _t12 = far
				local _t13 = G.Set.new()
				local _t14 = (if f.shotSeed ~= nil then f.shotSeed else 0)
				local _t15 = (if f.rewind ~= nil then f.rewind else 0)
				local _t2 = JS.get(f, "weapon", "get_weapon")
				local _t22 = not not JS.truthy(_t2 and _t2.def.violet)
				local _t21 = src
				if _t21 == nil then
					local _t20
					if f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "" then
						_t20 = "skill:decoy"
					else
						local _t16 = JS.get(f, "weapon", "get_weapon")
						local _t19
						if JS.truthy(_t16 and _t16.def.skillGun) then
							_t19 = "skill:aurum"
						else
							local _t17 = JS.get(f, "weapon", "get_weapon")
							local _t18 = _t17 and _t17.def.cls
							_t19 = "gun:" .. JS.str((if _t18 ~= nil then _t18 else "pistol"))
						end
						_t20 = _t19
					end
					_t21 = _t20
				end
				local _t28 = ref
				if _t28 == nil then
					local _t27
					if f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "" then
						_t27 = "decoy"
					else
						local _t23 = JS.get(f, "weapon", "get_weapon")
						local _t26
						if JS.truthy(_t23 and _t23.def.skillGun) then
							_t26 = "aurum"
						else
							local _t24 = JS.get(f, "weapon", "get_weapon")
							local _t25 = _t24 and _t24.def.key
							_t26 = (if _t25 ~= nil then _t25 else nil)
						end
						_t27 = _t26
					end
					_t28 = _t27
				end
				b = {
					id = _t1,
					x = _t3,
					y = _t4,
					vx = _t5,
					vy = _t6,
					speed = _t7,
					owner = _t8,
					dmg = _t9,
					left = _t10,
					travelled = 0,
					pierce = _t11,
					far = _t12,
					done = _t13,
					dead = false,
					sq = _t14,
					rw = _t15,
					violet = _t22,
					src = _t21,
					ref = _t28,
				}
			end
			self.bullets:push(b)
			if b.violet then
				-- the gold sniper's: rings thrown off the muzzle; and where it set off from, for the line it leaves
				b.x0 = x
				b.y0 = y
				self.bursts:push({kind = "vmuzzle", x = x, y = y, a = a, t = 0, seed = math.random() * 100})
			end
			if self.onShot then
				self.onShot(self, b)
			end
		end,
			muzzle = function(self, x, y, a, w, f)
			self.lights:flash(x, y, (if JS.truthy(JS.get(w, "suppressed", "get_suppressed")) then 30 else 64), "255, 205, 140", (if JS.truthy(JS.get(w, "suppressed", "get_suppressed")) then 0.03 else 0.06))
			if not JS.truthy(JS.get(w, "suppressed", "get_suppressed")) then
				self.fx:gunSmoke(x, y, math.cos((a or 0/0)), math.sin((a or 0/0)), (if w.def.pellets and w.def.pellets ~= 0 and w.def.pellets ~= "" then 5 else 2))
			end
			if f == M.player then
				M.renderer:kick(-math.cos((a or 0/0)) * (JS.get(w, "shake", "get_shake") or 0/0), -math.sin((a or 0/0)) * (JS.get(w, "shake", "get_shake") or 0/0))
			end
			if not JS.truthy(JS.get(w, "suppressed", "get_suppressed")) then
				for _, b in JS.nextItem, M.bots, -1 do
					b:hear(x, y, f)
				end
			end
		end,
			meleeHit = function(self, f, m)
			local d = m.def
			local o = f:aimOrigin()
			local nx = math.cos((f.aim or 0/0))
			local ny = math.sin((f.aim or 0/0))
			local targets = JS.arr({length = 0})
			do
				for _, v in JS.nextItem, self.fighters, -1 do
					if not (v.alive and v.alive ~= 0 and v.alive ~= "") or JS.truthy(m.hits:has(v)) or not self:foes(f, v) then
						continue
					end
					-- (online: where the player swinging saw them - see pastOf)
					local seen
					do
						local _t1 = (if f.rewind and f.rewind ~= 0 and f.rewind ~= "" and f.rewind == f.rewind then self.pastOf and self.pastOf(self, v, f.rewind) else f.rewind)
						seen = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else v)
					end
					local tx = seen.x
					local ty = (seen.y or 0/0) - (if v.roll and v.roll ~= 0 and v.roll ~= "" then 7 else 14)
					local dist = JS.hypot((tx or 0/0) - (o.x or 0/0), ty - (o.y or 0/0))
					if dist > ((JS.get(m, "reach", "get_reach") or 0/0) + 8 or 0/0) then
						continue
					end
					local da = math.abs((M.wrap(nil, math.atan2(ty - (o.y or 0/0), (tx or 0/0) - (o.x or 0/0)) - (f.aim or 0/0)) or 0/0))
					if da > (JS.get(m, "arc", "get_arc") or 0/0) / 2 and dist > 12 then
						continue
					end
					targets:push({v = v, dist = dist})
				end
			end
			if JS.truthy(JS.get(m, "single", "get_single")) then
				targets = targets:sort(function(_, a, b) return (a.dist or 0/0) - (b.dist or 0/0) end):slice(0, 1)
			end
			local MUL = 1.5
			do
				for _, _v in JS.nextItem, targets, -1 do
					local v = _v.v
					m.hits:add(v)
					-- the cloak's knife in someone's back (facing away when the stab started): a critical
					local back = (if d.cloak and d.cloak ~= 0 and d.cloak ~= "" and d.cloak == d.cloak then (f.cloak and f.cloak.backstab) == v else d.cloak)
					v.hitHow = (if back then "BACKSTAB" else (if d.fists and d.fists ~= 0 and d.fists ~= "" then "FISTS" else d.name))
					v.hitSrc = (if back then "skill:cloak" else "melee")
					v.hitRef = (if back then "cloak" else (if d.key ~= nil then d.key else nil))
					local knock = (d.knock or 0/0) * (if m.step == 2 then 1.4 else 1) * 1.6
					-- knocked out of their hands if they were shooting
					local shooting
					do
						local _t1 = JS.get(v, "weapon", "get_weapon")
						shooting = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then ((v.lastFireT or 0/0) < 0.7) or v.triggerHeld else _t1)
					end
					if not JS.truthy(v:hurt((JS.get(m, "damage", "get_damage") or 0/0) * MUL * (if back then 4.5 else 1), f, nx * knock, (-60) - knock * 0.25)) then
						continue
					end
					if d.cloak and d.cloak ~= 0 and d.cloak ~= "" and f.cloak and f.cloak ~= 0 and f.cloak ~= "" and not (v.alive and v.alive ~= 0 and v.alive ~= "") and not (v.isDecoy and v.isDecoy ~= 0 and v.isDecoy ~= "") then
						f.cloak.killed = true
					end
					if back then
						self.fx:sparks(v.x, (v.y or 0/0) - 16, 10, nx, -0.4, "#ff5a4a")
					end
					self.fx:blood(v.x, (v.y or 0/0) - 14, (if d.fists and d.fists ~= 0 and d.fists ~= "" then 4 else 8), nx, ny)
					if shooting and shooting ~= 0 and shooting ~= "" and v.alive and v.alive ~= 0 and v.alive ~= "" then
						self:disarm(v, nx)
					end
				end
			end
			if targets.length and targets.length ~= 0 and targets.length == targets.length and (f == M.player or targets:some(function(_, t) return t.v == M.player end)) then
				M.renderer:kick(nx * 2.5, ny * 2.5)
			end
			-- crates and drums in reach
			for _, p in JS.nextItem, self.props, -1 do
				if p.dead and p.dead ~= 0 and p.dead ~= "" or JS.truthy(m.hits:has(p)) then
					continue
				end
				if JS.hypot((p.x or 0/0) - ((o.x or 0/0) + nx * (JS.get(d, "reach", "get_reach") or 0/0) * 0.6 or 0/0), (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - ((o.y or 0/0) + ny * (JS.get(d, "reach", "get_reach") or 0/0) * 0.6 or 0/0)) > (JS.get(d, "reach", "get_reach") or 0/0) * 0.6 + 8 then
					continue
				end
				m.hits:add(p)
				self.fx:impact(p.x, (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2, -nx, -ny, 4)
				self:damageProp(p, JS.get(m, "damage", "get_damage"), f, nx * (d.knock or 0/0) * 0.9, -60)
			end
		end,
			disarm = function(self, v, dir)
			local w = v:dropGun()
			if not (w and w ~= 0 and w ~= "") then
				return
			end
			-- (a shadow clone's gun is part of the shadow: it's gone, or clones would be a way to make guns)
			if not (v.isDecoy and v.isDecoy ~= 0 and v.isDecoy ~= "") then
				self.pickups:push({
						kind = "gun",
						key = w.def.key,
						ammo = w.ammo,
						reserve = JS.get(w, "reserve", "get_reserve"),
						x = v.x,
						y = (v.y or 0/0) - 14,
						vx = (dir or 0/0) * 110 + (M.rand(nil, -20, 20) or 0/0),
						vy = -170,
						beam = 0,
						life = 25,
						bob = 0,
						ready = false,
						noGrab = 0.5,
					})
			end
			self.fx:sparks((v.x or 0/0) + (dir or 0/0) * 6, (v.y or 0/0) - 10, 8, dir, -0.5)
			if v == M.player then
				M.banner = {text = "DISARMED!", t = 0.9, color = "#ff8a6a"}
			end
		end,
			throwGrenade = function(self, f, x, y, vx, vy, kind)
			if kind == nil then
				kind = "frag"
			end
			self.grenades:push({
					x = x,
					y = y,
					vx = vx,
					vy = vy,
					t = (if kind == "impact" then 4 else 1.6),
					owner = f,
					rot = 0,
					vrot = math.sign(((if vx and vx ~= 0 and vx ~= "" and vx == vx then vx else 1) or 0/0)) * 12,
					kind = kind,
					age = 0,
				})
		end,
			onDeath = function(self, f, killer, how)
			if JS.truthy(killer and killer.isDecoy) then
				killer = killer.owner
			end
			do
				local _t1 = (if how ~= nil then how else f.hitHow)
				how = (if _t1 ~= nil then _t1 else (if JS.truthy(killer and JS.get(killer, "weapon", "get_weapon")) then JS.get(killer, "weapon", "get_weapon").def.name else "FISTS"))
			end
			if f.melee and f.melee ~= 0 and f.melee ~= "" and not (f.melee.def.fists and f.melee.def.fists ~= 0 and f.melee.def.fists ~= "") then
				self.pickups:push({
						kind = "melee",
						key = f.melee.def.key,
						x = f.x,
						y = (f.y or 0/0) - 12,
						vx = M.rand(nil, -60, 60),
						vy = -150,
						beam = 0,
						life = 20,
						bob = 0,
						ready = false,
					})
			end
			if killer and killer ~= 0 and killer ~= "" and killer ~= f then
				killer.kills = (killer.kills or 0/0) + 1
			end
			if M.state == "fight" or M.state == "intro" then
				M.modeDeath(nil, f, killer)
				f.deaths = ((if f.deaths ~= nil then f.deaths else 0) or 0/0) + 1
				f.lives = math.max(0, ((if f.lives ~= nil then f.lives else 1) or 0/0) - 1)
				if (f.lives or 0/0) > 0 and not M.overtime then
					f.respawnT = (if M.picking(nil) and not (f.bot and f.bot ~= 0 and f.bot ~= "") then 6 else 2)
				end
				if M.picking(nil) and f.bot and f.bot ~= 0 and f.bot ~= "" and M.settings.botskill == "random" then
					do
						local _t1 = M.pick(nil, M.BOT_SKILLS:filter(M.skillOK))
						f.nextSkill = (if _t1 ~= nil then _t1 else nil)
					end
				end
			end
			self.feed:push({killer = (if killer and killer ~= 0 and killer ~= "" and killer ~= f then killer else nil), victim = f, how = how, t = 5})
			if self.feed.length > 5 then
				self.feed:shift()
			end
			if how ~= "MELTED" then
				do
					local _t2 = self.fx
					local _t3 = f.x
					local _t4 = (f.y or 0/0) - 12
					local _t1 = math.sign((f.vx or 0/0))
					_t2:blood(_t3, _t4, 22, (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 0), -0.6)
				end
			else
				self.fx:smoke(f.x, (f.y or 0/0) - 4, 10)
				self.fx:sparks(f.x, (f.y or 0/0) - 2, 10, 0, -1, "#9aff6a")
			end
			if f == M.player then
				M.renderer:kick(M.rand(nil, -4, 4), -4)
			end
		end,
			damageProp = function(self, p, dmg, from, kx, ky)
			if kx == nil then
				kx = 0
			end
			if ky == nil then
				ky = 0
			end
			if p.dead and p.dead ~= 0 and p.dead ~= "" then
				return
			end
			p.hp = (p.hp or 0/0) - (dmg or 0/0)
			p.flash = 0.06
			if kx and kx ~= 0 and kx == kx or ky and ky ~= 0 and ky == ky then
				p:push(kx, ky)
			end
			if (p.hp or 0/0) > 0 then
				return
			end
			p.dead = true
			p.solid = false
			local cx = p.x
			local cy = (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2
			local n = math.min(26, math.floor(6 + (p.w or 0/0) * (JS.get(p, "h", "get_h") or 0/0) / 24 + 0.5))
			if p.explosive and p.explosive ~= 0 and p.explosive ~= "" then
				return self:explode(cx, cy, from, 58, 150, "barrel")
			end
			do
				local _t2 = self.fx
				local _t3 = cx
				local _t4 = cy
				local _t5 = n
				local _t1 = M_arena_props.DEBRIS[p.material]
				_t2:debris(_t3, _t4, _t5, (if _t1 ~= nil then _t1 else M_arena_props.DEBRIS.wood), 0.8)
			end
			self.fx:dust(cx, p.y, 8)
			if p.material == "glass" then
				self.fx:sparks(cx, cy, 10, 0, -0.5, "#c8f0ff")
			end
			if p.kind == "cooler" then
				self.fx:sparks(cx, cy, 16, 0, -1, "#6cc0e8")
			end
			if (p.kind == "wcrate" or p.kind == "crate") and math.random() < 0.6 and (M.settings.drops or 0/0) > 0 and M.state ~= "training" then
				self:spawnPickup(cx, p.y, true)
			end
		end,
			explode = function(self, x, y, owner, r, dmg, src)
			if r == nil then
				r = 54
			end
			if dmg == nil then
				dmg = 135
			end
			if src == nil then
				src = "grenade"
			end
			local fx = self.fx
			fx:debris(x, y, 10, JS.arr({[0] = "#2b3a37", "#46584f", "#a9b8ae", length = 3}), 1)
			fx:scorch(x, (y or 0/0) + 6, 30)
			fx:vfx("blast", x, (y or 0/0) - 4, {r = (r or 0/0) * 0.62, pal = "fire", smoke = true, dur = 1.6})
			fx:vfx("ring", x, y, {r = (r or 0/0) * 1.35, pal = "fire", w = 7, dur = 0.38})
			self.lights:flash(x, y, 190, "255, 170, 90", 0.4)
			self.blasts:push({x = x, y = y, r = r, t = 0})
			for _, o in JS.nextItem, self.fighters, -1 do
				if not (o.alive and o.alive ~= 0 and o.alive ~= "") then
					continue
				end
				local dx = (o.x or 0/0) - (x or 0/0)
				local dy = (o.y or 0/0) - 12 - (y or 0/0)
				local d = JS.hypot(dx, dy)
				if d > (r or 0/0) * 1.6 or not self:los(x, y, o.x, (o.y or 0/0) - 12) then
					continue
				end
				local k = 1 - d / ((r or 0/0) * 1.6)
				local n = (if d and d ~= 0 and d == d then d else 1)
				o.hitHow = "GRENADE"
				o.hitSrc = src
				o.blast = true
				o:hurt((dmg or 0/0) * math.min(1, k * 1.25), owner, dx / n * 430 * k, dy / n * 300 * k - 220 * k)
				o.blast = false
			end
			for _, p in JS.nextItem, self.props, -1 do
				if p.dead and p.dead ~= 0 and p.dead ~= "" then
					continue
				end
				local d = JS.hypot((p.x or 0/0) - (x or 0/0), (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - (y or 0/0))
				if d < (r or 0/0) * 1.6 then
					-- everything nearby is thrown about; drums go up a moment later
					local k = 1 - d / ((r or 0/0) * 1.6)
					local n = (if d and d ~= 0 and d == d then d else 1)
					p:push(((p.x or 0/0) - (x or 0/0)) / n * 320 * k, (-260) * k)
					if p.explosive and p.explosive ~= 0 and p.explosive ~= "" then
						if (p.fuse or 0/0) < 0 then
							p.fuse = 0.12 + math.random() * 0.1
						end
						p.owner = owner
					elseif d < (r or 0/0) * 1.3 then
						self:damageProp(p, 90 * (1 - d / ((r or 0/0) * 1.3)) + 20, owner)
					end
				end
			end
			for _, l in JS.of(self.lights.lamps) do
				if JS.truthy(JS.get(l, "on", "get_on")) and JS.hypot((l.x or 0/0) - (x or 0/0), (l.y or 0/0) - (y or 0/0)) < (r or 0/0) * 0.7 then
					l.on = false
					fx:sparks(l.x, l.y, 8, 0, 1, "#fff6d0")
				end
			end
			local cam = M.renderer.camera
			local near = math.max(0, 1 - JS.hypot((cam.x or 0/0) - (x or 0/0), (cam.y or 0/0) - (y or 0/0)) / 400)
			M.renderer:kick((M.rand(nil, -1, 1) or 0/0) * 8 * near, (-6) * near)
		end,
			spawnPickup = function(self, x, y, dropped)
			if dropped == nil then
				dropped = false
			end
			if x == nil then
				local spots = self.nav.standable:filter(function(_, n)
						return not self.fighters:some(function(_, f)
							return ((if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then math.abs((f.x or 0/0) - ((n.cx or 0/0) + 0.5 or 0/0) * 16) < 40 else f.alive)) and (math.abs((f.y or 0/0) - ((n.cy or 0/0) + 1 or 0/0) * 16) < 30)
						end) and not self.pickups:some(function(_, p)
								return math.abs((p.x or 0/0) - ((n.cx or 0/0) + 0.5 or 0/0) * 16) < 48 and math.abs((p.y or 0/0) - ((n.cy or 0/0) + 1 or 0/0) * 16) < 20
							end)
					end)
				local far = function(_, n)
						return G.Math:min(math.huge, JS.unpack(self.pickups:map(function(_, p) return JS.hypot((p.x or 0/0) - ((n.cx or 0/0) + 0.5 or 0/0) * 16, (p.y or 0/0) - ((n.cy or 0/0) + 1 or 0/0) * 16) end)))
					end
				local n = nil
				do
					local i = 0
					while i < 6 and JS.len(spots) and JS.len(spots) ~= 0 and JS.len(spots) ~= "" do
						do
							local o = M.pick(nil, spots)
							if not (n and n ~= 0 and n ~= "") or (far(nil, o) or 0/0) > (far(nil, n) or 0/0) then
								n = o
							end
						end
						i = i + 1
					end
				end
				if not (n and n ~= 0 and n ~= "") then
					return
				end
				x = ((n.cx or 0/0) + 0.5 or 0/0) * 16
				y = ((n.cy or 0/0) + 1 or 0/0) * 16
			end
			local roll = math.random()
			local pool = M.settings.pool
			local guns = (if JS.truthy(M.mode(nil).randomGuns) or JS.truthy(M.mode(nil).economy) then JS.arr({length = 0}) else M.GUN_POOL:filter(M.gunOK))
			local weapon = function(_)
					return (if not (guns.length and guns.length ~= 0 and guns.length == guns.length) then (if pool == "guns" then "nades" else "melee") else (if pool == "guns" then "gun" else (if pool == "melee" then "melee" else (if math.random() < 0.8 then "gun" else "melee"))))
				end
			local kind = (if roll < 0.78 then weapon(nil) else (if roll < 0.9 then "health" else "nades"))
			if kind == "health" and M.overtime then
				kind = weapon(nil)
			end
			local p = {
					kind = kind,
					x = x,
					y = (y or 0/0) - (if dropped then 4 else 18),
					vy = (if dropped then -120 else 0),
					vx = (if dropped then M.rand(nil, -40, 40) else 0),
					beam = (if dropped then 0 else 0.8),
					life = 40,
					bob = math.random() * 6,
				}
			if kind == "gun" then
				p.key = M.pick(nil, guns)
			end
			if kind == "melee" then
				p.key = M.pick(nil, M.MELEE_POOL)
			end
			if kind == "nades" then
				p.nade = (if math.random() < 0.6 then "frag" else "impact")
			end
			if not dropped then
				self.fx:sparks(x, (y or 0/0) - 20, 10, 0, 0.5, "#8ff0ff")
			end
			self.pickups:push(p)
		end,
		}, {"level", "weapons", "fighters", "props", "bullets", "grenades", "pickups", "feed", "blasts", "thrown", "numbers", "racks", "arrows", "voids", "fists", "galaxies", "swordSets", "punches", "bursts", "bats", "bloods", "rifts", "fangs", "missiles", "tags", "obj", "noCooldown", "cdRate", "kick", "loose", "flameFist", "summonSwords", "barrierBurst", "summonBats", "deflectEnd", "deflectCut", "hackBurst", "drain", "objective", "throwFangs", "recallFangs", "aurumOn", "aurumOff", "reapCut", "fangDash", "blazeGo", "lockMissile", "eaFire", "eaBeam", "xcFire", "jcOpen", "jcCut", "xcBeam", "cloakStab", "openRift", "stealHit", "chidoriStrike", "chidoriHold", "chidoriRelease", "roarBurst", "truckFlare", "truckBurst", "truckCall", "truckBoard", "truckRam", "truckCrash", "iceShatter", "guanCall", "guanRise", "guanSlap", "guanEnd", "adaptStart", "adaptDone", "adaptNothing", "onAdapted", "cardPin", "shareCard", "onShieldHit", "galaxy", "hollowPurple", "loadout", "nadeArt", "pickNext", "foes", "spawnDecoy", "dropDecoy", "fx", "lights", "_nav", "onHurt", "throwWeapon", "time", "los", "fireBullet", "muzzle", "meleeHit", "disarm", "throwGrenade", "onDeath", "damageProp", "explode", "spawnPickup"}), {gunDamage = function(self) return M.settings.dmg end, regen = function(self) return not M.overtime end, viewer = function(self) return M.player end, nav = function(self)
			if self._nav == nil then
				self._nav = M_arena_ai.Nav.new(self.level)
			end
			local _t1 = self._nav
			return _t1
		end}, {})
	M.player = nil
	M.wrap = function(_, a) return math.atan2(math.sin((a or 0/0)), math.cos((a or 0/0))) end
	-- ---------- fighters ----------
	M.ROSTER = JS.arr({[0] = JS.ordered({name = "YOU", color = "#e8e2d0", hue = 0, sat = 1, skill = "grapple"}, {"name", "color", "hue", "sat", "skill"}), JS.ordered({name = "VEX", color = "#ff6a5a", hue = 150, sat = 1.3, bot = true, skin = "raven"}, {"name", "color", "hue", "sat", "bot", "skin"}), JS.ordered({name = "KORA", color = "#6ad8ff", hue = 210, sat = 1.2, bot = true, skin = "mint"}, {"name", "color", "hue", "sat", "bot", "skin"}), JS.ordered({name = "DUKE", color = "#c8ff5a", hue = 290, sat = 1.1, bot = true, skin = "blaze"}, {"name", "color", "hue", "sat", "bot", "skin"}), JS.ordered({name = "ROOK", color = "#ffb84a", hue = 40, sat = 1.2, bot = true, skin = "rook"}, {"name", "color", "hue", "sat", "bot", "skin"}), JS.ordered({name = "NYX", color = "#e07aff", hue = 250, sat = 1.3, bot = true, skin = "punk"}, {"name", "color", "hue", "sat", "bot", "skin"}), JS.ordered({name = "ZED", color = "#7affc8", hue = 100, sat = 1.2, bot = true, skin = "drift"}, {"name", "color", "hue", "sat", "bot", "skin"}), (JS.ordered({name = "IVO", color = "#ff9ad8", hue = 320, sat = 1.2, bot = true, skin = "haze"}, {"name", "color", "hue", "sat", "bot", "skin"})), length = 8})
	M.bots = JS.arr({length = 0})
	-- the two sides, and what they wear (their shirts recoloured blue or red, so a side's plain to see)
	-- (a look from skins.js keeps its hair, its jacket in the side's colour: teamHue)
	M.TEAMS = JS.arr({[0] = JS.ordered({name = "BLUE", color = "#6ad8ff", look = JS.ordered({hue = 210, sat = 1.2, teamHue = 215}, {"hue", "sat", "teamHue"})}, {"name", "color", "look"}), (JS.ordered({name = "RED", color = "#ff6a5a", look = JS.ordered({hue = 8, sat = 1.7, teamHue = 356}, {"hue", "sat", "teamHue"})}, {"name", "color", "look"})), length = 2})
	-- a bot's skill, by the setting: the one picked, or one at random
	M.BOT_SKILLS = G.Object:keys(M_arena_ai.BOT_SKILLS)
	M.botSkill = function(_)
			local _t2
			if M.settings.botskill == "random" then
				local _t1 = M.pick(nil, M.BOT_SKILLS:filter(M.skillOK))
				_t2 = (if _t1 ~= nil then _t1 else nil)
			else
				_t2 = (if M.skillOK(nil, M.settings.botskill) then M.settings.botskill or nil else nil)
			end
			return _t2
		end
	M.teamMode = function(_)
			local _t1 = M.MODES[M.settings.mode]
			return not not JS.truthy(_t1 and _t1.teams) and M.state ~= "training"
		end
	-- the room's mode, and what it makes of the other settings
	M.mode = function(_)
			local _t2
			if M.state == "training" then
				_t2 = M.MODES.ffa
			else
				local _t1 = M.MODES[M.settings.mode]
				_t2 = (if _t1 ~= nil then _t1 else M.MODES.ffa)
			end
			return _t2
		end
	M.livesRule = function(_) return (if JS.truthy(M.mode(nil).respawn) then 99 else (if JS.truthy(M.mode(nil).oneLife) then 1 else M.settings.lives)) end
	M.livesShown = function(_) return M.state ~= "training" and (M.livesRule(nil) or 0/0) > 1 and (M.livesRule(nil) or 0/0) < 99 end
	M.roundsRule = function(_)
			local _t1 = M.mode(nil).rounds
			return (if _t1 ~= nil then _t1 else M.settings.wins)
		end
	M.goalRule = function(_)
			local _t2
			if M.mode(nil).score == "caps" then
				local _t1 = M.CAPS[M.settings.goal]
				_t2 = (if _t1 ~= nil then _t1 else 3)
			else
				_t2 = M.settings.goal
			end
			return _t2
		end
	M.tagColor = function(_, f)
			local _t2
			if M.teamMode(nil) then
				local _t1 = M.TEAMS[f.team]
				_t2 = (_t1 and _t1.color) or f.color
			else
				_t2 = f.color
			end
			return _t2
		end
	-- ---------- rounds ----------
	M.state = "lobby"
	M.paused = false
	M.uiHidden = false
	M.round = 0
	M.roundT = 0
	M.stateT = 0
	M.slow = 1
	M.banner = nil
	M.overtime = false
	M.winner = nil
	M.champion = nil
	M.pickupT = 0
	-- ---------- lives ----------
	-- With lives to spare, a fighter who goes down is beamed back in a couple of
	-- seconds later, at the spawn point furthest from anyone who'd want them dead,
	-- with the round's starting kit and a shield for a moment (gone the moment
	-- they attack). Out of lives, they're out of the round.
	M.RESPAWN_TIME = 2
	M.SPAWN_SHIELD = 2
	M.PICK_TIME = 6
	M.picking = function(_)
			return not not (M.settings.skills and M.settings.skills ~= 0 and M.settings.skills == M.settings.skills) and M.settings.skillmode == "pick" and M.state ~= "training"
		end
	-- ---------- what the modes play for ----------
	-- Points (TEAM DEATHMATCH, RANDOM GUNS, DOG TAGS, CAPTURE THE FLAG), the money and the shop (BUY & FIGHT), the flags
	-- and the tags. All of it in game.obj (and game.tags), plain data: online, the host's sent to everyone as it changes
	-- (see online.js).
	M.START_MONEY = 800
	M.MONEY_MAX = 16000
	M.KILL_MONEY = 300
	M.WIN_MONEY = 3000
	M.LOSE_MONEY = 1900
	M.BUY_TIME = 9
	M.GUN_SHUFFLE = 30
	M.TAG_LIFE = 25
	M.FLAG_BACK = 18
	M.roundWhy = ""
end
return hoist, run
end
