function(self)
	if not self.ctx then return end
	G.hostSound:volume(self.vol.master, self.vol.sfx)
	G.hostSound:music(self.vol.master * self.vol.music)
end
