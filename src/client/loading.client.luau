-- Something to look at while the game's put together: gone when the host says so (the "Ready" attribute on the player).
local Players = game:GetService("Players")
game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
local me = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name, gui.DisplayOrder, gui.ResetOnSpawn = "Loading", 10, false
gui.ScreenInsets = Enum.ScreenInsets.None
local back = Instance.new("Frame")
back.Size, back.BackgroundColor3, back.BorderSizePixel = UDim2.fromScale(1, 1), Color3.fromRGB(8, 11, 11), 0
back.Parent = gui
local function text(name, y, size, colour, words)
	local t = Instance.new("TextLabel")
	t.Name, t.BackgroundTransparency, t.Font = name, 1, Enum.Font.Arcade
	t.AnchorPoint, t.Position, t.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, y), UDim2.fromScale(0.9, size)
	t.TextScaled, t.TextColor3, t.Text = true, colour, words
	t.Parent = back
	return t
end
text("Title", 0.42, 0.12, Color3.fromRGB(255, 210, 90), "PIXEL TRIGGER")
local what = text("What", 0.56, 0.035, Color3.fromRGB(143, 240, 224), "LOADING...")
local bar = Instance.new("Frame")
bar.AnchorPoint, bar.Position, bar.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.63), UDim2.fromScale(0.3, 0.012)
bar.BackgroundColor3, bar.BorderSizePixel = Color3.fromRGB(26, 34, 32), 0
bar.Parent = back
local fill = Instance.new("Frame")
fill.Size, fill.BackgroundColor3, fill.BorderSizePixel = UDim2.fromScale(0, 1), Color3.fromRGB(255, 210, 90), 0
fill.Parent = bar
gui.Parent = me:WaitForChild("PlayerGui")
me:GetAttributeChangedSignal("Loading"):Connect(function() fill.Size = UDim2.fromScale(me:GetAttribute("Loading") or 0, 1) end)
me:GetAttributeChangedSignal("LoadingText"):Connect(function() what.Text = me:GetAttribute("LoadingText") or "" end)
while not me:GetAttribute("Ready") do me.AttributeChanged:Wait() end
gui:Destroy()
