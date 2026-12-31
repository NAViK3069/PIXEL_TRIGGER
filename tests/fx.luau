-- fx:<name>:<live|made>:<time>   the effects that are turned and stretched (flipkinds.luau), side by side: as the game
-- draws them itself (live) or as they're made beforehand
local name, how, at = ...
math.randomseed(5)
local H = require("./harness").start({ layers = 2, live = how == "live" })
local A, JS, M, R = H.arena, H.JS, H.M, H.app and H.app.R or H.R
local s = A.settings
s.mode, s.map, s.bots, s.time, s.nades = "ffa", "lab", 1, 60, 3
A:startMatch()
for _ = 1, 30 do M.tick(nil, 1 / 30, false) end
local t0 = tonumber(at or "0.4")
local pts = {}
for i = 0, 40 do pts[i] = { x = 175 - i * 7 + (if i > 12 then (i - 12) * 2 else 0), y = 40 + (if i > 12 then (i - 12) * 5 else 0) } end
pts.length = 41
local none = JS.arr({ length = 0 })
M.drawBursts = function(_, ctx)
	ctx:save(); ctx:setTransform(1, 0, 0, 1, 0, 0)
	ctx.fillStyle = "#101418"; ctx:fillRect(0, 0, 600, 320)
	R["arena/eafx.js"].drawEaBeam(nil, ctx, 20, 285, -0.12, 300, 1, t0, 3)
	JS.CV = H.CV
	R["arena/dragonfx.js"].drawDragon(nil, ctx, 200, 40, 0.1, JS.arr(pts), t0, 1, 3)
	R["arena/skillfx.js"].drawChidoriStab(nil, ctx, 290, 60, 0.7, t0, t0, 3)
	M.voidBeam(nil, ctx, 20, 170, 150, 200, 1)
	R["arena/void.js"].drawVoidHole(nil, ctx, ctx, 150, 200, 16, t0, 3, nil)
	R["arena/void.js"].drawBolts(nil, ctx, 150, 200, 16, 8, t0, 30)
	R["arena/flame.js"].drawFireBurst(nil, ctx, 440, 100, t0, t0, 3, 84)
	R["arena/skillfx.js"].drawShieldBubble(nil, ctx, 380, 230, 0.7, 0.3, 2, 2, t0)
	R["arena/skillfx.js"].drawHackWave(nil, ctx, 480, 200, t0, t0, 3, 60, none)
	ctx:save(); ctx:translate(230, 140); ctx:rotate(0.5); R["arena/holyfx.js"].drawExSword(nil, ctx, 0.7, t0); ctx:restore()
	R["arena/adapt.js"].drawWheel(nil, ctx, 230, 200, 15, t0, 1, 0.5)
	R["arena/adapt.js"].drawWheel(nil, ctx, 270, 200, 8, t0, 0.34, 0)
	R["arena/cutfx.js"].drawJcSphere(nil, ctx, 320, 170, 40, 1, t0, 3, none)
	if string.sub(name, 1, 2) == "ex" then
		ctx.fillStyle = "#101418"; ctx:fillRect(0, 0, 600, 320)
		local X = R["arena/holyfx.js"]
		X.drawExWave(nil, ctx, 20, 60, 0.05, 420, 1, t0, 3, false)
		X.drawExWave(nil, ctx, 20, 160, 0, 900, 0.6, t0, 3, true)
		X.drawExWave(nil, ctx, 430, 60, 0.4, 90, 1, t0, 3, false)
		X.drawExGuide(nil, ctx, 20, 280, -0.1, 500, 0.7, t0, 3, 1)
	end
	ctx:restore()
end
for _ = 1, 2 do M.drawFrame(nil); H.route.finish(); H.CV.endFrame() end
H.dump("fx_" .. name, H.view.paint())
H.summary()
