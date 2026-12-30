--!nonstrict
-- The Training Dummy moves like everybody else (SharedPoses); only its throw is its own. Owner: CORE_KIT.

local Clip = require("../../Anim/Clip")
local Posture = require("../../Anim/Posture")

local STANDS = {
	Root = { 0, 0, 0, 0, -0.05, 0 },
	Waist = { 0, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.3, 1.9, -0.1 },
	RightHand = { 1.3, 1.9, -0.1 },
	LeftFoot = { -0.55, 0, 0, 0, 6 },
	RightFoot = { 0.55, 0, 0, 0, -6 },
}
local with = Posture.with

return {
	-- Hand back like a clock, a long look, and the pawn goes. It leaves at frame 25.
	PawnToss = Clip.new(50, {
		{ 0, STANDS },
		{
			15,
			with(STANDS, {
				Root = { 8, -46, 0, 0, -0.2, 0.25 },
				Waist = { 8, -22, 0 },
				Look = { 0, 40, 0 },
				LeftHand = { -0.6, 3.6, -1.9 },
				RightHand = { 1.7, 4.4, 1.5 },
				LeftFoot = { -0.5, -0.9, 0.15, -10, 4 },
				RightFoot = { 0.6, 0.7, 0, 0, -30 },
			}),
			"Out",
		},
		{
			26,
			with(STANDS, {
				Root = { -16, 34, 0, 0, -0.3, -0.35 },
				Waist = { -14, 20, 0 },
				Look = { 8, -32, 0 },
				LeftHand = { -1.6, 2.2, 0.8 },
				RightHand = { 0.2, 3.9, -2.8 },
				LeftFoot = { -0.5, -1.1, 0, 0, 4 },
				RightFoot = { 0.6, 0.9, 0.1, 30, -20 },
			}),
			"In",
		},
		{ 34, with(STANDS, { Root = { -18, 40, 0, 0, -0.32, -0.35 }, RightHand = { -0.6, 2.6, -2.2 } }), "Out" },
		{ 50, STANDS, "InOut" },
	}, { Contact = 26 }),
}
