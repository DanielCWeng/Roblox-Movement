--!nonstrict
--[[
	The Pigeon's string: a slap with one wing, a slap with the other, one peck, and then both feet. Contact frames are the
	startups in shared/Characters/Pigeon.
]]

local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local Steady = require("./Steady")

local clip, with = Steady.clip, Posture.with

-- The right wing, from behind its back all the way across.
local DRAWN = with(READY, {
	Root = { -14, -46, 0, 0, -0.24, 0.1 },
	Waist = { 6, -28, 0 },
	Look = { 0, 30, 0 },
	RightArm = { -26, 0, 88, 10 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.5, -0.5, 0, 0, 10 },
	RightFoot = { 0.5, 0.6, 0, -20, -24 },
})
local ACROSS = with(READY, {
	Root = { -24, 40, 0, 0, -0.34, -0.5 },
	Waist = { -2, 26, 0 },
	Look = { 0, 0, 0 },
	RightArm = { 96, 0, 34, 6 },
	RightWrist = { 10, 0, 0 },
	LeftArm = { -30, 0, -24, 16 },
	LeftFoot = { -0.5, -0.9, 0, 0, 14 },
	RightFoot = { 0.5, 0.9, 0, -44, -10 },
	Neck = { 0, 0.15, -0.1 },
})
local LEFT_DRAWN, LEFT_ACROSS = Posture.mirror(DRAWN), Posture.mirror(ACROSS)
LEFT_ACROSS.Neck = ACROSS.Neck
local AFTER = with(ACROSS, { Root = { -22, 48, 0, 0, -0.36, -0.54 }, RightArm = { 92, 0, 6, 10 } })
local LEFT_AFTER = Posture.mirror(AFTER)
LEFT_AFTER.Neck = nil
local M1_1 = clip(24, {
	{ 0, READY },
	{ 6, DRAWN, "Out" },
	{ 11, ACROSS, "In" },
	{ 14, AFTER, "Out" },
	{ 24, with(READY, { Root = { -20, 20, 0, 0, -0.24, -0.3 } }), "InOut" },
}, { Contact = 11, Face = "Fierce" })
local M1_2 = clip(24, {
	{ 0, with(READY, { Root = { -20, 20, 0, 0, -0.24, -0.3 } }) },
	{ 6, LEFT_DRAWN, "Out" },
	{ 11, LEFT_ACROSS, "In" },
	{ 14, LEFT_AFTER, "Out" },
	{ 24, with(READY, { Root = { -20, -14, 0, 0, -0.24, -0.3 } }), "InOut" },
}, { Contact = 11, Face = "Fierce" })

-- Everything goes back, and then the head comes.
local COCKED = with(READY, {
	Root = { 8, 0, 0, 0, -0.12, 0.2 },
	Waist = { 22, 0, 0 },
	Look = { -6, 0, 0 },
	LeftArm = { -44, 0, -30, 20 },
	RightArm = { -44, 0, 30, 20 },
	LeftFoot = { -0.5, -0.6, 0, 0, 10 },
	RightFoot = { 0.5, 0.5, 0, -10, -10 },
	Neck = { 0, 0, 0.35 },
})
local PECKED = with(READY, {
	Root = { -50, 0, 0, 0, -0.5, -0.8 },
	Waist = { -8, 0, 0 },
	Look = { -14, 0, 0 },
	LeftArm = { -86, 0, -22, 10 },
	RightArm = { -86, 0, 22, 10 },
	LeftFoot = { -0.5, -1.1, 0, 0, 8 },
	RightFoot = { 0.5, 0.9, 0, -48, -8 },
	Neck = { 0, 0.55, -0.1 },
})
local M1_3 = clip(25, {
	{ 0, with(READY, { Root = { -20, -14, 0, 0, -0.24, -0.3 } }) },
	{ 6, COCKED, "Out" },
	{ 10, PECKED, "In" },
	{ 13, with(PECKED, { Neck = { 0, 0.4, 0 } }), "Out" },
	{ 25, with(READY, { Root = { -20, 0, 0, 0, -0.26, -0.2 } }), "InOut" },
}, { Contact = 10, Face = "Fierce" })

