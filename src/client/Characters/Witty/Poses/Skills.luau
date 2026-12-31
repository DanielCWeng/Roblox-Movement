--!nonstrict
-- The four skills, the pool and what grows out of them. Frame numbers follow the moves in Shared/Characters/Witty.

local CARRY = require("./Carry")
local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local turned = require("./turned")

local clip, with = Clip.new, Posture.with

-- Pawn Storm: a deep breath, head back, and a toot on a horn that used to be a pawn.
local BREATHES = with(CARRY, {
	Root = { 14, -20, 0, 0, 0.1, 0.25 },
	Waist = { 16, -4, 0 },
	Look = { 22, 6, 0 },
	RightHand = { 0.55, 4.7, -1.5, 1, 0.3, 0.1 },
	LeftFoot = { -0.7, -0.6, 0, 0, 10 },
	RightFoot = { 0.75, 0.6, 0, -10, -20 },
})
local TOOTS = with(BREATHES, {
	Root = { -20, -14, 0, 0, -0.3, -0.35 },
	Waist = { -16, 0, 0 },
	Look = { 10, 0, 0 },
	RightHand = { 0.25, 4.45, -2.05, 1, 0.3, 0.1 },
	LeftFoot = { -0.7, -1.0, 0, 0, 10 },
	RightFoot = { 0.75, 1.0, 0, -34, -20 },
})
local PawnStorm = clip(29, {
	{ 0, CARRY },
	{ 10, BREATHES, "Out" },
	{ 13, with(BREATHES, { Root = { 17, -20, 0, 0, 0.14, 0.3 } }), "Out" },
	{ 16, TOOTS, "In" },
	{ 21, with(TOOTS, { Root = { -22, -14, 0, 0, -0.34, -0.4 } }), "Out" },
	{ 29, CARRY, "InOut" },
}, { Contact = 16, Faces = { { 0, "Shut" }, { 16, "Shock" }, { 24, "Grin" } } })

-- From below: out of the pool on six small pairs of shoulders. He keeps his balance. Just.
local CROUCHES = with(CARRY, {
	Root = { -20, 0, 0, 0, -1.3, 0 },
	Waist = { -16, 0, 0 },
	RightArm = { -30, 0, 50, 10 },
	LeftHand = { -1.3, 2.2, -1.0, -1, -0.2, 0.4 },
	LeftFoot = { -0.7, -0.4, 0, 0, 20 },
	RightFoot = { 0.7, 0.4, 0, 0, -30 },
})
local SURFS = with(CARRY, {
	Root = { 6, -62, 10, 0, -0.3, 0 },
	Waist = { 0, 10, -12 },
	Look = { 0, 42, 0 },
	LeftHand = { -2.6, 4.3, -0.4, -1, -0.5, 0.3 },
	RightArm = { 0, 0, 104, 12 },
	LeftFoot = { -1.0, -0.2, 0, 0, 10 },
	RightFoot = { 1.0, 0.2, 0, 0, -20 },
})
local StormSurf = clip(30, {
	{ 0, CROUCHES },
	{ 8, with(SURFS, { Root = { -4, -40, 0, 0, 0.3, 0 } }), "Out" },
	{ 14, SURFS, "InOut" },
	{
		20,
		with(SURFS, { Root = { 6, -62, -12, 0, -0.4, 0 }, Waist = { 0, 10, 14 }, RightArm = { 0, 0, 128, 12 } }),
		"InOut",
	},
	{ 26, with(SURFS, { Root = { -10, -30, 0, 0, -0.7, 0 } }), "InOut" },
	{ 30, CARRY, "InOut" },
}, { Contact = 8, Faces = { { 0, "Shock" }, { 12, "Grin" } } })

