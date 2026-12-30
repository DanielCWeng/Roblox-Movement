--!strict
--[[
	Place: what the rest of the game may ask of the map. Owner: MAP. The plan is Config.Place, the design docs/v3/MAP.md.
	Until MAP builds the town, PlaceSystem lays a plain floor, so that fighting can be worked on.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")

local Place = {}

local function lookingAtMiddle(x: number, z: number): CFrame
	local at = Vector3.new(x, 0, z)
	return if at.Magnitude < 1 then CFrame.new(at) else CFrame.lookAt(at, Vector3.zero)
end

-- A spawn point away from enemies: the one whose nearest avoided position is farthest. Feet on the ground, facing the middle.
function Place.spawnPoint(avoid: { Vector3 }): CFrame
	local best, bestDistance = Config.Place.Spawns[1], -1
	for _, spawn in Config.Place.Spawns do
		local nearest = math.huge
		for _, other in avoid do
			nearest = math.min(nearest, (Vector3.new(spawn[1], 0, spawn[2]) - other).Magnitude)
		end
		if nearest > bestDistance then
			best, bestDistance = spawn, nearest
		end
	end
	return lookingAtMiddle(best[1], best[2])
end

-- The two starting places on a duel board, 1 to Config.Game.Duel.Boards.
function Place.duelStarts(board: number): (CFrame, CFrame)
	local plan = Config.Place.DuelBoards
	local middle = Vector3.new(plan.First[1] + plan.Apart * (board - 1), plan.First[2], plan.First[3])
	local half = Vector3.new(0, 0, plan.StartApart / 2)
	return CFrame.lookAt(middle + half, middle), CFrame.lookAt(middle - half, middle)
end

-- Builds or repaints a duel board in the colours of the two characters, and takes it down again.
function Place.openDuelBoard(_board: number, _characterA: string, _characterB: string) end
function Place.closeDuelBoard(_board: number) end

-- The nearest place where a body fits, for putting people back after scenes and domains.
function Place.freeSpot(near: CFrame): CFrame
	return near
end

-- Breaks what can break within the radius. power: 1 skill, 2 awakened skill or domain. by gets the credit.
function Place.breakAt(_at: Vector3, _radius: number, _power: number, _by: FightTypes.Fighter?) end

-- The thing this fighter could pick up now, or nil. Moves use Slots to put "Throw it" on the M1 button.
function Place.throwableNear(_fighter: FightTypes.Fighter): Instance?
	return nil
end

-- "Training" or a district key of Config.Place.Districts; "Outside" on the streets.
function Place.districtAt(at: Vector3): string
	for key, district in Config.Place.Districts do
		if
			math.abs(at.X - district.At[1]) <= district.Size[1] / 2
			and math.abs(at.Z - district.At[2]) <= district.Size[2] / 2
		then
			return key
		end
	end
	return "Outside"
end

return Place
