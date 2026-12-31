--!strict
-- EdgePlace: where on the edge of the screen a sign belongs that points to something out of sight.

local Shape = require("../Kit/Shape")

local EDGE = 54 -- design pixels between the sign and the edge
local LOWEST = 0.08 -- of the height, under the middle: farther down are the HUD and the thumbs
local HIGHEST = 60

-- nil while the point can be seen: then nobody needs a sign.
return function(shape: Shape.Shape, target: Vector3): UDim2?
	local camera = workspace.CurrentCamera
	local point, onScreen = camera:WorldToViewportPoint(target)
	if onScreen and point.Z > 0 then
		return nil
	end
	local at = camera.CFrame:PointToObjectSpace(target)
	local way = Vector2.new(at.X, -at.Y)
	if at.Z > 0 then
		way = Vector2.new(at.X, math.abs(at.Z)) -- behind: downwards
	end
	way = if way.Magnitude > 0.01 then way.Unit else Vector2.yAxis
	local half = Vector2.new(shape.Width / 2 - EDGE, shape.Height / 2 - EDGE)
	local reach = math.min(half.X / math.max(math.abs(way.X), 0.001), half.Y / math.max(math.abs(way.Y), 0.001))
	local y = math.min(way.Y * reach, shape.Height * LOWEST)
	return UDim2.new(0.5, way.X * reach, 0.5, math.max(y, -half.Y + HIGHEST))
end
