-- lobby:<width>:<height>:<K>:<touch>:<which,which..>   the lobby and the screens over it, as they'd be on Roblox
local w, h, K, touch, which, notch, dpr = ...   -- (notch: at the left, in the game's pixels; both: at the right too)
math.randomseed(3)
local H = require("./harness").start({ layers = tonumber(K or "2"), width = tonumber(w or "640"), height = tonumber(h or "360"), touch = touch == "1", dpr = tonumber(dpr or "1"),
	safe = notch and { tonumber(string.match(notch, "%d+")), if string.find(notch, "both") then tonumber(string.match(notch, "%d+")) else 0 }, inset = touch == "1" and 80 + (tonumber(string.match(notch or "", "%d+")) or 0) or nil })
local M, G, app = H.M, H.G, H.app
H.all = false
local tag = (touch == "1") and "ph_" or "pc_"
local function shot(n) H.dump(tag .. n, H.view.paint()) end
local function want(n) return not which or which == "" or string.find("," .. which .. ",", "," .. n .. ",", 1, true) ~= nil end
local I = M.input
local function press(k) I.pressed:add(k); H.frames(2); I.keys:delete(k) end
H.frames(30)
print("state " .. M.state .. "  ui " .. tostring(H.route.stats.ui))
if want("lobby") then shot("lobby") end
if want("walk") then
	for i = 1, 220 do M.testControl = { move = 1, sprint = i > 40, aim = 0 }; H.frames(1) end
	M.testControl = nil; H.frames(5); shot("walk")
end
if want("shop") then M:openStation("shop"); H.frames(3); shot("shop"); M.state = "lobby"; H.frames(2) end
if want("clan") then
	for _, n in { "none", "ask", "in" } do H.clan(n); M:openStation("clan"); H.frames(3); print("clan " .. n .. ": " .. M.state); shot("clan_" .. n); if n == "ask" then local h; for _, q in H.JS.of(M.kit.hits) do if q.id == "clan:tab:asks" then h = q end end; local e = { pointerType = "mouse", pointerId = 1, clientX = (h.x0 + h.x1) / 2 / M.renderer.dpr, clientY = (h.y0 + h.y1) / 2 / M.renderer.dpr, button = 0, buttons = 1 }; for _, k in { "pointermove", "pointerdown" } do H.app.screen.fire(k, e); G.fire(k, e) end; H.frames(2); H.app.screen.fire("pointerup", e); G.fire("pointerup", e); H.frames(2); shot("clan_asks") end; M.state = "lobby"; H.frames(1) end
	M.player.x = 1180; H.frames(90); shot("clan_stall")
end
if want("closet") then M:openStation("closet"); H.frames(3); shot("closet"); M.locker = nil end
if want("rooms") then M:openStation("rooms"); H.frames(3); print("state " .. M.state); shot("rooms"); M.state = "lobby" end
if want("list") or want("room") then
	local N, JS = H.R["arena/online.js"].N, H.JS
	local list = JS.arr({ length = 0 })
	for i, r in { { "NOVA'S ROOM", "ffa", "lab", 3, 8 }, { "PRO ONLY", "teams", "office", 8, 8, true }, { "CHILL", "ffa", "rooftops", 1, 6 } } do
		list[i - 1] = { host = i + 10, name = r[1], mode = r[2], map = r[3], n = r[4], max = r[5], lock = r[6] or false, playing = i == 2, w = 0 }; list.length = i
	end
	N.lobby = { alive = true, update = function() end, leave = function() end, advertise = function() end, list = list, online = 7, listAt = H.G.performance:now() }
	N.busy, N.msgT = "", 0
	if want("list") then M.state = "net-lobby"; H.frames(2); shot("list") end
	N.mode, N.roomName = "host", "NOVA'S ROOM"
	N.room = { leave = function() end, hostId = "me", send = function() end, update = function() end }
	N.members = JS.arr({ [0] = { id = "me", name = "NOVA", skill = "grapple", ready = true, skin = "crimson" }, { id = "b", name = "MINT_99", skill = "galaxy", ready = false, skin = "mint" }, { id = "c", name = "KAITO", skill = "murasaki", ready = true, skin = "blaze" }, length = 3 })
	local function slots() N.slots = JS.arr({ [0] = { k = "p", id = "me" }, { k = "p", id = "b" }, { k = "bot" }, { k = "open" }, { k = "p", id = "c" }, { k = "open" }, { k = "closed" }, { k = "closed" }, length = 8 }) end
	if want("room") then
		slots(); M.state = "net-room"; H.frames(1); shot("room")
		H.arena.settings.mode = "teams"; H.frames(1); shot("roomt")
	end
	N.mode, N.room, N.lobby = nil, nil, nil; M.state = "lobby"
end
if want("rules") then   -- (a phone's other pages, and what opens over them)
	local N, JS = H.R["arena/online.js"].N, H.JS
	local O = H.R["arena/online.js"]
	N.lobby = { alive = true, update = function() end, leave = function() end, advertise = function() end, list = JS.arr({ length = 0 }), online = 7, listAt = H.G.performance:now() }
	N.busy, N.msgT = "", 0
	M.state = "net-lobby"; N.creating = { name = "NOVA'S ROOM", pass = "" }; H.frames(2); shot("create"); N.creating = nil
	N.mode, N.roomName = "host", "NOVA'S ROOM"
	N.room = { leave = function() end, hostId = "me", send = function() end, update = function() end }
	N.members = JS.arr({ [0] = { id = "me", name = "NOVA", skill = "grapple", ready = true, skin = "crimson" }, length = 1 })
	N.slots = JS.arr({ [0] = { k = "p", id = "me" }, { k = "open" }, { k = "bot" }, { k = "open" }, { k = "open" }, { k = "open" }, { k = "closed" }, { k = "closed" }, length = 8 })
	M.state = "net-room"; O.roomPage = 1; H.frames(2); shot("rules"); O.roomPage = 2; H.frames(2); shot("more"); O.roomPage = 0
	N.mode, N.room, N.lobby = nil, nil, nil; M.state = "title"; M.menuPage = 1; H.frames(2); shot("title2")
	M:openBans("banGuns"); H.frames(2); shot("ban"); M.picker = nil
	H.arena:startMatch(); H.frames(200)
	N.mode, N.room, N.menu, N.playing, N.stats = "host", { hostId = "me", peers = { size = 0, clear = function() end }, send = function() end, update = function() end, leave = function() end }, true, true, {}
	H.frames(1); shot("netmenu"); N.menu, N.mode, N.room = false, nil, nil; M.state = "lobby"
end
if want("title") then M:openStation("bots"); H.frames(3); shot("title") end
if want("pick") then M.state = "title"; M:pickSkillSetting("myskill"); H.frames(2); shot("pick"); M.picker = nil end
if want("map") then M.state = "title"; M:pickMap(function() end); H.frames(16); shot("map"); M.picker = nil end
if want("sound") then M.state = "lobby"; M.soundPanel = true; H.frames(2); shot("sound"); M.soundPanel = false end
if want("fight") then
	H.arena.settings.mode = "teams"
	H.arena:startMatch(); H.frames(240); shot("fight")
	M.paused = true; H.frames(2); shot("pause"); M.paused = false
	I.keys:add("Tab"); H.frames(2); shot("scores"); I.keys:delete("Tab")
	M.champion = M.player; M.state = "match"; M.stateT = 3; H.frames(3); shot("match")
	print("earned " .. tostring(H.earned))
	M.state = "lobby"; H.frames(5); print("back: " .. M.level.themeKey)
end
if want("four") then   -- (four on a side, one of them down, one waiting for the skill)
	H.arena.settings.mode, H.arena.settings.bots = "teams", 7
	H.arena:startMatch(); H.frames(200)
	local mates = {}
	for _, f in H.JS.of(M.game.fighters) do if f.team == M.player.team and f ~= M.player then mates[#mates + 1] = f end end
	mates[1].hp = 90; mates[2].skillCD = 6; mates[2].charges = 0; mates[3].wins = 2; M.player.wins = 1
	H.frames(3); shot("four")
	mates[3]:die(nil, "RESET", 0, 0); H.frames(5); shot("four2")
	M.state = "lobby"; H.frames(3)
end
if want("training") then
	H.arena:startTraining(); H.frames(40); shot("training")
	M:openLocker({ use = "all" }); H.frames(3); shot("armory"); M.locker = nil
end
H.summary()
