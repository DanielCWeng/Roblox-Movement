--!strict
-- Spot: where on the floor he means: the place in the middle of the screen, or the feet of whoever he looks at.

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")

local LEAST = 4 -- studs in front of him: never on his own toes
local FREE_DEGREES, LOCKED_DEGREES = 25, 9 -- how far beside the reticle somebody may stand and still be meant
local OVER, UNDER = 8, 40 -- where the search for the floor starts and how far down it looks
local WALL_GAP = 2

local Spot = {}

local walls = RaycastParams.new()
walls.FilterType = Enum.RaycastFilterType.Exclude
walls.RespectCanCollide = true

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Turned the way he looks. range: studs.
function Spot.aimed(cast: FightTypes.Cast, range: number): CFrame
	local fighter, target = cast.Fighter, cast.Target
	local aim = fighter.Aim
	local feet, chest = Fighters.feet(fighter).Position, fighter.Root.Position
	local look = cast:Here().LookVector
	local to = flat(aim.Point - feet)
	if target and Fighters.canHurt(fighter, target) then
		local way = flat(target.Root.Position - chest)
		local slack = math.rad(if aim.Locked then LOCKED_DEGREES else FREE_DEGREES)
		if way.Magnitude > 0.1 and look:Angle(way) <= slack then
			to = way
		end
	end
	local direction = if to.Magnitude > 0.5 then to.Unit else look
	local distance = math.clamp(to.Magnitude, LEAST, range)
	walls.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: any }
	local wall = workspace:Raycast(chest, direction * distance, walls)
	if wall then
		distance = math.max(LEAST / 2, (wall.Position - chest).Magnitude - WALL_GAP)
	end
	local over = feet + direction * distance + Vector3.new(0, OVER, 0)
	local floor = Ground.under(over, OVER + UNDER)
	local at = floor or Vector3.new(over.X, feet.Y, over.Z)
	return CFrame.lookAlong(at, direction)
end

return Spot
