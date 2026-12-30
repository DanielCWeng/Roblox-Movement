--!strict
-- What several of her scenes need: thread, the wind in the scarf, and the colours of the shots.

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Cloth = require("../Cloth")
local Cord = require("../Cord")
local Costume = require("../Costume")
local Look = require("../Look")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local Props = {}

Props.FACING = CFrame.Angles(0, math.pi, 0)
Props.AWAY = CFrame.new(0, -60, 0)
-- Her shots on the map: the light of a late afternoon, so that red stays red.
Props.Dusk = {
	Brightness = -0.04,
	Contrast = 0.18,
	Saturation = 0.02,
	TintColor = Color3.fromRGB(246, 218, 200),
}

function Props.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Props.out(t: number): number
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 3
end

-- Speeds up all the way, for what is thrown or falls.
function Props.falls(t: number): number
	return math.clamp(t, 0, 1) ^ 2.4
end

function Props.hand(body: Body?, side: string): Vector3?
	local part = body and body.Model:FindFirstChild(side .. "Hand", true) :: BasePart?
	return if part then part.Position else nil
end

--[[
	A double has nobody who moves its scarf, and the ribbons of an awakened body would jump along with it from mark to mark.
	wind: studs per second in the scene's coordinates; or what it is at each time.
]]
function Props.wind(stage: Stage, index: number, wind: Vector3 | (t: number) -> Vector3)
	local body = stage.Cast[index]
	if not (stage.Close and body and body.Character.Id == "Polgar") then
		return
	end
	for _, item in body.Model:GetDescendants() do
		if item:IsA("Trail") then
			item.Enabled = false
		end
	end
	stage:After(function(t)
		local blows = if type(wind) == "function" then wind(t) else wind
		Cloth.lay(body.Model, stage.Origin:VectorToWorldSpace(blows), t)
	end)
end

function Props.cord(stage: Stage, width: number, color: Color3?): Cord.Cord
	local cord = Cord.new(width, color)
	stage.Maid:Add(cord.Give)
	return cord
end

function Props.blades(stage: Stage, on: boolean)
	local own = stage.Cast[1]
	if stage.Close and own then
		Costume.blades(own, on)
	end
end

function Props.sparks(stage: Stage, middle: Vector3, wind: Vector3, color: Color3?, at: number?)
	Air.motes(stage, middle, Vector3.new(13, 9, 13), {
		Color = color or Look.Brass,
		Glow = true,
		Count = 30,
		Size = 0.09,
		Wind = wind,
		At = at,
	})
end

function Props.eachVictim(stage: Stage, act: (index: number) -> ())
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 then
			act(index)
		end
	end
end

return Props
