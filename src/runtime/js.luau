-- What JavaScript has and Luau hasn't, for the game code that tools/build.js turns into Luau.
--
--   Functions take `self` first, always: f(nil, a) is f(a), o:f(a) is o.f(a).
--   Arrays are tables from [0] up with their .length kept, and the array methods through their metatable.
--   undefined and null are both nil (JS.null stands in for null where the difference matters: net messages).

local JS = {}
local G = {}   -- the globals: document, Map, setTimeout...
JS.G = G
JS.debug = false
JS.null = table.freeze({})
G.hostNull = JS.null

local type, setmetatable, getmetatable, rawget, rawset, pairs, select = type, setmetatable, getmetatable, rawget, rawset, pairs, select
local floor, ceil, huge = math.floor, math.ceil, math.huge
local band, bor, bxor, lshift, rshift, arshift = bit32.band, bit32.bor, bit32.bxor, bit32.lshift, bit32.rshift, bit32.arshift
local nan = 0 / 0

---------------------------------------------------------------- numbers, text

local function truthy(v)
	return v and v ~= 0 and v ~= "" and v == v
end
JS.truthy = truthy

local function str(v)
	local t = type(v)
	if t == "string" then return v end
	if t == "number" then
		if v == 0 then return "0" end
		if v ~= v then return "NaN" end
		if v == huge then return "Infinity" elseif v == -huge then return "-Infinity" end
		if v % 1 == 0 and v < 1e15 and v > -1e15 then return string.format("%d", v) end
		return tostring(v)
	end
	if t == "boolean" then return v and "true" or "false" end
	if v == nil then return "undefined" end
	if v == JS.null then return "null" end
	if t == "table" then
		if v.message then return (v.name or "Error") .. ": " .. v.message end
		if v.join then return v:join(",") end
		return "[object Object]"
	end
	return tostring(v)
end
JS.str = str

function JS.num(v)
	local t = type(v)
	if t == "number" then return v end
	if t == "boolean" then return v and 1 or 0 end
	if t == "string" then
		if v == "" or not v:find("%S") then return 0 end
		return tonumber(v) or nan
	end
	if v == JS.null then return 0 end
	return nan
end
function JS.add(a, b)
	local ta, tb = type(a), type(b)
	if ta == "number" and tb == "number" then return a + b end
	if ta == "string" or tb == "string" then return str(a) .. str(b) end
	return JS.num(a) + JS.num(b)
end
function JS.typeof(v)
	local t = type(v)
	if t == "nil" then return "undefined" end
	if t == "table" then return rawget(v, "prototype") and "function" or "object" end
	if t == "userdata" then return "object" end
	return t
end

local function signed(v) return if v >= 2147483648 then v - 4294967296 else v end
local function word(v)   -- any number, as 32 bits
	if v ~= v or v == huge or v == -huge then return 0 end
	return (if v >= 0 then floor(v) else ceil(v)) % 4294967296
end
function JS.int(v)
	if v < 2147483648 and v > -2147483649 then return if v >= 0 then floor(v) else ceil(v) end
	return signed(word(v))
end
function JS.band(a, b) return signed(band(word(a), word(b))) end
function JS.bor(a, b) return signed(bor(word(a), word(b))) end
function JS.bxor(a, b) return signed(bxor(word(a), word(b))) end
function JS.bnot(a) return signed(bit32.bnot(word(a))) end
function JS.shl(a, b) return signed(lshift(word(a), b % 32)) end
function JS.sar(a, b) return signed(arshift(word(a), b % 32)) end
function JS.shr(a, b) return rshift(word(a), b % 32) end
function JS.imul(a, b)
	a, b = word(a), word(b)
	local ah, al = rshift(a, 16), band(a, 65535)
	return signed((((ah * b) % 65536) * 65536 + al * b) % 4294967296)
end
function JS.trunc(v) return if v >= 0 then floor(v) else ceil(v) end
function JS.cbrt(v) return if v < 0 then -((-v) ^ (1 / 3)) else v ^ (1 / 3) end
function JS.log2(v) return math.log(v, 2) end
function JS.hypot(a, b, c)
	if c then return math.sqrt(a * a + b * b + c * c) end
	return math.sqrt(a * a + b * b)
end

---------------------------------------------------------------- arrays

local AP = {}   -- their methods
local AMT = { __index = AP }
JS.arrayMeta = AMT
local function arr(t) return setmetatable(t, AMT) end
JS.arr = arr
local function isArray(v) return type(v) == "table" and getmetatable(v) == AMT end
JS.isArray = isArray
local function empty() return setmetatable({ length = 0 }, AMT) end

function JS.pack(...)
	local n = select("#", ...)
	local src, t = { ... }, { length = n }
	for i = 1, n do t[i - 1] = src[i] end
	return arr(t)
end
local iterable
function JS.unpack(a)
	if a == nil then return end
	if getmetatable(a) ~= AMT then a = iterable(a) end
	return table.unpack(a, 0, a.length - 1)
end
function JS.set(o, k, v)
	o[k] = v
	if type(k) == "number" then
		local n = rawget(o, "length")
		if n and k >= n then o.length = k + 1 end
	end
end
function JS.setLength(o, n)
	for i = n, o.length - 1 do o[i] = nil end
	o.length = n
end
function JS.len(v)
	if type(v) == "string" then return #v end
	if type(v) == "table" then return v.length end
	return if type(v) == "function" then 0 elseif v == nil then error("length of undefined", 2) else nil
