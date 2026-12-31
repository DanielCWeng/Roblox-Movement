--!nonstrict
-- The Pigeon standing, walking, dashing, blocking. docs/v3/characters/pigeon.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local Steady = require("./Steady")

local clip, with = Steady.clip, Posture.with

------------------------------------------------------------------------------------------------
-- Standing: only the head moves, in jerks, and always ends with one eye on you
------------------------------------------------------------------------------------------------

local function looks(yaw: number, pitch: number, tilt: number, breath: number?)
	local air = breath or 0
	return with(READY, { Look = { pitch, yaw, tilt }, Waist = { 14 + air, 0, 0 }, Neck = { 0, 0.05 * air, 0 } })
end
local Idle = clip(264, {
	{ 0, looks(52, 0, 0) },
	{ 44, looks(52, 0, 0, 1.5), "InOut" },
	{ 48, looks(48, 3, 24, 1.5), "Out" }, -- the same eye, the head askew
	{ 90, looks(48, 3, 24), "InOut" },
	{ 94, looks(-54, 0, 0), "Out" }, -- the other eye
	{ 140, looks(-54, 0, 0, 1.5), "InOut" },
	{ 143, looks(-50, -12, -8, 1.5), "Out" },
	{ 172, looks(-50, -12, -8), "InOut" },
	{ 175, looks(-54, 2, 0), "Out" },
	{ 214, looks(-54, 2, 0, 1.5), "InOut" },
	{ 218, looks(0, 6, 0, 1.5), "Out" }, -- straight ahead, for a moment, with both
	{ 236, looks(0, 6, 0), "InOut" },
	{ 240, looks(52, 0, 0), "Out" },
	{ 264, looks(52, 0, 0), "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 48, "Smug" }, { 94, "Calm" }, { 216, "Shock" }, { 238, "Calm" } } })

local FOLDED = {
	LeftArm = READY.LeftArm,
	RightArm = READY.RightArm,
	LeftWrist = READY.LeftWrist,
	RightWrist = READY.RightWrist,
}
-- Short steps, hips swinging, and a head that waits for the rest and then catches up.
local Walk = Steady.walk(
	Gait.new({
		Stride = 6.2,
		Reach = 0.72,
		Lift = 0.55,
		Lean = 9,
		Height = -0.14,
		Bounce = 0.08,
		Twist = 5,
		Sway = 5,
		Width = 0.86,
		Arms = { 0, 0, 0, 0 },
		Hands = FOLDED,
		Look = { 0, 0, 0 },
	}),
	0.74
)
-- It could fly. It runs. Wings half open, body flat, feet far too fast.
local Sprint = Steady.walk(
	Gait.new({
		Stride = 10.5,
		Reach = 1.15,
		Lift = 1.05,
		Lean = 40,
		Height = -0.34,
		Bounce = 0.12,
		Twist = 8,
		Sway = 6,
		Width = 0.8,
		Float = 0.3,
		Arms = { 0, 0, 0, 0 },
		Hands = {
			LeftArm = { -52, 0, -34, 22 },
			RightArm = { -52, 0, 34, 22 },
			LeftWrist = { -30, 0, 0 },
			RightWrist = { -30, 0, 0 },
		},
		Look = { 2, 0, 0 },
		Face = "Fierce",
	}),
	0.8
)

------------------------------------------------------------------------------------------------
-- Dashes: a hop with a panic of wings in it. The head arrives first, the rest is sorted out afterwards
------------------------------------------------------------------------------------------------

local LUNGES = {
	Root = { -58, 0, 0, 0, -0.35, -0.3 },
	Waist = { 4, 0, 0 },
	Look = { 2, 0, 0 },
	LeftArm = { -80, 0, -30, 14 },
	RightArm = { -80, 0, 30, 14 },
	LeftWrist = { -24, 0, 0 },
	RightWrist = { -24, 0, 0 },
	LeftLeg = { -8, 0, -4, -40, -40 },
	RightLeg = { -22, 0, 4, -30, -40 },
	Neck = { 0, 0.5, 0 },
}
local DashFront = clip(20, {
	{ 0, READY },
	{ 4, LUNGES, "Out" },
	{ 20, with(LUNGES, { Root = { -62, 0, 0, 0, -0.4, -0.4 } }), "InOut" },
}, { Face = "Fierce" })
-- Arrives breast first. The breast is most of it.
local BUMPS = {
	Root = { 8, 0, 0, 0, -0.3, -0.8 },
	Waist = { 16, 0, 0 },
	Look = { 8, 0, 0 },
	LeftArm = { -40, 0, -64, 12 },
	RightArm = { -40, 0, 64, 12 },
	LeftWrist = { -20, 0, 0 },
	RightWrist = { -20, 0, 0 },
	LeftFoot = { -0.55, -0.9, 0, 0, 12 },
	RightFoot = { 0.55, 0.5, 0, -40, -12 },
}
local DashStrike = clip(18, {
	{ 0, BUMPS },
	{ 4, with(BUMPS, { Root = { 14, 0, 0, 0, -0.3, -1.05 }, Waist = { 20, 0, 0 } }), "Out" },
	{ 18, READY, "InOut" },
}, { Contact = 0, Face = "Shout" })
-- Backwards with both wings in front, as if somebody had clapped.
local STARTLED = {
	Root = { 22, 0, 0, 0, 0.1, 0.2 },
	Waist = { -6, 0, 0 },
	Look = { 6, 0, 0 },
	LeftArm = { 74, 0, -50, 30 },
	RightArm = { 74, 0, 50, 30 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 20, 0, 0 },
	LeftLeg = { 52, 0, -10, -36, -10 },
	RightLeg = { 40, 0, 10, -30, -10 },
}
local DashBack = clip(16, {
	{ 0, READY },
	{ 3, STARTLED, "Out" },
	{ 7, with(STARTLED, { LeftArm = { 20, 0, -84, 10 }, RightArm = { 20, 0, 84, 10 } }), "InOut" },
	{ 11, STARTLED, "InOut" },
	{ 16, READY, "InOut" },
}, { Face = "Shock" })
-- Sideways: tips over like a boat, one wing up, and the head stays level.
local TIPS = {
	Root = { -14, 0, 34, -0.4, -0.2, 0 },
	Waist = { 4, 0, -4 },
	Look = { 0, 40, 0 },
	LeftArm = { -10, 0, -30, 12 },
	RightArm = { -6, 0, 118, 8 },
	LeftWrist = { -20, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.9, -0.1, 0.1, 0, 20 },
	RightFoot = { 0.5, 0.1, 0.55, -30, 0 },
	Neck = { 0.3, 0.1, 0 },
}
local MIRRORED = Posture.mirror(TIPS)
MIRRORED.Neck = { -0.3, 0.1, 0 }
local function tips(side)
	return clip(18, {
		{ 0, READY },
		{ 4, side, "Out" },
		{ 12, with(side, { LeftArm = side.LeftArm, RightArm = side.RightArm, Root = side.Root }), "InOut" },
		{ 18, READY, "InOut" },
	}, { Face = "Calm" })
end

------------------------------------------------------------------------------------------------
-- Guard: it closes its wings in front of itself, like a door
------------------------------------------------------------------------------------------------

local SHUTS = {
	Root = { -8, 0, 0, 0, -0.34, 0.16 },
	Waist = { 2, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { 0.5, 3.5, -1.85, -1, 0.1, -0.3 },
	RightHand = { -0.5, 3.3, -1.95, 1, 0.1, -0.3 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.6, -0.3, 0, 0, 14 },
	RightFoot = { 0.6, 0.3, 0, 0, -14 },
	Neck = { 0, -0.24, 0.1 },
}
local Block = clip(48, {
	{ 0, SHUTS },
	{ 24, with(SHUTS, { Root = { -9, 0, 0, 0, -0.38, 0.14 } }), "InOut" },
	{ 48, SHUTS, "InOut" },
}, { Looped = true, Face = "Shut" })
local BlockHit = clip(14, {
	{ 0, with(SHUTS, { Root = { 6, 0, 0, 0, -0.44, 0.5 }, Neck = { 0, -0.34, 0.2 } }) },
	{ 14, SHUTS, "Out" },
}, { Face = "Hurt" })
-- The doors fly open, and behind them is the breast.
local Parry = clip(26, {
	{ 0, SHUTS },
	{
		4,
		with(SHUTS, {
			Root = { 6, 0, 0, 0, -0.1, -0.4 },
			Waist = { 24, 0, 0 },
			Look = { 14, 0, 0 },
			LeftArm = { 10, 0, -96, 6 },
			RightArm = { 10, 0, 96, 6 },
			Neck = { 0, 0.35, 0 },
		}),
		"In",
	},
	{
		13,
		with(SHUTS, {
			Root = { 2, 0, 0, 0, -0.1, -0.3 },
			Waist = { 20, 0, 0 },
			Look = { 10, 52, 0 },
			LeftArm = { 0, 0, -76, 10 },
			RightArm = { 0, 0, 76, 10 },
			Neck = { 0, 0.3, 0 },
		}),
		"Out",
	},
	{ 26, READY, "InOut" },
}, { Contact = 4, Face = "Smug" })

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashBack = DashBack,
	DashSide = tips(TIPS),
	DashSideRight = tips(MIRRORED),
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
	Portrait = Clip.new(1, {
		{
			0,
			with(READY, { Root = { -10, -18, 0, 0, -0.1, 0 }, Waist = { 14, 0, 0 }, Look = { 6, 24, -5 } }),
		},
	}, { Face = "Smug" }),
}
