-- Typing to each other: what's said shows for a while in a box over the head of whoever said it, to everyone who can see them.
-- The words go by way of Roblox's own chat (TextChatService), which filters them for each reader and knows who may chat; only
-- the look of it is ours. Enter, or the button under Roblox's own ones, to start.
--   gui: where the game's drawn, me: the player here, at(userId): what to call for where they are on the screen (or nil),
--   free(): may Enter start it just now?, opened(): called when typing starts
return function(gui, me, phone, at, free, opened)
	local TCS = game:GetService("TextChatService")
	local Players = game:GetService("Players")
	local UIS = game:GetService("UserInputService")
	local C = {}
	local MOST, SHOWN, WIDE = 120, 2, 210        -- letters in one, how many over one head, how wide (in points)
	local DARK, EDGE, PALE = Color3.fromRGB(13, 17, 33), Color3.fromRGB(74, 90, 150), Color3.fromRGB(240, 244, 255)
	local FONT = Font.new("rbxasset://fonts/families/Arimo.json", Enum.FontWeight.Bold)   -- (what it hasn't got, Thai say, Roblox finds elsewhere)

	-- Roblox's own window, box and bubbles stay out of the way
	for _, class in { "ChatWindowConfiguration", "ChatInputBarConfiguration", "BubbleChatConfiguration" } do
		task.spawn(function()
			local c = TCS:FindFirstChildOfClass(class)
			for _ = 1, 40 do if c then break end task.wait(0.25); c = TCS:FindFirstChildOfClass(class) end
			if c then pcall(function() (c :: any).Enabled = false end) end
		end)
	end

	------------------------------------------------------------ over the heads
	local said: { [number]: { any } } = {}       -- [UserId] = what they've said lately, the newest last
	-- a dark box with its corners cut, as the rest of the game's are
	local function box(parent, z)
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.ZIndex = 0, EDGE, z
		local function part(col, size, pos)
			local p = Instance.new("Frame")
			p.BorderSizePixel, p.BackgroundColor3, p.ZIndex, p.Size, p.Position, p.Parent = 0, col, z, size, pos, f
		end
		f.BackgroundTransparency = 1
		part(EDGE, UDim2.new(1, -4, 1, 0), UDim2.fromOffset(2, 0))
		part(EDGE, UDim2.new(1, 0, 1, -4), UDim2.fromOffset(0, 2))
		part(DARK, UDim2.new(1, -4, 1, -4), UDim2.fromOffset(2, 2))
		f.Parent = parent
		return f
	end
	local function plain(s)   -- (it comes written for rich text)
		s = string.gsub(string.gsub(string.gsub(string.gsub(s, "&lt;", "<"), "&gt;", ">"), "&quot;", '"'), "&apos;", "'")
		return (string.gsub(s, "&amp;", "&"))
	end
	function C.say(id: number, text: string)
		text = string.gsub(plain(text), "%s+", " ")
		if text == "" or text == " " then return end
		local f = box(gui, 7902)
		f.Name, f.AnchorPoint, f.Visible = "Said", Vector2.new(0.5, 1), false
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.TextColor3, t.FontFace, t.TextSize = 1, PALE, FONT, if phone then 13 else 15
		t.TextWrapped, t.Text, t.ZIndex = true, text, 7903
		t.Size, t.Position, t.Parent = UDim2.new(1, -14, 1, -8), UDim2.fromOffset(7, 4), f
		local p = Instance.new("GetTextBoundsParams")
		p.Text, p.Font, p.Size, p.Width = text, FONT, t.TextSize, WIDE
		local ok, b = pcall(function() return game:GetService("TextService"):GetTextBoundsAsync(p) end)
		if not ok then b = Vector2.new(WIDE, 40) end
		f.Size = UDim2.fromOffset(math.ceil(b.X) + 18, math.ceil(b.Y) + 10)
		local l = said[id]
		if not l then l = {}; said[id] = l end
		l[#l + 1] = { f = f, h = math.ceil(b.Y) + 10, till = os.clock() + math.clamp(3.5 + utf8.len(text) :: number * 0.06, 4, 10) }
		while #l > SHOWN do table.remove(l, 1).f:Destroy() end
	end
	-- (after each frame's been drawn: where everyone is now)
	function C.frame()
		if next(said) == nil then return end
		local now = os.clock()
		for id, l in said do
			while l[1] and now > l[1].till do table.remove(l, 1).f:Destroy() end
			if #l == 0 then said[id] = nil; continue end
			local x, y = at(id)
			for i = #l, 1, -1 do
				local o = l[i]
				if x then
					o.f.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
					y -= o.h + 3
				end
				o.f.Visible = x ~= nil
			end
		end
	end
	Players.PlayerRemoving:Connect(function(p) local l = said[p.UserId]; if l then for _, o in l do o.f:Destroy() end; said[p.UserId] = nil end end)

	------------------------------------------------------------ to and from the others
	local channel: TextChannel? = nil
	task.spawn(function()
		local all = TCS:WaitForChild("TextChannels", 30)
		channel = all and all:WaitForChild("RBXGeneral", 30) :: any
		if not channel then warn("no chat here"); return end
		(channel :: TextChannel).MessageReceived:Connect(function(m)
			if m.TextSource and m.Status == Enum.TextChatMessageStatus.Success then C.say(m.TextSource.UserId, m.Text) end
		end)
	end)

	------------------------------------------------------------ the box to type in, and the button for it
	local bar = box(gui, 19000)
	bar.Name, bar.AnchorPoint, bar.Visible = "Typing", Vector2.new(0.5, 0), false
	bar.Position, bar.Size = UDim2.fromScale(0.5, if phone then 0.12 else 0.84), UDim2.new(0.5, 0, 0, 38)
	local entry = Instance.new("TextBox")
	entry.BackgroundTransparency, entry.TextColor3, entry.PlaceholderColor3, entry.FontFace, entry.TextSize = 1, PALE, Color3.fromRGB(130, 142, 180), FONT, 17
	entry.PlaceholderText, entry.Text, entry.ClearTextOnFocus, entry.TextXAlignment, entry.ZIndex = "SAY SOMETHING...", "", false, Enum.TextXAlignment.Left, 19001
	entry.ClipsDescendants = true
	entry.Size, entry.Position, entry.Parent = UDim2.new(1, -24, 1, -8), UDim2.fromOffset(12, 4), bar
	entry:GetPropertyChangedSignal("Text"):Connect(function()
		local n = utf8.len(entry.Text)
		if n and n > MOST then entry.Text = string.sub(entry.Text, 1, utf8.offset(entry.Text, MOST + 1) :: number - 1) end
	end)
	local noteN = 0
	local function note(words)   -- (why it wasn't said)
		noteN += 1
		local n = noteN
		entry.TextEditable, entry.Text, entry.PlaceholderText, bar.Visible = false, "", words, true
		task.delay(2.5, function() if noteN == n then bar.Visible = false; entry.TextEditable, entry.PlaceholderText = true, "SAY SOMETHING..." end end)
	end
	function C.open()
		if bar.Visible and entry:IsFocused() then return end
		noteN += 1
		entry.TextEditable, entry.PlaceholderText, bar.Visible = true, "SAY SOMETHING...", true
		opened()
		task.defer(function() entry.Text = ""; entry:CaptureFocus() end)   -- (once the key that opened it is done with)
	end
	entry.FocusLost:Connect(function(enter)
		local text = string.match(entry.Text, "^%s*(.-)%s*$")
		entry.Text, bar.Visible = "", false
		if not enter or not text or text == "" then return end
		if not channel then return note("CHAT ISN'T READY YET") end
		local ok, m = pcall(function() return (channel :: TextChannel):SendAsync(text) end)
		if not ok or not m then return note("THAT COULDN'T BE SENT") end
		local s = m.Status
		if s == Enum.TextChatMessageStatus.Floodchecked then note("TOO FAST - WAIT A MOMENT")
		elseif s ~= Enum.TextChatMessageStatus.Success and s ~= Enum.TextChatMessageStatus.Sending then note("ROBLOX DIDN'T LET THAT BE SENT") end
	end)
	function C.typing() return entry:IsFocused() end
	UIS.InputBegan:Connect(function(o, taken)
		if (o.KeyCode == Enum.KeyCode.Return or o.KeyCode == Enum.KeyCode.KeypadEnter) and not taken and not UIS:GetFocusedTextBox() and free() then C.open() end
	end)
	-- the button: under Roblox's own, where nothing of the game's is
	local size = if phone then 40 else 34
	local button = Instance.new("TextButton")
	button.Name, button.Text, button.BackgroundTransparency, button.AutoButtonColor, button.ZIndex = "Talk", "", 1, false, 7950
	button.Size, button.Parent = UDim2.fromOffset(size, size), gui
	box(button, 7950).Size = UDim2.fromScale(1, 1)
	local function dot(x, y, w, h, col) local d = Instance.new("Frame"); d.BorderSizePixel, d.BackgroundColor3, d.ZIndex, d.Size, d.Position, d.Parent = 0, col, 7951, UDim2.fromScale(w / 16, h / 16), UDim2.fromScale(x / 16, y / 16), button end
	dot(3, 4, 10, 6, PALE); dot(4, 10, 3, 1, PALE); dot(4, 11, 2, 1, PALE); dot(4, 12, 1, 1, PALE)
	dot(5, 6, 1, 1, DARK); dot(5, 6, 2, 2, DARK); dot(9, 6, 2, 2, DARK)
	button.Activated:Connect(function() C.open() end)
	function C.place(left, top, on)
		button.Position = UDim2.fromOffset(left, top)
		button.Visible = on
	end
	-- (an account that mayn't chat: no button for it)
	C.may = true
	task.spawn(function()
		local ok, may = pcall(function() return TCS:CanUserChatAsync(me.UserId) end)
		if ok and may == false then C.may = false end
	end)
	return C
end
