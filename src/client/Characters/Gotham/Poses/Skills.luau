--!nonstrict
-- Gotham's four skills, their follow-ups and Takeback. Frames are those of shared/Characters/Gotham.

local Clip = require("../../../Anim/Clip")
local PADS = require("./Pads")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- Knight Fork: a horse about to jump, low across the floor, then left, right, left, right, left, right and both fists
-- apart like a fork. Hits at 15, 20, 24, 28, 32, 36 and 44.
local HORSE = {
	Root = { -22, -10, 0, 0, -0.75, 0.1 },
	Waist = { -10, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.6, 3.3, -1.7, -1, -0.4, 0.2 },
	RightHand = { 0.7, 3.0, -1.2, 1, -0.4, 0.2 },
	LeftWrist = { -60, 0, 0 },
	RightWrist = { -60, 0, 0 },
	LeftFoot = { -0.7, 0.6, 0, -30, 6 },
	RightFoot = { 0.75, 0.9, 0, -30, -10 },
}
local LEAPS = {
	Root = { -14, 0, 0, 0, 0.15, -0.2 },
	Waist = { -4, 0, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -0.6, 4.2, -1.9, -1, -0.4, 0.2 },
	RightHand = { 0.75, 3.7, -1.3, 1, -0.4, 0.2 },
	LeftWrist = { -70, 0, 0 },
	RightWrist = { -70, 0, 0 },
	LeftLeg = { 96, 0, -4, -100, 10 },
	RightLeg = { -20, 0, 6, -50, -40 },
}
local PALM = {
	Root = { -14, -40, 0, 0, -0.5, -0.5 },
	Waist = { -8, -20, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -0.05, 4.1, -2.7, -1, -0.4, 0.1 },
	LeftWrist = { 72, 0, 0 },
	RightHand = { 1, 3.4, -0.2, 0.8, -0.3, 1 },
	LeftFoot = { -0.65, -1.35, 0, 0, 6 },
	RightFoot = { 0.7, 0.85, 0, -40, -20 },
}
local CROSS = {
	Root = { -14, 44, 0, 0, -0.5, -0.6 },
	Waist = { -8, 24, 0 },
	Look = { -2, 0, 0 },
	RightHand = { 0.05, 4.2, -2.8, 1, -0.4, 0.1 },
	LeftHand = { -1, 3.4, -0.3, -0.8, -0.3, 1 },
	LeftFoot = { -0.65, -1.35, 0, 0, 10 },
	RightFoot = { 0.7, 0.85, 0, -40, -10 },
}
local FORK = {
	Root = { -16, 0, 0, 0, -0.65, -0.8 },
	Waist = { -10, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.72, 4.5, -2.65, -1, -0.2, 0 },
	RightHand = { 0.72, 4.5, -2.65, 1, -0.2, 0 },
	LeftFoot = { -0.8, -1.35, 0, 0, 8 },
	RightFoot = { 0.8, 1.05, 0, -46, -8 },
}
local GATHERS = with(FORK, {
	Root = { -4, 0, 0, 0, -0.6, 0 },
	Waist = { 6, 0, 0 },
	LeftHand = { -0.55, 3.4, -0.45, -1, 0, 0.8 },
	RightHand = { 0.55, 3.4, -0.45, 1, 0, 0.8 },
})
local LOW = with(LEAPS, {
	Root = { -34, -12, 0, 0, -0.7, -0.2 },
	LeftLeg = { 74, 0, -4, -84, 10 },
	RightLeg = { -34, 0, 6, -40, -40 },
})
local flurry = {
	{ 0, PADS },
	{ 3, HORSE, "Out" },
	{ 8, LOW, "Out" },
	{ 12, with(LOW, { LeftHand = { -0.9, 3.8, -0.4, -1, 0, 1 }, LeftWrist = { 72, 0, 0 } }), "Linear" },
	{ 15, PALM, "In" },
}
for i, frame in { 20, 24, 28, 32, 36 } do -- higher and lower in turn, so that the arms are never the same twice
	local fist = if i % 2 == 1 then CROSS else PALM
	local hand = if i % 2 == 1 then "RightHand" else "LeftHand"
	local at = table.clone((fist :: any)[hand])
	at[2] += if i % 3 == 0 then -0.7 elseif i % 3 == 1 then 0.35 else -0.2
	table.insert(flurry, { frame, with(fist, { [hand] = at }), "In" })
