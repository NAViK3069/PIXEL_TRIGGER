-- fades:<part>:<parts>[:<word>]   every effect there is (or those with the word in the name), made: how much of it comes and goes again from one
-- frame to the next, against how bright it is - in the first half of it, and in the second, when it's going (node build/fades.js)
local part, parts, word = ...
part, parts = tonumber(part or "0"), tonumber(parts or "1")
local H = require("./harness").start({ layers = 1 })
local F, list, CV = H.JS.flips, require("../src/runtime/flipbooks"), H.CV
local all, seen = {}, {}
local function add(l) for _, k in l do local s = string.split(k, ";"); local q = s[1] .. (s[2] or "") .. (s[3] or "") .. (if string.sub(k, 1, 1) == "@" then k else ""); if not seen[q] and (not word or string.find(k, word, 1, true)) then seen[q] = true; all[#all + 1] = k end end end
add(list.common)
local names = {}
for k in list.skills do names[#names + 1] = k end
table.sort(names)
for _, n in names do add(list.skills[n]) end
for i, k in all do if i % parts == part then
	local b = F.open(k)
	if not b or b.run then continue end
	local W, HH, R = b.W, b.H, b.res or 1
	local S = 4 * R
	local cw, ch = math.ceil(W * R / S), math.ceil(HH * R / S)
	local p1, p2 = nil, nil
	local flick, lum = { 0, 0 }, { 0, 0 }
	local steps = {}
	for j = 0, b.n - 1 do
		local fr = F.frame(b, j)
		F.endFrame()
		local g = table.create(cw * ch, 0)
		local tot = 0
		if fr.w then
			local buf = CV.pixels(F.picture(fr))
			local ox, oy = math.floor((fr.x + W / 2) * R), math.floor((fr.y + HH / 2) * R)
			for y = 0, fr.h - 1 do for x = 0, fr.w - 1 do
				local v = buffer.readu32(buf, (y * fr.w + x) * 4)
				if v >= 16777216 then
					local l = (v % 256 + v // 256 % 256 + v // 65536 % 256) / 765 * (v // 16777216) / 255
					local c = (y + oy) // S * cw + (x + ox) // S + 1
					if g[c] then g[c] += l / (R * R) end
					tot += l / (R * R)
				end
			end end
		end
		local h = if j < b.n / 2 then 1 else 2
		lum[h] += tot
		steps[#steps + 1] = math.floor(tot)
		if p2 then for c = 1, cw * ch do
			local d1, d2 = p1[c] - p2[c], g[c] - p1[c]
			if d1 * d2 < 0 then flick[h] += math.min(math.abs(d1), math.abs(d2)) end
		end end
		p2, p1 = p1, g
	end
	print(string.format("@@K %.3f %.3f %d %s | %s", flick[1] / math.max(1, lum[1]), flick[2] / math.max(1, lum[2]), lum[2] / b.n * 2, k, table.concat(steps, " ")))
	F.books[k] = nil
end end
H.summary()
