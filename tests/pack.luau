-- pack:<part>:<parts>   every frame of the effects in flipbooks.luau, made and printed as they're kept (tools/pack.js puts
-- them together, `unpack` in flips.luau reads them): each book
--   u16 frames, then for each: u8 what (1 a picture as it is, 2 in runs; + 4: only light, + 8: two pixels to one of the world's), its x y w h and where it is,
--   u8 the lights round it, each what it was asked for as; u16 pictures kept by name; then the pictures: all the runs'
--   lengths, all their colours (they pack better apart), and the ones that are as they are
local part, parts = ...
part, parts = tonumber(part), tonumber(parts)
local H = require("./harness").start({ layers = 1 })
local F, CV = H.JS.flips, H.CV
local list = require("../src/runtime/flipbooks")
local keys, seen = {}, {}
local function add(k) if not seen[k] then seen[k] = true; keys[#keys + 1] = k end end
for _, k in list.common do add(k) end
local names = {}
for s in list.skills do names[#names + 1] = s end
table.sort(names)
for _, s in names do for _, k in list.skills[s] do add(k) end end
local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local two = {}
for i = 0, 4095 do two[i] = string.sub(abc, i // 64 + 1, i // 64 + 1) .. string.sub(abc, i % 64 + 1, i % 64 + 1) end
local function b64(b, n)
	local o = table.create(n // 3 * 2 + 2)
	for i = 0, n - 1, 3 do
		local v = buffer.readu8(b, i) * 65536 + buffer.readu8(b, i + 1) * 256 + buffer.readu8(b, i + 2)
		o[#o + 1] = two[v // 4096]; o[#o + 1] = two[v % 4096]
	end
	return table.concat(o)
end
for i, key in keys do
	if i % parts ~= part - 1 then continue end
	local before = {}
	for k in CV.trims do before[k] = true end
	local b = F.open(key)
	if not b then print("!! no such: " .. key); H.errors += 1; continue end
	for j = 0, b.n - 1 do F.frame(b, j) end
	F.endFrame()
	for j = 0, b.n - 1 do F.frame(b, j); if not b.frames[j] then F.want({ key }); F.work(1e9) end end
	-- how long it all is
	local head, runs, raw = 4, 0, 0
	local kept = {}
	if not b.run then for j = 0, b.n - 1 do
		local fr = b.frames[j]
		head += 2
		if fr.n then head += 20; runs += fr.n elseif fr.r then head += 12; raw += fr.w * fr.h * 4 end
		for _, o in fr.halos do head += 69 + #o.style * 20 end
	end end
	for k, t in CV.trims do if not before[k] then kept[#kept + 1] = k; head += 13 + #k; raw += t.c._w * t.c._h * 4 end end
	table.sort(kept)
	local size = head + runs * 8 + raw
	local d = buffer.create(size + 3)
	local at, g, k, r = 0, head, head + runs * 4, head + runs * 8
	local function u8(v) buffer.writeu8(d, at, v); at += 1 end
	local function u16(v) buffer.writeu16(d, at, v); at += 2 end
	local function i16(v) buffer.writei16(d, at, v); at += 2 end
	local function u32(v) buffer.writeu32(d, at, v); at += 4 end
	local function f32(v) buffer.writef32(d, at, v); at += 4 end
	u16(if b.run then 0 else b.n)
	if not b.run then for j = 0, b.n - 1 do
		local fr = b.frames[j]
		u8((if fr.n then 2 elseif fr.r then 1 else 0) + (if fr.light then 4 else 0) + (if fr.res > 1 then 8 else 0))
		if fr.w then
			i16(fr.x * fr.res); i16(fr.y * fr.res); u16(fr.w); u16(fr.h)
			if fr.n then
				u32(g); u32(k); u32(fr.n)
				buffer.copy(d, g, fr.d, fr.g, fr.n * 4); buffer.copy(d, k, fr.d, fr.k, fr.n * 4)
				g += fr.n * 4; k += fr.n * 4
			else
				u32(r)
				buffer.copy(d, r, fr.d, fr.r, fr.w * fr.h * 4)
				r += fr.w * fr.h * 4
			end
		end
		u8(#fr.halos)
		for _, o in fr.halos do
			for _, f in { "a", "b", "c", "d", "e", "f", "x", "y", "w", "h", "alpha" } do f32(o[f]) end
			local s = o.style
			f32(s.x0); f32(s.y0); f32(s.r0); f32(s.x1); f32(s.y1); f32(s.r1)
			u8(#s)
			for q = 1, #s do for c = 1, 5 do f32(s[q][c]) end end
		end
	end end
	u16(#kept)
	for _, name in kept do
		local t = CV.trims[name]
		u8(#name); buffer.writestring(d, at, name); at += #name
		i16(t.x); i16(t.y); u16(t.c._w); u16(t.c._h); u32(r)
		buffer.copy(d, r, CV.pixels(t.c), 0, t.c._w * t.c._h * 4)
		r += t.c._w * t.c._h * 4
	end
	if at ~= head or r ~= size or g ~= head + runs * 4 then print("!! " .. key .. ": " .. at .. " of " .. head .. ", " .. r .. " of " .. size); H.errors += 1 end
	print("@@P " .. key .. " " .. size .. " " .. b64(d, size))
	F.books[key] = nil
end
H.summary()