-- Alien Gambit: a kiss on the forehead, then the horse goes off like a paper plane.
local KISSES = with(CARRY, {
	Root = { -4, -10, 0, 0, -0.1, 0 },
	Waist = { -6, 0, 0 },
	Look = { -8, 12, -6 },
	LeftHand = { -0.45, 4.0, -1.35, -1, -0.5, 0.3 },
	LeftWrist = { -22, 26, 0 },
	RightHand = { 0.6, 4.1, -1.5, 1, -0.4, 0.3 },
	LeftFoot = { -0.6, 0, 0, -20, 6 },
	RightFoot = { 0.5, 0.1, 0, -20, -6 },
})
local TAKES_AIM = with(CARRY, {
	Root = { 10, 54, 0, 0, -0.1, 0.35 },
	Waist = { 6, 34, 0 },
	Look = { 0, -24, 0 },
	LeftHand = { -1.7, 5.1, 0.55, -1, 0.2, 0.7 },
	LeftWrist = { -70, 30, 0 },
	RightHand = { 1.0, 4.6, -2.5, 1, -0.3, 0 },
	LeftFoot = { -0.65, 1.0, 0, 0, 40 },
	RightFoot = { 0.7, -0.7, 0.35, 16, 0 },
})
local LETS_FLY = {
	Root = { -26, -34, 0, 0, -0.35, -0.7 },
	Waist = { -14, -26, 0 },
	Look = { 12, 0, 0 },
	LeftHand = { -0.1, 4.6, -4.4, -1, -0.2, 0 },
	LeftWrist = { -60, 0, 0 },
	RightArm = { -60, 0, 50, 10 },
	LeftFoot = { -0.65, 1.2, 0.4, -70, 10 },
	RightFoot = { 0.65, -1.0, 0, 0, -4 },
}
local AlienGambit = clip(35, {
	{ 0, CARRY },
	{ 6, KISSES, "Out" },
	{ 9, KISSES },
	{ 16, TAKES_AIM, "Out" },
	{ 20, LETS_FLY, "In" },
	{ 26, with(LETS_FLY, { Root = { -28, -38, 0, 0, -0.38, -0.8 }, RightArm = { -70, 0, 60, 10 } }), "Out" },
	{ 35, CARRY, "InOut" },
}, { Contact = 20, Faces = { { 0, "Shut" }, { 11, "Grin" }, { 20, "Shout" }, { 28, "Grin" } } })

-- On the way: the wrong way round in the saddle, one arm up. It lands, he hops off and bows.
local IN_THE_SADDLE = {
	Root = { 10, 0, 0, 0, 1.3, 0 },
	Waist = { -8, 0, 0 },
	Look = { 6, 0, 0 },
	LeftHand = { -0.35, 2.7, -1.0, -1, -0.2, 0.3 },
	LeftWrist = { -60, 0, 0 },
	RightArm = { 10, 0, 158, 20 },
	LeftLeg = { 62, 0, -36, -66, 0 },
	RightLeg = { 62, 0, 36, -66, 0 },
}
local BOWS = with(CARRY, {
	Root = { -30, 0, 0, 0, -0.25, 0 },
	Waist = { -34, 0, 0 },
	Look = { -14, 0, 0 },
	LeftHand = { -1.8, 3.4, 0.5, -1, 0.2, 0.6 },
	RightHand = { 0.25, 3.0, -1.1, 1, -0.2, 0.2 },
	LeftFoot = { -0.4, -0.75, 0, 20, 4 },
	RightFoot = { 0.45, 0.3, 0, 0, -10 },
})
local RideOff = clip(10, {
	{ 0, KISSES },
	{ 5, with(CARRY, { Root = { -12, 0, 0, 0, -0.7, 0 }, LeftFoot = { -0.5, 0.4, 0, -20, 0 } }), "Out" },
	{ 8, with(IN_THE_SADDLE, { Root = { 0, -30, 0, 0, 0.6, 0 } }), "In" },
	{ 10, with(IN_THE_SADDLE, { Root = { 0, -30, 0, 0, 0.6, 0 } }) },
}, { Contact = 8, Face = "Grin" })
local RideTheKnight = turned(
	clip(38, {
		{ 0, with(IN_THE_SADDLE, { Root = { 0, -30, 0, 0, 0.6, 0 } }) },
		{ 3, IN_THE_SADDLE, "Out" },
		{ 9, with(IN_THE_SADDLE, { Root = { 24, 0, 8, 0, 1.4, 0 }, RightArm = { 10, 0, 130, 34 } }), "InOut" },
		{ 15, with(IN_THE_SADDLE, { Root = { -6, 0, -8, 0, 1.3, 0 } }), "InOut" },
		{ 21, with(IN_THE_SADDLE, { Root = { 22, 0, 6, 0, 1.3, 0 }, RightArm = { 10, 0, 130, 34 } }), "InOut" },
		{ 27, with(IN_THE_SADDLE, { Root = { 6, 0, 0, 0, 1.0, 0 }, LeftLeg = { 30, 0, -14, -40, 0 } }), "InOut" },
		{ 32, BOWS, "Out" },
		{ 38, CARRY, "InOut" },
	}, { Face = "Shock" }),
	180
)

