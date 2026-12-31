local H = require("./harness").start({ layers = 1 })
local F = H.JS.flips
for _, k in { "ring;70;mint;0;w=7;dur=8", "ring;72;mint;0;w=7;dur=8", "ring;30;volt;0;dur=6" } do
	local b = F.open(k)
	local o = {}
	for i = 0, math.min(12, b.n - 1) do local f = F.frame(b, i); F.endFrame(); o[#o + 1] = string.format("%d:%s,h%d,%s", i, tostring(f.w), #f.halos, tostring(f.n or f.r)) end
	print(k, b.n, table.concat(o, " "))
end
H.summary()
