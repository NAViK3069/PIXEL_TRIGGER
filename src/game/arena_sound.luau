-- arena/sound.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/sound.js"]
local function hoist()
	M.Sound = JS.class("Sound")
	M.Sound.ctor = function(self)
		self.vol = {master = 0, sfx = 0.8, music = 0.3}
		do
			local _ok1, _s1, _v1 = JS.pcall(function()
				G.Object:assign(self.vol, G.JSON:parse(G.localStorage:getItem(M.KEY) or "{}"))
			end)
			if not _ok1 then
				JS.caught(_s1)
				_ok1, _s1, _v1 = JS.pcall(function()
				end)
			end
			if not _ok1 then error(_s1, 0) end
			if _s1 == 1 then return _v1 end
		end
		self.ctx = nil
		self.last = G.Map.new()
		self.voices = 0
		self.seen = G.WeakMap.new()
		self.once = G.WeakSet.new()
		self.listener = {x = 0, y = 0}
		local wake = function(_) return self:start() end
		for _, e in JS.nextItem, JS.arr({[0] = "pointerdown", "keydown", length = 2}), -1 do
			G.addEventListener(nil, e, wake, {passive = true})
		end
	end

	M.Sound.prototype.start = function(self)
	if not self.ctx then self.ctx = { state = "running" }; self:apply() end
end

	M.Sound.prototype.apply = function(self)
	if not self.ctx then return end
	G.hostSound:volume(self.vol.master, self.vol.sfx)
	G.hostSound:music(self.vol.master * self.vol.music)
end

	M.Sound.prototype.set = function(self, key, v)
		JS.set(self.vol, key, math.floor((M.clamp01(nil, v) or 0/0) * 20 + 0.5) / 20)
		do
			local _ok1, _s1, _v1 = JS.pcall(function()
				G.localStorage:setItem(M.KEY, G.JSON:stringify(self.vol))
			end)
			if not _ok1 then
				JS.caught(_s1)
				_ok1, _s1, _v1 = JS.pcall(function()
				end)
			end
			if not _ok1 then error(_s1, 0) end
			if _s1 == 1 then return _v1 end
		end
		JS.fapply(self)
	end

	-- ---------- the pieces ----------
	-- A voice: gain (and pan) on its way to the effects, gone once it's done.
	M.Sound.prototype.out = function(self, gain, pan, life, bus)
		if bus == nil then
			bus = self.sfx
		end
		local c = self.ctx
		local g = c:createGain()
		g.gain.value = gain
		local tail = g
		if pan and pan ~= 0 and pan ~= "" and c.createStereoPanner and c.createStereoPanner ~= 0 and c.createStereoPanner ~= "" then
			local p = c:createStereoPanner()
			p.pan.value = pan
			g:connect(p)
			tail = p
		end
		tail:connect(bus)
		self.voices = (self.voices or 0/0) + 1
		G.setTimeout(nil, function(_)
				self.voices = (self.voices or 0/0) - 1
				do
					local _ok1, _s1, _v1 = JS.pcall(function()
						tail:disconnect()
						g:disconnect()
					end)
					if not _ok1 then
						JS.caught(_s1)
						_ok1, _s1, _v1 = JS.pcall(function()
						end)
					end
					if not _ok1 then error(_s1, 0) end
					if _s1 == 1 then return _v1 end
				end
			end, ((life or 0/0) + 0.1 or 0/0) * 1000)
		return g
	end

	-- A burst of filtered noise. type: lowpass / bandpass; from .. to: the filter's sweep.
	M.Sound.prototype.noise = function(self, dest, _p2)
		local at = _p2.at
		if at == nil then
			at = 0
		end
		local dur = _p2.dur
		if dur == nil then
			dur = 0.1
		end
		local level = _p2.level
		if level == nil then
			level = 1
		end
		local attack = _p2.attack
		if attack == nil then
			attack = 0.002
		end
		local type_ = _p2.type
		if type_ == nil then
			type_ = "lowpass"
		end
		local from = _p2.from
		if from == nil then
			from = 2000
		end
		local to = _p2.to
		if to == nil then
			to = from
		end
		local q = _p2.q
		if q == nil then
			q = 0.7
		end
		local c = self.ctx
		local t = (c.currentTime or 0/0) + (at or 0/0)
		local s = c:createBufferSource()
		local f = c:createBiquadFilter()
		local g = c:createGain()
		s.buffer = self.noiseBuf
		s.loop = true
		f.type = type_
		f.Q.value = q
		f.frequency:setValueAtTime(from, t)
		f.frequency:exponentialRampToValueAtTime(math.max(30, (to or 0/0)), (t or 0/0) + (dur or 0/0))
		g.gain:setValueAtTime(0.0001, t)
		g.gain:exponentialRampToValueAtTime(level, (t or 0/0) + (attack or 0/0))
		g.gain:exponentialRampToValueAtTime(0.0001, (t or 0/0) + (dur or 0/0))
		s:connect(f):connect(g):connect(dest)
		s:start(t, math.random() * 1.8)
		s:stop(((t or 0/0) + (dur or 0/0) or 0/0) + 0.02)
	end

	-- A held note, sliding from .. to, soft at both ends.
	M.Sound.prototype.tone = function(self, dest, _p2)
		local at = _p2.at
		if at == nil then
			at = 0
		end
		local dur = _p2.dur
		if dur == nil then
			dur = 0.15
		end
		local level = _p2.level
		if level == nil then
			level = 0.5
		end
		local attack = _p2.attack
		if attack == nil then
			attack = 0.004
		end
		local wave = _p2.wave
		if wave == nil then
			wave = "sine"
		end
		local from = _p2.from
		if from == nil then
			from = 440
		end
		local to = _p2.to
		if to == nil then
			to = from
		end
		local c = self.ctx
		local t = (c.currentTime or 0/0) + (at or 0/0)
		local o = c:createOscillator()
		local g = c:createGain()
		o.type = wave
		o.frequency:setValueAtTime(from, t)
		o.frequency:exponentialRampToValueAtTime(math.max(20, (to or 0/0)), (t or 0/0) + (dur or 0/0))
		g.gain:setValueAtTime(0.0001, t)
		g.gain:exponentialRampToValueAtTime(level, (t or 0/0) + (attack or 0/0))
		g.gain:exponentialRampToValueAtTime(0.0001, (t or 0/0) + (dur or 0/0))
		o:connect(g):connect(dest)
		o:start(t)
		o:stop(((t or 0/0) + (dur or 0/0) or 0/0) + 0.02)
	end

	-- ---------- the sounds ----------
	-- Play one: at (x, y) in the world (quieter and to one side, the further from the camera), or right here with none.
	M.Sound.prototype.play = function(self, name, o)
	-- (Roblox has no synthesiser: the host plays the nearest thing it has - see host.client.luau)
	if not self.ctx or self.vol.master <= 0 or not M.SOUNDS[name] then return end
	o = o or {}
	local now = JS.clock()
	if now - (self.last:get(name) or -9) < (o.gap or 0.03) then return end
	local level = o.vol or 1
	if o.x then
		local dx, dy = o.x - self.listener.x, (o.y or self.listener.y) - self.listener.y
		level *= 1 / (1 + (dx * dx + dy * dy) / 36100)
		if level < 0.015 then return end
	end
	self.last:set(name, now)
	G.hostSound:play(name, level)