-- Tractor Beam: up there. No: down here.
local POINTS_UP = with(CARRY, {
	Root = { 6, -24, 0, 0, 0.14, 0.1 },
	Waist = { 10, -8, -6 },
	Look = { 36, 0, 0 },
	RightArm = { 16, 0, 172, 0 },
	LeftFoot = { -0.5, -0.3, 0, -30, 10 },
	RightFoot = { 0.55, 0.3, 0, -34, -16 },
})
local POINTS_AT = {
	Root = { -10, 44, 0, 0, -0.3, -0.35 },
	Waist = { -4, 26, 0 },
	Look = { 0, -14, 0 },
	LeftHand = { -1.7, 3.2, 0.4, -1, -0.2, 0.6 },
	LeftWrist = { -20, 0, 0 },
	RightHand = { 0.35, 4.5, -4.4, 1, -0.2, 0 },
	LeftFoot = { -0.7, 0.9, 0, 0, 34 },
	RightFoot = { 0.6, -0.95, 0, 0, 0 },
}
-- Reeling in: the finger draws small circles and comes closer.
local function reels(share: number, up: number): any
	return with(POINTS_AT, {
		Root = { -10 + 16 * share, 44 - 30 * share, 0, 0, -0.3, -0.35 + 0.6 * share },
		RightHand = { 0.5 + 0.4 * up, 4.4 + 0.5 * up, -3.6 + 1.7 * share, 1, -0.2, 0 },
	})
end
local TractorBeam = clip(52, {
	{ 0, CARRY },
	{ 7, POINTS_UP, "Out" },
	{ 12, with(POINTS_UP, { Root = { 8, -26, 0, 0, 0.2, 0.12 } }), "InOut" },
	{ 18, POINTS_AT, "In" },
	{ 23, reels(0.15, 1), "InOut" },
	{ 28, reels(0.4, -1), "InOut" },
	{ 33, reels(0.6, 1), "InOut" },
	{ 38, reels(0.85, -1), "InOut" },
	{ 42, reels(1, 0), "InOut" },
	{ 52, CARRY, "InOut" },
}, { Contact = 18, Faces = { { 0, "Shock" }, { 16, "Grin" } } })

