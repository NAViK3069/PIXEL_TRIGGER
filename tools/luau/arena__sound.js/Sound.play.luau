function(self, name, o)
	-- (Roblox has no synthesiser: the host plays the nearest thing it has - see host.client.luau)
	if not self.ctx or self.vol.master <= 0 or not M.SOUNDS[name] then return end
	o = o or {}
	local now = JS.clock()
	if now - (self.last:get(name) or -9) < (o.gap or 0.03) then return end
	local level = o.vol or 1
	if o.x then
		local dx, dy = o.x - self.listener.x, (o.y or self.listener.y) - self.listener.y
		level *= 1 / (1 + (dx * dx + dy * dy) / 36100)
		if level < 0.015 then return end
	end
	self.last:set(name, now)
	G.hostSound:play(name, level)
end
