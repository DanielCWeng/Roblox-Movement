--!strict
--[[
	HeroHand: a big, well-made hand for close-ups. Owner: CORE_KIT. The bodies' own hands have no fingers.
	The pivot is the wrist; the fingers point along -z, the palm looks down (-y), the thumb of a right hand is at -x.
	One unit is about the width of the palm; scale it with Model:ScaleTo before the first pose.
]]

local Build = require("./Build")

local HeroHand = {}

-- t: 0 = the pose begins from an open hand, 1 = it is reached.
export type Hand = { Model: Model, Pose: (Hand, name: string, t: number) -> () }

type Finger = { number } -- bend of the three joints and spread sideways, in degrees
type HandPose = { [string]: Finger }

local FINGERS = { "Index", "Middle", "Ring", "Little" }
local ACROSS: { [string]: number } = { Index = -0.36, Middle = -0.12, Ring = 0.12, Little = 0.35 }
local LENGTHS = {
	Index = { 0.44, 0.3, 0.24 },
	Middle = { 0.5, 0.33, 0.25 },
	Ring = { 0.46, 0.31, 0.24 },
	Little = { 0.34, 0.24, 0.2 },
}
local THUMB = { 0.4, 0.32, 0.24 }
local THICK = { 0.23, 0.205, 0.18 }

local POSES: { [string]: HandPose } = {
	Open = {
		Index = { 4, 6, 4, -9 },
		Middle = { 0, 5, 4, -2 },
		Ring = { 3, 6, 4, 5 },
		Little = { 6, 8, 5, 13 },
		Thumb = { 4, 8, 6, 48 },
	},
	Fist = {
		Index = { 84, 98, 62, -1 },
		Middle = { 86, 100, 64, 0 },
		Ring = { 87, 100, 64, 1 },
		Little = { 88, 98, 62, 2 },
		Thumb = { 50, 38, 44, 16 },
	},
	Pinch = { -- something small between thumb and two fingers: a king, a coin
		Index = { 52, 46, 18, 6 },
		Middle = { 56, 46, 20, 0 },
		Ring = { 70, 66, 34, 0 },
		Little = { 76, 72, 38, 2 },
		Thumb = { 46, 12, 10, 18 },
	},
	Tap = { -- one finger comes down on a clock
		Index = { 22, 10, 6, 0 },
		Middle = { 60, 74, 40, 0 },
		Ring = { 68, 80, 44, 1 },
		Little = { 72, 80, 44, 3 },
		Thumb = { 30, 26, 20, 26 },
	},
	Hold = { -- round a handle or a microphone
		Index = { 62, 66, 40, -2 },
		Middle = { 64, 70, 42, 0 },
		Ring = { 66, 70, 42, 1 },
		Little = { 68, 68, 40, 3 },
		Thumb = { 40, 30, 24, 28 },
	},
	Frame = { -- a right angle: half of the picture frame a director looks through
		Index = { 0, 0, 0, 0 },
		Middle = { 82, 94, 58, 0 },
		Ring = { 84, 96, 60, 1 },
		Little = { 86, 96, 60, 2 },
		Thumb = { 0, 0, 0, 88 },
	},
	Point = {
		Index = { 2, 2, 0, 0 },
		Middle = { 82, 94, 58, 0 },
		Ring = { 84, 96, 60, 1 },
		Little = { 86, 96, 60, 2 },
		Thumb = { 40, 36, 30, 20 },
	},
}

