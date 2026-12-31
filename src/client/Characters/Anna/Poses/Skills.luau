--!nonstrict
-- Her skills on foot. She mostly tells somebody else what to do, so every one of them is a sign that can be read from across a square.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- Two fingers in her mouth, a step to the side, and an arm that says: this way, please. The cow needs the room.
local WHISTLES = with(READY, {
	Root = { 2, -10, 0, 0, -0.12, 0 },
	Waist = { 6, -6, 0 },
	Look = { 8, 0, 0 },
	LeftHand = { -0.14, 4.52, -0.85, -1, -0.5, 0.1 },
	LeftWrist = { 30, 0, 0 },
})
local WAVES_BY = {
	Root = { 2, -34, -8, 2.0, -0.16, 0.1 },
	Waist = { 4, -4, -4 },
	Look = { -4, 34, 0 },
	LeftHand = { 0.7, 4.4, -1.9, -1, -0.2, 0 },
	LeftWrist = { 40, 0, 0 },
	RightHand = { 3.1, 3.4, 0.7, 1, 0, 0.6 },
	LeftFoot = { 1.55, -0.2, 0, 0, -10 },
	RightFoot = { 2.6, 0.4, 0, -10, -40 },
}
local TheCow = clip(36, {
	{ 0, READY },
	{ 6, WHISTLES, "InOut" },
	{ 12, with(WHISTLES, { Root = { 6, -10, 0, 0, -0.04, 0.05 }, Look = { 16, 0, 0 } }), "Out" },
	{ 15, with(WHISTLES, { Root = { -6, -18, 0, 0.3, -0.34, 0 }, Look = { 0, 30, 0 } }), "InOut" },
	{ 20, WAVES_BY, "In" },
	{ 30, with(WAVES_BY, { LeftHand = { 1.2, 4.9, -1.5, -1, -0.2, 0 }, Look = { 0, 10, 0 } }), "InOut" },
	{
		36,
		with(READY, {
			Root = { -4, -26, 0, 0.6, -0.2, 0 },
			LeftFoot = { 0.1, -0.6, 0.1, 0, 0 },
			RightFoot = { 1.1, 0.6, 0, -20, -28 },
		}),
		"InOut",
	},
}, { Contact = 20, Faces = { { 0, "Calm" }, { 5, "Shut" }, { 15, "Grin" }, { 20, "Shout" }, { 30, "Grin" } } })

