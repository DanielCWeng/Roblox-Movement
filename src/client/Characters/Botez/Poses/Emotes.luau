--!nonstrict
-- The sisters' emotes. The second one stands on the right and plays the pose with Hers at the end, if there is one. ../Emotes

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready").Younger

local clip, with = Clip.new, Posture.with

local STANDS = {
	Root = { 2, 0, 0, 0, -0.04, 0 },
	Waist = { 3, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.15, 2.6, -0.2, -1, 0, 0.5 },
	RightHand = { 1.15, 2.6, -0.2, 1, 0, 0.5 },
	LeftFoot = { -0.52, -0.1, 0, 0, 10 },
	RightFoot = { 0.52, 0.15, 0, 0, -12 },
}
local function stands(d)
	return with(STANDS, d)
end

-- Gloves On: a tap of the gloves, a dance, a few at nobody, and both arms up. 200 frames.
local TAP = with(READY, {
	Root = { -6, 0, 0, 0, -0.2, 0 },
	Waist = { -4, 0, 0 },
	LeftHand = { -0.5, 4.0, -1.6, -1, -0.3, 0.2 },
	RightHand = { 0.5, 4.0, -1.6, 1, -0.3, 0.2 },
})
local OUT = with(TAP, { LeftHand = { -1.1, 4.2, -1.3, -1, -0.3, 0.2 }, RightHand = { 1.1, 4.2, -1.3, 1, -0.3, 0.2 } })
local JAB = with(READY, { Root = { -16, -40, 0, 0, -0.36, -0.4 }, LeftHand = { 0, 4.3, -2.9, -1, -0.5, 0.1 } })
local CROSS = with(
	READY,
	{ Root = { -20, 40, 0, 0, -0.42, -0.5 }, Waist = { -4, 20, 0 }, RightHand = { 0, 4.3, -2.9, 1, -0.5, 0.1 } }
)
local CHAMPION = stands({
	Root = { 8, 0, 0, 0, 0, 0 },
	Waist = { 12, 0, 0 },
	Look = { 12, 0, 0 },
	LeftHand = { -1.1, 6.5, -0.1, -1, 0, 0.2 },
	RightHand = { 1.1, 6.5, -0.1, 1, 0, 0.2 },
})
local GlovesOn = clip(200, {
	{ 0, STANDS },
	{ 14, OUT, "InOut" },
	{ 20, TAP, "In" },
	{ 28, OUT, "Out" },
	{ 34, TAP, "In" },
	{ 48, with(READY, { Root = { -14, -26, 4, -0.3, -0.2, 0 } }), "InOut" },
	{ 60, with(READY, { Root = { -14, -26, -4, 0.3, -0.36, 0 } }), "InOut" },
	{ 72, READY, "InOut" },
	{ 77, JAB, "In" },
	{ 84, READY, "Out" },
	{ 89, JAB, "In" },
	{ 95, with(READY, { Root = { -12, -44, 0, 0, -0.42, 0 } }), "Out" },
	{ 101, CROSS, "In" },
	{ 112, READY, "Out" },
	{ 130, CHAMPION, "Out" },
	{
		142,
		with(CHAMPION, {
			Root = { 8, 0, 0, 0, 0.14, 0 },
			LeftFoot = { -0.52, -0.1, 0.1, -30, 10 },
			RightFoot = { 0.52, 0.15, 0.1, -30, -12 },
		}),
		"InOut",
	},
	{ 154, CHAMPION, "InOut" },
	{
		168,
		with(CHAMPION, {
			Root = { 8, 0, 0, 0, 0.14, 0 },
			LeftFoot = { -0.52, -0.1, 0.1, -30, 10 },
			RightFoot = { 0.52, 0.15, 0.1, -30, -12 },
		}),
		"InOut",
	},
	{ 200, STANDS, "InOut" },
}, { Faces = { { 0, "Calm" }, { 18, "Fierce" }, { 124, "Grin" } } })
-- Her sister counts and lifts an arm that is already up.
local GlovesOnHers = clip(200, {
	{ 0, STANDS },
	{
		60,
		stands({
			LeftHand = { 0.46, 3.55, -1.0, -1, -0.5, 0 },
			RightHand = { -0.46, 3.75, -1.12, 1, -0.5, 0 },
			Look = { 0, -40, 0 },
		}),
		"InOut",
	},
	{
		118,
		stands({
			LeftHand = { 0.46, 3.55, -1.0, -1, -0.5, 0 },
			RightHand = { -0.46, 3.75, -1.12, 1, -0.5, 0 },
			Look = { 6, -40, 0 },
		}),
		"InOut",
	},
	{ 134, stands({ RightHand = { 1.7, 5.9, -0.3, 1, -0.4, 0.2 }, Look = { 6, -30, 0 } }), "Out" },
	{ 170, stands({ RightHand = { 1.7, 5.9, -0.3, 1, -0.4, 0.2 }, Look = { 0, 0, 0 } }), "InOut" },
	{ 200, STANDS, "InOut" },
}, { Faces = { { 0, "Smug" }, { 96, "Shock" }, { 128, "Grin" } } })

-- High Five: past each other, past each other, and then so hard that both shake their hands. 180 frames. Turned to each other.
local UP = stands({ RightHand = { 0.6, 5.7, -1.5, 1, -0.4, 0.2 }, Look = { 8, 0, 0 } })
local function past(x: number, y: number)
	return stands({
		Root = { -20, 30, 0, 0, -0.16, -0.4 },
		Waist = { -10, 14, 0 },
		RightHand = { x, y, -2.4, 1, -0.2, 0.2 },
		LeftHand = { -1.5, 3.0, 0.2, -1, 0, 0.4 },
		RightFoot = { 0.52, 0.5, 0, -30, -12 },
	})
