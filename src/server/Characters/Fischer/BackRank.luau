--!strict
--[[
	BackRank: shoulder first, and whoever is met comes along until something stops them. The victims slide on the same curve as
	he rushes, so a single order per victim keeps them in front of the hammer on every screen.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Place = require("../../World/Place")
local Push = require("../../Body/Push")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local DENT_RADIUS = 4

local walls = RaycastParams.new()
walls.FilterType = Enum.RaycastFilterType.Exclude
walls.RespectCanCollide = true

local function wallAhead(from: Vector3, look: Vector3, reach: number): RaycastResult?
	walls.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: any }
	local hit = workspace:Raycast(from, look * reach, walls)
	return if hit and math.abs(hit.Normal.Y) < 0.6 then hit else nil
end

-- How far the rush still goes: the rest of a curve that brakes evenly to a stop.
local function studsLeft(rush: any, framesLeft: number): number
	local share = framesLeft / rush.Frames
	return rush.Distance * share * share
end

return function(cast: Cast)
	local fighter, move, params = cast.Fighter, cast.Move, cast.Params
	local hits = move.Hits :: { Types.Hit }
	local contact = hits[1]
	local rush = (move.Motion :: any)[1]
	local carried: { Fighter } = {}

	local function take(victim: Fighter, framesLeft: number)
		local here = cast:Here()
		local ahead = (victim.Root.Position - here.Position):Dot(here.LookVector)
		local studs = studsLeft(rush, framesLeft) + math.max(0, params.Ahead - ahead)
		Push.slide(victim, here.LookVector, studs, framesLeft)
		table.insert(carried, victim)
	end

	local function meetWalls()
		local look = cast:Here().LookVector
		for i = #carried, 1, -1 do
			local victim = carried[i]
			local wall = wallAhead(victim.Root.Position, look, params.WallReach)
			if wall then
				table.remove(carried, i)
				cast:Give(victim, params.Wall)
				cast:Show("BackRankWall", { At = CFrame.lookAt(wall.Position, wall.Position + wall.Normal) })
				Place.breakAt(wall.Position, DENT_RADIUS, 1, fighter)
			end
		end
	end

	cast:Startup()
	for framesLeft = move.Active, 1, -1 do
		if framesLeft == move.Active then
			for _, victim in cast:Strike(contact) do
				take(victim, framesLeft)
			end
		else
			for _, victim in Hitbox.find(fighter, contact.Shape :: Types.Shape, cast:Here()) do
				if cast.Landed[victim] == nil and cast:Give(victim, contact) == "Hit" then
					take(victim, framesLeft)
				end
			end
		end
		meetWalls()
		cast:Wait(1)
	end
	for _, victim in carried do
		if Fighters.get(victim.Id) == victim then
			cast:Give(victim, hits[2])
		end
	end
	cast:Recover()
end