-- Both ears shut. She knows what comes.
local EARS = {
	Root = { -12, 6, 0, 0, -0.5, 0.05 },
	Waist = { -14, 4, 0 },
	Look = { -16, 6, 0 },
	LeftHand = { -0.86, 4.35, -0.5, -1, 0.1, 0 },
	RightHand = { 0.86, 4.35, -0.5, 1, 0.1, 0 },
	LeftWrist = { 0, 0, 30 },
	RightWrist = { -30, 0, -20 },
	LeftFoot = { -0.55, -0.35, 0, 0, -10 },
	RightFoot = { 0.55, 0.35, 0, -6, 10 },
}
local Moo = clip(39, {
	{ 0, READY },
	{ 6, with(READY, { Look = { -2, 50, 0 }, LeftHand = { -1.7, 3.9, -0.9, -0.6, -1, 0.2 } }), "InOut" },
	{ 13, EARS, "In" },
	{ 15, with(EARS, { Root = { -14, 6, 0, 0, -0.58, 0.1 } }), "Out" },
	{ 20, with(EARS, { Root = { -13, 6, 2, 0.05, -0.56, 0.1 } }), "InOut" },
	{ 25, with(EARS, { Root = { -13, 6, -2, -0.05, -0.56, 0.1 } }), "InOut" },
	{ 30, EARS, "InOut" },
	{ 39, READY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Grin" }, { 12, "Shut" }, { 32, "Grin" } } })

-- Out to both sides, as far as they go; and back to her, both at once.
local BOTH_OUT = {
	Root = { 4, 0, 0, 0, -0.14, 0 },
	Waist = { 8, 0, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -2.35, 4.45, -0.35, -0.4, -1, 0.1 },
	RightHand = { 2.35, 4.45, -0.35, 0.4, -1, 0.1 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.85, 0, 0, 0, 20 },
	RightFoot = { 0.85, 0, 0, 0, -20 },
}
local GATHERED = {
	Root = { -14, 0, 0, 0, -0.4, 0.05 },
	Waist = { -12, 0, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -0.35, 4.0, -1.35, -1, -0.3, 0.1 },
	RightHand = { 0.35, 4.0, -1.35, 1, -0.3, 0.1 },
	LeftWrist = { 0, 0, 40 },
	RightWrist = { 40, 0, -40 },
	LeftFoot = { -0.7, 0, 0, 0, 16 },
	RightFoot = { 0.7, 0, 0, 0, -16 },
}
local function knights(frames: number, turned: number)
	return clip(frames, {
		{ 0, READY },
		{ 7, GATHERED, "Out" },
		{ 14, BOTH_OUT, "In" },
		{ 18, with(BOTH_OUT, { Root = { 7, 0, 0, 0, -0.08, 0.05 } }), "Out" },
		{
			37,
			with(BOTH_OUT, { Root = { 6, 0, 0, 0, -0.1, 0.05 }, LeftWrist = { 30, 0, 0 }, RightWrist = { 30, 0, 0 } }),
			"InOut",
		},
		{ turned, GATHERED, "In" },
		{ turned + 3, with(GATHERED, { Root = { -18, 0, 0, 0, -0.5, 0.05 } }), "Out" },
		{ frames, READY, "InOut" },
	}, { Contact = 14, Faces = { { 0, "Calm" }, { 12, "Grin" }, { 40, "Shout" }, { 54, "Grin" } } })
end

-- Puts it down with both hands, as one does with something that is full.
local CARRIES = {
	Root = { -2, 0, 0, 0, -0.12, 0 },
	Waist = { 8, 0, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -0.4, 3.1, -1.4, -1, -0.2, 0.3 },
	RightHand = { 0.4, 3.1, -1.4, 1, -0.2, 0.3 },
	RightWrist = { -40, 0, 0 },
	LeftFoot = { -0.5, -0.3, 0, 0, 8 },
	RightFoot = { 0.55, 0.5, 0, -14, -16 },
}
local PUTS_DOWN = {
	Root = { -52, 0, 0, 0, -0.95, 0.3 },
	Waist = { -14, 0, 0 },
	Look = { -26, 0, 0 },
	LeftHand = { -0.4, 1.35, -2.2, -1, 0.3, 0.3 },
	RightHand = { 0.4, 1.35, -2.2, 1, 0.3, 0.3 },
	RightWrist = { -40, 0, 0 },
	LeftFoot = { -0.6, -0.4, 0, 0, 12 },
	RightFoot = { 0.65, 0.75, 0, -46, -12 },
}
local MilkBreak = clip(36, {
	{ 0, READY },
	{ 8, CARRIES, "InOut" },
	{ 18, PUTS_DOWN, "InOut" },
	{ 22, PUTS_DOWN },
	{ 36, with(READY, { LeftHand = { -0.8, 4.3, -1.3, -1, -0.4, 0.1 }, LeftWrist = { 10, 0, 0 } }), "InOut" },
}, { Contact = 20, Faces = { { 0, "Calm" }, { 22, "Grin" } } })

-- One long step, a hand on her neck, and the leg goes over while she is already walking.
local HopOn = clip(24, {
	{ 0, READY },
	{
		6,
		with(READY, {
			Root = { -20, 30, 0, 0, -0.6, 0 },
			Waist = { -6, 10, 0 },
			Look = { 4, 20, 0 },
			LeftHand = { -1.3, 3.0, -1.1, -1, 0, 0.3 },
			RightHand = { 1.4, 2.6, 0.7, 1, 0, 0.6 },
		}),
		"Out",
	},
	{
		12,
		{
			Root = { -16, 40, -10, 0.2, 1.7, 0 },
			Waist = { -4, 10, 0 },
			Look = { -6, 0, 0 },
			LeftHand = { -0.6, 5.0, -1.4, -1, 0.2, 0.2 },
			RightHand = { 1.7, 5.4, 0.4, 1, 0, 0.6 },
			LeftLeg = { 10, 0, -6, -40, -40 },
			RightLeg = { 30, 0, 66, -40, -20 },
		},
		"Out",
	},
	{
		17,
		{
			Root = { -4, 0, 0, 0, 2.9, 0 },
			Waist = { 0, 0, 0 },
			Look = { -4, 0, 0 },
			LeftHand = { -0.3, 5.7, -1.4, -1, 0.2, 0.2 },
			RightHand = { 1.6, 7.6, -0.2, 1, 0, 0.6 },
			LeftLeg = { 30, 0, -50, -50, -10 },
			RightLeg = { 30, 0, 50, -50, -10 },
		},
		"InOut",
	},
	{
		24,
		{
			Root = { -4, 0, 0, 0, 2.45, 0 },
			Waist = { -2, 0, 0 },
			Look = { 0, 0, 0 },
			LeftHand = { -0.3, 5.3, -1.4, -1, 0.2, 0.2 },
			RightHand = { 1.8, 6.6, -0.3, 1, 0, 0.6 },
			LeftLeg = { 38, 0, -42, -58, 14 },
			RightLeg = { 38, 0, 42, -58, 14 },
		},
		"In",
	},
}, { Contact = 17, Faces = { { 0, "Calm" }, { 8, "Grin" } } })

return {
	TheCow = TheCow,
	Moo = Moo,
	TwoKnights = knights(60, 51),
	MilkBreak = MilkBreak,
	HopOn = HopOn,
}
