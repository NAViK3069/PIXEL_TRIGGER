-- a visit after another: the look (a whole one, or one of your own put together in the wardrobe) is still the one worn
local kept = table.concat({ ... }, ":"); if kept == "" then kept = "my:mint.hoodie.jeans.3a6ae8.-.c42a36" end
local want = ({ ["my:nohead.hoodie.jeans.-.-.-"] = "crimson", ["my:"] = "crimson", ronin = "crimson" } :: any)[kept] or kept
local H = require("./harness").start({ width = 640, height = 360, store = { ["arena.settings"] = '{"skin":"' .. kept .. '","bots":5,"map":"nowhere"}' } })
local M, A = H.M, H.arena
local bad = 0
local function check(what, ok, more) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what .. "  " .. tostring(more or "")) end
H.frames(20)
check("the look kept", A.settings.skin == want, A.settings.skin)
check("the rest kept, and only what there is", A.settings.bots == 5 and A.settings.map ~= "nowhere", A.settings.map)
check("worn in the lobby", M.player.skin == want or (want == "crimson" and not M.player.skin), M.player.skin)
A.settings.bots = 1
A:startMatch(); H.frames(60)
check("worn in a fight", M.player.skin == want or (want == "crimson" and not M.player.skin), M.player.skin)
print("wrong: " .. bad); H.summary()