end
table.insert(flurry, { 40, GATHERS, "Out" })
table.insert(flurry, { 44, FORK, "In" })
table.insert(flurry, { 48, with(FORK, { Root = { -18, 0, 0, 0, -0.68, -0.9 } }), "Out" })
table.insert(flurry, { 56, PADS, "InOut" })
local KnightFork = clip(56, flurry, { Contact = 15, Faces = { { 3, "Smug" }, { 14, "Shout" }, { 48, "Calm" } } })

local TUCK = {
	Root = { -24, 0, 0, 0, 0.35, 0 },
	Waist = { -30, 0, 0 },
	Look = { -30, 0, 0 },
	LeftArm = { 30, 0, -50, 70 },
	RightArm = { 30, 0, 50, 70 },
	LeftLeg = { 118, 0, -6, -124, 20 },
	RightLeg = { 118, 0, 6, -124, 20 },
}
local STOMP = {
	Root = { 10, 0, 0, 0, 0.1, 0 },
	Waist = { -14, 0, 0 },
	Look = { -34, 0, 0 },
	LeftArm = { 60, 0, -96, 10 },
	RightArm = { 60, 0, 96, 10 },
	LeftLeg = { 18, 0, -14, -8, 10 },
	RightLeg = { 18, 0, 14, -8, 10 },
}
local ForkStomp = clip(36, {
	{ 0, TUCK },
	{ 9, with(TUCK, { Root = { -34, 0, 0, 0, 0.6, 0 } }), "Out" },
	{ 13, STOMP, "In" },
	{
		18,
		{
			Root = { -34, 0, 0, 0, -1.05, 0 },
			Waist = { -20, 0, 0 },
			Look = { -6, 0, 0 },
			LeftArm = { 20, 0, -74, 20 },
			RightArm = { 20, 0, 74, 20 },
			LeftFoot = { -0.95, -0.25, 0, 0, 18 },
			RightFoot = { 0.95, -0.25, 0, 0, -18 },
		},
		"Out",
	},
	{ 36, PADS, "InOut" },
}, { Contact = 13, Faces = { { 0, "Grin" }, { 11, "Shout" }, { 26, "Calm" } } })

