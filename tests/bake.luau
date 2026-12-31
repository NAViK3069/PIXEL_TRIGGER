-- bake:<part>:<parts>   every effect there is, made: how long it takes, how much room it needs, any that's empty all through
local part, parts = ...
part, parts = tonumber(part or "0"), tonumber(parts or "1")
local H = require("./harness").start({ layers = 1 })
local F, list = H.JS.flips, require("../src/runtime/flipbooks")
local all, seen = {}, {}
for _, l in { list.common } do for _, k in l do if not seen[k] then seen[k] = true; all[#all + 1] = k end end end
local names = {}
for k in list.skills do names[#names + 1] = k end
table.sort(names)
for _, n in names do for _, k in list.skills[n] do if not seen[k] then seen[k] = true; all[#all + 1] = k end end end
local by, bytes, slow, slowest, empty = {}, {}, 0, "", 0
local n = 0
for i, k in all do if i % parts == part then
	n += 1
	local b = F.open(k)
	if not b then print("!! no such: " .. k); H.errors += 1 continue end
	local s = os.clock()
	F.want({ k }); F.work(1e9)
	local ms = (os.clock() - s) * 1000
	local kind = string.split(k, ";")[1]
	by[kind] = (by[kind] or 0) + ms; bytes[kind] = (bytes[kind] or 0) + b.bytes
	if ms / b.n > slow then slow, slowest = ms / b.n, k end
	local any = false
	for _, fr in b.frames do if fr.w or #fr.halos > 0 then any = true end end
	if not any then empty += 1; print("empty: " .. k) end
	b.frames = {}
end end
print(n .. " books of " .. #all .. "  " .. F.stats.baked .. " frames  " .. math.floor(F.stats.ms) .. " ms  " .. math.floor(F.stats.bytes / 1e5) / 10 .. " MB  empty " .. empty .. string.format("  slowest %.1f ms a frame: %s", slow, slowest))
for k, v in by do print(string.format("  %-14s %6.0f ms %6.1f MB", k, v, bytes[k] / 1e6)) end
H.summary()
