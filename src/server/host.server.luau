-- What the players can't do between themselves: keeping their settings, going between them in a room, and seeing to it
-- that what one types and others read has been through Roblox's filter. The game itself runs on the players' machines:
-- a room's host's is the one that counts (see src/game/arena_online*.luau and src/runtime/net.luau).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local TextService = game:GetService("TextService")

local net = Instance.new("Folder")
net.Name = "Net"
local function make(class, name) local r = Instance.new(class); r.Name = name; r.Parent = net; return r end
local Load, Save, Filter, Room, Wire = make("RemoteFunction", "Load"), make("RemoteEvent", "Save"), make("RemoteFunction", "Filter"), make("RemoteFunction", "Room"), make("RemoteEvent", "Wire")
local Quick = make("UnreliableRemoteEvent", "Quick")
local Purse, Me, Here = make("RemoteFunction", "Purse"), make("RemoteEvent", "Me"), make("UnreliableRemoteEvent", "Here")
local Shop = require(RS:WaitForChild("Shop")) :: any

local rate: { [Player]: { n: number, b: number, t: number } } = {}
local function tooMuch(player, n)
	local q = rate[player]
	local now = os.clock()
	if not q or now - q.t > 1 then q = { n = 0, b = 0, t = now }; rate[player] = q end
	q.n += 1; q.b += n
	if q.n == 4000 then warn("too much from " .. player.Name); pcall(function() player:Kick("Too many messages") end) end   -- (no game of ours says that much)
	return n > 400000 or q.n > 300 or q.b > 1200000
end
-- So many of a kind of thing at once, and so many a second from then on: more than that isn't done. (What's asked of
-- Roblox's stores most of all: they answer the whole game only so often, and one player could use it all up.)
local spent: { [Player]: { [string]: { n: number, t: number } } } = {}
local function mayDo(player, kind, most, aSecond)
	local mine = spent[player]
	if not mine then mine = {}; spent[player] = mine end
	local now = os.clock()
	local q = mine[kind]
	if not q then q = { n = most, t = now }; mine[kind] = q end
	q.n = math.min(most, q.n + (now - q.t) * aSecond); q.t = now
	if q.n < 1 then return false end
	q.n -= 1
	return true
