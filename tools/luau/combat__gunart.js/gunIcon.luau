function(self, key, attach)
	-- (one picture for each gun as it's fitted out, however many of them there are)
	local CV = JS.CV
	local id = key
	if attach then
		local l = {}
		for k, v in attach do if type(v) == "string" then l[#l + 1] = k .. "=" .. v end end
		table.sort(l)
		id ..= ";" .. table.concat(l, ";")
	end
	local all = M._icons
	if not all then all = {}; M._icons = all end
	if all[id] then return all[id] end
	local R = M.RES
	local t = CV.keepTrim("gun:" .. id, 80 * R, 32 * R, function(g)
		local p = M.GUN_ART[key].src.points.grip
		g:translate(16 * R + p.x, 12 * R + p.y)
		M.drawGunFine(nil, g, key, { attach = attach or {} })
	end)
	t.c.res = R
	all[id] = t.c
	return t.c
end
