--!nonstrict
-- Knight Visitor's second jump: he doesn't jump. Somebody up there has him by the belt, and he couldn't be happier.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- Taken by the middle: head, hands and feet are still where they were.
local TAKEN = {
	Root = { 48, -12, 0, 0, 0.35, 0 },
	Waist = { 26, 0, 0 },
	Look = { 30, 0, 0 },
	LeftArm = { -58, 0, -34, 8 },
	RightArm = { -52, 0, 40, 8 },
	LeftLeg = { -24, 0, -10, -34, -30 },
	RightLeg = { -40, 0, 10, -22, -40 },
}
local HANGS = with(TAKEN, {
	Root = { 62, -12, 0, 0, 0.45, 0 },
	Waist = { 32, 0, 0 },
	LeftArm = { -70, 0, -44, 12 },
	RightArm = { -62, 0, 52, 12 },
	LeftLeg = { -14, 0, -14, -58, -20 },
	RightLeg = { -34, 0, 14, -40, -30 },
})
-- Let go of. He swims a little, and remembers which way down is.
local SWIMS = {
	Root = { -14, -10, 0, 0, 0.2, 0 },
	Waist = { -6, 0, 0 },
	Look = { 4, 0, 0 },
	LeftArm = { 100, 0, -64, 24 },
	RightArm = { 60, 0, 108, 24 },
	LeftLeg = { 60, 0, -14, -70, -10 },
	RightLeg = { -30, 0, 12, -40, -20 },
}

return {
	AirJump = clip(38, {
		{ 0, with(TAKEN, { Root = { 18, -12, 0, 0, 0.1, 0 }, Waist = { 14, 0, 0 } }) },
		{ 4, TAKEN, "Out" },
		{ 14, HANGS, "InOut" },
		{ 22, SWIMS, "InOut" },
		{
			30,
			with(SWIMS, {
				LeftArm = { 60, 0, -108, 24 },
				RightArm = { 100, 0, 64, 24 },
				LeftLeg = { -20, 0, -12, -40, -20 },
				RightLeg = { 50, 0, 14, -70, -10 },
			}),
			"InOut",
		},
		{
			38,
			with(SWIMS, {
				Root = { -4, -10, 0, 0, 0.1, 0 },
				LeftLeg = { 26, 0, -10, -36, -20 },
				RightLeg = { 4, 0, 12, -30, -30 },
			}),
			"InOut",
		},
	}, { Faces = { { 0, "Shock" }, { 6, "Grin" } } }),
}
