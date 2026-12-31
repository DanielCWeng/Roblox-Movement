--!nonstrict
--[[
	Gukesh's string: an open hand set down where a piece would go. Left, right, both, and then one that takes its time. The hands
	come out of the fold and go back into it. Contact frames are the startups in shared/Characters/Gukesh.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- The left palm, straight ahead: hips, chest, hand.
local LEFT_OUT = {
	Root = { -10, -30, 0, 0, -0.22, -0.45 },
	Waist = { -4, -22, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.1, 4.0, -2.55, -1, -0.4, 0.2 },
	RightHand = { 0.55, 3.0, -0.75, 1, -0.2, 0.4 },
	LeftWrist = { 76, 0, 0 },
	RightWrist = { 0, 0, -20 },
	LeftFoot = { -0.45, -1.15, 0, 0, 6 },
	RightFoot = { 0.5, 0.85, 0, -38, -16 },
}
local M1_1 = clip(25, {
	{ 0, READY },
	{
		6,
		with(READY, {
			Root = { 2, 22, 0, 0, -0.14, 0.14 },
			Waist = { 2, 22, 0 },
			LeftHand = { -0.95, 3.5, -0.35, -1, 0.2, 0.7 },
			LeftWrist = { 50, 0, 0 },
		}),
		"Out",
	},
	{ 11, LEFT_OUT, "In" },
	{ 14, with(LEFT_OUT, { Root = { -12, -34, 0, 0, -0.24, -0.55 } }), "Out" },
	{
		25,
		with(READY, { Root = { -4, -20, 0, 0, -0.14, -0.2 }, LeftHand = { -0.4, 3.2, -1.35, -1, -0.2, 0.3 } }),
		"InOut",
	},
}, { Contact = 11, Face = "Calm" })

-- Two fingers of the right, from above: a piece put down on their chest.
local RIGHT_DOWN = {
	Root = { -14, 32, 0, 0, -0.28, -0.6 },
	Waist = { -8, 22, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.12, 3.85, -2.6, 1, 0.3, 0.1 },
	LeftHand = { -0.6, 2.9, -0.6, -1, -0.1, 0.5 },
	RightWrist = { -34, 0, 0 },
	LeftWrist = { 0, 0, 20 },
	LeftFoot = { -0.5, 0.75, 0, -36, 16 },
	RightFoot = { 0.45, -1.2, 0, 0, -6 },
}
local M1_2 = clip(25, {
	{ 0, with(READY, { Root = { -4, -20, 0, 0, -0.14, -0.2 }, LeftHand = { -0.4, 3.2, -1.35, -1, -0.2, 0.3 } }) },
	{
		6,
		with(READY, {
			Root = { 4, -26, 0, 0, -0.1, 0.05 },
			Waist = { 6, -24, 0 },
			RightHand = { 0.95, 5.1, -0.75, 1, 0.1, 0.3 },
			RightWrist = { 10, 0, 0 },
			RightFoot = { 0.5, -0.3, 0.3, -10, -8 },
		}),
		"Out",
	},
	{ 11, RIGHT_DOWN, "In" },
	{
		14,
		with(RIGHT_DOWN, { Root = { -17, 36, 0, 0, -0.34, -0.7 }, RightHand = { 0.12, 3.5, -2.65, 1, 0.3, 0.1 } }),
		"Out",
	},
	{
		25,
		with(READY, { Root = { -6, 16, 0, 0, -0.2, -0.35 }, RightHand = { 0.5, 3.2, -1.5, 1, -0.2, 0.3 } }),
		"InOut",
	},
}, { Contact = 11, Face = "Calm" })

-- Both palms, low, and up into them. The step is the blow.
local BOTH = {
	Root = { -16, 0, 0, 0, -0.44, -0.75 },
	Waist = { -2, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.42, 3.55, -2.5, -1, -0.5, 0.2 },
	RightHand = { 0.42, 3.8, -2.5, 1, -0.5, 0.2 },
	LeftWrist = { 80, 0, 0 },
	RightWrist = { 80, 0, 0 },
	LeftFoot = { -0.5, -1.45, 0, 0, 6 },
	RightFoot = { 0.5, 0.95, 0, -48, -10 },
}
local M1_3 = clip(28, {
	{ 0, with(READY, { Root = { -6, 16, 0, 0, -0.2, -0.35 }, RightHand = { 0.5, 3.2, -1.5, 1, -0.2, 0.3 } }) },
	{
		7,
		with(READY, {
			Root = { 4, 0, 0, 0, -0.42, 0.1 },
			Waist = { -10, 0, 0 },
			LeftHand = { -0.8, 2.4, -0.5, -1, 0.1, 0.6 },
			RightHand = { 0.8, 2.5, -0.5, 1, 0.1, 0.6 },
			LeftWrist = { 60, 0, 0 },
			RightWrist = { 60, 0, 0 },
			LeftFoot = { -0.5, -0.5, 0.3, 10, 6 },
		}),
		"Out",
	},
	{ 12, BOTH, "In" },
	{
		15,
		with(
			BOTH,
			{ Root = { -18, 0, 0, 0, -0.4, -0.85 }, LeftHand = { -0.4, 3.85, -2.6 }, RightHand = { 0.4, 4.1, -2.6 } }
		),
		"Out",
	},
	{ 28, with(READY, { Root = { -6, 0, 0, 0, -0.16, -0.3 } }), "InOut" },
}, { Contact = 12, Face = "Calm" })

-- The hand is drawn back behind the ear, waits, and then the whole of him is behind it.
local FAR_OUT = {
	Root = { -20, 48, 0, 0, -0.42, -0.95 },
	Waist = { -8, 30, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.05, 4.05, -3.0, 1, -0.2, 0.2 },
	LeftHand = { -0.7, 2.75, 0.75, -1, 0.1, 0.6 },
	RightWrist = { 80, 0, 0 },
	LeftWrist = { 0, 0, 14 },
	LeftFoot = { -0.5, 1.25, 0, -52, 16 },
	RightFoot = { 0.45, -1.55, 0, 0, -4 },
}
local M1_4 = clip(46, {
	{ 0, with(READY, { Root = { -6, 0, 0, 0, -0.16, -0.3 } }) },
	{
		9,
		with(READY, {
			Root = { 8, -46, 0, 0, -0.26, 0.3 },
			Waist = { 6, -34, 0 },
			Look = { 0, 0, 0 },
			RightHand = { 1.35, 4.7, 0.35, 1, 0.1, 0.5 },
			LeftHand = { -0.1, 3.7, -1.6, -1, -0.3, 0.3 },
			RightWrist = { 70, 0, 0 },
			LeftWrist = { 40, 0, 0 },
			RightFoot = { 0.5, 0.7, 0, -20, -20 },
		}),
		"Out",
	},
	{
		11,
		with(READY, {
			Root = { 9, -48, 0, 0, -0.28, 0.34 },
			Waist = { 6, -36, 0 },
			Look = { 0, 0, 0 },
			RightHand = { 1.4, 4.72, 0.4, 1, 0.1, 0.5 },
			LeftHand = { -0.1, 3.7, -1.6, -1, -0.3, 0.3 },
			RightWrist = { 70, 0, 0 },
			LeftWrist = { 40, 0, 0 },
			RightFoot = { 0.5, 0.7, 0, -20, -20 },
		}),
		"Linear",
	},
	{ 15, FAR_OUT, "In" },
	{ 21, with(FAR_OUT, { Root = { -22, 54, 0, 0, -0.46, -1.05 } }), "Out" },
	{ 46, READY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Calm" }, { 7, "Fierce" }, { 26, "Calm" } } })

-- From under their chin, two fingers: up you go.
local LIFTS = {
	Root = { 6, 24, 0, 0, 0.2, -0.45 },
	Waist = { 10, 18, 0 },
	Look = { 14, 0, 0 },
	RightHand = { 0.3, 6.2, -1.2, 1, -0.3, 0 },
	LeftHand = { -0.6, 2.8, 0.8, -1, 0.1, 0.6 },
	RightWrist = { 40, 0, 0 },
	LeftWrist = { 0, 0, 14 },
	LeftLeg = { -4, 0, -2, -14, -40 },
	RightLeg = { 48, 0, 2, -66, -20 },
}
local M1_Uppercut = clip(42, {
	{ 0, with(READY, { Root = { -6, 0, 0, 0, -0.16, -0.3 } }) },
	{
		9,
		with(READY, {
			Root = { -22, -24, 0, 0, -0.8, -0.1 },
			Waist = { -12, -18, 0 },
			Look = { 10, 0, 0 },
			RightHand = { 0.9, 1.6, -0.4, 1, 0.2, 0.4 },
			RightWrist = { 50, 0, 0 },
			LeftFoot = { -0.5, -0.7, 0, 0, 8 },
			RightFoot = { 0.55, 0.6, 0, -26, -12 },
		}),
		"Out",
	},
	{ 15, LIFTS, "In" },
	{ 25, with(LIFTS, { Root = { 8, 30, 0, 0, 0.35, -0.4 } }), "Out" },
	{ 42, READY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Calm" }, { 9, "Fierce" }, { 28, "Calm" } } })

-- A flat hand from above, as on a clock.
local PRESSES = {
	Root = { -34, 12, 0, 0, 0.1, -0.3 },
	Waist = { -24, 10, 0 },
	Look = { -14, 0, 0 },
	RightArm = { 66, 0, 6, 8 },
	LeftArm = { -20, 0, -20, 40 },
	RightWrist = { 60, 0, 0 },
	LeftWrist = { 0, 0, 0 },
	LeftLeg = { 40, 0, -4, -64, -30 },
	RightLeg = { -6, 0, 4, -44, -40 },
}
local M1_Downslam = clip(42, {
	{ 0, with(PRESSES, { Root = { 2, 0, 0, 0, 0.1, 0 }, Waist = { 4, 0, 0 }, RightArm = { 60, 0, 20, 60 } }) },
	{
		9,
		with(PRESSES, {
			Root = { 12, -20, 0, 0, 0.35, 0 },
			Waist = { 16, -12, 0 },
			RightArm = { 176, 0, 10, 30 },
			Look = { -10, 0, 0 },
		}),
		"Out",
	},
	{ 15, PRESSES, "In" },
	{ 20, with(PRESSES, { Root = { -40, 14, 0, 0, -0.2, -0.3 } }), "Out" },
	{
		29,
		with(READY, {
			Root = { -20, 10, 0, 0, -0.7, 0 },
			RightHand = { 0.6, 1.9, -1.7, 1, 0, 0.3 },
			RightWrist = { 50, 0, 0 },
			LeftFoot = { -0.55, -0.7, 0, 0, 8 },
			RightFoot = { 0.6, 0.7, 0, -34, -12 },
		}),
		"InOut",
	},
	{ 42, READY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Calm" }, { 9, "Fierce" }, { 28, "Calm" } } })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
