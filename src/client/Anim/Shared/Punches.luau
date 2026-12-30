--!nonstrict
-- Shared poses: the M1 string. Each blow starts where the last one ended; the hips lead, the head stays on the other one. How they are written down: Anim/Clip, Anim/Posture.

local Clip = require("../Clip")
local GUARD = require("./Guard")
local Posture = require("../Posture")

local clip = Clip.new
local with = Posture.with

local JAB_END = with(GUARD, {
	Root = { -12, -46, 0, 0, -0.42, -0.42 },
	Waist = { -7, -22, 2 },
	LeftHand = { -0.06, 3.72, -2.62, -0.9, -0.5, 0.1 },
	RightHand = { 0.7, 3.35, -0.35 },
	LeftFoot = { -0.5, -1.35, 0, 0, 4 },
	RightFoot = { 0.6, 0.6, 0, -34, -26 },
})

local M1_1 = clip(24, {
	{ 0, GUARD },
	{
		7,
		with(GUARD, {
			Root = { -2, 2, 0, 0, -0.34, 0.22 },
			Waist = { 0, 20, 0 },
			LeftHand = { -0.95, 3.25, -0.2, -0.6, -0.4, 1 },
			RightHand = { 0.35, 3.6, -1.15 },
		}),
		"Out",
	},
	{ 11, JAB_END, "In" },
	{ 14, with(JAB_END, { LeftHand = { -0.05, 3.68, -2.68, -0.9, -0.5, 0.1 } }), "Out" },
	{ 24, with(GUARD, { Root = { -8, -40, 0, 0, -0.36, -0.2 }, Waist = { -5, -12, 0 } }), "InOut" },
}, { Contact = 11 })

local CROSS_END = {
	Root = { -14, 38, 0, 0, -0.5, -0.5 },
	Waist = { -9, 26, -3 },
	Look = { -3, 0, 0 },
	LeftHand = { -0.72, 3.4, -0.3 },
	RightHand = { 0.05, 3.75, -2.75, 0.9, -0.4, 0.1 },
	LeftFoot = { -0.55, -1.15, 0, 0, 10 },
	RightFoot = { 0.62, 0.95, 0, -46, 20 },
}

local M1_2 = clip(24, {
	{ 0, with(GUARD, { Root = { -8, -40, 0, 0, -0.36, -0.2 }, Waist = { -5, -12, 0 } }) },
	{
		7,
		with(GUARD, {
			Root = { -3, -50, 0, 0, -0.4, 0.1 },
			Waist = { -2, -24, 0 },
			RightHand = { 1.05, 3.3, 0.35, 0.7, -0.3, 1 },
			LeftHand = { -0.4, 3.6, -1.3 },
		}),
		"Out",
	},
	{ 11, CROSS_END, "In" },
	{ 14, with(CROSS_END, { RightHand = { 0.08, 3.7, -2.8, 0.9, -0.4, 0.1 } }), "Out" },
	{
		24,
		with(
			CROSS_END,
			{ Root = { -8, 24, 0, 0, -0.4, -0.2 }, Waist = { -4, 10, 0 }, RightHand = { 0.55, 3.45, -1.3 } }
		),
		"InOut",
	},
}, { Contact = 11 })

local HOOK_END = {
	Root = { -8, -52, 4, 0.05, -0.5, -0.35 },
	Waist = { -6, -34, 6 },
	Look = { -3, 0, 0 },
	LeftHand = { 0.62, 3.75, -2.1, -1, 0.15, -0.2 },
	RightHand = { 0.72, 3.5, -0.4 },
	LeftFoot = { -0.6, -0.95, 0, -30, -36 },
	RightFoot = { 0.72, 0.6, 0, 0, -30 },
}

local M1_3 = clip(27, {
	{
		0,
		with(
			CROSS_END,
			{ Root = { -8, 24, 0, 0, -0.4, -0.2 }, Waist = { -4, 10, 0 }, RightHand = { 0.55, 3.45, -1.3 } }
		),
	},
	{
		8,
		with(GUARD, {
			Root = { -6, 34, -4, -0.1, -0.52, 0 },
			Waist = { -4, 34, -6 },
			LeftHand = { -1.95, 3.35, 0.05, -0.6, -0.2, 1 },
			RightHand = { 0.55, 3.55, -1 },
		}),
		"Out",
	},
	{ 12, HOOK_END, "In" },
	{
		15,
		with(HOOK_END, { Root = { -8, -60, 5, 0.05, -0.5, -0.35 }, LeftHand = { 0.85, 3.7, -1.7, -1, 0.15, -0.4 } }),
		"Out",
	},
	{ 27, with(GUARD, { Root = { -6, -40, 0, 0, -0.36, 0 } }), "InOut" },
}, { Contact = 12 })

