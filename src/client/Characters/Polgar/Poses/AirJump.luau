--!nonstrict
-- Polgar in the air: one knee up, arms wide, looking for the next place to catch.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local RISES = {
	Root = { -6, -14, 0, 0, 0, 0 },
	Waist = { 6, -4, 0 },
	Look = { 12, 0, 0 },
	LeftArm = { -20, 0, -50, 26 },
	RightArm = { 40, 0, 46, 40 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { 10, 0, 0 },
	LeftLeg = { 78, 0, -2, -96, -20 },
	RightLeg = { -14, 0, 4, -18, -40 },
}
local Jump = clip(20, {
	{ 0, with(RISES, { LeftLeg = { 50, 0, -2, -60, -20 }, LeftArm = { 30, 0, -40, 26 } }) },
	{ 8, RISES, "Out" },
	{ 20, with(RISES, { LeftLeg = { 66, 0, -2, -84, -20 } }), "InOut" },
}, { Face = "Calm" })
local FALLS = {
	Root = { -16, -10, 0, 0, 0, 0 },
	Waist = { 4, -4, 0 },
	Look = { -14, 0, 0 },
	LeftArm = { 18, 0, -78, 24 },
	RightArm = { -22, 0, 74, 24 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -72, 0, 0 },
	LeftLeg = { 40, 0, -4, -52, -10 },
	RightLeg = { -8, 0, 6, -44, -30 },
}
local Fall = clip(48, {
	{ 0, FALLS },
	{ 24, with(FALLS, { LeftArm = { 10, 0, -86, 20 }, RightArm = { -30, 0, 82, 20 } }), "InOut" },
	{ 48, FALLS, "InOut" },
}, { Looped = true, Face = "Calm" })
-- The second jump is a short pull on a cord nobody sees the end of: one arm up, a jerk, both knees after it.
local PULLS_UP = {
	Root = { 8, -20, -8, 0, 0.1, 0 },
	Waist = { 8, -10, -8 },
	Look = { 26, 0, 0 },
	RightArm = { 172, 0, 8, 6 },
	LeftArm = { -24, 0, -34, 30 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -70, 0, 0 },
	LeftLeg = { 8, 0, -2, -24, -40 },
	RightLeg = { -20, 0, 2, -30, -40 },
}
local AirJump = clip(30, {
	{ 0, PULLS_UP },
	{
		7,
		with(PULLS_UP, {
			Root = { -10, 40, 0, 0, 0.35, 0 },
			RightArm = { 70, 0, 40, 90 },
			LeftLeg = { 104, 0, -4, -120, -20 },
			RightLeg = { 92, 0, 4, -124, -20 },
		}),
		"Out",
	},
	{ 18, with(RISES, { Root = { -14, -30, 0, 0, 0.1, 0 }, Spin = { 360 } }), "InOut" },
	{ 30, with(FALLS, { Root = { -14, -10, 0, 0, 0, 0 } }), "InOut" },
}, { Face = "Smug" })

return { Jump = Jump, Fall = Fall, AirJump = AirJump }
