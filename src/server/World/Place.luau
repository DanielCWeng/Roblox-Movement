--!strict
-- Place: what the rest of the game may ask of the map. Owner: MAP. The plan is Config.Place, the design docs/v3/MAP.md.

local Breaks = require("./Breaks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local DuelBoards = require("./DuelBoards")
local FightTypes = require("../Fight/FightTypes")
local FreeSpot = require("./FreeSpot")
local Regions = require("@game/ReplicatedStorage/Shared/Core/Regions")
local Throwables = require("./Throwables")
local Underground = require("@game/ReplicatedStorage/Shared/Core/Underground")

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
	local middle = DuelBoards.middle(board)
	local half = Vector3.new(0, 0, Config.Place.DuelBoards.StartApart / 2)
	return CFrame.lookAt(middle + half, middle), CFrame.lookAt(middle - half, middle)
end

-- Builds or repaints a duel board in the colours of the two characters, and takes it down again.
function Place.openDuelBoard(board: number, characterA: string, characterB: string)
	DuelBoards.open(board, characterA, characterB)
end

function Place.closeDuelBoard(board: number)
	DuelBoards.close(board)
end

-- The nearest place where a body fits, for putting people back after scenes and domains.
function Place.freeSpot(near: CFrame): CFrame
	return FreeSpot.near(near)
end

-- Breaks what can break within the radius. power: 1 skill, 2 awakened skill or domain. by gets the credit.
function Place.breakAt(at: Vector3, radius: number, power: number, by: FightTypes.Fighter?)
	local found = Breaks.near(at, radius, power)
	if #found > 0 then
		Breaks.smash(found, if by then by.Root.Position else at, power, by)
	end
end

-- The thing this fighter could pick up now, or nil. ThrowSystem's prompt does it; Moves may put it on the M1 button.
function Place.throwableNear(fighter: FightTypes.Fighter): Instance?
	local one = Throwables.near(fighter)
	return if one then one.Model else nil
end

-- "Training" or a district key of Config.Place.Districts; "Subway" under the table, "Outside" on the streets.
function Place.districtAt(at: Vector3): string
	if Underground.at(at) then
		return "Subway"
	end
	return Regions.at(at.X, at.Z)
end

return Place
