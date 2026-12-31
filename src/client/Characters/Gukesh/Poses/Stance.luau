--!nonstrict
-- Gukesh standing, walking, in the air, dashing, blocking. docs/v3/characters/gukesh.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- Standing: he breathes, and looks at something that isn't there yet. His eyes stay open: closed, they are a move
------------------------------------------------------------------------------------------------

local IN = with(READY, {
	Root = { 1, -8, 0, 0, -0.02, 0 },
	Waist = { 6, 4, 0 },
	LeftHand = { -0.16, 2.78, -1.0, -1, -0.2, 0.35 },
	RightHand = { 0.2, 2.96, -1.04, 1, -0.2, 0.35 },
})
local THINKS = with(IN, { Look = { 7, 8, 0 } })
local Idle = clip(300, {
	{ 0, READY },
	{ 50, IN, "InOut" },
	{ 110, READY, "InOut" },
	{ 165, THINKS, "InOut" },
	{ 215, with(THINKS, { Look = { 8, -7, 0 } }), "InOut" },
	{ 245, READY, "InOut" },
	{ 300, READY, "InOut" },
}, { Looped = true, Face = "Calm" })

-- Even steps, hands behind his back, as between the tables of a tournament hall.
local Walk = Gait.new({
	Stride = 7.4,
	Reach = 0.85,
	Lift = 0.34,
	Lean = 1,
	Height = -0.06,
	Bounce = 0.05,
	Twist = 4,
	Sway = 1,
	Width = 0.8,
	Arms = { 10, 10, 8, 10 },
	Hands = {
		LeftHand = { -0.16, 2.78, 0.92, -1, 0.1, 0.6 },
		RightHand = { 0.2, 2.62, 0.96, 1, 0.1, 0.6 },
		LeftWrist = { 0, 0, 20 },
		RightWrist = { 0, 0, -20 },
	},
	Head = 0.4,
})
-- Runs upright, hands flat like somebody who has been told not to run in here.
local Sprint = Gait.new({
	Stride = 14,
	Reach = 1.35,
	Lift = 1.05,
	Lean = 10,
	Height = -0.12,
	Bounce = 0.1,
	Twist = 9,
	Sway = 1,
	Width = 0.7,
	Float = 0.3,
	Arms = { 52, 46, 8, 84 },
	Head = 0.6,
	Look = { -1, 0, 0 },
	Face = "Calm",
})

------------------------------------------------------------------------------------------------
-- In the air: the hands come apart a little, everything else stays as it was
------------------------------------------------------------------------------------------------

local RISES = {
	Root = { 2, -8, 0, 0, 0, 0 },
	Waist = { 3, 4, 0 },
	Look = { 2, 0, 0 },
	LeftArm = { 14, 0, -26, 30 },
	RightArm = { 14, 0, 26, 30 },
	LeftWrist = { 40, 0, 0 },
	RightWrist = { 40, 0, 0 },
	LeftLeg = { 34, 0, -2, -50, -26 },
	RightLeg = { 4, 0, 2, -26, -34 },
}
local Jump = clip(20, {
	{ 0, with(RISES, { LeftLeg = { 14, 0, -2, -20, -20 }, LeftArm = { 4, 0, -14, 20 }, RightArm = { 4, 0, 14, 20 } }) },
	{ 9, RISES, "Out" },
	{ 20, with(RISES, { LeftLeg = { 44, 0, -2, -64, -26 } }), "InOut" },
}, { Face = "Calm" })
local FALLS = with(RISES, {
	Root = { -4, -6, 0, 0, 0, 0 },
	Look = { -12, 0, 0 },
	LeftArm = { 20, 0, -48, 24 },
	RightArm = { 20, 0, 48, 24 },
	LeftLeg = { 22, 0, -3, -36, -8 },
	RightLeg = { -6, 0, 3, -30, -20 },
})
local Fall = clip(60, {
	{ 0, FALLS },
	{ 30, with(FALLS, { LeftArm = { 18, 0, -54, 22 }, RightArm = { 18, 0, 54, 22 } }), "InOut" },
	{ 60, FALLS, "InOut" },
}, { Looped = true, Face = "Calm" })
-- The second jump is a step up: there is a square under his foot, and he uses it like a stair.
local STEPS_UP = {
	Root = { 2, -10, 0, 0, -0.35, 0 },
	Waist = { 3, 4, 0 },
	Look = { 10, 0, 0 },
	LeftArm = { 6, 0, -16, 30 },
	RightArm = { 6, 0, 16, 30 },
	LeftWrist = { 30, 0, 0 },
	RightWrist = { 30, 0, 0 },
	LeftLeg = { 82, 0, -2, -84, 4 },
	RightLeg = { -10, 0, 2, -14, -30 },
}
local DoubleJump = clip(30, {
	{ 0, STEPS_UP },
	{ 5, with(STEPS_UP, { Root = { 0, -10, 0, 0, -0.5, 0 }, LeftLeg = { 92, 0, -2, -100, 8 } }), "Out" },
	{
		13,
		with(STEPS_UP, {
			Root = { 4, -10, 0, 0, 0.35, 0 },
			LeftLeg = { 2, 0, -2, -4, -44 },
			RightLeg = { 58, 0, 2, -74, -10 },
			LeftArm = { 24, 0, -30, 20 },
			RightArm = { 24, 0, 30, 20 },
		}),
		"In",
	},
	{ 30, FALLS, "InOut" },
}, { Face = "Calm" })

------------------------------------------------------------------------------------------------
-- Dashes: he slides like a piece somebody pushes, without a step
------------------------------------------------------------------------------------------------

