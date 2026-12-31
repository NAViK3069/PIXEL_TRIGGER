-- cmp:<skill>:<orig|made>:<frames>:<frame to see>,...   the same fight, drawn as the original draws it (one picture, everything worked out live) or
-- as Roblox gets it (layers, effects made beforehand): what's in every 4 x 4 of every frame, for build/cmp.py to hold against each other
-- (a fifth word, "still": nobody moves about, 60 to the second, from when they start - for what flickers: build/flick.py)
local skill, how, frames, see, still = ...
local DT = if still then 1 / 60 else 1 / 30
if see == "0" then see = nil end
local orig = how == "orig" or how == "orig2"
math.randomseed(5)
local fine = how == "orig2" or how == "made2"
local H = require("./harness").start({ layers = if orig then nil elseif fine then 2 else 1, live = orig, width = if how == "orig2" then 1000 else 500, height = if how == "orig2" then 580 else 290 })
local A, JS, M, CV = H.arena, H.JS, H.M, H.CV
local s = A.settings
s.mode, s.map, s.bots, s.cd, s.time, s.nades = "ffa", "lab", 3, 0.25, 60, 3
s.botskill, s.myskill = skill, skill
A:startMatch()
local T = 0
JS.clock = function() return T end
local wanted = {}
for w in string.gmatch(see or "", "%d+") do wanted[tonumber(w)] = true end
local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local ch = {}
for i = 0, 4095 do ch[i] = string.sub(abc, i // 64 + 1, i // 64 + 1) .. string.sub(abc, i % 64 + 1, i % 64 + 1) end
if not orig then JS.flips.prepare({ skill }, false); JS.flips.all = false end
for i = 1, tonumber(frames or "100") do
	math.randomseed(5000 + i)
	for j = 0, M.game.fighters.length - 1 do local f = M.game.fighters[j]; if f and f.hp then f.hp = math.max(f.hp, 200) end end
	local p = M.player
	M.testControl = { move = if i % 40 < 20 then 1 else -1, skill = i > 20 and i % 6 == 0, fire = i % 18 < 5, aim = -0.6 + i * 0.012, slot = 0, cycle = 0, target = { x = p.x + 60, y = p.y - 34 } }
	if still then M.testControl = { move = 0, skill = i > 20 and (i - 20) % 45 < 8, fire = false, aim = -0.3, slot = 0, cycle = 0, target = { x = p.x + 60, y = p.y - 34 } } end
	local steps = if i <= 20 then 6 else 1
	for _ = 1, steps do T += DT; M.tick(nil, DT, false) end
	math.randomseed(9000 + i)
	if see and i < 20 then CV.endFrame() continue end      -- (nobody looking yet)
	M.drawFrame(nil)
	if H.route then H.route.finish() end
	local c = if H.view then (if see and not wanted[i] then nil else H.view.paint()) else H.app.screen
	CV.endFrame()
	if JS.flips then JS.flips.endFrame() end
	if i > 20 and not see then
		local b, W, Hh = CV.pixels(c), c._w, c._h
		local out = {}
		for y = 0, Hh - 4, 4 do for x = 0, W - 4, 4 do
			local r, g, bl = 0, 0, 0
			for j = 0, 3 do for k = 0, 3 do
				local v = buffer.readu32(b, ((y + j) * W + x + k) * 4)
				r += v % 256; g += v // 256 % 256; bl += v // 65536 % 256
			end end
			out[#out + 1] = ch[r // 128 * 32 + g // 128]
			out[#out + 1] = ch[bl // 128 * 32]
		end end
		print("@@F " .. i .. " " .. W // 4 .. " " .. Hh // 4 .. " " .. table.concat(out))
	end
	if wanted[i] then H.dump("cmp_" .. skill .. "_" .. how .. "_" .. i, c) end
end
H.summary()