end
function JS.charAt(s, k)
	if type(s) ~= "string" then return s[k] end
	if k == "length" then return #s end
	if k < 0 or k >= #s then return nil end
	return string.sub(s, k + 1, k + 1)
end

local function nextItem(a, i)
	i += 1
	if i < a.length then return i, a[i] end
	return nil
end
JS.nextItem = nextItem

function AP:push(...)
	local n, c = self.length, select("#", ...)
	if c == 1 then
		self[n] = (...)
	else
		local v = { ... }
		for i = 1, c do self[n + i - 1] = v[i] end
	end
	self.length = n + c
	return n + c
end
function AP:pop()
	local n = self.length
	if n == 0 then return nil end
	local v = self[n - 1]
	self[n - 1] = nil
	self.length = n - 1
	return v
end
function AP:shift()
	local n = self.length
	if n == 0 then return nil end
	local v = self[0]
	for i = 1, n - 1 do self[i - 1] = self[i] end
	self[n - 1] = nil
	self.length = n - 1
	return v
end
function AP:unshift(...)
	local c, n, v = select("#", ...), self.length, { ... }
	for i = n - 1, 0, -1 do self[i + c] = self[i] end
	for i = 1, c do self[i - 1] = v[i] end
	self.length = n + c
	return n + c
end
local function clampIndex(i, n, d)
	if i == nil then return d end
	i = JS.trunc(i)
	if i < 0 then return math.max(0, n + i) end
	return math.min(i, n)
end
function AP:slice(a, b)
	local n = self.length
	a, b = clampIndex(a, n, 0), clampIndex(b, n, n)
	local t, m = {}, 0
	for i = a, b - 1 do t[m] = self[i]; m += 1 end
	t.length = m
	return arr(t)
end
function AP:splice(at, count, ...)
	local n = self.length
	at = clampIndex(at, n, 0)
	count = if count == nil then n - at else math.max(0, math.min(n - at, count))
	local gone, c, v = { length = count }, select("#", ...), { ... }
	for i = 0, count - 1 do gone[i] = self[at + i] end
	local d = c - count
	if d < 0 then
		for i = at + count, n - 1 do self[i + d] = self[i] end
		for i = n + d, n - 1 do self[i] = nil end
	elseif d > 0 then
		for i = n - 1, at + count, -1 do self[i + d] = self[i] end
	end
	for i = 1, c do self[at + i - 1] = v[i] end
	self.length = n + d
	return arr(gone)
end
function AP:map(f)
	local n = self.length
	local t = { length = n }
	for i = 0, n - 1 do t[i] = f(nil, self[i], i, self) end
	return arr(t)
end
function AP:filter(f)
	local t, m = {}, 0
	for i = 0, self.length - 1 do
		local v = self[i]
		if truthy(f(nil, v, i, self)) then t[m] = v; m += 1 end
	end
	t.length = m
	return arr(t)
end
function AP:forEach(f)
	local i = 0
	while i < self.length do f(nil, self[i], i, self); i += 1 end
end
function AP:some(f)
	for i = 0, self.length - 1 do if truthy(f(nil, self[i], i, self)) then return true end end
	return false
end
function AP:every(f)
	for i = 0, self.length - 1 do if not truthy(f(nil, self[i], i, self)) then return false end end
	return true
end
function AP:find(f)
	for i = 0, self.length - 1 do local v = self[i]; if truthy(f(nil, v, i, self)) then return v end end
	return nil
end
function AP:findIndex(f)
	for i = 0, self.length - 1 do if truthy(f(nil, self[i], i, self)) then return i end end
	return -1
end
function AP:findLast(f)
	for i = self.length - 1, 0, -1 do local v = self[i]; if truthy(f(nil, v, i, self)) then return v end end
	return nil
end
function AP:reduce(f, ...)
	local a, i = (...), 0
	if select("#", ...) == 0 then a = self[0]; i = 1 end
	for j = i, self.length - 1 do a = f(nil, a, self[j], j, self) end
	return a
end
function AP:indexOf(v)
	for i = 0, self.length - 1 do if self[i] == v then return i end end
	return -1
end
function AP:lastIndexOf(v)
	for i = self.length - 1, 0, -1 do if self[i] == v then return i end end
	return -1
end
function AP:includes(v)
	for i = 0, self.length - 1 do if self[i] == v then return true end end
	return false
end
function AP:at(i) return self[if i < 0 then self.length + i else i] end
function AP:join(sep)
	local t = {}
	for i = 0, self.length - 1 do local v = self[i]; t[i + 1] = if v == nil then "" else str(v) end
	return table.concat(t, sep or ",")
end
function AP:concat(...)
	local out = self:slice()
	for _, v in { ... } do
		if isArray(v) then for i = 0, v.length - 1 do out[out.length] = v[i]; out.length += 1 end else out:push(v) end
	end
	return out
end
function AP:fill(v, a, b)
	local n = self.length
	for i = clampIndex(a, n, 0), clampIndex(b, n, n) - 1 do self[i] = v end
	return self
end
function AP:reverse()
	local n = self.length
	for i = 0, floor(n / 2) - 1 do self[i], self[n - 1 - i] = self[n - 1 - i], self[i] end
	return self
