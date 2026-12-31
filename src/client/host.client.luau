-- The browser the game thinks it's in: the screen (in layers: gui.luau, Runtime.layers), the mouse, keys and fingers, sound, what's
-- kept between visits, and the wire to the other players (by way of the server: see host.server.luau).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Encoding = game:GetService("EncodingService")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")
local AssetService = game:GetService("AssetService")
local SoundService = game:GetService("SoundService")
local RS = game:GetService("ReplicatedStorage")
local me = Players.LocalPlayer

local function loading(k, words) me:SetAttribute("Loading", k); me:SetAttribute("LoadingText", words) end
loading(0.02, "LOADING...")

local net = RS:WaitForChild("Net") :: Folder
local Runtime, Game = RS:WaitForChild("Runtime"), RS:WaitForChild("Game")
local JS = require(Runtime:WaitForChild("js")) :: any
local G = JS.G
local CV = require(Runtime:WaitForChild("canvas"))(JS, G) :: any

------------------------------------------------------------ the screen

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
pcall(function() GuiService.AutoSelectGuiEnabled = false; GuiService.GuiNavigationEnabled = false end)
workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.ScreenInsets = "Screen", false, Enum.ScreenInsets.None
gui.DisplayOrder = 1
local back = Instance.new("Frame")
back.Size, back.BackgroundColor3, back.BorderSizePixel = UDim2.fromScale(1, 1), Color3.fromRGB(5, 8, 10), 0
back.Parent = gui
gui.Parent = me:WaitForChild("PlayerGui")

-- What says the game can't be seen, when Roblox won't let it draw
local function trouble(words)
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundColor3, t.TextColor3, t.TextWrapped = UDim2.fromScale(1, 1), Color3.fromRGB(30, 10, 10), Color3.new(1, 1, 1), true
	t.TextSize, t.Font, t.Text, t.ZIndex = 20, Enum.Font.Code, words, 10
	t.Parent = gui
	me:SetAttribute("Ready", true)
end
local failed = false
CV.useEngine({
	create = function(w, h)
		local ok, img = pcall(function() return AssetService:CreateEditableImage({ Size = Vector2.new(w, h) }) end)
		if ok and img then return img end
		if not failed then failed = true; warn("EditableImage " .. w .. "x" .. h .. ": " .. tostring(img)) end
		return nil
	end,
})
if not AssetService:CreateEditableImage({ Size = Vector2.new(8, 8) }) then
	trouble("Roblox would not make an EditableImage.\nIn a published game: Game Settings > Security > Allow Mesh / Image APIs.")
	return
end

