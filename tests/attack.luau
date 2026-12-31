-- attack:<server|oldserver>:<seed>   someone whose machine says whatever they like to the server's script: what they get away with
local which, seed = ...
math.randomseed(tonumber(seed or "1") :: number)
local Shop = require("../src/shared/Shop")
local bad, now, due, reads, warned = 0, 0, {}, 0, 0
local function check(ok, what) if not ok then bad += 1; print("!! GOT AWAY WITH: " .. what) end end
local function signal() local l = {}; return { Connect = function(_, f) l[#l + 1] = f end, fire = function(...) for _, f in l do f(...) end end } end
local errors = 0
local function resume(co, ...) local ok, e = coroutine.resume(co, ...); if not ok then errors += 1; if errors < 6 then print("!! error in the server: " .. tostring(e)) end end end
local function run(f, ...) resume(coroutine.create(f), ...) end
local function wait(t) local co = coroutine.running(); due[#due + 1] = { at = now + (t or 0), f = function() resume(co) end }; coroutine.yield() end
local function pass(t) for _ = 1, math.ceil(t * 20) do now += 0.05; for i = #due, 1, -1 do local d = due[i]; if d and d.at <= now then table.remove(due, i); d.f() end end end end
local kept, here, made, got = {}, {}, {}, {}
local function store(name) return {
	GetAsync = function(_, k) reads += 1; wait(0.1); return kept[name .. k] end, SetAsync = function(_, k, v) reads += 1; kept[name .. k] = v end, RemoveAsync = function() reads += 1 end,
	UpdateAsync = function(_, k, f) reads += 1; wait(0.1); local v = f(kept[name .. k]); if v ~= nil then kept[name .. k] = v end end,
	GetSortedAsync = function() reads += 1; return { GetCurrentPage = function() return {} end } end } end
local S = {
	Players = { PlayerRemoving = signal(), PlayerAdded = signal(), GetPlayers = function() return here end },
	ReplicatedStorage = { WaitForChild = function(_, n) return n end }, ServerScriptService = { WaitForChild = function(_, n) return n end },
	DataStoreService = { GetDataStore = function(_, n) return store(n) end, GetOrderedDataStore = function(_, n) return store(n) end },
	TextService = { FilterStringAsync = function(_, s) return { GetNonChatStringForBroadcastAsync = function() return (string.gsub(s, "RUDE", "####")) end } end },
}
local function heard(name, p, ...) local l = got[p]; if l then l[#l + 1] = { name, ... } end end
local function new() local r = { OnServerEvent = signal() }
	function r:FireClient(p, ...) assert(table.find(here, p), "to someone who's gone"); heard(r.Name, p, ...) end
	function r:FireAllClients(...) for _, p in here do heard(r.Name, p, ...) end end
	return setmetatable(r, { __newindex = function(t, k, v) rawset(t, k, v); if k == "Name" then made[v] = t end end }) end
require("../build/peer/" .. (which or "server"))({ GetService = function(_, n) return assert(S[n], n) end, BindToClose = function() end }, { new = new },
	{ spawn = run, wait = wait, delay = function(t, f) due[#due + 1] = { at = now + t, f = function() run(f) end } end },
	{ clock = function() return now end, time = function() return math.floor(now) end }, function() warned += 1 end,
	function(n) return if n == "Clans" then require("../build/peer/clans")({ spawn = run, wait = wait }, { clock = function() return now end, time = function() return math.floor(now) end }, function() end) else Shop end)
local function join(id)
	local at = {}
	local p = { UserId = id, Name = "p" .. id, Parent = true, SetAttribute = function(_, k, v) at[k] = v end, GetAttribute = function(_, k) return at[k] end }
	p.Kick = function() p.kicked = true end
	here[#here + 1] = p; got[p] = {}
	run(S.Players.PlayerAdded.fire, p); return p
end
local function leave(p) table.remove(here, table.find(here, p)); run(S.Players.PlayerRemoving.fire, p); p.Parent = nil end
local function call(name, p, ...) local o, a = {}, table.pack(...); run(function() o.r = table.pack(made[name].OnServerInvoke(p, table.unpack(a, 1, a.n))); o.done = true end); return o end
local function fire(name, p, ...) run(made[name].OnServerEvent.fire, p, ...) end
local function b(s) return buffer.fromstring(s) end
local function hears(p, f) for _, m in got[p] do if f(m) then return true end end return false end
local function clear() for p in got do got[p] = {} end end
-- a room of the host's, a guest in it, and M, who means no good
local H, V, M, X = join(1), join(2), join(3), join(4)
pass(1)
check(M:GetAttribute("Skills") ~= nil and not string.find(M:GetAttribute("Skills"), "excal"), "never asking for the purse, so that no host knows which skills aren't theirs")
local R = "game-p1-abc"
check(call("Room", H, "create", R, { n = "MY ROOM", m = "ffa", h = "p1" }).r[1] == true, "(a room can't be made)")
fire("Wire", H, "in", { "p1" })
call("Room", V, "join", R); fire("Wire", H, "in", { "p1", "p2" }); pass(1); clear()
-- at the door: in without the password, only listening
call("Room", M, "join", R)
fire("Wire", H, "msg", 1, b("SECRET")); fire("Wire", H, "msg", 2, b("STATE"))
check(not hears(M, function(m) return m[2] == "msg" end), "listening to a room without its password")
check(hears(V, function(m) return m[2] == "msg" and buffer.tostring(m[4]) == "SECRET" end), "(those in it don't hear)")
clear()
fire("Wire", M, "msg", 1, b("HELLO")); check(hears(H, function(m) return m[2] == "msg" and m[5] == "p3" end), "(the host doesn't hear one at the door)")
check(not hears(V, function(m) return m[2] == "msg" end), "talking to the other players past the host")
clear(); fire("Wire", M, "msg", 2, b("FAKE STATE")); fire("Wire", M, "msg", 1, b("CLOSE"), { "p2" }); fire("Quick", M, b("x"), "p2"); fire("Wire", M, "msg", 0 / 0, b("x")); fire("Wire", M, "msg", 99, b("x"))
check(not hears(V, function() return true end), "a made-up state of the game, sent to another player")
-- the list
fire("Wire", M, "props", { h = "p3", n = "RUDE", l = 0, m = "evil" }); fire("Wire", M, "in", { "p3" }); fire("Wire", M, "bar", "p2", true); fire("Wire", M, "host", "p3"); pass(1)
local function room() for _, r in call("Room", X, "list").r[1] do if r.rid == R then return r end end return nil end
check(room() and room().props.h == "p1" and room().props.n == "MY ROOM" and room().props.m == "ffa", "changing how someone else's room is listed")
fire("Wire", H, "msg", 1, b("STILL")); check(hears(V, function(m) return m[2] == "msg" and buffer.tostring(m[4]) == "STILL" end), "throwing someone out of a room that isn't theirs")
fire("Wire", H, "props", { n = "RUDE ROOM", s = 1 / 0, mx = 0 / 0, w = -5, m = "<b>", mp = string.rep("x", 59) }); pass(2)
local q = room().props; check(q.n == "#### ROOM" and q.s ~= 1 / 0 and (q.mx == nil or q.mx == q.mx) and q.m == "ffa" and q.w >= 0, "nonsense in the list: " .. tostring(q.n) .. " " .. tostring(q.s) .. " " .. tostring(q.m) .. " " .. tostring(q.w))
-- thrown out, and staying
fire("Wire", H, "bar", "p3", false); clear()
fire("Wire", M, "msg", 1, b("STILL HERE")); check(not hears(H, function(m) return m[2] == "msg" end), "staying after being thrown out")
check(call("Room", M, "join", R).r[1] ~= true, "coming straight back in after being thrown out")
-- a name that's someone else's
check(call("Room", M, "create", "game-p4-abc", {}).r[1] ~= true, "making a room in someone else's name")
check(call("Room", M, "create", string.rep("z", 70), {}).r[1] ~= true, "making a room with any name")
-- the host's gone: who's next is who they let in, not who's at the door
pass(70); leave(V); call("Room", M, "leave"); fire("Wire", H, "in", { "p1" })
call("Room", M, "join", R); V = join(2); pass(1); call("Room", V, "join", R); fire("Wire", H, "in", { "p1", "p2" }); clear(); leave(H); pass(1)
check(room() and room().props.h == "p2", "being made host from the door: " .. tostring(room() and room().props.h))
clear(); fire("Wire", V, "msg", 1, b("MINE NOW")); check(not hears(M, function(m) return m[2] == "msg" end), "listening, still at the door")
-- a training room's code isn't for all to see, nor to be guessed
call("Room", X, "create", "train-p4-abc", {}); fire("Wire", X, "props", { n = "TRAINING", m = "training", t = 1, c = "SABCD" }); pass(1)
local function leak(v) if type(v) == "string" then return string.find(v, "SABCD") ~= nil elseif type(v) == "table" then for k, w in v do if leak(w) then return true end end end return false end
check(not leak(got[M]) and not leak(call("Room", M, "list").r), "reading the codes of training rooms")
local o = call("Room", V, "code", "SABCD"); check(which == "oldserver" or type(o.r[1]) == "table" and o.r[1].rid == "train-p4-abc", "(the code doesn't work)")
local n = 0; for i = 1, 500 do local r = call("Room", M, "code", "S" .. i).r; if r[2] ~= "too fast" then n += 1 end end; check(n <= 10, "guessing at codes: " .. n .. " at once")
-- coins
local before = call("Purse", M, "get"); pass(1); before = before.r[1].c
call("Room", M, "join", R); fire("Wire", V, "in", { "p2", "p3" }); pass(600)
o = call("Purse", M, "earn", true, 100); pass(5); check(o.r[3] ~= nil and o.r[3] <= Shop.play, "saying they'd won, in someone else's room: " .. tostring(o.r[3]))
pass(300); o = call("Purse", M, "earn", true, 5); fire("Wire", V, "went", { { id = "p3", won = true, kills = 5 } }); pass(2); check(which == "oldserver" or o.r[3] == Shop.play + Shop.win + 5 * Shop.kill, "(not paid for what they did win: " .. tostring(o.r and o.r[3]) .. ")")
for _, v in { 0 / 0, 1 / 0, -1 / 0, -1e9, "9", {} } do call("Purse", M, "earn", true, v) end; pass(5)
local w = call("Purse", M, "get"); pass(1); check(w.r[1].c == w.r[1].c and w.r[1].c < before + 400, "coins from nonsense: " .. tostring(w.r[1].c)); pass(20)
for _, v in { "nothing", 5, {}, "price", "__index" } do call("Purse", M, "buy", v) end; pass(5); call("Purse", M, "buy", "excal"); for _ = 1, 9 do call("Purse", M, "buy", "excal") end; pass(5); w = call("Purse", M, "get"); pass(1); check(w.r[1].c >= 0 and w.r[1].c == math.floor(w.r[1].c), "buying nonsense: " .. w.r[1].c)
-- the stores used up, so that nobody's coins are kept
local fresh = join(9); pass(2); reads = 0
for _ = 1, 40 do for _ = 1, 20 do call("Load", fresh); call("Clan", fresh, "find", "AB"); call("Clan", fresh, "get"); call("Clan", fresh, "join", "AB"); call("Clan", fresh, "create", "Q" .. math.random(10, 99), "NAME"); call("Purse", fresh, "get") end; pass(0.25) end
print("goes at the stores in ten seconds: " .. reads); check(reads < 60, "the game's stores used up: " .. reads .. " goes at them in ten seconds")
-- so much said that the server's drowned
got[M] = {}; for _ = 1, 5000 do fire("Wire", V, "msg", 1, b("x")) end; check(#got[M] < 400, "5000 messages passed on at once: " .. #got[M]); check(V.kicked or which == "oldserver", "saying 5000 things in a moment and staying")
-- anything at all, to everything
local Z = join(77); pass(1)
local function junk(d) local k = math.random(14); d = d or 0
	if k == 1 then return nil elseif k == 2 then return 0 / 0 elseif k == 3 then return 1 / 0 elseif k == 4 then return -1 elseif k == 5 then return "" elseif k == 6 then return string.rep("A", 5000) elseif k == 7 then return "\255\254" elseif k == 8 then return true
	elseif k == 9 then return buffer.create(math.random(0, 20)) elseif k == 10 then return "p1" elseif k == 11 then return math.random() * 1e9 elseif k == 12 then return R end
	local t = {}; if d < 3 then for i = 1, math.random(0, 5) do t[if math.random() < 0.5 then i else ({ "n", "h", "id", "kills", "m", "c", "arena.settings" })[math.random(7)]] = junk(d + 1) end end; return t end
local WORDS = { "msg", "props", "leave", "in", "host", "bar", "went", "create", "join", "list", "code", "buy", "earn", "get", "open", "lead", "kick", "accept", "refuse", "find" }
errors = 0
for i = 1, 6000 do
	local names = { "Load", "Filter", "Room", "Purse", "Clan", "Save", "Wire", "Quick", "Me", "Here" }
	local name = names[math.random(#names)]
	local first = if math.random() < 0.7 then WORDS[math.random(#WORDS)] else junk()
	if made[name].OnServerInvoke then call(name, Z, first, junk(), junk(), junk()) else fire(name, Z, first, junk(), junk(), junk()) end
	if i % 10 == 0 then pass(0.1) end
	if i % 200 == 0 then call("Room", Z, "create", "game-p77-" .. i, {}) end
end
pass(30)
check(errors == 0, errors .. " errors in the server from nonsense")
w = call("Purse", Z, "get"); pass(1); check(w.r[1].c >= 0 and w.r[1].c < Shop.start + Shop.gift.coins + 400, "coins from nonsense: " .. w.r[1].c)
print("attack  errors: " .. errors .. "  wrong: " .. bad)
