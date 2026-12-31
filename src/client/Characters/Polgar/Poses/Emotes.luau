--!nonstrict
-- Polgar's emotes. The things she holds are in ../Emotes, which follows these frames.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- Hands free: the blades are put away while she does this.
local FREE = {
	Root = { 2, -8, 0, 0, -0.03, 0 },
	Waist = { 5, -4, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -1.2, 2.6, -0.25, -1, 0, 0.5 },
	RightHand = { 1.2, 2.6, -0.25, 1, 0, 0.5 },
	LeftFoot = { -0.45, -0.25, 0, 0, 10 },
	RightFoot = { 0.5, 0.2, 0, -4, -16 },
}
local function free(d)
	return with(FREE, d)
end

-- Scarf: a tug, a throw, chin up.
local ScarfThrow = clip(110, {
	{ 0, FREE },
	{ 18, free({ Look = { -18, 0, -6 }, RightHand = { -0.25, 4.1, -1.0, 1, -0.6, 0.2 } }), "InOut" },
	{ 32, free({ Look = { -16, 0, -6 }, RightHand = { -0.2, 3.8, -1.35, 1, -0.6, 0.2 } }), "InOut" },
	{
		44,
		free({
			Root = { 6, -24, 0, 0, 0, 0 },
			Waist = { 8, -16, 0 },
			Look = { 12, -20, 0 },
			RightHand = { 1.6, 5.2, 0.1, 1, -0.5, -0.2 },
			RightWrist = { 50, 0, 0 },
		}),
		"In",
	},
	{
		58,
		free({ Root = { 5, -24, 0, 0, 0, 0 }, Look = { 10, -10, 0 }, RightHand = { 1.8, 4.4, -0.1, 1, -0.4, 0 } }),
		"Out",
	},
	{ 80, free({ Look = { 6, 0, 6 }, RightHand = { 1.12, 2.9, -0.2, 1, 0, 0.5 } }), "InOut" },
	{ 96, free({ Look = { 4, 0, 6 }, RightHand = { 1.12, 2.9, -0.2, 1, 0, 0.5 } }), "Linear" },
	{ 110, FREE, "InOut" },
}, { Faces = { { 0, "Calm" }, { 16, "Shut" }, { 46, "Smug" } } })

-- Without Looking: the scarf over her eyes, five moves in the air, and the last one with a full stop.
local TIES = free({
	Look = { -6, 0, 0 },
	LeftHand = { -0.85, 5.1, 0.1, -1, 0, -0.2 },
	RightHand = { 0.85, 5.1, 0.1, 1, 0, -0.2 },
})
local PLAYS = free({ Root = { -6, 0, 0, 0, -0.14, 0 }, Waist = { -4, 0, 0 }, Look = { 6, 0, 0 } })
local blind = {
	{ 0, FREE },
	{
		14,
		free({
			Look = { -10, 0, 0 },
			LeftHand = { -0.55, 4.6, -0.9, -1, -0.2, 0.2 },
			RightHand = { 0.55, 4.6, -0.9, 1, -0.2, 0.2 },
		}),
		"InOut",
	},
	{ 26, TIES, "InOut" },
	{
		38,
		with(TIES, {
			Look = { 0, 0, 0 },
			LeftHand = { -0.7, 5.0, 0.35, -1, 0, -0.2 },
			RightHand = { 0.7, 5.0, 0.35, 1, 0, -0.2 },
		}),
		"InOut",
	},
}
local SQUARES = { { -0.7, 3.4 }, { 0.9, 3.1 }, { 0.1, 3.9 }, { 1.4, 3.6 }, { 0.3, 3.2 } }
for i, s in SQUARES do
	local from = 48 + (i - 1) * 18
	table.insert(blind, { from, with(PLAYS, { RightHand = { s[1], s[2] + 0.7, -1.8, 1, -0.2, 0.2 } }), "InOut" })
	table.insert(
		blind,
		{ from + 6, with(PLAYS, { RightHand = { s[1], s[2], -2.2, 1, -0.2, 0.2 }, Look = { 4, s[1] * -8, 0 } }), "In" }
	)
end
for _, key in
	{
		{
			140,
			free({
				Look = { 6, 0, 4 },
				RightHand = { 1.12, 2.9, -0.2, 1, 0, 0.5 },
				LeftHand = { -1.12, 2.9, -0.2, -1, 0, 0.5 },
			}),
			"InOut",
		},
		{
			158,
			free({
				Look = { 6, 0, 6 },
				RightHand = { 1.12, 2.9, -0.2, 1, 0, 0.5 },
				LeftHand = { -1.12, 2.9, -0.2, -1, 0, 0.5 },
			}),
			"Linear",
		},
		{ 170, free({ Look = { -4, 0, 0 }, RightHand = { 0.4, 5.0, -0.8, 1, -0.2, 0 } }), "InOut" },
		{ 178, free({ Look = { 2, 0, 0 }, RightHand = { 0.6, 3.9, -1.0, 1, -0.2, 0.2 } }), "InOut" },
		{ 196, FREE, "InOut" },
	}
