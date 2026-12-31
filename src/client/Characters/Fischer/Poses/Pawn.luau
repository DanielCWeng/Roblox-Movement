--!nonstrict
-- The Poisoned Pawn: Long Diagonal with the button held. All the way in; and, if nobody was there, the tug to get out again.

local Clip = require("../../../Anim/Clip")
local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")
local STANDS = require("./Stands")

local clip, with, blade, case = Clip.new, Posture.with, Hold.blade, Hold.case

-- He bends down to it and measures the way along his own blade: longer, and lower, than for any other of his cuts.
local AIMS = case(
	blade({
		Root = { -30, -64, 0, 0, -1.05, 0.5 },
		Waist = { -6, -12, 0 },
		Look = { -6, 0, 0 },
		LeftHand = { -0.35, 2.6, -1.75, -1, 0, 0 },
		RightHand = { 1.1, 3.4, 1.55, 1, 0.2, 0.3 },
		LeftFoot = { -0.45, -1.35, 0, 0, 0 },
		RightFoot = { 0.65, 1.55, 0, -30, -34 },
	}, { 0.1, 0.02, 1 }),
	{ 0, -1, -0.1 },
	{ 1, 0, 0.4 }
)
local AIMS_LONGER = with(AIMS, { Root = { -33, -70, 0, 0, -1.12, 0.72 } })
-- Everything he has, and nothing left to come back with.
local ALL_IN = blade({
	Root = { -44, 70, 0, 0, -1.12, -1.15 },
	Waist = { -10, 12, 0 },
	Look = { 6, 0, 0 },
	LeftHand = { -0.8, 3.7, 2, -0.7, 0.5, 0.4 },
	RightHand = { 0.05, 3.1, -3.3, 1, 0, 0 },
	LeftFoot = { -0.45, 2.15, 0.15, -64, 20 },
	RightFoot = { 0.4, -2.1, 0.02, 0, 0 },
}, { 0, -0.12, -1 })
local PoisonedPawn = clip(50, {
	{ 0, with(AIMS, { Root = { -20, -40, 0, 0, -0.7, 0.2 } }) },
	{ 7, AIMS, "Out" },
	{ 19, AIMS_LONGER, "Linear" },
	{ 22, ALL_IN, "In" },
	{ 36, ALL_IN, "Linear" },
	{ 50, STANDS, "InOut" },
}, { Contact = 22, Faces = { { 0, "Fierce" }, { 40, "Calm" } } })

-- The blade is fast between two pawns. Three tugs, each with more of himself in it.
local FAST = blade({
	Root = { -24, 34, 0, 0, -0.72, -0.55 },
	Waist = { -8, 10, 0 },
	Look = { -14, 0, 0 },
	LeftHand = { -0.5, 2.5, -2.05, -1, 0.1, 0 },
	RightHand = { 0.25, 2.6, -2.35, 1, 0.1, 0 },
	LeftFoot = { -0.55, 1.1, 0, -24, 14 },
	RightFoot = { 0.5, -1.4, 0, 0, 0 },
}, { 0, -0.4, -1 })
local function tugs(share: number)
	return blade(
		with(FAST, {
			Root = { -24 + 34 * share, 34 - 14 * share, 0, 0, -0.72 - 0.2 * share, -0.55 + 0.75 * share },
			Look = { -14 + 24 * share, 0, 6 * share },
			LeftHand = { -0.5, 2.5, -2.05 + 0.25 * share, -1, 0.1, 0 },
			RightHand = { 0.25, 2.6, -2.35 + 0.25 * share, 1, 0.1, 0 },
		}),
		{ 0, -0.4, -1 }
	)
end
local LOOKS_ROUND = with(FAST, { Look = { -20, 62, 0 } })
local STUMBLES = blade({
	Root = { 20, 10, 6, 0, -0.35, 1.1 },
	Waist = { 8, 0, 0 },
	Look = { -6, 0, 0 },
	LeftHand = { -1.9, 3.9, -0.3, -1, 0.2, 0.2 },
	RightHand = { 1.8, 4.7, -0.2, 1, 0.2, 0.2 },
	LeftFoot = { -0.6, -0.5, 0.35, 16, 10 },
	RightFoot = { 0.6, 1.7, 0, -20, -20 },
}, { 0.4, 0.75, -0.3 })
local LockedIn = clip(62, {
	{ 0, ALL_IN },
	{ 6, FAST, "Out" },
	{ 12, LOOKS_ROUND, "InOut" },
	{ 17, FAST, "InOut" },
	{ 21, tugs(0.45), "In" },
	{ 26, FAST, "Out" },
	{ 31, tugs(0.75), "In" },
	{ 37, FAST, "Out" },
	{ 44, tugs(1), "In" },
	{ 48, tugs(1), "Linear" },
	{ 53, STUMBLES, "Out" },
	{ 62, STANDS, "InOut" },
}, { Faces = { { 0, "Shock" }, { 17, "Hurt" }, { 50, "Shock" }, { 58, "Calm" } } })

return { PoisonedPawn = PoisonedPawn, LockedIn = LockedIn }
