--!nonstrict
-- Polgar standing, walking, in the air, dashing, blocking. docs/v3/characters/polgar.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- Standing: she isn't waiting, she is about to. The weight goes to the front foot and nearly over it
------------------------------------------------------------------------------------------------

local ONTO_FRONT = with(READY, {
	Root = { -17, -24, 0, 0, -0.25, -0.42 },
	Waist = { 5, -8, 0 },
	LeftHand = { -0.68, 3.0, -1.62, -0.6, -0.8, 0.3 },
	RightHand = { 1.32, 2.7, 0.42, 0.4, 0.1, 1 },
	RightFoot = { 0.52, 0.95, 0, -48, -24 },
})
-- Turns the back blade round once in her fingers.
local TWIRL = with(READY, { RightHand = { 1.3, 2.9, 0.05, 0.4, 0.1, 1 }, Look = { -4, -10, 0 } })
local Idle = clip(216, {
	{ 0, READY },
	{ 40, ONTO_FRONT, "InOut" },
	{ 76, READY, "InOut" },
	{ 112, ONTO_FRONT, "InOut" },
	{ 140, READY, "InOut" },
	{ 150, with(TWIRL, { RightWrist = { -108, 0, 0 } }), "InOut" },
	{ 156, with(TWIRL, { RightWrist = { 20, 0, 0 } }), "In" },
	{ 163, with(TWIRL, { RightWrist = { 130, 0, 0 } }), "Linear" },
	{ 172, with(TWIRL, { RightWrist = { 250, 0, 0 } }), "InOut" },
	{ 190, ONTO_FRONT, "InOut" },
	{ 216, READY, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 146, "Smug" }, { 188, "Calm" } } })

-- Long even steps, the blades low and behind her.
local Walk = Gait.new({
	Stride = 8.6,
	Reach = 1.0,
	Lift = 0.5,
	Lean = 9,
	Height = -0.1,
	Bounce = 0.09,
	Twist = 9,
	Sway = 2.5,
	Width = 0.62,
	Arms = { 22, 26, 15, 28 },
	Head = 1.5,
})
-- Falling forward and always catching it; both arms back, so that nothing is in the way of the scarf but air.
local Sprint = Gait.new({
	Stride = 15.5,
	Reach = 1.5,
	Lift = 1.35,
	Lean = 33,
	Height = -0.24,
	Bounce = 0.16,
	Twist = 14,
	Sway = 3,
	Width = 0.6,
	Float = 0.36,
	Arms = { 40, 60, 16, 40 },
	Hands = {
		LeftHand = { -1.5, 2.95, 1.25, -1, 0.5, 0 },
		RightHand = { 1.5, 2.95, 1.25, 1, 0.5, 0 },
		LeftWrist = { -72, 0, 0 },
		RightWrist = { -72, 0, 0 },
	},
	Head = 1,
	Look = { -2, 0, 0 },
	Face = "Calm",
})

------------------------------------------------------------------------------------------------
-- In the air: one knee up, arms wide, looking for the next place to catch
------------------------------------------------------------------------------------------------

