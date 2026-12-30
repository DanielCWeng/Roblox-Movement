--!strict
--[[
	SoftTarget: where an attack goes when the lock is off, and whom help on touch and gamepad pulls towards. Owner:
	CORE_FEEL. The rules are in docs/v3/FEEL.md, section 7. Pure module; flat vectors are x and z.
]]

local SoftTarget = {}

export type Candidate = { Id: number, X: number, Z: number } -- seen from the attacker

local function degreesBetween(ax: number, az: number, bx: number, bz: number): number
	local lengths = math.sqrt((ax * ax + az * az) * (bx * bx + bz * bz))
	if lengths < 1e-6 then
		return 180
	end
	return math.deg(math.acos(math.clamp((ax * bx + az * bz) / lengths, -1, 1)))
end
SoftTarget.degreesBetween = degreesBetween

-- The best one in a cone: closeness to the direction counts more than distance.
function SoftTarget.inCone(list: { Candidate }, x: number, z: number, range: number, cone: number): Candidate?
	local best: Candidate?, bestScore = nil, math.huge
	for _, one in list do
		local distance = math.sqrt(one.X * one.X + one.Z * one.Z)
		local angle = if distance < 1 then 0 else degreesBetween(one.X, one.Z, x, z)
		if distance <= range and angle <= cone then
			local score = angle / cone + distance / range / 2
			if score < bestScore then
				best, bestScore = one, score
			end
		end
	end
	return best
end

-- 1. an enemy near the direction the stick is held, 2. one near the middle of the screen, 3. nobody.
function SoftTarget.pick(
	list: { Candidate },
	stickX: number,
	stickZ: number,
	cameraX: number,
	cameraZ: number,
	range: number,
	stickCone: number,
	cameraCone: number
): Candidate?
	if stickX * stickX + stickZ * stickZ > 0.04 then
		local held = SoftTarget.inCone(list, stickX, stickZ, range, stickCone)
		if held then
			return held
		end
	end
	return SoftTarget.inCone(list, cameraX, cameraZ, range, cameraCone)
end

return SoftTarget
