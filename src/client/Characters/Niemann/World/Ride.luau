--!strict
--[[
	Ride: the coaster that loops through the stars round his stage, and the car on it. How far up the first hill the car
	stands is how close he is to winning the round. A cardboard Wild Card has the seat. All places are seen from the middle of the floor.
]]

local Build = require("../../../Model/Build")
local Coaster = require("../Coaster")
local Costume = require("../Costume")
local Glitter = require("../Glitter")
local Pool = require("../../../Fx/Pool")

export type Ride = {
	Center: CFrame,
	Rails: { { Parts: { BasePart }, Sleeper: BasePart?, At: CFrame, From: number, IsLit: boolean } },
	Car: Model?,
	Along: number, -- studs from the foot of the hill, in the direction of travel
	Held: boolean, -- a scene moves the car itself
	Roll: { From: number, To: number, Began: number, Seconds: number, Ease: (number) -> number }?,
}

type Point = { At: Vector3, Up: Vector3 }

local GAUGE, SCALE = 3.3, 2.2 -- studs from the middle to a rail; how much bigger than life the car is
local PIECES = { Full = 76, Simple = 44 }
local FINE = 12 -- samples between two points of the plan
local DARK = Color3.fromRGB(66, 46, 40)
local GOLD, NEON, SMOOTH = Glitter.Gold, Enum.Material.Neon, Enum.Material.SmoothPlastic

-- x, y, z, then which way is up where that isn't plain. The first point is the foot of the lift hill, the fourth its top.
local PLAN: { { number } } = {
	{ -80, 13, 26 },
	{ -72, 24, 47 },
	{ -58, 41, 62 },
	{ -40, 53, 72 },
	{ -22, 54, 76 },
	{ 6, 45, 78 },
	{ 36, 34, 77, 0.3, 1, -0.2 },
	{ 60, 17, 62, -0.4, 1, -0.3 },
	{ 70, 14, 34 },
	{ 73, 32, 14, 0, 0, 1 },
	{ 76, 50, 32, 0, -1, 0 },
	{ 79, 32, 50, 0, 0, -1 },
	{ 82, 14, 32 },
	{ 84, 17, 0 },
	{ 78, 25, -38, -0.4, 1, 0.2 },
	{ 54, 32, -72, -0.4, 1, 0.5 },
	{ 18, 24, -88 },
	{ -22, 17, -86 },
	{ -60, 23, -66, 0.4, 1, 0.4 },
	{ -84, 27, -32, 0.4, 1, 0.2 },
	{ -88, 18, 0 },
}

local function spline(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: number): Vector3
	return 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t)
end

