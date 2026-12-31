--!nonstrict
--[[
	Polgar on a cord: throwing it, hanging on it, flying along it. HookSwing isn't played by the clock: its first half is the way
	down and its second half the way up, and Effects/Hook puts it where the cord is.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- The reel hand comes from the hip and points at the place.
local DRAWN = with(READY, {
	Root = { -8, -40, 0, 0, -0.34, 0.05 },
	Waist = { 0, -22, 0 },
	Look = { 6, 0, 0 },
	RightHand = { 1.15, 2.5, 0.25, 1, 0.2, 0.7 },
	RightWrist = { 10, 0, 0 },
	LeftHand = { -0.7, 3.7, -1.6, -1, -0.2, 0.3 },
})
local THROWN = {
	Root = { -16, 40, 0, 0, -0.3, -0.5 },
	Waist = { 4, 28, 0 },
	Look = { 10, 0, 0 },
	RightHand = { 0.45, 5.1, -2.65, 1, -0.2, 0.2 },
	LeftHand = { -1.4, 2.7, 0.6, -1, 0.1, 0.6 },
	RightWrist = { -20, 0, 0 },
	LeftWrist = { -72, 0, 0 },
	LeftFoot = { -0.45, 0.7, 0, -40, 14 },
	RightFoot = { 0.45, -1.1, 0, 0, -4 },
}
local Hook = clip(29, {
	{ 0, READY },
	{ 4, DRAWN, "Out" },
	{ 9, THROWN, "In" },
	{
		13,
		with(THROWN, { Root = { -10, 34, 0, 0, -0.26, -0.35 }, RightHand = { 0.55, 4.7, -2.3, 1, -0.2, 0.2 } }),
		"Out",
	},
	{ 29, READY, "InOut" },
}, { Contact = 9, Face = "Calm" })

-- Pulled off her feet by one arm, everything else still behind.
local PULLED = {
	Root = { -66, -14, 0, 0, 0.1, -0.3 },
	Waist = { 16, -6, 0 },
	Look = { 4, 0, 0 },
	RightArm = { 158, 0, 10, 4 },
	LeftArm = { -38, 0, -26, 20 },
	RightWrist = { -30, 0, 0 },
	LeftWrist = { -72, 0, 0 },
	LeftLeg = { -10, 0, -3, -24, -46 },
	RightLeg = { 24, 0, 3, -62, -46 },
}
local DRAWS_ON = with(THROWN, {
	Root = { -24, 24, 0, 0, -0.5, 0 },
	RightHand = { 0.5, 4.4, -2.0, 1, -0.2, 0.2 },
})
-- The left blade is already round when she gets there.
local CUTS_THROUGH = {
	Root = { -26, 74, 0, 0, -0.2, -0.8 },
	Waist = { -6, 30, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.9, 4.2, -1.3, -1, 0, 0.3 },
	RightHand = { 0.7, 3.4, -0.9, 1, 0, 0.6 },
	LeftWrist = { -80, 0, 0 },
	RightWrist = { 10, 0, 0 },
	LeftFoot = { -0.5, 1.4, 0.1, -58, 20 },
	RightFoot = { 0.5, -1.4, 0, 0, 0 },
}
local HookZip = clip(47, {
	{ 0, THROWN },
	{ 6, DRAWS_ON, "Out" },
	{ 9, PULLED, "In" },
	{ 24, with(PULLED, { Root = { -58, 30, 0, 0, 0.1, -0.3 }, LeftArm = { 40, 0, 40, 40 } }), "InOut" },
	{ 30, CUTS_THROUGH, "In" },
	{ 36, with(CUTS_THROUGH, { Root = { -24, 88, 0, 0, -0.3, -0.9 } }), "Out" },
	{ 47, READY, "InOut" },
}, { Faces = { { 0, "Calm" }, { 24, "Fierce" }, { 40, "Smug" } } })
local HookPull = clip(28, {
	{ 0, THROWN },
	{ 4, PULLED, "In" },
	{ 20, with(PULLED, { Root = { -52, -14, 0, 0, 0.1, -0.2 } }), "InOut" },
	{
		28,
		with(PULLED, {
			Root = { -10, 0, 0, 0, 0, 0 },
			RightArm = { 110, 0, 20, 70 },
			LeftLeg = { 86, 0, -3, -100, -10 },
			RightLeg = { 54, 0, 3, -80, -20 },
		}),
		"Out",
	},
}, { Face = "Calm" })

------------------------------------------------------------------------------------------------
-- The swing. 0: the cord is far ahead and over her. 30: right under it, the fastest. 60: it is behind, and she flies
------------------------------------------------------------------------------------------------

-- The arm is where her body points, so that it lies on the cord whatever the angle is.
local HANGS = {
	Waist = { 6, -8, 0 },
	Look = { 0, 0, 0 },
	RightArm = { 176, 0, 7, 3 },
	RightWrist = { -60, 0, 0 },
	LeftArm = { -30, 0, -40, 20 },
	LeftWrist = { -72, 0, 0 },
}
local HookSwing = clip(60, {
	{
		0,
		with(HANGS, {
			Root = { -58, -8, 0, 0, 0, 0 },
			Look = { 6, 0, 0 },
			LeftLeg = { -8, 0, -3, -30, -46 },
			RightLeg = { 18, 0, 3, -66, -46 },
		}),
	},
	{
		20,
		with(HANGS, {
			Root = { -34, -14, 0, 0, 0, 0 },
			LeftLeg = { 6, 0, -3, -16, -46 },
			RightLeg = { -16, 0, 3, -40, -46 },
		}),
		"InOut",
	},
	{
		32,
		with(HANGS, {
			Root = { -8, -18, 0, 0, 0, 0 },
			LeftArm = { -10, 0, -62, 14 },
			LeftLeg = { 52, 0, -3, -34, -30 },
			RightLeg = { -10, 0, 3, -26, -46 },
		}),
		"InOut",
	},
	{
		60,
		with(HANGS, {
			Root = { 46, -14, 0, 0, 0, 0 },
			Waist = { 0, -8, 0 },
			LeftArm = { 40, 0, -66, 10 },
			LeftLeg = { 70, 0, -3, -14, -30 },
			RightLeg = { 40, 0, 3, -44, -40 },
		}),
		"InOut",
	},
}, { Face = "Calm" })
-- Off the cord: she lets go behind her and turns once in the air, for the joy of it.
local SwingOff = clip(34, {
	{
		0,
		{
			Root = { 30, -14, 0, 0, 0, 0 },
			Waist = { 4, -8, 0 },
			Look = { 8, 0, 0 },
			RightArm = { 150, 0, 24, 10 },
			LeftArm = { 40, 0, -66, 10 },
			LeftLeg = { 70, 0, -3, -14, -30 },
			RightLeg = { 40, 0, 3, -44, -40 },
		},
	},
	{
		14,
		{
			Root = { -8, 160, 0, 0, 0.1, 0 },
			Waist = { 8, 0, 0 },
			Look = { 0, 40, 0 },
			LeftArm = { 20, 0, -84, 8 },
			RightArm = { 20, 0, 84, 8 },
			LeftWrist = { -72, 0, 0 },
			RightWrist = { -72, 0, 0 },
			LeftLeg = { 62, 0, -4, -80, -30 },
			RightLeg = { 10, 0, 4, -30, -46 },
		},
		"InOut",
	},
	{
		34,
		{
			Root = { -16, 335, 0, 0, 0, 0 },
			Waist = { 4, -4, 0 },
			Look = { -10, 0, 0 },
			LeftArm = { 18, 0, -78, 24 },
			RightArm = { -22, 0, 74, 24 },
			LeftWrist = { -72, 0, 0 },
			RightWrist = { -72, 0, 0 },
			LeftLeg = { 40, 0, -4, -52, -10 },
			RightLeg = { -8, 0, 6, -44, -30 },
		},
		"InOut",
	},
}, { Face = "Smug" })

return { Hook = Hook, HookZip = HookZip, HookPull = HookPull, HookSwing = HookSwing, SwingOff = SwingOff }
