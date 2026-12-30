--!nonstrict
-- Polgar in her cutscenes, when she has won, and in the character select.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- Upright, both blades down: how she stands when it is over or hasn't begun.
local STANDS = {
	Root = { 2, -10, 0, 0, -0.03, 0 },
	Waist = { 5, -4, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -1.32, 2.6, -0.3, -0.25, 0, 1 },
	RightHand = { 1.32, 2.6, -0.15, 0.25, 0, 1 },
	LeftWrist = { -44, 0, 0 },
	RightWrist = { -44, 0, 0 },
	LeftFoot = { -0.4, -0.35, 0, 0, 8 },
	RightFoot = { 0.5, 0.25, 0, -6, -18 },
}
local function stands(d)
	return with(STANDS, d)
end
-- One blade over the shoulder, the other hand on the hip.
local SHOULDERED = stands({
	Root = { 2, -22, 2, 0, -0.05, 0 },
	Waist = { 6, -6, -3 },
	RightHand = { 1.4, 3.65, -1.15, 0.35, -1, 0.3 },
	RightWrist = { 34, 0, 0 },
	LeftHand = { -1.38, 2.6, -0.1, -0.25, 0, 1 },
	LeftWrist = { -50, 0, 0 },
	LeftFoot = { -0.5, -0.3, 0, 0, 10 },
	RightFoot = { 0.5, 0.35, 0, -10, -26 },
})
local Waits = clip(60, { { 0, STANDS } }, { Looped = true, Face = "Calm" })

------------------------------------------------------------------------------------------------
-- The Hall of Kings: winds the thread round her hand, throws it straight up, and is gone (75 frames)
------------------------------------------------------------------------------------------------

