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
	return n > 400000 or q.n > 300 or q.b > 1200000
end
local inRoomNow   -- (is this player in a room with a match on? see rooms)

------------------------------------------------------------ settings, kept between visits

local store = nil
pcall(function() store = DataStoreService:GetDataStore("arena-settings-1") end)
local kept: { [Player]: { [string]: string } } = {}
local changed: { [Player]: boolean } = {}
local unread: { [Player]: boolean } = {}
local KEYS = { ["arena.settings"] = 6000, ["arena.name"] = 40, ["arena.skill"] = 40, ["projectz.sound2"] = 200 }   -- what's kept, and how long it can be
Load.OnServerInvoke = function(player)
	if kept[player] then return kept[player] end
	local t = {}
	if store then
		local ok, had = pcall(function() return store:GetAsync("p" .. player.UserId) end)
		if ok and type(had) == "table" then for k in KEYS do if type(had[k]) == "string" then t[k] = had[k] end end
		elseif not ok then warn("settings not loaded: " .. tostring(had)); unread[player] = true end   -- (and so not saved either, over what may be there)
	end
	kept[player] = t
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

type WalletT = { c: number, was: number, has: { [string]: boolean }, bad: boolean?, new: boolean?, paid: number,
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
	return { c = w.c, has = l }
end
local putAway
local function wallet(player): WalletT?
	while opening[player] do task.wait(0.05) end
	if wallets[player] then return wallets[player] end
	opening[player] = true
	local w: WalletT = { c = Shop.start, was = 0, has = table.clone(FREE), new = true, paid = os.clock() }
	if purses then
		local ok, had = pcall(function() return purses:GetAsync("p" .. player.UserId) end)
		if not ok then warn("wallet not loaded: " .. tostring(had)); w.bad = true   -- (so nothing's bought or saved, over what may be there)
		elseif type(had) == "table" and type(had.c) == "number" then
			w.c, w.was, w.new, w.g = had.c, had.c, nil, had.g
			for _, k in if type(had.s) == "table" then had.s else {} do if Shop.price[k] then w.has[k] = true end end
		end
	end
	opening[player] = nil
	if player.Parent == nil then return nil end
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
		-- a: won or not, b: how many they put down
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
for _, p in Players:GetPlayers() do arrive(p) end
Players.PlayerAdded:Connect(arrive)
Me.OnServerEvent:Connect(function(player, look, skill, doing)
	if not spots[player] or tooMuch(player, 100) then return end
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

local function keep(player)
	putAway(player)
	if not changed[player] or not store or unread[player] then return end
	changed[player] = nil
	local ok, e = pcall(function() store:SetAsync("p" .. player.UserId, kept[player]) end)
	if not ok then warn("settings not saved: " .. tostring(e)); if kept[player] then changed[player] = true end end   -- (tried again next time round)
end
task.spawn(function() while true do task.wait(90); for _, p in Players:GetPlayers() do task.spawn(keep, p) end end end)
game:BindToClose(function() for _, p in Players:GetPlayers() do keep(p) end end)

------------------------------------------------------------ words others will read

local asked: { [Player]: number } = {}
Filter.OnServerInvoke = function(player, text)
	if type(text) ~= "string" or #text > 40 or os.clock() - (asked[player] or 0) < 0.3 then return nil end
	asked[player] = os.clock()
	local ok, out = pcall(function() return TextService:FilterStringAsync(text, player.UserId):GetNonChatStringForBroadcastAsync() end)
	return if ok then out else nil
end

------------------------------------------------------------ rooms

type RoomT = { rid: string, host: string, props: { [string]: any }, made: number, who: { [Player]: string } }
local rooms: { [string]: RoomT } = {}
local inRoom: { [Player]: RoomT } = {}
local MOST = 16
inRoomNow = function(p) local r = inRoom[p]; if not r then return false end; local n = 0; for _ in r.who do n += 1 end; return n > 1 end
local function idOf(p: Player) return "p" .. p.UserId end

local listDue = false
local function list()
	local t = {}
	for rid, r in rooms do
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
local function leave(p: Player)
	local r = inRoom[p]
	if not r then return end
	inRoom[p] = nil
	r.who[p] = nil
	if next(r.who) == nil then rooms[r.rid] = nil else for q in r.who do Wire:FireClient(q, "leave", idOf(p)) end end
	tellAll()
end
-- a room's own words for the list, checked
local PROPS = { n = "string", m = "string", mp = "string", s = "number", mx = "number", w = "number", p = "number", l = "number", md = "number", h = "string", c = "string", t = "number" }
local function props(r: RoomT, t, by: Player)
	if type(t) ~= "table" then return end
	for k, kind in PROPS do
		local v = t[k]
		if type(v) == kind and (kind ~= "string" or #v <= 60) and v == v then
			if k == "n" then   -- (its name, which everyone reads: through the filter here too, whatever the player's screen did)
				task.spawn(function()
					local ok, out = pcall(function() return TextService:FilterStringAsync(v, by.UserId):GetNonChatStringForBroadcastAsync() end)
					r.props.n = if ok then out else "ROOM"
					tellAll()
				end)
			else r.props[k] = v end
		end
	end
end
Room.OnServerInvoke = function(player, what, rid, more)
	if what == "list" then return list() end
	if type(rid) ~= "string" or #rid > 80 then return false, "bad room" end
	leave(player)
	if what == "create" then
		if rooms[rid] then return false, "there already" end
		local r: RoomT = { rid = rid, host = idOf(player), props = { h = idOf(player) }, made = os.time(), who = { [player] = idOf(player) } }
		props(r, more, player)
		rooms[rid] = r
		inRoom[player] = r
		tellAll()
		return true, {}
	elseif what == "join" then
		local r = rooms[rid]
		if not r then return false, "no such room" end
		local others = {}
		for q, id in r.who do others[#others + 1] = id end
		if #others >= MOST then return false, "full" end
		for q in r.who do Wire:FireClient(q, "join", idOf(player)) end
		r.who[player] = idOf(player)
		inRoom[player] = r
		tellAll()
		return true, others
	end
	return false, "what?"
end
-- controls, to the room's host
Quick.OnServerEvent:Connect(function(player, b, to)
	local r = inRoom[player]
	if not r or typeof(b) ~= "buffer" or type(to) ~= "string" or tooMuch(player, buffer.len(b)) then return end
	for p, id in r.who do if id == to and p ~= player then Quick:FireClient(p, b, idOf(player)) end end
end)
Wire.OnServerEvent:Connect(function(player, what, a, b, c)
	local r = inRoom[player]
	if not r then return end
	if what == "msg" then
		-- a: what kind (1 a message, 2 the state of the game, 3 controls), b: the message, c: who for (nobody: everyone)
		if type(a) ~= "number" or typeof(b) ~= "buffer" then return end
		if tooMuch(player, buffer.len(b)) then return end
		local from = idOf(player)
		if type(c) == "table" then
			local want = {}
			for i, id in c do if i <= MOST then want[id] = true end end
			for p, id in r.who do if want[id] and p ~= player then Wire:FireClient(p, "msg", a, b, from) end end
		else for p in r.who do if p ~= player then Wire:FireClient(p, "msg", a, b, from) end end end
	elseif what == "props" then props(r, a, player); tellAll()
	elseif what == "leave" then leave(player) end
end)
Players.PlayerRemoving:Connect(function(p)
	leave(p)
	spots[p] = nil
	keep(p)
	wallets[p], buying[p] = nil, nil
	kept[p], changed[p], unread[p], asked[p], rate[p] = nil, nil, nil, nil, nil
end)
net.Parent = RS
