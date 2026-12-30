--!strict
-- FreeSpot: is there room for a body here, and if not, where is the nearest place with some? Owner: MAP.

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Underground = require("@game/ReplicatedStorage/Shared/Core/Underground")

local TABLE = Config.Place.Table
local EXPRESS = Config.Place.Express
local RULE = Config.Place.Rescue
local BODY = Vector3.new(3.4, 4.6, 3.4) -- a little more than a body
local LIFT = 0.5 -- the box starts above small steps
local ABOVE, BELOW = 3, 6 -- studs in which a floor is looked for
local FLAT = 0.75

local FreeSpot = {}

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true
local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Exclude
overlap.RespectCanCollide = true
overlap.MaxParts = 1

local function ignorePeople()
	local people = workspace:FindFirstChild("Fighters")
	params.FilterDescendantsInstances = if people then { people } else {}
	overlap.FilterDescendantsInstances = params.FilterDescendantsInstances
end

local function onRails(at: Vector3): boolean
	if at.Y < 0 then
		return Underground.onTrack(at, 0)
	end
	return math.abs(at.X - EXPRESS.X) < EXPRESS.HalfWidth + 3
		and math.abs(at.Z) < TABLE.HalfSize
		and at.Y < EXPRESS.Height
end

-- The floor under this point if a body fits on it, or nil.
function FreeSpot.at(point: Vector3): Vector3?
	ignorePeople()
	local hit = workspace:Raycast(point + Vector3.new(0, ABOVE, 0), Vector3.new(0, -ABOVE - BELOW, 0), params)
	if not hit or hit.Normal.Y < FLAT or onRails(hit.Position) then
		return nil
	end
	local middle = CFrame.new(hit.Position + Vector3.new(0, LIFT + BODY.Y / 2, 0))
	if #workspace:GetPartBoundsInBox(middle, BODY, overlap) > 0 then
		return nil
	end
	return hit.Position
end

-- Keeps the direction. Looks at the place itself, then in rings around it, at the same height and then on the table.
function FreeSpot.near(near: CFrame): CFrame
	local limit = TABLE.HalfSize - TABLE.RimWidth - 4
	local start = near.Position
	local inTown = math.abs(start.X) < TABLE.HalfSize + 100 and math.abs(start.Z) < TABLE.HalfSize + 100
	local heights: { number } = if inTown and math.abs(start.Y) > ABOVE then { start.Y, 0 } else { start.Y }
	for _, height in heights do
		for ring = 0, RULE.SearchRings do
			local count = math.max(1, ring * 6)
			for i = 1, count do
				local angle = i / count * 2 * math.pi
				local at = start + Vector3.new(math.cos(angle), 0, math.sin(angle)) * ring * RULE.SearchStep
				if inTown then
					at = Vector3.new(math.clamp(at.X, -limit, limit), height, math.clamp(at.Z, -limit, limit))
				end
				local floor = FreeSpot.at(at)
				if floor then
					return near.Rotation + floor
				end
			end
		end
	end
	return near
end

return FreeSpot
