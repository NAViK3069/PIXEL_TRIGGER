-- the gear, top right: clicked with the mouse in the lobby (the settings) and in a fight (the menu; and no shot from it)
local H = require("./harness").start({ width = 640, height = 360 })
local G, M, A = H.G, H.M, H.arena
local bad = 0
local function check(what, ok, more) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what .. "  " .. tostring(more or "")) end
local function ev(name, x, y) local e = { pointerType = "mouse", pointerId = 1, clientX = x, clientY = y, button = 0, buttons = 1 }; H.app.screen.fire(name, e); G.fire(name, e) end
local function press(id)
	H.frames(2)
	for _, q in H.JS.of(A.kit.hits) do if q.id == id then
		local x, y = (q.x0 + q.x1) / 2, (q.y0 + q.y1) / 2
		ev("pointermove", x, y); H.frames(1); ev("pointerdown", x, y); H.frames(3); ev("pointerup", x, y); H.frames(2)
		return true
	end end
	return false
end
H.frames(20)
check("the lobby's gear", press("gear"))
check("the settings are open", press("snd:close"))
A.settings.bots = 1
A:startMatch(); H.frames(120)
M.bots = H.JS.arr({ length = 0 })
local p = M.player
local ammo = p.gun.ammo
check("the fight's gear", press("gear")); check("the menu's open", M.paused == true, M.paused)
check("no shot", p.gun.ammo == ammo, p.gun.ammo)
check("the gear again", press("gear")); check("shut", M.paused == false, M.paused)
press("gear"); check("RESUME", press("pause:resume") and M.paused == false)
check("still no shot", p.gun.ammo == ammo, p.gun.ammo)
press("gear"); press("pause:menu"); check("LOBBY", M.state == "lobby", M.state)
print("wrong: " .. bad); H.summary()
