-- engine/pixel.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["engine/pixel.js"]
local function hoist()
	-- Small helpers for building pixel art at runtime.
	M.makeCanvas = function(self, w, h)
		local c = G.document:createElement("canvas")
		c.width = w
		c.height = h
		local g = c:getContext("2d")
		g.imageSmoothingEnabled = false
		return JS.arr({[0] = c, g, length = 2})
	end

	M.rect = function(self, g, color, x, y, w, h)
		g.fillStyle = color
		g:fillRect(x, y, w, h)
	end

	-- Builds a sprite from rows of characters; each character maps to a colour
	-- in `palette` (characters not in the palette are transparent). `frame`
	-- optionally places the rows at (x, y) inside a w x h canvas.
	M.spriteFromRows = function(self, rows, palette, frame)
		if frame == nil then
			frame = {}
		end
		local w = (if frame.w ~= nil then frame.w else G.Math:max(JS.unpack(rows:map(function(_, r) return JS.len(r) end))))
		local h
		do
			local _t1 = JS.get(frame, "h", "get_h")
			h = (if _t1 ~= nil then _t1 else JS.len(rows))
		end
		local c, g
		do
			local _t1 = M.makeCanvas(nil, w, h)
			c = _t1[0]
			g = _t1[1]
		end
		M.paintRows(nil, g, rows, palette, (if frame.x ~= nil then frame.x else 0), (if frame.y ~= nil then frame.y else 0))
		return c
	end

	M.paintRows = function(self, g, rows, palette, ox, oy)
		if ox == nil then
			ox = 0
		end
		if oy == nil then
			oy = 0
		end
		rows:forEach(function(_, row, y)
				JS.concat(row):forEach(function(_, ch, x)
						if palette[ch] and palette[ch] ~= 0 and palette[ch] ~= "" then
							M.rect(nil, g, palette[ch], (ox or 0/0) + (x or 0/0), (oy or 0/0) + (y or 0/0), 1, 1)
						end
					end)
			end)
	end

	-- Solid-colour silhouette of an image (hit flashes).
	M.silhouette = function(self, img, color)
		local c, g
		do
			local _t1 = M.makeCanvas(nil, img.width, img.height)
			c = _t1[0]
			g = _t1[1]
		end
		g:drawImage(img, 0, 0)
		g.globalCompositeOperation = "source-in"
		M.rect(nil, g, color, 0, 0, img.width, img.height)
		return c
	end

	-- Hard-edged pixel ellipse, used for drop shadows.
	M.makeShadow = function(self, w, h, color)
		if color == nil then
			color = "rgba(14, 10, 24, 0.38)"
		end
		local c, g
		do
			local _t1 = M.makeCanvas(nil, w, h)
			c = _t1[0]
			g = _t1[1]
		end
		g.fillStyle = color
		local rx = (w or 0/0) / 2
		local ry = (h or 0/0) / 2
		for y = 0, (h or 0/0) - 1e-9 do
			for x = 0, (w or 0/0) - 1e-9 do
				local nx = (x + 0.5 - rx) / rx
				local ny = (y + 0.5 - ry) / ry
				if nx * nx + ny * ny <= 1 then
					g:fillRect(x, y, 1, 1)
				end
			end
		end
		return c
	end

	M.loadImage = function(self, src) return G.hostImage(nil, src) end

	M.loadImages = function(self, map)
		return JS.async(function()
			local out = {}
			local _ = JS.await(G.Promise:all(G.Object:entries(map):map(function(_, _p1)
					local key, src = _p1[0], _p1[1]
					return JS.async(function()
						out[key] = JS.await(M.loadImage(nil, src))
					end)
				end)))
			return out
		end)
	end
end
local function run()

end
return hoist, run
end