local phone = UIS.TouchEnabled and (not UIS.MouseEnabled or game:GetService("RunService"):IsStudio())   -- (Studio's made-up phones have a mouse)
-- How big the game's own picture is, and how many real pixels each of its pixels covers. Whole numbers where the
-- screen's big enough for that to look right; never less of the world on it than the original shows.
-- (The size is the whole screen's, which is what's drawn on: the camera's ViewportSize leaves out a phone's notch.)
local function sizes()
	local v = gui.AbsoluteSize
	local w, h = math.max(v.X, 100), math.max(v.Y, 100)
	local k = math.min(w / 500, h / 290)
	if phone then k = h / 295 elseif k >= 2 then k = math.floor(k) end
	k = math.max(k, w / 1000, h / 1000)   -- (an EditableImage goes up to 1024)
	return math.ceil(w / k), math.ceil(h / k), k
end
for _ = 1, 100 do if gui.AbsoluteSize.X > 1 then break end task.wait(0.05) end   -- (it takes a moment to know)
local W, H, K = sizes()

------------------------------------------------------------ what's kept between visits

local kept: { [string]: string } = {}
do
	local ok, had = pcall(function() return (net:WaitForChild("Load") :: RemoteFunction):InvokeServer() end)
	if ok and type(had) == "table" then kept = had end
end
if not kept["arena.name"] then kept["arena.name"] = string.sub(string.gsub(string.upper(me.Name), "[^A-Z0-9 '-]", "-"), 1, 12) end
local dirty, saveAt = false, 0
local storage = {
	get = function(k) return kept[k] end,
	set = function(k, v) if kept[k] ~= v then kept[k] = v; if not dirty then dirty = true; saveAt = os.clock() + 1 end end end,
}

------------------------------------------------------------ sound

local ids = require(RS:WaitForChild("SoundIds")) :: any
local BOOM, LAND, JUMP, STEP, SPLASH, CLICK = "rbxasset://sounds/impact_explosion_03.mp3", "rbxasset://sounds/action_jump_land.mp3", "rbxasset://sounds/action_jump.mp3", "rbxasset://sounds/action_footsteps_plastic.mp3", "rbxasset://sounds/impact_water.mp3", "rbxasset://sounds/volume_slider.ogg"
-- what comes with Roblox, made to do: { sound, how fast, how loud }
local MAKE_DO = {
	shot_pistol = { BOOM, 3.2, 0.35 }, shot_smg = { BOOM, 3.9, 0.28 }, shot_rifle = { BOOM, 2.7, 0.4 }, shot_lmg = { BOOM, 2.4, 0.42 }, shot_shotgun = { BOOM, 1.8, 0.55 }, shot_sniper = { BOOM, 1.5, 0.6 },
	boom = { BOOM, 1, 0.9 }, ea_fire = { BOOM, 0.7, 0.9 }, ex_fire = { BOOM, 0.8, 0.8 }, shield_burst = { BOOM, 1.3, 0.5 }, jc_break = { BOOM, 1.9, 0.5 }, galaxy = { BOOM, 0.5, 0.5 },
	land = { LAND, 1, 0.5 }, jump = { JUMP, 1.2, 0.3 }, pad = { JUMP, 0.8, 0.5 }, whoosh = { JUMP, 1.6, 0.3 }, dash = { JUMP, 2, 0.5 }, throw = { JUMP, 1.4, 0.25 }, swing = { JUMP, 2.2, 0.35 }, katana = { JUMP, 2.6, 0.4 },
	hit = { STEP, 1.6, 0.5 }, hit_big = { LAND, 1.7, 0.7 }, stab = { LAND, 2.2, 0.5 }, down = { LAND, 0.6, 0.8 }, bite = { STEP, 2.4, 0.5 },
	mag_out = { STEP, 2.6, 0.3 }, mag_in = { STEP, 2, 0.4 }, bolt = { STEP, 3, 0.4 }, shell_in = { STEP, 2.4, 0.35 }, deflect = { STEP, 3.4, 0.6 }, jc_shut = { STEP, 3.6, 0.5 }, shield_hit = { STEP, 1.2, 0.4 },
	ui = { CLICK, 1.4, 0.5 }, ready = { CLICK, 1.8, 0.5 }, visor = { CLICK, 1.6, 0.5 }, locked = { CLICK, 2.2, 0.4 }, hack = { CLICK, 0.6, 0.6 }, hacked = { CLICK, 0.8, 0.6 }, hack_cast = { CLICK, 1.2, 0.5 }, card_up = { CLICK, 1, 0.5 },
	void = { SPLASH, 0.6, 0.4 }, flame = { SPLASH, 0.8, 0.35 }, cloak = { SPLASH, 1.6, 0.25 }, clone = { SPLASH, 1.3, 0.3 }, bats = { SPLASH, 2, 0.35 }, arrow = { JUMP, 2.4, 0.3 }, grapple = { JUMP, 1.8, 0.4 },
	charge_low = { BOOM, 0.4, 0.3 }, charge_soft = { CLICK, 0.5, 0.4 }, summon = { SPLASH, 1.8, 0.3 }, shield_up = { SPLASH, 1.5, 0.3 }, ea_charge = { BOOM, 0.35, 0.4 }, ex_charge = { SPLASH, 0.5, 0.4 }, jc_stance = { STEP, 3.8, 0.4 }, jc_cut = { JUMP, 3, 0.6 },
	sande_on = { BOOM, 0.45, 0.6 }, sande_off = { SPLASH, 0.9, 0.4 },
}
local sfx = Instance.new("SoundGroup")
sfx.Name, sfx.Parent = "Sfx", SoundService
local dull = Instance.new("EqualizerSoundEffect")
dull.HighGain, dull.MidGain, dull.LowGain, dull.Enabled, dull.Parent = -30, -12, 0, false, sfx
local voices: { [string]: { Sound } } = {}
local turn: { [string]: number } = {}
local function play(name, level)
	local own = ids[name]
	local d = if own then { own, 1, 1 } else MAKE_DO[name]
	if not d then return end
	local l = voices[name]
	if not l then l = {}; voices[name] = l; turn[name] = 1 end
	local s
	for _, v in l do if not v.IsPlaying then s = v break end end
	if not s then
		if #l < 5 then
			s = Instance.new("Sound")
			s.SoundId, s.SoundGroup, s.Parent = d[1], sfx, SoundService
			l[#l + 1] = s
		else turn[name] = turn[name] % #l + 1; s = l[turn[name]] end
	end
	s.Volume = level * d[3]
	s.PlaybackSpeed = d[2] * (0.96 + math.random() * 0.08)
	s.TimePosition = 0
	s:Play()
end
G.hostSound = {
	play = function(_, name, level) play(name, level) end,
	volume = function(_, master, effects) sfx.Volume = master * effects * 1.6 end,
	muffle = function(_, on) dull.Enabled = on and true or false end,
	music = function(_, level)
		if not ids.music then return end
		local m = SoundService:FindFirstChild("Music") :: Sound?
		if not m then
			m = Instance.new("Sound");
			(m :: any).Name, (m :: any).SoundId, (m :: any).Looped, (m :: any).Parent = "Music", ids.music, true, SoundService
		end
		local s = m :: Sound
		s.Volume = level * 0.5
		if level > 0 and not s.IsPlaying then s:Play() elseif level <= 0 then s:Stop() end
	end,
}

------------------------------------------------------------ a box to type in, for phones

local asking = false
local function prompt(words, was)
	asking = true
	local shade = Instance.new("Frame")
	shade.Size, shade.BackgroundColor3, shade.BackgroundTransparency, shade.ZIndex = UDim2.fromScale(1, 1), Color3.new(), 0.4, 20000
	local box = Instance.new("TextBox")
	box.AnchorPoint, box.Position, box.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.18), UDim2.new(0.6, 0, 0, 48)
	box.BackgroundColor3, box.TextColor3, box.PlaceholderText, box.Text = Color3.fromRGB(22, 28, 26), Color3.new(1, 1, 1), tostring(words), was or ""
	box.TextSize, box.Font, box.ClearTextOnFocus, box.ZIndex = 22, Enum.Font.Code, false, 20001
	box.Parent, shade.Parent = shade, gui
	box:CaptureFocus()
	local enter = box.FocusLost:Wait()
	local v = box.Text
	shade:Destroy()
	asking = false
	return if enter or v ~= was then v else nil
end

------------------------------------------------------------ the game, put together

local native = {}
native["arena/net.js"] = require(Runtime:WaitForChild("net"))(net, me, function() return #Players:GetPlayers() end)
-- (a player's name as the game has it: in its letters, 12 at most)
local function nameOf(p) return string.sub(string.gsub(string.upper(p.Name), "[^A-Z0-9 '_-]", "-"), 1, 12) end
require(Runtime:WaitForChild("here"))(net, me, Players, require(RS:WaitForChild("Shop")), nameOf)(JS, G)
require(Runtime:WaitForChild("clans"))(net, me, Players)(JS, G)
require(Runtime:WaitForChild("guard"))(require(Runtime:WaitForChild("words")))(JS, G)
local function part(name)
	local m = Game:FindFirstChild(name)
	return if m then require(m) else nil
end
G.hostFilter = function(_, text) local ok, t = pcall(function() return (net:WaitForChild("Filter") :: RemoteFunction):InvokeServer(text) end); return if ok and type(t) == "string" then t else "ROOM" end
-- how far in the game's own things along the top have to start, for Roblox's button there (in its pixels)
G.hostKeep = function(_, k, w, h, f) return CV.keep(k, w, h, function(g) f(nil, g) end) end
local function area(which)   -- (where that much of the screen is, from the corner of the whole of it)
	local ok, r = pcall(function() return (GuiService :: any):GetInsetArea(which) end)
	local o = gui.AbsolutePosition
	if ok and r and r.Width > 1 then return r.Min.X - o.X, r.Min.Y - o.Y, r.Max.X - o.X, r.Max.Y - o.Y end
	return nil
end
local edgeL, edgeR, topX, topY = 0, 0, 0, 48   -- (the notch at the left, at the right; where Roblox's own buttons end), in points
local function edges()
	local x0, _, x1 = area(Enum.ScreenInsets.DeviceSafeInsets)
	local w = gui.AbsoluteSize.X
	edgeL, edgeR = math.clamp(x0 or 0, 0, w * 0.2), math.clamp(w - (x1 or w), 0, w * 0.2)
	local bar = GuiService.TopbarInset
	local tx, _, _, ty = area(Enum.ScreenInsets.TopbarSafeInsets)
	topX, topY = math.clamp(tx or edgeL + bar.Min.X, 0, w * 0.5), math.max(48, ty or bar.Max.Y)
end
edges()
G.hostInset = function() return math.ceil(topX / K) end
G.hostSafe = function(_, side) return math.ceil((if side < 0 then edgeL elseif side > 0 then edgeR else math.max(edgeL, edgeR)) / K) end
-- (how far in the chat's button goes, at the left)
G.hostTalk = function() return 56 / K end

local app
local cards = require(Runtime:WaitForChild("gui"))(gui, CV)
local layers

local started = os.clock()
JS.start(function()
	for i = 1, 40 do if Game:FindFirstChild("manifest") then break end task.wait(0.1) end
	app = require(Runtime:WaitForChild("boot"))(JS, G, CV, part, native, { width = W, height = H, dpr = 1 / K, touch = phone, storage = storage, prompt = prompt })
	cards.size(K, W, H)
	cards.fine = phone
	CV.pixels2 = require(Runtime:WaitForChild("pixels"))(CV)
	CV.pixels2.fonts(app.R["ui/font.js"])
	layers = require(Runtime:WaitForChild("layers"))(JS, G, CV, app.screen, cards)
	JS.flips = require(Runtime:WaitForChild("flips"))(JS, G, CV, app.R)
	JS.flips.more(require(Runtime:WaitForChild("flipkinds")))
	JS.flips.list(require(Runtime:WaitForChild("flipbooks")))
	-- the effects, made already (tools/pack.js): where each is in what's been sent, got out when it's first wanted
	do
		local folder = RS:WaitForChild("Effects")
		local parts, where = {}, {}
		for _, v in folder:GetChildren() do
			local name, i = string.match(v.Name, "^(%w+)%-(%d+)$")
			if name and v:IsA("StringValue") then parts[name] = parts[name] or {}; parts[name][tonumber(i)] = v end
		end
		local t = os.clock()
		for _, l in parts do
			local s = table.create(#l)
			for i, v in l do s[i] = v.Value; v:Destroy() end
			local d = Encoding:Base64Decode(buffer.fromstring(table.concat(s)))
			local at = 4
			for _ = 1, buffer.readu32(d, 0) do
				local n = buffer.readu8(d, at)
				where[buffer.readstring(d, at + 1, n)] = { d, buffer.readu32(d, at + 1 + n), buffer.readu32(d, at + 5 + n) }
				at += 9 + n
			end
			if os.clock() - t > 0.03 then task.wait(); t = os.clock() end
		end
		if next(where) then
			JS.flips.source = function(key)
				local w = where[key]
				if not w then return nil end
				local b = buffer.create(w[3])
				buffer.copy(b, 0, w[1], w[2], w[3])
				return Encoding:DecompressBuffer(b, Enum.CompressionAlgorithm.Zstd)
			end
		end
	end
	if phone then JS.flips.room, JS.flips.most, JS.flips.all = 30e6, 1.2e6, false end
	-- (Roblox lets a game have only so much of this, how much depends on the device: from what people have found, five or
	-- six million pixels on a computer. It isn't said beforehand; less is noticed when it comes to it: `take`.)
	CV.limit(5e6)   -- (a device with less says no, and it comes down by itself)
	loading(0.15, "BUILDING THE GAME...")
	task.wait()
	local t = os.clock()
	app.start(function(_, i, n)
		if os.clock() - t > 0.03 then
			loading(0.15 + 0.8 * i / n, "BUILDING THE GAME...")
			task.wait()
			t = os.clock()
		end
	end)
	loading(0.97, "BUILDING THE GAME...")
	task.wait()
	app.R["arena/guanyin.js"].body(nil)   -- (the one picture that takes long enough to be noticed)
	G.app = app
end)
while not (app and G.arena) do
	if os.clock() - started > 60 then trouble("The game did not start: see the console (F9)."); return end
	task.wait()
end
print(string.format("PIXEL TRIGGER: ready in %.1f s, %d x %d, each pixel %.2f", os.clock() - started, W, H, K))
me:SetAttribute("Ready", true)

------------------------------------------------------------ keys, mouse, fingers

local KEY = { Return = "Enter", KeypadEnter = "Enter", LeftShift = "ShiftLeft", RightShift = "ShiftRight", LeftControl = "ControlLeft", Up = "ArrowUp", Down = "ArrowDown", Left = "ArrowLeft", Right = "ArrowRight",
	Zero = "Digit0", One = "Digit1", Two = "Digit2", Three = "Digit3", Four = "Digit4", Five = "Digit5", Six = "Digit6", Seven = "Digit7", Eight = "Digit8", Nine = "Digit9",
	Space = "Space", Tab = "Tab", Backspace = "Backspace", BackSlash = "Backslash", Minus = "Minus", Quote = "Quote", Period = "Period", Comma = "Comma", F9 = "F9" }
-- The number row with the keyboard in another language: a key comes as whatever's printed on it, and in Thai 1 2 3 are
-- "ๅ" (which Roblox has no name for), "/" and "-"; French has them & é ".
local ROW = { Unknown = "Digit1", Plus = "Digit1", Ampersand = "Digit1", Slash = "Digit2", Minus = "Digit3", QuotedDouble = "Digit3",
	KeypadOne = "Digit1", KeypadTwo = "Digit2", KeypadThree = "Digit3" }
local function typing() return app.R["arena/online.js"].N.edit ~= nil or app.R["arena/main.js"].trainEdit ~= nil end   -- a name or a code
local function codeOf(k: Enum.KeyCode): string?
	local n = k.Name
	if #n == 1 then
		-- Roblox keeps ESC for its own menu: M does what ESC did
		if n == "M" and not typing() then return "Escape" end
		return "Key" .. n
	end
	return not typing() and ROW[n] or KEY[n]
end
-- (a place in the window is counted from under Roblox's bar and in from the notch; the game's from the corner of the screen)
local function at(o) local i = gui.AbsolutePosition; return o.Position.X - i.X, o.Position.Y - i.Y end
local BUTTON = { [Enum.UserInputType.MouseButton1] = 0, [Enum.UserInputType.MouseButton3] = 1, [Enum.UserInputType.MouseButton2] = 2 }
local fingers, fingerN = {}, 10
local pressed: { [Enum.KeyCode]: string } = {}   -- what each key was when it went down (M is one thing on its own, another in a name)
local function pointer(name, o, button)
	local x, y = at(o)
	local touch = o.UserInputType == Enum.UserInputType.Touch
	local id = 1
	if touch then
		id = fingers[o]
		if not id then
			if name ~= "pointerdown" then return end
			fingerN += 1
			id = fingerN
			fingers[o] = id
		end
		if name == "pointerup" then fingers[o] = nil end
	end
	local e = { pointerType = if touch then "touch" else "mouse", pointerId = id, clientX = x, clientY = y, button = button or 0, buttons = 1 }
	app.screen.fire(name, e)
	G.fire(name, e)
end
UIS.InputBegan:Connect(function(o, taken)
	if asking or UIS:GetFocusedTextBox() then return end
	if o.UserInputType == Enum.UserInputType.Keyboard then
		local c = codeOf(o.KeyCode)
		if c then pressed[o.KeyCode] = c; G.fire("keydown", { code = c, key = c }) end
	elseif BUTTON[o.UserInputType] or o.UserInputType == Enum.UserInputType.Touch then
		if taken then return end   -- (Roblox's own button)
		pointer("pointerdown", o, BUTTON[o.UserInputType])
	end
end)
UIS.InputEnded:Connect(function(o)
	if o.UserInputType == Enum.UserInputType.Keyboard then
		local c = pressed[o.KeyCode] or codeOf(o.KeyCode)
		pressed[o.KeyCode] = nil
		if c then G.fire("keyup", { code = c, key = c }) end
	elseif BUTTON[o.UserInputType] or o.UserInputType == Enum.UserInputType.Touch then pointer("pointerup", o, BUTTON[o.UserInputType]) end
end)
UIS.InputChanged:Connect(function(o)
	if asking then return end
	if o.UserInputType == Enum.UserInputType.MouseMovement or o.UserInputType == Enum.UserInputType.Touch then pointer("pointermove", o)
	elseif o.UserInputType == Enum.UserInputType.MouseWheel then app.screen.fire("wheel", { deltaY = -o.Position.Z * 100 }) end
end)
local function blur() G.fire("blur", {}) end
UIS.WindowFocusReleased:Connect(blur)
GuiService.MenuOpened:Connect(blur)

------------------------------------------------------------ typing to each other (chat.luau)

local FIGHTING = { fight = true, intro = true, training = true, match = true }
-- where the words of one player go: just over their head, if they're to be seen
local function headOf(id)
	local M = app.R["arena/main.js"]
	local r, f = M.renderer, nil
	if M.state == "lobby" then
		if M.locker or M.picker or M.soundPanel then return nil end
		f = if id == me.UserId then M.player else G.hostHere.at(id)
	elseif FIGHTING[M.state] and M.game then
		local mine, peer = M.player, "p" .. id
		if id == me.UserId then f = mine
		else
			for _, o in JS.of(M.game.fighters) do if o.peer == peer and not o.isDecoy then f = o break end end
			-- (someone unseen, to those they're fighting: their words would say where they are)
			if f and (JS.truthy(f:get_stealthed()) or JS.truthy(f:get_hidden()) or JS.truthy(f.vanish)) and not (mine and not M.game:foes(mine, f)) then return nil end
		end
		if f and (not f.alive or f._goneAt and f._goneAt ~= 0) then return nil end
	end
	if not f then return nil end
	return (f.x - r.left) * r.scale * K, (f.y - (if M.state == "lobby" then 50 else 46) - r.top) * r.scale * K
end
local chat = require(Runtime:WaitForChild("chat"))(gui, me, phone, headOf, function()
	local M = app.R["arena/main.js"]
	if asking or typing() or M.paused or M.locker or M.picker or M.soundPanel then return false end
	return M.state == "lobby" or M.state == "fight" or M.state == "intro" or M.state == "training"
end, blur)
app.chat = chat

------------------------------------------------------------ frame by frame

local function resized()
	local w, h, k = sizes()
	if w == W and h == H and k == K then return end
	W, H, K = w, h, k
	app.resize(W, H, 1 / K)
	CV.ready(app.screen)
	cards.size(K, W, H)
end
-- the effects this match'll want, made before it starts
local frameN = 0
local function prepare()
	local M = app.R["arena/main.js"]
	local skills = { G.arena.settings.myskill }
	if M.game and M.game.fighters then for _, f in JS.of(M.game.fighters) do skills[#skills + 1] = f.usingSkill or f.skill end end
	JS.flips.prepare(skills, M.state ~= "fight" and M.state ~= "intro")
end
local busy = false
local stat = { frames = 0, work = 0, worst = 0, t = os.clock() }
G.stat = stat
app.stat = stat
RunService.RenderStepped:Connect(function()
	if busy then return end   -- (still waiting for something typed)
	resized()
	if frameN % 30 == 0 then edges() end
	busy = true
	task.spawn(function()
		local t0 = os.clock()
		JS.runFrame()
		local t1 = os.clock()
		JS.guard("put", layers.finish)   -- (whatever goes wrong in one frame, there's a next one)
		do
			local s = app.R["arena/main.js"].state
			JS.guard("chat", chat.frame)
			chat.place(edgeL + 12, topY + 6, chat.may and (s == "lobby" or FIGHTING[s] == true))
		end
		JS.guard("end", CV.endFrame)
		JS.guard("flips", JS.flips.endFrame)
		-- (effects to come, in what's left of the frame: less of it while there's a fight on)
		frameN += 1
		if frameN % 30 == 0 then JS.guard("prepare", prepare) end
		if JS.flips.left() > 0 then
			local state, used = app.R["arena/main.js"].state, os.clock() - t0
			if state == "fight" then if used < 0.004 then JS.guard("flips", JS.flips.work, 0, true) end   -- (one at the most, and only with time to spare)
			else JS.guard("flips", JS.flips.work, if state == "intro" then 0.012 else 0.006) end
		end
		busy = false
		stat.put = (stat.put or 0) + os.clock() - t1
		local d = os.clock() - t0
		stat.frames += 1; stat.work += d; stat.last = d
		if d > stat.worst then stat.worst = d end
		if os.clock() - stat.t > 1 then
			stat.putms = (stat.put or 0) / stat.frames * 1000; stat.put = 0
			stat.fps, stat.ms, stat.max = stat.frames / (os.clock() - stat.t), stat.work / stat.frames * 1000, stat.worst * 1000
			stat.frames, stat.work, stat.worst, stat.t = 0, 0, 0, os.clock()
		end
	end)
	UIS.MouseIconEnabled = app.screen.style.cursor ~= "none"
	if dirty and os.clock() > saveAt then dirty = false; (net:WaitForChild("Save") :: RemoteEvent):FireServer(kept) end
end)

-- in Studio: a way in for tests (tools/studio.js)
if RunService:IsStudio() then
	local f = Instance.new("BindableFunction")
	f.Name = "Debug"
	f.OnInvoke = function(what, ...)
		local M = app.R["arena/main.js"]
		if what == "stat" then return string.format("lua %d MB  holding %.1fM of %.1fM  %s %dx%d k %.2f  fps %.0f  frame %.1f ms  worst %.0f  native %d soft %d patch %d made %d upload %d keeping %d  put %.1f ms  sprites %d canvases %d hud %d labels %d atlases %d  effects made %d played %d late %d waiting %d %.1f MB %.0f ms  copied %d blank %d early %d%s", math.floor(gcinfo() / 1024), (CV.holding()) / 1e6, select(2, CV.holding()) / 1e6, M.state, W, H, K, stat.fps or 0, stat.ms or 0, stat.max or 0, CV.stats.native, CV.stats.soft, CV.stats.patch, CV.stats.made, CV.stats.upload, CV.keeping(), stat.putms or 0, layers.stats.sprites, layers.stats.canvases, layers.stats.hud, cards.made(), #layers.atlases, JS.flips.stats.baked, JS.flips.stats.played, JS.flips.stats.late, JS.flips.left(), JS.flips.stats.bytes / 1e6, JS.flips.stats.ms, cards.stats.copied, cards.stats.blank, cards.stats.early, cards.stats.what)
		elseif what == "start" then
			local s = G.arena.settings
			for k, v in (...) do s[k] = v end
			M.startMatch()
		elseif what == "go" then M.state = "lobby"; M.paused = false; M.locker = nil; M.picker = nil; if ... then M.openStation(nil, ...) end   -- (one of the lobby's stalls)
		elseif what == "locker" then M.openLocker(nil, { use = ... })
		elseif what == "live" then local t = {}; for k, n in JS.flips.live do t[#t + 1] = k .. " " .. n end return table.concat(t, "; ")   -- (effects that weren't made beforehand)
		elseif what == "maps" then M.pickMap(nil, function() end)
		elseif what == "pause" then M.paused = true
		elseif what == "training" then M.startTraining()
		elseif what == "auto" then   -- "you" play by yourself
			local on = ...
			M.testControl = nil
			if on then task.spawn(function()
				while f.Parent do
					local p, best, bd = M.player, nil, 1e9
					for _, o in JS.of(M.game.fighters) do if o ~= p and o.alive then local d = math.abs(o.x - p.x) + math.abs(o.y - p.y); if d < bd then best, bd = o, d end end end
					local function r(k) return math.random() < k end
					M.testControl = { move = if best and r(0.7) then (if best.x > p.x then 1 else -1) else 0, up = r(0.2), down = r(0.1), jump = r(0.1), jumpHeld = r(0.5), fire = r(0.5), reload = false, sprint = r(0.4), roll = r(0.04), melee = r(0.05), skill = r(0.2), slot = 0, cycle = 0, aim = best and math.atan2(best.y - p.y, best.x - p.x) or 0, target = best and { x = best.x, y = best.y - 14 } or nil }
					task.wait(0.1)
				end
			end) end
		elseif what == "limit" then CV.limit((...))
		elseif what == "cap" then CV.cap, CV.full, CV.none = (...), 0, 0
		elseif what == "whose" then return CV.whose()
		elseif what == "capped" then return `full {CV.full}, none {CV.none}`
		elseif what == "say" then app.chat.say(...)
		elseif what == "head" then return headOf(...)
		elseif what == "chat" then app.chat.open()
		elseif what == "other" then   -- (a bot taken for another player: where would their words go, seen, unseen, on your side?)
			local f, mine = nil, M.player
			for _, o in JS.of(M.game.fighters) do if o ~= mine and o.alive then f = o break end end
			f.peer = "p777"
			local function w() local x, y = headOf(777); return if x then string.format("%d,%d", x, y) else "nowhere" end
			local out = "seen " .. w()
			local had, foes = f.cloak, M.game.foes
			f.cloak = { out = false, flick = -1, t = 5 }; out ..= "  unseen foe " .. w()
			M.game.foes = function() return false end; out ..= "  unseen friend " .. w()
			M.game.foes, f.cloak, f.peer = foes, had, nil
			return out
		elseif what == "trace" then return require(RS:WaitForChild("Dev"):WaitForChild("trace"))({ JS = JS, R = app.R }, ...)
		elseif what == "prof" then return require(RS:WaitForChild("Dev"):WaitForChild("prof"))(app, CV, ...)
		elseif what == "spikes" then
			local out = {}
			for _, k in (...) do
				local s = G.arena.settings
				s.botskill, s.myskill, s.cd, s.map, s.mode, s.bots, s.time, s.lives = k, k, 0.25, "lab", "ffa", 3, 0, 9
				M.startMatch()
				task.wait(2)
				out[#out + 1] = k .. "\n" .. require(RS:WaitForChild("Dev"):WaitForChild("prof"))(app, CV, select(2, ...), true)
			end
			return table.concat(out, "\n")
		elseif what == "heap" then   -- what the memory's in: tables by module
			local seen, out = {}, {}
			local function size(t)
				if seen[t] then return 0 end
				seen[t] = true
				local n, stack = 0, { t }
				while #stack > 0 do
					local o = table.remove(stack)
					if type(o) == "buffer" then n += buffer.len(o)
					elseif type(o) == "table" then
						for k, v in next, o do
							n += 32
							if type(v) == "table" or type(v) == "buffer" then if not seen[v] then seen[v] = true; stack[#stack + 1] = v end end
							if type(k) == "table" and not seen[k] then seen[k] = true; stack[#stack + 1] = k end
						end
					end
				end
				return n
			end
			seen[G] = true; seen[app.R] = true; seen[CV] = true
			for _, m in app.R do seen[m] = true end
			for name, m in app.R do for k, v in m do if type(v) == "table" or type(v) == "buffer" then
				local n = size(v)
				if n > 400000 then out[#out + 1] = { n, name .. " " .. tostring(k) } end
			end end end
			table.sort(out, function(a, b) return a[1] > b[1] end)
			local l = {}
			for i = 1, math.min(25, #out) do l[i] = string.format("%6.1f MB %s", out[i][1] / 1e6, out[i][2]) end
			return table.concat(l, "\n")
		elseif what == "sweep" then   -- a while with each skill: how long the frames take, how many pixels go through Luau
			local out = {}
			local secs, map, bots = select(2, ...) or 4, select(3, ...) or "lab", select(4, ...) or 3
			for _, k in (...) do
				local s = G.arena.settings
				s.botskill, s.myskill, s.cd, s.map, s.mode, s.bots, s.time, s.lives = if k == "random" then nil else k, if k == "random" then nil else k, 0.25, map, "ffa", bots, 0, 9
				M.startMatch()
				task.wait(2)
				local l, late, baked = {}, JS.flips.stats.late, JS.flips.stats.baked
				local patches = CV.stats.patch
				local t0 = os.clock()
				while os.clock() - t0 < secs do
					for _, f in JS.of(M.game.fighters) do f.hp = 300 end
					task.wait()
					l[#l + 1] = stat.last * 1000
				end
				local sum, over8, over16 = 0, 0, 0
				for _, v in l do sum += v; if v > 8.3 then over8 += 1 end if v > 16.6 then over16 += 1 end end
				table.sort(l)
				out[#out + 1] = string.format("%-9s %5.1f ms  99%% under %5.1f  worst %5.1f  frames %d, %d over 8.3, %d over 16.6  read back %d  effects made meanwhile %d, stood in for %d", k, sum / #l, l[math.ceil(#l * 0.99)], l[#l], #l, over8, over16, CV.stats.patch - patches, JS.flips.stats.baked - baked, JS.flips.stats.late - late)
			end
			return table.concat(out, "\n")
		elseif what == "sound" then app.R["arena/sound.js"].sound:start(); app.R["arena/sound.js"].sound:set("master", ...)
		elseif what == "store" then local t = (net:WaitForChild("Load") :: RemoteFunction):InvokeServer(); return G.JSON:stringify(t)
		elseif what == "me" then
			local f = M.player
			return if not f then M.state else string.format("%s  x %.0f y %.0f  aim %.2f  slot %s  gun %s %s  melee %s  skill %s  state %s", M.state, f.x, f.y, f.aim or 0, tostring(f.slot), tostring(f.gun and f.gun.def.key), tostring(f.gun and f.gun.ammo), tostring(f.melee and f.melee.def.key), tostring(f.skill), tostring(f.state))
		elseif what == "set" then for k, v in (...) do M[k] = v end
		end
		return "ok"
	end
	f.Parent = me
end
