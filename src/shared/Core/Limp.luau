--!strict
--[[
	Limp: a body without strength, as thirteen points held together by sticks. Owner: CORE_FEEL. Pure module.
	It decides nothing: the fighter stays one upright box for the rules, and every client works this picture out for
	itself. So it needs no physics, no network, and looks the same on both kinds of Roblox joints. The middle of the body
	is drawn along by the box; arms, legs and head follow, fall and come to rest on the floor.
]]

local Limp = {}

export type Points = { [string]: vector }
type Stick = { A: string, B: string, Length: number, Least: number? } -- Least: only pushes apart, never pulls together

export type Wall = { Normal: vector, Offset: number } -- everything in front of it: Normal . point > Offset. Normal is level

export type Limp = {
	At: Points,
	Before: Points, -- where they were one step ago: that is their speed
	Sticks: { Stick },
	Left: number, -- time not yet simulated
	Lying: boolean, -- the middle has come to the floor
}

local STEP = 1 / 120
local PASSES = 5
local GRAVITY = 120 -- studs per second squared: a little slower than the game's, it reads better
local AIR_DRAG = 1.2
local FLOOR_GRIP = 0.35 -- share of the sliding speed that is left after a step on the floor
local CARRY_AIR, CARRY_FLOOR = 0.35, 0.12 -- how hard the box draws the middle along
local RADIUS: { [string]: number } = { Head = 0.65, HipL = 0.55, HipR = 0.55, ShoulderL = 0.55, ShoulderR = 0.55 }
local THIN = 0.35

local TORSO = { "HipL", "HipR", "ShoulderL", "ShoulderR" }
local BONES = {
	{ "ShoulderL", "ElbowL" },
	{ "ElbowL", "HandL" },
	{ "ShoulderR", "ElbowR" },
	{ "ElbowR", "HandR" },
	{ "HipL", "KneeL" },
	{ "KneeL", "FootL" },
	{ "HipR", "KneeR" },
	{ "KneeR", "FootR" },
	{ "Head", "ShoulderL" },
	{ "Head", "ShoulderR" },
}

local function distance(points: Points, a: string, b: string): number
	return vector.magnitude(points[a] - points[b])
end

-- at: where the joints are now; the keys are those of TORSO and BONES. speed: of the whole body.
function Limp.new(at: Points, speed: vector): Limp
	local sticks: { Stick } = {}
	local function hold(a: string, b: string)
		table.insert(sticks, { A = a, B = b, Length = distance(at, a, b) })
	end
	local function apart(a: string, b: string, least: number)
		table.insert(sticks, { A = a, B = b, Length = 0, Least = least })
	end
	for i = 1, #TORSO do
		for j = i + 1, #TORSO do
			hold(TORSO[i], TORSO[j])
		end
	end
	for _, bone in BONES do
		hold(bone[1], bone[2])
	end
	-- Joints don't fold flat and limbs don't pass through the body.
	for _, side in { "L", "R" } do
		local other = if side == "L" then "R" else "L"
		local arm = distance(at, `Shoulder{side}`, `Elbow{side}`)
		local leg = distance(at, `Hip{side}`, `Knee{side}`)
		apart(`Shoulder{side}`, `Hand{side}`, arm)
		apart(`Hip{side}`, `Foot{side}`, leg * 1.3)
		apart(`Knee{side}`, `Shoulder{side}`, leg * 1.4)
		apart(`Knee{side}`, `Hip{other}`, leg)
		apart(`Elbow{side}`, `Shoulder{other}`, arm)
		apart("Head", `Hip{side}`, distance(at, "ShoulderL", "HipL") * 1.25)
	end
	apart("KneeL", "KneeR", 0.6)
	apart("FootL", "FootR", 0.6)
	local before = {}
	for name, point in at do
		before[name] = point - speed * STEP
	end
	return { At = table.clone(at), Before = before, Sticks = sticks, Left = 0, Lying = false }
end

function Limp.middle(limp: Limp): vector
	local sum = vector.zero
	for _, name in TORSO do
		sum += limp.At[name]
	end
	return sum / #TORSO
end

-- A blow: the upper body goes with it, the legs stay behind. push: studs per second.
function Limp.kick(limp: Limp, push: vector)
	for name in limp.At do
		local share = if name == "Head" or string.sub(name, 1, 8) == "Shoulder"
			then 1
			elseif string.sub(name, 1, 3) == "Hip" then 0.3
			else -0.2
		limp.Before[name] -= push * share * STEP
	end
end

local function solve(limp: Limp)
	local at = limp.At
	for _, stick in limp.Sticks do
		local way = at[stick.B] - at[stick.A]
		local length = math.max(vector.magnitude(way), 1e-4)
		local wanted = stick.Least or stick.Length
		if not stick.Least or length < wanted then
			local move = way * ((length - wanted) / length / 2)
			at[stick.A] += move
			at[stick.B] -= move
		end
	end
end

-- middle: where the box has its middle now. flying: the box is off the ground, so the picture has to be up there too.
local function step(limp: Limp, middle: vector, flying: boolean, floor: number, walls: { Wall })
	local at, before = limp.At, limp.Before
	local keep = 1 - AIR_DRAG * STEP
	for name, point in at do
		local way = (point - before[name]) * keep
		before[name] = point
		at[name] = point + way - vector.create(0, GRAVITY * STEP * STEP, 0)
	end
	for _ = 1, PASSES do
		local off = middle - Limp.middle(limp)
		off *= if flying then CARRY_AIR else CARRY_FLOOR
		if not flying then
			off = vector.create(off.x, 0, off.z)
		end
		for _, name in TORSO do
			at[name] += off
		end
		solve(limp)
		for name, point in at do
			local radius = RADIUS[name] or THIN
			for _, wall in walls do
				point += wall.Normal * math.max(0, wall.Offset + radius - vector.dot(wall.Normal, point))
			end
			at[name] = vector.create(point.x, math.max(point.y, floor + radius), point.z)
		end
	end
	for name, point in at do
		if point.y <= floor + (RADIUS[name] or THIN) + 1e-3 then
			local last = before[name]
			local slide = (point - last) * (1 - FLOOR_GRIP)
			before[name] = vector.create(last.x + slide.x, point.y, last.z + slide.z)
		end
	end
	limp.Lying = Limp.middle(limp).y < floor + 1.2
end

-- dt: on the fighter's own time. floor: its height under the body.
function Limp.step(limp: Limp, dt: number, middle: vector, flying: boolean, floor: number, walls: { Wall }?)
	-- Never more than a tenth of a second at once: after a hitch it falls a little late instead of exploding.
	limp.Left = math.min(limp.Left + dt, 0.1)
	local from = Limp.middle(limp)
	local steps = math.floor(limp.Left / STEP)
	for i = 1, steps do
		step(limp, from + (middle - from) * (i / steps), flying, floor, walls or {})
	end
	limp.Left -= steps * STEP
end

return Limp
