--!nonstrict
--[[
	Big Sister's string: she keeps one hand at her hip and uses her legs. A push, a snap to the side, one round with the heel, and
	the heel from above. She stands on the other leg as if it were easy. Contact frames are the startups in the data.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready").Elder

local clip, with = Clip.new, Posture.with

-- Legs in the air are angles: { forward, turn, out, knee, ankle }.
local PUSH = {
	Root = { 18, -14, 0, 0, -0.1, -0.2 },
	Waist = { -12, 10, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.36, 2.8, 0.1, -1, 0, 0.5 },
	RightHand = { 1.0, 3.5, -0.9, 0.5, -1, 0.2 },
	RightLeg = { 98, 0, 4, -6, 14 },
	LeftFoot = { -0.2, 0.1, 0, 0, 24 },
}
local CHAMBER = with(PUSH, { Root = { 6, -20, 0, 0, -0.14, 0.1 }, RightLeg = { 104, 0, 4, -118, 0 } })
local M1_1 = clip(24, {
	{ 0, READY },
	{ 6, CHAMBER, "Out" },
	{ 10, PUSH, "In" },
	{ 13, with(PUSH, { Root = { 21, -14, 0, 0, -0.1, -0.42 } }), "Out" },
	{
		24,
		with(READY, {
			RightFoot = { 0.4, -0.7, 0, 0, -10 },
			LeftFoot = { -0.4, 0.5, 0, 0, 40 },
			Root = { 0, 30, 0, 0, -0.1, 0 },
		}),
		"InOut",
	},
}, { Contact = 10, Face = "Calm" })

-- Side on, the hip turned over, the whole of her one line from heel to head.
local SNAP = {
	Root = { 0, -88, -32, 0.1, -0.12, -0.2 },
	Waist = { 0, 24, 10 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.6, 3.5, -0.9, -0.5, -1, 0 },
	RightHand = { 0.4, 3.0, 0.9, 1, 0, 0.5 },
	LeftLeg = { 6, 0, -60, -4, 10 },
	RightFoot = { 0.1, 0.1, 0, 0, -70 },
}
local M1_2 = clip(25, {
	{ 0, with(READY, { Root = { 0, 30, 0, 0, -0.1, 0 } }) },
	{ 6, with(SNAP, { Root = { 0, -60, -10, 0, -0.16, 0.1 }, LeftLeg = { 62, 0, -34, -120, 0 } }), "Out" },
	{ 10, SNAP, "In" },
	{ 13, with(SNAP, { Root = { 0, -86, -36, 0.1, -0.12, -0.4 } }), "Out" },
	{ 25, READY, "InOut" },
}, { Contact = 10, Face = "Calm" })

-- Once round; the heel comes last.
local HEEL = {
	Root = { 4, -50, 24, 0, -0.1, -0.25 },
	Waist = { 6, 30, -8 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.3, 3.4, -0.9, -1, -0.2, 0.2 },
	RightHand = { 1.5, 3.7, 0.4, 1, -0.2, 0.4 },
	RightLeg = { 58, 0, 62, -10, 20 },
	LeftFoot = { 0, 0.05, 0, -14, 10 },
}
local M1_3 = clip(30, {
	{ 0, READY },
	{
		6,
		with(READY, {
			Root = { -4, 60, 0, 0, -0.26, 0 },
			Waist = { 0, 40, 0 },
			Look = { 0, -50, 0 },
			RightHand = { 0.2, 3.6, -1.1, 1, -0.2, 0.2 },
		}),
		"Out",
	},
	{ 11, with(HEEL, { Spin = { 360 } }), "In" },
	{ 15, with(HEEL, { Root = { 4, 20, 18, 0, -0.1, -0.25 }, RightLeg = { 30, 0, 58, -20, 20 } }), "Out" },
	{ 30, READY, "InOut" },
}, { Contact = 11, Face = "Fierce" })

-- The heel over her own head, and down.
local OVER = {
	Root = { 18, -8, 0, 0, 0.02, 0 },
	Waist = { -20, 6, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.7, 3.6, 0, -1, 0, 0.3 },
	RightHand = { 1.7, 3.6, 0.1, 1, 0, 0.3 },
	RightLeg = { 164, 0, 2, -8, 20 },
	LeftFoot = { -0.2, 0.05, 0, -26, 10 },
}
local DOWN = {
	Root = { -22, -12, 0, 0, -0.62, -0.6 },
	Waist = { -14, 4, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -1.5, 3.3, 0.2, -1, 0, 0.5 },
	RightHand = { 1.4, 3.5, 0.4, 1, 0, 0.5 },
	RightFoot = { 0.3, -1.9, 0, 0, 0 },
	LeftFoot = { -0.4, 1.0, 0, -52, 14 },
}
local M1_4 = clip(40, {
	{ 0, READY },
	{ 10, OVER, "Out" },
	{ 15, DOWN, "In" },
	{ 19, with(DOWN, { Root = { -26, -12, 0, 0, -0.7, -0.65 } }), "Out" },
	{ 40, READY, "InOut" },
}, { Contact = 15, Face = "Fierce" })
-- The same leg the other way: off the floor with the tip of the shoe.
local M1_Uppercut = clip(40, {
	{ 0, READY },
	{ 9, with(READY, { Root = { -20, -30, 0, 0, -0.6, 0.1 }, RightFoot = { 0.5, 1.4, 0, -60, -20 } }), "Out" },
	{ 14, with(OVER, { RightLeg = { 140, 0, 2, -4, -20 } }), "In" },
	{
		19,
		with(OVER, {
			Root = { 28, -8, 0, 0, 0.35, 0.1 },
			RightLeg = { 172, 0, 2, -4, -20 },
			LeftFoot = { -0.2, 0.05, 0.4, -50, 10 },
		}),
		"Out",
	},
	{ 40, READY, "InOut" },
}, { Contact = 14, Face = "Fierce" })
local M1_Downslam = clip(34, {
	{ 0, READY },
	{
		9,
		{
			Root = { 24, 0, 0, 0, 0.1, 0 },
			Waist = { -10, 0, 0 },
			Look = { -20, 0, 0 },
			LeftArm = { -20, 0, -70, 20 },
			RightArm = { -20, 0, 70, 20 },
			RightLeg = { 160, 0, 0, -10, 20 },
			LeftLeg = { -6, 0, -4, -40, -20 },
		},
		"Out",
	},
	{
		14,
		{
			Root = { -28, 0, 0, 0, 0, -0.2 },
			Waist = { -16, 0, 0 },
			Look = { -20, 0, 0 },
			LeftArm = { -30, 0, -60, 20 },
			RightArm = { -30, 0, 60, 20 },
			RightLeg = { 34, 0, 0, 0, 20 },
			LeftLeg = { -10, 0, -4, -80, -20 },
		},
		"In",
	},
	{ 34, READY, "InOut" },
}, { Contact = 14, Face = "Fierce" })

return {
	["M1_1:Elder"] = M1_1,
	["M1_2:Elder"] = M1_2,
	["M1_3:Elder"] = M1_3,
	["M1_4:Elder"] = M1_4,
	["M1_Uppercut:Elder"] = M1_Uppercut,
	["M1_Downslam:Elder"] = M1_Downslam,
}
