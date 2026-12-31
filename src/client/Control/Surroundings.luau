--!strict
-- Surroundings: the floor and the walls around a picture of a body, for Control/Overlay.
-- A picture runs ahead of the real body, so physics doesn't stop it at a wall or lift it up a slope: these do.

local ClientTypes = require("../ClientTypes")
local Limp = require("@game/ReplicatedStorage/Shared/Core/Limp")

local FLOOR_REACH = 60
local LEAST = 0.2 -- a body that isn't falling yet looks this far down
local BODY = 1 -- half a body, seen from the side: it stops this far from a wall
local CHEST = { 1, -0.8 } -- heights that a wall can stop, from the middle of the body
local SLOPE = 0.6 -- the upward part of a floor's normal: what lies flatter is run up, not run into
local ON_GROUND = 1.5
local LIMB = 3.4 -- an arm or a leg reaches this far from the middle
local AROUND = 8 -- directions in which a limp body looks for walls

local Surroundings = {}

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

local function cast(from: Vector3, way: Vector3): RaycastResult?
	rays.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	return workspace:Raycast(from, way, rays)
end

-- Height of the floor below a place, or nil.
function Surroundings.floorUnder(at: Vector3): number?
	local hit = cast(at, Vector3.new(0, -FLOOR_REACH, 0))
	return if hit then hit.Position.Y else nil
end

-- Seconds until the feet of a falling body are down, looked for along its way and no farther than `within`; math.huge if
-- there is no floor that near.
function Surroundings.landsIn(body: ClientTypes.Body, within: number): number
	local root = body.Root
	local speed = root.AssemblyLinearVelocity
	if speed.Y > 0 then
		return math.huge
	end
	local down = -speed.Y * within + workspace.Gravity * within * within / 2 + LEAST
	local feet = body.Humanoid.HipHeight + root.Size.Y / 2
	local way = Vector3.new(speed.X * within, -down, speed.Z * within)
	local straight = cast(root.Position, Vector3.new(0, -feet - down, 0))
	local ahead = cast(root.Position + Vector3.new(0, LEAST - feet, 0), way)
	local function above(hit: RaycastResult?): number
		return if hit and hit.Normal.Y > SLOPE then root.Position.Y - feet - hit.Position.Y else math.huge
	end
	local high = math.min(above(straight), above(ahead))
	if high > down then
		return math.huge
	end
	high = math.max(high, 0)
	return (speed.Y + math.sqrt(speed.Y * speed.Y + 2 * workspace.Gravity * high)) / workspace.Gravity
end

-- Studs a body can go from here before it stands at a wall.
function Surroundings.wallAhead(from: Vector3, direction: Vector3, reach: number): number
	local room = math.huge
	for _, height in CHEST do
		local hit = cast(from + Vector3.new(0, height, 0), direction * (reach + BODY))
		if hit and hit.Normal.Y < SLOPE then
			room = math.min(room, math.max(0, hit.Distance - BODY))
		end
	end
	return room
end

-- How much higher or lower the floor is where the picture is than where the body is; 0 for a body in the air.
-- feet: studs from the middle of the body down to its feet.
function Surroundings.rise(body: Vector3, offset: Vector3, feet: number): number
	local own = Surroundings.floorUnder(body)
	local ahead = Surroundings.floorUnder(body + offset + Vector3.new(0, offset.Magnitude, 0))
	if not own or not ahead or body.Y - feet - own > ON_GROUND then
		return 0
	end
	local most = offset.Magnitude * 1.1
	local rise = ahead - own
	return if math.abs(rise) > most + ON_GROUND then 0 else math.clamp(rise, -most, most)
end

-- Walls that the limbs of somebody lying or flying here would go through.
function Surroundings.walls(at: Vector3): { Limp.Wall }
	local walls: { Limp.Wall } = {}
	for i = 1, AROUND do
		local angle = i / AROUND * 2 * math.pi
		local hit = cast(at, Vector3.new(math.cos(angle), 0, math.sin(angle)) * LIMB)
		if hit and hit.Normal.Y < SLOPE then
			local flat = Vector3.new(hit.Normal.X, 0, hit.Normal.Z).Unit
			local normal = vector.create(flat.X, 0, flat.Z)
			table.insert(walls, { Normal = normal, Offset = flat:Dot(hit.Position) })
		end
	end
	return walls
end

return Surroundings
