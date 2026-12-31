-- engine/input.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["engine/input.js"]
local function hoist()
	M.Stick = JS.class("Stick")
	M.Stick.ctor = function(self)
		self.id = nil
		self.y = 0
		self.x = 0
		self.oy = 0
		self.ox = 0
	end

	M.Stick.prototype.get_active = function(self) return self.id ~= nil end

	M.Stick.prototype.start = function(self, e)
		self.id = e.pointerId
		do
			local _t1 = e.clientX
			self.x = _t1
			self.ox = _t1
		end
		do
			local _t1 = e.clientY
			self.y = _t1
			self.oy = _t1
		end
	end

	M.Stick.prototype.move = function(self, e)
		self.x = e.clientX
		self.y = e.clientY
		-- let the base follow the thumb when it drags past the rim
		local dx = (self.x or 0/0) - (self.ox or 0/0)
		local dy = (self.y or 0/0) - (self.oy or 0/0)
		local d = JS.hypot(dx, dy)
		if d > 56 then
			self.ox = (self.x or 0/0) - dx / d * 56
			self.oy = (self.y or 0/0) - dy / d * 56
		end
	end

	-- null when not held; otherwise a direction with length 0..1
	M.Stick.prototype.vector = function(self)
		if not self:get_active() then
			return nil
		end
		local dx = (self.x or 0/0) - (self.ox or 0/0)
		local dy = (self.y or 0/0) - (self.oy or 0/0)
		local d = JS.hypot(dx, dy)
		local m = math.min(1, d / 56)
		if m < 0.18 then
			return {x = 0, y = 0}
		end
		return {x = dx / d * m, y = dy / d * m}
	end

	M.Stick.prototype.draw = function(self, ctx, dpr)
		if not self:get_active() then
			return
		end
		local r = 56 * (dpr or 0/0)
		ctx:save()
		ctx.lineWidth = 3 * (dpr or 0/0)
		ctx.fillStyle = "rgba(0, 0, 0, 0.18)"
		ctx.strokeStyle = "rgba(255, 255, 255, 0.28)"
		ctx:beginPath()
		ctx:arc((self.ox or 0/0) * (dpr or 0/0), (self.oy or 0/0) * (dpr or 0/0), r, 0, 6.283185307179586)
		ctx:fill()
		ctx:stroke()
		ctx.fillStyle = "rgba(255, 255, 255, 0.38)"
		ctx:beginPath()
		ctx:arc((self.x or 0/0) * (dpr or 0/0), (self.y or 0/0) * (dpr or 0/0), r * 0.42, 0, 6.283185307179586)
		ctx:fill()
		ctx:restore()
	end

	M.Input = JS.class("Input")
	M.Input.ctor = function(self, canvas)
		self.keys = G.Set.new()
		self.pressed = G.Set.new()
		self.wheel = 0
		self.moveStick = M.Stick.new()
		self.aimStick = M.Stick.new()
		-- mouse.active: the player has used the mouse, so it drives aiming
		self.mouse = {x = 0, y = 0, active = false, down = false}
		self.usingTouch = false
		G.addEventListener(nil, "keydown", function(_, e)
				if not e["repeat"] then
					self.pressed:add(e.code)
				end
				self.usingTouch = false
				self.keys:add(e.code)
				if M.BLOCK_DEFAULT:has(e.code) then
					e:preventDefault()
				end
			end)
		G.addEventListener(nil, "keyup", function(_, e) return self.keys:delete(e.code) end)
		G.addEventListener(nil, "blur", function(_)
				self.keys:clear()
				self.mouse.down = false
				self.aimStick.id = nil
				self.moveStick.id = nil
			end)
		canvas:addEventListener("contextmenu", function(_, e) return e:preventDefault() end)
		canvas:addEventListener("wheel", function(_, e)
				self.wheel = (self.wheel or 0/0) + math.sign((e.deltaY or 0/0))
				e:preventDefault()
			end, {passive = false})
		canvas:addEventListener("pointerdown", function(_, e)
				if e.pointerType == "mouse" then
					self:trackMouse(e)
					if e.button == 0 then
						self.mouse.down = true
						self.pressed:add("Mouse0")
					end
					if e.button == 2 then
						self.pressed:add("Mouse2")
					end
					return
				end
				if JS.truthy(self.onTouch and self.onTouch(self, e)) then
					return
				end
				self.pressed:add("Touch")
				self.mouse.active = false
				self.usingTouch = true
				if JS.truthy(self.onTap and self.onTap(self, e.clientX, e.clientY)) then
					return
				end
				local stick = (if (e.clientX or 0/0) < (G.innerWidth or 0/0) / 2 then self.moveStick else self.aimStick)
				if stick:get_active() then
					return
				end
				stick:start(e)
				canvas:setPointerCapture(e.pointerId)
			end)
		G.addEventListener(nil, "pointermove", function(_, e)
				if e.pointerType == "mouse" then
					return self:trackMouse(e)
				end
				for _, s in JS.nextItem, JS.arr({[0] = self.moveStick, self.aimStick, length = 2}), -1 do
					if s.id == e.pointerId then
						s:move(e)
					end
				end
			end)
		local release = function(_, e)
				if e.pointerType == "mouse" and e.button == 0 then
					self.mouse.down = false
					self.pressed:add("Mouse0Up")
				end
				for _, s in JS.nextItem, JS.arr({[0] = self.moveStick, self.aimStick, length = 2}), -1 do
					if s.id == e.pointerId then
						s.id = nil
					end
				end
			end
		G.addEventListener(nil, "pointerup", release)
		G.addEventListener(nil, "pointercancel", release)
	end

	M.Input.prototype.trackMouse = function(self, e)
		self.usingTouch = false
		self.mouse.x = e.clientX
		self.mouse.y = e.clientY
		self.mouse.active = true
	end

	M.Input.prototype.down = function(self, ...)
		local codes = JS.pack(...)
		return codes:some(function(_, c) return self.keys:has(c) end)
	end

	M.Input.prototype.wasPressed = function(self, ...)
		local codes = JS.pack(...)
		return codes:some(function(_, c) return self.pressed:has(c) end)
	end

	-- Call once at the end of each frame.
	M.Input.prototype.endFrame = function(self)
		self.pressed:clear()
		self.wheel = 0
	end

	-- Returns a direction with length 0..1.
	M.Input.prototype.moveVector = function(self)
		local v = self.moveStick:vector()
		if v then
			return v
		end
		local x = 0
		local y = 0
		if self:down("KeyA", "ArrowLeft") then
			x = x - 1
		end
		if self:down("KeyD", "ArrowRight") then
			x = x + 1
		end
		if self:down("KeyW", "ArrowUp") then
			y = y - 1
		end
		if self:down("KeyS", "ArrowDown") then
			y = y + 1
		end
		if x and x ~= 0 and x == x and y and y ~= 0 and y == y then
			x = x * 0.7071067811865476
			y = y * 0.7071067811865476
		end
		return {x = x, y = y}
	end

	-- Touch aim stick direction, or null when it isn't held.
	M.Input.prototype.aimVector = function(self) return self.aimStick:vector() end

	M.Input.prototype.drawSticks = function(self, ctx, dpr)
		self.moveStick:draw(ctx, dpr)
		self.aimStick:draw(ctx, dpr)
	end
end
local function run()
	-- Keyboard + mouse on desktop; two floating virtual sticks on touch screens
	-- (left half = move, right half = aim and fire).
	M.BLOCK_DEFAULT = G.Set.new(JS.arr({[0] = "ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight", "Space", "F3", "Tab", length = 7}))
	M.STICK_RADIUS = 56
	M.STICK_DEADZONE = 0.18
end
return hoist, run
end
