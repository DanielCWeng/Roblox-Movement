--!nonstrict
--[[
	Tal's moves, his own and the awakened ones. All of it is stage business: whatever one hand does, the other one shows how easy it is.
	Frames are those of shared/Characters/Tal.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- A Small Present: off the chain, a look at it, and away with it from below, palm up
------------------------------------------------------------------------------------------------

local TAKES = with(READY, {
	Root = { -4, -26, 0, 0, -0.14, 0.1 },
	Waist = { -8, -14, 0 },
	Look = { -18, 0, 0 },
	RightHand = { 0.2, 2.9, -0.95, 1, 0.1, 0.4 },
	RightWrist = { 30, 0, 20 },
})
local WEIGHS = with(READY, {
	Root = { 4, -48, 0, 0, -0.34, 0.25 },
	Waist = { -6, -28, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 1.25, 2.15, 0.35, 1, 0.2, 0.5 },
	LeftHand = { -0.5, 3.9, -1.7, -1, -0.2, 0.3 },
	RightWrist = { 70, 0, 0 },
	LeftWrist = { 60, 0, 0 },
	LeftFoot = { -0.5, -0.9, 0, 0, 8 },
	RightFoot = { 0.5, 0.6, 0, -14, -20 },
})
local GIVEN = {
	Root = { -16, 26, 0, 0, -0.42, -0.7 },
	Waist = { 4, 18, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.35, 3.9, -2.75, 1, 0.1, 0.2 },
	LeftHand = { -1.7, 3.0, 0.5, -1, 0.1, 0.5 },
	RightWrist = { 84, 0, 0 },
	LeftWrist = { 0, 0, 0 },
	LeftFoot = { -0.45, 1.1, 0, -48, 14 },
	RightFoot = { 0.45, -1.3, 0, 0, -4 },
}
local PLEASE = with(GIVEN, {
	Root = { -20, 16, -4, 0, -0.3, -0.45 },
	RightHand = { 0.85, 3.6, -2.35, 1, 0.1, 0.3 },
	Look = { 0, 0, -10 },
})
local SmallPresent = clip(32, {
	{ 0, READY },
	{ 4, TAKES, "Out" },
	{ 9, WEIGHS, "Out" },
	{ 14, GIVEN, "In" },
	{ 20, PLEASE, "Out" },
	{ 32, READY, "InOut" },
}, { Contact = 14, Faces = { { 0, "Calm" }, { 10, "Smug" }, { 14, "Grin" }, { 28, "Calm" } } })

-- The queen is bigger than he is: over his head with both hands, a run-up, and there she goes.
local LIFTS = {
	Root = { 12, -16, 0, 0, -0.5, 0.3 },
	Waist = { 10, -8, 0 },
	Look = { 10, 0, 0 },
	LeftHand = { -0.6, 5.9, 0.3, -1, 0, -0.3 },
	RightHand = { 0.6, 6.0, 0.4, 1, 0, -0.3 },
	LeftWrist = { 80, 0, 0 },
	RightWrist = { 80, 0, 0 },
	LeftFoot = { -0.6, -0.8, 0, 0, 8 },
	RightFoot = { 0.6, 0.8, 0, -20, -18 },
}
local THROWN = {
	Root = { -34, 8, 0, 0, -0.55, -0.9 },
	Waist = { -14, 6, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.7, 3.9, -2.9, -1, -0.1, 0.2 },
	RightHand = { 0.7, 4.0, -2.95, 1, -0.1, 0.2 },
	LeftWrist = { 70, 0, 0 },
	RightWrist = { 70, 0, 0 },
	LeftFoot = { -0.5, 1.2, 0, -52, 12 },
	RightFoot = { 0.5, -1.5, 0, 0, -4 },
}
local WAVES = with(READY, {
	Root = { 2, 0, -3, 0, -0.1, -0.2 },
	RightHand = { 1.0, 5.6, -1.2, 1, -0.1, 0.2 },
	RightWrist = { 60, 0, 30 },
	Look = { 2, 0, -8 },
})
local QueenGoes = clip(42, {
	{ 0, READY },
	{
		5,
		with(LIFTS, {
			LeftHand = { -0.7, 2.6, -0.9, -1, 0, 0.3 },
			RightHand = { 0.7, 2.6, -0.9, 1, 0, 0.3 },
			Root = { -20, 0, 0, 0, -0.8, 0 },
		}),
		"Out",
	},
	{ 13, LIFTS, "Out" },
	{ 19, THROWN, "In" },
	{ 25, with(THROWN, { Root = { -30, 10, 0, 0, -0.5, -0.8 } }), "Out" },
	{ 33, WAVES, "InOut" },
	{ 37, with(WAVES, { RightWrist = { 60, 0, -20 } }), "InOut" },
	{ 42, READY, "InOut" },
}, { Contact = 19, Faces = { { 0, "Calm" }, { 6, "Hurt" }, { 14, "Shout" }, { 26, "Grin" } } })

------------------------------------------------------------------------------------------------
-- Out of the Marsh: he listens at the floor, gets hold of something, and pulls
------------------------------------------------------------------------------------------------

local REACHES = {
	Root = { -44, -10, 0, 0, -1.05, 0.25 },
	Waist = { -22, 0, 0 },
	Look = { -10, 0, 0 },
	LeftHand = { -0.7, 0.75, -1.9, -1, 0.1, 0.2 },
	RightHand = { 0.7, 0.75, -1.9, 1, 0.1, 0.2 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 20, 0, 0 },
	LeftFoot = { -0.75, -0.6, 0, 0, 16 },
	RightFoot = { 0.75, 0.4, 0, 0, -20 },
}
local TUGS = with(REACHES, {
	Root = { -18, -8, 0, 0, -0.95, 0.5 },
	Waist = { -10, 0, 0 },
	LeftHand = { -0.6, 1.8, -1.6, -1, 0.1, 0.2 },
	RightHand = { 0.6, 1.8, -1.6, 1, 0.1, 0.2 },
})
local HEAVES = {
	Root = { 22, 0, 0, 0, -0.5, 0.55 },
	Waist = { 16, 0, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { -0.75, 5.7, -1.15, -1, 0, 0.1 },
	RightHand = { 0.75, 5.8, -1.15, 1, 0, 0.1 },
	LeftWrist = { 60, 0, 0 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.75, -0.9, 0, 14, 16 },
	RightFoot = { 0.75, 0.6, 0, 0, -22 },
}
local DUSTS = with(READY, {
	Root = { 2, 0, 0, 0, -0.06, 0 },
	LeftHand = { -0.2, 3.5, -1.2, -1, -0.1, 0.3 },
	RightHand = { 0.2, 3.6, -1.2, 1, -0.1, 0.3 },
	LeftWrist = { 40, 0, 0 },
	RightWrist = { 40, 0, 0 },
})
local PULLING = { { 0, "Calm" }, { 14, "Hurt" }, { 28, "Shout" }, { 48, "Grin" } }
local Hippo = clip(62, {
	{ 0, READY },
	{ 9, REACHES, "InOut" },
	{ 15, REACHES, "Linear" },
	{ 20, TUGS, "Out" },
	{ 24, with(REACHES, { Root = { -40, -10, 0, 0, -1.05, 0.2 } }), "InOut" },
	{ 32, HEAVES, "In" },
	{ 40, with(HEAVES, { Root = { 25, 0, 0, 0, -0.45, 0.6 } }), "Out" },
	{ 50, DUSTS, "InOut" },
	{ 54, with(DUSTS, { LeftHand = { -0.25, 3.8, -1.2 }, RightHand = { 0.25, 3.3, -1.2 } }), "InOut" },
	{ 62, READY, "InOut" },
}, { Contact = 32, Faces = PULLING })
-- Three in a row: he only conducts. One, two, and the little one.
local CONDUCTS = {
	Root = { 4, 0, 0, 0, -0.1, 0 },
	Waist = { 8, 0, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -1.6, 3.6, -1.1, -1, 0, 0.3 },
	RightHand = { 1.6, 3.6, -1.1, 1, 0, 0.3 },
	LeftWrist = { 80, 0, 0 },
	RightWrist = { 80, 0, 0 },
	LeftFoot = { -0.55, -0.4, 0, 0, 12 },
	RightFoot = { 0.6, 0.4, 0, -10, -20 },
}
local LEFT_UP = with(CONDUCTS, { Root = { 6, 16, -6, 0, 0, 0 }, LeftHand = { -1.2, 6.0, -0.9, -1, 0, 0.1 } })
local RIGHT_UP = with(CONDUCTS, { Root = { 6, -16, 6, 0, 0, 0 }, RightHand = { 1.2, 6.0, -0.9, 1, 0, 0.1 } })
local TINY = with(CONDUCTS, {
	Root = { -22, 0, 0, 0, -0.5, 0 },
	Look = { 0, 0, 10 },
	RightHand = { 0.35, 2.9, -2.1, 1, 0, 0.2 },
	RightWrist = { 20, 0, 0 },
	LeftHand = { -0.7, 2.3, -0.6, -1, 0, 0.5 },
})
local HippoFamily = clip(78, {
	{ 0, READY },
	{ 9, REACHES, "InOut" },
	{ 18, REACHES, "Linear" },
	{ 28, LEFT_UP, "In" },
	{ 32, with(LEFT_UP, { Root = { 7, 18, -7, 0, 0.02, 0 } }), "Out" },
	{ 37, RIGHT_UP, "In" },
	{ 41, with(RIGHT_UP, { Root = { 7, -18, 7, 0, 0.02, 0 } }), "Out" },
	{ 46, TINY, "In" },
	{ 58, with(TINY, { Look = { 0, 0, -10 } }), "InOut" },
	{ 78, READY, "InOut" },
}, { Contact = 28, Faces = { { 0, "Calm" }, { 14, "Smug" }, { 26, "Shout" }, { 46, "Grin" }, { 70, "Calm" } } })

------------------------------------------------------------------------------------------------
-- Vanishing Trick: into the cape, and out of it somewhere else
------------------------------------------------------------------------------------------------

local WRAPPED = {
	Root = { -16, 30, 0, 0, -0.7, 0 },
	Waist = { -14, 20, 0 },
	Look = { -6, 0, 0 },
	LeftHand = { 0.7, 3.4, -1.0, -1, 0.1, 0 },
	RightHand = { -0.6, 3.5, -0.95, 1, 0.1, 0 },
	LeftWrist = { 0, 0, 60 },
	RightWrist = { 0, 0, -60 },
	LeftFoot = { -0.3, 0.1, 0, -16, 6 },
	RightFoot = { 0.3, -0.1, 0, -16, -6 },
}
local VOILA = {
	Root = { -10, 0, 0, 0, -0.4, -0.35 },
	Waist = { 8, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.15, 4.3, -0.9, -1, 0, 0.3 },
	RightHand = { 2.15, 4.3, -0.9, 1, 0, 0.3 },
	LeftWrist = { 60, 0, 0 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.5, -1.1, 0, 0, 10 },
	RightFoot = { 0.55, 0.9, 0, -40, -18 },
}
local BOW = with(VOILA, {
	Root = { -34, 0, 0, 0, -0.3, -0.05 },
	Waist = { -20, 0, 0 },
	Look = { -6, 0, 0 },
	RightHand = { -0.1, 2.6, -1.0, 1, 0, 0.4 },
	RightWrist = { 0, 0, -30 },
	LeftHand = { -1.9, 3.6, 0.5, -1, 0.2, 0.3 },
})
local function vanishes(startup: number, frames: number)
	return clip(frames, {
		{ 0, READY },
		{
			4,
			with(READY, {
				Root = { 4, -50, 0, 0, -0.2, 0 },
				LeftHand = { -1.8, 4.3, -0.6, -1, 0, 0.3 },
				RightHand = { 1.8, 4.2, -0.6, 1, 0, 0.3 },
			}),
			"Out",
		},
		{ startup - 3, with(WRAPPED, { Spin = { 120 } }), "In" },
		{ startup, with(WRAPPED, { Root = { -20, 60, 0, 0, -0.85, 0 } }), "Linear" },
		{ startup + 2, VOILA, "Out" },
		{ startup + 8, with(VOILA, { Root = { -8, 0, 0, 0, -0.36, -0.3 } }), "InOut" },
		{ startup + 14, BOW, "InOut" },
		{ frames, READY, "InOut" },
	}, {
		Contact = startup,
		Faces = { { 0, "Smug" }, { startup - 3, "Shut" }, { startup + 1, "Grin" }, { frames - 6, "Calm" } },
	})
end

------------------------------------------------------------------------------------------------
-- The Stare: a hand in front of his eyes. Then it isn't there any more
------------------------------------------------------------------------------------------------

local COVERED = with(READY, {
	Root = { 2, -8, 0, 0, -0.16, 0.12 },
	Waist = { -6, 4, 0 },
	Look = { -16, 0, 0 },
	RightHand = { 0.05, 4.78, -1.08, 1, -0.1, 0 },
	RightWrist = { 40, 0, 74 },
	LeftHand = { -1.0, 3.0, -0.5, -1, 0, 0.5 },
})
local LOOKS = {
	Root = { -20, 0, 0, 0, -0.42, -0.35 },
	Waist = { -6, 0, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { -1.5, 4.5, -1.9, -1, 0, 0.3 },
	RightHand = { 1.5, 4.5, -1.9, 1, 0, 0.3 },
	LeftWrist = { 70, 0, -20 },
	RightWrist = { 70, 0, 20 },
	LeftFoot = { -0.6, -1.0, 0, 0, 10 },
	RightFoot = { 0.6, 0.9, 0, -36, -16 },
}
local LOOKS_ROUND = with(LOOKS, {
	Root = { 6, 0, 0, 0, 0.02, -0.1 },
	Waist = { 10, 0, 0 },
	LeftHand = { -2.2, 4.9, -0.8, -1, 0, 0.3 },
	RightHand = { 2.2, 4.9, -0.8, 1, 0, 0.3 },
	LeftFoot = { -0.4, -0.2, 0.1, -36, 10 },
	RightFoot = { 0.4, 0.2, 0.1, -36, -10 },
})
local function stares(startup: number, looks: any, frames: number)
	return clip(frames, {
		{ 0, READY },
		{ 9, COVERED, "InOut" },
		{ startup - 6, with(COVERED, { Root = { 6, -12, 0, 0, -0.24, 0.26 }, Look = { -22, 0, 0 } }), "InOut" },
		{ startup, looks, "In" },
		{ startup + 9, with(looks, { Look = { 2, 0, 6 } }), "InOut" },
		{ frames, READY, "InOut" },
	}, {
		Contact = startup,
		Faces = {
			{ 0, "Calm" },
			{ 7, "Shut" },
			{ startup - 2, "Shock" },
			{ startup + 14, "Smug" },
			{ frames - 5, "Calm" },
		},
	})
end

------------------------------------------------------------------------------------------------
-- They All Come Back: a snap of the fingers over his head, and then he only has to hold the cape open
------------------------------------------------------------------------------------------------

local SNAPS = with(READY, {
	Root = { 6, 18, 0, 0, 0, 0 },
	Waist = { 10, 10, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.95, 6.25, -0.6, 1, 0, 0.1 },
	RightWrist = { 0, 0, 0 },
	LeftHand = { -1.0, 2.9, -0.4, -1, 0, 0.5 },
})
local CATCHES = {
	Root = { 4, -26, 0, 0, -0.2, 0.15 },
	Waist = { 6, -8, 0 },
	Look = { 0, 0, -5 },
	LeftHand = { -2.0, 4.1, -1.2, -1, 0, 0.3 },
	RightHand = { 0.75, 3.7, -2.0, 1, 0, 0.3 },
	LeftWrist = { 30, 0, 0 },
	RightWrist = { 80, 0, 0 },
	LeftFoot = { -0.6, -0.7, 0, 0, 12 },
	RightFoot = { 0.6, 0.6, 0, 0, -24 },
}
-- startup: the snap; frames: until he has them all.
local function callsBack(startup: number, frames: number)
	local over = frames - 12
	return clip(frames, {
		{ 0, READY },
		{
			startup - 7,
			with(SNAPS, { RightHand = { 1.2, 4.6, -0.5, 1, 0, 0.3 }, Root = { -4, 10, 0, 0, -0.25, 0 } }),
			"Out",
		},
		{ startup, SNAPS, "In" },
		{ startup + 7, CATCHES, "InOut" },
		{ startup + 14, with(CATCHES, { Root = { 7, -28, 0, 0, -0.26, 0.26 } }), "Out" },
		{ over, with(CATCHES, { Root = { 6, -26, 0, 0, -0.24, 0.24 } }), "InOut" },
		{ frames, READY, "InOut" },
	}, { Contact = startup, Faces = { { 0, "Calm" }, { startup - 2, "Grin" }, { startup + 10, "Smug" } } })
end

return {
	SmallPresent = SmallPresent,
	Hippo = Hippo,
	Vanish = vanishes(13, 31),
	Stare = stares(32, LOOKS, 58),
	ComeBack = callsBack(14, 56),
	QueenGoes = QueenGoes,
	HippoFamily = HippoFamily,
	NobodyThere = vanishes(11, 28),
	EverybodyLook = stares(30, LOOKS_ROUND, 54),
	WholeBoard = callsBack(24, 72),
}
