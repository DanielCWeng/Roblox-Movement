--!strict
--[[
	Bites: which panels a blow or a body reaches. Owner: MAP. A body takes a doorway along, a skill a round bite out of
	every wall that its shape touches and that nothing stands in front of.
]]

local Breaks = require("./Breaks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Shapes = require("@game/ReplicatedStorage/Shared/Core/Shapes")
local Types = require("@game/ReplicatedStorage/Shared/Types")
local Walls = require("./Walls")
local WallHits = require("../Body/WallHits")

local RULES = Config.Place.Walls
local HOLE = RULES.BodyHole
local BEFORE, BEHIND = 0.6, 3.8 -- studs of the way through a wall that must be free
local STRIDE = 3 -- studs between two looks along a shape
local MOST = 5 -- walls one blow can bite
local SEEN = 0.8 -- studs before the wall at which the view may end

local Bites = {}

local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude
sight.RespectCanCollide = true

-- 1: a slow body, 2: a fast one.
function Bites.forceOf(hit: WallHits.WallHit): number
	local hard = RULES.HardThrow
	return if hit.Speed >= hard.Speed or hit.Distance >= hard.Distance then 2 else 1
end

-- What stands in the way of a body that flies through here.
function Bites.body(hit: WallHits.WallHit): { Walls.Struck }
	local feet, head = hit.Body.Y - HOLE.Under, hit.Body.Y + HOLE.Over
	local middle = Vector3.new(hit.At.X, (feet + head) / 2, hit.At.Z) + hit.Way * (BEHIND - BEFORE) / 2
	local half = Vector3.new(HOLE.Wide / 2, (head - feet) / 2, (BEHIND + BEFORE) / 2)
	return Walls.inBox(CFrame.lookAlong(middle, hit.Way), half)
end

--[[
	The parts that get out of the way of this body, or nil if it is stopped. Once the wall it meets gives way, so does
	everything beside it that would catch a shoulder.
]]
function Bites.givesWay(hit: WallHits.WallHit): { BasePart }?
	local thing = Breaks.of(hit.Part)
	if thing then
		if not Breaks.yields(thing, 1) then
			return nil
		end
		local parts = {}
		for _, part in thing.Model:GetDescendants() do
			if part:IsA("BasePart") and part.CanCollide then
				table.insert(parts, part)
			end
		end
		return parts
	end
	local wall = Walls.of(hit.Part)
	if not wall then
		return nil
	end
	local force = Bites.forceOf(hit)
	local parts = {}
	local open = false
	for _, struck in Bites.body(hit) do
		if struck.Firm then
			return nil
		elseif struck.Wall == wall then
			open = Walls.yields(struck, force) and Walls.opens(struck)
		end
		for _, part in Walls.parts(struck.Wall) do
			table.insert(parts, part)
		end
	end
	return if open then parts else nil
end

local function seen(from: Vector3, to: Vector3): boolean
	sight.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local way = to - from
	if way.Magnitude <= SEEN then
		return true
	end
	return workspace:Raycast(from, way - way.Unit * SEEN, sight) == nil
end

-- eye: whoever strikes. points: where the blow is, in order. touches: does it reach this place?
local function bite(eye: Vector3, points: { Vector3 }, reach: number, force: number, touches: (Vector3) -> boolean)
	local radius = RULES.Bite[math.min(force, #RULES.Bite)]
	local struck: { Walls.Struck } = {}
	local done: { [Walls.Wall]: true } = {}
	for _, point in points do
		local near = {}
		for _, wall in Walls.around(point, reach) do
			if not done[wall] then
				local gap, at = Walls.nearest(wall, point)
				if gap <= reach and touches(at) then
					table.insert(near, { Wall = wall, Gap = gap, At = at })
				end
			end
		end
		table.sort(near, function(a, b)
			return if a.Gap == b.Gap then a.Wall.Id < b.Wall.Id else a.Gap < b.Gap
		end)
		for _, one in near do
			if #struck >= MOST then
				return struck
			end
			if seen(eye, one.At) then
				done[one.Wall] = true
				local panels = Walls.inBall(one.Wall, one.At, radius)
				if #panels > 0 then
					table.insert(struck, { Wall = one.Wall, Panels = panels })
				end
			end
		end
	end
	return struck
end

function Bites.ball(eye: Vector3, at: Vector3, radius: number, force: number): { Walls.Struck }
	return bite(eye, { at }, radius, force, function()
		return true
	end)
end

-- shape: of a move, placed at `at`.
function Bites.shape(eye: Vector3, at: CFrame, shape: Types.Shape, force: number): { Walls.Struck }
	local reach = math.max(1, Shapes.reach(shape))
	local points = {}
	for far = math.min(1, reach), reach, STRIDE do
		table.insert(points, at.Position + at.LookVector * far)
	end
	local round = shape.Kind == "Sphere" or shape.Kind == "Cone"
	return bite(eye, points, if round then math.min(reach, 14) else 6, force, function(place)
		local own = at:PointToObjectSpace(place)
		return Shapes.touches(shape, own.X, own.Y, own.Z, 0.5, 0.5)
	end)
end

return Bites
