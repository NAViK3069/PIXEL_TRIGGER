-- gift   the present in Shop.luau: once to each, new or not, in one server or two; nothing lost or doubled in the wallet
local Shop = require("../src/shared/Shop")
local kept, due, now, fail = {}, {}, 0, false
local bad = 0
local function check(ok, what) if not ok then bad += 1; print("!! WRONG " .. what) end end
local function signal() local l = {}; return { Connect = function(_, f) l[#l + 1] = f end, fire = function(...) for _, f in l do f(...) end end } end
local function run(f, ...) local ok, e = coroutine.resume(coroutine.create(f), ...); if not ok then error(e, 0) end end
local function wait(t) local co = coroutine.running(); due[#due + 1] = { at = now + (t or 0), f = function() local ok, e = coroutine.resume(co); if not ok then error(e, 0) end end }; coroutine.yield() end
local function pass(t) for _ = 1, math.ceil(t * 20) do now += 0.05; for i = #due, 1, -1 do local d = due[i]; if d and d.at <= now then table.remove(due, i); d.f() end end end end
local function server()
	local made, here, V = {}, {}, {}
	local S = {
		Players = { PlayerRemoving = signal(), PlayerAdded = signal(), GetPlayers = function() return here end },
		ReplicatedStorage = { WaitForChild = function(_, n) return n end },
		-- (it takes a moment, as the real one does)
		ServerScriptService = { WaitForChild = function(_, n) return n end },
		DataStoreService = { GetOrderedDataStore = function() return { SetAsync = function() end, RemoveAsync = function() end, GetSortedAsync = function() return { GetCurrentPage = function() return {} end } end } end, GetDataStore = function(_, name) return {
			GetAsync = function(_, k) wait(0.2); if fail then error("no answer") end return kept[name .. k] end,
			SetAsync = function() end,
			UpdateAsync = function(_, k, f) wait(0.3); if fail then error("no answer") end; local v = f(kept[name .. k]); if v ~= nil then kept[name .. k] = v end; wait(0.3) end } end },
		TextService = {},
	}
	local function new() local r = { OnServerEvent = signal(), FireClient = function() end, FireAllClients = function() end }
		return setmetatable(r, { __newindex = function(t, k, v) rawset(t, k, v); if k == "Name" then made[v] = t end end }) end
	require("../build/peer/server")({ GetService = function(_, n) return assert(S[n], n) end, BindToClose = function(_, f) V.shut = f end }, { new = new },
		{ spawn = run, wait = wait, delay = function(t, f) due[#due + 1] = { at = now + t, f = f } end },
		{ clock = function() return now end, time = function() return math.floor(now) end }, function() end, function(n) return if n == "Clans" then function() return { ask = function() end, arrive = function() end, gone = function() end } end else Shop end)

	function V.join(id) local p = { UserId = id, Name = "p" .. id, Parent = true, SetAttribute = function() end, GetAttribute = function() end }; here[#here + 1] = p; S.Players.PlayerAdded.fire(p); return p end
	function V.leave(p) table.remove(here, table.find(here, p)); run(function() S.Players.PlayerRemoving.fire(p) end); p.Parent = nil end
	function V.ask(p, ...) local a, o = { ... }, {}; run(function() o.t, o.why, o.got = made.Purse.OnServerInvoke(p, table.unpack(a)) end); return o end
	-- (the last one out: Roblox shuts the server as soon as what it was told to wait for is done)
	function V.close() local done; run(function() V.shut(); done = now end); local t = now; while not done and now - t < 30 do pass(0.05) end; due = {}; return now - t end
	return V
end
local function had(id) return kept["arena-wallet-1p" .. id] end
local G = assert(Shop.gift, "no present in the shop").coins
local A, B = server(), server()
-- someone new
local p = A.join(1); local o = A.ask(p, "get"); pass(2)
check(o.t.c == Shop.start + G and o.got == G, "new: " .. o.t.c .. " " .. tostring(o.got))
check(had(1).c == Shop.start + G, "new, put away: " .. had(1).c)
o = A.ask(p, "get"); pass(1); check(o.got == nil and o.t.c == Shop.start + G, "told twice")
A.leave(p); pass(2)
-- comes back, here and in another server: no more of it
for _, s in { A, B, A } do p = s.join(1); o = s.ask(p, "get"); pass(2); check(o.t.c == Shop.start + G and not o.got, "back again: " .. o.t.c); s.leave(p); pass(2) end
check(had(1).c == Shop.start + G, "back again, put away: " .. had(1).c)
-- someone who's played before, with coins and skills of theirs
kept["arena-wallet-1p2"] = { c = 120, s = { "shield" } }
p = A.join(2); o = A.ask(p, "get"); pass(0.25)
o = A.ask(p, "buy", "guanyin"); pass(4)      -- (while the present's still being put away)
check(o.t.c == 120 + G - Shop.price.guanyin and not o.why, "bought at once: " .. tostring(o.t.c) .. " " .. tostring(o.why))
check(had(2).c == 120 + G - Shop.price.guanyin and #had(2).s == 2, "bought at once, put away: " .. had(2).c)
A.leave(p); pass(2); check(had(2).c == 120 + G - Shop.price.guanyin, "left: " .. had(2).c)
-- in two servers at the same moment
kept["arena-wallet-1p3"] = { c = 50, s = {} }
local a, b = A.join(3), B.join(3); A.ask(a, "get"); B.ask(b, "get"); pass(3); A.leave(a); B.leave(b); pass(3)
check(had(3).c == 50 + G, "two servers: " .. had(3).c)
-- it can't be read: nothing's given, nothing's written over; next time it is
kept["arena-wallet-1p4"] = { c = 77, s = { "lock" } }
fail = true; p = A.join(4); o = A.ask(p, "get"); pass(2); A.leave(p); pass(2); fail = false
check(had(4).c == 77 and not o.got, "unread: " .. had(4).c)
-- it can't be written: tried again on leaving
p = A.join(4); o = A.ask(p, "get"); pass(0.22); fail = true; pass(2); fail = false; A.leave(p); pass(3)
check(had(4).c == 77 + G and #had(4).s == 1, "written later: " .. had(4).c)
-- the last one leaves with coins just won, and the server shuts at once
kept["arena-wallet-1p5"] = { c = 10, s = {}, g = Shop.gift.id }
local C = server()
p = C.join(5); C.ask(p, "get"); pass(60); o = C.ask(p, "earn", true, 3); pass(1); check((o.got or 0) > 0, "nothing earned")
C.leave(p); local took = C.close(); check(had(5).c == 10 + o.got, "the last one out: " .. had(5).c .. " not " .. 10 + o.got); check(took < 5, "shutting took " .. took)
-- and shut with people still in it
C = server(); local all = {}
for i = 1, 4 do kept["arena-wallet-1p6" .. i] = { c = 10, s = {}, g = Shop.gift.id }; all[i] = C.join(60 + i); C.ask(all[i], "get") end
pass(60); local gotten = {}; for i = 1, 4 do gotten[i] = C.ask(all[i], "earn", true, i) end; pass(1)
took = C.close(); for i = 1, 4 do check(had(60 + i).c == 10 + gotten[i].got, "shut with them in: " .. had(60 + i).c) end; check(took < 5, "shutting took " .. took)
-- Roblox doesn't answer for a while: one failure isn't noticed; a long one is got over, what's earned meanwhile kept
kept["arena-wallet-1p7"] = { c = 900, s = { "lock" }, g = Shop.gift.id }
C = server(); fail = true; p = C.join(7); o = C.ask(p, "get"); pass(0.5); fail = false; pass(4); check(o.t.c == 900 and not o.t.bad, "one failure: " .. o.t.c); C.leave(p); pass(2)
fail = true; p = C.join(7); o = C.ask(p, "get"); pass(6); check(o.t.bad, "read, somehow"); pass(60)
o = C.ask(p, "earn", true, 2); pass(6); local e = o.got; fail = false; pass(30); o = C.ask(p, "get"); pass(3)
check(o.t.c == 900 + e and not o.t.bad and #o.t.has >= 2, "got over it: " .. o.t.c .. " not " .. 900 + e); C.leave(p); pass(3); check(had(7).c == 900 + e, "got over it, put away: " .. had(7).c)
print("gift  errors: 0  wrong: " .. bad)
