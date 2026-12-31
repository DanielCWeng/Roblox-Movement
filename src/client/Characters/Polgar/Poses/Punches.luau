--!nonstrict
--[[
	Polgar's string: left across, right across, both down the middle, and once round herself. Every cut is a step, and the
	next one starts where the last one ended. Contact frames are the startups in shared/Characters/Polgar.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- From her right hip up to the left: the front blade does the work, the body follows it.
local ACROSS_LEFT = {
	Root = { -18, 34, 0, 0, -0.36, -0.55 },
	Waist = { -4, 26, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.75, 4.25, -1.55, -1, 0, 0.4 },
	RightHand = { 1.0, 2.9, -0.4, 1, 0, 0.7 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -30, 0, 0 },
	LeftFoot = { -0.45, -1.35, 0, 0, 10 },
	RightFoot = { 0.5, 1.1, 0, -46, -16 },
}
local M1_1 = clip(24, {
	{ 0, READY },
	{
		6,
		with(READY, {
			Root = { -10, -44, 0, 0, -0.3, -0.12 },
			Waist = { 0, -26, 0 },
			LeftHand = { 0.75, 2.75, -1.2, -1, 0.2, 0 },
			LeftWrist = { -30, 0, 0 },
		}),
		"Out",
	},
	{ 10, ACROSS_LEFT, "In" },
	{
		13,
		with(ACROSS_LEFT, { Root = { -17, 44, 0, 0, -0.38, -0.6 }, LeftHand = { -2.1, 4.35, -0.9, -1, 0, 0.4 } }),
		"Out",
	},
	{
		24,
		with(ACROSS_LEFT, { Root = { -14, 26, 0, 0, -0.28, -0.4 }, LeftHand = { -1.6, 3.4, -0.6, -1, 0, 0.5 } }),
		"InOut",
	},
}, { Contact = 10 })

local ACROSS_RIGHT = {
	Root = { -18, -36, 0, 0, -0.38, -0.7 },
	Waist = { -4, -26, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 1.7, 4.15, -1.7, 1, 0, 0.4 },
	LeftHand = { -1.1, 2.9, -0.3, -1, 0, 0.7 },
	RightWrist = { -72, 0, 0 },
	LeftWrist = { -30, 0, 0 },
	LeftFoot = { -0.5, 0.9, 0, -44, 14 },
	RightFoot = { 0.45, -1.35, 0, 0, -8 },
}
local M1_2 = clip(24, {
	{ 0, with(ACROSS_LEFT, { Root = { -14, 26, 0, 0, -0.28, -0.4 }, LeftHand = { -1.6, 3.4, -0.6, -1, 0, 0.5 } }) },
	{
		6,
		with(READY, {
			Root = { -10, 46, 0, 0, -0.32, -0.2 },
			Waist = { 0, 28, 0 },
			RightHand = { -0.7, 2.75, -1.35, 1, 0.2, 0 },
			LeftHand = { -1.4, 3.1, 0.1, -1, 0, 0.7 },
			RightWrist = { -30, 0, 0 },
			RightFoot = { 0.5, -0.2, 0.3, -20, -10 },
		}),
		"Out",
	},
	{ 10, ACROSS_RIGHT, "In" },
	{
		13,
		with(ACROSS_RIGHT, { Root = { -17, -46, 0, 0, -0.4, -0.75 }, RightHand = { 2.05, 4.3, -1.0, 1, 0, 0.4 } }),
		"Out",
	},
	{
		24,
		with(ACROSS_RIGHT, { Root = { -12, -26, 0, 0, -0.3, -0.5 }, RightHand = { 1.5, 4.1, -0.8, 1, 0, 0.5 } }),
		"InOut",
	},
}, { Contact = 10 })

-- Both blades over her head and down the middle.
local OVERHEAD = {
	Root = { 6, 0, 0, 0, -0.1, -0.35 },
	Waist = { 14, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.45, 6.1, -0.35, -1, -0.1, -0.4 },
	RightHand = { 0.45, 6.2, -0.25, 1, -0.1, -0.4 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 20, 0, 0 },
	LeftFoot = { -0.45, -0.9, 0.5, 10, 6 },
	RightFoot = { 0.5, 0.7, 0, -34, -10 },
}
local MIDDLE = {
	Root = { -34, 0, 0, 0, -0.62, -0.95 },
	Waist = { -16, 0, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -0.42, 2.9, -2.6, -1, 0, 0.3 },
	RightHand = { 0.42, 2.9, -2.6, 1, 0, 0.3 },
	LeftWrist = { -52, 0, 0 },
	RightWrist = { -52, 0, 0 },
	LeftFoot = { -0.5, -1.6, 0, 0, 6 },
	RightFoot = { 0.5, 1.2, 0, -52, -8 },
}
local M1_3 = clip(27, {
	{ 0, with(ACROSS_RIGHT, { Root = { -12, -26, 0, 0, -0.3, -0.5 }, RightHand = { 1.5, 4.1, -0.8, 1, 0, 0.5 } }) },
	{ 7, OVERHEAD, "Out" },
	{ 11, MIDDLE, "In" },
	{
		14,
		with(MIDDLE, { Root = { -36, 0, 0, 0, -0.68, -1.02 }, LeftWrist = { -30, 0, 0 }, RightWrist = { -30, 0, 0 } }),
		"Out",
	},
	{ 27, with(READY, { Root = { -16, -14, 0, 0, -0.32, -0.4 } }), "InOut" },
}, { Contact = 11, Face = "Fierce" })

-- Once round with both arms out: the last one throws.
local WOUND = with(READY, {
	Root = { -16, 62, 0, 0, -0.5, -0.1 },
	Waist = { -8, 38, 0 },
	Look = { -4, -20, 0 },
	LeftHand = { -1.3, 3.4, 0.5, -1, 0, 0.6 },
	RightHand = { -0.9, 3.4, -1.1, 1, 0.2, 0 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -20, 0, 0 },
})
local WIDE = {
	Root = { -14, 60, 0, 0, -0.38, -0.55 },
	Spin = { -360 },
	Waist = { -4, -22, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.1, 3.9, -0.9, -1, 0, 0.3 },
	RightHand = { 2.1, 4.1, -0.9, 1, 0, 0.3 },
	LeftWrist = { -78, 0, 0 },
	RightWrist = { -78, 0, 0 },
	LeftFoot = { -0.6, 0.75, 0, -40, 20 },
	RightFoot = { 0.6, -0.95, 0, 0, -10 },
}
local M1_4 = clip(44, {
	{ 0, with(READY, { Root = { -16, -14, 0, 0, -0.32, -0.4 } }) },
	{ 8, WOUND, "InOut" },
	{ 15, WIDE, "In" },
	{ 20, with(WIDE, { Root = { -10, 0, 0, 0, -0.42, -0.6 }, Spin = { 0 } }), "Out" },
	{ 44, READY, "InOut" },
}, { Contact = 15, Faces = { { 8, "Fierce" }, { 24, "Smug" }, { 40, "Calm" } } })

-- Up with both, and off the ground after them.
local UPWARD = {
	Root = { 12, 0, 0, 0, 0.45, -0.5 },
	Waist = { 12, 0, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { -0.7, 6.15, -1.1, -1, -0.2, 0 },
	RightHand = { 0.7, 6.3, -1.0, 1, -0.2, 0 },
	LeftWrist = { -50, 0, 0 },
	RightWrist = { -50, 0, 0 },
	LeftLeg = { 74, 0, -2, -92, -30 },
	RightLeg = { -16, 0, 2, -12, -46 },
}
local M1_Uppercut = clip(42, {
	{ 0, with(READY, { Root = { -16, -14, 0, 0, -0.32, -0.4 } }) },
	{
		9,
		with(READY, {
			Root = { -40, 0, 0, 0, -1.0, -0.2 },
			Waist = { -16, 0, 0 },
			Look = { 14, 0, 0 },
			LeftHand = { -1.1, 1.7, -0.2, -1, 0.2, 0.4 },
			RightHand = { 1.1, 1.7, -0.2, 1, 0.2, 0.4 },
			LeftWrist = { 20, 0, 0 },
			RightWrist = { 20, 0, 0 },
			LeftFoot = { -0.5, -0.8, 0, 0, 8 },
			RightFoot = { 0.55, 0.7, 0, -30, -12 },
		}),
		"Out",
	},
	{ 15, UPWARD, "In" },
	{ 25, with(UPWARD, { Root = { 16, 20, 0, 0, 0.6, -0.45 }, LeftLeg = { 60, 0, -2, -80, -30 } }), "Out" },
	{ 42, READY, "InOut" },
}, { Contact = 15, Faces = { { 10, "Fierce" }, { 30, "Smug" }, { 38, "Calm" } } })

-- Heels over head, and the blades come down with the whole turn behind them.
local ROLLED = {
	Root = { -180, 0, 0, 0, 0.6, 0 },
	Waist = { -20, 0, 0 },
	Look = { -10, 0, 0 },
	LeftArm = { 150, 0, -20, 20 },
	RightArm = { 150, 0, 20, 20 },
	LeftLeg = { 100, 0, -4, -120, -20 },
	RightLeg = { 100, 0, 4, -120, -20 },
}
local DOWNWARD = {
	Root = { -32, 0, 0, 0, 0.2, -0.3 },
	Spin = { 0, -360 },
	Waist = { -28, 0, 0 },
	Look = { -8, 0, 0 },
	LeftArm = { 72, 0, -8, 6 },
	RightArm = { 72, 0, 8, 6 },
	LeftWrist = { -70, 0, 0 },
	RightWrist = { -70, 0, 0 },
	LeftLeg = { 30, 0, -4, -50, -40 },
	RightLeg = { -10, 0, 4, -40, -50 },
}
local M1_Downslam = clip(42, {
	{ 0, with(ROLLED, { Root = { -10, 0, 0, 0, 0.3, 0 }, LeftLeg = { 50, 0, -4, -70, 0 } }) },
	{ 9, ROLLED, "InOut" },
	{ 15, DOWNWARD, "In" },
	{ 19, with(DOWNWARD, { Root = { -40, 0, 0, 0, -0.4, -0.3 }, Spin = { 0 } }), "Out" },
	{
		27,
		with(READY, {
			Root = { -38, -14, 0, 0, -1.0, 0 },
			Waist = { -14, 0, 0 },
			LeftHand = { -0.8, 1.6, -1.7 },
			RightHand = { 1.6, 2.6, 0.7 },
			RightWrist = { -72, 0, 0 },
			LeftFoot = { -0.6, -0.9, 0, 0, 10 },
			RightFoot = { 0.7, 0.8, 0, -44, -10 },
		}),
		"InOut",
	},
	{ 42, READY, "InOut" },
}, { Contact = 15, Faces = { { 10, "Fierce" }, { 30, "Calm" } } })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
