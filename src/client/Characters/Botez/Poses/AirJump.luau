--!nonstrict
--[[
	Their second jump: a foot in two hands that are suddenly there, and up. Whoever is out plays AirJump, the other one GivesLegUp,
	a body's height under her (Effects/AirJump); on the way down she looks as if it had been her idea.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- One foot in the hands, the other knee already on its way.
local STEPS = {
	Root = { -14, 0, 0, 0, -0.3, 0 },
	Waist = { -8, 0, 0 },
	Look = { -20, 0, 0 },
	LeftArm = { -34, 0, -58, 24 },
	RightArm = { -34, 0, 58, 24 },
	LeftLeg = { 100, 0, -6, -128, -10 },
	RightLeg = { 34, 0, 4, -66, 10 },
}
local THROWN = {
	Root = { 12, 0, 0, 0, 0.3, 0 },
	Waist = { 8, 0, 0 },
	Look = { 22, 0, 0 },
	LeftArm = { 160, 0, -34, 12 },
	RightArm = { 160, 0, 34, 12 },
	LeftLeg = { 64, 0, -4, -96, -30 },
	RightLeg = { -16, 0, 4, -8, -46 },
}
local FALLS = {
	Root = { -14, 0, 0, 0, 0, 0 },
	Waist = { 2, 0, 0 },
	Look = { -12, 0, 0 },
	LeftArm = { 44, 0, -76, 50 },
	RightArm = { 44, 0, 76, 50 },
	LeftLeg = { 48, 0, -8, -66, -10 },
	RightLeg = { 14, 0, 8, -60, -20 },
}
local AirJump = clip(30, {
	{ 0, STEPS },
	{ 4, with(STEPS, { Root = { -8, 0, 0, 0, -0.5, 0 } }), "Out" },
	{ 9, THROWN, "In" },
	{ 18, with(THROWN, { Root = { 4, 0, 0, 0, 0.1, 0 }, LeftLeg = { 70, 0, -4, -104, -30 } }), "InOut" },
	{ 30, FALLS, "InOut" },
}, { Face = "Grin" })

local HANDS_LOW = {
	Root = { -16, 0, 0, 0, -0.7, 0 },
	Waist = { -10, 0, 0 },
	Look = { 40, 0, 0 },
	LeftHand = { -0.28, 3.3, -1.3, -1, -0.5, 0.2 },
	RightHand = { 0.28, 3.3, -1.3, 1, -0.5, 0.2 },
	LeftLeg = { 40, 0, -14, -70, 10 },
	RightLeg = { 40, 0, 14, -70, 10 },
}
local GivesLegUp = clip(24, {
	{ 0, HANDS_LOW },
	{ 4, with(HANDS_LOW, { Root = { -20, 0, 0, 0, -0.95, 0 } }), "Out" },
	{
		9,
		{
			Root = { 6, 0, 0, 0, 0.3, 0 },
			Waist = { 6, 0, 0 },
			Look = { 44, 0, 0 },
			LeftHand = { -0.4, 5.3, -0.5, -1, 0, 0.2 },
			RightHand = { 0.4, 5.3, -0.5, 1, 0, 0.2 },
			LeftLeg = { -4, 0, -8, -8, -30 },
			RightLeg = { -8, 0, 8, -10, -30 },
		},
		"In",
	},
	{
		24, -- and falls away, waving
		{
			Root = { 24, 0, 0, 0, 0, 0 },
			Waist = { 4, 0, 0 },
			Look = { 40, 0, 0 },
			LeftArm = { 120, 0, -40, 20 },
			RightArm = { 170, 0, 30, 30 },
			LeftLeg = { 60, 0, -8, -70, -10 },
			RightLeg = { 30, 0, 10, -50, -20 },
		},
		"Out",
	},
}, { Face = "Fierce" })

return { AirJump = AirJump, GivesLegUp = GivesLegUp }
