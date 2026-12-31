local H = require("./harness").start({ width = 640, height = 295, touch = true })
H.frames(5)
local M = H.M
local L = M.game.lights
print("map", H.arena.settings.map, "level", M.level.w, M.level.h, "lamps", L.lamps.length, "cam", M.renderer.left, M.renderer.top, M.renderer.viewW, "boost", L.boost, "dim", L.dim)
for i, t in L._light or {} do if t.on then print(i, t.x, t.y, t.w, t.h, "lamps", #t.lamps, "on", t.on) end end
H.dump("tile_light", L.c)
for i, t in L._light or {} do if t.c and i < 12 then H.dump("tile_" .. t.x .. "_" .. t.y, t.c) end end
