--!nonstrict
-- Knight Visitor standing, walking on the moon, dashing, blocking. docs/v3/characters/witty.md, "Body language"

local CARRY = require("./Carry")
local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- He rises half a stud, hangs there, and sinks again. Up there he sees somebody nobody else sees, and waves.
local UP = with(CARRY, {
	Root = { 5, -12, 0, 0, 0.5, 0 },
	Waist = { 6, -4, 2 },
	RightArm = { 14, 0, 42, 20 },
	LeftFoot = { -0.66, -0.05, 0.5, -44, 8 },
	RightFoot = { 0.7, 0.3, 0.62, -52, -12 },
})
local SEES = with(UP, { Look = { 26, -34, 8 }, Root = { 6, -18, 0, 0, 0.56, 0 } })
local WAVES = with(SEES, { RightArm = { 24, 0, 150, 18 } })
local WAVES_BACK = with(SEES, { RightArm = { 24, 0, 122, 44 } })
-- The knight has something to say. He bends an ear, and agrees.
local LISTENS = with(CARRY, {
	Root = { 2, -20, 0, 0, 0.02, 0 },
	Look = { -6, 34, 20 },
	LeftHand = { -1.3, 3.75, -1.25, -1, -0.5, 0.4 },
	LeftWrist = { -30, 0, 0 },
	RightArm = { 12, 0, 16, 24 },
})
local AGREES = with(LISTENS, { Look = { -24, 30, 14 } })

local Idle = clip(480, {
	{ 0, CARRY, "Spline" },
	{ 70, UP, "Spline" },
	{ 140, CARRY, "Spline" },
	{ 200, UP, "Spline" },
	{ 222, SEES, "InOut" },
	{ 240, WAVES, "InOut" },
	{ 252, WAVES_BACK, "InOut" },
	{ 264, WAVES, "InOut" },
	{ 276, WAVES_BACK, "InOut" },
	{ 300, UP, "InOut" },
	{ 336, CARRY, "InOut" },
	{ 360, LISTENS, "InOut" },
	{ 396, LISTENS },
	{ 404, AGREES, "InOut" },
	{ 412, LISTENS, "InOut" },
	{ 420, AGREES, "InOut" },
	{ 450, CARRY, "InOut" },
}, { Looped = true, Face = "Grin" })

local HOLDS = { LeftHand = { -1.18, 3.15, -0.95, -1, -0.5, 0.5 } }

local Walk = Gait.new({
	Stride = 9.5,
	Reach = 1.15,
	Lift = 0.75,
	Lean = -5,
	Height = 0.14,
	Bounce = 0.26,
	Twist = 7,
	Sway = 6,
	Width = 1.4,
	Float = 0.42,
	Arms = { 26, 24, 44, 30 },
	Hands = HOLDS,
	Head = 4,
	Face = "Grin",
})
-- He leans back; the legs run ahead of him.
local Sprint = Gait.new({
	Stride = 17,
	Reach = 1.62,
	Lift = 1.05,
	Lean = -22,
	Height = -0.05,
	Bounce = 0.3,
	Twist = 12,
	Sway = 5,
	Width = 1.3,
	Float = 0.4,
	Arms = { 34, 40, 74, 22 },
	Hands = { LeftHand = { -1.15, 3.3, -0.85, -1, -0.5, 0.5 } },
	Head = 3,
	Look = { 4, 0, 0 },
	Face = "Grin",
})

local FLOATS = {
	Root = { 14, -10, 0, 0, 0.3, 0 },
	Waist = { 8, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.1, 3.5, -0.9, -1, -0.5, 0.5 },
	RightArm = { 30, 0, 96, 16 },
	LeftLeg = { 48, 0, -10, -56, 0 },
	RightLeg = { 10, 0, 12, -36, -20 },
}
local Jump = clip(20, {
	{ 0, with(FLOATS, { RightArm = { 10, 0, 40, 30 } }) },
	{ 20, FLOATS, "Out" },
}, { Face = "Grin" })
local Fall = clip(24, {
	{ 0, FLOATS },
	{
		24,
		with(FLOATS, {
			Root = { 4, -10, 0, 0, 0.2, 0 },
			RightArm = { 30, 0, 140, 16 },
			LeftLeg = { 34, 0, -14, -30, 10 },
			RightLeg = { 0, 0, 14, -26, -6 },
		}),
		"Out",
	},
})

-- Forward: the knight has seen something and pulls him along by the arm.
local PULLED = {
	Root = { -52, 8, 0, 0, 0.1, -0.2 },
	Waist = { 22, 0, 0 },
	Look = { 6, 0, 0 },
	LeftHand = { -0.35, 4.2, -2.6, -1, -0.4, 0.2 },
	RightArm = { -70, 0, 34, 14 },
	LeftWrist = { -72, 0, 0 },
	LeftLeg = { -34, 0, -6, -16, -40 },
	RightLeg = { -52, 0, 8, -30, -40 },
}
local DashFront = clip(20, {
	{ 0, CARRY },
	{ 4, PULLED, "Out" },
	{ 12, with(PULLED, { LeftLeg = { -56, 0, -6, -34, -40 }, RightLeg = { -30, 0, 8, -12, -40 } }), "InOut" },
	{ 20, with(PULLED, { Root = { -46, 8, 0, 0, 0, -0.3 } }), "InOut" },
}, { Face = "Shock" })
local RAMS = {
	Root = { -18, -34, 0, 0, -0.45, -0.9 },
	Waist = { -10, -16, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.2, 3.9, -4.4, -1, -0.4, 0.1 },
	LeftWrist = { -66, 0, 0 },
	RightArm = { -40, 0, 70, 20 },
	LeftFoot = { -0.6, -1.5, 0, 0, 6 },
	RightFoot = { 0.6, 1.3, 0, -52, -10 },
}
local DashStrike = clip(18, {
	{ 0, RAMS },
	{ 4, with(RAMS, { Root = { -24, -42, 0, 0, -0.5, -1.2 } }), "Out" },
	{ 18, CARRY, "InOut" },
}, { Contact = 0, Face = "Grin" })

