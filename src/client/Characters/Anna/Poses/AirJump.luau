--!nonstrict
-- Anna in the air. The second jump: one foot on a small moon, as on a doorstep, and off it. The bell rings by itself.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local RISES = {
	Root = { -2, -8, 0, 0, 0, 0 },
	Waist = { 4, -4, 0 },
	Look = { 12, 0, 0 },
	LeftArm = { 118, 0, -44, 24 },
	RightArm = { -24, 0, 52, 14 },
	LeftWrist = { 30, 0, 0 },
	LeftLeg = { 74, 0, -4, -98, -20 },
	RightLeg = { -14, 0, 6, -24, -44 },
}
local Jump = clip(20, {
	{ 0, with(RISES, { LeftLeg = { 46, 0, -4, -60, -10 }, LeftArm = { 50, 0, -40, 24 } }) },
	{ 8, RISES, "Out" },
	{ 20, with(RISES, { LeftLeg = { 64, 0, -4, -86, -20 } }), "InOut" },
}, { Face = "Grin" })
local FALLS = {
	Root = { -10, -6, 0, 0, 0, 0 },
	Waist = { 4, -4, 0 },
	Look = { -14, 0, 0 },
	LeftArm = { 40, 0, -98, 20 },
	RightArm = { 20, 0, 92, 20 },
	LeftWrist = { 30, 0, 0 },
	LeftLeg = { 44, 0, -10, -62, 6 },
	RightLeg = { 8, 0, 10, -52, -20 },
}
local Fall = clip(40, {
	{ 0, FALLS },
	{ 10, with(FALLS, { LeftArm = { 56, 0, -114, 20 }, RightArm = { 6, 0, 80, 20 } }), "InOut" },
	{ 20, FALLS, "InOut" },
	{ 30, with(FALLS, { LeftArm = { 24, 0, -82, 20 }, RightArm = { 36, 0, 106, 20 } }), "InOut" },
	{ 40, FALLS, "InOut" },
}, { Looped = true, Face = "Shock" })

-- The step is on the moon while she is still low, then everything goes up from there.
local ON_IT = {
	Root = { -14, -10, 0, 0, -0.25, 0 },
	Waist = { -6, -6, 0 },
	Look = { -16, 0, 0 },
	LeftArm = { -20, 0, -60, 20 },
	RightArm = { -36, 0, 46, 20 },
	LeftWrist = { 20, 0, 0 },
	LeftLeg = { 88, 0, -4, -112, 20 },
	RightLeg = { -6, 0, 6, -50, -30 },
}
local OFF_IT = {
	Root = { 10, 4, 0, 0, 0.3, 0 },
	Waist = { 10, 4, 0 },
	Look = { 22, 0, 0 },
	LeftArm = { 158, 0, -36, 12 },
	RightArm = { 170, 0, 26, 8 },
	LeftWrist = { 40, 0, 0 },
	LeftLeg = { -10, 0, -6, -6, -50 },
	RightLeg = { 80, 0, 4, -100, -20 },
}
local AirJump = clip(30, {
	{ 0, ON_IT },
	{ 4, with(ON_IT, { Root = { -18, -10, 0, 0, -0.32, 0 } }), "Out" },
	{ 10, OFF_IT, "In" },
	{ 18, with(OFF_IT, { Root = { 6, 0, 0, 0, 0.2, 0 } }), "Out" },
	{ 30, FALLS, "InOut" },
}, { Faces = { { 0, "Shock" }, { 8, "Grin" } } })

return { Jump = Jump, Fall = Fall, AirJump = AirJump }
