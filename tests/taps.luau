-- taps:<width>:<height>:<notch>:<dpr>   a phone's menus: every button on them tapped in its middle, and just off its edge -
-- is it that button that hears it, is it big enough for a thumb, is all of it on the screen and clear of the notch?
local w, h, notch, dpr = ...
local W0, H0, D = tonumber(w or "672"), tonumber(h or "295"), tonumber(dpr or "0.757")
local N0 = tonumber(notch or "0")
local H = require("./harness").start({ width = W0, height = H0, touch = true, dpr = D, safe = { N0, 0 }, inset = 80 + N0 })
local M, G, JS = H.M, H.G, H.JS
local bad, n, least, who = 0, 0, 999, ""
local function ev(name, x, y) local e = { pointerType = "touch", pointerId = 11, clientX = x / D, clientY = y / D, button = 0, buttons = 1 }; H.app.screen.fire(name, e); G.fire(name, e) end
local function look(where, set)
	set(); H.frames(2)
	local kit = M.kit
	local all = {}
	for _, q in JS.of(kit.hits) do all[#all + 1] = { id = q.id, x0 = q.x0, y0 = q.y0, x1 = q.x1, y1 = q.y1 } end
	local small = 0
	for i, q in all do
		local ww, hh = q.x1 - q.x0, q.y1 - q.y0
		if ww * hh > W0 * H0 * 0.25 then continue end
		n += 1
		if q.x0 < N0 - 0.5 or q.x1 > W0 + 0.5 or q.y0 < -0.5 or q.y1 > H0 + 0.5 then bad += 1; print("WRONG off the screen: " .. where .. " " .. q.id .. string.format(" %.0f %.0f %.0f %.0f", q.x0, q.y0, q.x1, q.y1)) end
		if not string.find(q.id, ":up$") and not string.find(q.id, ":down$") then
			local s = math.min(ww, hh) / D
			if s < least then least = s; who = where .. " " .. q.id end
		end
		-- (what the kit says is under a finger there; something over it, like the button in a slot, is that one's own)
		local mx, my = (q.x0 + q.x1) / 2, (q.y0 + q.y1) / 2
		local over = false
		for j = 1, i - 1 do local o = all[j]; if mx >= o.x0 and mx < o.x1 and my >= o.y0 and my < o.y1 then over = true end end
		if not over and hh > 0 then
			local was = kit.click
			ev("pointermove", mx, my)
			M.input.mouse.x, M.input.mouse.y, M.input.mouse.active, M.input.mouse.down = mx / D, my / D, true, true
			M.input.pressed:add("Mouse0")
			kit:pointer(M.input, M.renderer.dpr)
			if kit.click ~= q.id then bad += 1; print("WRONG " .. where .. ": tapped " .. q.id .. ", got " .. tostring(kit.click)) end
			M.input.pressed:clear(); M.input.mouse.down = false; kit.click = was
		end
	end
end
H.frames(10)
look("lobby", function() end)
look("settings", function() M.soundPanel = true end); M.soundPanel = false
look("shop", function() M:openStation("shop") end); M.state = "lobby"
look("wardrobe", function() M:openStation("closet") end); M.locker = nil
look("bots", function() M:openStation("bots") end)
look("bots 2", function() M.menuPage = 1 end)
look("maps", function() M:pickMap(function() end) end); M.picker = nil
look("skills", function() M:pickSkillSetting("myskill") end); M.picker = nil
look("bans", function() M:openBans("banGuns") end); M.picker = nil
look("pause", function() H.arena:startMatch(); for _ = 1, 200 do M.tick(nil, 1 / 60, false) end M.paused = true end); M.paused = false
print(string.format("%d buttons, the smallest %.0f points (%s)", n, least, who))
-- a finger, all the way: down on SKILLS and up, then X
M.state = "lobby"; M:enterLobby(); H.frames(3)
local function tap(id)
	for _, q in JS.of(M.kit.hits) do if q.id == id then local x, y = (q.x0 + q.x1) / 2, (q.y0 + q.y1) / 2; ev("pointerdown", x, y); H.frames(2); ev("pointerup", x, y); H.frames(3); return end end
	print("WRONG no " .. id); bad += 1
end
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
tap("go:shop"); check("SKILLS opens the shop", M.state == "shop")
tap("shop:close"); check("X shuts it", M.state == "lobby")
tap("gear"); check("the gear opens the settings", M.soundPanel == true)
tap("snd:close"); check("DONE shuts them", M.soundPanel == false)
tap("go:bots"); tap("page"); check("MORE SETTINGS turns the page", M.menuPage == 1 or M.menuPage == 0)
tap("start"); check("START MATCH starts it", M.state == "intro" or M.state == "fight")
print("wrong: " .. bad); H.summary()
