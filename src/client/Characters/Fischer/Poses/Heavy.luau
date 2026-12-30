--!nonstrict
-- His skills with the Rook, and those he has with either piece: the queen and the back room.

local Clip = require("../../../Anim/Clip")
local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")
local STANDS = require("./Stands")

local clip, with, blade = Clip.new, Posture.with, Hold.blade

-- Back Rank: hammer low, shoulder in, and then he simply doesn't stop.
local LOW_HAMMER = blade({
	Root = { -26, 46, 0, 0, -1, 0.35 },
	Waist = { -10, 14, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { -0.9, 2.3, 0.9, -1, 0, 0.4 },
	RightHand = { 1.05, 2.5, 0.65, 0.9, 0, 0.5 },
	LeftFoot = { -0.55, 1.2, 0, -30, 20 },
	RightFoot = { 0.6, -0.8, 0, 0, 0 },
}, { 0.3, -0.35, 0.9 })
local function pushes(step: number)
	return blade({
		Root = { -36, 58, 0, 0, -0.8 + 0.05 * step, -0.9 },
		Waist = { -8, 16, 0 },
		Look = { 0, 0, 0 },
		LeftHand = { -1.1, 2.9, 1.3, -1, 0, 0.4 },
		RightHand = { 0.1, 3.7, -2.35, 1, 0.1, 0 },
		LeftFoot = {
			-0.5,
			if step > 0 then -1.1 else 1.9,
			if step > 0 then 0 else 0.5,
			if step > 0 then 0 else -60,
			10,
		},
		RightFoot = { 0.5, if step > 0 then 1.7 else -1.3, if step > 0 then 0.5 else 0, if step > 0 then -60 else 0, 0 },
	}, { -0.35, 0.05, -1 })
end
local BackRank = clip(60, {
	{ 0, STANDS },
	{ 9, LOW_HAMMER, "Out" },
	{ 13, LOW_HAMMER, "Linear" },
	{ 16, pushes(0), "In" },
	{ 22, pushes(1), "Spline" },
	{ 28, pushes(0), "Spline" },
	{ 34, pushes(1), "Spline" },
	{ 40, pushes(0), "Spline" },
	{
		44,
		blade(
			with(pushes(0), { Root = { -26, 84, 0, 0, -0.85, -1.2 }, LeftFoot = { -0.5, 1.4, 0, -40, 20 } }),
			{ -0.8, 0.1, -0.7 }
		),
		"Out",
	},
	{
		50,
		blade(
			with(pushes(0), { Root = { -20, 80, 0, 0, -0.8, -1 }, LeftFoot = { -0.5, 1.4, 0, -40, 20 } }),
			{ -0.8, 0, -0.7 }
		),
		"Linear",
	},
	{ 60, STANDS, "InOut" },
}, { Contact = 16, Faces = { { 0, "Fierce" }, { 42, "Shout" }, { 52, "Calm" } } })

-- Crush the Mind: all the way up, a long pause, straight down.
local HAMMER_UP = blade({
	Root = { 12, 0, 0, 0, 0.08, 0.1 },
	Waist = { 20, 0, 0 },
	Look = { -12, 0, 0 },
	LeftHand = { -1.7, 3, -0.3, -1, 0, 0.3 },
	RightHand = { 0.3, 5.55, 0.3, 1, 0.3, 0 },
	LeftFoot = { -0.65, -0.35, 0, 0, 8 },
	RightFoot = { 0.65, 0.55, 0, -26, -10 },
}, { 0, 0.62, 0.8 })
local HAMMER_DOWN = blade({
	Root = { -42, 0, 0, 0, -0.95, -0.35 },
	Waist = { -26, 0, 0 },
	Look = { -14, 0, 0 },
	LeftHand = { -1.25, 2.9, 0.9, -1, 0.2, 0.4 },
	RightHand = { 0.1, 1.9, -2.35, 1, 0.1, 0 },
	LeftFoot = { -0.7, 0.9, 0, -30, 10 },
	RightFoot = { 0.7, -1, 0, 0, -4 },
}, { 0, -0.45, -0.9 })
local CrushTheMind = clip(49, {
	{ 0, STANDS },
	{
		6,
		blade(
			with(
				HAMMER_UP,
				{ Root = { -10, -20, 0, 0, -0.5, 0.1 }, RightHand = { 1.2, 2.4, -0.6 }, LeftHand = { -1.2, 2.5, 0 } }
			),
			{ 0.2, -0.8, -0.4 }
		),
		"Out",
	},
	{ 14, HAMMER_UP, "Out" },
	{ 21, with(HAMMER_UP, { Root = { 15, 0, 0, 0, 0.14, 0.14 } }), "Linear" },
	{ 24, HAMMER_DOWN, "In" },
	{ 32, HAMMER_DOWN, "Linear" },
	{ 41, with(STANDS, { Root = { -4, -6, 0, 0, -0.14, 0 }, Look = { -16, 0, 0 } }), "InOut" }, -- breathes out
	{ 49, STANDS, "InOut" },
}, { Contact = 24, Faces = { { 0, "Fierce" }, { 22, "Shout" }, { 32, "Shut" }, { 46, "Calm" } } })

-- The Queen: one look at her, and she is gone. The hand is empty but for her (Effects/Queen).
local LOOKS_AT_HER = {
	Root = { 2, -14, 0, 0, -0.06, 0.05 },
	Waist = { 2, -6, 0 },
	Look = { 4, -10, 0 },
	LeftHand = { -1.2, 2.25, 0.05, -0.7, 0.1, 0.6 },
	RightHand = { 0.75, 4.2, -1.45, 1, -0.5, 0.2 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.45, -0.3, 0, 0, 5 },
	RightFoot = { 0.5, 0.35, 0, 0, -18 },
}
local SPEAR_BACK = {
	Root = { 12, -62, 6, 0, -0.45, 0.4 },
	Waist = { 8, -20, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.6, 4.2, -1.55, -1, -0.2, 0 },
	RightHand = { 1.35, 5.05, 1.15, 1, -0.2, 0.3 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.5, -1.25, 0.12, 14, 0 },
	RightFoot = { 0.6, 0.95, 0, -8, -50 },
}
local LETS_GO = {
	Root = { -24, 54, -4, 0, -0.65, -0.7 },
	Waist = { -14, 22, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.3, 2.7, 1, -1, 0.2, 0.4 },
	RightHand = { 0.2, 4.3, -2.75, 1, 0.1, 0 },
	RightWrist = { 20, 0, 0 },
	LeftFoot = { -0.5, -1.35, 0, 0, 0 },
	RightFoot = { 0.55, 1.2, 0, -50, -10 },
}
local TheQueen = clip(37, {
	{ 0, STANDS },
	{ 4, LOOKS_AT_HER, "Out" },
	{ 9, LOOKS_AT_HER, "Linear" },
	{ 14, SPEAR_BACK, "Out" },
	{ 18, LETS_GO, "In" },
	{ 25, with(LETS_GO, { RightHand = { -0.2, 3.4, -2.2, 1, 0.1, 0 } }), "Out" },
	{ 37, STANDS, "InOut" },
}, { Contact = 18, Faces = { { 0, "Calm" }, { 13, "Fierce" }, { 28, "Calm" } } })

-- Again: there, and once round with her in his hand.
local SWEEPS = blade({
	Root = { -10, 0, 0, 0, -0.55, -0.1 },
	Waist = { -4, 24, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -1.55, 3.4, -0.2, -1, 0, 0.3 },
	RightHand = { 1.05, 3.8, -2.05, 1, 0, 0 },
	LeftFoot = { -0.8, 0.5, 0, -16, 20 },
	RightFoot = { 0.8, -0.6, 0, -16, -10 },
}, { 0.3, 0.02, -1 })
local AfterTheQueen = clip(29, {
	{
		0,
		blade(
			with(STANDS, { Root = { -8, -70, 0, 0, -0.5, 0 }, RightHand = { 1.5, 3.5, 0.4, 1, 0, 0.5 } }),
			{ 0.7, 0.1, 0.7 }
		),
	},
	{ 5, blade(with(SWEEPS, { Root = { -8, -90, 0, 0, -0.6, 0 }, Look = { 0, -40, 0 } }), { 0.9, 0, 0.2 }), "Out" },
	{ 8, SWEEPS, "In" },
	{ 13, with(SWEEPS, { Spin = { 180, 0 }, Look = { 0, 180, 0 } }), "Linear" },
	{ 18, with(SWEEPS, { Spin = { 330, 0 }, Look = { 0, 340, 0 } }), "Out" },
	{ 29, with(STANDS, { Spin = { 360, 0 }, Look = { 0, 360, 0 } }), "InOut" },
}, { Contact = 8, Faces = { { 0, "Fierce" }, { 20, "Calm" } } })

-- The Back Room: a hand on a handle that wasn't there, and out of the other one as if he had only been next door.
local AT_THE_HANDLE = blade({
	Root = { -2, -46, 0, 0, -0.08, 0 },
	Waist = { 0, -10, 0 },
	Look = { -8, -60, 0 },
	LeftHand = { -1.1, 2.25, -0.5, -0.8, 0.1, 0.5 },
	RightHand = { 1.7, 3.0, -1.0, 0.4, -0.6, 0.8 },
	LeftFoot = { -0.3, -0.35, 0, 0, -30 },
	RightFoot = { 0.6, 0.25, 0, 0, -50 },
}, { 0.5, -0.8, 0.3 })
local STEPS_OUT = blade(
	with(STANDS, {
		Root = { -3, -4, 0, 0, -0.12, -0.2 },
		LeftFoot = { -0.4, 0.6, 0, -30, 4 },
		RightFoot = { 0.42, -0.9, 0, 6, -4 },
	}),
	{ 0.3, -0.5, 0.8 }
)
local BackRoom = clip(54, {
	{ 0, STANDS },
	{ 5, AT_THE_HANDLE, "Out" },
	{ 10, with(AT_THE_HANDLE, { Root = { -8, -80, 0, 0.7, -0.15, 0 }, Look = { 0, -88, 0 } }), "In" },
	{ 38, STEPS_OUT, "Linear" },
	{ 46, STEPS_OUT, "Linear" },
	{ 54, STANDS, "InOut" },
}, { Face = "Calm" })

return {
	BackRank = BackRank,
	CrushTheMind = CrushTheMind,
	TheQueen = TheQueen,
	AfterTheQueen = AfterTheQueen,
	BackRoom = BackRoom,
}
