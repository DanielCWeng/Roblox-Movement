--!strict
--[[
	Crumbs: the Pigeon's bread as arithmetic. Who slips on a mess, and how a flock runs after whoever has the bread. The server
	decides with it and every client draws the flock with it, so that what one runs from is where it looks. Pure module.
]]

export type SlipRules = { FastShare: number, AirStuds: number }
export type FlockRules = {
	FlockSpeed: number,
	FlockHurry: number,
	FlockGap: number,
	FlockReach: number,
	FloorFrom: number,
	FloorTo: number,
	PerBread: number,
}

local Crumbs = {}

-- Walking is safe, jumping over it is safe. Speeds in studs per second, height of the feet over the floor.
function Crumbs.slips(
	rules: SlipRules,
	speed: number,
	walk: number,
	sprint: number,
	dashing: boolean,
	height: number
): boolean
	if height > rules.AirStuds then
		return false
	end
	return dashing or speed > walk + (sprint - walk) * rules.FastShare
end

-- How fast the flock runs after a bread that has been in the same hands for so long.
function Crumbs.speed(rules: FlockRules, heldFor: number): number
	return rules.FlockSpeed + rules.FlockHurry * math.max(0, heldFor)
end

-- The next place of the flock on the floor, and whether it can peck from there.
function Crumbs.follow(
	rules: FlockRules,
	x: number,
	z: number,
	toX: number,
	toZ: number,
	heldFor: number,
	dt: number
): (number, number, boolean)
	local wayX, wayZ = toX - x, toZ - z
	local far = math.sqrt(wayX * wayX + wayZ * wayZ)
	local step = math.clamp(far - rules.FlockGap, 0, Crumbs.speed(rules, heldFor) * dt)
	if far > 0.001 then
		x, z = x + wayX / far * step, z + wayZ / far * step
	end
	return x, z, far - step <= rules.FlockReach
end

-- One bread for every so many opponents, and at least one.
function Crumbs.breads(rules: FlockRules, opponents: number): number
	return math.max(1, math.ceil(opponents / rules.PerBread))
end

-- The flock presses in from the edge: the floor's radius after this share of the time.
function Crumbs.floor(rules: FlockRules, share: number): number
	return rules.FloorFrom + (rules.FloorTo - rules.FloorFrom) * math.clamp(share, 0, 1)
end

return Crumbs
