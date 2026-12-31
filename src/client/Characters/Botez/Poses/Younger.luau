--!nonstrict
-- Little Sis standing, walking, in the air, dashing, blocking. What only she does is written here; Elder has her own of most.

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready").Younger

local clip, with = Clip.new, Posture.with

-- Two bounces to a beat of half a second: she hears it all the time. Every eighth one she nods.
local UP = with(READY, {
	Root = { -12, -24, 0, 0, -0.16, -0.1 },
	LeftHand = { -0.42, 4.2, -1.46, -0.9, -0.7, 0.1 },
	RightHand = { 0.5, 4.12, -0.82, 0.9, -0.7, 0.2 },
	LeftFoot = { -0.5, -0.8, 0.02, -30, 6 },
	RightFoot = { 0.6, 0.75, 0.02, -54, -26 },
})
local NODS = with(READY, { Look = { -15, 0, 0 }, Root = { -16, -26, 0, 0, -0.42, -0.12 } })
local keys = {}
for beat = 0, 7 do
	table.insert(keys, { beat * 30, if beat >= 6 then NODS else READY, "InOut" })
	table.insert(keys, { beat * 30 + 14, UP, "Out" })
end
table.insert(keys, { 240, READY, "InOut" })
local Idle = clip(240, keys, { Looped = true, Faces = { { 0, "Calm" }, { 176, "Grin" }, { 236, "Calm" } } })

-- Short quick steps with a spring in them, fists where they are.
local Walk = Gait.new({
	Stride = 7,
	Reach = 0.86,
	Lift = 0.62,
	Lean = 10,
	Height = -0.2,
	Bounce = 0.16,
	Twist = 10,
	Sway = 3,
	Width = 0.85,
	Arms = { 20, 20, 12, 80 },
	Hands = {
		LeftHand = { -0.5, 3.95, -1.35, -0.9, -0.7, 0.1 },
		RightHand = { 0.55, 3.85, -0.95, 0.9, -0.7, 0.2 },
		LeftWrist = { 24, 0, 0 },
		RightWrist = { 24, 0, 0 },
	},
	Head = 4,
})
-- All elbows.
local Sprint = Gait.new({
	Stride = 13,
	Reach = 1.4,
	Lift = 1.3,
	Lean = 26,
	Height = -0.26,
	Bounce = 0.2,
	Twist = 17,
	Sway = 3,
	Width = 0.7,
	Float = 0.34,
	Arms = { 74, 66, 10, 104 },
	Head = 3,
	Look = { -2, 0, 0 },
	Face = "Grin",
})

local RISES = {
	Root = { -8, -10, 0, 0, 0, 0 },
	Waist = { -6, 0, 0 },
	Look = { 8, 0, 0 },
	LeftArm = { 62, 0, -26, 100 },
	RightArm = { 50, 0, 26, 104 },
	LeftLeg = { 84, 0, -4, -112, -10 },
	RightLeg = { 58, 0, 4, -104, -20 },
}
local Jump = clip(18, {
	{ 0, with(RISES, { LeftLeg = { 40, 0, -4, -50, -20 }, RightLeg = { -6, 0, 4, -20, -40 } }) },
	{ 7, RISES, "Out" },
	{ 18, with(RISES, { LeftLeg = { 74, 0, -6, -104, -10 } }), "InOut" },
}, { Face = "Grin" })
local FALLS = {
	Root = { -14, -8, 0, 0, 0, 0 },
	Waist = { 0, 0, 0 },
	Look = { -12, 0, 0 },
	LeftArm = { 44, 0, -58, 70 },
	RightArm = { 44, 0, 58, 70 },
	LeftLeg = { 48, 0, -8, -66, -10 },
	RightLeg = { 14, 0, 8, -60, -20 },
}
local Fall = clip(36, {
	{ 0, FALLS },
	{ 18, with(FALLS, { LeftArm = { 52, 0, -70, 60 }, RightArm = { 52, 0, 70, 60 } }), "InOut" },
	{ 36, FALLS, "InOut" },
}, { Looped = true, Face = "Calm" })

-- The second jump: she steps on nothing, once round, and a clap above her head sends her up. Both sisters do it like this.
local STEPS = {
	Root = { 4, 0, 0, 0, -0.25, 0 },
	Waist = { -8, 0, 0 },
	Look = { 14, 0, 0 },
	LeftArm = { -30, 0, -70, 20 },
	RightArm = { -30, 0, 70, 20 },
	LeftLeg = { 96, 0, -6, -120, -10 },
	RightLeg = { 88, 0, 6, -124, -10 },
}
local CLAPS_ABOVE = {
	Root = { 8, 0, 0, 0, 0.3, 0 },
	Waist = { 8, 0, 0 },
	Look = { 24, 0, 0 },
	LeftArm = { 174, 0, 10, 14 },
	RightArm = { 174, 0, -10, 14 },
	LeftLeg = { -12, 0, -4, -14, -46 },
	RightLeg = { -20, 0, 4, -20, -46 },
}
local DoubleJump = clip(28, {
	{ 0, STEPS },
	{ 5, CLAPS_ABOVE, "In" },
	{ 12, with(CLAPS_ABOVE, { Spin = { 180 } }), "Out" },
	{ 28, with(FALLS, { Spin = { 180 } }), "InOut" },
}, { Face = "Grin" })