-- A cartwheel in which the hands have nothing to do.
local WHEEL = {
	Root = { 0, 0, 0, 0, 0.5, 0 },
	Waist = { 0, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.6, 3.4, -0.9, -1, -0.3, 0.3 },
	RightArm = { 0, 0, 100, 10 },
	LeftLeg = { 6, 0, -44, -6, -20 },
	RightLeg = { 6, 0, 44, -6, -20 },
}
local function wheel(share: number): any
	return with(WHEEL, { Root = { 0, 0, share * 360, 0, 0.35 + 0.55 * math.sin(math.pi * share), 0 } })
end
local function cartwheel(side: number): any
	local keys = { { 0, CARRY } }
	for i = 1, 7 do
		table.insert(keys, { 1 + i * 1.9, wheel(side * i / 8), if i == 1 then "Out" else "Linear" })
	end
	table.insert(keys, { 16.5, with(CARRY, { Root = { 0, -8, side * 360, 0, 0.2, 0 } }), "Linear" })
	table.insert(keys, { 20, with(CARRY, { Root = { 3, -14, side * 360, 0, 0.06, 0 } }), "Out" })
	return clip(20, keys, { Face = "Grin" })
end

-- Back: he simply floats off, and says goodbye.
local LEAVES = {
	Root = { 30, 0, 0, 0, 0.55, 0.3 },
	Waist = { -14, 0, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -1.1, 3.3, -1.0, -1, -0.4, 0.4 },
	RightHand = { 1.6, 5.5, -1.1, 1, -0.4, 0.2 },
	RightWrist = { 20, 0, -28 },
	LeftLeg = { 62, 0, -8, -34, 0 },
	RightLeg = { 44, 0, 10, -52, 0 },
}
local DashBack = clip(20, {
	{ 0, CARRY },
	{ 4, LEAVES, "Out" },
	{ 9, with(LEAVES, { RightWrist = { 20, 0, 30 }, RightHand = { 1.85, 5.35, -1.1, 1, -0.4, 0.2 } }), "InOut" },
	{ 14, LEAVES, "InOut" },
	{ 20, CARRY, "InOut" },
}, { Face = "Grin" })

-- Behind the knight. It is not a large knight.
local HIDES = {
	Root = { -26, 0, 0, 0, -0.75, 0.25 },
	Waist = { -20, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.3, 2.5, -2.1, -1, -0.2, 0.3 },
	LeftWrist = { -46, 0, 0 },
	RightHand = { 0.5, 2.5, -2.0, 1, -0.2, 0.3 },
	LeftFoot = { -0.62, 0.05, 0, 0, 14 },
	RightFoot = { 0.62, 0.15, 0, 0, -14 },
}
local Block = clip(48, {
	{ 0, HIDES, "Spline" },
	{ 24, with(HIDES, { Root = { -27, 0, 0, 0.04, -0.8, 0.25 }, Look = { -4, 6, 6 } }), "Spline" },
}, { Looped = true, Face = "Shut" })
local BlockHit = clip(14, {
	{
		0,
		with(HIDES, {
			Root = { -12, 0, 0, 0, -0.8, 0.6 },
			LeftHand = { -0.3, 2.7, -1.6, -1, -0.2, 0.3 },
			RightHand = { 0.5, 2.7, -1.5, 1, -0.2, 0.3 },
		}),
	},
	{ 14, HIDES, "Out" },
}, { Face = "Hurt" })
-- It rears up out of his hands and neighs. He is as surprised as anybody.
local REARS = {
	Root = { 12, 0, 0, 0, -0.1, 0.1 },
	Waist = { 14, 0, 0 },
	Look = { 16, 0, 0 },
	LeftHand = { -0.7, 4.7, -2.1, -1, -0.5, 0.2 },
	LeftWrist = { -70, 0, 0 },
	RightArm = { 40, 0, 88, 30 },
	LeftFoot = { -0.7, -0.5, 0, 0, 10 },
	RightFoot = { 0.75, 0.6, 0, -20, -20 },
}
local Parry = clip(26, {
	{ 0, HIDES },
	{ 3, REARS, "Out" },
	{ 13, with(REARS, { LeftWrist = { -20, 0, 8 }, LeftHand = { -0.7, 5.0, -1.9, -1, -0.5, 0.2 } }), "Out" },
	{ 26, CARRY, "InOut" },
}, { Faces = { { 0, "Shock" }, { 12, "Grin" } } })

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	Jump = Jump,
	Fall = Fall,
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashSide = cartwheel(1),
	DashSideRight = cartwheel(-1),
	DashBack = DashBack,
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
}
