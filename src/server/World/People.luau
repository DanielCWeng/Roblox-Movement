--!strict
-- People: is somebody where something is about to grow? Owner: MAP.

local Fighters = require("../Fight/Fighters")

local BODY = Vector3.new(1.4, 3, 1.4) -- half of one

local People = {}

local function inside(at: CFrame, half: Vector3, point: Vector3): boolean
	local own = at:PointToObjectSpace(point)
	return math.abs(own.X) < half.X and math.abs(own.Y) < half.Y and math.abs(own.Z) < half.Z
end

-- Nobody in this box, neither now nor where their speed will have brought them `ahead` seconds from now.
function People.clear(at: CFrame, half: Vector3, ahead: number): boolean
	local flat = if math.abs(at.UpVector.Y) > 0.9 then BODY else Vector3.one * BODY.Y
	local room = half + flat
	for _, fighter in Fighters.all() do
		local here = fighter.Root.Position
		if (here - at.Position).Magnitude > room.Magnitude + 60 then
			continue
		end
		local way = fighter.Root.AssemblyLinearVelocity * ahead
		if inside(at, room, here) or inside(at, room, here + way) or inside(at, room, here + way / 2) then
			return false
		end
	end
	return true
end

function People.near(at: Vector3, radius: number): boolean
	for _, fighter in Fighters.all() do
		if (fighter.Root.Position - at).Magnitude < radius then
			return true
		end
	end
	return false
end

return People
