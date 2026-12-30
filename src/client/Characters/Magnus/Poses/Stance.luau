--!nonstrict
-- Magnus standing, walking, dashing, blocking, and his string: one hand, no hurry. docs/v3/characters/magnus.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local Slouch = require("./Slouch")

local clip, with = Clip.new, Posture.with
local SLOUCH, POCKETS, pocketed = Slouch.Slouch, Slouch.Pockets, Slouch.pocketed

-- Looks away, turns the king over, breathes out, looks at his watch.
local BREATH = with(SLOUCH, { Root = { 4, 16, -3, 0.12, -0.16, 0.08 }, Waist = { -11, -6, -7 } })
local AWAY = with(SLOUCH, { Look = { 6, -48, 4 }, Waist = { -8, -16, -7 } })
local WATCH = with(SLOUCH, {
	Root = { 2, 10, -2, 0.1, -0.1, 0.05 },
	Waist = { -8, 0, -4 },
	Look = { -26, 22, 6 },
	LeftHand = { -0.32, 3.5, -1.35, -1, -0.5, 0.2 },
	LeftWrist = { 0, 0, 0 },
	RightHand = { 1.3, 2.9, -0.7, 1, -0.4, 0.5 },
})
local Idle = clip(480, {
	{ 0, SLOUCH, "Spline" },
	{ 40, with(BREATH, { RightWrist = { 0, 70, 20 } }), "Spline" },
	{ 80, with(SLOUCH, { RightWrist = { 0, 180, 0 } }), "Spline" },
	{ 120, with(BREATH, { RightWrist = { 0, 180, 0 } }), "Spline" },
	{ 150, with(AWAY, { RightWrist = { 0, 180, 0 } }), "InOut" },
	{ 215, with(AWAY, { Waist = { -10, -16, -7 }, RightWrist = { 0, 180, 0 } }), "Spline" },
	{ 245, with(SLOUCH, { RightWrist = { 0, 270, 20 } }), "InOut" },
	{ 285, with(BREATH, { RightWrist = { 0, 360, 0 } }), "Spline" },
	{ 330, with(WATCH, { RightWrist = { 0, 360, 0 } }), "InOut" },
	{ 385, with(WATCH, { Look = { -27, 24, 6 }, RightWrist = { 0, 360, 0 } }), "Spline" },
	{ 415, with(SLOUCH, { Look = { 10, 8, 4 }, RightWrist = { 0, 360, 0 } }), "InOut" },
	{ 480, with(SLOUCH, { RightWrist = { 0, 360, 0 } }), "Spline" },
}, {
	Looped = true,
	Faces = { { 0, "Calm" }, { 150, "Smug" }, { 250, "Calm" }, { 330, "Smug" }, { 400, "Shut" }, { 425, "Calm" } },
})

local Walk = Gait.new({
	Stride = 9.5,
	Reach = 1.05,
	Lift = 0.34,
	Lean = -5,
	Height = -0.06,
	Bounce = 0.08,
	Twist = 7,
	Sway = 6,
	Width = 1.15,
	Arms = { 0, 0, 0, 0 },
	Hands = POCKETS,
	Head = 2,
	Look = { 3, 0, 5 },
})
local Sprint = Gait.new({
	Stride = 17,
	Reach = 1.5,
	Lift = 0.85,
	Lean = 13,
	Height = -0.16,
	Bounce = 0.2,
	Twist = 14,
	Sway = 5,
	Width = 1.15,
	Float = 0.24,
	Arms = { 42, 46, 14, 64 },
	Hands = { LeftHand = POCKETS.LeftHand, LeftWrist = POCKETS.LeftWrist },
	Head = 2,
	Look = { -3, 0, 6 },
	Face = "Fierce",
})