end
function AP:sort(f)   -- (stable, as theirs is; and any order function will do)
	local n = self.length
	local before = if f then function(a, b) local r = f(nil, a, b); return type(r) == "number" and r > 0 end else function(a, b) return str(a) > str(b) end
	if n < 12 then
		for i = 1, n - 1 do
			local v, j = self[i], i - 1
			while j >= 0 and before(self[j], v) do self[j + 1] = self[j]; j -= 1 end
			self[j + 1] = v
		end
		return self
	end
	local a, b, w = {}, {}, 1
	for i = 0, n - 1 do a[i] = self[i] end
	while w < n do
		for lo = 0, n - 1, w * 2 do
			local mid, hi = math.min(lo + w, n), math.min(lo + w * 2, n)
			local i, j = lo, mid
			for k = lo, hi - 1 do
				if i < mid and (j >= hi or not before(a[i], a[j])) then b[k] = a[i]; i += 1 else b[k] = a[j]; j += 1 end
			end
		end
		a, b = b, a
		w *= 2
	end
	for i = 0, n - 1 do self[i] = a[i] end
	return self
end
function AP:flat()
	local out = empty()
	for i = 0, self.length - 1 do
		local v = self[i]
		if isArray(v) then for j = 0, v.length - 1 do out:push(v[j]) end else out:push(v) end
	end
	return out
end
function AP:flatMap(f) return self:map(f):flat() end
function AP:entries() return self:map(function(_, v, i) return arr({ [0] = i, v, length = 2 }) end) end
function AP:keys() return self:map(function(_, _, i) return i end) end
function AP:values() return self:slice() end
function AP:set(src, at)
	at = at or 0
	for i = 0, src.length - 1 do self[at + i] = src[i] end
end
function AP:subarray(a, b) return self:slice(a, b) end
function AP:toString() return self:join(",") end

function JS.concat(...)   -- [...a, ...b]
	local t, n = {}, 0
	for i = 1, select("#", ...) do
		local a = select(i, ...)
		if a == nil then error("spread of undefined") end
		if getmetatable(a) ~= AMT then a = iterable(a) end
		for j = 0, a.length - 1 do t[n] = a[j]; n += 1 end
	end
	t.length = n
	return arr(t)
end

local Array = { prototype = AP }
G.Array = Array
function Array:from(src, f)
	local out
	if isArray(src) then out = src:slice()
	elseif type(src) == "table" and not getmetatable(src) and src.length then out = arr({ length = src.length }) for i = 0, src.length - 1 do out[i] = src[i] end
	else out = iterable(src) end
	return if f then out:map(f) else out
end
function Array:isArray(v) return isArray(v) end
function Array:of(...) return JS.pack(...) end
Array.new = function(n, ...)
	if type(n) == "number" and select("#", ...) == 0 then return arr({ length = n }) end
	return JS.pack(n, ...)
end
setmetatable(Array, { __call = function(_, _, ...) return Array.new(...) end })

for _, name in { "Uint8Array", "Uint8ClampedArray", "Uint16Array", "Uint32Array", "Int8Array", "Int16Array", "Int32Array", "Float32Array", "Float64Array" } do
	G[name] = {
		prototype = AP,
		new = function(n)
			if type(n) == "table" then return n:slice() end
			local t = table.create(n, 0)
			t[n] = nil
			if n > 0 then t[0] = 0 end
			t.length = n
			return arr(t)
		end,
	}
end

---------------------------------------------------------------- objects

local ORDER = setmetatable({}, { __mode = "k" })
function JS.ordered(t, keys) ORDER[t] = keys; return t end

local function keyLess(a, b)
	local ta, tb = type(a), type(b)
	if ta ~= tb then return ta == "number" end
	if ta == "number" or ta == "string" then return a < b end
	return tostring(a) < tostring(b)
