--!nonstrict
-- He is paying attention: Every Table, Simplify, Queen Trade, Zugzwang, and the gesture of The Endgame. He stands straight.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Slouch = require("./Slouch")

local clip, with = Clip.new, Posture.with
local SLOUCH = Slouch.Slouch

local UPRIGHT = with(SLOUCH, {
	Root = { 0, 6, 0, 0, 0, 0 },
	Waist = { 2, 0, 0 },
	Look = { 0, 0, 0 },
	LeftFoot = { -0.6, -0.15, 0, 0, 10 },
	RightFoot = { 0.6, 0.2, 0, 0, -12 },
})

-- Every Table: both fists, and he drops to a knee with them.
local BOTH_UP = with(UPRIGHT, {
	Root = { 12, 0, 0, 0, 0.12, 0.1 },
	Waist = { 20, 0, 0 },
	Look = { -10, 0, 0 },
	LeftHand = { -0.8, 6.4, 0.05, -1, 0.1, 0.4 },
	LeftWrist = { 0, 0, 0 },
	RightHand = { 0.8, 6.4, 0.05, 1, 0.1, 0.4 },
	LeftFoot = { -0.75, 0.2, 0, -30, 12 },
	RightFoot = { 0.75, 0.3, 0, -30, -12 },
})
local BOTH_DOWN = with(UPRIGHT, {
	Root = { -22, 0, 0, 0, -1.0, -0.25 },
	Waist = { -20, 0, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -0.95, 1.7, -2.05, -1, 0.2, 0.2 },
	LeftWrist = { 0, 0, 0 },
	RightHand = { 0.95, 1.7, -2.05, 1, 0.2, 0.2 },
	LeftFoot = { -0.95, -0.8, 0, 0, 20 },
	RightFoot = { 0.95, 0.9, 0, -48, -20 },
})
local TableQuake = clip(56, {
	{ 0, SLOUCH },
	{ 8, with(UPRIGHT, { Look = { -20, 0, 0 } }), "InOut" },
	{ 18, BOTH_UP, "InOut" },
	{ 22, with(BOTH_UP, { Root = { 14, 0, 0, 0, 0.16, 0.12 } }), "Out" },
	{ 24, BOTH_DOWN, "In" },
	{ 38, with(BOTH_DOWN, { Root = { -22, 0, 0, 0, -1.06, -0.25 } }), "Out" },
	{ 56, UPRIGHT, "InOut" },
}, { Contact = 24, Faces = { { 0, "Calm" }, { 14, "Fierce" }, { 23, "Shout" }, { 40, "Calm" } } })

-- Simplify: five pieces in the left hand, flicked off with the right, one after the other.
local HOLDS_FIVE = with(UPRIGHT, {
	Root = { 0, 30, 0, 0, -0.12, 0 },
	Waist = { 0, 10, 0 },
	LeftHand = { -0.25, 4.1, -1.65, -1, -0.6, 0.2 },
	LeftWrist = { 0, 0, 0 },
	RightHand = { 0.35, 4.45, -1.45, 1, -0.5, 0.2 },
	LeftFoot = { -0.66, 0.5, 0, 0, 22 },
	RightFoot = { 0.66, -0.6, 0, 0, -4 },
})
local simplify = {
	{ 0, SLOUCH },
	{ 12, HOLDS_FIVE, "InOut" },
	{ 20, with(HOLDS_FIVE, { Look = { -4, 0, 5 }, RightHand = { 0.2, 4.4, -1.3, 1, -0.5, 0.2 } }), "InOut" },
}
for i = 0, 4 do
	table.insert(
		simplify,
		{ 22 + i * 4, with(HOLDS_FIVE, { RightHand = { 0.05 + 0.06 * i, 4.5, -2.9, 1, -0.5, 0.1 } }), "In" }
	)
	if i < 4 then
		table.insert(
			simplify,
			{ 24 + i * 4, with(HOLDS_FIVE, { RightHand = { 0.2, 4.45, -1.8, 1, -0.5, 0.2 } }), "Out" }
		)
	end
