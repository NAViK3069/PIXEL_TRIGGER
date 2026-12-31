-- the menu's backdrop on a phone's screen, just after it starts and a while later
local H = require("./harness").start({ width = 640, height = 295, touch = true })
H.frames(5); H.dump("menu_a"); H.frames(85); H.dump("menu_b"); H.frames(200); H.dump("menu_c")
print("errors: " .. H.errors)
