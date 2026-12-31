--!nonstrict
-- Tal in the air. The second jump is a step up onto something: there is a pawn under his foot that wasn't there before.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local RISES = {
	Root = { -4, -14, 0, 0, 0, 0 },
	Waist = { 8, 8, 0 },
	Look = { 4, 0, 0 },
	LeftArm = { 30, 0, -58, 40 },
	RightArm = { 30, 0, 62, 30 },
	LeftWrist = { 30, 0, 0 },
	RightWrist = { 40, 0, 0 },
	LeftLeg = { 62, 0, -4, -86, -30 },
	RightLeg = { -12, 0, 4, -20, -44 },
}
local Jump = clip(20, {
	{
		0,
		with(
			RISES,
			{ LeftLeg = { 20, 0, -2, -30, -20 }, LeftArm = { -10, 0, -30, 20 }, RightArm = { -10, 0, 30, 20 } }
		),
	},
	{ 9, RISES, "Out" },
	{ 20, with(RISES, { LeftLeg = { 70, 0, -4, -94, -30 } }), "InOut" },
}, { Face = "Calm" })
-- He comes down under the cape as under an umbrella.
local FALLS = {
	Root = { -6, -8, 0, 0, 0, 0 },
	Waist = { 4, 6, 0 },
	Look = { -12, 0, 0 },
	LeftArm = { 40, 0, -98, 24 },
	RightArm = { 40, 0, 98, 24 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftLeg = { 30, 0, -4, -50, -10 },
	RightLeg = { -4, 0, 4, -34, -24 },
}
local Fall = clip(60, {
	{ 0, FALLS },
	{ 30, with(FALLS, { LeftArm = { 40, 0, -106, 20 }, RightArm = { 40, 0, 106, 20 } }), "InOut" },
	{ 60, FALLS, "InOut" },
}, { Looped = true, Face = "Calm" })

local STEPS = {
	Root = { -14, -10, 0, 0, -0.1, 0 },
	Waist = { -6, 6, 0 },
	Look = { -24, 0, 0 },
	LeftArm = { 20, 0, -40, 40 },
	RightArm = { 50, 0, 30, 60 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 50, 0, 0 },
	LeftLeg = { 88, 0, -2, -104, 6 },
	RightLeg = { -10, 0, 3, -26, -40 },
}
local TOP = {
	Root = { 6, -16, -4, 0, 0.05, 0 },
	Waist = { 10, 8, 0 },
	Look = { 6, 0, -6 },
	LeftArm = { 10, 0, -84, 20 },
	RightArm = { 150, 0, 34, 30 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { -30, 0, 0 },
	LeftLeg = { 4, 0, -2, -6, -46 },
	RightLeg = { -26, 0, 3, -58, -40 },
}
local AirJump = clip(30, {
	{ 0, STEPS },
	{ 3, with(STEPS, { Root = { -16, -10, 0, 0, -0.18, 0 } }), "Out" },
	{ 10, TOP, "Out" },
	{ 17, with(TOP, { Root = { 5, -18, -4, 0, 0.08, 0 } }), "InOut" },
	{ 30, FALLS, "InOut" },
}, { Faces = { { 0, "Shock" }, { 8, "Grin" }, { 24, "Calm" } } })

return { Jump = Jump, Fall = Fall, AirJump = AirJump }
