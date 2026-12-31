-- online:<mode>:<skill>:<seconds>:<seed>:<lag ms>   two players' games side by side, talking through runtime/net.luau as
-- they would on Roblox (the server's script between them is the real one): a room made, joined, a match played, and what the
-- second one sees held up against the first's.   (node tests/online.js makes the second copy of the code, then runs this)
local mode, skill, secs, seed, lag = ...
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
	DataStoreService = { GetDataStore = function(_, name) return { GetAsync = function(_, k) return kept[name .. k] end, SetAsync = function() end, UpdateAsync = function(_, k, f) kept[name .. k] = f(kept[name .. k]) end } end },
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
	function() return Shop end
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
	p.more = { Purse = Purse, Me = Me, Here = Here }
	local net = { WaitForChild = function(_, n) if p.more[n] then return p.more[n] end return if n == "Room" then Room elseif n == "Quick" then Quick else Wire end }
	p.H.start({ net = makeNet(net, { UserId = p.id, GetNetworkPing = function() return lag end }, function() return 2 end) })
	require("../build/peer/here")({ spawn = function(f) f() end })(net, p.player, { GetPlayers = function() return Services.Players.GetPlayers() end }, Shop, function(q) return string.upper(q.Name) end)(p.H.JS, p.H.G)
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
local function holds()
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
	for _, k in { "pickups", "grenades", "arrows", "voids", "galaxies", "bats", "props" } do check(A.H.M.game[k].length == B.H.M.game[k].length, string.format("%s %d / %d", k, A.H.M.game[k].length, B.H.M.game[k].length)) end
end
-- the host cut off: the guest has the room
out(A)   -- (cut off, not left: leaving closes the room)
frame(60)
check(B.N.mode == "host" and B.H.M.state == "net-room", "the guest hasn't taken the room over: " .. tostring(B.N.mode) .. " " .. tostring(B.H.M.state))
print("errors: " .. A.H.errors + B.H.errors .. "  wrong: " .. bad)
