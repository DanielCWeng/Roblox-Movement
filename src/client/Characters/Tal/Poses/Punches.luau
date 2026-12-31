--!nonstrict
--[[
	Tal's string: a flick as if a card left his sleeve, a snap of the cape, both hands open for the applause, and then once round himself with
	all of it. Contact frames are the shared ones (Config/Feel.M1).
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- Out of the left sleeve, with the back of the hand.
local FLICK = {
	Root = { -8, 24, 0, 0, -0.24, -0.6 },
	Waist = { 2, 14, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.5, 4.35, -2.65, 1, 0, 0.2 },
	LeftHand = { -0.75, 3.1, -0.6, -1, 0, 0.5 },
	RightWrist = { 10, 0, -40 },
	LeftWrist = { 0, 0, 20 },
	LeftFoot = { -0.45, 0.8, 0, -36, 14 },
	RightFoot = { 0.45, -1.2, 0, 0, -6 },
}
local FLICKED = with(
	READY,
	{ Root = { -4, 4, 0, 0, -0.14, -0.2 }, RightHand = { 1.3, 3.7, -1.5, 1, 0, 0.4 }, RightWrist = { 40, 0, -40 } }
)
local M1_1 = clip(24, {
	{ 0, READY },
	{
		6,
		with(READY, {
			Root = { -2, 46, 0, 0, -0.18, 0.05 },
			Waist = { -4, 26, 0 },
			RightHand = { -0.62, 3.5, -1.15, 1, 0.3, 0 },
			LeftHand = { -0.4, 3.0, -1.35, -1, 0, 0.3 },
			RightWrist = { 40, 0, 60 },
		}),
		"Out",
	},
	{ 11, FLICK, "In" },
	{
		14,
		with(FLICK, { Root = { -6, 14, 0, 0, -0.26, -0.7 }, RightHand = { 1.15, 4.6, -2.45, 1, 0, 0.2 } }),
		"Out",
	},
	{ 24, FLICKED, "InOut" },
}, { Contact = 11, Faces = { { 0, "Calm" }, { 9, "Smug" } } })

-- The edge of the cape in his left hand, snapped like a towel.
local SNAP = {
	Root = { -8, -30, 0, 0, -0.28, -0.62 },
	Waist = { 0, -20, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.35, 4.0, -2.7, -1, 0, 0.2 },
	RightHand = { 1.45, 3.3, 0.3, 1, 0, 0.6 },
	LeftWrist = { 0, 0, 40 },
	RightWrist = { 30, 0, 0 },
	LeftFoot = { -0.45, -1.25, 0, 0, 6 },
	RightFoot = { 0.5, 0.9, 0, -40, -16 },
}
local SNAPPED = with(READY, {
	Root = { -4, -26, 0, 0, -0.18, -0.3 },
	LeftHand = { -1.6, 3.8, -0.9, -1, 0, 0.4 },
	RightHand = { 1.4, 3.0, 0, 1, 0, 0.6 },
})
local M1_2 = clip(24, {
	{ 0, FLICKED },
	{
		6,
		with(READY, {
			Root = { 0, 34, 0, 0, -0.2, 0 },
			Waist = { 0, 24, 0 },
			LeftHand = { 0.9, 3.2, -1.05, -1, 0.2, 0 },
			LeftWrist = { 0, 0, 70 },
			LeftFoot = { -0.45, -0.3, 0.3, -10, 6 },
		}),
		"Out",
	},
	{ 11, SNAP, "In" },
	{
		14,
		with(SNAP, { Root = { -5, -42, 0, 0, -0.3, -0.72 }, LeftHand = { -1.5, 4.15, -2.1, -1, 0, 0.3 } }),
		"Out",
	},
	{ 24, SNAPPED, "InOut" },
}, { Contact = 11, Faces = { { 0, "Smug" }, { 12, "Calm" } } })

-- And for my next: two palms, from the chest.
local TADA = {
	Root = { -14, 0, 0, 0, -0.36, -0.8 },
	Waist = { 6, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.55, 3.95, -2.55, -1, -0.2, 0.3 },
	RightHand = { 0.55, 3.95, -2.55, 1, -0.2, 0.3 },
	LeftWrist = { 86, 0, 0 },
	RightWrist = { 86, 0, 0 },
	LeftFoot = { -0.5, 1.0, 0, -46, 12 },
	RightFoot = { 0.5, -1.4, 0, 0, -6 },
}
local OPEN = with(READY, {
	Root = { 4, 0, 0, 0, -0.14, -0.3 },
	Waist = { 8, 0, 0 },
	LeftHand = { -1.95, 3.9, -0.7, -1, 0, 0.4 },
	RightHand = { 1.95, 3.9, -0.7, 1, 0, 0.4 },
	LeftWrist = { 60, 0, 0 },
	RightWrist = { 60, 0, 0 },
})
local M1_3 = clip(27, {
	{ 0, SNAPPED },
	{
		7,
		with(READY, {
			Root = { 6, 0, 0, 0, -0.3, 0.12 },
			Waist = { -10, 0, 0 },
			LeftHand = { 0.2, 3.7, -0.75, -1, 0.1, 0.3 },
			RightHand = { -0.2, 3.5, -0.8, 1, 0.1, 0.3 },
			LeftWrist = { 0, 0, 40 },
			RightWrist = { 0, 0, -40 },
			RightFoot = { 0.5, -0.4, 0.35, 10, -6 },
		}),
		"Out",
	},
	{ 12, TADA, "In" },
	{
		16,
		with(TADA, { LeftHand = { -1.6, 4.3, -1.9, -1, 0, 0.3 }, RightHand = { 1.6, 4.3, -1.9, 1, 0, 0.3 } }),
		"Out",
	},
	{ 27, OPEN, "InOut" },
}, { Contact = 12, Faces = { { 0, "Calm" }, { 10, "Grin" } } })

-- Once round, arms out, the hem at the height of their chin.
local ROUND = {
	Root = { -4, 20, 0, 0, -0.2, -0.75 },
	Waist = { 4, 14, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.95, 4.2, -0.4, -1, 0, 0.3 },
	RightHand = { 0.75, 4.3, -2.65, 1, 0, 0.3 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, -20 },
	LeftFoot = { -0.45, 0.95, 0, -44, 16 },
	RightFoot = { 0.4, -1.3, 0, 0, -6 },
}
local M1_4 = clip(43, {
	{ 0, OPEN },
	{
		7,
		with(READY, {
			Root = { -8, 70, 0, 0, -0.42, 0.12 },
			Waist = { -4, 30, 0 },
			Look = { 0, 0, 0 },
			LeftHand = { 0.35, 3.3, -1.3, -1, 0, 0.2 },
			RightHand = { -0.55, 3.0, -1.1, 1, 0, 0.2 },
			LeftFoot = { -0.4, 0.2, 0, -20, 20 },
			RightFoot = { 0.4, -0.2, 0, -10, -10 },
		}),
		"Out",
	},
	{ 15, with(ROUND, { Spin = { -360 } }), "In" },
	{ 21, with(ROUND, { Root = { 2, -34, 0, 0, -0.2, -0.8 }, RightHand = { 2.0, 4.0, -1.0, 1, 0, 0.3 } }), "Out" },
	{ 43, READY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Grin" }, { 9, "Fierce" }, { 20, "Smug" }, { 36, "Calm" } } })

-- Levitation: the palm goes up, and so do they.
local RISE = {
	Root = { 8, 18, 0, 0, 0.2, -0.45 },
	Waist = { 12, 12, 0 },
	Look = { 16, 0, 0 },
	RightHand = { 0.5, 6.3, -1.3, 1, -0.2, 0.1 },
	LeftHand = { -1.6, 3.2, 0.3, -1, 0, 0.5 },
	RightWrist = { 90, 0, 0 },
	LeftWrist = { 0, 0, 0 },
	LeftLeg = { -4, 0, -2, -14, -40 },
	RightLeg = { 54, 0, 2, -80, -20 },
}
local M1_Uppercut = clip(42, {
	{ 0, OPEN },
	{
		9,
		with(READY, {
			Root = { -26, -18, 0, 0, -0.8, -0.1 },
			Waist = { -12, -14, 0 },
			Look = { 10, 0, 0 },
			RightHand = { 0.8, 1.5, -0.9, 1, 0.1, 0.4 },
			RightWrist = { 90, 0, 0 },
			LeftHand = { -1.0, 2.6, -0.6, -1, 0, 0.5 },
			LeftFoot = { -0.5, -0.7, 0, 0, 8 },
			RightFoot = { 0.55, 0.6, 0, -26, -12 },
		}),
		"Out",
	},
	{ 15, RISE, "In" },
	{ 25, with(RISE, { Root = { 10, 24, 0, 0, 0.35, -0.4 } }), "Out" },
	{ 42, READY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Calm" }, { 12, "Shout" }, { 28, "Smug" } } })

-- The cloth goes over the table: both hands and the whole cape from above.
local COVERS = {
	Root = { -38, 0, 0, 0, 0.05, -0.3 },
	Waist = { -26, 0, 0 },
	Look = { -14, 0, 0 },
	LeftArm = { 70, 0, -14, 10 },
	RightArm = { 70, 0, 14, 10 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftLeg = { 46, 0, -4, -84, -30 },
	RightLeg = { 20, 0, 4, -76, -40 },
}
local M1_Downslam = clip(42, {
	{
		0,
		with(COVERS, {
			Root = { 4, 0, 0, 0, 0.1, 0 },
			Waist = { 4, 0, 0 },
			LeftArm = { 60, 0, -40, 40 },
			RightArm = { 60, 0, 40, 40 },
		}),
	},
	{
		9,
		with(COVERS, {
			Root = { 14, 0, 0, 0, 0.35, 0 },
			Waist = { 18, 0, 0 },
			LeftArm = { 168, 0, -36, 14 },
			RightArm = { 168, 0, 36, 14 },
			Look = { -10, 0, 0 },
		}),
		"Out",
	},
	{ 15, COVERS, "In" },
	{ 20, with(COVERS, { Root = { -44, 0, 0, 0, -0.2, -0.3 } }), "Out" },
	{
		29,
		with(READY, {
			Root = { -26, 0, 0, 0, -0.85, 0 },
			LeftHand = { -1.1, 1.5, -1.4, -1, 0, 0.3 },
			RightHand = { 1.1, 1.5, -1.4, 1, 0, 0.3 },
			LeftFoot = { -0.55, -0.7, 0, 0, 8 },
			RightFoot = { 0.6, 0.7, 0, -34, -12 },
		}),
		"InOut",
	},
	{ 42, READY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Calm" }, { 9, "Shout" }, { 28, "Smug" } } })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
