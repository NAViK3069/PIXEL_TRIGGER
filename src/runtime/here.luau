-- The lobby's side of the wire: where everyone in it is, and the wallet. (See host.server.luau: Here, Me, Purse.)
--   net: the folder of remotes, me: the player here, Players: the service, Shop: src/shared/Shop.luau, nameOf(player)
-- Gives the game (tools/js/arena/lobby.js) two things: hostHere and hostWallet.
return function(net, me, Players, Shop, nameOf)
	return function(JS, G)
		local Here, Me, Purse = net:WaitForChild("Here"), net:WaitForChild("Me"), net:WaitForChild("Purse")
		local BEHIND = 0.13          -- s: how far in the past the others are shown, so there's always somewhere to be going
		local people = {}            -- [Nr] = { nr, name, look, skill, doing, x, y, vx, vy, aim, flags, l = the last few places }
		local clock = JS.clock
		Here.OnClientEvent:Connect(function(b)
			local now = clock()
			for i = 0, buffer.len(b) - 9, 9 do
				local nr = buffer.readu8(b, i)
				local p = people[nr]
				if p then
					local q = { t = now, x = buffer.readu16(b, i + 1) / 32, y = buffer.readu16(b, i + 3) / 32, vx = buffer.readi8(b, i + 5) * 2, vy = buffer.readi8(b, i + 6) * 5, aim = buffer.readi8(b, i + 7) / 40, flags = buffer.readu8(b, i + 8) }
					local l = p.l
					local z = l[#l]
					-- (stood still a while, then off: from where they were just now, not drifting over from back then)
					if z and now - z.t > 0.2 then l[#l + 1] = { t = now - 1 / 15, x = z.x, y = z.y, vx = 0, vy = 0, aim = z.aim, flags = z.flags } end
					l[#l + 1] = q
					while #l > 6 do table.remove(l, 1) end
					p.heard = now
				end
			end
		end)
		local there = { length = 0 }
		JS.arr(there)
		local H = {}
		-- everyone else in the lobby, as they are now: the same table for the same person each time
		function H.people()
			local now, seen, n = clock(), {}, 0
			for _, pl in Players:GetPlayers() do
				local nr, doing = pl:GetAttribute("Nr"), pl:GetAttribute("Doing")
				if pl == me or not nr or not (doing == "lobby" or doing == "rooms" or doing == "room") then continue end
				local p = people[nr]
				if not p or p.player ~= pl then p = { nr = nr, player = pl, id = pl.UserId, name = nameOf(pl), l = {}, heard = 0, x = 0, y = 0, vx = 0, vy = 0, aim = 0, flags = 0 }; people[nr] = p end
				seen[nr] = true
				p.look, p.skill, p.doing = pl:GetAttribute("Look"), pl:GetAttribute("Skill"), doing
				local l = p.l
				if #l == 0 then continue end
				local t = now - BEHIND
				local a, b = l[1], l[1]
				for i = 1, #l do if l[i].t <= t then a = l[i]; b = l[i + 1] or a end end
				local k = if b.t > a.t then math.clamp((t - a.t) / (b.t - a.t), 0, 1) else 0
				if math.abs(b.x - a.x) + math.abs(b.y - a.y) > 160 then k = 1 end   -- (put somewhere else: not slid across)
				p.x, p.y = a.x + (b.x - a.x) * k, a.y + (b.y - a.y) * k
				p.vx, p.vy, p.aim, p.flags = b.vx, b.vy, b.aim, b.flags
				there[n] = p
				n += 1
			end
			for nr in people do if not seen[nr] then people[nr] = nil end end
			for i = n, there.length - 1 do there[i] = nil end
			there.length = n
			return there
		end
		-- one of them, by their number at Roblox
		function H.at(id) for _, p in people do if p.id == id and p.heard ~= 0 then return p end end return nil end
		function H.count() return #Players:GetPlayers() end
		-- where we are: said when it's changed, and now and then when it hasn't
		local was, saidAt, again = nil, 0, 0
		function H.say(_, x, y, vx, vy, aim, flags)
			local now = clock()
			if now - saidAt < 1 / 15 - 0.004 then return end
			local b = buffer.create(8)
			buffer.writeu16(b, 0, math.clamp(math.floor(x * 32 + 0.5), 0, 65535))
			buffer.writeu16(b, 2, math.clamp(math.floor(y * 32 + 0.5), 0, 65535))
			buffer.writei8(b, 4, math.clamp(math.floor(vx / 2 + 0.5), -127, 127))
			buffer.writei8(b, 5, math.clamp(math.floor(vy / 5 + 0.5), -127, 127))
			buffer.writei8(b, 6, math.clamp(math.floor(math.atan2(math.sin(aim), math.cos(aim)) * 40 + 0.5), -127, 127))
			buffer.writeu8(b, 7, flags)
			local s = buffer.tostring(b)
			-- (one said the quick way may be lost: the last place is said a few times over)
			again = if s == was then again + 1 else 0
			if again > 3 and now - saidAt < 0.5 then return end
			was, saidAt = s, now
			Here:FireServer(b)
		end
		-- what we look like, our skill, what we're doing
		local told = nil
		function H.tell(_, look, skill, doing)
			local k = tostring(look) .. "|" .. tostring(skill) .. "|" .. tostring(doing)
			if k == told then return end
			told = k
			Me:FireServer(look, skill or "none", doing)
		end
		-- has this player (by the id rooms know them by) got this skill? (what the server says of them)
		function H.has(_, id, skill)
			if not skill then return true end
			for _, pl in Players:GetPlayers() do
				if "p" .. pl.UserId == id then
					local s = pl:GetAttribute("Skills")
					if s == nil then return table.find(Shop.free, skill) ~= nil end   -- (not known yet: what's everyone's)
					return string.find("," .. s .. ",", "," .. skill .. ",", 1, true) ~= nil
				end
			end
			return table.find(Shop.free, skill) ~= nil
		end
		-- someone's name, by the same id: as Roblox has it, whatever anyone says (kept by, for when they've gone)
		local names = {}
		function H.name(_, id)
			for _, pl in Players:GetPlayers() do names["p" .. pl.UserId] = nameOf(pl) end
			return names[id]
		end
		function H.names() H.name(nil, nil); return names end
		G.hostHere = H

		local W = { coins = 0, ready = false, busy = false, note = "", noteAt = -9, got = 0, gotAt = -9 }
		local has = {}
		for _, k in Shop.free do has[k] = true end
		local function take(t)
			if type(t) ~= "table" then return end
			W.coins, W.ready = t.c, not t.bad   -- (it couldn't be read: not known what's theirs, so nothing's taken off them)
			table.clear(has)
			for _, k in t.has do has[k] = true end
		end
		function W.price(_, k) return Shop.price[k] or 0 end
		function W.has(_, k) return k == nil or has[k] == true end
		local ask
		function ask(...)
			local a = table.pack(...)
			W.busy = true
			task.spawn(function()
				local ok, t, why, got = pcall(function() return Purse:InvokeServer(table.unpack(a, 1, a.n)) end)
				W.busy = false
				if ok then take(t) else why = "NO ANSWER - TRY AGAIN" end
				if why then W.note, W.noteAt = why, clock() end
				if got and got > 0 then W.got, W.gotAt = got, clock() end
				if not W.ready and not W.again then W.again = true; task.delay(25, function() W.again = false; if not W.ready then ask("get") end end) end
			end)
		end
		function W.buy(_, k) if not W.busy then ask("buy", k) end end
		function W.earn(_, won, kills) ask("earn", won and true or false, kills or 0) end
		G.hostWallet = W
		ask("get")
	end
end
