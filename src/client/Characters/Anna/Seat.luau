--!strict
-- Seat: where the cow has to be under somebody who sits: on the floor below the hips, turned the way the hips are turned.

local ClientTypes = require("../../ClientTypes")
local Doubles = require("../../Scenes/Doubles")

type Body = ClientTypes.Body

local Seat = {}

Seat.Lift = 2.55 -- studs that the hips of a rider are higher than those of somebody who stands
local HIPS = 2 -- studs over the floor, standing
local LOWEST, HIGHEST = 0.1, 0.8 -- hooves stay out of the ground

function Seat.floor(body: Body): CFrame
	local root = body.Root.CFrame
	local hips = body.Model:FindFirstChild("LowerTorso") :: BasePart?
	local look = if hips then hips.CFrame.LookVector else root.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	local at = root.Position - Vector3.new(0, Doubles.feet(body), 0)
	return CFrame.lookAlong(at, if flat.Magnitude > 0.1 then flat.Unit else root.LookVector)
end

-- How much higher or lower than usual the seat is now.
function Seat.lift(body: Body): number
	local hips = body.Model:FindFirstChild("LowerTorso") :: BasePart?
	if not hips then
		return 0
	end
	local lift = hips.Position.Y - (body.Root.Position.Y - Doubles.feet(body)) - HIPS - Seat.Lift
	return math.clamp(lift, -LOWEST, HIGHEST)
end

return Seat
