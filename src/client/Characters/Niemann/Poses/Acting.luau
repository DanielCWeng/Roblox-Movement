--!nonstrict
-- Wild Card in his scenes and emotes. Lengths follow docs/v3/scenes/niemann.md.

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local OPEN = require("./Open")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local TALL = with(OPEN, {
	Root = { 4, 0, 0, 0, -0.06, 0 },
	Waist = { 6, 0, 0 },
	Look = { 2, 0, 4 },
	LeftHand = { -0.95, 2.55, -0.45, -1, 0.1, 0.5 },
	RightHand = { 1.0, 2.55, -0.45, 1, 0.1, 0.5 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.5, -0.1, 0, 0, 8 },
	RightFoot = { 0.55, 0.15, 0, 0, -16 },
})

-- Flicks the collar with one hand, chin up.
local AT_COLLAR = with(TALL, {
	Look = { 6, -8, 8 },
	RightHand = { 0.52, 4.3, -0.98, 1, -0.5, 0.1 },
	RightWrist = { -20, 0, 0 },
})
local FLICKED = with(AT_COLLAR, {
	Look = { 12, -12, 8 },
	Waist = { 9, 0, 0 },
	RightHand = { 0.95, 4.75, -1.3, 1, -0.5, 0.1 },
	RightWrist = { 50, 0, 0 },
})
local CollarFlick = clip(110, {
	{ 0, OPEN },
	{ 16, AT_COLLAR, "InOut" },
	{ 26, with(AT_COLLAR, { Look = { -14, -10, 4 } }), "InOut" }, -- a speck of dust
	{ 40, with(AT_COLLAR, { Look = { -14, -10, 4 } }), "Linear" },
	{ 44, FLICKED, "Out" },
	{ 64, FLICKED, "Linear" },
	{ 84, with(FLICKED, { Look = { 8, 30, 8 } }), "InOut" },
	{ 110, OPEN, "InOut" },
}, { Faces = { { 0, "Smug" }, { 24, "Calm" }, { 44, "Smug" } } })
local Collar = clip(30, {
	{ 0, with(AT_COLLAR, { Look = { -6, -8, 4 } }) },
	{ 12, AT_COLLAR, "InOut" },
	{ 16, FLICKED, "Out" },
	{ 30, with(FLICKED, { Look = { 14, -8, 8 } }), "Out" },
}, { Contact = 16, Face = "Smug" })

-- Wide open for the last row.
local WELCOMES = {
	Root = { 7, 0, 0, 0, -0.06, 0 },
	Waist = { 11, 0, 0 },
	Look = { 12, 0, 0 },
	LeftHand = { -2.15, 4.7, -0.6, -0.4, -0.8, 0.3 },
	RightHand = { 2.15, 4.7, -0.6, 0.4, -0.8, 0.3 },
	LeftWrist = { 30, 0, -20 },
	RightWrist = { 30, 0, 20 },
	LeftFoot = { -0.7, -0.25, 0, 0, 14 },
	RightFoot = { 0.7, 0.2, 0, 0, -18 },
}
local Welcomes = clip(96, {
	{ 0, TALL },
	{ 14, TALL, "Linear" },
	{ 34, WELCOMES, "Out" },
	{ 96, with(WELCOMES, { Look = { 16, 0, 0 }, Waist = { 13, 0, 0 } }), "InOut" },
}, { Faces = { { 0, "Smug" }, { 20, "Grin" } } })

-- Leans to the microphone, takes a breath, thinks better of it, and pushes it over with one finger.
local TO_MIC = with(TALL, {
	Root = { -10, 0, 0, 0, -0.14, -0.1 },
	Waist = { -8, 0, 0 },
	Look = { -2, 0, 4 },
	RightHand = { 1.35, 3.0, -1.0, 1, -0.3, 0.3 },
	LeftHand = { -0.95, 2.6, 0.1, -1, 0.1, 0.5 },
})
local LeansToMic = clip(52, {
	{ 0, TALL },
	{ 10, TO_MIC, "InOut" },
	{ 20, with(TO_MIC, { Root = { -4, 0, 0, 0, -0.02, -0.1 }, Waist = { 2, 0, 0 }, Look = { 4, 0, 4 } }), "InOut" },
	{ 32, with(TO_MIC, { Look = { 0, -8, 9 } }), "InOut" },
	{ 40, with(TO_MIC, { RightHand = { 0.75, 3.5, -2.15, 1, -0.4, 0.1 }, Look = { 2, -14, 10 } }), "In" },
	{ 52, with(TALL, { Look = { 4, -18, 10 } }), "Out" },
}, { Faces = { { 0, "Calm" }, { 14, "Shock" }, { 24, "Shut" }, { 29, "Smug" } } })

