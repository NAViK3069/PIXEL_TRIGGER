function(self, key, o, rules, leave)
	-- As the original, but a field that's become null is a field that's gone, in Lua: so what each kind of thing has ever
	-- had is remembered, and what's gone since goes out as JS.null.
	local N, SKIP, null = M.N, M.SKIP, JS.null
	rules = rules or {}
	local first = not N.sent:has(key)
	local last, out = N.sent:get(key) or {}, {}
	M._known = M._known or setmetatable({}, { __mode = "k" })
	local kind = getmetatable(key) or key
	local known = M._known[kind]
	if not known then
		known = {}
		M._known[kind] = known
		if rules == M.F_RULES then for _, l in { M.AUTH_KEYS, M.SKILL_KEYS } do for _, k in JS.of(l) do known[k] = true end end end
	end
	local function send(k, v)
		local rule = rules[k]
		if type(v) == "number" then
			if v < 0 and M.CLAMPED:has(k) then v = 0 end
			if type(rule) == "number" and rule > 0 then v = math.floor(v / rule + 0.5) * rule end
		end
		if rule then
			local h = "#" .. k
			local seen = last[h]
			last[h] = v
			if not first then
				if rule == "once" then return end
				-- (null counts as 0 when it's compared)
				local a = if type(v) == "number" then v elseif v == true then 1 else 0
				local b = if type(seen) == "number" then seen elseif seen == true then 1 else 0
				if rule == "up" and not (a < b) then return end
				if rule == "down" and not (a > b) then return end
				if rule == "run" and not (a < b or (a >= 0) ~= (b >= 0)) then return end
			end
		end
		if v == nil then
			if last[k] ~= "null" then out[k] = null; last[k] = "null" end
			return
		end
		if k == "roll" and v then v = { t = v.t, dir = v.dir, spin = v.spin } end
		local s = M.ser(nil, v, 1)
		if s == nil then return end
		local j = G.JSON:stringify(s)
		-- (what's told by a rule has started again: said even if it's the same number as last time, or a second hit's flash,
		-- a second shot's kick, wouldn't be seen by the others)
		if last[k] ~= j or (not first and type(rule) == "string") then out[k] = s; last[k] = j end
	end
	for _, k in JS.keyList(o) do
		if type(k) == "string" and not SKIP:has(k) and (string.byte(k) ~= 95 or k == "_reserve") and not (leave and leave:has(k)) then
			known[k] = true
			local v = o[k]
			if type(v) ~= "function" then send(k, v) end
		end
	end
	for k in known do
		if o[k] == nil and not (leave and leave:has(k)) then send(k, nil) end
	end
	-- (a reload cut short just as the mag came out: the others may have gone a moment further with it, and have it out)
	if out.reload ~= nil and rules == M.GUN_RULES and o.magless ~= nil then out.magless = o.magless end
	N.sent:set(key, last)
	return out
end