end

	-- Slowed time: the world goes dull and far off.
	M.Sound.prototype.muffle = function(self, on)
	if self.muffled == on then return end
	self.muffled = on
	G.hostSound:muffle(on)
end

	-- ---------- music: a slow pad, four soft chords going round ----------
	M.Sound.prototype.startMusic = function(self) end

	-- ---------- what's happening ----------
	-- Once a frame: what's changed since the last, played. `viewer`: who it's all being heard by.
	M.Sound.prototype.watch = function(self, game_, viewer, cam, slowed, click)
		if click and click ~= 0 and click ~= "" then
			self:play("ui", {gap = 0.04})
		end
		if not (self.ctx and self.ctx ~= 0 and self.ctx ~= "") then
			return
		end
		self.listener.x = cam.x
		self.listener.y = cam.y
		self:muffle(not not (slowed and slowed ~= 0 and slowed ~= ""))
		local at = function(_, o, extra)
				if extra == nil then
					extra = {}
				end
				return JS.assign({}, {x = o.x, y = o.y}, extra)
			end
		-- the shots: one sound for a shotgun's handful
		local fired = G.Set.new()
		do
			for _, b in JS.of(game_.bullets) do
				if self.once:has(b) then
					continue
				end
				self.once:add(b)
				local o = b.owner
				if not (o and o ~= 0 and o ~= "") or fired:has(o) then
					continue
				end
				fired:add(o)
				if JS.truthy(JS.get(o, "hidden", "get_hidden")) and o ~= viewer then
					continue
				end
				local cls
				do
					local _t1 = o.gun and o.gun.def.cls
					cls = (if _t1 ~= nil then _t1 else "pistol")
				end
				self:play("shot_" .. JS.str((if JS.truthy(M.SOUNDS["shot_" .. JS.str(cls)]) then cls else "pistol")), at(nil, o, {vol = (if o == viewer then 0.95 else 0.8), gap = 0.015}))
			end
		end
		for _, list in JS.nextItem, JS.arr({[0] = game_.blasts, game_.punches, game_.bursts, game_.numbers, game_.grenades, game_.arrows, game_.voids, game_.galaxies, game_.bloods, length = 9}), -1 do
			for _, n in JS.of((if list ~= nil then list else JS.arr({length = 0}))) do
				if self.once:has(n) then
					continue
				end
				self.once:add(n)
				if list == game_.blasts then
					self:play("boom", at(nil, n, {vol = math.min(1, ((if n.r ~= nil then n.r else 60) or 0/0) / 60), gap = 0.05}))
				elseif list == game_.punches then
					self:play("stab", at(nil, n))
				elseif list == game_.bursts then
					self:play((if n.kind == "hack" or n.kind == "chidori" or n.kind == "steal" then "hack" else (if n.kind == "cut" then "katana" else (if n.kind == "stab" then "stab" else "shield_burst"))), at(nil, n))
				elseif list == game_.numbers then
					self:play((if n.big and n.big ~= 0 and n.big ~= "" then "hit_big" else "hit"), at(nil, n, {gap = 0.05}))
				elseif list == game_.grenades then
					self:play("throw", at(nil, n))
				elseif list == game_.arrows then
					self:play("arrow", at(nil, n, {gap = 0.05}))
				elseif list == game_.voids then
					self:play("void", at(nil, n))
				elseif list == game_.galaxies then
					self:play("galaxy", at(nil, n))
				elseif list == game_.bloods then
					self:play("bite", at(nil, n, {gap = 0.04}))
				end
			end
		end
		do
			for _, f in JS.of(game_.fighters) do
				local s = self.seen:get(f)
				if not (s and s ~= 0 and s ~= "") then
					s = {}
					self.seen:set(f, s)
				end
				local quiet
				do
					local _t1 = JS.get(f, "hidden", "get_hidden")
					quiet = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then f ~= viewer else _t1)
				end
				local here = at(nil, f, {vol = (if f == viewer then 1 else 0.8)})
				if s.alive and s.alive ~= 0 and s.alive ~= "" and not (f.alive and f.alive ~= 0 and f.alive ~= "") and not (f.isDecoy and f.isDecoy ~= 0 and f.isDecoy ~= "") then
					self:play("down", here)
				end
				if f.alive and f.alive ~= 0 and f.alive ~= "" and not quiet then
					local ground = (if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and f.onGround == f.onGround then f.onGround else f.onLadder)
					if s.ground == false and ground and ground ~= 0 and ground ~= "" and ((if s.vy ~= nil then s.vy else 0) or 0/0) > 200 then
						self:play("land", JS.assign({}, here, {vol = (here.vol or 0/0) * 0.7, gap = 0.08}))
					end
					if s.ground and s.ground ~= 0 and s.ground ~= "" and not (ground and ground ~= 0 and ground ~= "") and (f.vy or 0/0) < (-120) and not (f.padT and f.padT ~= 0 and f.padT ~= "") then
						self:play("jump", JS.assign({}, here, {vol = (here.vol or 0/0) * 0.6, gap = 0.1}))
					end
					if ((if f.padT ~= nil then f.padT else 0) or 0/0) > ((if s.padT ~= nil then s.padT else 0) or 0/0) then
						self:play("pad", here)
					end
					if (f.flipT or 0/0) >= 0 and not ((s.flipT or 0/0) >= 0) then
						self:play("whoosh", JS.assign({}, here, {vol = (here.vol or 0/0) * 0.5}))
					end
					if f.roll and f.roll ~= 0 and f.roll ~= "" and not (s.roll and s.roll ~= 0 and s.roll ~= "") then
						self:play("whoosh", JS.assign({}, here, {vol = (here.vol or 0/0) * 0.7}))
					end
					local slashes
					do
						local _t1 = f.slashes and JS.len(f.slashes)
						slashes = (if _t1 ~= nil then _t1 else 0)
					end
					if (slashes or 0/0) > ((if s.slashes ~= nil then s.slashes else 0) or 0/0) then
						self:play("swing", JS.assign({}, here, {gap = 0.06}))
					end
					-- the reload, step by step: the old mag out, the new one home, the bolt let go - or a shell at a time
					local w = f.gun
					local r = (if JS.truthy(w and JS.get(w, "reloading", "get_reloading")) then w.reload else -1)
					local was = (if s.gunIs == w then (if s.reloadAt ~= nil then s.reloadAt else -1) else -1)
					local shells = (w and w.def.reload) == "shells"
					if (r or 0/0) >= 0 and not shells then
						if (was or 0/0) < 0 then
							self:play("mag_out", here)
						end
						if (was or 0/0) < 0.55 and (r or 0/0) >= 0.55 then
							self:play("mag_in", here)
						end
						if (was or 0/0) < 0.82 and (r or 0/0) >= 0.82 then
							self:play("bolt", here)
						end
					end
					if (r or 0/0) >= 0 and shells and s.gunIs == w and (w.ammo or 0/0) > ((if s.ammo ~= nil then s.ammo else 0) or 0/0) then
						self:play("shell_in", here)
					end
					-- working the pump or the bolt, after a shot
					if w and w ~= 0 and w ~= "" and ((if w.acting ~= nil then w.acting else 0) or 0/0) > 0 and not (((if s.acting ~= nil then s.acting else 0) or 0/0) > 0) and s.gunIs == w then
						self:play("bolt", JS.assign({}, here, {vol = (here.vol or 0/0) * 0.9}))
					end
					if f.hook and f.hook ~= 0 and f.hook ~= "" and not (s.hook and s.hook ~= 0 and s.hook ~= "") then
						self:play("grapple", here)
					end
					if f.cloak and f.cloak ~= 0 and f.cloak ~= "" and not (s.cloak and s.cloak ~= 0 and s.cloak ~= "") then
						self:play("cloak", here)
					end
					if f.decoy and f.decoy ~= 0 and f.decoy ~= "" and not (s.decoy and s.decoy ~= 0 and s.decoy ~= "") then
						self:play("clone", here)
					end
					if f.bow and f.bow ~= 0 and f.bow ~= "" and not (s.bow and s.bow ~= 0 and s.bow ~= "") then
						self:play("charge_soft", here)
					end
					if f.mura and f.mura ~= 0 and f.mura ~= "" and not (s.mura and s.mura ~= 0 and s.mura ~= "") then
						self:play("charge_low", here)
					end
					if f.ea and f.ea ~= 0 and f.ea ~= "" and not (s.ea and s.ea ~= 0 and s.ea ~= "") then
						self:play("ea_charge", here)
					end
					if f.xc and f.xc ~= 0 and f.xc ~= "" and not (s.xc and s.xc ~= 0 and s.xc ~= "") then
						self:play("ex_charge", here)
					end
					if f.jc and f.jc ~= 0 and f.jc ~= "" and not (s.jc and s.jc ~= 0 and s.jc ~= "") then
						self:play("jc_stance", here)
					end
					if (f.jc and f.jc.phase) == "cut" and s.jcPhase ~= "cut" then
						self:play("jc_cut", JS.assign({}, here, {vol = math.max((here.vol or 0/0), 0.7)}))
					end
					if JS.truthy(f.jc and f.jc.broke) and not (s.jcBroke and s.jcBroke ~= 0 and s.jcBroke ~= "") then
						self:play("jc_break", JS.assign({}, here, {vol = math.max((here.vol or 0/0), 0.8)}))
					end
					if JS.truthy(f.jc and f.jc.shut) and not (s.jcShut and s.jcShut ~= 0 and s.jcShut ~= "") then
						self:play("jc_shut", here)
					end
					if (f.xc and f.xc.phase) == "fire" and s.xcPhase ~= "fire" then
						self:play("ex_fire", JS.assign({}, here, {vol = math.max((here.vol or 0/0), 0.8)}))
					end
					if (f.ea and f.ea.phase) == "fire" and s.eaPhase ~= "fire" then
						self:play("ea_fire", JS.assign({}, here, {vol = math.max((here.vol or 0/0), 0.8)}))
					end
					if f.blaze and f.blaze ~= 0 and f.blaze ~= "" and not (s.blaze and s.blaze ~= 0 and s.blaze ~= "") then
						self:play("flame", here)
					end
					if f.gal and f.gal ~= 0 and f.gal ~= "" and not (s.gal and s.gal ~= 0 and s.gal ~= "") then
						self:play("charge_low", here)
					end
					if f.summon and f.summon ~= 0 and f.summon ~= "" and not (s.summon and s.summon ~= 0 and s.summon ~= "") then
						self:play("summon", here)
					end
					if f.lockOn and f.lockOn ~= 0 and f.lockOn ~= "" and not (s.lockOn and s.lockOn ~= 0 and s.lockOn ~= "") then
						self:play("visor", here)
					end
					if JS.truthy(f.lockOn and f.lockOn.target) and f.lockOn.target ~= s.lockTarget then
						self:play("locked", here)
					end
					if f.barrier and f.barrier ~= 0 and f.barrier ~= "" and not (s.barrier and s.barrier ~= 0 and s.barrier ~= "") then
						self:play("shield_up", here)
					end
					if f.barrier and f.barrier ~= 0 and f.barrier ~= "" and (f.barrier.hit or 0/0) > (((if s.barrierHit ~= nil then s.barrierHit else 0) or 0/0) + 0.3 or 0/0) then
						self:play("shield_hit", JS.assign({}, here, {gap = 0.07}))
					end
					if f.card and f.card ~= 0 and f.card ~= "" and not (s.card and s.card ~= 0 and s.card ~= "") then
						self:play("card_up", here)
					end
					if JS.truthy(f.card and JS.get(f.card, "on", "get_on")) and not (s.cardOn and s.cardOn ~= 0 and s.cardOn ~= "") then
						self:play("card_" .. JS.str(f.card.kind), here)
					end
					if f.hackCast and f.hackCast ~= 0 and f.hackCast ~= "" and not (s.hackCast and s.hackCast ~= 0 and s.hackCast ~= "") then
						self:play("hack_cast", here)
					end
					if f.batCast and f.batCast ~= 0 and f.batCast ~= "" and not (s.batCast and s.batCast ~= 0 and s.batCast ~= "") then
						self:play("bats", here)
					end
					if f.wraith and f.wraith ~= 0 and f.wraith ~= "" and not (s.wraith and s.wraith ~= 0 and s.wraith ~= "") then
						self:play("charge_low", here)
					end
					if f.chidori and f.chidori ~= 0 and f.chidori ~= "" and not (s.chidori and s.chidori ~= 0 and s.chidori ~= "") then
						self:play("hack_cast", here)
					end
					if f.octo and f.octo ~= 0 and f.octo ~= "" and not (s.octo and s.octo ~= 0 and s.octo ~= "") then
						self:play("summon", here)
					end
					if f.steal and f.steal ~= 0 and f.steal ~= "" and not (s.steal and s.steal ~= 0 and s.steal ~= "") then
						self:play("hack_cast", here)
					end
					if f.phase and f.phase ~= 0 and f.phase ~= "" and not (s.phase and s.phase ~= 0 and s.phase ~= "") then
						self:play("void", here)
					end
					if f.jump and f.jump ~= 0 and f.jump ~= "" and not (s.jump and s.jump ~= 0 and s.jump ~= "") then
						self:play("dash", here)
					end
					if not (f.wraith and f.wraith ~= 0 and f.wraith ~= "") and s.wraith and s.wraith ~= 0 and s.wraith ~= "" then
						self:play("dash", here)
					end
					if f.deflect and f.deflect ~= 0 and f.deflect ~= "" and not (s.deflect and s.deflect ~= 0 and s.deflect ~= "") then
						self:play("charge_low", here)
					end
					if (f.deflect and f.deflect.phase) == "dash" and s.deflectPhase ~= "dash" then
						self:play("dash", here)
					end
					do
					local _t1 = f.deflect and f.deflect.spark
						if ((if _t1 ~= nil then _t1 else 0) or 0/0) > (((if s.spark ~= nil then s.spark else 0) or 0/0) + 0.3 or 0/0) then
							self:play("deflect", JS.assign({}, here, {gap = 0.04}))
						end
					end
					if (f.hackedT or 0/0) > (((if s.hackedT ~= nil then s.hackedT else 0) or 0/0) + 0.5 or 0/0) then
						self:play("hacked", here)
					end
					if f.sande and f.sande ~= 0 and f.sande ~= "" and not (s.sande and s.sande ~= 0 and s.sande ~= "") then
						self:play("sande_on", {vol = 1})
					end
					if not (f.sande and f.sande ~= 0 and f.sande ~= "") and s.sande and s.sande ~= 0 and s.sande ~= "" then
						self:play("sande_off", {vol = 0.9})
					end
					if f == viewer and f.skill and f.skill ~= 0 and f.skill ~= "" and ((if s.cd ~= nil then s.cd else 0) or 0/0) > 0 and not ((f.skillCD or 0/0) > 0) then
						self:play("ready", {vol = 0.7, gap = 0.3})
					end
				end
				do
					local _t49 = G.Object
					local _t50 = s
					local _t3 = not not (f.ea and f.ea ~= 0 and f.ea ~= "")
					local _t4 = f.ea and f.ea.phase
					local _t5 = not not (f.xc and f.xc ~= 0 and f.xc ~= "")
					local _t6 = f.xc and f.xc.phase
					local _t7 = not not (f.jc and f.jc ~= 0 and f.jc ~= "")
					local _t8 = f.jc and f.jc.phase
					local _t9 = not not JS.truthy(f.jc and f.jc.broke)
					local _t10 = not not JS.truthy(f.jc and f.jc.shut)
					local _t11 = not not (f.wraith and f.wraith ~= 0 and f.wraith ~= "")
					local _t12 = not not (f.chidori and f.chidori ~= 0 and f.chidori ~= "")
					local _t13 = not not (f.octo and f.octo ~= 0 and f.octo ~= "")
					local _t14 = not not (f.steal and f.steal ~= 0 and f.steal ~= "")
					local _t15 = not not (f.phase and f.phase ~= 0 and f.phase ~= "")
					local _t16 = not not (f.jump and f.jump ~= 0 and f.jump ~= "")
					local _t17 = f.alive
					local _t18 = (if f.onGround and f.onGround ~= 0 and f.onGround ~= "" and f.onGround == f.onGround then f.onGround else f.onLadder)
					local _t19 = f.vy
					local _t20 = f.padT
					local _t21 = f.flipT
					local _t22 = not not (f.roll and f.roll ~= 0 and f.roll ~= "")
					local _t2 = f.slashes and JS.len(f.slashes)
					local _t24 = (if _t2 ~= nil then _t2 else 0)
					local _t25 = f.gun
					local _t26 = (if JS.truthy(f.gun and JS.get(f.gun, "reloading", "get_reloading")) then f.gun.reload else -1)
					local _t27 = f.gun and f.gun.ammo
					local _t28 = f.gun and f.gun.acting
					local _t29 = not not (f.hook and f.hook ~= 0 and f.hook ~= "")
					local _t30 = not not (f.cloak and f.cloak ~= 0 and f.cloak ~= "")
					local _t31 = not not (f.decoy and f.decoy ~= 0 and f.decoy ~= "")
					local _t32 = not not (f.bow and f.bow ~= 0 and f.bow ~= "")
					local _t33 = not not (f.mura and f.mura ~= 0 and f.mura ~= "")
					local _t34 = not not (f.blaze and f.blaze ~= 0 and f.blaze ~= "")
					local _t35 = not not (f.gal and f.gal ~= 0 and f.gal ~= "")
					local _t36 = not not (f.summon and f.summon ~= 0 and f.summon ~= "")
					local _t37 = not not (f.lockOn and f.lockOn ~= 0 and f.lockOn ~= "")
					local _t23 = f.lockOn and f.lockOn.target
					local _t39 = (if _t23 ~= nil then _t23 else nil)
					local _t40 = not not (f.barrier and f.barrier ~= 0 and f.barrier ~= "")
					local _t38 = f.barrier and f.barrier.hit
					local _t42 = (if _t38 ~= nil then _t38 else 0)
					local _t43 = not not (f.card and f.card ~= 0 and f.card ~= "")
					local _t44 = not not JS.truthy(f.card and JS.get(f.card, "on", "get_on"))
					local _t45 = not not (f.hackCast and f.hackCast ~= 0 and f.hackCast ~= "")
					local _t46 = not not (f.batCast and f.batCast ~= 0 and f.batCast ~= "")
					local _t47 = not not (f.deflect and f.deflect ~= 0 and f.deflect ~= "")
					local _t48 = f.deflect and f.deflect.phase
					local _t41 = f.deflect and f.deflect.spark
					_t49:assign(_t50, {
						ea = _t3,
						eaPhase = _t4,
						xc = _t5,
						xcPhase = _t6,
						jc = _t7,
						jcPhase = _t8,
						jcBroke = _t9,
						jcShut = _t10,
						wraith = _t11,
						chidori = _t12,
						octo = _t13,
						steal = _t14,
						phase = _t15,
						jump = _t16,
						alive = _t17,
						ground = _t18,
						vy = _t19,
						padT = _t20,
						flipT = _t21,
						roll = _t22,
						slashes = _t24,
						gunIs = _t25,
						reloadAt = _t26,
						ammo = _t27,
						acting = _t28,
						hook = _t29,
						cloak = _t30,
						decoy = _t31,
						bow = _t32,
						mura = _t33,
						blaze = _t34,
						gal = _t35,
						summon = _t36,
						lockOn = _t37,
						lockTarget = _t39,
						barrier = _t40,
						barrierHit = _t42,
						card = _t43,
						cardOn = _t44,
						hackCast = _t45,
						batCast = _t46,
						deflect = _t47,
						deflectPhase = _t48,
						spark = (if _t41 ~= nil then _t41 else 0),
						hackedT = (if f.hackedT ~= nil then f.hackedT else 0),
						sande = not not (f.sande and f.sande ~= 0 and f.sande ~= ""),
						cd = f.skillCD,
					})
				end
			end
		end
	end
