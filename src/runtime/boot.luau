-- Puts the game's modules (src/game, made by tools/build.js) together and starts them.
--   load(name): a ModuleScript from src/game, required.    native: { ["arena/net.js"] = function(JS, G, R) ... }
--   host: { width, height, dpr, touch, storage = { get, set } }
return function(JS, G, CV, load, native, host)
	------------------------------------------------------------ what's left of a browser
	JS.eventTarget(G)
	local screen = CV.new(host.width, host.height)
	JS.eventTarget(screen)
	screen.style = {}
	G.hostScroll = function(_, x, y) return { x = math.floor(x + 0.5), y = math.floor(y + 0.5) } end
	G.hostPhase = function() end
	-- boxes and words as things of Roblox's own: only when the screen's in layers (layers.luau); if not, they're drawn
	G.hostBox = function() return false end
	G.hostText = function() return false end
	G.hostTextWidth = function() return nil end
	G.hostUnit = function() end
	G.document = JS.eventTarget({
		hidden = false,
		fullscreenElement = true,
		documentElement = { style = {}, requestFullscreen = function() end },
		body = { style = {}, appendChild = function() end },
		head = { appendChild = function() end },
		getElementById = function() return screen end,
		createElement = function(_, kind) return if kind == "canvas" then CV.new() else {} end,
	})
	local function size()
		G.innerWidth, G.innerHeight, G.devicePixelRatio = host.width / host.dpr, host.height / host.dpr, host.dpr
	end
	size()
	G.window = G
	G.navigator = { userAgent = if host.touch then "Mobile" else "Roblox", maxTouchPoints = if host.touch then 5 else 0, standalone = true }
	G.location = { search = "", hash = "", href = "" }
	G.matchMedia = function() return { matches = host.touch and true or false, addEventListener = function() end } end
	G.localStorage = {
		getItem = function(_, k) return host.storage.get(k) end,
		setItem = function(_, k, v) host.storage.set(k, JS.str(v)) end,
		removeItem = function(_, k) host.storage.set(k, nil) end,
	}
	local session = {}
	G.sessionStorage = { getItem = function(_, k) return session[k] end, setItem = function(_, k, v) session[k] = JS.str(v) end }
	G.Worker = { new = function() return { postMessage = function() end } end }
	G.Blob = { new = function() return {} end }
	G.URL = { createObjectURL = function() return "" end, new = function() return {} end }
	G.prompt = function(_, text, was) return host.prompt and host.prompt(text, was) or nil end

	------------------------------------------------------------ the pictures
	local b64 = {}
	for i = 1, 64 do b64[string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i)] = i - 1 end
	local function decode(s, n)
		local buf, o = buffer.create(n), 0
		for i = 1, #s, 4 do
			local a, b, c, d = string.byte(s, i, i + 3)
			local v = b64[a] * 262144 + b64[b] * 4096 + (b64[c] or 0) * 64 + (b64[d] or 0)
			buffer.writeu8(buf, o, bit32.rshift(v, 16))
			if o + 1 < n then buffer.writeu8(buf, o + 1, bit32.band(bit32.rshift(v, 8), 255)) end
			if o + 2 < n then buffer.writeu8(buf, o + 2, bit32.band(v, 255)) end
			o += 3
		end
		return buf
	end
	-- each picture's one colour table and a byte or two a pixel (see tools/build.js)
	local art = {}
	local function picture(src)
		if not next(art) then for i = 1, 99 do local m = load("art_" .. i); if not m then break end for k, v in m do art[k] = v end end end
		local a = art[src]
		if not a then return nil end
		local w, h = a[1], a[2]
		local pal, idx = decode(a[3], a[4] * 4), decode(a[5], w * h)
		local buf = buffer.create(w * h * 4)
		for i = 0, w * h - 1 do buffer.writeu32(buf, i * 4, buffer.readu32(pal, buffer.readu8(idx, i) * 4)) end
		return CV.fromBuffer(w, h, buf)
	end
	G.hostImage = function(_, src) return G.Promise:resolve(picture(src) or error("no picture " .. tostring(src))) end
	G.hostPicture = function(_, src) return picture(src) end

	------------------------------------------------------------ the modules
	local R = setmetatable({}, { __index = function(t, k) local m = {}; rawset(t, k, m); return m end })
	local runs = {}
	for _, m in load("manifest") do
		if m.native then
			local f = native[m.name]
			if f then f(JS, G, R[m.name], R) end
		else
			for _, p in m.parts do
				local hoist, run = load(p)(JS, G, R)
				hoist()
				runs[#runs + 1] = { p, run }
			end
		end
	end
	local app = { screen = screen, R = R }
	function app.start(each)   -- (may wait: call it from a coroutine; `each` is told what's about to run)
		for i, r in runs do
			if each then each(r[1], i, #runs) end
			r[2]()
		end
	end
	function app.resize(w, h, dpr)
		host.width, host.height, host.dpr = w, h, dpr
		size()
		G.fire("resize", {})
	end
	return app
end
