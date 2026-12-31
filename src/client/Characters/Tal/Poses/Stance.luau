--!nonstrict
-- Tal standing, walking, dashing, blocking. docs/v3/characters/tal.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- Standing: he never quite does. A look to the side, a shrug to people who aren't there, a hand that offers
------------------------------------------------------------------------------------------------

local SWAYS = with(READY, { Root = { 2, -16, 2, -0.08, -0.05, 0 }, Waist = { 6, 10, -3 }, Look = { -1, 0, 4 } })
local OFFERS = with(READY, {
	Root = { 0, -6, -2, 0.05, -0.1, -0.05 },
	RightHand = { 0.95, 3.35, -1.55, 1, -0.1, 0.4 },
	RightWrist = { 78, 0, -10 },
	Look = { -4, 0, -9 },
})
local Idle = clip(320, {
	{ 0, READY },
	{ 46, SWAYS, "InOut" },
	{ 96, READY, "InOut" },
	{ 126, with(READY, { Look = { 0, 30, -4 } }), "InOut" },
	{ 146, with(READY, { Look = { 0, 30, -4 } }), "Linear" },
	{ 162, READY, "InOut" },
	{ 186, OFFERS, "Out" },
	{ 214, with(OFFERS, { RightHand = { 1.0, 3.45, -1.5, 1, -0.1, 0.4 } }), "InOut" },
	{ 240, SWAYS, "InOut" },
	{ 320, READY, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 180, "Smug" }, { 226, "Calm" } } })

-- Light on his feet and in no hurry, one hand at the cape: somebody who enjoys the way to the table.
local Walk = Gait.new({
	Stride = 7.6,
	Reach = 0.92,
	Lift = 0.52,
	Lean = -2,
	Height = -0.04,
	Bounce = 0.11,
	Twist = 9,
	Sway = 4,
	Width = 0.55,
	Arms = { 26, 22, 14, 26 },
	Hands = { LeftHand = READY.LeftHand, LeftWrist = READY.LeftWrist },
	Head = 1.5,
	Look = { 3, 0, 3 },
})
-- He runs as if he had taken something: low, long steps, the cape's edge in front of his chin.
local Sprint = Gait.new({
	Stride = 14.5,
	Reach = 1.5,
	Lift = 1.2,
	Lean = 26,
	Height = -0.22,
	Bounce = 0.14,
	Twist = 12,
	Sway = 2,
	Width = 0.5,
	Float = 0.34,
	Arms = { 60, 62, 16, 60 },
	Hands = { LeftHand = { 0.05, 4.05, -1.5, -1, 0.1, 0.1 }, LeftWrist = { 0, 0, 60 } },
	Head = 1,
	Look = { -1, 0, 0 },
	Face = "Smug",
})

------------------------------------------------------------------------------------------------
-- Dashes. Forward behind the cape, backwards with a bow, to the side round himself
------------------------------------------------------------------------------------------------

