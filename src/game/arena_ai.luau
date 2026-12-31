-- arena/ai.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/ai.js"]
local M_arena_fighter = R["arena/fighter.js"]
local M_arena_skills = R["arena/skills.js"]
local function hoist()
	M.Nav = JS.class("Nav")
	M.Nav.ctor = function(self, level)
		-- (a low ceiling counts as a wall: no room to stand under it)
		self.L = G.Object:create(level)
		self.L.get = function(_, x, y)
				local v = level:get(x, y)
				return (if v == 5 then 1 else v)
			end
		self.pads = G.Set.new(level.pads:map(function(_, p) return self:id(p.cx, p.cy) end))
		self.nodes = G.Map.new()
		for cy = 0, (JS.get(level, "h", "get_h") or 0/0) - 1e-9 do
			for cx = 0, (level.w or 0/0) - 1e-9 do
				if self:stand(cx, cy) or self:ladder(cx, cy) then
					self.nodes:set(self:id(cx, cy), {id = self:id(cx, cy), cx = cx, cy = cy, ladder = self:ladder(cx, cy) and (not self:stand(cx, cy)), edges = JS.arr({length = 0})})
				end
			end
		end
		for _, n in JS.of(self.nodes:values()) do
			self:link(n)
		end
		-- (the places to go: those the fighters can get to from where they start - not the top of a fence, say)
		local start = (if level.spawns[0] and level.spawns[0] ~= 0 and level.spawns[0] ~= "" and level.spawns[0] == level.spawns[0] then self:nodeBelow(level.spawns[0].x, (level.spawns[0].y or 0/0) - 1) else level.spawns[0])
		local reach = G.Set.new((if start and start ~= 0 and start ~= "" then JS.arr({[0] = start, length = 1}) else JS.arr({length = 0})))
		for _, n in JS.of(reach) do
			for _, e in JS.of(n.edges) do
				reach:add(e.to)
			end
		end
		self.standable = JS.concat(self.nodes:values()):filter(function(_, n)
				return not (n.ladder and n.ladder ~= 0 and n.ladder ~= "") and not self.pads:has(n.id) and ((not (start and start ~= 0 and start ~= "")) or reach:has(n))
			end)
	end

	M.Nav.prototype.id = function(self, cx, cy) return (cy or 0/0) * (self.L.w or 0/0) + (cx or 0/0) end

	M.Nav.prototype.free = function(self, cx, cy)
		local v = self.L:get(cx, cy)
		return v ~= 1 and v ~= 4
	end

	-- Feet at the bottom of cell (cx, cy), on something, with head room.
	M.Nav.prototype.stand = function(self, cx, cy)
		local L = self.L
		local v = L:get(cx, cy)
		local below = L:get(cx, (cy or 0/0) + 1)
		if not self:free(cx, cy) or L:get(cx, (cy or 0/0) - 1) == 1 or (cy or 0/0) < 1 then
			return false
		end
		return below == 1 or below == 2 or below == 3 and v ~= 3
	end

	M.Nav.prototype.ladder = function(self, cx, cy) return self.L:get(cx, cy) == 3 end

	-- Falling down column cx from row cy: the row it lands on (null: acid, or nothing).
	M.Nav.prototype.land = function(self, cx, cy)
		for y = (cy or 0/0), (JS.get(self.L, "h", "get_h") or 0/0) - 1e-9 do
			local v = self.L:get(cx, y)
			if v == 1 or v == 4 then
				return nil
			end
			if self:stand(cx, y) then
				return y
			end
		end
		return nil
	end

	M.Nav.prototype.link = function(self, n)
		local cx, cy
		do
			cx = n.cx
			cy = n.cy
		end
		local L = self.L
		local add = function(_, tx, ty, kind, cost)
				local to = self.nodes:get(self:id(tx, ty))
				if to and to ~= 0 and to ~= "" and to ~= n and not JS.truthy(n.edges:some(function(_, e) return e.to == to end)) then
					n.edges:push({to = to, kind = kind, cost = cost, dy = (ty or 0/0) - (cy or 0/0), dx = (tx or 0/0) - (cx or 0/0)})
				end
			end
		-- a jump pad: standing on it, it throws you - that's the only way off it
		if self.pads:has(n.id) then
			for dy = -10, 2 do
				for dx = -9, 9 do
					if not (dx and dx ~= 0 and dx == dx) and dy >= 0 then
						continue
					end
					if self:stand((cx or 0/0) + dx, (cy or 0/0) + dy) and not self.pads:has(self:id((cx or 0/0) + dx, (cy or 0/0) + dy)) and self:arc(cx, cy, (cx or 0/0) + dx, (cy or 0/0) + dy, true) then
						add(nil, (cx or 0/0) + dx, (cy or 0/0) + dy, "pad", 1 + math.abs(dx) * 0.3 + math.max(0, -dy) * 0.3)
					end
				end
			end
			return
		end
		if n.ladder and n.ladder ~= 0 and n.ladder ~= "" or self:ladder(cx, cy) then
			if self.nodes:has(self:id(cx, (cy or 0/0) - 1)) then
				add(nil, cx, (cy or 0/0) - 1, "climb", 1.2)
			end
			if self.nodes:has(self:id(cx, (cy or 0/0) + 1)) then
				add(nil, cx, (cy or 0/0) + 1, "climb", 1.2)
			end
			for _, d in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
				if self:stand((cx or 0/0) + (d or 0/0), cy) then
					add(nil, (cx or 0/0) + (d or 0/0), cy, "walk", 1.5)
				end
			end
			if n.ladder and n.ladder ~= 0 and n.ladder ~= "" then
				return
			end
		end
		if self:ladder(cx, (cy or 0/0) + 1) then
			add(nil, cx, (cy or 0/0) + 1, "climb", 1.2)
		end
		for _, d in JS.nextItem, JS.arr({[0] = -1, 1, length = 2}), -1 do
			local nx = (cx or 0/0) + (d or 0/0)
			if self:stand(nx, cy) then
				add(nil, nx, cy, "walk", 1)
			elseif self:ladder(nx, cy) then
				add(nil, nx, cy, "walk", 1.5)
			elseif self:free(nx, cy) and L:get(nx, (cy or 0/0) - 1) ~= 1 then
				local y = self:land(nx, cy)
				if y ~= nil and (y or 0/0) > (cy or 0/0) then
					add(nil, nx, y, "fall", 1 + ((y or 0/0) - (cy or 0/0)) * 0.4)
				end
			end
		end
		-- drop through the catwalk underfoot
		if L:get(cx, (cy or 0/0) + 1) == 2 then
			local y = self:land(cx, (cy or 0/0) + 2)
			if y ~= nil then
				add(nil, cx, y, "drop", 1.2 + ((y or 0/0) - (cy or 0/0)) * 0.3)
			end
		end
		-- jumps: wherever the real thing gets to
		for dy = -6, 4 do
			for dx = -7, 7 do
				if not (dx and dx ~= 0 and dx == dx) and dy >= 0 then
					continue
				end
				if dy >= 0 and math.abs(dx) < 2 then
					continue
				end
				local tx = (cx or 0/0) + dx
				local ty = (cy or 0/0) + dy
				if not self:stand(tx, ty) then
					continue
				end
				-- a level (or downward) jump only where there's something to jump: a gap or an
				-- obstacle on the way (a jump pad's one) - along an unbroken floor it just walks
				if dy >= 0 then
					local broken = false
					do
						local x = (cx or 0/0) + math.sign(dx)
						while x ~= tx and not broken do
							do
								if not self:stand(x, cy) or self.pads:has(self:id(x, cy)) then
									broken = true
								end
							end
							x = (x or 0/0) + math.sign(dx)
						end
					end
					if not broken then
						continue
					end
				end
				if not self:arc(cx, cy, tx, ty) then
					continue
				end
				-- never cheaper than walking the same distance; the high ones (a second jump) dearer still
				add(nil, tx, ty, "jump", 2 + math.abs(dx) * 1.1 + math.max(0, -dy) * 0.9 + (if dy < (-3) then 2 else 0))
			end
		end
	end

	-- Does a jump from (cx, cy) really land on (tx, ty)? Flown as a fighter flies it, pressing what a bot presses (see follow):
	-- up from the front of the spot, over once it's high enough, the second jump when it needs it. What's in the way is in the way.
	M.Nav.prototype.arc = function(self, cx, cy, tx, ty, pad)
		if pad == nil then
			pad = false
		end
		local L = self.L
		local gx = ((tx or 0/0) + 0.5 or 0/0) * 16
		local gy = ((ty or 0/0) + 1 or 0/0) * 16
		local dir = math.sign((tx or 0/0) - (cx or 0/0))
		local high = (ty or 0/0) - (cy or 0/0) <= (-3)
		local long = math.abs((tx or 0/0) - (cx or 0/0)) >= 3
		local level = (ty or 0/0) >= (cy or 0/0)
		local blocked = function(_, x, top, bot)
				for y = math.floor((top or 0/0) / 16), math.floor(((bot or 0/0) - 0.01) / 16) do
					for c = math.floor(((x or 0/0) - 5) / 16), math.floor(((x or 0/0) + 4.99 or 0/0) / 16) do
						if L:get(c, y) == 1 then
							return true
						end
					end
				end
				return false
			end
		local x = ((cx or 0/0) + 0.5 or 0/0) * 16 + (if pad then 0 else dir * 4)
		local y = ((cy or 0/0) + 1 or 0/0) * 16
		local vx = (if pad then 0 else dir * M_arena_fighter.WALK * (if long then 1.4 else 1))
		local vy = (if pad then -430 else -290)
		local spare = not pad
		local dt = 0.03333333333333333
		for i = 0, 89 do
			if spare and vy > (-60) and (high and y > gy or long and math.abs(gx - x) > 24) then
				vy = -250
				spare = false
			end
			local above = y < gy + 2
			local d = gx - x
			local steer = (if math.abs(d) <= 6 then 0 else (if above or level then math.sign(d) else (if math.abs(d) > 20 then math.sign(d) * 0.6 else 0)))
			local want = steer * M_arena_fighter.WALK
			local a = 650 * dt
			vx = vx + math.max(-a, math.min(a, want - vx))
			vy = math.min(430, vy + 720 * dt)
			local nx = x + vx * dt
			if blocked(nil, nx, y - 28, y - 0.5) then
				vx = 0
			else
				x = nx
			end
			local ny = y + vy * dt
			if vy < 0 then
				if blocked(nil, x, ny - 28, ny - 20) then
					vy = 0
				else
					y = ny
				end
				continue
			end
			-- coming down: onto the first thing in the way
			for row = math.floor(y / 16), math.floor(ny / 16) do
				if row * 16 < y - 0.5 then
					continue
				end
				local floor = false
				for c = math.floor((x - 5) / 16), math.floor((x + 4.99) / 16) do
					local v = L:get(c, row)
					if v == 1 or v == 2 or v == 4 then
						floor = true
					end
				end
				if floor then
					return row == (ty or 0/0) + 1 and math.abs(x - gx) < 12
				end
			end
			y = ny
			if y > gy + 48 then
				return false
			end
		end
		return false
	end

	-- The node a fighter is at (or next to), or null in mid-air.
	M.Nav.prototype.nodeAt = function(self, x, y, onLadder)
		if onLadder == nil then
			onLadder = false
		end
		local cx = math.floor((x or 0/0) / 16)
		local cy = math.floor(((y or 0/0) - (if onLadder then 6 else 1)) / 16)
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 0, 0, length = 2}), JS.arr({[0] = 0, -1, length = 2}), JS.arr({[0] = 0, 1, length = 2}), JS.arr({[0] = (if math.fmod((x or 0/0), 16) < 8 then -1 else 1), 0, length = 2}), (JS.arr({[0] = (if math.fmod((x or 0/0), 16) < 8 then 1 else -1), 0, length = 2})), length = 5}), -1 do
			local ox, oy = _v[0], _v[1]
			local n = self.nodes:get(self:id(cx + (ox or 0/0), cy + (oy or 0/0)))
			if n and n ~= 0 and n ~= "" then
				return n
			end
		end
		return nil
	end

	-- The nearest standing place under a point (for something lying on the floor).
	M.Nav.prototype.nodeBelow = function(self, x, y)
		local cx = math.floor((x or 0/0) / 16)
		for cy = math.floor(((y or 0/0) - 1) / 16), (JS.get(self.L, "h", "get_h") or 0/0) - 1e-9 do
			local n = self.nodes:get(self:id(cx, cy))
			if n and n ~= 0 and n ~= "" and not (n.ladder and n.ladder ~= 0 and n.ladder ~= "") then
				return n
			end
			if self.L:get(cx, cy) == 1 then
				break
			end
		end
		return self:nodeAt(x, y)
	end

	-- What the props cost to get past, place by place: the routes are built from the level alone, but a
	-- crate (or a stack of them, a shelf) on a floor has to be jumped or broken - the taller, the dearer.
	-- Worked out again once a second at most (they get knocked about, broken).
	M.Nav.prototype.propCost = function(self, props, now)
		if self.costAt ~= nil and (now or 0/0) - (self.costAt or 0/0) < 1 and (now or 0/0) >= (self.costAt or 0/0) then
			return self.cost
		end
		self.costAt = now
		self.cost = G.Map.new()
		do
			for _, p in JS.of(props) do
				if p.dead and p.dead ~= 0 and p.dead ~= "" or not (p.block and p.block ~= 0 and p.block ~= "") then
					continue
				end
				local b = JS.get(p, "box", "get_box")
				do
					for cx = math.floor((b.l or 0/0) / 16), math.floor(((b.r or 0/0) - 1) / 16) do
						local n = self:nodeBelow((cx + 0.5) * 16, b.b)
						if n and n ~= 0 and n ~= "" and not (n.ladder and n.ladder ~= 0 and n.ladder ~= "") then
							do
								local _t2 = self.cost
								local _t3 = n
								local _t1 = self.cost:get(n)
								_t2:set(_t3, ((if _t1 ~= nil then _t1 else 0) or 0/0) + ((b.b or 0/0) - (b.t or 0/0)) / 16 * 2.5)
							end
						end
					end
				end
			end
		end
		return self.cost
	end

	-- bias: extra cost for stepping onto some nodes (a bot's own taste in routes)
	-- avoid: edges to steer clear of (jumps this bot has failed lately)
	-- extra: more cost for some nodes (props standing there)
	M.Nav.prototype.path = function(self, from, to, bias, avoid, extra)
	-- (as in the original - the same heap, so the same way found - without a list made for every step of it)
	if not from or not to then return nil end
	if from == to then return JS.arr({ length = 0 }) end
	local abs = math.abs
	local tx, ty = to.cx, to.cy
	local g, came, by, closed = { [from] = 0 }, {}, {}, {}
	local cost, node, n = { abs(from.cx - tx) * 0.9 + abs(from.cy - ty) }, { from }, 1
	while n > 0 do
		local cur = node[1]
		local lc, ln = cost[n], node[n]
		n -= 1
		if n > 0 then
			local i = 1
			while true do
				local l = i * 2
				if l > n then break end
				if l < n and cost[l + 1] < cost[l] then l += 1 end
				if cost[l] >= lc then break end
				cost[i], node[i] = cost[l], node[l]
				i = l
			end
			cost[i], node[i] = lc, ln
		end
		if closed[cur] then continue end
		if cur == to then
			local back, m = {}, 0
			local c = cur
			while came[c] do m += 1; back[m] = { node = c, edge = by[c], from = came[c] }; c = came[c] end
			local out = { length = m }
			for i = 1, m do out[m - i] = back[i] end
			return JS.arr(out)
		end
		closed[cur] = true
		local at, edges = g[cur], cur.edges
		for i = 0, edges.length - 1 do
			local e = edges[i]
			local o = e.to
			if not closed[o] then
				local c = at + e.cost + (bias and bias:get(o) or 0) + (extra and extra:get(o) or 0) + (if avoid and avoid:has(e) then 60 else 0)
				local old = g[o]
				if not old or c < old then
					g[o], came[o], by[o] = c, cur, e
					local v = c + abs(o.cx - tx) * 0.9 + abs(o.cy - ty)
					n += 1
					local k = n
					while k > 1 do
						local p = k // 2
						if cost[p] <= v then break end
						cost[k], node[k] = cost[p], node[p]
						k = p
					end
					cost[k], node[k] = v, o
				end
			end
		end
	end
	return nil
end

	-- The nearest place to `to` that can be got to from `from` (when `to` itself can't).
	M.Nav.prototype.nearest = function(self, from, to)
		local seen = G.Set.new(JS.arr({[0] = from, length = 1}))
		local list = JS.arr({[0] = from, length = 1})
		local best = from
		local bd = math.huge
		do
			local i = 0
			while i < list.length do
				do
					local n = list[i]
					local d = math.abs((n.cx or 0/0) - (to.cx or 0/0)) + math.abs((n.cy or 0/0) - (to.cy or 0/0)) * 1.5
					if d < (bd or 0/0) and not (n.ladder and n.ladder ~= 0 and n.ladder ~= "") and not self.pads:has(n.id) then
						bd = d
						best = n
					end
					for _, e in JS.of(n.edges) do
						if not seen:has(e.to) then
							seen:add(e.to)
							list:push(e.to)
						end
					end
				end
				i = i + 1
			end
		end
		return best
	end

	M.Bot = JS.class("Bot")
	M.Bot.ctor = function(self, game_, f, skill)
		if skill == nil then
			skill = 1
		end
		self.game = game_
		self.f = f
		self.skill = skill
		-- a personality: how keen it is to close in, where it likes to fight from
		self.aggro = M.rand(nil, 0.3, 0.9)
		self:reset()
	end

	M.Bot.prototype.reset = function(self)
		G.Object:assign(self, {
				path = JS.arr({length = 0}),
				repath = 0,
				goal = nil,
				goalKey = nil,
				target = nil,
				targetT = 0,
				seen = 0,
				aimErr = 0,
				aim = 0,
				stuckT = 0,
				lastX = 0,
				nadeT = M.rand(nil, 5, 10),
				rollT = M.rand(nil, 2, 5),
				punchT = 0,
				fireToggle = false,
				jumpedFrom = nil,
				climb = nil,
				failed = G.Map.new(),
				jumping = nil,
				known = G.Map.new(),
				mode = "search",
				wander = nil,
				pauseT = 0,
				lookT = 0,
				burstT = 0,
				spot = nil,
				spotT = 0,
				bias = G.Map.new(),
				biasT = 0,
				react = (M.rand(nil, 0.35, 0.6) or 0/0) / (self.skill or 0/0),
				skillT = M.rand(nil, 1, 3),
				lost = nil,
				hopT = M.rand(nil, 6, 12),
				holdT = 0,
				dj = false,
				tries = nil,
				smash = nil,
				smashT = 0,
				leave = G.Map.new(),
				padWas = 0,
				shotT = 0,
				skip = G.Map.new(),
				lootT = 0,
				flips = 0,
				flipT = 1,
				flipX = 0,
				lastDir = 0,
				commit = 0,
				commitDir = 0,
				flee = false,
				dropT = 0,
				turnT = 0,
				nearGoal = nil,
				nearD = math.huge,
				noWay = 0,
				gaveUp = 0,
			})
	end

	-- Gunfire nearby gives away where the shooter is.
	M.Bot.prototype.hear = function(self, x, y, from)
		if from == self.f or not (from.alive and from.alive ~= 0 and from.alive ~= "") or not JS.truthy(self.game:foes(self.f, from)) then
			return
		end
		if JS.hypot((x or 0/0) - (self.f.x or 0/0), (y or 0/0) - (self.f.y or 0/0)) < 380 then
			self.known:set(from, {x = from.x, y = from.y, t = self.game.time})
		end
	end

	-- Every so often, some places on the map cost a bit more to cross - so its
	-- routes vary (comes round the other way, takes the ladder instead of the jump).
	M.Bot.prototype.rebias = function(self)
		self.bias:clear()
		for _, n in JS.of(self.game.nav.standable) do
			if math.random() < 0.25 then
				self.bias:set(n, M.rand(nil, 1, 4))
			end
		end
		self.biasT = M.rand(nil, 5, 9)
	end

	-- How the bot "presses the buttons" this frame.
	M.Bot.prototype.control = function(self, dt)
		local f = self.f
		local G_ = self.game
		local nav = G_.nav
		local c = {
				move = 0,
				up = false,
				down = false,
				jump = false,
				jumpHeld = false,
				sprint = false,
				fire = false,
				aim = nil,
				target = nil,
				reload = false,
				roll = false,
				melee = false,
				grenade = false,
				pickup = false,
			}
		if not (f.alive and f.alive ~= 0 and f.alive ~= "") then
			return c
		end
		for _, k in JS.nextItem, JS.arr({[0] = "repath", "nadeT", "rollT", "punchT", "targetT", "pauseT", "lookT", "burstT", "spotT", "biasT", "skillT", "hopT", "shotT", length = 13}), -1 do
			self[k] = (self[k] or 0/0) - (dt or 0/0)
		end
		if (self.biasT or 0/0) <= 0 then
			self:rebias()
		end
		-- a cloaked fighter isn't seen at all - unless it's right up against the bot
		local unseen = function(_, o)
				local _t1 = JS.get(o, "hidden", "get_hidden")
				return (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not JS.truthy(JS.get(o, "glimpsed", "get_glimpsed")) else _t1)) and (not JS.truthy(f.adaptSees and f.adaptSees(f, o)))) and (JS.hypot((o.x or 0/0) - (f.x or 0/0), (o.y or 0/0) - (f.y or 0/0)) > 22)
			end
		local enemies = G_.fighters:filter(function(_, o)
				local _t1 = (if o.alive and o.alive ~= 0 and o.alive ~= "" and o.alive == o.alive then G_:foes(f, o) else o.alive)
				return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not unseen(nil, o) else _t1)
			end)
		-- hit by someone: it knows roughly where from (even if it can't see them)
		if (f.hurtT or 0/0) < 0.1 and JS.truthy(f.hitBy and f.hitBy.alive) and JS.truthy(G_:foes(f, f.hitBy)) then
			self.known:set(f.hitBy, {x = f.hitBy.x, y = f.hitBy.y, t = G_.time})
		end
		-- someone it was after just vanished: remember where, to go and look round there
		if self.target and self.target ~= 0 and self.target ~= "" and self.target.alive and self.target.alive ~= 0 and self.target.alive ~= "" and unseen(nil, self.target) and not self.lost then
			self.lost = {x = self.target.x, y = self.target.y, t = G_.time}
		end
		if self.lost and (G_.time or 0/0) - (self.lost.t or 0/0) > 7 then
			self.lost = nil
		end
		local s = JS.get(f, "shoulder", "get_shoulder")
		local sees = function(_, o)
				local _t1 = G_:los(s.x, s.y, o.x, (o.y or 0/0) - 12)
				return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else G_:los(s.x, s.y, o.x, (o.y or 0/0) - 22))
			end
		for _, o in JS.of(enemies) do
			if math.abs((o.x or 0/0) - (f.x or 0/0)) < 420 and JS.truthy(sees(nil, o)) then
				self.known:set(o, {x = o.x, y = o.y, t = G_.time})
			end
		end
		for _, _v in JS.of(self.known) do
			local o = _v[0]
			if not (o.alive and o.alive ~= 0 and o.alive ~= "") then
				self.known:delete(o)
			end
		end
		-- who to fight: one it can see (nearest), else the freshest lead it has
		if not (self.target and self.target ~= 0 and self.target ~= "") or not (self.target.alive and self.target.alive ~= 0 and self.target.alive ~= "") or (self.targetT or 0/0) <= 0 or not JS.truthy(self.known:has(self.target)) then
			local best = nil
			local bs = math.huge
			for _, o in JS.of(enemies) do
				local k = self.known:get(o)
				if not (k and k ~= 0 and k ~= "") then
					continue
				end
				local score = JS.hypot((k.x or 0/0) - (f.x or 0/0), (k.y or 0/0) - (f.y or 0/0)) + ((G_.time or 0/0) - (k.t or 0/0)) * 80 - (if JS.truthy(sees(nil, o)) then 200 else 0)
				if score < (bs or 0/0) then
					bs = score
					best = o
				end
			end
			self.target = best
			self.targetT = M.rand(nil, 2, 4)
		end
		local t = self.target
		local vis = not not (t and t ~= 0 and t ~= "") and not unseen(nil, t) and sees(nil, t)
		local aimY = (if t and t ~= 0 and t ~= "" then (if t.roll and t.roll ~= 0 and t.roll ~= "" then (t.y or 0/0) - 7 else (t.y or 0/0) - 8) else 0)
		local dist = (if t and t ~= 0 and t ~= "" then JS.hypot((t.x or 0/0) - (f.x or 0/0), aimY - (s.y or 0/0)) else math.huge)
		self.seen = (if vis and vis ~= 0 and vis ~= "" then JS.add(self.seen, dt) else 0)
		self.unseen = (if vis and vis ~= 0 and vis ~= "" then 0 else JS.add((if self.unseen ~= nil then self.unseen else 9), dt))
		-- the gun, while it has ammo (cloaked: the knife, for a stab) - and not one of a sort its target's adapted to (its
		-- shots would do nothing): fists and blades for them, then
		local w0 = (if f.cloak and f.cloak ~= 0 and f.cloak ~= "" then nil else f:bestGun())
		local w = (if w0 and w0 ~= 0 and w0 ~= "" and JS.truthy(self.target and self.target.adaptedTo and self.target.adaptedTo(self.target, "gun:" .. JS.str(w0.def.cls))) then nil else w0)
		local armed = not not (w and w ~= 0 and w ~= "")
		local hpK = (f.hp or 0/0) / (f.maxHp or 0/0)
		-- ---- what to do ----
		local pick = function(_, pred, range)
				-- (the one it's already on its way to: still that one, a bit further than it'd set out for - someone
				-- seen or lost a moment had it off after it, back, off...)
				local was = self.goalKey
				if (was and was.kind) ~= nil and was.ready and was.ready ~= 0 and was.ready ~= "" and JS.truthy(pred(nil, was)) and JS.truthy(JS.S.includes(G_.pickups, was)) and not ((self.skip:get(was) or 0/0) > (G_.time or 0/0)) and JS.hypot((was.x or 0/0) - (f.x or 0/0), (was.y or 0/0) - (f.y or 0/0)) < (range or 0/0) * 1.6 then
					return was
				end
				local best = nil
				local bd = math.huge
				for _, p in JS.of(G_.pickups) do
					if p.ready and p.ready ~= 0 and p.ready ~= "" and JS.truthy(pred(nil, p)) and not ((self.skip:get(p) or 0/0) > (G_.time or 0/0)) then
						local d = JS.hypot((p.x or 0/0) - (f.x or 0/0), (p.y or 0/0) - (f.y or 0/0))
						if d < (bd or 0/0) then
							bd = d
							best = p
						end
					end
				end
				return (if best and best ~= 0 and best ~= "" and (bd or 0/0) < (range or 0/0) then best else nil)
			end
		-- nobody to fight right now: time to stock up (and already at it: on with it till someone's actually in sight)
		local calm = not (self.target and self.target ~= 0 and self.target ~= "") or not (vis and vis ~= 0 and vis ~= "") and (self.mode == "loot" or self.mode == "heal")
		local healthP = (if hpK < (if calm then 0.8 else 0.45) then pick(nil, function(_, p) return p.kind == "health" end, (if calm then 900 else 520)) else nil)
		-- a gun better than what's in its slot (an empty slot: anything)
		local better = function(_, def)
				local g = f:gunIn(f:slotFor(def))
				return (M.gunTier(nil, def) or 0/0) > ((M.gunTier(nil, (if g and g ~= 0 and g ~= "" and ((g.ammo or 0/0) > 0 or (JS.get(g, "reserve", "get_reserve") or 0/0) > 0) then g.def else nil)) or 0/0) + 0.4 or 0/0)
			end
		local gunP = pick(nil, function(_, p) return p.kind == "gun" and better(nil, G_.weapons[p.key]) end, (if calm then 900 else (if armed then 260 else 700)))
		-- bare fists: a melee weapon lying about is worth fetching
		local meleeP = (if f.melee.def.fists and f.melee.def.fists ~= 0 and f.melee.def.fists ~= "" and not (f.cloak and f.cloak ~= 0 and f.cloak ~= "") then pick(nil, function(_, p) return p.kind == "melee" end, (if calm then 600 else (if armed then 220 else 420))) else nil)
		local goal = nil
		local key = nil
		local fight = false
		local sprint = false
		local losing = ((if vis and vis ~= 0 and vis ~= "" and vis == vis then hpK < 0.3 else vis)) and ((t.hp or 0/0) / (t.maxHp or 0/0) > hpK + 0.15)
		-- (in a fight with them: still in it through a moment out of sight - a foe flickering in and out of view behind
		-- a pillar had it off after the gun, back to the fight, off again, turning round each time)
		local inSight = (if vis and vis ~= 0 and vis ~= "" and vis == vis then vis else self.mode == "fight" and (self.unseen or 0/0) < 0.6 and not not (t and t ~= 0 and t ~= ""))
		if healthP and healthP ~= 0 and healthP ~= "" and not (vis and vis ~= 0 and vis ~= "" and (dist or 0/0) < 110) then
			goal = nav:nodeBelow(healthP.x, healthP.y)
			key = healthP
			sprint = vis
			self.mode = "heal"
		elseif gunP and gunP ~= 0 and gunP ~= "" and (not armed or not (inSight and inSight ~= 0 and inSight ~= "")) then
			goal = nav:nodeBelow(gunP.x, gunP.y)
			key = gunP
			sprint = not armed
			self.mode = "loot"
		elseif meleeP and meleeP ~= 0 and meleeP ~= "" and not (inSight and inSight ~= 0 and inSight ~= "" and armed) then
			goal = nav:nodeBelow(meleeP.x, meleeP.y)
			key = meleeP
			self.mode = "loot"
		elseif armed and t and t ~= 0 and t ~= "" and (vis and vis ~= 0 and vis ~= "" or self.mode == "retreat" and (self.unseen or 0/0) < 1.2) and (hpK < 0.3 and (t.hp or 0/0) / (t.maxHp or 0/0) > hpK + 0.15 or (JS.truthy(JS.get(w, "reloading", "get_reloading")) or (w.ammo or 0/0) <= 0) and (dist or 0/0) < 200) then
			-- (out of sight is what it was after: there a moment, not straight back round the corner into them)
			-- back off out of sight to patch up / reload - and once it is, stay put (somewhere else picked out of
			-- sight, then somewhere else again, had it up the ladder and down again)
			local hid
			do
				local _t1 = not (vis and vis ~= 0 and vis ~= "") and self.mode == "retreat" and f.onGround
				hid = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then nav:nodeAt(f.x, f.y) else _t1)
			end
			if hid and hid ~= 0 and hid ~= "" then
				self.spot = hid
				self.spotT = math.max((self.spotT or 0/0), 0.3)
				self.spotFor = "retreat"
			elseif not (self.spot and self.spot ~= 0 and self.spot ~= "") or (self.spotT or 0/0) <= 0 or self.mode ~= "retreat" then
				self.spot = self:coverFrom(t, true)
				self.spotT = 2.5
				self.spotFor = "retreat"
			end
			goal = self.spot
			key = "retreat"
			sprint = true
			self.mode = "retreat"
		elseif armed and t and t ~= 0 and t ~= "" and (vis and vis ~= 0 and vis ~= "" or self.mode == "fight" and (self.unseen or 0/0) < 0.5) and (dist or 0/0) < (if w.def.cls == "shotgun" then 150 else (if w.def.cls == "sniper" then 420 else 300)) * (if self.mode == "fight" then 1.25 else 1) then
			fight = true
		elseif t and t ~= 0 and t ~= "" then
			-- go where it was last seen / heard (the long way round sometimes)
			local k = self.known:get(t)
			local n
			do
				local _t1 = nav:nodeAt(k.x, k.y)
				n = (if _t1 ~= nil then _t1 else nav:nodeBelow(k.x, k.y))
			end
			if n and n ~= 0 and n ~= "" and (math.abs((k.x or 0/0) - (f.x or 0/0)) > 20 or math.abs((k.y or 0/0) - (f.y or 0/0)) > 20) then
				goal = n
				key = t
				self.mode = "hunt"
				sprint = JS.hypot((k.x or 0/0) - (f.x or 0/0), (k.y or 0/0) - (f.y or 0/0)) > 200 and (f.stamina or 0/0) > 40
			else
				self.known:delete(t)
				self.target = nil
			end
		end
		-- a skill ready that only works up close (a dash, a stab, a hack, a black hole where they stand...): in at them, to
		-- its reach, rather than hanging back where its gun's happy
		local skillReach = M.SKILL_REACH[JS.get(f, "usingSkill", "get_usingSkill")]
		if skillReach and skillReach ~= 0 and skillReach ~= "" and t and t ~= 0 and t ~= "" and (f.skillCD or 0/0) <= 0 and not ((f.hackedT or 0/0) > 0) and not JS.truthy(JS.get(f, "skillBusy", "get_skillBusy")) and not losing and self.mode ~= "heal" and self.mode ~= "loot" and self.mode ~= "retreat" and (dist or 0/0) > (skillReach or 0/0) * (if self.mode == "fight" then 1.05 else 0.85) and (vis and vis ~= 0 and vis ~= "" or JS.truthy(self.known:has(t))) then
			local n
			do
				local _t1 = nav:nodeAt(t.x, t.y, t.onLadder)
				n = (if _t1 ~= nil then _t1 else nav:nodeBelow(t.x, t.y))
			end
			if n and n ~= 0 and n ~= "" then
				goal = n
				key = t
				fight = false
				sprint = true
				self.mode = "close"
			end
		end
		-- the mode's: a flag to take or bring home, a tag - urgent, before anything but a fight
		-- it's in the middle of and losing; otherwise when there's nobody to shoot at
		local obj = G_.objective and G_.objective(G_, f)
		local held = self.mode == "retreat" or self.mode == "heal" and not not (healthP and healthP ~= 0 and healthP ~= "")
		local onObj = false
		self.obj = obj
		if obj and obj ~= 0 and obj ~= "" and not held and (obj.urgent and obj.urgent ~= 0 and obj.urgent ~= "" or not fight and not (vis and vis ~= 0 and vis ~= "" and armed) and self.mode ~= "loot") then
			if JS.truthy(obj.hunt and obj.hunt.alive) then
				self.known:set(obj.hunt, {x = obj.hunt.x, y = obj.hunt.y, t = G_.time})
			end
			local there = math.abs((obj.x or 0/0) - (f.x or 0/0)) <= (obj.r or 0/0) and math.abs((obj.y or 0/0) - (f.y or 0/0)) < 20
			local n
			do
				local _t2
				if there then
					_t2 = nil
				else
					local _t1 = nav:nodeAt(obj.x, (obj.y or 0/0) - 2)
					_t2 = (if _t1 ~= nil then _t1 else nav:nodeBelow(obj.x, (obj.y or 0/0) - 4))
				end
				n = _t2
			end
			if n and n ~= 0 and n ~= "" then
				goal = n
				key = "obj"
				fight = false
				sprint = (if obj.urgent and obj.urgent ~= 0 and obj.urgent ~= "" and obj.urgent == obj.urgent then obj.urgent else JS.hypot((obj.x or 0/0) - (f.x or 0/0), (obj.y or 0/0) - (f.y or 0/0)) > 160)
				self.mode = "obj"
				onObj = true
			elseif there then
				do
					local _t1 = nav:nodeAt(f.x, f.y, f.onLadder)
					goal = (if _t1 ~= nil then _t1 else nav:nodeBelow(f.x, (f.y or 0/0) - 4))
				end
				key = "obj"
				self.mode = "obj"
				onObj = true
			end
		end
		if not (goal and goal ~= 0 and goal ~= "") and not fight and not onObj then
			-- nothing to go on: roam - round where someone vanished, if someone did, otherwise
			-- anywhere - pausing a moment to look about
			if self.mode ~= "search" or not (self.wander and self.wander ~= 0 and self.wander ~= "") or self:wanderReached() or (self.gaveUp or 0/0) > 0 then
				self.gaveUp = 0
				local L = self.lost
				local near = function(_, n)
						return math.abs(((n.cx or 0/0) + 0.5 or 0/0) * 16 - (L.x or 0/0)) < 128 and math.abs(((n.cy or 0/0) + 1 or 0/0) * 16 - (L.y or 0/0)) < 80
					end
				-- (with nothing to go on, it tends to drift toward where the fighting is: a big map doesn't leave it wandering alone)
				local foe = (if not L and math.random() < 0.65 then M.pick2(nil, G_.fighters:filter(function(_, o)
							return ((if o.alive and o.alive ~= 0 and o.alive ~= "" and o.alive == o.alive then not JS.truthy(JS.get(o, "hidden", "get_hidden")) else o.alive)) and G_:foes(f, o)
						end)) else nil)
				local by = (if foe and foe ~= 0 and foe ~= "" and foe == foe then function(_, n)
							return math.abs(((n.cx or 0/0) + 0.5 or 0/0) * 16 - (foe.x or 0/0)) < 144 and math.abs(((n.cy or 0/0) + 1 or 0/0) * 16 - (foe.y or 0/0)) < 96
						end else foe)
				local spots = nav.standable:filter(function(_, n) return (math.abs((n.cx or 0/0) * 16 - (f.x or 0/0)) > 64 and (not L or near(nil, n))) and (not by or by(nil, n)) end)
				if not (JS.len(spots) and JS.len(spots) ~= 0 and JS.len(spots) ~= "") then
					spots = nav.standable:filter(function(_, n) return math.abs((n.cx or 0/0) * 16 - (f.x or 0/0)) > 96 end)
				end
				self.wander = M.pick2(nil, spots)
				self.pauseT = (if L then M.rand(nil, 0.1, 0.4) else M.rand(nil, 0.3, 0.8))
			end
			self.mode = "search"
			goal = self.wander
			key = self.wander
			sprint = (not not self.lost or ((if self.wander and self.wander ~= 0 and self.wander ~= "" and self.wander == self.wander then math.abs(((self.wander.cx or 0/0) + 0.5 or 0/0) * 16 - (f.x or 0/0)) > 200 else self.wander))) and ((f.stamina or 0/0) > 60)
		end
		-- ---- aim ----
		if vis and vis ~= 0 and vis ~= "" then
			if (self.seen or 0/0) <= (dt or 0/0) then
				self.aimErr = (M.rand(nil, -0.3, 0.3) or 0/0) / (self.skill or 0/0)
			end
			self.aimErr = (self.aimErr or 0/0) * math.exp((-1.6) * (self.skill or 0/0) * (dt or 0/0))
			local lead
			do
				local _t2 = (t.vx or 0/0) * (dist or 0/0)
				local _t1 = w and w.def.bulletSpeed
				lead = _t2 / ((if _t1 ~= nil then _t1 else 700) or 0/0) * 0.5
			end
			-- a hand that wanders: it comes on to them and drifts off again, so some shots go home and some don't (the
			-- better the bot, the less it wanders)
			local wander = (math.sin((G_.time or 0/0) * 1.9 + (self.aggro or 0/0) * 20) + 0.6 * math.sin((G_.time or 0/0) * 4.3 + (self.aggro or 0/0) * 50)) * 0.06 / ((self.skill or 0/0)) ^ 1.6
			local want = ((math.atan2(aimY - (s.y or 0/0), ((t.x or 0/0) + lead or 0/0) - (s.x or 0/0)) + (self.aimErr or 0/0) or 0/0) + wander or 0/0) + (M.rand(nil, -0.025, 0.025) or 0/0)
			local d = math.atan2(math.sin((want or 0/0) - (self.aim or 0/0)), math.cos((want or 0/0) - (self.aim or 0/0)))
			self.aim = (self.aim or 0/0) + math.max((-7) * (dt or 0/0), math.min(7 * (dt or 0/0), d))
			c.aim = self.aim
			c.target = {x = (s.x or 0/0) + math.cos((self.aim or 0/0)) * (dist or 0/0), y = (s.y or 0/0) + math.sin((self.aim or 0/0)) * (dist or 0/0)}
		else
			-- someone it knows about, seen a moment ago: its gun stays on where they were, ready for when they
			-- show again. Otherwise it looks the way it's going (and only glances back when it's just looking about)
			local k = (if t and t ~= 0 and t ~= "" and t == t then self.known:get(t) else t)
			local fresh = ((if k and k ~= 0 and k ~= "" and k == k then (G_.time or 0/0) - (k.t or 0/0) < 2.5 else k)) and (JS.hypot((k.x or 0/0) - (f.x or 0/0), (k.y or 0/0) - (f.y or 0/0)) > 20)
			local want
			if fresh then
				want = math.atan2((k.y or 0/0) - 12 - (s.y or 0/0), (k.x or 0/0) - (s.x or 0/0))
			else
				local dir = (if math.abs((f.vx or 0/0)) > 20 then math.sign((f.vx or 0/0)) else f.facing)
				if self.mode == "search" and (self.lookT or 0/0) <= 0 and math.random() < (dt or 0/0) * 0.1 then
					self.lookT = M.rand(nil, 0.5, 0.9)
				end
				want = (if ((if self.mode == "search" and (self.lookT or 0/0) > 0 then -(dir or 0/0) else dir) or 0/0) > 0 then 0 else 3.141592653589793)
			end
			self.aim = (self.aim or 0/0) + math.atan2(math.sin((want or 0/0) - (self.aim or 0/0)), math.cos((want or 0/0) - (self.aim or 0/0))) * math.min(1, (dt or 0/0) * 8)
			c.aim = self.aim
		end
		-- ---- shoot: in bursts, with a beat to react first ----
		if armed and vis and vis ~= 0 and vis ~= "" and (self.seen or 0/0) > (self.react or 0/0) and not JS.truthy(JS.get(f, "phantom", "get_phantom")) then
			local range = (if w.def.cls == "shotgun" then 170 else (if w.def.range ~= nil then w.def.range else 520))
			if (self.burstT or 0/0) <= (-0.15) and math.random() < (dt or 0/0) * 4 then
				self.burstT = (if w.def.auto and w.def.auto ~= 0 and w.def.auto ~= "" then M.rand(nil, 0.3, 0.8) else M.rand(nil, 0.5, 1.2))
				self.aimErr = (M.rand(nil, -0.14, 0.14) or 0/0) / (self.skill or 0/0)
			end
			if (dist or 0/0) < (range or 0/0) and math.abs((self.aimErr or 0/0)) < 0.15 and (self.burstT or 0/0) > 0 then
				if w.def.auto and w.def.auto ~= 0 and w.def.auto ~= "" and not (w.def.burst and w.def.burst ~= 0 and w.def.burst ~= "") then
					c.fire = true
				elseif (self.shotT or 0/0) <= 0 then
					-- a shot at a time, with a beat between - a long one, and the aim to find again, after a sniper's
					local sniper = w.def.cls == "sniper"
					c.fire = true
					self.shotT = ((if sniper then M.rand(nil, 1.1, 2) else M.rand(nil, 0.25, 0.7)) or 0/0) / (self.skill or 0/0)
					self.aimErr = (M.rand(nil, -0.1, 0.1) or 0/0) / (self.skill or 0/0)
				end
			end
		end
		-- a drum that'd go up right beside it, in the way of the shot: not that shot (it took itself out with them)
		if c.fire and c.aim ~= nil then
			local ax = math.cos((c.aim or 0/0))
			local ay = math.sin((c.aim or 0/0))
			for _, p in JS.of(G_.props) do
				if p.dead and p.dead ~= 0 and p.dead ~= "" or not (p.explosive and p.explosive ~= 0 and p.explosive ~= "") then
					continue
				end
				local px = (p.x or 0/0) - (s.x or 0/0)
				local py = (p.y or 0/0) - (JS.get(p, "h", "get_h") or 0/0) / 2 - (s.y or 0/0)
				local along = px * ax + py * ay
				if along > (-4) and along < math.min((dist or 0/0), 100) and math.abs(px * ay - py * ax) < (p.w or 0/0) / 2 + 6 then
					c.fire = false
					break
				end
			end
		end
		if w and w ~= 0 and w ~= "" and (w.ammo or 0/0) <= 0 and (JS.get(w, "reserve", "get_reserve") or 0/0) > 0 then
			c.reload = true
		end
		if w and w ~= 0 and w ~= "" and not (vis and vis ~= 0 and vis ~= "") and (w.ammo or 0/0) < (JS.get(w, "magSize", "get_magSize") or 0/0) * 0.5 and (JS.get(w, "reserve", "get_reserve") or 0/0) > 0 then
			c.reload = true
		end
		-- which slot: the best gun with ammo, otherwise the melee weapon / fists
		local slot = (if armed then f:slotFor(w.def) else 1)
		c.slot = (if not (f.cloak and f.cloak ~= 0 and f.cloak ~= "") and not (f.quick and f.quick ~= 0 and f.quick ~= "") and slot ~= f.slot then slot else 0)
		-- no gun: close in and hit them (combos with whatever's in slot 1)
		local reach = (JS.get(f.melee.def, "reach", "get_reach") or 0/0) + 2
		if t and t ~= 0 and t ~= "" and not armed and vis and vis ~= 0 and vis ~= "" then
			do
				local _t1 = nav:nodeAt(t.x, t.y, t.onLadder)
				goal = (if _t1 ~= nil then _t1 else goal)
			end
			key = t
			sprint = (dist or 0/0) < 200
			fight = false
		end
		if t and t ~= 0 and t ~= "" and not armed and math.abs((t.x or 0/0) - (f.x or 0/0)) < (reach or 0/0) and math.abs((t.y or 0/0) - (f.y or 0/0)) < 18 then
			c.fire = true
			-- (right on top of them: as it's facing - which side of it they're on means nothing that close, a hit's a hit)
			c.aim = (if math.abs((t.x or 0/0) - (f.x or 0/0)) < 8 then (if (f.facing or 0/0) > 0 then 0 else 3.141592653589793) else math.atan2((t.y or 0/0) - 14 - (s.y or 0/0), (t.x or 0/0) - (s.x or 0/0)))
		end
		-- with a gun but someone right up close: a quick melee to knock it out of their hands
		if t and t ~= 0 and t ~= "" and armed and vis and vis ~= 0 and vis ~= "" and math.abs((t.x or 0/0) - (f.x or 0/0)) < 18 and math.abs((t.y or 0/0) - (f.y or 0/0)) < 16 and (self.punchT or 0/0) <= 0 and ((t.lastFireT or 0/0) < 0.5 or math.random() < 0.3) then
			c.melee = true
			c.fire = false
			self.punchT = M.rand(nil, 0.5, 1.1)
			c.aim = (if (t.x or 0/0) > (f.x or 0/0) then 0 else 3.141592653589793)
		end
		local k = (if f.cloak and f.cloak ~= 0 and f.cloak ~= "" and not (f.cloak.out and f.cloak.out ~= 0 and f.cloak.out ~= "") then f.cloak else nil)
		if k and k ~= 0 and k ~= "" and t and t ~= 0 and t ~= "" and not (self.flee and self.flee ~= 0 and self.flee ~= "") then
			-- in behind them - their back is a critical - and the stab (a dash in from up to 64 px)
			local bx = (t.x or 0/0) - ((if t.facing and t.facing ~= 0 and t.facing ~= "" and t.facing == t.facing then t.facing else 1) or 0/0) * 16
			do
				local _t1 = nav:nodeBelow(bx, (t.y or 0/0) - 4)
				local _t2 = (if _t1 ~= nil then _t1 else nav:nodeAt(t.x, t.y, t.onLadder))
				goal = (if _t2 ~= nil then _t2 else goal)
			end
			key = "stab"
			fight = false
			sprint = false
			c.fire = false
			local behind = ((f.x or 0/0) - (t.x or 0/0)) * ((if t.facing and t.facing ~= 0 and t.facing ~= "" and t.facing == t.facing then t.facing else 1) or 0/0) < 0
			if not (k.used and k.used ~= 0 and k.used ~= "") and JS.hypot((t.x or 0/0) - (f.x or 0/0), (t.y or 0/0) - (f.y or 0/0)) < (if behind then 56 else 30) and JS.truthy(G_:los(f.x, (f.y or 0/0) - 14, t.x, (t.y or 0/0) - 14)) then
				c.fire = true
				c.aim = math.atan2((t.y or 0/0) - 14 - (s.y or 0/0), (t.x or 0/0) - (s.x or 0/0))
			end
		elseif k and k ~= 0 and k ~= "" and self.flee and self.flee ~= 0 and self.flee ~= "" and t and t ~= 0 and t ~= "" then
			if not (self.spot and self.spot ~= 0 and self.spot ~= "") or (self.spotT or 0/0) <= 0 or self.mode ~= "retreat" then
				self.spot = self:coverFrom(t, true)
				self.spotT = 2
				self.spotFor = "retreat"
			end
			goal = self.spot
			key = "retreat"
			fight = false
			self.mode = "retreat"
			c.fire = false
		end
		if f.veil and f.veil ~= 0 and f.veil ~= "" and t and t ~= 0 and t ~= "" then
			-- the double's drawing their fire: unseen, get round behind them - and only then attack (which ends it)
			local behind = ((f.x or 0/0) - (t.x or 0/0)) * ((if t.facing and t.facing ~= 0 and t.facing ~= "" and t.facing == t.facing then t.facing else 1) or 0/0) < 0
			local there = (behind and (math.abs((t.x or 0/0) - (f.x or 0/0)) < 140)) and (math.abs((t.y or 0/0) - (f.y or 0/0)) < 30)
			if not there and (f.veil.t or 0/0) > 0.4 then
				c.fire = false
				c.melee = false
				c.grenade = false
				do
					local _t1 = nav:nodeBelow((t.x or 0/0) - ((if t.facing and t.facing ~= 0 and t.facing ~= "" and t.facing == t.facing then t.facing else 1) or 0/0) * 70, (t.y or 0/0) - 4)
					goal = (if _t1 ~= nil then _t1 else goal)
				end
				key = "flank"
				fight = false
				sprint = true
			end
		end
		-- a grenade at someone in the open, not too close
		if vis and vis ~= 0 and vis ~= "" and not (k and k ~= 0 and k ~= "") and not (f.veil and f.veil ~= 0 and f.veil ~= "") and (f.grenades or 0/0) > 0 and (self.nadeT or 0/0) <= 0 and (dist or 0/0) > 80 and (dist or 0/0) < 230 and f.onGround and f.onGround ~= 0 and f.onGround ~= "" and math.random() < 0.5 then
			local ga = math.atan2(aimY - (s.y or 0/0) - (dist or 0/0) * 0.35, (t.x or 0/0) - (s.x or 0/0))
			local mx = (s.x or 0/0) + math.cos(ga) * (dist or 0/0) * 0.5
			local my = (s.y or 0/0) + math.sin(ga) * (dist or 0/0) * 0.5
			-- (only with room for the lob: under a low ceiling it came straight back down at its feet)
			if JS.truthy(G_:los(s.x, s.y, mx, my)) and JS.truthy(G_:los(mx, my, t.x, (t.y or 0/0) - 12)) then
				c.grenade = true
				c.aim = ga
			end
			self.nadeT = M.rand(nil, 7, 13)
		end
		-- dodge when shot at
		if vis and vis ~= 0 and vis ~= "" and not (k and k ~= 0 and k ~= "") and (t.lastFireT or 0/0) < 0.15 and (self.rollT or 0/0) <= 0 and f.onGround and f.onGround ~= 0 and f.onGround ~= "" and math.random() < 0.04 then
			c.roll = true
			c.move = (if math.random() < 0.5 then -1 else 1)
			self.rollT = M.rand(nil, 2, 4)
		end
		-- the skill: Q when it's worth it, and whatever it wants pressed while it's going - and of its feet: at them, or away
		local plan = self:useSkill(c, t, vis, dist, hpK, enemies)
		if plan == "chase" and t and t ~= 0 and t ~= "" then
			do
				local _t1 = nav:nodeAt(t.x, t.y, t.onLadder)
				local _t2 = (if _t1 ~= nil then _t1 else nav:nodeBelow(t.x, (t.y or 0/0) - 4))
				goal = (if _t2 ~= nil then _t2 else goal)
			end
			key = t
			fight = false
			sprint = true
		elseif plan == "away" and t and t ~= 0 and t ~= "" then
			if not (self.spot and self.spot ~= 0 and self.spot ~= "") or self.spotFor ~= "retreat" or (self.spotT or 0/0) <= 0 then
				self.spot = self:coverFrom(t, true)
				self.spotT = 2
				self.spotFor = "retreat"
			end
			goal = (if self.spot ~= nil then self.spot else goal)
			key = "retreat"
			fight = false
			sprint = true
		end
		-- the purple card: it's safe only until it attacks - it holds its fire and gets out of there, or round to a better place
		if JS.truthy(JS.get(f, "phantom", "get_phantom")) then
			c.fire = false
			c.melee = false
			c.grenade = false
		end
		-- in wraith form itself: nothing that would end it. And no wasting shots on someone else's: they go through.
		if f.wraith and f.wraith ~= 0 and f.wraith ~= "" or JS.truthy(t and t.wraith) or JS.truthy(t and t.phase) or JS.truthy(t and t.jump) then
			c.fire = false
			c.melee = false
			c.grenade = false
			c.throwWeapon = false
		end
		-- into a deflect field: every shot comes back - it holds its fire till the blade's drawn
		if (t and t.deflect and t.deflect.phase) == "guard" and JS.hypot((t.x or 0/0) - (f.x or 0/0), (t.y or 0/0) - (f.y or 0/0)) < 360 then
			c.fire = false
		end
		if f.wraith and f.wraith ~= 0 and f.wraith ~= "" then
			c.roll = false
		end
		-- a shield up close is about to go off: not stood right next to it, if it can shoot from further off
		self.backOff = not not (t and t ~= 0 and t ~= "" and t.barrier and t.barrier ~= 0 and t.barrier ~= "" and armed and vis and vis ~= 0 and vis ~= "" and (dist or 0/0) < 80 and (t.barrier.t or 0/0) < 2.5)
		if fight and f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" then
			fight = false
			do
				local _t1 = nav:nodeAt(t.x, t.y, t.onLadder)
				goal = (if _t1 ~= nil then _t1 else nav:nodeBelow(t.x, t.y))
			end
			key = t
			self.mode = "hunt"
		end
		-- the blue card: it runs (it's cheap); the green: it keeps out of it while it heals, if it's hurt
		if JS.truthy(f.card and JS.get(f.card, "on", "get_on")) and f.card.kind == "blue" then
			sprint = true
		end
		if JS.truthy(f.card and JS.get(f.card, "on", "get_on")) and f.card.kind == "green" and hpK < 0.5 and vis and vis ~= 0 and vis ~= "" then
			self.spot = (if self.spot and self.spot ~= 0 and self.spot ~= "" and self.mode == "retreat" and (self.spotT or 0/0) > 0 then self.spot else self:coverFrom(t, true))
			self.spotT = math.max((self.spotT or 0/0), 1)
			self.spotFor = "retreat"
			goal = (if self.spot ~= nil then self.spot else goal)
			key = "retreat"
			fight = false
			self.mode = "retreat"
			sprint = true
		end
		-- (and red: it stays in the fight whatever its health - that's what it's for)
		if fight then
			self:duel(dt, c, t)
		elseif (self.pauseT or 0/0) > 0 and self.mode == "search" and not (f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "") then
			if not c.roll then
				c.move = 0
			end
		else
			if key ~= self.goalKey then
				self.repath = 0
			end
			self.goalKey = key
			local rolled = c.move
			self:follow(dt, c, goal)
			self:progress(dt, c, goal, key)
			if c.roll then
				c.move = rolled
			end
			c.sprint = (sprint or self.runJump) and ((f.stamina or 0/0) > 30)
			self.runJump = false
		end
		if self.backOff and f.onGround and f.onGround ~= 0 and f.onGround ~= "" and not c.roll then
			do
				local _t1 = -math.sign((t.x or 0/0) - (f.x or 0/0))
				c.move = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else c.move)
			end
		end
		if self.mode == "search" and f.onGround and f.onGround ~= 0 and f.onGround ~= "" and c.move and c.move ~= 0 and c.move == c.move and (self.hopT or 0/0) <= 0 and not JS.truthy(self.path[0] and JS.S.match(self.path[0].edge.kind, JS.regex("/drop|climb/"))) then
			self.hopT = M.rand(nil, 8, 16)
			if JS.truthy(self:safeAhead(c.move)) then
				c.jump = true
				self.holdT = (if math.random() < 0.5 then 0.4 else 0)
			end
		end
		if not fight then
			self:obstacles(dt, c)
			self:unjitter(dt, c)
			self:reach(dt, c, key)
		end
		-- (going at them with something in hand, on their floor and near: straight in, whatever the route says)
		if plan == "chase" and t and t ~= 0 and t ~= "" and vis and vis ~= 0 and vis ~= "" and f.onGround and f.onGround ~= 0 and f.onGround ~= "" and math.abs((t.y or 0/0) - (f.y or 0/0)) < 24 and math.abs((t.x or 0/0) - (f.x or 0/0)) < 140 and not c.roll then
			do
				local _t1 = math.sign((t.x or 0/0) - (f.x or 0/0))
				c.move = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
			end
			c.sprint = true
		end
		-- a grenade about to go off close by - anyone's, its own too (thrown at someone close, it walked on to it
		-- making for its next spot): away from it
		local nade = G_.grenades and G_.grenades:find(function(_, g)
					return g.kind ~= "impact" and (g.t or 0/0) < 1.3 and math.abs((g.x or 0/0) - (f.x or 0/0)) < 85 and math.abs((g.y or 0/0) - ((f.y or 0/0) - 10)) < 60
				end)
		if nade and nade ~= 0 and nade ~= "" and f.onGround and f.onGround ~= 0 and f.onGround ~= "" and not (f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "") and not c.roll then
			do
				local _t1 = math.sign((f.x or 0/0) - (nade.x or 0/0))
				c.move = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
			end
			c.sprint = (f.stamina or 0/0) > 20
		end
		self:dodge(c)
		self:jumpThrough(c)
		self:airControl(c)
		self:avoidAcid(c)
		self:unstick(dt, c)
		-- a jump it means: held right up (and the second one at the top, if it has to go higher)
		if (self.holdT or 0/0) > 0 then
			self.holdT = (self.holdT or 0/0) - (dt or 0/0)
			c.jumpHeld = true
			if self.dj and not (f.onGround and f.onGround ~= 0 and f.onGround ~= "") and not (f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "") and (f.vy or 0/0) > (-40) and (f.airJumps or 0/0) > 0 then
				c.jump = true
				self.dj = false
			end
		end
		if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and (self.holdT or 0/0) <= 0 then
			self.dj = false
		end
		if f.hook and f.hook ~= 0 and f.hook ~= "" and f.hook.state ~= "back" then
			c.jump = false
		end
		-- Turned round just now: it doesn't turn straight back. (Someone right overhead or crossing it had it
		-- flipping from side to side every moment.) It's a beat before it can turn on them and shoot.
		self.turnT = (self.turnT or 0/0) - (dt or 0/0)
		if c.aim ~= nil and not (f.roll and f.roll ~= 0 and f.roll ~= "") and not (self.smash and self.smash ~= 0 and self.smash ~= "") then
			local side = math.cos((c.aim or 0/0))
			if math.abs(side) > 0.15 and math.sign(side) ~= f.facing then
				if (self.turnT or 0/0) > 0 then
					c.aim = 3.141592653589793 - (c.aim or 0/0)
					c.target = nil
					c.fire = false
					do
					local _t1 = M_arena_skills.SKILLS[JS.get(f, "usingSkill", "get_usingSkill")]
						if (_t1 and _t1.aim) ~= "self" then
							c.skill = false
						end
					end
				else
					self.turnT = 0.5
				end
			end
		end
		return c
	end

	-- Which way to press to get to x: none once it's near enough - or near enough that, letting go now,
	-- it slides to a stop there. (Pressing right up to it, it went past, turned back, went past...)
	M.Bot.prototype.toward = function(self, x, near)
		if near == nil then
			near = 4
		end
		local f = self.f
		local d = (x or 0/0) - (f.x or 0/0)
		local coast = (if f.onGround and f.onGround ~= 0 and f.onGround ~= "" then (f.vx or 0/0) * (f.vx or 0/0) / 2500 else 0)
		if math.abs(d) <= (near or 0/0) then
			return 0
		end
		if math.sign((f.vx or 0/0)) == math.sign(d) and math.abs(d) <= coast + 2 then
			return 0
		end
		return math.sign(d)
	end

	-- The prop it's standing on (if it is).
	M.Bot.prototype.propUnder = function(self)
		local f = self.f
		local _t1 = self.game.props:find(function(_, p)
			local _t1 = not (p.dead and p.dead ~= 0 and p.dead ~= "") and p.block
			return (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then math.abs((JS.get(p, "box", "get_box").t or 0/0) - (f.y or 0/0)) < 3 else _t1)) and ((f.x or 0/0) > (JS.get(p, "box", "get_box").l or 0/0) - 5)) and ((f.x or 0/0) < ((JS.get(p, "box", "get_box").r or 0/0) + 5 or 0/0))
		end)
		return (if _t1 ~= nil then _t1 else nil)
	end

	-- A prop (crate, cabinet, shelf...) standing in its way, at body height, just ahead.
	M.Bot.prototype.propAhead = function(self, dir)
		local f = self.f
		for _, p in JS.of(self.game.props) do
			if p.dead and p.dead ~= 0 and p.dead ~= "" or not (p.block and p.block ~= 0 and p.block ~= "") then
				continue
			end
			local b = JS.get(p, "box", "get_box")
			if (b.t or 0/0) > (f.y or 0/0) - 3 or (b.b or 0/0) < (f.y or 0/0) - 24 then
				continue
			end
			local gap = (if (dir or 0/0) > 0 then (b.l or 0/0) - ((f.x or 0/0) + 5 or 0/0) else (f.x or 0/0) - 5 - (b.r or 0/0))
			if gap > (-3) and gap < 10 then
				return p
			end
		end
		return nil
	end

	-- Something in the way: jump it - a full jump, a double one for the tall things - and if
	-- that doesn't get it over (twice), or it's too tall to jump, knock it about till it breaks.
	M.Bot.prototype.obstacles = function(self, dt, c)
		local f = self.f
		local G_ = self.game
		local p = (if self.smash and self.smash ~= 0 and self.smash ~= "" and not (self.smash.dead and self.smash.dead ~= 0 and self.smash.dead ~= "") then self.smash else (if c.move and c.move ~= 0 and c.move ~= "" and f.onGround and f.onGround ~= 0 and f.onGround ~= "" then self:propAhead(math.sign((c.move or 0/0))) else nil))
		if not (p and p ~= 0 and p ~= "") then
			self.smash = nil
			return
		end
		if (self.leave:get(p) or 0/0) > (G_.time or 0/0) then
			self.smash = nil
			return
		end
		local b = JS.get(p, "box", "get_box")
		local rise = (f.y or 0/0) - (b.t or 0/0)
		local dir
		do
			local _t1 = math.sign((c.move or 0/0))
			dir = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else math.sign((p.x or 0/0) - (f.x or 0/0)))
		end
		-- only what's on the way: the next step of the route past it (not a ladder or a drop this side of it)
		local step = self.path[0]
		local tx = (if step and step ~= 0 and step ~= "" and step == step then ((step.node.cx or 0/0) + 0.5 or 0/0) * 16 else step)
		local offWay = (if step and step ~= 0 and step ~= "" and step == step then (step.edge.kind == "climb" or step.edge.kind == "drop") or ((if dir > 0 then (tx or 0/0) < (b.l or 0/0) - 2 else (tx or 0/0) > ((b.r or 0/0) + 2 or 0/0))) else step)
		-- not what's in the way any more (the route's changed), or too much for it: left be
		do
		local _t3 = self.smash == p
		if _t3 then
			local _t2 = (offWay and self.mode ~= "loot")
			if not _t2 then
				self.smashT = (self.smashT or 0/0) - (dt or 0/0)
				local _t1 = self.smashT
				_t2 = (_t1 or 0/0) <= 0
			end
			_t3 = _t2
		end
			if _t3 then
				self.smash = nil
				self.leave:set(p, (G_.time or 0/0) + 8)
				self.tries = nil
				self.repath = 0
				return
			end
		end
		if self.smash ~= p and offWay then
			return
		end
		if (self.tries and self.tries.p) ~= p then
			self.tries = {p = p, n = 0}
		end
		if self.smash == p or rise > 92 or (self.tries.n or 0/0) >= 2 then
			if self.smash ~= p then
				self.smashT = 4
			end
			self.smash = p
			local dir
			do
				local _t4 = math.sign((p.x or 0/0) - (f.x or 0/0))
				dir = (if _t4 and _t4 ~= 0 and _t4 == _t4 then _t4 else f.facing)
			end
			-- right up to it - not pressed against it, nor back and forth at the edge of its reach - and turned
			-- to it the whole time, not only at each blow: between blows it looked the way it was going, and shook
			local gap = math.abs((p.x or 0/0) - (f.x or 0/0)) - (p.w or 0/0) / 2
			c.move = (if gap > 12 then dir else 0)
			c.jump = false
			c.fire = false
			c.aim = math.atan2(math.max(((b.t or 0/0) + 6 or 0/0), (f.y or 0/0) - 22) - ((f.y or 0/0) - 14), (p.x or 0/0) - (f.x or 0/0))
			c.target = nil
			self.aim = c.aim
			-- out with the melee weapon (or fists) and keep at it till it's broken - not the quick melee off the gun: that put
			-- the gun straight back after every blow, and out came the melee again a moment later, the arms flickering
			c.slot = (if f.slot ~= 1 then 1 else 0)
			c.melee = false
			if f.slot == 1 and gap < 16 then
				c.fire = true
			end
			return
		end
		if not (c.jump and c.jump ~= 0 and c.jump ~= "") and f.onGround and f.onGround ~= 0 and f.onGround ~= "" then
			if self.tries.jumped and self.tries.jumped ~= 0 and self.tries.jumped ~= "" then
				self.tries.n = (self.tries.n or 0/0) + 1
			end
			c.jump = true
			self.holdT = 0.45
			self.dj = rise > 46
			self.tries.jumped = true
		end
	end

	-- Turning back and forth over the same spot (on top of a crate, round a pickup it can't
	-- quite get at): pick a way and keep going that way a moment, off whatever it's stuck on.
	M.Bot.prototype.unjitter = function(self, dt, c)
		local f = self.f
		local dir = math.sign((c.move or 0/0))
		if (self.commit or 0/0) > 0 then
			self.commit = (self.commit or 0/0) - (dt or 0/0)
			c.move = self.commitDir
			return
		end
		if dir and dir ~= 0 and dir == dir and self.lastDir and self.lastDir ~= 0 and self.lastDir ~= "" and dir ~= self.lastDir then
			self.flips = (self.flips or 0/0) + 1
		end
		if dir and dir ~= 0 and dir == dir then
			self.lastDir = dir
		end
		do
		self.flipT = (self.flipT or 0/0) - (dt or 0/0)
		local _t1 = self.flipT
			if (_t1 or 0/0) > 0 then
				return
			end
		end
		local stuck = (self.flips or 0/0) >= 3 and math.abs((f.x or 0/0) - (self.flipX or 0/0)) < 28
		self.flipT = 1
		self.flips = 0
		self.flipX = f.x
		if not stuck then
			return
		end
		-- standing on a prop: off its nearer edge; otherwise the other way to the one it keeps trying
		local under = self:propUnder()
		do
			local _t3
			if under and under ~= 0 and under ~= "" then
				_t3 = (if (f.x or 0/0) < (under.x or 0/0) then -1 else 1)
			else
				local _t2 = -(self.lastDir or 0/0)
				_t3 = (if _t2 and _t2 ~= 0 and _t2 == _t2 then _t2 else 1)
			end
			self.commitDir = _t3
		end
		self.commit = 0.6
		self.repath = 0
		if under and under ~= 0 and under ~= "" and self.tries then
			self.tries.n = 2
		end
	end

	-- After a pickup: close to it but not getting it (up on a crate, say) - jump for it if it's
	-- above, break what's on it or in front of it, and give up on it a while if none of that works.
	M.Bot.prototype.reach = function(self, dt, c, key)
		local f = self.f
		local G_ = self.game
		if not (key and key ~= 0 and key ~= "") or key.kind == nil or not JS.truthy(JS.S.includes(G_.pickups, key)) then
			self.lootT = 0
			return
		end
		self.lootT = (self.lootT or 0/0) + (dt or 0/0)
		local dx = (key.x or 0/0) - (f.x or 0/0)
		local dy = (key.y or 0/0) - (f.y or 0/0)
		-- lying on top of a prop (a crate, a shelf) just above: jump up onto it, going its way. (Up on a
		-- floor above is the route's business - it knows the ladders and the jumps; hopping under it gets nowhere.)
		local on = dy < (-14) and dy > (-95) and math.abs(dx) < 48 and G_.props:find(function(_, p)
					local _t1 = not (p.dead and p.dead ~= 0 and p.dead ~= "") and p.block
					return (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then (key.x or 0/0) > (JS.get(p, "box", "get_box").l or 0/0) - 3 else _t1)) and ((key.x or 0/0) < ((JS.get(p, "box", "get_box").r or 0/0) + 3 or 0/0))) and (math.abs((key.y or 0/0) - (JS.get(p, "box", "get_box").t or 0/0)) < 5)
				end)
		if on and on ~= 0 and on ~= "" then
			do
				local _t1 = math.sign(dx)
				c.move = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else c.move)
			end
			if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and not (c.jump and c.jump ~= 0 and c.jump ~= "") and math.abs(dx) < 40 then
				c.jump = true
				self.holdT = 0.45
				self.dj = dy < (-50)
			end
			self.smash = nil
		elseif math.abs(dx) < 22 and math.abs(dy) < 20 then
			-- under a prop, or inside one's shape (one sat on top of it): break it open
			local over = G_.props:find(function(_, p)
					local _t1 = not (p.dead and p.dead ~= 0 and p.dead ~= "") and p.block
					return ((((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then (key.x or 0/0) > (JS.get(p, "box", "get_box").l or 0/0) - 4 else _t1)) and ((key.x or 0/0) < ((JS.get(p, "box", "get_box").r or 0/0) + 4 or 0/0))) and ((key.y or 0/0) > ((JS.get(p, "box", "get_box").t or 0/0) + 4 or 0/0))) and ((key.y or 0/0) < ((JS.get(p, "box", "get_box").b or 0/0) + 6 or 0/0))
				end)
			if over and over ~= 0 and over ~= "" and (self.lootT or 0/0) > 1 and self.smash ~= over then
				self.smash = over
				self.smashT = 4
			end
		end
		-- (where it was going and still not got it: not stood about waiting, the time's better spent elsewhere)
		if (self.lootT or 0/0) > 7 or (self.lootT or 0/0) > 2 and not (JS.len(self.path) and JS.len(self.path) ~= 0 and JS.len(self.path) ~= "") and f.onGround and f.onGround ~= 0 and f.onGround ~= "" and not (self.smash and self.smash ~= 0 and self.smash ~= "") then
			self.skip:set(key, (G_.time or 0/0) + 12)
			self.lootT = 0
			self.repath = 0
		end
	end

	-- Q, when it's worth it - each skill has its moment (BOT_SKILLS, below). While one's going: what it wants pressed for
	-- it - and returned, what it wants of the bot's feet ('chase': at them; 'away': out of their sight; or nothing).
	M.Bot.prototype.useSkill = function(self, c, t, vis, dist, hpK, enemies)
		local f = self.f
		local G_ = self.game
		local k = JS.get(f, "usingSkill", "get_usingSkill")
		local B = M.BOT_SKILLS[k]
		if not (B and B ~= 0 and B ~= "") or not (f.alive and f.alive ~= 0 and f.alive ~= "") or (f.hackedT or 0/0) > 0 then
			return nil
		end
		local s = {
				b = self,
				f = f,
				G = G_,
				c = c,
				t = t,
				vis = vis,
				dist = dist,
				hpK = hpK,
				enemies = enemies,
				aimed = (if vis and vis ~= 0 and vis ~= "" and vis == vis then math.abs((self.aimErr or 0/0)) < 0.2 else vis),
				near = enemies:filter(function(_, o) return JS.hypot((o.x or 0/0) - (f.x or 0/0), (o.y or 0/0) - (f.y or 0/0)) < 280 end),
			}
		if JS.truthy(JS.get(f, "skillBusy", "get_skillBusy")) then
			local _t1 = B.during and B.during(B, s)
			return (if _t1 ~= nil then _t1 else nil)
		end
		if (if k == "grapple" then not ((f.charges or 0/0) > 0) else (f.skillCD or 0/0) > 0) or (self.skillT or 0/0) > 0 or f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" or f.roll and f.roll ~= 0 and f.roll ~= "" then
			return nil
		end
		self.skillT = (M.rand(nil, 0.4, 0.9) or 0/0) / (self.skill or 0/0)
		if JS.truthy(B:use(s)) then
			c.skill = true
		end
		return nil
	end

	-- Something of a foe's skill coming its way (skills.js: danger): out of it. A line across the floor: up out of it as it
	-- arrives (a jump, the second one at the top); one up or down the screen, or a circle: aside, the nearer way out.
	M.Bot.prototype.dodge = function(self, c)
		local f = self.f
		if not (f.alive and f.alive ~= 0 and f.alive ~= "") or f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" or JS.truthy(JS.get(f, "skillBusy", "get_skillBusy")) and (f.ea and f.ea ~= 0 and f.ea ~= "" or f.xc and f.xc ~= 0 and f.xc ~= "" or f.jc and f.jc ~= 0 and f.jc ~= "" or f.reap and f.reap ~= 0 and f.reap ~= "") then
			return
		end
		local list = M_arena_skills.dangersTo(nil, f, self.game)
		if not (list.length and list.length ~= 0 and list.length == list.length) then
			return
		end
		list:sort(function(_, p, q) return (p.eta or 0/0) - (q.eta or 0/0) end)
		local d, eta
		do
			local _t1 = list[0]
			d = _t1.d
			eta = _t1.eta
		end
		if (eta or 0/0) > 1.1 then
			return
		end
		if d.line and d.line ~= 0 and d.line ~= "" then
			local ux = math.cos((d.a or 0/0))
			local uy = math.sin((d.a or 0/0))
			if math.abs(uy) < 0.55 then
				if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and (eta or 0/0) < 0.32 and not (c.roll and c.roll ~= 0 and c.roll ~= "") then
					c.jump = true
					self.holdT = 0.55
					self.dj = true
				end
				return
			end
			local side
			do
				local _t2 = math.sign(((f.x or 0/0) - (d.x or 0/0)) * uy - ((f.y or 0/0) - 14 - (d.y or 0/0)) * ux)
				side = (if _t2 and _t2 ~= 0 and _t2 == _t2 then _t2 else 1)
			end
			do
				local _t2 = math.sign(-uy * side)
				c.move = (if _t2 and _t2 ~= 0 and _t2 == _t2 then _t2 else 1)
			end
		else
			do
				local _t2 = math.sign((f.x or 0/0) - (d.x or 0/0))
				c.move = (if _t2 and _t2 ~= 0 and _t2 == _t2 then _t2 else (if math.random() < 0.5 then -1 else 1))
			end
		end
		c.sprint = (f.stamina or 0/0) > 15
		if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and not JS.truthy(self:safeAhead(c.move)) then
			c.move = 0
		end
	end

	-- The grapple, to get out of a fight going badly: a line up and away from them, to somewhere it bites (a ceiling, a
	-- ledge's underside, a wall) well up off the floor - out of their sight if it can be. The aim for it, or null.
	M.Bot.prototype.grappleAway = function(self, t)
		local f = self.f
		local G_ = self.game
		local L = G_.level
		local s = f:lineFrom()
		local side
		do
			local _t1 = -math.sign((t.x or 0/0) - (f.x or 0/0))
			side = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local best = nil
		local bs = -(math.huge or 0/0)
		for _, k in JS.nextItem, JS.arr({[0] = -0.25, 0, 0.3, 0.6, 0.9, 1.15, length = 6}), -1 do
			local a = (-1.5707963267948966) + side * (k or 0/0)
			local ux = math.cos(a)
			local uy = math.sin(a)
			local hit = nil
			for r = 20, 341, 4 do
				if JS.truthy(L:solidAt((s.x or 0/0) + ux * r, (s.y or 0/0) + uy * r)) then
					hit = r
					break
				end
			end
			if not (hit and hit ~= 0 and hit == hit) or (hit or 0/0) < 60 then
				continue
			end
			local x = (s.x or 0/0) + ux * ((hit or 0/0) - 12)
			local y = (s.y or 0/0) + uy * ((hit or 0/0) - 12)
			if (y or 0/0) > (f.y or 0/0) - 50 then
				continue
			end
			local score = ((f.y or 0/0) - (y or 0/0)) * 0.5 + math.abs((x or 0/0) - (t.x or 0/0)) * 0.3 + (if JS.truthy(G_:los(t.x, (t.y or 0/0) - 14, x, y)) then 0 else 90) + math.random() * 10
			if score > bs then
				bs = score
				best = a
			end
		end
		return best
	end

	M.Bot.prototype.wanderReached = function(self)
		local n = self.wander
		return math.abs(((n.cx or 0/0) + 0.5 or 0/0) * 16 - (self.f.x or 0/0)) < 10 and math.abs(((n.cy or 0/0) + 1 or 0/0) * 16 - (self.f.y or 0/0)) < 10
	end

	-- A spot near by to fight from: behind a crate / drum if there's one between
	-- it and the target, otherwise somewhere at a good range. away: one out of
	-- the target's sight instead.
	M.Bot.prototype.coverFrom = function(self, t, away)
		if away == nil then
			away = false
		end
		local f = self.f
		local G_ = self.game
		local nav = G_.nav
		local here = nav:nodeAt(f.x, f.y, f.onLadder)
		if not (here and here ~= 0 and here ~= "") then
			return nil
		end
		local best = nil
		local bs = -(math.huge or 0/0)
		do
			for _, n in JS.of(nav.standable) do
				local dx = (n.cx or 0/0) - (here.cx or 0/0)
				local dy = (n.cy or 0/0) - (here.cy or 0/0)
				if math.abs(dx) > (if away then 10 else 5) or math.abs(dy) > (if away then 6 else 0) then
					continue
				end
				local x = ((n.cx or 0/0) + 0.5 or 0/0) * 16
				local y = ((n.cy or 0/0) + 1 or 0/0) * 16
				local toT = math.abs((t.x or 0/0) - x)
				local seen = G_:los(t.x, (t.y or 0/0) - 12, x, y - 12)
				local score = -math.abs(dx) * 0.6 - math.abs(dy)
				if away then
					score = score + ((if seen and seen ~= 0 and seen ~= "" then -30 else 20) + toT * 0.03)
				else
					local pref
					do
						local _t1 = JS.get(f, "weapon", "get_weapon")
						local _t3
						if (_t1 and _t1.def.cls) == "shotgun" then
							_t3 = 70
						else
							local _t2 = JS.get(f, "weapon", "get_weapon")
							_t3 = (if (_t2 and _t2.def.cls) == "sniper" then 260 else 150 - (self.aggro or 0/0) * 60)
						end
						pref = _t3
					end
					score = score - math.abs(toT - pref) * 0.08
					if not (seen and seen ~= 0 and seen ~= "") then
						score = score - 15
					end
					-- a crate just on the target's side of it
					for _, p in JS.of(G_.props) do
						if not (p.dead and p.dead ~= 0 and p.dead ~= "") and math.abs((p.y or 0/0) - y) < 4 and math.sign((p.x or 0/0) - x) == math.sign((t.x or 0/0) - x) and math.abs((p.x or 0/0) - x) < 16 then
							score = score + 8
						end
					end
					if n == here then
						score = score - 2
					end
				end
				score = score + math.random() * 2
				if score > bs then
					bs = score
					best = n
				end
			end
		end
		return best
	end

	-- In a gunfight: stand and shoot, then shift to another spot (behind cover if
	-- there is some), hop now and then.
	M.Bot.prototype.duel = function(self, dt, c, t)
		local f = self.f
		-- (the spot it had, kept till its time's up - not a new one every time it comes back to the fight. But not one
		-- picked to get away from them (a retreat's), nor one it's since left well behind: it turned round for those)
		local far = (if self.spot and self.spot ~= 0 and self.spot ~= "" and self.spot == self.spot then math.abs(((self.spot.cx or 0/0) + 0.5 or 0/0) * 16 - (f.x or 0/0)) > 96 else self.spot)
		if not (self.spot and self.spot ~= 0 and self.spot ~= "") or (self.spotT or 0/0) <= 0 or self.spotFor ~= "fight" or far then
			self.spot = self:coverFrom(t)
			self.spotT = M.rand(nil, 1.2, 2.6)
			self.spotFor = "fight"
		end
		self.mode = "fight"
		self.path = JS.arr({length = 0})
		if self.spot and self.spot ~= 0 and self.spot ~= "" then
			local x = ((self.spot.cx or 0/0) + 0.5 or 0/0) * 16
			if not (c.roll and c.roll ~= 0 and c.roll ~= "") then
				c.move = (if (self.burstT or 0/0) <= 0 then self:toward(x, 4) else 0)
			end
		end
		-- shot at while moving to its next spot: now and then a jump to throw their aim (never a hop on the spot)
		if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and c.move and c.move ~= 0 and c.move ~= "" and (t.lastFireT or 0/0) < 0.2 and math.random() < 0.012 and JS.truthy(self:safeAhead(c.move)) then
			c.jump = true
			self.holdT = 0.4
		end
	end

	-- Is there floor (not acid) under the next step that way?
	M.Bot.prototype.safeAhead = function(self, dir)
		local f = self.f
		local nav = self.game.nav
		local cx = math.floor(((f.x or 0/0) + math.sign((dir or 0/0)) * 24 or 0/0) / 16)
		local cy = math.floor(((f.y or 0/0) - 1) / 16)
		local _t1 = nav:stand(cx, cy)
		return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else nav:land(cx, cy) ~= nil)
	end

	-- In the air over the acid (knocked off, or a jump gone wrong): steer for the nearest floor, jump again.
	M.Bot.prototype.airControl = function(self, c)
		local f = self.f
		local nav = self.game.nav
		if f.onGround and f.onGround ~= 0 and f.onGround ~= "" or f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" then
			self.airSide = nil
			return
		end
		local cy = math.max(0, math.floor(((f.y or 0/0) - 1) / 16))
		-- nowhere to land down there (the vat, the open air) - a wall ahead isn't that: it just stops it where it is
		local doomed = function(_, x)
				local cx = math.floor((x or 0/0) / 16)
				if not JS.truthy(nav:free(cx, cy)) then
					cx = math.floor((f.x or 0/0) / 16)
				end
				return nav:land(cx, cy) == nil and not JS.truthy(nav:stand(cx, cy))
			end
		-- already making for a floor to save itself: on that way till it lands (taking turns with the jump's
		-- own aim, it went back and forth)
		if self.airSide and self.airSide ~= 0 and self.airSide ~= "" then
			c.move = self.airSide
			if (f.airJumps or 0/0) > 0 and (f.vy or 0/0) > (-40) then
				c.jump = true
				c.jumpHeld = true
			end
			return
		end
		-- on a planned jump (over the vat, say): keep going for where it's meant to land
		-- while it's still up at that height - turning back is what made it hop on the spot
		local j = self.jumping
		local jx = j and (((j.edge.to.cx or 0/0) + 0.5 or 0/0) * 16)
		local jy = j and (((j.edge.to.cy or 0/0) + 1 or 0/0) * 16)
		if j and ((f.vy or 0/0) < 0 or (f.y or 0/0) < ((jy or 0/0) + 4 or 0/0)) then
			-- (a jump pad's throw: straight up until it's clear - see follow. Right over where it's coming down: hands
			-- off - steering for the very middle, it went left, right, left all the way up)
			if j.edge.kind ~= "pad" then
				c.move = (if math.abs((jx or 0/0) - (f.x or 0/0)) <= 6 then 0 else math.sign((jx or 0/0) - (f.x or 0/0)))
			end
			return
		end
		if not doomed(nil, (f.x or 0/0) + (f.vx or 0/0) * 0.25) then
			return
		end
		-- falling short: make for the nearest floor, the landing side first
		local best = (if self.airSide ~= nil then self.airSide else nil)
		local sides
		do
			local _t4
			if j then
				local _t1 = math.sign((jx or 0/0) - (f.x or 0/0))
				local _t3 = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
				local _t2 = math.sign((jx or 0/0) - (f.x or 0/0))
				_t4 = JS.arr({[0] = _t3, (-(if _t2 and _t2 ~= 0 and _t2 == _t2 then _t2 else 1)), length = 2})
			else
				_t4 = JS.arr({[0] = -1, 1, length = 2})
			end
			sides = _t4
		end
		do
			local d = 1
			while d < 12 and best == nil do
				do
					for _, s in JS.nextItem, sides, -1 do
						if best == nil and not doomed(nil, (f.x or 0/0) + (s or 0/0) * d * 16) then
							best = s
						end
					end
				end
				d = d + 1
			end
		end
		if best == nil then
			return
		end
		self.airSide = best
		c.move = best
		if (f.airJumps or 0/0) > 0 and (f.vy or 0/0) > (-40) then
			c.jump = true
			c.jumpHeld = true
		end
	end

	-- Not getting any closer to where it's going, for a while (whatever the reason): that step of the route's
	-- no good for now, and if it was only roaming or fetching something, somewhere else will do.
	M.Bot.prototype.progress = function(self, dt, c, goal, key)
		local f = self.f
		local G_ = self.game
		if not (goal and goal ~= 0 and goal ~= "") then
			return
		end
		local d = math.abs(((goal.cx or 0/0) + 0.5 or 0/0) * 16 - (f.x or 0/0)) + math.abs(((goal.cy or 0/0) + 1 or 0/0) * 16 - (f.y or 0/0))
		if goal ~= self.nearGoal then
			self.nearGoal = goal
			self.nearD = d
			self.noWay = 0
			return
		end
		if d < (self.nearD or 0/0) - 10 then
			self.nearD = d
			self.noWay = 0
			return
		end
		do
		self.noWay = (self.noWay or 0/0) + (dt or 0/0)
		local _t1 = self.noWay
			if (_t1 or 0/0) < 3 then
				return
			end
		end
		self.noWay = 0
		self.nearD = math.huge
		if self.path[0] and self.path[0] ~= 0 and self.path[0] ~= "" then
			self.failed:set(self.path[0].edge, (G_.time or 0/0) + 12)
		end
		self.repath = 0
		if self.mode == "search" then
			self.gaveUp = 1
		elseif (key and key.kind) ~= nil and JS.truthy(JS.S.includes(G_.pickups, key)) then
			self.skip:set(key, (G_.time or 0/0) + 12)
		elseif self.mode == "hunt" and self.target and self.target ~= 0 and self.target ~= "" then
			self.known:delete(self.target)
			self.target = nil
		end
		if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and not (f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "") then
			self.commit = 0.4
			self.commitDir = (if math.random() < 0.5 then -1 else 1)
		end
	end

	-- Thrown by a jump pad: it's never seen standing on one (it's up in the air again the moment it's down), so the
	-- route's worked out from the pad here and now. It goes on where the route goes, or anywhere else it can get to.
	M.Bot.prototype.padThrow = function(self, goal)
		local f = self.f
		local nav = self.game.nav
		local now = self.game.time
		local cx = math.floor((f.x or 0/0) / 16)
		local cy = math.floor(((f.y or 0/0) - 1) / 16)
		local pad = nil
		do
			local d = 0
			while d <= 4 and not (pad and pad ~= 0 and pad ~= "") do
				do
					if JS.truthy(nav.pads:has(nav:id(cx, cy + d))) then
						pad = nav.nodes:get(nav:id(cx, cy + d))
					end
				end
				d = d + 1
			end
		end
		if not (pad and pad ~= 0 and pad ~= "") then
			return
		end
		-- (came down on it again: that throw was no good)
		if (self.jumping and self.jumping.edge.kind) == "pad" then
			self.failed:set(self.jumping.edge, (now or 0/0) + 15)
		end
		local avoid = G.Set.new()
		for _, _v in JS.of(self.failed) do
			local e, until_ = _v[0], _v[1]
			if (until_ or 0/0) > (now or 0/0) then
				avoid:add(e)
			end
		end
		local route = (if goal and goal ~= 0 and goal ~= "" and goal ~= pad then nav:path(pad, goal, self.bias, avoid, nav:propCost(self.game.props, now)) else nil)
		local ways = pad.edges:filter(function(_, e) return not avoid:has(e) end)
		local e
		do
			local _t1 = route and route[0] and route[0].edge
			local _t2 = (if _t1 ~= nil then _t1 else ways[math.floor(math.random() * (JS.len(ways) or 0/0))])
			e = (if _t2 ~= nil then _t2 else pad.edges[0])
		end
		if not (e and e ~= 0 and e ~= "") then
			self.path = JS.arr({length = 0})
			self.jumping = nil
			return
		end
		self.path = (if JS.truthy(route and JS.len(route)) then route else JS.arr({[0] = {node = e.to, edge = e, from = pad}, length = 1}))
		self.jumping = {edge = e, t = now}
		self.goal = goal
		self.repath = M.rand(nil, 1.2, 2)
	end

	-- Follow the route to a node, pressing whatever each step needs.
	M.Bot.prototype.follow = function(self, dt, c, goal)
		local f = self.f
		local nav = self.game.nav
		if (f.padT or 0/0) > (self.padWas or 0/0) then
			self:padThrow(goal)
		end
		self.padWas = f.padT
		-- once on a ladder, climb the whole run the route asked for before thinking
		-- again - a change of plan halfway up used to send it back down (and up...)
		if not (f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "") then
			self.climb = nil
		elseif self.climb then
			local cl = self.climb
			cl.t = (cl.t or 0/0) + (dt or 0/0)
			-- not getting anywhere (something in the way of the hole): off the ladder,
			-- and that way up is no good for a while
			cl.stall = (if math.abs((f.y or 0/0) - ((if cl.lastY ~= nil then cl.lastY else f.y) or 0/0)) < 0.2 then JS.add((if cl.stall ~= nil then cl.stall else 0), dt) else 0)
			cl.lastY = f.y
			if (cl.stall or 0/0) > 0.5 then
				for _, s in JS.of(self.path) do
					if s.edge.kind == "climb" then
						self.failed:set(s.edge, (self.game.time or 0/0) + 6)
					end
				end
				self.climb = nil
				self.repath = 0
				c.jump = true
				c.move = (if math.random() < 0.5 then -1 else 1)
				return
			end
			local there = (if (cl.dir or 0/0) < 0 then (f.y or 0/0) <= ((cl.exitY or 0/0) + 0.5 or 0/0) else (f.y or 0/0) >= (cl.exitY or 0/0) - 0.5)
			if not there and (cl.t or 0/0) < 4 then
				c.up = (cl.dir or 0/0) < 0
				c.down = (cl.dir or 0/0) > 0
				c.move = 0
				return
			end
			self.climb = nil
			self.repath = 0
		end
		local here = (if f.onGround and f.onGround ~= 0 and f.onGround ~= "" or f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" then nav:nodeAt(f.x, f.y, f.onLadder) else nil)
		-- up on a prop (a stack of crates, a shelf): the routes don't know about those - it's nowhere
		-- as far as they go, and the next step can be right underneath. Off it, toward where it's going
		-- (the nearer edge, if that's straight down).
		if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and not (f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "") and not (here and here ~= 0 and here ~= "") then
			local p = self:propUnder()
			if p and p ~= 0 and p ~= "" then
				local to
				do
					local _t1 = self.path[0] and self.path[0].node
					to = (if _t1 ~= nil then _t1 else goal)
				end
				local gx = (if to and to ~= 0 and to ~= "" then ((to.cx or 0/0) + 0.5 or 0/0) * 16 else f.x)
				c.move = (if (gx or 0/0) < (JS.get(p, "box", "get_box").l or 0/0) then -1 else (if (gx or 0/0) > (JS.get(p, "box", "get_box").r or 0/0) then 1 else (if (f.x or 0/0) < (p.x or 0/0) then -1 else 1)))
				return
			end
		end
		if here and here ~= 0 and here ~= "" and ((self.repath or 0/0) <= 0 or not (JS.len(self.path) and JS.len(self.path) ~= 0 and JS.len(self.path) ~= "") or goal ~= self.goal) then
			-- (the same goal: a fresh route now and then, not every moment - changing its mind between
			-- two ways that cost about the same had it going back and forth)
			self.repath = (if goal == self.goal then M.rand(nil, 1.2, 2) else M.rand(nil, 0.45, 0.8))
			self.goal = goal
			local now = self.game.time
			local avoid = G.Set.new()
			for _, _v in JS.of(self.failed) do
				local e, until_ = _v[0], _v[1]
				if (until_ or 0/0) > (now or 0/0) then
					avoid:add(e)
				else
					self.failed:delete(e)
				end
			end
			-- turning round costs a bit more than going on: two ways of about the same length (round the vat
			-- one way or the other) and a goal that keeps moving had it turning back and forth
			local extra = nav:propCost(self.game.props, now)
			local going = (if math.abs((f.vx or 0/0)) > 30 then math.sign((f.vx or 0/0)) else 0)
			if going and going ~= 0 and going == going and f.onGround and f.onGround ~= 0 and f.onGround ~= "" then
				extra = G.Map.new(extra)
				do
					for _, e in JS.of(here.edges) do
						if math.sign((e.to.cx or 0/0) - (here.cx or 0/0)) == -going then
							do
								local _t2 = extra
								local _t3 = e.to
								local _t1 = extra:get(e.to)
								_t2:set(_t3, ((if _t1 ~= nil then _t1 else 0) or 0/0) + 6)
							end
						end
					end
				end
			end
			-- (no way there at all, from here: as near as it can get)
			do
				local _t1 = nav:path(here, goal, self.bias, avoid, extra)
				local _t2 = (if _t1 ~= nil then _t1 else (if goal and goal ~= 0 and goal ~= "" and goal == goal then nav:path(here, nav:nearest(here, goal), self.bias, avoid, extra) else goal))
				self.path = (if _t2 ~= nil then _t2 else JS.arr({length = 0}))
			end
		end
		-- drop the steps already done
		while here and here ~= 0 and here ~= "" and JS.len(self.path) and JS.len(self.path) ~= 0 and JS.len(self.path) ~= "" and self.path[0].node == here do
			self.path:shift()
		end
		if here and here ~= 0 and here ~= "" and (JS.len(self.path) or 0/0) > 1 and self.path[1].node == here then
			self.path:splice(0, 2)
		end
		-- just got on a ladder: commit to the run of climbs ahead (all one way)
		if f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" and not self.climb then
			local i = 0
			local dir = 0
			while (self.path[i] and self.path[i].edge.kind) == "climb" do
				local d = math.sign((self.path[i].node.cy or 0/0) - (self.path[i].from.cy or 0/0))
				if dir and dir ~= 0 and dir == dir and d ~= dir then
					break
				end
				dir = d
				i = i + 1
			end
			if dir and dir ~= 0 and dir == dir then
				self.climb = {dir = dir, exitY = ((self.path[i - 1].node.cy or 0/0) + 1 or 0/0) * 16, t = 0}
			end
		end
		local step = self.path[0]
		if not (step and step ~= 0 and step ~= "") then
			-- nothing left to do but it's hanging on a ladder: off it - to the side, onto the floor it's level with
			-- (at the top: down to the bottom, it was somewhere else again, and back up it went, and down...),
			-- or down to the floor
			if f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" then
				local fy = math.floor((f.y or 0/0) / 16 + 0.5)
				local cx = math.floor((f.x or 0/0) / 16)
				local gx = (if goal and goal ~= 0 and goal ~= "" then ((goal.cx or 0/0) + 0.5 or 0/0) * 16 else f.x)
				if math.abs((f.y or 0/0) - fy * 16) < 3 then
					-- (a side picked once and kept: picked by where the goal is, right on top of it, it went left, right, left)
					if not ((self.offSide and self.offSide["until"] or 0/0) > (self.game.time or 0/0)) then
						local s0 = (if math.abs((gx or 0/0) - (f.x or 0/0)) > 8 then math.sign((gx or 0/0) - (f.x or 0/0)) else (if math.random() < 0.5 then -1 else 1))
						self.offSide = {["until"] = (self.game.time or 0/0) + 1, s = (if JS.truthy(nav:stand(cx + s0, fy - 1)) then s0 else (if JS.truthy(nav:stand(cx - s0, fy - 1)) then -s0 else 0))}
					end
					local s = self.offSide.s
					if s and s ~= 0 and s == s then
						c.move = s
						c.up = (f.y or 0/0) > fy * 16 + 0.5
						c.down = (f.y or 0/0) < fy * 16 - 0.5
						return
					end
				end
				c.down = true
				return
			end
			-- there (or no way): face the goal and close the last bit
			if goal and goal ~= 0 and goal ~= "" then
				c.move = self:toward(((goal.cx or 0/0) + 0.5 or 0/0) * 16, 4)
			end
			return
		end
		local e = step.edge
		local n = step.node
		local tx = ((n.cx or 0/0) + 0.5 or 0/0) * 16
		local ty = ((n.cy or 0/0) + 1 or 0/0) * 16
		local sx = ((step.from.cx or 0/0) + 0.5 or 0/0) * 16
		do
			local _t1 = e.kind
			if _t1 == "walk" or _t1 == "fall" then
				-- (the step after goes on the same way: on, no slowing for the middle of this one - running past it, in
				-- the air off a bump, it turned back for it and then round again)
				local nx = self.path[1]
				local nd = (if nx and nx ~= 0 and nx ~= "" and (nx.edge.kind == "walk" or nx.edge.kind == "fall") then math.sign((nx.node.cx or 0/0) - (n.cx or 0/0)) else 0)
				local d = tx - (f.x or 0/0)
				c.move = (if nd and nd ~= 0 and nd == nd and (math.sign(d) == nd or math.abs(d) < 8) then nd else (if math.abs(d) > (if f.onGround and f.onGround ~= 0 and f.onGround ~= "" then 2 else 6) then math.sign(d) else 0))
				if f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" then
					-- level the feet with the floor first, or the floor's edge blocks stepping off
					c.move = math.sign(tx - (f.x or 0/0))
					c.up = (f.y or 0/0) > ty + 0.5
					c.down = (f.y or 0/0) < ty - 0.5
				end
			elseif _t1 == "climb" then
				local up = (n.cy or 0/0) < (step.from.cy or 0/0)
				if not (f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "") and math.abs((f.x or 0/0) - tx) > 3 then
					c.move = math.sign(tx - (f.x or 0/0))
				end
				c.up = up
				c.down = not up
			elseif _t1 == "drop" then
				if math.abs((f.x or 0/0) - tx) > 4 then
					c.move = math.sign(tx - (f.x or 0/0))
				elseif f.onGround and f.onGround ~= 0 and f.onGround ~= "" and not ((self.dropT or 0/0) > (self.game.time or 0/0)) then
					c.drop = true
					self.dropT = (self.game.time or 0/0) + 0.5
				end
			elseif _t1 == "pad" then
				-- onto the middle of it (it does the rest), then over to where it's for
				if f.onGround and f.onGround ~= 0 and f.onGround ~= "" then
					c.move = (if math.abs(sx - (f.x or 0/0)) > 3 then math.sign(sx - (f.x or 0/0)) else 0)
				else
					if self.jumping == nil then
						self.jumping = {edge = e, t = self.game.time}
					end
					c.move = (if math.abs(tx - (f.x or 0/0)) <= 6 then 0 else (if (f.y or 0/0) < ty + 2 then math.sign(tx - (f.x or 0/0)) else (if math.abs(tx - (f.x or 0/0)) > 20 then math.sign(tx - (f.x or 0/0)) * 0.6 else 0)))
				end
			elseif _t1 == "jump" then
				local high = (e.dy or 0/0) <= (-3)
				local long = math.abs((e.dx or 0/0)) >= 3
				local dirJ = math.sign(tx - sx)
				if f.onGround and f.onGround ~= 0 and f.onGround ~= "" or f.onLadder and f.onLadder ~= 0 and f.onLadder ~= "" then
					-- on to the front of the take-off spot and go - or go now if it's already there or past it.
					-- (It never turns back to line up: overshooting and turning back, over and over, was the A-D-A-D.)
					-- Running at a long one; a second jump in the air carries it over (below).
					local ahead = (if dirJ and dirJ ~= 0 and dirJ == dirJ then ((f.x or 0/0) - (sx + dirJ * 4)) * dirJ else -math.abs((f.x or 0/0) - sx) + 5)
					if ahead < (-2) and self.jumpedFrom ~= step.from then
						c.move = (if dirJ and dirJ ~= 0 and dirJ == dirJ then dirJ else self:toward(sx, 5))
						if long then
							self.runJump = true
						end
					else
						c.jump = true
						c.jumpHeld = true
						c.move = math.sign(tx - (f.x or 0/0))
						self.jumpedFrom = step.from
						if self.jumping == nil then
							self.jumping = {edge = e, t = self.game.time}
						end
					end
				else
					c.jumpHeld = true
					-- only steer over once it's high enough to clear the lip
					local above = (f.y or 0/0) < ty + 2
					-- (near enough the landing spot: hands off - steering hard for its middle, it went past and back)
					c.move = (if math.abs(tx - (f.x or 0/0)) <= 6 then 0 else (if above or (e.dy or 0/0) >= 0 then math.sign(tx - (f.x or 0/0)) else (if math.abs(tx - (f.x or 0/0)) > 20 then math.sign(tx - (f.x or 0/0)) * 0.6 else 0)))
					if high and (f.y or 0/0) > ty or long and math.abs(tx - (f.x or 0/0)) > 24 then
						if (f.vy or 0/0) > (-60) and (f.airJumps or 0/0) > 0 then
							c.jump = true
							c.jumpHeld = true
						end
					end
				end
			end
		end
		if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and self.jumpedFrom and self.jumpedFrom ~= 0 and self.jumpedFrom ~= "" and here and here ~= 0 and here ~= "" and here ~= self.jumpedFrom then
			self.jumpedFrom = nil
		end
	end

	-- A planned jump, while it's in the air - whatever it's doing meanwhile (a foe seen halfway over had it let go of
	-- the jump: a short hop, short of the far side). And how it came down.
	M.Bot.prototype.jumpThrough = function(self, c)
		local f = self.f
		local j = self.jumping
		if not j then
			return
		end
		local down = (if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and f.onGround == f.onGround then f.onGround else f.onLadder)
		if not (down and down ~= 0 and down ~= "") then
			j.air = true
			local e = j.edge
			if e.kind ~= "jump" then
				return
			end
			local tx = ((e.to.cx or 0/0) + 0.5 or 0/0) * 16
			local ty = ((e.to.cy or 0/0) + 1 or 0/0) * 16
			c.jumpHeld = true
			if (e.dy or 0/0) <= (-3) and (f.y or 0/0) > ty or math.abs((e.dx or 0/0)) >= 3 and math.abs(tx - (f.x or 0/0)) > 24 then
				if (f.vy or 0/0) > (-60) and (f.airJumps or 0/0) > 0 then
					c.jump = true
					c.jumpHeld = true
				end
			end
			return
		end
		if not (j.air and j.air ~= 0 and j.air ~= "") then
			-- (never got off the ground - the jump was taken back, it was busy: nothing was tried)
			if (self.game.time or 0/0) - (j.t or 0/0) > 0.4 then
				self.jumping = nil
			end
			return
		end
		-- down: if it didn't end up where it meant to (bonked a ceiling, fell short) that jump's no good for a while -
		-- a step or two along the same floor is near enough (on from there)
		local here = self.game.nav:nodeAt(f.x, f.y, f.onLadder)
		local to = j.edge.to
		if here ~= to then
			if not (here and here ~= 0 and here ~= "" and here.cy == to.cy and math.abs((here.cx or 0/0) - (to.cx or 0/0)) <= 2) then
				self.failed:set(j.edge, (self.game.time or 0/0) + 15)
			end
			self.repath = 0
		end
		self.jumping = nil
	end

	-- Never step toward a drop into the acid.
	M.Bot.prototype.avoidAcid = function(self, c)
		local f = self.f
		local nav = self.game.nav
		if not (c.move and c.move ~= 0 and c.move ~= "") or not (f.onGround and f.onGround ~= 0 and f.onGround ~= "") then
			return
		end
		local cx = math.floor(((f.x or 0/0) + math.sign((c.move or 0/0)) * 9 or 0/0) / 16)
		local cy = math.floor(((f.y or 0/0) - 1) / 16)
		if JS.truthy(nav:stand(cx, cy)) or not JS.truthy(nav:free(cx, cy)) or nav:land(cx, cy) ~= nil then
			return
		end
		-- right on the edge of it. On its way over by a jump: this is as good a place to go from as any (held back
		-- here for a better one, it stood at the edge for ever); otherwise no further.
		local step = self.path[0]
		if (step and step.edge.kind) == "jump" and math.sign((step.edge.dx or 0/0)) == math.sign((c.move or 0/0)) then
			c.jump = true
			c.jumpHeld = true
			self.jumpedFrom = step.from
			if self.jumping == nil then
				self.jumping = {edge = step.edge, t = self.game.time}
			end
		elseif not (c.jump and c.jump ~= 0 and c.jump ~= "") or (step and step.edge.kind) ~= "jump" then
			c.move = 0
		end
	end

	-- Pushing against something and not moving: hop.
	M.Bot.prototype.unstick = function(self, dt, c)
		local f = self.f
		if c.move and c.move ~= 0 and c.move ~= "" and f.onGround and f.onGround ~= 0 and f.onGround ~= "" and math.abs((f.x or 0/0) - (self.lastX or 0/0)) < 0.4 then
			self.stuckT = JS.add(self.stuckT, dt)
		else
			self.stuckT = math.max(0, (self.stuckT or 0/0) - (dt or 0/0))
		end
		self.lastX = f.x
		if (self.stuckT or 0/0) > 0.35 then
			self.stuckT = 0
			if self.mode == "fight" then
				-- pushing into a wall to get to a firing spot: fight from here instead (no hopping on the spot)
				self.spot = self.game.nav:nodeAt(f.x, f.y)
				self.spotFor = "fight"
				self.spotT = M.rand(nil, 1.5, 3)
				c.move = 0
				return
			end
			c.jump = true
			self.holdT = 0.45
			self.repath = 0
		end
	end
end
local function run()
	M.rand = function(_, a, b) return (a or 0/0) + math.random() * ((b or 0/0) - (a or 0/0)) end
	M.pick2 = function(_, l) return l[JS.int(math.random() * (JS.len(l) or 0/0))] end
	M.TIER = JS.ordered({pistol = 1, smg = 2, shotgun = 2.5, rifle = 3, lmg = 3.5, sniper = 3.2}, {"pistol", "smg", "shotgun", "rifle", "lmg", "sniper"})
	M.gunTier = function(_, def)
			local _t2
			if def and def ~= 0 and def ~= "" then
				local _t1 = M.TIER[def.cls]
				_t2 = (if _t1 ~= nil then _t1 else 1)
			else
				_t2 = 0
			end
			return (_t2 or 0/0) + (if def and def ~= 0 and def ~= "" and (JS.get(def, "damage", "get_damage") or 0/0) > 60 and def.cls == "pistol" then 0.8 else 0)
		end
	M.AIM_WANDER = 0.06
	-- Skills that only work up close, and how close: a bot with one of these ready goes in to that, not hanging back.
	M.SKILL_REACH = JS.ordered({
			reap = 120,
			fang = 260,
			blaze = 150,
			chidori = 210,
			steal = 125,
			galaxy = 210,
			decoy = 230,
			cloak = 300,
			judge = 260,
		}, {"reap", "fang", "blaze", "chidori", "steal", "galaxy", "decoy", "cloak", "judge"})
	-- ---------- the skills, as a bot uses them ----------
	-- For each skill: use(s) - Q now? (and whatever goes with it: where it's aimed, c.target for a point); during(s) - every
	-- moment while it's going: anything it wants pressed for it (a second Q, the lunge, the dash), and what it wants of its
	-- feet ('chase' / 'away'). s: { b (the bot), f, G, c, t (its target), vis, dist, hpK, enemies, near (within 280), aimed }.
	-- Every skill needs one - a new skill without one is said in the console (skills.js: checkSkills).
	M.chestOf = function(_, v) return {x = v.x, y = (v.y or 0/0) - 14} end
	-- where it'd put a point skill on t: where they are if it can see them, where it last did a moment ago if not
	M.pointOn = function(_, s, lead)
			if lead == nil then
				lead = 0
			end
			local b, G_, t, vis
			do
				b = s.b
				G_ = s.G
				t = s.t
				vis = s.vis
			end
			if not (t and t ~= 0 and t ~= "") then
				return nil
			end
			if vis and vis ~= 0 and vis ~= "" then
				return {x = (t.x or 0/0) + ((if t.vx ~= nil then t.vx else 0) or 0/0) * (lead or 0/0), y = (t.y or 0/0) - 14}
			end
			local k = b.known:get(t)
			return (if k and k ~= 0 and k ~= "" and (G_.time or 0/0) - (k.t or 0/0) < 0.8 then {x = k.x, y = (k.y or 0/0) - 14} else nil)
		end
	M.BOT_SKILLS = JS.ordered({
			grapple = {
			use = function(self, s)
			local b, f, c, t, vis, dist, hpK
			do
				b = s.b
				f = s.f
				c = s.c
				t = s.t
				vis = s.vis
				dist = s.dist
				hpK = s.hpK
			end
			if not (t and t ~= 0 and t ~= "") or not (vis and vis ~= 0 and vis ~= "") then
				return false
			end
			if (hpK or 0/0) < 0.35 and (t.hp or 0/0) / (t.maxHp or 0/0) > (hpK or 0/0) then
				local a = b:grappleAway(t)
				if a == nil then
					return false
				end
				c.aim = a
				c.target = {x = (f.x or 0/0) + math.cos((a or 0/0)) * 160, y = (f.y or 0/0) - 14 + math.sin((a or 0/0)) * 160}
				return true
			end
			if (dist or 0/0) < 60 or (dist or 0/0) > 324 or t.barrier and t.barrier ~= 0 and t.barrier ~= "" or JS.truthy(JS.get(t, "untouchable", "get_untouchable")) or f:hookTarget() ~= t then
				return false
			end
			local keen
			do
				local _t2 = not JS.truthy(f:bestGun())
				if not _t2 then
					local _t1 = JS.get(f, "weapon", "get_weapon")
					_t2 = (_t1 and _t1.def.cls) == "shotgun"
				end
				local _t4 = (_t2 or (t.hp or 0/0) < 90)
				if not _t4 then
					local _t3 = JS.get(t, "weapon", "get_weapon")
					_t4 = not not JS.truthy(_t3 and JS.get(_t3, "reloading", "get_reloading"))
				end
				keen = _t4 or (hpK or 0/0) < 0.7
			end
			return (hpK or 0/0) > 0.25 and (keen or math.random() < 0.3)
		end,
		},
			cloak = {
			use = function(self, s)
			s.b.flee = (s.hpK or 0/0) < 0.35
			return ((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.hpK or 0/0) < 0.35 else s.vis)) or (not not (s.t and s.t ~= 0 and s.t ~= "") and (s.dist or 0/0) < 360 and (s.hpK or 0/0) >= 0.35 and math.random() < 0.6)
		end,
		},
			decoy = {use = function(_, s) return ((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.dist or 0/0) < 260 else s.vis)) and math.random() < 0.6 end},
			archery = {
			use = function(_, s)
			return ((JS.len(s.near) or 0/0) >= 2) or (JS.len(s.near) == 1 and (if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then s.vis else math.random() < 0.3))
		end,
		},
			murasaki = {use = function(_, s) return (if s.aimed and s.aimed ~= 0 and s.aimed ~= "" and s.aimed == s.aimed then (s.dist or 0/0) < 380 else s.aimed) end},
			blaze = {
			use = function(_, s)
			return ((if s.aimed and s.aimed ~= 0 and s.aimed ~= "" and s.aimed == s.aimed then (s.dist or 0/0) < 165 else s.aimed)) and (math.abs((s.t.y or 0/0) - (s.f.y or 0/0)) < 50)
		end,
		},
			galaxy = {
			use = function(self, s)
			if not (s.vis and s.vis ~= 0 and s.vis ~= "") or (s.dist or 0/0) > 230 then
				return false
			end
			s.c.target = {x = s.t.x, y = (s.t.y or 0/0) - 12}
			return true
		end,
		},
			vampire = {
			use = function(_, s)
			return ((JS.len(s.near:filter(function(_, o) return JS.hypot((o.x or 0/0) - (s.f.x or 0/0), (o.y or 0/0) - (s.f.y or 0/0)) < 170 end)) or 0/0) >= (if (s.hpK or 0/0) < 0.6 then 1 else 2)) or ((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.dist or 0/0) < 110 else s.vis))
		end,
		},
			fang = JS.ordered({
			use = function(_, s)
			return ((if s.aimed and s.aimed ~= 0 and s.aimed ~= "" and s.aimed == s.aimed then (s.dist or 0/0) < 330 else s.aimed)) and (s.G:los(s.f.x, (s.f.y or 0/0) - 17, s.t.x, (s.t.y or 0/0) - 14))
		end,
			during = function(self, s)
			local f, G_, c
			do
				f = s.f
				G_ = s.G
				c = s.c
			end
			local m = f.fang
			if not (m and m ~= 0 and m ~= "") or m.back and m.back ~= 0 and m.back ~= "" or (m.t or 0/0) < 0.3 then
				return nil
			end
			local mark = (if JS.truthy(m.mark and m.mark.alive) and not (m.mark.vanish and m.mark.vanish ~= 0 and m.mark.vanish ~= "") then m.mark else nil)
			if mark and mark ~= 0 and mark ~= "" then
				local crowd = JS.len(G_.fighters:filter(function(_, o)
						local _t1 = o ~= mark and o.alive
						local _t2 = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then G_:foes(f, o) else _t1)
						return (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then JS.hypot((o.x or 0/0) - (mark.x or 0/0), (o.y or 0/0) - (mark.y or 0/0)) < 130 else _t2)
					end))
				if (s.hpK or 0/0) > 0.35 or crowd == 0 or (mark.hp or 0/0) < 70 then
					c.skill = true
				end
				return nil
			end
			local sx = f.x
			local sy = (f.y or 0/0) - 17
			local between = function(_, q, d)
					local dx = (sx or 0/0) - (d.x or 0/0)
					local dy = sy - (d.y or 0/0)
					local L
					do
						local _t1 = JS.hypot(dx, dy)
						L = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
					end
					local qx = (q.x or 0/0) - (d.x or 0/0)
					local qy = (q.y or 0/0) - 14 - (d.y or 0/0)
					local along = (qx * dx + qy * dy) / L
					return along > 0 and along < L - 10 and math.abs(qx * dy - qy * dx) / L < 12
				end
			local mine
			do
				local _t1 = G_.fangs and G_.fangs:filter(function(_, d) return d.owner == f and d.state ~= "back" end)
				mine = (if _t1 ~= nil then _t1 else JS.arr({length = 0}))
			end
			if JS.truthy(mine:some(function(_, d)
				local _t2 = d.state == "in"
				if _t2 then
					local _t1 = JS.get(d, "on", "get_on")
					_t2 = _t1 and _t1.alive
				end
				return (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then _t2 else G_.fighters:some(function(_, q)
						local _t1 = ((if q.alive and q.alive ~= 0 and q.alive ~= "" and q.alive == q.alive then not JS.truthy(JS.get(q, "untouchable", "get_untouchable")) else q.alive)) and G_:foes(f, q)
						return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then between(nil, q, d) else _t1)
					end))
			end)) or (m.t or 0/0) > 2.3 then
				c.skill = true
			end
			return nil
		end,
		}, {"use", "during"}),
			aurum = {
			use = function(_, s)
			return ((if s.aimed and s.aimed ~= 0 and s.aimed ~= "" and s.aimed == s.aimed then (s.dist or 0/0) > 110 else s.aimed)) and ((s.dist or 0/0) < 640)
		end,
		},
			judge = JS.ordered({
			use = function(self, s)
			local f, c, t
			do
				f = s.f
				c = s.c
				t = s.t
			end
			local p = M.pointOn(nil, s, 0.3)
			if not p or JS.hypot((p.x or 0/0) - (f.x or 0/0), (p.y or 0/0) - ((f.y or 0/0) - 14)) > 285 then
				return false
			end
			if not (s.vis and s.vis ~= 0 and s.vis ~= "") and not JS.truthy(JS.get(t, "untouchable", "get_untouchable")) and not (t.barrier and t.barrier ~= 0 and t.barrier ~= "") and math.random() < 0.5 then
				return false
			end
			c.target = p
			return true
		end,
			during = function(self, s)
			if (s.f.jc and s.f.jc.phase) == "stance" then
				local p = M.pointOn(nil, s, 0.25)
				if p then
					s.c.target = p
				end
			end
			return nil
		end,
		}, {"use", "during"}),
			excal = {
			use = function(_, s)
			return (((if s.aimed and s.aimed ~= 0 and s.aimed ~= "" and s.aimed == s.aimed then (s.dist or 0/0) > 90 else s.aimed)) and ((s.dist or 0/0) < 650)) and ((s.hpK or 0/0) > 0.3)
		end,
		},
			ea = {
			use = function(_, s)
			return (((if s.aimed and s.aimed ~= 0 and s.aimed ~= "" and s.aimed == s.aimed then (s.dist or 0/0) > 90 else s.aimed)) and ((s.dist or 0/0) < 520)) and ((s.hpK or 0/0) > 0.3)
		end,
		},
			reap = {use = function(_, s) return ((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.dist or 0/0) < 130 else s.vis)) and s.f.onGround end},
			jumper = JS.ordered({
			use = function(_, s) return (s.hpK or 0/0) < 0.5 and (s.f.hurtT or 0/0) < 1 end,
			during = function(self, s)
			if not (s.f.phase and s.f.phase ~= 0 and s.f.phase ~= "") then
				return nil
			end
			s.c.fire = false
			s.c.skill = (s.f.phase.age or 0/0) > 2
			return "away"
		end,
		}, {"use", "during"}),
			steal = {
			use = function(self, s)
			local t
			do
				t = s.t
			end
			if not (s.vis and s.vis ~= 0 and s.vis ~= "") or (s.dist or 0/0) > 140 or not JS.truthy(JS.get(t, "usingSkill", "get_usingSkill")) or JS.get(t, "usingSkill", "get_usingSkill") == "grapple" or JS.get(t, "usingSkill", "get_usingSkill") == "steal" then
				return false
			end
			s.c.target = M.chestOf(nil, t)
			return true
		end,
		},
			octo = {use = function(_, s) return (if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.dist or 0/0) < 420 else s.vis) end},
			chidori = JS.ordered({
			use = function(_, s)
			return ((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.dist or 0/0) < 260 else s.vis)) and (math.abs((s.t.y or 0/0) - (s.f.y or 0/0)) < 48)
		end,
			during = function(self, s)
			local f, c, t, vis, dist
			do
				f = s.f
				c = s.c
				t = s.t
				vis = s.vis
				dist = s.dist
			end
			local m = f.chidori
			if not (m and m ~= 0 and m ~= "") or not (t and t ~= 0 and t ~= "") then
				return nil
			end
			c.fire = false
			c.aim = math.atan2((t.y or 0/0) - 14 - ((f.y or 0/0) - 14), (t.x or 0/0) - (f.x or 0/0))
			c.target = M.chestOf(nil, t)
			if m.phase == "hold" and not (m.lunged and m.lunged ~= 0 and m.lunged ~= "") and vis and vis ~= 0 and vis ~= "" and (dist or 0/0) < 185.64 and JS.truthy(s.G:los(f.x, (f.y or 0/0) - 14, t.x, (t.y or 0/0) - 14)) then
				c.skill = true
			end
			return (if m.phase == "charge" or m.phase == "hold" then "chase" else nil)
		end,
		}, {"use", "during"}),
			deflect = JS.ordered({
			use = function(_, s)
			return (((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.t.lastFireT or 0/0) < 0.35 else s.vis)) and ((s.dist or 0/0) < 300)) and (not not (s.t.gun and s.t.gun ~= 0 and s.t.gun ~= ""))
		end,
			during = function(self, s)
			if s.f.deflect and s.f.deflect ~= 0 and s.f.deflect ~= "" and s.t and s.t ~= 0 and s.t ~= "" then
				s.c.aim = math.atan2((s.t.y or 0/0) - 14 - ((s.f.y or 0/0) - 14), (s.t.x or 0/0) - (s.f.x or 0/0))
				s.c.target = M.chestOf(nil, s.t)
			end
			return nil
		end,
		}, {"use", "during"}),
			sande = {
			use = function(_, s)
			return ((((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.dist or 0/0) < 260 else s.vis)) and (not not JS.truthy(s.f:bestGun()) or (s.dist or 0/0) < 90)) and ((s.f.stamina or 0/0) >= 60)) or ((s.hpK or 0/0) < 0.35 and (s.f.hurtT or 0/0) < 0.5 and (s.f.stamina or 0/0) >= 30)
		end,
		},
			shield = {
			use = function(_, s)
			return ((s.f.hurtT or 0/0) < 0.5 and (s.hpK or 0/0) < 0.85) or ((((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.t.lastFireT or 0/0) < 0.3 else s.vis)) and ((s.dist or 0/0) < 260)) and ((s.hpK or 0/0) < 0.7))
		end,
		},
			cards = {
			use = function(_, s)
			return ((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.dist or 0/0) < 340 else s.vis)) or ((s.hpK or 0/0) < 0.5 and (s.f.hurtT or 0/0) > 1)
		end,
		},
			hack = {
			use = function(self, s)
			local inReach = s.enemies:filter(function(_, o) return JS.hypot((o.x or 0/0) - (s.f.x or 0/0), (o.y or 0/0) - (s.f.y or 0/0)) < 150 end)
			local _t1 = inReach:some(function(_, o)
				local _t1 = JS.get(o, "skillBusy", "get_skillBusy")
				return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else o.stolen)
			end)
			local _t2 = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else (JS.len(inReach) or 0/0) >= 2)
			return (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then _t2 else JS.len(inReach) == 1 and (s.hpK or 0/0) < 0.5)
		end,
		},
			lock = {
			use = function(_, s)
			return ((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then not not JS.truthy(s.f:bestGun()) else s.vis)) and ((s.dist or 0/0) < 360)
		end,
		},
			demon = {
			use = function(_, s)
			local _t1 = (s.f.stamina or 0/0) >= 60 and s.f.onGround
			return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then ((if s.vis and s.vis ~= 0 and s.vis ~= "" and s.vis == s.vis then (s.dist or 0/0) < 320 else s.vis)) or ((JS.len(s.near) or 0/0) >= 2) else _t1)
		end,
		},
			roar = {
			use = function(self, s)
			local inReach = s.enemies:filter(function(_, o)
					return JS.hypot((o.x or 0/0) - (s.f.x or 0/0), (o.y or 0/0) - (s.f.y or 0/0)) < 130 and not (o.fearT and o.fearT ~= 0 and o.fearT ~= "") and s.G:los(s.f.x, (s.f.y or 0/0) - 14, o.x, (o.y or 0/0) - 14)
				end)
			local _t1 = ((JS.len(inReach) or 0/0) >= 2) or (inReach:some(function(_, o) return JS.hypot((o.x or 0/0) - (s.f.x or 0/0), (o.y or 0/0) - (s.f.y or 0/0)) < 80 end))
			return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else JS.len(inReach) == 1 and (s.hpK or 0/0) < 0.6)
		end,
		},
			truck = {
			use = function(self, s)
			return (s.hpK or 0/0) > 0.3 and s.enemies:some(function(_, o)
					local d = JS.hypot((o.x or 0/0) - (s.f.x or 0/0), (o.y or 0/0) - (s.f.y or 0/0))
					return d > 90 and d < 520 and s.G:los(s.f.x, (s.f.y or 0/0) - 14, o.x, (o.y or 0/0) - 14)
				end)
		end,
		},
			guanyin = {
			use = function(self, s)
			local near = s.enemies:filter(function(_, o) return JS.hypot((o.x or 0/0) - (s.f.x or 0/0), (o.y or 0/0) - (s.f.y or 0/0)) < 300 end)
			return (s.hpK or 0/0) > 0.35 and (((JS.len(near) or 0/0) >= 2) or (near:some(function(_, o) return JS.hypot((o.x or 0/0) - (s.f.x or 0/0), (o.y or 0/0) - (s.f.y or 0/0)) < 220 end)))
		end,
		},
			adapt = {
			use = function(self, s)
			local f, G_, hpK
			do
				f = s.f
				G_ = s.G
				hpK = s.hpK
			end
			local h = f.lastHarm
			if not (h and h ~= 0 and h ~= "") or (G_.time or 0/0) - (h.at or 0/0) > 3 or JS.truthy(f:adaptedTo(h.key)) then
				return false
			end
			return not JS.truthy(JS.S.startsWith(h.key, "gun:")) or (hpK or 0/0) < 0.75 or (f.hurtT or 0/0) < 0.3
		end,
		},
		}, {"grapple", "cloak", "decoy", "archery", "murasaki", "blaze", "galaxy", "vampire", "fang", "aurum", "judge", "excal", "ea", "reap", "jumper", "steal", "octo", "chidori", "deflect", "sande", "shield", "cards", "hack", "lock", "demon", "roar", "truck", "guanyin", "adapt"})
end
return hoist, run
end
