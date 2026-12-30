--!strict
--[[
	Sights: who he means when the camera looks level and they are high above it, on their way up from his own kick. The
	player's screen measures the angle over the floor (Control/Aim); here it is measured the same way.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local MORE_DEGREES = 10 -- for the one the player's screen named: that was a moment ago
local RIGHT_ABOVE = 3 -- studs over the floor from which a direction means something

local function level(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

return function(cast: Cast): Fighter?
	if cast.Target then
		return cast.Target
	end
	local fighter = cast.Fighter
	local from, look = fighter.Root.Position, level(cast.Aim.Look)
	local best: Fighter?, bestShare = nil, 1
	for _, other in Fighters.near(fighter.Arena, from, cast.Params.Range) do
		if Fighters.canHurt(fighter, other) then
			local way = level(other.Root.Position - from)
			local angle = if way.Magnitude < RIGHT_ABOVE then 0 else math.deg(look:Angle(way))
			local most = cast.Params.AimDegrees + if other == cast.Aim.Target then MORE_DEGREES else 0
			if angle / most <= bestShare and Hitbox.clear(from, other.Root.Position) then
				best, bestShare = other, angle / most
			end
		end
	end
	return best
end
