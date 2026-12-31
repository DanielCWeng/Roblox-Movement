--!nonstrict
-- Shared poses: being hit, being held, getting up. How they are written down: Anim/Clip, Anim/Posture.

local Clip = require("../Clip")
local GUARD = require("./Guard")
local Posture = require("../Posture")

local clip = Clip.new
local with = Posture.with

-- What all of them share: the first frame is already the damage, the body goes first and head and arms come after it, and the
-- balance is the last thing to come back. The last third is only seen when no other blow follows.

-- The jab: the chin pops up and the shoulder is knocked away. Short, from the neck.
local JABBED = {
	Root = { 7, -23, -6, 0, -0.36, 0.15 },
	Waist = { 12, -38, -12 },
	Look = { 24, -50, -14 },
	LeftHand = { -0.35, 3.35, -1.55, -1, -0.3, 0.2 },
	RightArm = { 4, 0, 46, 46 },
	LeftFoot = { -0.6, -0.5, 0, 10, 6 },
	RightFoot = { 0.7, 0.95, 0, -20, -26 },
}
local HitRight = clip(30, {
	{ 0, JABBED },
	{
		3,
		with(JABBED, {
			Root = { 10, -28, -9, 0.05, -0.32, 0.28 },
			Waist = { 16, -44, -14 },
			Look = { 34, -66, -22 },
			LeftHand = { -0.2, 3.75, -1.75, -1, -0.2, 0.2 },
			RightArm = { 16, 0, 64, 30 },
			LeftFoot = { -0.6, -0.45, 0.1, 24, 6 },
		}),
		"Out",
	},
	{
		9,
		with(JABBED, {
			Root = { 2, -34, -4, 0.08, -0.5, 0.26 },
			Waist = { 2, -30, -8 },
			Look = { 12, -56, -20 },
			LeftHand = { -0.55, 2.8, -1.45, -1, -0.4, 0.2 },
			RightArm = { 30, 0, 38, 30 },
		}),
		"InOut",
	},
	{
		18,
		with(GUARD, {
			Root = { -10, -30, 3, 0.04, -0.46, 0.14 },
			Waist = { -10, -16, 4 },
			Look = { -14, -20, 8 },
			LeftHand = { -0.7, 2.75, -1.2 },
			RightHand = { 0.85, 2.6, -0.75 },
			LeftFoot = { -0.6, -0.6, 0, 0, 6 },
		}),
		"InOut",
	},
	{ 25, with(GUARD, { Look = { -8, 6, -5 }, LeftHand = { -0.5, 3.35, -1.4 } }), "InOut" },
	{ 30, GUARD, "Out" },
}, { Faces = { { 0, "Hurt" }, { 24, "Calm" } } })

-- The cross: turns the whole body round its front foot. The back foot has to catch it.
local CROSSED = {
	Root = { 7, 23, 6, 0, -0.36, 0.15 },
	Waist = { 10, 38, 12 },
	Look = { 11, 50, 14 },
	LeftArm = { 20, 0, -44, 46 },
	RightHand = { 0.2, 3.3, -1.6, 1, -0.3, 0.2 },
	LeftFoot = { -0.6, -0.5, 0, 6, 6 },
	RightFoot = { 0.7, 0.95, 0, -20, -26 },
}
local HitLeft = clip(30, {
	{ 0, CROSSED },
	{
		4,
		with(CROSSED, {
			Root = { 6, 40, 12, -0.12, -0.4, 0.3 },
			Waist = { 8, 48, 18 },
			Look = { 4, 84, 26 },
			LeftArm = { 6, 0, -72, 22 },
			RightHand = { -0.35, 3.7, -1.65, 1, -0.1, 0.1 },
			RightFoot = { 0.66, 0.7, 0.28, -34, 6 },
		}),
		"Out",
	},
	{
		10,
		with(CROSSED, {
			Root = { -8, 44, 8, -0.16, -0.64, 0.24 },
			Waist = { -10, 32, 10 },
			Look = { -14, 70, 18 },
			LeftArm = { 34, 0, -40, 26 },
			RightHand = { -0.1, 2.5, -1.5, 1, -0.2, 0.2 },
			RightFoot = { 0.72, 0.35, 0, 0, 14 },
		}),
		"InOut",
	},
	{
		19,
		with(GUARD, {
			Root = { -14, 12, -5, 0.02, -0.56, 0.12 },
			Waist = { -12, 12, -6 },
			Look = { -20, 22, -8 },
			LeftHand = { -0.8, 2.6, -1.0 },
			RightHand = { 0.6, 2.9, -1.2 },
			RightFoot = { 0.72, 0.4, 0, -10, 0 },
		}),
		"InOut",
	},
	{
		25,
		with(GUARD, {
			Root = { -7, -16, 0, 0, -0.36, 0 },
			Look = { -8, -4, 4 },
			RightHand = { 0.62, 3.2, -1.0 },
			RightFoot = { 0.7, 0.6, 0.12, -24, -22 },
		}),
		"InOut",
	},
	{ 30, GUARD, "Out" },
}, { Faces = { { 0, "Hurt" }, { 24, "Calm" } } })

