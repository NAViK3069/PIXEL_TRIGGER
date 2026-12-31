-- soak:<mode>:<map>:<skill>:<seconds>:<seed>   bots (and "you") fighting, drawn now and then
local mode, map, skill, secs, seed = ...
math.randomseed(tonumber(seed or "1") :: number)
local H = require("./harness").start()
local A, JS, G = H.arena, H.JS, H.G
local s = A.settings
s.mode, s.map, s.bots = mode or "ffa", map or "lab", 3
if skill and skill ~= "random" then s.botskill, s.myskill = skill, skill end
pcall(function() H.R["arena/sound.js"].sound:start(); H.R["arena/sound.js"].sound.vol.master = 1 end)
s.cd, s.time, s.nades = 0.25, 60, 3
local fails = {}
local function try(what, f)
	local ok, e = xpcall(f, function(e) return JS.str(e) .. "\n" .. debug.traceback() end)
	if not ok then
		local k = string.match(e, "^[^\n]*")
		if not fails[k] then fails[k] = 0; print("!! " .. what .. ": " .. string.sub(e, 1, 1400)) end
		fails[k] += 1
		H.errors += 1
	end
end
local M = H.M
try("start", function() if mode == "training" then A:startTraining() else A:startMatch() end end)
local t, n, drawT, stepT, worst = 0, 0, 0, 0, 0
while t < (tonumber(secs or "20") :: number) do
	-- "you": at the nearest, everything pressed now and then
	try("control", function()
		local p, best, bd = H.M.player, nil, 1e9
		for _, f in JS.of(A.game.fighters) do if f ~= p and f.alive then local d = math.abs(f.x - p.x) + math.abs(f.y - p.y); if d < bd then best, bd = f, d end end end
		local r = function(k) return math.random() < k end
		local c = { move = if r(0.7) and best then (if best.x > p.x then 1 else -1) else 0, up = r(0.2), down = r(0.1), jump = r(0.15), jumpHeld = r(0.5), fire = r(0.5), reload = r(0.03), sprint = r(0.4), roll = r(0.05), melee = r(0.1), meleeHeld = r(0.2), grenade = r(0.03), skill = r(0.25), pickup = r(0.1), slot = if r(0.05) then math.random(1, 3) else 0, cycle = 0, throwWeapon = r(0.01), crouch = r(0.05), drop = r(0.05) }
		if best then c.aim = math.atan2(best.y - p.y, best.x - p.x); c.target = { x = best.x, y = best.y - 14 } end
		M.testControl = c
	end)
	local t0 = os.clock()
	for _ = 1, 4 do try("tick", function() M.tick(nil, 1 / 30, false) end) end
	local t1 = os.clock()
	try("draw", function() M.drawFrame(nil) end)
	local t2 = os.clock()
	stepT += t1 - t0; drawT += t2 - t1; worst = math.max(worst, t2 - t1)
	H.CV.endFrame()
	t += 4 / 30; n += 1
end
print(string.format("state %s  tick %.2f ms  draw %.1f ms (worst %.0f)  keeping %d", tostring(M.state), stepT * 1000 / n / 4, drawT * 1000 / n, worst * 1000, H.CV.keeping()))
H.dump("soak_" .. (mode or "ffa") .. "_" .. (map or "lab") .. "_" .. (skill or "random"))
print("sounds", H.sounds)
H.summary()