end
local SLAP = stands({
	Root = { -14, 20, 0, 0, -0.1, -0.3 },
	Waist = { -6, 10, 0 },
	RightHand = { 0.2, 5.2, -2.3, 1, -0.2, 0.2 },
	RightFoot = { 0.52, 0.5, 0, -30, -12 },
})
local OW = stands({
	Root = { -14, 0, 0, 0, -0.2, 0.1 },
	Waist = { -14, 0, 0 },
	Look = { -14, 0, 0 },
	RightHand = { 0.2, 3.3, -1.2, 1, -0.2, 0.2 },
	LeftHand = { -0.1, 3.0, -1.1, -1, -0.2, 0.2 },
})
local HighFive = clip(180, {
	{ 0, STANDS },
	{ 14, UP, "InOut" },
	{ 22, past(1.2, 4.4), "In" },
	{ 40, stands({ Look = { -10, 0, 8 } }), "InOut" },
	{ 56, UP, "InOut" },
	{ 64, past(-0.7, 3.6), "In" },
	{ 82, stands({ Look = { 0, 0, -8 } }), "InOut" },
	{
		102,
		with(UP, { Root = { 10, -20, 0, 0, -0.1, 0.3 }, RightHand = { 1.3, 6.2, 0.1, 1, -0.4, 0.2 } }),
		"InOut",
	},
	{ 109, SLAP, "In" },
	{ 116, SLAP, "Linear" },
	{ 128, OW, "Out" },
	{ 136, with(OW, { RightHand = { 0.7, 3.6, -1.3, 1, -0.2, 0.2 } }), "InOut" },
	{ 144, OW, "InOut" },
	{ 152, with(OW, { RightHand = { 0.7, 3.6, -1.3, 1, -0.2, 0.2 } }), "InOut" },
	{ 180, STANDS, "InOut" },
}, {
	Faces = {
		{ 0, "Grin" },
		{ 22, "Shock" },
		{ 46, "Fierce" },
		{ 64, "Shock" },
		{ 86, "Fierce" },
		{ 108, "Shout" },
		{ 122, "Hurt" },
		{ 160, "Grin" },
	},
})

-- Lost Queen: one looks far, the other under things. She is standing right behind them. Goes on until somebody ends it.
local FAR = stands({
	Root = { -6, 20, 0, 0, -0.06, 0 },
	Look = { 0, 20, 0 },
	RightHand = { 0.5, 5.0, -0.95, 1, -0.3, 0.2 },
	RightWrist = { 0, 0, 60 },
})
local SearchParty = clip(240, {
	{ 0, FAR },
	{ 40, with(FAR, { Root = { -8, 34, 0, 0, -0.08, 0 }, Look = { 0, 40, 0 } }), "InOut" },
	{ 90, with(FAR, { Root = { -8, -26, 0, 0, -0.08, 0 }, Look = { 0, -40, 0 } }), "InOut" },
	{ 130, with(FAR, { Root = { -8, -26, 0, 0, -0.08, 0 }, Look = { 6, -40, 0 } }), "InOut" },
	{
		150,
		stands({
			Look = { 0, 0, 0 },
			LeftHand = { -1.7, 3.9, -0.9, -0.6, -1, 0.2 },
			RightHand = { 1.7, 3.9, -0.9, 0.6, -1, 0.2 },
		}),
		"InOut",
	},
	{
		190,
		stands({
			Look = { 0, 0, 8 },
			LeftHand = { -1.7, 3.8, -0.9, -0.6, -1, 0.2 },
			RightHand = { 1.7, 3.8, -0.9, 0.6, -1, 0.2 },
		}),
		"InOut",
	},
	{ 240, FAR, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 144, "Hurt" }, { 220, "Calm" } } })
local LOW = {
	Root = { -50, 0, 0, 0, -1.3, 0.3 },
	Waist = { -20, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.6, 0.4, -1.7, -1, 0.2, 0.2 },
	RightHand = { 0.6, 1.6, -1.8, 1, 0.2, 0.2 },
	LeftFoot = { -0.6, -0.4, 0, 0, 10 },
	RightFoot = { 0.6, 0.9, 0, -50, -10 },
}
local SearchPartyHers = clip(240, {
	{ 0, LOW },
	{ 30, with(LOW, { RightHand = { 0.9, 0.6, -1.9, 1, 0.2, 0.2 }, Look = { -20, 20, 0 } }), "InOut" },
	{ 60, with(LOW, { RightHand = { 0.1, 0.8, -2.0, 1, 0.2, 0.2 }, Look = { -20, -20, 0 } }), "InOut" },
	{ 100, LOW, "InOut" },
	{ 140, stands({ Look = { 0, 40, 0 } }), "InOut" },
	{
		160,
		stands({
			Look = { 0, 40, 0 },
			LeftHand = { -1.7, 3.9, -0.9, -0.6, -1, 0.2 },
			RightHand = { 1.7, 3.9, -0.9, 0.6, -1, 0.2 },
		}),
		"InOut",
	},
	{ 196, stands({ Look = { 0, 40, 0 } }), "InOut" },
	{ 240, LOW, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 150, "Hurt" }, { 210, "Fierce" } } })

return {
	GlovesOn = GlovesOn,
	GlovesOnHers = GlovesOnHers,
	HighFive = HighFive,
	SearchParty = SearchParty,
	SearchPartyHers = SearchPartyHers,
}