-- Run into: the chest is gone before the arms know about it, so they are left in front.
local RAMMED = {
	Root = { 14, 0, 0, 0, -0.36, 0.3 },
	Waist = { 20, 0, 0 },
	Look = { 22, 0, 0 },
	LeftArm = { 62, 0, -30, 24 },
	RightArm = { 44, 0, 38, 34 },
	LeftFoot = { -0.6, -0.5, 0, 12, 6 },
	RightFoot = { 0.7, 0.95, 0, -20, -26 },
}
local HitBack = clip(30, {
	{ 0, RAMMED },
	{
		4,
		with(RAMMED, {
			Root = { 20, -8, 4, 0, -0.3, 0.46 },
			Waist = { 27, -6, 5 },
			Look = { 34, 8, 8 },
			LeftArm = { 92, 0, -34, 14 },
			RightArm = { 70, 0, 50, 22 },
			LeftFoot = { -0.6, -0.6, 0.3, 34, 6 },
		}),
		"Out",
	},
	{
		10,
		with(RAMMED, {
			Root = { 8, -14, -5, 0.05, -0.56, 0.44 },
			Waist = { 6, -8, -6 },
			Look = { 6, 4, -10 },
			LeftArm = { 50, 0, -62, 26 },
			RightArm = { 14, 0, 66, 30 },
			LeftFoot = { -0.62, -0.4, 0, 8, 8 },
			RightFoot = { 0.75, 1.1, 0, -8, -34 },
		}),
		"InOut",
	},
	{
		19,
		with(GUARD, {
			Root = { -12, -20, 4, 0, -0.52, 0.2 },
			Waist = { -12, -4, 4 },
			Look = { -16, -6, 6 },
			LeftHand = { -0.75, 2.7, -1.15 },
			RightHand = { 0.85, 2.5, -0.8 },
		}),
		"InOut",
	},
	{ 30, GUARD, "InOut" },
}, { Faces = { { 0, "Hurt" }, { 24, "Calm" } } })

-- Folded round the fist: up on the toes, then the knees give way and one hand goes to where it hurts.
local FOLDED = {
	Root = { -26, -10, 0, 0, -0.5, 0.55 },
	Waist = { -34, 0, 0 },
	Look = { -14, 0, 0 },
	LeftHand = { -0.45, 2.5, -1.5 },
	RightHand = { 0.45, 2.4, -1.4 },
	LeftFoot = { -0.6, -0.75, 0, 0, 4 },
	RightFoot = { 0.6, 0.35, 0, -30, -8 },
}
local CLUTCHES = {
	Root = { -28, -18, 7, 0.05, -0.86, 0.62 },
	Waist = { -30, -8, 8 },
	Look = { -34, -6, 12 },
	LeftHand = { -0.7, 1.75, -1.55, -1, -0.2, 0.3 },
	RightHand = { 0.12, 2.1, -1.05, 1, -0.3, 0.3 },
	LeftFoot = { -0.65, -0.7, 0, 0, 8 },
	RightFoot = { 0.72, 0.75, 0, -40, -20 },
}
local HitGut = clip(34, {
	{ 0, FOLDED },
	{
		3,
		with(FOLDED, {
			Root = { -32, -12, -4, 0, -0.3, 0.72 },
			Waist = { -42, -2, -4 },
			Look = { 4, 0, -6 },
			LeftHand = { -0.55, 2.7, -2.0, -1, -0.2, 0.1 },
			RightHand = { 0.6, 2.3, -1.9, 1, -0.2, 0.1 },
			LeftFoot = { -0.6, -0.6, 0.12, -38, 4 },
			RightFoot = { 0.6, 0.4, 0.1, -48, -8 },
		}),
		"Out",
	},
	{ 11, CLUTCHES, "InOut" },
	{
		20,
		with(CLUTCHES, {
			Root = { -25, -20, 4, 0.03, -0.78, 0.48 },
			Waist = { -24, -8, 4 },
			Look = { -20, -2, 6 },
			LeftHand = { -0.65, 2.3, -1.5, -1, -0.3, 0.3 },
		}),
		"InOut",
	},
	{
		28,
		with(GUARD, {
			Root = { -9, -24, 0, 0, -0.42, 0.08 },
			Waist = { -9, -6, 0 },
			RightHand = { 0.5, 2.8, -0.95 },
		}),
		"InOut",
	},
	{ 34, GUARD, "Out" },
}, { Faces = { { 0, "Hurt" }, { 28, "Calm" } } })

