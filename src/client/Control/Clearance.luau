--!strict
--[[
	Clearance: is there room for a body along a way? Asked before anybody goes over an edge.

	A ray doesn't see the thing it starts in. So nothing here looks down from a height that may be inside a wall: a body
	that has room now is swept along the way, first up, then over, then down, and each part starts where the last one ended.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")

local HALF_BODY = 0.9 -- a little less than half a body: whoever stands at a wall may go along it
local MIDDLES = { 2, 4.4 } -- of the hips and the head, above the feet; what is lower than the hips is stepped over
local NARROW = Config.Feel.Walk.StepUp -- hips that rest so much higher than the floor below them are caught between two things
local LANES = { -1.02, -0.5, 0, 0.5, 1.02 } -- across a body that looks that way, from shoulder to shoulder
local HEIGHTS = { 2.1, 3.4, 4.8 } -- over the feet: hips, chest, head
local LEAST = 0.1 -- under a low ceiling the feet pass at least so far above an edge
local UP = Vector3.yAxis
local SIDES = { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }

local Clearance = {}

-- Studs a body with its feet here can go that way before something stops it; math.huge if nothing does.
function Clearance.along(feet: Vector3, way: Vector3, rays: RaycastParams): number
	local room = math.huge
	for _, middle in MIDDLES do
		local hit = workspace:Spherecast(feet + UP * middle, HALF_BODY, way, rays)
		if hit then
			room = math.min(room, hit.Distance)
		end
	end
	return room
end

-- Is a body that stands here outside of everything? For one that may be stuck in something now.
function Clearance.free(feet: Vector3, boxes: OverlapParams): boolean
	local low, high = MIDDLES[1] - HALF_BODY, MIDDLES[2] + HALF_BODY
	local middle = CFrame.new(feet + UP * (low + high) / 2)
	return #workspace:GetPartBoundsInBox(middle, Vector3.new(HALF_BODY * 2, high - low, HALF_BODY * 2), boxes) == 0
end

-- The same as `along` for the middle line of the body only, which is never inside anything.
function Clearance.open(feet: Vector3, way: Vector3, rays: RaycastParams): boolean
	for _, middle in MIDDLES do
		if workspace:Raycast(feet + UP * middle, way, rays) then
			return false
		end
	end
	return true
end

-- Can a body go that way with both shoulders? For one that touches what it asks about: a sweep wouldn't see that.
function Clearance.past(feet: Vector3, way: Vector3, rays: RaycastParams): boolean
	local across = Vector3.new(-way.Z, 0, way.X).Unit
	for _, height in HEIGHTS do
		for _, lane in LANES do
			if workspace:Raycast(feet + UP * height + across * lane, way, rays) then
				return false
			end
		end
	end
	return true
end

-- Hips on an edge with nothing under the feet: is there a side to which they slip off and fall on?
local function slips(rest: Vector3, reach: number, rays: RaycastParams): boolean
	for _, side in SIDES do
		if not workspace:Spherecast(rest, HALF_BODY, side, rays) then
			local below = workspace:Spherecast(rest + side, HALF_BODY, -UP * reach, rays)
			if not below or below.Distance > NARROW then
				return true
			end
		end
	end
	return false
end

-- Can a body come down here, and stand or fall on? Not between two things that are closer together than it is wide.
function Clearance.lands(feet: Vector3, reach: number, rays: RaycastParams): boolean
	local hips = feet + UP * MIDDLES[1]
	local down = -UP * (MIDDLES[1] + reach)
	local rest = workspace:Spherecast(hips, HALF_BODY, down, rays)
	if not rest then
		return true
	end
	local floor = workspace:Raycast(hips, down, rays)
	local held = hips.Y - rest.Distance - HALF_BODY -- the underside of the hips
	if floor and held - floor.Position.Y < NARROW then
		return true
	end
	return slips(hips - UP * (rest.Distance - 0.05), reach, rays)
end

-- Up over an edge `height` studs higher, then `studs` ahead, then down onto whatever is there.
-- How far above the edge the feet can pass; nil if a body doesn't fit through somewhere.
function Clearance.over(feet: Vector3, direction: Vector3, height: number, studs: number, rays: RaycastParams): number?
	local peak = height + Paths.CLEARANCE
	peak = math.min(peak, Clearance.along(feet, UP * peak, rays) - 0.05)
	if peak < height + LEAST then
		return nil
	end
	local top = feet + UP * peak
	if Clearance.along(top, direction * studs, rays) < math.huge then
		return nil
	end
	return if Clearance.lands(top + direction * studs, peak + NARROW, rays) then peak - height else nil
end

return Clearance
