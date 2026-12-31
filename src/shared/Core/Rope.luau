--!strict
--[[
	Rope: a body that hangs on a cord: gravity, the stick, and a length that nothing gets past.
	The cord is caught at the length it has and reeled in to a share of it, short enough to clear the floor. That is what
	lifts whoever stood on the ground a moment ago, and what makes a swing faster than a fall. Pure module: positions and
	speeds are plain numbers, shared/Mover turns them into a moving body.
]]

export type Rules = {
	Range: number,
	Least: number,
	PullLeast: number,
	Share: number,
	ReelSpeed: number,
	Clearance: number,
	Gravity: number,
	Push: number,
	Kick: number,
	TopSpeed: number,
	Drag: number,
	JumpOff: number,
	LetGo: number,
}
export type Rope = {
	X: number,
	Y: number,
	Z: number, -- where it is caught
	Length: number, -- now
	Goal: number, -- reeled in
	VX: number,
	VY: number,
	VZ: number, -- the body's speed
	Rules: Rules,
}

local Rope = {}

local function distance(x: number, y: number, z: number): number
	return math.sqrt(x * x + y * y + z * z)
end

local function capped(rope: Rope)
	local speed = distance(rope.VX, rope.VY, rope.VZ)
	local most = rope.Rules.TopSpeed
	if speed > most then
		local share = most / speed
		rope.VX, rope.VY, rope.VZ = rope.VX * share, rope.VY * share, rope.VZ * share
	end
end

-- May a cord be caught here at all? dx, dy, dz: from the body to the place.
function Rope.reaches(rules: Rules, dx: number, dy: number, dz: number): boolean
	return dy >= rules.Least and distance(dx, dy, dz) <= rules.Range
end

-- floor: the height of the floor under the body; nil: far below. lookX, lookZ: flat, length 1.
function Rope.catch(
	rules: Rules,
	body: { number },
	speed: { number },
	at: { number },
	lookX: number,
	lookZ: number,
	floor: number?
): Rope
	local length = distance(at[1] - body[1], at[2] - body[2], at[3] - body[3])
	local goal = length * rules.Share
	if floor then
		goal = math.min(goal, at[2] - floor - rules.Clearance)
	end
	local rope: Rope = {
		X = at[1],
		Y = at[2],
		Z = at[3],
		Length = length,
		Goal = math.clamp(goal, math.min(rules.Least, length), length),
		VX = speed[1] + lookX * rules.Kick,
		VY = speed[2],
		VZ = speed[3] + lookZ * rules.Kick,
		Rules = rules,
	}
	capped(rope)
	return rope
end

--[[
	One step from x, y, z. wishX, wishZ: the stick in the world, length 0 to 1. Returns how far to move, in studs.
	The speed in the rope never contains what the cord itself pulled, or every correction would be a kick.
]]
function Rope.step(
	rope: Rope,
	x: number,
	y: number,
	z: number,
	wishX: number,
	wishZ: number,
	dt: number
): (number, number, number)
	local rules = rope.Rules
	rope.Length = math.max(rope.Goal, rope.Length - rules.ReelSpeed * dt)
	local keep = 1 - rules.Drag * dt
	rope.VX = (rope.VX + wishX * rules.Push * dt) * keep
	rope.VY = (rope.VY - rules.Gravity * dt) * keep
	rope.VZ = (rope.VZ + wishZ * rules.Push * dt) * keep
	capped(rope)

	local toX, toY, toZ = x + rope.VX * dt - rope.X, y + rope.VY * dt - rope.Y, z + rope.VZ * dt - rope.Z
	local far = distance(toX, toY, toZ)
	if far > rope.Length and far > 0.01 then
		local nx, ny, nz = toX / far, toY / far, toZ / far
		local out = rope.VX * nx + rope.VY * ny + rope.VZ * nz
		if out > 0 then
			-- Taut: what went outwards goes on around the place where it is caught.
			local before = distance(rope.VX, rope.VY, rope.VZ)
			rope.VX, rope.VY, rope.VZ = rope.VX - nx * out, rope.VY - ny * out, rope.VZ - nz * out
			local after = distance(rope.VX, rope.VY, rope.VZ)
			if after > 1 and out < before * 0.5 then
				local share = before / after
				rope.VX, rope.VY, rope.VZ = rope.VX * share, rope.VY * share, rope.VZ * share
			end
		end
		-- Never faster than the reel, or whoever is caught far below would be torn up there.
		local pull = math.min(far - rope.Length, (rules.ReelSpeed + rules.TopSpeed) * dt)
		toX, toY, toZ = toX - nx * pull, toY - ny * pull, toZ - nz * pull
	end
	return toX + rope.X - x, toY + rope.Y - y, toZ + rope.Z - z
end

-- The speed to go on with. jumps: pushed off, not just let go.
function Rope.leave(rope: Rope, jumps: boolean): (number, number, number)
	local rules = rope.Rules
	local up = rope.VY
	if jumps then
		up = math.max(up, 0) * 0.6 + rules.JumpOff
	elseif up > 0 then
		up += rules.LetGo
	end
	return rope.VX, up, rope.VZ
end

return Rope