-- The whole track as frames that look along it, close together, and how far along each one is.
local function survey(): ({ CFrame }, { number }, number)
	local points: { Point } = {}
	for _, p in PLAN do
		table.insert(points, {
			At = Vector3.new(p[1], p[2], p[3]),
			Up = Vector3.new(p[4] or 0, p[5] or 1, p[6] or 0).Unit,
		})
	end
	local function of(i: number): Point
		return points[(i - 1) % #points + 1]
	end
	local places: { Vector3 }, ups: { Vector3 } = {}, {}
	for i = 1, #points do
		for step = 0, FINE - 1 do
			local t = step / FINE
			table.insert(places, spline(of(i - 1).At, of(i).At, of(i + 1).At, of(i + 2).At, t))
			table.insert(ups, spline(of(i - 1).Up, of(i).Up, of(i + 1).Up, of(i + 2).Up, t))
		end
	end
	local frames, marks, long = {}, {}, 0
	for i, place in places do
		local after = places[i % #places + 1]
		frames[i], marks[i] = CFrame.lookAt(place, after, ups[i]), long
		long += (after - place).Magnitude
	end
	return frames, marks, long
end

local FRAMES, MARKS, LONG = survey()

local Ride = {}

Ride.Long = LONG
Ride.Crest = MARKS[3 * FINE + 7] -- where the car hangs with its nose over the top

function Ride.at(along: number): CFrame
	along %= LONG
	local low, high = 1, #FRAMES
	while high - low > 1 do
		local middle = (low + high) // 2
		if MARKS[middle] <= along then
			low = middle
		else
			high = middle
		end
	end
	if MARKS[high] <= along then
		low = high
	end
	local after = low % #FRAMES + 1
	local reach = if after == 1 then LONG else MARKS[after]
	return FRAMES[low]:Lerp(FRAMES[after], (along - MARKS[low]) / (reach - MARKS[low]))
end

-- Him as a cardboard figure, arms in the air. Its root is where he sits.
local function cutout(): Model
	local parts: { BasePart } = {}
	local skin, velvet = Build.rgb(Costume.Skin), Glitter.Violet
	local hair = Color3.fromRGB(68, 44, 34)
	local function add(
		width: number,
		height: number,
		x: number,
		y: number,
		color: Color3,
		turn: number?,
		layer: number?
	)
		local place = CFrame.new(x, y, 0) * CFrame.Angles(0, 0, math.rad(turn or 0))
		local front = Build.part(
			"Block",
			Vector3.new(width, height, 0.12),
			place * CFrame.new(0, 0, -0.06 * (layer or 1)),
			color,
			{ Shadow = false }
		)
		table.insert(parts, front)
		if not layer then
			local edge = Vector3.new(width + 0.3, height + 0.3, 0.1)
			table.insert(parts, Build.part("Block", edge, place, Glitter.Ivory, { Shadow = false }))
		end
	end
	add(2, 2.1, 0, 1, velvet)
	add(0.7, 2.3, -1.5, 2.6, velvet, 24)
	add(0.7, 2.3, 1.5, 2.6, velvet, -24)
	add(0.66, 0.66, -2.05, 3.9, skin, 24)
	add(0.66, 0.66, 2.05, 3.9, skin, -24)
	add(1.3, 1.3, 0, 2.85, skin)
	add(1.7, 0.7, 0, 3.6, hair)
	add(0.34, 0.7, -0.76, 3.1, hair, 0, 2)
	add(0.34, 0.7, 0.76, 3.1, hair, 0, 2)
	add(0.46, 0.14, -0.3, 3.08, hair, -12, 3) -- the brows
	add(0.46, 0.14, 0.3, 3.08, hair, 12, 3)
	add(0.7, 0.24, 0, 2.5, Glitter.Ivory, 0, 3)
	add(0.7, 1.5, 0, 1.2, Glitter.Ivory, 0, 2)
	add(0.24, 1.4, -0.5, 1.2, Glitter.Raspberry, 10, 3)
	add(0.24, 1.4, 0.5, 1.2, Glitter.Raspberry, -10, 3)
	return Build.model("Cutout", parts)
end

function Ride.put(ride: Ride, along: number)
	ride.Along = along % LONG
	if ride.Car then
		ride.Car:PivotTo(ride.Center * Ride.at(along) * CFrame.new(0, 0.3, 0))
	end
end

-- Lets the car roll there by itself. Forwards or backwards, `to` may be more than a lap away.
function Ride.roll(ride: Ride, to: number, seconds: number, ease: ((number) -> number)?)
	ride.Roll = {
		From = ride.Along,
		To = to,
		Began = os.clock(),
		Seconds = seconds,
		Ease = ease or function(t)
			return t * t * (3 - 2 * t)
		end,
	}
end

function Ride.step(ride: Ride)
	local roll = ride.Roll
	if roll and not ride.Held then
		local t = math.clamp((os.clock() - roll.Began) / roll.Seconds, 0, 1)
		if t >= 1 then
			ride.Roll = nil
		end
		Ride.put(ride, roll.From + (roll.To - roll.From) * roll.Ease(t))
	end
end

local function light(rail: any, on: boolean)
	if rail.IsLit == on then
		return
	end
	rail.IsLit = on
	for _, part in rail.Parts do
		part.Material = if on then NEON else SMOOTH
		part.Color = if on then GOLD else DARK
	end
end

-- from nil: the whole track shines. Else only what lies ahead of there.
function Ride.glow(ride: Ride, from: number?)
	for _, rail in ride.Rails do
		light(rail, not from or rail.From > from)
	end
end

-- side: nil for the whole track, 1 or -1 for what lies behind +z or -z.
function Ride.new(folder: Instance, center: CFrame, simple: boolean, side: number?, rest: (number) -> ()): Ride
	local ride: Ride = { Center = center, Rails = {}, Car = nil, Along = 0, Held = false, Roll = nil }
	local count = if simple then PIECES.Simple else PIECES.Full
	for i = 0, count - 1 do
		local from, to = LONG * i / count, LONG * (i + 1) / count
		local a, b = Ride.at(from), Ride.at(to)
		if side and (a.Position.Z * side < 6 or b.Position.Z * side < 6) then
			continue
		end
		local middle = CFrame.lookAt(a.Position:Lerp(b.Position, 0.5), b.Position, (a.UpVector + b.UpVector).Unit)
		local long = (b.Position - a.Position).Magnitude * 1.05
		local parts: { BasePart } = {}
		for rail = -1, 1, 2 do
			local part = Build.part(
				"Block",
				Vector3.new(0.6, 0.6, long),
				center * middle * CFrame.new(GAUGE * rail, 0, 0),
				GOLD,
				{ Material = NEON, Anchored = true, Shadow = false }
			)
			part.Parent = folder
			table.insert(parts, part)
		end
		local sleeper: BasePart? = nil
		if not simple then
			sleeper = Build.part(
				"Block",
				Vector3.new(GAUGE * 2 + 2.4, 0.5, 1.5),
				center * middle * CFrame.new(0, -0.6, 0),
				Glitter.Violet,
				{ Anchored = true, Shadow = false }
			);
			(sleeper :: BasePart).Parent = folder
		end
		table.insert(ride.Rails, { Parts = parts, Sleeper = sleeper, At = middle, From = from, IsLit = true })
		rest(3)
	end
	if not side then
		local car = Coaster.car(folder)
		local him = cutout()
		Build.attach(him, car.PrimaryPart :: BasePart, CFrame.new(0, 1.6, 0.6))
		him.Parent = car
		car:ScaleTo(SCALE)
		for _, part in car:GetDescendants() :: { any } do
			if part:IsA("BasePart") then
				part.CastShadow = false
			end
		end
		ride.Car = car
		Ride.put(ride, 0)
		rest(60)
	end
	return ride
end

-- seconds: how long ago everything lost its hold.
function Ride.fall(ride: Ride, seconds: number)
	ride.Held = true
	for i, rail in ride.Rails do
		local own = math.max(0, seconds - i % 7 * 0.03)
		local place = ride.Center
			* CFrame.new(0, -80 * own * own, 0)
			* rail.At
			* CFrame.Angles(own * (i % 3 - 1) * 2.4, 0, own * (i % 2 - 0.5) * 3)
		for k, part in rail.Parts do
			part.CFrame = place * CFrame.new(GAUGE * (k * 2 - 3), 0, 0)
		end
		if rail.Sleeper then
			rail.Sleeper.CFrame = place * CFrame.new(0, -0.6, 0)
		end
	end
	if ride.Car and seconds > 0.1 then
		ride.Car:PivotTo(Pool.Away)
	end
end

-- For a clash: only what lies on its own side of the seam.
function Ride.cut(ride: Ride, side: number, seam: number)
	for _, rail in ride.Rails do
		local shown = if (rail.At.Position.Z - seam) * side > 0 then 0 else 1
		for _, part in rail.Parts do
			part.Transparency = shown
		end
		if rail.Sleeper then
			rail.Sleeper.Transparency = shown
		end
	end
end

return Ride
