--!nonstrict
-- Anna on her own two feet: standing, walking, dashing, blocking. docs/v3/characters/anna.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- Standing: she bounces a little, the bell swings with it, and now and then she looks whether the cow is all right
------------------------------------------------------------------------------------------------

local UP = with(READY, {
	Root = { -3, -22, 0, 0, -0.09, 0 },
	LeftHand = { -0.92, 3.6, -1.36, -0.8, -0.7, 0.3 },
	RightHand = { 1.42, 2.95, 0.34, 0.6, 0.1, 1 },
	RightWrist = { -26, 0, 0 },
})
local DOWN = with(READY, { Root = { -6, -22, 0, 0, -0.24, 0 }, RightWrist = { 16, 0, 0 } })
local TO_THE_COW = { Look = { -2, 62, 0 } }
local Idle = clip(224, {
	{ 0, DOWN },
	{ 22, UP, "InOut" },
	{ 44, DOWN, "InOut" },
	{ 66, UP, "InOut" },
	{ 88, DOWN, "InOut" },
	{ 104, with(UP, TO_THE_COW), "InOut" },
	{ 128, with(DOWN, TO_THE_COW), "InOut" },
	-- "Right?"
	{ 138, with(UP, { Look = { -10, 62, 0 } }), "InOut" },
	{ 146, with(UP, { Look = { 4, 62, 0 } }), "InOut" },
	{ 166, DOWN, "InOut" },
	{ 188, UP, "InOut" },
	{ 224, DOWN, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 100, "Grin" }, { 160, "Calm" } } })

-- A walk with a skip in it: she comes up on her toes at every step.
local Walk = Gait.new({
	Stride = 8.4,
	Reach = 0.96,
	Lift = 0.6,
	Lean = 4,
	Height = -0.06,
	Bounce = 0.16,
	Twist = 10,
	Sway = 3,
	Width = 0.8,
	Arms = { 34, 34, 11, 24 },
	Head = 3,
	Look = { 2, 0, 0 },
})
-- Late for something nice.
local Sprint = Gait.new({
	Stride = 15,
	Reach = 1.35,
	Lift = 1.3,
	Lean = 24,
	Height = -0.16,
	Bounce = 0.24,
	Twist = 16,
	Sway = 3,
	Width = 0.8,
	Float = 0.34,
	Arms = { 66, 52, 14, 58 },
	Head = 2,
	Look = { 2, 0, 0 },
	Face = "Grin",
})

------------------------------------------------------------------------------------------------
-- Dashes
------------------------------------------------------------------------------------------------

-- The bell pulls her: it flies ahead and she runs after it.
local PULLED = {
	Root = { -42, 18, 0, 0, -0.45, -0.5 },
	Waist = { -4, 14, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.5, 4.0, -2.5, 1, 0, 0.2 },
	LeftHand = { -1.6, 3.1, 0.9, -1, 0.4, 0 },
	RightWrist = { 8, 0, 0 },
	LeftWrist = { -30, 0, 0 },
	LeftFoot = { -0.4, 2.0, 0.5, -72, 0 },
	RightFoot = { 0.4, -1.0, 0.3, 14, 0 },
}
local DashFront = clip(20, {
	{ 0, with(READY, { RightHand = { 1.5, 2.9, 0.9, 0.6, 0.1, 1 } }) },
	{ 4, PULLED, "Out" },
	{ 20, with(PULLED, { Root = { -46, 18, 0, 0, -0.52, -0.6 } }), "InOut" },
}, { Face = "Grin" })
local ARRIVES = {
	Root = { -20, 48, 0, 0, -0.45, -0.85 },
	Waist = { -4, 24, 0 },
	Look = { 0, 0, 0 },
	RightHand = { -0.1, 4.0, -2.8, 1, 0, 0.2 },
	LeftHand = { -1.6, 3.0, 0.4, -1, 0.2, 0.4 },
	RightWrist = { 12, 0, 0 },
	LeftFoot = { -0.5, 1.3, 0, -52, 14 },
	RightFoot = { 0.5, -1.4, 0, 0, 2 },
}
local DashStrike = clip(18, {
	{ 0, ARRIVES },
	{ 4, with(ARRIVES, { Root = { -22, 60, 0, 0, -0.5, -0.95 }, RightHand = { -0.9, 4.2, -2.3, 1, 0, 0.2 } }), "Out" },
	{ 18, READY, "InOut" },
}, { Contact = 0, Face = "Shout" })
-- Both hands up: no, no, after you.
local BACK = {
	Root = { 14, -8, 0, 0, -0.34, 0.4 },
	Waist = { -10, -4, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -1.0, 4.4, -1.35, -1, -0.6, 0.2 },
	RightHand = { 1.15, 4.1, -1.3, 1, -0.6, 0.2 },
	LeftWrist = { 58, 0, 0 },
	RightWrist = { -96, 0, 0 },
	LeftFoot = { -0.5, -1.4, 0.1, 24, 4 },
	RightFoot = { 0.55, 0.3, 0, -30, -20 },
}
local DashBack = clip(16, {
	{ 0, READY },
	{ 3, BACK, "Out" },
	{ 11, with(BACK, { Root = { 8, -8, 0, 0, -0.36, 0.25 } }), "InOut" },
	{ 16, READY, "InOut" },
}, { Face = "Shock" })
-- A folk dance step: once round, the bell flying out.
local DANCES = {
	Root = { -6, 0, 14, -0.3, -0.35, 0 },
	Waist = { 2, 0, -8 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.5, 5.1, -0.5, -1, -0.3, 0.3 },
	RightHand = { 2.0, 3.7, -0.3, 1, -0.4, 0.2 },
	LeftWrist = { 30, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.95, -0.2, 0, 0, 14 },
	RightFoot = { 0.4, 0.3, 0.6, -56, 0 },
}
local function dance(side, round: number)
	return clip(18, {
		{ 0, READY },
		{ 3, side, "Out" },
		{ 13, with(side, { Root = { -4, 0, side.Root[3] * 0.4, 0, -0.22, 0 }, Spin = { round } }), "InOut" },
		{ 18, READY, "InOut" },
	}, { Face = "Grin" })
