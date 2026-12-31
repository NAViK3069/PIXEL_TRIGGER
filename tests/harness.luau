-- The game without Roblox, for testing: everything drawn in buffers.
local JS = require("../src/runtime/js")
local G = JS.G
local H = { errors = 0 }
warn = print
JS.debug = true
local seen = {}
JS.report = function(where, e)
	H.errors += 1
	local s = JS.str(e)
	local key = string.match(s, "^[^\n]*")
	if not seen[key] then seen[key] = 0; print("!! " .. where .. ": " .. string.sub(s, 1, 1500)) end
	seen[key] += 1
end
JS.caught = function(e) if type(e) == "string" and not seen["c" .. e] then seen["c" .. e] = 1; H.errors += 1; print("!! caught: " .. e) end end
local now = 0
JS.clock = function() return now end
local CV = require("../src/runtime/canvas")(JS, G)
H.JS, H.G, H.CV = JS, G, CV
local native = {}
G.hostSound = { play = function(_, name) H.sounds = (H.sounds or 0) + 1 end, volume = function() end, music = function() end, muffle = function() end }
G.hostKeep = function(_, k, w, h, f) return CV.keep(k, w, h, function(g) f(nil, g) end) end
H.safe, H.inset = { 0, 0 }, 60   -- (a notch at the left, at the right; where Roblox's own buttons end)
G.hostInset = function() return H.inset end
G.hostSafe = function(_, side) return if side < 0 then H.safe[1] elseif side > 0 then H.safe[2] else math.max(H.safe[1], H.safe[2]) end
G.hostTalk = function() return 40 end
G.hostFilter = function(_, s) return s end
local Shop = require("../src/shared/Shop")
do   -- (the lobby's others and the purse, made up: H.crowd of them walking about)
	H.crowd = 6
	local looks, l = { "crimson", "raven", "mint", "blaze" }, JS.arr({ length = 0 })
	local flat = { n = 0 }
	G.hostHere = {
		people = function()
			for i = 0, H.crowd - 1 do
				local p = l[i] or { nr = i + 1, id = i + 100, name = ({ "NOVA", "MINT_99", "KAITO", "PLOY", "ZERO", "BEAM", "TON", "JAY" })[i % 8 + 1], look = looks[i % 4 + 1], doing = ({ "lobby", "rooms", "lobby", "room" })[i % 4 + 1], heard = 1, y = 320, vy = 0, aim = 0 }
				l[i] = p
				local t = now * 0.6 + i * 1.7
				local go = i % 3 ~= 0
				p.x, p.vx = 180 + i * 97 % 760 + (if go then math.sin(t) * 60 else 0), if go then math.cos(t) * 36 else 0
				p.aim = if p.vx < 0 then math.pi else 0
				p.flags = (if p.vx >= 0 then 1 else 0) + 2
			end
			l.length = H.crowd
			return l
		end,
		count = function() return H.crowd + 1 end, say = function() end, tell = function(_, a, b, c) H.told = c end, has = function() return true end, name = function() return nil end, names = function() return {} end,
	}
	require("../src/runtime/guard")(require("../src/runtime/words"))(JS, G)
	-- (a clan of ours, or none and others to go into: H.clan(which))
	local C = { ready = true, bad = false, busy = false, note = "", noteAt = -9, good = false, at = 0, mine = nil, found = nil, list = JS.arr({ length = 0 }) }
	local function people(n, asks) local l = JS.arr({ length = n }); for i = 0, n - 1 do l[i] = { id = i + 100, name = ({ "NOVA", "MINT_99", "KAITO", "PLOY", "ZERO", "BEAM-THE-BEST", "TON", "JAY" })[i % 8 + 1], lead = i == 0 and not asks, me = i == 0 and not asks, here = i % 3 == 0 } end return l end
	function H.clan(which)
		C.mine = if which == "none" then nil else { tag = "ACE", name = "NIGHT ACES", open = which == "open", lead = which ~= "in", who = people(if which == "small" then 1 else 14), asks = people(if which == "ask" then 3 else 0, true), most = 30 }
		C.list = JS.arr({ length = 0 })
		if which == "none" then for i = 0, 11 do C.list[i] = { tag = ({ "ACE", "NOVA", "TH", "X1" })[i % 4 + 1], name = ({ "NIGHT ACES", "NOVA SQUAD", "THAI SHOOTERS", "WWWWWWWWWWWWWWWW" })[i % 4 + 1], n = 30 - i, open = i % 2 == 1 }; C.list.length = i + 1 end end
	end
	C.asked = {}
	C.ask = function(_, what, a, b) C.asked[#C.asked + 1] = table.concat({ what, tostring(a), tostring(b) }, " ") end
	C.watch = function() end; C.fresh = function() C.found = nil end
	C.tag = function(_, id) return if id == nil then "" elseif id == "me" or type(id) == "number" and id % 2 == 0 then "[ACE] " else "" end
	H.clan("none")
	G.hostClan = C
	local has = { murasaki = true }
	for _, k in Shop.free do has[k] = true end
	G.hostWallet = { coins = 720, ready = true, busy = false, note = "", noteAt = -9, got = 0, gotAt = -9, price = function(_, k) return Shop.price[k] or 0 end, has = function(_, k) return H.all or k == nil or has[k] == true end,
		buy = function(self, k) if self.coins >= Shop.price[k] then self.coins -= Shop.price[k]; has[k] = true end end, earn = function(self, won, kills) self.got, self.gotAt = 60, now; self.coins += 60; H.earned = (H.earned or 0) + 1 end }
	H.all = true
end
native["arena/net.js"] = function(_, _, M)
	M.netSim = { lag = 0, jitter = 0 }
	M.SERVERS = JS.arr({ [0] = { key = "here", name = "ROBLOX" }, length = 1 })
	M.myId = function() return "me" end
	M.pingServer = function() return G.Promise:resolve(20) end
	M.Lobby = JS.class("Lobby")
	M.GameRoom = JS.class("GameRoom")
end
local store = {}
function H.start(o)
	o = o or {}
	if o.safe then H.safe = o.safe end
	if o.inset then H.inset = o.inset end
	for k, v in o.store or {} do store[k] = v end   -- (what was kept from the visit before)
	H.store = store
	if o.net then native["arena/net.js"] = o.net end
	local app = require("../src/runtime/boot")(JS, G, CV, function(name)
		local ok, m = pcall(require, "../src/game/" .. name)
		if not ok then if string.find(name, "^art_") then return nil end error(m, 0) end
		return m
	end, native, { width = o.width or 500, height = o.height or 290, dpr = o.dpr or 1, touch = o.touch or false, storage = { get = function(k) return store[k] end, set = function(k, v) store[k] = v end } })
	H.app, H.R = app, app.R
	if o.layers then   -- (the screen as it is on Roblox: in layers, put together by a stand-in)
		CV.pixels2 = require("../src/runtime/pixels")(CV)
		CV.pixels2.fonts(app.R["ui/font.js"])
		H.view = require("./raster")(CV, app.screen.width, app.screen.height, o.layers)
		H.view.fine = o.touch or false
		H.route = require("../src/runtime/layers")(JS, G, CV, app.screen, H.view)
	end
	if not o.live then JS.flips = require("../src/runtime/flips")(JS, G, CV, app.R); JS.flips.more(require("../src/runtime/flipkinds")) end   -- (live: every effect worked out as it goes, as in the original)
	local t0 = os.clock()
	local last, lastT = nil, os.clock()
	JS.start(function()
		app.start(function(name) if last and os.clock() - lastT > 0.1 then print(string.format("  %s %.2f s", last, os.clock() - lastT)) end last, lastT = name, os.clock() end)
		H.ready = true
	end)
	print(string.format("started: %s in %.2f s", tostring(H.ready), os.clock() - t0))
	H.arena = G.arena
	H.M = app.R["arena/main.js"]
	return H
end
function H.frames(n, dt)
	local t0 = os.clock()
	for _ = 1, n do now += dt or 1 / 60; JS.runFrame(); if H.route then H.route.finish() end CV.endFrame(); if JS.flips then JS.flips.endFrame(); JS.flips.work(0.002) end end
	return (os.clock() - t0) * 1000 / n
end
-- the screen (or any canvas), as base64 rgba for tests/shot.js to make a png of
function H.dump(name, c)
	c = c or H.app.screen
	local b = CV.pixels(c)
	local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local ch = {}
	for i = 0, 4095 do ch[i] = string.sub(abc, i // 64 + 1, i // 64 + 1) .. string.sub(abc, i % 64 + 1, i % 64 + 1) end
	local out, n = {}, buffer.len(b)
	for i = 0, n - 3, 3 do
		local v = buffer.readu8(b, i) * 65536 + buffer.readu8(b, i + 1) * 256 + buffer.readu8(b, i + 2)
		out[#out + 1] = ch[v // 4096] .. ch[v % 4096]
	end
	print("@@IMG " .. name .. " " .. c._w .. " " .. c._h .. " " .. table.concat(out))
end
function H.summary() for k, n in seen do if n > 1 then print(n .. "x " .. k) end end print("errors: " .. H.errors) end
return H
