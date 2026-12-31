-- arena/net.js, on Roblox: rooms with the others in this Roblox server, everything between them by way of it (see
-- host.server.luau). The same names and shapes as the original's, so online.js can't tell.
--   net: the folder of remotes: Room (RemoteFunction), Wire (RemoteEvent), Quick (UnreliableRemoteEvent: for controls,
--   that say again what may have been lost, rather than have the later ones wait for it)
--   me: the player here; count(): how many are in the server
return function(net, me, count)
	return function(JS, G, M)
		local Room, Wire = net:WaitForChild("Room"), net:WaitForChild("Wire")
		local Quick = net:WaitForChild("Quick")
		local MSG, SNAP, CTL = 1, 2, 3
		local ID = "p" .. me.UserId
		M.netSim = { lag = 0, jitter = 0 }
		M.SERVERS = JS.arr({ [0] = { key = "asia", name = "THIS SERVER", where = "ROBLOX" }, length = 1 })
		M.myId = function() return ID end
		local function ping() return math.max(1, math.floor(me:GetNetworkPing() * 1000 + 0.5)) end
		M.pingServer = function() return G.Promise:resolve({ ms = ping(), where = "ROBLOX" }) end

		-- one connection, for the lobby and for a room
		local conn = { alive = true, room = nil, stat = { outN = 0, outB = 0, inN = 0, inB = 0 }, listAt = 0, rooms = {} }
		function conn.raise(_, code, data, target)
			local b = buffer.fromstring(G.JSON:stringify(data))
			conn.stat.outN += 1
			conn.stat.outB += buffer.len(b)
			if code == CTL and type(target) == "string" and buffer.len(b) <= 880 then Quick:FireServer(b, target) return end
			local to = nil
			if type(target) == "string" then to = { target } elseif target then
				to = {}
				for i = 0, target.length - 1 do to[i + 1] = target[i] end
			end
			Wire:FireServer("msg", code, b, to)
		end
		function conn.pump() end
		Wire.OnClientEvent:Connect(function(what, a, b, c)
			local r = conn.room
			if what == "rooms" then conn.rooms = a; conn.listAt = JS.clock() * 1000
			elseif not r then return
			elseif what == "msg" then
				local s = buffer.tostring(b)
				conn.stat.inN += 1
				conn.stat.inB += #s
				JS.guard("net", function() r:_event(a, G.JSON:parse(s, a == SNAP), c)   -- (in a state of the game, null says something's gone)
				end)
			elseif what == "join" then JS.guard("net", r._join, r, a)
			elseif what == "leave" then r.heir = b; JS.guard("net", r._leave, r, a) end
		end)

		Quick.OnClientEvent:Connect(function(b, from)
			local r = conn.room
			if not r then return end
			local s = buffer.tostring(b)
			conn.stat.inN += 1
			conn.stat.inB += #s
			JS.guard("net", function() r:_event(CTL, G.JSON:parse(s), from) end)
		end)

		-- a class whose getters are read as plain fields (online.js doesn't know what kind of thing these are)
		local function readable(C)
			local proto = C.prototype
			C.meta.__index = function(o, k)
				local v = proto[k]
				if v == nil then
					local g = type(k) == "string" and rawget(proto, "get_" .. k)
					if g then return g(o) end
				end
				return v
			end
		end

		------------------------------------------------------------ the lobby
		M.Lobby = JS.class("Lobby")
		local L = M.Lobby.prototype
		M.Lobby.ctor = function(self, c, server) self.c = c; self.server = server; self.sent = {} end
		M.Lobby.join = function(_, server) return JS.async(function()
			local l = M.Lobby.new(conn, server)
			conn.rooms = Room:InvokeServer("list") or conn.rooms
			conn.listAt = JS.clock() * 1000
			return l
		end) end
		function L:get_alive() return true end
		function L:get_rooms()
			local t = {}
			for _, r in conn.rooms do
				local p = r.props
				if p.m then
					t[#t + 1] = { name = p.n or "ROOM", mode = p.m, map = p.mp, n = p.s or r.n, max = p.mx or 8, w = p.w or 0, playing = p.p == 1, lock = p.l == 1, made = p.md or 0, host = p.h, rid = r.rid, training = p.t == 1 }
				end
			end
			table.sort(t, function(a, b) return a.made < b.made end)
			local out = { length = #t }
			for i, r in t do out[i - 1] = r end
			return JS.arr(out)
		end
		function L:get_list() return self:get_rooms():filter(function(_, r) return not r.training end) end
		-- (which room has a code only the server knows; it's asked)
		function L:byCode(code) return JS.async(function()
			local r = Room:InvokeServer("code", code)
			return if type(r) == "table" then { name = r.props.n or "ROOM", host = r.props.h, rid = r.rid, training = true } else nil
		end) end
		function L:get_online() return count() end
		function L:advertise(ad)
			-- (no longer ours to tell of: if it's ours again, all of it's said again - someone else may have had it meanwhile)
			if not ad then self.sentIn = nil return end
			if not conn.room then return end
			if self.sentIn ~= conn.room.rid then self.sent = {}; self.sentIn = conn.room.rid end
			local want = { n = ad.name, m = ad.mode, mp = ad.map, s = ad.n, mx = ad.max, w = ad.w or 0, p = if ad.playing then 1 else 0, l = if ad.lock then 1 else 0, md = ad.made, c = ad.code or "", t = if ad.training then 1 else 0 }
			local out = {}
			for k, v in want do if self.sent[k] ~= v then out[k] = v; self.sent[k] = v end end
			if next(out) then Wire:FireServer("props", out) end
		end
		function L:update() end
		function L:refresh() JS.async(function() conn.rooms = Room:InvokeServer("list") or conn.rooms; conn.listAt = JS.clock() * 1000 end) end
		function L:get_listAt() return conn.listAt end
		function L:leave() end
		readable(M.Lobby)

		------------------------------------------------------------ a room
		M.GameRoom = JS.class("GameRoom")
		local R = M.GameRoom.prototype
		local function nothing() end
		M.GameRoom.open = function(_, server, hostId, rid) return JS.async(function()
			rid = rid or "game-" .. tostring(hostId)
			local ok, others = Room:InvokeServer(if hostId == ID then "create" else "join", rid, { h = ID, md = os.time() * 1000 })
			if not ok then JS.throw(G.Error.new(tostring(others))) end
			return M.GameRoom.new(conn, hostId, rid, others)
		end) end
		M.GameRoom.ctor = function(self, c, hostId, rid, others)
			self.c, self.hostId, self.me, self.rid = c, hostId, ID, rid
			self.peers, self.links, self.ping = G.Set.new(), G.Map.new(), ping()
			self.onMsg, self.onSnap, self.onCtl, self.onJoin, self.onLeave, self.onLink = nothing, nothing, nothing, nothing, nothing, nothing
			c.room = self
			local function send(code) return { send = function(_, data, opt) c:raise(code, data, opt and opt.target) end } end
			self.snap, self.ctl = send(SNAP), send(CTL)
			-- everyone already in it: met, as if they'd just come (once the handlers are on)
			G.setTimeout(nil, function()
				if c.room ~= self then return end
				for _, id in others or {} do self:_join(id) end
			end, 0)
		end
		function R:get_isHost() return self.hostId == ID end
		function R:send(data, target) self.c:raise(MSG, data, target) end
		function R:update() self.ping = ping() end
		function R:direct() end
		-- the host's word to the server: who's let in (what's said to everyone goes to them, and the first of them runs the
		-- room if we go), who runs it from now on, who's thrown out, how a match went for each
		function R:admit(ids)
			local l = {}
			for i = 0, ids.length - 1 do l[i + 1] = ids[i] end
			local k = table.concat(l, " ")
			if k == self.letIn then return end
			self.letIn = k
			Wire:FireServer("in", l)
		end
		function R:handTo(id) self.letIn = nil; Wire:FireServer("host", id) end
		function R:bar(id, ban) Wire:FireServer("bar", id, ban == true) end
		function R:went(list)
			local l = {}
			for i = 0, list.length - 1 do local q = list[i]; l[i + 1] = { id = q.id, won = q.won == true, kills = q.kills } end
			Wire:FireServer("went", l)
		end
		-- (its name as the server has it: through the filter)
		function R:title() for _, r in conn.rooms do if r.rid == self.rid then return r.props.n end end return nil end
		function R:closeLinks() end
		function R:leave()
			if self.c.room == self then self.c.room = nil end
			Wire:FireServer("leave")
		end
		function R:_event(code, data, from)
			if code == MSG then self.onMsg(nil, data, from) elseif code == SNAP then self.onSnap(nil, data, from) elseif code == CTL then self.onCtl(nil, data, from) end
		end
		function R:_join(id)
			if not id or self.peers:has(id) then return end
			self.peers:add(id)
			self.onJoin(nil, id)
		end
		function R:_leave(id) if self.peers:delete(id) then self.onLeave(nil, id) end end
		readable(M.GameRoom)
	end
end
