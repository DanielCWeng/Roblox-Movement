--!nonstrict
-- The Pigeon in the air. It has wings, and still this is the hardest thing it does all day.

local Posture = require("../../../Anim/Posture")
local Steady = require("./Steady")

local clip, with = Steady.clip, Posture.with

local FLIES = {
	Root = { -30, 0, 0, 0, 0, 0 },
	Waist = { 8, 0, 0 },
	Look = { 8, 0, 0 },
	LeftArm = { 0, 0, -92, 8 },
	RightArm = { 0, 0, 92, 8 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftLeg = { 34, 0, -4, -66, -30 },
	RightLeg = { 22, 0, 4, -60, -30 },
}
local function wings(up: number, sweep: number?)
	local back = sweep or 0
	return with(FLIES, { LeftArm = { back, 0, -up, 8 }, RightArm = { back, 0, up, 8 } })
end
local Jump = clip(20, {
	{ 0, wings(40, -10) },
	{ 6, wings(140), "Out" },
	{ 13, wings(60, 10), "InOut" },
	{ 20, wings(112), "InOut" },
}, { Face = "Calm" })
local Fall = clip(28, {
	{ 0, wings(118) },
	{ 14, wings(98, 8), "InOut" },
	{ 28, wings(118), "InOut" },
}, { Looped = true, Face = "Calm" })
-- Five beats in half a second, feet running on nothing.
local function beat(up: number, left: number, right: number, high: number)
	return with(wings(up), {
		Root = { -8, 0, 0, 0, high, 0 },
		Look = { 14, 0, 0 },
		LeftLeg = { left, 0, -6, -50, -20 },
		RightLeg = { right, 0, 6, -50, -20 },
		Neck = { 0, 0.3, -0.05 },
	})
end
local AirJump = clip(30, {
	{ 0, beat(150, 60, -10, 0) },
	{ 3, beat(20, -10, 60, 0.3), "In" },
	{ 6, beat(150, 60, -10, 0.1), "Linear" },
	{ 9, beat(20, -10, 60, 0.35), "Linear" },
	{ 12, beat(150, 60, -10, 0.1), "Linear" },
	{ 15, beat(20, -10, 60, 0.3), "Linear" },
	{ 18, beat(145, 60, -10, 0.1), "Linear" },
	{ 21, beat(26, 10, 40, 0.2), "Linear" },
	{ 25, beat(135, 40, 20, 0.05), "InOut" },
	{ 30, wings(118), "InOut" },
}, { Face = "Shock" })

return { Jump = Jump, Fall = Fall, AirJump = AirJump }