-- THE ROOOOK!: both hands far behind the head, where it unfolds; down like a stamp at 19; nobody there: up to the
-- side at 32, and round with it.
local REACH = {
	Root = { 16, 0, 0, 0, -0.35, 0.2 },
	Waist = { 26, 0, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -0.55, 6.1, 0.55, -1, 0.3, -0.4 },
	RightHand = { 0.55, 6.1, 0.55, 1, 0.3, -0.4 },
	LeftFoot = { -0.85, -0.7, 0, 0, 12 },
	RightFoot = { 0.9, 0.7, 0, 0, -26 },
}
local STAMP = {
	Root = { -42, 0, 0, 0, -0.95, -0.35 },
	Waist = { -34, 0, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -0.55, 1.7, -2.6, -1, 0.3, 0.3 },
	RightHand = { 0.55, 1.7, -2.6, 1, 0.3, 0.3 },
	LeftFoot = { -0.95, -0.95, 0, 0, 14 },
	RightFoot = { 0.95, 0.75, 0, -20, -20 },
}
local SIDE = {
	Root = { -8, -70, 6, 0, -0.62, 0.2 },
	Waist = { 4, -40, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { 0.95, 4.0, 1.15, -0.2, 0.4, -1 },
	RightHand = { 1.6, 4.1, 0.95, 0.8, 0.2, 0.4 },
	LeftFoot = { -0.8, -0.85, 0, 0, -30 },
	RightFoot = { 0.9, 0.8, 0, 0, -60 },
}
local TheRook = clip(45, {
	{ 0, PADS },
	{
		7,
		with(REACH, { Root = { 8, 0, 0, 0, -0.6, 0.1 }, LeftHand = { -0.7, 5.6, 0.1 }, RightHand = { 0.7, 5.6, 0.1 } }),
		"Out",
	},
	{ 15, with(REACH, { Root = { 20, 0, 0, 0, -0.2, 0.25 }, LeftFoot = { -0.85, -0.7, 0, 14, 12 } }), "Spline" },
	{ 19, STAMP, "In" },
	{ 24, with(STAMP, { Root = { -44, 0, 0, 0, -1.05, -0.35 } }), "Out" },
	{ 32, SIDE, "InOut" },
	{ 45, PADS, "InOut" },
}, { Contact = 19, Faces = { { 3, "Shout" }, { 34, "Calm" } } })

local RELEASED = {
	Root = { -26, 62, -8, 0, -0.62, -0.7 },
	Waist = { -12, 40, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -1.7, 3.5, -1.1, -1, -0.2, 0.5 },
	RightHand = { -0.35, 4.3, -2.6, 1, 0.1, -0.2 },
	LeftFoot = { -0.85, -0.6, 0, 0, 24 },
	RightFoot = { 0.6, 1.35, 0.1, -56, 20 },
}
local RookThrow = clip(23, {
	{ 0, SIDE },
	{ 1, with(RELEASED, { Root = { -14, 20, 0, 0, -0.6, -0.3 } }), "In" },
	{ 6, RELEASED, "Out" },
	{ 13, with(RELEASED, { Root = { -22, 70, -8, 0, -0.62, -0.6 } }), "Out" },
	{ 23, PADS, "InOut" },
}, { Contact = 1, Faces = { { 0, "Shout" }, { 14, "Calm" } } })

-- En Passant: the fist comes up beside the ear and waits there (the flash is on it from 13 to 21), one long step, and it
-- lands at 26. He has turned away already when the second blow arrives at 47.
local COCKED = with(PADS, {
	Root = { -6, -46, 0, 0, -0.58, 0.25 },
	Waist = { 0, -30, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -0.45, 4.1, -1.7 },
	RightHand = { 1.25, 4.35, 0.45, 0.9, 0, 0.9 },
	RightWrist = { 0, 0, 0 },
})
local HAYMAKER = {
	Root = { -20, 52, 0, 0, -0.62, -0.75 },
	Waist = { -10, 34, 0 },
	Look = { -2, 0, 0 },
	RightHand = { 0, 4.2, -3.05, 1, -0.2, 0.1 },
	LeftHand = { -1.0, 3.2, 0.1 },
	LeftFoot = { -0.7, -1.4, 0, 0, 12 },
	RightFoot = { 0.7, 1.2, 0, -52, 24 },
}
local WAITS = with(COCKED, { Root = { -7, -54, 0, 0, -0.68, 0.35 }, RightHand = { 1.35, 4.6, 0.7, 0.9, 0, 0.9 } })
local TURNS_AWAY = with(PADS, {
	Root = { 2, -58, 0, 0, -0.2, 0 },
	Waist = { 6, -20, 0 },
	Look = { 4, -46, 0 },
	RightHand = { 1.7, 4.7, -0.5, 1, -0.6, 0.2 }, -- over the shoulder: there it comes
})
local EnPassant = clip(64, {
	{ 0, PADS },
	{ 8, COCKED, "Out" },
	{ 21, WAITS, "Linear" },
	{ 26, HAYMAKER, "In" },
	{ 31, with(HAYMAKER, { Root = { -22, 60, 0, 0, -0.65, -0.8 } }), "Out" },
	{ 40, TURNS_AWAY, "InOut" },
	{ 47, with(TURNS_AWAY, { RightHand = { 1.9, 5, -0.9, 1, -0.6, 0.2 } }), "Out" },
	{ 64, PADS, "InOut" },
}, { Contact = 26, Faces = { { 5, "Smug" }, { 13, "Grin" }, { 24, "Shout" }, { 38, "Smug" }, { 54, "Calm" } } })

local RISES = {
	Root = { 4, 40, 0, 0, -0.25, -0.5 },
	Waist = { 10, 26, 0 },
	Look = { 6, 0, 0 },
	RightHand = { 0.2, 5.5, -1.9, 0.9, -0.8, 0.2 },
	LeftHand = { -1.1, 2.9, 0.2 },
	LeftFoot = { -0.7, -0.95, 0, 0, 12 },
	RightFoot = { 0.65, 0.8, 0.25, -58, 16 },
}
-- From behind and from below; the fist is ready again from 20 to 28. The push at 29, if nobody pressed.
local Stunner = clip(46, {
	{ 0, with(COCKED, { Root = { -14, -56, 0, 0, -0.85, 0.2 }, RightHand = { 1.2, 2.4, 0.3, 0.9, 0.2, 0.9 } }) },
	{ 4, with(COCKED, { Root = { -20, -60, 0, 0, -0.95, 0.1 }, RightHand = { 1.2, 2.1, 0.3, 0.9, 0.2, 0.9 } }), "Out" },
	{ 7, RISES, "In" },
	{ 13, with(RISES, { Root = { 8, 48, 0, 0, -0.18, -0.5 }, RightHand = { 0, 5.7, -1.6, 0.9, -0.8, 0.2 } }), "Out" },
	{ 20, COCKED, "InOut" },
	{ 26, WAITS, "Linear" },
	{ 30, HAYMAKER, "In" },
	{ 35, with(HAYMAKER, { Root = { -22, 60, 0, 0, -0.65, -0.8 } }), "Out" },
	{ 46, PADS, "InOut" },
}, { Contact = 7, Faces = { { 0, "Grin" }, { 5, "Shout" }, { 16, "Grin" }, { 38, "Calm" } } })

-- Come on then: arms wide, chin out.
local OPEN = {
	Root = { 6, 0, 0, 0, -0.14, 0 },
	Waist = { 14, 0, 0 },
	Look = { 12, 0, 0 },
	LeftHand = { -2.35, 4.2, -0.5, -0.4, -1, 0.3 },
	RightHand = { 2.35, 4.2, -0.5, 0.4, -1, 0.3 },
	LeftWrist = { 10, 0, -30 },
	RightWrist = { 10, 0, 30 },
	LeftFoot = { -0.85, -0.05, 0, 0, 16 },
	RightFoot = { 0.85, 0.1, 0, 0, -16 },
}
local CounterGambit = clip(62, {
	{ 0, PADS },
	{ 4, OPEN, "Out" },
	{ 16, with(OPEN, { Waist = { 17, 4, 0 }, Look = { 14, 6, 0 } }), "Spline" },
	{ 28, with(OPEN, { Waist = { 13, -4, 0 }, Look = { 10, -6, 0 } }), "Spline" },
	{ 40, OPEN, "Spline" },
	{ 62, PADS, "InOut" },
}, { Contact = 4, Faces = { { 2, "Grin" }, { 42, "Calm" } } })

local COIL = {
	Root = { -30, -60, -10, 0, -1.05, 0 },
	Waist = { -14, -14, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { -0.5, 3.4, -1.7 },
	RightHand = { 0.9, 2.6, -0.5 },
	LeftFoot = { -0.65, -0.55, 0, 0, -20 },
	RightFoot = { 0.8, 0.8, 0, -30, -60 },
}
-- Standing on one foot, the body one line from the hand to the heel.
local KICK = {
	Root = { 42, 78, -20, 0, -0.12, 0.35 },
	Waist = { 10, 10, 0 },
	Look = { 10, 0, 0 },
	LeftArm = { -40, 0, -50, 20 },
	RightArm = { -60, 0, 40, 20 },
	LeftFoot = { -0.3, 0.2, 0, -20, 60 },
	RightLeg = { 78, 0, 42, -4, -30 },
}
local GambitAccepted = clip(25, {
	{ 0, OPEN },
	{ 4, COIL, "Out" },
	{ 8, KICK, "In" },
	{ 13, with(KICK, { Root = { 46, 88, -22, 0, -0.06, 0.4 } }), "Out" },
	{ 25, PADS, "InOut" },
}, { Contact = 8, Faces = { { 0, "Shock" }, { 4, "Shout" }, { 18, "Smug" } } })

local PALMS = {
	Root = { 10, 0, 0, 0, -0.35, 0.3 },
	Waist = { 6, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.7, 4.3, -2.2, -1, -0.4, 0 },
	RightHand = { 0.7, 4.3, -2.2, 1, -0.4, 0 },
	LeftWrist = { 80, 0, 0 },
	RightWrist = { 80, 0, 0 },
	LeftFoot = { -0.7, -0.7, 0, 0, 8 },
	RightFoot = { 0.8, 0.6, 0, -16, -24 },
}
local Takeback = clip(20, {
	{ 0, PALMS },
	{
		5,
		with(PALMS, { LeftHand = { -0.95, 4.4, -2.1, -1, -0.4, 0 }, RightHand = { 0.45, 4.2, -2.3, 1, -0.4, 0 } }),
		"InOut",
	},
	{
		10,
		with(PALMS, { LeftHand = { -0.45, 4.2, -2.3, -1, -0.4, 0 }, RightHand = { 0.95, 4.4, -2.1, 1, -0.4, 0 } }),
		"InOut",
	},
	{ 20, PADS, "InOut" },
}, { Face = "Shock" })

return {
	KnightFork = KnightFork,
	ForkStomp = ForkStomp,
	TheRook = TheRook,
	RookThrow = RookThrow,
	EnPassant = EnPassant,
	Stunner = Stunner,
	CounterGambit = CounterGambit,
	GambitAccepted = GambitAccepted,
	Takeback = Takeback,
}
