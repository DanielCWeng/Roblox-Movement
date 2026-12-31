--!nonstrict
-- Gotham's string. A teacher who shouts with his whole body: nothing is boxed, everything is acted, and the hand that doesn't
-- hit gestures. docs/v3/characters/gotham.md, "Body language"; docs/v3/ANIMATION.md. Each blow starts where the last one ended.

local Clip = require("../../../Anim/Clip")
local PADS = require("./Pads")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- 1: "Look. Here." A jab thrown like a finger at the board
------------------------------------------------------------------------------------------------

local POINTS_BACK = {
	Root = { 3, 16, -5, 0.05, -0.5, 0.32 },
	Waist = { 5, 22, -7 },
	Look = { -6, 4, -6 },
	LeftHand = { -1.3, 3.5, 0.15, -0.7, -0.3, 1 },
	RightHand = { 0.5, 3.95, -1.5, 1, -0.5, 0.1 },
	RightWrist = { 40, 0, 0 },
	LeftFoot = { -0.66, -0.8, 0.2, 12, 8 },
	RightFoot = { 0.8, 0.8, 0, 0, -30 },
}
local JAB = {
	Root = { -13, -50, 6, 0, -0.46, -0.24 },
	Waist = { -7, -26, 7 },
	Look = { -8, -4, 8 },
	LeftHand = { -0.02, 3.95, -2.75, -0.9, -0.4, 0.1 },
	RightHand = { 1.0, 3.1, 0.15, 0.8, -0.4, 0.8 },
	RightWrist = { 10, 0, 0 },
	LeftFoot = { -0.62, -1.5, 0, 0, 4 },
	RightFoot = { 0.72, 0.75, 0, -42, -24 },
}
-- His weight stays in front, the right hand is already on its way back.
local AFTER_JAB = {
	Root = { -7, -44, 3, 0.04, -0.46, -0.16 },
	Waist = { -3, -16, 2 },
	Look = { -4, 0, 3 },
	LeftHand = { -0.45, 3.9, -1.6, -1, -0.5, 0.1 },
	RightHand = { 1.2, 3.45, 0.1, 0.8, -0.4, 0.8 },
	LeftWrist = { 28, 0, 0 },
	LeftFoot = { -0.62, -1.2, 0, 0, 6 },
	RightFoot = { 0.75, 0.75, 0, -28, -26 },
}
local M1_1 = clip(24, {
	{ 0, PADS },
	{ 4, POINTS_BACK, "Out" },
	{
		8,
		with(POINTS_BACK, { Root = { 4, 20, -6, 0.06, -0.55, 0.36 }, LeftHand = { -1.35, 3.5, 0.25, -0.7, -0.3, 1 } }),
	},
	{
		10,
		with(POINTS_BACK, {
			Root = { -9, -34, 4, 0.02, -0.5, -0.26 },
			Waist = { -2, 6, 0 },
			LeftHand = { -0.75, 3.8, -1.25, -0.9, -0.4, 0.5 },
			RightHand = { 0.85, 3.5, -0.6, 1, -0.5, 0.5 },
			LeftFoot = { -0.62, -1.5, 0, 0, 4 },
			RightFoot = { 0.75, 0.78, 0, -24, -26 },
		}),
		"In",
	},
	{ 11, JAB },
	{
		13,
		with(JAB, {
			Root = { -16, -56, 8, 0, -0.48, -0.32 },
			Waist = { -9, -30, 8 },
			LeftHand = { 0.1, 3.85, -2.85, -0.9, -0.3, 0.1 },
		}),
		"Out",
	},
	{ 18, with(AFTER_JAB, { LeftHand = { -0.35, 3.75, -1.95, -1, -0.5, 0.1 } }), "InOut" },
	{ 24, AFTER_JAB, "Out" },
}, { Contact = 11 })

------------------------------------------------------------------------------------------------
-- 2: "WHAT was that?" The cross takes him off his back foot, and his left arm flies out behind
------------------------------------------------------------------------------------------------

