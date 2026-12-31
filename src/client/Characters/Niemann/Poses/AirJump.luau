--!nonstrict
-- Wild Card's second jump: a somersault over his own spotlight, and he comes out of it with his arms open.

local Clip = require("../../../Anim/Clip")
local OPEN = require("./Open")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local THROWS = {
	Root = { -10, -8, 0, 0, 0, 0 },
	Waist = { -10, 0, 0 },
	Look = { -6, 0, 0 },
	LeftArm = { 150, 0, -20, 20 },
	RightArm = { 150, 0, 20, 20 },
	LeftLeg = { 50, 0, -4, -90, -10 },
	RightLeg = { 0, 0, 4, -30, -40 },
}
local TUCKED = {
	Root = { -30, 0, 0, 0, 0.35, 0 },
	Waist = { -34, 0, 0 },
	Look = { -30, 0, 0 },
	LeftArm = { 62, 0, 4, 70 },
	RightArm = { 62, 0, -4, 70 },
	LeftLeg = { 118, 0, -4, -126, -20 },
	RightLeg = { 118, 0, 4, -126, -20 },
}
-- Ta-da.
local SHOWS = {
	Root = { 10, -10, 0, 0, 0.3, 0 },
	Waist = { 14, 0, 0 },
	Look = { 6, 0, 0 },
	LeftArm = { 40, 0, -112, 8 },
	RightArm = { 40, 0, 112, 8 },
	LeftLeg = { 8, 0, -12, -30, -40 },
	RightLeg = { -18, 0, 12, -44, -46 },
}

return {
	AirJump = clip(38, {
		{ 0, THROWS },
		{ 3, with(TUCKED, { Spin = { 0, -30 } }), "In" },
		{ 11, with(TUCKED, { Spin = { 0, -170 } }), "Linear" },
		{ 18, SHOWS, "Out" }, -- the short way on from there: that makes it one whole turn,
		{ 28, SHOWS, "Linear" },
		{ 38, with(SHOWS, { Root = { -4, -12, 0, 0, 0.1, 0 }, Waist = { 2, 0, 0 } }), "InOut" },
	}, { Faces = { { 0, "Fierce" }, { 16, "Grin" } } }),
	-- Holds it for the photographers.
	AirJumpLand = clip(24, {
		{
			0,
			with(OPEN, {
				Root = { 6, -12, 0, 0, -0.5, 0 },
				Waist = { 12, 0, 0 },
				Look = { 6, 0, 0 },
				LeftArm = { 150, 0, -34, 6 },
				RightArm = { 150, 0, 34, 6 },
			}),
		},
		{
			10,
			with(OPEN, {
				Waist = { 14, 0, 0 },
				Look = { 8, 0, 0 },
				LeftArm = { 154, 0, -40, 4 },
				RightArm = { 154, 0, 40, 4 },
			}),
			"Out",
		},
		{ 24, OPEN, "InOut" },
	}, { Face = "Grin" }),
}