local DUCKS = {
	Root = { -44, -20, 0, 0, -0.86, -0.4 },
	Waist = { -10, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.46, 3.1, -2.1, -0.9, -0.7, 0.1 },
	RightHand = { 0.5, 3.0, -1.6, 0.9, -0.7, 0.2 },
	LeftWrist = { 24, 0, 0 },
	RightWrist = { 24, 0, 0 },
	LeftFoot = { -0.45, -1.1, 0.2, 10, 0 },
	RightFoot = { 0.5, 1.7, 0.2, -66, -6 },
}
local DashFront = clip(20, {
	{ 0, READY },
	{ 3, DUCKS, "Out" },
	{ 20, with(DUCKS, { Root = { -40, -26, 0, 0, -0.8, -0.5 } }), "InOut" },
}, { Face = "Fierce" })
-- Out of the crouch with the shoulder and a short straight one.
local BUMPS = {
	Root = { -22, 40, 0, 0, -0.5, -0.8 },
	Waist = { -4, 26, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.1, 4.0, -2.8, 1, -0.3, 0.2 },
	LeftHand = { -0.7, 3.9, -0.5, -1, -0.6, 0.2 },
	RightWrist = { 74, 0, 0 },
	LeftWrist = { 24, 0, 0 },
	LeftFoot = { -0.5, -1.4, 0, 0, 10 },
	RightFoot = { 0.5, 1.3, 0, -56, -16 },
}
local DashStrike = clip(18, {
	{ 0, BUMPS },
	{ 4, with(BUMPS, { Root = { -24, 48, 0, 0, -0.52, -0.95 } }), "Out" },
	{ 18, READY, "InOut" },
}, { Contact = 0, Face = "Fierce" })
local HOPS_BACK = {
	Root = { 12, -24, 0, 0, -0.3, 0.42 },
	Waist = { -16, -6, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.5, 4.1, -1.5, -0.9, -0.7, 0.1 },
	RightHand = { 0.5, 4.0, -1.1, 0.9, -0.7, 0.2 },
	LeftWrist = { 24, 0, 0 },
	RightWrist = { 24, 0, 0 },
	LeftFoot = { -0.45, -1.5, 0.3, 26, 4 },
	RightFoot = { 0.55, 0.1, 0.1, -40, -20 },
}
local DashBack = clip(16, {
	{ 0, READY },
	{ 3, HOPS_BACK, "Out" },
	{ 11, with(HOPS_BACK, { Root = { 4, -24, 0, 0, -0.4, 0.2 } }), "InOut" },
	{ 16, READY, "InOut" },
}, { Face = "Calm" })
-- Bobs under something, to that side.
local BOBS = {
	Root = { -26, 0, 24, -0.4, -0.86, 0 },
	Waist = { -8, 0, 8 },
	Look = { 0, 0, 6 },
	LeftHand = { -0.7, 3.2, -1.3, -0.9, -0.7, 0.1 },
	RightHand = { 0.2, 3.2, -1.3, 0.9, -0.7, 0.2 },
	LeftWrist = { 24, 0, 0 },
	RightWrist = { 24, 0, 0 },
	LeftFoot = { -1.3, -0.2, 0, 0, 24 },
	RightFoot = { 0.8, 0.3, 0.3, -46, -8 },
}
local function bob(side)
	return clip(18, {
		{ 0, READY },
		{ 4, side, "Out" },
		{ 12, with(side, { Root = { -14, 0, -side.Root[3] * 0.4, side.Root[4], -0.5, 0 } }), "InOut" },
		{ 18, READY, "InOut" },
	}, { Face = "Calm" })
end

-- Both arms up like two walls, chin behind them.
local SHELL = {
	Root = { -16, -8, 0, 0, -0.46, 0.05 },
	Waist = { -12, 0, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -0.32, 4.6, -1.12, -0.7, -1, -0.2 },
	RightHand = { 0.32, 4.6, -1.0, 0.7, -1, -0.2 },
	LeftWrist = { 14, 0, 0 },
	RightWrist = { 14, 0, 0 },
	LeftFoot = { -0.6, -0.7, 0, 0, 10 },
	RightFoot = { 0.66, 0.8, 0, -28, -24 },
}
local Block = clip(48, {
	{ 0, SHELL },
	{ 24, with(SHELL, { Root = { -17, -8, 0, 0, -0.52, 0.03 } }), "InOut" },
	{ 48, SHELL, "InOut" },
}, { Looped = true, Face = "Fierce" })
local BlockHit = clip(14, {
	{ 0, with(SHELL, { Root = { 2, -8, 0, 0, -0.54, 0.42 }, Waist = { -18, 0, 0 } }) },
	{ 14, SHELL, "Out" },
}, { Face = "Shut" })
-- She slaps it out of the air, and it sounds like a clap.
local SLAPS = with(READY, {
	Root = { -16, 34, 0, 0, -0.4, -0.3 },
	Waist = { -2, 22, 0 },
	RightHand = { -0.7, 4.5, -2.1, 1, -0.2, 0.3 },
	RightWrist = { 40, 0, 0 },
	LeftHand = { -0.8, 3.8, -0.6, -1, -0.5, 0.2 },
})
local Parry = clip(26, {
	{ 0, SHELL },
	{ 4, SLAPS, "In" },
	{ 10, with(SLAPS, { RightHand = { -1.2, 4.3, -1.7, 1, -0.2, 0.3 } }), "Out" },
	{ 26, READY, "InOut" },
}, { Contact = 4, Face = "Grin" })

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	Jump = Jump,
	Fall = Fall,
	DoubleJump = DoubleJump,
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashBack = DashBack,
	DashSide = bob(BOBS),
	DashSideRight = bob(Posture.mirror(BOBS)),
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
}