local RISES = {
	Root = { -6, -14, 0, 0, 0, 0 },
	Waist = { 6, -4, 0 },
	Look = { 12, 0, 0 },
	LeftArm = { -20, 0, -50, 26 },
	RightArm = { 40, 0, 46, 40 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { 10, 0, 0 },
	LeftLeg = { 78, 0, -2, -96, -20 },
	RightLeg = { -14, 0, 4, -18, -40 },
}
local Jump = clip(20, {
	{ 0, with(RISES, { LeftLeg = { 50, 0, -2, -60, -20 }, LeftArm = { 30, 0, -40, 26 } }) },
	{ 8, RISES, "Out" },
	{ 20, with(RISES, { LeftLeg = { 66, 0, -2, -84, -20 } }), "InOut" },
}, { Face = "Calm" })
local FALLS = {
	Root = { -16, -10, 0, 0, 0, 0 },
	Waist = { 4, -4, 0 },
	Look = { -14, 0, 0 },
	LeftArm = { 18, 0, -78, 24 },
	RightArm = { -22, 0, 74, 24 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -72, 0, 0 },
	LeftLeg = { 40, 0, -4, -52, -10 },
	RightLeg = { -8, 0, 6, -44, -30 },
}
local Fall = clip(48, {
	{ 0, FALLS },
	{ 24, with(FALLS, { LeftArm = { 10, 0, -86, 20 }, RightArm = { -30, 0, 82, 20 } }), "InOut" },
	{ 48, FALLS, "InOut" },
}, { Looped = true, Face = "Calm" })
-- The second jump is a short pull on a cord nobody sees the end of: one arm up, a jerk, both knees after it.
local PULLS_UP = {
	Root = { 8, -20, -8, 0, 0.1, 0 },
	Waist = { 8, -10, -8 },
	Look = { 26, 0, 0 },
	RightArm = { 172, 0, 8, 6 },
	LeftArm = { -24, 0, -34, 30 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -70, 0, 0 },
	LeftLeg = { 8, 0, -2, -24, -40 },
	RightLeg = { -20, 0, 2, -30, -40 },
}
local DoubleJump = clip(30, {
	{ 0, PULLS_UP },
	{
		7,
		with(PULLS_UP, {
			Root = { -10, 40, 0, 0, 0.35, 0 },
			RightArm = { 70, 0, 40, 90 },
			LeftLeg = { 104, 0, -4, -120, -20 },
			RightLeg = { 92, 0, 4, -124, -20 },
		}),
		"Out",
	},
	{ 18, with(RISES, { Root = { -14, -30, 0, 0, 0.1, 0 }, Spin = { 360 } }), "InOut" },
	{ 30, with(FALLS, { Root = { -14, -10, 0, 0, 0, 0 } }), "InOut" },
}, { Face = "Smug" })

------------------------------------------------------------------------------------------------
-- Dashes: the front one is a lunge that doesn't end, the side ones a turn round her own blades
------------------------------------------------------------------------------------------------

local LUNGES = {
	Root = { -46, -16, 0, 0, -0.6, -0.55 },
	Waist = { -6, -6, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -1.55, 3.0, 0.75, -1, 0.5, 0 },
	RightHand = { 1.55, 3.0, 0.9, 1, 0.5, 0 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -72, 0, 0 },
	LeftFoot = { -0.35, -0.9, 0.35, 20, 0 },
	RightFoot = { 0.35, 2.1, 0.45, -72, 0 },
}
local DashFront = clip(20, {
	{ 0, READY },
	{ 3, LUNGES, "Out" },
	{ 20, with(LUNGES, { Root = { -50, -16, 0, 0, -0.7, -0.65 } }), "InOut" },
}, { Face = "Calm" })
-- Arrives with both blades, one after the other, as one long line.
local ARRIVES = {
	Root = { -26, 58, 0, 0, -0.55, -0.95 },
	Waist = { -6, 24, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.05, 4.0, -2.9, 1, 0, 0.2 },
	LeftHand = { -1.5, 3.3, 0.6, -1, 0.2, 0.4 },
	RightWrist = { -84, 0, 0 },
	LeftWrist = { -72, 0, 0 },
	LeftFoot = { -0.45, 1.5, 0, -58, 14 },
	RightFoot = { 0.4, -1.5, 0, 0, 2 },
}
local DashStrike = clip(18, {
	{ 0, ARRIVES },
	{ 4, with(ARRIVES, { Root = { -28, 66, 0, 0, -0.6, -1.1 } }), "Out" },
	{ 18, READY, "InOut" },
}, { Contact = 0, Face = "Fierce" })
local BACK = {
	Root = { 12, -28, 0, 0, -0.4, 0.4 },
	Waist = { -14, -8, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -0.6, 3.3, -1.7, -1, -0.2, 0.4 },
	RightHand = { 1.35, 2.7, -0.5, 1, 0, 0.6 },
	LeftWrist = { -50, 0, 0 },
	RightWrist = { -40, 0, 0 },
	LeftFoot = { -0.4, -1.6, 0.1, 24, 4 },
	RightFoot = { 0.5, 0.2, 0, -30, -26 },
}
local DashBack = clip(16, {
	{ 0, READY },
	{ 3, BACK, "Out" },
	{ 11, with(BACK, { Root = { 6, -26, 0, 0, -0.42, 0.25 } }), "InOut" },
	{ 16, READY, "InOut" },
}, { Face = "Calm" })
local WHIRLS = {
	Root = { -14, 0, 22, -0.3, -0.5, 0 },
	Waist = { -4, 0, -12 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.6, 2.7, -0.2, -1, 0.2, 0.3 },
	RightHand = { 1.3, 3.8, -0.6, 1, 0.2, 0.2 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { 20, 0, 0 },
	LeftFoot = { -1.15, -0.2, 0, 0, 20 },
	RightFoot = { 0.6, 0.3, 0.5, -50, 10 },
}
local function whirl(side, round: number)
	return clip(18, {
		{ 0, READY },
		{ 3, side, "Out" },
		{ 13, with(side, { Root = { -10, 0, side.Root[3] * 0.4, 0, -0.3, 0 }, Spin = { round } }), "InOut" },
		{ 18, READY, "InOut" },
	}, { Face = "Calm" })
end
local DashSide, DashSideRight = whirl(WHIRLS, 360), whirl(Posture.mirror(WHIRLS), -360)

------------------------------------------------------------------------------------------------
-- Guard: both blades crossed, a bishop on each side
------------------------------------------------------------------------------------------------

local GUARDS = {
	Root = { -10, 0, 0, 0, -0.36, 0.05 },
	Waist = { -4, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { 0.12, 3.95, -1.75, -1, -0.4, 0.1 },
	RightHand = { -0.12, 3.75, -1.95, 1, -0.4, 0.1 },
	LeftWrist = { 4, 0, 34 },
	RightWrist = { 4, 0, -34 },
	LeftFoot = { -0.55, -0.7, 0, 0, 10 },
	RightFoot = { 0.6, 0.8, 0, -24, -24 },
}
local Block = clip(48, {
	{ 0, GUARDS },
	{ 24, with(GUARDS, { Root = { -11, 0, 0, 0, -0.4, 0.02 } }), "InOut" },
	{ 48, GUARDS, "InOut" },
}, { Looped = true, Face = "Calm" })
local BlockHit = clip(14, {
	{
		0,
		with(GUARDS, {
			Root = { 4, 0, 0, 0, -0.46, 0.38 },
			LeftHand = { 0.1, 4.05, -1.35, -1, -0.4, 0.1 },
			RightHand = { -0.1, 3.85, -1.5, 1, -0.4, 0.1 },
		}),
	},
	{ 14, GUARDS, "Out" },
}, { Face = "Fierce" })
-- The cross opens, and whatever was in it goes with it.
local Parry = clip(26, {
	{ 0, GUARDS },
	{
		4,
		with(GUARDS, {
			Root = { -18, 0, 0, 0, -0.4, -0.35 },
			Waist = { 6, 0, 0 },
			LeftHand = { -1.9, 4.6, -1.3, -1, -0.2, 0.3 },
			RightHand = { 1.9, 4.4, -1.4, 1, -0.2, 0.3 },
			LeftWrist = { -40, 0, 0 },
			RightWrist = { -40, 0, 0 },
		}),
		"In",
	},
	{
		12,
		with(GUARDS, {
			Root = { -14, 0, 0, 0, -0.36, -0.25 },
			LeftHand = { -1.8, 3.7, -1.1, -1, -0.2, 0.3 },
			RightHand = { 1.8, 3.5, -1.1, 1, -0.2, 0.3 },
			LeftWrist = { -30, 0, 0 },
			RightWrist = { -30, 0, 0 },
		}),
		"Out",
	},
	{ 26, READY, "InOut" },
}, { Contact = 4, Face = "Smug" })

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	Jump = Jump,
	Fall = Fall,
	DoubleJump = DoubleJump,
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashBack = DashBack,
	DashSide = DashSide,
	DashSideRight = DashSideRight,
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
}
