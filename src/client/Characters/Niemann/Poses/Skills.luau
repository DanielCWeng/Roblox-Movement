--!nonstrict
-- Wild Card's four skills, Mic Drop and No Comment. Frames are those of shared/Characters/Niemann.

local Clip = require("../../../Anim/Clip")
local OPEN = require("./Open")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- Flicked Pawn: it stands on his thumb, he looks along it with one eye, and it is gone. Leaves at 14.
local AIMS = {
	Root = { 0, 52, 0, 0, -0.46, 0.05 },
	Waist = { 0, 30, 0 },
	Look = { -2, 0, 14 },
	RightHand = { 0.2, 4.35, -2.35, 1, -0.4, 0.1 },
	RightWrist = { 0, 0, -40 },
	LeftHand = { -1.7, 3.5, 0.75, -0.4, -0.5, 0.8 },
	LeftFoot = { -0.6, 0.95, 0, -10, 40 },
	RightFoot = { 0.55, -0.95, 0, 0, -2 },
}
local FlickedPawn = clip(29, {
	{ 0, OPEN },
	{ 6, with(AIMS, { Root = { 1, 46, 0, 0, -0.38, 0.15 }, RightHand = { 0.3, 4.1, -1.9, 1, -0.4, 0.1 } }), "Out" },
	{ 13, with(AIMS, { Root = { 2, 58, 0, 0, -0.5, 0.1 } }), "InOut" },
	{ 15, with(AIMS, { RightHand = { 0.15, 4.75, -2.3, 1, -0.4, 0.1 }, RightWrist = { 60, 0, -40 } }), "Out" },
	{ 20, with(AIMS, { RightHand = { 0.3, 4.9, -2.1, 1, -0.4, 0.1 }, RightWrist = { 66, 0, -40 } }), "Out" },
	{ 29, OPEN, "InOut" },
}, { Contact = 14, Faces = { { 3, "Fierce" }, { 15, "Smug" } } })

-- Folding Boards: arms as wide as they go over his head, and a clap that is heard far away. Shut at 20.
local WIDE = {
	Root = { 12, 0, 0, 0, 0.02, 0.15 },
	Waist = { 12, 0, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -2.0, 5.0, -0.3, -0.5, -0.5, 0.4 },
	RightHand = { 2.0, 5.0, -0.3, 0.5, -0.5, 0.4 },
	LeftWrist = { 0, 0, -20 },
	RightWrist = { 0, 0, 20 },
	LeftFoot = { -0.85, -0.3, 0, -20, 14 },
	RightFoot = { 0.85, 0.3, 0, -20, -14 },
}
local CLAPS = {
	Root = { -20, 0, 0, 0, -0.5, -0.3 },
	Waist = { -10, 0, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -0.24, 4.5, -2.1, -1, -0.2, 0.1 },
	RightHand = { 0.24, 4.5, -2.1, 1, -0.2, 0.1 },
	LeftFoot = { -0.85, -0.75, 0, 0, 10 },
	RightFoot = { 0.85, 0.7, 0, -26, -20 },
}
local FoldingBoards = clip(40, {
	{ 0, OPEN },
	{ 8, WIDE, "Out" },
	{ 17, with(WIDE, { Root = { 15, 0, 0, 0, 0.08, 0.2 } }), "InOut" },
	{ 20, CLAPS, "In" },
	{ 27, with(CLAPS, { Root = { -22, 0, 0, 0, -0.54, -0.35 } }), "Out" },
	{ 33, with(OPEN, { LeftHand = { -0.7, 3.4, -1.3 }, RightHand = { 0.7, 3.4, -1.3 } }), "InOut" }, -- dusts his hands
	{ 40, OPEN, "InOut" },
}, { Contact = 20, Faces = { { 4, "Grin" }, { 24, "Smug" } } })

