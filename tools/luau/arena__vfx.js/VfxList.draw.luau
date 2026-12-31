function(self, ctx)
	local smooth = ctx.imageSmoothingEnabled
	ctx.imageSmoothingEnabled = false
	local flips = JS.flips
	for _, e in JS.of(self.list) do
		if e.t >= 0 then
			if flips then flips.vfx(ctx, e) else M.DRAW[e.kind](M.DRAW, ctx, e, e.t / e.dur) end
		end
	end
	ctx.imageSmoothingEnabled = smooth
end
