-- Clans: made, joined, left, run by whoever leads them. (See host.server.luau, which hands it what it needs.)
--   "c" .. TAG  = { tag, name, made, open, who = { [id] = { n = name, at = since when, lead = true? } }, asks = { [id] = { n, at } } }
--   "u" .. id   = { tag }     which clan to look in. The clan's own list is what counts: one that hasn't got them, they're not in
--   and in a store kept in order, TAG .. "|" .. NAME = how many are in it, times two, and one if anyone may walk in: the list
-- What's changed is changed in the clan's own record, in one go (UpdateAsync), and whether it may be is decided in there:
-- two servers at it at the same moment can't both have their way.
local MOST, ASKS, SHOWN = 30, 20, 30
return function(o)   -- { task, os, warn, Players, store, top, sureOf, filter(player, text) -> the text as others may see it, or nil }
	local task, os, warn, Players, store, top = o.task, o.os, o.warn, o.Players, o.store, o.top
	local C = {}
	type Mine = { tag: string?, rec: any, at: number, bad: boolean? }
	local mine: { [Player]: Mine } = {}
	local busy: { [Player]: boolean }, loading: { [Player]: boolean } = {}, {}
	local function idOf(p) return tostring(p.UserId) end
	local function count(rec) local n = 0; if rec and rec.who then for _ in rec.who do n += 1 end end; return n end
	local function set(p, tag, rec, bad)
		if p.Parent == nil then return end
		mine[p] = { tag = tag, rec = rec, at = os.clock(), bad = bad }
		if not bad and p:GetAttribute("Clan") ~= tag then p:SetAttribute("Clan", tag) end   -- (for all to see: names are shown with it)
	end
	-- a clan's record as it now is: everyone here who's in it, or was
	local function apply(tag, rec)
		for _, p in Players:GetPlayers() do
			local m = mine[p]
			if rec and rec.who and rec.who[idOf(p)] then set(p, tag, rec)
			elseif m and m.tag == tag then set(p, nil, nil) end
		end
	end
	-- (as it is this moment, not as it was a few seconds ago, which is what GetAsync may say)
	local function fresh(k) local v; local ok = o.sureOf(function() store:UpdateAsync(k, function(had) v = had; return nil end) end); return ok, v end
	-- where to look for someone from now on; and where it was before. (Never taken back: pointed at a clan that hasn't got
	-- them, they're in none. Taking it back could undo a leader's letting them in at that very moment.)
	local function pointTo(id, tag)
		local was
		local ok = o.sureOf(function() store:UpdateAsync("u" .. id, function(had) was = if type(had) == "table" and type(had.tag) == "string" then had.tag else nil; return { tag = tag } end) end)
		return ok, was
	end
	local listed, listedAt, listing = {}, -99, false
	local function index(rec)
		if not top or not rec then return end
		task.spawn(function()
			local k, n = rec.tag .. "|" .. rec.name, count(rec)
			local ok, e = pcall(function() if n > 0 then top:SetAsync(k, n * 2 + (if rec.open then 1 else 0)) else top:RemoveAsync(k) end end)
			if not ok then warn("clan not listed: " .. tostring(e)) end
			listedAt = -99
		end)
	end
	-- change a clan's record: f(rec) changes it in place and returns true, or nothing (and why not)
	local function change(tag, f)
		local why, out
		local ok, e = pcall(function()
			store:UpdateAsync("c" .. tag, function(had)
				why, out = nil, nil
				local rec = if type(had) == "table" and type(had.who) == "table" then had else nil
				local yes, no = f(rec)
				if not yes then why = no or "NOT NOW"; return nil end
				out = if type(yes) == "table" then yes else rec
				return out
			end)
		end)
		if not ok then warn("clan not changed: " .. tostring(e)); return nil, "COULD NOT DO THAT - TRY AGAIN" end
		if why then return nil, why end
		apply(tag, out)
		index(out)
		return out
	end
	local people
	-- someone out of a clan: the one who led it: whoever's been in it longest, next. Nobody left: the tag's free again
	local function out(rec, id)
		local led = rec.who[id] and rec.who[id].lead
		rec.who[id] = nil
		if led then local l = people(rec.who); if l[1] then rec.who[string.format("%.0f", l[1].id)].lead = true end end
		if count(rec) == 0 then rec.asks = {} end
		return true
	end
	-- someone into a clan, by f. Two servers may be putting them in two at the same moment (they make one as a leader
	-- elsewhere lets them in): where they were last pointed is where they are, and whoever did the other undoes it
	local function into(id, tag, f)
		local ok, was = pointTo(id, tag)
		if not ok then return "COULD NOT DO THAT - TRY AGAIN" end
		if was and was ~= tag then
			local ok2, rec = fresh("c" .. was)
			if not ok2 or type(rec) == "table" and type(rec.who) == "table" and rec.who[id] then pointTo(id, was); return if ok2 then "ALREADY IN ANOTHER CLAN" else "COULD NOT DO THAT - TRY AGAIN" end
		end
		local rec, why = change(tag, f)
		if rec and rec.who[id] then
			local ok2, at = fresh("u" .. id)
			if ok2 and type(at) == "table" and at.tag ~= tag then change(tag, function(r) return if r and r.who[id] then out(r, id) else nil end); return "ALREADY IN ANOTHER CLAN" end
		end
		return why
	end
	-- which clan someone's in, read anew if it's been a while
	local function look(p, old)
		local m = mine[p]
		if m and os.clock() - m.at < (if m.bad then 15 else old) then return m end
		local tag = m and m.tag
		if not tag then
			local ok, had = o.sureOf(function() return store:GetAsync("u" .. idOf(p)) end)
			if not ok then warn("clan not loaded: " .. tostring(had)); set(p, nil, nil, true); return mine[p] end
			tag = if type(had) == "table" and type(had.tag) == "string" then had.tag else nil
			if not tag then set(p, nil, nil); return mine[p] end
		end
		local ok, rec = o.sureOf(function() return store:GetAsync("c" .. tag) end)
		if not ok then warn("clan not loaded: " .. tostring(rec)); if m and m.tag then m.at = os.clock() else set(p, nil, nil, true) end; return mine[p] end
		if type(rec) == "table" and type(rec.who) == "table" and rec.who[idOf(p)] then set(p, tag, rec) else set(p, nil, nil) end
		return mine[p]
	end
	function people(t)
		local l = {}
		for id, w in t or {} do l[#l + 1] = { id = tonumber(id), name = w.n, at = w.at or 0, lead = w.lead == true } end
		table.sort(l, function(a, b) if a.lead ~= b.lead then return a.lead end; if a.at ~= b.at then return a.at < b.at end; return a.id < b.id end)
		return l
	end
	local function told(p)
		local m = mine[p]
		if not m or m.bad then return { bad = true } end
		local rec = m.rec
		if not rec then return {} end
		local me = rec.who[idOf(p)]
		local here = {}
		for _, q in Players:GetPlayers() do here[q.UserId] = true end
		local who = people(rec.who)
		for _, w in who do w.here = here[w.id] == true; w.at = nil end
		return { tag = rec.tag, name = rec.name, open = rec.open == true, lead = me and me.lead == true, who = who, asks = if me and me.lead then people(rec.asks) else {}, most = MOST }
	end
	local function clean(s, least, most, bad)
		if type(s) ~= "string" then return nil end
		s = string.upper(string.gsub(string.gsub(s, "^%s+", ""), "%s+$", ""))
		if #s < least or #s > most or string.find(s, bad) then return nil end
		return s
	end
	local function leads(rec, p) local w = rec and rec.who[idOf(p)]; return w and w.lead end
	local DO = {}
	function DO.create(p, tag, name)
		tag, name = clean(tag, 2, 4, "[^A-Z0-9]"), clean(name, 3, 16, "[^A-Z0-9 '-]")
		if not tag then return "A TAG IS 2 TO 4 LETTERS" end
		if not name then return "A NAME IS 3 TO 16 LETTERS" end
		if mine[p].tag then return "LEAVE YOUR CLAN FIRST" end
		if o.filter(p, tag) ~= tag or o.filter(p, name) ~= name then return "ROBLOX DOES NOT ALLOW THAT NAME" end
		local id = idOf(p)
		return into(id, tag, function(rec)
			if rec and count(rec) > 0 then return nil, "THAT TAG IS TAKEN" end
			return { tag = tag, name = name, made = os.time(), open = true, who = { [id] = { n = p.Name, at = os.time(), lead = true } }, asks = {} }
		end)
	end
	function DO.join(p, tag)
		tag = clean(tag, 2, 4, "[^A-Z0-9]")
		if not tag then return "NO SUCH CLAN" end
		if mine[p].tag then return "LEAVE YOUR CLAN FIRST" end
		local id, asked = idOf(p), false
		local why = into(id, tag, function(rec)
			asked = false
			if not rec or count(rec) == 0 then return nil, "THAT CLAN IS GONE" end
			if rec.who[id] then return true end
			if count(rec) >= MOST then return nil, "THAT CLAN IS FULL" end
			rec.asks = rec.asks or {}
			if rec.open then rec.who[id], rec.asks[id] = { n = p.Name, at = os.time() }, nil return true end
			asked = true
			if rec.asks[id] then return nil, "YOU HAVE ASKED ALREADY" end
			local n = 0
			for _ in rec.asks do n += 1 end
			if n >= ASKS then return nil, "TOO MANY ARE ASKING - TRY LATER" end
			rec.asks[id] = { n = p.Name, at = os.time() }
			return true
		end)
		return why or (if asked then "ASKED - THEIR LEADER WILL ANSWER" else nil)
	end
	function DO.leave(p)
		local tag, id = mine[p].tag, idOf(p)
		if not tag then return nil end
		local _, why = change(tag, function(rec)
			if not rec or not rec.who[id] then return nil, "gone" end
			return out(rec, id)
		end)
		if why == "gone" then set(p, nil, nil); why = nil end
		return why
	end
	-- what only its leader does
	local function lead(f)
		return function(p, a)
			local tag = mine[p].tag
			if not tag then return "YOU ARE NOT IN A CLAN" end
			local _, why = change(tag, function(rec)
				if not leads(rec, p) then return nil, "ONLY ITS LEADER CAN DO THAT" end
				return f(rec, p, a)
			end)
			return why, tag
		end
	end
	local function other(a, p) return if type(a) == "number" and a == a and a ~= p.UserId then string.format("%.0f", a) else nil end
	DO.open = lead(function(rec, _, a) rec.open = a == true; return true end)
	DO.lead = lead(function(rec, p, a)
		local id = other(a, p)
		if not id or not rec.who[id] then return nil, "NOT IN THE CLAN ANY MORE" end
		rec.who[idOf(p)].lead, rec.who[id].lead = nil, true
		return true
	end)
	DO.refuse = lead(function(rec, p, a) local id = other(a, p); if id and rec.asks then rec.asks[id] = nil end; return true end)
	DO.kick = lead(function(rec, p, a)
		local id = other(a, p)
		if not id or not rec.who[id] then return nil, "NOT IN THE CLAN ANY MORE" end
		rec.who[id] = nil
		return true
	end)
	function DO.accept(p, a)
		local id, tag = other(a, p), mine[p].tag
		if not id or not tag then return "THEY ARE NOT ASKING ANY MORE" end
		if not leads(mine[p].rec, p) then return "ONLY ITS LEADER CAN DO THAT" end
		if not (mine[p].rec.asks and mine[p].rec.asks[id]) then return "THEY ARE NOT ASKING ANY MORE" end
		local why = into(id, tag, function(rec)
			if not leads(rec, p) then return nil, "ONLY ITS LEADER CAN DO THAT" end
			local ask = rec.asks and rec.asks[id]
			if not ask then return nil, "THEY ARE NOT ASKING ANY MORE" end
			if count(rec) >= MOST then return nil, "THE CLAN IS FULL" end
			rec.asks[id], rec.who[id] = nil, { n = ask.n, at = os.time() }
			return true
		end)
		if why == "ALREADY IN ANOTHER CLAN" then DO.refuse(p, a); return "THEY ARE IN ANOTHER CLAN NOW" end
		return why
	end
	-- the biggest ones
	local function list()
		if top and not listing and os.clock() - listedAt > 15 then
			listing = true
			local ok, e = pcall(function()
				local l = {}
				for _, q in top:GetSortedAsync(false, SHOWN, 2):GetCurrentPage() do
					local tag, name = string.match(q.key, "^(%w+)|(.+)$")
					if tag then l[#l + 1] = { tag = tag, name = name, n = math.floor(q.value / 2), open = q.value % 2 == 1 } end
				end
				listed = l
			end)
			if not ok then warn("clans not listed: " .. tostring(e)) end
			listedAt = os.clock()
			listing = false
		end
		return listed
	end
	-- asked by a player: what they want done, and it's answered with how things are now, and why not
	function C.ask(p, what, a, b)
		if not store then return { bad = true }, "NO CLANS TODAY" end
		while loading[p] do task.wait(0.05) end
		if busy[p] then return told(p), "ONE AT A TIME" end
		busy[p] = true
		local why, extra
		local ok, e = pcall(function()
			-- (into one: only once it's sure they're in none, a leader elsewhere may have just let them in)
			local m = look(p, if what == "create" or what == "join" then 0 elseif DO[what] then 1e9 else 8)
			if not m then return end
			if what == "list" then extra = list()
			elseif what == "find" then
				local tag = clean(a, 2, 4, "[^A-Z0-9]")
				local ok2, rec = o.sureOf(function() return if tag then store:GetAsync("c" .. tag) else nil end)
				extra = {}
				if ok2 and type(rec) == "table" and count(rec) > 0 then extra[1] = { tag = rec.tag, name = rec.name, n = count(rec), open = rec.open == true }
				else why = if ok2 then "NO CLAN HAS THAT TAG" else "COULD NOT DO THAT - TRY AGAIN" end
			elseif type(what) == "string" and DO[what] then
				if m.bad then why = "CLANS CANNOT BE READ NOW - TRY LATER" return end
				why = DO[what](p, a, b)
			end
		end)
		busy[p] = nil
		if not ok then warn("clan: " .. tostring(e)); why = "COULD NOT DO THAT - TRY AGAIN" end
		return told(p), why, extra
	end
	function C.arrive(p) if store then loading[p] = true; task.spawn(function() pcall(look, p, 8); loading[p] = nil end) end end
	function C.gone(p) mine[p], busy[p], loading[p] = nil, nil, nil end
	return C
end
