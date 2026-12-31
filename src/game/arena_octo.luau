-- arena/octo.js: made from ProjectZ by tools/build.js. Changes here are lost at the next build.
--!nocheck
--!optimize 2
return function(JS, G, R)
local M = R["arena/octo.js"]
local M_combat_gunart = R["combat/gunart.js"]
local M_arena_pixfx = R["arena/pixfx.js"]
local function hoist()
	-- a disc of whole pixels
	M.disc = function(self, ctx, x, y, r, col)
		ctx.fillStyle = col
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local R_ = math.ceil((r or 0/0))
		for dy = -R_, R_ do
			local w = math.floor(math.sqrt(math.max(0, (r or 0/0) * (r or 0/0) - dy * dy)) + 0.5)
			ctx:fillRect(X - w, Y + dy, w * 2 + 1, 1)
		end
	end

	-- One plate of an arm at (x, y), lying along (ux, uy): hl long either side of its middle, hw wide either side. Worked
	-- out pixel by pixel so it's crisp at any angle: lit along its top edge, shadowed along the bottom, a darker band at
	-- each end where it meets the next.
	M.plate = function(self, ctx, x, y, ux, uy, hl, hw)
		local nx = -(uy or 0/0)
		local ny = ux
		local R_ = math.ceil(math.max((hl or 0/0), (hw or 0/0))) + 1
		local X = math.floor((x or 0/0) + 0.5)
		local Y = math.floor((y or 0/0) + 0.5)
		local up = (if (ny or 0/0) < 0 then 1 else -1)
		for dy = -R_, R_ do
			for dx = -R_, R_ do
				local px = X + dx + 0.5 - (x or 0/0)
				local py = Y + dy + 0.5 - (y or 0/0)
				local al = px * (ux or 0/0) + py * (uy or 0/0)
				local ac = px * nx + py * (ny or 0/0)
				if math.abs(al) > (hl or 0/0) or math.abs(ac) > (hw or 0/0) then
					continue
				end
				if math.abs(al) > (hl or 0/0) - 0.7 and math.abs(ac) > (hw or 0/0) - 0.7 then
					continue
				end
				local side = ac * up
				ctx.fillStyle = (if math.abs(al) > (hl or 0/0) - 0.9 then "#353c46" else (if side > (hw or 0/0) - 1.1 then "#b4c0cc" else (if side < -(hw or 0/0) + 1.1 then "#262c34" else (if side > 0 then "#6c7682" else "#56606c"))))
				ctx:fillRect(X + dx, Y + dy, 1, 1)
			end
		end
	end

	-- The arms, behind the body: a curve from the back to each claw, a dark spine along it, plates along that - big at the
	-- root, smaller to the claw.
	M.drawOctoArms = function(self, ctx, f)
		local m = f.octo
		local root = M.octoRoot(nil, f)
		local t = f.game.time
		m.arms:forEach(function(_, a, i)
				local tip = f:octoTip(i)
				-- the curve: up and back off the shoulders first, then round to the claw
				local cx = (root.x or 0/0) - (f.facing or 0/0) * (10 + (i or 0/0) * 3) + math.sin(((t or 0/0) * 1.7 + (i or 0/0) or 0/0)) * 3
				local cy = (root.y or 0/0) - 20 - math.fmod((i or 0/0), 2) * 6 + math.cos((t or 0/0) * 1.3 + (i or 0/0) * 2) * 2
				local at = function(_, q)
						local u = 1 - (q or 0/0)
						return {x = u * u * (root.x or 0/0) + 2 * u * (q or 0/0) * cx + (q or 0/0) * (q or 0/0) * (tip.x or 0/0), y = u * u * (root.y or 0/0) + 2 * u * (q or 0/0) * cy + (q or 0/0) * (q or 0/0) * (tip.y or 0/0)}
					end
				local len = JS.hypot((tip.x or 0/0) - (root.x or 0/0), (tip.y or 0/0) - (root.y or 0/0)) + JS.hypot(cx - (root.x or 0/0), cy - (root.y or 0/0)) * 0.5
				if len < 3 then
					return
				end
				-- the spine, dark, in the seams
				local n = math.max(4, math.ceil(len / 2))
				for j = 0, n do
					local p = at(nil, j / n)
					M.disc(nil, ctx, p.x, p.y, 2.2 - j / n * 0.9, "#0d1014")
				end
				-- the plates, root to claw
				local segs = math.max(2, math.floor(len / 4.6 + 0.5))
				do
					for j = 0, segs - 1e-9 do
						local q = (j + 0.5) / segs
						local p = at(nil, q)
						local p2 = at(nil, math.min(1, q + 0.02))
						local p1 = at(nil, math.max(0, q - 0.02))
						local dx = (p2.x or 0/0) - (p1.x or 0/0)
						local dy = (p2.y or 0/0) - (p1.y or 0/0)
						local d
						do
							local _t1 = JS.hypot(dx, dy)
							d = (if _t1 and _t1 ~= 0 and _t1 == _t1 then _t1 else 1)
						end
						M.plate(nil, ctx, p.x, p.y, dx / d, dy / d, 1.9, 3.3 - q * 1.4)
					end
				end
				-- the root: a collar on the back
				M.disc(nil, ctx, root.x, root.y, 4, "#0d1014")
				M.disc(nil, ctx, root.x, root.y, 3, "#5d6773")
				ctx.fillStyle = "#b4c0cc"
				ctx:fillRect(math.floor((root.x or 0/0) + 0.5) - 1, math.floor((root.y or 0/0) + 0.5) - 2, 3, 1)
			end)
	end

	-- Each gun as it's held - grip at the claw, pointing where you aim, turned over when that's left so it's the right way
	-- up. Then the claw round it.
	M.drawOctoGuns = function(self, ctx, f, weapons)
		local m = f.octo
		m.arms:forEach(function(_, a, i)
				local tip = f:octoTip(i)
				local def = weapons[a.key]
				local ux = math.cos((tip.ang or 0/0))
				local uy = math.sin((tip.ang or 0/0))
				if JS.truthy(JS.get(tip, "held", "get_held")) then
					ctx:save()
					ctx:translate(math.floor((tip.x or 0/0) + 0.5), math.floor((tip.y or 0/0) + 0.5))
					ctx:rotate(tip.ang)
					if ux < 0 then
						ctx:scale(1, -1)
					end
					if (tip.grow or 0/0) < 1 then
						ctx.globalAlpha = tip.grow
					end
					local art = M_combat_gunart.GUN_ART[def.art]
					do
						local _t5 = ctx
						local _t6 = def.art
						local _t2
						if (a.kick or 0/0) > 0.5 then
							local _t1 = art.slide and art.slide.travel
							_t2 = (if _t1 ~= nil then _t1 else 0)
						else
							_t2 = 0
						end
						local _t4
						if (a.kick or 0/0) > 0.5 then
							local _t3 = art.bolt and art.bolt.travel
							_t4 = (if _t3 ~= nil then _t3 else 0)
						else
							_t4 = 0
						end
						M_combat_gunart.drawGun(nil, _t5, _t6, {magDrop = 0, slide = _t2, bolt = _t4, trigger = (if (a.kick or 0/0) > 0.5 then 1 else 0)})
					end
					ctx:restore()
				end
				-- the claw: three steel fingers closed round the grip (open, with nothing in it)
				local fx = math.floor((tip.x or 0/0) + 0.5)
				local fy = math.floor((tip.y or 0/0) + 0.5)
				local open = (if JS.truthy(JS.get(tip, "held", "get_held")) then 0.7 else 1.1)
				for _, da in JS.nextItem, JS.arr({[0] = -open, open, 3.141592653589793, length = 3}), -1 do
					local b = (tip.ang or 0/0) + (da or 0/0)
					ctx.fillStyle = "#0d1014"
					M_arena_pixfx.pixLine(nil, ctx, fx, fy + 1, fx + math.cos((b or 0/0)) * 4, fy + math.sin((b or 0/0)) * 4 + 1)
					ctx.fillStyle = "#9aa6b4"
					M_arena_pixfx.pixLine(nil, ctx, fx, fy, fx + math.cos((b or 0/0)) * 4, fy + math.sin((b or 0/0)) * 4)
				end
				M.disc(nil, ctx, fx - ux * 2, fy - uy * 2, 2, "#2a3038")
			end)
	end

	-- After the lighting: the red eye in each claw, going out as the arms draw in; a gun coming into being - a box of light
	-- round where it'll be, a line sweeping across it, sparks.
	M.drawOctoGlow = function(self, ctx, f, t)
		local m = f.octo
		local tick = math.floor((t or 0/0) * 20)
		m.arms:forEach(function(_, a, i)
				local tip = f:octoTip(i)
				local ex = math.floor((tip.x or 0/0) - math.cos((tip.ang or 0/0)) * 2 + 0.5)
				local ey = math.floor((tip.y or 0/0) - math.sin((tip.ang or 0/0)) * 2 + 0.5)
				local pulse = 0.7 + 0.3 * math.sin(((t or 0/0) * 6 + (i or 0/0) or 0/0))
				local eye = 1 - (tip.gone or 0/0)
				if eye > 0 then
					M_arena_pixfx.glowAt(nil, ctx, ex, ey, 7, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 60, 40, " .. JS.str(0.5 * pulse * eye) .. ")", length = 2}), (JS.arr({[0] = 1, "rgba(255, 40, 20, 0)", length = 2})), length = 2}))
					ctx.globalAlpha = eye
					ctx.fillStyle = "#ff3a2a"
					ctx:fillRect(ex, ey, 1, 1)
					ctx.globalAlpha = 1
				end
				if not ((tip.grow or 0/0) > 0 and (tip.grow or 0/0) < 1) or (m.gone or 0/0) >= 0 then
					return
				end
				local k = tip.grow
				local w = 30
				local h = 10
				local x0 = -8
				local line = x0 + (k or 0/0) * w
				M_arena_pixfx.glowAt(nil, ctx, (tip.x or 0/0) + math.cos((tip.ang or 0/0)) * (line + 2), (tip.y or 0/0) + math.sin((tip.ang or 0/0)) * (line + 2), 14, JS.arr({[0] = JS.arr({[0] = 0, "rgba(255, 140, 80, 0.5)", length = 2}), (JS.arr({[0] = 1, "rgba(255, 80, 40, 0)", length = 2})), length = 2}))
				ctx:save()
				ctx.globalCompositeOperation = "lighter"
				ctx:translate(math.floor((tip.x or 0/0) + 0.5), math.floor((tip.y or 0/0) + 0.5))
				ctx:rotate(tip.ang)
				-- the box round it, flickering
				ctx.globalAlpha = (1 - (k or 0/0) * 0.6) * (if JS.truthy(math.fmod(tick, 3)) then 1 else 0.5)
				ctx.fillStyle = "#ff8a5a"
				for _, _v in JS.nextItem, JS.arr({[0] = JS.arr({[0] = x0, -h / 2, w, 1, length = 4}), JS.arr({[0] = x0, h / 2, w, 1, length = 4}), JS.arr({[0] = x0, -h / 2, 1, h, length = 4}), (JS.arr({[0] = x0 + w, -h / 2, 1, h + 1, length = 4})), length = 4}), -1 do
					local x, y, ww, hh = _v[0], _v[1], _v[2], _v[3]
					ctx:fillRect(x, y, ww, hh)
				end
				-- the line sweeping along it
				ctx.globalAlpha = 1
				ctx.fillStyle = "#ffffff"
				ctx:fillRect(math.floor(line + 0.5), -h / 2, 1, h + 1)
				ctx.fillStyle = "#ffb080"
				ctx:fillRect(math.floor(line + 0.5) - 1, -h / 2, 1, h + 1)
				-- sparks off the line
				ctx.globalAlpha = 0.8
				for j = 0, 8 do
					ctx.fillStyle = (if JS.truthy(math.fmod(j, 3)) then "#ff6a3a" else "#ffffff")
					ctx:fillRect(math.floor(line + ((M.hash(nil, i, j, tick) or 0/0) - 0.5) * 3 + 0.5), math.floor(-h / 2 + (M.hash(nil, j, i, tick) or 0/0) * h + 0.5), 1, 1)
				end
				ctx:restore()
			end)
	end
end
local function run()
	M.hash = function(_, a, b, c)
			local v = math.sin((a or 0/0) * 127.1 + (b or 0/0) * 311.7 + (c or 0/0) * 74.7) * 43758.5453
			return v - math.floor(v)
		end
	-- Where the shoulders' root is, for f: the arms come out of the upper back.
	M.octoRoot = function(_, f) return {x = (f.x or 0/0) - (f.facing or 0/0) * 3, y = (JS.add(f.y, f.pose.body) or 0/0) - 17} end
end
return hoist, run
end
