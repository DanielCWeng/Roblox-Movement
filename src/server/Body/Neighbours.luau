--!strict
-- Neighbours: who stands close to a body, as Core/RoomAhead wants it.

local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local RoomAhead = require("@game/ReplicatedStorage/Shared/Core/RoomAhead")

type Fighter = FightTypes.Fighter

local NEAR = 40

local Neighbours = {}

-- Flat places of everybody near who stands on the same level, seen from this body.
function Neighbours.around(fighter: Fighter, level: number?): { { X: number, Z: number } }
	local here = fighter.Root.Position
	local list = {}
	for _, other in Fighters.all() do
		local down = other.State.dead or FighterState.isRagdolled(other.State, Fighters.time(other))
		if other ~= fighter and other.Arena == fighter.Arena and not down then
			local way = other.Root.Position - here
			if way.Magnitude < NEAR and math.abs(way.Y) < (level or RoomAhead.SAME_LEVEL) then
				table.insert(list, { X = way.X, Z = way.Z })
			end
		end
	end
	return list
end

function Neighbours.room(fighter: Fighter, direction: Vector3, gap: number?): number
	return if gap
		then RoomAhead.studs(direction.X, direction.Z, Neighbours.around(fighter, RoomAhead.FROM_A_JUMP), gap)
		else math.huge
end

return Neighbours