-- Guard broken, or parried: arms thrown up, open from top to bottom.
local OPEN = {
	Root = { 20, -8, 0, 0, -0.34, 0.45 },
	Waist = { 22, -4, 4 },
	Look = { 14, 6, 6 },
	LeftArm = { 132, 0, -58, 24 },
	RightArm = { 118, 0, 62, 30 },
	LeftFoot = { -0.55, -0.7, 0.12, 20, 4 },
	RightFoot = { 0.75, 0.95, 0, -10, -30 },
}

-- One arm is still up when the other has already dropped; two steps to stand again.
local Stagger = clip(42, {
	{ 0, OPEN },
	{
		4,
		with(OPEN, {
			Root = { 25, -14, 6, 0, -0.36, 0.58 },
			Waist = { 28, -10, 8 },
			Look = { 26, 10, 12 },
			LeftArm = { 158, 0, -40, 12 },
			RightArm = { 124, 0, 84, 16 },
			LeftFoot = { -0.55, -0.75, 0.34, 34, 4 },
		}),
		"Out",
	},
	{
		13,
		with(OPEN, {
			Root = { 16, -20, 8, -0.08, -0.6, 0.52 },
			Waist = { 14, -8, 8 },
			Look = { 10, 10, 8 },
			LeftArm = { 122, 0, -66, 20 },
			RightArm = { 40, 0, 74, 20 },
			LeftFoot = { -0.7, -0.35, 0, 0, 12 },
			RightFoot = { 0.75, 1.1, 0, -6, -34 },
		}),
		"InOut",
	},
	{
		25,
		with(OPEN, {
			Root = { 0, -12, -8, 0.08, -0.54, 0.28 },
			Waist = { -4, -4, -10 },
			Look = { -8, 0, -8 },
			LeftArm = { 44, 0, -54, 30 },
			RightArm = { 10, 0, 34, 24 },
			LeftFoot = { -0.65, -0.5, 0, 0, 10 },
			RightFoot = { 0.7, 0.8, 0.14, -30, -30 },
		}),
		"InOut",
	},
	{
		34,
		with(GUARD, {
			Root = { -10, -22, 3, 0, -0.42, 0.06 },
			Waist = { -9, -6, 3 },
			LeftHand = { -0.6, 2.9, -1.3 },
			RightHand = { 0.75, 2.5, -0.8 },
		}),
		"InOut",
	},
	{ 42, GUARD, "Out" },
}, { Faces = { { 0, "Shock" }, { 20, "Hurt" }, { 38, "Calm" } } })

-- The same opening, but nothing holds afterwards: the arms fall like rope and the head swings after them.
local HANGS = {
	Root = { -16, -12, 8, 0, -0.8, 0.1 },
	Waist = { -24, 4, 6 },
	Look = { -20, 10, 12 },
	LeftArm = { 20, 0, -8, 10 },
	RightArm = { 26, 0, 8, 12 },
	LeftFoot = { -0.65, -0.6, 0, 0, 10 },
	RightFoot = { 0.7, 0.7, 0, -20, -20 },
}
local GuardBreak = clip(60, {
	{ 0, OPEN },
	{
		5,
		with(OPEN, {
			Root = { 27, -10, 4, 0, -0.38, 0.62 },
			Waist = { 30, -6, 6 },
			Look = { 32, 8, 10 },
			LeftArm = { 164, 0, -44, 10 },
			RightArm = { 140, 0, 74, 14 },
			LeftFoot = { -0.55, -0.75, 0.3, 32, 4 },
		}),
		"Out",
	},
	{
		14,
		with(OPEN, {
			Root = { 18, -14, 7, 0, -0.56, 0.52 },
			Waist = { 14, -4, 8 },
			Look = { 16, 10, 14 },
			LeftArm = { 128, 0, -78, 16 },
			RightArm = { 92, 0, 84, 20 },
			LeftFoot = { -0.65, -0.55, 0, 6, 8 },
		}),
		"InOut",
	},
	{ 29, HANGS, "In" },
	{
		33,
		with(HANGS, {
			Root = { -20, -12, 9, 0, -0.9, 0.08 },
			Waist = { -30, 4, 8 },
			Look = { -36, 12, 16 },
			LeftArm = { 42, 0, -14, 6 },
			RightArm = { 50, 0, 2, 8 },
		}),
		"Out",
	},
	{
		46,
		with(GUARD, {
			Root = { -14, -14, -8, 0, -0.74, 0.1 },
			Waist = { -20, -4, -8 },
			Look = { -16, -10, -14 },
			LeftArm = { 24, 0, -10, 14 },
			RightArm = { 8, 0, 14, 12 },
		}),
		"InOut",
	},
	{ 54, with(GUARD, { Root = { -10, -22, 2, 0, -0.44, 0 }, RightHand = { 0.8, 2.6, -0.85 } }), "InOut" },
	{ 60, GUARD, "Out" },
}, { Faces = { { 0, "Shock" }, { 24, "Shut" }, { 54, "Calm" } } })

