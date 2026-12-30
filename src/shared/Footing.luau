--!strict
-- Footing: where the floor is under a body that shared/Mover carries, and how fast to go up or down to stay on it.
-- Owner: CORE_FEEL. Bodies never count as floor.

local Walk = require("./Config").Feel.Walk

local ON_IT = 0.4 -- studs between feet and floor at most to stand on it
local HALF_BODY = 0.6
local STEEP = 0.64 -- the upward part of a floor's normal; steeper than 50 degrees is a wall

local Footing = {}

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

local function cast(from: Vector3, down: number): RaycastResult?
	rays.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	return workspace:Raycast(from, Vector3.new(0, -down, 0), rays)
end

local function standing(root: BasePart, humanoid: Humanoid): number
	return humanoid.HipHeight + root.Size.Y / 2
end

-- Studs per second up or down at most: what a slope of 45 degrees asks for and a little, so that a step isn't a jump cut.
local function steepest(speed: number): number
	return speed * 1.1 + 10
end

-- Studs from the feet to the floor, or nil if there is none that near.
function Footing.below(root: BasePart, humanoid: Humanoid, reach: number): number?
	local feet = standing(root, humanoid)
	local hit = cast(root.Position, feet + reach)
	return if hit then root.Position.Y - hit.Position.Y - feet else nil
end

-- The part they stand on.
function Footing.floor(root: BasePart, humanoid: Humanoid): BasePart?
	local hit = cast(root.Position, standing(root, humanoid) + ON_IT)
	return if hit then hit.Instance :: BasePart else nil
end

-- For a dash: the speed up or down that has the feet on the floor at the end of this step; nil if there is none to follow.
function Footing.follow(root: BasePart, humanoid: Humanoid, velocity: Vector3, dt: number): number?
	local flat = Vector3.new(velocity.X, 0, velocity.Z)
	local far, feet = flat.Magnitude * dt, standing(root, humanoid)
	local up = Walk.StepUp + far
	local hit = cast(root.Position + flat * dt + Vector3.new(0, up - feet, 0), up + Walk.StepDown + far)
	if not hit or hit.Normal.Y < STEEP then
		return nil
	end
	local limit = steepest(flat.Magnitude)
	return math.clamp((hit.Position.Y + feet - root.Position.Y) / dt, -limit, limit)
end

-- For walking feet: how far the floor has gone down under them, and how fast to follow it. nil: over an edge.
function Footing.sink(root: BasePart, humanoid: Humanoid, speed: number, dt: number): (number?, number)
	local feet = standing(root, humanoid)
	local hit = cast(root.Position, feet + Walk.StepDown + speed * dt)
	if not hit then
		return nil, 0
	end
	-- On a slope the Humanoid stands by the higher edge of the body, so its middle hangs over the floor.
	local level = math.max(hit.Normal.Y, STEEP)
	local hangs = HALF_BODY * math.sqrt(1 - level * level) / level
	local below = root.Position.Y - hit.Position.Y - feet - hangs
	return below, math.min(math.max(below, 0) / dt, steepest(speed))
end

return Footing
