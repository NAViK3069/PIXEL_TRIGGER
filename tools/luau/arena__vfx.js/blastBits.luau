function(self, ctx, e, t, pal)
	-- The sparks are little pictures, made once for each way they can fly (in 48) and how long they are.
	local CV = JS.CV
	local floor, exp, sqrt, sin, cos = math.floor, math.exp, math.sqrt, math.sin, math.cos
	local Pc = M.PAL[pal] or M.PAL.fire
	if not M.PAL[pal] then pal = "fire" end
	local ex0, ey0 = e.x, e.y
	local was, all, min = ctx.globalCompositeOperation, ctx.globalAlpha, math.min
	ctx.globalCompositeOperation = "lighter"
	for _, p in JS.of(e.parts.streak) do
		local tl = t - p.delay
		if tl >= 0 and tl <= p.life then
			local dr, vx, vy = p.drag, cos(p.a) * p.sp, sin(p.a) * p.sp
			local k = exp(-dr * tl)
			local gg = p.g / dr
			local x, y = ex0 + vx / dr * (1 - k), ey0 + vy / dr * (1 - k) + gg * (tl - (1 - k) / dr)
			local cx, cy = vx * k, vy * k + gg * (1 - k)
			local sp = sqrt(cx * cx + cy * cy)
			local L = floor(math.min(14, sp * 0.03) / 2 + 0.5) * 2
			local young = if tl / p.life < 0.5 then 0 else 1
			local way = floor(math.atan2(cy, cx) / 6.2831853 * 48 + 0.5) % 48
			local c = CV.keep("spark" .. pal .. way .. "," .. L .. "," .. young, 32, 32, function(g)
				local ux, uy = cos(way / 48 * 6.2831853), sin(way / 48 * 6.2831853)
				for i = L, 0, -1 do
					g.fillStyle = if i < 2 then Pc[young] elseif i < L * 0.5 then Pc[2] else Pc[4]
					g:fillRect(16 - floor(ux * i + 0.5), 16 - floor(uy * i + 0.5), 1, 1)
				end
			end)
			ctx.globalAlpha = all * min(1, (1 - tl / p.life) * 3)      -- (gone gradually)
			ctx:drawImage(c, floor(x + 0.5) - 16, floor(y + 0.5) - 16)
		end
	end
	for _, p in JS.of(e.parts.ember) do
		local tl = t - p.delay
		if tl >= 0 and tl <= p.life then
			local q = tl / p.life
			-- (glowing and dimming as it drifts, less and less of it)
			local tick = floor(tl * 9)
			local on = tl * 9 - tick
			local lit = M.ph(nil, tick, p.wob * 100, e.seed) * (1 - on) + M.ph(nil, tick + 1, p.wob * 100, e.seed) * on
			ctx.globalAlpha = all * min(1, (1 - q) * 2.2) * (0.55 + 0.45 * lit)
			do
				local dr = p.drag
				local k = 1 - exp(-dr * tl)
				local x = ex0 + cos(p.a) * p.sp / dr * k + sin(tl * 5 + p.wob) * 3
				local y = ey0 + sin(p.a) * p.sp / dr * k + p.g / dr * (tl - k / dr)
				ctx.fillStyle = Pc[if q < 0.4 then 1 elseif q < 0.7 then 2 else 3]
				ctx:fillRect(floor(x + 0.5), floor(y + 0.5), 1, 1)
			end
		end
	end
	ctx.globalCompositeOperation, ctx.globalAlpha = was, all
end
