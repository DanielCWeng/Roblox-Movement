--!strict
--[[
	Grips: where a cord may catch: on anything solid that can be seen, within its length, with a free line to it.
	Never on people, never on the walls nobody sees (the edge of the map, closed places). Places with the tag "Grip" hold a
	cord even where nothing solid is; a kit puts them up. The client that aims and the server that checks both ask here.
]]

local CollectionService = game:GetService("CollectionService")

local TAG = "Grip"
local NEAR = 1.5 -- studs between a point and what it is said to be on
local SEEN = 0.98 -- more transparent than this is a wall nobody sees

export type Limits = { Range: number, Least: number? } -- Least: it has to be so many studs higher

local Grips = { Tag = TAG }

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

function Grips.holds(part: Instance?): boolean
	return part ~= nil and part:IsA("BasePart") and part.CanCollide and part.Transparency < SEEN
end

-- The first solid thing on this line, and whether a cord would hold on it.
function Grips.look(from: Vector3, way: Vector3): (RaycastResult?, boolean)
	rays.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local hit = workspace:Raycast(from, way, rays)
	return hit, hit ~= nil and Grips.holds(hit.Instance)
end

local function within(from: Vector3, at: Vector3, limits: Limits): boolean
	local way = at - from
	return way.Magnitude <= limits.Range and (limits.Least == nil or way.Y >= limits.Least)
end

function Grips.tagged(arena: any): { BasePart }
	local list = {}
	for _, part in CollectionService:GetTagged(TAG) do
		if part:IsA("BasePart") and part:GetAttribute("Arena") == arena then
			table.insert(list, part)
		end
	end
	return list
end

-- May a cord from here catch there? slack: the client stood somewhere else when it aimed.
function Grips.check(from: Vector3, at: Vector3, limits: Limits, arena: any, slack: number?): boolean
	local loose = slack or 0
	local wide: Limits = { Range = limits.Range + loose, Least = limits.Least and limits.Least - loose }
	if at ~= at or not within(from, at, wide) then
		return false
	end
	for _, part in Grips.tagged(arena) do
		if (part.Position - at).Magnitude <= NEAR + part.Size.Magnitude / 2 then
			return true
		end
	end
	local way = at - from
	local hit, holds = Grips.look(from, way + way.Unit * NEAR)
	return hit ~= nil and holds and (hit.Position - at).Magnitude <= NEAR + loose
end

return Grips
