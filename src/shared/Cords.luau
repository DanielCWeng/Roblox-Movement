--!strict
--[[
	Cords: what a cord does with a real body: it swings on one (Core/Rope), or is pulled along one (Core/Paths, Zip).
	What stands in the way of a swing stops it, and the body slides along instead of through. A player's own body and a
	partner on the server both go by this.
]]

local Footing = require("./Footing")
local Paths = require("./Core/Paths")
local Rope = require("./Core/Rope")

local HALF_WIDTH = 1.6 -- studs from the middle of the body to whatever it would run into
local FLOOR_SIGHT = 80 -- a floor further down than this doesn't shorten the cord
local KNEES = Vector3.new(0, -1.8, 0)
local STANDS = Vector3.new(0, 0.05, 0)

local Cords = {}

-- What the Mover follows meanwhile: nothing in it moves, the cord does.
Cords.SWING = {
	Kind = "Swing",
	Frames = math.huge,
	Mode = "Fly",
	At = function()
		return 0, 0, 0
	end,
	Exit = 0,
	Steer = 0,
	SteerUntil = 0,
	Reach = 0,
} :: Paths.Path

local solid = RaycastParams.new()
solid.FilterType = Enum.RaycastFilterType.Exclude
solid.RespectCanCollide = true

function Cords.catch(
	root: BasePart,
	humanoid: Humanoid,
	at: Vector3,
	rules: Rope.Rules,
	speed: Vector3,
	look: Vector3
): Rope.Rope
	local here = root.Position
	local below = Footing.below(root, humanoid, FLOOR_SIGHT)
	local floor = below and here.Y - below - humanoid.HipHeight - root.Size.Y / 2
	return Rope.catch(
		rules,
		{ here.X, here.Y, here.Z },
		{ speed.X, speed.Y, speed.Z },
		{ at.X, at.Y, at.Z },
		look.X,
		look.Z,
		floor
	)
end

local function turnAside(rope: Rope.Rope, move: Vector3, normal: Vector3, room: number): Vector3
	local into = move:Dot(normal)
	if into >= -room then
		return move
	end
	local speed = Vector3.new(rope.VX, rope.VY, rope.VZ)
	local against = speed:Dot(normal)
	if against < 0 then
		speed -= normal * against
		rope.VX, rope.VY, rope.VZ = speed.X, speed.Y, speed.Z
	end
	return move - normal * (into + room)
end

-- One step; returns the velocity that carries it out.
function Cords.step(rope: Rope.Rope, root: BasePart, humanoid: Humanoid, wish: Vector3, dt: number): Vector3
	local here = root.Position
	local x, y, z = Rope.step(rope, here.X, here.Y, here.Z, wish.X, wish.Z, dt)
	local move = Vector3.new(x, y, z)
	solid.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	for _, from in { Vector3.zero, KNEES } do
		local far = move.Magnitude
		if far > 1e-3 then
			local hit = workspace:Raycast(here + from, move.Unit * (far + HALF_WIDTH), solid)
			if hit then
				local room = math.max(0, (here + from - hit.Position):Dot(hit.Normal) - HALF_WIDTH)
				move = turnAside(rope, move, hit.Normal, room)
			end
		end
	end
	if move.Y < 0 then
		local below = Footing.below(root, humanoid, -move.Y + 0.2)
		if below then
			move = turnAside(rope, move, Vector3.yAxis, math.max(0, below - STANDS.Y))
		end
	end
	return move / dt
end

-- The way of a Zip motion from here to there. look: which way to face when it goes straight up.
function Cords.zip(motion: any, from: Vector3, to: Vector3, look: Vector3): (Paths.Path, Vector3)
	local way = to - from
	local flat = Vector3.new(way.X, 0, way.Z)
	return Paths.zip(motion, flat.Magnitude, way.Y), if flat.Magnitude > 0.5 then flat else look
end

return Cords