end
table.insert(simplify, { 46, with(HOLDS_FIVE, { RightHand = { 0.6, 4.4, -2.7, 1, -0.5, 0.1 } }), "Out" })
table.insert(simplify, { 58, UPRIGHT, "InOut" })
local Simplify = clip(58, simplify, { Contact = 22, Face = "Calm" })

-- Queen Trade: one long step over the whole board, a hand at the collar.
local STEPS_OUT = with(UPRIGHT, {
	Root = { -6, 16, 0, 0, -0.1, 0 },
	RightHand = { 1.2, 3.4, -0.9, 1, -0.4, 0.4 },
})
local CROSSES = with(UPRIGHT, {
	Root = { -22, 28, 0, 0, -0.5, -0.6 },
	Waist = { -8, 16, 0 },
	Look = { 8, 0, 0 },
	RightHand = { 0.3, 4.25, -2.9, 1, -0.5, 0.1 },
	LeftFoot = { -0.5, 1.75, 0.25, -60, 8 },
	RightFoot = { 0.55, -1.35, 0.15, 8, 0 },
})
local QueenTrade = clip(60, {
	{ 0, SLOUCH },
	{ 12, STEPS_OUT, "InOut" },
	{ 20, with(CROSSES, { RightHand = { 0.9, 3.9, -1.8, 1, -0.5, 0.2 } }), "In" },
	{ 26, CROSSES, "Out" },
	{ 40, with(CROSSES, { Root = { -24, 30, 0, 0, -0.52, -0.7 } }), "Linear" },
	{ 60, UPRIGHT, "InOut" },
}, { Contact = 20, Face = "Calm" })
-- Up at arm's length, a look at where they belong, and down: exactly on the square.
local UP = with(UPRIGHT, {
	Root = { 6, 18, 0, 0, 0, 0 },
	Waist = { 6, 10, 4 },
	Look = { 22, 0, 0 },
	RightHand = { 0.35, 6.1, -1.75, 1, -0.2, 0.2 },
	LeftFoot = { -0.66, 0.6, 0, 0, 18 },
	RightFoot = { 0.62, -0.6, 0, 0, -4 },
})
local SETS_DOWN = with(UPRIGHT, {
	Root = { -20, 24, 0, 0, -0.7, -0.4 },
	Waist = { -16, 14, 0 },
	Look = { -14, 0, 0 },
	RightHand = { 0.25, 2.3, -2.8, 1, 0, 0.1 },
	LeftFoot = { -0.7, 1.0, 0, -38, 16 },
	RightFoot = { 0.7, -0.95, 0, 0, -4 },
})
local QueenHeld = clip(60, {
	{ 0, CROSSES },
	{ 11, UP, "InOut" },
	{ 30, with(UP, { Look = { 16, 0, 0 }, RightHand = { 0.35, 6.2, -1.7, 1, -0.2, 0.2 } }), "InOut" },
	{ 37, SETS_DOWN, "In" },
	{ 44, with(SETS_DOWN, { Root = { -21, 24, 0, 0, -0.75, -0.4 } }), "Out" },
	{ 60, UPRIGHT, "InOut" },
}, { Faces = { { 0, "Calm" }, { 12, "Smug" }, { 34, "Calm" } } })
-- Seen from the one who hangs there. The hips go up with the hand and come down with it.
local DANGLES = {
	Root = { 6, 0, 0, 0, 1.55, 0.15 },
	Waist = { -6, 0, 0 },
	Look = { -26, 0, 0 },
	LeftHand = { -0.35, 5.35, -1.0, -1, -0.3, 0.1 },
	RightHand = { 0.35, 5.3, -1.0, 1, -0.3, 0.1 },
	LeftFoot = { -0.45, 0.35, 1.5, -40, 6 },
	RightFoot = { 0.45, -0.1, 1.75, -40, -6 },
}
local HeldByCollar = clip(40, {
	{
		0,
		{
			Root = { 4, 0, 0, 0, 0, 0 },
			Look = { -10, 0, 0 },
			LeftHand = { -1.2, 3.4, -0.8 },
			RightHand = { 1.2, 3.4, -0.8 },
			LeftFoot = { -0.6, 0, 0 },
			RightFoot = { 0.6, 0, 0 },
		},
	},
	{ 11, DANGLES, "InOut" },
	{
		20,
		with(DANGLES, { LeftFoot = { -0.45, -0.2, 1.7, -40, 6 }, RightFoot = { 0.45, 0.4, 1.5, -40, -6 } }),
		"InOut",
	},
	{ 30, DANGLES, "InOut" },
	{
		37,
		{
			Root = { -4, 0, 0, 0, -1.15, 0 },
			Waist = { -16, 0, 0 },
			Look = { -8, 0, 0 },
			LeftHand = { -1.35, 1.9, -0.7, -1, 0, 0.3 },
			RightHand = { 1.35, 1.9, -0.7, 1, 0, 0.3 },
			LeftFoot = { -0.95, -0.4, 0, 0, 24 },
			RightFoot = { 0.95, 0.3, 0, -20, -24 },
		},
		"In",
	},
}, { Face = "Shock" })

