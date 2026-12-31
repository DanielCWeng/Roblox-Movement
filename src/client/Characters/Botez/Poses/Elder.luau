--!nonstrict
-- Big Sis standing, walking, in the air, dashing, blocking: nothing in a hurry, nothing wasted.

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready").Elder

local clip, with = Clip.new, Posture.with

-- Shifts her weight; turns the card over once, looks at it, looks at you.
local SETTLES = with(READY, {
	Root = { 4, -36, 2, 0.06, -0.1, 0.16 },
	RightHand = { 1.0, 3.92, -1.14, 0.6, -0.8, 0.2 },
})
local LOOKS_AT_IT = with(READY, { Look = { -10, -22, 0 }, RightHand = { 0.8, 4.2, -1.2, 0.6, -0.8, 0.2 } })
local Idle = clip(264, {
	{ 0, READY },
	{ 54, SETTLES, "InOut" },
	{ 108, READY, "InOut" },
	{ 128, LOOKS_AT_IT, "InOut" },
	{ 136, with(LOOKS_AT_IT, { RightWrist = { 50, 180, 0 } }), "InOut" },
	{ 164, with(LOOKS_AT_IT, { RightWrist = { 50, 180, 0 } }), "InOut" },
	{ 172, with(LOOKS_AT_IT, { RightWrist = { 50, 0, 0 } }), "InOut" },
	{ 196, READY, "InOut" },
	{ 230, SETTLES, "InOut" },
	{ 264, READY, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 168, "Smug" }, { 222, "Calm" } } })

-- Long, slow, one foot in front of the other; one hand stays at the pocket.
local Walk = Gait.new({
	Stride = 9.4,
	Reach = 1.12,
	Lift = 0.36,
	Lean = 1,
	Height = -0.06,
	Bounce = 0.06,
	Twist = 9,
	Sway = 4,
	Width = 0.36,
	Arms = { 24, 28, 9, 18 },
	Head = 1,
})
-- She runs as if it had been her idea: upright, the jacket flying.
local Sprint = Gait.new({
	Stride = 16,
	Reach = 1.56,
	Lift = 1.1,
	Lean = 15,
	Height = -0.16,
	Bounce = 0.13,
	Twist = 13,
	Sway = 2,
	Width = 0.5,
	Float = 0.36,
	Arms = { 48, 60, 12, 60 },
	Head = 1,
	Look = { 0, 0, 0 },
	Face = "Calm",
})

local RISES = {
	Root = { 2, -24, 0, 0, 0, 0 },
	Waist = { 4, -6, 0 },
	Look = { 10, 0, 0 },
	LeftArm = { -24, 0, -36, 20 },
	RightArm = { 70, 0, 20, 60 },
	LeftLeg = { 62, 0, -2, -86, -20 },
	RightLeg = { -10, 0, 4, -10, -46 },
}
local Jump = clip(20, {
	{ 0, with(RISES, { LeftLeg = { 40, 0, -2, -50, -20 } }) },
	{ 8, RISES, "Out" },
	{ 20, with(RISES, { LeftLeg = { 54, 0, -2, -70, -20 } }), "InOut" },
}, { Face = "Calm" })
local FALLS = {
	Root = { 0, -24, 0, 0, 0, 0 },
	Waist = { 2, -4, 0 },
	Look = { -14, 0, 0 },
	LeftArm = { 10, 0, -64, 20 },
	RightArm = { 40, 0, 52, 30 },
	LeftLeg = { 30, 0, -4, -40, -20 },
	RightLeg = { -14, 0, 6, -30, -40 },
}
local Fall = clip(48, {
	{ 0, FALLS },
	{ 24, with(FALLS, { LeftArm = { 6, 0, -74, 16 } }), "InOut" },
	{ 48, FALLS, "InOut" },
}, { Looped = true, Face = "Calm" })

