-- engine/renderer.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["engine/renderer.js"]
local function hoist()
	-- Draws the world straight onto the screen canvas at an integer zoom.
	-- Art pixels always land on whole device pixels (crisp), but positions can
	-- move in 1/scale steps so movement and the camera stay smooth.
	M.Renderer = JS.class("Renderer")
	M.Renderer.ctor = function(self, canvas, _p2)
		if _p2 == nil then
			_p2 = {}
		end
		local viewHeight = _p2.viewHeight
		if viewHeight == nil then
			viewHeight = 270
		end
		local viewWidth = _p2.viewWidth
		if viewWidth == nil then
			viewWidth = 360
		end
		local fit = _p2.fit
		if fit == nil then
			fit = "round"
		end
		local maxDpr = _p2.maxDpr
		if maxDpr == nil then
			maxDpr = math.huge
		end
		self.canvas = canvas
		self.ctx = canvas:getContext("2d", {alpha = false})
		self.viewHeight = viewHeight
		self.viewWidth = viewWidth
		self.fit = fit
		self.zoom = 0
		self.maxDpr = maxDpr
		self.camera = {x = 0, y = 0}
		self.shake = {x = 0, y = 0}
		self.left = 0
		self.top = 0
		self.snap = function(_, v) return math.floor((v or 0/0) * (self.scale or 0/0) + 0.5) / (self.scale or 0/0) end
		self:resize()
		G.addEventListener(nil, "resize", function(_) return self:resize() end)
	end

	M.Renderer.prototype.resize = function(self)
		self.dpr = math.min((self.maxDpr or 0/0), (if G.window.devicePixelRatio and G.window.devicePixelRatio ~= 0 and G.window.devicePixelRatio == G.window.devicePixelRatio then G.window.devicePixelRatio else 1))
		self.width = math.floor((G.innerWidth or 0/0) * (self.dpr or 0/0) + 0.5)
		self.height = math.floor((G.innerHeight or 0/0) * (self.dpr or 0/0) + 0.5)
		self.canvas.width = self.width
		self.canvas.height = self.height
		self.fitScale = math.max(1, (G.Math[(if self.fit == "floor" then "floor" else "round")](G.Math, math.min((self.height or 0/0) / (self.viewHeight or 0/0), (self.width or 0/0) / (self.viewWidth or 0/0))) or 0/0))
		self:setZoom(self.zoom)
		self.vignette = nil
	end

	-- Closer in by whole steps (art pixels stay on whole device pixels), from the fit itself up to twice as close.
	M.Renderer.prototype.setZoom = function(self, steps)
		self.zoom = math.max(0, math.min((self.fitScale or 0/0), (steps or 0/0)))
		self.scale = (self.fitScale or 0/0) + (self.zoom or 0/0)
		self.viewW = (self.width or 0/0) / (self.scale or 0/0)
		self.viewH = (self.height or 0/0) / (self.scale or 0/0)
	end

	M.Renderer.prototype.kick = function(self, dx, dy)
		do
			local _t1 = self.shake
			_t1.x = (_t1.x or 0/0) + (dx or 0/0)
		end
		do
			local _t1 = self.shake
			_t1.y = (_t1.y or 0/0) + (dy or 0/0)
		end
	end

	M.Renderer.prototype.update = function(self, dt)
		local k = math.exp((-18) * (dt or 0/0))
		do
			local _t1 = self.shake
			_t1.x = (_t1.x or 0/0) * k
		end
		do
			local _t1 = self.shake
			_t1.y = (_t1.y or 0/0) * k
		end
	end

	-- CSS pixel position on screen -> world position (as of the last frame).
	M.Renderer.prototype.screenToWorld = function(self, cssX, cssY)
		return {x = (self.left or 0/0) + (cssX or 0/0) * (self.dpr or 0/0) / (self.scale or 0/0), y = (self.top or 0/0) + (cssY or 0/0) * (self.dpr or 0/0) / (self.scale or 0/0)}
	end

	M.Renderer.prototype.beginWorld = function(self)
		local s = self.scale
		self.left = ((self.camera.x or 0/0) + (self.shake.x or 0/0) or 0/0) - (self.viewW or 0/0) / 2
		self.top = ((self.camera.y or 0/0) + (self.shake.y or 0/0) or 0/0) - (self.viewH or 0/0) / 2
		local q = G.hostScroll(nil, (self.left or 0/0) * (s or 0/0), (self.top or 0/0) * (s or 0/0))
		self.ctx:setTransform(s, 0, 0, s, -(q.x or 0/0), -(q.y or 0/0))
		self.ctx.imageSmoothingEnabled = false
	end

	M.Renderer.prototype.beginScreen = function(self)
		self.ctx:setTransform(1, 0, 0, 1, 0, 0)
		self.ctx.imageSmoothingEnabled = false
	end

	M.Renderer.prototype.clear = function(self, color)
		G.hostPhase(nil, "start")
		self:beginScreen()
		self.ctx.fillStyle = color
		self.ctx:fillRect(0, 0, self.width, self.height)
	end

	M.Renderer.prototype.drawVignette = function(self)
		local ctx, w, h
		do
			ctx = self.ctx
			w = self.width
			h = self.height
		end
		if not (self.vignette and self.vignette ~= 0 and self.vignette ~= "") then
			local g = ctx:createRadialGradient((w or 0/0) / 2, (h or 0/0) / 2, math.min((w or 0/0), (h or 0/0)) * 0.35, (w or 0/0) / 2, (h or 0/0) / 2, JS.hypot((w or 0/0), (h or 0/0)) * 0.6)
			g:addColorStop(0, "rgba(10, 6, 18, 0)")
			g:addColorStop(1, "rgba(10, 6, 18, 0.55)")
			self.vignette = g
		end
		self:beginScreen()
		ctx.fillStyle = self.vignette
		ctx:fillRect(0, 0, w, h)
	end
end
local function run()

end
return hoist, run
end
