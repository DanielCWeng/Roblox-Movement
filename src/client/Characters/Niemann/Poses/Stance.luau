--!nonstrict
-- Wild Card standing, walking, dashing, blocking, and his string. docs/v3/characters/niemann.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local OPEN = require("./Open")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- Breathing in is a performance as well.
local PROUD = with(OPEN, {
	Root = { 4, -20, 0, 0.06, -0.1, 0.06 },
	Waist = { 8, -4, -4 },
	Look = { 0, 0, 5 },
	RightHand = { 2.34, 3.5, -0.8, 0.4, -0.9, 0.3 },
})
-- Pulls the left cuff straight with the right hand.
local CUFF = with(OPEN, {
	Root = { 1, -12, 0, 0, -0.14, 0 },
	Waist = { 1, -6, 0 },
	Look = { -22, 12, 0 },
	LeftHand = { -0.2, 3.35, -1.3, -1, -0.6, 0.1 },
	RightHand = { 0.12, 3.5, -1.42, 1, -0.4, 0.1 },
	RightWrist = { 0, 0, 0 },
})
-- Is anybody watching?
local CHECKS = with(OPEN, {
	Root = { 3, -26, 0, 0.1, -0.16, 0.06 },
	Waist = { 5, 0, -5 },
	Look = { 2, 46, 3 },
	RightHand = { 1.5, 2.5, -0.5, 1, 0, 0.4 },
	RightWrist = { 0, 0, 0 },
})
local Idle = clip(420, {
	{ 0, OPEN, "Spline" },
	{ 45, PROUD, "InOut" },
	{ 95, OPEN, "InOut" },
	{ 140, PROUD, "InOut" },
	{ 172, CUFF, "InOut" },
	{ 182, with(CUFF, { RightHand = { 0.3, 3.5, -1.36, 1, -0.4, 0.1 }, Look = { -20, 14, 4 } }), "Out" },
	{ 192, CUFF, "InOut" },
	{ 202, with(CUFF, { RightHand = { 0.32, 3.52, -1.36, 1, -0.4, 0.1 } }), "Out" },
	{ 228, CHECKS, "InOut" },
	{ 262, with(CHECKS, { Look = { 3, 52, 2 } }), "InOut" },
	{ 282, with(CHECKS, { Look = { 2, -38, 3 }, Waist = { 6, -8, -4 } }), "InOut" },
	{ 318, with(CHECKS, { Look = { 3, -42, 4 }, Waist = { 7, -9, -4 } }), "InOut" },
	{ 350, PROUD, "InOut" },
	{ 395, OPEN, "InOut" },
	{ 420, OPEN, "Spline" },
}, { Looped = true, Faces = { { 0, "Smug" }, { 172, "Calm" }, { 270, "Smug" } } })

-- A runway: heel first, one foot nearly in front of the other, shoulders with an opinion.
local Walk = Gait.new({
	Stride = 9.6,
	Reach = 1.12,
	Lift = 0.42,
	Lean = -6,
	Height = -0.1,
	Bounce = 0.13,
	Twist = 13,
	Sway = 7,
	Width = 0.55,
	Arms = { 34, 30, 14, 22 },
	Look = { 3, 0, 3 },
	Face = "Smug",
})
-- The entrance: chest out, arms wide open, the crowd on both sides.
local Sprint = Gait.new({
	Stride = 16.5,
	Reach = 1.45,
	Lift = 1.3,
	Lean = 12,
	Height = -0.14,
	Bounce = 0.24,
	Twist = 15,
	Sway = 5,
	Width = 0.9,
	Float = 0.32,
	Arms = { 52, 58, 52, 44 },
	Head = 2,
	Look = { 3, 0, 0 },
	Face = "Grin",
})

