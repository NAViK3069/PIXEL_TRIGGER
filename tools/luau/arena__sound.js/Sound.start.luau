function(self)
	if not self.ctx then self.ctx = { state = "running" }; self:apply() end
end