-- One long step without bending her knees much. She doesn't lunge, she is simply nearer.
local GLIDES = {
	Root = { -14, -44, 0, 0, -0.4, -0.35 },
	Waist = { 6, -10, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.1, 3.0, -1.0, -1, -0.2, 0.4 },
	RightHand = { 1.5, 3.1, 0.7, 1, 0, 0.5 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 20, 0, 0 },
	LeftFoot = { -0.3, -1.7, 0.08, 14, 8 },
	RightFoot = { 0.4, 1.5, 0.1, -58, -30 },
}
local DashFront = clip(20, {
	{ 0, READY },
	{ 4, GLIDES, "Out" },
	{ 20, with(GLIDES, { Root = { -17, -44, 0, 0, -0.46, -0.45 } }), "InOut" },
}, { Face = "Calm" })
-- The foot arrives first.
local TREADS = {
	Root = { 16, -72, 0, 0, -0.14, -0.3 },
	Waist = { -8, 20, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.9, 3.7, -0.9, -1, -0.4, 0.2 },
	RightHand = { 1.2, 3.4, 0.4, 1, -0.2, 0.4 },
	LeftLeg = { 88, 0, -12, -8, 10 },
	RightFoot = { 0.3, 0.6, 0, -6, -50 },
}
local DashStrike = clip(18, {
	{ 0, TREADS },
	{ 4, with(TREADS, { Root = { 18, -76, 0, 0, -0.14, -0.55 } }), "Out" },
	{ 18, READY, "InOut" },
}, { Contact = 0, Face = "Fierce" })
local LEANS_AWAY = {
	Root = { 20, -34, 0, 0, -0.2, 0.5 },
	Waist = { 6, -6, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -1.4, 3.1, -0.4, -1, 0, 0.4 },
	RightHand = { 1.1, 4.1, -0.8, 0.8, -0.6, 0.2 },
	LeftFoot = { -0.3, -1.6, 0.14, 20, 10 },
	RightFoot = { 0.5, 0.5, 0, -10, -44 },
}
local DashBack = clip(16, {
	{ 0, READY },
	{ 4, LEANS_AWAY, "Out" },
	{ 11, with(LEANS_AWAY, { Root = { 12, -34, 0, 0, -0.2, 0.3 } }), "InOut" },
	{ 16, READY, "InOut" },
}, { Face = "Smug" })
-- A turn on one heel, the hair behind her.
local PASSES = {
	Root = { 2, 0, 14, -0.2, -0.24, 0 },
	Waist = { 0, 0, -6 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.5, 3.4, -0.3, -1, 0, 0.3 },
	RightHand = { 1.3, 3.5, 0.2, 1, 0, 0.3 },
	LeftFoot = { -1.0, -0.1, 0, 0, 20 },
	RightFoot = { 0.5, 0.2, 0.5, -44, -10 },
}
local function pass(side, round: number)
	return clip(18, {
		{ 0, READY },
		{ 3, side, "Out" },
		{ 13, with(side, { Root = { 0, 0, side.Root[3] * 0.3, 0, -0.16, 0 }, Spin = { round } }), "InOut" },
		{ 18, READY, "InOut" },
	}, { Face = "Calm" })
end

-- One forearm up, the other behind her back. She is a little bored by it.
local BARS = {
	Root = { 6, -44, 0, 0, -0.2, 0.2 },
	Waist = { -4, -4, 0 },
	Look = { -2, 0, -4 },
	LeftHand = { 0.05, 4.5, -1.6, -1, -0.7, 0 },
	RightHand = { 0.7, 2.9, 0.75, 1, 0, 0.6 },
	LeftWrist = { 10, 0, 30 },
	LeftFoot = { -0.4, -0.9, 0, 0, 12 },
	RightFoot = { 0.56, 0.8, 0, 0, -44 },
}
local Block = clip(60, {
	{ 0, BARS },
	{ 30, with(BARS, { Root = { 5, -44, 0, 0, -0.24, 0.18 } }), "InOut" },
	{ 60, BARS, "InOut" },
}, { Looped = true, Face = "Calm" })
local BlockHit = clip(14, {
	{ 0, with(BARS, { Root = { 18, -44, 0, 0, -0.3, 0.55 }, LeftHand = { 0, 4.5, -1.2, -1, -0.7, 0 } }) },
	{ 14, BARS, "Out" },
}, { Face = "Fierce" })
local WAVES_OFF = with(READY, {
	Root = { 0, -10, 0, 0, -0.16, -0.1 },
	LeftHand = { -1.7, 4.6, -1.5, -1, -0.2, 0.3 },
	LeftWrist = { -30, 0, 0 },
	RightHand = { 0.9, 2.9, 0.5, 1, 0, 0.5 },
})
local Parry = clip(26, {
	{ 0, BARS },
	{ 4, WAVES_OFF, "In" },
	{ 12, with(WAVES_OFF, { LeftHand = { -2.0, 4.0, -1.0, -1, -0.2, 0.3 } }), "Out" },
	{ 26, READY, "InOut" },
}, { Contact = 4, Face = "Smug" })

return {
	["Idle:Elder"] = Idle,
	["Walk:Elder"] = Walk,
	["Sprint:Elder"] = Sprint,
	["Jump:Elder"] = Jump,
	["Fall:Elder"] = Fall,
	["DashFront:Elder"] = DashFront,
	["DashStrike:Elder"] = DashStrike,
	["DashBack:Elder"] = DashBack,
	["DashSide:Elder"] = pass(PASSES, 360),
	["DashSideRight:Elder"] = pass(Posture.mirror(PASSES), -360),
	["Block:Elder"] = Block,
	["BlockHit:Elder"] = BlockHit,
	["Parry:Elder"] = Parry,
}