do
	table.insert(blind, key)
end
local BlindFold = clip(196, blind, { Faces = { { 0, "Smug" }, { 20, "Shut" }, { 172, "Calm" }, { 180, "Smug" } } })

-- One Crown More: up on one finger, round and round, flipped onto her head, a look at you, and off again.
local FINGER = free({ Look = { 4, -26, 0 }, RightHand = { 1.35, 4.5, -1.2, 1, -0.6, 0.2 } })
local CrownSpin = clip(170, {
	{ 0, FREE },
	{ 14, free({ Look = { -10, -20, 0 }, RightHand = { 1.0, 3.4, -1.5, 1, -0.4, 0.2 } }), "InOut" },
	{ 26, FINGER, "InOut" },
	{ 50, with(FINGER, { RightHand = { 1.35, 4.35, -1.2, 1, -0.6, 0.2 }, Look = { 4, -26, 5 } }), "InOut" },
	{ 74, FINGER, "InOut" },
	{ 82, with(FINGER, { RightHand = { 1.2, 3.9, -1.3, 1, -0.6, 0.2 }, Root = { 0, -8, 0, 0, -0.18, 0 } }), "InOut" },
	{ 88, with(FINGER, { RightHand = { 1.25, 5.3, -1.0, 1, -0.6, 0.2 }, Look = { 22, 0, 0 } }), "In" },
	{ 106, free({ Look = { 2, 0, 0 }, RightHand = { 1.12, 2.9, -0.2, 1, 0, 0.5 } }), "InOut" },
	{ 128, free({ Look = { 0, 0, 9 }, RightHand = { 1.12, 2.9, -0.2, 1, 0, 0.5 } }), "InOut" },
	{ 142, free({ Look = { -4, 0, 0 }, RightHand = { 0.7, 5.9, -0.4, 1, -0.3, 0 } }), "InOut" },
	{ 156, free({ Look = { -4, 0, 0 }, RightHand = { 1.5, 3.7, -1.3, 1, -0.4, 0.2 } }), "InOut" },
	{ 170, FREE, "InOut" },
}, { Faces = { { 0, "Calm" }, { 26, "Smug" }, { 88, "Shock" }, { 102, "Grin" }, { 144, "Calm" } } })

-- Kitchen Table: sits, sets a pawn, nods at the other chair, and waits. Goes on until somebody ends it.
local SITS = {
	Root = { -6, 0, 0, 0, -1.02, 0.35 },
	Waist = { -6, 0, 0 },
	Look = { -14, 0, 0 },
	LeftHand = { -0.75, 2.75, -1.5, -1, 0, 0.2 },
	RightHand = { 0.75, 2.75, -1.5, 1, 0, 0.2 },
	LeftFoot = { -0.45, -0.8, 0, 0, 6 },
	RightFoot = { 0.45, -0.7, 0, 0, -6 },
}
local THINKS = with(SITS, { RightHand = { 0.35, 3.45, -1.25, 1, -0.6, 0 }, Look = { -20, 0, 5 } })
local KitchenBoard = clip(300, {
	{ 0, SITS },
	{ 20, with(SITS, { RightHand = { 0.5, 3.4, -2.1, 1, 0, 0.2 } }), "InOut" },
	{ 32, with(SITS, { RightHand = { 0.2, 2.85, -2.4, 1, 0, 0.2 } }), "InOut" },
	{ 50, with(SITS, { Look = { 0, 0, 0 } }), "InOut" },
	{
		70,
		with(SITS, { Look = { 2, 0, 6 }, LeftHand = { -0.9, 3.2, -2.3, -1, -0.3, 0.2 }, LeftWrist = { -50, 0, 0 } }),
		"InOut",
	},
	{
		104,
		with(SITS, { Look = { 2, 0, 6 }, LeftHand = { -0.9, 3.2, -2.3, -1, -0.3, 0.2 }, LeftWrist = { -50, 0, 0 } }),
		"Linear",
	},
	{ 126, THINKS, "InOut" },
	{ 250, with(THINKS, { Look = { -22, 6, 5 } }), "InOut" },
	{ 300, SITS, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 62, "Smug" }, { 124, "Calm" } } })

return { ScarfThrow = ScarfThrow, BlindFold = BlindFold, CrownSpin = CrownSpin, KitchenBoard = KitchenBoard }
