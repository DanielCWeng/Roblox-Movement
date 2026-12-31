--!nonstrict
--[[
	Little Sis's string: jab, cross, body hook, and an uppercut from the floor. Everything from the hips, the other fist
	always back at the cheek. Contact frames are the startups in shared/Characters/Botez.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready").Younger

local clip, with = Clip.new, Posture.with

local JAB = with(READY, {
	Root = { -16, -46, 0, 0, -0.4, -0.55 },
	Waist = { -4, -18, 0 },
	LeftHand = { -0.02, 4.25, -2.95, -1, -0.5, 0.1 },
	LeftWrist = { 80, 0, 0 },
	RightHand = { 0.55, 4.15, -0.7, 0.9, -0.7, 0.2 },
	LeftFoot = { -0.5, -1.35, 0, 0, 6 },
	RightFoot = { 0.6, 0.6, 0, -48, -26 },
})
local M1_1 = clip(22, {
	{ 0, READY },
	{
		5,
		with(READY, { Root = { -10, -14, 0, 0, -0.4, 0.1 }, LeftHand = { -0.7, 3.9, -1.0, -0.9, -0.7, 0.1 } }),
		"Out",
	},
	{ 9, JAB, "In" },
	{ 11, with(JAB, { Root = { -17, -50, 0, 0, -0.42, -0.65 } }), "Out" },
	{ 22, READY, "InOut" },
}, { Contact = 9, Face = "Fierce" })

local CROSS = with(READY, {
	Root = { -22, 44, 0, 0, -0.46, -0.75 },
	Waist = { -4, 24, 0 },
	RightHand = { 0.05, 4.2, -3.0, 1, -0.5, 0.1 },
	RightWrist = { 80, 0, 0 },
	LeftHand = { -0.6, 4.1, -0.6, -0.9, -0.7, 0.1 },
	LeftFoot = { -0.5, -1.3, 0, 0, 14 },
	RightFoot = { 0.55, 1.0, 0, -58, -6 },
})
local M1_2 = clip(24, {
	{ 0, READY },
	{
		5,
		with(
			READY,
			{ Root = { -12, -46, 0, 0, -0.42, 0 }, Waist = { 0, -20, 0 }, RightHand = { 0.9, 3.8, 0.1, 1, -0.5, 0.4 } }
		),
		"Out",
	},
	{ 9, CROSS, "In" },
	{
		12,
		with(CROSS, { Root = { -24, 54, 0, 0, -0.5, -0.88 }, RightHand = { -0.2, 4.15, -3.05, 1, -0.5, 0.1 } }),
		"Out",
	},
	{ 24, with(READY, { Root = { -14, 6, 0, 0, -0.38, -0.3 } }), "InOut" },
}, { Contact = 9, Face = "Fierce" })

-- To the ribs: down on that side, elbow at a right angle.
local HOOK = with(READY, {
	Root = { -22, -56, -14, 0.2, -0.66, -0.5 },
	Waist = { -2, -34, -8 },
	Look = { 2, 0, 0 },
	LeftHand = { 0.5, 3.2, -2.1, -1, 0.1, -0.5 },
	LeftWrist = { 60, 0, 0 },
	RightHand = { 0.5, 4.0, -0.7, 0.9, -0.7, 0.2 },
	LeftFoot = { -0.7, -0.7, 0, -50, -34 },
	RightFoot = { 0.7, 0.7, 0, 0, -30 },
})
local M1_3 = clip(26, {
	{ 0, with(READY, { Root = { -14, 6, 0, 0, -0.38, -0.3 } }) },
	{
		6,
		with(READY, {
			Root = { -16, 40, 12, -0.3, -0.6, -0.1 },
			Waist = { 0, 28, 6 },
			LeftHand = { -1.7, 3.0, -0.2, -1, 0, 0.6 },
			LeftFoot = { -0.9, -0.3, 0, 0, 20 },
		}),
		"Out",
	},
	{ 10, HOOK, "In" },
	{
		13,
		with(HOOK, { Root = { -20, -72, -14, 0.25, -0.64, -0.5 }, LeftHand = { 1.1, 3.3, -1.8, -1, 0.1, -0.5 } }),
		"Out",
	},
	{ 26, with(READY, { Root = { -16, -34, 0, 0, -0.46, -0.2 } }), "InOut" },
}, { Contact = 10, Face = "Shout" })

-- Up from the floor with everything, on her toes at the end.
local RISING = {
	Root = { 12, 38, 0, 0, 0.16, -0.5 },
	Waist = { 14, 26, 0 },
	Look = { 16, 0, 0 },
	RightHand = { 0.05, 5.5, -1.9, 1, -0.6, -0.4 },
	LeftHand = { -0.8, 3.6, -0.4, -0.9, -0.6, 0.3 },
	RightWrist = { -10, 0, 0 },
	LeftWrist = { 24, 0, 0 },
	LeftFoot = { -0.5, -0.9, 0.1, -36, 14 },
	RightFoot = { 0.5, 0.6, 0.2, -66, -6 },
}
local COILED = {
	Root = { -34, -52, 10, 0.1, -1.05, 0 },
	Waist = { -8, -30, 6 },
	Look = { 6, 0, 0 },
	RightHand = { 1.0, 2.0, -0.2, 1, 0, 0.7 },
	LeftHand = { -0.4, 3.6, -1.5, -0.9, -0.7, 0.1 },
	LeftWrist = { 24, 0, 0 },
	LeftFoot = { -0.6, -0.9, 0, 0, 10 },
	RightFoot = { 0.7, 0.8, 0, -44, -26 },
}
local M1_4 = clip(38, {
	{ 0, with(READY, { Root = { -16, -34, 0, 0, -0.46, -0.2 } }) },
	{ 9, COILED, "Out" },
	{ 14, RISING, "In" },
	{ 18, with(RISING, { Root = { 18, 50, 0, 0, 0.3, -0.5 }, RightHand = { -0.3, 6.0, -1.4, 1, -0.6, -0.4 } }), "Out" },
	{ 38, READY, "InOut" },
}, { Contact = 14, Face = "Shout" })
local M1_Uppercut = clip(38, {
	{ 0, with(READY, { Root = { -16, -34, 0, 0, -0.46, -0.2 } }) },
	{ 9, with(COILED, { Root = { -40, -62, 10, 0.1, -1.2, 0 } }), "Out" },
	{ 14, RISING, "In" },
	{
		20,
		with(RISING, {
			Root = { 22, 60, 0, 0, 0.5, -0.4 },
			RightHand = { -0.3, 6.4, -1.0, 1, -0.6, -0.4 },
			LeftFoot = { -0.5, -0.3, 0.5, -50, 14 },
			RightFoot = { 0.5, 0.6, 0.7, -70, -6 },
		}),
		"Out",
	},
	{ 38, READY, "InOut" },
}, { Contact = 14, Face = "Shout" })

-- Both fists as one hammer.
local HAMMER = {
	Root = { 14, 0, 0, 0, 0.1, 0 },
	Waist = { 20, 0, 0 },
	Look = { -20, 0, 0 },
	LeftArm = { 186, 0, 12, 30 },
	RightArm = { 186, 0, -12, 30 },
	LeftLeg = { 50, 0, -6, -96, -10 },
	RightLeg = { 30, 0, 6, -90, -20 },
}
local M1_Downslam = clip(34, {
	{ 0, READY },
	{ 9, HAMMER, "Out" },
	{
		14,
		with(HAMMER, {
			Root = { -40, 0, 0, 0, 0, -0.3 },
			Waist = { -28, 0, 0 },
			Look = { -30, 0, 0 },
			LeftArm = { 46, 0, 8, 6 },
			RightArm = { 46, 0, -8, 6 },
		}),
		"In",
	},
	{
		18,
		with(HAMMER, {
			Root = { -48, 0, 0, 0, 0, -0.3 },
			Waist = { -30, 0, 0 },
			Look = { -30, 0, 0 },
			LeftArm = { 16, 0, 8, 6 },
			RightArm = { 16, 0, -8, 6 },
		}),
		"Out",
	},
	{ 34, READY, "InOut" },
}, { Contact = 14, Face = "Shout" })

return {
	["M1_1:Younger"] = M1_1,
	["M1_2:Younger"] = M1_2,
	["M1_3:Younger"] = M1_3,
	["M1_4:Younger"] = M1_4,
	["M1_Uppercut:Younger"] = M1_Uppercut,
	["M1_Downslam:Younger"] = M1_Downslam,
}
