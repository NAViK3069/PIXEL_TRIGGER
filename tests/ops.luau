-- ops:<skill>:<bots>   what's drawn on the screen a frame, by kind (averages, and the most in a frame), and off it
local skill, bots, map = ...
math.randomseed(3)
local H = require("./harness").start()
local A, JS, M = H.arena, H.JS, H.M
local s = A.settings
s.mode, s.map, s.bots, s.cd, s.time, s.nades = "ffa", map or "lab", tonumber(bots or "7"), 0.25, 60, 3
if skill and skill ~= "random" then s.botskill, s.myskill = skill, skill end
A:startMatch()
local screen = H.app.screen
local Ctx = getmetatable(screen:getContext("2d")).__index
local cur, sum, most, hud = {}, {}, {}, false
local srcs, area = {}, {}
local function add(k, n) cur[k] = (cur[k] or 0) + (n or 1) end
local live = false
for _, k in { "fillRect", "drawImage", "fill", "stroke" } do
	local f = Ctx[k]
	Ctx[k] = function(self, a, ...)
		if live then
			local on = self.canvas == screen
			local kind = k
			if k == "drawImage" then
				local w, h = select(3, ...), select(4, ...)
				kind ..= if self._b ~= 0 or self._c ~= 0 then " turned" elseif self._a == 1 and self._d == 1 then " plain" else " flipped/scaled"
				if self.filter ~= "none" then kind ..= " FILTER" end
				if on then srcs[a] = (srcs[a] or 0) + 1 end
			elseif type(if k == "stroke" then self.strokeStyle else self.fillStyle) == "table" then kind ..= " GRADIENT" end
			if self._clip then kind ..= " CLIP" end
			add((if not on then "off: " elseif hud then "hud: " else "world: ") .. kind .. " " .. self.globalCompositeOperation)
		end
		return f(self, a, ...)
	end
end
local dh = M.drawHud
local n = 0
for i = 1, 140 do
	for j = 0, 7 do local f = M.game.fighters[j]; if f then f.hp = 300 end end
	local p = M.player
	M.testControl = { move = if math.random() < 0.5 then 1 else -1, skill = math.random() < 0.3, fire = math.random() < 0.5, aim = math.random() * 6, slot = 0, cycle = 0, target = { x = p.x + 60, y = p.y - 14 } }
	for _ = 1, 3 do M.tick(nil, 1 / 30, false) end
	cur = {}
	live = i > 20
	hud = false
	M.drawWorld(nil)
	hud = true
	M.drawHud(nil)
	live = false
	H.CV.endFrame()
	if i > 20 then n += 1; for k, v in cur do sum[k] = (sum[k] or 0) + v; most[k] = math.max(most[k] or 0, v) end end
end
local l, u = {}, 0
for k in sum do l[#l + 1] = k end
table.sort(l, function(a, b) return sum[a] > sum[b] end)
for _ in srcs do u += 1 end
print("different images on the screen: " .. u)
for i = 1, math.min(26, #l) do print(string.format("%7.1f  most %5d  %s", sum[l[i]] / n, most[l[i]], l[i])) end
H.summary()
