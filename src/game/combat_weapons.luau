-- combat/weapons.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["combat/weapons.js"]
local M_combat_catalog = R["combat/catalog.js"]
local M_combat_customguns = R["combat/customguns.js"]
local M_combat_gunart = R["combat/gunart.js"]
local M_engine_pixel = R["engine/pixel.js"]
local function hoist()
	-- A gun from the gun editor -> a weapon def. It starts from its class, keeps
	-- the base gun's special reload if it uses one ('steps'), then takes what the
	-- editor set: what has to be worked after a shot, where shells go in, the stats.
	M.customDef = function(self, src)
		local cls = (if JS.truthy(M_combat_catalog.CLASSES[src.cls]) then src.cls else "rifle")
		local base = M.WEAPONS[src.base]
		local def = JS.assign(JS.ordered({}, {}), M_combat_catalog.CLASSES[cls].base)
		if src.reload == "steps" and JS.truthy(base and base.steps) then
			for _, k in JS.nextItem, JS.arr({[0] = "reload", "reloadTime", "keepsShells", "openAngle", "steps", "breakOpen", "handPath", "holding", "revolver", length = 9}), -1 do
				if base[k] ~= nil then
					def[k] = base[k]
				end
			end
		else
			def.reload = (if src.reload == "shells" then "shells" else "mag")
		end
		local art = (if src.art ~= nil then src.art else {})
		local k = (if art.res ~= nil then art.res else 1)
		local act = (if src.action ~= nil then src.action else "none")
		if act == "pump" then
			def.action = JS.assign(JS.ordered({}, {}), M_combat_catalog.PUMP.action, {travel = (if art.pump and art.pump ~= 0 and art.pump ~= "" then (art.pump.travel or 0/0) / (k or 0/0) else M_combat_catalog.PUMP.action.travel)})
		elseif act == "bolt" then
			def.action = JS.assign(JS.ordered({}, {}), M_combat_catalog.BOLT.action, {travel = (if art.bolt and art.bolt ~= 0 and art.bolt ~= "" then (art.bolt.travel or 0/0) / (k or 0/0) else M_combat_catalog.BOLT.action.travel)})
		elseif act == "lever" then
			def.action = JS.assign(JS.ordered({}, {}), M_combat_catalog.LEVER.action)
		else
			def.action = nil
		end
		if src.loadFrom == "top" then
			def.loadFrom = "top"
		else
			def.loadFrom = nil
		end
		def.noRack = src.rack == false or act == "bolt"
		for k, v in JS.entriesOf((if src.stats ~= nil then src.stats else {})) do
			if v ~= nil and v ~= "" then
				def[k] = v
			end
		end
		if not (def.burst and def.burst ~= 0 and def.burst ~= "") then
			def.burst = nil
		end
		if not (def.pellets and def.pellets ~= 0 and def.pellets ~= "") then
			def.pellets = nil
		end
		if def.reload == "shells" then
			if def.shellTime == nil then
				def.shellTime = 0.45
			end
		end
		return JS.assign(JS.ordered({}, {}), def, JS.ordered({key = src.key, name = (if src.name and src.name ~= 0 and src.name ~= "" and src.name == src.name then src.name else JS.S.toUpperCase(src.key)), cls = cls, art = src.key, custom = true, base = src.base}, {"key", "name", "cls", "art", "custom", "base"}))
	end

	M.Weapon = JS.class("Weapon")
	M.Weapon.ctor = function(self, def)
		self.def = def
		self.art = M_combat_gunart.GUN_ART[def.art]
		self.attach = JS.assign(JS.ordered({}, {}), (if def.defaultAttach ~= nil then def.defaultAttach else {}))
		self.ammo = JS.get(def, "magSize", "get_magSize")
		self.ammoSource = nil
		self.cooldown = 0
		self.recoil = 0
		self.climb = 0
		self.flash = 0
		self.reload = -1
		self.magless = false
		self.cycle = 0
		self.acting = 0
		self.actDelay = 0
		self.spent = false
		self.cycleT = 0
		self.heat = 0
		self.drawT = 0.3
		self.events = JS.arr({length = 0})
		self.ammo = self:get_magSize()
	end

	-- --- stats, with attachments applied ---
	M.Weapon.prototype.mod = function(self, stat)
		local k = 1
		do
			for _, a in JS.nextItem, G.Object:values(self.attach), -1 do
				do
					local _t1 = M.ATTACH_STATS[a] and M.ATTACH_STATS[a][stat]
					k = k * ((if _t1 ~= nil then _t1 else 1) or 0/0)
				end
			end
		end
		return k
	end

	M.Weapon.prototype.get_magSize = function(self) return math.floor((JS.get(self.def, "magSize", "get_magSize") or 0/0) * (self:mod("magSize") or 0/0) + 0.5) end

	M.Weapon.prototype.get_spread = function(self) return (JS.get(self.def, "spread", "get_spread") or 0/0) * (self:mod("spread") or 0/0) end

	M.Weapon.prototype.get_climbAmount = function(self) return (self.def.climb or 0/0) * (self:mod("climb") or 0/0) end

	M.Weapon.prototype.get_recoilAmount = function(self) return (self.def.recoil or 0/0) * (self:mod("recoil") or 0/0) end

	M.Weapon.prototype.get_shake = function(self) return (JS.get(self.def, "shake", "get_shake") or 0/0) * (self:mod("shake") or 0/0) end

	M.Weapon.prototype.get_damage = function(self) return (JS.get(self.def, "damage", "get_damage") or 0/0) * (self:mod("damage") or 0/0) end

	M.Weapon.prototype.get_reloadTime = function(self)
		local _t1 = JS.get(self.def, "reloadTime", "get_reloadTime")
		return ((if _t1 ~= nil then _t1 else 1) or 0/0) * (self:mod("reloadTime") or 0/0)
	end

	M.Weapon.prototype.get_lean = function(self) return self:mod("lean") end

	M.Weapon.prototype.get_suppressed = function(self)
		local _t1 = JS.get(self.def, "suppressed", "get_suppressed")
		return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else JS.get(self.attach, "muzzle", "get_muzzle") == "suppressor")
	end

	-- side rail: a flashlight and / or a laser, shining from the front of it
	M.Weapon.prototype.get_hasLight = function(self) return self.attach.side == "flashlight" or self.attach.side == "laserLight" end

	M.Weapon.prototype.get_hasLaser = function(self) return self.attach.side == "laser" or self.attach.side == "laserLight" end

	-- where the beams leave the rail device (its red laser lens / its torch lens)
	M.Weapon.prototype.get_laserEmitter = function(self)
		local s = self.art.slots.side
		return JS.ordered({x = (s.x or 0/0) + 1, y = (s.y or 0/0) + 0.5}, {"x", "y"})
	end

	M.Weapon.prototype.get_lightEmitter = function(self)
		local s = self.art.slots.side
		return JS.ordered({x = (s.x or 0/0) + 1, y = (s.y or 0/0) + (if self.attach.side == "laserLight" then 1.5 else 1)}, {"x", "y"})
	end

	M.Weapon.prototype.get_icon = function(self)
		local key = G.JSON:stringify(self.attach)
		if self._iconKey ~= key then
			self._iconKey = key
			self._icon = M_combat_gunart.gunIcon(nil, self.def.art, self.attach)
		end
		return self._icon
	end

	-- Where the bullets come out, in gun pixels (a suppressor moves it forward).
	M.Weapon.prototype.get_muzzle = function(self)
		local m = JS.get(self.art.points, "muzzle", "get_muzzle")
		return JS.ordered({x = (m.x or 0/0) + (M_combat_gunart.muzzleOffset(nil, self.attach) or 0/0), y = m.y}, {"x", "y"})
	end

	M.Weapon.prototype.get_reserve = function(self) return (if self.ammoSource and self.ammoSource ~= 0 and self.ammoSource ~= "" then self.ammoSource:count(self.def.caliber) else 0) end

	M.Weapon.prototype.canAttach = function(self, key)
		local slot = M_combat_gunart.ATTACH_ART[key] and M_combat_gunart.ATTACH_ART[key].slot
		return not not (slot and slot ~= 0 and slot ~= "") and JS.S.includes(self.def.slots, slot)
	end

	M.Weapon.prototype.get_reloading = function(self) return (self.reload or 0/0) >= 0 end

	-- The wait till it can fire again: the cooldown, or the bolt or pump being worked, whichever's longer.
	M.Weapon.prototype.get_waitLeft = function(self)
		return math.max((self.cooldown or 0/0), ((if (self.acting or 0/0) > 0 then math.max(0, (self.actDelay or 0/0)) + (self.acting or 0/0) else 0) or 0/0))
	end

	-- How far through that wait it is, 0..1, for a meter - or null for a wait too short to be worth showing
	-- (anything that fires at about the rate you can click, or a stream).
	M.Weapon.prototype.get_waitShown = function(self)
		if not ((self.waitTotal or 0/0) >= 0.2) or (self:get_waitLeft() or 0/0) <= 0 then
			return nil
		end
		return math.max(0, math.min(1, 1 - (self:get_waitLeft() or 0/0) / (self.waitTotal or 0/0)))
	end

	-- How far along the reload is, for a meter, 0..1. A shell at a time: the mag filling up (a shell's only
	-- counted in the ammo part way through its cycle, so that part's taken back off, or the meter goes on a
	-- shell ahead and back again); as many as there are to load, if that's not a full mag.
	M.Weapon.prototype.get_reloadShown = function(self)
		local t = math.max(0, (self.reload or 0/0))
		if self.def.reload ~= "shells" then
			return math.min(1, t)
		end
		local done = (if t >= 0.82 then (self.ammo or 0/0) - 1 else self.ammo)
		return math.min(1, ((done or 0/0) + t or 0/0) / math.max(1, math.min((self:get_magSize() or 0/0), ((self.ammo or 0/0) + (self:get_reserve() or 0/0) or 0/0))))
	end

	-- 0..1 through the current pump/bolt stroke, or -1.
	M.Weapon.prototype.get_actionProgress = function(self)
		return (if (self.acting or 0/0) > 0 and (self.actDelay or 0/0) <= 0 then 1 - (self.acting or 0/0) / (self.def.action.time or 0/0) else -1)
	end

	-- How far the pump/bolt is pulled back right now (px).
	M.Weapon.prototype.get_actionOffset = function(self)
		local t = self:get_actionProgress()
		if (t or 0/0) < 0 then
			return 0
		end
		return math.floor(math.sin(3.141592653589793 * math.min(1, (t or 0/0) * 1.15)) * (self.def.action.travel or 0/0) * 2 + 0.5) / 2
	end

	-- 0..1 how far the gun is still coming up after being switched to.
	M.Weapon.prototype.get_raising = function(self) return math.max(0, (self.drawT or 0/0) / 0.3) end

	M.Weapon.prototype.update = function(self, dt)
		JS.setLength(self.events, 0)
		self.cooldown = (self.cooldown or 0/0) - (dt or 0/0)
		self.flash = (self.flash or 0/0) - (dt or 0/0)
		self.cycleT = (self.cycleT or 0/0) - (dt or 0/0)
		self.drawT = (self.drawT or 0/0) - (dt or 0/0)
		self.recoil = (self.recoil or 0/0) * math.exp((-16) * (dt or 0/0))
		self.climb = (self.climb or 0/0) * math.exp((-12) * (dt or 0/0))
		self.heat = math.max(0, (self.heat or 0/0) - (dt or 0/0) * 4)
		if (self.actDelay or 0/0) > 0 then
			self.actDelay = (self.actDelay or 0/0) - (dt or 0/0)
		elseif (self.acting or 0/0) > 0 then
			local before = self:get_actionProgress()
			self.acting = (self.acting or 0/0) - (dt or 0/0)
			local after = (if (self.acting or 0/0) > 0 then self:get_actionProgress() else 1)
			if (before or 0/0) <= 0 and (after or 0/0) > 0 then
				self.events:push("actionStart")
			end
			if (before or 0/0) < 0.45 and (after or 0/0) >= 0.45 then
				self.events:push("action")
				if self.spent then
					self.events:push("eject")
				end
				self.spent = false
			end
			if (self.acting or 0/0) <= 0 and self.reloadQueued then
				self.reloadQueued = false
				self:startReload()
			end
		end
		if not self:get_reloading() then
			return
		end
		if self.def.reload == "shells" then
			self:updateShells(dt)
		elseif self.def.reload == "steps" then
			self:updateSteps(dt)
		else
			self:updateMag(dt)
		end
	end

	-- Break actions / revolvers: run down the def's timeline of steps.
	M.Weapon.prototype.updateSteps = function(self, dt)
		local before = self.reload
		local d = self.def
		self.reload = (self.reload or 0/0) + (dt or 0/0) / (self:get_reloadTime() or 0/0)
		for _, _v in JS.of(d.steps) do
			local at, name = _v[0], _v[1]
			if (before or 0/0) >= (at or 0/0) or (self.reload or 0/0) < (at or 0/0) then
				continue
			end
			local want = (if name == "loadAll" then (self:get_magSize() or 0/0) - (self.ammo or 0/0) else (if name == "load" then math.min(1, (self:get_magSize() or 0/0) - (self.ammo or 0/0)) else 0))
			if want > 0 then
				self.ammo = (self.ammo or 0/0) + ((if self.ammoSource and self.ammoSource ~= 0 and self.ammoSource ~= "" then self.ammoSource:take(d.caliber, want) else 0) or 0/0)
			end
			self.events:push(name)
		end
		local shut
		do
			local _t1 = d.breakOpen and d.breakOpen[3]
			shut = (if _t1 ~= nil then _t1 else 1)
		end
		if (before or 0/0) < (shut or 0/0) and (self.reload or 0/0) >= (shut or 0/0) then
			self.events:push("close")
		end
		if (self.reload or 0/0) >= 1 then
			self.reload = -1
		end
	end

	-- How far a break action is hinged open right now (radians).
	M.Weapon.prototype.get_openAngle = function(self)
		local o = self.def.breakOpen
		if not (o and o ~= 0 and o ~= "") or not self:get_reloading() then
			return 0
		end
		local t = self.reload
		local k = (if (t or 0/0) < (o[0] or 0/0) then 0 else (if (t or 0/0) < (o[1] or 0/0) then ((t or 0/0) - (o[0] or 0/0)) / ((o[1] or 0/0) - (o[0] or 0/0)) else (if (t or 0/0) < (o[2] or 0/0) then 1 else (if (t or 0/0) < (o[3] or 0/0) then 1 - ((t or 0/0) - (o[2] or 0/0)) / ((o[3] or 0/0) - (o[2] or 0/0)) else 0))))
		return k * k * (3 - 2 * k) * (JS.get(self.def, "openAngle", "get_openAngle") or 0/0)
	end

	-- How far a loop lever is swung down (radians).
	M.Weapon.prototype.get_leverAngle = function(self)
		local t = self:get_actionProgress()
		return (if (t or 0/0) < 0 then 0 else math.sin(3.141592653589793 * math.min(1, (t or 0/0) * 1.15)) * 0.9)
	end

	M.Weapon.prototype.updateMag = function(self, dt)
		local before = self.reload
		self.reload = (self.reload or 0/0) + (dt or 0/0) / (self:get_reloadTime() or 0/0)
		for name, at in JS.entriesOf(M.RELOAD_EVENTS) do
			if name == "rack" and self.def.noRack and self.def.noRack ~= 0 and self.def.noRack ~= "" then
				continue
			end
			if (before or 0/0) < (at or 0/0) and (self.reload or 0/0) >= (at or 0/0) then
				self.events:push(name)
			end
		end
		if (before or 0/0) < (M.RELOAD_EVENTS.magOut or 0/0) and (self.reload or 0/0) >= (M.RELOAD_EVENTS.magOut or 0/0) then
			-- out it comes - what was left in it goes back with the spare rounds (a mag's not wasted), and there's nothing to fire
			self.magless = true
			if (self.ammo or 0/0) > 0 and self.ammoSource and self.ammoSource ~= 0 and self.ammoSource ~= "" then
				self.ammoSource:give(self.def.caliber, self.ammo)
			end
			self.ammo = 0
		end
		if (before or 0/0) < (M.RELOAD_EVENTS.magIn or 0/0) and (self.reload or 0/0) >= (M.RELOAD_EVENTS.magIn or 0/0) then
			self.magless = false
			self.ammo = (self.ammo or 0/0) + ((if self.ammoSource and self.ammoSource ~= 0 and self.ammoSource ~= "" then self.ammoSource:take(self.def.caliber, (self:get_magSize() or 0/0) - (self.ammo or 0/0)) else 0) or 0/0)
		end
		if (self.reload or 0/0) >= 1 then
			self.reload = -1
			if self.def.noRack and self.def.noRack ~= 0 and self.def.noRack ~= "" then
				self:startAction()
			end
		end
	end

	M.Weapon.prototype.updateShells = function(self, dt)
		local before = self.reload
		self.reload = (self.reload or 0/0) + (dt or 0/0) / (self.def.shellTime or 0/0)
		if (before or 0/0) < 0.82 and (self.reload or 0/0) >= 0.82 then
			local got = (if self.ammoSource and self.ammoSource ~= 0 and self.ammoSource ~= "" then self.ammoSource:take(self.def.caliber, 1) else 0)
			self.ammo = (self.ammo or 0/0) + (got or 0/0)
			self.events:push("shellIn")
		end
		if (self.reload or 0/0) >= 1 then
			if (self.ammo or 0/0) < (self:get_magSize() or 0/0) and (self:get_reserve() or 0/0) > 0 then
				self.reload = (self.reload or 0/0) - 1
				self.cycle = (self.cycle or 0/0) + 1
			else
				self.reload = -1
				self:startAction()
			end
		end
	end

	M.Weapon.prototype.startAction = function(self, delay)
		if delay == nil then
			delay = 0
		end
		if not (self.def.action and self.def.action ~= 0 and self.def.action ~= "") then
			return
		end
		self.acting = self.def.action.time
		self.actDelay = delay
	end

	M.Weapon.prototype.startReload = function(self)
		if (self.acting or 0/0) > 0 then
			self.reloadQueued = true
			return false
		end
		if self:get_reloading() or (self.ammo or 0/0) >= (self:get_magSize() or 0/0) or (self:get_reserve() or 0/0) <= 0 then
			return false
		end
		self.reload = (if self.magless then 0.2 else 0)
		self.cycle = 0
		return true
	end

	M.Weapon.prototype.cancelReload = function(self) self.reload = -1 end

	-- Taking off / putting on a mag attachment empties the gun back into the inventory.
	M.Weapon.prototype.setAttachment = function(self, slot, key)
		if slot == "mag" and (self.ammo or 0/0) > 0 and self.ammoSource and self.ammoSource ~= 0 and self.ammoSource ~= "" then
			self.ammoSource:give(self.def.caliber, self.ammo)
			self.ammo = 0
		end
		if key and key ~= 0 and key ~= "" then
			JS.set(self.attach, slot, key)
		else
			self.attach[slot] = nil
		end
	end

	-- 'fired', 'empty' (dry - starts a reload if there's ammo), or null.
	M.Weapon.prototype.tryFire = function(self)
		-- a shell reload can be cut short to shoot (except mid-push), as long as there's a shell loaded
		local pushing = (self.reload or 0/0) > 0.52 and (self.reload or 0/0) < 0.82
		if self:get_reloading() and self.def.reload == "shells" and (self.ammo or 0/0) > 0 and not pushing then
			self.reload = -1
		end
		if (self.cooldown or 0/0) > 0 or self:get_reloading() or (self.acting or 0/0) > 0 or (self.drawT or 0/0) > 0 then
			return nil
		end
		if (self.ammo or 0/0) <= 0 then
			self.cooldown = 0.25
			self:startReload()
			return "empty"
		end
		self.ammo = (self.ammo or 0/0) - 1
		self.cooldown = self.def.fireInterval
		self.waitTotal = 0
		if self.def.burst and self.def.burst ~= 0 and self.def.burst ~= "" then
			-- burst guns fire a few rounds per pull, then pause
			self.burstLeft = (if (self.burstLeft or 0/0) > 0 then (self.burstLeft or 0/0) - 1 else (self.def.burst or 0/0) - 1)
			if self.burstLeft == 0 or self.ammo == 0 then
				self.burstLeft = 0
				self.cooldown = (if self.def.burstDelay ~= nil then self.def.burstDelay else 0.25)
			end
		end
		self.recoil = self:get_recoilAmount()
		self.climb = self:get_climbAmount()
		self.flash = 0.05
		self.heat = (self.heat or 0/0) + 1
		if self.def.keepsShells and self.def.keepsShells ~= 0 and self.def.keepsShells ~= "" then
			self.spentIn = ((if self.spentIn ~= nil then self.spentIn else 0) or 0/0) + 1
		end
		if self.def.action and self.def.action ~= 0 and self.def.action ~= "" then
			self.spent = true
			self:startAction(self.def.action.delay)
		else
			self.cycleT = 0.06
		end
		self.waitTotal = self:get_waitLeft()
		return "fired"
	end

	-- --- part positions ---
	M.Weapon.prototype.get_slideOffset = function(self)
		local s = self.art.slide
		if not (s and s ~= 0 and s ~= "") then
			return 0
		end
		local lockedBack = self.ammo == 0 and (not self:get_reloading() or (self.reload or 0/0) < (M.RELOAD_EVENTS.rack or 0/0))
		if lockedBack then
			return s.travel
		end
		if self:get_reloading() and (self.reload or 0/0) >= 0.8 and (self.reload or 0/0) < ((M.RELOAD_EVENTS.rack or 0/0) + 0.04 or 0/0) then
			return s.travel
		end
		return (if (self.cycleT or 0/0) > 0 then math.floor((self.cycleT or 0/0) / 0.06 * (s.travel or 0/0) * 2 + 0.5) / 2 else 0)
	end

	M.Weapon.prototype.get_boltOffset = function(self)
		local b = self.art.bolt
		if not (b and b ~= 0 and b ~= "") then
			return 0
		end
		if b.manual and b.manual ~= 0 and b.manual ~= "" then
			return self:get_actionOffset()
		end
		if self.ammo == 0 and not self:get_reloading() then
			return b.travel
		end
		return (if (self.cycleT or 0/0) > 0 then math.floor((self.cycleT or 0/0) / 0.06 * (b.travel or 0/0) * 2 + 0.5) / 2 else 0)
	end

	M.Weapon.prototype.get_handleOffset = function(self)
		if self:get_reloading() and not (self.def.noRack and self.def.noRack ~= 0 and self.def.noRack ~= "") and (self.reload or 0/0) >= 0.8 and (self.reload or 0/0) < ((M.RELOAD_EVENTS.rack or 0/0) + 0.04 or 0/0) then
			return 3
		end
		return 0
	end

	M.Weapon.prototype.get_magDrop = function(self)
		if self.def.reload ~= "mag" then
			return 0
		end
		if not self:get_reloading() then
			return (if self.magless then nil else 0)
		end
		local t = self.reload
		local magOut, magIn
		do
			magOut = M.RELOAD_EVENTS.magOut
			magIn = M.RELOAD_EVENTS.magIn
		end
		if (t or 0/0) < 0.08 then
			return 0
		end
		if (t or 0/0) < (magOut or 0/0) then
			return math.floor(((t or 0/0) - 0.08) / ((magOut or 0/0) - 0.08) * 4 + 0.5)
		end
		if (t or 0/0) < 0.58 then
			return nil
		end
		if (t or 0/0) < (magIn or 0/0) then
			return math.floor((1 - ((t or 0/0) - 0.58) / ((magIn or 0/0) - 0.58)) * 4 + 0.5)
		end
		return 0
	end

	-- The mag sprite this gun uses right now (for the one in the reloading hand / the dropped one).
	M.Weapon.prototype.get_magImg = function(self)
		local _t1 = (if self.attach.mag and self.attach.mag ~= 0 and self.attach.mag ~= "" and self.attach.mag == self.attach.mag then M_combat_gunart.ATTACH_ART[self.attach.mag].img else self.attach.mag)
		return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then _t1 else self.art.parts.mag and self.art.parts.mag.img)
	end

	-- Draw with the grip at the current transform origin, pointing along +x.
	M.Weapon.prototype.draw = function(self, ctx)
		M_combat_gunart.drawGun(nil, ctx, self.def.art, JS.ordered({
				attach = self.attach,
				bolt = self:get_boltOffset(),
				handle = self:get_handleOffset(),
				slide = self:get_slideOffset(),
				pump = (if (self.def.action and self.def.action.part) == "pump" then self:get_actionOffset() else 0),
				open = self:get_openAngle(),
				lever = (if (self.def.action and self.def.action.part) == "lever" then self:get_leverAngle() else 0),
				magDrop = self:get_magDrop(),
				trigger = (if (self.cycleT or 0/0) > 0 or (self.flash or 0/0) > 0 then 1 else 0),
			}, {"attach", "bolt", "handle", "slide", "pump", "open", "lever", "magDrop", "trigger"}))
	end

	M.Weapon.prototype.drawFlash = function(self, ctx)
		if (self.flash or 0/0) <= 0 then
			return
		end
		local grip
		do
			local _t1 = self.art.points
			grip = _t1.grip
		end
		local m = self:get_muzzle()
		local img = (if JS.truthy(self:get_suppressed()) then M.SMALL_FLASH else (if self.def.pellets and self.def.pellets ~= 0 and self.def.pellets ~= "" or (JS.get(self.def, "damage", "get_damage") or 0/0) > 100 then M.BIG_FLASH else M.FLASH))
		ctx:drawImage(img, (m.x or 0/0) - (grip.x or 0/0), (m.y or 0/0) - (grip.y or 0/0) - (img.height or 0/0) / 2)
	end
end
local function run()
	-- Every gun in the catalog, keyed by its catalog key (m9, ak47, awm...).
	M.WEAPONS = {}
	for _, _v in JS.nextItem, M_combat_catalog.CATALOG, -1 do
		local key, name, cls, over, art = _v[0], _v[1], _v[2], _v[3], _v[4]
		JS.set(M.WEAPONS, key, JS.assign(JS.ordered({}, {}), M_combat_catalog.CLASSES[cls].base, over, JS.ordered({key = key, name = name, cls = cls, art = (if JS.typeof(art) == "string" then art else key)}, {"key", "name", "cls", "art"})))
	end
	do
		for _, c in JS.nextItem, M_combat_customguns.CUSTOM_GUNS, -1 do
			do
				local _t1 = c.key
				JS.set(M.WEAPONS, _t1, M.customDef(nil, c))
			end
		end
	end
	-- Classes in display order, with their guns.
	M.WEAPON_CLASSES = G.Object:entries(M_combat_catalog.CLASSES):map(function(_, _p1)
			local cls, c = _p1[0], _p1[1]
			return JS.ordered({cls = cls, label = c.label, guns = G.Object:values(M.WEAPONS):filter(function(_, w) return w.cls == cls and not (w.skillGun and w.skillGun ~= 0 and w.skillGun ~= "") end)}, {"cls", "label", "guns"})
		end)
	-- What each attachment does to the gun's handling.
	M.ATTACH_STATS = JS.ordered({
			redDot = {spread = 0.8},
			holo = JS.ordered({spread = 0.85, climb = 0.9}, {"spread", "climb"}),
			scope = JS.ordered({spread = 0.55, lean = 1.8}, {"spread", "lean"}),
			goldScope = JS.ordered({spread = 0.55, lean = 1.8}, {"spread", "lean"}),
			suppressor = JS.ordered({damage = 0.92, shake = 0.6, flash = "small"}, {"damage", "shake", "flash"}),
			compensator = JS.ordered({climb = 0.55, recoil = 0.8}, {"climb", "recoil"}),
			vgrip = JS.ordered({spread = 0.85, climb = 0.8}, {"spread", "climb"}),
			agrip = JS.ordered({reloadTime = 0.9, climb = 0.9}, {"reloadTime", "climb"}),
			extMag = JS.ordered({magSize = 1.5, reloadTime = 1.1}, {"magSize", "reloadTime"}),
			drumMag = JS.ordered({magSize = 2.4, reloadTime = 1.35}, {"magSize", "reloadTime"}),
			heavyStock = JS.ordered({climb = 0.7, recoil = 0.8}, {"climb", "recoil"}),
			flashlight = {},
			laser = {spread = 0.8},
			laserLight = {spread = 0.85},
		}, {"redDot", "holo", "scope", "goldScope", "suppressor", "compensator", "vgrip", "agrip", "extMag", "drumMag", "heavyStock", "flashlight", "laser", "laserLight"})
	for _, def in JS.nextItem, G.Object:values(M.WEAPONS), -1 do
		local art = M_combat_gunart.GUN_ART[def.art]
		def.points = art.points
		def.slots = G.Object:keys(art.slots)
		def.shell = (if def.shellColor and def.shellColor ~= 0 and def.shellColor ~= "" then JS.ordered({w = 2, h = 1, color = def.shellColor}, {"w", "h", "color"}) else art.shell)
		def.img = M_combat_gunart.gunIcon(nil, def.art, def.defaultAttach)
	end
	M.FLASH = M_engine_pixel.spriteFromRows(nil, JS.arr({[0] = "..Y......", ".YWY..O..", "YWWWYY.O.", ".YWY..O..", "..Y......", length = 5}), JS.ordered({W = "#fffbe6", Y = "#ffd85a", O = "#ff9a3c"}, {"W", "Y", "O"}))
	M.BIG_FLASH = M_engine_pixel.spriteFromRows(nil, JS.arr({[0] = "...Y.Y......", "..YWYWY..O..", ".YWWWWWYY.O.", "YWWWWWWWWYYO", ".YWWWWWYY.O.", "..YWYWY..O..", "...Y.Y......", length = 7}), JS.ordered({W = "#fffbe6", Y = "#ffd85a", O = "#ff9a3c"}, {"W", "Y", "O"}))
	M.SMALL_FLASH = M_engine_pixel.spriteFromRows(nil, JS.arr({[0] = ".Y.", "YWY", ".Y.", length = 3}), JS.ordered({W = "#fffbe6", Y = "#ffd85a"}, {"W", "Y"}))
	-- Mag reload timeline (fraction of reloadTime).
	M.RELOAD_EVENTS = JS.ordered({magOut = 0.15, magIn = 0.64, rack = 0.88}, {"magOut", "magIn", "rack"})
	M.MAG_SLIDE = 0.08
	M.MAG_SEAT = 0.58
	M.MAG_DROP = 4
	M.MAG_RESUME = 0.2
	-- Within one shell's load cycle, when the shell goes in.
	M.SHELL_IN = 0.82
	-- Within an action cycle (pump/bolt), when the spent case flies out.
	M.ACTION_EJECT = 0.45
	M.DRAW_TIME = 0.3
	M.CYCLE_TIME = 0.06
end
return hoist, run
end