local CROSS = {
	Root = { -17, 48, -8, 0, -0.52, -0.3 },
	Waist = { -12, 32, -9 },
	Look = { -12, 6, -10 },
	LeftHand = { -1.75, 3.3, 0.35, -0.5, -0.5, 0.8 },
	RightHand = { 0.02, 3.8, -2.8, 0.9, -0.3, 0.1 },
	LeftWrist = { 50, 0, 0 },
	LeftFoot = { -0.55, -1.25, 0, 0, 12 },
	RightFoot = { 0.6, 1.0, 0.12, -62, 18 },
}
local AFTER_CROSS = {
	Root = { -9, 26, -3, -0.04, -0.46, -0.3 },
	Waist = { -5, 14, -3 },
	Look = { -4, 0, -4 },
	LeftHand = { -1.1, 3.55, -0.75, -1, -0.5, 0.3 },
	RightHand = { 0.55, 3.75, -1.6, 1, -0.5, 0.1 },
	LeftWrist = { 34, 0, 0 },
	RightWrist = { 10, 0, 0 },
	LeftFoot = { -0.6, -1.1, 0, 0, 10 },
	RightFoot = { 0.7, 0.5, 0, -30, 0 },
}
local CROSS_COCKED = {
	Root = { 5, -58, 7, 0.1, -0.54, 0.12 },
	Waist = { 4, -28, 8 },
	Look = { -4, -4, 8 },
	LeftHand = { -0.25, 3.95, -1.75, -1, -0.4, 0.1 },
	RightHand = { 1.35, 3.85, 0.5, 0.7, -0.1, 1 },
	LeftWrist = { 50, 0, 0 },
	LeftFoot = { -0.6, -1.2, 0, 14, 4 },
	RightFoot = { 0.78, 0.8, 0, 0, -34 },
}
local M1_2 = clip(24, {
	{ 0, AFTER_JAB },
	{ 4, CROSS_COCKED, "Out" },
	{ 8, with(CROSS_COCKED, { Root = { 7, -63, 8, 0.12, -0.6, 0.16 }, RightHand = { 1.35, 3.9, 0.6, 0.7, -0.1, 1 } }) },
	{
		10,
		with(CROSS_COCKED, {
			Root = { -12, 26, -3, 0.04, -0.52, -0.38 },
			Waist = { -4, -8, 0 },
			Look = { -6, 0, 0 },
			LeftHand = { -0.9, 3.7, -1.1, -1, -0.4, 0.3 },
			RightHand = { 0.85, 3.8, -1.0, 0.9, -0.2, 0.6 },
			LeftFoot = { -0.58, -1.25, 0, 0, 10 },
			RightFoot = { 0.65, 0.95, 0, -46, 6 },
		}),
		"In",
	},
	{ 11, CROSS },
	{
		14,
		with(CROSS, {
			Root = { -21, 56, -10, 0, -0.54, -0.4 },
			Waist = { -14, 36, -10 },
			LeftHand = { -1.85, 3.6, 0.55, -0.5, -0.5, 0.8 },
			RightHand = { -0.12, 3.65, -2.9, 0.9, -0.2, 0.1 },
			RightFoot = { 0.55, 0.85, 0.3, -66, 14 },
		}),
		"Out",
	},
	{ 24, AFTER_CROSS, "InOut" },
}, { Contact = 11, Faces = { { 9, "Shout" }, { 19, "Calm" } } })

------------------------------------------------------------------------------------------------
-- 3: the rolled sheet comes down like on a fly. Up on his toes first, everything above his head
------------------------------------------------------------------------------------------------