end
-- an object's own keys, in the order they were written where that's known (a Lua list)
local function keyList(o)
	local out = {}
	if o == nil then return out end
	if isArray(o) then for i = 0, o.length - 1 do out[i + 1] = i end return out end
	local known = ORDER[o]
	local seen
	if known then
		seen = {}
		for _, k in known do if rawget(o, k) ~= nil and not seen[k] then out[#out + 1] = k; seen[k] = true end end
	end
	local more = {}
	for k in pairs(o) do if not (seen and seen[k]) then more[#more + 1] = k end end
	if #more > 1 then table.sort(more, keyLess) end
	table.move(more, 1, #more, #out + 1, out)
	return out
end
JS.keyList = keyList

function JS.assign(t, ...)
	local ot = ORDER[t]
	for i = 1, select("#", ...) do
		local s = select(i, ...)
		if type(s) == "table" then
			if ot or ORDER[s] then
				if not ot then ot = {}; for k in pairs(t) do ot[#ot + 1] = k end ORDER[t] = ot end
				for _, k in keyList(s) do if t[k] == nil then ot[#ot + 1] = k end t[k] = s[k] end
			else
				for k, v in pairs(s) do t[k] = v end
			end
			local m = getmetatable(s)
			if m and rawget(m, "getters") and m.enumerable then for k, g in pairs(m.getters) do t[k] = g(s) end end
		end
	end
	return t
end
function JS.omit(o, names)
	local t = {}
	for k, v in pairs(o) do if not table.find(names, k) then t[k] = v end end
	return t
end
function JS.has(o, k)
	if o[k] ~= nil then return true end
	local m = getmetatable(o)
	return m ~= nil and type(m) == "table" and rawget(m, "getters") ~= nil and m.getters[k] ~= nil
end

-- An object with getters and setters of its own: through its metatable (what's in the table itself comes first).
local function dynamic(o)
	local m = getmetatable(o)
	if m and rawget(m, "own") == o then return m end
	local below = m and m.__index
	local getters, setters = {}, {}
	local d = { own = o, getters = getters, setters = setters, enumerable = true, class = m and m.class }
	d.__index = function(t, k)
		local g = getters[k]
		if g then return g(t) end
		if type(k) == "string" and string.sub(k, 1, 4) == "get_" then
			local gg = getters[string.sub(k, 5)]
			if gg then return gg end
		end
		if below == nil then return nil end
		if type(below) == "function" then return below(t, k) end
		return below[k]
	end
	d.__newindex = function(t, k, v)
		local s = setters[k]
		if s then s(t, v) elseif getters[k] then return else rawset(t, k, v) end
	end
	setmetatable(o, d)
	return d
end
function JS.accessors(o, get, set)
	local d = dynamic(o)
	for k, g in pairs(get) do d.getters[k] = g end
	for k, s in pairs(set) do d.setters[k] = s end
	return o
end
-- o.k, where o may be something of a class with a getter called k
function JS.get(o, k, gk)
	local v = o[k]
	if v == nil and type(o) == "table" then
		local g = o[gk]
		if g then return g(o) end
	end
	return v
end

local Object = {}
G.Object = Object
function Object:keys(o) local l = keyList(o); local t = { length = #l } for i, k in l do t[i - 1] = if type(k) == "number" then str(k) else k end return arr(t) end
function Object:values(o) local l = keyList(o); local t = { length = #l } for i, k in l do t[i - 1] = o[k] end return arr(t) end
function Object:entries(o) local l = keyList(o); local t = { length = #l } for i, k in l do t[i - 1] = arr({ [0] = k, o[k], length = 2 }) end return arr(t) end
function Object:fromEntries(e)
	local t, order = {}, {}
	e = iterable(e)
	for i = 0, e.length - 1 do local p = e[i]; order[i + 1] = p[0]; t[p[0]] = p[1] end
	ORDER[t] = order
	return t
end
function Object:assign(t, ...) return JS.assign(t, ...) end
function Object:freeze(o) return o end
function Object:create(proto, props)
	local o = setmetatable({}, { __index = proto })
	if proto then local m = getmetatable(proto); if m then getmetatable(o).class = rawget(m, "class") end end
	if props then for k, d in pairs(props) do Object.defineProperty(nil, o, k, d) end end
	return o
end
function Object:defineProperty(o, k, d)
	if d.get or d.set then
		rawset(o, k, nil)
		local m = dynamic(o)
		m.getters[k] = d.get or function() return nil end
		m.setters[k] = d.set
	else rawset(o, k, d.value) end
	return o
end
function Object:getPrototypeOf(o) local m = getmetatable(o); return m and m.__index end

function JS.entriesOf(o)
	local l, i = keyList(o), 0
	return function()
		i += 1
		local k = l[i]
		if k == nil then return nil end
		return k, o[k]
	end
end

---------------------------------------------------------------- classes

function JS.class(name, super)
	local proto = {}
	local C = { name = name, prototype = proto, super = super }
	if super then setmetatable(proto, { __index = super.prototype }); setmetatable(C, { __index = super }) end
	local meta = { __index = proto, class = C }
	proto.constructor = C
	C.meta = meta
	C.new = function(...)
		local o = setmetatable({}, meta)
		local ctor = C.ctor
		if ctor then ctor(o, ...) end
		return o
	end
	return C
end
function JS.instanceof(o, C)
	if type(o) ~= "table" or C == nil then return false end
	if C == Array then return isArray(o) end
	if C == Object then return true end
	local m = getmetatable(o)
	local c = m and rawget(m, "class")
	while c do
		if c == C then return true end
		c = c.super
	end
	return false
end
local statics = setmetatable({}, { __mode = "k" })
function JS.statics(f) local t = statics[f]; if not t then t = {}; statics[f] = t end return t end
-- (a method of the game's own can have one of these names too)
function JS.fcall(f, ...) if type(f) == "table" and f.call then return f:call(...) end return f(...) end
function JS.fapply(f, this, a, ...) if type(f) == "table" and f.apply then return f:apply(this, a, ...) end return f(this, JS.unpack(a)) end
function JS.fbind(f, this, ...)
	local n = select("#", ...)
	if n == 0 then return function(_, ...) return f(this, ...) end end
	local a = { ... }
	return function(_, ...) local b = { table.unpack(a, 1, n) }; for i = 1, select("#", ...) do b[n + i] = (select(i, ...)) end return f(this, table.unpack(b, 1, n + select("#", ...))) end
end

local Proxy = {}
G.Proxy = Proxy
Proxy.new = function(target, h)
	return setmetatable({}, { __index = function(_, k) return h:get(target, k) end, __newindex = function(_, k, v) if h.set then h:set(target, k, v) else target[k] = v end end })
end

---------------------------------------------------------------- Map, Set

local NIL = {}
local Map = JS.class("Map")
G.Map = Map
Map.ctor = function(self, src)
	self.size = 0
	self._k, self._v, self._at, self._n = {}, {}, {}, 0
	if src ~= nil then
		src = iterable(src)
		for i = 0, src.length - 1 do local p = src[i]; self:set(p[0], p[1]) end
	end
end
local MP = Map.prototype
function MP:get(k)
	local i = self._at[if k == nil then NIL else k]
	if i then return self._v[i] end
	return nil
end
function MP:has(k) return self._at[if k == nil then NIL else k] ~= nil end
function MP:set(k, v)
	if k == nil then k = NIL end
	local i = self._at[k]
	if i then self._v[i] = v; return self end
	local n = self._n
	if n > 128 and self.size < n / 4 then   -- (mostly gaps: closed up)
		local kk, vv, at, m = {}, {}, {}, 0
		for j = 1, n do local q = self._k[j]; if q ~= nil then m += 1; kk[m] = q; vv[m] = self._v[j]; at[q] = m end end
		self._k, self._v, self._at, n = kk, vv, at, m
	end
	n += 1
	self._n = n
	self._k[n], self._v[n], self._at[k] = k, v, n
	self.size += 1
	return self
end
MP["delete"] = function(self, k)
	if k == nil then k = NIL end
	local i = self._at[k]
	if not i then return false end
	self._at[k], self._k[i], self._v[i] = nil, nil, nil
	self.size -= 1
	if self.size == 0 then self._n = 0; self._k = {}; self._v = {} end
	return true
end
function MP:clear() self._k, self._v, self._at, self._n, self.size = {}, {}, {}, 0, 0 end
local function mapPairs(m)
	if getmetatable(m) ~= Map.meta then   -- (pairs in an array after all)
		local a, j = iterable(m), -1
		return function() j += 1; if j < a.length then local p = a[j]; return p[0], p[1] end return nil end
	end
	local i = 0
	return function()
		while i < m._n do
			i += 1
			local k = m._k[i]
			if k ~= nil then return if k == NIL then nil else k, m._v[i] end
		end
		return nil
	end
end
JS.mapPairs = mapPairs
function MP:forEach(f) for k, v in mapPairs(self) do f(nil, v, k, self) end end
function MP:keys() local t = empty(); for k in mapPairs(self) do t[t.length] = k; t.length += 1 end return t end
function MP:values() local t = empty(); for _, v in mapPairs(self) do t[t.length] = v; t.length += 1 end return t end
function MP:entries() local t = empty(); for k, v in mapPairs(self) do t[t.length] = arr({ [0] = k, v, length = 2 }); t.length += 1 end return t end
-- (arrays stand in for iterators: next() on one)
function AP:next() local v = self:shift(); return { value = v, done = v == nil } end

local Set = JS.class("Set")
G.Set = Set
Set.ctor = function(self, src)
	self.size = 0
	self._k, self._v, self._at, self._n = {}, {}, {}, 0
	if src ~= nil then src = iterable(src); for i = 0, src.length - 1 do self:add(src[i]) end end
end
local SP = Set.prototype
SP.has, SP["delete"], SP.clear = MP.has, MP["delete"], MP.clear
function SP:add(k) if self._at[if k == nil then NIL else k] == nil then MP.set(self, k, true) end return self end
local function setItems(s)
	local t, m = {}, 0
	for i = 1, s._n do local k = s._k[i]; if k ~= nil then t[m] = if k == NIL then nil else k; m += 1 end end
	t.length = m
	return arr(t)
end
SP.values, SP.keys = setItems, setItems
function SP:forEach(f) for _, v in nextItem, setItems(self), -1 do f(nil, v, v, self) end end

local Weak = JS.class("WeakMap")
Weak.ctor = function(self) rawset(self, "t", setmetatable({}, { __mode = "k" })) end
function Weak.prototype:get(k) if k == nil then return nil end return self.t[k] end
function Weak.prototype:has(k) return k ~= nil and self.t[k] ~= nil end
function Weak.prototype:set(k, v) self.t[k] = v; return self end
function Weak.prototype:add(k) self.t[k] = true; return self end
Weak.prototype["delete"] = function(self, k) self.t[k] = nil end
G.WeakMap, G.WeakSet = Weak, Weak

function iterable(v)   -- anything that can be gone through, as an array
	if type(v) == "table" then
		local m = getmetatable(v)
		if m == AMT then return v end
		if m == Map.meta then return v:entries() end
		if m == Set.meta then return setItems(v) end
		if v.length then return Array.from(nil, v) end
	elseif type(v) == "string" then
		local t, n = {}, 0
		for ch in string.gmatch(v, "[%z\1-\127\194-\244][\128-\191]*") do t[n] = ch; n += 1 end
		t.length = n
		return arr(t)
	end
	error("not iterable: " .. type(v), 2)
end
JS.iterable = iterable
function JS.of(v) return nextItem, iterable(v), -1 end

---------------------------------------------------------------- strings (their methods, and the ones arrays have too)

local S = {}
JS.S = S
local function rx(p) return type(p) == "table" and p.isRegex end
local function plainFind(s, p, i) return string.find(s, p, i, true) end
function S.slice(s, a, b)
	if type(s) ~= "string" then return s:slice(a, b) end
	local n = #s
	a, b = clampIndex(a, n, 0), clampIndex(b, n, n)
	return string.sub(s, a + 1, b)
end
function S.substring(s, a, b) return string.sub(s, a + 1, b or #s) end
function S.split(s, sep)
	if type(s) ~= "string" then return s:split(sep) end
	if sep == "" then return iterable(s) end
	local t, n, i = {}, 0, 1
	while true do
		local a, b = plainFind(s, sep, i)
		if not a then break end
		t[n] = string.sub(s, i, a - 1); n += 1; i = b + 1
	end
	t[n] = string.sub(s, i)
	t.length = n + 1
	return arr(t)
end
function S.includes(s, v) if type(s) ~= "string" then return s:includes(v) end return plainFind(s, str(v), 1) ~= nil end
function S.indexOf(s, v) if type(s) ~= "string" then return s:indexOf(v) end return (plainFind(s, v, 1) or 0) - 1 end
function S.lastIndexOf(s, v) if type(s) ~= "string" then return s:lastIndexOf(v) end local r, i = -1, 1 while true do local a = plainFind(s, v, i); if not a then return r end r = a - 1; i = a + 1 end end
function S.concat(s, ...) if type(s) ~= "string" then return s:concat(...) end for _, v in { ... } do s ..= str(v) end return s end
function S.at(s, i) if type(s) ~= "string" then return s:at(i) end return JS.charAt(s, if i < 0 then #s + i else i) end
function S.toUpperCase(s) return string.upper(s) end
function S.toLowerCase(s) return string.lower(s) end
function S.trim(s) return (string.match(s, "^%s*(.-)%s*$")) end
function S.padStart(s, n, p) p = p or " "; while #s < n do s = p .. s end return s end
function S.padEnd(s, n, p) p = p or " "; while #s < n do s ..= p end return s end
function S.charAt(s, i) return string.sub(s, i + 1, i + 1) end
function S.charCodeAt(s, i) return string.byte(s, (i or 0) + 1) or nan end
S.codePointAt = S.charCodeAt
function S.startsWith(s, p) return string.sub(s, 1, #p) == p end
function S.endsWith(s, p) return p == "" or string.sub(s, -#p) == p end
function S.rep(s, n) return string.rep(s, n) end
function S.localeCompare(a, b) return if a < b then -1 elseif a > b then 1 else 0 end
function S.replace(s, p, r)
	if type(s) ~= "string" then return s:replace(p, r) end
	if rx(p) then return (string.gsub(s, p.lua, if type(r) == "function" then function(m) return r(nil, m) end else (string.gsub(r, "%%", "%%%%")), if p.global then nil else 1)) end
	local a, b = plainFind(s, p, 1)
	if not a then return s end
	return string.sub(s, 1, a - 1) .. (if type(r) == "function" then r(nil, p) else r) .. string.sub(s, b + 1)
end
function S.replaceAll(s, p, r) return S.split(s, p):join(r) end
function S.match(s, p) if p:test(s) then return arr({ [0] = s, length = 1 }) end return nil end
function S.test(p, s) return p:test(s) end
function S.toString(v, base)
	if type(v) == "table" then return v:toString() end
	if type(v) ~= "number" or not base or base == 10 then return str(v) end
	v = floor(v)
	if v == 0 then return "0" end
	local out, neg = "", v < 0
	if neg then v = -v end
	while v > 0 do
		local d = v % base
		out = string.sub("0123456789abcdefghijklmnopqrstuvwxyz", d + 1, d + 1) .. out
		v = (v - d) / base
	end
	return if neg then "-" .. out else out
end
function S.toFixed(v, d) return string.format("%." .. (d or 0) .. "f", v) end
function S.toLocaleString(v) return str(v) end

local RX = {   -- the patterns the game uses, as Lua ones
	["/ {3,}/g"] = "   +", ["/ {2,}/g"] = "  +", ["/ /g"] = " ", ["/[^.]/g"] = "[^.]", ["/[^A-Z0-9]/g"] = "[^A-Z0-9]", ["/[^A-Z0-9 '-]/g"] = "[^A-Z0-9 '%-]",
	["/^[0-9a-f]{6}$/"] = "^[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]$",
}
local RXP = {}
function RXP:test(s) for _, p in self.any do if string.find(s, p) then return true end end return false end
local rxCache = {}
function JS.regex(src)
	local r = rxCache[src]
	if r then return r end
	local lua = RX[src]
	local any = { lua }
	if not lua then   -- (a choice of plain words)
		local body = string.match(src, "^/([%w|_%- ]+)/%a*$") or error("pattern not known: " .. src)
		any = string.split(body, "|")
	end
	r = setmetatable({ isRegex = true, lua = lua, any = any, global = string.match(src, "/%a*g%a*$") ~= nil }, { __index = RXP })
	rxCache[src] = r
	return r
end

---------------------------------------------------------------- Math, Number, String, JSON

local GM = {}
G.Math = GM
for _, k in { "floor", "ceil", "abs", "sin", "cos", "tan", "atan", "asin", "acos", "exp", "sqrt", "atan2", "sign", "random" } do local f = math[k]; GM[k] = function(_, ...) return f(...) end end
GM.round = function(_, v) return floor(v + 0.5) end
GM.max = function(_, ...) return if select("#", ...) == 0 then -huge else math.max(...) end
GM.min = function(_, ...) return if select("#", ...) == 0 then huge else math.min(...) end
GM.PI = math.pi
GM.hypot = function(_, a, b) return JS.hypot(a, b) end

G.Number = setmetatable({
	isFinite = function(_, v) return type(v) == "number" and v == v and v ~= huge and v ~= -huge end,
	isNaN = function(_, v) return type(v) == "number" and v ~= v end,
	isInteger = function(_, v) return type(v) == "number" and v % 1 == 0 end,
}, { __call = function(_, _, v) return JS.num(v) end })
G.String = setmetatable({ fromCharCode = function(_, c) return string.char(c) end }, { __call = function(_, _, v) return str(v) end })
G.Boolean = function(_, v) return if truthy(v) then true else false end
G.isNaN = function(_, v) v = JS.num(v); return v ~= v end
G.isFinite = function(_, v) return type(v) == "number" and v == v and v ~= huge and v ~= -huge end
G.parseInt = function(_, s, base)
	if type(s) == "number" then return JS.trunc(s) end
	if s == nil then return nan end
	if base == 16 then return tonumber(string.match(s, "^%s*(%x+)") or "", 16) or nan end
	return tonumber(string.match(s, "^%s*([+-]?%d+)") or "") or nan
end
G.parseFloat = function(_, s) if type(s) == "number" then return s end return tonumber(string.match(s or "", "^%s*([+-]?[%d.]+)") or "") or nan end

local JSON = {}
G.JSON = JSON
local esc = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }
local function quote(s) return '"' .. string.gsub(s, '[%c"\\]', function(c) return esc[c] or string.format("\\u%04x", string.byte(c)) end) .. '"' end
local function enc(v, out)
	local t = type(v)
	if v == JS.null then out[#out + 1] = "null"
	elseif t == "string" then out[#out + 1] = quote(v)
	elseif t == "number" then out[#out + 1] = if v ~= v or v == huge or v == -huge then "null" else str(v)
	elseif t == "boolean" then out[#out + 1] = if v then "true" else "false"
	elseif t == "table" then
		if isArray(v) then
			out[#out + 1] = "["
			for i = 0, v.length - 1 do if i > 0 then out[#out + 1] = "," end enc(v[i], out) end
			out[#out + 1] = "]"
		else
			out[#out + 1] = "{"
			local first = true
			for _, k in keyList(v) do
				local x = v[k]
				if type(x) ~= "function" then
					if not first then out[#out + 1] = "," end
					first = false
					out[#out + 1] = quote(str(k)) .. ":"
					enc(x, out)
				end
			end
			out[#out + 1] = "}"
		end
	else out[#out + 1] = "null" end
end
function JSON:stringify(v) if v == nil then return nil end local out = {}; enc(v, out); return table.concat(out) end
function JSON:parse(s, keepNull)
	local i = 1
	local none = if keepNull then JS.null else nil
	local value
	local deep = 0   -- (one thing in another in another... only so far: nothing of ours goes half as deep)
	local function ws() i = string.find(s, "[^ \n\r\t]", i) or #s + 1 end
	local function bad() JS.throw(G.Error.new("bad JSON at " .. i)) end
	local un = { b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }
	local function text()
		i += 1
		local parts = {}
		while true do
			local a = string.find(s, '["\\]', i) or bad()
			parts[#parts + 1] = string.sub(s, i, a - 1)
			if string.sub(s, a, a) == '"' then i = a + 1; return table.concat(parts) end
			local c = string.sub(s, a + 1, a + 1)
			if c == "u" then parts[#parts + 1] = utf8.char(tonumber(string.sub(s, a + 2, a + 5), 16) or 63); i = a + 6 else parts[#parts + 1] = un[c] or c; i = a + 2 end
		end
	end
	function value()
		ws()
		local c = string.sub(s, i, i)
		if c == "{" then
			deep += 1; if deep > 40 then bad() end
			local t = {}
			i += 1; ws()
			if string.sub(s, i, i) == "}" then i += 1; deep -= 1; return t end
			while true do
				ws()
				local k = text(); ws()
				if string.sub(s, i, i) ~= ":" then bad() end
				i += 1
				local v = value()
				t[if string.find(k, "^%d+$") and #k < 9 and str(tonumber(k)) == k then tonumber(k) else k] = v
				ws()
				local d = string.sub(s, i, i); i += 1
				if d == "}" then t.length = nil; deep -= 1; return t elseif d ~= "," then bad() end
			end
		elseif c == "[" then
			deep += 1; if deep > 40 then bad() end
			local t, n = {}, 0
			i += 1; ws()
			if string.sub(s, i, i) == "]" then i += 1; deep -= 1; return empty() end
			while true do
				local v = value()
				if v ~= JS.null then t[n] = v end   -- (nothing in a list is just nothing)
				n += 1; ws()
				local d = string.sub(s, i, i); i += 1
				if d == "]" then t.length = n; deep -= 1; return arr(t) elseif d ~= "," then bad() end
			end
		elseif c == '"' then return text()
		elseif string.sub(s, i, i + 3) == "true" then i += 4; return true
		elseif string.sub(s, i, i + 4) == "false" then i += 5; return false
		elseif string.sub(s, i, i + 3) == "null" then i += 4; return none
		else
			local n = string.match(s, "^-?[%d.]+[eE]?[+-]?%d*", i) or bad()
			i += #n
			return tonumber(n)
		end
	end
	if type(s) ~= "string" then bad() end
	return value()
end

---------------------------------------------------------------- errors, promises, timers

local Error = JS.class("Error")
Error.ctor = function(self, m) self.name = "Error"; self.message = str(m or ""); self.stack = "" end
G.Error = Error
function JS.throw(e) error(e, 0) end
function JS.errorOf(e) if type(e) == "string" then return Error.new(e) end return e end
function JS.caught(e) if JS.debug and type(e) == "string" then warn("caught: " .. e) end end
JS.report = function(where, e) warn(where .. ": " .. str(e)) end

G.console = {
	log = function(_, ...) print(...) end, info = function(_, ...) print(...) end,
	warn = function(_, ...) local t = { ... }; for i = 1, select("#", ...) do t[i] = str(t[i]) end warn(table.concat(t, " ")) end,
	error = function(_, e) JS.report("error", e) end,
}

-- A frame that ends in an error keeps its trace.
local function traced(e) return if type(e) == "string" then e .. "\n" .. debug.traceback() else e end
JS.traced = traced
function JS.pcall(f) if JS.debug then return xpcall(f, traced) end return pcall(f) end
function JS.guard(where, f, ...)
	local ok, e = xpcall(f, traced, ...)
	if not ok then JS.report(where, e) end
	return ok
end
function JS.start(f, ...)
	local co = coroutine.create(function(...) JS.guard("task", f, ...) end)
	coroutine.resume(co, ...)
end

local Promise = JS.class("Promise")
G.Promise = Promise
local function settle(p, ok, v)
	if p.done then return end
	if ok and type(v) == "table" and JS.instanceof(v, Promise) then v:on(function(o, x) settle(p, o, x) end) return end
	p.done, p.ok, p.value = true, ok, v
	local l = p.waiting
	p.waiting = nil
	for _, f in l do f(ok, v) end
end
Promise.ctor = function(self, f)
	self.done, self.waiting = false, {}
	if f then
		local ok, e = pcall(f, nil, function(_, v) settle(self, true, v) end, function(_, e) settle(self, false, e) end)
		if not ok then JS.caught(e); settle(self, false, e) end
	end
end
function Promise.prototype:on(f) if self.done then f(self.ok, self.value) else self.waiting[#self.waiting + 1] = f end end
Promise.prototype["then"] = function(self, f, g)
	local p = Promise.new()
	self:on(function(ok, v)
		local h = if ok then f else g
		if not h then settle(p, ok, v) return end
		local fine, r = pcall(h, nil, if ok then v else JS.errorOf(v))
		if not fine then JS.caught(r) end
		settle(p, fine, r)
	end)
	return p
end
function Promise.prototype:catch(g) return self["then"](self, nil, g) end
function Promise.prototype:finally(f) return self["then"](self, function(_, v) f(nil); return v end, function(_, e) f(nil); JS.throw(e) end) end
function Promise:resolve(v) local p = Promise.new(); settle(p, true, v); return p end
function Promise:reject(v) local p = Promise.new(); settle(p, false, v); return p end
function Promise:all(list)
	list = iterable(list)
	local p, out, left = Promise.new(), arr({ length = list.length }), list.length
	if left == 0 then settle(p, true, out) end
	for i = 0, list.length - 1 do
		Promise.resolve(nil, list[i]):on(function(ok, v)
			if not ok then settle(p, false, v) return end
			out[i] = v
			left -= 1
			if left == 0 then settle(p, true, out) end
		end)
	end
	return p
end
function Promise:race(list)
	local p = Promise.new()
	for _, q in JS.of(list) do Promise.resolve(nil, q):on(function(ok, v) settle(p, ok, v) end) end
	return p
end
function JS.async(f)
	local p = Promise.new()
	local co = coroutine.create(function()
		local ok, v = JS.pcall(f)
		if not ok then JS.caught(v) end
		settle(p, ok, v)
	end)
	coroutine.resume(co)
	return p
end
function JS.await(v)
	if not JS.instanceof(v, Promise) then return v end
	if not v.done then
		local co = coroutine.running()
		v:on(function() coroutine.resume(co) end)
		while not v.done do coroutine.yield() end
	end
	if v.ok then return v.value end
	error(v.value, 0)
end

local timers, timerId = {}, 0
JS.clock = os.clock
G.performance = { now = function() return JS.clock() * 1000 end }
G.Date = { now = function() return JS.dateNow and JS.dateNow() or os.time() * 1000 end }
G.setTimeout = function(_, f, ms) timerId += 1; timers[timerId] = { f = f, at = JS.clock() + (ms or 0) / 1000 }; return timerId end
G.setInterval = function(_, f, ms) timerId += 1; timers[timerId] = { f = f, at = JS.clock() + ms / 1000, every = ms / 1000 }; return timerId end
G.clearTimeout = function(_, id) if id then timers[id] = nil end end
G.clearInterval = G.clearTimeout
G.queueMicrotask = function(_, f) G.setTimeout(nil, f, 0) end
function JS.runTimers()
	local now, due = JS.clock(), nil
	for id, t in timers do if t.at <= now then due = due or {}; due[#due + 1] = id end end
	if not due then return end
	table.sort(due)
	for _, id in due do
		local t = timers[id]
		if t then
			if t.every then t.at = math.max(now, t.at + t.every) else timers[id] = nil end
			JS.start(t.f, nil)
		end
	end
end
local frames = {}
G.requestAnimationFrame = function(_, f) frames[#frames + 1] = f; return #frames end
function JS.runFrame()
	JS.runTimers()
	local l = frames
	frames = {}
	local now = JS.clock() * 1000
	for _, f in l do JS.guard("frame", f, nil, now) end
end

-- addEventListener and the like, for anything that's listened to
function JS.eventTarget(t)
	local on = {}
	t.addEventListener = function(_, name, f) on[name] = on[name] or {}; table.insert(on[name], f) end
	t.removeEventListener = function(_, name, f) local l = on[name]; local i = l and table.find(l, f); if i then table.remove(l, i) end end
	t.fire = function(name, e)
		if not on[name] then return end
		e.preventDefault = e.preventDefault or function() end
		e.stopPropagation = e.preventDefault
		for _, f in table.clone(on[name]) do JS.guard("on " .. name, f, nil, e) end
	end
	return t
end

return JS
