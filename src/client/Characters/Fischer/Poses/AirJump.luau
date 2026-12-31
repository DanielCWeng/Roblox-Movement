--!nonstrict
-- Fischer's second jump: one step, from a square that is lit for exactly as long as he needs it. Back straight, case close.

local Clip = require("../../../Anim/Clip")
local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local function carrying(description, blade: { number }, down: { number })
	return Hold.case(Hold.blade(description, blade), down, { 1, 0, 0 })
end

local ON_THE_SQUARE = {
	Root = { -12, -18, 0, 0, -0.35, 0 },
	Waist = { -8, -6, 0 },
	Look = { -14, 0, 0 },
	LeftArm = { -26, 0, -14, 20 },
	RightArm = { -34, 0, 20, 24 },
	LeftLeg = { 74, 0, -2, -104, 6 },
	RightLeg = { 66, 0, 2, -92, 26 },
}
local OFF_IT = {
	Root = { -2, -22, 0, 0, 0.35, 0 },
	Waist = { 6, -4, 0 },
	Look = { 14, 0, 0 },
	LeftArm = { 58, 0, -10, 70 },
	RightArm = { -48, 0, 16, 6 },
	LeftLeg = { 92, 0, -2, -96, 0 },
	RightLeg = { -12, 0, 1, 0, -52 },
}
local GOES_ON = {
	Root = { -4, -16, 0, 0, 0.1, 0 },
	Waist = { -2, -2, 0 },
	Look = { -12, 0, 0 },
	LeftArm = { 24, 0, -24, 34 },
	RightArm = { -20, 0, 40, 20 },
	LeftLeg = { 40, 0, -4, -56, 4 },
	RightLeg = { -6, 0, 4, -34, -18 },
}

return {
	AirJump = clip(30, {
		{ 0, carrying(ON_THE_SQUARE, { 0.3, -0.4, 0.85 }, { 0, -1, 0.3 }) },
		{ 3, carrying(OFF_IT, { 0.2, -0.75, 0.6 }, { 0, -1, 0.2 }), "Out" },
		{
			13,
			carrying(with(OFF_IT, { Root = { -4, -22, 0, 0, 0.4, 0 } }), { 0.2, -0.75, 0.6 }, { 0, -1, 0 }),
			"Linear",
		},
		{ 30, carrying(GOES_ON, { 0.3, -0.5, 0.8 }, { 0, -1, -0.1 }), "InOut" },
	}, { Face = "Calm" }),
}