-- Speaks for Itself: one finger, high enough for the last row; one tap; and he has somewhere else to be. Touches at 22.
local ONE_FINGER = {
	Root = { 5, 30, 0, 0, -0.08, 0.1 },
	Waist = { 7, 10, -4 },
	Look = { 0, -6, 8 },
	RightHand = { 1.0, 5.45, -0.55, 0.8, -0.5, 0.2 },
	RightWrist = { 10, 0, 0 },
	LeftHand = { -1.0, 2.6, 0.45, -1, 0.1, 0.4 },
	LeftFoot = { -0.5, 0.3, 0, 0, 20 },
	RightFoot = { 0.5, -0.4, 0, 0, -10 },
}
local TAPS = {
	Root = { -6, 58, 0, 0, -0.26, -0.55 },
	Waist = { -4, 26, 0 },
	Look = { 0, 0, 6 },
	RightHand = { 0.05, 4.05, -2.75, 1, -0.4, 0 },
	RightWrist = { -8, 0, 0 },
	LeftHand = { -0.95, 2.6, 0.5, -1, 0.1, 0.4 },
	LeftFoot = { -0.5, 0.7, 0, -34, 24 },
	RightFoot = { 0.45, -1.05, 0, 0, 0 },
}
local LEAVES = {
	Root = { 4, -72, 0, 0, -0.1, 0.1 },
	Waist = { 5, -26, 0 },
	Look = { 4, -66, 0 },
	LeftHand = { -0.9, 2.5, -0.35, -1, 0.1, 0.5 },
	RightHand = { 0.9, 2.5, 0.45, 1, 0.1, 0.5 },
	LeftFoot = { -0.4, -0.35, 0, 0, -50 },
	RightFoot = { 0.5, 0.35, 0, -24, -70 },
}
local function tap(startup: number, frames: number)
	return clip(frames, {
		{ 0, OPEN },
		{ 7, ONE_FINGER, "Out" },
		{ startup - 6, with(ONE_FINGER, { RightHand = { 1.0, 5.55, -0.5, 0.8, -0.5, 0.2 } }), "InOut" },
		{ startup, TAPS, "In" },
		{ startup + 4, with(TAPS, { RightHand = { 0.08, 4.1, -2.6, 1, -0.4, 0 } }), "Out" },
		{ frames - 6, LEAVES, "InOut" },
		{ frames, with(LEAVES, { Look = { 6, -70, 4 } }), "Out" },
	}, { Contact = startup, Faces = { { 0, "Smug" }, { startup + 6, "Shut" } } })
end

-- Mic Drop, in the air: holds it out at arm's length, comes down on both feet and lets go.
local HOLDS_OUT = {
	Root = { 6, 0, 0, 0, 0.1, 0 },
	Waist = { 6, 0, 0 },
	Look = { -12, 16, 0 },
	RightHand = { 1.95, 4.1, -1.25, 0.6, -0.6, 0.3 },
	RightWrist = { -30, 0, 0 },
	LeftArm = { 20, 0, -96, 20 },
	LeftLeg = { 70, 0, -6, -100, -10 },
	RightLeg = { 84, 0, 6, -110, -10 },
}
local FALLS = with(HOLDS_OUT, {
	Root = { 8, 0, 0, 0, 0.1, 0 },
	LeftLeg = { 20, 0, -10, -14, 10 },
	RightLeg = { 26, 0, 10, -20, 10 },
	LeftArm = { 30, 0, -140, 10 },
})
local LANDS = {
	Root = { -14, 0, 0, 0, -0.95, 0 },
	Waist = { 10, 0, 0 },
	Look = { 6, 0, 4 },
	RightHand = { 2.1, 3.3, -1.1, 0.5, -0.6, 0.3 },
	RightWrist = { 50, 0, 0 },
	LeftHand = { -1.9, 3.2, 0.2, -0.5, -0.5, 0.6 },
	LeftFoot = { -0.95, -0.55, 0, 0, 20 },
	RightFoot = { 0.95, 0.15, 0, 0, -26 },
}
local MicDrop = clip(38, {
	{ 0, HOLDS_OUT },
	{ 9, with(HOLDS_OUT, { Root = { 12, 0, 0, 0, 0.25, 0 } }), "Out" },
	{ 12, FALLS, "In" },
	{ 14, LANDS, "Out" },
	{ 26, with(LANDS, { Root = { -12, 0, 0, 0, -0.9, 0 }, Look = { 8, 0, 8 } }), "InOut" },
	{ 38, OPEN, "InOut" },
}, { Contact = 14, Faces = { { 0, "Smug" }, { 12, "Shout" }, { 17, "Smug" } } })

