-- phone:<width>:<height>   the menu, a fight and the pause menu on a phone's screen, with its buttons
local w, h = ...
local H = require("./harness").start({ width = tonumber(w or "640"), height = tonumber(h or "295"), touch = true })
H.frames(5); H.dump("phone_menu")
H.arena:startMatch(); H.frames(180); H.dump("phone_fight")
H.M.paused = true; H.frames(2); H.dump("phone_pause"); H.M.paused = false
H.arena:startTraining(); H.frames(30); H.dump("phone_training")
H.M.state = "title"; H.frames(3); H.dump("phone_setup")
print("errors: " .. H.errors)
