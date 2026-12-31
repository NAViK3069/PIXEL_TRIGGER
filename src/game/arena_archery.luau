-- arena/archery.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/archery.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- The bow being drawn, after the lighting. feet: (x, y); h: the bow's grip; tip: the arrow's head; P: where it'll burst;
	-- locks: [{ v, t }]; k: 0 .. 1 drawn; fade: going, once loosed.
	M.drawArcheryCast = function(self, ctx, x, y, h, tip, P_, locks, k, fade, t, fired)
		local grow = (M.ease(nil, (k or 0/0) * 2.5) or 0/0) * (fade or 0/0)
		M_arena_pixfx.glowAt(nil, ctx, h.x, (h.y or 0/0) + 4, 30 + 10 * (k or 0/0), JS.arr({[0] = JS.arr({[0] = 0, "rgba(150, 255, 170, " .. JS.str((0.22 + 0.32 * (k or 0/0)) * (fade or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 255, 110, 0)", length = 2})), length = 2}))
		M_arena_pixfx.glowAt(nil, ctx, x, (y or 0/0) - 2, 30, JS.arr({[0] = JS.arr({[0] = 0, "rgba(90, 255, 130, " .. JS.str(0.18 * grow) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(40, 200, 90, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				-- the circle at the feet: an outer ring of dashes one way, an inner the other, runes standing on the outer
				ctx.globalAlpha = 0.9 * grow
				ctx.fillStyle = M.G.mid
				for i = 0, 9 do
					local a = (t or 0/0) * 1.2 + i * 3.141592653589793 / 5
					M_arena_pixfx.pixArc(nil, ctx, x, (y or 0/0) - 1, 24 * grow, 6 * grow, 0, a, a + 0.42)
				end
				ctx.fillStyle = M.G.light
				for i = 0, 5 do
					local a = -(t or 0/0) * 2 + i * 3.141592653589793 / 3
					M_arena_pixfx.pixArc(nil, ctx, x, (y or 0/0) - 1, 15 * grow, 4 * grow, 0, a, a + 0.6)
				end
				ctx.fillStyle = M.G.pale
				for i = 0, 7 do
					local a = (t or 0/0) * 1.2 + i * 3.141592653589793 / 4
					local rx = (x or 0/0) + math.cos(a) * 24 * grow
					local ry = (y or 0/0) - 1 + math.sin(a) * 6 * grow
					ctx:fillRect(math.floor((rx or 0/0) + 0.5), math.floor(ry + 0.5) - 2, 1, 3)
					if JS.truthy(math.fmod(i, 2)) then
						ctx:fillRect(math.floor((rx or 0/0) + 0.5) - 1, math.floor(ry + 0.5) - 1, 3, 1)
					end
				end
				-- light rising off it
				for i = 0, 17 do
					local a = (M.hash(nil, i, 1, 4) or 0/0) * 6.28
					local ph = math.fmod(((t or 0/0) * (1 + (M.hash(nil, i, 2, 4) or 0/0) or 0/0) + (M.hash(nil, i, 3, 4) or 0/0) or 0/0), 1)
					local len = 3 + math.floor((M.hash(nil, i, 5, 4) or 0/0) * 4 + 0.5)
					local sx = (x or 0/0) + math.cos(a) * 22 * grow
					local sy = (y or 0/0) - 1 + math.sin(a) * 6 * grow - ph * (40 + (k or 0/0) * 20)
					ctx.globalAlpha = (1 - ph) * grow * (if math.sin(a) > 0 then 1 else 0.5)
					ctx.fillStyle = (if ph < 0.3 then M.G.white else (if ph < 0.6 then M.G.light else M.G.deep))
					ctx:fillRect(math.floor((sx or 0/0) + 0.5), math.floor(sy + 0.5), 1, len)
				end
				if fired and fired ~= 0 and fired ~= "" then
					return
				end
				-- motes spiralling in to the arrow's head
				for i = 0, 13 do
					local ph = math.fmod((t or 0/0) * 1.8 + i / 14, 1)
					local a = i / 14 * 6.28 + (t or 0/0) * 6
					local r = (1 - ph) * (18 + 8 * (k or 0/0))
					ctx.globalAlpha = ph * (fade or 0/0)
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.G.light else M.G.white)
					ctx:fillRect(math.floor(((tip.x or 0/0) + math.cos(a) * r or 0/0) + 0.5), math.floor(((tip.y or 0/0) + math.sin(a) * r * 0.8 or 0/0) + 0.5), 1, 1)
				end
				-- the line of light up to where it'll burst, pulses running up it
				do
					local yy = (tip.y or 0/0) - 3
					local i = 0
					while yy > ((P_.y or 0/0) + 6 or 0/0) do
						do
							local pulse = math.fmod(i * 2 + (t or 0/0) * 90, 14) < 2
							ctx.globalAlpha = (if pulse then 0.95 else 0.3) * (fade or 0/0)
							ctx.fillStyle = (if pulse then M.G.white else M.G.mid)
							ctx:fillRect(math.floor((P_.x or 0/0) + 0.5), math.floor(yy + 0.5), 1, 1)
						end
						yy = yy - 2
						i = i + 1
					end
				end
				-- the sigil: a ring, a star of eight rays turning, an outer ring of dashes the other way
				local sr = 5 + 6 * (k or 0/0)
				ctx.globalAlpha = fade
				for q = 0, 7 do
					local a = (t or 0/0) * 2.5 + q * 3.141592653589793 / 4
					local len = (if JS.truthy(math.fmod(q, 2)) then sr * 0.6 else sr)
					ctx.fillStyle = (if JS.truthy(math.fmod(q, 2)) then M.G.mid else M.G.pale)
					M_arena_pixfx.pixLine(nil, ctx, (P_.x or 0/0) + math.cos(a) * 2, (P_.y or 0/0) + math.sin(a) * 2, (P_.x or 0/0) + math.cos(a) * len, (P_.y or 0/0) + math.sin(a) * len)
				end
				ctx.fillStyle = M.G.light
				M_arena_pixfx.pixArc(nil, ctx, P_.x, P_.y, sr * 0.55, sr * 0.55, 0, 0, 6.283185307179586)
				ctx.fillStyle = M.G.mid
				for i = 0, 5 do
					local a = -(t or 0/0) * 1.6 + i * 3.141592653589793 / 3
					M_arena_pixfx.pixArc(nil, ctx, P_.x, P_.y, sr + 4, sr + 4, 0, a, a + 0.6)
				end
				ctx.fillStyle = M.G.white
				ctx:fillRect(math.floor((P_.x or 0/0) + 0.5) - 1, math.floor((P_.y or 0/0) + 0.5) - 1, 3, 3)
				-- the lasers: a line to each one locked, bright pulses running down it; flickering till it's locked
				for _, l in JS.of(locks) do
					local tx = l.v.x
					local ty = (l.v.y or 0/0) - 14
					local dx = (tx or 0/0) - (P_.x or 0/0)
					local dy = ty - (P_.y or 0/0)
					local n = math.max(1, math.ceil(JS.hypot(dx, dy)))
					local lk = math.min(1, (l.t or 0/0) / 0.35)
					for i = 0, n do
						local pulse = math.fmod(math.fmod(i - (t or 0/0) * 160, 18) + 18, 18) < 4
						if not pulse and lk < 1 and math.fmod(i + math.floor((t or 0/0) * 40), 3) == 0 then
							continue
						end
						ctx.globalAlpha = (if pulse then 1 else 0.5) * (fade or 0/0)
						ctx.fillStyle = (if pulse then M.G.white else M.G.mid)
						ctx:fillRect(math.floor(((P_.x or 0/0) + dx * i / n or 0/0) + 0.5), math.floor(((P_.y or 0/0) + dy * i / n or 0/0) + 0.5), 1, 1)
					end
				end
			end)
	end

	-- The mark on one locked, round (cx, cy): four chevrons turning in and closing, a ring; locked, it holds, pulses, and
	-- ticks flick out from it.
	M.drawArcheryMark = function(self, ctx, cx, cy, lk, t, fade)
		local R_ = 10 + 9 * (1 - (M.ease(nil, lk) or 0/0))
		local rot = (1 - (lk or 0/0)) * 3.141592653589793 * 0.75
		local on = (lk or 0/0) >= 1
		local p = (if on then math.sin((t or 0/0) * 12) * 0.8 else 0)
		M_arena_pixfx.glowAt(nil, ctx, cx, cy, 16, JS.arr({[0] = JS.arr({[0] = 0, "rgba(120, 255, 140, " .. JS.str((if on then 0.25 else 0.12) * (fade or 0/0)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 255, 110, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = fade
				for q = 0, 3 do
					local a = rot + q * 3.141592653589793 / 2 + 0.7853981633974483
					local mx = (cx or 0/0) + math.cos(a) * (R_ + p)
					local my = (cy or 0/0) + math.sin(a) * (R_ + p)
					ctx.fillStyle = (if on then M.G.pale else M.G.mid)
					M_arena_pixfx.pixLine(nil, ctx, mx, my, (mx or 0/0) + math.cos(a + 2.5) * 4, (my or 0/0) + math.sin(a + 2.5) * 4)
					M_arena_pixfx.pixLine(nil, ctx, mx, my, (mx or 0/0) + math.cos(a - 2.5) * 4, (my or 0/0) + math.sin(a - 2.5) * 4)
				end
				ctx.fillStyle = (if on then M.G.light else M.G.deep)
				M_arena_pixfx.pixArc(nil, ctx, cx, cy, R_ * 0.6, R_ * 0.6, 0, 0, 6.283185307179586)
				if on then
					ctx.fillStyle = M.G.white
					ctx:fillRect(math.floor((cx or 0/0) + 0.5) - 1, math.floor((cy or 0/0) + 0.5) - 1, 2, 2)
					for q = 0, 3 do
						local a = q * 3.141592653589793 / 2
						local ph = math.fmod((t or 0/0) * 3, 1)
						ctx.globalAlpha = (fade or 0/0) * (1 - ph)
						ctx:fillRect(math.floor(((cx or 0/0) + math.cos(a) * (R_ + 3 + ph * 5) or 0/0) + 0.5), math.floor(((cy or 0/0) + math.sin(a) * (R_ + 3 + ph * 5) or 0/0) + 0.5), 1, 1)
					end
				end
			end)
	end

	-- An arrow of light. big: the one going up to burst.
	M.drawArrow = function(self, ctx, o, t)
		local sp
		do
			local _t1 = JS.hypot((o.vx or 0/0), (o.vy or 0/0))
			sp = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
		end
		local ux = (o.vx or 0/0) / sp
		local uy = (o.vy or 0/0) / sp
		local nx = -uy
		local ny = ux
		local big = o.kind == "sky"
		local tr = o.trail
		M_arena_pixfx.glowAt(nil, ctx, o.x, o.y, (if big then 18 else 11), JS.arr({[0] = JS.arr({[0] = 0, "rgba(170, 255, 180, " .. JS.str((if big then 0.6 else 0.45)) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 255, 110, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				-- the tail: thick at the head, thinning out, white at its start
				for i = 1, (JS.len(tr) or 0/0) - 1 do
					local a = tr[i - 1]
					local b = tr[i]
					local q = i / (JS.len(tr) or 0/0)
					local w = math.floor((1 - q) * (if big then 2.5 else 1.6) + 0.5)
					for o2 = -w, w do
						ctx.globalAlpha = (1 - q) * (if o2 == 0 then 1 else 0.55)
						ctx.fillStyle = (if i < 3 and o2 == 0 then M.G.white else (if math.abs(o2) > 1 then M.G.deep else M.G.light))
						M_arena_pixfx.pixLine(nil, ctx, (a.x or 0/0) + nx * o2, (a.y or 0/0) + ny * o2, (b.x or 0/0) + nx * o2, (b.y or 0/0) + ny * o2)
					end
					-- two threads of sparkle twisting round it
					for _, s in JS.nextItem, JS.arr({[0] = 1, -1, length = 2}), -1 do
						local off = math.sin(i * 0.9 + (t or 0/0) * 22 * (s or 0/0)) * (if big then 4 else 3) * (s or 0/0)
						ctx.globalAlpha = (1 - q) * 0.9
						ctx.fillStyle = (if JS.truthy(math.fmod(i + math.floor((t or 0/0) * 30), 3)) then M.G.pale else M.G.white)
						ctx:fillRect(math.floor(((b.x or 0/0) + nx * off or 0/0) + 0.5), math.floor(((b.y or 0/0) + ny * off or 0/0) + 0.5), 1, 1)
					end
				end
				-- the shaft, the head, the fletching
				ctx.globalAlpha = 1
				local L = (if big then 9 else 7)
				for i = 0, L - 1e-9 do
					ctx.fillStyle = (if i < 2 then M.G.white else M.G.light)
					ctx:fillRect(math.floor((o.x or 0/0) - ux * i + 0.5), math.floor((o.y or 0/0) - uy * i + 0.5), 1, 1)
				end
				ctx.fillStyle = M.G.white
				for _, s in JS.nextItem, JS.arr({[0] = 1, -1, length = 2}), -1 do
					M_arena_pixfx.pixLine(nil, ctx, o.x, o.y, (o.x or 0/0) - ux * 3 + nx * 2 * (s or 0/0), (o.y or 0/0) - uy * 3 + ny * 2 * (s or 0/0))
				end
				ctx.fillStyle = M.G.mid
				for _, s in JS.nextItem, JS.arr({[0] = 1, -1, length = 2}), -1 do
					M_arena_pixfx.pixLine(nil, ctx, (o.x or 0/0) - ux * (L - 2), (o.y or 0/0) - uy * (L - 2), (o.x or 0/0) - ux * (L + 1) + nx * 2 * (s or 0/0), (o.y or 0/0) - uy * (L + 1) + ny * 2 * (s or 0/0))
				end
			end)
	end

	-- Where one bursts or hits: a flash, two rings going out, a star of rays turning, motes thrown off. k: 0 .. 1.
	M.drawArrowRing = function(self, ctx, o, k)
		local s = (if o.small and o.small ~= 0 and o.small ~= "" then 0.55 else 1)
		local e = M.ease(nil, k)
		local X = math.floor((o.x or 0/0) + 0.5)
		local Y = math.floor((o.y or 0/0) + 0.5)
		M_arena_pixfx.glowAt(nil, ctx, X, Y, (40 * (1 - (k or 0/0)) + 6) * s, JS.arr({[0] = JS.arr({[0] = 0, "rgba(190, 255, 200, " .. JS.str(0.7 * (1 - (k or 0/0))) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(60, 255, 110, 0)", length = 2})), length = 2}))
		M.lit(nil, ctx, function(_)
				ctx.globalAlpha = 1 - (k or 0/0)
				ctx.fillStyle = (if (k or 0/0) < 0.3 then M.G.white else M.G.mid)
				M_arena_pixfx.pixArc(nil, ctx, X, Y, (5 + (e or 0/0) * 28) * s, (5 + (e or 0/0) * 28) * s, 0, 0, 6.283185307179586)
				ctx.fillStyle = M.G.light
				M_arena_pixfx.pixArc(nil, ctx, X, Y, (3 + (e or 0/0) * 16) * s, (3 + (e or 0/0) * 16) * s, 0, 0, 6.283185307179586)
				for q = 0, 7 do
					local a = q * 3.141592653589793 / 4 + (e or 0/0) * 0.6
					local r0 = (3 + (e or 0/0) * 8) * s
					local r1 = r0 + (if JS.truthy(math.fmod(q, 2)) then 6 else 12) * (1 - (k or 0/0) * 0.5) * s
					ctx.fillStyle = (if JS.truthy(math.fmod(q, 2)) then M.G.mid else M.G.pale)
					M_arena_pixfx.pixLine(nil, ctx, X + math.cos(a) * r0, Y + math.sin(a) * r0, X + math.cos(a) * r1, Y + math.sin(a) * r1)
				end
				for i = 0, 11 do
					local a = (M.hash(nil, i, 1, math.floor((o.x or 0/0))) or 0/0) * 6.28
					local d = (4 + (e or 0/0) * (14 + (M.hash(nil, i, 2, math.floor((o.y or 0/0))) or 0/0) * 18)) * s
					ctx.fillStyle = (if JS.truthy(math.fmod(i, 3)) then M.G.light else M.G.white)
					ctx:fillRect(math.floor(X + math.cos(a) * d + 0.5), math.floor(Y + math.sin(a) * d + (e or 0/0) * (e or 0/0) * 6 + 0.5), 1, 1)
				end
				if (k or 0/0) < 0.12 then
					ctx.globalAlpha = 1 - (k or 0/0) / 0.12
					ctx.fillStyle = M.G.white
					ctx:fillRect(X - 3, Y - 3, 7, 7)
				end
			end)
	end
end
local function run()
	M.hash = function(_, a, b, c)
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	M.ease = function(_, k) return 1 - (1 - math.min(1, math.max(0, (k or 0/0)))) ^ 3 end
	M.G = JS.ordered({white = "#ffffff", pale = "#d8ffd8", light = "#9cff9c", mid = "#5aff7a", deep = "#2ad05a", dark = "#128a3a"}, {"white", "pale", "light", "mid", "deep", "dark"})
	M.lit = function(_, ctx, fn)
			ctx:save()
			ctx.globalCompositeOperation = "lighter"
			fn(nil)
			ctx:restore()
		end
end
return hoist, run
end
