--!strict
--[[
	Aiming: the place on the floor that Knight Visitor is pointing at. Whoever stands close to the middle of the screen is
	meant; otherwise the floor there, never farther than the move reaches and never behind a wall.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")

type Fighter = FightTypes.Fighter

local EYES = Vector3.new(0, 3, 0) -- the line is drawn at this height over both ends
local WALL_GAP = 2
local ABOVE = Vector3.new(0, 6, 0)

local Aiming = {}

local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude
sight.RespectCanCollide = true

function Aiming.flat(v: Vector3, otherwise: Vector3?): Vector3
	local level = Vector3.new(v.X, 0, v.Z)
	return if level.Magnitude > 0.01 then level.Unit else otherwise or Vector3.new(0, 0, -1)
end

-- The floor under this point, or the same height as `otherwise` where there is none.
function Aiming.floor(at: Vector3, otherwise: number): Vector3
	return Ground.under(at + ABOVE, 40) or Vector3.new(at.X, otherwise, at.Z)
end

-- from: the feet of whoever or whatever goes there.
function Aiming.spot(cast: FightTypes.Cast, range: number, from: Vector3?): Vector3
	local fighter = cast.Fighter
	local feet = Fighters.feet(fighter).Position
	local target = cast.Target
	local wanted = fighter.Aim.Point
	if target and Fighters.canHurt(fighter, target) then
		wanted = Fighters.feet(target).Position
	end
	local way = Vector3.new(wanted.X - feet.X, 0, wanted.Z - feet.Z)
	if way.Magnitude > range or way:Dot(fighter.Aim.Look) < 0 then
		way = Aiming.flat(fighter.Aim.Look) * range
	end
	local start, goal = (from or feet) + EYES, feet + way + EYES
	sight.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: any }
	local wall = workspace:Raycast(start, goal - start, sight)
	if wall and not (target and Fighters.canHurt(fighter, target)) then
		goal = wall.Position - (goal - start).Unit * WALL_GAP
	end
	return Aiming.floor(goal - EYES, feet.Y)
end

-- The enemy nearest to a point, if one is near enough.
function Aiming.nearest(owner: Fighter, at: Vector3, within: number): Fighter?
	for _, other in Fighters.near(owner.Arena, at, within) do
		if Fighters.canHurt(owner, other) then
			return other
		end
	end
	return nil
end

return Aiming