local SHEET_HIGH = {
	Root = { 9, -38, 9, 0.12, -0.08, 0.18 },
	Waist = { 14, -30, 10 },
	Look = { -8, -2, 10 },
	LeftHand = { -0.4, 3.95, -1.75, -1, -0.4, 0.1 },
	RightHand = { 1.35, 5.95, 0.35, 0.8, -0.2, 0.8 },
	LeftWrist = { 56, 0, 0 },
	LeftFoot = { -0.62, -0.7, 0.28, 10, 8 },
	RightFoot = { 0.78, 0.55, 0, -44, -30 },
}
local SWAT = {
	Root = { -16, 58, -9, 0.05, -0.62, -0.16 },
	Waist = { -14, 38, -10 },
	Look = { -16, 6, -10 },
	RightHand = { -0.78, 3.8, -2.15, 1, 0.3, -0.2 },
	LeftHand = { -1.6, 3.0, 0.4, -0.6, -0.3, 0.8 },
	LeftFoot = { -0.72, -1.0, 0, 0, 22 },
	RightFoot = { 0.7, 0.85, 0, -52, 30 },
}
-- Bent over his left knee, both hands already going back for the push.
local AFTER_SWAT = {
	Root = { -14, 34, -6, -0.04, -0.6, -0.12 },
	Waist = { -10, 18, -6 },
	Look = { -8, 2, -6 },
	LeftHand = { -1.0, 3.0, -0.5, -1, -0.4, 0.5 },
	RightHand = { 0.35, 2.9, -1.35, 1, -0.3, 0.3 },
	LeftFoot = { -0.7, -0.95, 0, 0, 16 },
	RightFoot = { 0.75, 0.75, 0, -30, 4 },
}
local M1_3 = clip(27, {
	{ 0, AFTER_CROSS },
	{ 5, SHEET_HIGH, "Out" },
	{
		9,
		with(SHEET_HIGH, { Root = { 12, -42, 10, 0.13, -0.04, 0.22 }, RightHand = { 1.3, 6.0, 0.5, 0.8, -0.2, 0.8 } }),
	},
	{
		11,
		with(SHEET_HIGH, {
			Root = { -8, 28, -2, 0.08, -0.5, -0.26 },
			Waist = { 2, 2, 0 },
			Look = { -12, 2, -2 },
			LeftHand = { -1.1, 3.6, -0.8, -1, -0.4, 0.4 },
			RightHand = { 1.15, 5.5, -1.35, 1, 0.1, 0.4 },
			LeftFoot = { -0.72, -1.0, 0, 0, 16 },
			RightFoot = { 0.72, 0.8, 0, -46, 8 },
		}),
		"In",
	},
	{ 12, SWAT },
	{
		15,
		with(SWAT, {
			Root = { -22, 70, -11, 0.03, -0.7, -0.2 },
			Waist = { -18, 42, -12 },
			Look = { -20, 14, -14 },
			RightHand = { -1.4, 2.6, -1.6, 1, 0.2, -0.4 },
			LeftHand = { -1.6, 3.3, 0.6, -0.6, -0.3, 0.8 },
		}),
		"Out",
	},
	{ 27, AFTER_SWAT, "InOut" },
}, { Contact = 12, Faces = { { 7, "Shout" }, { 21, "Calm" } } })

------------------------------------------------------------------------------------------------
-- 4: "OUT!" Both palms off the chest. He sinks into it like a spring and ends on one leg
------------------------------------------------------------------------------------------------

