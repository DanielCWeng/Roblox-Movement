--!strict
--[[
	Screen: effects on the whole picture: flash, speed lines, tint.
	Only for one's own fight: what others do never touches this player's whole picture.
	The limits protect people who react to flicker: two flashes a second at most, never strong, never saturated red.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local Build = require("../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Flicker = require("@game/ReplicatedStorage/Shared/Core/Flicker")
local Settings = require("../Modes/Settings")
local Timeline = require("./Timeline")
local Whose = require("./Whose")

local LIMITS = Config.Art.Limits
local IVORY = Build.rgb(Config.Art.Colors.Ivory)

local Screen = {}

local function gui(name: string, order: number): ScreenGui
	local made = Instance.new("ScreenGui")
	made.Name = name
	made.IgnoreGuiInset = true
	made.ResetOnSpawn = false
	made.DisplayOrder = order
	made.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return made
end

local flashFrame: Frame?
local flicker = Flicker.new(LIMITS.FlashesPerSecond)
local endFlash: (() -> ())?

-- Without the red that is dangerous when it flashes.
function Screen.calm(color: Color3): Color3
	local h, s, v = color:ToHSV()
	local red = h < 0.06 or h > 0.92
	return if red and s > 0.35 then Color3.fromHSV(h, 0.35, v) else color
end

-- Asked by everything that turns the whole picture bright for a moment. Yes counts as one of the flashes of this second.
function Screen.mayFlash(): boolean
	return flicker:allows(os.clock())
end

-- strength 0 to 1, of what is allowed
function Screen.flash(color: Color3, strength: number, seconds: number)
	if Whose.isQuiet() or not Screen.mayFlash() then
		return
	end
	local frame = flashFrame
	if not frame then
		local made = Instance.new("Frame")
		made.Size = UDim2.fromScale(1, 1)
		made.BorderSizePixel = 0
		made.BackgroundTransparency = 1
		made.Parent = gui("Flash", 90)
		flashFrame = made
		frame = made
	end
	assert(frame)
	if endFlash then
		endFlash()
	end
	local most = if Settings.get("Flashes") then LIMITS.FlashStrength else LIMITS.FlashStrengthReduced
	frame.BackgroundColor3 = Screen.calm(color)
	endFlash = Timeline.add(seconds, function(t)
		frame.BackgroundTransparency = 1 - math.min(strength, 1) * most * (1 - t) ^ 1.6
	end, function()
		frame.BackgroundTransparency = 1
	end)
end

local LINES = 34
local LINES_OPACITY = Config.Art.ClearView.SpeedLines
local lines: { Frame }?
local endLines: (() -> ())?
local random = Random.new()

local function makeLines(): { Frame }
	local parent = gui("SpeedLines", 5)
	local made = {}
	for i = 1, LINES do
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BackgroundColor3 = IVORY
		line.BorderSizePixel = 0
		local fade = Instance.new("UIGradient")
		fade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		fade.Parent = line
		line.Visible = false
		line.Parent = parent
		made[i] = line
	end
	return made
end

-- Thin lines from the edges towards the middle, drawn anew every few frames like in a comic. strength 0 to 1.
function Screen.speedLines(strength: number, seconds: number)
	if Whose.isQuiet() then
		return
	end
	if endLines then
		endLines()
	end
	local all: { Frame } = lines or makeLines()
	lines = all
	local drawn = -1
	endLines = Timeline.add(seconds, function(t)
		local power = strength * math.min(1, (1 - t) * 3)
		local picture = math.floor(t * seconds * 24)
		for i, line in ipairs(all) do
			line.Visible = i <= LINES * (0.4 + 0.6 * power)
			if picture ~= drawn then
				local angle = (i + random:NextNumber(-0.45, 0.45)) / LINES * math.pi * 2
				local long = random:NextNumber(0.16, 0.34) * (0.6 + 0.4 * strength)
				line.Size = UDim2.new(long, 0, 0, random:NextInteger(1, 4))
				-- the middle of the line, on an ellipse around the screen
				line.Position = UDim2.fromScale(
					0.5 + math.cos(angle) * (0.72 - long * 0.3),
					0.5 + math.sin(angle) * (0.68 - long * 0.3)
				)
				local view = workspace.CurrentCamera.ViewportSize
				line.Rotation = math.deg(math.atan2(math.sin(angle) * view.Y, math.cos(angle) * view.X)) + 180
			end
			line.BackgroundTransparency = 1 - LINES_OPACITY * power
		end
		drawn = picture
	end, function()
		for _, line in ipairs(all) do
			line.Visible = false
		end
	end)
end

type Tint = { Effect: ColorCorrectionEffect, Stop: (() -> ())? }
local tints: { [string]: Tint } = {}
local NEUTRAL: { [string]: any } = { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }

local function blend(from: any, to: any, t: number): any
	return if typeof(from) == "Color3" then from:Lerp(to, t) else from + (to - from) * t
end

--[[
	Colour correction for a reason ("Domain", "Awakening"): several reasons add up, each ends by itself.
	properties: any of Brightness, Contrast, Saturation, TintColor; nil ends it.
]]
function Screen.tint(reason: string, properties: { [string]: any }?, fadeSeconds: number?)
	local tint = tints[reason]
	if properties and Whose.isQuiet() then
		return
	end
	if not tint then
		if not properties then
			return
		end
		local effect = Instance.new("ColorCorrectionEffect")
		effect.Name = "FxTint" -- by this name Scenes/Light leaves it alone
		effect.Parent = Lighting
		tint = { Effect = effect, Stop = nil }
		tints[reason] = tint
	end
	if tint.Stop then
		tint.Stop()
	end
	local from: { [string]: any }, to: { [string]: any } = {}, {}
	for name, neutral in NEUTRAL do
		from[name] = (tint.Effect :: any)[name]
		to[name] = if properties and properties[name] ~= nil then properties[name] else neutral
	end
	local stopped = false
	local stop = Timeline.add(fadeSeconds or 0.2, function(t)
		for name in NEUTRAL do
			(tint.Effect :: any)[name] = blend(from[name], to[name], t)
		end
	end, function()
		if stopped then
			return
		end
		for name in NEUTRAL do
			(tint.Effect :: any)[name] = to[name]
		end
		tint.Stop = nil
		if not properties then
			tint.Effect:Destroy()
			tints[reason] = nil
		end
	end)
	tint.Stop = function()
		stopped = true
		stop()
	end
end

return Screen
