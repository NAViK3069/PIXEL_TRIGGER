-- The clans' side of the wire here: what clan we're in, who's in it, the others there are. (See src/server/clans.luau.)
-- Gives the game (tools/js/arena/clan.js) hostClan.
return function(net, me, Players)
	return function(JS, G)
		local Clan = net:WaitForChild("Clan")
		local C = { ready = false, bad = false, busy = false, note = "", noteAt = -99, good = false, mine = nil, list = JS.arr({ length = 0 }), found = nil, at = -99 }
		local function arr(l) local t = { length = #l }; for i, v in l do t[i - 1] = v end; return JS.arr(t) end
		-- (a name in the game's letters)
		local function lettered(s) return string.sub(string.gsub(string.upper(tostring(s)), "[^A-Z0-9 '_-]", "-"), 1, 14) end
		local function men(l) for _, w in l do w.name = lettered(w.name); w.me = w.id == me.UserId end; return arr(l) end
		local function take(t)
			if type(t) ~= "table" then return end
			C.ready, C.bad, C.at = true, t.bad == true, JS.clock()
			if t.bad then return end
			if t.tag then t.who, t.asks = men(t.who), men(t.asks); C.mine = t else C.mine = nil end
		end
		local function ask(quiet, what, a, b)
			if C.busy then return end
			C.busy = true
			task.spawn(function()
				local had = C.mine
				local ok, t, why, extra = pcall(function() return Clan:InvokeServer(what, a, b) end)
				C.busy = false
				if ok then take(t) elseif not quiet then why = "NO ANSWER - TRY AGAIN" end
				if type(extra) == "table" then if what == "list" then C.list = arr(extra) elseif what == "find" then C.found = arr(extra) end end
				local good = false
				if not why and C.mine and not had then why, good = "YOU ARE IN " .. C.mine.name, true end
				if why and not quiet then C.note, C.noteAt, C.good = why, JS.clock(), good or string.sub(why, 1, 5) == "ASKED" end
			end)
		end
		function C.ask(_, what, a, b) ask(false, what, a, b) end
		-- (the page is up: asked again now and then, someone may have come or gone)
		local listAt = -99
		function C.watch()
			if C.busy then return end
			local now = JS.clock()
			if now - C.at > 10 then ask(true, "get")
			elseif C.ready and not C.bad and not C.mine and now - listAt > 20 then listAt = now; ask(true, "list") end
		end
		function C.fresh() C.at, listAt, C.found = -99, -99, nil end
		-- someone's tag, by the id rooms know them by, or their number: "" for none
		local tags, tagsAt = {}, -99
		function C.tag(_, id)
			local now = JS.clock()
			if now - tagsAt > 0.5 then
				tagsAt = now
				table.clear(tags)
				for _, p in Players:GetPlayers() do
					local t = p:GetAttribute("Clan")
					if type(t) == "string" then t = "[" .. t .. "] "; tags[p.UserId] = t; tags["p" .. p.UserId] = t; if p == me then tags.me = t end end
				end
			end
			return id ~= nil and tags[id] or ""
		end
		G.hostClan = C
	end
end