-- On both knees over the whole stage, arms out, head back.
local KNEES = {
	Root = { 24, 0, 0, 0, -1.08, 0.35 },
	Waist = { 12, 0, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { -1.75, 3.0, -0.95, -0.6, -0.8, 0.4 },
	RightHand = { 1.75, 3.0, -0.95, 0.6, -0.8, 0.4 },
	LeftWrist = { 40, 0, 0 },
	RightWrist = { 40, 0, 0 },
	LeftLeg = { 20, 0, -9, -128, -50 },
	RightLeg = { 20, 0, 9, -128, -50 },
}
local DashFront = clip(20, {
	{ 0, OPEN },
	{ 5, KNEES, "Out" },
	{
		20,
		with(KNEES, {
			Root = { 30, 0, 0, 0, -1.12, 0.4 },
			LeftHand = { -1.6, 3.7, -0.7, -0.6, -0.8, 0.4 },
			RightHand = { 1.6, 3.7, -0.7, 0.6, -0.8, 0.4 },
		}),
		"InOut",
	},
}, { Face = "Grin" })
-- Up from the knees into whoever stands there, shoulder first.
local DashStrike = clip(18, {
	{
		0,
		with(KNEES, {
			Root = { -16, 40, 0, 0, -0.9, -0.7 },
			Waist = { -8, 14, 0 },
			Look = { 0, 0, 0 },
			LeftLeg = { 84, 0, -6, -92, 10 },
			RightLeg = { -14, 0, 6, -40, -30 },
			RightHand = { 0.4, 3.4, -1.9, 1, 0, 0.2 },
			RightWrist = { 74, 0, 0 },
		}),
	},
	{
		5,
		with(OPEN, {
			Root = { -8, 54, 0, 0, -0.2, -0.9 },
			Waist = { -2, 22, 0 },
			Look = { 4, 0, 0 },
			RightHand = { 0.5, 4.5, -2.2, 1, 0, 0.2 },
			RightWrist = { 74, 0, 0 },
			LeftHand = { -1.6, 3.2, 0.5, -0.6, -0.5, 0.8 },
			LeftFoot = { -0.5, 0.4, 0, -30, 20 },
			RightFoot = { 0.5, -1.1, 0, 0, 0 },
		}),
		"Out",
	},
	{ 18, OPEN, "InOut" },
}, { Contact = 0, Face = "Shout" })

-- Glides away over the heel of one foot and the toes of the other, hand at an invisible hat.
local GLIDE = {
	Root = { -4, 0, 0, 0, -0.34, 0.1 },
	Waist = { -8, 0, 0 },
	Look = { -8, 0, 6 },
	LeftHand = { -0.8, 2.6, -0.5, -1, 0, 0.6 },
	RightHand = { 0.52, 5.1, -0.72, 1, -0.1, 0.2 },
	LeftFoot = { -0.45, -0.95, 0, 0, 0 },
	RightFoot = { 0.45, 0.7, 0, -52, 0 },
}
local DashBack = clip(16, {
	{ 0, OPEN },
	{ 3, GLIDE, "Out" },
	{
		10,
		with(GLIDE, {
			Root = { -3, 0, 0, 0, -0.34, 0.1 },
			LeftFoot = { -0.45, 0.75, 0, -52, 0 },
			RightFoot = { 0.45, -0.95, 0, 0, 0 },
		}),
		"InOut",
	},
	{ 16, with(OPEN, { RightHand = { 1.3, 4.6, -1.1, 1, -0.4, 0.2 } }), "InOut" },
}, { Face = "Smug" })

-- One full turn on the way to the side, blazer out.
local TWIRL = {
	Root = { 0, 0, 0, 0, -0.2, 0 },
	Waist = { 4, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.6, 3.6, -0.5, -0.6, -0.7, 0.3 },
	RightHand = { 1.6, 3.6, -0.5, 0.6, -0.7, 0.3 },
	LeftFoot = { -0.28, 0, 0, -44, 0 },
	RightFoot = { 0.28, 0.15, 0.35, -50, 0 },
}
-- way: 1 turns left. Turns are Spin, so that they go all the way round (Anim/Clip).
local function twirl(way: number)
	return clip(18, {
		{ 0, OPEN },
		{ 5, with(TWIRL, { Root = { 0, 0, 9 * -way, 0, -0.24, 0 }, Spin = { 100 * way } }), "In" },
		{ 11, with(TWIRL, { Root = { 0, 0, 6 * -way, 0, -0.18, 0 }, Spin = { 240 * way } }), "Linear" },
		{ 18, OPEN, "Out" },
	}, { Faces = { { 0, "Grin" }, { 14, "Smug" } } })
end

-- A demonstration board, held up and read like a menu.
local MENU = {
	Root = { 2, -10, 0, 0, -0.3, 0.08 },
	Waist = { 2, 0, 0 },
	Look = { -12, 4, 4 },
	LeftHand = { -0.85, 3.3, -1.5, -1, -0.5, 0.1 },
	RightHand = { 0.85, 3.3, -1.5, 1, -0.5, 0.1 },
	LeftFoot = { -0.65, -0.55, 0, 0, 10 },
	RightFoot = { 0.78, 0.55, 0, 0, -32 },
}
local Block = clip(120, {
	{ 0, MENU, "Spline" },
	{ 40, with(MENU, { Look = { -14, -8, 4 } }), "InOut" },
	{ 80, with(MENU, { Look = { -10, 10, 5 }, Root = { 2, -10, 0, 0, -0.33, 0.08 } }), "InOut" },
}, { Looped = true, Face = "Smug" })
local BlockHit = clip(14, {
	{
		0,
		with(MENU, {
			Root = { 10, -10, 0, 0, -0.42, 0.34 },
			Look = { -4, 0, 0 },
			LeftHand = { -0.78, 3.6, -1.0, -1, -0.5, 0.1 },
			RightHand = { 0.78, 3.6, -1.0, 1, -0.5, 0.1 },
		}),
	},
	{ 14, MENU, "Out" },
}, { Face = "Calm" })
-- Snaps the menu shut: he has decided.
local Parry = clip(26, {
	{ 0, MENU },
	{
		4,
		with(MENU, {
			Root = { -4, 6, 0, 0, -0.26, -0.15 },
			Look = { 2, 0, 0 },
			LeftHand = { -0.14, 3.95, -1.75, -1, -0.4, 0.1 },
			RightHand = { 0.14, 3.95, -1.75, 1, -0.4, 0.1 },
		}),
		"In",
	},
	{
		13,
		with(MENU, {
			Root = { 4, 14, 0, 0, -0.2, -0.05 },
			Waist = { 6, 8, 0 },
			Look = { 5, 0, 6 },
			LeftHand = { -0.5, 3.9, -1.5, -1, -0.4, 0.1 },
			RightHand = { 1.9, 4.5, -0.9, 0.6, -0.6, 0.2 },
		}),
		"Out",
	},
	{ 26, OPEN, "InOut" },
}, { Face = "Grin" })

-- The string. 1: flicks something off their nose with one finger.
local FLICK = with(OPEN, {
	Root = { -5, 34, 0, 0, -0.3, -0.35 },
	Waist = { -2, 18, 0 },
	Look = { 0, 0, 4 },
	RightHand = { 0.1, 4.25, -2.55, 1, -0.5, 0.1 },
	RightWrist = { -18, 0, 0 },
	LeftHand = { -0.95, 2.7, -0.2, -1, 0, 0.6 },
	LeftFoot = { -0.6, 0.45, 0, -20, 16 },
	RightFoot = { 0.6, -1.05, 0, 0, -4 },
})
local M1_1 = clip(24, {
	{ 0, OPEN },
	{
		7,
		with(OPEN, {
			Root = { 1, -34, 0, 0, -0.24, 0.14 },
			RightHand = { 0.95, 4.55, -0.75, 1, -0.6, 0.3 },
			RightWrist = { 62, 0, 0 },
		}),
		"Out",
	},
	{ 11, FLICK, "In" },
	{ 14, with(FLICK, { RightWrist = { 30, 0, 0 }, RightHand = { 0.05, 4.4, -2.5, 1, -0.5, 0.1 } }), "Out" },
	{ 24, with(OPEN, { Root = { 1, 12, 0, 0, -0.22, -0.1 } }), "InOut" },
}, { Contact = 11, Face = "Smug" })

-- 2: the back of the left hand, on the way to somewhere else.
local BACKHAND = with(OPEN, {
	Root = { -4, -46, 3, 0, -0.32, -0.35 },
	Waist = { -2, -34, 4 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.75, 4.2, -2.35, -1, 0.1, 0 },
	LeftWrist = { 0, 40, 0 },
	RightHand = { 1.35, 2.9, -0.2, 1, 0, 0.6 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.55, -1.0, 0, 0, 8 },
	RightFoot = { 0.7, 0.6, 0, -26, -34 },
})
local M1_2 = clip(24, {
	{ 0, with(OPEN, { Root = { 1, 14, 0, 0, -0.24, -0.1 } }) },
	{
		7,
		with(OPEN, {
			Root = { 0, 44, -3, 0, -0.3, 0 },
			Waist = { 2, 26, -4 },
			LeftHand = { 0.75, 4.35, -0.95, -0.7, 0.5, -0.4 },
			RightHand = { 1.3, 3.0, -0.4 },
		}),
		"Out",
	},
	{ 11, BACKHAND, "In" },
	{
		15,
		with(BACKHAND, { Root = { -4, -60, 3, 0, -0.32, -0.35 }, LeftHand = { -1.75, 4.1, -1.35, -0.8, 0.2, 0.4 } }),
		"Out",
	},
	{ 24, with(OPEN, { Root = { 1, -40, 0, 0, -0.26, 0 } }), "InOut" },
}, { Contact = 11, Face = "Smug" })

-- 3: a whole turn, and the elbow comes round with it.
local ELBOW = with(OPEN, {
	Root = { -6, 58, 0, 0, -0.4, -0.6 },
	Waist = { -4, 30, 0 },
	Look = { 0, 0, 0 },
	RightHand = { -0.35, 4.35, -0.95, 1, 0.15, -0.9 },
	RightWrist = { 0, 0, 0 },
	LeftHand = { -0.75, 3.9, -1.1, -1, -0.2, 0.3 },
	LeftFoot = { -0.6, 0.65, 0, -34, 24 },
	RightFoot = { 0.6, -1.1, 0, 0, 10 },
})
local M1_3 = clip(27, {
	{ 0, with(OPEN, { Root = { 1, -40, 0, 0, -0.26, 0 } }) },
	{ 5, with(TWIRL, { Root = { 0, 0, 0, 0, -0.3, 0 }, Spin = { -130 } }), "In" },
	{ 9, with(TWIRL, { Root = { 0, 0, 0, 0, -0.32, -0.2 }, Spin = { -232 } }), "Linear" },
	{ 12, ELBOW, "Out" },
	{ 16, with(ELBOW, { Root = { -6, 66, 0, 0, -0.4, -0.65 } }), "Out" },
	{ 27, OPEN, "InOut" },
}, { Contact = 12, Faces = { { 0, "Smug" }, { 10, "Shout" }, { 20, "Smug" } } })

-- 4: a deep bow. It isn't their fault where their face was.
local BOWS = {
	Root = { -44, 0, 0, 0, -0.5, -0.3 },
	Waist = { -34, 0, 0 },
	Look = { -70, 0, 0 },
	LeftHand = { -1.5, 2.6, 0.7, -0.4, 0.2, 0.9 },
	RightHand = { 0.3, 2.5, -1.35, 1, 0, 0.2 },
	LeftFoot = { -0.6, -0.9, 0, 0, 4 },
	RightFoot = { 0.65, 0.75, 0, -34, -16 },
}
local M1_4 = clip(38, {
	{ 0, OPEN },
	{
		9,
		with(OPEN, {
			Root = { 14, 0, 0, 0, -0.06, 0.25 },
			Waist = { 12, 0, 0 },
			Look = { 12, 0, 0 },
			LeftHand = { -1.7, 4.5, -0.4, -0.5, -0.7, 0.3 },
			RightHand = { 1.7, 4.5, -0.4, 0.5, -0.7, 0.3 },
			LeftFoot = { -0.6, -0.7, 0.2, 0, 4 },
			RightFoot = { 0.65, 0.45, 0, 0, -16 },
		}),
		"Out",
	},
	{ 15, BOWS, "In" },
	{ 24, with(BOWS, { Root = { -46, 0, 0, 0, -0.52, -0.3 } }), "Out" },
	{ 38, OPEN, "InOut" },
}, { Contact = 15, Faces = { { 0, "Grin" }, { 14, "Shut" }, { 26, "Smug" } } })

-- Uppercut: throws his hat into the crowd. There is no hat.
local M1_Uppercut = clip(38, {
	{ 0, OPEN },
	{
		8,
		with(OPEN, {
			Root = { -18, -36, 0, 0, -0.75, 0 },
			Waist = { -10, -16, 0 },
			RightHand = { 1.0, 1.7, -0.7, 1, 0, 0.5 },
			LeftHand = { -0.9, 2.9, -1.1 },
		}),
		"Out",
	},
	{
		13,
		with(OPEN, {
			Root = { 12, 34, 0, 0, 0.12, -0.35 },
			Waist = { 12, 14, 0 },
			Look = { 24, 0, 0 },
			RightHand = { 0.5, 5.5, -1.2, 1, -0.2, 0.3 },
			RightWrist = { 50, 0, 0 },
			LeftHand = { -1.5, 2.8, 0.2, -0.8, 0, 0.7 },
			LeftFoot = { -0.55, 0.5, 0, -40, 10 },
			RightFoot = { 0.55, -0.6, 0, -34, 0 },
		}),
		"In",
	},
	{
		24,
		with(OPEN, {
			Root = { 10, 28, 0, 0, 0.02, -0.25 },
			Waist = { 12, 12, 0 },
			Look = { 34, 0, 0 },
			RightHand = { 0.9, 5.6, -0.9, 1, -0.2, 0.3 },
			RightWrist = { 60, 0, 0 },
			LeftHand = { -1.5, 2.8, 0.2, -0.8, 0, 0.7 },
		}),
		"Out",
	},
	{ 38, OPEN, "InOut" },
}, { Contact = 13, Face = "Grin" })

-- Downslam: a stage dive, flat onto the audience.
local DIVE = {
	Root = { -74, 0, 0, 0, -0.5, -0.4 },
	Waist = { 14, 0, 0 },
	Look = { 4, 0, 0 },
	LeftArm = { 104, 0, -58, 14 },
	RightArm = { 104, 0, 58, 14 },
	LeftLeg = { -16, 0, -14, -22, -40 },
	RightLeg = { -4, 0, 14, -30, -40 },
}
local M1_Downslam = clip(40, {
	{ 0, OPEN },
	{
		9,
		{
			Root = { 20, 0, 0, 0, 0.35, 0.2 },
			Waist = { 16, 0, 0 },
			Look = { 0, 0, 0 },
			LeftArm = { 40, 0, -112, 20 },
			RightArm = { 40, 0, 112, 20 },
			LeftLeg = { 10, 0, -10, -60, -30 },
			RightLeg = { -6, 0, 10, -70, -30 },
		},
		"Out",
	},
	{ 15, DIVE, "In" },
	{ 24, with(DIVE, { Root = { -82, 0, 0, 0, -1.7, -0.4 } }), "Out" },
	{ 40, OPEN, "InOut" },
}, { Contact = 15, Faces = { { 0, "Grin" }, { 14, "Shout" }, { 26, "Smug" } } })

-- Longer than the applause; one eye opens to look whether it is still going.
local DEEP = {
	Root = { -40, 0, 0, 0, -0.42, 0.25 },
	Waist = { -40, 0, 0 },
	Look = { -78, 0, 0 },
	LeftHand = { -1.75, 2.9, 0.55, -0.4, 0.2, 0.9 },
	RightHand = { 0.15, 2.65, -0.9, 1, 0, 0.1 },
	LeftFoot = { -0.4, -0.65, 0, 0, 0 },
	RightFoot = { 0.6, 0.55, 0, -30, -20 },
}
local ARMS_WIDE = with(OPEN, {
	Root = { 5, 0, 0, 0, -0.08, 0 },
	Waist = { 9, 0, 0 },
	Look = { 10, 0, 0 },
	LeftHand = { -1.95, 4.4, -0.75, -0.4, -0.8, 0.3 },
	RightHand = { 1.95, 4.4, -0.75, 0.4, -0.8, 0.3 },
	LeftWrist = { 40, 0, -20 },
	RightWrist = { 40, 0, 20 },
})
local function bow(frames: number)
	return clip(frames, {
		{ 0, OPEN },
		{ 18, ARMS_WIDE, "Out" },
		{ 34, with(ARMS_WIDE, { Look = { 14, 0, 0 } }), "InOut" },
		{ 56, DEEP, "InOut" },
		{ frames - 46, with(DEEP, { Root = { -41, 0, 0, 0, -0.45, 0.25 } }), "InOut" },
		{ frames - 34, with(DEEP, { Look = { -44, 16, 14 } }), "Out" }, -- still going?
		{ frames - 16, with(DEEP, { Look = { -42, 18, 14 } }), "InOut" },
		{ frames, ARMS_WIDE, "InOut" },
	}, { Faces = { { 0, "Grin" }, { 50, "Shut" }, { frames - 36, "Smug" }, { frames - 10, "Grin" } } })
end

-- A palm up beside his head: was that all the applause? The other hand at the lapel.
local HOLDS_UP = with(OPEN, {
	Root = { 4, -24, 0, 0.08, -0.12, 0.05 },
	Waist = { 7, -2, -4 },
	Look = { 1, 8, 6 },
	RightHand = { 2.1, 4.65, -0.55, 0.4, -0.9, 0.2 },
	RightWrist = { 40, 0, 24 },
	LeftHand = { -0.62, 2.95, -0.95, -1, -0.1, 0.3 },
})
local Portrait = clip(200, {
	{ 0, HOLDS_UP, "Spline" },
	{
		100,
		with(HOLDS_UP, {
			Root = { 5, -24, 0, 0.08, -0.07, 0.05 },
			Waist = { 9, 0, -4 },
			Look = { 3, 5, 7 },
			RightHand = { 2.12, 4.75, -0.55, 0.4, -0.9, 0.2 },
		}),
		"Spline",
	},
}, { Looped = true, Face = "Smug" })

-- Nobody is watching: he yawns, and then he practises.
local YAWN = with(OPEN, {
	Root = { 10, 0, 0, 0, -0.1, 0.1 },
	Waist = { 10, 0, 0 },
	Look = { 18, 0, 0 },
	LeftHand = { -1.5, 5.0, -0.2, -0.6, 0.2, 0.4 },
	RightHand = { 0.3, 4.5, -1.1, 1, -0.4, 0.1 },
	RightWrist = { 0, 0, 0 },
})
local SMALL_BOW = {
	Root = { -20, 0, 0, 0, -0.24, 0.1 },
	Waist = { -20, 0, 0 },
	Look = { -26, 0, 0 },
	LeftHand = { -1.3, 2.7, 0.3, -0.6, 0.1, 0.8 },
	RightHand = { 0.2, 3.1, -1.1, 1, 0, 0.1 },
	LeftFoot = { -0.45, -0.4, 0, 0, 4 },
	RightFoot = { 0.6, 0.4, 0, -20, -20 },
}
local Bored = clip(400, {
	{ 0, OPEN },
	{ 40, YAWN, "InOut" },
	{ 82, with(YAWN, { Look = { 24, 0, 6 }, LeftHand = { -1.6, 5.2, 0, -0.6, 0.2, 0.4 } }), "InOut" },
	{ 120, OPEN, "InOut" },
	{ 170, SMALL_BOW, "InOut" },
	{ 200, SMALL_BOW, "InOut" },
	{ 230, with(OPEN, { Look = { -10, 0, 12 }, LeftHand = { -0.3, 4.0, -1.1, -1, -0.4, 0.1 } }), "InOut" }, -- no, deeper
	{ 285, DEEP, "InOut" },
	{ 320, DEEP, "InOut" },
	{ 360, OPEN, "InOut" },
	{ 400, OPEN, "InOut" },
}, {
	Looped = true,
	Faces = {
		{ 0, "Calm" },
		{ 34, "Shut" },
		{ 116, "Calm" },
		{ 165, "Shut" },
		{ 210, "Calm" },
		{ 270, "Shut" },
		{ 345, "Smug" },
	},
})

return {
	Idle = Idle,
	Bored = Bored,
	Walk = Walk,
	Sprint = Sprint,
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashBack = DashBack,
	DashSide = twirl(1),
	DashSideRight = twirl(-1),
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
	Win = bow(230),
	Bow = bow(260),
	Portrait = Portrait,
}
