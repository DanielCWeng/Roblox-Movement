--!strict
-- RoomAhead: how far a body may still go before it is too close to another one. Pure module.

local RoomAhead = {
	SAME_LEVEL = 5, -- feet make room for whoever is no further up or down than this
	FROM_A_JUMP = 8, -- a rush or a dash also stops at whoever stands this far below, or it would fly over them
}

-- x, z: a flat direction of length 1. others: flat places seen from the moving body. gap: how close it may come.
function RoomAhead.studs(x: number, z: number, others: { { X: number, Z: number } }, gap: number): number
	local room = math.huge
	for _, other in others do
		local ahead = other.X * x + other.Z * z
		local aside = math.abs(other.X * z - other.Z * x)
		if ahead > 0 and aside < gap then
			room = math.min(room, math.max(0, ahead - math.sqrt(gap * gap - aside * aside)))
		end
	end
	return room
end

-- Bodies don't collide, they make room: the flat speed that moves one out of another it stands in.
function RoomAhead.pushOut(others: { { X: number, Z: number } }, radius: number, speed: number): (number, number)
	local px, pz = 0, 0
	for _, other in others do
		local distance = math.sqrt(other.X * other.X + other.Z * other.Z)
		if distance < radius then
			local strength = speed * (1 - distance / radius)
			if distance > 0.05 then
				px -= other.X / distance * strength
				pz -= other.Z / distance * strength
			else
				px += strength
			end
		end
	end
	return px, pz
end

return RoomAhead