-- Held by the collar, feet off the floor.
local HELD = {
	Root = { 8, 0, 0, 0, 0.35, 0 },
	Waist = { 10, 0, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { -0.4, 3.9, -1.0, -1, -0.4, 0 },
	RightHand = { 0.4, 3.9, -1.0, 1, -0.4, 0 },
	LeftLeg = { 24, 0, -4, -50, -20 },
	RightLeg = { -6, 0, 4, -30, -30 },
}
local Held = clip(24, {
	{ 0, HELD, "Spline" },
	{ 12, with(HELD, { LeftLeg = { -8, 0, -4, -34, -30 }, RightLeg = { 26, 0, 4, -52, -20 } }), "Spline" },
}, { Looped = true, Face = "Shock" })

-- Frozen in place: a clock that ran out.
local Frozen = clip(30, {
	{
		0,
		with(
			GUARD,
			{ Waist = { 4, 6, 4 }, Look = { 8, 10, 6 }, LeftArm = { 60, 0, -50, 70 }, RightArm = { 30, 0, 60, 90 } }
		),
	},
}, { Looped = true, Face = "Shock" })

local GetUp = clip(16, {
	{
		0,
		{
			Root = { -30, -20, 0, 0, -1.45, 0.2 },
			Waist = { -24, 0, 0 },
			Look = { -8, 0, 0 },
			LeftHand = { -0.7, 0.3, -1.5 },
			RightHand = { 0.75, 1.5, -0.7 },
			LeftFoot = { -0.6, -0.65, 0, 0, 6 },
			RightFoot = { 0.55, 1.0, 0, -66, 0 },
		},
	},
	-- One push off the floor hand, a little too high, and down into the guard.
	{
		7,
		{
			Root = { -34, -34, 6, 0, -0.95, 0.05 },
			Waist = { -20, -10, 4 },
			Look = { 2, 0, 0 },
			LeftHand = { -0.85, 1.5, -1.35 },
			RightHand = { 0.75, 2.6, -1.0 },
			LeftFoot = { -0.6, -0.8, 0, 0, 6 },
			RightFoot = { 0.62, 0.85, 0, -50, -20 },
		},
		"In",
	},
	{ 12, with(GUARD, { Root = { -2, -26, 0, 0, -0.16, 0 }, Waist = { -1, -6, 0 } }), "Out" },
	{ 16, GUARD, "InOut" },
}, { Faces = { { 0, "Hurt" }, { 10, "Calm" } } })

local Escape = clip(14, {
	{
		0,
		{
			Root = { -50, 0, 0, 0, -1.2, 0 },
			Waist = { -40, 0, 0 },
			LeftHand = { -0.4, 1.6, -0.9 },
			RightHand = { 0.4, 1.6, -0.9 },
			LeftLeg = { 110, 0, -6, -130, 10 },
			RightLeg = { 104, 0, 6, -126, 10 },
			Spin = { 0, 0 },
		},
	},
	{
		8,
		{
			Root = { -30, 0, 0, 0, 0.3, 0 },
			Waist = { -24, 0, 0 },
			LeftHand = { -0.7, 2.4, -1.2 },
			RightHand = { 0.7, 2.4, -1.2 },
			LeftLeg = { 80, 0, -6, -110, 10 },
			RightLeg = { 74, 0, 6, -106, 10 },
			Spin = { 0, 360 },
		},
		"Out",
	},
	{ 14, with(GUARD, { Spin = { 0, 0 } }), "InOut" },
})

return {
	HitGut = HitGut,
	Stagger = Stagger,
	GuardBreak = GuardBreak,
	Held = Held,
	Frozen = Frozen,
	GetUp = GetUp,
	Escape = Escape,
	HitBack = HitBack,
	HitLeft = HitLeft,
	HitRight = HitRight,
}
