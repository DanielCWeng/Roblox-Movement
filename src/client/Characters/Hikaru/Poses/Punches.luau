--!nonstrict
--[[
	Hikaru's string: flick, flick, elbow, and a heel that comes round. Everything small and early: the arm is hardly there
	before it is back. Contact frames are the startups in shared/Characters/Hikaru.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- The back of the front hand, from the hip, as if closing a window.
local FLICK = with(READY, {
	Root = { -10, -54, 0, 0, -0.32, -0.42 },
	Waist = { -4, -18, 0 },
	LeftHand = { -0.02, 3.95, -2.72, -1, -0.2, 0.1 },
	RightHand = { 0.95, 3.0, -0.35, 1, -0.1, 0.7 },
	LeftWrist = { 0, 0, -20 },
	LeftFoot = { -0.45, -1.3, 0, 0, 6 },
	RightFoot = { 0.62, 0.7, 0, -42, -30 },
})
local M1_1 = clip(22, {
	{ 0, READY },
	{ 5, with(READY, { Root = { -4, -6, 0, 0, -0.28, 0.08 }, LeftHand = { 0.25, 3.3, -0.95, -1, 0, 0.2 } }), "Out" },
	{ 9, FLICK, "In" },
	{ 11, with(FLICK, { LeftHand = { -0.3, 4.0, -2.62, -1, -0.2, 0.1 }, LeftWrist = { 0, 0, 24 } }), "Out" },
	{ 22, with(READY, { Root = { -8, -44, 0, 0, -0.3, -0.24 } }), "InOut" },
}, { Contact = 9 })

local FLICK_BACK = with(READY, {
	Root = { -10, 44, 0, 0, -0.32, -0.5 },
	Waist = { -4, 26, 0 },
	RightHand = { 0.05, 4.05, -2.85, 1, -0.2, 0.1 },
	LeftHand = { -0.95, 3.1, -0.3, -1, 0, 0.7 },
	RightWrist = { 0, 0, 16 },
	LeftFoot = { -0.5, -0.5, 0, -20, 20 },
	RightFoot = { 0.5, -0.35, 0, -48, 10 },
})
local M1_2 = clip(22, {
	{ 0, with(READY, { Root = { -8, -44, 0, 0, -0.3, -0.24 } }) },
	{ 5, with(READY, { Root = { -6, -56, 0, 0, -0.3, -0.1 }, RightHand = { 1.0, 3.35, -0.2, 1, 0, 0.8 } }), "Out" },
	{ 9, FLICK_BACK, "In" },
	{ 11, with(FLICK_BACK, { RightHand = { 0.3, 4.1, -2.75, 1, -0.2, 0.1 }, RightWrist = { 0, 0, -20 } }), "Out" },
	{ 22, with(READY, { Root = { -8, 24, 0, 0, -0.32, -0.3 }, Waist = { 0, 10, 0 } }), "InOut" },
}, { Contact = 9 })

-- The other elbow, stepping in: short, high, all shoulder.
local ELBOW = {
	Root = { -14, -66, 0, 0, -0.46, -0.85 },
	Waist = { -6, -34, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { 0.5, 4.35, -0.85, -0.5, 0.15, -1 },
	RightHand = { 1.0, 3.2, 0.1, 1, 0, 0.8 },
	LeftFoot = { -0.4, -1.35, 0, 0, -10 },
	RightFoot = { 0.6, 0.85, 0, -46, -40 },
}
local M1_3 = clip(25, {
	{ 0, with(READY, { Root = { -8, 24, 0, 0, -0.32, -0.3 }, Waist = { 0, 10, 0 } }) },
	{
		6,
		with(READY, {
			Root = { -6, 30, 0, 0, -0.44, -0.1 },
			Waist = { -2, 24, 0 },
			LeftHand = { -0.9, 4.3, -0.4, -1, -0.1, 0.5 },
		}),
		"Out",
	},
	{ 10, ELBOW, "In" },
	{ 13, with(ELBOW, { Root = { -14, -76, 0, 0, -0.48, -0.95 } }), "Out" },
	{ 25, with(READY, { Root = { -8, -40, 0, 0, -0.32, -0.2 } }), "InOut" },
}, { Contact = 10, Face = "Fierce" })

-- Once round, and the heel arrives last.
local COILED = with(READY, {
	Root = { -10, -110, 0, 0, -0.42, 0 },
	Waist = { -6, -34, 0 },
	Look = { -4, 40, 0 },
	LeftHand = { -0.2, 3.7, -1.0, -1, -0.2, 0.2 },
	RightHand = { 0.7, 3.5, -0.6, 1, -0.2, 0.2 },
	LeftFoot = { -0.1, -0.35, 0, -24, -60 },
	RightFoot = { 0.3, 0.7, 0.35, -50, -80 },
})
local HEEL = {
	Root = { 26, -250, 10, 0, -0.16, -0.35 },
	Waist = { 10, -20, 0 },
	Look = { 0, 0, 0 },
	LeftArm = { 30, 0, -64, 50 },
	RightArm = { -10, 0, 58, 40 },
	LeftFoot = { 0.05, 0.1, 0, -14, -170 },
	RightFoot = { 0.15, -2.35, 3.35, 60, 176 },
}
local M1_4 = clip(42, {
	{ 0, with(READY, { Root = { -8, -40, 0, 0, -0.32, -0.2 } }) },
	{ 8, COILED, "InOut" },
	{ 14, HEEL, "In" },
	{
		18,
		with(HEEL, { Root = { 22, -290, 8, 0, -0.2, -0.35 }, RightFoot = { 1.5, -1.7, 2.6, 40, 130 } }),
		"Out",
	},
	{ 26, with(READY, { Root = { -10, -372, 0, 0, -0.44, 0 } }), "InOut" },
	{ 42, with(READY, { Root = { -7, -386, 0, 0, -0.24, -0.14 } }), "InOut" },
}, { Contact = 14, Faces = { { 8, "Fierce" }, { 24, "Smug" }, { 38, "Calm" } } })

-- A knee, rising with the whole body behind it.
local KNEE = {
	Root = { 8, 22, 0, 0, 0.5, -0.45 },
	Waist = { -8, 10, 0 },
	Look = { 16, 0, 0 },
	LeftHand = { -1.35, 3.3, 0.35, -1, 0.2, 0.6 },
	RightHand = { 1.2, 3.1, 0.55, 1, 0.2, 0.6 },
	LeftLeg = { -12, 0, 2, -14, -40 },
	RightLeg = { 124, 0, -6, -128, -20 },
}
local M1_Uppercut = clip(42, {
	{ 0, with(READY, { Root = { -8, -40, 0, 0, -0.32, -0.2 } }) },
	{
		9,
		with(READY, {
			Root = { -30, -20, 0, 0, -0.92, 0.05 },
			Waist = { -14, 0, 0 },
			Look = { 12, 0, 0 },
			LeftHand = { -0.55, 3.7, -1.9, -1, 0, 0 },
			RightHand = { 0.6, 3.7, -1.85, 1, 0, 0 },
			RightFoot = { 0.6, 0.9, 0, -48, -14 },
		}),
		"Out",
	},
	{ 14, KNEE, "In" },
	{ 24, with(KNEE, { Root = { 14, 30, 0, 0, 0.62, -0.4 }, RightLeg = { 112, 0, -6, -120, -20 } }), "Out" },
	{ 42, READY, "InOut" },
}, { Contact = 14, Faces = { { 10, "Fierce" }, { 28, "Smug" }, { 38, "Calm" } } })

-- Both heels.
local TUCKED = {
	Root = { -10, 0, 0, 0, 0.5, 0.2 },
	Waist = { -34, 0, 0 },
	Look = { -20, 0, 0 },
	LeftArm = { 40, 0, -70, 60 },
	RightArm = { 40, 0, 70, 60 },
	LeftLeg = { 120, 0, -4, -136, 10 },
	RightLeg = { 120, 0, 4, -136, 10 },
}
local HEELS = {
	Root = { 52, 0, 0, 0, 0.15, 0.1 },
	Waist = { -26, 0, 0 },
	Look = { -26, 0, 0 },
	LeftArm = { 150, 0, -40, 20 },
	RightArm = { 150, 0, 40, 20 },
	LeftLeg = { 24, 0, -3, -4, 30 },
	RightLeg = { 24, 0, 3, -4, 30 },
}
local M1_Downslam = clip(42, {
	{ 0, with(TUCKED, { Root = { -6, 0, 0, 0, 0.2, 0 }, LeftLeg = { 60, 0, -4, -90, 0 } }) },
	{ 10, TUCKED, "Out" },
	{ 14, HEELS, "In" },
	{ 19, with(HEELS, { Root = { 48, 0, 0, 0, -0.4, 0.05 } }), "Out" },
	{
		28,
		with(READY, {
			Root = { -34, 0, 0, 0, -1.1, 0 },
			Waist = { -18, 0, 0 },
			LeftHand = { -0.8, 1.6, -1.5 },
			RightHand = { 1.3, 3.0, 0.4 },
			LeftFoot = { -0.7, -0.6, 0, 0, 10 },
			RightFoot = { 0.75, 0.6, 0, -40, -10 },
		}),
		"InOut",
	},
	{ 42, READY, "InOut" },
}, { Contact = 14, Faces = { { 10, "Fierce" }, { 30, "Calm" } } })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
