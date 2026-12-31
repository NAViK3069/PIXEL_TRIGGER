function(self, on)
	if self.muffled == on then return end
	self.muffled = on
	G.hostSound:muffle(on)
end