-- Grand Entrance: points at the spot where he is about to be, and is. Flies from 14 to 28.
local THERE = {
	Root = { 8, -26, 0, 0, -0.2, 0.55 },
	Waist = { 0, -8, 0 },
	Look = { -20, 0, 0 },
	RightHand = { 0.75, 2.9, -1.95, 1, -0.2, 0.2 },
	LeftHand = { -1.2, 2.7, 0.3, -1, 0, 0.6 },
	LeftFoot = { -0.55, 0.1, 0, 0, 8 },
	RightFoot = { 0.65, 1.1, 0, -30, -24 },
}
local KICKS = {
	Root = { 46, -40, 0, 0, 0.25, 0.1 },
	Waist = { -18, 10, 0 },
	Look = { 2, 0, 0 },
	LeftArm = { 16, 0, -100, 20 },
	RightArm = { -34, 0, 74, 30 },
	RightLeg = { 66, 0, 6, -4, 26 },
	LeftLeg = { 24, 0, -8, -118, -20 },
}
local TA_DA = {
	Root = { 6, -10, 0, 0, -0.6, 0 },
	Waist = { 10, 0, 0 },
	Look = { 10, 0, 6 },
	LeftHand = { -1.75, 5.05, -0.7, -0.5, -0.6, 0.3 },
	RightHand = { 1.9, 3.1, -0.95, 0.5, -0.7, 0.3 },
	LeftWrist = { 40, 0, 0 },
	RightWrist = { 50, 0, 0 },
	LeftFoot = { -0.7, -1.2, 0, 0, 8 },
	RightFoot = { 0.75, 0.9, 0, -40, -34 },
}
local GrandEntrance = clip(46, {
	{ 0, OPEN },
	{ 6, THERE, "Out" },
	{ 11, with(THERE, { Root = { -14, -26, 0, 0, -0.75, 0.5 }, RightHand = { 1.2, 2.4, 0.3, 1, 0, 0.6 } }), "InOut" },
	{ 15, KICKS, "In" },
	{ 26, with(KICKS, { Root = { 52, -44, 0, 0, 0.3, 0 } }), "Linear" },
	{ 31, TA_DA, "Out" },
	{ 39, TA_DA, "Linear" }, -- held a moment longer than anybody needs
	{ 46, OPEN, "InOut" },
}, { Contact = 14, Faces = { { 0, "Smug" }, { 13, "Shout" }, { 29, "Grin" } } })

-- No Comment: the board at arm's length, his face somewhere else.
local REFUSES = {
	Root = { 5, 36, 0, 0, -0.12, 0.12 },
	Waist = { 4, 16, 0 },
	Look = { 6, 62, 6 },
	RightHand = { 0.15, 4.1, -2.0, 1, -0.4, 0.2 },
	RightWrist = { 78, 0, 0 },
	LeftHand = { -0.95, 2.6, 0.4, -1, 0.1, 0.4 },
	LeftFoot = { -0.55, 0.4, 0, 0, 24 },
	RightFoot = { 0.55, -0.4, 0, 0, 0 },
}
local NoComment = clip(60, {
	{ 0, OPEN },
	{ 4, REFUSES, "Out" },
	{ 22, with(REFUSES, { Look = { 8, 66, 8 }, Root = { 6, 36, 0, 0, -0.08, 0.12 } }), "InOut" },
	{ 40, REFUSES, "InOut" },
	{ 48, with(REFUSES, { Look = { -4, 10, 4 }, RightHand = { 0.5, 3.3, -1.6, 1, -0.4, 0.2 } }), "InOut" }, -- nobody?
	{ 60, OPEN, "InOut" },
}, { Contact = 4, Faces = { { 0, "Shut" }, { 44, "Calm" } } })
-- "Next": the flat of the board from the left to the right.
local NextQuestion = clip(24, {
	{ 0, REFUSES },
	{
		4,
		with(REFUSES, {
			Root = { 0, 56, 0, 0, -0.3, 0 },
			Waist = { 0, 40, 0 },
			Look = { 0, 0, 0 },
			RightHand = { -1.0, 4.2, -1.2, 0.4, 0.5, -0.6 },
		}),
		"Out",
	},
	{
		7,
		with(REFUSES, {
			Root = { -8, -30, 0, 0, -0.4, -0.4 },
			Waist = { -4, -26, 0 },
			Look = { 0, 0, 0 },
			RightHand = { 1.7, 4.0, -1.85, 0.8, -0.3, 0.4 },
			LeftFoot = { -0.6, -1.0, 0, 0, 10 },
			RightFoot = { 0.7, 0.6, 0, -30, -30 },
		}),
		"In",
	},
	{
		13,
		with(REFUSES, {
			Root = { 0, -44, 0, 0, -0.24, -0.2 },
			Waist = { 4, -30, 0 },
			Look = { 4, 0, 6 },
			RightHand = { 2.3, 4.2, -0.6, 0.8, -0.3, 0.4 },
			LeftFoot = { -0.6, -1.0, 0, 0, 10 },
			RightFoot = { 0.7, 0.6, 0, -30, -30 },
		}),
		"Out",
	},
	{ 24, OPEN, "InOut" },
}, { Contact = 7, Faces = { { 0, "Fierce" }, { 10, "Smug" } } })

return {
	FlickedPawn = FlickedPawn,
	FoldingBoards = FoldingBoards,
	SpeaksForItself = tap(22, 42),
	Louder = tap(20, 38),
	MicDrop = MicDrop,
	GrandEntrance = GrandEntrance,
	NoComment = NoComment,
	NextQuestion = NextQuestion,
}
