--!nonstrict
-- Shared poses: being hit, being held, getting up. How they are written down: Anim/Clip, Anim/Posture.

local Clip = require("../Clip")
local GUARD = require("./Guard")
local Posture = require("../Posture")

local clip = Clip.new
local with = Posture.with

local function hurt(turn, tilt, back)
	local struck = {
		Root = { 14 * back, turn * 0.6, tilt * 0.5, 0, -0.36, 0.3 * back },
		Waist = { 20 * back, turn, tilt },
		Look = { 22 * back, turn * 1.3, tilt },
		LeftArm = { 20, 0, -44, 46 },
		RightArm = { 4, 0, 46, 46 },
		LeftFoot = { -0.6, -0.5, 0, 12 * back, 6 },
		RightFoot = { 0.7, 0.95, 0, -20, -26 },
	}
	return clip(30, {
		{ 0, struck },
		{
			5,
			with(
				struck,
				{ Waist = { 25 * back, turn * 1.15, tilt }, LeftArm = { 34, 0, -60, 36 }, RightArm = { 20, 0, 62, 36 } }
			),
			"Out",
		},
		{
			16,
			with(
				GUARD,
				{ Waist = { 6 * back, turn * 0.3, 0 }, LeftHand = { -0.7, 2.9, -0.9 }, RightHand = { 0.8, 2.8, -0.6 } }
			),
			"InOut",
		},
		{ 30, GUARD, "InOut" },
	}, { Faces = { { 0, "Hurt" }, { 22, "Calm" } } })
end

local HitGut = clip(34, {
	{
		0,
		{
			Root = { -26, -10, 0, 0, -0.5, 0.55 },
			Waist = { -34, 0, 0 },
			Look = { -14, 0, 0 },
			LeftHand = { -0.45, 2.5, -1.5 },
			RightHand = { 0.45, 2.4, -1.4 },
			LeftFoot = { -0.6, -0.75, 0, 0, 4 },
			RightFoot = { 0.6, 0.35, 0, -30, -8 },
		},
	},
	{ 34, GUARD, "InOut" },
}, { Faces = { { 0, "Hurt" }, { 26, "Calm" } } })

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

local Stagger = clip(42, {
	{ 0, OPEN },
	{ 8, with(OPEN, { Root = { 24, -10, 3, 0, -0.42, 0.55 } }), "Out" },
	{
		24,
		with(OPEN, {
			Root = { 6, -6, -6, 0, -0.5, 0.3 },
			Waist = { 4, -4, -8 },
			LeftArm = { 40, 0, -50, 30 },
			RightArm = { 24, 0, 40, 34 },
		}),
		"InOut",
	},
	{ 42, GUARD, "InOut" },
}, { Faces = { { 0, "Shock" }, { 24, "Hurt" }, { 38, "Calm" } } })

local GuardBreak = clip(60, {
	{ 0, OPEN },
	{ 10, with(OPEN, { Root = { 26, -10, 3, 0, -0.44, 0.6 } }), "Out" },
	{
		30,
		{
			Root = { -16, -12, 8, 0, -0.8, 0.1 },
			Waist = { -24, 4, 6 },
			Look = { -20, 10, 12 },
			LeftArm = { 20, 0, -8, 10 },
			RightArm = { 26, 0, 8, 12 },
			LeftFoot = { -0.65, -0.6, 0, 0, 10 },
			RightFoot = { 0.7, 0.7, 0, -20, -20 },
		},
		"InOut",
	},
	{
		46,
		with(GUARD, {
			Root = { -14, -14, -8, 0, -0.74, 0.1 },
			Waist = { -20, -4, -6 },
			Look = { -12, -8, -10 },
			LeftArm = { 24, 0, -10, 14 },
			RightArm = { 18, 0, 10, 12 },
		}),
		"InOut",
	},
	{ 60, GUARD, "InOut" },
}, { Faces = { { 0, "Shock" }, { 24, "Shut" }, { 54, "Calm" } } })

-- Out of breath: hands on the knees, the back goes up and down. Whoever sees it knows whose turn it is.
local WINDED = {
	Root = { -22, 0, 0, 0, -0.5, 0.35 },
	Waist = { -34, 0, 0 },
	Look = { -6, 0, 0 },
	LeftHand = { -0.62, 1.55, -0.62, -1, 0, 0.3 },
	RightHand = { 0.62, 1.55, -0.62, 1, 0, 0.3 },
	LeftFoot = { -0.72, -0.25, 0, 0, 12 },
	RightFoot = { 0.72, -0.15, 0, 0, -12 },
}
local Winded = clip(36, {
	{ 0, WINDED, "Spline" },
	{
		18,
		with(WINDED, { Root = { -18, 0, 0, 0, -0.42, 0.3 }, Waist = { -24, 0, 0 }, Look = { 6, 0, 0 } }),
		"Spline",
	},
}, { Looped = true, Face = "Hurt" })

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

local HitBack = hurt(0, 0, 1)
local HitLeft = hurt(38, 12, 0.5) -- the head goes to their left
local HitRight = hurt(-38, -12, 0.5)

return {
	HitGut = HitGut,
	Stagger = Stagger,
	GuardBreak = GuardBreak,
	Winded = Winded,
	Held = Held,
	Frozen = Frozen,
	GetUp = GetUp,
	Escape = Escape,
	HitBack = HitBack,
	HitLeft = HitLeft,
	HitRight = HitRight,
}
