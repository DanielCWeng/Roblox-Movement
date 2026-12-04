--[[
	DummyMenu: the training panel (press M to show/hide). Behaviour mode buttons for the training dummy, the
	sparring dummy's difficulty, reset, and the developer tools: slow motion (0.25x), hitbox view, frame-data bar,
	and the combat systems v2 shortcuts (fill your Eval bar, empty your clock, a double K.O. to see the stalemate).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)

local Theme = require(script.Parent.Theme)

local DummyMenu = {}

local gui: ScreenGui
local modeButtons: { [string]: TextButton } = {}
local difficultyButtons: { [string]: TextButton } = {}
local toggleButtons: { [string]: { button: TextButton, get: () -> boolean } } = {}
DummyMenu.onDebugToggle = nil :: ((boolean) -> ())?
DummyMenu.debugVisible = Config.Debug.ShowOverlayOnStart

local PANEL_WIDTH = 240

local MODES = {
	{ "Idle", "Idle", "Combos, damage" },
	{ "Block", "Block", "Guard break, parry timing" },
	{ "Counter", "Counter on hit 3", "I-frames, perfect dodge" },
	{ "DashSpam", "Dash spam", "En Passant capture" },
	{ "Repeat", "Repeat same move", "Gotham's passive tell" },
	{ "Projectile", "Projectile", "Dodge timing at range" },
}

local function button(parent: Instance, y: number, text: string, sub: string?, onClick: () -> ()): TextButton
	local b = Theme.make("TextButton", {
		Size = UDim2.new(1, -16, 0, if sub then 40 else 30),
		Position = UDim2.fromOffset(8, y),
		BackgroundColor3 = Color3.fromRGB(36, 36, 42),
		AutoButtonColor = true,
		Text = "",
		Parent = parent,
	}) :: TextButton
	Theme.corner(b, 6)
	Theme.label({ Text = text, Size = UDim2.new(1, -12, 0, if sub then 22 else 26), Position = UDim2.fromOffset(6, 2), Font = Theme.FontHeavy, TextXAlignment = Enum.TextXAlignment.Left, Parent = b })
	if sub then
		Theme.label({ Text = sub, Size = UDim2.new(1, -12, 0, 14), Position = UDim2.fromOffset(6, 23), TextColor3 = Color3.fromRGB(170, 170, 180), TextXAlignment = Enum.TextXAlignment.Left, Parent = b })
	end
	b.Activated:Connect(onClick)
	return b
end

local function refresh()
	local mode = workspace:GetAttribute("DummyMode")
	for id, b in modeButtons do
		b.BackgroundColor3 = if id == mode then Theme.Gold else Color3.fromRGB(36, 36, 42)
	end
	local difficulty = workspace:GetAttribute("SparringDifficulty")
	for id, b in difficultyButtons do
		b.BackgroundColor3 = if id == difficulty then Theme.Gold else Color3.fromRGB(36, 36, 42)
	end
	for _, t in toggleButtons do
		t.button.BackgroundColor3 = if t.get() then Color3.fromRGB(60, 140, 80) else Color3.fromRGB(36, 36, 42)
	end
end

function DummyMenu.setDebugVisible(on: boolean)
	DummyMenu.debugVisible = on
	if DummyMenu.onDebugToggle then
		DummyMenu.onDebugToggle(on)
	end
	refresh()
end

function DummyMenu.toggle()
	gui.Enabled = not gui.Enabled
end

function DummyMenu.init()
	local debugAllowed = Players.LocalPlayer:GetAttribute("DebugAllowed") == true
	gui = Theme.make("ScreenGui", { Name = "DummyMenu", ResetOnSpawn = false }) :: ScreenGui
	local panel = Theme.make("Frame", {
		Position = UDim2.new(0, 16, 0.5, -250),
		Size = UDim2.fromOffset(PANEL_WIDTH, 520),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.1,
		Parent = gui,
	}) :: Frame
	Theme.corner(panel, 8)
	Theme.stroke(panel)
	Theme.label({ Text = "TRAINING DUMMY  (M)  left", Size = UDim2.new(1, -16, 0, 24), Position = UDim2.fromOffset(8, 6), Font = Theme.FontHeavy, TextColor3 = Theme.Gold, Parent = panel })
	local remote = Net.get("Dummy")
	local y = 36
	for _, m in MODES do
		modeButtons[m[1]] = button(panel, y, m[2], m[3], function()
			remote:FireServer("SetMode", m[1])
		end)
		y += 44
	end
	y += 6
	Theme.label({ Text = "SPARRING DUMMY  right, hold E", Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, y), TextColor3 = Theme.Gold, Parent = panel })
	y += 22
	local order = Config.Sparring.DifficultyOrder
	local gap = 6
	local w = (PANEL_WIDTH - 16 - gap * (#order - 1)) / #order
	for i, name in order do
		local b = Theme.make("TextButton", {
			Size = UDim2.fromOffset(w, 28),
			Position = UDim2.fromOffset(8 + (i - 1) * (w + gap), y),
			BackgroundColor3 = Color3.fromRGB(36, 36, 42),
			AutoButtonColor = true,
			Text = name,
			Font = Theme.FontHeavy,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 14,
			Parent = panel,
		}) :: TextButton
		Theme.corner(b, 6)
		b.Activated:Connect(function()
			remote:FireServer("SetDifficulty", name)
		end)
		difficultyButtons[name] = b
	end
	y += 34
	button(panel, y, "Reset HP + cooldowns", nil, function()
		remote:FireServer("Reset")
	end)
	y += 40
	if debugAllowed then
		Theme.label({ Text = "DEVELOPER", Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, y), TextColor3 = Theme.Gold, Parent = panel })
		y += 22
		toggleButtons.SlowMo = {
			button = button(panel, y, string.format("Slow motion %.2fx", Config.SlowMo.DebugScale), nil, function()
				remote:FireServer("SlowMo", not workspace:GetAttribute("DebugSlowMo"))
			end),
			get = function()
				return workspace:GetAttribute("DebugSlowMo") == true
			end,
		}
		y += 34
		toggleButtons.Hitboxes = {
			button = button(panel, y, "Hitboxes + hurtboxes", nil, function()
				remote:FireServer("Hitboxes", not workspace:GetAttribute("DebugHitboxes"))
			end),
			get = function()
				return workspace:GetAttribute("DebugHitboxes") == true
			end,
		}
		y += 34
		toggleButtons.FrameBar = {
			button = button(panel, y, "Frame-data bar (P)", nil, function()
				DummyMenu.setDebugVisible(not DummyMenu.debugVisible)
			end),
			get = function()
				return DummyMenu.debugVisible
			end,
		}
		y += 34
		for _, tool in {
			{ "FillEval", "Fill my Eval bar (M1)" },
			{ "EmptyClock", "Empty my clock" },
			{ "DoubleKO", "Double K.O. test (stalemate)" },
		} do
			button(panel, y, tool[2], nil, function()
				remote:FireServer(tool[1])
			end)
			y += 34
		end
	end
	panel.Size = UDim2.fromOffset(PANEL_WIDTH, y + 8)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, attr in { "DummyMode", "DebugSlowMo", "DebugHitboxes", "SparringDifficulty" } do
		workspace:GetAttributeChangedSignal(attr):Connect(refresh)
	end
	refresh()
end

return DummyMenu
