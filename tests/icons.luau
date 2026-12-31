-- icons   every skill's square on the card, as it's ready and as it waits (build/shots/icons.png)
local H = require("./harness").start({ layers = 3 })
local M, JS = H.M, H.JS
local s = H.arena.settings
s.mode, s.map, s.bots = "ffa", "lab", 1
H.arena:startMatch()
for _ = 1, 30 do M.tick(nil, 1 / 30, false) end
local l = {}
for _, k in JS.of(M.SKILL_INFO) do l[#l + 1] = string.format("%s %dx%d/%s", k.key, k.img.width, k.img.height, tostring(k.img.res or 1)) end
print(table.concat(l, "  "))
M.drawBursts = function(_, ctx)
	ctx:save(); ctx:setTransform(1, 0, 0, 1, 0, 0)
	ctx.fillStyle = "#101418"; ctx:fillRect(0, 0, 600, 320)
	local function px(_, x, y, w, h, c) ctx.fillStyle = c; ctx:fillRect(x, y, w, h) end
	local i, was = 0, M.player.usingSkill
	local cd, skill = M.player.skillCD, M.player.skill
	for _, k in JS.of(M.SKILL_INFO) do
		local f = setmetatable({ usingSkill = k.key, skillCD = if i % 3 == 1 then 3.2 else 0, charges = 1 }, { __index = M.player })
		M.skillSquare(nil, px, function() end, ctx, 1, f, 60 + i % 10 * 42, 150 + i // 10 * 30, 20)
		i += 1
	end
	ctx:restore()
end
for _ = 1, 2 do M.drawFrame(nil); H.route.finish(); H.CV.endFrame() end
H.dump("icons", H.view.paint())
H.summary()
