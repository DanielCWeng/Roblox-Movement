--!nonstrict
-- Knight Visitor in his scenes, screaming included. docs/v3/scenes/witty.md

local CARRY = require("./Carry")
local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- Bent over, hands on his knees, shoulders going. Is he hurt? No.
local DOUBLED = {
	Root = { -30, 0, 0, 0, -0.55, 0.45 },
	Waist = { -34, 0, 0 },
	Look = { -26, 0, 0 },
	LeftHand = { -0.95, 1.95, -0.95, -1, 0.2, 0.2 },
	RightHand = { 0.95, 1.95, -0.95, 1, 0.2, 0.2 },
	LeftWrist = { -60, 0, 0 },
	LeftFoot = { -0.85, -0.1, 0, 0, 10 },
	RightFoot = { 0.85, 0.1, 0, 0, -10 },
}
local HEAD_UP = with(DOUBLED, { Root = { -20, 0, 0, 0, -0.45, 0.3 }, Waist = { -18, 0, 0 }, Look = { 40, 0, 10 } })
local shakes = { { 0, DOUBLED } }
for i = 1, 7 do
	local up = if i % 2 == 1 then 1 else 0
	table.insert(shakes, {
		i * 3.4,
		with(DOUBLED, { Waist = { -34 + 7 * up, 0, 0 }, Root = { -30, 0, 0, 0, -0.55 + 0.09 * up, 0.45 } }),
		"InOut",
	})
end
table.insert(shakes, { 32, HEAD_UP, "Out" })
table.insert(shakes, { 38, with(HEAD_UP, { Root = { -18, 0, 0, 0, -0.4, 0.3 } }), "InOut" })
table.insert(shakes, { 42, HEAD_UP, "InOut" })
local HeLaughs = clip(42, shakes, { Faces = { { 0, "Shut" }, { 26, "Grin" } } })

-- One open palm at arm's length, with the knight standing on it.
local OFFERS = with(CARRY, {
	Root = { -14, -18, 0, 0, -0.15, -0.2 },
	Waist = { -8, -12, 0 },
	Look = { 6, 0, 5 },
	LeftHand = { -0.25, 4.05, -4.2, -0.15, -1, 0 },
	RightArm = { -14, 0, 14, 10 },
	LeftFoot = { -0.5, -0.8, 0, 0, 6 },
	RightFoot = { 0.55, 0.7, 0, -30, -14 },
})
local Offers = clip(60, {
	{ 0, CARRY },
	{ 14, OFFERS, "Out" },
	{ 60, with(OFFERS, { Root = { -17, -18, 0, 0, -0.18, -0.3 } }), "InOut" },
}, { Face = "Grin" })
-- He turns the hand over so that it falls. It doesn't.
local LetsGo = clip(60, {
	{ 0, OFFERS },
	{ 10, with(OFFERS, { LeftWrist = { 0, 0, 0 } }), "InOut" },
	{ 18, with(OFFERS, { LeftWrist = { 0, 0, 0 }, Look = { 14, 0, 5 } }), "InOut" },
	{ 38, with(OFFERS, { LeftWrist = { 0, 0, 0 }, Look = { 52, 0, 0 }, Waist = { 8, -6, 0 } }), "InOut" },
	{
		60,
		with(
			OFFERS,
			{ LeftWrist = { 0, 0, 170 }, Look = { 60, 0, 0 }, Waist = { 14, -4, 0 }, Root = { 4, -10, 0, 0, 0, 0 } }
		),
		"InOut",
	},
}, { Face = "Grin" })

-- Come to papa: both arms wide, chest out. For the crop circle, for the giant and for victory.
local WIDE = with(CARRY, {
	Root = { 10, 0, 0, 0, 0.1, 0 },
	Waist = { 14, 0, 0 },
	Look = { 16, 0, 0 },
	LeftArm = { 14, 0, -118, 8 },
	RightArm = { 14, 0, 118, 8 },
	LeftWrist = { -60, 0, 0 },
	LeftFoot = { -0.75, 0, 0, 0, 14 },
	RightFoot = { 0.75, 0, 0, 0, -14 },
})
local OpensArms = clip(70, {
	{ 0, with(CARRY, { Root = { -8, 0, 0, 0, -0.3, 0 }, Waist = { -14, 0, 0 } }) },
	{ 16, WIDE, "Out" },
	{ 42, with(WIDE, { Root = { 13, 0, 0, 0, 0.2, 0 } }), "InOut" },
	{ 70, WIDE, "InOut" },
}, { Face = "Grin" })

