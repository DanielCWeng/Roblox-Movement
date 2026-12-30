--!strict
--[[
	Quality: how much may be drawn for something at this place, now. Owner: CORE_KIT.
	From the Effects setting, the kind of device, the distance and how full the picture already is. 0 = not at all.
]]

local UserInputService = game:GetService("UserInputService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paper = require("./Paper")
local Pool = require("./Pool")
local Settings = require("../Modes/Settings")

local LIMITS = Config.Art.Limits
local CLOSE = 45 -- studs: everything

local Quality = {}

local function level(): string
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

function Quality.limits(): { Emitters: number, LooseSquares: number, Parts: number, Detail: number }
	return (LIMITS :: any)[level()]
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
	local room = math.clamp(1.4 - full, 0.15, 1)
	return limits.Detail * far * room
end

return Quality
