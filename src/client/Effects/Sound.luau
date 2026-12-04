--[[
	Sound: plays the named sound slots from Config.Sounds. Voice-line slots with no asset show a subtitle instead,
	so you can see every line fire before any voice is recorded. Never use a real person's voice.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local Sound = {}

local group: SoundGroup
local subtitleLabel: TextLabel
local subtitleToken = 0

function Sound.group(): SoundGroup
	return group
end

local function subtitle(text: string)
	if not subtitleLabel then
		return
	end
	subtitleLabel.Text = text
	subtitleLabel.TextTransparency = 0
	subtitleLabel.TextStrokeTransparency = 0.3
	subtitleToken += 1
	local token = subtitleToken
	task.delay(Config.UI.SubtitleSeconds, function()
		if subtitleToken == token then
			TweenService:Create(subtitleLabel, TweenInfo.new(0.3), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end

-- Play a slot. `at` is a model or part to play from (3D); nil plays it globally.
function Sound.play(slot: string, at: Instance?, opts: { [string]: any }?)
	local s = Config.Sounds[slot]
	if not s then
		return
	end
	if s.Subtitle then
		subtitle(s.Subtitle)
	end
	if s.Id == nil or s.Id == "" then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = s.Id
	sound.Volume = s.Volume or 1
	sound.PlaybackSpeed = (s.Pitch or 1) * (opts and opts.PitchScale or 1)
	sound.SoundGroup = if opts and opts.Ungrouped then nil else group
	local parent: Instance = SoundService
	if at then
		if at:IsA("Model") then
			parent = at:FindFirstChild("HumanoidRootPart") or at.PrimaryPart or SoundService
		elseif at:IsA("BasePart") or at:IsA("Attachment") then
			parent = at
		end
	end
	sound.Parent = parent
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	task.delay(6, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

function Sound.init()
	group = Instance.new("SoundGroup")
	group.Name = "Combat"
	group.Volume = 1
	group.Parent = SoundService

	local gui = Instance.new("ScreenGui")
	gui.Name = "Subtitles"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50
	gui.IgnoreGuiInset = true
	subtitleLabel = Instance.new("TextLabel")
	subtitleLabel.AnchorPoint = Vector2.new(0.5, 1)
	subtitleLabel.Position = UDim2.fromScale(0.5, 0.8)
	subtitleLabel.Size = UDim2.fromScale(0.8, 0.07)
	subtitleLabel.BackgroundTransparency = 1
	subtitleLabel.Font = Enum.Font.GothamBlack
	subtitleLabel.TextScaled = true
	subtitleLabel.TextColor3 = Color3.fromRGB(255, 230, 140)
	subtitleLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	subtitleLabel.TextTransparency = 1
	subtitleLabel.TextStrokeTransparency = 1
	subtitleLabel.Text = ""
	subtitleLabel.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

return Sound
