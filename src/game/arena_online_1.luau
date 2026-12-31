-- arena/online.js, part 1 of 2: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/online.js"]
local M_arena_net = R["arena/net.js"]
local M_arena_fx = R["arena/fx.js"]
local M_arena_light = R["arena/light.js"]
local M_arena_fighter = R["arena/fighter.js"]
local M_arena_props = R["arena/props.js"]
local M_combat_weapons = R["combat/weapons.js"]
local M_combat_melee = R["combat/melee.js"]
local M_arena_skillfx = R["arena/skillfx.js"]
local M_ui_kit = R["ui/kit.js"]
local function hoist()
	M.initOnline = function(self, api)
		M.A = api
		M.recordEffects(nil)
		M.A.game.onShot = function(_, b)
				if M.N.mode == "host" and M.N.playing then
					M.N.newShots:push(b)
				end
			end
		M.A.game.pastOf = M.pastOf
		M.A.game.onRound = M.letJoinersIn
	end

	-- from the main menu
	M.openOnline = function(self)
		M.A.state = "net-lobby"
		M.enterServer(nil, M_arena_net.SERVERS[0])
	end

	M.recordEffects = function(self)
		local wrap = function(_, proto, name, as, conv)
				if as == nil then
					as = name
				end
				if conv == nil then
					conv = function(_, args) return args:map(function(_, a) return M.ser(nil, a) end) end
				end
				local orig = proto[name]
				JS.set(proto, name, function(self, ...)
						local args = JS.pack(...)
						if M.noted and M.noted ~= 0 and M.noted ~= "" and M.depth == 0 then
							M.noted:push((if M.fxBy and M.fxBy ~= 0 and M.fxBy == M.fxBy then JS.arr({[0] = as, conv(nil, args), M.fxBy, M.fxShot, length = 4}) else JS.arr({[0] = as, (conv(nil, args)), length = 2})))
						end
						M.depth = M.depth + 1
						do
							local _ok1, _s1, _v1 = JS.pcall(function()
								return 1, JS.fapply(orig, self, args)
							end)
							do
								M.depth = M.depth - 1
							end
							if not _ok1 then error(_s1, 0) end
							if _s1 == 1 then return _v1 end
						end
					end)
			end
		for _, m in JS.nextItem, M.FX_CALLS, -1 do
			wrap(nil, M_arena_fx.Fx.prototype, m)
		end
		wrap(nil, M_arena_fx.Fx.prototype, "thrownGun", "thrownGun", function(_, _p1)
				local f, w = _p1[0], _p1[1]
				local _t2 = M.ser(nil, f)
				local _t1 = w.def and w.def.key
				return JS.arr({[0] = _t2, ((if _t1 ~= nil then _t1 else nil)), length = 2})
			end)
		wrap(nil, M_arena_light.Lights.prototype, "flash", "flash")
		-- (what a shot sets off, and a reload's spent cases: its player has done those)
		-- (and what a skill sets off as it runs: the blows it lands aren't theirs to show, though)
		local mark = function(_, name, v)
				local orig = M_arena_fighter.Fighter.prototype[name]
				JS.set(M_arena_fighter.Fighter.prototype, name, function(self, ...)
						local args = JS.pack(...)
						local was = M.fxShot
						M.fxShot = v
						do
							local _ok1, _s1, _v1 = JS.pcall(function()
								return 1, JS.fapply(orig, self, args)
							end)
							do
								M.fxShot = was
							end
							if not _ok1 then error(_s1, 0) end
							if _s1 == 1 then return _v1 end
						end
					end)
			end
		for _, name in JS.nextItem, JS.arr({[0] = "shoot", "reloadEvent", "updateGrapple", "updateCloak", "uncloak", "castDecoy", "unveil", length = 7}), -1 do
			mark(nil, name, 1)
		end
		mark(nil, "spinCut", 0)
	end

	M.playEffects = function(self, list)
		local self_
		do
			local _t2
			if M.N.watching then
				_t2 = nil
			else
				local _t1 = M.A.game.fighters:find(function(_, f) return f.peer == M_arena_net.myId(nil) end)
				_t2 = _t1 and _t1.nid
			end
			self_ = _t2
		end
		for _, _v in JS.of(list) do
			local m, args, by, shot = _v[0], _v[1], _v[2], _v[3]
			if by and by ~= 0 and by ~= "" and by == self_ and (shot and shot ~= 0 and shot ~= "" or M.OWN_MOVES:has(m)) then
				continue
			end
			if m == "flash" then
				M.A.game.lights:flash(JS.unpack(args))
				-- something big going off close by: the screen feels it
				if (args[2] or 0/0) >= 150 then
					local p = M.A.player
					local near = (if p and p ~= 0 and p ~= "" then math.max(0, 1 - JS.hypot((p.x or 0/0) - (args[0] or 0/0), (p.y or 0/0) - (args[1] or 0/0)) / 300) else 0)
					if near > 0 then
						M.A.renderer:kick((math.random() - 0.5) * 8 * near, (-6) * near)
					end
				end
			elseif m == "thrownGun" then
				local f = M.rev(nil, args[0])
				if f and f ~= 0 and f ~= "" and args[1] and args[1] ~= 0 and args[1] ~= "" then
					M.A.game.fx:thrownGun(f, {icon = M.A:iconOf(args[1])})
				end
			else
				if M.A.game.fx[m] then
					M.A.game.fx[m](M.A.game.fx, JS.unpack(args:map(function(_, a) return M.rev(nil, a) end)))
				end
			end
		end
	end

	M.ser = function(self, v, d)
		if d == nil then
			d = 0
		end
		if v == nil or v == nil then
			return nil
		end
		local ty = JS.typeof(v)
		if ty == "number" then
			return (if G.Number:isFinite(v) then (if G.Number:isInteger(v) then v else math.floor((v or 0/0) * 100 + 0.5) / 100) else 0)
		end
		if ty == "string" or ty == "boolean" then
			return v
		end
		if ty ~= "object" or (d or 0/0) > 7 then
			return nil
		end
		if JS.instanceof(v, M_arena_fighter.Fighter) then
			return {["$f"] = M.nidOf(nil, v)}
		end
		if JS.instanceof(v, M_arena_props.Prop) then
			if v.nid == nil then
				M.N.propIds = (M.N.propIds or 0/0) + 1
				local _t1 = M.N.propIds
				v.nid = _t1
			end
			local _t2 = v.nid
			return {["$p"] = _t2}
		end
		if JS.instanceof(v, M_combat_weapons.Weapon) then
			return {["$w"] = v.def.key, s = JS.assign({}, M.serObj(nil, v, d), {_reserve = v:get_reserve()})}
		end
		if JS.instanceof(v, M_combat_melee.MeleeWeapon) then
			return {["$m"] = M.meleeKey(nil, v), s = M.serObj(nil, v, d)}
		end
		if G.Array:isArray(v) then
			return v:map(function(_, x)
				local s = M.ser(nil, x, (d or 0/0) + 1)
				return (if s == nil then nil else s)
			end)
		end
		if JS.instanceof(v, G.Map) or JS.instanceof(v, G.Set) or JS.instanceof(v, G.HTMLCanvasElement) or JS.instanceof(v, G.HTMLImageElement) or JS.instanceof(v, G.CanvasRenderingContext2D) then
			return nil
		end
		return M.serObj(nil, v, d)
	end

	M.serObj = function(self, o, d)
		local out = {}
		for _, k in JS.nextItem, G.Object:keys(o), -1 do
			if M.SKIP:has(k) or JS.charAt(k, 0) == "_" then
				continue
			end
			local s = M.ser(nil, o[k], (d or 0/0) + 1)
			if s ~= nil then
				out[k] = s
			end
		end
		return out
	end

	M.rev = function(self, v, prev)
		if v == G.hostNull then
			return nil
		end
		if v == nil or JS.typeof(v) ~= "object" then
			return v
		end
		if G.Array:isArray(v) then
			return v:map(function(_, x) return M.rev(nil, x) end)
		end
		if JS.has(v, "$f") then
			local _t1 = M.N.fighters:get(v["$f"])
			return (if _t1 ~= nil then _t1 else nil)
		end
		if JS.has(v, "$p") then
			local _t2 = M.N.props:get(v["$p"])
			return (if _t2 ~= nil then _t2 else nil)
		end
		if JS.has(v, "$w") then
			local w = (if JS.instanceof(prev, M_combat_weapons.Weapon) and prev.def.key == v["$w"] then prev else nil)
			if not w and JS.truthy(M.A.weapons[v["$w"]]) then
				local gun
				do
					local _t3 = M_combat_weapons.Weapon.new(M.A.weapons[v["$w"]])
					w = _t3
					gun = _t3
				end
				gun.ammoSource = {
						count = function(_) return (if gun._reserve ~= nil then gun._reserve else 0) end,
						take = function(_, c, k)
						local t = math.min((k or 0/0), ((if gun._reserve ~= nil then gun._reserve else 0) or 0/0))
						gun._reserve = ((if gun._reserve ~= nil then gun._reserve else 0) or 0/0) - t
						return t
					end,
						give = function(_, c, k) gun._reserve = JS.add((if gun._reserve ~= nil then gun._reserve else 0), k) end,
					}
			end
			if w then
				M.assign(nil, w, v.s)
			end
			return w
		end
		if JS.has(v, "$m") then
			local def = (if v["$m"] == "fists" then M_arena_fighter.ARENA_FISTS else M_combat_melee.MELEE[v["$m"]])
			local m = (if JS.instanceof(prev, M_combat_melee.MeleeWeapon) and M.meleeKey(nil, prev) == v["$m"] then prev else nil)
			if not m and def and def ~= 0 and def ~= "" then
				m = M_combat_melee.MeleeWeapon.new(def)
			end
			if m then
				M.assign(nil, m, v.s)
			end
			return m or prev
		end
		local o = {}
		for _, k in JS.keyList(v) do
			o[k] = M.rev(nil, v[k])
		end
		return o
	end

	M.assign = function(self, target, s)
		for _, k in JS.keyList(s) do
			target[k] = M.rev(nil, s[k], target[k])
		end
	end

	M.changed = function(self, key, o, rules, leave)
	-- As the original, but a field that's become null is a field that's gone, in Lua: so what each kind of thing has ever
	-- had is remembered, and what's gone since goes out as JS.null.
	local N, SKIP, null = M.N, M.SKIP, JS.null
	rules = rules or {}
	local first = not N.sent:has(key)
	local last, out = N.sent:get(key) or {}, {}
	M._known = M._known or setmetatable({}, { __mode = "k" })
	local kind = getmetatable(key) or key
	local known = M._known[kind]
	if not known then
		known = {}
		M._known[kind] = known
		if rules == M.F_RULES then for _, l in { M.AUTH_KEYS, M.SKILL_KEYS } do for _, k in JS.of(l) do known[k] = true end end end
	end
	local function send(k, v)
		local rule = rules[k]
		if type(v) == "number" then
			if v < 0 and M.CLAMPED:has(k) then v = 0 end
			if type(rule) == "number" and rule > 0 then v = math.floor(v / rule + 0.5) * rule end
		end
		if rule then
			local h = "#" .. k
			local seen = last[h]
			last[h] = v
			if not first then
				if rule == "once" then return end
				-- (null counts as 0 when it's compared)
				local a = if type(v) == "number" then v elseif v == true then 1 else 0
				local b = if type(seen) == "number" then seen elseif seen == true then 1 else 0
				if rule == "up" and not (a < b) then return end
				if rule == "down" and not (a > b) then return end
				if rule == "run" and not (a < b or (a >= 0) ~= (b >= 0)) then return end
			end
		end
		if v == nil then
			if last[k] ~= "null" then out[k] = null; last[k] = "null" end
			return
		end
		if k == "roll" and v then v = { t = v.t, dir = v.dir, spin = v.spin } end
		local s = M.ser(nil, v, 1)
		if s == nil then return end
		local j = G.JSON:stringify(s)
		if last[k] ~= j then out[k] = s; last[k] = j end
	end
	for _, k in JS.keyList(o) do
		if type(k) == "string" and not SKIP:has(k) and (string.byte(k) ~= 95 or k == "_reserve") and not (leave and leave:has(k)) then
			known[k] = true
			local v = o[k]
			if type(v) ~= "function" then send(k, v) end
		end
	end
	for k in known do
		if o[k] == nil and not (leave and leave:has(k)) then send(k, nil) end
	end
	N.sent:set(key, last)
	return out
end

	-- what's changed of what's in a fighter's hand
	M.handDelta = function(self, f, out)
		local last
		do
			local _t1 = M.N.sent:get(f)
			last = (if _t1 ~= nil then _t1 else {})
		end
		-- (now and then all of it, whatever's changed: a screen that guessed wrong puts itself right)
		if math.fmod((M.N.snapN or 0/0), 90) == math.fmod((f.nid or 0/0), 8) * 10 then
			if f.gun and f.gun ~= 0 and f.gun ~= "" then
				M.N.sent:delete(f.gun)
			end
			M.N.sent:delete(f.melee)
			last.slot = nil
			last.quick = nil
		end
		if f.gun and f.gun ~= 0 and f.gun ~= "" then
			local d = M.changed(nil, f.gun, G.Object:assign(G.Object:create(nil), f.gun, {_reserve = JS.get(f.gun, "reserve", "get_reserve")}), M.GUN_RULES)
			if JS.truthy(G.Object:keys(d).length) or last["$gun"] ~= f.gun.def.key then
				out.gun = {["$w"] = f.gun.def.key, s = d}
			end
			last["$gun"] = f.gun.def.key
		elseif last["$gun"] ~= false then
			out.gun = G.hostNull
			last["$gun"] = false
		end
		local d = M.changed(nil, f.melee, f.melee, M.MELEE_RULES)
		local mk = M.meleeKey(nil, f.melee)
		if JS.truthy(G.Object:keys(d).length) or last["$melee"] ~= mk then
			out.melee = {["$m"] = mk, s = d}
		end
		last["$melee"] = mk
		M.N.sent:set(f, last)
	end

	M.snapshot = function(self)
		local g = M.A.game
		M.N.snapN = (M.N.snapN or 0/0) + 1
		local s = {t = math.floor((g.time or 0/0) * 1000 + 0.5) / 1000, rt = math.floor((G.performance:now() or 0/0) + 0.5) / 1000}
		-- how the round stands: what's changed
		local hd
		do
			local _t2 = M.A.state
			local _t3 = math.floor((M.A.stateT or 0/0) * 10 + 0.5) / 10
			local _t4 = M.A.round
			local _t5 = math.floor((M.A.roundT or 0/0) * 2 + 0.5) / 2
			local _t6 = M.A.overtime
			local _t7 = M.A.slow
			local _t8 = (if g.timeK ~= nil then g.timeK else 1)
			local _t9 = M.ser(nil, M.A.winner)
			local _t10 = M.ser(nil, M.A.champion)
			local _t1 = M.A.banner and M.A.banner.text
			hd = {
				st = _t2,
				sT = _t3,
				rd = _t4,
				rT = _t5,
				ot = _t6,
				sl = _t7,
				tk = _t8,
				wi = _t9,
				ch = _t10,
				bk = (if _t1 ~= nil then _t1 else nil),
				la = g.lights.lamps:map(function(_, l) return (if JS.truthy(JS.get(l, "on", "get_on")) then 1 else 0) end):join(""),
				ob = M.ser(nil, g.obj),
				tc = (if M.N.training and M.N.training ~= 0 and M.N.training ~= "" then JS.assign({}, M.A.trainCfg) else nil),
			}
		end
		local h = {}
		for _, k in JS.nextItem, JS.arr({[0] = "st", "sT", "rd", "rT", "ot", "sl", "tk", "wi", "ch", "bk", "la", "ob", "tc", length = 13}), -1 do
			local v = (if hd[k] ~= nil then hd[k] else G.hostNull)
			local j = G.JSON:stringify(v)
			if M.N.hdrSent[k] ~= j then
				h[k] = v
				M.N.hdrSent[k] = j
			end
		end
		if JS.has(h, "bk") then
			do
				local _t1 = M.ser(nil, M.A.banner)
				h.bn = (if _t1 ~= nil then _t1 else G.hostNull)
			end
		end
		if JS.truthy(G.Object:keys(h).length) then
			s.h = h
		end
		-- the fighters
		s.f = g.fighters:map(function(_, f)
				local e = {n = M.nidOf(nil, f)}
				if not M.N.sent:has(f) then
					e.i = JS.arr({[0] = f.name, f.color, (if f.hue ~= nil then f.hue else 0), (if f.sat ~= nil then f.sat else 1), (if f.team ~= nil then f.team else 0), (if f.peer ~= nil then f.peer else nil), (if f.skin ~= nil then f.skin else nil), ((if f.teamHue ~= nil then f.teamHue else nil)), length = 8})
				end
				if (if f.skin ~= nil then f.skin else nil) ~= (if f._skinSent ~= nil then f._skinSent else nil) then
					if not (e.i and e.i ~= 0 and e.i ~= "") then
						e.sk = (if f.skin ~= nil then f.skin else G.hostNull)
					end
					f._skinSent = (if f.skin ~= nil then f.skin else nil)
				end
				local delta = M.changed(nil, f, f, M.F_RULES, M.FAST)
				if f.decoy ~= f._decoySent then
					do
						local _t1 = M.ser(nil, f.decoy)
						delta.decoy = (if _t1 ~= nil then _t1 else G.hostNull)
					end
					f._decoySent = f.decoy
				end
				M.handDelta(nil, f, delta)
				if JS.truthy(G.Object:keys(delta).length) then
					e.s = delta
				end
				local k = M.fastOf(nil, f)
				local j = k:join()
				if j ~= f._kSent then
					e.k = k
					f._kSent = j
				end
				if f.peer and f.peer ~= 0 and f.peer ~= "" and f.peer ~= M_arena_net.myId(nil) then
					local c = M.N.ctl:get(f.peer)
					if c and c ~= 0 and c ~= "" and c.ack ~= f._ackSent then
						e.a = c.ack
						f._ackSent = c.ack
					end
				end
				return e
			end)
		-- the props: those new or changed, and which have gone
		local ids = G.Set.new()
		local ps = JS.arr({length = 0})
		do
			for _, p in JS.of(g.props) do
				local n
				do
					if p.nid == nil then
						M.N.propIds = (M.N.propIds or 0/0) + 1
						local _t1 = M.N.propIds
						p.nid = _t1
					end
					local _t2 = p.nid
					n = _t2
				end
				local d = M.changed(nil, p, p, M.PROP_RULES)
				ids:add(n)
				local fresh = not M.N.propLive:has(n)
				if fresh or JS.truthy(G.Object:keys(d).length) then
					ps:push((if fresh then {n = n, k = p.kind, s = d} else {n = n, s = d}))
				end
			end
		end
		local pd = JS.concat(M.N.propLive):filter(function(_, n) return not ids:has(n) end)
		M.N.propLive = ids
		if ps.length and ps.length ~= 0 and ps.length == ps.length then
			s.p = ps
		end
		if pd.length and pd.length ~= 0 and pd.length == pd.length then
			s.pd = pd
		end
		-- what's lying about to be picked up
		local pk = JS.arr({length = 0})
		for _, p in JS.of(g.pickups) do
			M.uidOf(nil, p)
			local fresh = not M.N.sent:has(p)
			local d = M.changed(nil, p, p, M.PICKUP_RULES)
			if fresh then
				d.uid = p.uid
			end
			if JS.truthy(G.Object:keys(d).length) then
				pk:push(JS.arr({[0] = p.uid, d, length = 2}))
			end
		end
		local pkIds = g.pickups:map(function(_, p) return p.uid end):join()
		if pkIds ~= M.N.pkSent then
			s.pl = g.pickups:map(function(_, p) return p.uid end)
			M.N.pkSent = pkIds
		end
		if pk.length and pk.length ~= 0 and pk.length == pk.length then
			s.pk = pk
		end
		-- the shots: each new one (where it is now, how far it's come), and how far each one that's ended got
		local bs = M.N.newShots:map(function(_, b)
				M.N.liveShots:add(b)
				return JS.arr({[0] = b.id, M.ser(nil, b.x), M.ser(nil, b.y), M.ser(nil, b.vx), M.ser(nil, b.vy), math.floor((b.travelled or 0/0) + 0.5), M.nidOf(nil, b.owner), b.sq, length = 8})
			end)
		M.N.newShots = JS.arr({length = 0})
		local bd = JS.arr({length = 0})
		for _, b in JS.of(M.N.liveShots) do
			if b.dead and b.dead ~= 0 and b.dead ~= "" then
				bd:push(JS.arr({[0] = b.id, (math.floor((b.travelled or 0/0) + 0.5)), length = 2}))
				M.N.liveShots:delete(b)
			end
		end
		if bs.length and bs.length ~= 0 and bs.length == bs.length then
			s.bs = bs
		end
		if bd.length and bd.length ~= 0 and bd.length == bd.length then
			s.bd = bd
		end
		-- the lists
		local l = {}
		for _, _v in JS.nextItem, M.LISTS, -1 do
			local k, name = _v[0], _v[1]
			for _, o in JS.of(g[name]) do
				if o and o ~= 0 and o ~= "" and JS.typeof(o) == "object" then
					M.uidOf(nil, o)
				end
			end
			local v = M.ser(nil, g[name])
			local j = G.JSON:stringify(v)
			if M.N.listSent[k] ~= j then
				l[k] = v
				M.N.listSent[k] = j
			end
		end
		if JS.truthy(G.Object:keys(l).length) then
			s.l = l
		end
		local ev = {}
		for _, _v in JS.nextItem, M.ONCE, -1 do
			local k, name = _v[0], _v[1]
			local fresh = g[name]:filter(function(_, o) return not (o._sent and o._sent ~= 0 and o._sent ~= "") end)
			if JS.len(fresh) and JS.len(fresh) ~= 0 and JS.len(fresh) ~= "" then
				ev[k] = M.ser(nil, fresh)
				for _, o in JS.of(fresh) do
					o._sent = true
				end
			end
		end
		if JS.truthy(G.Object:keys(ev).length) then
			s.ev = ev
		end
		if JS.truthy(M.noted and JS.len(M.noted)) then
			s.fx = M.noted
		end
		return s
	end

	-- (on the others' screens) a state from the host, put into the game
	M.applySnapshot = function(self, s)
		local g = M.A.game
		local me = M_arena_net.myId(nil)
		-- where the host is in time against us, and how unevenly its states get here: how much later than
		-- the best lately this one came. (Time by when it arrived, not when this frame got to it.)
		local lag = (s.rt or 0/0) - (s._at or 0/0)
		M.N.offset = (if M.N.offset == nil or lag > (M.N.offset or 0/0) then lag else (M.N.offset or 0/0) + (lag - (M.N.offset or 0/0)) * 0.005)
		M.N.jit = math.max((M.N.offset or 0/0) - lag, (M.N.jit or 0/0) * 0.985)
		if M.N.lastRt ~= nil and (s.rt or 0/0) > (M.N.lastRt or 0/0) then
			M.N.gap = (M.N.gap or 0/0) + ((s.rt or 0/0) - (M.N.lastRt or 0/0) - (M.N.gap or 0/0)) * 0.1
		end
		M.N.lastRt = s.rt
		if JS.truthy(JS.get(s, "h", "get_h")) then
			M.applyHeader(nil, JS.get(s, "h", "get_h"))
		end
		-- the fighters: any new ones made (a shadow clone) - first, as the others' states may name them -
		-- any gone dropped, each brought up to date
		do
			for _, e in JS.of(s.f) do
				if M.N.fighters:has(e.n) or not (e.i and e.i ~= 0 and e.i ~= "") then
					continue
				end
				local name, color, hue, sat, team, peer, skin, teamHue
				do
					local _t1 = JS.iterable(e.i)
					name = _t1[0]
					color = _t1[1]
					hue = _t1[2]
					sat = _t1[3]
					team = _t1[4]
					peer = _t1[5]
					skin = _t1[6]
					teamHue = _t1[7]
				end
				local f = M_arena_fighter.Fighter.new(g, M.A.images, {name = name, color = color, hue = hue, sat = sat, skin = (if skin ~= nil then skin else nil), teamHue = (if teamHue ~= nil then teamHue else nil)})
				f.nid = e.n
				f.team = team
				f.peer = peer
				M.N.fighters:set(e.n, f)
			end
		end
		local keep = JS.arr({length = 0})
		do
			for _, e in JS.of(s.f) do
				local f = M.N.fighters:get(e.n)
				if not (f and f ~= 0 and f ~= "") then
					M.askResync(nil)
					continue
				end
				keep:push(f)
				local own = f.peer == me and not M.N.watching
				if e.sk ~= nil and (if f.skin ~= nil then f.skin else G.hostNull) ~= e.sk then
					f:setSkin(M.val(nil, e.sk))
				end
				if own and e.a ~= nil and (e.a or 0/0) > (M.N.ack or 0/0) then
					M.N.ack = e.a
				end
				if e.k and e.k ~= 0 and e.k ~= "" then
					local x, y, vx, vy, aim, b
					do
						local _t1 = JS.iterable(e.k)
						x = _t1[0]
						y = _t1[1]
						vx = _t1[2]
						vy = _t1[3]
						aim = _t1[4]
						b = _t1[5]
					end
					local onGround = not not JS.truthy(JS.band((b or 0/0), 1))
					local onLadder = not not JS.truthy(JS.band((b or 0/0), 2))
					local crouch = not not JS.truthy(JS.band((b or 0/0), 4))
					local facing = (if JS.truthy(JS.band((b or 0/0), 8)) then 1 else -1)
					f._sx = x
					f._sy = y
					f._aim = aim
					f._fc = facing
					if own then
						G.Object:assign(M.N.auth, {
								x = x,
								y = y,
								vx = vx,
								vy = vy,
								onGround = onGround,
								onLadder = onLadder,
								crouch = crouch,
								facing = facing,
							})
						M.N.authNew = true
					else
						G.Object:assign(f, {vx = vx, vy = vy, onGround = onGround, onLadder = onLadder, crouch = crouch, facing = facing})
					end
				end
				if e.s and e.s ~= 0 and e.s ~= "" then
					M.applyFighter(nil, f, e.s, own)
				end
				if own and e.a ~= nil then
					M.N.authNew = true
				end
				if f._sx ~= nil then
					do
						if f._h == nil then
							f._h = JS.arr({length = 0})
						end
						local _t2 = f._h
						_t2:push({t = s.rt, x = f._sx, y = f._sy, a = (if f._aim ~= nil then f._aim else f.aim), fc = (if f._fc ~= nil then f._fc else f.facing)})
					end
					if (JS.len(f._h) or 0/0) > 16 then
						f._h:shift()
					end
				end
			end
		end
		for _, id in JS.nextItem, JS.concat(M.N.fighters:keys()), -1 do
			if not keep:includes(M.N.fighters:get(id)) then
				M.N.fighters:delete(id)
			end
		end
		g.fighters = keep
		local mine = keep:find(function(_, f) return f.peer == me end)
		if mine and mine ~= 0 and mine ~= "" and not M.N.watching then
			M.A.player = mine
		elseif not keep:includes(M.A.player) or M.N.watching and M.A.player == mine and not (mine.alive and mine.alive ~= 0 and mine.alive ~= "") then
			do
				local _t1 = keep:find(function(_, f) return not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end)
				local _t2 = (if _t1 ~= nil then _t1 else keep[0])
				M.A.player = (if _t2 ~= nil then _t2 else M.A.player)
			end
		end
		-- our own fighter's hand: the host's caught up with everything we've done, so its word goes
		if mine and mine ~= 0 and mine ~= "" and not M.N.watching and (M.N.ack or 0/0) >= (M.N.combatSeq or 0/0) then
			M.flushDeferred(nil, mine)
		end
		-- the props
		if s.p and s.p ~= 0 and s.p ~= "" or s.pd and s.pd ~= 0 and s.pd ~= "" then
			for _, e in JS.of((if s.p ~= nil then s.p else JS.arr({length = 0}))) do
				local p = M.N.props:get(e.n)
				if not (p and p ~= 0 and p ~= "") then
					p = M_arena_props.Prop.new(e.k, 0, 0)
					p.nid = e.n
					M.N.props:set(e.n, p)
				end
				local dx = p.x
				local dy = p.y
				local seen = p._seen
				M.assign(nil, p, e.s)
				-- (moved: eased there - see clientFrame)
				p._tx = p.x
				p._ty = p.y
				if seen and seen ~= 0 and seen ~= "" then
					p.x = dx
					p.y = dy
				end
				p._seen = true
			end
			for _, n in JS.of((if s.pd ~= nil then s.pd else JS.arr({length = 0}))) do
				M.N.props:delete(n)
			end
			g.props = JS.concat(M.N.props:values())
		end
		-- what's lying about
		do
			for _, _v in JS.of((if s.pk ~= nil then s.pk else JS.arr({length = 0}))) do
				local uid, d = _v[0], _v[1]
				local p = M.N.pickups:get(uid)
				if not (p and p ~= 0 and p ~= "") then
					do
						local _t2 = M.N.pickups
						local _t3 = uid
						local _t1 = {
							uid = uid,
							life = 30,
							bob = 0,
							beam = 0,
							ready = false,
							vx = 0,
							vy = 0,
						}
						p = _t1
						_t2:set(_t3, _t1)
					end
				end
				M.assign(nil, p, d)
			end
		end
		if s.pl and s.pl ~= 0 and s.pl ~= "" then
			local live = G.Set.new(s.pl)
			for _, uid in JS.nextItem, JS.concat(M.N.pickups:keys()), -1 do
				if not live:has(uid) then
					M.N.pickups:delete(uid)
				end
			end
			g.pickups = s.pl:map(function(_, uid) return M.N.pickups:get(uid) end):filter(G.Boolean)
		end
		-- the shots: new ones, carried on by each screen from here (ours that we've fired already, not again);
		-- ended ones, how far they got
		do
			for _, _v in JS.of((if s.bs ~= nil then s.bs else JS.arr({length = 0}))) do
				local id, x, y, vx, vy, tr, owner, sq = _v[0], _v[1], _v[2], _v[3], _v[4], _v[5], _v[6], _v[7]
				local o = M.N.fighters:get(owner)
				local ownShot
				do
					local _t1 = (if sq and sq ~= 0 and sq ~= "" and sq == sq then o else sq)
					ownShot = (((if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then o.peer == me else _t1)) and (not M.N.watching)) and M.N.predicted:has(sq)
				end
				if ownShot then
					continue
				end
				do
					local _t7 = M.N.shots
					local _t2 = id
					local _t3 = x
					local _t4 = y
					local _t5 = vx
					local _t6 = vy
					local _t1 = JS.hypot((vx or 0/0), (vy or 0/0))
					_t7:push({
						id = _t2,
						x0 = _t3,
						y0 = _t4,
						vx = _t5,
						vy = _t6,
						speed = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1),
						rt0 = s.rt,
						tr0 = tr,
						owner = o,
						x = x,
						y = y,
						travelled = 0,
						["end"] = math.huge,
						dead = false,
						violet = not not JS.truthy(o and o.gun and o.gun.def.violet),
					})
				end
			end
		end
		for _, _v in JS.of((if s.bd ~= nil then s.bd else JS.arr({length = 0}))) do
			local id, tr = _v[0], _v[1]
			local b = M.N.shots:find(function(_, o) return o.id == id end)
			if b and b ~= 0 and b ~= "" then
				b["end"] = tr
			end
		end
		-- the lists
		if s.l and s.l ~= 0 and s.l ~= "" then
			do
				for _, _v in JS.nextItem, M.LISTS, -1 do
					local k, name = _v[0], _v[1]
					if JS.has(s.l, k) then
						local list
						do
							local _t1 = M.rev(nil, s.l[k])
							list = (if _t1 ~= nil then _t1 else JS.arr({length = 0}))
						end
						local trk = M.N.trk
						do
							for _, o in JS.of(list) do
								if not (o and o ~= 0 and o ~= "") then
									continue
								end
								if name == "thrown" and not (o.img and o.img ~= 0 and o.img ~= "") then
									do
										local _t2
										if o.kind == "gun" then
											_t2 = M.A:iconOf(o.key)
										else
											local _t1 = M_combat_melee.MELEE[o.key]
											_t2 = _t1 and _t1.img
										end
										o.img = _t2
									end
								end
								if o.uid == nil then
									continue
								end
								local was = trk:get(o.uid)
								if JS.truthy(was and was.pix) then
									o.pix = was.pix
								end
								if JS.truthy(was and was.burn) then
									o.burn = was.burn
								end
								if JS.truthy(was and was._pts) then
									o._pts = was._pts
								end
								o._hx = o.x
								o._hy = o.y
								o._rt = s.rt
								if was and was ~= 0 and was ~= "" then
									o._px = was.x
									o._py = was.y
								end
								trk:set(o.uid, o)
							end
						end
						g[name] = list
					end
				end
			end
		end
		do
		local _t1 = M.trackAge
		M.trackAge = _t1 + 1
			if _t1 > 300 then
				M.trackAge = 0
				local live = G.Set.new()
				for _, _v in JS.nextItem, M.LISTS, -1 do
					local name = _v[1]
					for _, o in JS.of(g[name]) do
						if (o and o.uid) ~= nil then
							live:add(o.uid)
						end
					end
				end
				for _, uid in JS.nextItem, JS.concat(M.N.trk:keys()), -1 do
					if not live:has(uid) then
						M.N.trk:delete(uid)
					end
				end
			end
		end
		g.time = s.t
		-- what's happened: shown as it comes to be drawn (ours at once), rather than before what's drawn gets there
		if s.ev and s.ev ~= 0 and s.ev ~= "" or s.fx and s.fx ~= 0 and s.fx ~= "" then
			M.N.later:push({rt = s.rt, ev = s.ev, fx = s.fx})
		end
	end

	M.applyHeader = function(self, h)
		local g = M.A.game
		if JS.has(h, "rd") and h.rd ~= M.A.round then
			-- a new round: a clean level, nothing left over from the last
			g.fx = M_arena_fx.Fx.new(g.level)
			g.lights = M_arena_light.Lights.new(g.level)
			M.N.shots = JS.arr({length = 0})
			M.N["local"] = JS.arr({length = 0})
			M.N.later = JS.arr({length = 0})
			M.N.pickups:clear()
			M.N.trk:clear()
			for _, name in JS.nextItem, JS.arr({[0] = "bullets", "grenades", "pickups", "thrown", "arrows", "voids", "galaxies", "swordSets", "bats", "bloods", "rifts", "numbers", "blasts", "punches", "bursts", "fists", "feed", "fangs", "missiles", "tags", length = 20}), -1 do
				g[name] = JS.arr({length = 0})
			end
		end
		if JS.has(h, "st") then
			M.A.state = h.st
		end
		if JS.has(h, "sT") then
			M.A.stateT = h.sT
		end
		if JS.has(h, "rd") then
			M.A.round = h.rd
		end
		if JS.has(h, "rT") then
			M.A.roundT = h.rT
		end
		if JS.has(h, "ot") then
			M.A.overtime = M.val(nil, h.ot)
		end
		if JS.has(h, "sl") then
			M.A.slow = M.val(nil, h.sl)
		end
		if JS.has(h, "bn") then
			M.A.banner = M.rev(nil, h.bn)
		end
		if JS.has(h, "wi") then
			M.A.winner = M.rev(nil, h.wi)
		end
		if JS.has(h, "ch") then
			M.A.champion = M.rev(nil, h.ch)
		end
		if JS.has(h, "tk") then
			g.timeK = h.tk
		end
		if JS.has(h, "ob") then
			g.obj = M.rev(nil, h.ob)
		end
		if JS.truthy(M.val(nil, h.tc)) then
			G.Object:assign(M.A.trainCfg, h.tc)
		end
		if JS.has(h, "la") then
			JS.concat(h.la):forEach(function(_, c, i)
					local l = g.lights.lamps[i]
					if l and l ~= 0 and l ~= "" then
						l.on = c == "1"
					end
				end)
		end
	end

	M.askResync = function(self)
		local now = G.performance:now()
		if (now or 0/0) - ((if M.N.resyncAt ~= nil then M.N.resyncAt else -9000000000) or 0/0) < 1000 then
			return
		end
		M.N.resyncAt = now
		if M.N.room then
			M.N.room:send({t = "resync"}, M.N.room.hostId)
		end
	end

	M.applyFighter = function(self, f, s, own)
		if own and own ~= 0 and own ~= "" then
			do
				for _, k in JS.nextItem, JS.concat(M.AUTH_KEYS, M.SKILL_KEYS), -1 do
					if JS.has(s, k) then
						do
							local _t3
							if s[k] == G.hostNull then
								_t3 = G.hostNull
							else
								local _t2
								if JS.typeof(s[k]) == "object" then
									local _t1 = M.rev(nil, s[k])
									_t2 = (if _t1 ~= nil then _t1 else G.hostNull)
								else
									_t2 = s[k]
								end
								_t3 = _t2
							end
							M.N.auth[k] = _t3
						end
						M.N.authNew = true
						s[k] = nil
					end
				end
			end
			s.fade = nil
			s.trail = nil
			s.flipT = nil
			s.flipDir = nil
			if s.hp ~= nil and (s.hp or 0/0) < (f.hp or 0/0) and f.alive and f.alive ~= 0 and f.alive ~= "" then
				M.A.renderer:kick((math.random() - 0.5) * 5, (math.random() - 0.5) * 4)
			end
			-- a slash from a skill (the grapple's spin) we don't do ourselves; the rest we have
			if JS.truthy(M.val(nil, s.slashes)) then
				for _, sl in JS.of(s.slashes) do
					if JS.truthy(sl and sl.spin) and not JS.truthy(f.slashes:some(function(_, o) return o.spin end)) then
						f.slashes:push(M.rev(nil, sl))
					end
				end
				s.slashes = nil
			end
			local d = M.N.deferred
			for _, k in JS.nextItem, M.HAND_KEYS, -1 do
				if not JS.has(s, k) then
					continue
				end
				local v = s[k]
				-- (a gun's or a swing's looks are ours already, from the shots we've fired: only the rest of it is the host's)
				if JS.typeof(v) == "object" and JS.truthy(v and v["$w"]) then
					for _, l in JS.nextItem, M.GUN_LOOKS, -1 do
						v.s[l] = nil
					end
				end
				if JS.typeof(v) == "object" and JS.truthy(v and v["$m"]) then
					for _, l in JS.nextItem, M.MELEE_LOOKS, -1 do
						v.s[l] = nil
					end
				end
				local was = d[k]
				if v and v ~= 0 and v ~= "" and was and was ~= 0 and was ~= "" and JS.typeof(v) == "object" and JS.typeof(was) == "object" and (was["$w"] == v["$w"] and was["$w"] and was["$w"] ~= 0 and was["$w"] ~= "" or was["$m"] == v["$m"] and was["$m"] and was["$m"] ~= 0 and was["$m"] ~= "") then
					G.Object:assign(was.s, v.s)
				else
					d[k] = v
				end
				s[k] = nil
			end
		end
		if JS.truthy(M.val(nil, s.roll)) then
			do
				local _t1 = f.roll and f.roll.trail
				s.roll.trail = (if _t1 ~= nil then _t1 else JS.arr({length = 0}))
			end
		end
		M.assign(nil, f, s)
	end

	M.flushDeferred = function(self, f)
		local d = M.N.deferred
		if not JS.truthy(G.Object:keys(d).length) then
			return
		end
		M.N.deferred = {}
		-- (not the reload's progress, while ours is running on ahead of the host's: only if it's over)
		local g = d.gun
		local w = f.gun
		if JS.truthy(g and g["$w"]) and w and w ~= 0 and w ~= "" and w.def.key == g["$w"] and JS.truthy(JS.get(w, "reloading", "get_reloading")) and (g.s.reload or 0/0) >= 0 then
			g.s.reload = nil
		end
		M.assign(nil, f, d)
	end

	-- ---------- the host's side ----------
	-- Where a fighter was, this long ago (the host keeps a note of it, every frame). A player's shot is
	-- judged against where they saw everyone when they fired: they send what time it was on the host, as
	-- far as what they were looking at goes, and it's tested as if the others were still there then.
	-- (Not if they've jumped since - a respawn; and only so far back.)
	M.pastOf = function(self, f, ago)
		local h = f._past
		if not JS.truthy(h and JS.len(h)) then
			return nil
		end
		local t = (G.performance:now() or 0/0) / 1000 - (ago or 0/0)
		for i = (JS.len(h) or 0/0) - 1, 0 + 1e-9, -1 do
			local a = h[i - 1]
			local b = h[i]
			if (a.t or 0/0) > t then
				continue
			end
			if JS.hypot((b.x or 0/0) - (a.x or 0/0), (b.y or 0/0) - (a.y or 0/0)) > 60 then
				return nil
			end
			local k = (if (b.t or 0/0) > (a.t or 0/0) then math.min(1, (t - (a.t or 0/0)) / ((b.t or 0/0) - (a.t or 0/0))) else 1)
			return {x = (a.x or 0/0) + ((b.x or 0/0) - (a.x or 0/0)) * k, y = (a.y or 0/0) + ((b.y or 0/0) - (a.y or 0/0)) * k, facing = (if k < 0.5 then a.facing else b.facing)}
		end
		return nil
	end

	M.notePositions = function(self)
		local now = (G.performance:now() or 0/0) / 1000
		do
			for _, f in JS.of(M.A.game.fighters) do
				local h
				do
					if f._past == nil then
						f._past = JS.arr({length = 0})
					end
					local _t1 = f._past
					h = _t1
				end
				h:push({t = now, x = f.x, y = f.y, facing = f.facing})
				while (JS.len(h) or 0/0) > 2 and (h[0].t or 0/0) < now - 0.5 do
					h:shift()
				end
			end
		end
	end

	M.encodeCmd = function(self, c)
		local b = JS.shl(math.sign(((if c.move and c.move ~= 0 and c.move ~= "" and c.move == c.move then c.move else 0) or 0/0)) + 1, 16)
		M.BITS:forEach(function(_, k, i)
				if c[k] and c[k] ~= 0 and c[k] ~= "" then
					b = JS.bor(b, JS.shl(1, (i or 0/0)))
				end
			end)
		local out = JS.arr({[0] = c.seq, b, (if c.aim == nil or c.aim == nil then nil else math.floor((c.aim or 0/0) * 1000 + 0.5)), (if c.target and c.target ~= 0 and c.target ~= "" then math.floor((c.target.x or 0/0) + 0.5) else nil), ((if c.target and c.target ~= 0 and c.target ~= "" then math.floor((c.target.y or 0/0) + 0.5) else nil)), length = 5})
		local card = M.cardCode(nil, c)
		local truck = M.truckCode(nil, c)
		if c.slot and c.slot ~= 0 and c.slot ~= "" or c.cycle and c.cycle ~= 0 and c.cycle ~= "" or c.prey ~= nil or card and card ~= 0 and card == card or truck and truck ~= 0 and truck ~= "" then
			out:push((if c.slot and c.slot ~= 0 and c.slot ~= "" and c.slot == c.slot then c.slot else 0), (if c.cycle and c.cycle ~= 0 and c.cycle ~= "" and c.cycle == c.cycle then c.cycle else 0))
		end
		if c.prey ~= nil or card and card ~= 0 and card == card or truck and truck ~= 0 and truck ~= "" then
			out:push((if c.prey ~= nil then c.prey else nil))
		end
		if card and card ~= 0 and card == card or truck and truck ~= 0 and truck ~= "" then
			out:push((if card and card ~= 0 and card == card then card else 0))
		end
		if truck and truck ~= 0 and truck ~= "" then
			out:push(truck)
		end
		return out
	end

	-- (the host) what came in, as a command - nothing in it taken on trust
	M.decodeCmd = function(self, r)
		if not G.Array:isArray(r) or not G.Number:isInteger(r[0]) or not G.Number:isInteger(r[1]) then
			return nil
		end
		local b = r[1]
		local c = {seq = r[0], move = JS.band(JS.sar((b or 0/0), 16), 3) - 1}
		M.BITS:forEach(function(_, k, i) c[k] = not not JS.truthy(JS.band((b or 0/0), JS.shl(1, (i or 0/0)))) end)
		c.aim = (if G.Number:isFinite(r[2]) then (r[2] or 0/0) / 1000 else nil)
		c.target = (if G.Number:isFinite(r[3]) and G.Number:isFinite(r[4]) then {x = r[3], y = r[4]} else nil)
		c.slot = (if r[5] == 1 or r[5] == 2 or r[5] == 3 then r[5] else 0)
		c.cycle = (if r[6] == 1 or r[6] == -1 then r[6] else 0)
		if G.Number:isInteger(r[7]) then
			c.prey = r[7]
		end
		if G.Number:isInteger(r[8]) and (r[8] or 0/0) > 0 and (r[8] or 0/0) < 25 then
			c.cardHover = (M_arena_skillfx.CARD_KINDS[math.fmod((r[8] or 0/0), 5) - 1]) or nil
			c.cardPick = (M_arena_skillfx.CARD_KINDS[math.floor((r[8] or 0/0) / 5) - 1]) or nil
		end
		if G.Number:isInteger(r[9]) and (r[9] or 0/0) > 0 and (r[9] or 0/0) < 144 then
			c.truckHover = math.fmod((r[9] or 0/0), 16) - 1
			c.truckPick = math.floor((r[9] or 0/0) / 16) - 1
		end
		return c
	end

	M.ctlOf = function(self, peer)
		local e = M.N.ctl:get(peer)
		if not (e and e ~= 0 and e ~= "") then
			do
				local _t2 = M.N.ctl
				local _t3 = peer
				local _t1 = {
					q = JS.arr({length = 0}),
					last = 0,
					ack = 0,
					bank = 0.1,
					pace = 0,
					at = 0,
					rewind = 0,
				}
				e = _t1
				_t2:set(_t3, _t1)
			end
		end
		return e
	end

	-- (the host) each other player's fighter, moved by their commands, one at a time - evenly, however they
	-- came in. Their time is real time: a burst after a hold-up gets through quicker - any queue is worked
	-- off fast, or everything they do would be that much later from then on - but no more than they've been
	-- held up (the bank), so nobody can run faster by sending more.
	M.updateRemotes = function(self, dt, live)
		if M.N.mode ~= "host" then
			return
		end
		local real = (dt or 0/0) / ((if M.A.slow and M.A.slow ~= 0 and M.A.slow ~= "" and M.A.slow == M.A.slow then M.A.slow else 1) or 0/0)
		local now = G.performance:now()
		do
			for _, f in JS.of(M.A.game.fighters) do
				if not (f.peer and f.peer ~= 0 and f.peer ~= "") or f.peer == M_arena_net.myId(nil) or f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "" then
					continue
				end
				local e = M.N.ctl:get(f.peer)
				local m = M.N.members:find(function(_, x) return x.id == f.peer end)
				local on
				do
					local _t1 = (if live and live ~= 0 and live ~= "" and live == live then m else live)
					on = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not (m.away and m.away ~= 0 and m.away ~= "") else _t1)
				end
				local wk = (if JS.truthy(JS.get(f, "ownTime", "get_ownTime")) then 1 else (if M.A.game.timeK ~= nil then M.A.game.timeK else 1))
				if not (e and e ~= 0 and e ~= "") then
					f:update((dt or 0/0) * (wk or 0/0), M.A.IDLE)
					continue
				end
				if not (f.alive and f.alive ~= 0 and f.alive ~= "") or not on then
					e.ran = now
					if JS.len(e.q) and JS.len(e.q) ~= 0 and JS.len(e.q) ~= "" then
						e.ack = JS.S.at(e.q, -1).seq
						JS.setLength(e.q, 0)
					end
					f:update((dt or 0/0) * (wk or 0/0), M.A.IDLE)
					continue
				end
				-- (by the clock: after the host itself has stalled the game only makes up so much of that time)
				local gone = math.max(real, ((now or 0/0) - ((if e.ran ~= nil then e.ran else now) or 0/0)) / 1000)
				e.ran = now
				e.bank = math.min(1.6, ((e.bank or 0/0) + gone or 0/0))
				e.pace = math.min(0.1, ((e.pace or 0/0) + real * (if (JS.len(e.q) or 0/0) > 12 then 4 else (if (JS.len(e.q) or 0/0) > 4 then 2 else (if (JS.len(e.q) or 0/0) > 2 then 1.25 else 1))) or 0/0))
				M.fxBy = M.nidOf(nil, f)
				f.rewind = e.rewind
				local ran = 0
				while JS.len(e.q) and JS.len(e.q) ~= 0 and JS.len(e.q) ~= "" and (e.pace or 0/0) >= 0.016649999999999998 and (e.bank or 0/0) >= 0.016649999999999998 and f.alive and f.alive ~= 0 and f.alive ~= "" do
					local c = e.q:shift()
					e.pace = (e.pace or 0/0) - 0.016666666666666666
					e.bank = (e.bank or 0/0) - 0.016666666666666666
					e.ack = c.seq
					if c.pickup and c.pickup ~= 0 and c.pickup ~= "" then
						f.pickupPressed = true
					end
					f.shotSeed = c.seq
					do
						local _t2
						if c.prey == nil then
							_t2 = nil
						else
							local _t1 = M.A.game.fighters:find(function(_, o) return o.nid == c.prey end)
							_t2 = (if _t1 ~= nil then _t1 else nil)
						end
						f.preyHint = _t2
					end
					f:update(0.016666666666666666 * (M.A.slow or 0/0) * ((if JS.truthy(JS.get(f, "ownTime", "get_ownTime")) then 1 else (if M.A.game.timeK ~= nil then M.A.game.timeK else 1)) or 0/0), c)
					ran = ran + 1
				end
				if not (JS.len(e.q) and JS.len(e.q) ~= 0 and JS.len(e.q) ~= "") then
					e.pace = math.min((e.pace or 0/0), 0.016666666666666666)
				end
				-- gone quiet: hands off, rather than hang in the air as they were
				if not (ran and ran ~= 0 and ran == ran) and not (JS.len(e.q) and JS.len(e.q) ~= 0 and JS.len(e.q) ~= "") and (now or 0/0) - (e.at or 0/0) > 350 then
					f:update((dt or 0/0) * (wk or 0/0), M.A.IDLE)
				end
				M.fxBy = 0
			end
		end
	end

	-- (the host) the state of the game out to everyone
	M.hostFrame = function(self, dt)
		if M.N.mode ~= "host" or not M.N.playing or not (M.N.room and M.N.room ~= 0 and M.N.room ~= "") then
			return
		end
		if M.noted == nil then
			M.noted = JS.arr({length = 0})
		end
		M.notePositions(nil)
		-- seats held for players who've dropped out: only so long
		for _, m in JS.nextItem, JS.concat(M.N.members), -1 do
			if m.away and m.away ~= 0 and m.away ~= "" and (G.performance:now() or 0/0) - (m.away or 0/0) > 20000 then
				M.dropMember(nil, m)
			end
		end
		-- those who've left: their bodies off the field. (Not on the results: they're still in the scores there)
		if M.A.state ~= "match" and JS.truthy(M.A.game.fighters:some(function(_, f)
				return (if f._goneAt and f._goneAt ~= 0 and f._goneAt ~= "" and f._goneAt == f._goneAt then (G.performance:now() or 0/0) >= (f._goneAt or 0/0) else f._goneAt)
			end)) then
			M.A.game.fighters = M.A.game.fighters:filter(function(_, f)
					if not (f._goneAt and f._goneAt ~= 0 and f._goneAt ~= "") or (G.performance:now() or 0/0) < (f._goneAt or 0/0) then
						return true
					end
					f._goneAt = 0
					f.alive = false
					M.N.benched:set(f.peer, f)
					do
						if M.A.game.leftMatch == nil then
							M.A.game.leftMatch = JS.arr({length = 0})
						end
						local _t1 = M.A.game.leftMatch
						_t1:push(f)
					end
					return false
				end)
		end
		-- nobody left on the field but us, and nobody on their way: that's the match, and ours. The results, then back to the room
		if not (M.N.training and M.N.training ~= 0 and M.N.training ~= "") and not (M.N.joiners.size and M.N.joiners.size ~= 0 and M.N.joiners.size == M.N.joiners.size) and M.A.state ~= "match" and not JS.truthy(M.A.game.fighters:some(function(_, f)
				return f.peer ~= M_arena_net.myId(nil) and not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") and not (f._goneAt and f._goneAt ~= 0 and f._goneAt ~= "")
			end)) then
			local me
			do
				local _t1 = M.A.game.fighters:find(function(_, f) return f.peer == M_arena_net.myId(nil) end)
				me = (if _t1 ~= nil then _t1 else M.A.player)
			end
			me.wins = math.max((me.wins or 0/0), (M.A.settings.wins or 0/0))
			M.A.champion = me
			M.A.game.walkover = true
			M.A.state = "match"
			M.A.stateT = 0
			M.A.banner = nil
			M.A.slow = 1
			M.N.menu = false
		end
		M.N.sendT = (M.N.sendT or 0/0) - (dt or 0/0)
		-- (not a burst of them, catching up after a hold-up here: only the latest's any use)
		local clock = G.performance:now()
		if (M.N.sendT or 0/0) > 0 or (clock or 0/0) - ((if M.N.sentAt ~= nil then M.N.sentAt else -1000000000) or 0/0) < (M.snapEvery(nil) or 0/0) * 700 then
			return
		end
		M.N.sentAt = clock
		M.N.sendT = math.max(0, ((M.N.sendT or 0/0) + (M.snapEvery(nil) or 0/0) or 0/0))
		if M.A.round ~= M.N.sentRound then
			M.N.sentRound = M.A.round
			M.N.liveShots:clear()
		end
		local s = M.snapshot(nil)
		M.noted = JS.arr({length = 0})
		if not (M.N.room.peers.size and M.N.room.peers.size ~= 0 and M.N.room.peers.size ~= "") then
			return
		end
		-- (not to those who've gone back to the room: they aren't looking)
		local out = M.N.members:filter(function(_, m) return (if m.out and m.out ~= 0 and m.out ~= "" and m.out == m.out then m.id ~= M_arena_net.myId(nil) else m.out) end):map(function(_, m) return m.id end)
		local to = (if out.length and out.length ~= 0 and out.length == out.length then JS.concat(M.N.room.peers):filter(function(_, id) return not out:includes(id) end) else nil)
		if not to or to.length and to.length ~= 0 and to.length == to.length then
			M.N.room.snap:send(s, (if to then {target = to} else nil))
		end
	end

	-- ---------- the player's side ----------
	-- (the others) a frame: what's come in put in, our fighter's commands run, everyone else eased along
	M.clientFrame = function(self, dt)
		local g = M.A.game
		if M.N.snaps.length and M.N.snaps.length ~= 0 and M.N.snaps.length == M.N.snaps.length then
			for _, s in JS.nextItem, M.N.snaps:splice(0), -1 do
				M.applySnapshot(nil, s)
			end
			M.N.gotSnap = true
		end
		if not M.N.gotSnap then
			return
		end
		g.time = JS.add(g.time, dt)
		-- how far back to draw everyone: a state's gap, how much later than the best they've been lately, a hair.
		-- Longer quickly, shorter slowly (a change of pace nobody sees)
		local want = math.max(0.025, math.min(0.3, (((M.N.gap or 0/0) + (M.N.jit or 0/0) * 1.1 or 0/0) + 0.008 or 0/0)))
		if M.N.delay == nil then
			M.N.delay = want
		end
		M.N.delay = (M.N.delay or 0/0) + math.max(-(dt or 0/0) * 0.06, math.min((dt or 0/0) * 0.6, want - (M.N.delay or 0/0)))
		local hostNow = (G.performance:now() or 0/0) / 1000 + ((if M.N.offset ~= nil then M.N.offset else 0) or 0/0)
		local then_ = (hostNow or 0/0) - (M.N.delay or 0/0)
		M.N["then"] = then_
		-- what's happened, as it comes to be drawn
		while M.N.later.length and M.N.later.length ~= 0 and M.N.later.length == M.N.later.length and (M.N.later[0].rt or 0/0) <= then_ do
			local ev, fx
			do
				local _t1 = M.N.later:shift()
				ev = _t1.ev
				fx = _t1.fx
			end
			if ev and ev ~= 0 and ev ~= "" then
				M.playOnce(nil, ev)
			end
			if fx and fx ~= 0 and fx ~= "" then
				M.playEffects(nil, fx)
			end
		end
		local live = M.A.state == "fight" or M.A.state == "end" or M.A.state == "training"
		local self_ = (if M.N.watching then nil else g.fighters:find(function(_, f) return f.peer == M_arena_net.myId(nil) end))
		local predicting = (not not (self_ and self_ ~= 0 and self_ ~= "") and live) and self_.alive
		if predicting and predicting ~= 0 and predicting ~= "" then
			M.runOwn(nil, self_, dt)
		elseif self_ and self_ ~= 0 and self_ ~= "" then
			-- (out of the fight, or not started: where the host says, no commands to run)
			JS.setLength(M.N.pending, 0)
			M.N.prev = nil
			M.N.err.y = 0
			M.N.err.x = 0
			if M.N.ghost and M.N.ghost ~= 0 and M.N.ghost ~= "" then
				M.N.ghost.synced = false
			end
			for _, k in JS.nextItem, JS.concat(JS.arr({[0] = "vx", "vy", "onGround", "onLadder", "crouch", "facing", length = 6}), M.SKILL_KEYS), -1 do
				if M.N.auth[k] ~= nil then
					self_[k] = M.val(nil, M.N.auth[k])
				end
			end
			do
				local _t4
				if JS.truthy(M.val(nil, M.N.auth.roll)) then
					local _t3 = M.N.auth.roll
					local _t2 = self_.roll and self_.roll.trail
					_t4 = JS.assign({}, _t3, {trail = (if _t2 ~= nil then _t2 else JS.arr({length = 0}))})
				else
					_t4 = nil
				end
				self_.roll = _t4
			end
			M.N.authNew = false
		end
		for _, f in JS.of(g.fighters) do
			local mine = (if predicting and predicting ~= 0 and predicting ~= "" and predicting == predicting then f == self_ else predicting)
			f:coast(dt, not mine, not mine)
			if mine then
				continue
			end
			local h = f._h
			if not JS.truthy(h and JS.len(h)) then
				continue
			end
			-- drawn where it was at `then`, eased between the two states either side
			local a = h[0]
			local b = h[(JS.len(h) or 0/0) - 1]
			for i = (JS.len(h) or 0/0) - 1, 0 + 1e-9, -1 do
				if (h[i - 1].t or 0/0) <= then_ then
					a = h[i - 1]
					b = h[i]
					break
				end
			end
			local x = b.x
			local y = b.y
			local aim = b.a
			local fc = b.fc
			if then_ <= (h[0].t or 0/0) then
				x = h[0].x
				y = h[0].y
				aim = h[0].a
				fc = h[0].fc
			elseif then_ > (b.t or 0/0) and (JS.len(h) or 0/0) > 1 then
				-- past the newest (a state late): on the way it was going, a little, rather than stop dead
				local p = h[(JS.len(h) or 0/0) - 2]
				local span = (b.t or 0/0) - (p.t or 0/0)
				local ahead = math.min(then_ - (b.t or 0/0), 0.1)
				if span > 0.005 and JS.hypot((b.x or 0/0) - (p.x or 0/0), (b.y or 0/0) - (p.y or 0/0)) < 60 then
					x = (b.x or 0/0) + ((b.x or 0/0) - (p.x or 0/0)) / span * ahead
					y = (b.y or 0/0) + ((b.y or 0/0) - (p.y or 0/0)) / span * ahead
				end
			elseif then_ < (b.t or 0/0) and (b.t or 0/0) > (a.t or 0/0) and JS.hypot((b.x or 0/0) - (a.x or 0/0), (b.y or 0/0) - (a.y or 0/0)) < 60 then
				local k = (then_ - (a.t or 0/0)) / ((b.t or 0/0) - (a.t or 0/0))
				x = (a.x or 0/0) + ((b.x or 0/0) - (a.x or 0/0)) * k
				y = (a.y or 0/0) + ((b.y or 0/0) - (a.y or 0/0)) * k
				aim = (a.a or 0/0) + math.atan2(math.sin((b.a or 0/0) - (a.a or 0/0)), math.cos((b.a or 0/0) - (a.a or 0/0))) * k
				if a.fc ~= b.fc then
					local cs = math.cos((aim or 0/0))
					fc = (if cs > 0.15 then 1 else (if cs < (-0.15) then -1 else a.fc))
				end
			end
			f.x = x
			f.y = y
			f.aim = aim
			f.facing = fc
			f.aimTarget = nil
		end
		-- Sandevistan: all that's flying, in the world's time (it's drawn by the clock, so its clock's held back)
		local wk = (if JS.truthy(self_ and self_.sande) or JS.truthy(g.fighters:some(function(_, q) return (if q.alive and q.alive ~= 0 and q.alive ~= "" and q.alive == q.alive then q.sande else q.alive) end)) then 0.06 else 1)
		local wdt = (dt or 0/0) * wk
		if wk < 1 then
			for _, b in JS.nextItem, M.N.shots, -1 do
				b.rt0 = (b.rt0 or 0/0) + (dt or 0/0) * (1 - wk)
			end
			for _, name in JS.nextItem, JS.arr({[0] = "grenades", "thrown", "arrows", "voids", "bats", "bloods", "fangs", "missiles", length = 8}), -1 do
				for _, o in JS.of(g[name]) do
					if (o and o._rt) ~= nil then
						o._rt = (o._rt or 0/0) + (dt or 0/0) * (1 - wk)
					end
				end
			end
		end
		M.carryShots(nil, wdt, then_, self_)
		M.carryThings(nil, wdt, then_, hostNow, self_)
		for _, p in JS.of(g.props) do
			if p._tx ~= nil and (p.x ~= p._tx or p.y ~= p._ty) then
				if JS.hypot((p._tx or 0/0) - (p.x or 0/0), (p._ty or 0/0) - (p.y or 0/0)) > 60 or math.abs((p._tx or 0/0) - (p.x or 0/0)) + math.abs((p._ty or 0/0) - (p.y or 0/0)) < 0.05 then
					p.x = p._tx
					p.y = p._ty
				else
					local k = math.min(1, (dt or 0/0) * 22)
					p.x = (p.x or 0/0) + ((p._tx or 0/0) - (p.x or 0/0)) * k
					p.y = (p.y or 0/0) + ((p._ty or 0/0) - (p.y or 0/0)) * k
				end
			end
		end
		for _, p in JS.of(g.props) do
			p.flash = (p.flash or 0/0) - (dt or 0/0)
		end
		for _, p in JS.of(g.pickups) do
			p.life = (p.life or 0/0) - (dt or 0/0)
			p.bob = JS.add(p.bob, dt)
			p.beam = (p.beam or 0/0) - (dt or 0/0)
			p.ready = (p.beam or 0/0) <= 0
		end
		for _, o in JS.of(g.galaxies) do
			if JS.typeof(o and o.t) == "number" then
				o.t = (o.t or 0/0) + wdt
			end
		end
		for _, name in JS.keyList(M.LIFE) do
			for _, o in JS.of(g[name]) do
				o.t = (o.t or 0/0) + wdt
			end
			g[name] = g[name]:filter(function(_, o) return (o.t or 0/0) < ((if o.life ~= nil then o.life else M.LIFE[name]) or 0/0) end)
		end
		g.feed = g.feed:filter(function(_, k) return (k.t or 0/0) > 0 end)
		g.fx:update(wdt)
		g.lights:update(wdt)
		if M.A.banner and M.A.banner ~= 0 and M.A.banner ~= "" then
			M.A.banner.t = (M.A.banner.t or 0/0) - (dt or 0/0)
			if (M.A.banner.t or 0/0) <= 0 then
				M.A.banner = nil
			end
		end
		if M.N.watching then
			local f = M.A.player
			M.N.deadT = (if f and f ~= 0 and f ~= "" and not (f.alive and f.alive ~= 0 and f.alive ~= "") and not ((f.respawnT or 0/0) > 0) then (M.N.deadT or 0/0) + (dt or 0/0) else 0)
			if (M.N.deadT or 0/0) > 1.5 then
				M.N.deadT = 0
				M.watchNext(nil, 1)
			end
			return
		end
		M.sendCommands(nil, dt, then_)
	end

	-- happenings sent the once, added to their lists
	M.playOnce = function(self, ev)
		local g = M.A.game
		for _, _v in JS.nextItem, M.ONCE, -1 do
			local k, name = _v[0], _v[1]
			if ev[k] and ev[k] ~= 0 and ev[k] ~= "" then
				g[name]:push(JS.unpack(M.rev(nil, ev[k]):filter(G.Boolean)))
			end
		end
		if (JS.len(g.feed) or 0/0) > 5 then
			g.feed:splice(0, (JS.len(g.feed) or 0/0) - 5)
		end
	end

	M.carryShots = function(self, dt, then_, self_)
		local g = M.A.game
		local out = JS.arr({length = 0})
		for _, b in JS.nextItem, M.N.shots, -1 do
			local d = (b.tr0 or 0/0) + (b.speed or 0/0) * ((then_ or 0/0) - (b.rt0 or 0/0))
			if (d or 0/0) >= (b["end"] or 0/0) or (d or 0/0) > 3000 then
				b.dead = true
				continue
			end
			if (d or 0/0) < 0 then
				continue
			end
			local go = (d or 0/0) - (b.tr0 or 0/0)
			b.x = (b.x0 or 0/0) + (b.vx or 0/0) / (b.speed or 0/0) * go
			b.y = (b.y0 or 0/0) + (b.vy or 0/0) / (b.speed or 0/0) * go
			b.travelled = d
			if JS.truthy(M.cutAway(nil, b)) then
				b.dead = true
				g.fx:sparks(b.x, b.y, 3, 0, 0, "#9ae8ff")
				continue
			end
			out:push(b)
		end
		M.N.shots = M.N.shots:filter(function(_, b) return not (b.dead and b.dead ~= 0 and b.dead ~= "") end)
		for _, b in JS.nextItem, M.N["local"], -1 do
			M.stepShot(nil, b, dt, self_)
		end
		M.N["local"] = M.N["local"]:filter(function(_, b) return not (b.dead and b.dead ~= 0 and b.dead ~= "") end)
		g.bullets = out:concat(M.N["local"])
	end

	M.stepShot = function(self, b, dt)
		local g = M.A.game
		local L = g.level
		local dist = (b.speed or 0/0) * (dt or 0/0)
		local n = math.ceil(dist / 3)
		local ux = (b.vx or 0/0) / (b.speed or 0/0)
		local uy = (b.vy or 0/0) / (b.speed or 0/0)
		do
			local i = 0
			while i < n and not (b.dead and b.dead ~= 0 and b.dead ~= "") do
				do
					b.x = (b.x or 0/0) + (b.vx or 0/0) * (dt or 0/0) / n
					b.y = (b.y or 0/0) + (b.vy or 0/0) * (dt or 0/0) / n
					b.left = (b.left or 0/0) - dist / n
					b.travelled = (b.travelled or 0/0) + dist / n
					if (b.left or 0/0) <= 0 then
						b.dead = true
						break
					end
					if JS.truthy(M.cutAway(nil, b)) then
						b.dead = true
						g.fx:sparks(b.x, b.y, 3, -ux, -uy, "#9ae8ff")
						break
					end
					if JS.truthy(L:solidAt(b.x, b.y)) then
						b.dead = true
						g.fx:impact((b.x or 0/0) - ux * 2, (b.y or 0/0) - uy * 2, -ux, -uy)
						g.lights:flash(b.x, b.y, 18, "255, 210, 150", 0.05)
						break
					end
					if JS.truthy(g.props:some(function(_, p) return not (p.dead and p.dead ~= 0 and p.dead ~= "") and p:contains(b.x, b.y) end)) then
						b.dead = true
						g.fx:impact((b.x or 0/0) - ux * 2, (b.y or 0/0) - uy * 2, -ux, -uy)
						break
					end
					for _, o in JS.of(g.fighters) do
						if o == b.owner or not (o.alive and o.alive ~= 0 and o.alive ~= "") or JS.truthy(b.done:has(o)) or not JS.truthy(g:foes(b.owner, o)) or not JS.truthy(o:hitPart(b.x, b.y)) then
							continue
						end
						b.done:add(o)
						if (o.shield or 0/0) > 0 then
							g.fx:sparks(b.x, b.y, 4, -ux, -uy, "#8ff0ff")
							b.dead = true
							break
						end
						g.fx:blood(b.x, b.y, 3, ux, uy)
						if (b.pierce or 0/0) > 0 then
							b.pierce = (b.pierce or 0/0) - 1
						else
							b.dead = true
							break
						end
					end
				end
				i = i + 1
			end
		end
	end

	M.carryThings = function(self, dt, then_, hostNow, self_)
		local g = M.A.game
		local k = math.min(1, (dt or 0/0) * 30)
		-- (a flying sword: on the way it was going, between the host's words)
		for _, d in JS.of(g.swordSets) do
			for _, s in JS.of((if d.swords ~= nil then d.swords else JS.arr({length = 0}))) do
				if s.state == "out" then
					s.x = (s.x or 0/0) + (s.vx or 0/0) * (dt or 0/0)
					s.y = (s.y or 0/0) + (s.vy or 0/0) * (dt or 0/0)
				end
			end
		end
		for _, name in JS.nextItem, JS.arr({[0] = "grenades", "thrown", "arrows", "voids", "bats", "bloods", "fangs", "missiles", length = 8}), -1 do
			for _, o in JS.of(g[name]) do
				if not (o and o ~= 0 and o ~= "") or o._hx == nil then
					continue
				end
				local vx = (if o.vx ~= nil then o.vx else (if o.sp ~= nil and (o.done or 0/0) < 0 then math.cos((o.a or 0/0)) * (o.sp or 0/0) else 0))
				local vy = (if o.vy ~= nil then o.vy else (if o.sp ~= nil and (o.done or 0/0) < 0 then math.sin((o.a or 0/0)) * (o.sp or 0/0) else 0))
				if JS.typeof(o.t) == "number" and name == "arrows" then
					o.t = JS.add(o.t, dt)
				end
				local ours = (if self_ and self_ ~= 0 and self_ ~= "" and self_ == self_ then o.owner == self_ or (o.owner and o.owner.owner) == self_ else self_)
				local age = ((if ours then hostNow else then_) or 0/0) - (o._rt or 0/0)
				local tx = (o._hx or 0/0) + (vx or 0/0) * age
				local ty = ((o._hy or 0/0) + (vy or 0/0) * age or 0/0) + 0.5 * ((if M.FALLS[name] ~= nil then M.FALLS[name] else 0) or 0/0) * math.max(0, age) * age
				if o._px == nil or JS.hypot((tx or 0/0) - (o._px or 0/0), (ty or 0/0) - (o._py or 0/0)) > 50 then
					o.x = tx
					o.y = ty
				else
					o.x = (o._px or 0/0) + ((tx or 0/0) - (o._px or 0/0)) * k
					o.y = (o._py or 0/0) + ((ty or 0/0) - (o._py or 0/0)) * k
				end
				o._px = o.x
				o._py = o.y
			end
		end
	end

	M.makeGhost = function(self, f)
		local gh
		local game_ = G.Object:create(M.A.game)
		local quiet = G.Proxy.new({}, {
				get = function(_)
				return function(_)
				end
			end,
			})
		-- the effects it sets off are real, and they're the fighter's (some only show to whoever they belong to)
		local shown = G.Proxy.new({}, {
				get = function(_, t, k)
				return function(_, ...)
					local args = JS.pack(...)
					return M.A.game.fx[k] and M.A.game.fx[k](M.A.game.fx, JS.unpack(args:map(function(_, a) return (if a == gh then f else a) end)))
				end
			end,
			})
		G.Object:defineProperty(game_, "fx", {get = function(_) return (if M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "" then quiet else shown) end})
		G.Object:defineProperty(game_, "lights", {get = function(_) return (if M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "" then quiet else M.A.game.lights) end})
		G.Object:defineProperty(game_, "fighters", {get = function(_) return M.A.game.fighters:filter(function(_, o) return o ~= f and o.owner ~= f end) end})
		G.Object:defineProperty(game_, "viewer", {get = function(_) return gh end})
		game_.kick = function(_, ...)
				local args = JS.pack(...)
				if not (M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "") then
					if M.A.game.kick then
						M.A.game.kick(M.A.game, JS.unpack(args))
					end
				end
			end
		-- what a skill does out in the world is the host's
		for _, k in JS.nextItem, JS.arr({[0] = "dropDecoy", "galaxy", "summonSwords", "barrierBurst", "hackBurst", "pickCard", "shareCard", "summonBats", "deflectCut", "deflectEnd", "chidoriStrike", "chidoriHold", "chidoriRelease", "stealHit", "openRift", "cloakStab", "onShieldHit", "hollowPurple", "loose", "flameFist", "drain", "throwFangs", "recallFangs", "aurumOn", "aurumOff", "reapCut", "fangDash", "lockMissile", "blazeGo", "eaFire", "eaBeam", "xcFire", "xcBeam", "jcOpen", "jcCut", "adaptStart", "adaptDone", "adaptNothing", "onAdapted", "roarBurst", "truckFlare", "truckBurst", "truckCall", "truckBoard", "truckRam", "truckCrash", "iceShatter", "guanCall", "guanRise", "guanSlap", "guanEnd", length = 51}), -1 do
			game_[k] = function(_)
					end
		end
		game_.spawnDecoy = function(_) return {stub = true} end
		gh = M_arena_fighter.Fighter.new(game_, M.A.images, {name = f.name, hue = 0, sat = 1})
		gh.updateCombat = function(_)
			end
		-- (run over again it's only finding where it'll be: what's drawn is the pose it's got to in its own time - the
		-- pose is the very one the fighter's drawn with, and a few steps on it's a flicker whenever a frame comes between steps)
		local pose = gh.animate
		gh.animate = function(self, dt)
				if not (M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "") then
					JS.fcall(pose, self, dt)
				end
			end
		gh.die = function(_)
			end
		do
			local _t1 = function(_)
			end
			gh.grappleCut = _t1
			gh.spinCut = _t1
		end
		gh.blazeLand = function(self)
				local b = self.blaze
				b.phase = "hit"
				b.t = 0
				self.vx = -math.cos((b.a or 0/0)) * 110
				self.vy = math.min(0, -math.sin((b.a or 0/0)) * 80) - 90
			end
		local go = gh.goCloak
		gh.goCloak = function(self)
				JS.fcall(go, self)
				if M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "" then
					self.cloak.saved = M.N.rp.melee
				end
			end
		G.Object:defineProperty(gh, "skill", {get = function(_) return f.skill end})
		G.Object:defineProperty(gh, "team", {get = function(_) return f.team end})
		-- What's in hand slows it as it does ours, and its skill changes that. Run the first time, that's the fighter's own.
		-- Run over again, it's what was in hand when that command first ran - and nothing's done to it.
		local inert = function(_) return false end
		G.Object:defineProperty(gh, "held", {
				get = function(_)
				return (if M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "" then JS.get(M.N.rp, "held", "get_held") else JS.get(f, "held", "get_held"))
			end,
			})
		G.Object:defineProperty(gh, "gun", {
				get = function(_) return (if M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "" then nil else f.gun) end,
				set = function(self)
			end,
			})
		G.Object:defineProperty(gh, "melee", {
				get = function(_)
				return (if M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "" then G.Object:create(M.N.rp.melee, {t = {value = M.N.rp.t}, attack = {value = inert}}) else f.melee)
			end,
				set = function(self, v)
				if not (M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "") then
					f.melee = v
				end
			end,
			})
		G.Object:defineProperty(gh, "slot", {
				get = function(_) return (if M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "" then M.N.rp.slot else f.slot) end,
				set = function(self, v)
				if not (M.N.replaying and M.N.replaying ~= 0 and M.N.replaying ~= "") then
					f.slot = v
				end
			end,
			})
		return gh
	end

	M.makeHandGame = function(self)
		local game_ = G.Object:create(M.A.game)
		-- the effects are real (we want to see them) but a gun flung away empty's the host's to show
		G.Object:defineProperty(game_, "fx", {
				get = function(_)
				return G.Proxy.new(M.A.game.fx, {
					get = function(_, t, k)
					return (if k == "thrownGun" then function(_)
						end else (if JS.typeof(t[k]) == "function" then JS.fbind(t[k], t) else t[k]))
				end,
				})
			end,
			})
		do
			local _t1 = function(_)
			end
			game_.aurumOff = _t1
			local _t2 = _t1
			game_.dropDecoy = _t2
			local _t3 = _t2
			game_.disarm = _t3
			local _t4 = _t3
			game_.throwGrenade = _t4
			local _t5 = _t4
			game_.throwWeapon = _t5
			game_.meleeHit = _t5
		end
		game_.fireBullet = M.localShot
		return game_
	end

	-- A shot of ours, shown at once: where it goes is worked out as the host will, from the same numbers.
	M.localShot = function(self, f, x, y, a, speed, dmg, range, pierce)
		local s = JS.get(f, "shoulder", "get_shoulder")
		if not JS.truthy(M.A.game:los(s.x, s.y, x, y)) then
			M.A.game.fx:sparks(x, y, 3, -math.cos((a or 0/0)), -math.sin((a or 0/0)))
			return
		end
		M.N.predicted:add(f.shotSeed)
		if (M.N.predicted.size or 0/0) > 400 then
			M.N.predicted = G.Set.new(JS.concat(M.N.predicted):slice(-200))
		end
		M.N["local"]:push({
				["local"] = true,
				x = x,
				y = y,
				vx = math.cos((a or 0/0)) * (speed or 0/0),
				vy = math.sin((a or 0/0)) * (speed or 0/0),
				speed = speed,
				owner = f,
				left = range,
				travelled = 0,
				pierce = pierce,
				done = G.Set.new(),
				dead = false,
				violet = not not JS.truthy(f.gun and f.gun.def.violet),
			})
	end

	-- the stand-in put where the host says we were, at the last command it's run - and the same state of feet and skills
	M.loadAuth = function(self, gh, f)
		local a = M.N.auth
		for _, k in JS.nextItem, JS.arr({[0] = "x", "y", "vx", "vy", "onGround", "onLadder", "crouch", "facing", "padT", "coyote", "jumpBuf", "dropT", "airJumps", "wallGrabs", "wall", "airRoll", "ladderCool", "rollCool", "rollCrouch", "stamina", "staminaRest", "winded", "boostT", length = 23}), -1 do
			if a[k] ~= nil then
				gh[k] = M.val(nil, a[k])
			end
		end
		do
			local _t3
			if JS.truthy(M.val(nil, a.roll)) then
				local _t2 = a.roll
				local _t1 = gh.roll and gh.roll.trail
				_t3 = JS.assign({}, _t2, {trail = (if _t1 ~= nil then _t1 else JS.arr({length = 0}))})
			else
				_t3 = nil
			end
			gh.roll = _t3
		end
		local trail = gh.blaze and gh.blaze.trail
		-- (a copy, so the host's word isn't changed by running it on - a list kept a list: what it's adapted to is one, and
		-- made an object it can't be looked through, which stops the whole game on this screen)
		for _, k in JS.nextItem, M.SKILL_KEYS, -1 do
			if a[k] ~= nil then
				gh[k] = (if a[k] == G.hostNull then nil else (if a[k] and a[k] ~= 0 and a[k] ~= "" and JS.typeof(a[k]) == "object" and not JS.instanceof(a[k], M_arena_fighter.Fighter) then (if G.Array:isArray(a[k]) then JS.concat(a[k]) else JS.assign({}, a[k])) else a[k]))
			end
		end
		if gh.blaze and gh.blaze ~= 0 and gh.blaze ~= "" then
			gh.blaze.trail = (if trail ~= nil then trail else JS.arr({length = 0}))
		end
		if gh.bow and gh.bow ~= 0 and gh.bow ~= "" then
			gh.bow.locks = gh.bow.locks:map(function(_, l) return JS.assign({}, l) end)
		end
		gh.alive = true
	end

	-- What's done with what's in hand that touches its skill, on a command: done again as it's run again.
	M.redo = function(self, gh, ops)
		for _, _v in JS.of(ops) do
			local op, v = _v[0], _v[1]
			if op == "uncloak" then
				gh:uncloak()
			elseif op == "drop" then
				gh:dropDecoy()
			elseif gh.cloak and gh.cloak ~= 0 and gh.cloak ~= "" and op == "out" then
				gh.cloak.out = true
			elseif gh.cloak and gh.cloak ~= 0 and gh.cloak ~= "" and op == "stab" then
				gh.cloak.used = true
				gh.cloak.prey = v
				gh.lunge = (if v and v ~= 0 and v ~= "" then {v = v, t = 0.35} else nil)
			end
		end
	end

	M.reconcile = function(self, gh, f)
		if not M.N.authNew then
			return
		end
		M.N.authNew = false
		if M.N.auth.x == nil then
			return
		end
		local ox = gh.x
		local oy = gh.y
		local keep = {}
		local had = gh.cloak
		for _, k in JS.nextItem, M.GHOST_LOOKS, -1 do
			keep[k] = gh[k]
		end
		M.loadAuth(nil, gh, f)
		if had and had ~= 0 and had ~= "" and gh.cloak and gh.cloak ~= 0 and gh.cloak ~= "" then
			gh.cloak.saved = had.saved
		end
		while M.N.pending.length and M.N.pending.length ~= 0 and M.N.pending.length == M.N.pending.length and (M.N.pending[0].seq or 0/0) <= (M.N.ack or 0/0) do
			M.N.rtt = (G.performance:now() or 0/0) - (M.N.pending:shift().at or 0/0)
		end
		M.N.replaying = true
		for _, c in JS.nextItem, M.N.pending, -1 do
			M.N.rp = c.rp
			gh:update(c.dt, c)
			if c.ops and c.ops ~= 0 and c.ops ~= "" then
				M.redo(nil, gh, c.ops)
			end
			if c.kx and c.kx ~= 0 and c.kx ~= "" or c.ky and c.ky ~= 0 and c.ky ~= "" then
				gh.vx = JS.add(gh.vx, c.kx)
				gh.vy = JS.add(gh.vy, c.ky)
			end
		end
		M.N.replaying = false
		for _, k in JS.nextItem, M.GHOST_LOOKS, -1 do
			gh[k] = keep[k]
		end
		-- the cloak's over, and not by our doing (hurt, or the host never had it): what was in hand comes back
		if had and had ~= 0 and had ~= "" and not (gh.cloak and gh.cloak ~= 0 and gh.cloak ~= "") and f.melee.def.cloak and f.melee.def.cloak ~= 0 and f.melee.def.cloak ~= "" then
			f.melee = had.saved
			f.slot = had.slot
		end
		for _, k in JS.nextItem, M.SKILL_SHARE, -1 do
			f[k] = gh[k]
		end
		-- the difference, eased away (a long way off: a respawn, say - there at once). Next to nothing (the host's word
		-- is rounded): stays where it is, or standing right on the edge of a pixel it'd go back and forth over it
		local dx = (ox or 0/0) - (gh.x or 0/0)
		local dy = (oy or 0/0) - (gh.y or 0/0)
		if gh.synced and gh.synced ~= 0 and gh.synced ~= "" and math.abs(dx) < 0.03 and math.abs(dy) < 0.03 then
			gh.x = ox
			gh.y = oy
			return
		end
		if not (gh.synced and gh.synced ~= 0 and gh.synced ~= "") or JS.hypot((dx + (M.N.err.x or 0/0) or 0/0), (dy + (M.N.err.y or 0/0) or 0/0)) > 72 then
			M.N.err.y = 0
			M.N.err.x = 0
			M.N.prev = nil
		else
			M.N.err.x = (M.N.err.x or 0/0) + dx
			M.N.err.y = (M.N.err.y or 0/0) + dy
			if M.N.prev and M.N.prev ~= 0 and M.N.prev ~= "" then
				M.N.prev.x = (M.N.prev.x or 0/0) - dx
				M.N.prev.y = (M.N.prev.y or 0/0) - dy
			end
			M.N.stats.fix = math.max(((if M.N.stats.fix ~= nil then M.N.stats.fix else 0) or 0/0), JS.hypot(dx, dy))
		end
		gh.synced = true
	end

	M.runOwn = function(self, f, dt)
		local gh
		do
			if M.N.ghost == nil then
				M.N.ghost = M.makeGhost(nil, f)
			end
			local _t1 = M.N.ghost
			gh = _t1
		end
		M.reconcile(nil, gh, f)
		if not (gh.synced and gh.synced ~= 0 and gh.synced ~= "") then
			if f._sx == nil then
				return
			end
			gh.x = f._sx
			gh.y = f._sy
			gh.synced = true
		end
		-- the controls this frame: a press is kept till a step's had it
		local c = (if not M.N.menu and not JS.truthy(M.A:handsBusy()) then M.A:playerControl() else M.A.IDLE)
		for _, k in JS.nextItem, M.PRESSES, -1 do
			if c[k] and c[k] ~= 0 and c[k] ~= "" then
				M.N.latch[k] = true
			end
		end
		if c.fire and c.fire ~= 0 and c.fire ~= "" then
			M.N.latch.fire = true
		end
		if c.slot and c.slot ~= 0 and c.slot ~= "" then
			M.N.latch.slot = c.slot
		end
		if c.cycle and c.cycle ~= 0 and c.cycle ~= "" then
			M.N.latch.cycle = c.cycle
		end
		-- (not while its skill has the aim: a stab on its way in, the flame fist's dash)
		local held = ((if M.A.game.timeK ~= nil then M.A.game.timeK else 1) or 0/0) < 1 and not (gh.sande and gh.sande ~= 0 and gh.sande ~= "")
		if c.aim ~= nil and c.aim ~= nil and not (gh.lunge and gh.lunge ~= 0 and gh.lunge ~= "") and not JS.truthy(gh.cloak and gh.cloak.prey) and not (gh.blaze and gh.blaze ~= 0 and gh.blaze ~= "") and (gh.deflect and gh.deflect.phase) ~= "dash" and not held then
			f.aim = c.aim
		end
		f.aimTarget = (if held then nil else (if c.target ~= nil then c.target else nil))
		f:lockAim()
		M.N.acc = math.min(((M.N.acc or 0/0) + (dt or 0/0) or 0/0), 0.2)
		while (M.N.acc or 0/0) >= 0.016666666666666666 do
			M.N.acc = (M.N.acc or 0/0) - 0.016666666666666666
			local cmd
			do
				local _t2 = c
				local _t3 = M.NO_PRESS
				local _t4 = M.N.latch
				M.N.seq = (M.N.seq or 0/0) + 1
				local _t1 = M.N.seq
				cmd = JS.assign({}, _t2, _t3, _t4, {seq = _t1, dt = 0.016666666666666666 * (M.A.slow or 0/0) * ((if JS.truthy(JS.get(gh, "ownTime", "get_ownTime")) then 1 else (if M.A.game.timeK ~= nil then M.A.game.timeK else 1)) or 0/0), kx = 0, ky = 0})
			end
			M.N.latch = {}
			M.stepOwn(nil, gh, f, cmd)
			if M.N.pending.length < 120 then
				M.N.pending:push(cmd)
			end
			M.N.out_:push({seq = cmd.seq, enc = M.encodeCmd(nil, cmd)})
			M.N.lastSeq = cmd.seq
			if M.PRESSES:some(function(_, k) return cmd[k] end) or cmd.slot and cmd.slot ~= 0 and cmd.slot ~= "" or cmd.cycle and cmd.cycle ~= 0 and cmd.cycle ~= "" or cmd.fire and cmd.fire ~= 0 and cmd.fire ~= "" and not (M.N.lastFire and M.N.lastFire ~= 0 and M.N.lastFire ~= "") then
				M.N.urgent = true
			end
			M.N.lastFire = not not (cmd.fire and cmd.fire ~= 0 and cmd.fire ~= "")
		end
		-- drawn at this frame's moment, between the last two steps, with what's left of any difference
		local k = (if M.N.prev and M.N.prev ~= 0 and M.N.prev ~= "" then (M.N.acc or 0/0) / 0.016666666666666666 else 1)
		local damp = math.exp((-14) * (dt or 0/0))
		M.N.err.x = (M.N.err.x or 0/0) * damp
		M.N.err.y = (M.N.err.y or 0/0) * damp
		f.x = ((if M.N.prev and M.N.prev ~= 0 and M.N.prev ~= "" then (M.N.prev.x or 0/0) + ((gh.x or 0/0) - (M.N.prev.x or 0/0)) * k else gh.x) or 0/0) + (M.N.err.x or 0/0)
		f.y = ((if M.N.prev and M.N.prev ~= 0 and M.N.prev ~= "" then (M.N.prev.y or 0/0) + ((gh.y or 0/0) - (M.N.prev.y or 0/0)) * k else gh.y) or 0/0) + (M.N.err.y or 0/0)
		f.vx = gh.vx
		f.vy = gh.vy
	end

	M.stepOwn = function(self, gh, f, cmd)
		M.N.prev = {x = gh.x, y = gh.y}
		local w = f.gun
		local was = {
				slot = f.slot,
				quick = f.quick,
				gun = w,
				ammo = w and w.ammo,
				reload = w and JS.get(w, "reloading", "get_reloading"),
				swing = (f.melee.t or 0/0) >= 0,
				nades = f.grenades,
				melee = f.melee,
			}
		cmd.at = G.performance:now()
		cmd.rp = {slot = f.slot, melee = f.melee, t = f.melee.t, held = (if JS.truthy(JS.get(f, "held", "get_held")) then {def = JS.get(f, "held", "get_held").def} else nil)}
		gh:update(cmd.dt, cmd)
		for _, k in JS.nextItem, M.MOVE_COPY, -1 do
			f[k] = gh[k]
		end
		for _, k in JS.nextItem, M.SKILL_SHARE, -1 do
			f[k] = gh[k]
		end
		-- what's in hand, here and now
		if M.handGame == nil then
			M.handGame = M.makeHandGame(nil)
		end
		local k = f.cloak
		local used = k and k.used
		local out = k and k.out
		local decoy = f.decoy
		local px = f.vx
		local py = f.vy
		local real = f.game
		f.game = M.handGame
		f.shotSeed = cmd.seq
		f.grenadeCD = (f.grenadeCD or 0/0) - (cmd.dt or 0/0)
		do
			local _ok1, _s1, _v1 = JS.pcall(function()
				f:updateCombat(cmd.dt, cmd)
			end)
			do
				f.game = real
			end
			if not _ok1 then error(_s1, 0) end
			if _s1 == 1 then return _v1 end
		end
		cmd.kx = (f.vx or 0/0) - (px or 0/0)
		cmd.ky = (f.vy or 0/0) - (py or 0/0)
		gh.vx = JS.add(gh.vx, cmd.kx)
		gh.vy = JS.add(gh.vy, cmd.ky)
		-- and what that did to its skill: the stand-in told (and noted, for when this is run again), the host too
		local ops = JS.arr({length = 0})
		if k and k ~= 0 and k ~= "" and not (used and used ~= 0 and used ~= "") and k.used and k.used ~= 0 and k.used ~= "" then
			do
				local _t3 = ops
				local _t2 = f.lunge and f.lunge.v
				_t3:push(JS.arr({[0] = "stab", ((if _t2 ~= nil then _t2 else nil)), length = 2}))
			end
			do
				local _t2 = k.prey and k.prey.nid
				cmd.prey = (if _t2 ~= nil then _t2 else 0)
			end
		end
		if k and k ~= 0 and k ~= "" and not (out and out ~= 0 and out ~= "") and k.out and k.out ~= 0 and k.out ~= "" then
			ops:push(JS.arr({[0] = "out", length = 1}))
		end
		if k and k ~= 0 and k ~= "" and not (f.cloak and f.cloak ~= 0 and f.cloak ~= "") then
			ops:push(JS.arr({[0] = "uncloak", length = 1}))
		end
		if decoy and decoy ~= 0 and decoy ~= "" and not (f.decoy and f.decoy ~= 0 and f.decoy ~= "") then
			ops:push(JS.arr({[0] = "drop", length = 1}))
		end
		if ops.length and ops.length ~= 0 and ops.length == ops.length then
			cmd.ops = ops
		end
		for _, n in JS.nextItem, M.SKILL_SHARE, -1 do
			gh[n] = f[n]
		end
		if was.slot ~= f.slot or was.quick ~= f.quick or was.gun ~= f.gun or was.ammo ~= (f.gun and f.gun.ammo) or was.reload ~= (f.gun and JS.get(f.gun, "reloading", "get_reloading")) or was.swing ~= ((f.melee.t or 0/0) >= 0) or was.nades ~= f.grenades or was.melee ~= f.melee then
			M.N.combatSeq = cmd.seq
		end
	end

	-- Our commands to the host: every so often, and at once for a press - it's been down since a step ago, and every
	-- moment it spends waiting here is a moment later it's done there.
	M.sendCommands = function(self, dt, then_)
		M.N.ctlT = (M.N.ctlT or 0/0) - (dt or 0/0)
		M.N.ctlAgo = (M.N.ctlAgo or 0/0) + (dt or 0/0)
		if not (M.N.room and M.N.room ~= 0 and M.N.room ~= "") or not (M.N.out_.length and M.N.out_.length ~= 0 and M.N.out_.length == M.N.out_.length) or not ((M.N.ctlT or 0/0) <= 0 or M.N.urgent and M.N.urgent ~= 0 and M.N.urgent ~= "" and (M.N.ctlAgo or 0/0) >= 0.016666666666666666) then
			return
		end
		M.N.unheard = JS.S.concat((if M.N.unheard ~= nil then M.N.unheard else JS.arr({length = 0})):filter(function(_, x) return (x.seq or 0/0) > (M.N.ack or 0/0) and (x.seq or 0/0) > (M.N.lastSeq or 0/0) - 58 end), M.N.out_)
		M.N.room.ctl:send({c = M.N.unheard:map(function(_, x) return x.enc end), v = math.floor((then_ or 0/0) * 1000 + 0.5)}, {target = M.N.room.hostId})
		M.N.out_ = JS.arr({length = 0})
		M.N.urgent = false
		M.N.ctlT = M.ctlEvery(nil)
		M.N.ctlAgo = 0
	end

	-- A fresh start for our end of a match
	M.resetOwn = function(self)
		M.N.ack = 0
		M.N.pending = JS.arr({length = 0})
		M.N.out_ = JS.arr({length = 0})
		M.N.unheard = JS.arr({length = 0})
		M.N.latch = {}
		M.N.acc = 0
		M.N.ghost = nil
		M.N.auth = {}
		M.N.authNew = false
		M.N.err = {x = 0, y = 0}
		M.N.prev = nil
		M.N.combatSeq = 0
		M.N.deferred = {}
		M.N.shots = JS.arr({length = 0})
		M.N["local"] = JS.arr({length = 0})
		M.N.predicted = G.Set.new()
		M.N.later = JS.arr({length = 0})
		M.N.pickups = G.Map.new()
		M.N.trk = G.Map.new()
		M.N.delay = nil
		M.N.offset = nil
		M.N.lastRt = nil
		M.N.snapRt = nil
		M.N.jit = 0
	end

	-- What a screen that was only drawing the game has in the air: it isn't the real thing, and can't be run as if it was
	M.clearAir = function(self)
		local g = M.A.game
		for _, name in JS.nextItem, JS.arr({[0] = "bullets", "grenades", "thrown", "arrows", "voids", "galaxies", "swordSets", "bats", "bloods", "rifts", "blasts", "punches", "bursts", "fists", "numbers", "fangs", "missiles", "tags", length = 18}), -1 do
			g[name] = JS.arr({length = 0})
		end
		M.N.shots = JS.arr({length = 0})
		M.N["local"] = JS.arr({length = 0})
		M.N.later = JS.arr({length = 0})
	end

	-- (the host) everything goes out whole next time
	M.sendAllAgain = function(self)
		M.N.sent = G.WeakMap.new()
		M.N.listSent = {}
		M.N.hdrSent = {}
		M.N.propLive = G.Set.new()
		M.N.pkSent = nil
		for _, f in JS.of(M.A.game.fighters) do
			f._kSent = nil
			f._ackSent = nil
			f._decoySent = nil
		end
	end

	M.lobbyAd = function(self)
		if M.N.training and M.N.training ~= 0 and M.N.training ~= "" then
			return {
				name = M.N.roomName,
				mode = "training",
				map = "training",
				n = M.N.members.length,
				max = 8,
				w = 0,
				playing = true,
				made = M.N.made,
				lock = false,
				rid = M.N.room and M.N.room.rid,
				code = M.N.code,
				training = true,
			}
		end
		return {
			name = M.N.roomName,
			mode = M.A.settings.mode,
			map = M.A.settings.map,
			n = M.seated(nil).length,
			max = M.roomSize(nil),
			w = M.watchers(nil).length,
			playing = M.N.playing,
			made = M.N.made,
			lock = not not (M.N.pass and M.N.pass ~= ""),
			rid = M.N.room and M.N.room.rid,
		}
	end

	M.roomState = function(self)
		return {
			t = "room",
			name = M.N.roomName,
			members = M.N.members,
			slots = M.N.slots,
			settings = M.packed(nil, M.A.settings),
			playing = M.N.playing,
			lock = not not (M.N.pass and M.N.pass ~= ""),
			host = M_arena_net.myId(nil),
			made = M.N.made,
		}
	end

	-- (the host) a player into slot i (if it's open), out of the one they were in
	M.moveTo = function(self, id, i)
		local to = M.N.slots[i]
		if not (to and to ~= 0 and to ~= "") or to.k ~= "open" then
			return false
		end
		local from = M.N.slots:find(function(_, x) return x.k == "p" and x.id == id end)
		if from and from ~= 0 and from ~= "" then
			from.k = "open"
			from.id = nil
		end
		to.k = "p"
		to.id = id
		return true
	end

	-- (the host) a slot that isn't a player's: open, closed or a bot
	M.setSlot = function(self, i, kind)
		local x = M.N.slots[i]
		if not (x and x ~= 0 and x ~= "") or x.k == "p" or not (JS.arr({[0] = "open", "closed", "bot", length = 3})):includes(kind) then
			return
		end
		x.k = kind
		M.shareRoom(nil)
	end

	M.sure = function(self, id)
		if M.asking(nil, id) then
			M.N.confirm = nil
			return true
		end
		M.N.confirm = {id = id, at = G.performance:now()}
		return false
	end

	-- (the host) a player out of the room, match or no match - and not back in for a minute (ban: for as long as the room lasts)
	M.kick = function(self, id, ban)
		if ban == nil then
			ban = false
		end
		local m = M.N.members:find(function(_, x) return x.id == id end)
		if not (m and m ~= 0 and m ~= "") or id == M_arena_net.myId(nil) then
			return
		end
		M.N.room:send({t = "kicked", ban = ban}, id)
		M.N.banned:set(id, (if ban then math.huge else (G.performance:now() or 0/0) + 60000))
		M.N.members = M.N.members:filter(function(_, x) return x ~= m end)
		for _, x in JS.nextItem, M.N.slots, -1 do
			if x.k == "p" and x.id == id then
				x.k = "open"
				x.id = nil
			end
		end
		M.N.ctl:delete(id)
		M.N.benched:delete(id)
		M.N.joiners:delete(id)
		M.retire(nil, id)
		M.say(nil, JS.str(m.name) .. " WAS " .. JS.str((if ban then "BANNED" else "KICKED")), 2)
		M.shareRoom(nil)
	end

	-- (the host) someone else made host: they take the room over as it stands - its name, password,
	-- slots, settings - and this one becomes a player in it like the rest
	M.handOver = function(self, id)
		local m = M.N.members:find(function(_, x) return x.id == id end)
		if not (m and m ~= 0 and m ~= "") or id == M_arena_net.myId(nil) or M.N.playing then
			return
		end
		for _, x in JS.nextItem, M.N.members, -1 do
			x.ready = x.id == id
		end
		M.N.room:send({t = "pass", pass = M.N.pass}, id)
		M.N.room:send({t = "host", to = id, st = M.roomState(nil)})
		if M.N.lobby then
			M.N.lobby:advertise(nil)
		end
		M.N.room.hostId = id
		M.N.mode = "client"
		M.N.welcomed = true
		M.N.hostSettings = JS.assign({}, M.A.settings)
		M.N.locked = not not (M.N.pass and M.N.pass ~= "")
		M.N.pass = ""
		M.say(nil, JS.str(m.name) .. " IS THE HOST NOW", 2.5)
	end

	-- (a player) made host: the room's ours to run now
	M.takeOver = function(self, st)
		M.N.room.hostId = M_arena_net.myId(nil)
		M.N.mode = "host"
		M.N.roomName = st.name
		M.N.members = st.members
		M.N.slots = st.slots
		M.N.pass = M.N.heirPass or ""
		M.N.made = (if st.made ~= nil then st.made else G.Date:now())
		M.N.playing = false
		M.N.watching = false
		M.N.out = false
		M.N.menu = false
		M.N.match = nil
		M.N.ctl = G.Map.new()
		M.N.heirSent = nil
		M.noted = nil
		M.clearAir(nil)
		M.A.state = "net-room"
		M.A.banner = nil
		if M.N.saved == nil then
			M.N.saved = JS.assign({}, M.A.settings)
		end
		M.takeSettings(nil, st.settings)
		for _, x in JS.nextItem, M.N.members, -1 do
			if x.id == M_arena_net.myId(nil) then
				x.ready = true
			end
		end
		M.say(nil, "YOU ARE THE HOST NOW", 2.5)
		M.shareRoom(nil)
	end

	-- (the host) everyone told how the room stands, the lobby too
	M.shareRoom = function(self)
		if M.N.training and M.N.training ~= 0 and M.N.training ~= "" then
			return M.shareTrain(nil)
		end
		if M.N.mode ~= "host" then
			return
		end
		M.N.room:send(M.roomState(nil))
		if M.N.lobby then
			M.N.lobby:advertise(M.lobbyAd(nil))
		end
		-- whoever'd take over if we went: the room's password goes to them (and no one else)
		local heir = M.N.members:find(function(_, m) return m.id ~= M_arena_net.myId(nil) end)
		local note = (if heir and heir ~= 0 and heir ~= "" then JS.str(heir.id) .. "|" .. JS.str(M.N.pass) else nil)
		if heir and heir ~= 0 and heir ~= "" and note ~= M.N.heirSent then
			M.N.room:send({t = "pass", pass = M.N.pass}, heir.id)
		end
		M.N.heirSent = note
	end

	-- (a player) the host's gone: the room carries on - the first of those left takes it over, as everyone can
	-- work out for themselves. A match going on is over (the game was on the host's machine), but nobody's thrown out.
	M.hostGone = function(self, id)
		if M.N.training and M.N.training ~= 0 and M.N.training ~= "" then
			M.leaveRoom(nil, true)
			M.say(nil, "THE HOST LEFT - TRAINING ON YOUR OWN", 3)
			return
		end
		local r = M.N.room
		local members = M.N.members:filter(function(_, m) return m.id ~= id end)
		local heir = members:find(function(_, m) return m.id == M_arena_net.myId(nil) or r.peers:has(m.id) end)
		if not (heir and heir ~= 0 and heir ~= "") then
			M.leaveRoom(nil, true)
			M.say(nil, "THE HOST LEFT - THE ROOM IS GONE")
			return
		end
		local slots = M.N.slots:map(function(_, x) return (if x.k == "p" and x.id == id then {k = "open", id = nil} else x) end)
		if heir.id == M_arena_net.myId(nil) then
			M.takeOver(nil, {name = M.N.roomName, members = members, slots = slots, settings = (if M.N.hostSettings ~= nil then M.N.hostSettings else JS.assign({}, M.A.settings)), made = M.N.made})
			return
		end
		r.hostId = heir.id
		M.N.members = members
		M.N.slots = slots
		M.N.playing = false
		M.N.watching = false
		M.N.out = false
		M.N.menu = false
		M.N.snaps = JS.arr({length = 0})
		M.N.gotSnap = false
		M.A.state = "net-room"
		M.A.banner = nil
		for _, x in JS.nextItem, members, -1 do
			if x.id == M_arena_net.myId(nil) then
				x.ready = false
			end
		end
		M.say(nil, "THE HOST LEFT - " .. JS.str(heir.name) .. " IS THE HOST NOW", 3)
	end

	-- (the host) someone's really gone: their seat's free, and their fighter drops out of the game
	-- (the host) a player gone from the match, for whatever reason: their fighter dies there and then, and a moment
	-- later it's gone from the game, rounds to come and all - not left standing about. It's kept by, in case they're
	-- back while their seat's held: then it's back in, to sit out what's left of the round.
	M.retire = function(self, id)
		if not M.N.playing or M.A.state == "match" then
			return
		end
		for _, f in JS.of(M.A.game.fighters) do
			if f.peer ~= id or f._goneAt and f._goneAt ~= 0 and f._goneAt ~= "" then
				continue
			end
			f.lives = 0
			f.respawnT = 0
			if f.alive and f.alive ~= 0 and f.alive ~= "" then
				f:die(nil, "LEFT", 0, 0)
			end
			f._goneAt = (G.performance:now() or 0/0) + 1200
		end
	end

	M.dropMember = function(self, m)
		M.N.joiners:delete(m.id)
		M.N.members = M.N.members:filter(function(_, x) return x ~= m end)
		for _, x in JS.nextItem, M.N.slots, -1 do
			if x.k == "p" and x.id == m.id then
				x.k = "open"
				x.id = nil
			end
		end
		M.N.ctl:delete(m.id)
		M.N.benched:delete(m.id)
		M.retire(nil, m.id)
		M.say(nil, JS.str(m.name) .. " LEFT", 2)
		M.shareRoom(nil)
	end

	-- The connection's dropped: try to get back in the room, as the same player, for a while. (The host keeps
	-- a seat for a player a little while; if we were the host, whoever's taken over lets us in as a player.)
	M.losingConnection = function(self)
		local room = M.N.room
		if not (room and room ~= 0 and room ~= "") then
			return
		end
		if M.N.training and M.N.training ~= 0 and M.N.training ~= "" then
			M.leaveRoom(nil, true, true)
			M.say(nil, "LOST THE CONNECTION - TRAINING ON YOUR OWN", 3)
			return
		end
		M.N.back = {rid = room.rid, server = M.N.server, t0 = G.performance:now()}
		room.c.room = nil
		M.N.busy = "LOST THE CONNECTION - GETTING BACK IN..."
		M.N.room = nil
		M.N.mode = (if M.N.mode == "host" then "client" else M.N.mode)
		M.N.match = nil
		M.noted = nil
		M.getBack(nil, M.N.back)
	end

	M.getBack = function(self, b)
		return JS.async(function()
			while M.N.back == b and (G.performance:now() or 0/0) - (b.t0 or 0/0) < 25000 do
				do
					local _ok1, _s1, _v1 = JS.pcall(function()
						local r = JS.await(M_arena_net.GameRoom:open(b.server, nil, b.rid))
						if M.N.back ~= b then
							r:leave()
							return 1
						end
						M.N.back = nil
						M.N.room = r
						M.N.lobby = M_arena_net.Lobby.new(r.c, b.server)
						M.N.mode = "client"
						M.N.welcomed = false
						r.hostId = nil
						M.hookRoom(nil)
						r:send({t = "hello", name = M.N.name, skill = M.N.skill, skin = M.mySkin(nil), pass = M.N.joinPass})
						G.setTimeout(nil, function(_)
								if M.N.room == r and not (M.N.welcomed and M.N.welcomed ~= 0 and M.N.welcomed ~= "") then
									M.leaveRoom(nil, true)
									M.say(nil, "COULD NOT GET BACK IN - THE ROOM IS GONE")
								end
							end, 8000)
						return 1
					end)
					if not _ok1 then
						JS.caught(_s1)
						_ok1, _s1, _v1 = JS.pcall(function()
							local _ = JS.await(G.Promise.new(function(_, done) return G.setTimeout(nil, done, 1500) end))
						end)
					end
					if not _ok1 then error(_s1, 0) end
					if _s1 == 1 then return _v1 end
					if _s1 == 2 then break end
					if _s1 == 3 then
						continue
					end
				end
			end
			if M.N.back == b then
				M.N.back = nil
				M.leaveRoom(nil, true, true)
				M.say(nil, "LOST THE CONNECTION")
			end
		end)
	end

	M.enterServer = function(self, server)
		return JS.async(function()
			M.N.busy = "LOOKING FOR ROOMS..."
			do
				local _ok1, _s1, _v1 = JS.pcall(function()
					if M.N.lobby then
						M.N.lobby:leave()
					end
					M.N.server = server
					M.N.lobby = JS.await(M_arena_net.Lobby:join(server, M.N.name))
					M.A.state = "net-lobby"
					M.N.sel = 0
				end)
				if not _ok1 then
					JS.caught(_s1)
					_ok1, _s1, _v1 = JS.pcall(function()
						local e = JS.errorOf(_s1)
						M.say(nil, "COULD NOT CONNECT - CHECK YOUR INTERNET")
						G.console:error(e)
					end)
				end
				if not _ok1 then error(_s1, 0) end
				if _s1 == 1 then return _v1 end
			end
			M.N.busy = ""
		end)
	end

	M.leaveServer = function(self)
		M.leaveRoom(nil, true)
		if M.N.lobby then
			M.N.lobby:leave()
		end
		M.N.lobby = nil
		M.A.state = "lobby"
	end

	M.createRoom = function(self, name, pass)
		if name == nil then
			name = ""
		end
		if pass == nil then
			pass = ""
		end
		return JS.async(function()
			M.N.busy = "MAKING THE ROOM..."
			M.N.creating = nil
			do
				local _ok1, _s1, _v1 = JS.pcall(function()
					M.N.room = JS.await(M_arena_net.GameRoom:open(M.N.server, M_arena_net.myId(nil), "game-" .. JS.str(M_arena_net.myId(nil)) .. "-" .. JS.str(JS.S.toString(G.Date:now(), 36))))
					M.N.mode = "host"
					do
						local _t2 = JS.S.trim(name)
						M.N.roomName = (if _t2 and _t2 ~= 0 and _t2 ~= "" and _t2 == _t2 then _t2 else JS.str(M.N.name) .. "'S ROOM")
					end
					M.N.pass = pass
					M.N.made = G.Date:now()
					M.N.playing = false
					M.N.members = JS.arr({[0] = {id = M_arena_net.myId(nil), name = M.N.name, skill = M.N.skill, skin = M.mySkin(nil), ready = true}, length = 1})
					-- four open to start with (you in the first), four closed
					M.N.slots = G.Array:from({length = 8}, function(_, __, i) return (if i == 0 then {k = "p", id = M_arena_net.myId(nil)} else {k = (if (i or 0/0) < 4 then "open" else "closed"), id = nil}) end)
					M.hookRoom(nil)
					M.A.state = "net-room"
					M.shareRoom(nil)
				end)
				if not _ok1 then
					JS.caught(_s1)
					_ok1, _s1, _v1 = JS.pcall(function()
						local e = JS.errorOf(_s1)
						M.say(nil, "COULD NOT MAKE A ROOM")
						G.console:error(e)
					end)
				end
				if not _ok1 then error(_s1, 0) end
				if _s1 == 1 then return _v1 end
			end
			M.N.busy = ""
		end)
	end

	-- (a room that's full: in to watch - a slot comes with the next game, if one's open. One that's started: into the room, to JOIN)
	M.joinRoom = function(self, ad, pass)
		if pass == nil then
			pass = ""
		end
		return JS.async(function()
			M.N.joinAsk = nil
			M.N.joinPass = pass
			M.N.busy = JS.str((if (ad.n or 0/0) >= (ad.max or 0/0) then "GOING IN TO WATCH" else "JOINING")) .. " " .. JS.str(ad.name) .. "..."
			do
				local _ok1, _s1, _v1 = JS.pcall(function()
					M.N.room = JS.await(M_arena_net.GameRoom:open(M.N.server, ad.host, ad.rid))
					M.N.mode = "client"
					M.N.welcomed = false
					M.N.members = JS.arr({length = 0})
					M.N.roomName = ad.name
					M.hookRoom(nil)
					-- no answer from the host for a while: give up
					local r = M.N.room
					G.setTimeout(nil, function(_)
							if M.N.room == r and not (M.N.welcomed and M.N.welcomed ~= 0 and M.N.welcomed ~= "") then
								M.leaveRoom(nil, true)
								M.say(nil, "COULD NOT REACH THAT ROOM")
							end
						end, 15000)
				end)
				if not _ok1 then
					JS.caught(_s1)
					_ok1, _s1, _v1 = JS.pcall(function()
						local e = JS.errorOf(_s1)
						M.say(nil, "COULD NOT JOIN")
						G.console:error(e)
						M.N.busy = ""
					end)
				end
				if not _ok1 then error(_s1, 0) end
				if _s1 == 1 then return _v1 end
			end
		end)
	end

	M.leaveRoom = function(self, quiet, force)
		if quiet == nil then
			quiet = false
		end
		if force == nil then
			force = false
		end
		if not (M.N.room and M.N.room ~= 0 and M.N.room ~= "") and not (M.N.back and M.N.back ~= 0 and M.N.back ~= "") and not force then
			return
		end
		local wasHost = M.N.mode == "host"
		M.N.back = nil
		if M.N.room and M.N.room ~= 0 and M.N.room ~= "" then
			if M.N.mode == "host" then
				M.N.room:send({t = "close"})
				if M.N.lobby then
					M.N.lobby:advertise(nil)
				end
			elseif M.N.room.hostId and M.N.room.hostId ~= 0 and M.N.room.hostId ~= "" then
				M.N.room:send({t = "bye"}, M.N.room.hostId)
			end
			if M.N.room.c.pump then
				M.N.room.c.pump(M.N.room.c)
			end
			M.N.room:leave()
		end
		M.N.room = nil
		M.N.mode = nil
		M.N.members = JS.arr({length = 0})
		M.N.playing = false
		M.N.watching = false
		M.N.match = nil
		M.N.pass = ""
		M.N.out = false
		M.N.confirm = nil
		M.N.menu = false
		M.N.busy = ""
		M.N.snaps = JS.arr({length = 0})
		M.N.gotSnap = false
		M.noted = nil
		M.clearAir(nil)
		if M.N.saved and M.N.saved ~= 0 and M.N.saved ~= "" then
			M.takeSettings(nil, M.N.saved)
			M.N.saved = nil
		end
		if M.N.training and M.N.training ~= 0 and M.N.training ~= "" then
			-- out of a training room: training on our own again (the host's own goes on, without the others)
			local host = wasHost
			M.N.training = false
			M.N.code = ""
			if M.N.lobby then
				M.N.lobby:leave()
			end
			M.N.lobby = nil
			M.A:trainAlone(host)
			if not quiet then
				M.say(nil, "YOU LEFT THE ROOM", 2)
			end
			return
		end
		M.A.state = (if M.N.lobby and M.N.lobby ~= 0 and M.N.lobby ~= "" then "net-lobby" else "lobby")
		M.A.banner = nil
		if not quiet then
			M.say(nil, "YOU LEFT THE ROOM", 2)
		end
	end

	M.hookRoom = function(self)
		local r = M.N.room
		r.onLost = function(_)
				if M.N.room == r then
					M.losingConnection(nil)
				end
			end
		r.onJoin = function(_, id)
				if M.N.mode == "client" and id == r.hostId then
					r:send({t = "hello", name = M.N.name, skill = M.N.skill, skin = M.mySkin(nil), pass = M.N.joinPass}, id)
				end
			end
		r.onLeave = function(_, id)
				if M.N.mode == "client" and id == r.hostId then
					return M.hostGone(nil, id)
				end
				if M.N.mode ~= "host" then
					return
				end
				local m = M.N.members:find(function(_, x) return x.id == id end)
				if not (m and m ~= 0 and m ~= "") then
					return
				end
				-- gone in the middle of a match, without saying so: their seat's kept for a little, in case they're back
				if M.N.playing and (M.N.benched:has(id) or JS.truthy(M.A.game.fighters:some(function(_, f) return f.peer == id end))) then
					m.away = G.performance:now()
					M.retire(nil, id)
					M.say(nil, JS.str(m.name) .. " LOST THE CONNECTION", 2)
					return
				end
				M.dropMember(nil, m)
			end
		-- (a state on its way the old way could get there after the next one: the next goes out whole, and the late one's dropped)
		r.onLink = function(_)
				if M.N.mode == "host" and M.N.playing then
					M.sendAllAgain(nil)
				end
			end
		r.onMsg = function(_, m, from) return (if M.N.mode == "host" then M.hostMsg(nil, m, from) else M.clientMsg(nil, m, from)) end
		r.onCtl = function(_, p, from)
				if M.N.mode ~= "host" or not M.N.members:some(function(_, m) return m.id == from end) or not G.Array:isArray(p and p.c) then
					return
				end
				local e = M.ctlOf(nil, from)
				local now = G.performance:now()
				e.at = now
				-- what they were looking at when they sent this: how long ago that was, here
				if G.Number:isFinite(p.v) then
					e.rewind = math.max(0, math.min(0.25, (now or 0/0) / 1000 - (p.v or 0/0) / 1000))
				end
				for _, raw in JS.of(JS.S.slice(p.c, 0, 60)) do
					local c = M.decodeCmd(nil, raw)
					if c and (c.seq or 0/0) > (e.last or 0/0) then
						e.last = c.seq
						e.q:push(c)
					end
				end
				if (JS.len(e.q) or 0/0) > 90 then
					e.q:splice(0, (JS.len(e.q) or 0/0) - 90)
				end
			end
		r.onSnap = function(_, s, from)
				if M.N.mode ~= "client" or from ~= r.hostId or M.N.out or (s.rt or 0/0) < (M.N.snapRt or 0/0) then
					return
				end
				M.N.snapRt = s.rt
				s._at = (G.performance:now() or 0/0) / 1000
				M.N.snaps:push(s)
				if M.N.snaps.length > 120 then
					M.N.snaps:shift()
				end
			end
	end

	M.hostMsg = function(self, m, from)
		if m.t == "hello" and M.N.training and M.N.training ~= 0 and M.N.training ~= "" then
			return M.trainHello(nil, m, from)
		end
		if m.t == "hello" then
			-- into an open slot - or, with the game going or no slot open, in to watch (their own seat, if they're coming back to it)
			local name
			do
				local _t1 = JS.S.slice(G.String(nil, (if m.name ~= nil then m.name else "")), 0, 12)
				name = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else "PLAYER")
			end
			local had = M.N.members:find(function(_, x) return x.id == from end)
			if (M.N.banned:get(from) or 0/0) > (G.performance:now() or 0/0) then
				return M.N.room:send({t = "no", why = (if M.N.banned:get(from) == math.huge then "YOU ARE BANNED FROM THAT ROOM" else "YOU WERE KICKED - TRY AGAIN LATER")}, from)
			end
			if not (had and had ~= 0 and had ~= "") and M.N.pass and M.N.pass ~= "" and m.pass ~= M.N.pass then
				return M.N.room:send({t = "no", why = (if m.pass and m.pass ~= 0 and m.pass ~= "" then "WRONG PASSWORD" else "THAT ROOM HAS A PASSWORD")}, from)
			end
			if not (had and had ~= 0 and had ~= "") then
				local free = (if M.N.playing then -1 else M.N.slots:findIndex(function(_, x) return x.k == "open" end))
				if (free or 0/0) < 0 and M.watchers(nil).length >= 8 then
					return M.N.room:send({t = "no", why = "THAT ROOM IS FULL"}, from)
				end
				if (free or 0/0) >= 0 then
					M.moveTo(nil, from, free)
				end
				M.N.members:push({id = from, name = name, skill = (if JS.truthy(G.hostHere:has(from, m.skill)) then (if m.skill ~= nil then m.skill else nil) else "grapple"), skin = (if JS.typeof(m.skin) == "string" then m.skin else nil), ready = false, out = M.N.playing})
			else
				had.away = 0
				had.out = false
				local f = M.N.benched:get(from)
				if M.N.playing and f and f ~= 0 and f ~= "" then
					M.N.benched:delete(from)
					M.A.game.fighters:push(f)
				elseif M.N.playing then
					for _, o in JS.of(M.A.game.fighters) do
						if o.peer == from then
							o._goneAt = 0
						end
					end
				end
			end
			M.N.ctl:delete(from)
			M.N.room:send({t = "welcome", out = not (had and had ~= 0 and had ~= "") and M.N.playing}, from)
			if had and had ~= 0 and had ~= "" and M.N.playing and M.N.match and M.N.match ~= 0 and M.N.match ~= "" then
				-- the game as it is: the next state goes out whole (to everyone - it's the same for all)
				M.N.room:send(JS.assign({}, {t = "start"}, M.N.match), from)
				M.sendAllAgain(nil)
			end
			M.say(nil, JS.str(name) .. " " .. JS.str((if had and had ~= 0 and had ~= "" then "IS BACK" else (if M.N.playing then "IS IN THE ROOM" else (if (M.seatOf(nil, from) or 0/0) >= 0 then "JOINED" else "IS WATCHING (ROOM FULL)")))), 2)
			return M.shareRoom(nil)
		end
		local x = M.N.members:find(function(_, y) return y.id == from end)
		if not (x and x ~= 0 and x ~= "") then
			return
		end
		if m.t == "me" then
			x.skill = (if JS.typeof(m.skill) == "string" then (if JS.truthy(G.hostHere:has(from, m.skill)) then m.skill else "grapple") else nil)
			x.ready = not not (m.ready and m.ready ~= 0 and m.ready ~= "")
			M.shareRoom(nil)
		elseif m.t == "slot" then
			if not M.N.playing and M.moveTo(nil, from, m.i) then
				M.shareRoom(nil)
			end
		elseif m.t == "out" then
			-- back to the room in the middle of the match: their fighter drops out of it
			x.out = true
			M.retire(nil, from)
		elseif m.t == "take" or m.t == "tact" then
			local f = M.A.game.fighters:find(function(_, o) return o.peer == from and not (o._goneAt and o._goneAt ~= 0 and o._goneAt ~= "") end)
			if M.N.training and M.N.training ~= 0 and M.N.training ~= "" then
				if m.t == "take" then
					if f and f ~= 0 and f ~= "" and JS.typeof(m.kind) == "string" then
						M.A:trainTake(f, m.kind, (if JS.typeof(m.key) == "string" then m.key else nil))
					end
				else
					M.A:trainAct(f, x, m)
				end
			end
		elseif m.t == "buy" then
			local f = M.A.game.fighters:find(function(_, o) return o.peer == from end)
			if f and f ~= 0 and f ~= "" and JS.typeof(m.kind) == "string" then
				M.A:applyBuy(f, m.kind, (if JS.typeof(m.key) == "string" then m.key else nil))
			end
		elseif m.t == "pick" then
			local f = M.A.game.fighters:find(function(_, o) return o.peer == from end)
			if f and f ~= 0 and f ~= "" then
				M.A.game:pickNext(f, (if JS.typeof(m.skill) == "string" and JS.truthy(G.hostHere:has(from, m.skill)) then m.skill else nil))
			end
		elseif m.t == "die" then
			if M.A.state == "fight" then
				do
					local _t1 = M.A.game.fighters:find(function(_, f) return f.peer == from and f.alive end)
					if _t1 then
						_t1:die(nil, "RESET", 0, 0)
					end
				end
			end
		elseif m.t == "watch" or m.t == "join" then
			-- in a match going on: to watch it - and, if they're joining and there's a slot, to play from the next round
			if not M.N.playing or not (M.N.match and M.N.match ~= 0 and M.N.match ~= "") then
				return
			end
			if m.t == "join" or m.join and m.join ~= 0 and m.join ~= "" then
				M.joinNextRound(nil, from)
			end
			if m.t == "watch" then
				x.out = false
				M.N.room:send(JS.assign({}, {t = "start"}, M.N.match, {watch = true}), from)
				M.sendAllAgain(nil)
			end
			M.shareRoom(nil)
		elseif m.t == "resync" then
			x.out = false
			M.sendAllAgain(nil)
		elseif m.t == "bye" then
			M.dropMember(nil, x)
		end
	end

	-- (watching) on to the next one still in it (dir -1: the one before)
	M.watchNext = function(self, dir)
		local all = M.A.game.fighters:filter(function(_, f) return not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") end)
		local live = all:filter(function(_, f) return (if f.alive and f.alive ~= 0 and f.alive ~= "" and f.alive == f.alive then f.alive else (f.respawnT or 0/0) > 0) end)
		local pool = (if JS.len(live) and JS.len(live) ~= 0 and JS.len(live) ~= "" then live else all)
		if not (JS.len(pool) and JS.len(pool) ~= 0 and JS.len(pool) ~= "") then
			return
		end
		local at = JS.S.indexOf(pool, M.A.player)
		M.A.player = pool[math.fmod((JS.add(JS.add(at, dir), JS.len(pool)) or 0/0), (JS.len(pool) or 0/0))]
	end

	M.clientMsg = function(self, m, from)
		-- (only the host says what goes - coming back, we don't know who that is till they answer)
		if M.N.room.hostId == nil and (m.t == "welcome" or m.t == "no") then
			M.N.room.hostId = from
		end
		if from ~= M.N.room.hostId then
			return
		end
		if m.t == "welcome" then
			M.N.welcomed = true
			M.N.out = not not (m.out and m.out ~= 0 and m.out ~= "")
			if not (M.N.training and M.N.training ~= 0 and M.N.training ~= "") then
				M.A.state = "net-room"
			end
			M.N.busy = ""
			M.N.room:direct(from)
		elseif m.t == "tstart" then
			-- into the host's training: theirs from now on, as it comes (see applySnapshot)
			M.N.fighters:clear()
			M.N.props:clear()
			M.N.snaps = JS.arr({length = 0})
			M.N.gotSnap = false
			M.N.playing = true
			M.N.out = false
			M.N.watching = false
			M.resetOwn(nil)
			M.A:trainGuest()
			M.N.room:direct(M.N.room.hostId)
			M.N.room:send({t = "resync"}, M.N.room.hostId)
			M.say(nil, "IN " .. JS.str(M.N.roomName), 2)
		elseif m.t == "troom" then
			M.N.roomName = m.name
			M.N.code = m.code
			M.N.members = (if G.Array:isArray(m.members) then m.members else JS.arr({length = 0}))
		elseif m.t == "playing" then
			-- watching till now: a fighter of our own, from this round. (All of it again: states on a direct line can overtake this)
			M.N.watching = false
			M.resetOwn(nil)
			M.N.room:send({t = "resync"}, M.N.room.hostId)
		elseif m.t == "no" then
			M.leaveRoom(nil, true)
			M.say(nil, m.why, 3)
		elseif m.t == "pass" then
			M.N.heirPass = (if m.pass ~= nil then m.pass else "")
		elseif m.t == "room" then
			M.N.roomName = m.name
			if m.made and m.made ~= 0 and m.made ~= "" then
				M.N.made = m.made
			end
			M.N.members = m.members
			M.N.slots = (if m.slots ~= nil then m.slots else JS.arr({length = 0}))
			M.N.playing = m.playing
			M.N.hostSettings = M.unpacked(nil, m.settings)
			M.N.locked = not not (m.lock and m.lock ~= 0 and m.lock ~= "")
			if m.host and m.host ~= 0 and m.host ~= "" then
				M.N.room.hostId = m.host
			end
		elseif m.t == "start" then
			if M.N.saved == nil then
				M.N.saved = JS.assign({}, M.A.settings)
			end
			M.takeSettings(nil, m.settings)
			M.N.fighters:clear()
			M.N.props:clear()
			M.N.snaps = JS.arr({length = 0})
			M.N.gotSnap = false
			M.N.playing = true
			M.N.out = false
			M.N.watching = not not (m.watch and m.watch ~= 0 and m.watch ~= "") or not JS.truthy(m.roster:some(function(_, r) return r.peer == M_arena_net.myId(nil) end))
			M.N.deadT = 0
			M.resetOwn(nil)
			M.A:startNetMatch(m.roster, m.map, M_arena_net.myId(nil), false)
			for _, f in JS.of(M.A.game.fighters) do
				M.N.fighters:set(f.nid, f)
			end
			M.N.room:direct(M.N.room.hostId)
			-- (states on a direct line can get here before this, and have just been dropped: all of it again)
			M.N.room:send({t = "resync"}, M.N.room.hostId)
		elseif m.t == "back" then
			M.N.playing = false
			M.N.watching = false
			M.N.out = false
			M.N.menu = false
			M.A.state = "net-room"
			M.A.banner = nil
			for _, x in JS.nextItem, M.N.members, -1 do
				if x.id == M_arena_net.myId(nil) then
					x.ready = false
				end
			end
		elseif m.t == "close" then
			M.leaveRoom(nil, true)
			M.say(nil, "THE HOST CLOSED THE ROOM")
		elseif m.t == "kicked" then
			M.leaveRoom(nil, true)
			M.say(nil, (if m.ban and m.ban ~= 0 and m.ban ~= "" then "THE HOST BANNED YOU FROM THE ROOM" else "THE HOST KICKED YOU OUT"))
		elseif m.t == "host" then
			if m.to == M_arena_net.myId(nil) then
				M.takeOver(nil, m.st)
			else
				M.N.room.hostId = m.to
				local h = m.st.members:find(function(_, x) return x.id == m.to end)
				do
					local _t1 = h and h.name
					M.say(nil, JS.str((if _t1 ~= nil then _t1 else "SOMEONE")) .. " IS THE HOST NOW", 2.5)
				end
			end
		end
	end

	-- (the host) a slot for someone joining a match going on, if they haven't one (in TEAMS, on the side that's shorter):
	-- the round after this one, they're in
	M.joinNextRound = function(self, id)
		if (M.seatOf(nil, id) or 0/0) < 0 then
			local open = M.N.slots:map(function(_, x, i) return (if x.k == "open" then i else -1) end):filter(function(_, i) return (i or 0/0) >= 0 end)
			local count = function(_, t) return M.N.slots:filter(function(_, x, i) return M.teamOf(nil, i) == t and (x.k == "p" or x.k == "bot") end).length end
			local best = (if JS.truthy(M.A:isTeams(M.A.settings.mode)) then JS.concat(open):sort(function(_, a, b) return (count(nil, M.teamOf(nil, a)) or 0/0) - (count(nil, M.teamOf(nil, b)) or 0/0) end)[0] else open[0])
			if best == nil or not M.moveTo(nil, id, best) then
				return
			end
		end
		M.N.joiners:add(id)
	end

	-- (the host) a new round's starting: those waiting to play get a fighter (or their old one back), to go in with everyone else
	M.letJoinersIn = function(self)
		if M.N.mode ~= "host" or not M.N.playing or not (M.N.match and M.N.match ~= 0 and M.N.match ~= "") or not (M.N.joiners.size and M.N.joiners.size ~= 0 and M.N.joiners.size == M.N.joiners.size) then
			return
		end
		for _, id in JS.of(M.N.joiners) do
			local m = M.N.members:find(function(_, x) return x.id == id end)
			local i = M.seatOf(nil, id)
			if not (m and m ~= 0 and m ~= "") or (i or 0/0) < 0 then
				continue
			end
			local had = M.A.game.fighters:find(function(_, f) return f.peer == id end)
			local old = M.N.benched:get(id)
			if had and had ~= 0 and had ~= "" then
				had._goneAt = 0
			elseif old and old ~= 0 and old ~= "" then
				M.N.benched:delete(id)
				M.A.game.fighters:push(old)
			else
				local teams = M.A:isTeams(M.A.settings.mode)
				local r = JS.assign({}, {name = m.name}, (if teams and teams ~= 0 and teams ~= "" then M.TEAM_LOOKS[M.teamOf(nil, i)] else M.LOOKS[i]), {skill = m.skill, skin = m.skin, peer = id, team = (if teams and teams ~= 0 and teams ~= "" then M.teamOf(nil, i) else i)})
				M.N.match.roster:push(r)
				M.A:addNetFighter(r, JS.len(M.N.match.roster))
			end
			M.N.room:send({t = "playing"}, id)
		end
		M.N.joiners:clear()
		M.sendAllAgain(nil)
		M.shareRoom(nil)
	end

	-- (the host) everyone in: a fighter for each player and each bot in the slots (no bots
	-- but those put in a slot) - in TEAMS, the left column BLUE and the right RED - the map, go
	M.startGame = function(self)
		local s = M.A.settings
		local roster = JS.arr({length = 0})
		local bots = 0
		M.N.slots:forEach(function(_, x, i)
				local team = (if JS.truthy(M.A:isTeams(s.mode)) then M.teamOf(nil, i) else i)
				local look = (if JS.truthy(M.A:isTeams(s.mode)) then M.TEAM_LOOKS[team] else M.LOOKS[i])
				if x.k == "p" then
					local m = M.N.members:find(function(_, y) return y.id == x.id end)
					if m and m ~= 0 and m ~= "" then
						roster:push(JS.assign({}, {name = m.name}, look, {skill = m.skill, skin = m.skin, peer = m.id, team = team}))
					end
				elseif x.k == "bot" then
					do
						local _t7 = roster
						local _t3 = M.BOT_NAMES[bots]
						local _t4 = look
						local _t5 = team
						local _t6 = M.A:botSkill()
						local _t2 = M.BOT_SKINS
						local _t1 = bots
						bots = _t1 + 1
						_t7:push(JS.assign({}, {name = _t3}, _t4, {bot = true, team = _t5, skill = _t6, skin = _t2[_t1]}))
					end
				end
			end)
		if roster.length < 2 then
			return M.say(nil, "NEED SOMEONE TO FIGHT - A PLAYER OR A BOT", 2.5)
		end
		if JS.truthy(M.A:isTeams(s.mode)) and (G.Set.new(roster:map(function(_, r) return r.team end)).size or 0/0) < 2 then
			return M.say(nil, "TEAMS NEEDS SOMEONE ON EACH SIDE", 2.5)
		end
		local map = (if s.map == "random" then M.A:pick(M.A.MAP_KEYS) else s.map)
		M.N.playing = true
		M.N.sendT = 0
		M.sendAllAgain(nil)
		M.N.ctl = G.Map.new()
		M.N.newShots = JS.arr({length = 0})
		M.N.liveShots:clear()
		M.N.sentRound = -1
		M.N.snapN = 0
		for _, m in JS.nextItem, M.N.members, -1 do
			m.out = false
		end
		M.noted = JS.arr({length = 0})
		M.N.benched:clear()
		M.N.joiners:clear()
		M.A:startNetMatch(roster, map, M_arena_net.myId(nil), true)
		M.N.match = {roster = roster, map = map, settings = M.packed(nil, s)}
		M.N.room:send(JS.assign({}, {t = "start"}, M.N.match))
		M.shareRoom(nil)
	end

	-- (the host) the match over: everyone back to the room
	M.backToRoom = function(self)
		M.N.benched:clear()
		M.N.joiners:clear()
		M.N.playing = false
		M.N.match = nil
		M.N.menu = false
		M.noted = nil
		for _, m in JS.nextItem, JS.concat(M.N.members), -1 do
			if m.away and m.away ~= 0 and m.away ~= "" then
				M.dropMember(nil, m)
			end
		end
		for _, m in JS.nextItem, M.N.members, -1 do
			m.out = false
			if m.id ~= M_arena_net.myId(nil) then
				m.ready = false
			end
		end
		-- those who came in to watch: into the open slots, first come first in
		for _, m in JS.nextItem, M.watchers(nil), -1 do
			local free = M.N.slots:findIndex(function(_, x) return x.k == "open" end)
			if (free or 0/0) >= 0 then
				M.moveTo(nil, m.id, free)
			end
		end
		M.A.state = "net-room"
		M.A.banner = nil
		M.N.room:send({t = "back"})
		M.shareRoom(nil)
	end

	M.openTrainRoom = function(self, serverKey)
		return JS.async(function()
			if M.N.room and M.N.room ~= 0 and M.N.room ~= "" or M.N.busy and M.N.busy ~= "" then
				return
			end
			local server = M_arena_net.SERVERS:find(function(_, s) return s.key == serverKey end) or M_arena_net.SERVERS[0]
			M.N.busy = "OPENING THE ROOM..."
			do
				local _ok1, _s1, _v1 = JS.pcall(function()
					if M.N.lobby then
						M.N.lobby:leave()
					end
					M.N.server = server
					M.N.lobby = JS.await(M_arena_net.Lobby:join(server))
					M.N.room = JS.await(M_arena_net.GameRoom:open(server, M_arena_net.myId(nil), "train-" .. JS.str(M_arena_net.myId(nil)) .. "-" .. JS.str(JS.S.toString(G.Date:now(), 36))))
					M.N.mode = "host"
					M.N.training = true
					M.N.code = M.newCode(nil, server)
					M.N.roomName = JS.str(M.N.name) .. "'S TRAINING"
					M.N.made = G.Date:now()
					M.N.members = JS.arr({[0] = {id = M_arena_net.myId(nil), name = M.N.name, role = "root"}, length = 1})
					M.N.pass = ""
					M.A:trainHost(M.N.name)
					M.hookRoom(nil)
					M.N.playing = true
					M.N.match = {training = true}
					M.N.ctl = G.Map.new()
					M.N.newShots = JS.arr({length = 0})
					M.N.liveShots:clear()
					M.N.sentRound = -1
					M.N.snapN = 0
					M.N.benched:clear()
					M.N.joiners:clear()
					M.noted = JS.arr({length = 0})
					M.sendAllAgain(nil)
					M.shareTrain(nil)
					M.say(nil, "THE ROOM IS OPEN - CODE " .. JS.str(M.N.code), 4)
				end)
				if not _ok1 then
					JS.caught(_s1)
					_ok1, _s1, _v1 = JS.pcall(function()
						local e = JS.errorOf(_s1)
						G.console:error(e)
						M.leaveRoom(nil, true, true)
						M.say(nil, "COULD NOT OPEN A ROOM - CHECK YOUR INTERNET", 3)
					end)
				end
				if not _ok1 then error(_s1, 0) end
				if _s1 == 1 then return _v1 end
			end
			M.N.busy = ""
		end)
	end

	M.joinTrainRoom = function(self, raw)
		return JS.async(function()
			local code = JS.S.replace(JS.S.toUpperCase(G.String(nil, (if raw ~= nil then raw else ""))), JS.regex("/[^A-Z0-9]/g"), "")
			local server = M_arena_net.SERVERS:find(function(_, s) return M.REGION_LETTER[s.key] == JS.charAt(code, 0) end)
			if #code ~= 5 or not server then
				return M.say(nil, "THAT CODE ISN'T RIGHT - IT'S 5 LETTERS AND NUMBERS", 3)
			end
			if M.N.room and M.N.room ~= 0 and M.N.room ~= "" or M.N.busy and M.N.busy ~= "" then
				return
			end
			M.N.busy = "LOOKING FOR " .. JS.str(code) .. "..."
			do
				local _ok1, _s1, _v1 = JS.pcall(function()
					if M.N.lobby then
						M.N.lobby:leave()
					end
					M.N.server = server
					M.N.lobby = JS.await(M_arena_net.Lobby:join(server))
					-- (the list comes in a moment after getting there: looked through a few times)
					local ad = nil
					do
						local i = 0
						while i < 24 and not (ad and ad ~= 0 and ad ~= "") do
							do
								ad = M.N.lobby:byCode(code)
								if not (ad and ad ~= 0 and ad ~= "") then
									if math.fmod(i, 4) == 3 then
										M.N.lobby:refresh()
									end
									local _ = JS.await(M.sleep(nil, 250))
								end
							end
							i = i + 1
						end
					end
					if not (ad and ad ~= 0 and ad ~= "") then
						M.N.lobby:leave()
						M.N.lobby = nil
						M.N.busy = ""
						return 1, M.say(nil, "NO ROOM WITH THE CODE " .. JS.str(code), 3)
					end
					M.N.room = JS.await(M_arena_net.GameRoom:open(server, ad.host, ad.rid))
					M.N.mode = "client"
					M.N.training = true
					M.N.welcomed = false
					M.N.members = JS.arr({length = 0})
					M.N.roomName = ad.name
					M.N.joinPass = code
					M.N.code = code
					M.hookRoom(nil)
					local r = M.N.room
					G.setTimeout(nil, function(_)
							if M.N.room == r and not (M.N.welcomed and M.N.welcomed ~= 0 and M.N.welcomed ~= "") then
								M.leaveRoom(nil, true)
								M.say(nil, "COULD NOT REACH THAT ROOM", 3)
							end
						end, 15000)
				end)
				if not _ok1 then
					JS.caught(_s1)
					_ok1, _s1, _v1 = JS.pcall(function()
						local e = JS.errorOf(_s1)
						G.console:error(e)
						M.leaveRoom(nil, true, true)
						M.say(nil, "COULD NOT JOIN - CHECK YOUR INTERNET", 3)
					end)
				end
				if not _ok1 then error(_s1, 0) end
				if _s1 == 1 then return _v1 end
			end
			M.N.busy = ""
		end)
	end

	-- (the host) someone in with the code: a fighter of their own, by the way in
	M.trainHello = function(self, m, from)
		local name
		do
			local _t1 = JS.S.slice(G.String(nil, (if m.name ~= nil then m.name else "")), 0, 12)
			name = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else "PLAYER")
		end
		local had = M.N.members:find(function(_, x) return x.id == from end)
		if (M.N.banned:get(from) or 0/0) > (G.performance:now() or 0/0) then
			return M.N.room:send({t = "no", why = "YOU WERE KICKED - TRY AGAIN LATER"}, from)
		end
		if not (had and had ~= 0 and had ~= "") and m.pass ~= M.N.code then
			return M.N.room:send({t = "no", why = "THAT CODE IS OUT OF DATE"}, from)
		end
		if not (had and had ~= 0 and had ~= "") and M.N.members.length >= 8 then
			return M.N.room:send({t = "no", why = "THAT ROOM IS FULL"}, from)
		end
		if had and had ~= 0 and had ~= "" then
			had.away = 0
		else
			M.N.members:push({id = from, name = name, role = "player"})
		end
		if not JS.truthy(M.A.game.fighters:some(function(_, f) return f.peer == from and not (f._goneAt and f._goneAt ~= 0 and f._goneAt ~= "") end)) then
			M.A:trainJoin({id = from, name = name, skill = (if JS.typeof(m.skill) == "string" then m.skill else nil), skin = (if JS.typeof(m.skin) == "string" then m.skin else nil), i = M.N.members:findIndex(function(_, x) return x.id == from end)})
		end
		M.N.ctl:delete(from)
		M.N.room:send({t = "welcome", training = true}, from)
		M.N.room:send({t = "tstart"}, from)
		M.sendAllAgain(nil)
		M.shareTrain(nil)
		M.say(nil, JS.str(name) .. " " .. JS.str((if had and had ~= 0 and had ~= "" then "IS BACK" else "JOINED")), 2)
	end

	-- (the host) who's in, and the code, to everyone (and the lobby, for the code)
	M.shareTrain = function(self)
		if M.N.mode ~= "host" or not (M.N.room and M.N.room ~= 0 and M.N.room ~= "") then
			return
		end
		M.N.room:send({
				t = "troom",
				name = M.N.roomName,
				code = M.N.code,
				members = M.N.members:map(function(_, _p1)
				local id = _p1.id
				local name = _p1.name
				local role = _p1.role
				return {id = id, name = name, role = role}
			end),
			})
		if M.N.lobby then
			M.N.lobby:advertise(M.lobbyAd(nil))
		end
	end

	M.setRole = function(self, id, role)
		local m = M.N.members:find(function(_, x) return x.id == id end)
		if M.N.mode ~= "host" or not (m and m ~= 0 and m ~= "") or m.role == "root" or not (JS.arr({[0] = "admin", "player", length = 2})):includes(role) then
			return
		end
		m.role = role
		M.say(nil, JS.str(m.name) .. " IS " .. JS.str((if role == "admin" then "AN ADMIN" else "A PLAYER")) .. " NOW", 2)
		M.shareTrain(nil)
	end

	M.renewCode = function(self)
		if M.N.mode ~= "host" or not (M.N.training and M.N.training ~= 0 and M.N.training ~= "") then
			return
		end
		M.N.code = M.newCode(nil, M.N.server)
		M.say(nil, "NEW CODE: " .. JS.str(M.N.code) .. " - THE OLD ONE NO LONGER WORKS", 3)
		M.shareTrain(nil)
	end

	-- ---------- upkeep, and input on the screens ----------
	M.askForRooms = function(self)
		M.N.listAsked = G.performance:now()
		if M.N.lobby then
			M.N.lobby:refresh()
		end
	end

	M.netUpdate = function(self, dt)
		do
		local _t2 = M.A.state == "net-servers"
		if _t2 then
			M.N.pingT = (M.N.pingT or 0/0) - (dt or 0/0)
			local _t1 = M.N.pingT
			_t2 = (_t1 or 0/0) <= 0
		end
			if _t2 then
				M.N.pingT = 15
				do
					for _, sv in JS.nextItem, M_arena_net.SERVERS, -1 do
						do
							local _t3 = M_arena_net.pingServer(nil, sv)
							_t3["then"](_t3, function(_, r)
								do
									local _t1 = sv.key
									M.N.pings[_t1] = r
								end
							end)
						end
					end
				end
			end
		end
		-- the connection to the server lost: back to the list of servers
		if M.N.lobby and M.N.lobby ~= 0 and M.N.lobby ~= "" and not (M.N.lobby.alive and M.N.lobby.alive ~= 0 and M.N.lobby.alive ~= "") and not (M.N.busy and M.N.busy ~= "") then
			M.leaveServer(nil)
			M.say(nil, "LOST THE CONNECTION - TRY AGAIN")
			return
		end
		if M.N.lobby then
			M.N.lobby:update(dt)
		end
		if M.N.room then
			M.N.room:update(dt)
		end
		-- the list of rooms, kept up: asked for whole every so often, as well as what the server sends by itself
		if M.A.state == "net-lobby" and not (M.N.room and M.N.room ~= 0 and M.N.room ~= "") and (G.performance:now() or 0/0) - (M.N.listAsked or 0/0) > 5000 then
			M.askForRooms(nil)
		end
		-- (for checking: how it's all going, a second at a time - F9 in a match, or arena.online.netStats)
		do
		local _t4 = M.N.room and M.N.room ~= 0 and M.N.room ~= ""
		if _t4 then
			M.N.statN.t = (M.N.statN.t or 0/0) + (dt or 0/0)
			local _t3 = M.N.statN.t
			_t4 = (_t3 or 0/0) >= 1
		end
			if _t4 then
				local c = M.N.room.c.stat
				local was = M.N.statN
				local sec = was.t
				do
					local _t7 = math.floor(((c.outN or 0/0) - ((if was.outN ~= nil then was.outN else c.outN) or 0/0)) / (sec or 0/0) + 0.5)
					local _t8 = JS.num(JS.S.toFixed((((c.outB or 0/0) - ((if was.outB ~= nil then was.outB else c.outB) or 0/0)) / (sec or 0/0) / 1024), 1))
					local _t9 = math.floor(((c.inN or 0/0) - ((if was.inN ~= nil then was.inN else c.inN) or 0/0)) / (sec or 0/0) + 0.5)
					local _t10 = JS.num(JS.S.toFixed((((c.inB or 0/0) - ((if was.inB ~= nil then was.inB else c.inB) or 0/0)) / (sec or 0/0) / 1024), 1))
					local _t11 = M.N.room.ping
					local _t12 = math.floor(((if M.N.rtt ~= nil then M.N.rtt else 0) or 0/0) + 0.5)
					local _t6
					if M.N.mode == "host" then
						_t6 = JS.str(JS.concat(M.N.room.links:values()):filter(function(_, l) return l.open end).length) .. "/" .. JS.str(M.N.room.peers.size)
					else
						local _t5 = M.N.room.links:get(M.N.room.hostId)
						_t6 = not not JS.truthy(_t5 and _t5.open)
					end
					M.N.stats = {
						outMsgs = _t7,
						outKB = _t8,
						inMsgs = _t9,
						inKB = _t10,
						ping = _t11,
						rtt = _t12,
						direct = _t6,
						behindMs = math.floor(((if M.N.delay ~= nil then M.N.delay else 0) or 0/0) * 1000 + 0.5),
						jitterMs = math.floor((M.N.jit or 0/0) * 1000 + 0.5),
						waiting = M.N.pending.length,
						fixPx = JS.num(JS.S.toFixed((if M.N.stats.fix ~= nil then M.N.stats.fix else 0), 1)),
						fix = 0,
					}
				end
				M.N.statN = {t = 0, outN = c.outN, outB = c.outB, inN = c.inN, inB = c.inB}
			end
		end
		if (M.N.msgT or 0/0) > 0 then
			M.N.msgT = (M.N.msgT or 0/0) - (dt or 0/0)
		end
		if M.N.mode == "host" and M.N.lobby and M.N.lobby ~= 0 and M.N.lobby ~= "" then
			M.N.lobby:advertise(M.lobbyAd(nil))
		end
	end

	-- (true: the keys went into the box; false: it's done, and a click that ended it is still to be dealt with)
	M.typing = function(self)
		local I = M.A.input
		local pass = M.isPass(nil, M.N.edit)
		do
			for _, code in JS.of(I.pressed) do
				if code == "Enter" then
					M.finishEdit(nil, true, true)
					return true
				end
				if code == "Escape" then
					M.finishEdit(nil, false)
					return true
				end
				if code == "Backspace" then
					M.N.draft = JS.S.slice(M.N.draft, 0, -1)
				else
					local _t3 = #M.N.draft
					local _t2
					if pass then
						_t2 = 8
					else
						local _t1 = M.LIMIT[M.N.edit]
						_t2 = (if _t1 ~= nil then _t1 else 20)
					end
					if _t3 < (_t2 or 0/0) then
						if JS.truthy(JS.S.startsWith(code, "Key")) then
							M.N.draft = JS.str(M.N.draft) .. JS.str(JS.S.slice(code, 3))
						elseif JS.truthy(JS.S.startsWith(code, "Digit")) then
							M.N.draft = JS.str(M.N.draft) .. JS.str(JS.S.slice(code, 5))
						elseif pass then
							continue
						elseif code == "Space" then
							M.N.draft = JS.str(M.N.draft) .. " "
						elseif code == "Minus" then
							M.N.draft = JS.str(M.N.draft) .. "-"
						elseif code == "Quote" then
							M.N.draft = JS.str(M.N.draft) .. "'"
						end
					end
				end
			end
		end
		if M.A.kit.click and M.A.kit.click ~= 0 and M.A.kit.click ~= "" and M.A.kit.click ~= M.N.edit then
			M.finishEdit(nil, true)
			return false
		end
		return true
	end

	M.startEdit = function(self, what)
		M.N.edit = what
		do
			local _t1 = ({name = M.N.name, room = M.N.roomName, crname = M.N.creating and M.N.creating.name, crpass = M.N.creating and M.N.creating.pass, pass = M.N.pass, jpass = M.N.joinPass})[what]
			M.N.draft = (if _t1 ~= nil then _t1 else "")
		end
		-- (a phone has no keys to listen to: the browser's own box, with its keyboard)
		if M.A.input.touchOn and M.A.input.touchOn ~= 0 and M.A.input.touchOn ~= "" then
			local pass = M.isPass(nil, what)
			local v = G.prompt(nil, ({name = "YOUR NAME", room = "ROOM NAME", crname = "ROOM NAME", crpass = "PASSWORD (EMPTY: NONE)", pass = "PASSWORD (EMPTY: NONE)", jpass = "PASSWORD"})[what], M.N.draft)
			if v == nil then
				return M.finishEdit(nil, false)
			end
			M.N.draft = JS.S.slice(JS.S.replace(JS.S.toUpperCase(v), (if pass then JS.regex("/[^A-Z0-9]/g") else JS.regex("/[^A-Z0-9 '-]/g")), ""), 0, (if pass then 8 else (if M.LIMIT[what] ~= nil then M.LIMIT[what] else 20)))
			M.finishEdit(nil, true, true)
		end
	end

	-- a box typed in, done with (keep: what's typed stays; enter: ENTER did it - in the CREATE ROOM box or a password asked for, that's go)
	M.finishEdit = function(self, keep, enter)
		if enter == nil then
			enter = false
		end
		return JS.async(function()
			local v = JS.S.trim(M.N.draft)
			local what = M.N.edit
			M.N.edit = nil
			if not (keep and keep ~= 0 and keep ~= "") then
				return
			end
			if v and v ~= "" and (what == "name" or what == "room" or what == "crname") then
				v = G.hostFilter(nil, v)
			end
			if what == "name" and v and v ~= "" then
				M.N.name = v
				M.saveMe(nil)
			elseif what == "room" and v and v ~= "" then
				M.N.roomName = v
				M.shareRoom(nil)
			elseif what == "pass" then
				M.N.pass = v
				M.shareRoom(nil)
				M.say(nil, (if v and v ~= "" then "PASSWORD SET: " .. JS.str(v) else "NO PASSWORD - ANYONE CAN JOIN"), 2)
			elseif what == "crname" and M.N.creating and M.N.creating ~= 0 and M.N.creating ~= "" then
				M.N.creating.name = v
				if enter then
					M.startEdit(nil, "crpass")
				end
			elseif what == "crpass" and M.N.creating and M.N.creating ~= 0 and M.N.creating ~= "" then
				M.N.creating.pass = v
				if enter then
					M.createRoom(nil, M.N.creating.name, v)
				end
			elseif what == "jpass" and M.N.joinAsk and M.N.joinAsk ~= 0 and M.N.joinAsk ~= "" then
				M.N.joinPass = v
				if enter then
					M.joinRoom(nil, M.N.joinAsk, v)
				end
			end
		end)
	end

	M.setMySkill = function(self, key)
		local me = M.N.members:find(function(_, m) return m.id == M_arena_net.myId(nil) end)
		M.N.skill = key
		M.saveMe(nil)
		if me and me ~= 0 and me ~= "" then
			me.skill = key
		end
		if M.N.mode == "host" then
			M.shareRoom(nil)
		else
			if M.N.room then
				M.N.room:send({t = "me", skill = key, ready = not not JS.truthy(me and me.ready)})
			end
		end
	end

	M.netScreenInput = function(self)
		local I = M.A.input
		local state = M.A.state
		local click = M.A.kit.click
		if M.N.edit and M.N.edit ~= 0 and M.N.edit ~= "" and M.typing(nil) then
			return
		end
		if M.N.busy and M.N.busy ~= "" then
			if JS.truthy(I:wasPressed("Escape")) then
				M.leaveRoom(nil, true)
				M.N.busy = ""
			end
			return
		end
		if state == "net-servers" then
			local rec = M.recommended(nil)
			local from = (if (M.N.sel or 0/0) >= 0 then M.N.sel else math.max(0, (rec or 0/0)))
			if JS.truthy(I:wasPressed("KeyW", "ArrowUp")) then
				M.N.sel = (if (M.N.sel or 0/0) < 0 then from else math.fmod(((M.N.sel or 0/0) + M_arena_net.SERVERS.length or 0/0) - 1, M_arena_net.SERVERS.length))
			end
			if JS.truthy(I:wasPressed("KeyS", "ArrowDown")) then
				M.N.sel = (if (M.N.sel or 0/0) < 0 then from else math.fmod(((M.N.sel or 0/0) + 1 or 0/0), M_arena_net.SERVERS.length))
			end
			if JS.truthy(click and JS.S.startsWith(click, "srv:")) then
				M.N.sel = JS.num(JS.S.slice(click, 4))
			end
			if JS.truthy(click and JS.S.startsWith(click, "srv:")) or JS.truthy(I:wasPressed("Enter")) then
				M.enterServer(nil, M_arena_net.SERVERS[(if (M.N.sel or 0/0) >= 0 then M.N.sel else from)])
			elseif click == "name" or JS.truthy(I:wasPressed("KeyN")) then
				M.startEdit(nil, "name")
			elseif click == "back" or JS.truthy(I:wasPressed("Escape")) then
				M.A.state = "lobby"
			end
		elseif state == "net-lobby" and M.N.creating and M.N.creating ~= 0 and M.N.creating ~= "" then
			-- the CREATE ROOM box: its name, a password (or none), then make it
			if click == "crname" or click == "crpass" then
				M.startEdit(nil, click)
			elseif click == "cr-go" or JS.truthy(I:wasPressed("Enter")) then
				M.createRoom(nil, M.N.creating.name, M.N.creating.pass)
			elseif click == "cr-cancel" or JS.truthy(I:wasPressed("Escape")) then
				M.N.creating = nil
			end
		elseif state == "net-lobby" and M.N.joinAsk and M.N.joinAsk ~= 0 and M.N.joinAsk ~= "" then
			-- a locked room: its password first
			if click == "jpass" then
				M.startEdit(nil, "jpass")
			elseif click == "jp-go" or JS.truthy(I:wasPressed("Enter")) then
				M.joinRoom(nil, M.N.joinAsk, M.N.joinPass)
			elseif click == "jp-cancel" or JS.truthy(I:wasPressed("Escape")) then
				M.N.joinAsk = nil
			end
		elseif state == "net-lobby" then
			local list
			do
				local _t1 = M.N.lobby and M.N.lobby.list
				list = (if _t1 ~= nil then _t1 else JS.arr({length = 0}))
			end
			if JS.truthy(click and JS.S.startsWith(click, "room:")) then
				local ad = list:find(function(_, r) return r.host == JS.S.slice(click, 5) end)
				if JS.truthy(ad and ad.lock) then
					M.N.joinAsk = ad
					M.N.joinPass = ""
					M.startEdit(nil, "jpass")
				elseif ad and ad ~= 0 and ad ~= "" then
					M.joinRoom(nil, ad)
				end
			elseif click == "list-page" then
				M.N.listPage = math.fmod((((if M.N.listPage ~= nil then M.N.listPage else 0) or 0/0) + 1 or 0/0), ((if M.N.listPages ~= nil then M.N.listPages else 1) or 0/0))
			elseif click == "refresh" or JS.truthy(I:wasPressed("KeyR")) then
				M.askForRooms(nil)
			elseif click == "create" or JS.truthy(I:wasPressed("KeyC")) then
				M.N.creating = {name = JS.str(M.N.name) .. "'S ROOM", pass = ""}
				M.startEdit(nil, "crname")
			elseif click == "quick" or JS.truthy(I:wasPressed("Enter")) then
				-- (one that's waiting, if there is one; if not, one that's started, with a slot to come into)
				local ad
				do
					local _t1 = list:find(function(_, r)
						return not (r.playing and r.playing ~= 0 and r.playing ~= "") and (r.n or 0/0) < (r.max or 0/0) and not (r.lock and r.lock ~= 0 and r.lock ~= "")
					end)
					ad = (if _t1 ~= nil then _t1 else list:find(function(_, r) return (r.n or 0/0) < (r.max or 0/0) and not (r.lock and r.lock ~= 0 and r.lock ~= "") end))
				end
				if ad and ad ~= 0 and ad ~= "" then
					M.joinRoom(nil, ad)
				else
					M.say(nil, "NO OPEN ROOMS - MAKE ONE")
				end
			elseif click == "servers" or JS.truthy(I:wasPressed("Escape")) then
				M.leaveServer(nil)
			end
		elseif state == "net-room" then
			local host = M.N.mode == "host"
			local me = M.N.members:find(function(_, m) return m.id == M_arena_net.myId(nil) end)
			if JS.truthy(click and JS.S.startsWith(click, "rp:")) then
				M.roomPage = JS.num(JS.S.slice(click, 3))
			elseif JS.truthy(click and JS.S.startsWith(click, "set:")) and host then
				local i, kind
				do
					local _t1 = JS.iterable(JS.S.split(click, ":"))
					i = _t1[1]
					kind = _t1[2]
				end
				M.setSlot(nil, JS.num(i), kind)
			elseif JS.truthy(click and JS.S.startsWith(click, "kick:")) and host then
				local i = JS.num(JS.S.slice(click, 5))
				if M.sure(nil, click) then
					M.kick(nil, M.N.slots[i] and M.N.slots[i].id)
				end
			elseif JS.truthy(click and JS.S.startsWith(click, "mkhost:")) and host then
				local i = JS.num(JS.S.slice(click, 7))
				if M.sure(nil, click) then
					M.handOver(nil, M.N.slots[i] and M.N.slots[i].id)
				end
			elseif M.N.playing and M.N.out and (click == "watch-match" or click == "watch-join" or JS.truthy(I:wasPressed("Enter"))) then
				-- a match going on: watch it, and (if there's a slot) play from the next round. The host sends it to us
				M.N.snaps = JS.arr({length = 0})
				M.N.gotSnap = false
				M.N.room:send({t = "watch", join = click ~= "watch-match" and M.canJoin(nil)}, M.N.room.hostId)
			elseif JS.truthy(click and JS.S.startsWith(click, "team:")) then
				-- a side picked: the first open slot in its column
				local t = JS.num(JS.S.slice(click, 5))
				local i = M.N.slots:findIndex(function(_, x, j) return x.k == "open" and M.teamOf(nil, j) == t end)
				if (i or 0/0) >= 0 then
					if host then
						if M.moveTo(nil, M_arena_net.myId(nil), i) then
							M.shareRoom(nil)
						end
					else
						M.N.room:send({t = "slot", i = i})
					end
				end
			elseif JS.truthy(click and JS.S.startsWith(click, "slot:")) then
				-- an open slot: move into it (switch team, in TEAMS)
				local i = JS.num(JS.S.slice(click, 5))
				if (M.N.slots[i] and M.N.slots[i].k) == "open" then
					if host then
						if M.moveTo(nil, M_arena_net.myId(nil), i) then
							M.shareRoom(nil)
						end
					else
						M.N.room:send({t = "slot", i = i})
					end
				end
			elseif JS.truthy(click and JS.S.startsWith(click, "opt:")) and host then
				local i, dir
				do
					local _t2 = JS.iterable(JS.S.split(click, ":"))
					i = _t2[1]
					dir = _t2[2]
				end
				M.A:changeNetSetting(JS.num(i), JS.num(dir))
				M.shareRoom(nil)
			elseif click == "pick-map" and host then
				M.A:pickMap(function(_, key)
						M.A:setSetting("map", key)
						M.shareRoom(nil)
					end)
			elseif JS.truthy(click and JS.S.startsWith(click, "pick-ban:")) and host then
				M.A:openBans(JS.S.slice(click, 9), M.shareRoom)
			elseif click == "pick-skill" then
				M.A:openPicker("pk-skill", "YOUR SKILL", M.A:skillItems(false, M.roomSettings(nil)), M.N.skill, M.setMySkill)
			elseif click == "pick-botskill" and host then
				M.A:openPicker("pk-botskill", "BOT SKILLS", M.A:skillItems(true), M.A.settings.botskill, function(_, key)
						M.A:setSetting("botskill", key)
						M.shareRoom(nil)
					end)
			elseif JS.truthy(I:wasPressed("KeyQ")) then
				local bans
				do
					local _t3 = M.roomSettings(nil).banSkills
					bans = (if _t3 ~= nil then _t3 else JS.arr({length = 0}))
				end
				local ok = M.SKILLS:filter(function(_, _p1)
						local k = _p1[0]
						return (not (k and k ~= "")) or (not JS.truthy(JS.S.includes(bans, k)) and G.hostWallet:has(k))
					end)
				local at = ok:findIndex(function(_, _p1)
						local k = _p1[0]
						return k == M.N.skill
					end)
				M.setMySkill(nil, ok[math.fmod(((at or 0/0) + 1 or 0/0), ok.length)][0])
			elseif (click == "roomname" or click == "rename") and host then
				M.startEdit(nil, "room")
			elseif click == "roompass" and host then
				M.startEdit(nil, "pass")
			elseif click == "ready" or JS.truthy(I:wasPressed("Enter")) and not host then
				if not host and me and me ~= 0 and me ~= "" then
					me.ready = not (me.ready and me.ready ~= 0 and me.ready ~= "")
					M.N.room:send({t = "me", skill = M.N.skill, ready = me.ready})
				end
			elseif (click == "start" or JS.truthy(I:wasPressed("Enter"))) and host then
				if M.seated(nil):every(function(_, m) return m.ready end) then
					M.startGame(nil)
				else
					M.say(nil, "WAITING FOR EVERYONE TO BE READY", 2)
				end
			elseif click == "leave" or JS.truthy(I:wasPressed("Escape")) then
				M.leaveRoom(nil)
			end
		end
	end

	-- In a game: M brings up (and puts away) the menu - the game goes on behind it.
	M.netGameInput = function(self)
		local I = M.A.input
		local click = M.A.kit.click
		if JS.truthy(I:wasPressed("F9")) then
			M.N.hud = not (M.N.hud and M.N.hud ~= 0 and M.N.hud ~= "")
		end
		if M.N.back and M.N.back ~= 0 and M.N.back ~= "" or not (M.N.room and M.N.room ~= 0 and M.N.room ~= "") then
			if JS.truthy(I:wasPressed("Escape")) then
				M.leaveRoom(nil, true, true)
				M.N.busy = ""
			end
			return
		end
		if M.A.state == "match" and M.N.mode == "host" and (M.A.stateT or 0/0) > 2 and (click == "back-room" or JS.truthy(I:wasPressed("Enter"))) then
			return M.backToRoom(nil)
		end
		if M.N.mode == "host" and JS.truthy(click and JS.S.startsWith(click, "tab-kick:")) then
			return M.kick(nil, JS.S.slice(click, 9))
		end
		if M.N.mode == "host" and JS.truthy(click and JS.S.startsWith(click, "tab-ban:")) then
			if M.sure(nil, click) then
				M.kick(nil, JS.S.slice(click, 8), true)
			end
			return
		end
		if M.N.watching and click == "net-join" then
			return M.N.room:send({t = "join"}, M.N.room.hostId)
		end
		if M.N.menu and click == "net-sound" then
			return M.A:openSound()
		end
		if JS.truthy(I:wasPressed("Escape")) or click == "net-resume" then
			M.N.menu = not M.N.menu
		elseif M.N.menu and JS.truthy(M.canReset(nil)) and (click == "net-kill" or JS.truthy(I:wasPressed("KeyK"))) then
			-- stuck somewhere? out of it the hard way
			if M.N.mode == "host" then
				M.A.player:die(nil, "RESET", 0, 0)
			else
				M.N.room:send({t = "die"}, M.N.room.hostId)
			end
			M.N.menu = false
		elseif M.N.menu and click == "net-room" then
			-- the host: the match ends, everyone back to the room. A player: out of this match, back to the room (it goes on without them)
			if M.N.mode == "host" then
				M.backToRoom(nil)
			else
				M.N.room:send({t = "out"}, M.N.room.hostId)
				M.N.out = true
				M.N.watching = false
				M.N.menu = false
				M.N.snaps = JS.arr({length = 0})
				M.A.state = "net-room"
				M.A.banner = nil
			end
		elseif M.N.menu and click == "net-leave" and (M.N.mode ~= "host" or M.sure(nil, "net-leave")) then
			M.leaveRoom(nil)
		elseif M.N.watching and not M.N.menu and M.A.state ~= "match" then
			local dir = (if JS.truthy(I:wasPressed("KeyD", "ArrowRight", "Mouse0")) then 1 else (if JS.truthy(I:wasPressed("KeyA", "ArrowLeft", "Mouse2")) then -1 else 0))
			if dir and dir ~= 0 and dir == dir then
				M.watchNext(nil, dir)
			end
		end
	end

	-- (TAB, in a match; the host's) KICK and BAN on a player's row, ending at x (BAN asks SURE? first)
	M.tabButtons = function(self, k, u, id, x, y, h)
		if M.N.mode ~= "host" or id == M_arena_net.myId(nil) or not M.N.members:some(function(_, m) return m.id == id end) then
			return
		end
		local bid = "tab-ban:" .. JS.str(id)
		local ban = (if M.asking(nil, bid) then "SURE?" else "BAN")
		local bw = (k:width(ban, {small = true}) or 0/0) + 8 * (u or 0/0)
		local kw = (k:width("KICK", {small = true}) or 0/0) + 8 * (u or 0/0)
		k:button(bid, (x or 0/0) - (bw or 0/0), y, bw, h, ban, {kind = "danger", small = true})
		k:button("tab-kick:" .. JS.str(id), (x or 0/0) - (bw or 0/0) - 2 * (u or 0/0) - (kw or 0/0), y, kw, h, "KICK", {small = true})
	end

	-- ---------- drawing the screens ----------
	-- (in the look of the menus: ui/kit.js)
	M.drawNetScreen = function(self, ctx, u, W, H)
		local k = M.A.kit
		k:shade(0.68)
		if M.A.state == "net-servers" then
			M.drawServers(nil, k, u, W, H)
		elseif M.A.state == "net-lobby" then
			M.drawLobby(nil, k, u, W, H)
		else
			M.drawRoom(nil, k, u, W, H)
		end
		if M.N.busy and M.N.busy ~= "" then
			k:toast(JS.str(M.N.busy) .. JS.str((if JS.truthy(math.fmod(math.floor((G.performance:now() or 0/0) / 300), 2)) then "" else " .")), M_ui_kit.K.teal)
		elseif (M.N.msgT or 0/0) > 0 then
			k:toast(M.N.msg)
		end
	end

	-- a box to type in (the name, the room's name): the text, a caret while it's being typed in
	M.field = function(self, k, u, id, x, y, w, h, value, editing) k:field(id, x, y, w, h, (if editing and editing ~= 0 and editing ~= "" then M.N.draft else value), editing) end

	-- the server with the lowest ping (-1: none heard from yet)
	M.recommended = function(self)
		local best = -1
		M_arena_net.SERVERS:forEach(function(_, sv, i)
				local p = M.N.pings[sv.key]
				if p and p ~= 0 and p ~= "" and ((best or 0/0) < 0 or (p.ms or 0/0) < (M.N.pings[M_arena_net.SERVERS[best].key].ms or 0/0)) then
					best = i
				end
			end)
		return best
	end

	M.drawPing = function(self, k, u, x, y, p)
		-- (x, y: the bars' bottom right) - bars, then the ms to their left
		local n = (if p and p ~= 0 and p ~= "" then M.pingBars(nil, p.ms) else 0)
		local c = (if p and p ~= 0 and p ~= "" then M.pingColor(nil, p.ms) else M_ui_kit.K.faint)
		for i = 0, 3 do
			local h = (3 + i * 2) * (u or 0/0)
			local bx = (x or 0/0) - (4 - i) * 4 * (u or 0/0)
			k:rect(bx - (u or 0/0), (y or 0/0) - h - (u or 0/0), 4 * (u or 0/0), h + 2 * (u or 0/0), M_ui_kit.K.ink)
			k:rect(bx, (y or 0/0) - h, 2 * (u or 0/0), h, (if i < (n or 0/0) then c else "#26302c"))
		end
		local t = (if p == nil then "CHECKING" .. JS.str(JS.S.rep(("."), math.fmod(math.floor((G.performance:now() or 0/0) / 300), 4))) else (if p == nil then "NO ANSWER" else JS.str(p.ms) .. " MS"))
		k:text(t, (x or 0/0) - 20 * (u or 0/0), (y or 0/0) - 7 * (u or 0/0), {color = (if p and p ~= 0 and p ~= "" then c else M_ui_kit.K.muted), align = "right"})
	end

	M.drawServers = function(self, k, u, W, H)
		local pw = math.min((W or 0/0) - 16 * (u or 0/0), 320 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local y = 10 * (u or 0/0)
		k:text("MULTIPLAYER", (W or 0/0) / 2, y, {size = 3, color = M_ui_kit.K.gold, align = "center"})
		y = y + 28 * (u or 0/0)
		-- you
		local cy = k:panel(px, y, pw, 42 * (u or 0/0), {title = "YOU"})
		local editing = M.N.edit == "name"
		k:text("NAME", px + 8 * (u or 0/0), (cy or 0/0) + 6 * (u or 0/0), {small = true, color = M_ui_kit.K.muted})
		M.field(nil, k, u, "name", px + 30 * (u or 0/0), cy, pw - 112 * (u or 0/0), 16 * (u or 0/0), M.N.name, editing)
		k:button("name", px + pw - 76 * (u or 0/0), cy, 68 * (u or 0/0), 16 * (u or 0/0), (if editing then "SAVE" else "CHANGE"))
		y = y + 50 * (u or 0/0)
		-- the servers: where each is, how far (the ping, as bars), the nearest one recommended
		local rowH = 16 * (u or 0/0)
		local gapR = 3 * (u or 0/0)
		local ph = 26 * (u or 0/0) + M_arena_net.SERVERS.length * (rowH + gapR)
		local rec = M.recommended(nil)
		cy = k:panel(px, y, pw, ph, {title = "SERVERS", note = "YOU PLAY WITH THOSE IN THE SAME ROBLOX SERVER"})
		M_arena_net.SERVERS:forEach(function(_, sv, i)
				local id = "srv:" .. JS.str(i)
				local ry = (cy or 0/0) + (i or 0/0) * (rowH + gapR)
				local rx = px + 8 * (u or 0/0)
				local rw = pw - 16 * (u or 0/0)
				local hot = k.hover == id or M.N.sel == i
				local p = M.N.pings[sv.key]
				k:rect(rx - (u or 0/0), (ry or 0/0) - (u or 0/0), rw + 2 * (u or 0/0), rowH + 2 * (u or 0/0), M_ui_kit.K.ink)
				k:rect(rx, ry, rw, rowH, (if hot then M_ui_kit.K.teal else M_ui_kit.K.edge))
				k:rect(rx + (u or 0/0), JS.add(ry, u), rw - 2 * (u or 0/0), rowH - 2 * (u or 0/0), (if hot then "#1f3a36" else "#18211e"))
				k:rect(rx + (u or 0/0), JS.add(ry, u), rw - 2 * (u or 0/0), u, "rgba(255, 255, 255, 0.08)")
				if hot then
					k:text(">", rx + 5 * (u or 0/0), (ry or 0/0) + 4 * (u or 0/0), {color = M_ui_kit.K.teal})
				end
				-- the name, where it is beside it (a badge on the nearest), how far at the right
				local nw = k:text(sv.name, rx + 16 * (u or 0/0), (ry or 0/0) + 4 * (u or 0/0), {color = (if hot then "#ffffff" else M_ui_kit.K.text)})
				local bx = (rx + 16 * (u or 0/0) + (nw or 0/0) or 0/0) + 8 * (u or 0/0)
				if i == rec then
					local t = "RECOMMENDED"
					local bw = (k:width(t, {small = true}) or 0/0) + 8 * (u or 0/0)
					k:rect(bx, (ry or 0/0) + 3 * (u or 0/0), bw, 10 * (u or 0/0), M_ui_kit.K.gold)
					k:text(t, (bx or 0/0) + 4 * (u or 0/0), (ry or 0/0) + 5 * (u or 0/0), {small = true, color = M_ui_kit.K.ink, shadow = nil})
					bx = JS.add(bx, (bw or 0/0) + 6 * (u or 0/0))
				end
				if sv.where ~= sv.name then
					k:text(sv.where, bx, (ry or 0/0) + 5 * (u or 0/0), {small = true, color = M_ui_kit.K.muted})
				end
				M.drawPing(nil, k, u, rx + rw - 6 * (u or 0/0), (ry or 0/0) + 12 * (u or 0/0), p)
				k:hit(id, rx, ry, rw, rowH)
			end)
		y = y + (ph + 6 * (u or 0/0))
		k:text("PICK THE NEAREST (THE LOWEST PING), THE SAME AS YOUR FRIENDS", (W or 0/0) / 2, y, {small = true, color = M_ui_kit.K.faint, align = "center"})
		y = y + 10 * (u or 0/0)
		k:button("back", px, y, 80 * (u or 0/0), 18 * (u or 0/0), "BACK", {kind = "danger"})
		k:hints("CLICK A SERVER  CONNECT      ENTER  THE RECOMMENDED ONE      N  CHANGE NAME      M  BACK")
	end

	-- (a phone: the list, and three big buttons under it)
	M.drawLobbyTouch = function(self, k, u, W, H)
		local L = M.N.lobby
		local list
		do
			local _t1 = L and L.list
			list = (if _t1 ~= nil then _t1 else JS.arr({length = 0}))
		end
		local pw = math.min((k.room or 0/0) - 8 * (u or 0/0), 440 * (u or 0/0))
		local px = math.floor((W or 0/0) / 2 - pw / 2 + 0.5)
		local y = 4 * (u or 0/0)
		local foot = 26 * (u or 0/0)
		local ph = (H or 0/0) - y - foot - 8 * (u or 0/0)
		local rowH = 24 * (u or 0/0)
		local rows = math.max(1, math.floor((ph - 34 * (u or 0/0)) / rowH))
		local pages = math.max(1, math.ceil((JS.len(list) or 0/0) / rows))
		local asking = (G.performance:now() or 0/0) - (M.N.listAsked or 0/0) < 500
		M.N.listPages = pages
		local page = math.min(pages - 1, ((if M.N.listPage ~= nil then M.N.listPage else 0) or 0/0))
		local cy = k:panel(px, y, pw, ph, {title = "FIND A ROOM", keep = 150 * (u or 0/0)})
		k:button("refresh", px + pw - 70 * (u or 0/0), y + 3 * (u or 0/0), 64 * (u or 0/0), 17 * (u or 0/0), (if asking then "WAIT..." else "REFRESH"), {size = 0.85, disabled = asking})
		if pages > 1 then
			k:button("list-page", px + pw - 140 * (u or 0/0), y + 3 * (u or 0/0), 64 * (u or 0/0), 17 * (u or 0/0), "PAGE " .. JS.str(page + 1) .. "/" .. JS.str(pages), {size = 0.85})
		end
		local col = {name = px + 22 * (u or 0/0), mode = px + pw * 0.47, map = px + pw * 0.59, n = px + pw * 0.77, st = px + pw * 0.86}
		for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = "name", "ROOM NAME", length = 2}), JS.arr({[0] = "mode", "MODE", length = 2}), JS.arr({[0] = "map", "MAP", length = 2}), JS.arr({[0] = "n", "IN IT", length = 2}), (JS.arr({[0] = "st", "STATE", length = 2})), length = 5}), -1 do
			local key, label = _v[0], _v[1]
			k:text(label, col[key], (cy or 0/0) + 3 * (u or 0/0), {small = true, color = M_ui_kit.K.faint})
		end
		do
			for i = 0, rows - 1e-9 do
				local r = list[page * rows + i]
				local ry = ((cy or 0/0) + 11 * (u or 0/0) or 0/0) + i * rowH
				local ty = (ry or 0/0) + (rowH - 9 * (u or 0/0)) / 2
				k:rect(px + 5 * (u or 0/0), ry, pw - 10 * (u or 0/0), rowH - 2 * (u or 0/0), (if r and r ~= 0 and r ~= "" then M_ui_kit.K.tile else "rgba(0, 0, 0, 0.15)"))
				if not (r and r ~= 0 and r ~= "") then
					continue
				end
				local full = (r.n or 0/0) >= (r.max or 0/0)
				local st = (if full then "WATCH" else (if r.playing and r.playing ~= 0 and r.playing ~= "" then "PLAYING" else "JOIN"))
				if r.lock and r.lock ~= 0 and r.lock ~= "" then
					M.drawLock(nil, k, u, px + 11 * (u or 0/0), ty)
				end
				k:text(JS.S.slice(G.String(nil, r.name), 0, 20), col.name, ty, {color = M_ui_kit.K.text, max = pw * 0.4})
				do
					local _t2 = k
					local _t1 = M.MODE_NAME[r.mode]
					_t2:text((if _t1 ~= nil then _t1 else r.mode), col.mode, ty, {color = M_ui_kit.K.muted, max = pw * 0.11})
				end
				k:text(JS.S.slice(JS.S.toUpperCase(G.String(nil, r.map)), 0, 9), col.map, ty, {color = M_ui_kit.K.muted, max = pw * 0.17})
				k:text(JS.str(r.n) .. "/" .. JS.str(r.max), col.n, ty, {color = (if full then M_ui_kit.K.red else M_ui_kit.K.green)})
				k:text(st, col.st, ty, {color = (if st == "WATCH" then M_ui_kit.K.gold else (if st == "JOIN" then M_ui_kit.K.green else M_ui_kit.K.red)), max = pw * 0.12})
				k:hit("room:" .. JS.str(r.host), px + 5 * (u or 0/0), ry, pw - 10 * (u or 0/0), rowH - 2 * (u or 0/0))
			end
		end
		if not (JS.len(list) and JS.len(list) ~= 0 and JS.len(list) ~= "") then
			k:text("NO ROOMS YET - MAKE THE FIRST ONE", (W or 0/0) / 2, ((cy or 0/0) + 11 * (u or 0/0) or 0/0) + rowH * 1.4, {color = M_ui_kit.K.muted, align = "center", max = pw - 20 * (u or 0/0)})
		end
		local bw = math.floor((pw - 12 * (u or 0/0)) / 3)
		local by = y + ph + 4 * (u or 0/0)
		k:button("servers", px, by, bw, foot, "BACK", {kind = "danger"})
		k:button("quick", px + bw + 6 * (u or 0/0), by, bw, foot, "QUICK JOIN")
		k:button("create", px + (bw + 6 * (u or 0/0)) * 2, by, bw, foot, "CREATE ROOM", {kind = "primary"})
		if M.N.creating and M.N.creating ~= 0 and M.N.creating ~= "" then
			M.drawCreateBox(nil, k, u, W, H)
		elseif M.N.joinAsk and M.N.joinAsk ~= 0 and M.N.joinAsk ~= "" then
			M.drawPassBox(nil, k, u, W, H)
		end
	end
end
local function run()

end
return hoist, run
end
