-- look:<name>:<skill>:<K>:<x>,<y>,<w>,<h>   the same moment as it was (one picture) and in layers, big
local name, skill, K = ...
math.randomseed(5)
local H = require("./harness").start({ layers = tonumber(K or "3") })
local A, JS, M = H.arena, H.JS, H.M
local s = A.settings
s.mode, s.map, s.bots, s.cd, s.time, s.nades = "ffa", "lab", 3, 0.25, 60, 3
if skill and skill ~= "" and skill ~= "random" then s.botskill, s.myskill = skill, skill end
A:startMatch()
local t = 0
for i = 1, 60 do
	for j = 0, 3 do M.game.fighters[j].hp = 300 end
	local p = M.player
	M.testControl = { move = if i % 20 < 10 then 1 else -1, skill = i > 40, fire = i % 9 < 5, aim = -0.6 + i * 0.01, slot = 0, cycle = 0, target = { x = p.x + 60, y = p.y - 34 } }
	for _ = 1, 3 do M.tick(nil, 1 / 30, false) end
	M.drawFrame(nil)
	H.route.finish()
	H.CV.endFrame()
end
H.dump("look_" .. name, H.view.paint())
print(string.format("sprites %d canvases %d hud redrawn %d of 60  atlases %d", H.route.stats.sprites, H.route.stats.canvases, H.route.stats.hud, #H.route.atlases))
H.summary()