-- In the saddle, looking where he is going for once, one arm up.
local ASTRIDE = {
	Root = { 6, 0, 0, 0, 0, 0 },
	Waist = { 2, 0, 0 },
	Look = { 4, 0, 0 },
	LeftArm = { 40, 0, -10, 50 },
	LeftWrist = { -40, 0, 0 },
	RightArm = { 10, 0, 150, 20 },
	LeftLeg = { 64, 0, -34, -70, 0 },
	RightLeg = { 64, 0, 34, -70, 0 },
}
-- Over his shoulder at us, beaming.
local BEAMS = with(ASTRIDE, { Look = { 0, 58, -6 }, LeftHand = { -1.5, 1.9, -1.5, -0.6, -1, 0.2 } })
local Rides = clip(48, {
	{ 0, BEAMS, "Spline" },
	{ 12, with(BEAMS, { Root = { 14, 0, 0, 0, 0.12, 0 }, RightArm = { 10, 0, 128, 36 } }), "Spline" },
	{ 24, BEAMS, "Spline" },
	{ 36, with(BEAMS, { Root = { -4, 0, 0, 0, 0.12, 0 }, RightArm = { 10, 0, 160, 6 } }), "Spline" },
}, { Looped = true, Face = "Grin" })
-- Up there, side by side in the air. A small wave.
local WavesFromSaddle = clip(40, {
	{ 0, with(ASTRIDE, { Look = { 0, 40, 6 }, RightArm = { 30, 0, 140, 10 } }), "Spline" },
	{ 10, with(ASTRIDE, { Look = { 0, 40, 6 }, RightArm = { 30, 0, 112, 40 } }), "Spline" },
	{ 20, with(ASTRIDE, { Look = { 0, 40, -4 }, RightArm = { 30, 0, 140, 10 } }), "Spline" },
	{ 30, with(ASTRIDE, { Look = { 0, 40, -4 }, RightArm = { 30, 0, 112, 40 } }), "Spline" },
}, { Looped = true, Face = "Grin" })

-- The scream. First all the air in the neighbourhood goes in, then nothing at all comes out.
local INHALES = with(CARRY, {
	Root = { 18, 0, 0, 0, 0.05, 0.4 },
	Waist = { 22, 0, 0 },
	Look = { 16, 0, 0 },
	LeftHand = { -1.95, 2.35, -0.1, -1, 0, 0.6 },
	RightHand = { 1.95, 2.35, -0.1, 1, 0, 0.6 },
	LeftFoot = { -0.7, -0.35, 0, 0, 10 },
	RightFoot = { 0.7, 0.35, 0, 0, -10 },
})
local SCREAMS = with(INHALES, {
	Root = { -16, 0, 0, 0, -0.55, 0.2 },
	Waist = { -14, 0, 0 },
	Look = { 24, 0, 0 },
	LeftArm = { -20, 0, -58, 50 },
	RightArm = { -20, 0, 58, 50 },
	LeftFoot = { -0.95, -0.35, 0, 0, 16 },
	RightFoot = { 0.95, 0.35, 0, 0, -16 },
})
local BreathesIn = clip(36, {
	{ 0, with(DOUBLED, { Look = { 0, 0, 0 } }) },
	{ 28, INHALES, "InOut" },
	{ 36, with(INHALES, { Root = { 20, 0, 0, 0, 0.12, 0.45 } }), "Out" },
}, { Face = "Shut" })
local rattles = { { 0, INHALES }, { 5, SCREAMS, "In" } }
for i = 1, 9 do
	local side = if i % 2 == 1 then 1 else -1
	table.insert(
		rattles,
		{ 5 + i * 6, with(SCREAMS, { Look = { 24, 0, 3 * side }, Waist = { -14, 2 * side, 0 } }), "Linear" }
	)
end
local Screams = clip(66, rattles, { Face = "Shout" })

-- With his back to us, admiring something very tall.
local Admires = clip(60, {
	{ 0, with(CARRY, { Look = { 30, 0, 0 } }) },
	{
		20,
		with(CARRY, {
			Root = { 8, 0, 0, 0, 0, 0.1 },
			Waist = { 14, 0, 0 },
			Look = { 46, 0, 8 },
			RightHand = { 0.9, 3.25, -1.2, 1, -0.4, 0 },
		}),
		"InOut",
	},
	{
		60,
		with(CARRY, {
			Root = { 10, 0, 0, 0, 0.05, 0.1 },
			Waist = { 16, 0, 0 },
			Look = { 48, 0, 8 },
			RightHand = { 0.9, 3.3, -1.2, 1, -0.4, 0 },
		}),
		"InOut",
	},
}, { Face = "Shock" })

-- The emote is the scene without the king.
local SilentScream = clip(120, {
	{ 0, CARRY },
	{ 18, INHALES, "InOut" },
	{ 23, SCREAMS, "In" },
	{ 29, with(SCREAMS, { Look = { 24, 0, 5 } }), "Linear" },
	{ 35, with(SCREAMS, { Look = { 24, 0, -5 } }), "Linear" },
	{ 41, with(SCREAMS, { Look = { 24, 0, 5 } }), "Linear" },
	{ 47, with(SCREAMS, { Look = { 24, 0, -5 } }), "Linear" },
	{ 53, with(SCREAMS, { Look = { 24, 0, 5 } }), "Linear" },
	{ 59, with(SCREAMS, { Look = { 24, 0, -5 } }), "Linear" },
	{ 65, with(SCREAMS, { Look = { 24, 0, 5 } }), "Linear" },
	{ 90, SCREAMS, "InOut" },
	{ 104, with(CARRY, { Root = { -8, 0, 0, 0, -0.2, 0 }, Look = { -10, 0, 0 } }), "InOut" },
	{ 120, CARRY, "InOut" },
}, { Faces = { { 0, "Shut" }, { 21, "Shout" }, { 96, "Grin" } } })

return {
	HeLaughs = HeLaughs,
	Domain = HeLaughs,
	Offers = Offers,
	LetsGo = LetsGo,
	OpensArms = OpensArms,
	Rides = Rides,
	WavesFromSaddle = WavesFromSaddle,
	BreathesIn = BreathesIn,
	Screams = Screams,
	Admires = Admires,
	SilentScream = SilentScream,
}