local SLIDES = {
	Root = { -16, -20, 0, 0, -0.32, -0.3 },
	Waist = { 6, 8, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.25, 3.2, -1.5, -1, -0.2, 0.3 },
	RightHand = { 0.55, 2.7, 0.8, 1, 0.1, 0.6 },
	LeftWrist = { 50, 0, 0 },
	RightWrist = { 0, 0, -10 },
	LeftFoot = { -0.45, -1.05, 0, 0, 6 },
	RightFoot = { 0.45, 1.25, 0, -46, -16 },
}
local DashFront = clip(20, {
	{ 0, READY },
	{ 3, SLIDES, "Out" },
	{ 20, with(SLIDES, { Root = { -18, -20, 0, 0, -0.36, -0.4 } }), "InOut" },
}, { Face = "Calm" })
local ARRIVES = {
	Root = { -14, 30, 0, 0, -0.34, -0.7 },
	Waist = { -4, 16, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.3, 4.1, -2.5, 1, -0.3, 0.2 },
	LeftHand = { -0.9, 3.0, -0.5, -1, 0, 0.5 },
	RightWrist = { 74, 0, 0 },
	LeftWrist = { 0, 0, 10 },
	LeftFoot = { -0.45, 1.1, 0, -44, 14 },
	RightFoot = { 0.45, -1.3, 0, 0, -2 },
}
local DashStrike = clip(18, {
	{ 0, ARRIVES },
	{ 4, with(ARRIVES, { Root = { -16, 36, 0, 0, -0.38, -0.85 } }), "Out" },
	{ 18, READY, "InOut" },
}, { Contact = 0, Face = "Calm" })
local BACK = with(SLIDES, {
	Root = { 8, -14, 0, 0, -0.24, 0.3 },
	Waist = { -4, 6, 0 },
	LeftHand = { -0.3, 3.5, -1.5, -1, -0.3, 0.3 },
	RightHand = { 0.5, 3.1, -1.25, 1, -0.3, 0.3 },
	RightWrist = { 50, 0, 0 },
	LeftFoot = { -0.45, -1.1, 0.05, 20, 6 },
	RightFoot = { 0.5, 0.5, 0, -20, -18 },
})
local DashBack = clip(16, {
	{ 0, READY },
	{ 3, BACK, "Out" },
	{ 11, with(BACK, { Root = { 5, -12, 0, 0, -0.26, 0.2 } }), "InOut" },
	{ 16, READY, "InOut" },
}, { Face = "Calm" })
-- To the side the blow goes past his chest: the body turns, the feet stay together.
local ASIDE = {
	Root = { 0, 52, 8, 0, -0.26, 0 },
	Waist = { 4, 10, -4 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.7, 2.8, 0.75, -1, 0, 0.6 },
	RightHand = { 0.25, 3.1, -1.1, 1, -0.2, 0.3 },
	LeftWrist = { 0, 0, 10 },
	RightWrist = { 30, 0, -20 },
	LeftFoot = { -0.75, 0.2, 0, -16, 40 },
	RightFoot = { 0.35, -0.35, 0.05, -10, 30 },
}
local function aside(side)
	return clip(18, {
		{ 0, READY },
		{ 3, side, "Out" },
		{ 12, with(side, { Root = { 0, side.Root[2], side.Root[3] * 0.3, 0, -0.18, 0 } }), "InOut" },
		{ 18, READY, "InOut" },
	}, { Face = "Calm" })
end

------------------------------------------------------------------------------------------------
-- Guard: one palm out, at arm's length, the other hand behind his back
------------------------------------------------------------------------------------------------

local GUARDS = {
	Root = { -2, -24, 0, 0, -0.18, 0.05 },
	Waist = { 0, -8, 0 },
	Look = { -2, 0, 0 },
	RightHand = { 0.35, 4.05, -1.85, 1, -0.5, 0.2 },
	LeftHand = { -0.55, 2.7, 0.85, -1, 0.1, 0.5 },
	RightWrist = { 78, 0, 0 },
	LeftWrist = { 0, 0, 14 },
	LeftFoot = { -0.5, 0.75, 0, -14, 16 },
	RightFoot = { 0.5, -0.7, 0, 0, -6 },
}
local Block = clip(60, {
	{ 0, GUARDS },
	{ 30, with(GUARDS, { Root = { -1, -24, 0, 0, -0.16, 0.06 } }), "InOut" },
	{ 60, GUARDS, "InOut" },
}, { Looped = true, Face = "Calm" })
local BlockHit = clip(14, {
	{
		0,
		with(GUARDS, { Root = { 4, -26, 0, 0, -0.24, 0.32 }, RightHand = { 0.35, 4.1, -1.35, 1, -0.6, 0.2 } }),
	},
	{ 14, GUARDS, "Out" },
}, { Face = "Shut" })
-- Turns the wrist over, and what came is beside him.
local TURNS_IT = with(GUARDS, {
	Root = { -4, 18, 0, 0, -0.24, -0.15 },
	Waist = { 0, 14, 0 },
	RightHand = { -1.2, 3.7, -1.75, 1, -0.4, 0.2 },
	RightWrist = { 20, 0, -60 },
})
local Parry = clip(26, {
	{ 0, GUARDS },
	{ 4, TURNS_IT, "In" },
	{
		13,
		with(TURNS_IT, { Root = { -3, 22, 0, 0, -0.22, -0.12 }, RightHand = { -1.3, 3.2, -1.4, 1, -0.4, 0.2 } }),
		"Out",
	},
	{ 26, READY, "InOut" },
}, { Contact = 4, Faces = { { 0, "Shut" }, { 8, "Calm" } } })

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
	DashSide = aside(ASIDE),
	DashSideRight = aside(Posture.mirror(ASIDE)),
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
}
