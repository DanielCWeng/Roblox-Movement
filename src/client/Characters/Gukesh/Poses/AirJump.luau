--!nonstrict
-- Gukesh in the air: the hands come apart a little, everything else stays as it was. The second time not even that.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

local RISES = {
	Root = { 2, -8, 0, 0, 0, 0 },
	Waist = { 3, 4, 0 },
	Look = { 2, 0, 0 },
	LeftArm = { 14, 0, -26, 30 },
	RightArm = { 14, 0, 26, 30 },
	LeftWrist = { 40, 0, 0 },
	RightWrist = { 40, 0, 0 },
	LeftLeg = { 34, 0, -2, -50, -26 },
	RightLeg = { 4, 0, 2, -26, -34 },
}
local Jump = clip(20, {
	{ 0, with(RISES, { LeftLeg = { 14, 0, -2, -20, -20 }, LeftArm = { 4, 0, -14, 20 }, RightArm = { 4, 0, 14, 20 } }) },
	{ 9, RISES, "Out" },
	{ 20, with(RISES, { LeftLeg = { 44, 0, -2, -64, -26 } }), "InOut" },
}, { Face = "Calm" })
local FALLS = with(RISES, {
	Root = { -4, -6, 0, 0, 0, 0 },
	Look = { -12, 0, 0 },
	LeftArm = { 20, 0, -48, 24 },
	RightArm = { 20, 0, 48, 24 },
	LeftLeg = { 22, 0, -3, -36, -8 },
	RightLeg = { -6, 0, 3, -30, -20 },
})
local Fall = clip(60, {
	{ 0, FALLS },
	{ 30, with(FALLS, { LeftArm = { 18, 0, -54, 22 }, RightArm = { 18, 0, 54, 22 } }), "InOut" },
	{ 60, FALLS, "InOut" },
}, { Looped = true, Face = "Calm" })
-- The second jump is no jump: he stands still, like a piece somebody lifts, and is one square higher.
-- His eyes stay open: closed, they are the counter.
local LIFTED = {
	Root = { -3, -8, 0, 0, 0, 0 },
	Waist = READY.Waist,
	Look = { 6, 0, 0 },
	LeftHand = READY.LeftHand,
	RightHand = READY.RightHand,
	LeftWrist = READY.LeftWrist,
	RightWrist = READY.RightWrist,
	LeftLeg = { 3, 0, 1, -4, -52 },
	RightLeg = { -3, 0, -1, -4, -56 },
}
local AirJump = clip(30, {
	{ 0, LIFTED },
	{ 14, with(LIFTED, { Root = { -5, -8, 0, 0, 0.08, 0 }, Look = { 10, 0, 0 } }), "Out" },
	{ 30, FALLS, "InOut" },
}, { Face = "Calm" })

return { Jump = Jump, Fall = Fall, AirJump = AirJump }
