-- For tests in Studio: for so long, which effects are played in each frame, with the frame's number on the screen in black and
-- white (so that what's been taken off the screen can be matched with it: build/match.py).
return function(app, secs)
	local JS, M = app.JS, app.R["arena/main.js"]
	local F = JS.flips
	local pg = game.Players.LocalPlayer.PlayerGui
	local gui, most = nil, 0
	for _, g in pg:GetChildren() do local n = #g:GetChildren(); if g:IsA("ScreenGui") and n > most then gui, most = g, n end end
	local bar = Instance.new("ScreenGui")
	bar.DisplayOrder, bar.IgnoreGuiInset, bar.Parent = 9999, true, pg
	local bits = {}
	for i = 0, 11 do
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.Size, f.Position, f.Parent = 0, UDim2.fromOffset(12, 12), UDim2.fromOffset(560 + i * 12, 60), bar
		f.BackgroundColor3 = if i == 0 or i == 11 then Color3.new(1, 0, 1) else Color3.new()
		bits[i] = f
	end
	local play, turned, ended = F.play, F.turned, F.endFrame
	local cur, log = {}, {}
	local function note(how, w) return function(ctx, b, i, x, y, ...)
		cur[#cur + 1] = w .. b.name .. "/" .. i .. "@" .. x // 1 .. "," .. y // 1
		return how(ctx, b, i, x, y, ...)
	end end
	F.play, F.turned = note(play, ""), note(turned, "~")
	F.endFrame = function()
		ended()
		local n = #log + 1
		local big = {}
		for _, l in gui:GetChildren() do
			if l:IsA("ImageLabel") and l.Visible and l.AbsoluteSize.X > 60 and l.AbsoluteSize.X < 700 and l.ZIndex > 3000 then
				local o = l.ImageContent.Object
				big[#big + 1] = `{l.ZIndex}:{l.AbsoluteSize.X}x{l.AbsoluteSize.Y}@{l.AbsolutePosition.X},{l.AbsolutePosition.Y}{if o then "" else "!"}`
			end
		end
		log[n] = table.concat(cur, " ") .. " | " .. table.concat(big, " ")
		cur = {}
		for i = 1, 10 do bits[i].BackgroundColor3 = if n // 2 ^ (i - 1) % 2 == 1 then Color3.new(1, 1, 1) else Color3.new() end
	end
	task.wait(secs)
	F.play, F.turned, F.endFrame = play, turned, ended
	bar:Destroy()
	return "TRACE\n" .. table.concat(log, "\n")
end
