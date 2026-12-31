--!strict
--[[
	Walls: how far the view may go from the body before something solid stands in between. Roblox's camera keeps out of walls
	by itself; what we add to it (shoulder, head, saddle) has to be asked again. What one can see through is no wall, except the
	unseen body of a statue (server/World/Standing), which Roblox's camera takes for glass.
]]

local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")

local Rules = Config.Feel.Camera
local MARGIN = 0.05 -- studs kept between a camera of WallRadius and the wall
local MOST_SKIPPED = 4 -- glass and invisible walls, one behind the other

local Walls = {}

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

type Cast = (from: Vector3, way: Vector3) -> RaycastResult?

local function first(from: Vector3, way: Vector3, cast: Cast): RaycastResult?
	local ignored: { Instance } = {}
	local own = Bodies.mine()
	if own and own.Model.Parent then
		table.insert(ignored, own.Model.Parent)
	end
	for _ = 1, MOST_SKIPPED do
		rays.FilterDescendantsInstances = ignored
		local hit = cast(from, way)
		if not hit or hit.Instance.Transparency < Rules.GlassFrom or hit.Instance:GetAttribute("Hides") then
			return hit
		end
		table.insert(ignored, hit.Instance)
	end
	return nil
end

-- The part of the way that is free for a camera of WallRadius: for steps to the side, along a wall as well as into it.
function Walls.beside(from: Vector3, way: Vector3): number
	if way.Magnitude < 0.01 then
		return 1
	end
	local hit = first(from, way, function(at, along)
		return workspace:Spherecast(at, Rules.WallRadius, along, rays)
	end)
	return if hit then math.clamp((hit.Distance - MARGIN) / way.Magnitude, 0, 1) else 1
end

-- The part of the way from the head to the eye from which the head can still be seen.
function Walls.behind(from: Vector3, way: Vector3): number
	if way.Magnitude < 0.01 then
		return 1
	end
	local hit = first(from, way, function(at, along)
		return workspace:Raycast(at, along, rays)
	end)
	return if hit then math.clamp((hit.Distance - Rules.WallRadius) / way.Magnitude, 0, 1) else 1
end

return Walls
