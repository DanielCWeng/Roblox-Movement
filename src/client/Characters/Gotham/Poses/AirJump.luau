--!nonstrict
-- Gotham's second jump: there is a rook under his foot, he stamps on it, and only then sees what he has just given up.

local Clip = require("../../../Anim/Clip")
local PADS = require("./Pads")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local FINDS = {
	Root = { -14, -6, 0, 0, -0.2, 0 },
	Waist = { -18, 0, 0 },
	Look = { -24, 0, 0 },
	LeftArm = { 20, 0, -70, 50 },
	RightArm = { 20, 0, 70, 50 },
	LeftLeg = { 70, 0, -10, -110, 0 },
	RightLeg = { 104, 0, 8, -96, 10 },
}
-- Both arms up like a goalkeeper, one leg still on the tower.
local STAMPS = {
	Root = { 8, -6, 0, 0, 0.3, 0 },
	Waist = { 12, 0, 0 },
	Look = { 4, 0, 0 },
	LeftArm = { 160, 0, -38, 20 },
	RightArm = { 160, 0, 38, 20 },
	LeftLeg = { 88, 0, -18, -104, 0 },
	RightLeg = { -6, 0, 4, -2, -8 },
}
-- He looks back down at it: that was a whole rook.
local REGRETS = {
	Root = { -14, -4, 0, 0, 0.2, 0 },
	Waist = { -16, 0, 0 },
	Look = { -30, 0, 0 },
	LeftArm = { 60, 0, -84, 60 },
	RightArm = { 60, 0, 84, 60 },
	LeftLeg = { 58, 0, -24, -88, 0 },
	RightLeg = { 24, 0, 22, -62, 0 },
}

return {
	AirJump = clip(34, {
		{ 0, FINDS },
		{ 3, STAMPS, "Out" },
		{ 9, with(STAMPS, { Root = { 10, -6, 0, 0, 0.35, 0 } }), "InOut" },
		{ 18, REGRETS, "InOut" },
		{
			34,
			with(REGRETS, {
				Root = { -10, -4, 0, 0, 0.1, 0 },
				LeftArm = { 60, 0, -112, 30 },
				RightArm = { 60, 0, 112, 30 },
				LeftLeg = { 34, 0, -14, -46, 0 },
				RightLeg = { 6, 0, 12, -34, -6 },
			}),
			"InOut",
		},
	}, { Faces = { { 0, "Shout" }, { 13, "Shock" }, { 34, "Calm" } } }),
	-- Phew.
	AirJumpLand = clip(18, {
		{
			0,
			with(PADS, {
				Root = { -14, -10, 0, 0, -0.7, 0 },
				Waist = { -16, 0, 0 },
				LeftArm = { 50, 0, -78, 20 },
				RightArm = { 50, 0, 78, 20 },
			}),
		},
		{ 18, PADS, "InOut" },
	}, { Face = "Shut" }),
}