-- Two huge steps, then a shoulder; the hands never leave the pockets for it.
local SHOULDER = with(pocketed({ -20, 62, 4, 0, -0.55, -0.6 }), {
	Root = { -20, 62, 4, 0, -0.55, -0.6 },
	Waist = { -8, 12, 0 },
	Look = { 4, 0, 4 },
	LeftFoot = { -0.5, 1.7, 0.1, -50, 6 },
	RightFoot = { 0.55, -1.25, 0.1, 10, 0 },
})
local DashFront = clip(20, {
	{ 0, SLOUCH },
	{
		5,
		with(POCKETS, {
			Root = { -14, 18, 0, 0, -0.45, -0.4 },
			Waist = { -6, 0, 0 },
			LeftFoot = { -0.5, -1.7, 0.35, 16, 0 },
			RightFoot = { 0.55, 1.3, 0.1, -50, 0 },
		}),
		"Out",
	},
	{ 13, SHOULDER, "InOut" },
	{ 20, with(SHOULDER, { Root = { -24, 72, 6, 0, -0.6, -0.8 } }), "Out" },
}, { Face = "Calm" })
local DashStrike = clip(18, {
	{ 0, with(SHOULDER, { Root = { -20, 78, 8, 0, -0.5, -1.0 } }) },
	{ 4, with(SHOULDER, { Root = { -26, 88, 10, 0, -0.55, -1.25 }, Waist = { -12, 10, 0 } }), "Out" },
	{ 18, SLOUCH, "InOut" },
}, { Contact = 0, Face = "Calm" })
-- After you.
local LETS_PASS = {
	Root = { 8, -34, 0, 0, -0.18, 0.4 },
	Waist = { -4, -12, 0 },
	Look = { -4, 14, 6 },
	LeftHand = POCKETS.LeftHand,
	LeftWrist = POCKETS.LeftWrist,
	RightHand = { 1.7, 3.1, -0.9, 0.6, -0.5, 0.6 },
	RightWrist = { 50, -60, 0 },
	LeftFoot = { -0.55, -0.9, 0, 14, 10 },
	RightFoot = { 0.6, 0.7, 0, 0, -30 },
}
local DashBack = clip(16, {
	{ 0, SLOUCH },
	{ 4, LETS_PASS, "Out" },
	{ 11, with(LETS_PASS, { Root = { 5, -38, 0, 0, -0.14, 0.2 } }), "InOut" },
	{ 16, SLOUCH, "InOut" },
}, { Face = "Smug" })
-- Leans, and is elsewhere. Written for a dash to the right; the Animator mirrors it for the left.
local LEANS = with(POCKETS, {
	Root = { 0, 6, -30, 0.35, -0.3, 0 },
	Waist = { -2, 0, -12 },
	Look = { 0, 0, -12 },
	LeftFoot = { -0.9, 0, 0.1, 0, 8 },
	RightFoot = { 0.85, 0, 0.1, 0, -8 },
})
local DashSide = clip(14, {
	{ 0, SLOUCH },
	{ 3, LEANS, "Out" },
	{ 9, with(LEANS, { Root = { 0, 6, -18, 0.2, -0.22, 0 } }), "InOut" },
	{ 14, SLOUCH, "InOut" },
}, { Face = "Calm" })

-- The free forearm is up; he looks at his nails.
local NAILS = {
	Root = { 2, 26, -2, 0.08, -0.14, 0.12 },
	Waist = { -4, -4, -4 },
	Look = { -12, -4, -6 },
	LeftHand = POCKETS.LeftHand,
	LeftWrist = POCKETS.LeftWrist,
	RightHand = { 0.12, 4.25, -1.55, 1, -0.7, -0.1 },
	RightWrist = { 24, 30, 0 },
	LeftFoot = { -0.7, 0.55, 0, 0, 26 },
	RightFoot = { 0.6, -0.55, 0, 0, -6 },
}
local Block = clip(90, {
	{ 0, NAILS, "Spline" },
	{ 45, with(NAILS, { Root = { 2, 26, -2, 0.08, -0.19, 0.12 }, RightWrist = { 24, 54, 0 } }), "Spline" },
}, { Looped = true, Face = "Calm" })
local BlockHit = clip(14, {
	{ 0, with(NAILS, { Root = { 6, 26, -2, 0.08, -0.2, 0.34 }, RightHand = { 0.12, 4.2, -1.2, 1, -0.7, -0.1 } }) },
	{ 14, NAILS, "Out" },
}, { Face = "Calm" })
-- Caught between two fingers, at arm's length.
local CATCHES = with(NAILS, {
	Root = { 4, 34, 0, 0.05, -0.12, 0.1 },
	Waist = { 0, 10, 0 },
	Look = { 2, -6, 8 },
	RightHand = { 0.1, 4.5, -2.35, 1, -0.6, 0 },
	RightWrist = { 10, 0, 0 },
})
local Parry = clip(28, {
	{ 0, NAILS },
	{ 3, CATCHES, "Out" },
	{ 14, with(CATCHES, { RightWrist = { 10, 26, 0 } }), "InOut" },
	{ 28, SLOUCH, "InOut" },
}, { Face = "Smug" })

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashBack = DashBack,
	DashSide = DashSide,
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
}
