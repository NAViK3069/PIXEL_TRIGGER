math.randomseed(5)
local H = require("./harness").start({ layers = 2 })
local A, JS, M = H.arena, H.JS, H.M
A.settings.mode, A.settings.map, A.settings.bots, A.settings.time = "ffa", "lab", 3, 300
A:startMatch()
local L = M.game.level
print("level", L.back._w, L.back._h, "lights", M.game.lights.boost)
local di = getmetatable(H.app.screen:getContext("2d")).__index
local function avg(c) local b, t = H.CV.pixels(c), 0; for i = 0, buffer.len(b) - 4, 400 do t += buffer.readu8(b, i) end return t / (buffer.len(b) / 400) end
print("back avg", avg(L.back))
local fw = H.view.wall
H.view.wall = function(i, c, ...) if i == 1 and math.random() < 0.1 then print("wall avg", avg(c)) end return fw(i, c, ...) end
local fd = getmetatable(H.app.screen:getContext("2d")).__index
-- why the hud's drawn again
local S = H.route

for i = 1, 60 do M.tick(nil, 1 / 30, false); M.drawFrame(nil); S.finish(); H.CV.endFrame() end
for _, t in M.game.lights._light do if t.c then print("light", t.x, t.y, avg(t.c)) end end
for _, t in M.game.lights._haze or {} do if t.c then print("haze", t.x, t.y, avg(t.c)) end end
H.dump("dbg", H.view.paint())
print("view", S.view and S.view.ox)