end
local function run()
	-- The game's sound, all of it made here with Web Audio, nothing to load. Guns are built as guns are heard: the crack
	-- at the front, the bang in the middle, the thump under it, the room after it, the action working - through a little
	-- grit - with a limiter over everything so a lot going on doesn't hammer. A quiet slow pad underneath for music.
	-- Volumes are kept in the browser.
	--
	-- The game doesn't call it at every turn: `watch` looks at the state of things once a frame and plays what's changed,
	-- so it comes out the same for a player alone, a host, and someone in a game on the other end of the line.
	M.KEY = "projectz.sound2"
	M.clamp01 = function(_, v) return math.max(0, math.min(1, (v or 0/0))) end
	M.rnd = function(_, a, b) return (a or 0/0) + math.random() * ((b or 0/0) - (a or 0/0)) end
	-- A gun, in layers: the crack (a split second of the very top), the bang (a burst through the middle, closing fast),
	-- the thump under it, the room answering, the action working a moment after.
	-- crack, bang: how loud, thump: Hz, tail: seconds of room; bright: how far up the bang opens.
	M.gun = function(_, _p1)
			local crack = _p1.crack
			if crack == nil then
				crack = 1
			end
			local bang = _p1.bang
			if bang == nil then
				bang = 1
			end
			local bright = _p1.bright
			if bright == nil then
				bright = 5200
			end
			local low = _p1.low
			if low == nil then
				low = 1100
			end
			local thump = _p1.thump
			if thump == nil then
				thump = 95
			end
			local kick = _p1.kick
			if kick == nil then
				kick = 1
			end
			local dur = _p1.dur
			if dur == nil then
				dur = 0.08
			end
			local tail = _p1.tail
			if tail == nil then
				tail = 0.28
			end
			local room = _p1.room
			if room == nil then
				room = 1
			end
			local mech = _p1.mech
			if mech == nil then
				mech = 1
			end
			return {
				gun = true,
				life = ((dur or 0/0) + (tail or 0/0) or 0/0) + 0.2,
				make = function(_, a, d)
				local p = M.rnd(nil, 0.96, 1.04)
				a:noise(d, {dur = 0.016, level = 1.3 * (crack or 0/0), type = "highpass", from = 3400 * (p or 0/0), to = 2600, attack = 0.0006})
				a:noise(d, {dur = dur, level = 1.15 * (bang or 0/0), from = (bright or 0/0) * (p or 0/0), to = (low or 0/0) * (p or 0/0), attack = 0.0008})
				a:noise(d, {
						dur = (dur or 0/0) * 0.6,
						level = 0.5 * (bang or 0/0),
						type = "bandpass",
						from = 1500 * (p or 0/0),
						to = 700,
						q = 0.8,
						attack = 0.001,
					})
				a:tone(d, {dur = (dur or 0/0) * 1.5, level = 1.05 * (kick or 0/0), from = (thump or 0/0) * 3 * (p or 0/0), to = (thump or 0/0) * (p or 0/0), attack = 0.001})
				a:noise(d, {at = 0.012, dur = tail, level = 0.28 * (room or 0/0), from = 2200 * (p or 0/0), to = 260, attack = 0.012})
				a:noise(d, {
						at = (tail or 0/0) * 0.3,
						dur = (tail or 0/0) * 0.9,
						level = 0.08 * (room or 0/0),
						type = "bandpass",
						from = 900,
						to = 350,
						q = 0.8,
						attack = 0.02,
					})
				if mech and mech ~= 0 and mech == mech then
					a:noise(d, {
							at = 0.035 + (dur or 0/0) * 0.4,
							dur = 0.018,
							level = 0.16 * (mech or 0/0),
							type = "bandpass",
							from = 3600 * (p or 0/0),
							q = 3,
							attack = 0.001,
						})
				end
			end,
			}
		end
	-- Metal on metal: a hard little click, ringing for a moment.
	M.clack = function(_, a, d, at, f, level, ring)
			if level == nil then
				level = 0.6
			end
			if ring == nil then
				ring = 0.03
			end
			a:noise(d, {
					at = at,
					dur = 0.012,
					level = level,
					type = "highpass",
					from = f,
					to = (f or 0/0) * 0.8,
					attack = 0.0005,
				})
			a:noise(d, {
					at = at,
					dur = 0.03,
					level = (level or 0/0) * 0.8,
					type = "bandpass",
					from = (f or 0/0) * 0.6,
					q = 2.5,
					attack = 0.0006,
				})
			a:tone(d, {
					at = at,
					dur = ring,
					level = (level or 0/0) * 0.18,
					from = (f or 0/0) * 0.9,
					to = (f or 0/0) * 0.75,
					wave = "triangle",
					attack = 0.0006,
				})
		end
	M.SOUNDS = JS.ordered({
			shot_pistol = M.gun(nil, JS.ordered({
			crack = 0.9,
			bang = 0.85,
			bright = 5000,
			low = 1300,
			thump = 130,
			kick = 0.75,
			dur = 0.06,
			tail = 0.22,
			room = 0.8,
		}, {"crack", "bang", "bright", "low", "thump", "kick", "dur", "tail", "room"})),
			shot_smg = M.gun(nil, JS.ordered({
			crack = 0.8,
			bang = 0.72,
			bright = 5600,
			low = 1500,
			thump = 150,
			kick = 0.6,
			dur = 0.045,
			tail = 0.15,
			room = 0.6,
			mech = 0.7,
		}, {"crack", "bang", "bright", "low", "thump", "kick", "dur", "tail", "room", "mech"})),
			shot_rifle = M.gun(nil, JS.ordered({
			crack = 1.05,
			bang = 1,
			bright = 6000,
			low = 1100,
			thump = 105,
			kick = 0.95,
			dur = 0.075,
			tail = 0.3,
			room = 1,
		}, {"crack", "bang", "bright", "low", "thump", "kick", "dur", "tail", "room"})),
			shot_lmg = M.gun(nil, JS.ordered({
			crack = 1,
			bang = 1.05,
			bright = 5200,
			low = 900,
			thump = 88,
			kick = 1.05,
			dur = 0.085,
			tail = 0.3,
			room = 1,
			mech = 1.1,
		}, {"crack", "bang", "bright", "low", "thump", "kick", "dur", "tail", "room", "mech"})),
			shot_shotgun = M.gun(nil, JS.ordered({
			crack = 1.1,
			bang = 1.25,
			bright = 3800,
			low = 480,
			thump = 68,
			kick = 1.3,
			dur = 0.15,
			tail = 0.5,
			room = 1.3,
			mech = 0,
		}, {"crack", "bang", "bright", "low", "thump", "kick", "dur", "tail", "room", "mech"})),
			shot_sniper = M.gun(nil, JS.ordered({
			crack = 1.35,
			bang = 1.25,
			bright = 7000,
			low = 600,
			thump = 58,
			kick = 1.4,
			dur = 0.13,
			tail = 0.85,
			room = 1.6,
			mech = 0,
		}, {"crack", "bang", "bright", "low", "thump", "kick", "dur", "tail", "room", "mech"})),
			mag_out = JS.ordered({
			life = 0.3,
			make = function(_, a, d)
			M.clack(nil, a, d, 0, 2600, 0.5)
			a:noise(d, {
					at = 0.03,
					dur = 0.09,
					level = 0.14,
					type = "bandpass",
					from = 1400,
					to = 900,
					q = 1.2,
					attack = 0.01,
				})
			M.clack(nil, a, d, 0.13, 1500, 0.22)
		end,
		}, {"life", "make"}),
			mag_in = JS.ordered({
			life = 0.3,
			make = function(_, a, d)
			a:noise(d, {
					dur = 0.05,
					level = 0.14,
					type = "bandpass",
					from = 900,
					to = 1500,
					q = 1.2,
					attack = 0.012,
				})
			M.clack(nil, a, d, 0.05, 2100, 0.72)
			a:tone(d, {at = 0.05, dur = 0.05, level = 0.26, from = 170, to = 110, attack = 0.001})
		end,
		}, {"life", "make"}),
			bolt = JS.ordered({
			life = 0.4,
			make = function(_, a, d)
			M.clack(nil, a, d, 0, 2900, 0.62)
			a:noise(d, {
					at = 0.012,
					dur = 0.07,
					level = 0.12,
					type = "bandpass",
					from = 1800,
					to = 2400,
					q = 1.5,
					attack = 0.008,
				})
			M.clack(nil, a, d, 0.1, 2200, 0.8)
			a:tone(d, {at = 0.1, dur = 0.05, level = 0.2, from = 200, to = 120, attack = 0.001})
		end,
		}, {"life", "make"}),
			shell_in = JS.ordered({
			life = 0.25,
			make = function(_, a, d)
			a:noise(d, {
					dur = 0.04,
					level = 0.1,
					type = "bandpass",
					from = 1100,
					to = 1700,
					q = 1.3,
					attack = 0.008,
				})
			M.clack(nil, a, d, 0.04, 1800, 0.5, 0.05)
		end,
		}, {"life", "make"}),
			boom = JS.ordered({
			life = 1.3,
			gun = true,
			make = function(_, a, d)
			a:noise(d, {dur = 0.03, level = 1, type = "highpass", from = 2400, attack = 0.001})
			a:tone(d, {dur = 0.65, level = 1.1, from = 150, to = 32, attack = 0.002})
			a:noise(d, {dur = 0.85, level = 0.75, from = 3200, to = 90, attack = 0.002})
		end,
		}, {"life", "gun", "make"}),
			stab = JS.ordered({
			life = 0.4,
			make = function(_, a, d)
			a:noise(d, {dur = 0.14, level = 0.32, type = "bandpass", from = 2400, to = 800, q = 1})
			a:tone(d, {dur = 0.22, level = 0.24, from = 880, to = 520, wave = "triangle"})
		end,
		}, {"life", "make"}),
			hit = JS.ordered({
			life = 0.2,
			make = function(_, a, d)
			a:noise(d, {
					dur = 0.03,
					level = 0.22,
					type = "bandpass",
					from = 1100,
					to = 500,
					q = 1.2,
					attack = 0.001,
				})
			a:tone(d, {dur = 0.05, level = 0.2, from = 190, to = 110, attack = 0.001})
		end,
		}, {"life", "make"}),
			hit_big = JS.ordered({
			life = 0.3,
			make = function(_, a, d)
			a:noise(d, {dur = 0.02, level = 0.5, type = "highpass", from = 3000, attack = 0.001})
			a:tone(d, {dur = 0.09, level = 0.26, from = 1240, to = 1040, wave = "triangle", attack = 0.001})
			a:tone(d, {dur = 0.09, level = 0.3, from = 180, to = 95, attack = 0.001})
		end,
		}, {"life", "make"}),
			down = JS.ordered({
			life = 0.8,
			make = function(_, a, d)
			a:tone(d, {dur = 0.42, level = 0.34, from = 190, to = 58})
			a:noise(d, {dur = 0.22, level = 0.14, from = 700, to = 200})
		end,
		}, {"life", "make"}),
			land = JS.ordered({
			life = 0.2,
			make = function(_, a, d)
			a:tone(d, {dur = 0.09, level = 0.26, from = 95, to = 55})
			a:noise(d, {dur = 0.06, level = 0.08, from = 500, to = 180})
		end,
		}, {"life", "make"}),
			jump = JS.ordered({
			life = 0.2,
			make = function(_, a, d)
			return a:noise(d, {
				dur = 0.11,
				level = 0.09,
				type = "bandpass",
				from = 500,
				to = 1300,
				q = 0.6,
				attack = 0.02,
			})
		end,
		}, {"life", "make"}),
			pad = JS.ordered({
			life = 0.5,
			make = function(_, a, d)
			a:tone(d, {dur = 0.3, level = 0.26, from = 180, to = 560, wave = "triangle"})
			a:noise(d, {dur = 0.22, level = 0.12, type = "bandpass", from = 700, to = 2200})
		end,
		}, {"life", "make"}),
			whoosh = JS.ordered({
			life = 0.4,
			make = function(_, a, d)
			return a:noise(d, {
				dur = 0.26,
				level = 0.16,
				type = "bandpass",
				from = 500,
				to = 1500,
				q = 0.8,
				attack = 0.07,
			})
		end,
		}, {"life", "make"}),
			swing = JS.ordered({
			life = 0.3,
			make = function(_, a, d)
			return a:noise(d, {
				dur = 0.15,
				level = 0.16,
				type = "bandpass",
				from = 700,
				to = 1700,
				q = 0.9,
				attack = 0.03,
			})
		end,
		}, {"life", "make"}),
			throw = JS.ordered({life = 0.3, make = function(_, a, d) return a:noise(d, {dur = 0.18, level = 0.13, type = "bandpass", from = 600, to = 1100, attack = 0.04}) end}, {"life", "make"}),
			ui = JS.ordered({life = 0.2, make = function(_, a, d) return a:tone(d, {dur = 0.07, level = 0.14, from = 620, to = 700, wave = "triangle"}) end}, {"life", "make"}),
			ready = JS.ordered({
			life = 0.6,
			make = function(_, a, d)
			a:tone(d, {dur = 0.18, level = 0.12, from = 660, wave = "sine"})
			a:tone(d, {at = 0.08, dur = 0.28, level = 0.12, from = 990, wave = "sine"})
		end,
		}, {"life", "make"}),
			grapple = JS.ordered({
			life = 0.3,
			make = function(_, a, d)
			a:noise(d, {dur = 0.13, level = 0.14, type = "bandpass", from = 1000, to = 2400})
			a:tone(d, {dur = 0.12, level = 0.1, from = 300, to = 620, wave = "triangle"})
		end,
		}, {"life", "make"}),
			cloak = JS.ordered({
			life = 0.7,
			make = function(_, a, d)
			a:tone(d, {dur = 0.5, level = 0.18, from = 620, to = 210})
			a:noise(d, {dur = 0.45, level = 0.08, type = "bandpass", from = 1400, to = 400, attack = 0.05})
		end,
		}, {"life", "make"}),
			clone = JS.ordered({
			life = 0.6,
			make = function(_, a, d)
			a:noise(d, {dur = 0.42, level = 0.15, from = 1200, to = 300, attack = 0.04})
			a:tone(d, {dur = 0.36, level = 0.13, from = 200, to = 300})
		end,
		}, {"life", "make"}),
			charge_soft = JS.ordered({life = 1, make = function(_, a, d) return a:tone(d, {dur = 0.8, level = 0.14, from = 280, to = 560, attack = 0.1}) end}, {"life", "make"}),
			charge_low = JS.ordered({
			life = 1.1,
			make = function(_, a, d)
			a:tone(d, {dur = 0.9, level = 0.2, from = 70, to = 150, attack = 0.15})
			a:tone(d, {dur = 0.9, level = 0.09, from = 210, to = 420, attack = 0.2, wave = "triangle"})
		end,
		}, {"life", "make"}),
			flame = JS.ordered({life = 0.8, make = function(_, a, d) return a:noise(d, {dur = 0.6, level = 0.2, from = 450, to = 1500, attack = 0.12}) end}, {"life", "make"}),
			summon = JS.ordered({
			life = 1,
			make = function(_, a, d)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 392, 0, length = 2}), JS.arr({[0] = 523, 0.1, length = 2}), (JS.arr({[0] = 659, 0.2, length = 2})), length = 3}), -1 do
				local f, at = _v[0], _v[1]
				a:tone(d, {at = at, dur = 0.6, level = 0.1, from = f, wave = "sine", attack = 0.04})
			end
		end,
		}, {"life", "make"}),
			arrow = JS.ordered({life = 0.3, make = function(_, a, d) return a:noise(d, {dur = 0.13, level = 0.12, type = "bandpass", from = 1700, to = 800, q = 1.4}) end}, {"life", "make"}),
			ea_charge = JS.ordered({
			life = 2,
			make = function(_, a, d)
			a:noise(d, {
					dur = 1.8,
					level = 0.22,
					type = "bandpass",
					from = 220,
					to = 1800,
					q = 0.9,
					attack = 0.5,
				})
			a:tone(d, {dur = 1.8, level = 0.2, from = 45, to = 120, attack = 0.4})
			a:tone(d, {
					at = 0.6,
					dur = 1.2,
					level = 0.07,
					from = 300,
					to = 900,
					wave = "triangle",
					attack = 0.3,
				})
		end,
		}, {"life", "make"}),
			ea_fire = JS.ordered({
			life = 1.8,
			make = function(_, a, d)
			a:noise(d, {dur = 0.04, level = 0.9, type = "highpass", from = 2400, attack = 0.001})
			a:tone(d, {dur = 1.1, level = 1, from = 120, to = 30, attack = 0.003})
			a:noise(d, {dur = 1.3, level = 0.55, from = 2600, to = 160, attack = 0.01})
			a:noise(d, {
					at = 0.05,
					dur = 1.1,
					level = 0.25,
					type = "bandpass",
					from = 900,
					to = 300,
					q = 0.8,
					attack = 0.05,
				})
		end,
		}, {"life", "make"}),
			ex_charge = JS.ordered({
			life = 2.2,
			make = function(_, a, d)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 262, 0, length = 2}), JS.arr({[0] = 330, 0.25, length = 2}), JS.arr({[0] = 392, 0.5, length = 2}), JS.arr({[0] = 523, 0.8, length = 2}), (JS.arr({[0] = 659, 1.1, length = 2})), length = 5}), -1 do
				local f, at = _v[0], _v[1]
				a:tone(d, {
							at = at,
							dur = 2 - (at or 0/0),
							level = 0.07,
							from = f,
							to = (f or 0/0) * 1.01,
							wave = "sine",
							attack = 0.3,
						})
			end
			a:noise(d, {
					dur = 1.9,
					level = 0.12,
					type = "bandpass",
					from = 600,
					to = 3000,
					q = 0.8,
					attack = 0.8,
				})
		end,
		}, {"life", "make"}),
			ex_fire = JS.ordered({
			life = 1.8,
			make = function(_, a, d)
			a:noise(d, {dur = 0.05, level = 0.8, type = "highpass", from = 3000, attack = 0.001})
			a:tone(d, {dur = 0.6, level = 0.25, from = 1320, to = 1180, wave = "triangle", attack = 0.002})
			a:tone(d, {dur = 1, level = 0.9, from = 140, to = 40, attack = 0.003})
			a:noise(d, {dur = 1.3, level = 0.5, from = 4000, to = 300, attack = 0.01})
		end,
		}, {"life", "make"}),
			jc_stance = JS.ordered({
			life = 0.7,
			make = function(_, a, d)
			a:tone(d, {dur = 0.5, level = 0.12, from = 90, to = 70, attack = 0.05})
			a:tone(d, {
					at = 0.1,
					dur = 0.4,
					level = 0.08,
					from = 2600,
					to = 2800,
					wave = "triangle",
					attack = 0.02,
				})
		end,
		}, {"life", "make"}),
			jc_cut = JS.ordered({
			life = 1,
			make = function(_, a, d)
			for i = 0, 11 do
				a:noise(d, {
							at = i * 0.06,
							dur = 0.05,
							level = 0.28,
							type = "highpass",
							from = 3500 + math.fmod(i, 3) * 700,
							to = 7000,
							attack = 0.003,
						})
			end
			a:tone(d, {dur = 0.8, level = 0.1, from = 160, to = 90, attack = 0.02})
		end,
		}, {"life", "make"}),
			jc_shut = JS.ordered({
			life = 0.7,
			make = function(_, a, d)
			M.clack(nil, a, d, 0, 4200, 0.75, 0.1)
			a:tone(d, {
					at = 0.01,
					dur = 0.45,
					level = 0.1,
					from = 3100,
					to = 3000,
					wave = "triangle",
					attack = 0.002,
				})
		end,
		}, {"life", "make"}),
			jc_break = JS.ordered({
			life = 1.4,
			make = function(_, a, d)
			a:noise(d, {
					at = 0.02,
					dur = 0.6,
					level = 0.4,
					type = "highpass",
					from = 5000,
					to = 2500,
					attack = 0.002,
				})
			for i = 0, 7 do
				a:tone(d, {at = 0.03 + i * 0.04, dur = 0.12, level = 0.06, from = 2400 + i * 330, wave = "triangle", attack = 0.002})
			end
			a:tone(d, {dur = 0.7, level = 0.6, from = 110, to = 35, attack = 0.003})
		end,
		}, {"life", "make"}),
			void = JS.ordered({
			life = 0.8,
			make = function(_, a, d)
			a:tone(d, {dur = 0.55, level = 0.26, from = 240, to = 60})
			a:noise(d, {dur = 0.5, level = 0.13, from = 1300, to = 200})
		end,
		}, {"life", "make"}),
			galaxy = JS.ordered({
			life = 2.2,
			make = function(_, a, d)
			a:tone(d, {dur = 2, level = 0.34, from = 90, to = 38, attack = 0.2})
			a:noise(d, {dur = 1.8, level = 0.1, type = "bandpass", from = 300, to = 1400, attack = 0.5})
		end,
		}, {"life", "make"}),
			visor = JS.ordered({
			life = 0.5,
			make = function(_, a, d)
			a:tone(d, {dur = 0.12, level = 0.1, from = 880, wave = "sine"})
			a:tone(d, {at = 0.09, dur = 0.2, level = 0.1, from = 1320, wave = "sine"})
		end,
		}, {"life", "make"}),
			locked = JS.ordered({life = 0.3, make = function(_, a, d) return a:tone(d, {dur = 0.1, level = 0.09, from = 1100, to = 1000, wave = "triangle"}) end}, {"life", "make"}),
			shield_up = JS.ordered({
			life = 0.7,
			make = function(_, a, d)
			a:tone(d, {dur = 0.5, level = 0.2, from = 200, to = 420, attack = 0.05})
			a:tone(d, {dur = 0.45, level = 0.07, from = 800, to = 1200, attack = 0.08})
			a:noise(d, {dur = 0.3, level = 0.06, type = "bandpass", from = 1000, to = 2000})
		end,
		}, {"life", "make"}),
			shield_hit = JS.ordered({
			life = 0.3,
			make = function(_, a, d)
			a:tone(d, {dur = 0.14, level = 0.16, from = 520, to = 340, wave = "triangle"})
			a:noise(d, {dur = 0.06, level = 0.06, type = "bandpass", from = 1800, q = 2})
		end,
		}, {"life", "make"}),
			shield_burst = JS.ordered({
			life = 0.9,
			make = function(_, a, d)
			a:tone(d, {dur = 0.45, level = 0.36, from = 280, to = 60})
			a:noise(d, {dur = 0.42, level = 0.24, from = 1700, to = 200})
			a:tone(d, {dur = 0.2, level = 0.08, from = 1400, to = 700, wave = "triangle"})
		end,
		}, {"life", "make"}),
			card_up = JS.ordered({
			life = 0.5,
			make = function(_, a, d)
			return a:noise(d, {
				dur = 0.2,
				level = 0.12,
				type = "bandpass",
				from = 1000,
				to = 2200,
				q = 1,
				attack = 0.03,
			})
		end,
		}, {"life", "make"}),
			card_red = JS.ordered({
			life = 0.7,
			make = function(_, a, d)
			a:noise(d, {dur = 0.4, level = 0.16, from = 500, to = 1500, attack = 0.05})
			a:tone(d, {dur = 0.35, level = 0.14, from = 220, to = 440, wave = "triangle"})
		end,
		}, {"life", "make"}),
			card_green = JS.ordered({
			life = 0.9,
			make = function(_, a, d)
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = 523, 0, length = 2}), JS.arr({[0] = 659, 0.09, length = 2}), (JS.arr({[0] = 784, 0.18, length = 2})), length = 3}), -1 do
				local f, at = _v[0], _v[1]
				a:tone(d, {at = at, dur = 0.45, level = 0.1, from = f, attack = 0.02})
			end
		end,
		}, {"life", "make"}),
			card_blue = JS.ordered({
			life = 0.6,
			make = function(_, a, d)
			a:tone(d, {dur = 0.3, level = 0.12, from = 440, to = 980, wave = "sine"})
			a:noise(d, {dur = 0.3, level = 0.1, type = "bandpass", from = 900, to = 2400, attack = 0.04})
		end,
		}, {"life", "make"}),
			card_purple = JS.ordered({
			life = 0.8,
			make = function(_, a, d)
			a:tone(d, {dur = 0.6, level = 0.15, from = 660, to = 220})
			a:tone(d, {dur = 0.6, level = 0.08, from = 990, to = 330, wave = "triangle"})
		end,
		}, {"life", "make"}),
			hack_cast = JS.ordered({
			life = 0.5,
			make = function(_, a, d)
			for i = 0, 3 do
				a:tone(d, {at = i * 0.07, dur = 0.05, level = 0.06, from = 880 + i * 220, wave = "triangle"})
			end
		end,
		}, {"life", "make"}),
			hack = JS.ordered({
			life = 0.9,
			make = function(_, a, d)
			a:tone(d, {dur = 0.5, level = 0.18, from = 700, to = 110, wave = "triangle"})
			a:noise(d, {dur = 0.45, level = 0.1, type = "bandpass", from = 2200, to = 500, q = 1.2})
		end,
		}, {"life", "make"}),
			hacked = JS.ordered({
			life = 0.6,
			make = function(_, a, d)
			for i = 0, 2 do
				a:tone(d, {at = i * 0.1, dur = 0.07, level = 0.09, from = 520 - i * 90, wave = "triangle"})
			end
		end,
		}, {"life", "make"}),
			bats = JS.ordered({
			life = 1,
			make = function(_, a, d)
			for i = 0, 9 do
				a:noise(d, {
							at = i * 0.045,
							dur = 0.05,
							level = 0.16,
							type = "bandpass",
							from = 1800 + i * 90,
							q = 2,
							attack = 0.004,
						})
			end
			a:tone(d, {dur = 0.5, level = 0.16, from = 1200, to = 2200, wave = "triangle", attack = 0.05})
		end,
		}, {"life", "make"}),
			bite = JS.ordered({
			life = 0.3,
			make = function(_, a, d)
			a:noise(d, {dur = 0.05, level = 0.2, type = "bandpass", from = 1400, q = 1.4})
			a:tone(d, {dur = 0.16, level = 0.14, from = 240, to = 520, attack = 0.01})
		end,
		}, {"life", "make"}),
			katana = JS.ordered({
			life = 0.6,
			make = function(_, a, d)
			a:noise(d, {dur = 0.32, level = 0.3, type = "highpass", from = 2800, to = 6000, attack = 0.03})
			a:tone(d, {dur = 0.4, level = 0.14, from = 2400, to = 3200, wave = "triangle", attack = 0.04})
		end,
		}, {"life", "make"}),
			deflect = JS.ordered({
			life = 0.4,
			make = function(_, a, d)
			M.clack(nil, a, d, 0, 4200, 0.7, 0.12)
			a:tone(d, {dur = 0.2, level = 0.2, from = 3200, to = 2400, wave = "triangle", attack = 0.001})
		end,
		}, {"life", "make"}),
			dash = JS.ordered({
			life = 0.5,
			make = function(_, a, d)
			a:noise(d, {
					dur = 0.26,
					level = 0.5,
					type = "bandpass",
					from = 700,
					to = 4000,
					q = 0.7,
					attack = 0.02,
				})
			a:noise(d, {at = 0.14, dur = 0.1, level = 0.3, type = "highpass", from = 3000, attack = 0.002})
		end,
		}, {"life", "make"}),
			sande_on = JS.ordered({
			life = 2.4,
			make = function(_, a, d)
			a:tone(d, {dur = 0.9, level = 0.42, from = 340, to = 42, attack = 0.01})
			a:tone(d, {dur = 0.6, level = 0.12, from = 1500, to = 220, wave = "triangle"})
			a:noise(d, {dur = 0.8, level = 0.2, type = "bandpass", from = 3000, to = 200, q = 0.8})
			for _, at in JS.nextItem, JS.arr({[0] = 0.7, 1.45, length = 2}), -1 do
				a:tone(d, {at = at, dur = 0.3, level = 0.28, from = 70, to = 42})
			end
		end,
		}, {"life", "make"}),
			sande_off = JS.ordered({
			life = 0.9,
			make = function(_, a, d)
			a:tone(d, {dur = 0.55, level = 0.26, from = 50, to = 320, attack = 0.05})
			a:noise(d, {
					dur = 0.5,
					level = 0.16,
					type = "bandpass",
					from = 240,
					to = 2600,
					q = 0.8,
					attack = 0.06,
				})
		end,
		}, {"life", "make"}),
		}, {"shot_pistol", "shot_smg", "shot_rifle", "shot_lmg", "shot_shotgun", "shot_sniper", "mag_out", "mag_in", "bolt", "shell_in", "boom", "stab", "hit", "hit_big", "down", "land", "jump", "pad", "whoosh", "swing", "throw", "ui", "ready", "grapple", "cloak", "clone", "charge_soft", "charge_low", "flame", "summon", "arrow", "ea_charge", "ea_fire", "ex_charge", "ex_fire", "jc_stance", "jc_cut", "jc_shut", "jc_break", "void", "galaxy", "visor", "locked", "shield_up", "shield_hit", "shield_burst", "card_up", "card_red", "card_green", "card_blue", "card_purple", "hack_cast", "hack", "hacked", "bats", "bite", "katana", "deflect", "dash", "sande_on", "sande_off"})
	M.sound = M.Sound.new()
end
return hoist, run
end