-- Zugzwang: sits down, leans back, opens a hand: after you.
local SITS = {
	Root = { 14, 0, 0, 0, -0.95, 0.75 },
	Waist = { 6, 0, 0 },
	Look = { -2, 0, 4 },
	LeftHand = { -1.5, 3.05, 0.2, -1, -0.2, 0.6 },
	RightHand = { 1.45, 3.2, 0.1, 1, -0.2, 0.6 },
	LeftFoot = { -0.55, -1.15, 0, 10, 6 },
	RightFoot = { 0.6, -0.85, 0, 0, -8 },
}
local AFTER_YOU =
	with(SITS, { RightHand = { 1.55, 3.35, -1.7, 0.8, -0.8, 0.2 }, RightWrist = { 50, 0, 30 }, Look = { 2, 0, 8 } })
local Zugzwang = clip(46, {
	{ 0, SLOUCH },
	{ 14, SITS, "InOut" },
	{ 20, with(SITS, { Look = { -4, 0, 4 } }), "Linear" },
	{ 26, AFTER_YOU, "Out" },
	{ 36, with(AFTER_YOU, { Look = { 4, 0, 8 } }), "InOut" },
	{ 46, UPRIGHT, "InOut" },
}, { Contact = 26, Faces = { { 0, "Calm" }, { 24, "Smug" } } })

-- The Endgame: looks at the watch, takes the king, and sets it on a board that isn't there yet.
local HOLDS_KING = with(UPRIGHT, {
	Root = { -2, 6, 0, 0, -0.06, 0 },
	Look = { -14, 0, 0 },
	RightHand = { 0.7, 4.0, -2.0, 1, -0.7, 0.1 },
	LeftHand = { -0.25, 2.75, -1.6, -1, -0.4, 0.2 },
	LeftWrist = { 84, 0, 0 },
})
local SETS_KING = with(HOLDS_KING, {
	Root = { -8, 8, 0, 0, -0.16, -0.05 },
	Waist = { -8, 4, 0 },
	Look = { -26, 0, 0 },
	RightHand = { 0.2, 3.35, -2.0, 1, -0.5, 0.2 },
})
local Domain = clip(75, {
	{ 0, SLOUCH },
	{ 14, with(SLOUCH, { Look = { 4, -36, 4 } }), "InOut" },
	{ 34, with(UPRIGHT, { Look = { 0, 4, 0 } }), "InOut" },
	{ 48, HOLDS_KING, "InOut" },
	{ 60, SETS_KING, "In" },
	{ 70, with(SETS_KING, { RightWrist = { 0, 60, 0 } }), "InOut" },
	{ 75, with(SETS_KING, { RightWrist = { 0, 60, 0 }, Look = { -4, 0, 0 } }), "Out" },
}, { Faces = { { 0, "Shut" }, { 26, "Calm" }, { 70, "Fierce" } } })

return {
	Upright = clip(120, {
		{ 0, UPRIGHT, "Spline" },
		{ 60, with(UPRIGHT, { Root = { 0, 6, 0, 0, -0.05, 0 }, Waist = { 4, 0, 0 } }), "Spline" },
	}, { Looped = true, Face = "Calm" }),
	TableQuake = TableQuake,
	Simplify = Simplify,
	QueenTrade = QueenTrade,
	QueenHeld = QueenHeld,
	HeldByCollar = HeldByCollar,
	Zugzwang = Zugzwang,
	Domain = Domain,
}