local HIDDEN = {
	Root = { -34, -34, 0, 0, -0.55, -0.4 },
	Waist = { -4, -12, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { 0.35, 4.05, -1.75, -1, 0.2, 0 },
	RightHand = { 1.3, 2.8, 0.9, 1, 0.1, 0.6 },
	LeftWrist = { 0, 0, 70 },
	RightWrist = { 0, 0, -10 },
	LeftFoot = { -0.4, -1.25, 0, 0, 6 },
	RightFoot = { 0.45, 1.4, 0, -54, -14 },
}
local DashFront = clip(20, {
	{ 0, READY },
	{ 3, HIDDEN, "Out" },
	{ 20, with(HIDDEN, { Root = { -36, -36, 0, 0, -0.6, -0.5 } }), "InOut" },
}, { Face = "Smug" })
-- The cape is whipped open, and the back of the hand comes with it.
local WHIPS = {
	Root = { -10, 26, 0, 0, -0.35, -0.75 },
	Waist = { 6, 16, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.1, 4.1, -1.1, -1, 0, 0.3 },
	RightHand = { 0.2, 4.0, -2.55, 1, -0.3, 0.2 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 70, 0, 0 },
	LeftFoot = { -0.5, 1.2, 0, -46, 14 },
	RightFoot = { 0.45, -1.35, 0, 0, -4 },
}
local DashStrike = clip(18, {
	{ 0, WHIPS },
	{ 4, with(WHIPS, { Root = { -6, 32, 0, 0, -0.38, -0.9 }, LeftHand = { -2.2, 4.4, -0.6, -1, 0, 0.3 } }), "Out" },
	{ 18, READY, "InOut" },
}, { Contact = 0, Face = "Grin" })
local BOWS = {
	Root = { -40, -8, 0, 0, -0.35, 0.35 },
	Waist = { -20, 4, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -0.25, 2.55, -0.75, -1, 0.1, 0.4 },
	RightHand = { 1.75, 3.5, 0.55, 1, 0.3, 0.3 },
	LeftWrist = { 0, 0, 40 },
	RightWrist = { 50, 0, 0 },
	LeftFoot = { -0.4, -1.3, 0.04, 16, 6 },
	RightFoot = { 0.5, 0.5, 0, -14, -20 },
}
local DashBack = clip(16, {
	{ 0, READY },
	{ 4, BOWS, "Out" },
	{ 11, with(BOWS, { Root = { -36, -8, 0, 0, -0.33, 0.28 } }), "InOut" },
	{ 16, READY, "InOut" },
}, { Face = "Smug" })
local TWIRLS = {
	Root = { -6, 0, 0, 0, -0.24, 0 },
	Waist = { 4, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { 0.45, 3.7, -1.1, -1, 0, 0.1 },
	RightHand = { -0.45, 3.5, -1.0, 1, 0, 0.1 },
	LeftWrist = { 0, 0, 40 },
	RightWrist = { 0, 0, -40 },
	LeftFoot = { -0.28, 0, 0, -30, 0 },
	RightFoot = { 0.28, 0, 0, -30, 0 },
}
local function twirl(way: number)
	return clip(18, {
		{ 0, READY },
		{ 3, with(TWIRLS, { Root = { -6, 60 * way, 4 * way, 0, -0.22, 0 } }), "Out" },
		{ 13, with(TWIRLS, { Root = { -6, 60 * way, 0, 0, -0.18, 0 }, Spin = { 300 * way } }), "InOut" },
		{ 18, READY, "InOut" },
	}, { Face = "Smug" })
end

------------------------------------------------------------------------------------------------
-- Guard: the cape held up in front of him, and his eyes over the edge of it
------------------------------------------------------------------------------------------------

local GUARDS = {
	Root = { -4, -36, 0, 0, -0.26, 0.06 },
	Waist = { 0, -8, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { 0.42, 4.15, -1.5, -1, 0.35, -0.1 },
	RightHand = { 0.95, 2.6, -0.35, 1, 0, 0.6 },
	LeftWrist = { 0, 0, 60 },
	RightWrist = { 0, 0, -10 },
	LeftFoot = { -0.5, -0.75, 0, 0, 10 },
	RightFoot = { 0.55, 0.7, 0, -14, -20 },
}
local Block = clip(60, {
	{ 0, GUARDS },
	{ 30, with(GUARDS, { Root = { -3, -36, 0, 0, -0.23, 0.07 } }), "InOut" },
	{ 60, GUARDS, "InOut" },
}, { Looped = true, Face = "Smug" })
local BlockHit = clip(14, {
	{
		0,
		with(GUARDS, { Root = { 4, -40, 0, 0, -0.34, 0.36 }, LeftHand = { 0.4, 4.25, -1.05, -1, 0.35, -0.1 } }),
	},
	{ 14, GUARDS, "Out" },
}, { Face = "Shut" })
-- As with a bull: the cape goes one way, and so does whoever came.
local OLE = with(GUARDS, {
	Root = { 2, 40, 4, 0, -0.16, -0.05 },
	Waist = { 8, 18, 0 },
	LeftHand = { -1.9, 3.7, -0.9, -1, 0.1, 0.4 },
	RightHand = { 1.3, 4.9, 0.1, 1, 0.1, 0.3 },
	LeftWrist = { 30, 0, 0 },
	LeftFoot = { -0.35, 0.3, 0, -20, 14 },
	RightFoot = { 0.35, -0.3, 0, 0, -6 },
})
local Parry = clip(26, {
	{ 0, GUARDS },
	{ 4, OLE, "In" },
	{ 14, with(OLE, { Root = { 4, 50, 5, 0, -0.12, -0.05 }, LeftHand = { -2.05, 3.5, -0.5, -1, 0.1, 0.4 } }), "Out" },
	{ 26, READY, "InOut" },
}, { Contact = 4, Faces = { { 0, "Smug" }, { 4, "Grin" }, { 20, "Calm" } } })

return {
	Idle = Idle,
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
}