local COILS = {
	Root = { 10, 14, 0, 0, -0.95, 0.52 },
	Waist = { 6, 6, -3 },
	Look = { -8, 0, 0 },
	LeftHand = { -0.8, 2.75, -0.2, -1, -0.2, 0.9 },
	RightHand = { 0.8, 2.6, -0.1, 1, -0.2, 0.9 },
	LeftWrist = { 60, 0, 0 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.66, -0.55, 0, 16, 8 },
	RightFoot = { 0.75, 0.85, 0, 0, -28 },
}
local PUSH = {
	Root = { -28, 0, 0, 0, -0.52, -0.68 },
	Waist = { -12, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.5, 3.6, -3.0, -1, -0.2, 0 },
	RightHand = { 0.5, 3.75, -3.0, 1, -0.2, 0 },
	LeftWrist = { 76, 0, 0 },
	RightWrist = { 76, 0, 0 },
	LeftFoot = { -0.6, -1.55, 0, 0, 6 },
	RightFoot = { 0.62, 1.2, 0.1, -62, -6 },
}
local M1_4 = clip(43, {
	{ 0, AFTER_SWAT },
	{ 5, COILS, "Out" },
	{ 11, with(COILS, { Root = { 13, 10, 0, 0, -1.08, 0.6 }, Waist = { 9, 4, -3 }, Look = { -12, 0, 0 } }), "Out" },
	{
		13,
		with(COILS, {
			Root = { -14, 3, 0, 0, -0.74, -0.4 },
			Waist = { 8, 0, 0 },
			LeftHand = { -0.72, 3.2, -1.05, -1, -0.3, 0.7 },
			RightHand = { 0.72, 3.2, -1.05, 1, -0.3, 0.7 },
			LeftFoot = { -0.6, -1.55, 0.1, 10, 6 },
			RightFoot = { 0.68, 1.0, 0, -40, -16 },
		}),
		"In",
	},
	{ 15, PUSH, "Linear" },
	{
		19,
		with(PUSH, {
			Root = { -35, 0, -3, 0, -0.5, -0.86 },
			Waist = { -10, 0, -2 },
			Look = { 2, 0, -4 },
			LeftHand = { -0.75, 3.6, -3.1, -1, -0.2, 0 },
			RightHand = { 0.7, 3.8, -3.1, 1, -0.2, 0 },
			RightFoot = { 0.6, 1.45, 0.75, -72, -4 },
		}),
		"Out",
	},
	{
		29,
		with(PUSH, {
			Root = { -16, -6, 3, 0, -0.44, -0.6 },
			Waist = { -6, -2, 2 },
			LeftHand = { -0.95, 3.45, -2.1, -1, -0.4, 0.1 },
			RightHand = { 1.0, 3.3, -1.7, 1, -0.4, 0.2 },
			LeftWrist = { 50, 0, 0 },
			RightWrist = { 40, 0, 0 },
			LeftFoot = { -0.65, -1.2, 0, 0, 8 },
			RightFoot = { 0.72, 0.6, 0.16, -20, -18 },
		}),
		"InOut",
	},
	{ 43, PADS, "InOut" },
}, { Contact = 15, Faces = { { 11, "Shout" }, { 30, "Calm" } } })

------------------------------------------------------------------------------------------------
-- 4 with jump: from the floor to the ceiling, the free hand pressed down like on a table
------------------------------------------------------------------------------------------------

local DIPS = {
	Root = { -26, -40, 8, 0.08, -1.12, 0.12 },
	Waist = { -16, -26, 8 },
	Look = { 14, -4, 8 },
	RightHand = { 1.35, 1.05, 0.45, 0.6, 0.2, 1 },
	LeftHand = { -0.5, 3.0, -1.6, -1, -0.4, 0.1 },
	LeftFoot = { -0.66, -0.9, 0, 0, 8 },
	RightFoot = { 0.76, 0.85, 0, -36, -30 },
}
local UPPER = {
	Root = { 16, 40, -7, 0, 0.35, -0.34 },
	Waist = { 20, 26, -7 },
	Look = { 30, 4, -6 },
	RightHand = { 0.25, 6.45, -1.2, 0.7, -1, 0.5 },
	LeftHand = { -1.55, 2.1, 0.25, -0.8, 0.2, 0.5 },
	LeftWrist = { 70, 0, 0 },
	LeftFoot = { -0.5, -0.45, 0.25, -58, 0 },
	RightFoot = { 0.5, 0.1, 1.15, -30, 0 },
}
local M1_Uppercut = clip(43, {
	{ 0, AFTER_SWAT },
	{ 6, DIPS, "Out" },
	{ 11, with(DIPS, { Root = { -29, -46, 9, 0.1, -1.2, 0.14 }, RightHand = { 1.35, 0.95, 0.6, 0.6, 0.2, 1 } }) },
	{
		13,
		with(DIPS, {
			Root = { -8, 16, 0, 0.04, -0.5, -0.12 },
			Waist = { -4, -6, 0 },
			Look = { 20, 0, 0 },
			RightHand = { 0.95, 2.4, -1.1, 0.8, -0.6, 0.6 },
			LeftHand = { -1.1, 2.7, -0.7, -1, -0.2, 0.4 },
			LeftFoot = { -0.6, -0.7, 0, -24, 4 },
			RightFoot = { 0.66, 0.6, 0, -58, -6 },
		}),
		"In",
	},
	{ 15, UPPER, "Linear" },
	{
		23,
		with(UPPER, {
			Root = { 20, 62, -9, 0, 0.5, -0.32 },
			Waist = { 22, 30, -8 },
			Look = { 34, 18, -8 },
			RightHand = { -0.05, 6.6, -0.75, 0.7, -1, 0.5 },
			RightFoot = { 0.5, -0.1, 1.45, -20, 0 },
		}),
		"Out",
	},
	{
		34,
		with(PADS, { Root = { -8, 2, 0, 0, -0.56, 0 }, Look = { 6, 0, 0 }, RightHand = { 1.05, 4.2, -0.9 } }),
		"InOut",
	},
	{ 43, PADS, "InOut" },
}, { Contact = 15, Faces = { { 11, "Shout" }, { 28, "Calm" } } })

