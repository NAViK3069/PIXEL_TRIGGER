-- Where a frame's time goes, by function (its own time, not what it calls). Only used in Studio, for testing.
-- (spikes: only the worst few frames, one by one)
return function(app, CV, frames, spikes)
	local clock = os.clock
	local function JS_stat() return app.stat end
	local own, all, calls = {}, {}, {}
	local stack, top = { 0 }, 1   -- (time spent in what each one called)
	local undo = {}
	local function wrap(t, k, name)
		local f = t[k]
		if type(f) ~= "function" then return end
		own[name], all[name], calls[name] = 0, 0, 0
		local function finish(t0, ...)
			local d = clock() - t0
			own[name] += d - stack[top]
			all[name] += d
			calls[name] += 1
			stack[top] = nil
			top -= 1
			stack[top] += d
			return ...
		end
		t[k] = function(...)
			top += 1
			stack[top] = 0
			return finish(clock(), f(...))
		end
		undo[#undo + 1] = function() t[k] = f end
	end
	for mod, M in app.R do
		local short = string.gsub(string.gsub(mod, "%.js$", ""), "^arena/", "")
		for k, v in M do
			if type(v) == "function" then wrap(M, k, short .. "." .. k)
			elseif type(v) == "table" and rawget(v, "prototype") and rawget(v, "meta") then
				for m, f in v.prototype do if type(f) == "function" and m ~= "constructor" then wrap(v.prototype, m, short .. "." .. k .. ":" .. m) end end
			end
		end
	end
	local Ctx = getmetatable(app.screen:getContext("2d")).__index
	local long = { 0, "" }       -- (the longest single call in this frame, and what it was)
	if spikes then for _, k in { "fillRect", "drawImage" } do
		local f = Ctx[k]
		Ctx[k] = function(self, a, b, c, d, ...)
			local h0, t0 = gcinfo(), clock()
			f(self, a, b, c, d, ...)
			local x = clock() - t0
			if x > long[1] then
				local s = self.fillStyle
				long[1] = x
				long[2] = string.format("%s %.1f ms on %s(%dx%d) %s a %.2f b %.2f %s %s gc %d @%s", k, x * 1000, self.canvas._name or "?", self.canvas._w, self.canvas._h, self.globalCompositeOperation, self._a, self._b,
					if type(a) == "table" then "img " .. a._w .. "x" .. a._h else tostring(c) .. "x" .. tostring(d), if type(s) == "table" then "grad" else tostring(s), gcinfo() - h0, string.gsub(string.gsub(debug.traceback(nil, 2), "ReplicatedStorage%.", ""), "\n", "<"))
			end
		end
		undo[#undo + 1] = function() Ctx[k] = f end
	end end
	for _, k in { "fillRect", "drawImage", "fill", "stroke", "clip", "getImageData", "putImageData", "createRadialGradient", "save", "restore", "clearRect", "strokeRect" } do wrap(Ctx, k, "ctx:" .. k) end
	for _, k in { "shade", "clear", "image", "write", "keep", "hold", "keepTrim", "canvasFor" } do wrap(CV, k, "CV." .. k) end
	if CV.route then wrap(CV.route, "light", "layers.light"); wrap(CV.route, "finish", "layers.finish") end
	if CV.flips then wrap(CV.flips, "play", "flips.play") end
	local why, lately = {}, {}
	CV.why = function(kind, what, area)
		local where = string.match(debug.traceback(), "Game%.([%w_]+:%d+)") or "?"
		local k = kind .. " " .. what .. " " .. where
		local w = why[k] or { 0, 0 }
		why[k] = w
		w[1] += 1; w[2] += area
		if spikes then lately[#lately + 1] = k end
	end
	local s0 = table.clone(CV.stats)
	local worst = {}
	local before, st0, gc0 = {}, table.clone(CV.stats), gcinfo()
	for _ = 1, frames do
		task.wait()
		if spikes then
			local ms = JS_stat().last * 1000
			if #worst < 3 or ms > worst[#worst].ms then
				local d = {}
				for k, v in own do local x = v - (before[k] or 0); if x > 0.0003 then d[#d + 1] = { k, x, calls[k] - (before["#" .. k] or 0) } end end
				table.sort(d, function(a, b) return a[2] > b[2] end)
				-- (whole effects: what each drawing took with all it called)
				local w = {}
				for k, v in all do local x = v - (before["*" .. k] or 0); if x > 0.0012 and string.find(k, "%.draw%u") and not string.find(k, "^main%.drawW") and not string.find(k, "^main%.drawF") then w[#w + 1] = { k, x } end end
				table.sort(w, function(a, b) return a[2] > b[2] end)
				local t = {}
				for i = 1, math.min(4, #w) do t[i] = string.format("[%s %.1f]", w[i][1], w[i][2] * 1000) end
				for i = 1, math.min(5, #d) do t[#t + 1] = string.format("%s %.1f (%d)", d[i][1], d[i][2] * 1000, d[i][3]) end
				local e = {}
				for k, v in CV.stats do if v > st0[k] then e[#e + 1] = k .. " " .. v - st0[k] end end
				table.insert(worst, { ms = ms, text = string.format("%5.1f ms: %s | %s | heap %+d KB", ms, table.concat(t, ", "), table.concat(e, " "), gcinfo() - gc0) .. "\n        " .. string.sub(long[2], 1, 420) .. (if #lately > 0 then "\n        why " .. table.concat(lately, "; ") else "") })
				table.sort(worst, function(a, b) return a.ms > b.ms end)
				worst[4] = nil
			end
			for k, v in own do before[k] = v; before["#" .. k] = calls[k]; before["*" .. k] = all[k] end
			long = { 0, "" }
			table.clear(lately)
			st0, gc0 = table.clone(CV.stats), gcinfo()
		end
	end
	for _, u in undo do u() end
	if spikes then CV.why = nil; local t = {}; for i, w in worst do t[i] = w.text end; return table.concat(t, "\n") end
	local l = {}
	for k, v in own do if calls[k] > 0 then l[#l + 1] = k end end
	table.sort(l, function(a, b) return own[a] > own[b] end)
	local sum = 0
	for _, k in l do sum += own[k] end
	local out = { string.format("%d frames, %.1f ms a frame in the game", frames, sum * 1000 / frames) }
	for i = 1, math.min(12, #l) do local k = l[i]; out[#out + 1] = string.format("%6.2f own %6.2f all %7.1f x  %s", own[k] * 1000 / frames, all[k] * 1000 / frames, calls[k] / frames, k) end
	for k, v in CV.stats do out[#out + 1] = string.format("%s %.1f", k, (v - s0[k]) / frames) end
	CV.why = nil
	local wl = {}
	for k, w in why do wl[#wl + 1] = { k, w[1], w[2] } end
	table.sort(wl, function(a, b) return a[3] > b[3] end)
	for i = 1, math.min(30, #wl) do local w = wl[i]; out[#out + 1] = string.format("%6.1f x %8.0f px a frame  %s", w[2] / frames, w[3] / frames, w[1]) end
	return table.concat(out, "\n")
end
