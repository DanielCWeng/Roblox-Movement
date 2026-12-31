--!strict
--[[
	Web of Threats ("Everything Is a Threat"): threads over the floor, and then they close on everybody who walks, dashes, blocks
	or attacks in the last moment before. It can't be blocked; standing still is the whole answer.
]]

local FightTypes = require("../../Fight/FightTypes")
local Dashes = require("../../Body/Dashes")
local Fighters = require("../../Fight/Fighters")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local function moves(fighter: Fighter, still: number): boolean
	local speed = fighter.Root.AssemblyLinearVelocity
	return fighter.Guard.blocking
		or fighter.Cast ~= nil
		or Dashes.isDashing(fighter)
		or Vector3.new(speed.X, 0, speed.Z).Magnitude > still
end

return function(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	local middle = Fighters.feet(fighter)
	cast:Show("Web", { At = middle, Radius = params.Radius })
	cast:Say("WebOfThreats")
	cast:Wait(params.WarnFrames - params.WatchFrames)
	local moved: { [Fighter]: number } = {}
	for _ = 1, params.WatchFrames do
		for _, other in Fighters.near(fighter.Arena, middle.Position, params.Radius) do
			if other ~= fighter and Fighters.canHurt(fighter, other) and moves(other, params.StillSpeed) then
				moved[other] = (moved[other] or 0) + 1
			end
		end
		cast:Wait(1)
	end
	local caught = {}
	for other, frames in moved do
		if frames >= params.Moved then
			table.insert(caught, other.Id)
		end
	end
	cast:Show("WebSnap", { At = middle, Radius = params.Radius, Victims = caught })
	for other, frames in moved do
		if frames >= params.Moved then
			cast:Give(other)
		end
	end
	cast:Recover()
end
