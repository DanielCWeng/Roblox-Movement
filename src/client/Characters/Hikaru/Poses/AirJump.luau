--!nonstrict
-- Hikaru's second jump: he is a crouch, and in the next picture he is a line further up. What stays below is
-- how he was before.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local CROUCH = {
	Root = { -34, -10, 0, 0, -0.35, 0 },
	Waist = { -22, 0, 0 },
	Look = { 30, 0, 0 },
	LeftArm = { -60, 0, -14, 10 },
	RightArm = { -60, 0, 14, 10 },
	LeftLeg = { 112, 0, -4, -128, 0 },
	RightLeg = { 74, 0, 4, -120, 0 },
}
-- Arms against the body, toes down: nothing sticks out.
local LINE = {
	Root = { -6, -14, 0, 0, 0.45, 0 },
	Waist = { 6, 0, 0 },
	Look = { 16, 0, 0 },
	LeftArm = { -16, 0, -5, 2 },
	RightArm = { -16, 0, 5, 2 },
	LeftLeg = { 2, 0, 2, -4, -58 },
	RightLeg = { -8, 0, -2, -4, -62 },
}
-- Side on, one hand on the mouse again: he has already moved on.
local NEXT = {
	Root = { -8, -34, 0, 0, 0.1, 0 },
	Waist = { -4, -4, 0 },
	Look = { -4, 0, 0 },
	LeftArm = { 34, 0, -34, 60 },
	RightArm = { 56, 0, 16, 46 },
	LeftLeg = { 84, 0, -4, -112, -10 },
	RightLeg = { 10, 0, 4, -74, -34 },
}

return {
	AirJump = clip(28, {
		{ 0, CROUCH },
		{ 1, CROUCH },
		{ 3, LINE, "Linear" },
		{ 9, with(LINE, { Root = { -4, -14, 0, 0, 0.5, 0 } }), "Linear" },
		{ 14, NEXT, "Out" },
		{
			28,
			with(NEXT, {
				Root = { -10, -26, 0, 0, 0.1, 0 },
				LeftArm = { 20, 0, -58, 40 },
				RightArm = { 30, 0, 50, 40 },
				LeftLeg = { 40, 0, -4, -58, 0 },
				RightLeg = { -4, 0, 6, -36, -20 },
			}),
			"InOut",
		},
	}, { Faces = { { 0, "Fierce" }, { 14, "Smug" }, { 28, "Calm" } } }),
}
