--!strict
--[[
	Gloom: the light under the table. Owner: MAP. On the way down the afternoon stays behind and lamplight takes over: a warm,
	low ambience, no sun, thin air so that the tunnel ends in the dark. In steps, because Scenes/Light lends the whole light.
]]

local Lighting = game:GetService("Lighting")

local Camera = require("../View/Camera")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Light = require("../Scenes/Light")

local RULE = Config.Place.Subway.Gloom
local REASON = "Subway"

local Gloom = {}

local shown = 0 -- steps of RULE.Steps
local day: { [string]: any } = {}

local function rgb(color: { number }): Color3
	return Color3.fromRGB(color[1], color[2], color[3])
end

local function remember()
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	day = {
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		Brightness = Lighting.Brightness,
		Atmosphere = if air
			then {
				Density = air.Density,
				Color = air.Color,
				Decay = air.Decay,
				Haze = air.Haze,
				Glare = air.Glare,
				Offset = air.Offset,
			}
			else nil,
	}
end

local function apply(share: number)
	local air = day.Atmosphere
	Light.push(REASON, {
		Ambient = (day.Ambient :: Color3):Lerp(rgb(RULE.Ambient), share),
		OutdoorAmbient = (day.OutdoorAmbient :: Color3):Lerp(rgb(RULE.Ambient), share),
		Brightness = day.Brightness * (1 - share),
		Atmosphere = air and {
			Density = air.Density + (RULE.Density - air.Density) * share,
			Color = air.Color:Lerp(rgb(RULE.Air), share),
			Decay = air.Decay:Lerp(rgb(RULE.Air), share),
			Haze = air.Haze * (1 - share),
			Glare = air.Glare * (1 - share),
			Offset = air.Offset * (1 - share),
		},
	})
end

-- eye: where the camera is. A scene has its own light, and gives ours back.
function Gloom.step(eye: Vector3)
	if Camera.isTaken() then
		return
	end
	local share = if eye.Y > 100 then 0 else math.clamp((RULE.From - eye.Y) / (RULE.From - RULE.To), 0, 1)
	local step = math.round(share * RULE.Steps)
	if step == shown then
		return
	elseif shown == 0 then
		remember()
	end
	shown = step
	if step == 0 then
		Light.pop(REASON)
	else
		apply(step / RULE.Steps)
	end
end

return Gloom
