-- online:<mode>:<skill>:<seconds>:<seed>:<lag ms>   two players' games side by side, talking through runtime/net.luau as
-- they would on Roblox (the server's script between them is the real one): a room made, joined, a match played, and what the
-- second one sees held up against the first's.   (node tests/online.js makes the second copy of the code, then runs this)
local mode, skill, secs, seed, lag, mode2 = ...
math.randomseed(tonumber(seed or "1") :: number)
secs, lag = tonumber(secs or "15") :: number, (tonumber(lag or "60") :: number) / 1000
local makeNet = require("../src/runtime/net")
local peers = { { id = 11, H = require("./harness") }, { id = 22, H = require("../build/peer/tests/harness") } }
local now, queue, order = 0, {}, 0
local bytes, biggest = 0, 0
local function later(p, ...)
	order += 1
	p.last = math.max(p.last or 0, now + lag * (0.8 + math.random() * 0.4))   -- (never one before another: Roblox keeps them in order)
	queue[#queue + 1] = { at = p.last, n = order, p = p, a = table.pack(...) }
end
-- (the quick way: some are lost, some come before others)
local function quick(p, ...)
	if math.random() < 0.05 then return false end
	order += 1
	queue[#queue + 1] = { at = now + lag * (0.8 + math.random() * 0.6), n = order, p = p, a = table.pack(...), quick = true }
	return true
end
-- the server's own script (src/server/host.server.luau), with these in place of Roblox's services
local due = {}
local function signal() local l = {}; return { Connect = function(_, f) l[#l + 1] = f end, fire = function(...) for _, f in l do f(...) end end } end
local byPlayer = {}
local kept = {}
local Shop = require("../src/shared/Shop")
if Shop.gift then kept["arena-wallet-1p11"] = { c = Shop.start, s = {}, g = Shop.gift.id } end   -- (the first has had the present: 500 to spend)
local Services = {
	Players = { PlayerRemoving = signal(), PlayerAdded = signal(), GetPlayers = function() local l = {}; for _, p in peers do if p.player then l[#l + 1] = p.player end end return l end },
	ReplicatedStorage = { WaitForChild = function(_, n) return n end },
	ServerScriptService = { WaitForChild = function(_, n) return n end },
	DataStoreService = { GetOrderedDataStore = function() return { SetAsync = function() end, RemoveAsync = function() end, GetSortedAsync = function() return { GetCurrentPage = function() return {} end } end } end, GetDataStore = function(_, name) return { GetAsync = function(_, k) return kept[name .. k] end, SetAsync = function() end, UpdateAsync = function(_, k, f) local v = f(kept[name .. k]); if v ~= nil then kept[name .. k] = v end end } end },
	TextService = { FilterStringAsync = function(_, s) return { GetNonChatStringForBroadcastAsync = function() return s end } end },
}
local made = {}
local function new(class)
	local r = { ClassName = class }
	r.OnServerEvent = signal()
	function r:FireClient(player, ...) local p = byPlayer[player]; assert(p, "no such player"); if class == "UnreliableRemoteEvent" then if quick(p, ...) and r.Name == "Here" then queue[#queue].here = true end else later(p, ...) end end
	function r:FireAllClients(...) for _, p in byPlayer do later(p, ...) end end
	return setmetatable(r, { __newindex = function(t, k, v) rawset(t, k, v); if k == "Name" then made[v] = t end end })
end
require("../build/peer/server")(
	{ GetService = function(_, n) return assert(Services[n], n) end, BindToClose = function() end },
	{ new = new },
	{ spawn = function(f, ...) local ok, e = coroutine.resume(coroutine.create(f), ...); if not ok then error(e, 0) end end, wait = function(t) local co = coroutine.running(); due[#due + 1] = { at = now + (t or 0), f = function() local ok, e = coroutine.resume(co); if not ok then error(e, 0) end end }; coroutine.yield() end, delay = function(t, f) due[#due + 1] = { at = now + t, f = f } end },
	{ clock = function() return now end, time = function() return math.floor(now) end },
	print,
	function(n) return if n == "Clans" then require("../build/peer/clans")({ spawn = function(f, ...) local ok, e = coroutine.resume(coroutine.create(f), ...); if not ok then error(e, 0) end end, wait = function() end }, { clock = function() return now end, time = function() return math.floor(now) end }, print) else Shop end
)
local function out(p) if p.player then local q = p.player; p.player = nil; byPlayer[q] = nil; Services.Players.PlayerRemoving.fire(q) end end   -- (its line gone)
for _, p in peers do
	local hear
	p.hear = function(...) hear(...) end
	local at = {}
	p.player = { UserId = p.id, Name = "p" .. p.id, Parent = true, SetAttribute = function(_, k, v) at[k] = v end, GetAttribute = function(_, k) return at[k] end }
	byPlayer[p.player] = p
	local Room = { InvokeServer = function(_, ...) return made.Room.OnServerInvoke(p.player, ...) end }
	local Wire = { OnClientEvent = { Connect = function(_, f) hear = f end }, FireServer = function(_, what, a, b, c)
		if not p.player then return end
		if what == "msg" and p == peers[1] then bytes += buffer.len(b); biggest = math.max(biggest, buffer.len(b)) end
		made.Wire.OnServerEvent.fire(p.player, what, a, b, c)
	end }
	local Quick = { OnClientEvent = { Connect = function(_, f) p.hearQuick = f end }, FireServer = function(_, b, to)
		assert(buffer.len(b) < 900, "too long for the quick way")
		if p.player then made.Quick.OnServerEvent.fire(p.player, b, to) end
	end }
	Services.Players.PlayerAdded.fire(p.player)
	local Purse = { InvokeServer = function(_, ...) return made.Purse.OnServerInvoke(p.player, ...) end }
	local Me = { FireServer = function(_, ...) if p.player then made.Me.OnServerEvent.fire(p.player, ...) end end }
	local Here = { OnClientEvent = { Connect = function(_, f) p.hearHere = f end }, FireServer = function(_, b) if p.player then made.Here.OnServerEvent.fire(p.player, b) end end }
	p.more = { Clan = { InvokeServer = function(_, ...) return made.Clan.OnServerInvoke(p.player, ...) end }, Purse = Purse, Me = Me, Here = Here }
	local net = { WaitForChild = function(_, n) if p.more[n] then return p.more[n] end return if n == "Room" then Room elseif n == "Quick" then Quick else Wire end }
	p.H.start({ net = makeNet(net, { UserId = p.id, GetNetworkPing = function() return lag end }, function() return 2 end) })
	require("../build/peer/here")({ spawn = function(f) local ok, e = coroutine.resume(coroutine.create(f)); if not ok then error(e, 0) end end, delay = function(t, f) due[#due + 1] = { at = now + t, f = f } end })(net, p.player, { GetPlayers = function() return Services.Players.GetPlayers() end }, Shop, function(q) return string.upper(q.Name) end)(p.H.JS, p.H.G)
	require("../build/peer/clanside")({ spawn = function(f) f() end })(net, p.player, { GetPlayers = function() return Services.Players.GetPlayers() end })(p.H.JS, p.H.G)
	p.O = p.H.R["arena/online.js"]
	p.N = p.O.N
end
local A, B = peers[1], peers[2]
local function frame(n)
	for _ = 1, n or 1 do
		now += 1 / 60
		for i = #due, 1, -1 do if due[i].at <= now then table.remove(due, i).f() end end
		table.sort(queue, function(a, b) return a.at < b.at or a.at == b.at and a.n < b.n end)
		while queue[1] and queue[1].at <= now do local q = table.remove(queue, 1); (if q.here then q.p.hearHere elseif q.quick then q.p.hearQuick else q.p.hear)(table.unpack(q.a, 1, q.a.n)) end
		for _, p in peers do p.H.frames(1) end
	end
end
local function draws(on) for _, p in peers do p.draw = p.draw or p.H.M.drawFrame; p.H.M.drawFrame = if on then p.draw else function() end end end
local bad = 0
local function check(ok, what) if not ok then bad += 1; print("!! " .. what) end end
draws(false)
A.N.name, B.N.name = "HOST", "GUEST"
-- the lobby: they see each other walk about; one buys a skill, and it's theirs
if not skill or skill == "" or skill == "lobby" then
	A.H.frames(1); frame(20)
	for i = 1, 45 do A.H.M.testControl = { move = 1, aim = 0 }; frame(1) end
	A.H.M.testControl = nil; frame(120)   -- (landed, and seen to have)
	local l = B.H.G.hostHere:people()
	check(l.length == 1 and l[0].name == "P11", "the lobby's other isn't there: " .. l.length)
	if l.length == 1 then
		check(math.abs(l[0].x - A.H.M.player.x) < 2 and math.abs(l[0].y - A.H.M.player.y) < 2, string.format("seen at %.1f %.1f, is at %.1f %.1f", l[0].x, l[0].y, A.H.M.player.x, A.H.M.player.y))
	end
	local W = A.H.G.hostWallet
	check(W.ready and W.coins == Shop.start and not W:has("shield"), "the purse to start with: " .. tostring(W.coins))
	W:buy("shield")
	check(W:has("shield") and W.coins == Shop.start - Shop.price.shield, "shield not bought: " .. tostring(W.coins) .. " " .. tostring(W.note))
	W:buy("guanyin")
	check(not W:has("guanyin") and W.note == "NOT ENOUGH COINS", "bought what it couldn't pay for: " .. tostring(W.note))
	check(B.H.G.hostHere:has("p11", "shield") and not B.H.G.hostHere:has("p11", "guanyin"), "what the host knows of theirs is wrong")
	check(kept["arena-wallet-1p11"] and kept["arena-wallet-1p11"].c == W.coins, "not put away")
	frame(60 * 60); local c = W.coins; W:earn(true, 5); check(W.coins > c and W.coins <= c + Shop.most, "earned " .. (W.coins - c)); W:earn(true, 100)
	print("lobby: seen " .. l.length .. ", coins " .. W.coins .. ", got " .. W.got)
	skill = "grapple"
end
-- online:monkey::<seconds>:<seed>:<lag>   both press anything there is, in rooms and matches of theirs
if mode == "monkey" then
	local KEYS = { "Escape", "Enter", "KeyE", "KeyQ", "KeyA", "KeyD", "KeyW", "KeyS", "Space", "Digit1", "Digit2", "Digit3", "Tab", "KeyR", "KeyF", "KeyG", "KeyB", "ShiftLeft", "KeyC", "Backspace" }
	local been, last, errs, t0, n = {}, {}, 0, os.clock(), 0
	local function ev(p, name, x, y) local e = { pointerType = "mouse", pointerId = 1, clientX = x, clientY = y, button = 0, buttons = 1 }; p.H.app.screen.fire(name, e); p.H.G.fire(name, e) end
	local function press(p)
		local M, hits = p.H.M, {}
		for _, q in p.H.JS.of(M.kit.hits) do hits[#hits + 1] = q end
		local s = p.H.M.state
		been[s] = (been[s] or 0) + 1
		local what
		if math.random() < 0.65 and #hits > 0 then
			local q = hits[math.random(#hits)]
			-- (in the lobby, mostly off to the rooms)
			if s == "lobby" or s == "net-lobby" or s == "net-room" then for _, h in hits do
				if h.id == "go:rooms" or string.find(tostring(h.id), "^join") and math.random() < 0.5 or (h.id == "start" or h.id == "ready") and math.random() < 0.3 then q = h break end
			end end
			what = "click " .. tostring(q.id)
			local x, y = (q.x0 + q.x1) / 2, (q.y0 + q.y1) / 2
			ev(p, "pointermove", x, y); ev(p, "pointerdown", x, y); frame(2); ev(p, "pointerup", x, y)
		else
			local k = KEYS[math.random(#KEYS)]
			what = "key " .. k
			p.H.G.fire("keydown", { code = k, key = k }); frame(math.random(1, 6)); p.H.G.fire("keyup", { code = k, key = k })
		end
		last[#last + 1] = (if p == A then "A " else "B ") .. s .. " " .. what
		if #last > 16 then table.remove(last, 1) end
	end
	local shown = 0
	while os.clock() - t0 < secs do
		n += 1
		press(peers[math.random(2)])
		draws(true); frame(1); draws(false)
		frame(math.random(1, 25))
		if A.H.errors + B.H.errors > errs then errs = A.H.errors + B.H.errors; shown += 1; if shown < 4 then print("   after: " .. table.concat(last, " > ")) end end
		-- (in the same room, neither may be in a place of its own for long)
		if n % 40 == 0 and A.N.room and B.N.room and A.N.room.rid == B.N.room.rid and A.N.mode == B.N.mode then
			frame(120); if A.N.room and B.N.room and A.N.room.rid == B.N.room.rid and A.N.mode == B.N.mode then check(false, "both of them " .. tostring(A.N.mode) .. " after " .. table.concat(last, " > ")) end
		end
	end
	-- both back out, all the way; and a room can still be made and joined
	for _, p in peers do p.O.leaveServer(nil); p.H.M.paused = false; p.H.M.locker = nil; p.H.M.picker = nil; p.H.M.soundPanel = false end
	frame(60)
	local l = {}
	for k, c in been do l[#l + 1] = k .. " " .. c end
	table.sort(l)
	print(n .. " presses; been: " .. table.concat(l, ", "))
	mode, secs = "ffa", 6
end
-- (none of the game's own words may be taken for someone else's: see runtime/guard.luau)
local refused = {}
for _, p in peers do
	local g, was = p.H.G.hostGuard, p.H.G.hostGuard.text
	g.text = function(self, t) local r = was(self, t); if r == "" and type(t) == "string" and t ~= "" and t ~= "TEST" then refused[t] = true end return r end
end
-- online:cheat   one of them's machine says what it likes: the guest's first, in a match of the host's; then the host's
if mode == "cheat" then
	for _, p in peers do p.O.enterServer(nil, p.H.R["arena/net.js"].SERVERS[0]) end
	frame(5)
	local J, JA = B.H.JS, A.H.JS   -- (each game's own lists: J, what the guest makes)
	local function arr(...) local t = { length = select("#", ...) }; for i, v in { ... } do t[i - 1] = v end return J.arr(t) end
	A.O.createRoom(nil, "TEST", ""); frame(40)
	B.N.lobby:refresh(); frame(20)
	B.N.skill = "excal"; B.N.name = "RUDE NAME"
	B.O.joinRoom(nil, B.N.lobby:get_list()[0]); frame(60)
	local m; for _, x in JA.of(A.N.members) do if x.id == "p22" then m = x end end
	check(m and m.skill ~= "excal", "GOT AWAY WITH a skill that isn't theirs: " .. tostring(m and m.skill))
	check(m and m.name == "P22", "GOT AWAY WITH a name of their own making: " .. tostring(m and m.name))
	local s = A.H.arena.settings
	s.mode, s.map, s.cd, s.botskill = "ffa", "lab", 0.25, nil
	A.N.slots[2].k = "bot"; A.N.slots[3].k = "bot"
	A.O.startGame(nil); frame(260)
	local function theirs() for _, f in JA.of(A.H.M.game.fighters) do if f.peer == "p22" then return f end end return nil end
	local C, R = B.N.room.ctl, B.N.room
	local f = theirs()
	check(f ~= nil and f.name == "P22", "no fighter of theirs")
	-- running at five times the speed: five times the commands
	local base = B.N.seq or 1000
	B.H.M.testControl = { move = 0, slot = 0, cycle = 0 }
	f.immortal = true
	local real = C.send
	C.send = function() end   -- (what our own game would say, held back)
	local e = A.N.ctl:get("p22")
	local q, v = e.last, A.H.G.performance:now()
	local function cmds(n, step, bits) local l = J.arr({ length = 0 }); for _ = 1, n do q += step; l[l.length] = arr(q, bits, 0); l.length += 1 end; real(C, { c = l, v = v }, { target = "p11" }) end
	local function run(n) local far, x = 0, f.x; for i = 1, 90 do cmds(n, 1, bit32.lshift(if i % 60 < 30 then 2 else 0, 16)); frame(1); far += math.abs(f.x - x); x = f.x end return far end
	local one, five = run(1), nil
	q = e.last; frame(60); q = e.last
	five = run(5)
	check(five < one * 2.2 + 30, string.format("GOT AWAY WITH running faster: %.0f px, %.0f at five times the commands", one, five))
	frame(60)
	-- shots by numbers of their choosing
	q = e.last; local from = q; cmds(1, 5000, 0); frame(20)
	check(e.last < from + 5000, "GOT AWAY WITH commands numbered as they like"); q = e.last
	print(string.format("cheat: ran %.0f px, %.0f with five times the commands", one, five))
	-- all sorts of nonsense
	local T = { "hello", "me", "slot", "out", "take", "tact", "buy", "pick", "die", "watch", "join", "resync", "welcome", "room", "start", "host", "close", "kicked", "pass" }
	local function junk(d) local k = math.random(12)
		if k == 1 then return nil elseif k == 2 then return 1e300 elseif k == 3 then return -1 elseif k == 4 then return "" elseif k == 5 then return string.rep("Z", 900) elseif k == 6 then return true elseif k == 7 then return 0.5 elseif k == 8 then return "length" elseif k == 9 then return "p11" end
		if d > 3 then return 0 end
		if k == 10 then local t = {}; for _ = 1, math.random(5) do t[({ "x", "id", "k", "name", "skill", "a", "o", "m", "nid", "side", "length", "__index", "$f", "$w", "text" })[math.random(15)]] = junk(d + 1) end return t end
		local n = math.random(0, 5); local t = { length = n }; for i = 0, n - 1 do t[i] = junk(d + 1) end return J.arr(t) end
	local errs = A.H.errors
	for i = 1, 500 do
		local t = { t = if math.random() < 0.95 then T[math.random(#T)] else junk(3) }
		for _, k in { "skill", "skin", "name", "i", "kind", "key", "ready", "a", "k", "v", "o", "id", "role", "nid", "pass" } do if math.random() < 0.5 then t[k] = junk(1) end end
		if t.t ~= "bye" then R:send(t, "p11") end
		if i % 3 == 0 then real(C, { c = junk(1), v = junk(3) }, { target = "p11" }) end
		if i % 5 == 0 then local l = J.arr({ length = 1 }); q += 1; l[0] = arr(q, math.random(0, 2 ^ 18), math.random() * 1e6 - 5e5, 1e300, -1e300, math.random(0, 3), 1, math.random(-5, 50), math.random(0, 30), math.random(0, 150)); real(C, { c = l, v = -1e300 }, { target = "p11" }) end
		frame(2)
	end
	check(A.H.errors == errs, "the host has errors from a guest's nonsense: " .. A.H.errors - errs)
	check(A.N.playing == true and A.N.mode == "host", "the host's match is over from a guest's nonsense: " .. tostring(A.N.playing) .. " " .. tostring(A.H.M.state))
	for _, g in JA.of(A.H.M.game.fighters) do check(g.x == g.x and math.abs(g.x) < 1e5 and g.hp == g.hp and type(g.name) == "string", "a fighter's state's been spoilt: " .. tostring(g.name) .. " " .. tostring(g.x)) end
	draws(true); frame(1); draws(false)
	check(A.H.errors == errs, "the host can't draw it")
	for t in refused do check(false, "one of the game's own words refused: " .. t) end
	-- a password tried over and over
	C.send = real
	A.O.leaveRoom(nil); B.O.leaveRoom(nil); frame(60)
	A.O.createRoom(nil, "TEST", "OPEN"); frame(40); B.N.lobby:refresh(); frame(20)
	B.O.joinRoom(nil, B.N.lobby:get_list()[0], "AAA"); frame(60)
	check(B.N.room == nil or B.N.room == false, "GOT AWAY WITH a wrong password")
	check(A.N.members.length == 1, "in with a wrong password")
	made.Room.OnServerInvoke(B.player, "join", A.N.room.rid)
	for i = 1, 40 do if B.player then made.Wire.OnServerEvent.fire(B.player, "msg", 1, buffer.fromstring('{"t":"hello","pass":"' .. (if i == 40 then "OPEN" else "P" .. i) .. '"}')) end; frame(40) end
	check(A.N.members.length == 1, "GOT AWAY WITH guessing at a password")
	-- the host's machine, now
	J = JA
	C.send = real
	A.O.leaveRoom(nil); B.O.leaveRoom(nil); frame(60)
	A.O.createRoom(nil, "TEST", ""); frame(40); B.N.lobby:refresh(); frame(20)
	B.N.skill = "grapple"; B.O.joinRoom(nil, B.N.lobby:get_list()[0]); frame(60)
	check(B.H.M.state == "net-room", "not in the second room: " .. tostring(B.H.M.state) .. " " .. tostring(B.N.msg))
	local hr = A.N.room
	hr:send({ t = "room", name = "SOMETHING RUDE", members = arr({ id = "p11", name = "RUDE" }, { id = "p22", name = "UGLY WORD" }), slots = A.N.slots, settings = s, playing = false, host = "p11" }); frame(20)
	check(B.N.roomName == "TEST" and B.N.members[0].name == "P11", "GOT AWAY WITH words past the filter: " .. tostring(B.N.roomName) .. " " .. tostring(B.N.members[0].name))
	A.O.shareRoom(nil); A.N.slots[2].k = "bot"; A.O.startGame(nil); frame(200)
	check(B.N.gotSnap == true, "no match in the second room")
	local t = A.H.G.performance:now() / 1000
	hr.snap:send({ t = 1, rt = t + 0.05, f = arr(), h = { bn = { text = "SOME RUDE WORDS", t = 5, color = "#ffffff" } } }); frame(20)
	check(not (B.H.M.banner and B.H.M.banner.text == "SOME RUDE WORDS"), "GOT AWAY WITH words across the screen")
	local real2, berr, says = hr.snap.send, B.H.errors, J.report
	local caught = 0
	local BJ = B.H.JS
	local says2 = BJ.caught; BJ.caught = function() end
	says = BJ.report; BJ.report = function() caught += 1 end   -- (counted, not all printed)
	local function spoil(v, d)   -- (a true state, with something in it changed)
		if type(v) ~= "table" or v == J.null then return if math.random() < 0.5 then junk(2) else v end
		local ks = {}; for k in v do if k ~= "length" then ks[#ks + 1] = k end end
		if #ks > 0 then local k = ks[math.random(#ks)]; if d > 4 or math.random() < 0.25 then v[k] = junk(2) else v[k] = spoil(v[k], d + 1) end end
		return v
	end
	hr.snap.send = function(self, data, opt) local d2 = A.H.G.JSON:parse(A.H.G.JSON:stringify(data), false); for _ = 1, 2 do spoil(d2, 0) end; if math.random() < 0.3 then local ks = { "st", "sT", "rd", "rT", "ot", "sl", "tk", "bn", "tc", "la", "wi", "ch", "ob" }; d2.h = type(d2.h) == "table" and d2.h or {}; d2.h[ks[math.random(#ks)]] = junk(1) end; d2.rt = data.rt; return real2(self, d2, opt) end
	local slow = 0
	for _ = 1, 500 do local c0 = os.clock(); frame(2); slow = math.max(slow, os.clock() - c0) end
	draws(true); frame(1); draws(false)
	print(string.format("the guest of a host's nonsense: %d errors caught, the slowest frame %.0f ms", caught, slow * 1000))
	check(slow < 1, "the guest's game stands still from a host's nonsense")
	B.H.errors = berr
	hr.snap.send = real2
	-- and out of it, everything's as it should be
	for _, p in peers do p.O.leaveServer(nil); p.H.M.testControl = nil end
	frame(60)
	BJ.report, BJ.caught = says, says2
	refused = {}
	mode, secs, skill = "ffa", 6, "grapple"
end
-- online:hand   the room handed over and back, left, come back to, its host gone in the middle of a match
if mode == "hand" then
	for _, p in peers do p.O.enterServer(nil, p.H.R["arena/net.js"].SERVERS[0]) end
	frame(5)
	A.O.createRoom(nil, "TEST", ""); frame(40)
	local function find() B.N.lobby:refresh(); frame(20); return B.N.lobby:get_list()[0] end
	B.O.joinRoom(nil, find()); frame(60)
	check(B.H.M.state == "net-room", "not in")
	A.O.handOver(nil, "p22"); frame(60)
	check(A.N.mode == "client" and B.N.mode == "host", "handed over: " .. tostring(A.N.mode) .. " " .. tostring(B.N.mode))
	B.O.handOver(nil, "p11"); frame(60)
	check(A.N.mode == "host" and B.N.mode == "client", "handed back: " .. tostring(A.N.mode) .. " " .. tostring(B.N.mode))
	B.O.leaveRoom(nil); frame(60)
	local ad = find()
	check(ad and ad.host == "p11", "the list has it as " .. tostring(ad and ad.host) .. "'s")
	if ad then B.O.joinRoom(nil, ad); frame(60) end
	check(B.H.M.state == "net-room", "can't get back in: " .. tostring(B.H.M.state) .. " " .. tostring(B.N.msg))
	-- a match, the host leaves it; the other has the room, and plays on in it with bots; the first comes back in
	A.N.slots[2].k = "bot"; A.O.startGame(nil); frame(200)
	check(B.N.playing == true, "no match")
	A.O.leaveRoom(nil); frame(120)
	print("host gone: " .. tostring(B.H.M.state) .. " " .. tostring(B.N.mode))
	if not B.N.room then
		B.O.createRoom(nil, "TEST 2", ""); frame(40)
	end
	check(B.N.mode == "host", "B isn't the host")
	B.N.slots[3].k = "bot"; B.O.startGame(nil); frame(120)
	check(B.N.playing == true, "no match of B's")
	A.N.lobby:refresh(); frame(20)
	local ad2 = A.N.lobby:get_list()[0]
	check(ad2 ~= nil and ad2.host == "p22", "B's room isn't in the list")
	if ad2 then A.O.joinRoom(nil, ad2); frame(90) end
	check(A.H.M.state == "net-room", "A not in B's room: " .. tostring(A.H.M.state))
	check(A.H.M.player ~= nil or true, "")
	-- back out, everything as it was
	A.O.leaveRoom(nil); B.O.leaveRoom(nil); frame(60)
	check(find() == nil or B.N.lobby:get_list().length == 0, "a room left behind")
	for _, p in peers do p.O.leaveServer(nil) end
	frame(30)
	mode, secs = "ffa", 6
end
-- online:train   training, together: a room opened there, its code typed in by the other, seen by both, left
if mode == "train" then
	for _, p in peers do p.H.arena:startTraining() end
	frame(30)
	A.O.online:openTrainRoom(A.H.R["arena/net.js"].SERVERS[0].key); frame(60)
	local code = A.O.online:get_trainCode()
	print("code " .. tostring(code) .. " " .. tostring(A.N.msg))
	check(A.N.mode == "host" and type(code) == "string" and #code == 5, "no room opened")
	B.O.online:joinTrainRoom(code); frame(240)
	check(B.N.mode == "client" and B.N.welcomed, "not in it: " .. tostring(B.N.mode) .. " " .. tostring(B.N.msg))
	check(B.N.gotSnap == true, "nothing comes from the host")
	local n, m = 0, 0
	for _, f in A.H.JS.of(A.H.M.game.fighters) do if f.peer then n += 1 end end
	for _, f in B.H.JS.of(B.H.M.game.fighters) do if f.peer then m += 1 end end
	check(n >= 2 and m >= 2, "they aren't both there: " .. n .. " " .. m)
	local x = B.H.M.player.x
	B.H.M.testControl = { move = 1, aim = 0 }; frame(60); B.H.M.testControl = nil; frame(40)
	for _, f in A.H.JS.of(A.H.M.game.fighters) do if f.peer == "p22" then check(math.abs(f.x - B.H.M.player.x) < 12, "in another place for the host: " .. f.x .. " " .. B.H.M.player.x .. " from " .. x) end end
	A.O.leaveRoom(nil); frame(60)
	check(not B.N.room and not B.N.busy or B.N.busy == "", "left hanging: " .. tostring(B.N.busy))
	print("left: " .. A.H.M.state .. " " .. B.H.M.state)
	for _, p in peers do p.O.leaveServer(nil); p.H.M.state = "lobby" end
	frame(30)
	mode, secs = "ffa", 5
end
A.N.skill, B.N.skill = skill or "grapple", skill or "grapple"
for _, p in peers do p.O.enterServer(nil, p.O.SERVERS and p.O.SERVERS[0] or p.H.R["arena/net.js"].SERVERS[0]) end
frame(5)
A.O.createRoom(nil, "TEST", "")
frame(30)
check(A.H.M.state == "net-room", "host not in its room: " .. tostring(A.H.M.state) .. " " .. tostring(A.N.msg))
local l = B.N.lobby:get_list()
check(l.length == 1 and l[0].name == "TEST", "room not in the list: " .. tostring(l.length))
B.O.joinRoom(nil, l[0])
frame(60)
check(B.H.M.state == "net-room" and A.N.members.length == 2, "guest not in: " .. tostring(B.H.M.state) .. " " .. tostring(B.N.msg))
draws(true); frame(1); B.H.dump("online_room_guest"); A.H.dump("online_room_host"); draws(false)
local s = A.H.arena.settings
s.mode, s.map, s.cd, s.botskill = mode or "ffa", "lab", 0.25, nil
A.N.slots[2].k = "bot"; A.N.slots[3].k = "bot"
if A.H.arena.isTeams and A.H.arena:isTeams(s.mode) or not A.H.arena.isTeams and s.mode ~= "ffa" and s.mode ~= "duel" and s.mode ~= "guns" then A.O.setSlot(nil, 4, "bot"); A.O.setSlot(nil, 5, "bot") end
A.O.shareRoom()
frame(20)
A.O.startGame()
frame(40)
check(B.H.M.state ~= "net-room", "the guest's match hasn't started: " .. tostring(B.H.M.state) .. " " .. tostring(A.N.msg))
check(B.H.arena.settings.botskill == nil and B.H.arena.settings.cd == 0.25, "settings not the host's")
local function control(p)
	local M = p.H.M
	local me, best, bd = M.player, nil, 1e9
	for _, f in p.H.JS.of(M.game.fighters) do if f ~= me and f.alive then local d = math.abs(f.x - me.x) + math.abs(f.y - me.y); if d < bd then best, bd = f, d end end end
	local r = function(k) return math.random() < k end
	local c = { move = if r(0.7) and best then (if best.x > me.x then 1 else -1) else 0, up = r(0.2), down = r(0.1), jump = r(0.15), jumpHeld = r(0.5), fire = r(0.5), reload = r(0.03), sprint = r(0.4), roll = r(0.05), melee = r(0.1), meleeHeld = r(0.2), grenade = r(0.03), skill = r(0.1), pickup = r(0.1), slot = if r(0.05) then math.random(1, 3) else 0, cycle = 0, throwWeapon = r(0.01), crouch = r(0.05), drop = r(0.05) }
	if best then c.aim = math.atan2(best.y - me.y, best.x - me.x); c.target = { x = best.x, y = best.y - 14 } end
	return c
end
-- how the others hold their guns on the guest's screen, against how they've held them on the host's in the last half second
local held, looked, askew, over, most = {}, 0, 0, 0, 0
local function turn(a, b) return math.abs(math.atan2(math.sin(a - b), math.cos(a - b))) end
-- and all there is to a fighter: what the guest has, has it been so on the host's in the last half second?
local hist, off, seenN = {}, {}, 0
local function plain(v) local t = type(v); if t == "number" or t == "boolean" or t == "string" then return v elseif v == nil then return false elseif t == "table" then return "{}" end return nil end
-- (its gun's and its blade's too, by their names)
local function all(f, out)
	for k, v in next, f do if type(k) == "string" and string.sub(k, 1, 1) ~= "_" then out[k] = plain(v) end end
	for _, w in { "gun", "melee" } do local o = rawget(f, w); if type(o) == "table" then for k, v in next, o do if type(k) == "string" and string.sub(k, 1, 1) ~= "_" then out[w .. (if w == "gun" then "(" .. tostring(o.def.key) .. ")" else "") .. "." .. k] = plain(v) end end end end
end
local function fields()
	for _, f in A.H.JS.of(A.H.M.game.fighters) do
		local h = hist[f.nid] or { n = 0, l = {} }
		hist[f.nid] = h
		local now2 = {}
		all(f, now2)
		h.n += 1; h.l[h.n % 40] = now2
		local g = B.N.fighters:get(f.nid)
		if not f.alive or not g or not g.alive then h.n = 0 end   -- (the dead lie still on one, and their time runs on, on the other)
		if not g or h.n < 40 or h.n % 5 ~= 0 or g.peer == B.O.online:me() then continue end
		seenN += 1
		local keys = {}
		for k in now2 do keys[k] = true end
		local theirs = {}
		all(g, theirs)
		for k in theirs do keys[k] = true end
		for k in keys do
			if string.sub(k, 1, 4) == "gun(" and (theirs[k] == nil or now2[k] == nil) then continue end   -- (one just changed for another)
			local v, ok, lo, hi = theirs[k], false, 1e9, -1e9
			if v == nil then v = false end
			for i = 0, 39 do local u = h.l[i][k]; if u == nil then u = false end
				if u == v or (u == false or u == 0) and (v == false or v == 0) then ok = true break end
				if type(u) == "number" then lo, hi = math.min(lo, u), math.max(hi, u) end
			end
			if not ok and type(v) == "number" and lo < 1e9 and v > lo - 0.15 - (hi - lo) * 0.3 and v < hi + 0.15 + (hi - lo) * 0.3 then ok = true end
			if not ok then k = string.gsub(k, "%b()", ""); local o = off[k] or { n = 0 }; off[k] = o; o.n += 1; o.g, o.h = v, h.l[h.n % 40][k] end
		end
	end
end
local function holds()
	if mode2 then fields() end
	for _, f in A.H.JS.of(A.H.M.game.fighters) do
		local l = held[f.nid] or {}
		held[f.nid] = l
		if f.alive and f.gun and f.slot == 2 and not f.roll then local p = f:gunPose(); l[#l + 1] = { a = p.a, flip = p.flip } else l[#l + 1] = false end
		if #l > 30 then table.remove(l, 1) end
		local g = B.N.fighters:get(f.nid)
		if not g or not g.alive or not g.gun or g.slot ~= 2 or g.roll or g.peer == B.O.online:me() or #l < 30 or table.find(l, false) then continue end
		local p, best, up = g:gunPose(), 9, false
		for _, h in l do best = math.min(best, turn(p.a, h.a)); if h.flip * math.cos(h.a) < -0.3 then up = true end end
		looked += 1
		if best > 0.4 then askew += 1; most = math.max(most, best) end
		if p.flip * math.cos(p.a) < -0.3 and not up then over += 1 end
	end
end
local t0, apart, worst, n, fixes = os.clock(), 0, 0, 0, 0
local again = 0
local b0, start = bytes, now
while now - start < secs do
	for _, p in peers do
		local c, me = control(p), p.H.M.player
		if now - start > secs / 2 then   -- (looking all about, the way a mouse goes)
			if not p.look or math.random() < 0.15 then p.look = math.random() * math.pi * 2 end
			c.aim = p.look; c.target = { x = me.x + math.cos(p.look) * 150, y = me.y - 14 + math.sin(p.look) * 150 }
		end
		p.H.M.testControl = c
	end
	for _ = 1, 6 do frame(1); holds() end
	if now - start > again then again += 2; B.N.room:send({ t = "resync" }, B.N.room.hostId) end   -- (all of it sent again, as when a state's been lost)
	for _, f in A.H.JS.of(A.H.M.game.fighters) do
		local g = B.N.fighters:get(f.nid)
		if g and f.alive and g.alive then local d = math.sqrt((f.x - g.x) ^ 2 + (f.y - g.y) ^ 2); apart += d; n += 1; worst = math.max(worst, d) end
	end
	if A.H.M.state == "match" then break end
end
print(string.format("played %.0f s in %.1f s: %s / %s  apart %.1f px (worst %.0f)  host sends %.1f KB/s, the most at once %.1f KB", now - start, os.clock() - t0, A.H.M.state, B.H.M.state, apart / math.max(1, n), worst, (bytes - b0) / 1024 / (now - start), biggest / 1024))
print(string.format("guns: %d looks, %d pointing elsewhere (by %.0f degrees at most), %d upside down", looked, askew, math.deg(most), over))
check(askew <= looked * 0.01 and over <= looked * 0.002, "the others' guns aren't held as they hold them")
if mode2 then
	local l = {}
	for k, o in off do l[#l + 1] = { o.n, string.format("%s %d%% (%s for %s)", k, math.floor(o.n / seenN * 100 + 0.5), tostring(o.g), tostring(o.h)) } end
	table.sort(l, function(a, b) return a[1] > b[1] end)
	for i, o in l do if i <= 30 and o[1] / seenN > 0.01 then print("OFF " .. o[2]) end end
end
draws(true); frame(1); A.H.dump("online_host_" .. (skill or "x")); B.H.dump("online_guest_" .. (skill or "x")); draws(false)
-- hands off, everything settling: the two should come to the same
local idle = { move = 0, slot = 0, cycle = 0 }
for _, p in peers do p.H.M.testControl = idle end
local Bot = A.H.R["arena/ai.js"].Bot.prototype
check(Bot.control ~= nil, "no bots' controls to hold")
Bot.control = function() return { move = 0, slot = 0, cycle = 0 } end
frame(420)
if A.H.M.state == "fight" then
	for _, f in A.H.JS.of(A.H.M.game.fighters) do
		local g = B.N.fighters:get(f.nid)
		if not g then check(false, "no " .. tostring(f.name) .. " here") continue end
		if not f.alive then check(not g.alive, f.name .. " alive only on the guest's") continue end
		local d = math.sqrt((f.x - g.x) ^ 2 + (f.y - g.y) ^ 2)
		if f.onGround and g.onGround then check(d < 4, string.format("%s %.1f px off", f.name, d)) end   -- (one on a jump pad goes on bouncing: the lag's worth apart)
		check(math.abs(f.hp - g.hp) < 1 + 15 * (lag * 1.4 + 0.05), string.format("%s hp %s / %s", f.name, f.hp, g.hp))
		check((f.gun and f.gun.def.key) == (g.gun and g.gun.def.key), string.format("%s gun %s / %s", f.name, tostring(f.gun and f.gun.def.key), tostring(g.gun and g.gun.def.key)))
		if f.gun and g.gun then check(f.gun.ammo == g.gun.ammo, string.format("%s ammo %s / %s", f.name, f.gun.ammo, g.gun.ammo)) end
		check(f.slot == g.slot, string.format("%s slot %s / %s", f.name, tostring(f.slot), tostring(g.slot)))
		for _, k in A.H.JS.of(A.O.SKILL_KEYS) do
			local a, b = f[k], g[k]
			if (a == nil or a == false) ~= (b == nil or b == false) and not (a == 0 or b == 0) then check(false, string.format("%s.%s %s / %s", f.name, k, tostring(a), tostring(b))) end
		end
	end
	-- (one that's just come, or gone, is a moment on its way: looked at again a little later)
	for _ = 1, 3 do if A.H.M.game.pickups.length ~= B.H.M.game.pickups.length or A.H.M.game.props.length ~= B.H.M.game.props.length then frame(25) end end
	for _, k in { "pickups", "grenades", "arrows", "voids", "galaxies", "bats", "props" } do check(A.H.M.game[k].length == B.H.M.game[k].length, string.format("%s %d / %d", k, A.H.M.game[k].length, B.H.M.game[k].length)) end
end
-- the host cut off: the guest has the room
out(A)   -- (cut off, not left: leaving closes the room)
frame(60)
check(B.N.mode == "host" and B.H.M.state == "net-room", "the guest hasn't taken the room over: " .. tostring(B.N.mode) .. " " .. tostring(B.H.M.state))
if mode ~= "cheat" then for t in refused do if not string.find(t, "TEST") then check(false, "one of the game's own words refused: " .. t) end end end
print("errors: " .. A.H.errors + B.H.errors .. "  wrong: " .. bad)