-- A round is decided. He knew.
local PointsUp = clip(46, {
	{ 0, TALL },
	{ 9, with(TALL, { RightHand = { 1.0, 5.6, -0.5, 0.8, -0.5, 0.2 }, Look = { 3, 0, 8 } }), "Out" },
	{ 46, with(TALL, { RightHand = { 1.0, 5.7, -0.5, 0.8, -0.5, 0.2 }, Look = { 5, 0, 10 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 12, "Smug" } } })
local SHRUGS = with(TALL, {
	Look = { 0, 0, 14 },
	LeftHand = { -1.85, 3.75, -0.95, -0.4, -0.9, 0.2 },
	RightHand = { 1.85, 3.75, -0.95, 0.4, -0.9, 0.2 },
	LeftWrist = { 56, 0, -20 },
	RightWrist = { 56, 0, 20 },
})
local Shrugs = clip(46, {
	{ 0, TALL },
	{ 14, SHRUGS, "Out" },
	{ 26, with(SHRUGS, { Root = { 4, 0, 0, 0, 0.02, 0 } }), "InOut" },
	{ 46, with(SHRUGS, { Look = { 2, 0, 16 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 12, "Smug" } } })

-- Three lost. Hands on his knees; then the shoulders start to move.
local BEATEN = {
	Root = { -26, 0, 0, 0, -0.5, 0.35 },
	Waist = { -34, 0, 0 },
	Look = { -62, 0, 0 },
	LeftHand = { -0.72, 1.95, -0.85, -1, 0.1, 0.4 },
	RightHand = { 0.72, 1.95, -0.85, 1, 0.1, 0.4 },
	LeftFoot = { -0.7, -0.1, 0, 0, 12 },
	RightFoot = { 0.7, 0.1, 0, 0, -12 },
}
local laughs = { { 0, BEATEN } }
for i = 0, 4 do
	table.insert(
		laughs,
		{ 14 + i * 7, with(BEATEN, { Root = { -25, 0, 0, 0, -0.42, 0.35 }, Waist = { -30, 0, 3 } }), "InOut" }
	)
	table.insert(laughs, { 17 + i * 7, with(BEATEN, { Look = { -58 + i * 6, 0, 0 } }), "InOut" })
end

-- Out through the falling tent without looking round.
local Runway = Gait.new({
	Stride = 9.6,
	Reach = 1.15,
	Lift = 0.45,
	Lean = -7,
	Height = -0.1,
	Bounce = 0.15,
	Twist = 15,
	Sway = 8,
	Width = 0.5,
	Arms = { 30, 28, 16, 20 },
	Look = { 5, 0, 5 },
	Face = "Smug",
})
-- The same with both hands in his pockets.
local WalksOff = Gait.new({
	Stride = 8.6,
	Reach = 0.95,
	Lift = 0.4,
	Lean = -4,
	Height = -0.1,
	Bounce = 0.11,
	Twist = 8,
	Sway = 6,
	Width = 0.6,
	Arms = { 0, 0, 0, 0 },
	Hands = {
		LeftHand = { -0.95, 2.5, -0.35, -1, 0.1, 0.5 },
		RightHand = { 0.95, 2.5, -0.35, 1, 0.1, 0.5 },
	},
	Look = { 3, 0, 4 },
	Face = "Smug",
})

-- The finisher: one finger; a microphone at arm's length; and he doesn't look round.
local POKES = {
	Root = { -3, 50, 0, 0, -0.16, -0.3 },
	Waist = { -2, 24, 0 },
	Look = { 0, 0, 6 },
	RightHand = { 0.1, 4.05, -2.55, 1, -0.4, 0 },
	LeftHand = { -0.95, 2.5, 0.3, -1, 0.1, 0.5 },
	LeftFoot = { -0.5, 0.5, 0, 0, 24 },
	RightFoot = { 0.5, -0.6, 0, 0, 0 },
}
local ARM_OUT = with(TALL, {
	Root = { 3, 0, 0, 0, -0.06, 0 },
	Look = { 4, 24, 6 },
	RightHand = { 2.35, 3.9, -0.6, 0.4, -0.8, 0.3 },
	RightWrist = { 0, 0, 0 },
})
local LetsGo = clip(110, {
	{ 0, ARM_OUT },
	{ 8, ARM_OUT, "Linear" },
	{ 13, with(ARM_OUT, { RightWrist = { 52, 0, 0 } }), "Out" }, -- the fingers open
	{ 110, with(ARM_OUT, { RightWrist = { 52, 0, 0 }, Look = { 6, 20, 8 } }), "InOut" },
}, { Face = "Smug" })
local HearsIt = clip(90, {
	{ 0, with(ARM_OUT, { RightWrist = { 52, 0, 0 }, Look = { 2, 8, 2 } }) },
	{ 21, with(ARM_OUT, { RightWrist = { 52, 0, 0 }, Look = { 2, 8, 2 } }), "Linear" },
	{ 44, with(TALL, { Look = { 6, -6, 9 } }), "InOut" },
	{ 90, with(TALL, { Look = { 8, -8, 10 } }), "InOut" },
}, { Faces = { { 0, "Shut" }, { 26, "Smug" } } })

-- For whoever has been tapped: pats the place, looks at the hand, finds nothing.
local PATS = with(OPEN, {
	Root = { -4, 0, 0, 0, -0.14, 0 },
	Waist = { -10, 0, 0 },
	Look = { -34, 0, 0 },
	LeftHand = { -0.3, 3.5, -1.05, -1, -0.5, 0.1 },
	RightHand = { 0.3, 3.9, -1.05, 1, -0.5, 0.1 },
})
local ChecksChest = clip(66, {
	{ 0, PATS },
	{ 8, with(PATS, { LeftHand = { -0.45, 3.0, -1.0, -1, -0.5, 0.1 } }), "InOut" },
	{ 16, with(PATS, { RightHand = { 0.55, 3.2, -1.0, 1, -0.5, 0.1 } }), "InOut" },
	{ 24, PATS, "InOut" },
	{ 38, with(SHRUGS, { Look = { -20, 14, 0 }, Waist = { -2, 0, 0 } }), "Out" },
	{ 66, with(SHRUGS, { Look = { 2, 0, -12 } }), "InOut" },
}, { Faces = { { 0, "Shock" }, { 30, "Calm" } } })
-- For whoever is tapped: arms down, a little back, one look at the finger.
local Tapped = clip(24, {
	{
		0,
		with(OPEN, {
			LeftHand = { -1.25, 2.3, 0.1, -1, 0, 0.3 },
			RightHand = { 1.25, 2.3, 0.1, 1, 0, 0.3 },
			Look = { 0, 0, 0 },
		}),
	},
	{
		6,
		with(OPEN, {
			LeftHand = { -1.25, 2.3, 0.1, -1, 0, 0.3 },
			RightHand = { 1.25, 2.3, 0.1, 1, 0, 0.3 },
			Look = { 0, 0, 0 },
		}),
		"Linear",
	},
	{
		10,
		with(OPEN, {
			Root = { 6, 0, 0, 0, -0.1, 0.1 },
			Waist = { 6, 0, 0 },
			LeftHand = { -1.4, 2.45, -0.2, -1, 0, 0.3 },
			RightHand = { 1.4, 2.45, -0.2, 1, 0, 0.3 },
			Look = { -26, 0, 0 },
		}),
		"Out",
	},
}, { Faces = { { 0, "Calm" }, { 7, "Shock" } } })
local Flies = clip(30, {
	{
		0,
		{
			Root = { 24, 0, 0, 0, 0.1, 0 },
			Waist = { -34, 0, 0 },
			Look = { -14, 0, 0 },
			LeftArm = { 84, 0, -22, 14 },
			RightArm = { 84, 0, 22, 14 },
			LeftLeg = { 70, 0, -8, -20, 0 },
			RightLeg = { 58, 0, 10, -30, 0 },
		},
	},
}, { Face = "Hurt" })

-- Taps the microphone. Is this on? It is. He has nothing to say.
local MIC_UP = with(OPEN, {
	Root = { 2, -8, 0, 0, -0.12, 0 },
	Waist = { 2, 0, 0 },
	Look = { -12, 0, 0 },
	LeftHand = { -0.5, 3.7, -1.25, -1, -0.5, 0.1 },
	RightHand = { 0.6, 4.35, -1.35, 1, -0.4, 0.1 },
	RightWrist = { 0, 0, 0 },
})
local MicTap = clip(170, {
	{ 0, OPEN },
	{ 18, MIC_UP, "InOut" },
	{ 28, with(MIC_UP, { RightHand = { 0.02, 4.4, -1.35, 1, -0.4, 0.1 } }), "In" },
	{ 34, MIC_UP, "Out" },
	{ 42, with(MIC_UP, { RightHand = { 0.02, 4.4, -1.35, 1, -0.4, 0.1 } }), "In" },
	{ 50, MIC_UP, "Out" },
	{
		72,
		with(MIC_UP, { Look = { 2, 0, 0 }, Waist = { 6, 0, 0 }, RightHand = { 1.9, 3.6, -0.9, 0.5, -0.8, 0.3 } }),
		"InOut",
	},
	{
		118,
		with(MIC_UP, { Look = { 4, 0, 8 }, Waist = { 8, 0, 0 }, RightHand = { 1.9, 3.7, -0.9, 0.5, -0.8, 0.3 } }),
		"Linear",
	},
	{ 136, with(TALL, { Look = { 2, -12, 10 } }), "InOut" },
	{ 170, OPEN, "InOut" },
}, { Faces = { { 0, "Calm" }, { 66, "Shock" }, { 120, "Smug" } } })

-- Signs the air with a big pen, and tears it off for you.
local SIGNS = with(OPEN, {
	Root = { 2, 10, 0, 0, -0.14, 0 },
	Waist = { 2, 6, 0 },
	Look = { -8, 0, 4 },
	LeftHand = { -0.35, 3.65, -1.55, -1, -0.5, 0.1 },
	RightHand = { -0.2, 3.95, -1.75, 1, -0.4, 0.2 },
	RightWrist = { -20, 0, 0 },
})
local SignAutograph = clip(200, {
	{ 0, OPEN },
	{ 16, SIGNS, "InOut" },
	{ 26, with(SIGNS, { RightHand = { 0.05, 4.2, -1.75, 1, -0.4, 0.2 } }), "InOut" },
	{ 34, with(SIGNS, { RightHand = { 0.15, 3.6, -1.75, 1, -0.4, 0.2 } }), "InOut" },
	{ 42, with(SIGNS, { RightHand = { 0.35, 4.1, -1.7, 1, -0.4, 0.2 } }), "InOut" },
	{ 50, with(SIGNS, { RightHand = { 0.5, 3.7, -1.7, 1, -0.4, 0.2 } }), "InOut" },
	{ 60, with(SIGNS, { RightHand = { 1.2, 4.4, -1.3, 1, -0.4, 0.2 }, Look = { -4, 0, 8 } }), "Out" }, -- and a swoosh under it
	{
		84,
		with(OPEN, { LeftHand = { -0.45, 3.7, -2.3, -1, -0.5, 0.1 }, Root = { 0, -34, 0, 0, -0.16, -0.1 } }),
		"InOut",
	},
	{
		176,
		with(OPEN, { LeftHand = { -0.45, 3.75, -2.32, -1, -0.5, 0.1 }, Root = { 1, -34, 0, 0, -0.13, -0.1 } }),
		"InOut",
	},
	{ 200, OPEN, "InOut" },
}, { Faces = { { 0, "Smug" }, { 80, "Grin" } } })

-- Outside, while the show opens: collar, snap, and the arms go up.
local Domain = clip(75, {
	{ 0, OPEN },
	{ 10, AT_COLLAR, "InOut" },
	{ 18, FLICKED, "Out" },
	{ 34, with(TALL, { RightHand = { 1.0, 4.9, -1.2, 0.8, -0.5, 0.2 } }), "InOut" },
	{ 58, with(TALL, { RightHand = { 1.05, 5.0, -1.2, 0.8, -0.5, 0.2 }, Look = { 6, 0, 6 } }), "InOut" },
	{ 66, WELCOMES, "Out" },
	{ 75, WELCOMES, "Linear" },
}, { Faces = { { 0, "Smug" }, { 60, "Grin" } } })

return {
	CollarFlick = CollarFlick,
	Collar = Collar,
	Welcomes = Welcomes,
	LeansToMic = LeansToMic,
	PointsUp = PointsUp,
	Shrugs = Shrugs,
	Beaten = clip(60, { { 0, BEATEN, "Spline" }, { 30, with(BEATEN, { Look = { -66, 0, 0 } }), "Spline" } }, {
		Looped = true,
		Face = "Shut",
	}),
	LaughsQuietly = clip(48, laughs, { Faces = { { 0, "Shut" }, { 20, "Grin" } } }),
	Runway = Runway,
	WalksOff = WalksOff,
	Pokes = clip(40, {
		{ 0, with(POKES, { RightHand = { 0.35, 4.2, -1.8, 1, -0.4, 0 } }) },
		{ 7, POKES, "In" },
		{ 40, with(POKES, { RightHand = { 0.12, 4.08, -2.45, 1, -0.4, 0 } }), "Out" },
	}, { Face = "Smug" }),
	LetsGo = LetsGo,
	HearsIt = HearsIt,
	ChecksChest = ChecksChest,
	Flies = Flies,
	Tapped = Tapped,
	MicTap = MicTap,
	SignAutograph = SignAutograph,
	Domain = Domain,
}
