-- hands:<name>   a fighter big, standing, walking, running and in the air: in the lobby, with bare fists, a pistol, a rifle
local name = ...
math.randomseed(5)
local H = require("./harness").start({ layers = 0 })
local M, G, JS = H.M, H.G, H.JS
local W, HT, Z = 40, 44, 1
local kinds = { "lobby", "fists", "glock", "m4a1", "knife" }
local acts = { { 0 }, { 0 }, { 70 }, { 70 }, { 70 }, { 70 }, { 70 }, { 70 }, { 130 }, { 130 }, { 130 }, { 130 }, { 130 }, { 130 }, { 0, true }, { -70 }, { -70 }, { -70 } }
local cv = G.document:createElement("canvas"); cv.width, cv.height = W * #acts, HT * #kinds
local g = cv:getContext("2d")
g.fillStyle = "#3a4458"; g:fillRect(0, 0, cv.width, cv.height)
for r, k in kinds do
	local f = M:emptyHanded("", "crimson")
	if k ~= "lobby" then f.strolling = false; if k == "knife" then f:giveMelee(H.R["combat/melee.js"].MELEE[k]) elseif k ~= "fists" then f:give(k, 60); f:select(2) end; local w = f.weapon; if w then w.drawT = 0 end end
	f.facing, f.aim = 1, 0
	for c, a in acts do
		f.vx, f.onGround = a[1], not a[2]
		for _ = 1, 4 do f:animate(1 / 60) end
		f.facing = if a[1] < 0 then -1 else 1; f.aim = if a[1] < 0 then math.pi else 0
		f.x, f.y = (c - 1) * W + W / 2, r * HT - 6
		f.tilt = 0
		f:draw(g)
	end
end
H.dump("hands_" .. (name or "a"), cv)
H.summary()