end
-- (the measuring tools: only for Studio, the players' own machines never get them)
pcall(function() if game:GetService("RunService"):IsStudio() then game:GetService("ServerStorage").Dev:Clone().Parent = RS end end)
local inRoomNow, saidOf   -- (is this player in a room with a match on? see rooms)

------------------------------------------------------------ settings, kept between visits

local store = nil
pcall(function() store = DataStoreService:GetDataStore("arena-settings-1") end)
-- (Roblox may be too busy to answer: asked again, a little later each time)
local function sureOf(f)
	local ok, v
	for i = 1, 3 do
		ok, v = pcall(f)
		if ok then break end
		if i < 3 then task.wait(i) end
	end
	return ok, v
end
local kept: { [Player]: { [string]: string } } = {}
local changed: { [Player]: boolean } = {}
local unread: { [Player]: boolean } = {}
local KEYS = { ["arena.settings"] = 6000, ["arena.name"] = 40, ["arena.skill"] = 40, ["projectz.sound2"] = 200 }   -- what's kept, and how long it can be
local reading: { [Player]: boolean } = {}
Load.OnServerInvoke = function(player)
	while reading[player] do task.wait(0.05) end   -- (asked again meanwhile: read the once)
	if kept[player] then return kept[player] end
	reading[player] = true
	local t = {}
	if store then
		local ok, had = sureOf(function() return store:GetAsync("p" .. player.UserId) end)
		if ok and type(had) == "table" then for k in KEYS do if type(had[k]) == "string" then t[k] = had[k] end end
		elseif not ok then warn("settings not loaded: " .. tostring(had)); unread[player] = true end   -- (and so not saved either, over what may be there)
	end
	if player.Parent ~= nil then kept[player] = t end
	reading[player] = nil
	return t
end
Save.OnServerEvent:Connect(function(player, t)
	if type(t) ~= "table" then return end
	local mine = kept[player]
	if not mine then return end   -- (never loaded: nothing to write over what may be there)
	for k, most in KEYS do
		local v = t[k]
		if type(v) == "string" and #v <= most and v ~= mine[k] and utf8.len(v) then mine[k] = v; changed[player] = true end
	end
end)
------------------------------------------------------------ money, and the skills it's bought

type WalletT = { c: number, was: number, has: { [string]: boolean }, bad: boolean?, new: boolean?, paid: number, at: number,
	g: string?, gave: number?, tell: number?, busy: boolean? }   -- g: the last present they had; gave: one not yet put away; tell: one they've not been told of
local purses = nil
pcall(function() purses = DataStoreService:GetDataStore("arena-wallet-1") end)
local wallets: { [Player]: WalletT } = {}
local opening: { [Player]: boolean } = {}
local FREE = {}
for _, k in Shop.free do FREE[k] = true end
local function told(player, w)   -- (what they have, where the others can see it: a room's host goes by it)
	local l = {}
	for k in w.has do l[#l + 1] = k end
	table.sort(l)
	player:SetAttribute("Skills", table.concat(l, ","))
	return { c = w.c, has = l, bad = w.bad }
end
local putAway
local function wallet(player): WalletT?
	while opening[player] do task.wait(0.05) end
	-- (one that couldn't be read: another go at it now and then)
	local was = wallets[player]
	if was and not (was.bad and os.clock() - was.at > 20) then return was end
	opening[player] = true
	local w: WalletT = { c = Shop.start, was = 0, has = table.clone(FREE), new = true, paid = if was then was.paid else os.clock(), at = os.clock() }
	if purses then
		local ok, had = sureOf(function() return purses:GetAsync("p" .. player.UserId) end)
		if not ok then warn("wallet not loaded: " .. tostring(had)); w.bad = true   -- (so nothing's bought or saved, over what may be there)
		elseif type(had) == "table" and type(had.c) == "number" then
			w.c, w.was, w.new, w.g = had.c, had.c, nil, had.g
			for _, k in if type(had.s) == "table" then had.s else {} do if Shop.price[k] then w.has[k] = true end end
		end
	end
	opening[player] = nil
	if player.Parent == nil then return nil end
	if was and not w.bad then w.c += math.max(0, was.c - Shop.start) end   -- (what they've earned while it couldn't be read)
	local gift = Shop.gift
	if gift and not w.bad and w.g ~= gift.id then w.c += gift.coins; w.g, w.gave, w.tell = gift.id, gift.coins, gift.coins end
	wallets[player] = w
	if w.gave then task.spawn(putAway, player) end
	return w
end
-- put away: what's changed since it was last read, on top of what's there now (another server may have been at it since)
function putAway(player)
	local w = wallets[player]
	if not w or not purses or w.bad then return true end
	while w.busy do task.wait(0.05) end   -- (one at a time, or what's come in would be added twice)
	if w.c == w.was and not w.new then return true end
	w.busy = true
	local wrote, twice = w.c, 0
	local ok, e = pcall(function()
		purses:UpdateAsync("p" .. player.UserId, function(had)
			wrote = w.c   -- (more may come in while this is on its way)
			twice = 0
			local c, l, seen = w.c, {}, {}
			if type(had) == "table" and type(had.c) == "number" then
				if w.gave and had.g == w.g then twice = w.gave end   -- (another server's given it them already)
				c = math.max(0, had.c + (w.c - w.was) - twice)
				for _, k in if type(had.s) == "table" then had.s else {} do if not seen[k] then seen[k] = true; l[#l + 1] = k end end
			end
			for k in w.has do if not seen[k] and not FREE[k] then seen[k] = true; l[#l + 1] = k end end
			return { c = c, s = l, g = w.g }
		end)
	end)
	w.busy = nil
	if ok then w.c -= twice; w.was, w.new, w.gave = wrote - twice, nil, nil else warn("wallet not saved: " .. tostring(e)) end
	return ok
end
local buying: { [Player]: boolean } = {}
Purse.OnServerInvoke = function(player, what, a, b)
	if not mayDo(player, "purse", 20, 3) then return nil, "TOO FAST - WAIT A MOMENT" end
	local w = wallet(player)
	if not w then return nil end
	if what == "buy" then
		local price = if type(a) == "string" then Shop.price[a] else nil
		if not price or w.has[a] then return told(player, w) end
		if w.bad then return told(player, w), "THE SHOP IS CLOSED - COME BACK LATER" end
		if w.c < price then return told(player, w), "NOT ENOUGH COINS" end
		if buying[player] then return told(player, w), "ONE AT A TIME" end
		buying[player] = true
		w.c -= price
		w.has[a] = true
		if not putAway(player) then w.c += price; w.has[a] = nil; buying[player] = nil; return told(player, w), "COULD NOT BUY IT - TRY AGAIN" end
		buying[player] = nil
	elseif what == "earn" then
		-- a: won or not, b: how many they put down. (In a room of someone else's it's the room's host who says so, not they)
		local r = saidOf(player)
		if r then a, b = r.won, r.kills end
		if type(b) ~= "number" or b ~= b then b = 0 end
		local now = os.clock()
		local got = Shop.play + Shop.kill * math.clamp(math.floor(b), 0, 100) + (if a == true then Shop.win else 0)
		if not inRoomNow(player) then got *= Shop.alone end
		got = math.floor(math.min(got, Shop.most, (now - w.paid) * Shop.aSecond))
		if got > 0 then w.paid = now; w.c += got end
		return told(player, w), nil, got
	end
	local tell = w.tell
	w.tell = nil
	return told(player, w), nil, tell
end

------------------------------------------------------------ the lobby: who's in it, and where

-- Each says where they are (8 bytes, the quick way), and what they look like and are doing (now and then, the sure way);
-- fifteen times a second everyone's is put together and sent to whoever's in the lobby.
local spots: { [Player]: { b: buffer?, fresh: boolean, here: boolean } } = {}
local DOING = { lobby = true, rooms = true, room = true, match = true, training = true }
local function arrive(player)
	if spots[player] then return end
	local taken = {}
	for p in spots do taken[p:GetAttribute("Nr") or 0] = true end
	local nr = 1
	while taken[nr] do nr += 1 end
	spots[player] = { b = nil, fresh = false, here = false }
	player:SetAttribute("Nr", nr)
end
-- (what skills are theirs, known from the start: not only once their game asks, or one that never asks would seem to have them all)
local function open(player) task.spawn(function() local w = wallet(player); if w then told(player, w) end end) end
for _, p in Players:GetPlayers() do arrive(p); open(p) end
Players.PlayerAdded:Connect(arrive)
Players.PlayerAdded:Connect(open)
Me.OnServerEvent:Connect(function(player, look, skill, doing)
	if not spots[player] or tooMuch(player, 100) or not mayDo(player, "me", 30, 5) then return end
	if type(look) == "string" and #look <= 90 and not string.find(look, "[^%w:%.%-_]") then player:SetAttribute("Look", look) end
	if type(skill) == "string" and #skill <= 12 and not string.find(skill, "%W") then player:SetAttribute("Skill", skill) end
	if DOING[doing] then
		player:SetAttribute("Doing", doing)
		spots[player].here = doing == "lobby" or doing == "rooms" or doing == "room"
	end
end)
Here.OnServerEvent:Connect(function(player, b)
	local s = spots[player]
	if not s or typeof(b) ~= "buffer" or buffer.len(b) ~= 8 or tooMuch(player, 8) then return end
	s.b, s.fresh = b, true
end)
task.spawn(function()
	while true do
		task.wait(1 / 15)
		local l = {}
		for p, s in spots do if s.fresh and s.b then s.fresh = false; if s.here then l[#l + 1] = p end end end
		for from = 1, #l, 90 do
			local n = math.min(90, #l - from + 1)
			local out = buffer.create(n * 9)
			for i = 0, n - 1 do
				local p = l[from + i]
				buffer.writeu8(out, i * 9, p:GetAttribute("Nr") % 256)
				buffer.copy(out, i * 9 + 1, spots[p].b :: buffer, 0, 8)
			end
			for p, s in spots do if s.here and not (n == 1 and p == l[from]) then Here:FireClient(p, out) end end
		end
	end
end)

local saving = 0   -- (how many are being put away just now)
local function keepAll(player)
	putAway(player)
	if not changed[player] or not store or unread[player] then return end
	changed[player] = nil
	local ok, e = pcall(function() store:SetAsync("p" .. player.UserId, kept[player]) end)
	if not ok then warn("settings not saved: " .. tostring(e)); if kept[player] then changed[player] = true end end   -- (tried again next time round)
end
local function keep(player)
	saving += 1
	local ok, e = pcall(keepAll, player)
	saving -= 1
	if not ok then warn("not saved: " .. tostring(e)) end
end
task.spawn(function() while true do task.wait(90); for _, p in Players:GetPlayers() do task.spawn(keep, p) end end end)
-- (all at once, and waited for: those who've only just left too, or the last one out would lose what they'd earned)
game:BindToClose(function()
	for _, p in Players:GetPlayers() do task.spawn(keep, p) end
	local t = os.clock()
	while saving > 0 and os.clock() - t < 25 do task.wait(0.1) end
end)

------------------------------------------------------------ words others will read

local asked: { [Player]: number } = {}
Filter.OnServerInvoke = function(player, text)
	if type(text) ~= "string" or #text > 40 or os.clock() - (asked[player] or 0) < 0.3 then return nil end
	asked[player] = os.clock()
	local ok, out = pcall(function() return TextService:FilterStringAsync(text, player.UserId):GetNonChatStringForBroadcastAsync() end)
	return if ok then out else nil
end

------------------------------------------------------------ clans (see clans.luau)

local clans
do
	local store, top
	pcall(function() store = DataStoreService:GetDataStore("arena-clans-1"); top = DataStoreService:GetOrderedDataStore("arena-clans-top-1") end)
	-- (in Studio, with the place's stores out of reach: some of its own, till it's stopped, so clans can be tried)
	if not store and game:GetService("RunService"):IsStudio() then
		local had, order = {}, {}
		store = { GetAsync = function(_, k) return had[k] end, UpdateAsync = function(_, k, f) local v = f(had[k]); if v ~= nil then had[k] = v end end }
		top = { SetAsync = function(_, k, v) order[k] = v end, RemoveAsync = function(_, k) order[k] = nil end, GetSortedAsync = function() return { GetCurrentPage = function() local l = {}; for k, v in order do l[#l + 1] = { key = k, value = v } end return l end } end }
	end
	clans = require(game:GetService("ServerScriptService"):WaitForChild("Clans"))({
		task = task, os = os, warn = warn, Players = Players, store = store, top = top, sureOf = sureOf,
		-- (what's typed goes to everyone: it's got to come through Roblox's filter just as it was)
		filter = function(player, text)
			local ok, out = pcall(function() return TextService:FilterStringAsync(text, player.UserId):GetNonChatStringForBroadcastAsync() end)
			return if ok then out else nil
		end,
	})
end
make("RemoteFunction", "Clan").OnServerInvoke = function(player, what, a, b)
	if tooMuch(player, 100) then return nil end
	if what == "get" or what == "list" then return clans.ask(player, what)
	elseif type(what) ~= "string" or not mayDo(player, if what == "find" then "find" else "clan", 8, 0.25) then
		return clans.ask(player, "get"), "TOO FAST - WAIT A MOMENT"
	end
	return clans.ask(player, what, a, b)
end
for _, p in Players:GetPlayers() do clans.arrive(p) end
Players.PlayerAdded:Connect(clans.arrive)

------------------------------------------------------------ rooms

-- Nothing one player's machine says is taken on trust here: who runs a room is known here; what the others say goes to
-- them and to nobody else; what they say goes only to those they've let in; and only they can change how it's listed.
type RoomT = { rid: string, host: Player, props: { [string]: any }, code: string?, who: { [Player]: string }, nr: { Player }, let: { string }, bar: { [number]: number }, said: string?, naming: boolean?, title: string? }
local rooms: { [string]: RoomT } = {}
local inRoom: { [Player]: RoomT } = {}
local results: { [Player]: { won: boolean, kills: number, t: number } } = {}   -- how their last match went, by its host
local MOST = 16
inRoomNow = function(p) local r = inRoom[p]; if not r then return false end; local n = 0; for _ in r.who do n += 1 end; return n > 1 end
local function idOf(p: Player) return "p" .. p.UserId end
-- (a guest's word for how it went isn't asked for: their host's is, which may be a moment on its way)
saidOf = function(p)
	local r = inRoom[p]
	if not r or r.host == p then return nil end
	for _ = 1, 30 do
		local q = results[p]
		if q and os.clock() - q.t < 20 then results[p] = nil; return q end
		if inRoom[p] ~= r then break end
		task.wait(0.1)
	end
	return { won = false, kills = 0 }
end

local listDue = false
local function list()
	local t = {}
	for rid, r in rooms do
		if r.props.t == 1 then continue end   -- (training together: only for those with its code)
		local n = 0
		for _ in r.who do n += 1 end
		t[#t + 1] = { rid = rid, n = n, props = r.props }
	end
	return t
end
local function tellAll()   -- (what's changed in the list, a little later: several changes go as one)
	if listDue then return end
	listDue = true
	task.delay(0.25, function() listDue = false; Wire:FireAllClients("rooms", list()) end)
end
local function runs(r: RoomT, p: Player) r.host = p; r.props.h = idOf(p) end
local function leave(p: Player)
	local r = inRoom[p]
	if not r then return end
	inRoom[p] = nil
	r.who[p] = nil
	local at = table.find(r.nr, p)
	if at then table.remove(r.nr, at) end
	if #r.nr == 0 then rooms[r.rid] = nil
	else
		-- the host's gone: the first of those they'd let in runs it now
		local heir = nil
		if r.host == p then
			for _, id in r.let do for q, qid in r.who do if qid == id then heir = q end end if heir then break end end
			if heir then runs(r, heir)
			else   -- (nobody was in it yet, only at the door)
				rooms[r.rid] = nil
				for _, q in r.nr do inRoom[q] = nil end
			end
		end
		for q in r.who do Wire:FireClient(q, "leave", idOf(p), if heir then idOf(heir) else nil) end
	end
	tellAll()
end
-- a room's own words for the list, checked
local PROPS = { n = "string", m = "string", mp = "string", s = "number", mx = "number", w = "number", p = "number", l = "number", md = "number", c = "string", t = "number" }
local function props(r: RoomT, t, by: Player)
	if type(t) ~= "table" then return end
	for k, kind in PROPS do
		local v = t[k]
		if type(v) ~= kind then continue end
		if k == "n" then   -- (its name, which everyone reads: through the filter here too, whatever the player's screen did)
			if #v > 60 or not utf8.len(v) then continue end
			r.title = v
			if not r.naming then
				r.naming = true
				task.spawn(function()
					while r.title and rooms[r.rid] == r do
						local want = r.title
						r.title = nil
						if want ~= r.said then
							local ok, out = pcall(function() return TextService:FilterStringAsync(want, by.UserId):GetNonChatStringForBroadcastAsync() end)
							r.said, r.props.n = want, if ok then out else "ROOM"
							tellAll()
						end
						if r.title then task.wait(1) end
					end
					r.naming = false
				end)
			end
		elseif k == "c" then if #v <= 8 and not string.find(v, "%W") then r.code = if v ~= "" then v else nil end
		elseif kind == "string" then if #v <= 20 and not string.find(v, "[^%w_]") then r.props[k] = v end
		elseif v == v and math.abs(v) < 1e15 then r.props[k] = if k == "md" then v else math.clamp(math.floor(v), 0, 99) end
	end
end
Room.OnServerInvoke = function(player, what, rid, more)
	if tooMuch(player, 50) then return false, "too fast" end
	if what == "list" then return list() end
	if type(rid) ~= "string" or #rid > 80 then return false, "bad room" end
	if what == "code" then   -- (which room has this code? Only so many goes at it: or they could all be tried)
		if not mayDo(player, "code", 8, 0.1) then return false, "too fast" end
		for id, r in rooms do if r.code and r.code == rid and r.props.t == 1 then return { rid = id, props = r.props, n = #r.nr } end end
		return nil
	end
	if not mayDo(player, "room", 15, 1) then return false, "too fast" end
	leave(player)
	if what == "create" then
		-- (its name's their own: nobody can take someone else's)
		local kind, id = string.match(rid, "^(%l+)%-(p%d+)%-%w+$")
		if not (kind == "game" or kind == "train") or id ~= idOf(player) then return false, "bad room" end
		if rooms[rid] then return false, "there already" end
		local r: RoomT = { rid = rid, host = player, props = { h = idOf(player) }, who = { [player] = idOf(player) }, nr = { player }, let = {}, bar = {} }
		rooms[rid] = r
		inRoom[player] = r
		props(r, more, player)
		if kind == "train" then r.props.t = 1 end
		tellAll()
		return true, {}
	elseif what == "join" then
		local r = rooms[rid]
		if not r then return false, "no such room" end
		if (r.bar[player.UserId] or 0) > os.clock() then return false, "barred" end
		local others = {}
		for q, id in r.who do others[#others + 1] = id end
		if #others >= MOST then return false, "full" end
		for q in r.who do Wire:FireClient(q, "join", idOf(player)) end
		r.who[player] = idOf(player)
		r.nr[#r.nr + 1] = player
		inRoom[player] = r
		tellAll()
		return true, others
	end
	return false, "what?"
end
local function inside(r: RoomT, id): Player?
	if type(id) == "string" then for p, q in r.who do if q == id then return p end end end
	return nil
end
-- controls, to the room's host
Quick.OnServerEvent:Connect(function(player, b)
	local r = inRoom[player]
	if not r or r.host == player or typeof(b) ~= "buffer" or buffer.len(b) > 1000 or tooMuch(player, buffer.len(b)) then return end
	Quick:FireClient(r.host, b, idOf(player))
end)
Wire.OnServerEvent:Connect(function(player, what, a, b, c)
	local r = inRoom[player]
	if not r or tooMuch(player, if typeof(b) == "buffer" then buffer.len(b) else 50) then return end
	local host = r.host == player
	if what == "msg" then
		-- a: what kind (1 a message, 2 the state of the game, 3 controls), b: the message, c: who for (nobody: everyone)
		if typeof(b) ~= "buffer" then return end
		local from = idOf(player)
		if not host then
			if (a == 1 or a == 3) and buffer.len(b) <= 20000 then Wire:FireClient(r.host, "msg", a, b, from) end
			return
		end
		if a ~= 1 and a ~= 2 then return end
		local want = {}
		if type(c) == "table" then for i = 1, math.min(#c, MOST) do if type(c[i]) == "string" then want[c[i]] = true end end
		else for _, id in r.let do want[id] = true end end   -- (not to those still at the door: it's not for them to hear)
		for p, id in r.who do if want[id] and p ~= player then Wire:FireClient(p, "msg", a, b, from) end end
	elseif what == "leave" then leave(player)
	elseif not host then return
	elseif what == "props" then props(r, a, player); tellAll()
	elseif what == "in" then   -- (who's been let in, in the order they came)
		if type(a) ~= "table" then return end
		local l = {}
		for i = 1, math.min(#a, MOST * 2) do if type(a[i]) == "string" and #a[i] < 24 then l[#l + 1] = a[i] end end
		r.let = l
	elseif what == "host" then   -- (someone else made host)
		local p = inside(r, a)
		if p and p ~= player and table.find(r.let, a) then runs(r, p); tellAll() end
	elseif what == "bar" then   -- (thrown out: out, whatever their own machine makes of it)
		local p = inside(r, a)
		if p and p ~= player then r.bar[p.UserId] = if b == true then math.huge else os.clock() + 60; leave(p) end
	elseif what == "went" then   -- (a match over: how it went for each of them)
		if type(a) ~= "table" or not mayDo(player, "went", 3, 0.1) then return end
		for i = 1, math.min(#a, MOST) do
			local q = a[i]
			local p = type(q) == "table" and table.find(r.let, q.id) and inside(r, q.id)
			if p and p ~= player and type(q.kills) == "number" and q.kills == q.kills then results[p] = { won = q.won == true, kills = math.clamp(q.kills, 0, 100), t = os.clock() } end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p)
	leave(p)
	spots[p] = nil
	clans.gone(p)
	keep(p)
	wallets[p], buying[p] = nil, nil
	kept[p], changed[p], unread[p], asked[p], rate[p] = nil, nil, nil, nil, nil
	spent[p], results[p] = nil, nil
end)
net.Parent = RS
