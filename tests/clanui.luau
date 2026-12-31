-- clanui:<touch>   the clans' page, clicked and typed into: what it asks of the server
local touch = ...
local T = touch == "1"
local H = require("./harness").start({ width = if T then 672 else 640, height = if T then 295 else 360, touch = T, dpr = if T then 0.757 else 1, inset = 80 })
local M, G, C, bad, D = H.M, H.G, H.G.hostClan, 0, if T then 0.757 else 1
local function check(ok, what) if not ok then bad += 1; print("WRONG " .. what .. "  asked: " .. table.concat(C.asked, " | ")) end end
local function press(id)
	H.frames(2)
	for _, q in H.JS.of(M.kit.hits) do if q.id == id then
		local e = { pointerType = if T then "touch" else "mouse", pointerId = 5, clientX = (q.x0 + q.x1) / 2 / D, clientY = (q.y0 + q.y1) / 2 / D, button = 0, buttons = 1 }
		for _, n in { "pointermove", "pointerdown" } do H.app.screen.fire(n, e); G.fire(n, e) end; H.frames(2); H.app.screen.fire("pointerup", e); G.fire("pointerup", e); H.frames(3)
		return true
	end end
	check(false, "no button " .. id)
end
local function key(k) G.fire("keydown", { code = k, key = k }); H.frames(2); G.fire("keyup", { code = k, key = k }); H.frames(1) end
local said = {}
G.prompt = function(_, words, was) return table.remove(said, 1) end
H.frames(20); press("go:clan"); check(M.state == "clan", "not open")
if T then said = { "ace!", "Night's Aces" }; press("clan:f:tag"); press("clan:f:name")
else press("clan:f:tag"); for _, k in { "KeyA", "KeyC", "KeyE", "KeyX", "Backspace", "Enter", "KeyN", "KeyE", "KeyO", "Space", "Digit1" } do key(k) end; check(M.state == "clan", "a letter shut it"); key("Enter") end
press("clan:make"); check(C.asked[1] == (if T then "create ACE NIGHT'S ACES" else "create ACE NEO 1"), "made otherwise")
press("clan:join:NOVA"); check(C.asked[2] == "join NOVA nil", "joined otherwise")
if T then said = { "th" }; press("clan:f:find") else press("clan:f:find"); key("KeyT"); key("KeyH"); key("Enter") end
check(C.asked[3] == "find TH nil", "found otherwise")
H.clan("ask"); press("clan:kick:101"); check(#C.asked == 3, "kicked at the first press"); press("clan:kick:101"); check(C.asked[4] == "kick 101 nil", "not kicked")
press("clan:open"); check(C.asked[5] == "open true nil", "not opened"); press("clan:tab:asks"); press("clan:accept:102"); check(C.asked[6] == "accept 102 nil", "not let in")
press("clan:leave"); check(#C.asked == 6, "left at the first press"); press("clan:leave"); check(C.asked[7] == "leave nil nil", "not left")
press("clan:close"); check(M.state == "lobby", "not shut")
print("wrong: " .. bad); H.summary()
