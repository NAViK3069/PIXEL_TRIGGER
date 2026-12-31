-- a phone's fingers: through the menus, then the sticks and buttons of a fight
local H = require("./harness").start({ width = 640, height = 295, touch = true })
local G, M = H.G, H.M
local T = M.touch
local bad = 0
local function check(what, ok, more) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what .. "  " .. tostring(more or "")) end
local function go(n) for _ = 1, n do M.tick(nil, 1 / 60, false) end end   -- (nothing drawn: the menus need drawing to be tapped, a fight doesn't)
local function ev(name, id, x, y) local e = { pointerType = "touch", pointerId = id, clientX = x, clientY = y, button = 0, buttons = 1 }; H.app.screen.fire(name, e); G.fire(name, e) end
local function tap(x, y, id) ev("pointerdown", id or 11, x, y); H.frames(3); ev("pointerup", id or 11, x, y); H.frames(3) end
-- (a button of the menus, by what it's called)
local function press(id)
	H.frames(2)
	for _, q in H.JS.of(H.arena.kit.hits or H.arena.kit.last or {}) do if q.id == id then tap((q.x0 + q.x1) / 2, (q.y0 + q.y1) / 2) return true end end
	print("no " .. id)
end
H.frames(30)
press("go:bots"); check("tap VS BOTS", M.state == "title", M.state)
press("start"); check("tap START MATCH", M.state == "intro", M.state)
go(150); check("the fight's on", M.state == "fight", M.state)
for _, f in H.JS.of(M.game.fighters) do f.hp = 9999; f.maxHp = 9999 end
local L = T:layout()
local function button(id) for _, b in H.JS.of(L.list) do if b.id == id then return b end end end
local p = M.player
M.bots = H.JS.arr({ length = 0 })   -- (the bots stand still: nobody gets in the way)
-- (somewhere with room to walk both ways: they may have started right by a wall)
do
	local lv, best = M.game.level, nil
	for ty = 3, lv.h - 2 do
		local run = 0
		for tx = 1, lv.w - 2 do
			local open = lv:solidAt(tx * 16 + 8, ty * 16 + 8)
			for u = 1, 3 do if lv:solidAt(tx * 16 + 8, (ty - u) * 16 + 8) then open = false end end
			run = if open then run + 1 else 0
			if run >= 14 and not best then best = { (tx - 6.5) * 16 + 8, ty * 16 } end
		end
	end
	assert(best, "nowhere to walk")
	p.x, p.y, p.vx, p.vy = best[1], best[2], 0, 0
	M.game.props = H.JS.arr({ length = 0 })
	go(20)
end
local x0 = p.x
ev("pointerdown", 12, L.mx, L.my); ev("pointermove", 12, L.mx + L.R, L.my); go(40)
check("left stick right: walks", p.x > x0 + 20, string.format("%.1f from %.1f, vx %.1f, keys %s", p.x - x0, x0, p.vx, tostring(M.input.keys:has("KeyD"))) .. " on " .. tostring(M.mapKey or M.game.mapKey or M.settings.map))
ev("pointermove", 12, L.mx - L.R, L.my); x0 = p.x; go(40); check("left stick left: walks back", p.x < x0 - 10, p.x - x0)
ev("pointerup", 12, L.mx, L.my); go(20); x0 = p.x; go(10); check("let go: stands", math.abs(p.x - x0) < 3)
local ammo = p.gun and p.gun.ammo
ev("pointerdown", 13, L.ax, L.ay); ev("pointermove", 13, L.ax - L.R * 0.5, L.ay); go(10)
check("right stick half out: aims, doesn't fire", p.gun.ammo == ammo and math.cos(p.aim) < 0, p.aim)
ev("pointermove", 13, L.ax - L.R, L.ay); go(30); check("right stick far out: fires", p.gun.ammo < ammo, ammo .. " > " .. p.gun.ammo)
ev("pointerup", 13, L.ax, L.ay); go(5); ammo = p.gun.ammo; go(30); check("let go: stops", p.gun.ammo == ammo)
go(40)
for _ = 1, 60 do if p.onGround then break end go(1) end
local y0, b = p.y, button("jump")
ev("pointerdown", 14, b.x, b.y); go(10); check("JUMP", p.y < y0 - 8, y0 - p.y); ev("pointerup", 14, b.x, b.y); go(60)
b = button("reload"); ev("pointerdown", 17, b.x, b.y); go(6); ev("pointerup", 17, b.x, b.y)
check("RELOAD", p.gun.reload >= 0, string.format("reload %s ammo %s reserve %s ladder %s state %s alive %s", tostring(p.gun.reload), tostring(p.gun.ammo), tostring(p.gun.reserve), tostring(p.onLadder), tostring(p.state), tostring(p.alive))); go(150)
local more
check("two thumbs at once", (function()
	local a = p.gun.ammo; local x = p.x
	ev("pointerdown", 15, L.mx, L.my); ev("pointermove", 15, L.mx + L.R, L.my)
	ev("pointerdown", 16, L.ax, L.ay); ev("pointermove", 16, L.ax + L.R, L.ay)
	go(40); more = string.format("ammo %d > %d, x %.0f > %.0f, state %s", a, p.gun.ammo, x, p.x, M.state); ev("pointerup", 15, 0, 0); ev("pointerup", 16, 0, 0); go(3)
	return p.gun.ammo < a and math.abs(p.x - x) > 10
end)(), more)
b = button("skill"); local cd = p.skillCD; tap(b.x, b.y); go(10); check("SKILL", (p.skillCD or 0) > 0 or p.hook ~= nil, p.skillCD)
b = button("menu"); tap(b.x, b.y); check("MENU", M.paused == true); H.frames(3)
press("pause:resume"); check("tap RESUME", M.paused == false, M.paused)
print("wrong: " .. bad); H.summary()