end
local DashSide, DashSideRight = dance(DANCES, 360), dance(Posture.mirror(DANCES), -360)

------------------------------------------------------------------------------------------------
-- Guard: she hides behind the bell. It is big enough
------------------------------------------------------------------------------------------------

local GUARDS = {
	Root = { -8, 0, 0, 0, -0.42, 0.1 },
	Waist = { -8, 0, 0 },
	Look = { -8, 0, 0 },
	RightHand = { 0.12, 5.05, -1.15, 1, 0.3, 0.1 },
	LeftHand = { -0.4, 3.9, -1.55, -1, -0.5, 0.1 },
	RightWrist = { -116, 0, 0 },
	LeftWrist = { 60, 0, 0 },
	LeftFoot = { -0.55, -0.7, 0, 0, 10 },
	RightFoot = { 0.6, 0.8, 0, -24, -24 },
}
local Block = clip(48, {
	{ 0, GUARDS },
	{ 24, with(GUARDS, { Root = { -9, 0, 0, 0, -0.46, 0.08 } }), "InOut" },
	{ 48, GUARDS, "InOut" },
}, { Looped = true, Face = "Calm" })
local BlockHit = clip(14, {
	{ 0, with(GUARDS, { Root = { 6, 0, 0, 0, -0.5, 0.42 }, Look = { -14, 0, 0 } }) },
	{ 5, with(GUARDS, { Root = { -2, 0, 5, 0, -0.5, 0.2 } }), "InOut" },
	{ 14, GUARDS, "Out" },
}, { Face = "Shut" })
-- The bell goes up and the blow with it.
local Parry = clip(26, {
	{ 0, GUARDS },
	{
		4,
		with(GUARDS, {
			Root = { 2, -10, 0, 0, -0.2, -0.2 },
			Waist = { 6, -10, 0 },
			Look = { 4, 0, 0 },
			RightHand = { 1.0, 6.1, -0.9, 1, 0, 0.1 },
			RightWrist = { -20, 0, 0 },
			LeftHand = { -1.3, 3.6, -1.1, -1, -0.5, 0.1 },
		}),
		"In",
	},
	{
		13,
		with(GUARDS, {
			Root = { 0, -14, 0, 0, -0.2, -0.1 },
			Waist = { 6, -10, 0 },
			Look = { 2, 0, 0 },
			RightHand = { 1.5, 5.6, -0.5, 1, 0, 0.1 },
			RightWrist = { 24, 0, 0 },
			LeftHand = { -1.2, 3.4, -1.1, -1, -0.5, 0.1 },
		}),
		"Out",
	},
	{ 26, READY, "InOut" },
}, { Contact = 4, Face = "Grin" })

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashBack = DashBack,
	DashSide = DashSide,
	DashSideRight = DashSideRight,
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
}