------------------------------------------------------------------------------------------------
-- 4 while falling: both fists, a board slammed shut
------------------------------------------------------------------------------------------------

local OVERHEAD = {
	Root = { 18, -6, 0, 0, 0.24, 0.14 },
	Waist = { 28, -4, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -0.3, 5.75, 0.95, -1, 0.2, -0.6 },
	RightHand = { 0.3, 5.75, 0.95, 1, 0.2, -0.6 },
	LeftFoot = { -0.6, 0.55, 1.05, -64, 0 },
	RightFoot = { 0.6, 0.35, 0.65, -58, 0 },
}
local SLAM = {
	Root = { -48, 0, 0, 0, -0.78, -0.34 },
	Waist = { -34, 0, 0 },
	Look = { -28, 0, 0 },
	LeftHand = { -0.3, 1.0, -2.45, -1, 0.2, 0.4 },
	RightHand = { 0.3, 1.0, -2.45, 1, 0.2, 0.4 },
	LeftFoot = { -0.85, -0.65, 0, 0, 14 },
	RightFoot = { 0.85, 0.5, 0, -34, -16 },
}
local M1_Downslam = clip(43, {
	{ 0, with(PADS, { LeftFoot = { -0.5, -0.3, 0.5, -30, 0 }, RightFoot = { 0.5, 0.4, 0.4, -40, 0 } }) },
	{ 6, OVERHEAD, "Out" },
	{ 12, with(OVERHEAD, { Root = { 22, -8, 0, 0, 0.3, 0.18 }, Waist = { 32, -6, 0 } }), "Out" },
	{
		14,
		with(OVERHEAD, {
			Root = { -20, 0, 0, 0, -0.2, -0.16 },
			Waist = { -2, 0, 0 },
			LeftHand = { -0.32, 5.2, -1.6, -1, 0.3, 0 },
			RightHand = { 0.32, 5.2, -1.6, 1, 0.3, 0 },
			LeftFoot = { -0.78, -0.3, 0.3, -20, 8 },
			RightFoot = { 0.78, 0.45, 0.3, -40, -8 },
		}),
		"In",
	},
	{ 15, SLAM },
	{ 18, with(SLAM, { Root = { -53, 0, 0, 0, -0.96, -0.36 }, Waist = { -38, 0, 0 }, Look = { -38, 0, 0 } }), "Out" },
	{ 27, with(SLAM, { Root = { -46, 4, 2, 0, -0.84, -0.3 }, Look = { -10, 0, 4 } }), "InOut" },
	{ 43, PADS, "InOut" },
}, { Contact = 15, Faces = { { 9, "Shout" }, { 29, "Calm" } } })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
