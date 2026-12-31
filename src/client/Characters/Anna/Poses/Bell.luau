--!nonstrict
--[[
	Her punches on foot: the big bell on its strap, all from the hips. Round from the right, back from the left, down from above, and
	once round herself with both hands on it. The bell hangs on along the arm, so where the hand goes there is a kilo of brass beyond.
	Contact frames are the startups in shared/Core/Punches.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

local ROUND = {
	Root = { -12, 32, 0, 0, -0.3, -0.5 },
	Waist = { -4, 22, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.35, 3.95, -2.35, 1, 0, 0.2 },
	LeftHand = { -1.45, 3.2, 0.1, -1, 0, 0.6 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 10, 0, 0 },
	LeftFoot = { -0.5, -0.9, 0, 0, 10 },
	RightFoot = { 0.5, 0.7, 0, -46, -10 },
}
local ROUND_OVER = with(ROUND, { Root = { -10, 40, 0, 0, -0.26, -0.45 }, RightHand = { -1.0, 3.9, -1.5, 1, 0.2, 0 } })
local M1_1 = clip(24, {
	{ 0, READY },
	{
		6,
		with(READY, {
			Root = { -4, -46, 0, 0, -0.3, 0.05 },
			Waist = { 2, -26, 0 },
			RightHand = { 1.7, 3.5, 1.1, 1, 0, 0.6 },
			RightWrist = { -30, 0, 0 },
		}),
		"Out",
	},
	{ 10, ROUND, "In" },
	{ 13, ROUND_OVER, "Out" },
	{
		24,
		with(ROUND_OVER, { RightHand = { -0.9, 3.4, -1.2, 1, 0.2, 0 }, Root = { -8, 30, 0, 0, -0.24, -0.3 } }),
		"InOut",
	},
}, { Contact = 10, Face = "Shout" })

local BACKHAND = {
	Root = { -10, -28, 0, 0, -0.32, -0.6 },
	Waist = { -2, -20, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 1.0, 4.15, -2.3, 1, 0, 0.2 },
	LeftHand = { -1.3, 3.1, -0.6, -1, 0, 0.6 },
	RightWrist = { 6, 0, 0 },
	LeftFoot = { -0.5, 0.7, 0, -40, 14 },
	RightFoot = { 0.5, -1.15, 0, 0, -8 },
}
local BACKHAND_OVER =
	with(BACKHAND, { Root = { -8, -40, 0, 0, -0.3, -0.55 }, RightHand = { 2.15, 4.3, -0.8, 1, 0, 0.2 } })
local M1_2 = clip(24, {
	{ 0, with(ROUND_OVER, { RightHand = { -0.9, 3.4, -1.2, 1, 0.2, 0 }, Root = { -8, 30, 0, 0, -0.24, -0.3 } }) },
	{
		6,
		with(READY, {
			Root = { -8, 50, 0, 0, -0.3, -0.1 },
			Waist = { 0, 30, 0 },
			RightHand = { -1.25, 3.7, -0.75, 1, 0.3, 0 },
			RightWrist = { -40, 0, 0 },
			LeftHand = { -1.5, 3.0, 0.2, -1, 0, 0.6 },
		}),
		"Out",
	},
	{ 10, BACKHAND, "In" },
	{ 13, BACKHAND_OVER, "Out" },
	{
		24,
		with(BACKHAND_OVER, { RightHand = { 1.7, 4.6, 0, 1, 0, 0.4 }, Root = { -4, -26, 0, 0, -0.2, -0.3 } }),
		"InOut",
	},
}, { Contact = 10, Face = "Fierce" })

-- Rings it on them, from above.
local OVERHEAD = {
	Root = { 10, -8, 0, 0, -0.05, -0.2 },
	Waist = { 14, -8, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.8, 6.15, 0.15, 1, 0, -0.4 },
	LeftHand = { -0.9, 4.4, -1.6, -1, -0.4, 0 },
	LeftWrist = { 40, 0, 0 },
	RightWrist = { -40, 0, 0 },
	LeftFoot = { -0.5, -0.9, 0.55, 12, 6 },
	RightFoot = { 0.55, 0.6, 0, -36, -10 },
}
local DOWN = {
	Root = { -32, 8, 0, 0, -0.6, -0.8 },
	Waist = { -14, 8, 0 },
	Look = { -2, 0, 0 },
	RightHand = { 0.3, 3.1, -2.5, 1, 0, 0.2 },
	LeftHand = { -1.5, 3.2, 0.3, -1, 0.3, 0.3 },
	RightWrist = { -14, 0, 0 },
	LeftFoot = { -0.5, -1.4, 0, 0, 6 },
	RightFoot = { 0.55, 1.1, 0, -52, -8 },
}
local M1_3 = clip(27, {
	{ 0, with(BACKHAND_OVER, { RightHand = { 1.7, 4.6, 0, 1, 0, 0.4 }, Root = { -4, -26, 0, 0, -0.2, -0.3 } }) },
	{ 7, OVERHEAD, "Out" },
	{ 11, DOWN, "In" },
	{ 14, with(DOWN, { Root = { -35, 8, 0, 0, -0.66, -0.85 }, RightHand = { 0.3, 2.7, -2.4, 1, 0, 0.2 } }), "Out" },
	{ 27, with(READY, { Root = { -14, -8, 0, 0, -0.32, -0.3 } }), "InOut" },
}, { Contact = 11, Face = "Shout" })

-- Hammer throw, only that she doesn't let go.
local WOUND = with(READY, {
	Root = { -14, -66, 0, 0, -0.45, 0 },
	Waist = { -6, -34, 0 },
	Look = { -2, 30, 0 },
	RightHand = { 1.0, 2.6, 1.2, 1, 0.2, 0.4 },
	LeftHand = { 0.9, 2.7, 0.4, -1, 0.2, 0 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { -16, 0, 0 },
})
local FLIES = {
	Root = { 4, 10, 0, 0, -0.36, -0.35 },
	Spin = { 360 },
	Waist = { 6, 14, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.12, 4.1, -2.35, 1, -0.2, 0.2 },
	LeftHand = { -0.22, 3.95, -2.15, -1, -0.2, 0.2 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 14, 0, 0 },
	LeftFoot = { -0.7, 0.4, 0, -20, 20 },
	RightFoot = { 0.7, -0.6, 0, 0, -10 },
}
local M1_4 = clip(44, {
	{ 0, with(READY, { Root = { -14, -8, 0, 0, -0.32, -0.3 } }) },
	{ 7, WOUND, "InOut" },
	{ 15, FLIES, "In" },
	{
		21,
		with(FLIES, {
			Root = { 10, 62, 0, 0, -0.3, -0.3 },
			Waist = { 8, 30, 0 },
			RightHand = { -1.3, 5.2, -1.0, 1, -0.2, 0.2 },
			LeftHand = { -1.6, 4.9, -0.7, -1, -0.2, 0.2 },
		}),
		"Out",
	},
	{ 44, with(READY, { Spin = { 360 } }), "InOut" },
}, { Contact = 15, Faces = { { 0, "Fierce" }, { 14, "Shout" }, { 26, "Grin" }, { 40, "Calm" } } })

-- From between her feet to over her head, and she goes along.
local UPWARD = {
	Root = { 12, -6, 0, 0, 0.42, -0.45 },
	Waist = { 12, -6, 0 },
	Look = { 14, 0, 0 },
	RightHand = { 0.45, 6.25, -1.15, 1, -0.2, 0 },
	LeftHand = { -1.5, 3.7, -0.2, -1, -0.2, 0.3 },
	RightWrist = { 10, 0, 0 },
	LeftWrist = { 40, 0, 0 },
	LeftLeg = { 70, 0, -2, -92, -30 },
	RightLeg = { -14, 0, 2, -12, -46 },
}
local M1_Uppercut = clip(42, {
	{ 0, with(READY, { Root = { -14, -8, 0, 0, -0.32, -0.3 } }) },
	{
		9,
		with(READY, {
			Root = { -34, -14, 0, 0, -0.85, -0.1 },
			Waist = { -12, -10, 0 },
			Look = { 12, 0, 0 },
			RightHand = { 1.25, 2.3, 0.9, 1, 0.2, 0.6 },
			RightWrist = { -16, 0, 0 },
			LeftFoot = { -0.55, -0.8, 0, 0, 8 },
			RightFoot = { 0.6, 0.7, 0, -30, -12 },
		}),
		"Out",
	},
	{ 15, UPWARD, "In" },
	{ 25, with(UPWARD, { Root = { 16, 16, 0, 0, 0.56, -0.4 }, RightWrist = { 40, 0, 0 } }), "Out" },
	{ 42, READY, "InOut" },
}, { Contact = 15, Faces = { { 10, "Fierce" }, { 15, "Grin" }, { 38, "Calm" } } })

local ABOVE = {
	Root = { 16, 0, 0, 0, 0.3, 0 },
	Waist = { 18, 0, 0 },
	Look = { -14, 0, 0 },
	RightArm = { 188, 0, 10, 40 },
	LeftArm = { 188, 0, -10, 40 },
	RightWrist = { -20, 0, 0 },
	LeftLeg = { 30, 0, -6, -96, -30 },
	RightLeg = { 10, 0, 6, -104, -30 },
}
local STRIKES = {
	Root = { -42, 0, 0, 0, 0.1, -0.3 },
	Waist = { -30, 0, 0 },
	Look = { -6, 0, 0 },
	RightArm = { 66, 0, 12, 4 },
	LeftArm = { 66, 0, -12, 4 },
	RightWrist = { -10, 0, 0 },
	LeftLeg = { 40, 0, -6, -40, -30 },
	RightLeg = { 24, 0, 6, -50, -30 },
}
local M1_Downslam = clip(42, {
	{ 0, with(ABOVE, { RightArm = { 120, 0, 20, 40 }, LeftArm = { 120, 0, -20, 40 } }) },
	{ 9, ABOVE, "Out" },
	{ 15, STRIKES, "In" },
	{
		27,
		with(READY, {
			Root = { -40, 0, 0, 0, -0.95, 0 },
			Waist = { -16, 0, 0 },
			RightHand = { 0.5, 2.2, -1.9, 1, 0, 0.2 },
			LeftHand = { -0.5, 2.2, -1.7, -1, 0, 0.2 },
			LeftFoot = { -0.65, -0.9, 0, 0, 10 },
			RightFoot = { 0.7, 0.8, 0, -44, -10 },
		}),
		"InOut",
	},
	{ 42, READY, "InOut" },
}, { Contact = 15, Faces = { { 4, "Shout" }, { 28, "Calm" } } })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
