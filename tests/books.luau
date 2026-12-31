-- books:<skill>   a match with everyone using it: the names of the effects it had made (tools/books.js puts them together)
local skill = ...
math.randomseed(11)
local H = require("./harness").start({ layers = 1 })
local A, JS, M = H.arena, H.JS, H.M
local s = A.settings
s.mode, s.map, s.bots, s.cd, s.time, s.nades = "ffa", "lab", 5, 0.25, 60, 3
s.botskill, s.myskill = skill, skill
A:startMatch()
local seen = {}
for i = 1, 700 do
	for j = 0, 5 do local f = M.game.fighters[j]; if f then f.hp = 300 end end
	local p, best, bd = M.player, nil, 1e9
	for _, o in JS.of(M.game.fighters) do if o ~= p and o.alive then local d = math.abs(o.x - p.x) + math.abs(o.y - p.y); if d < bd then best, bd = o, d end end end
	local function r(k) return math.random() < k end
	M.testControl = { move = if best and r(0.7) then (if best.x > p.x then 1 else -1) else 0, up = r(0.2), down = r(0.1), jump = r(0.1), jumpHeld = r(0.5), fire = r(0.5), sprint = r(0.4), roll = r(0.04), melee = r(0.1), skill = r(0.2), slot = 0, cycle = 0, aim = best and math.atan2(best.y - p.y, best.x - p.x) or 0, target = best and { x = best.x, y = best.y - 14 } or nil }
	for _ = 1, 2 do M.tick(nil, 1 / 30, false) end
	for _, e in JS.of(M.game.fx.sheet.list) do local k = JS.flips.nameOf(e); if k then seen[k] = true end end
	if i % 3 == 0 then M.drawWorld(nil) end
	H.CV.endFrame()
end
for k, b in JS.flips.books do if b then seen[k] = true end end
local l = {}
for k in seen do l[#l + 1] = k end
table.sort(l)
for _, k in l do print("@@BOOK " .. k) end
H.summary()
