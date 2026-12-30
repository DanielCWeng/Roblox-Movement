--!nonstrict
-- Knight Visitor and his white knight, for show: win pose, portrait and emotes.

local CARRY = require("./Carry")
local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- Takes his knight back and pats its head.
local PATS = with(CARRY, {
	Root = { 0, -14, 0, 0, 0, 0 },
	Look = { -14, 24, 8 },
	RightHand = { -0.75, 4.6, -1.7, 1, -0.6, -0.2 },
})
local PatsKnight = clip(40, {
	{ 0, CARRY },
	{ 8, PATS, "Out" },
	{ 14, with(PATS, { RightHand = { -0.75, 5.0, -1.6, 1, -0.6, -0.2 } }), "InOut" },
	{ 20, PATS, "InOut" },
	{ 26, with(PATS, { RightHand = { -0.75, 5.0, -1.6, 1, -0.6, -0.2 } }), "InOut" },
	{ 40, CARRY, "InOut" },
}, { Face = "Grin" })

-- For winning: he offers the knight to the loser, waits, offers it to the camera. Nobody wants it. Lovely anyway.
local BOTH_HANDS = with(CARRY, {
	Root = { -20, 0, 0, 0, -0.35, 0 },
	Waist = { -20, 0, 0 },
	Look = { 26, 0, 0 },
	LeftHand = { -0.75, 2.3, -3.2, -0.2, -1, 0 },
	RightHand = { 0.3, 2.3, -3.1, 0.2, -1, 0 },
	LeftFoot = { -0.5, 0.1, 0, 0, 8 },
	RightFoot = { 0.5, 0.1, 0, 0, -8 },
})
local TO_THEM = with(BOTH_HANDS, {
	LeftHand = { -1.3, 1.9, -3, -0.2, -1, 0 },
	RightHand = { -0.2, 1.9, -3, 0.2, -1, 0 },
})
local TO_YOU = with(TO_THEM, { Root = { -12, 34, 0, 0, -0.25, 0 }, Look = { 14, 4, 8 } })
local HUGS = with(CARRY, {
	Root = { 8, 0, 0, 0, 0.35, 0 },
	Waist = { 6, 0, 0 },
	Look = { -6, 30, 14 },
	LeftHand = { -1.6, 2.8, -1.5, -0.5, -1, 0.3 },
	RightHand = { -0.6, 2.9, -1.8, 1, -0.7, 0.1 },
	LeftFoot = { -0.45, 0, 0.35, -44, 8 },
	RightFoot = { 0.45, 0.1, 0.4, -48, -8 },
})
local Win = clip(150, {
	{ 0, CARRY },
	{ 18, TO_THEM, "Out" },
	{ 50, with(TO_THEM, { Root = { -22, 0, 0, 0, -0.38, 0 }, Look = { 24, 0, 12 } }), "InOut" },
	{ 66, TO_YOU, "InOut" },
	{ 96, with(TO_YOU, { Look = { 18, 4, -8 } }), "InOut" },
	{ 114, HUGS, "Out" },
	{ 132, with(HUGS, { Root = { 6, 24, 0, 0, 0.15, 0 } }), "InOut" },
	{ 150, HUGS, "InOut" },
}, { Face = "Grin" })

-- On the character screen he floats, knight up, waving at whoever chooses.
local PRESENTS = with(CARRY, {
	Root = { 6, 12, 0, 0, 0.35, 0 },
	Waist = { 6, 6, 0 },
	Look = { 0, -12, 6 },
	LeftHand = { -1.6, 3.5, -1.9, -0.3, -1, 0.2 },
	LeftWrist = { -14, 0, 0 },
	RightArm = { 26, 0, 138, 16 },
	LeftLeg = { 16, 0, -10, -34, -20 },
	RightLeg = { 34, 0, 12, -74, -20 },
})
local Portrait = clip(160, {
	{ 0, PRESENTS, "Spline" },
	{ 20, with(PRESENTS, { RightArm = { 26, 0, 112, 42 }, Root = { 6, 12, 0, 0, 0.45, 0 } }), "Spline" },
	{ 40, with(PRESENTS, { Root = { 7, 12, 0, 0, 0.55, 0 } }), "Spline" },
	{ 60, with(PRESENTS, { RightArm = { 26, 0, 112, 42 }, Root = { 7, 12, 0, 0, 0.55, 0 } }), "Spline" },
	{ 80, with(PRESENTS, { Root = { 6, 12, 0, 0, 0.45, 0 }, Look = { 0, -12, -6 } }), "Spline" },
	{
		120,
		with(PRESENTS, { RightArm = { 10, 0, 60, 30 }, Look = { -6, 30, 10 }, Root = { 5, 14, 0, 0, 0.3, 0 } }),
		"Spline",
	},
}, { Looped = true, Face = "Grin" })

local FEEDS = with(CARRY, {
	Root = { -6, -16, 0, 0, -0.1, 0 },
	Look = { -10, 26, 8 },
	LeftHand = { -1.05, 3.2, -2.0, -0.2, -1, 0.3 },
	RightHand = { 0.3, 3.9, -3.2, 1, -0.4, 0 },
})
local FeedTheKnight = clip(120, {
	{ 0, CARRY, "Spline" },
	{ 14, FEEDS, "InOut" },
	{ 30, with(FEEDS, { LeftWrist = { -22, 0, 0 } }), "InOut" },
	{ 40, FEEDS, "InOut" },
	{ 50, with(FEEDS, { LeftWrist = { -22, 0, 0 } }), "InOut" },
	{ 60, FEEDS, "InOut" },
	{ 70, with(FEEDS, { LeftWrist = { -22, 0, 0 } }), "InOut" },
	{ 80, FEEDS, "InOut" },
	{ 96, PATS, "InOut" },
	{ 104, with(PATS, { RightHand = { -0.75, 5.0, -1.6, 1, -0.6, -0.2 } }), "InOut" },
	{ 120, CARRY, "InOut" },
}, { Face = "Grin" })
local AFLOAT = with(CARRY, {
	Root = { 24, 0, 0, 0, 3, 0 },
	Waist = { 10, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.3, 6.4, -0.6, -1, -0.4, 0.4 },
	RightArm = { 0, 0, 96, 20 },
	LeftLeg = { 20, 0, -12, -40, -30 },
	RightLeg = { -6, 0, 14, -22, -30 },
})
local Hover = clip(180, {
	{ 0, with(AFLOAT, { Root = { 20, 0, 0, 0, 2.6, 0 } }), "Spline" },
	{ 45, with(AFLOAT, { Root = { 26, 40, 6, 0, 3, 0 } }), "Spline" },
	{ 90, with(AFLOAT, { Root = { 18, 0, 0, 0, 3.2, 0 }, RightArm = { 0, 0, 120, 30 } }), "Spline" },
	{ 135, with(AFLOAT, { Root = { 26, -40, -6, 0, 3, 0 } }), "Spline" },
}, { Looped = true, Face = "Shock" })
local GiftBox = clip(180, {
	{ 0, CARRY },
	{ 18, BOTH_HANDS, "Out" },
	{ 70, with(BOTH_HANDS, { Look = { 24, 0, 12 } }), "InOut" },
	{ 120, with(BOTH_HANDS, { Look = { 24, 0, -12 } }), "InOut" },
	{ 150, BOTH_HANDS, "InOut" },
	{ 180, CARRY, "InOut" },
}, { Face = "Grin" })

return {
	PatsKnight = PatsKnight,
	Win = Win,
	Portrait = Portrait,
	FeedTheKnight = FeedTheKnight,
	Hover = Hover,
	GiftBox = GiftBox,
}