-- Up on nothing but indignation, and both feet at once.
local GATHERS = with(READY, {
	Root = { -30, 0, 0, 0, -0.8, 0.1 },
	LeftArm = { -60, 0, -60, 20 },
	RightArm = { -60, 0, 60, 20 },
	Neck = { 0, -0.15, 0 },
})
local KICKS = {
	Root = { 46, 0, 0, 0, 0.55, -0.5 },
	Waist = { -16, 0, 0 },
	Look = { 0, 0, 0 },
	LeftArm = { 0, 0, -118, 8 },
	RightArm = { 0, 0, 118, 8 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftLeg = { 66, 0, -6, -6, 20 },
	RightLeg = { 66, 0, 6, -6, 20 },
}
local LANDS =
	with(READY, { Root = { -34, 0, 0, 0, -0.62, 0 }, LeftArm = { -30, 0, -70, 12 }, RightArm = { -30, 0, 70, 12 } })
local M1_4 = clip(44, {
	{ 0, with(READY, { Root = { -20, 0, 0, 0, -0.26, -0.2 } }) },
	{ 8, GATHERS, "Out" },
	{
		13,
		with(KICKS, {
			LeftLeg = { 96, 0, -6, -100, 10 },
			RightLeg = { 96, 0, 6, -100, 10 },
			LeftArm = { 0, 0, -40, 8 },
			RightArm = { 0, 0, 40, 8 },
		}),
		"InOut",
	},
	{ 16, KICKS, "In" },
	{ 21, with(KICKS, { Root = { 40, 0, 0, 0, 0.45, -0.6 } }), "Out" },
	{ 30, LANDS, "InOut" },
	{ 44, READY, "InOut" },
}, { Contact = 16, Face = "Shout" })
-- One beat of both wings from below; whoever stands in front goes up with the dust.
local M1_Uppercut = clip(44, {
	{ 0, with(READY, { Root = { -20, 0, 0, 0, -0.26, -0.2 } }) },
	{ 9, with(GATHERS, { LeftArm = { 40, 0, -20, 20 }, RightArm = { 40, 0, 20, 20 } }), "Out" },
	{
		16,
		with(READY, {
			Root = { 12, 0, 0, 0, 0.1, -0.3 },
			Waist = { 16, 0, 0 },
			Look = { 20, 0, 0 },
			LeftArm = { 150, 0, -26, 4 },
			RightArm = { 150, 0, 26, 4 },
			LeftWrist = { 20, 0, 0 },
			RightWrist = { 20, 0, 0 },
			LeftFoot = { -0.5, -0.4, 0, -50, 8 },
			RightFoot = { 0.5, 0.2, 0, -50, -8 },
			Neck = { 0, 0.4, 0 },
		}),
		"In",
	},
	{
		24,
		with(READY, {
			Root = { 8, 0, 0, 0, 0, -0.2 },
			Waist = { 16, 0, 0 },
			Look = { 24, 0, 0 },
			LeftArm = { 160, 0, -40, 4 },
			RightArm = { 160, 0, 40, 4 },
		}),
		"Out",
	},
	{ 44, READY, "InOut" },
}, { Contact = 16, Face = "Fierce" })
-- Belly first. There is a lot of belly.
local FLOPS = {
	Root = { -84, 0, 0, 0, -1.3, -0.5 },
	Waist = { 10, 0, 0 },
	Look = { 10, 0, 0 },
	LeftArm = { 20, 0, -104, 4 },
	RightArm = { 20, 0, 104, 4 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftLeg = { -10, 0, -16, -20, -50 },
	RightLeg = { -10, 0, 16, -20, -50 },
}
local M1_Downslam = clip(43, {
	{
		0,
		with(
			KICKS,
			{ Root = { 0, 0, 0, 0, 0.2, 0 }, LeftLeg = { 30, 0, -6, -60, -20 }, RightLeg = { 30, 0, 6, -60, -20 } }
		),
	},
	{
		11,
		with(FLOPS, { Root = { -30, 0, 0, 0, 0.4, 0 }, LeftArm = { 0, 0, -150, 4 }, RightArm = { 0, 0, 150, 4 } }),
		"Out",
	},
	{ 16, with(FLOPS, { Root = { -84, 0, 0, 0, 0, -0.3 } }), "In" },
	{ 20, FLOPS, "In" },
	{ 28, with(FLOPS, { Root = { -80, 0, 0, 0, -1.26, -0.5 } }), "Out" },
	{ 43, READY, "InOut" },
}, { Contact = 16, Face = "Shout" })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
