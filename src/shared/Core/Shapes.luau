--!strict
--[[
	Shapes: does an attack's shape touch an upright body? Owner: CORE_KIT. Pure module.

	Everything is asked in the attack's own space: x right, y up, negative z in front of the attacker's middle. A body
	is an upright cylinder: near enough to a box, and it doesn't matter which way anybody is turned.
]]

local Types = require("../Types")

local Shapes = {}

-- How far the point lies outside a box of these half sizes around its middle, sideways and forwards only.
local function outside(x: number, z: number, halfX: number, halfZ: number): number
	local dx = math.max(0, math.abs(x) - halfX)
	local dz = math.max(0, math.abs(z) - halfZ)
	return math.sqrt(dx * dx + dz * dz)
end

-- x, y, z: the middle of the body. radius, halfHeight: how big it is.
function Shapes.touches(
	shape: Types.Shape,
	x: number,
	y: number,
	z: number,
	radius: number,
	halfHeight: number
): boolean
	if shape.Kind == "Box" then
		local size, offset = shape.Size, shape.Offset
		return math.abs(y - offset[2]) <= size[2] / 2 + halfHeight
			and outside(x - offset[1], z - offset[3], size[1] / 2, size[3] / 2) <= radius
	elseif shape.Kind == "Sphere" then
		local offset = shape.Offset or { 0, 0, 0 }
		local dx, dz = x - offset[1], z - offset[3]
		local dy = math.max(0, math.abs(y - offset[2]) - halfHeight)
		local flat = math.max(0, math.sqrt(dx * dx + dz * dz) - radius)
		return flat * flat + dy * dy <= shape.Radius * shape.Radius
	elseif shape.Kind == "Line" then
		return math.abs(y) <= shape.Height / 2 + halfHeight
			and outside(x, z + shape.Length / 2, shape.Width / 2, shape.Length / 2) <= radius
	elseif shape.Kind == "Cone" then
		local distance = math.sqrt(x * x + z * z)
		if distance > shape.Radius + radius or math.abs(y) > shape.Height / 2 + halfHeight then
			return false
		elseif distance <= radius + 1 then
			return true -- standing on top of the attacker
		end
		local angle = math.deg(math.atan2(math.abs(x), -z))
		-- A body is as wide as it looks from where the attacker stands.
		return angle <= shape.Degrees / 2 + math.deg(math.asin(math.min(1, radius / distance)))
	end
	return false
end

-- The farthest it reaches in front, for brains that decide whether a move would land.
function Shapes.reach(shape: Types.Shape): number
	if shape.Kind == "Box" then
		return shape.Size[3] / 2 - shape.Offset[3]
	elseif shape.Kind == "Sphere" then
		return shape.Radius - (if shape.Offset then shape.Offset[3] else 0)
	elseif shape.Kind == "Line" then
		return shape.Length
	end
	return shape.Radius
end

return Shapes
