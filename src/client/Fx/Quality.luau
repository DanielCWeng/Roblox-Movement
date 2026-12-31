--!strict
--[[
	Quality: how much may be drawn for something at this place, now.
	From the Effects setting, the kind of device, the distance, how full the picture already is, and how many fighters are
	about: twenty people may all hit in the same moment, before anything has filled the picture. 0 = not at all.
]]

local UserInputService = game:GetService("UserInputService")

local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paper = require("./Paper")
local Pool = require("./Pool")
local Settings = require("../Modes/Settings")
local Whose = require("./Whose")

local LIMITS = Config.Art.Limits
local CLOSE = 45 -- studs: everything

local COUNT_EVERY = 0.5 -- seconds

local Quality = {}

local crowdShare, countedAt = 1, -math.huge

local function crowd(): number
	local now = os.clock()
	if now - countedAt > COUNT_EVERY then
		countedAt = now
		local eye = workspace.CurrentCamera.CFrame.Position
		local near = 0
		for _, body in Bodies.all() do
			if (body.Root.Position - eye).Magnitude < LIMITS.TinyEffectsWithin then
				near += 1
			end
		end
		crowdShare = math.clamp(LIMITS.CrowdFrom / math.max(near, 1), LIMITS.CrowdLeast, 1)
	end
	return crowdShare
end

-- Low, Medium or High.
function Quality.level(): string
	local chosen = Settings.get("Effects")
	if chosen ~= "Auto" then
		return chosen
	end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Low"
	end
	-- Roblox's own slider, where the player has touched it.
	local ok, saved = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return if ok and saved > 0 and saved <= 5 then "Medium" else "High"
end

type Limits = { Emitters: number, LooseSquares: number, Parts: number, Detail: number, Rubble: number, Scars: number }

function Quality.limits(): Limits
	return (LIMITS :: any)[Quality.level()]
end

-- small: is it one of those that nobody misses from afar?
function Quality.at(at: Vector3, small: boolean?): number
	local distance = (workspace.CurrentCamera.CFrame.Position - at).Magnitude
	local reach = if small then LIMITS.TinyEffectsWithin else LIMITS.SmallEffectsWithin
	if distance > reach then
		return 0
	end
	local limits = Quality.limits()
	local far = 1 - 0.6 * math.clamp((distance - CLOSE) / (reach - CLOSE), 0, 1)
	local full = math.max(Paper.count() / limits.LooseSquares, Pool.used() / limits.Parts)
	local room = math.clamp(1.3 - full, 0.08, 1)
	local share = if Whose.isQuiet() then Config.Art.ClearView.OthersDetail else 1
	return limits.Detail * far * share * math.min(room, crowd())
end

return Quality
