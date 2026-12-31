-- clan:<seed>   the clans' server script (src/server/clans.luau): two servers of it on one store, slow and now and then failing; then
-- a great many players doing anything at all, and nothing out of order at the end
local seed = ...
math.randomseed(tonumber(seed or "1") :: number)
local now, due, kept, top, fail, odds = 0, {}, {}, {}, false, 0
local bad = 0
local function check(ok, what) if not ok then bad += 1; if bad < 12 then print("!! WRONG " .. what) end end end
local function copy(v) if type(v) ~= "table" then return v end local o = {}; for k, x in v do o[k] = copy(x) end return o end
local function run(f, ...) local ok, e = coroutine.resume(coroutine.create(f), ...); if not ok then error(e, 0) end end
local function wait(t) local co = coroutine.running(); due[#due + 1] = { at = now + (t or 0.01), f = function() local ok, e = coroutine.resume(co); if not ok then error(e, 0) end end }; coroutine.yield() end
local function pass(t) for _ = 1, math.ceil(t * 20) do now += 0.05; local l = due; due = {}; for _, d in l do if d.at <= now then d.f() else due[#due + 1] = d end end end end
local function may() wait(0.05 + math.random() * 0.4); if fail or math.random() < odds then error("no answer", 0) end end
local store = {
	GetAsync = function(_, k) may(); return copy(kept[k]) end,
	SetAsync = function(_, k, v) may(); kept[k] = copy(v) end,
	UpdateAsync = function(_, k, f)
		may()
		-- (someone else got in first: done over, as the real one does)
		if math.random() < 0.3 then f(copy(kept[k])); wait(0.1) end
		local v = f(copy(kept[k])); if v ~= nil then kept[k] = copy(v) end
		wait(0.1)
	end,
}
local order = { SetAsync = function(_, k, v) may(); top[k] = v end, RemoveAsync = function(_, k) may(); top[k] = nil end,
	GetSortedAsync = function(_, _, n, least) may(); local l = {}; for k, v in top do if v >= least then l[#l + 1] = { key = k, value = v } end end; table.sort(l, function(a, b) return a.value > b.value end); return { GetCurrentPage = function() return l end } end }
local function server()
	local here = {}
	local S = { here = here }
	local task = { spawn = run, wait = wait }
	local function sureOf(f) local ok, v; for i = 1, 3 do ok, v = pcall(f); if ok then break end; if i < 3 then wait(i) end end return ok, v end
	S.C = require("../build/peer/clans")(task, { clock = function() return now end, time = function() return math.floor(now) end }, function() end)({
		task = task, os = { clock = function() return now end, time = function() return math.floor(now) end }, warn = function() end, Players = { GetPlayers = function() return here end },
		store = store, top = order, sureOf = sureOf, filter = function(_, s) wait(0.05); return if string.find(s, "BAD") then "###" else s end })
	function S.join(id) local at = {}; local p = { UserId = id, Name = "p" .. id, Parent = true, SetAttribute = function(_, k, v) at[k] = v end, GetAttribute = function(_, k) return at[k] end }; here[#here + 1] = p; S.C.arrive(p); return p end
	function S.leave(p) table.remove(here, table.find(here, p)); p.Parent = nil; S.C.gone(p) end
	function S.ask(p, ...) local a, o = table.pack(...), {}; run(function() o.t, o.why, o.extra = S.C.ask(p, table.unpack(a, 1, a.n)); o.done = true end); return o end
	function S.now(p, ...) local o = S.ask(p, ...); for _ = 1, 400 do if o.done then break end pass(0.05) end; if not o.done then check(false, "no answer to " .. tostring((...))) end; return o end
	return S
end
local function size(tag) local n, led = 0, 0; local r = kept["c" .. tag]; for _, w in r and r.who or {} do n += 1; if w.lead then led += 1 end end return n, led end
local A, B = server(), server()
local a, b, c, d = A.join(1), A.join(2), B.join(3), B.join(4); pass(3)
local o = A.now(a, "get"); check(o.t.tag == nil and not o.t.bad, "in one from the start")
-- what may be made
for _, q in { { "A", "FINE NAME" }, { "TOOLONG", "FINE NAME" }, { "A-B", "FINE NAME" }, { "AB", "NO" }, { "AB", "BADWORD" }, { "BAD", "FINE NAME" }, { 5, {} } } do o = A.now(a, "create", q[1], q[2]); check(o.why and not o.t.tag, "made with " .. tostring(q[1])) end
o = A.now(a, "create", "ace", " night aces "); check(o.t.tag == "ACE" and o.t.name == "NIGHT ACES" and o.t.lead and #o.t.who == 1, "not made: " .. tostring(o.why)); pass(1)
check(a:GetAttribute("Clan") == "ACE", "no tag on the name")
o = B.now(c, "create", "ACE", "OTHERS"); check(o.why == "THAT TAG IS TAKEN" and not o.t.tag, "the tag taken twice")
o = A.now(a, "create", "TWO", "SECOND ONE"); check(o.why and size("TWO") == 0, "two clans for one")
-- from the list, into it: open, then asked for
pass(16); o = B.now(c, "list"); check(o.extra and o.extra[1] and o.extra[1].tag == "ACE" and o.extra[1].name == "NIGHT ACES" and o.extra[1].n == 1 and o.extra[1].open, "not in the list")
o = B.now(c, "join", "ACE"); check(o.t.tag == "ACE" and not o.t.lead and c:GetAttribute("Clan") == "ACE", "not in: " .. tostring(o.why))
o = B.now(c, "find", "ace"); check(o.extra[1] and o.extra[1].n == 2, "not found")
o = A.now(a, "open", false); check(o.t.open == false, "not shut")
o = B.now(d, "join", "ACE"); check(not o.t.tag and string.find(o.why, "^ASKED"), "walked in: " .. tostring(o.why))
check(d:GetAttribute("Clan") == nil, "the tag before being let in")
o = B.now(d, "join", "ACE"); check(o.why == "YOU HAVE ASKED ALREADY", "asked twice")
-- only its leader's say
for _, w in { "open", "kick", "accept", "refuse", "lead" } do o = B.now(c, w, if w == "open" then true else 1); check(o.why ~= nil and o.t.tag == "ACE", w .. " by someone who doesn't lead") end
check(size("ACE") == 2 and kept.cACE.open == false, "it did something")
pass(10); o = A.now(a, "get"); check(#o.t.asks == 1 and o.t.asks[1].id == 4, "nobody's asking")
o = A.now(a, "accept", 4); check(#o.t.who == 3 and #o.t.asks == 0, "not let in: " .. tostring(o.why))
pass(10); o = B.now(d, "get"); check(o.t.tag == "ACE" and d:GetAttribute("Clan") == "ACE", "let in, and doesn't know")
-- shown out
o = A.now(a, "kick", 4); check(#o.t.who == 2, "not shown out"); pass(10); o = B.now(d, "get"); check(not o.t.tag and d:GetAttribute("Clan") == nil, "shown out, and still has the tag")
-- asks two clans, one lets them in, then the other tries
B.now(d, "join", "ACE"); o = A.now(b, "create", "BEE", "THE BEES"); o = B.now(d, "join", "BEE"); check(o.t.tag == "BEE", "not in the second")
o = A.now(a, "accept", 4); check(o.why and size("ACE") == 2, "in two clans at once")
-- the one who leads goes: the next longest there; the last one: it's free
pass(1); o = A.now(a, "leave"); check(not o.t.tag and a:GetAttribute("Clan") == nil, "still in it"); local n, led = size("ACE"); check(n == 1 and led == 1 and kept.cACE.who["3"].lead, "nobody leads it")
pass(10); o = B.now(c, "get"); check(o.t.lead, "doesn't know they lead"); o = B.now(c, "leave"); check(size("ACE") == 0, "someone left in it"); pass(2); check(top["ACE|NIGHT ACES"] == nil, "still in the list")
o = A.now(a, "create", "ACE", "NEW ACES"); check(o.t.tag == "ACE" and o.t.name == "NEW ACES", "the tag isn't free again: " .. tostring(o.why))
-- kept: out and back in, in the other server
A.leave(a); a = B.join(1); pass(3); check(a:GetAttribute("Clan") == "ACE", "forgotten"); o = B.now(a, "get"); check(o.t.lead, "forgotten who leads")
-- thirty, and no more, at the same moment from both servers
local many = {}
for i = 1, 40 do local S = if i % 2 == 0 then A else B; many[i] = { S = S, p = S.join(100 + i) } end; pass(3)
for _, q in many do q.o = q.S.ask(q.p, "join", "ACE") end; pass(15)
local inn = 0; for _, q in many do if q.o.t.tag then inn += 1 end end
check(size("ACE") == 30 and inn == 29, "how many got in: " .. size("ACE") .. " " .. inn)
for _, q in many do q.S.leave(q.p) end
-- it can't be read: said so, nothing's lost, got over
fail = true; local e = A.join(5); pass(6); o = A.now(e, "get"); check(o.t.bad, "read, somehow"); o = A.now(e, "create", "EEE", "EEEEE"); check(o.why, "made, somehow"); fail = false; pass(20)
o = A.now(e, "get"); check(not o.t.bad, "not got over"); o = A.now(e, "create", "EEE", "EEEEE"); check(o.t.tag == "EEE", "not made after"); fail = true; o = A.now(e, "leave"); check(o.why and o.t.tag == "EEE", "left, somehow"); fail = false; o = A.now(e, "leave"); check(not o.t.tag, "can't leave")
-- anything at all, by twenty in two servers, with one in twelve calls failing
odds = 0.08
local crowd = {}
for i = 1, 20 do local S = if i % 2 == 0 then A else B; crowd[i] = { S = S, id = 200 + i, p = S.join(200 + i) } end; pass(3)
local tags, kinds = { "Q1", "Q2", "Q3" }, { "create", "join", "join", "join", "leave", "open", "kick", "accept", "accept", "refuse", "lead", "get", "list", "find", "nonsense" }
for _ = 1, 1500 do
	local q = crowd[math.random(20)]
	if math.random() < 0.05 then q.S.leave(q.p); q.S = if math.random() < 0.5 then A else B; q.p = q.S.join(q.id)
	else
		local w = kinds[math.random(#kinds)]
		q.S.ask(q.p, w, if w == "create" or w == "join" or w == "find" then tags[math.random(3)] elseif w == "open" then math.random() < 0.5 else 200 + math.random(20), "SOME CLAN")
	end
	pass(math.random() * 0.5)
end
odds = 0; pass(40)
local where = {}
for _, t in tags do
	local r = kept["c" .. t]
	if r then
		local n, led = size(t)
		check(n == 0 and led == 0 or led == 1, t .. ": " .. led .. " lead " .. n)
		for id in r.who do check(not where[id], id .. " in two clans"); where[id] = t end
	end
end
-- everyone's told what's so
for _, q in crowd do local o2 = q.S.now(q.p, "get"); pass(9); o2 = q.S.now(q.p, "get"); check(o2.t.tag == where[tostring(q.id)] and q.p:GetAttribute("Clan") == o2.t.tag, q.id .. " thinks they're in " .. tostring(o2.t.tag) .. ", not " .. tostring(where[tostring(q.id)])) end
local l = 0; for _ in where do l += 1 end
print("clan  " .. l .. " of 20 in one at the end  errors: 0  wrong: " .. bad)