-- Second idea: beam in one hand, horse in the other, and then he claps them together.
local TWO_IDEAS = with(CARRY, {
	Root = { 10, 0, 0, 0, 0.1, 0.2 },
	Waist = { 12, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.75, 4.9, -0.2, -1, -0.4, 0.3 },
	RightHand = { 2.75, 4.9, -0.2, 1, -0.4, 0.3 },
	LeftWrist = { -40, 0, 0 },
	LeftFoot = { -0.85, -0.2, 0, 0, 14 },
	RightFoot = { 0.85, 0.2, 0, 0, -14 },
})
local TOGETHER = {
	Root = { -24, 0, 0, 0, -0.55, -0.5 },
	Waist = { -18, 0, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { 0.4, 3.9, -2.4, -1, -0.2, 0 },
	RightHand = { -0.4, 3.5, -2.5, 1, -0.2, 0 },
	LeftWrist = { -40, 0, 0 },
	LeftFoot = { -0.85, -0.95, 0, 0, 14 },
	RightFoot = { 0.85, 0.95, 0, -24, -14 },
}
local MartianGambit = clip(56, {
	{ 0, CARRY },
	{ 10, TWO_IDEAS, "Out" },
	{ 14, with(TWO_IDEAS, { Root = { 14, 0, 0, 0, 0.2, 0.3 } }), "Out" },
	{
		27,
		with(TWO_IDEAS, { Root = { 16, 0, 0, 0, 0.3, 0.35 }, LeftHand = { -2.85, 5.4, 0, -1, -0.4, 0.3 } }),
		"InOut",
	},
	{ 32, TOGETHER, "In" },
	{ 38, with(TOGETHER, { Root = { -27, 0, 0, 0, -0.6, -0.6 } }), "Out" },
	{ 56, CARRY, "InOut" },
}, { Contact = 32, Faces = { { 0, "Shock" }, { 14, "Grin" }, { 32, "Shout" }, { 42, "Grin" } } })

-- Two fingers in the mouth, a pat on the thigh.
local WHISTLES = with(CARRY, {
	Root = { 4, 20, 0, 0, 0, 0 },
	Waist = { 6, 8, 0 },
	Look = { 10, -14, 0 },
	RightHand = { 0.4, 4.6, -1.35, 1, -0.6, 0 },
})
local PATS = with(CARRY, {
	Root = { -14, -28, 6, 0, -0.35, 0 },
	Waist = { -12, 0, 8 },
	Look = { -8, 0, 0 },
	RightHand = { 1.15, 1.95, -0.85, 1, 0, 0.4 },
	LeftFoot = { -0.7, -0.2, 0, 0, 14 },
	RightFoot = { 0.8, 0.25, 0, 0, -20 },
})
local LoyalKnight = clip(25, {
	{ 0, CARRY },
	{ 5, WHISTLES, "Out" },
	{ 10, WHISTLES },
	{ 14, PATS, "Out" },
	{ 17, with(PATS, { RightHand = { 1.5, 2.3, -0.95, 1, 0, 0.4 } }), "InOut" },
	{ 20, PATS, "InOut" },
	{ 25, CARRY, "InOut" },
}, { Contact = 14, Faces = { { 0, "Shut" }, { 13, "Grin" } } })

-- Bonjour: he lifts a hat that isn't there and goes down with it, very straight, like a lift.
local TIPS_HAT = with(CARRY, {
	Root = { -8, 0, 0, 0, -0.1, 0 },
	Waist = { -12, 0, 0 },
	RightHand = { 0.95, 5.95, -0.95, 1, 0, 0.2 },
	LeftFoot = { -0.3, 0, 0, 0, 6 },
	RightFoot = { 0.3, 0, 0, 0, -6 },
})
local UNDER = with(TIPS_HAT, {
	Root = { 0, 0, 0, 0, -5.35, 0 },
	Waist = { 0, 0, 0 },
	RightArm = { 0, 0, 10, 0 },
	LeftArm = { 0, 0, -10, 0 },
	LeftLeg = { 0, 0, 0, 0, 0 },
	RightLeg = { 0, 0, 0, 0, 0 },
})
local Bonjour = clip(86, {
	{ 0, CARRY },
	{ 2, TIPS_HAT, "Out" },
	{ 6, UNDER, "In" },
	{ 86, UNDER },
}, { Face = "Grin" })
local ComeUp = clip(10, {
	{ 0, UNDER },
	{
		3,
		with(
			TIPS_HAT,
			{ Root = { 6, 0, 0, 0, 0.9, 0 }, LeftLeg = { 40, 0, -8, -70, 0 }, RightLeg = { 14, 0, 8, -40, 0 } }
		),
		"Out",
	},
	{ 6, TIPS_HAT, "In" },
	{ 10, CARRY, "InOut" },
}, { Contact = 1, Face = "Grin" })

return {
	PawnStorm = PawnStorm,
	StormSurf = StormSurf,
	AlienGambit = AlienGambit,
	RideTheKnight = RideTheKnight,
	RideOff = RideOff,
	TractorBeam = TractorBeam,
	MartianGambit = MartianGambit,
	LoyalKnight = LoyalKnight,
	Bonjour = Bonjour,
	ComeUp = ComeUp,
}