local WINDS = stands({
	Root = { 0, -16, 0, 0, -0.1, 0 },
	Waist = { -4, -8, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -0.5, 3.6, -1.5, -1, -0.2, 0.2 },
	RightHand = { 0.55, 3.9, -1.55, 1, -0.2, 0.2 },
	LeftWrist = { 30, 0, 0 },
	RightWrist = { 10, 0, 0 },
})
local ASKS_UP = with(WINDS, { Look = { 24, 0, 0 }, Root = { 4, -16, 0, 0, -0.12, 0.1 } })
local UP = {
	Root = { 4, -10, 0, 0, 0.1, 0 },
	Waist = { 6, -6, 0 },
	Look = { 30, 0, 0 },
	RightArm = { 176, 0, 6, 2 },
	RightWrist = { -70, 0, 0 },
	LeftArm = { -16, 0, -26, 16 },
	LeftWrist = { -72, 0, 0 },
	LeftLeg = { 34, 0, -2, -52, -46 },
	RightLeg = { -6, 0, 2, -14, -50 },
}
local Domain = clip(75, {
	{ 0, READY },
	{ 8, WINDS, "InOut" },
	{ 16, with(WINDS, { RightHand = { 0.2, 3.2, -1.8, 1, -0.2, 0.2 } }), "InOut" },
	{ 24, with(WINDS, { RightHand = { 0.55, 3.9, -1.55, 1, -0.2, 0.2 } }), "InOut" },
	{ 31, with(ASKS_UP, { RightHand = { 1.1, 2.5, -0.2, 1, 0.2, 0.5 } }), "InOut" },
	{
		37,
		with(UP, {
			Root = { 2, -10, 0, 0, -0.05, 0 },
			LeftFoot = { -0.45, -0.4, 0, 0, 8 },
			RightFoot = { 0.5, 0.3, 0, -20, -14 },
		}),
		"In",
	},
	{
		46,
		with(UP, {
			Root = { -4, -10, 0, 0, -0.6, 0 },
			LeftFoot = { -0.45, -0.4, 0, 0, 8 },
			RightFoot = { 0.5, 0.3, 0, -30, -14 },
		}),
		"InOut",
	},
	{ 50, with(UP, { Root = { 4, -10, 0, 0, 0.6, 0 } }), "In" },
	{ 75, UP, "Out" },
}, { Faces = { { 0, "Calm" }, { 30, "Smug" }, { 48, "Fierce" } } })
local Rises = clip(60, {
	{ 0, UP },
	{ 60, with(UP, { Root = { 0, 60, 0, 0, 0.1, 0 }, LeftLeg = { 54, 0, -2, -80, -46 } }), "InOut" },
}, { Face = "Calm" })
-- One boot on a point of the crown, looking down at everybody.
local ON_CROWN = {
	Root = { -14, -18, 0, 0, -0.32, -0.1 },
	Waist = { -4, -6, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -0.7, 3.2, -1.3, -1, 0.1, 0.3 },
	RightHand = { 1.7, 3.0, 0.3, 1, 0.1, 0.5 },
	LeftWrist = { -30, 0, 0 },
	RightWrist = { -20, 0, 0 },
	LeftFoot = { -0.45, -1.0, 1.15, 0, 8 },
	RightFoot = { 0.5, 0.45, 0, -10, -22 },
}
local OnCrown = clip(120, {
	{ 0, with(ON_CROWN, { Root = { -34, -18, 0, 0, -0.7, 0 }, Look = { -10, 0, 0 } }) },
	{ 22, ON_CROWN, "Out" },
	{ 60, with(ON_CROWN, { Look = { -24, 6, 6 } }), "InOut" },
	{ 120, with(ON_CROWN, { Look = { -22, 0, 0 }, Root = { -17, -18, 0, 0, -0.36, -0.15 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 40, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Twelve and a Half
------------------------------------------------------------------------------------------------

-- Thirteen of them in a row. She breathes out, and leans.
local FacesThem = clip(84, {
	{ 0, STANDS },
	{ 30, stands({ Root = { 4, -10, 0, 0, 0, 0 }, Waist = { 8, -4, 0 }, Look = { 6, 0, 0 } }), "InOut" },
	{ 56, READY, "InOut" },
	{ 76, with(READY, { Root = { -30, -34, 0, 0, -0.8, 0.1 }, RightHand = { 1.7, 3.0, 0.8, 1, 0.2, 0.4 } }), "InOut" },
	{ 84, with(READY, { Root = { -44, -34, 0, 0, -0.8, -0.8 }, RightHand = { 1.7, 3.4, 0.8, 1, 0.2, 0.4 } }), "In" },
}, { Faces = { { 0, "Shut" }, { 34, "Calm" }, { 60, "Smug" }, { 78, "Fierce" } } })
-- Down the row, a cut for each. Loops: left, right.
local THROUGH_LEFT = {
	Root = { -44, 40, 0, 0, -0.4, -0.5 },
	Waist = { -4, 26, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.0, 4.0, -1.3, -1, 0, 0.3 },
	RightHand = { -0.4, 3.2, -1.3, 1, 0.2, 0 },
	LeftWrist = { -76, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.4, -1.6, 0.2, 10, 0 },
	RightFoot = { 0.4, 1.8, 0.4, -66, 0 },
}
local THROUGH_RIGHT = Posture.mirror(THROUGH_LEFT)
local DownTheRow = clip(12, {
	{ 0, THROUGH_LEFT },
	{ 6, THROUGH_RIGHT, "InOut" },
	{ 12, THROUGH_LEFT, "InOut" },
}, { Looped = true, Face = "Fierce" })
-- One line, all the way, and slowly: the one that counts half.
local ONE_LINE = {
	Root = { -34, -76, 0, 0, -0.75, -0.9 },
	Waist = { -4, -30, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.3, 3.3, 0.6, -1, 0, 0.6 },
	RightHand = { 2.1, 3.6, -1.3, 1, 0, 0.3 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -80, 0, 0 },
	LeftFoot = { -0.5, 1.9, 0, -60, 10 },
	RightFoot = { 0.5, -1.6, 0, 0, -6 },
}
local HalfPoint = clip(60, {
	{
		0,
		with(
			ONE_LINE,
			{ Root = { -30, 60, 0, 0, -0.7, -0.4 }, Waist = { 0, 34, 0 }, RightHand = { -1.0, 3.4, -1.0, 1, 0.2, 0 } }
		),
	},
	{ 12, ONE_LINE, "In" },
	{ 60, with(ONE_LINE, { Root = { -32, -84, 0, 0, -0.72, -1.0 } }), "Out" },
}, { Contact = 10, Faces = { { 0, "Fierce" }, { 30, "Shut" } } })
-- Up again, blade by blade, and the smile.
local Awaken = clip(66, {
	{
		0,
		with(
			READY,
			{ Root = { -34, -60, 0, 0, -1.0, 0 }, Look = { -30, 0, 0 }, LeftHand = { -0.9, 2.0, -1.2, -1, 0, 0.3 } }
		),
	},
	{ 10, with(READY, { Root = { -30, -50, 0, 0, -0.95, 0 }, Look = { -24, 0, 0 } }), "Linear" },
	{ 32, SHOULDERED, "InOut" },
	{ 48, with(SHOULDERED, { Look = { -4, 0, 4 } }), "InOut" },
	{ 66, READY, "InOut" },
}, { Faces = { { 0, "Shut" }, { 24, "Calm" }, { 34, "Smug" }, { 58, "Calm" } } })

------------------------------------------------------------------------------------------------
-- Off with the crown, the finisher: the blade comes up, and the paper crown lands on it
------------------------------------------------------------------------------------------------

local CATCHES = stands({
	Root = { 2, 30, 0, 0, -0.1, 0 },
	Waist = { 4, 14, 0 },
	Look = { 8, -40, 0 },
	RightHand = { 1.3, 4.3, -1.6, 1, -0.5, 0.2 },
	RightWrist = { -12, 0, 0 },
	LeftHand = { -1.3, 2.6, 0.1, -1, 0, 0.6 },
	LeftFoot = { -0.5, 0.4, 0, -10, 20 },
	RightFoot = { 0.55, -0.4, 0, 0, -8 },
})
local CatchesCrown = clip(102, {
	{
		0,
		with(READY, {
			Root = { -40, 30, 0, 0, -1.15, 0 },
			Look = { -20, 0, 0 },
			LeftHand = { -1.6, 1.4, -1.2, -1, 0, 0.3 },
			RightHand = { 2.0, 1.7, -0.6, 1, 0, 0.3 },
			LeftFoot = { -0.6, -1.2, 0, 0, 10 },
			RightFoot = { 0.7, 1.2, 0, -46, -20 },
		}),
	},
	{ 18, with(READY, { Root = { -38, 30, 0, 0, -1.1, 0 }, Look = { -16, 0, 0 } }), "Linear" },
	{ 40, CATCHES, "InOut" },
	{ 58, CATCHES, "Linear" },
	{ 61, with(CATCHES, { RightHand = { 1.32, 4.15, -1.55, 1, -0.5, 0.2 } }), "Out" },
	{ 70, CATCHES, "InOut" },
	{ 102, with(CATCHES, { Look = { 2, -30, 6 } }), "InOut" },
}, { Faces = { { 0, "Fierce" }, { 22, "Shut" }, { 44, "Calm" }, { 62, "Smug" } } })
-- After the half point: her back to them, blade out to the side, the scarf the only thing that moves.
local AfterHalf = clip(60, {
	{ 0, with(ONE_LINE, { Root = { -20, -84, 0, 0, -0.5, -0.4 } }) },
	{
		18,
		stands({ Look = { -10, 14, 0 }, RightHand = { 1.9, 3.0, -0.6, 1, 0, 0.3 }, RightWrist = { -50, 0, 0 } }),
		"InOut",
	},
	{
		60,
		stands({ Look = { -2, 18, 5 }, RightHand = { 1.7, 2.8, -0.5, 1, 0, 0.3 }, RightWrist = { -44, 0, 0 } }),
		"InOut",
	},
}, { Faces = { { 0, "Shut" }, { 24, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Short cuts
------------------------------------------------------------------------------------------------

-- A blow meets a cord held tight between two fists; a twist, and the arm is tied.
local TAUT = {
	Root = { -6, 0, 0, 0, -0.4, 0.1 },
	Waist = { 0, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.0, 4.5, -1.7, -1, -0.3, 0.2 },
	RightHand = { 1.0, 4.5, -1.7, 1, -0.3, 0.2 },
	LeftWrist = { 70, 0, 0 },
	RightWrist = { 70, 0, 0 },
	LeftFoot = { -0.55, -0.8, 0, 0, 10 },
	RightFoot = { 0.6, 0.8, 0, -24, -22 },
}
local Ties = clip(69, {
	{ 0, with(TAUT, { LeftHand = { -0.7, 3.4, -1.2, -1, 0, 0.3 }, RightHand = { 0.7, 3.4, -1.2, 1, 0, 0.3 } }) },
	{ 7, TAUT, "In" },
	{ 10, with(TAUT, { Root = { 2, 0, 0, 0, -0.5, 0.4 } }), "Out" },
	{ 24, with(TAUT, { Root = { -2, 0, 0, 0, -0.5, 0.3 } }), "Linear" },
	{
		31,
		with(TAUT, {
			Root = { -4, 50, 0, 0, -0.5, 0.2 },
			Waist = { 0, 24, 0 },
			LeftHand = { 0.2, 3.4, -1.7, -1, 0, 0 },
			RightHand = { 0.3, 5.0, -1.3, 1, 0, 0 },
		}),
		"In",
	},
	{
		40,
		with(TAUT, {
			Root = { 0, 40, 0, 0, -0.3, 0.2 },
			Waist = { 4, 14, 0 },
			LeftHand = { -0.5, 3.1, -1.4, -1, 0, 0.3 },
			RightHand = { 0.8, 4.4, -1.1, 1, -0.4, 0.2 },
			Look = { -4, 0, 5 },
		}),
		"Out",
	},
	{
		69,
		with(TAUT, {
			Root = { 1, 38, 0, 0, -0.26, 0.2 },
			Waist = { 4, 14, 0 },
			LeftHand = { -0.5, 3.0, -1.4, -1, 0, 0.3 },
			RightHand = { 0.8, 4.4, -1.1, 1, -0.4, 0.2 },
			Look = { -4, 0, 8 },
		}),
		"InOut",
	},
}, { Contact = 7, Faces = { { 0, "Calm" }, { 8, "Fierce" }, { 34, "Smug" } } })
-- Out of the sky on one cord. Lands low, and comes up looking at you.
local LOW = {
	Root = { -44, -20, 0, 0, -1.25, 0 },
	Waist = { -10, -10, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -0.9, 0.5, -1.6, -1, 0.2, 0.2 },
	RightHand = { 2.0, 3.4, 0.9, 1, 0.4, 0.2 },
	LeftWrist = { 60, 0, 0 },
	RightWrist = { -72, 0, 0 },
	LeftFoot = { -0.7, -1.2, 0, 0, 14 },
	RightFoot = { 0.7, 1.4, 0, -50, -20 },
}
local Entrance = clip(90, {
	{ 0, UP },
	{
		18,
		with(
			UP,
			{ Root = { -10, -10, 0, 0, 0, 0 }, LeftLeg = { 50, 0, -2, -50, 0 }, RightLeg = { 20, 0, 2, -40, -20 } }
		),
		"Linear",
	},
	{ 24, LOW, "In" },
	{ 34, with(LOW, { Root = { -40, -20, 0, 0, -1.2, 0 } }), "Linear" },
	{ 46, with(LOW, { Root = { -26, -20, 0, 0, -1.0, 0 }, Look = { 0, 0, 0 } }), "InOut" },
	{ 66, SHOULDERED, "InOut" },
	{ 90, with(SHOULDERED, { Look = { 0, 0, 4 } }), "InOut" },
}, { Contact = 24, Faces = { { 0, "Shut" }, { 38, "Calm" }, { 62, "Smug" } } })

------------------------------------------------------------------------------------------------
-- When she has won, and when she is looked at
------------------------------------------------------------------------------------------------

-- Takes the end of the scarf that has come to the front, and puts it back where it belongs.
local HOLDS_SCARF = stands({
	Look = { -16, 0, -6 },
	LeftHand = { 0.35, 4.0, -1.0, -1, -0.6, 0.2 },
	LeftWrist = { 30, 0, 0 },
})
local THROWS_SCARF = stands({
	Root = { 4, 6, 0, 0, 0, 0 },
	Waist = { 8, 6, 0 },
	Look = { 8, 24, 0 },
	LeftHand = { -1.55, 5.1, -0.1, -1, -0.5, -0.2 },
	LeftWrist = { 50, 0, 0 },
})
local Win = clip(150, {
	{ 0, READY },
	{ 18, STANDS, "InOut" },
	{ 36, HOLDS_SCARF, "InOut" },
	{ 50, HOLDS_SCARF, "Linear" },
	{ 62, THROWS_SCARF, "Out" },
	{ 78, with(THROWS_SCARF, { LeftHand = { -1.6, 4.6, -0.2, -1, -0.5, -0.2 } }), "InOut" },
	{ 104, SHOULDERED, "InOut" },
	{ 150, with(SHOULDERED, { Look = { 0, 0, 5 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 24, "Shut" }, { 60, "Calm" }, { 90, "Smug" } } })
local Victory = clip(90, {
	{ 0, HOLDS_SCARF },
	{ 14, HOLDS_SCARF, "Linear" },
	{ 26, THROWS_SCARF, "Out" },
	{ 40, with(THROWS_SCARF, { LeftHand = { -1.6, 4.6, -0.2, -1, -0.5, -0.2 } }), "InOut" },
	{ 62, SHOULDERED, "InOut" },
	{ 90, with(SHOULDERED, { Look = { 0, 0, 5 } }), "InOut" },
}, { Faces = { { 0, "Shut" }, { 24, "Calm" }, { 56, "Smug" } } })
local Portrait = clip(200, {
	{ 0, SHOULDERED, "InOut" },
	{ 60, with(SHOULDERED, { Root = { 1, -22, 2, 0, -0.08, 0 }, Waist = { 8, -6, -3 } }), "InOut" },
	{ 100, SHOULDERED, "InOut" },
	{ 150, with(SHOULDERED, { Look = { -2, 0, 6 }, Waist = { 8, -6, -3 } }), "InOut" },
	{ 200, SHOULDERED, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 90, "Smug" } } })

return {
	Waits = Waits,
	Domain = Domain,
	Rises = Rises,
	OnCrown = OnCrown,
	FacesThem = FacesThem,
	DownTheRow = DownTheRow,
	HalfPoint = HalfPoint,
	Awaken = Awaken,
	CatchesCrown = CatchesCrown,
	AfterHalf = AfterHalf,
	Ties = Ties,
	Entrance = Entrance,
	Win = Win,
	Victory = Victory,
	Portrait = Portrait,
}
