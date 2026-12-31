--!nonstrict
-- Tal in his scenes: domain, awakening, finisher, cuts, winning and losing. What happens around him is in ../Stage.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- The Deep Dark Forest: he takes hold of the cape's edge, opens it, and there is a night in it
------------------------------------------------------------------------------------------------

local HOLDS_EDGE = with(READY, {
	Root = { 0, 24, 0, 0, -0.1, 0 },
	Waist = { 2, 14, 0 },
	Look = { -2, 0, 5 },
	LeftHand = { -0.3, 3.5, -1.15, -1, 0, 0.3 },
	RightHand = { 1.3, 3.0, -0.5, 1, 0, 0.5 },
	LeftWrist = { 0, 0, 50 },
})
local LINING = {
	Root = { 6, 34, 4, 0, -0.14, 0 },
	Waist = { 8, 12, 0 },
	Look = { -2, 0, 8 },
	LeftHand = { -2.2, 5.0, -0.7, -1, 0.1, 0.2 },
	RightHand = { 0.6, 3.3, -1.3, 1, 0, 0.4 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 70, 0, 0 },
	LeftFoot = { -0.55, -0.4, 0, 0, 16 },
	RightFoot = { 0.55, 0.4, 0, -6, -20 },
}
local BOTH_WIDE = {
	Root = { 8, 0, 0, 0, 0, 0 },
	Waist = { 12, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.25, 5.1, -0.5, -1, 0, 0.2 },
	RightHand = { 2.25, 5.1, -0.5, 1, 0, 0.2 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 20, 0, 0 },
	LeftFoot = { -0.6, -0.3, 0, 0, 14 },
	RightFoot = { 0.6, 0.35, 0, 0, -20 },
}
local Domain = clip(75, {
	{ 0, READY },
	{ 14, HOLDS_EDGE, "InOut" },
	{ 22, HOLDS_EDGE, "Linear" },
	{ 34, LINING, "Out" },
	{ 46, with(LINING, { Root = { 6, 30, 4, 0, -0.12, 0 } }), "InOut" },
	{ 56, BOTH_WIDE, "In" },
	{ 75, with(BOTH_WIDE, { Root = { 9, 0, 0, 0, 0.03, 0 } }), "InOut" },
}, { Contact = 56, Faces = { { 0, "Calm" }, { 14, "Smug" }, { 52, "Grin" } } })
-- The same for the camera, without hurry: only the one side, held open to it.
local OpensCape = clip(75, {
	{ 0, HOLDS_EDGE },
	{ 14, HOLDS_EDGE, "Linear" },
	{ 32, LINING, "Out" },
	{ 75, with(LINING, { LeftHand = { -2.2, 5.15, -0.6, -1, 0.1, 0.2 }, Look = { -4, 0, 12 } }), "InOut" },
}, { Contact = 32, Faces = { { 0, "Calm" }, { 20, "Smug" } } })
-- He puts out the sun with two fingers, as one does a candle.
local SUN = with(READY, {
	Root = { 4, 14, 0, 0, 0, 0 },
	Waist = { 8, 10, 0 },
	Look = { 16, -10, 0 },
	RightHand = { 1.15, 6.15, -0.9, 1, 0, 0.1 },
	RightWrist = { 20, 0, 0 },
})
local PutsOutTheSun = clip(90, {
	{ 0, with(BOTH_WIDE, { Look = { 8, 0, 0 } }) },
	{ 24, SUN, "InOut" },
	{ 38, SUN, "Linear" },
	{ 42, with(SUN, { RightHand = { 1.15, 5.95, -0.95, 1, 0, 0.1 }, RightWrist = { -40, 0, 0 } }), "In" },
	{ 90, with(SUN, { RightHand = { 1.3, 4.4, -1.2, 1, 0, 0.3 }, Look = { 0, 0, 0 } }), "InOut" },
}, { Contact = 42, Faces = { { 0, "Grin" }, { 24, "Smug" }, { 44, "Grin" } } })
-- Two fingers on one hand, two on the other. He counts, and is quite happy with what he gets.
local TWO_AND = with(READY, {
	Root = { 2, 12, 0, 0, -0.08, 0 },
	LeftHand = { -0.75, 4.1, -1.6, -1, -0.1, 0.3 },
	RightHand = { 0.75, 3.1, -1.1, 1, 0, 0.4 },
	LeftWrist = { 0, 0, 0 },
	Look = { -6, 14, 0 },
})
local TWO =
	with(TWO_AND, { RightHand = { 0.75, 4.2, -1.6, 1, -0.1, 0.3 }, RightWrist = { 0, 0, 0 }, Look = { -6, -14, 0 } })