local function bend(a: Finger, b: Finger, t: number, index: number): number
	return math.rad(a[index] + (b[index] - a[index]) * t)
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- left: the left hand. Its mirror image, thumb at +x.
function HeroHand.new(skin: Color3, sleeve: Color3, left: boolean?): Hand
	local side = if left then -1 else 1
	local shade = Build.darker(skin, 0.1)
	local model = Instance.new("Model")
	model.Name = "HeroHand"
	local wrist = Build.part("Block", Vector3.one * 0.1, CFrame.identity, skin, { Transparency = 1, Anchored = true })
	wrist.Name = "Wrist"
	wrist.Parent = model
	model.PrimaryPart = wrist

	-- Every part with where it is in the open hand, seen from the wrist. Fingers are found again by name.
	local fixed: { [BasePart]: CFrame } = {}
	local function add(shape: Build.Shape, size: Vector3, at: CFrame, color: Color3, name: string?): BasePart
		local part = Build.part(shape, size, at, color, { Anchored = true, Name = name })
		part.Parent = model
		if not name then
			fixed[part] = at
		end
		return part
	end
	add("Block", Vector3.new(0.92, 0.27, 0.82), CFrame.new(0, 0, -0.52), skin)
	add("Block", Vector3.new(0.84, 0.3, 0.62), CFrame.new(0, -0.02, -0.5), shade)
	add(
		"Block",
		Vector3.new(0.34, 0.3, 0.5),
		CFrame.new(-0.36 * side, -0.05, -0.34) * Build.turn(0, 24 * side, 0),
		skin
	) -- ball of the thumb
	add("Block", Vector3.new(0.66, 0.3, 0.3), CFrame.new(0, 0, -0.02), skin) -- wrist
	add("Block", Vector3.new(0.96, 0.52, 0.34), CFrame.new(0, 0, 0.26), Build.lighter(sleeve, 0.12)) -- cuff
	add("Block", Vector3.new(1.06, 0.62, 1.3), CFrame.new(0, 0, 1.04), sleeve)
	for _, x in ACROSS do
		add("Ball", Vector3.new(0.24, 0.26, 0.26), CFrame.new(x * side, 0.03, -0.92), skin) -- knuckles
	end

	local joints: { [string]: { BasePart } } = {}
	local function finger(name: string, lengths: { number })
		local parts: { BasePart } = {}
		for i, length in lengths do
			local wide = THICK[i] * (if name == "Little" then 0.86 elseif name == "Thumb" then 1.14 else 1)
			table.insert(parts, add("Block", Vector3.new(wide, wide, length), CFrame.identity, skin, `{name}{i}`))
			table.insert(parts, add("Ball", Vector3.one * wide * 1.02, CFrame.identity, skin, `{name}Joint{i}`))
		end
		table.insert(
			parts,
			add("Block", Vector3.new(0.12, 0.03, 0.13), CFrame.identity, Build.lighter(skin, 0.35), `{name}Nail`)
		)
		joints[name] = parts
	end
	for _, name in FINGERS do
		finger(name, LENGTHS[name])
	end
	finger("Thumb", THUMB)

	local function place(
		name: string,
		base: CFrame,
		lengths: { number },
		angles: { number },
		scale: number,
		origin: CFrame
	)
		local at = base
		local parts = joints[name]
		local function set(part: BasePart, where: CFrame)
			part.CFrame = origin * (CFrame.new(where.Position * scale) * where.Rotation)
		end
		for i, length in lengths do
			at *= CFrame.Angles(-angles[i], 0, 0)
			set(parts[i * 2], at)
			set(parts[i * 2 - 1], at * CFrame.new(0, 0, -length / 2))
			at *= CFrame.new(0, 0, -length)
		end
		set(parts[#parts], at * CFrame.new(0, 0.085, 0.1))
	end

	local hand: any = { Model = model }
	function hand.Pose(_, name: string, t: number)
		local to = POSES[name] or POSES.Open
		local from = POSES.Open
		local share = smooth(t)
		local origin, scale = model:GetPivot(), model:GetScale()
		for part, at in fixed do
			part.CFrame = origin * (CFrame.new(at.Position * scale) * at.Rotation)
		end
		for _, fingerName in FINGERS do
			local a, b = from[fingerName], to[fingerName]
			local spread = -bend(a, b, share, 4) * side
			place(
				fingerName,
				CFrame.new(ACROSS[fingerName] * side, 0.02, -0.92) * CFrame.Angles(0, spread, 0),
				LENGTHS[fingerName],
				{ bend(a, b, share, 1), bend(a, b, share, 2), bend(a, b, share, 3) },
				scale,
				origin
			)
		end
		-- The thumb starts at the side of the palm, turned so that it closes across it.
		local a, b = from.Thumb, to.Thumb
		local out = bend(a, b, share, 4) * side
		local base = CFrame.new(-0.42 * side, -0.05, -0.36)
			* CFrame.Angles(0, out, 0)
			* CFrame.Angles(0, 0, math.rad(52) * side * (1 - math.abs(out) / math.rad(120)))
		place("Thumb", base, THUMB, { bend(a, b, share, 1), bend(a, b, share, 2), bend(a, b, share, 3) }, scale, origin)
	end
	hand:Pose("Open", 1)
	return hand
end

return HeroHand
