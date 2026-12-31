--!nonstrict
-- Gukesh in his cutscenes, when he has won, and in the character select. He never does two things at once.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local SEAT = require("./Seat")
local LAST = require("./Skills").Last

local clip, with = Clip.new, Posture.with

-- Hands behind his back, chin level.
local BEHIND = with(READY, {
	Root = { 3, -8, 0, 0, -0.02, 0 },
	Waist = { 6, 4, 0 },
	LeftHand = { -0.16, 2.78, 0.92, -1, 0.1, 0.6 },
	RightHand = { 0.2, 2.62, 0.96, 1, 0.1, 0.6 },
	LeftWrist = { 0, 0, 20 },
	RightWrist = { 0, 0, -20 },
})
-- Arms down, head a little lower: where he has been before he opens his eyes.
local STILL = with(READY, {
	Root = { 0, 0, 0, 0, -0.03, 0 },
	Waist = { 2, 0, 0 },
	Look = { -12, 0, 0 },
	LeftHand = { -1.3, 2.35, -0.1, -0.2, 0, 1 },
	RightHand = { 1.3, 2.35, -0.1, 0.2, 0, 1 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
})
local Waits = clip(120, {
	{ 0, READY },
	{ 60, with(READY, { Waist = { 5, 4, 0 }, Root = { 1, -8, 0, 0, -0.03, 0 } }), "InOut" },
	{ 120, READY, "InOut" },
}, { Looped = true, Face = "Calm" })
local OnBoard = clip(120, {
	{ 0, BEHIND },
	{ 60, with(BEHIND, { Look = { 6, 6, 0 }, Waist = { 8, 4, 0 } }), "InOut" },
	{ 120, BEHIND, "InOut" },
}, { Looped = true, Face = "Calm" })
-- Eyes closed, his face up to it: for as long as the shot needs.
local THINKS = with(BEHIND, {
	Root = { 6, 0, 0, 0, 0, 0 },
	Waist = { 6, 0, 0 },
	Look = { 9, 0, 0 },
	LeftFoot = { -0.3, 0, 0, 0, 4 },
	RightFoot = { 0.3, 0, 0, 0, -4 },
})
local SeesIt = clip(102, {
	{ 0, READY },
	{ 14, THINKS, "InOut" },
	{ 80, with(THINKS, { Look = { 6, 3, 0 } }), "InOut" },
	{ 102, with(THINKS, { Look = { 0, 0, 0 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 9, "Shut" }, { 88, "Calm" } } })

------------------------------------------------------------------------------------------------
-- The First Board: a breath, and one hand laid on the air like on a table (75 frames)
------------------------------------------------------------------------------------------------

local LAYS = with(READY, {
	Root = { -10, 0, 0, 0, -0.35, -0.1 },
	Waist = { -8, 0, 0 },
	Look = { -14, 0, 0 },
	RightHand = { 0.3, 2.7, -2.0, 1, 0.2, 0.2 },
	RightWrist = { 50, 0, 0 },
	LeftHand = { -0.4, 2.7, 0.85, -1, 0.1, 0.6 },
	LeftFoot = { -0.5, -0.45, 0, 0, 8 },
	RightFoot = { 0.5, 0.4, 0, 0, -14 },
})
local Domain = clip(75, {
	{ 0, READY },
	{ 16, with(STILL, { Look = { -10, 0, 0 }, Waist = { 6, 0, 0 } }), "InOut" },
	{
		38,
		with(LAYS, {
			Root = { 5, 0, 0, 0, 0, 0 },
			Waist = { 8, 0, 0 },
			Look = { 2, 0, 0 },
			RightHand = { 0.5, 4.7, -1.5, 1, 0, 0.2 },
			RightWrist = { 30, 0, 0 },
		}),
		"InOut",
	},
	{ 48, LAYS, "In" },
	{ 58, with(LAYS, { Look = { -4, 0, 0 } }), "Linear" },
	{ 75, with(LAYS, { Look = { 2, 0, 0 }, Root = { -8, 0, 0, 0, -0.3, -0.1 } }), "InOut" },
}, { Contact = 48, Faces = { { 0, "Calm" }, { 10, "Shut" }, { 54, "Fierce" } } })

------------------------------------------------------------------------------------------------
-- I'll Bring It Back: he opens his eyes, and there is nothing he hasn't looked at (96 frames)
------------------------------------------------------------------------------------------------

local TALL = {
	Root = { 5, 0, 0, 0, 0, 0 },
	Waist = { 9, 0, 0 },
	Look = { 3, 0, 0 },
	LeftHand = { -1.9, 2.7, -0.7, -1, 0, 0.5 },
	RightHand = { 1.9, 2.7, -0.7, 1, 0, 0.5 },
	LeftWrist = { 50, 0, 0 },
	RightWrist = { 50, 0, 0 },
	LeftFoot = { -0.55, -0.3, 0, 0, 12 },
	RightFoot = { 0.6, 0.3, 0, 0, -18 },
}
local Awaken = clip(96, {
	{ 0, STILL },
	{ 30, STILL, "Linear" },
	{ 36, with(STILL, { Look = { 0, 0, 0 } }), "Out" },
	{ 46, with(STILL, { Look = { 0, 0, 0 } }), "Linear" },
	{ 52, TALL, "Out" },
	{ 80, with(TALL, { LeftHand = { -1.95, 2.85, -0.75 }, RightHand = { 1.95, 2.85, -0.75 } }), "InOut" },
	{ 96, READY, "InOut" },
}, { Faces = { { 0, "Shut" }, { 32, "Calm" }, { 48, "Fierce" }, { 84, "Calm" } } })

------------------------------------------------------------------------------------------------
-- One quiet move, the finisher: a piece set down on a square of light, and afterwards back where it belongs
------------------------------------------------------------------------------------------------

local OVER = with(READY, {
	Root = { -6, 0, 0, 0, -0.16, 0 },
	Waist = { -4, 0, 0 },
	Look = { -20, -4, 0 },
	RightHand = { 0.35, 3.75, -1.6, 1, 0, 0.2 },
	RightWrist = { -10, 0, 0 },
	LeftHand = { -0.4, 2.7, 0.85, -1, 0.1, 0.6 },
})
local SET = with(OVER, { Root = { -10, 2, 0, 0, -0.24, -0.05 }, RightHand = { 0.2, 3.0, -2.0, 1, 0, 0.2 } })
local OneMove = clip(78, {
	{ 0, OVER },
	{ 20, with(OVER, { RightHand = { 0.28, 3.65, -1.8, 1, 0, 0.2 } }), "InOut" },
	{ 46, SET, "InOut" },
	{ 56, SET, "Linear" },
	{ 70, with(SET, { RightHand = { 0.45, 3.5, -1.7, 1, 0, 0.2 }, RightWrist = { 20, 0, 0 } }), "InOut" },
	{ 78, with(SET, { RightHand = { 0.5, 3.6, -1.6, 1, 0, 0.2 }, Look = { -4, 0, 0 } }), "InOut" },
}, { Contact = 46, Faces = { { 0, "Calm" } } })
local PutsBack = clip(84, {
	{ 0, with(OVER, { Look = { 0, 0, 0 } }) },
	{ 18, with(OVER, { Look = { 0, 0, 0 } }), "Linear" },
	{ 34, with(SET, { Look = { -22, -4, 0 } }), "InOut" },
	{ 48, with(OVER, { RightHand = { -0.35, 3.75, -1.6, 1, 0, 0.2 }, Look = { -20, 8, 0 } }), "InOut" },
	{ 60, with(SET, { RightHand = { -0.5, 3.0, -1.9, 1, 0, 0.2 }, Look = { -20, 10, 0 } }), "InOut" },
	{ 84, BEHIND, "InOut" },
}, { Face = "Calm" })

------------------------------------------------------------------------------------------------
-- Short cuts
------------------------------------------------------------------------------------------------

-- The seventh blow: everything before it was counting.
local BACK = with(READY, {
	Root = { 8, -56, 0, 0, -0.34, 0.35 },
	Waist = { 6, -36, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 1.4, 4.4, 0.5, 1, 0.1, 0.5 },
	LeftHand = { -0.1, 3.8, -1.7, -1, -0.3, 0.3 },
	RightWrist = { 70, 0, 0 },
	LeftWrist = { 40, 0, 0 },
	RightFoot = { 0.55, 0.9, 0, -20, -20 },
	LeftFoot = { -0.5, -0.8, 0, 0, 8 },
})
local SeventhMove = clip(78, {
	{ 0, with(LAST, { Root = { -10, -20, 0, 0, -0.3, -0.3 } }) },
	{ 12, BACK, "InOut" },
	{ 32, with(BACK, { Root = { 9, -60, 0, 0, -0.38, 0.42 } }), "InOut" },
	{ 39, LAST, "In" },
	{ 46, with(LAST, { Root = { -22, 58, 0, 0, -0.52, -1.15 } }), "Out" },
	{ 78, with(LAST, { Root = { -18, 54, 0, 0, -0.46, -1.05 } }), "InOut" },
}, { Contact = 39, Faces = { { 0, "Shut" }, { 26, "Fierce" }, { 60, "Calm" } } })
-- The blow goes past his ear; his hand is where it was going to be.
local LEANS = {
	Root = { 2, -40, -12, 0.35, -0.2, 0 },
	Waist = { 2, -14, -8 },
	Look = { -4, 0, -6 },
	LeftHand = { -0.75, 4.7, -1.4, -1, -0.4, 0.2 },
	RightHand = { 0.9, 3.0, -0.6, 1, 0, 0.5 },
	LeftWrist = { 70, 0, 0 },
	RightWrist = { 30, 0, 0 },
	LeftFoot = { -0.5, -0.5, 0, 0, 10 },
	RightFoot = { 0.75, 0.5, 0, -10, -22 },
}
local AlreadyThere = clip(75, {
	{ 0, THINKS },
	{ 8, THINKS, "Linear" },
	{ 14, LEANS, "Out" },
	{ 24, with(LEANS, { Root = { 1, -42, -13, 0.38, -0.2, 0 } }), "Linear" },
	{ 29, with(LAST, { Root = { -10, 36, 0, 0, -0.3, -0.6 }, RightHand = { 0.05, 4.2, -2.7, 1, -0.2, 0.2 } }), "In" },
	{ 42, with(LAST, { Root = { -11, 38, 0, 0, -0.3, -0.65 }, RightHand = { 0.05, 4.2, -2.7, 1, -0.2, 0.2 } }), "Out" },
	{ 75, with(READY, { Look = { 0, 0, 0 } }), "InOut" },
}, { Contact = 29, Faces = { { 0, "Shut" }, { 36, "Calm" } } })
-- It is over. He gives the king a hand down.
local LAID = with(READY, {
	Root = { -14, 10, 0, 0, -0.4, 0 },
	Waist = { -10, 6, 0 },
	Look = { -18, 0, 0 },
	RightHand = { 0.35, 2.6, -2.0, 1, 0, 0.2 },
	RightWrist = { 30, 0, 0 },
	LeftHand = { -0.4, 2.6, 0.8, -1, 0.1, 0.6 },
	LeftFoot = { -0.5, -0.5, 0, 0, 8 },
	RightFoot = { 0.55, 0.5, 0, -10, -16 },
})
local LaysKing = clip(81, {
	{ 0, BACK },
	{ 26, with(BACK, { Root = { 9, -58, 0, 0, -0.36, 0.4 } }), "InOut" },
	{ 32, LAST, "In" },
	{ 46, with(LAID, { RightHand = { 0.4, 3.8, -1.8, 1, 0, 0.2 } }), "InOut" },
	{ 62, LAID, "InOut" },
	{ 81, LAID, "Linear" },
}, { Contact = 32, Faces = { { 0, "Calm" }, { 20, "Fierce" }, { 44, "Calm" } } })
-- He was here before anybody else, and has had a look at everything.
local Entrance = clip(90, {
	{ 0, SEAT },
	{ 34, SEAT, "Linear" },
	{ 42, with(SEAT, { Look = { 0, 0, 0 } }), "InOut" },
	{ 52, with(SEAT, { Look = { 0, 0, 0 } }), "Linear" },
	{ 60, with(READY, { Root = { -18, 0, 0, 0, -0.55, 0.25 }, Waist = { -6, 0, 0 } }), "InOut" },
	{ 74, READY, "InOut" },
	{ 90, READY, "Linear" },
}, { Faces = { { 0, "Shut" }, { 38, "Calm" } } })

------------------------------------------------------------------------------------------------
-- When he has won: one wiped eye, and then every piece goes back on its square
------------------------------------------------------------------------------------------------

local WIPES = with(READY, {
	Root = { 0, -8, 0, 0, -0.06, 0 },
	Waist = { -4, 4, 0 },
	Look = { -18, 0, 0 },
	RightHand = { 0.42, 4.62, -0.82, 1, -0.6, 0.1 },
	RightWrist = { 20, 0, 20 },
	LeftHand = { -0.9, 2.5, -0.3, -1, 0, 0.5 },
	LeftWrist = { 0, 0, 0 },
})
local WIPED = with(WIPES, { RightHand = { 0.72, 4.5, -0.7, 1, -0.6, 0.1 }, Look = { -14, -8, 0 } })
-- x: which square of the row in front of him.
local function above(x: number)
	return with(OVER, { RightHand = { x, 3.6, -1.65, 1, 0, 0.2 }, Look = { -20, x * -14, 0 } })
end
local function down(x: number)
	return with(OVER, {
		Root = { -9, 0, 0, 0, -0.22, 0 },
		RightHand = { x, 3.12, -1.85, 1, 0, 0.2 },
		Look = { -22, x * -14, 0 },
	})
end
local KNIGHT = 0.15 -- his last piece stands here
local function turnsKnight(from: number)
	return {
		{ from, down(KNIGHT), "InOut" },
		{ from + 8, with(down(KNIGHT), { RightWrist = { -10, 34, 0 } }), "InOut" },
		{ from + 16, with(down(KNIGHT), { RightWrist = { -10, -10, 0 } }), "InOut" },
		{ from + 24, with(down(KNIGHT), { RightWrist = { -10, 0, 0 }, Look = { -20, 0, 7 } }), "InOut" },
	}
end
local function keysOf(...)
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
	keysOf(
		{
			{ 0, READY },
			{ 18, WIPES, "InOut" },
			{ 32, WIPED, "InOut" },
			{ 48, with(BEHIND, { Look = { 8, 0, 0 } }), "InOut" },
			{ 60, above(0.95), "InOut" },
			{ 68, down(0.95), "InOut" },
			{ 78, above(-0.5), "InOut" },
			{ 86, down(-0.5), "InOut" },
			{ 96, above(-0.95), "InOut" },
			{ 104, down(-0.95), "InOut" },
			{ 118, above(KNIGHT), "InOut" },
		},
		turnsKnight(128),
		{
			{ 176, BEHIND, "InOut" },
			{ 210, BEHIND, "InOut" },
		}
	),
	{ Faces = { { 0, "Calm" }, { 12, "Shut" }, { 40, "Calm" }, { 180, "Grin" }, { 200, "Calm" } } }
)
local Victory = clip(
	87,
	keysOf({
		{ 0, WIPES },
		{ 12, WIPES, "Linear" },
		{ 24, WIPED, "InOut" },
		{ 38, above(KNIGHT), "InOut" },
	}, turnsKnight(46), { { 87, with(down(KNIGHT), { Look = { -20, 0, 7 } }), "Linear" } }),
	{ Faces = { { 0, "Shut" }, { 30, "Calm" }, { 72, "Grin" } } }
)

------------------------------------------------------------------------------------------------
-- When he has lost: a hand held out, and then, eyes closed again, the move he has missed. He finds it.
------------------------------------------------------------------------------------------------

local GIVES = with(READY, {
	Root = { -10, 0, 0, 0, -0.1, -0.1 },
	Waist = { -8, 0, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.5, 3.3, -1.9, 1, -0.2, 0.2 },
	RightWrist = { 0, 0, -80 },
	LeftHand = { -0.4, 2.7, 0.85, -1, 0.1, 0.6 },
})
local Defeat = clip(190, {
	{ 0, READY },
	{ 16, with(READY, { Look = { -20, 0, 0 }, Waist = { -4, 0, 0 } }), "InOut" },
	{ 32, GIVES, "InOut" },
	{ 38, with(GIVES, { RightHand = { 0.5, 3.12, -1.9, 1, -0.2, 0.2 } }), "InOut" },
	{ 44, GIVES, "InOut" },
	{ 56, GIVES, "Linear" },
	{ 76, THINKS, "InOut" },
	{ 128, with(THINKS, { Look = { 5, -5, 0 } }), "InOut" },
	{ 140, with(BEHIND, { Look = { -14, 0, 0 } }), "Out" }, -- there it is
	{ 150, with(BEHIND, { Look = { 0, 0, 0 } }), "InOut" },
	{ 190, BEHIND, "InOut" },
}, { Faces = { { 0, "Calm" }, { 72, "Shut" }, { 132, "Calm" }, { 144, "Grin" }, { 172, "Calm" } } })
local Portrait = clip(240, {
	{ 0, READY },
	{ 60, with(READY, { Waist = { 6, 4, 0 }, Root = { 1, -8, 0, 0, -0.03, 0 } }), "InOut" },
	{ 130, with(READY, { Look = { -8, 0, 0 } }), "InOut" },
	{ 170, with(READY, { Look = { -8, 0, 0 } }), "Linear" },
	{ 186, with(READY, { Look = { 0, 0, 0 } }), "InOut" },
	{ 240, READY, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 128, "Shut" }, { 180, "Calm" } } })

return {
	Waits = Waits,
	OnBoard = OnBoard,
	SeesIt = SeesIt,
	Domain = Domain,
	Awaken = Awaken,
	OneMove = OneMove,
	PutsBack = PutsBack,
	SeventhMove = SeventhMove,
	AlreadyThere = AlreadyThere,
	LaysKing = LaysKing,
	Entrance = Entrance,
	Win = Win,
	Victory = Victory,
	Defeat = Defeat,
	Portrait = Portrait,
}
