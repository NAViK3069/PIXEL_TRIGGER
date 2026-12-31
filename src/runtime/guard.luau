-- What comes from another player's machine, looked over before the game goes by it: it may not be our game that said it.
-- Gives the game (tools/patches-guard.js) hostGuard. (What the server sees to is in src/server/host.server.luau.)
--   WORDS: every word the game itself has to say (src/runtime/words.luau, made by tools/build.js)
return function(WORDS)
	local known = {}
	for w in string.gmatch(WORDS, "%S+") do known[w] = true end
	return function(JS, G)
		local H = {}
		local clock = JS.clock
		-- Words to be shown, from the host: only such as the game has, numbers, and the names of who's here. (Anything typed
		-- by one player and read by another must have been through Roblox's filter, and this way in hasn't.)
		local function fine(s)
			if #s > 90 or string.find(s, "[^\32-\126]") then return false end
			local t = string.upper(s)
			for _, n in G.hostHere.names() do
				if #n > 0 then
					local i, j = string.find(t, n, 1, true)
					while i do t = string.sub(t, 1, i - 1) .. " " .. string.sub(t, j + 1); i, j = string.find(t, n, i, true) end
				end
			end
			local ones = 0
			for w in string.gmatch(t, "%w+") do
				if string.find(w, "^%d+$") then if #w > 7 then return false end
				elseif not known[w] then return false end
				if #w == 1 and string.find(w, "%a") then ones += 1; if ones > 2 then return false end else ones = 0 end
			end
			return true
		end
		local seen, many = {}, 0
		function H.text(_, s)
			if type(s) == "number" then return s end
			if type(s) ~= "string" then return "" end
			local ok = seen[s]
			if ok == nil then
				if many > 500 then table.clear(seen); many = 0 end
				ok = fine(s); seen[s] = ok; many += 1
			end
			return if ok then s else ""
		end
		-- a player's name is what Roblox says it is; anyone else's (a bot's), one of the game's
		function H.name(_, id, said)
			local n = type(id) == "string" and G.hostHere.name(nil, id)
			if n then return n end
			n = H.text(nil, said)
			return if type(n) == "string" and n ~= "" then n else "PLAYER"
		end
		function H.skin(_, s) return if type(s) == "string" and #s <= 90 and not string.find(s, "[^%w:%.%-_]") then s else nil end

		------------------------------------------------------------ (a player) what the host says
		local function array(v) return if JS.isArray(v) then v else JS.arr({ length = 0 }) end
		local function plain(v) local t = type(v); return t == "number" or t == "boolean" or t == "string" and #v <= 40 and not string.find(v, "[^%w_%-%. ]") end
		local function settings(s)
			local out = {}
			if type(s) == "table" then for k, v in s do
				if type(k) ~= "string" or #k > 24 or string.find(k, "[^%w_]") then continue end
				if plain(v) then out[k] = v
				elseif type(v) == "table" and JS.isArray(v) and v.length <= 100 then
					local ok = true
					for i = 0, v.length - 1 do if not plain(v[i]) then ok = false end end
					if ok then out[k] = v end
				end
			end end
			return out
		end
		local function members(l)
			local out = JS.arr({ length = 0 })
			l = array(l)
			for i = 0, math.min(l.length, 32) - 1 do
				local m = l[i]
				if type(m) == "table" and type(m.id) == "string" then m.name = H.name(nil, m.id, m.name); m.skin = H.skin(nil, m.skin); out[out.length] = m; out.length += 1 end
			end
			return out
		end
		local function slots(l)
			local out = JS.arr({ length = 0 })
			l = array(l)
			for i = 0, math.min(l.length, 16) - 1 do local x = l[i]; if type(x) == "table" and type(x.k) == "string" then out[out.length] = x; out.length += 1 end end
			return out
		end
		function H.fromHost(_, m)
			if m.t == "room" or m.t == "troom" or m.t == "host" then
				local r = m
				if m.t == "host" then if type(m.st) ~= "table" then m.st = {} end; r = m.st end
				r.name = H.text(nil, r.name)
				if r.name == "" then r.name = "ROOM" end
				r.members = members(r.members)
				if m.t ~= "troom" then r.slots, r.settings = slots(r.slots), settings(r.settings) end
				if r.code ~= nil and (type(r.code) ~= "string" or string.find(r.code, "%W") or #r.code > 8) then r.code = "" end
			elseif m.t == "start" then
				m.settings = settings(m.settings)
				local l = array(m.roster)
				l.length = math.min(l.length, 16)
				for i = 0, l.length - 1 do local r = l[i]; if type(r) ~= "table" then r = {}; l[i] = r end; r.name = H.name(nil, r.peer, r.name); r.skin = H.skin(nil, r.skin) end
				m.roster = l
			elseif m.t == "no" then
				m.why = H.text(nil, m.why)
				if m.why == "" then m.why = "THEY DID NOT LET YOU IN" end
			elseif m.t == "pass" then if type(m.pass) ~= "string" or #m.pass > 40 then m.pass = "" end end
			return m
		end
		-- a state of the game: the names in it and the words, the rest as it is. (Nil: it's no state of a game)
		local function has(v) return type(v) == "table" and v ~= JS.null end   -- (null comes as a thing of its own here)
		local STATES = { intro = true, fight = true, ["end"] = true, match = true, training = true }
		local NUMBERS = { sT = { 0, 1e6 }, rd = { 0, 1000 }, rT = { -1e4, 1e6 }, sl = { 0.01, 4 }, tk = { 0.01, 4 } }
		function H.snap(_, s)
			if not has(s) or type(s.rt) ~= "number" or type(s.t) ~= "number" or not JS.isArray(s.f) or s.f.length > 80 then return nil end
			for i = 0, s.f.length - 1 do
				local e = s.f[i]
				if not has(e) then return nil end
				local who = e.i
				if has(who) then who[0] = H.name(nil, who[5], who[0]); who[6] = H.skin(nil, who[6]) end
				if has(e.s) and e.s.name ~= nil then e.s.name = nil end
				if e.sk ~= nil and e.sk ~= JS.null then e.sk = H.skin(nil, e.sk) end
			end
			if math.abs(s.rt) > 1e9 or math.abs(s.t) > 1e9 or s.rt ~= s.rt or s.t ~= s.t then return nil end
			-- how the round stands: it stays after the room's been left, so what isn't what it should be isn't taken
			if s.h ~= nil and not has(s.h) then s.h = nil end
			local h = s.h
			if h then
				for k, r in NUMBERS do local v = h[k]; if v ~= nil and not (type(v) == "number" and v >= r[1] and v <= r[2]) then h[k] = nil end end
				if h.st ~= nil and not STATES[h.st] then h.st = nil end
				if h.ot ~= nil and type(h.ot) ~= "boolean" then h.ot = nil end
				if h.la ~= nil and (type(h.la) ~= "string" or #h.la > 400) then h.la = nil end
				if h.bn ~= nil and h.bn ~= JS.null and not (has(h.bn) and type(h.bn.t) == "number" and type(h.bn.text) == "string") then h.bn = nil end
				if h.tc ~= nil then
					local ok = has(h.tc)
					if ok then for k, v in h.tc do if type(v) ~= "boolean" then ok = false end end end
					if not ok then h.tc = nil end
				end
			end
			local b = h and h.bn
			if has(b) then b.text = H.text(nil, b.text); if b.sub ~= nil and b.sub ~= JS.null then b.sub = H.text(nil, b.sub) end end
			if has(s.ev) then
				for _, k in { "nu", "fe" } do
					local l = s.ev[k]
					if has(l) and JS.isArray(l) then for i = 0, l.length - 1 do
						local o = l[i]
						if has(o) then for _, w in { "text", "how" } do if o[w] ~= nil and o[w] ~= JS.null then o[w] = H.text(nil, o[w]) end end end
					end end
				end
			end
			return s
		end

		------------------------------------------------------------ (the host) what the players say
		-- so many at once, so many a second after that
		local spent = {}
		local HARD = { hello = true, watch = true, join = true, out = true }
		function H.spend(_, id, t)
			local k = id .. (if HARD[t] then "!" else "")
			local most, rate = if HARD[t] then 6 else 40, if HARD[t] then 1 else 12
			local now = clock()
			local q = spent[k]
			if not q then q = { n = most, t = now }; spent[k] = q end
			q.n = math.min(most, q.n + (now - q.t) * rate); q.t = now
			if q.n < 1 then return false end
			q.n -= 1
			return true
		end
		-- A command's number is what a gun's spread comes of: they go up by one, 60 a second. One that ran ahead could pick
		-- the numbers whose shots go straight. (e: what the host keeps of them, now: ms)
		function H.seq(_, e, seq, now)
			if not e.seq0 then e.seq0, e.seqT = seq, now end
			return seq <= e.seq0 + 90 + (now - e.seqT) * 0.0636
		end
		-- what they point at: somewhere on their screen, not across the map
		function H.near(_, f, c)
			local t = c.target
			if t then t.x, t.y = math.clamp(t.x, f.x - 700, f.x + 700), math.clamp(t.y, f.y - 520, f.y + 520) end
		end
		G.hostGuard = H
	end
end