local SO_WHAT = with(READY, {
	Root = { 2, 0, 0, 0, -0.04, 0 },
	Waist = { 6, 0, 0 },
	Look = { 2, 0, -12 },
	LeftHand = { -1.8, 3.9, -1.0, -1, -0.3, 0.3 },
	RightHand = { 1.8, 3.9, -1.0, 1, -0.3, 0.3 },
	LeftWrist = { 90, 0, 0 },
	RightWrist = { 90, 0, 0 },
})
local CountsToFive = clip(162, {
	{ 0, with(READY, { Look = { 0, 0, 0 } }) },
	{ 26, with(READY, { Look = { 0, 0, 0 } }), "Linear" },
	{ 38, TWO_AND, "Out" },
	{ 56, TWO_AND, "Linear" },
	{ 66, TWO, "Out" },
	{ 84, with(TWO, { Look = { 0, 0, 0 } }), "InOut" },
	{ 100, SO_WHAT, "Out" },
	{ 162, with(SO_WHAT, { Look = { 0, 0, -15 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 40, "Mutter" }, { 84, "Calm" }, { 98, "Grin" }, { 140, "Smug" } } })

------------------------------------------------------------------------------------------------
-- One Bright Year: the last piece leaves his hand, and he finds that very funny
------------------------------------------------------------------------------------------------

local LAUGHS = {
	Root = { 14, -10, 0, 0, -0.1, 0.1 },
	Waist = { 18, 0, 0 },
	Look = { 34, 0, 0 },
	LeftHand = { -1.7, 3.3, -0.8, -1, 0, 0.4 },
	RightHand = { 1.7, 3.3, -0.8, 1, 0, 0.4 },
	LeftWrist = { 80, 0, 0 },
	RightWrist = { 80, 0, 0 },
	LeftFoot = { -0.55, -0.3, 0, 0, 12 },
	RightFoot = { 0.6, 0.3, 0, 0, -20 },
}
local BLAZES = with(BOTH_WIDE, {
	Root = { 4, 0, 0, 0, -0.2, -0.1 },
	LeftHand = { -2.2, 4.0, -0.9, -1, 0, 0.3 },
	RightHand = { 2.2, 4.0, -0.9, 1, 0, 0.3 },
	Look = { -2, 0, 0 },
	LeftFoot = { -0.7, -0.6, 0, 0, 14 },
	RightFoot = { 0.7, 0.6, 0, -10, -22 },
})
local LETS_GO = with(READY, {
	Root = { -6, 10, 0, 0, -0.1, -0.1 },
	RightHand = { 0.6, 3.7, -2.1, 1, 0, 0.2 },
	RightWrist = { 86, 0, 0 },
	Look = { -12, 0, 0 },
})
local Awaken = clip(96, {
	{ 0, with(LETS_GO, { RightHand = { 0.3, 3.0, -1.1, 1, 0, 0.4 }, Look = { -20, 0, 0 } }) },
	{ 12, LETS_GO, "InOut" },
	{ 26, with(LETS_GO, { RightWrist = { -80, 0, 0 } }), "InOut" },
	{ 42, LAUGHS, "Out" },
	{ 48, with(LAUGHS, { Waist = { 12, 0, 0 } }), "InOut" },
	{ 54, LAUGHS, "InOut" },
	{ 62, BLAZES, "In" },
	{ 82, with(BLAZES, { Root = { 6, 0, 0, 0, -0.16, -0.1 } }), "InOut" },
	{ 96, READY, "InOut" },
}, { Contact = 62, Faces = { { 0, "Calm" }, { 28, "Smug" }, { 38, "Laugh" }, { 60, "Shout" }, { 76, "Grin" } } })
local LastPiece = clip(90, {
	{ 0, with(LETS_GO, { RightHand = { 0.45, 3.9, -1.7, 1, 0, 0.2 }, Look = { -8, 0, 0 } }) },
	{ 36, with(LETS_GO, { RightHand = { 0.45, 3.95, -1.7, 1, 0, 0.2 }, Look = { -8, 0, 0 } }), "Linear" },
	{ 46, with(LETS_GO, { RightHand = { 0.45, 3.7, -1.75, 1, 0, 0.2 }, RightWrist = { 40, 0, -100 } }), "In" },
	{ 90, with(LETS_GO, { RightHand = { 0.55, 3.75, -1.75, 1, 0, 0.2 }, RightWrist = { 86, 0, -80 } }), "InOut" },
}, { Contact = 46, Faces = { { 0, "Calm" }, { 56, "Smug" } } })
local laughter =
	{ { 0, with(READY, { Look = { -14, 0, 0 } }) }, { 14, with(LAUGHS, { Look = { 10, 0, 0 } }), "InOut" } }
for i = 0, 4 do
	table.insert(laughter, { 22 + i * 12, LAUGHS, "Out" })
	table.insert(laughter, {
		28 + i * 12,
		with(LAUGHS, { Root = { 12, -10, 0, 0, -0.17, 0.1 }, Waist = { 9, 0, 0 }, Look = { 26, 0, 4 } }),
		"InOut",
	})
end
local Laughs = clip(80, laughter, { Faces = { { 0, "Shut" }, { 8, "Smug" }, { 20, "Laugh" } } })
local Blazes = clip(90, {
	{ 0, with(LAUGHS, { Root = { -20, 0, 0, 0, -0.5, 0 }, Waist = { -14, 0, 0 }, Look = { -20, 0, 0 } }) },
	{
		20,
		with(BLAZES, {
			Root = { -26, 0, 0, 0, -0.7, 0 },
			Waist = { -16, 0, 0 },
			LeftHand = { 0.3, 3.0, -1.0, -1, 0, 0.3 },
			RightHand = { -0.3, 3.1, -1.0, 1, 0, 0.3 },
			Look = { -16, 0, 0 },
		}),
		"InOut",
	},
	{ 26, BLAZES, "In" },
	{ 32, with(BLAZES, { Root = { 8, 0, 0, 0, -0.14, 0 } }), "Out" },
	{ 90, with(BLAZES, { Root = { 6, 0, 0, 0, -0.18, 0 } }), "InOut" },
}, { Contact = 26, Faces = { { 0, "Shut" }, { 24, "Shout" }, { 50, "Grin" } } })

------------------------------------------------------------------------------------------------
-- Please, take it: down on one knee, the best thing he has on his open hand
------------------------------------------------------------------------------------------------

local KNEELS = {
	Root = { -14, 0, 0, 0, -1.15, 0.2 },
	Waist = { -6, 0, 0 },
	Look = { 6, 0, 0 },
	RightHand = { 0.45, 3.35, -2.15, 1, 0, 0.2 },
	LeftHand = { -1.5, 2.6, 0.3, -1, 0, 0.5 },
	RightWrist = { 88, 0, 0 },
	LeftWrist = { 40, 0, 0 },
	LeftFoot = { -0.5, -1.1, 0, 0, 8 },
	RightFoot = { 0.5, 1.4, 0, -78, -6 },
}
local PleaseTakeIt = clip(96, {
	{ 0, with(READY, { Look = { 0, 0, 0 }, RightHand = { 0.8, 3.3, -1.0, 1, 0, 0.3 } }) },
	{ 10, with(READY, { Look = { 0, 0, 0 }, RightHand = { 0.8, 3.3, -1.0, 1, 0, 0.3 } }), "Linear" },
	{ 34, KNEELS, "InOut" },
	{ 96, with(KNEELS, { RightHand = { 0.4, 3.5, -2.25, 1, 0, 0.2 }, Look = { 4, 0, -10 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 40, "Smug" } } })
-- With his back to it. He doesn't have to look: he knows how it ends.
local AWAY = with(READY, {
	Root = { 2, 0, 0, 0, -0.04, 0 },
	Waist = { 4, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.35, 3.45, -1.0, -1, 0, 0.3 },
	RightHand = { 1.0, 4.9, -1.2, 1, 0, 0.3 },
	LeftWrist = { 0, 0, 40 },
	RightWrist = { 20, 0, 0 },
	LeftFoot = { -0.4, -0.2, 0, 0, 8 },
	RightFoot = { 0.45, 0.2, 0, 0, -16 },
})
local CLOSES = with(AWAY, {
	Root = { -8, 0, 0, 0, -0.2, 0 },
	Waist = { -6, 0, 0 },
	Look = { -14, 0, 0 },
	RightHand = { 0.3, 3.6, -1.05, 1, 0, 0.3 },
	RightWrist = { 0, 0, -40 },
})
local TurnsAway = clip(78, {
	{ 0, AWAY },
	{ 14, with(AWAY, { RightHand = { 1.05, 5.1, -1.1, 1, 0, 0.3 } }), "InOut" },
	{ 21, CLOSES, "In" },
	{ 78, with(CLOSES, { Look = { -4, 0, -6 } }), "InOut" },
}, { Contact = 21, Faces = { { 0, "Smug" }, { 18, "Shut" }, { 44, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Short cuts
------------------------------------------------------------------------------------------------

-- After you, madam: the cape held aside like a door.
local DOOR = {
	Root = { -10, 60, 0, 0.5, -0.2, 0.2 },
	Waist = { -10, 10, 0 },
	Look = { -6, 0, 6 },
	LeftHand = { -1.7, 4.4, -0.9, -1, 0, 0.3 },
	RightHand = { 0.7, 3.1, -2.1, 1, 0, 0.3 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 80, 0, 0 },
	LeftFoot = { -0.1, -0.5, 0, 0, 40 },
	RightFoot = { 1.0, 0.4, 0, 0, 20 },
}
local AfterYou = clip(78, {
	{ 0, HOLDS_EDGE },
	{ 14, with(HOLDS_EDGE, { Look = { 0, 0, 0 } }), "InOut" },
	{ 30, DOOR, "Out" },
	{ 39, with(DOOR, { Root = { -14, 62, 0, 0.55, -0.24, 0.25 } }), "Linear" },
	{ 46, with(DOOR, { Root = { -4, 50, -4, 0.7, -0.2, 0.3 }, Look = { 0, 0, 10 } }), "Out" },
	{ 78, with(DOOR, { Root = { -6, 52, -2, 0.6, -0.2, 0.28 }, Look = { 0, 0, 8 } }), "InOut" },
}, { Contact = 39, Faces = { { 0, "Smug" }, { 40, "Shock" }, { 54, "Grin" } } })
-- Nobody in it: a tap on the shoulder from behind, and when they turn round, both hands.
local BEHIND_THEM = with(READY, {
	Root = { -4, 0, 0, 0, -0.06, 0 },
	Look = { 0, 0, -8 },
	RightHand = { 0.5, 4.3, -1.9, 1, -0.2, 0.2 },
	RightWrist = { 10, 0, 0 },
})
local PUSHES = {
	Root = { -18, 0, 0, 0, -0.4, -0.9 },
	Waist = { 0, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.5, 4.0, -2.75, -1, -0.3, 0.2 },
	RightHand = { 0.5, 4.0, -2.75, 1, -0.3, 0.2 },
	LeftWrist = { 84, 0, 0 },
	RightWrist = { 84, 0, 0 },
	LeftFoot = { -0.5, 1.2, 0, -50, 12 },
	RightFoot = { 0.5, -1.5, 0, 0, -4 },
}
local NobodyInIt = clip(72, {
	{ 0, BEHIND_THEM },
	{ 6, with(BEHIND_THEM, { RightHand = { 0.5, 4.1, -2.2, 1, -0.2, 0.2 } }), "InOut" },
	{ 11, BEHIND_THEM, "InOut" },
	{ 16, with(BEHIND_THEM, { RightHand = { 0.5, 4.1, -2.2, 1, -0.2, 0.2 } }), "InOut" },
	{
		24,
		with(BEHIND_THEM, {
			Root = { 6, 0, 0, 0, -0.2, 0.3 },
			LeftHand = { -0.5, 3.6, -0.7, -1, 0, 0.4 },
			RightHand = { 0.5, 3.6, -0.7, 1, 0, 0.4 },
			LeftWrist = { 80, 0, 0 },
			RightWrist = { 80, 0, 0 },
			Look = { 0, 0, 0 },
		}),
		"Out",
	},
	{ 31, PUSHES, "In" },
	{ 38, with(PUSHES, { Root = { -20, 0, 0, 0, -0.44, -1.0 } }), "Out" },
	{ 72, with(READY, { Look = { 0, 0, 0 } }), "InOut" },
}, { Contact = 31, Faces = { { 0, "Smug" }, { 28, "Grin" } } })
-- He holds out a hand behind his back, and the last one lands in it.
local FEELS = with(READY, {
	Root = { 4, 0, 0, 0, -0.06, 0 },
	Waist = { 6, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.7, 3.4, -0.9, -1, 0, 0.3 },
	RightHand = { 1.5, 5.3, -0.7, 1, 0, 0.3 },
	RightWrist = { 30, 0, 0 },
})
local TheLastOne = clip(81, {
	{ 0, with(FEELS, { RightHand = { 1.3, 3.6, -0.8, 1, 0, 0.4 } }) },
	{ 12, FEELS, "Out" },
	{ 34, FEELS, "Linear" },
	{ 38, with(FEELS, { RightHand = { 1.45, 5.0, -0.95, 1, 0, 0.3 }, RightWrist = { -10, 0, 0 } }), "In" },
	{
		52,
		with(FEELS, { RightHand = { 0.7, 3.9, -1.5, 1, 0, 0.3 }, RightWrist = { 80, 0, 0 }, Look = { -16, 0, 0 } }),
		"InOut",
	},
	{
		81,
		with(FEELS, { RightHand = { 0.6, 3.8, -1.5, 1, 0, 0.3 }, RightWrist = { 80, 0, 0 }, Look = { 0, 0, -8 } }),
		"InOut",
	},
}, { Contact = 38, Faces = { { 0, "Smug" }, { 36, "Shut" }, { 46, "Smug" } } })

------------------------------------------------------------------------------------------------
-- He comes out of a cape that lies on the floor, and bows
------------------------------------------------------------------------------------------------

local LOW = {
	Root = { -50, 0, 0, 0, -1.5, 0.3 },
	Waist = { -40, 0, 0 },
	Look = { -50, 0, 0 },
	LeftHand = { -0.4, 0.9, -0.9, -1, 0, 0.3 },
	RightHand = { 0.4, 0.9, -0.9, 1, 0, 0.3 },
	LeftFoot = { -0.4, -0.2, 0, -30, 6 },
	RightFoot = { 0.4, 0.4, 0, -40, -6 },
}
local BOWS = {
	Root = { -36, 0, 0, 0, -0.24, 0.2 },
	Waist = { -20, 0, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -2.0, 3.5, 0.4, -1, 0.2, 0.3 },
	RightHand = { -0.05, 2.6, -0.9, 1, 0, 0.4 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, -40 },
	LeftFoot = { -0.35, -0.7, 0, 0, 8 },
	RightFoot = { 0.5, 0.6, 0, -10, -24 },
}
local Entrance = clip(90, {
	{ 0, LOW },
	{ 12, LOW, "Linear" },
	{ 30, with(BOTH_WIDE, { Look = { 0, 0, 0 } }), "Out" },
	{ 40, with(BOTH_WIDE, { Look = { 0, 0, 0 } }), "Linear" },
	{ 56, BOWS, "InOut" },
	{ 66, BOWS, "Linear" },
	{ 82, READY, "InOut" },
	{ 90, READY, "Linear" },
}, { Faces = { { 0, "Shut" }, { 24, "Grin" }, { 50, "Shut" }, { 76, "Smug" } } })

------------------------------------------------------------------------------------------------
-- When he has won: a bow, and a pawn thrown up that doesn't come down
------------------------------------------------------------------------------------------------

local TOSSES = with(READY, {
	Root = { -6, 0, 0, 0, -0.3, 0 },
	RightHand = { 0.6, 2.7, -1.4, 1, 0, 0.4 },
	RightWrist = { 80, 0, 0 },
	LeftHand = { -0.9, 3.0, -0.5, -1, 0, 0.5 },
	Look = { -14, 0, 0 },
})
local THREW = with(TOSSES, {
	Root = { 6, 0, 0, 0, 0, 0 },
	Waist = { 10, 0, 0 },
	RightHand = { 0.6, 5.2, -1.3, 1, 0, 0.3 },
	Look = { 40, 0, 0 },
})
local WAITS = with(THREW, { RightHand = { 0.65, 3.5, -1.7, 1, 0, 0.3 }, Look = { 42, 0, 0 } })
-- from: the frame at which the hand begins to go down for the throw; the pawn leaves it 16 later.
local function throws(from: number, over: number)
	return {
		{ from, TOSSES, "InOut" },
		{ from + 8, with(TOSSES, { Root = { -10, 0, 0, 0, -0.4, 0 } }), "InOut" },
		{ from + 16, THREW, "In" },
		{ from + 26, WAITS, "InOut" },
		{ from + 48, WAITS, "Linear" },
		{ from + 58, with(WAITS, { Look = { 0, 0, 0 }, RightHand = { 0.65, 3.4, -1.7, 1, 0, 0.3 } }), "InOut" },
		{ from + 68, SO_WHAT, "Out" },
		{ over, SO_WHAT, "Linear" },
	}
end
local function joined(...)
	local all = {}
	for _, part in { ... } do
		for _, key in part do
			table.insert(all, key)
		end
	end
	return all
end
local Win = clip(
	210,
	joined({
		{ 0, READY },
		{ 14, BOTH_WIDE, "Out" },
		{ 22, BOTH_WIDE, "Linear" },
		{ 38, BOWS, "InOut" },
		{ 56, BOWS, "Linear" },
	}, throws(76, 180), { { 210, READY, "InOut" } }),
	{
		Faces = {
			{ 0, "Grin" },
			{ 34, "Shut" },
			{ 66, "Smug" },
			{ 92, "Calm" },
			{ 136, "Shock" },
			{ 144, "Grin" },
			{ 196, "Calm" },
		},
	}
)
local Victory =
	clip(87, joined({ { 0, TOSSES } }, throws(1, 87)), { Faces = { { 0, "Smug" }, { 54, "Shock" }, { 62, "Laugh" } } })

------------------------------------------------------------------------------------------------
-- When he has lost: he had it for a year. He looks at it once more, hands it on, and laughs at himself
------------------------------------------------------------------------------------------------

local HAS_IT = with(READY, {
	Root = { 0, 0, 0, 0, -0.08, 0 },
	Waist = { -4, 0, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -0.4, 3.5, -1.5, -1, 0, 0.3 },
	RightHand = { 0.4, 3.5, -1.5, 1, 0, 0.3 },
	LeftWrist = { 80, 0, 0 },
	RightWrist = { 80, 0, 0 },
})
local HANDS_ON = with(HAS_IT, {
	Root = { -16, 0, 0, 0, -0.16, -0.2 },
	LeftHand = { -0.35, 3.7, -2.4, -1, 0, 0.3 },
	RightHand = { 0.35, 3.7, -2.4, 1, 0, 0.3 },
	Look = { 0, 0, 0 },
})
local SCRATCHES = with(READY, {
	Look = { -6, 10, -10 },
	RightHand = { 0.6, 5.2, 0.35, 1, 0.2, -0.2 },
	RightWrist = { 0, 0, 0 },
	LeftHand = { -1.0, 2.8, -0.4, -1, 0, 0.5 },
})
local Defeat = clip(195, {
	{ 0, HAS_IT },
	{ 40, with(HAS_IT, { Look = { -24, 0, 6 } }), "InOut" },
	{ 62, HANDS_ON, "InOut" },
	{ 80, HANDS_ON, "Linear" },
	{
		100,
		with(HAS_IT, { LeftHand = { -0.9, 3.2, -1.2 }, RightHand = { 0.9, 3.2, -1.2 }, Look = { -26, 0, 0 } }),
		"InOut",
	},
	{ 118, SCRATCHES, "InOut" },
	{ 130, with(SCRATCHES, { RightHand = { 0.5, 5.3, 0.25, 1, 0.2, -0.2 } }), "InOut" },
	{ 140, SCRATCHES, "InOut" },
	{ 156, SO_WHAT, "Out" },
	{ 195, with(SO_WHAT, { Look = { 0, 0, -8 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 60, "Shut" }, { 100, "Hurt" }, { 116, "Mutter" }, { 150, "Laugh" } } })
-- The whole scene is played on this one clip: the second shot begins where the first one ends.
local Portrait = clip(260, {
	{ 0, with(LINING, { Look = { 0, 0, 4 }, LeftHand = { -1.7, 4.4, -1.0, -1, 0, 0.3 } }) },
	{
		90,
		with(
			LINING,
			{ Look = { 2, 0, 0 }, LeftHand = { -1.75, 4.55, -0.95, -1, 0, 0.3 }, Root = { 4, 30, 2, 0, -0.1, 0 } }
		),
		"InOut",
	},
	{ 170, with(LINING, { Look = { 0, 0, 8 }, LeftHand = { -1.7, 4.4, -1.0, -1, 0, 0.3 } }), "InOut" },
	{ 260, with(LINING, { Look = { 0, 0, 4 }, LeftHand = { -1.7, 4.4, -1.0, -1, 0, 0.3 } }), "InOut" },
}, { Looped = true, Faces = { { 0, "Smug" }, { 150, "Grin" }, { 200, "Smug" } } })

return {
	Domain = Domain,
	OpensCape = OpensCape,
	PutsOutTheSun = PutsOutTheSun,
	CountsToFive = CountsToFive,
	Awaken = Awaken,
	LastPiece = LastPiece,
	Laughs = Laughs,
	Blazes = Blazes,
	PleaseTakeIt = PleaseTakeIt,
	TurnsAway = TurnsAway,
	AfterYou = AfterYou,
	NobodyInIt = NobodyInIt,
	TheLastOne = TheLastOne,
	Entrance = Entrance,
	Win = Win,
	Victory = Victory,
	Defeat = Defeat,
	Portrait = Portrait,
}
