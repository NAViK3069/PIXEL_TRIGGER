local H = require("./harness")
local CV = H.CV
local c = CV.new(8, 8); local g = c:getContext("2d")
local gr = g:createLinearGradient(0, 0, 0, 8)
gr:addColorStop(0, "#3a5a8a"); gr:addColorStop(0.6, "#c87a5a"); gr:addColorStop(1, "#f2b070")
for i, s in gr do if type(s) == "table" then print(i, table.concat(s, " ")) end end
g.fillStyle = gr; g:fillRect(0, 0, 8, 8)
for y = 0, 7 do print(y, string.format("%08x", buffer.readu32(CV.pixels(c), y * 32))) end
local r = CV.new(20, 20); g = r:getContext("2d")
gr = g:createRadialGradient(10, 10, 2, 10, 10, 10); gr:addColorStop(0, "rgba(8, 8, 6, 0.75)"); gr:addColorStop(1, "rgba(8, 8, 6, 0)")
g.fillStyle = gr; g:fillRect(0, 0, 20, 20)
for y = 0, 19, 3 do local t = {} for x = 0, 19, 3 do t[#t + 1] = string.format("%08x", buffer.readu32(CV.pixels(r), (y * 20 + x) * 4)) end print(table.concat(t, " ")) end