local PUSH_END = {
	Root = { -20, 0, 0, 0, -0.62, -0.75 },
	Waist = { -14, 0, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -0.5, 3.55, -3.05, -1, -0.3, 0 },
	RightHand = { 0.5, 3.55, -3.05, 1, -0.3, 0 },
	LeftWrist = { 70, 0, 0 },
	RightWrist = { 70, 0, 0 },
	LeftFoot = { -0.6, -1.5, 0, 0, 6 },
	RightFoot = { 0.65, 1.05, 0, -48, -8 },
}

-- Both hands off the chest: the one that sends them flying.
local M1_4 = clip(43, {
	{ 0, with(GUARD, { Root = { -6, -40, 0, 0, -0.36, 0 } }) },
	{
		9,
		{
			Root = { 6, -6, 0, 0, -0.55, 0.45 },
			Waist = { 14, 0, 0 },
			Look = { -4, 0, 0 },
			LeftHand = { -0.72, 3.25, -0.5, -1, -0.5, 0.8 },
			RightHand = { 0.72, 3.25, -0.5, 1, -0.5, 0.8 },
			LeftFoot = { -0.55, -0.4, 0.35, 10, 4 },
			RightFoot = { 0.7, 0.75, 0, 0, -26 },
		},
		"Out",
	},
	{
		11,
		with(
			PUSH_END,
			{ Root = { 2, -2, 0, 0, -0.55, 0.1 }, LeftHand = { -0.6, 3.3, -0.9 }, RightHand = { 0.6, 3.3, -0.9 } }
		),
		"In",
	},
	{ 15, PUSH_END, "In" },
	{
		22,
		with(PUSH_END, {
			Root = { -22, 0, 0, 0, -0.66, -0.8 },
			LeftHand = { -0.62, 3.4, -3, -1, -0.3, 0 },
			RightHand = { 0.62, 3.4, -3, 1, -0.3, 0 },
		}),
		"Out",
	},
	{ 43, GUARD, "InOut" },
}, { Contact = 15 })

local UPPER_END = {
	Root = { 12, 34, 0, 0, 0.35, -0.3 },
	Waist = { 16, 22, 0 },
	Look = { 24, 0, 0 },
	RightHand = { 0.35, 6.3, -1.15, 0.7, -1, 0.5 },
	LeftHand = { -1.3, 2.5, 0.1 },
	LeftFoot = { -0.5, -0.35, 0.3, -52, 0 },
	RightFoot = { 0.55, 0.35, 0.95, -40, 0 },
}

local M1_Uppercut = clip(43, {
	{ 0, with(GUARD, { Root = { -6, -40, 0, 0, -0.36, 0 } }) },
	{
		10,
		with(GUARD, {
			Root = { -30, -46, 0, 0, -1.02, 0 },
			Waist = { -16, -20, 0 },
			Look = { 10, 0, 0 },
			RightHand = { 1.15, 1.35, 0.1, 0.6, 0.2, 1 },
			LeftHand = { -0.4, 3.0, -1.3 },
			LeftFoot = { -0.6, -0.85, 0, 0, 6 },
			RightFoot = { 0.7, 0.8, 0, -40, -30 },
		}),
		"Out",
	},
	{ 15, UPPER_END, "In" },
	{
		24,
		with(UPPER_END, { Root = { 16, 46, 0, 0, 0.45, -0.3 }, RightHand = { 0.2, 6.35, -0.8, 0.7, -1, 0.5 } }),
		"Out",
	},
	{ 43, GUARD, "InOut" },
}, { Contact = 15, Faces = { { 12, "Shout" }, { 26, "Calm" } } })

local SLAM_END = {
	Root = { -44, 0, 0, 0, -0.72, -0.3 },
	Waist = { -30, 0, 0 },
	Look = { -24, 0, 0 },
	LeftHand = { -0.32, 1.25, -2.35, -1, 0.2, 0.4 },
	RightHand = { 0.32, 1.25, -2.35, 1, 0.2, 0.4 },
	LeftFoot = { -0.75, -0.55, 0, 0, 10 },
	RightFoot = { 0.75, 0.45, 0, -30, -12 },
}

local M1_Downslam = clip(43, {
	{
		0,
		with(
			Posture.with(GUARD, {}),
			{ LeftFoot = { -0.5, -0.3, 0.5, -30, 0 }, RightFoot = { 0.5, 0.4, 0.4, -40, 0 } }
		),
	},
	{
		10,
		{
			Root = { 14, 0, 0, 0, 0.2, 0.1 },
			Waist = { 26, 0, 0 },
			Look = { -14, 0, 0 },
			LeftHand = { -0.35, 5.85, 0.75, -1, 0.2, -0.6 },
			RightHand = { 0.35, 5.85, 0.75, 1, 0.2, -0.6 },
			LeftFoot = { -0.55, 0.3, 0.95, -60, 0 },
			RightFoot = { 0.55, 0.45, 0.8, -60, 0 },
		},
		"Out",
	},
	{ 15, SLAM_END, "In" },
	{ 25, with(SLAM_END, { Root = { -47, 0, 0, 0, -0.8, -0.3 } }), "Out" },
	{ 43, GUARD, "InOut" },
}, { Contact = 15, Faces = { { 10, "Shout" }, { 28, "Calm" } } })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
