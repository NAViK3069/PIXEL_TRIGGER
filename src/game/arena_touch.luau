-- arena/touch.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/touch.js"]
local M_ui_font = R["ui/font.js"]
local M_ui_kit = R["ui/kit.js"]
local function hoist()
	-- A stick fixed in its place (it doesn't follow the thumb): how far the thumb is from its middle, and which way
	M.Stick = JS.class("Stick")
	M.Stick.ctor = function(self)
		self.id = nil
		self.y = 0
		self.x = 0
		self.oy = 0
		self.ox = 0
		self.r = 60
	end

	M.Stick.prototype.start = function(self, e, ox, oy, r)
		self.id = e.pointerId
		self.ox = ox
		self.oy = oy
		self.r = r
		self.x = e.clientX
		self.y = e.clientY
	end

	M.Stick.prototype.move = function(self, e)
		self.x = e.clientX
		self.y = e.clientY
	end

	M.Stick.prototype.get_on = function(self) return self.id ~= nil end

	M.Stick.prototype.get_vec = function(self)
		local dx = (self.x or 0/0) - (self.ox or 0/0)
		local dy = (self.y or 0/0) - (self.oy or 0/0)
		local d = JS.hypot(dx, dy)
		local m = (if self:get_on() then math.min(1, d / (self.r or 0/0)) else 0)
		return {x = (if d and d ~= 0 and d == d then dx / d * m else 0), y = (if d and d ~= 0 and d == d then dy / d * m else 0), m = m}
	end

	-- A round button: fill, and a rim p thick.
	M.disc = function(self, ctx, cx, cy, r, p, fill, rim)
		if JS.truthy(G.hostBox(nil, ctx, (cx or 0/0) - (r or 0/0), (cy or 0/0) - (r or 0/0), (r or 0/0) * 2, (r or 0/0) * 2, fill, r, rim, p)) then
			return
		end
		cx = math.floor((cx or 0/0) + 0.5)
		cy = math.floor((cy or 0/0) + 0.5)
		r = math.floor((r or 0/0) + 0.5)
		do
			local y = -(r or 0/0)
			while (y or 0/0) < (r or 0/0) do
				do
					local h = (y or 0/0) + (p or 0/0) / 2
					local w = math.floor(math.sqrt(math.max(0, (r or 0/0) * (r or 0/0) - (h or 0/0) * (h or 0/0))) / (p or 0/0) + 0.5) * (p or 0/0)
					if w <= 0 then
						y = (y or 0/0) + (p or 0/0)
						continue
					end
					if fill and fill ~= 0 and fill ~= "" then
						ctx.fillStyle = fill
						ctx:fillRect((cx or 0/0) - w, (cy or 0/0) + (y or 0/0), w * 2, p)
					end
					if rim and rim ~= 0 and rim ~= "" then
						local in2 = ((r or 0/0) - (p or 0/0)) * ((r or 0/0) - (p or 0/0)) - (h or 0/0) * (h or 0/0)
						local wi = (if in2 > 0 then math.floor(math.sqrt(in2) / (p or 0/0) + 0.5) * (p or 0/0) else 0)
						ctx.fillStyle = rim
						ctx:fillRect((cx or 0/0) - w, (cy or 0/0) + (y or 0/0), w - wi, p)
						ctx:fillRect((cx or 0/0) + wi, (cy or 0/0) + (y or 0/0), w - wi, p)
					end
				end
				y = (y or 0/0) + (p or 0/0)
			end
		end
	end

	-- words in the middle of (x, y), their capitals `cap` tall
	M.label = function(self, ctx, t, x, y, cap, color)
		if JS.truthy(G.hostText(nil, ctx, t, x, (y or 0/0) - (cap or 0/0) / 2, cap, color, "center", 2, false)) then
			return
		end
		local u = math.max(1, math.floor((cap or 0/0) / 5 + 0.5))
		M_ui_font.drawText(nil, ctx, t, math.floor((x or 0/0) - (M_ui_font.textWidth(nil, t) or 0/0) * u / 2 + 0.5), math.floor((y or 0/0) - 2.5 * u + 0.5), u, color, nil)
	end

	M.TouchControls = JS.class("TouchControls")
	M.TouchControls.ctor = function(self, input, how)
		self.input = input
		self.how = how
		self.move = M.Stick.new()
		self.aim = M.Stick.new()
		self.held = G.Map.new()
		self.tap = nil
		self.dir = {x = 1, y = 0}
		self.idle = 9
		self.wasCombat = false
		self.testFull = false
		input.touchOn = true
		input.onTouch = function(_, e) return self:down(e) end
		G.addEventListener(nil, "pointermove", function(_, e)
				if e.pointerType ~= "mouse" then
					self:moved(e)
				end
			end)
		local up = function(_, e)
				if e.pointerType ~= "mouse" then
					self:up(e)
				end
			end
		G.addEventListener(nil, "pointerup", up)
		G.addEventListener(nil, "pointercancel", up)
		G.addEventListener(nil, "blur", function(_) return self:clear() end)
	end

	-- ---------- full screen, sideways ----------
	M.TouchControls.prototype.get_full = function(self)
		return (self.testFull or (not not (G.document.fullscreenElement or G.document.webkitFullscreenElement and G.document.webkitFullscreenElement ~= 0 and G.document.webkitFullscreenElement ~= ""))) or M.standalone(nil)
	end

	M.TouchControls.prototype.get_upright = function(self) return (G.innerHeight or 0/0) > (G.innerWidth or 0/0) end

	M.TouchControls.prototype.get_blocked = function(self) return not self:get_full() or self:get_upright() end

	M.TouchControls.prototype.ask = function(self)
		local el = G.document.documentElement
		local go = el.requestFullscreen or el.webkitRequestFullscreen
		if not (go and go ~= 0 and go ~= "") or self:get_full() then
			return
		end
		do
			local _t1 = G.Promise:resolve(JS.fcall(go, el, {navigationUI = "hide"}))
			_t1["then"](_t1, function(_) return G.screen.orientation and G.screen.orientation.lock and G.screen.orientation.lock(G.screen.orientation, "landscape") end):catch(function(_)
			end)
		end
		if G.navigator.wakeLock then
			G.navigator.wakeLock:request("screen"):catch(function(_)
				end)
		end
	end

	-- ---------- the buttons ----------
	-- The two sticks in the bottom corners, each with an arc of buttons round it - the right thumb's for the fight (jump,
	-- roll, the skill, a hit), the left thumb's for the rest - and MENU and TAB in the top corner. (css px)
	M.TouchControls.prototype.layout = function(self)
		local W = G.innerWidth
		local H = G.innerHeight
		local m = 12
		local skill = self.how:skill()
		local R_ = math.max(42, math.min(72, (H or 0/0) * 0.145))
		local r = math.max(24, math.min(44, (H or 0/0) * 0.092))
		local rb = r * 1.2
		local rs = r * 0.92
		-- (clear of the phone's notch, whichever side it's on)
		local k = G.devicePixelRatio
		local inL = (G.hostSafe(nil, -1) or 0/0) / (k or 0/0)
		local inR = (G.hostSafe(nil, 1) or 0/0) / (k or 0/0)
		local mx = inL + m + R_ + 6
		local my = (H or 0/0) - m - R_ - 6
		local ax = (W or 0/0) - inR - m - R_ - 6
		local ay = my
		-- (round a stick: at an angle in degrees (0 is to the right, -90 up), in the ring next to it or the one out past
		-- that; mirrored for the left stick)
		local at = function(_, cx, cy, side, a, ring, br)
				local d = (if ring and ring ~= 0 and ring ~= "" then R_ + 3 * r + 18 else (R_ + (br or 0/0) or 0/0) + (if (br or 0/0) > r then 8 else 10))
				local t = (a or 0/0) * 3.141592653589793 / 180
				return {r = br, x = (cx or 0/0) + (side or 0/0) * math.cos(t) * (d or 0/0), y = (cy or 0/0) + math.sin(t) * (d or 0/0)}
			end
		-- the lobby: to walk, jump, and go in where you're standing
		if JS.truthy(self.how.lobby and self.how.lobby(self.how)) then
			return {
				list = JS.concat(JS.arr({[0] = {id = "jump", key = "Space", label = "JUMP", r = rb * 1.15, x = ax + R_ - rb * 1.15, y = ay + R_ - rb * 1.15}, length = 1}), (if JS.truthy(self.how.near and self.how.near(self.how)) then JS.arr({[0] = {
					id = "use",
					key = "KeyE",
					label = "OPEN",
					gold = true,
					r = rb * 1.15,
					x = ax + R_ - rb * 3.7,
					y = ay + R_ - rb * 1.15,
				}, length = 1}) else JS.arr({length = 0}))),
				ax = -999,
				ay = -999,
				mx = mx,
				my = my,
				R = R_,
			}
		end
		local list = JS.concat(JS.arr({[0] = JS.assign({}, {id = "jump", key = "Space", label = "JUMP", gold = false}, at(nil, ax, ay, 1, 180, 0, rb)), (JS.assign({}, {id = "roll", key = "ShiftLeft", label = "ROLL"}, at(nil, ax, ay, 1, 228, 0, r))), length = 2}), (if skill.has and skill.has ~= 0 and skill.has ~= "" then JS.arr({[0] = JS.assign({}, {id = "skill", key = "KeyQ", label = (if (skill.cd or 0/0) > 0 then G.String(nil, math.ceil((skill.cd or 0/0))) else "SKILL"), dim = (skill.cd or 0/0) > 0, gold = true}, at(nil, ax, ay, 1, 272, 0, r)), length = 1}) else JS.arr({length = 0})), JS.arr({[0] = JS.assign({}, {id = "hit", key = "Mouse2", label = "HIT"}, at(nil, ax, ay, 1, 222, 1, r)), JS.assign({}, {id = "reload", key = "KeyR", label = "RELOAD"}, at(nil, mx, my, 1, -90, 0, rs)), JS.assign({}, {id = "use", key = "KeyE", label = "USE"}, at(nil, mx, my, 1, -45, 0, rs)), JS.assign({}, {id = "swap", key = nil, label = "SWAP"}, at(nil, mx, my, 1, 0, 0, rs)), JS.assign({}, {id = "nade", key = "KeyF", label = "NADE"}, at(nil, mx, my, 1, -70, 1, rs)), (JS.assign({}, {id = "throw", key = "KeyG", label = "THROW"}, at(nil, mx, my, 1, -26, 1, rs))), length = 6}))
		;(JS.arr({[0] = JS.arr({[0] = "menu", "Escape", "MENU", length = 3}), (JS.arr({[0] = "tab", "Tab", "TAB", length = 3})), length = 2})):forEach(function(_, _p1, i)
				local id, key, label = _p1[0], _p1[1], _p1[2]
				return list:push({id = id, key = key, label = label, r = rs, x = (W or 0/0) - inR - m - rs - (i or 0/0) * (rs * 2 + 10), y = m + rs})
			end)
		return {list = list, ax = ax, ay = ay, mx = mx, my = my, R = R_}
	end

	M.TouchControls.prototype.buttonAt = function(self, x, y)
		local best = nil
		local bd = math.huge
		for _, b in JS.nextItem, self:layout().list, -1 do
			local d = JS.hypot((x or 0/0) - (b.x or 0/0), (y or 0/0) - (b.y or 0/0))
			if d < (b.r or 0/0) * 1.2 and d < (bd or 0/0) then
				best = b
				bd = d
			end
		end
		return best
	end

	M.TouchControls.prototype.escX = function(self) return (G.innerWidth or 0/0) - (G.hostSafe(nil, 1) or 0/0) / (G.devicePixelRatio or 0/0) - 44 end

	M.TouchControls.prototype.escAt = function(self, x, y)
		local _t1 = self.how:showEsc()
		return (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then JS.hypot((x or 0/0) - (self:escX() or 0/0), (y or 0/0) - 42) < 42 else _t1)
	end

	-- ---------- fingers ----------
	M.TouchControls.prototype.down = function(self, e)
		if e.preventDefault then
			e.preventDefault(e)
		end
		if self:get_blocked() then
			self:ask()
			return true
		end
		local I = self.input
		local x = e.clientX
		local y = e.clientY
		local lobby = self.how.lobby and self.how.lobby(self.how)
		if JS.truthy(self.how:combat()) then
			local b = self:buttonAt(x, y)
			local L0 = (if lobby and lobby ~= 0 and lobby ~= "" and not b then self:layout() else nil)
			if lobby and lobby ~= 0 and lobby ~= "" and not b and (self.move:get_on() or JS.hypot((x or 0/0) - (L0.mx or 0/0), (y or 0/0) - (L0.my or 0/0)) > (L0.R or 0/0) * 1.7) then
				return self:tapAt(e, x, y)
			end
			if b then
				self.held:set(e.pointerId, b)
				if b.id == "swap" then
					I.wheel = 1
				else
					I.keys:add(b.key)
					I.pressed:add(b.key)
				end
			else
				-- (a thumb near a stick takes it, from wherever it lands - the stick itself stays put)
				local L = self:layout()
				local near = function(_, cx, cy) return JS.hypot((x or 0/0) - (cx or 0/0), (y or 0/0) - (cy or 0/0)) < (L.R or 0/0) * 2.4 end
				if (x or 0/0) < (G.innerWidth or 0/0) / 2 then
					if not self.move:get_on() and near(nil, L.mx, L.my) then
						self.move:start(e, L.mx, L.my, L.R)
					end
				elseif not self.aim:get_on() and near(nil, L.ax, L.ay) then
					self.aim:start(e, L.ax, L.ay, L.R)
				end
			end
			return true
		end
		if self:escAt(x, y) then
			I.pressed:add("Escape")
			return true
		end
		return self:tapAt(e, x, y)
	end

	-- on a menu: the mouse
	M.TouchControls.prototype.tapAt = function(self, e, x, y)
		local I = self.input
		-- (a finger already down: a second one's ignored - unless the first's lift never came, which a dialog over the page
		-- (the room code's box) can swallow, and then it'd be every tap from then on)
		if self.tap and self.tap.id ~= e.pointerId and (G.performance:now() or 0/0) - (self.tap.at or 0/0) < 1500 then
			return true
		end
		local late = self.how:scroll()
		self.tap = {id = e.pointerId, y = y, moved = false, late = late, at = G.performance:now()}
		I.mouse.x = x
		I.mouse.y = y
		I.mouse.active = true
		I.mouse.down = true
		if not (late and late ~= 0 and late ~= "") then
			I.pressed:add("Mouse0")
		end
		return true
	end

	M.TouchControls.prototype.moved = function(self, e)
		if self.move.id == e.pointerId then
			self.move:move(e)
		end
		if self.aim.id == e.pointerId then
			self.aim:move(e)
		end
		if (self.tap and self.tap.id) == e.pointerId then
			local I = self.input
			I.mouse.x = e.clientX
			I.mouse.y = e.clientY
			if self.tap.late and self.tap.late ~= 0 and self.tap.late ~= "" then
				local n = JS.trunc(((self.tap.y or 0/0) - (e.clientY or 0/0)) / 22)
				if n and n ~= 0 and n == n then
					I.wheel = (I.wheel or 0/0) + n
					self.tap.y = (self.tap.y or 0/0) - n * 22
					self.tap.moved = true
				end
			end
		end
	end

	M.TouchControls.prototype.up = function(self, e)
		local I = self.input
		local b = self.held:get(e.pointerId)
		if b and b ~= 0 and b ~= "" then
			self.held:delete(e.pointerId)
			if b.key and b.key ~= 0 and b.key ~= "" then
				I.keys:delete(b.key)
			end
		end
		if self.move.id == e.pointerId then
			self.move.id = nil
		end
		if self.aim.id == e.pointerId then
			self.aim.id = nil
		end
		if (self.tap and self.tap.id) == e.pointerId then
			if self.tap.late and self.tap.late ~= 0 and self.tap.late ~= "" and not self.tap.moved then
				I.pressed:add("Mouse0")
			end
			I.mouse.down = false
			I.pressed:add("Mouse0Up")
			self.tap = nil
		end
	end

	M.TouchControls.prototype.clear = function(self)
		local I = self.input
		self.aim.id = nil
		self.move.id = nil
		self.held:clear()
		self.tap = nil
		for _, k in JS.nextItem, JS.arr({[0] = "KeyA", "KeyD", "KeyW", "KeyS", "Space", "ShiftLeft", "KeyQ", "Mouse2", "KeyR", "Escape", "Tab", "KeyE", "KeyG", "KeyF", length = 14}), -1 do
			I.keys:delete(k)
		end
		I.mouse.down = false
		I.touchRun = false
	end

	M.TouchControls.prototype.key = function(self, code, on)
		local I = self.input
		if on and on ~= 0 and on ~= "" and not JS.truthy(I.keys:has(code)) then
			I.keys:add(code)
			I.pressed:add(code)
		elseif not (on and on ~= 0 and on ~= "") then
			I.keys:delete(code)
		end
	end

	-- ---------- each frame, before anyone reads the keys ----------
	M.TouchControls.prototype.update = function(self, dt)
		local I = self.input
		local combat
		do
			local _t1 = self.how:combat()
			combat = (if _t1 and _t1 ~= 0 and _t1 ~= "" and _t1 == _t1 then not self:get_blocked() else _t1)
		end
		if combat ~= self.wasCombat then
			self:clear()
		end
		self.wasCombat = combat
		if not combat then
			return
		end
		local v = self.move:get_vec()
		local a = self.aim:get_vec()
		self:key("KeyA", (v.x or 0/0) < (-0.3))
		self:key("KeyD", (v.x or 0/0) > 0.3)
		self:key("KeyW", (v.y or 0/0) < (-0.62))
		self:key("KeyS", (v.y or 0/0) > 0.62)
		I.touchRun = (v.m or 0/0) > 0.92 and math.abs((v.x or 0/0)) > 0.7
		if (a.m or 0/0) > 0.2 then
			self.dir = {x = (a.x or 0/0) / (a.m or 0/0), y = (a.y or 0/0) / (a.m or 0/0)}
			self.idle = 0
		else
			self.idle = (self.idle or 0/0) + (dt or 0/0)
			local _t1 = self.idle
			if (_t1 or 0/0) > 0.7 and math.abs((v.x or 0/0)) > 0.3 then
				self.dir = {x = math.sign((v.x or 0/0)), y = 0}
			end
		end
		if JS.truthy(self.how.lobby and self.how.lobby(self.how)) then
			return
		end
		local fire = (a.m or 0/0) > 0.72
		if fire and not (I.mouse.down and I.mouse.down ~= 0 and I.mouse.down ~= "") then
			I.pressed:add("Mouse0")
		end
		if not fire and I.mouse.down and I.mouse.down ~= 0 and I.mouse.down ~= "" then
			I.pressed:add("Mouse0Up")
		end
		I.mouse.down = fire
		-- the cards fanned out: the stick leans the mouse from their middle toward one
		local pin = self.how.pin and self.how.pin(self.how)
		if pin and pin ~= 0 and pin ~= "" then
			I.mouse.active = true
			I.mouse.x = (pin.x or 0/0) + (if (a.m or 0/0) > 0.2 then (self.dir.x or 0/0) * 30 * (pin.k or 0/0) else 0)
			I.mouse.y = (pin.y or 0/0) + (if (a.m or 0/0) > 0.2 then (self.dir.y or 0/0) * 30 * (pin.k or 0/0) else 0)
			return
		end
		-- the crosshair, out along the gun: to the game, that's the mouse
		local s = self.how:aimFrom()
		I.mouse.active = true
		I.mouse.x = (s.x or 0/0) + (self.dir.x or 0/0) * 110 * (s.k or 0/0)
		I.mouse.y = (s.y or 0/0) + (self.dir.y or 0/0) * 110 * (s.k or 0/0)
	end

	-- ---------- drawing (device px) ----------
	M.TouchControls.prototype.draw = function(self, ctx, dpr)
		ctx:save()
		ctx:setTransform(1, 0, 0, 1, 0, 0)
		if self:get_blocked() then
			self:drawGate(ctx, dpr)
		elseif JS.truthy(self.how:combat()) then
			self:drawControls(ctx, dpr)
		elseif JS.truthy(self.how:showEsc()) then
			self:button(ctx, dpr, {x = self:escX(), y = 42, r = 32, label = "MENU"}, false)
		end
		ctx:restore()
	end

	M.TouchControls.prototype.button = function(self, ctx, dpr, b, on)
		local p = math.max(1, math.floor((dpr or 0/0) + 0.5))
		local R_ = (b.r or 0/0) * (dpr or 0/0)
		local x = (b.x or 0/0) * (dpr or 0/0)
		local y = (b.y or 0/0) * (dpr or 0/0)
		M.disc(nil, ctx, x, y, R_, 1.5 * p, (if on and on ~= 0 and on ~= "" then "rgba(59, 120, 255, 0.9)" else (if b.gold and b.gold ~= 0 and b.gold ~= "" then "rgba(59, 120, 255, 0.5)" else "rgba(20, 29, 62, 0.36)")), (if on and on ~= 0 and on ~= "" then "#ffffff" else (if b.gold and b.gold ~= 0 and b.gold ~= "" then "rgba(160, 196, 255, 0.95)" else "rgba(255, 255, 255, 0.6)")))
		local long = JS.len(b.label)
		if b.label == "MENU" then
			local d = R_ * 0.95
			ctx:drawImage(M_ui_kit.gearPicture(nil), x - d / 2, y - d / 2, d, d)
			return
		end
		M.label(nil, ctx, b.label, x, y, math.min(R_ * 0.36, R_ * 1.45 / math.max(2.4, (long or 0/0) * 0.84)), (if b.dim and b.dim ~= 0 and b.dim ~= "" then "rgba(255, 255, 255, 0.55)" else "#ffffff"))
	end

	M.TouchControls.prototype.drawControls = function(self, ctx, dpr)
		local list, ax, ay, mx, my, SR
		do
			local _t1 = self:layout()
			list = _t1.list
			ax = _t1.ax
			ay = _t1.ay
			mx = _t1.mx
			my = _t1.my
			SR = _t1.R
		end
		local p = math.max(1, math.floor((dpr or 0/0) + 0.5))
		local down = G.Set.new(JS.concat(self.held:values()):map(function(_, b) return b.id end))
		for _, b in JS.nextItem, list, -1 do
			self:button(ctx, dpr, b, down:has(b.id))
		end
		local stick = function(_, s, bx, by, ring, words)
				local on = JS.get(s, "on", "get_on")
				local R_ = (SR or 0/0) * (dpr or 0/0)
				local v = JS.get(s, "vec", "get_vec")
				M.disc(nil, ctx, (bx or 0/0) * (dpr or 0/0), (by or 0/0) * (dpr or 0/0), R_, 1.5 * p, "rgba(20, 29, 62, 0.22)", (if on and on ~= 0 and on ~= "" then "rgba(255, 255, 255, 0.7)" else "rgba(255, 255, 255, 0.34)"))
				if ring and ring ~= 0 and ring ~= "" then
					M.disc(nil, ctx, (bx or 0/0) * (dpr or 0/0), (by or 0/0) * (dpr or 0/0), R_ * (ring or 0/0), p, nil, (if (v.m or 0/0) > (ring or 0/0) then "rgba(255, 90, 110, 0.95)" else "rgba(255, 90, 110, 0.45)"))
				end
				M.disc(nil, ctx, ((bx or 0/0) + (v.x or 0/0) * (SR or 0/0) or 0/0) * (dpr or 0/0), ((by or 0/0) + (v.y or 0/0) * (SR or 0/0) or 0/0) * (dpr or 0/0), R_ * 0.42, p, (if on and on ~= 0 and on ~= "" then "rgba(255, 255, 255, 0.85)" else "rgba(255, 255, 255, 0.42)"), nil)
				if not (on and on ~= 0 and on ~= "") then
					M.label(nil, ctx, words, (bx or 0/0) * (dpr or 0/0), ((by or 0/0) + (SR or 0/0) * 0.7 or 0/0) * (dpr or 0/0), math.max(4 * p, R_ * 0.13), "rgba(255, 255, 255, 0.6)")
				end
			end
		stick(nil, self.move, mx, my, 0, "MOVE")
		if (ax or 0/0) > 0 then
			stick(nil, self.aim, ax, ay, 0.72, "AIM - FIRE")
		end
	end

	M.TouchControls.prototype.drawGate = function(self, ctx, dpr)
		local W = ctx.canvas.width
		local H = ctx.canvas.height
		local u = math.max(1, math.floor(math.min((W or 0/0), (H or 0/0)) / 170 + 0.5))
		ctx.fillStyle = "#0b100f"
		ctx:fillRect(0, 0, W, H)
		local line = function(_, t, y, size, col)
				local s = size
				while (s or 0/0) > 1 and (M_ui_font.textWidth(nil, t) or 0/0) * (s or 0/0) > (W or 0/0) * 0.92 do
					s = (s or 0/0) - 1
				end
				M_ui_font.drawText(nil, ctx, t, math.floor((W or 0/0) / 2 - (M_ui_font.textWidth(nil, t) or 0/0) * (s or 0/0) / 2 + 0.5), math.floor((y or 0/0) + 0.5), s, col)
			end
		local mid = (H or 0/0) * 0.5
		line(nil, "PIXEL TRIGGER", mid - 34 * u, 4 * u, "#ffd25a")
		if self:get_full() then
			line(nil, "TURN YOUR PHONE SIDEWAYS", mid, 2 * u, "#eef2e2")
			line(nil, "THE GAME ONLY PLAYS IN LANDSCAPE", mid + 16 * u, u, "#9aa89f")
		elseif M.canAsk(nil) then
			local tw = 66 * u
			local th = 20 * u
			local tx = math.floor((W or 0/0) / 2 - tw / 2 + 0.5)
			local ty = math.floor(mid - 4 * u + 0.5)
			ctx.fillStyle = "rgba(255, 210, 90, 0.16)"
			ctx:fillRect(tx, ty, tw, th)
			ctx.fillStyle = "#ffd25a"
			for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = tx, ty, tw, u, length = 4}), JS.arr({[0] = tx, ty + th - u, tw, u, length = 4}), JS.arr({[0] = tx, ty, u, th, length = 4}), (JS.arr({[0] = tx + tw - u, ty, u, th, length = 4})), length = 4}), -1 do
				local x, y, w, h = _v[0], _v[1], _v[2], _v[3]
				ctx:fillRect(x, y, w, h)
			end
			line(nil, "TAP TO PLAY", ty + 7 * u, u, "#ffffff")
			line(nil, "THE GAME ONLY PLAYS FULL SCREEN", ty + th + 10 * u, u, "#9aa89f")
		else
			line(nil, "THE GAME ONLY PLAYS FULL SCREEN", mid - 6 * u, u, "#eef2e2")
			line(nil, "TAP SHARE, THEN ADD TO HOME SCREEN", mid + 8 * u, u, "#9aa89f")
			line(nil, "THEN OPEN IT FROM THE NEW ICON", mid + 18 * u, u, "#9aa89f")
		end
	end
end
local function run()
	M.standalone = function(_)
			return (G.matchMedia(nil, "(display-mode: fullscreen)").matches or G.matchMedia(nil, "(display-mode: standalone)").matches) or G.navigator.standalone == true
		end
	M.canAsk = function(_)
			return not not (G.document.documentElement.requestFullscreen or G.document.documentElement.webkitRequestFullscreen and G.document.documentElement.webkitRequestFullscreen ~= 0 and G.document.documentElement.webkitRequestFullscreen ~= "")
		end
	-- A phone or tablet: touch is what it's mainly driven by (a laptop with a touch screen still has its mouse).
	M.isPhone = (G.navigator.maxTouchPoints or 0/0) > 0 and (G.matchMedia(nil, "(pointer: coarse)").matches or JS.regex("/Android|iPhone|iPad|Mobile/i"):test(G.navigator.userAgent))
	M.WALK_AT = 0.3
	M.UP_AT = 0.62
	M.RUN_AT = 0.92
	M.AIM_AT = 0.2
	M.FIRE_AT = 0.72
	M.AIM_REACH = 110
	M.FACE_AFTER = 0.7
	M.DRAG_ROW = 22
end
return hoist, run
end
