-- monkey:<width>:<height>:<touch 0|1>:<seed>:<seconds>   someone pressing anything: every button there is, keys, letters,
-- the wheel, all over the game. Nothing may break, and the lobby can always be got back to.
local w, h, touch, seed, secs = ...
local W0, H0, T = tonumber(w or "548") :: number, tonumber(h or "290") :: number, touch == "1"
math.randomseed(tonumber(seed or "1") :: number)
local H = require("./harness").start({ width = W0, height = H0, touch = T, dpr = if T then 0.757 else 1, inset = 80 })
H.all = math.random() < 0.5
H.R["arena/online.js"].enterServer = function() end   -- (nobody to talk to here: rooms are online.luau's)
H.R["arena/online.js"].createRoom = function() end
H.R["arena/online.js"].openTrainRoom = function() end
H.R["arena/online.js"].joinTrainRoom = function() end
-- (drawn once each time, at the end: that's what takes the time)
do
	local all, draw = H.frames, H.M.drawFrame
	function H.frames(n, dt) if n > 1 then H.M.drawFrame = function() end; all(n - 1, dt) end H.M.drawFrame = draw; return all(1, dt) end
end
local M, G, JS, bad = H.M, H.G, H.JS, 0
local D = if T then 0.757 else 1
local KEYS = { "Escape", "Escape", "Enter", "KeyE", "KeyQ", "KeyA", "KeyD", "KeyW", "KeyS", "Space", "Digit1", "Digit2", "Digit3", "Tab", "KeyR", "KeyF", "KeyG", "KeyB", "KeyN", "KeyO", "KeyP", "KeyV", "ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight", "Backspace", "ShiftLeft", "KeyC", "KeyX", "KeyT", "KeyL" }
local function ev(name, x, y, b) local e = { pointerType = if T then "touch" else "mouse", pointerId = if T then 11 else 1, clientX = x / D, clientY = y / D, button = b or 0, buttons = 1 }; H.app.screen.fire(name, e); G.fire(name, e) end
local function key(k, n) G.fire("keydown", { code = k, key = k }); H.frames(n or 2); G.fire("keyup", { code = k, key = k }) end
local been, last, where = {}, {}, ""
local function note(s) last[#last + 1] = s; if #last > 14 then table.remove(last, 1) end end
local function spot() return tostring(M.state) .. (if M.paused then "/paused" else "") .. (if M.locker then "/locker" else "") .. (if M.picker then "/picker" else "") .. (if M.soundPanel then "/sound" else "") end
local errs, t0, n = 0, os.clock(), 0
while os.clock() - t0 < (tonumber(secs or "25") :: number) do
	n += 1
	local s = spot()
	been[s] = (been[s] or 0) + 1
	local r = math.random()
	local hits = {}
	for _, q in JS.of(M.kit.hits) do hits[#hits + 1] = q end
	if r < 0.6 and #hits > 0 then
		local q = hits[math.random(#hits)]
		note(s .. " click " .. tostring(q.id))
		local x, y = q.x0 + (q.x1 - q.x0) * math.random(), q.y0 + (q.y1 - q.y0) * math.random()
		ev("pointermove", x, y); H.frames(1); ev("pointerdown", x, y); H.frames(2); ev("pointerup", x, y)
	elseif r < 0.7 then
		local x, y = math.random() * W0, math.random() * H0
		note(s .. string.format(" anywhere %d %d", x, y))
		local b = if math.random() < 0.3 then 2 else 0
		ev("pointermove", x, y); ev("pointerdown", x, y, b); H.frames(math.random(1, 12)); ev("pointermove", math.random() * W0, math.random() * H0); H.frames(1); ev("pointerup", x, y, b)
	elseif r < 0.95 then local k = KEYS[math.random(#KEYS)]; if k == "Escape" and math.random() < 0.5 then k = "KeyE" end note(s .. " key " .. k); key(k, math.random(1, 8))
	elseif r < 0.98 then note(s .. " wheel"); H.app.screen.fire("wheel", { deltaY = if math.random() < 0.5 then 100 else -100 })
	else note(s .. " blur"); G.fire("blur", {}) end
	H.frames(math.random(1, 3))
	if math.random() < 0.03 then H.frames(120) end
	if H.errors > errs then errs = H.errors; bad += 1; if bad <= 4 then print("   after: " .. table.concat(last, " > ")) end end
	local p = M.player
	if p and (p.x ~= p.x or p.y ~= p.y or p.hp ~= p.hp) then print("WRONG not a number: " .. s); bad += 1; break end
end
-- back to the lobby
for _ = 1, 25 do if M.state == "lobby" and not M.locker and not M.picker and not M.soundPanel and not M.paused then break end
	key("Escape", 3); H.frames(3)
	if M.paused then for _, q in JS.of(M.kit.hits) do if string.find(string.lower(tostring(q.id)), "quit") or string.find(string.lower(tostring(q.id)), "leave") or string.find(string.lower(tostring(q.id)), "menu") then local x, y = (q.x0 + q.x1) / 2, (q.y0 + q.y1) / 2; ev("pointermove", x, y); ev("pointerdown", x, y); H.frames(2); ev("pointerup", x, y); H.frames(3); break end end end
end
if M.state ~= "lobby" then bad += 1; local ids = {}; for _, q in JS.of(M.kit.hits) do ids[#ids + 1] = tostring(q.id) end; print("WRONG can't get back to the lobby from " .. spot() .. ": " .. table.concat(ids, " ")); H.dump("monkey_stuck_" .. (seed or "1")) end
local l = {}
for k, c in been do l[#l + 1] = k .. " " .. c end
table.sort(l)
print(n .. " presses; been: " .. table.concat(l, ", "))
H.summary()
print("wrong: " .. bad)
