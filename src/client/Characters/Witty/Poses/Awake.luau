--!nonstrict
-- Orders to a king: Knight Visitor acts out what he wants, and his large friend does it. Frames as in the moves.

local CARRY = require("./Carry")
local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local turned = require("./turned")

local clip, with = Clip.new, Posture.with

-- Stomp: he makes himself tall, takes a run-up on the spot, and stamps where the king is about to.
local TALL = with(CARRY, {
	Root = { 14, 0, 0, 0, 0.2, 0 },
	Waist = { 12, 0, 0 },
	Look = { 10, 0, 0 },
	LeftHand = { -1.6, 6.5, 0.1, -1, 0, 0.3 },
	LeftWrist = { -80, 0, 0 },
	RightArm = { 6, 0, 152, 0 },
	RightLeg = { 96, 0, 10, -92, 0 },
	LeftFoot = { -0.35, 0, 0, 0, 6 },
})
local STAMPS = {
	Root = { -18, 0, 0, 0, -0.75, -0.2 },
	Waist = { -20, 0, 0 },
	Look = { 10, 0, 0 },
	LeftHand = { -1.6, 2.2, -1.1, -1, 0.2, 0.3 },
	LeftWrist = { -30, 0, 0 },
	RightHand = { 1.6, 2.1, -1.1, 1, 0.2, 0.3 },
	LeftFoot = { -0.8, 0.6, 0, 0, 20 },
	RightFoot = { 0.8, -0.7, 0, 0, -14 },
}
local BigStomp = clip(38, {
	{ 0, CARRY },
	{ 8, with(TALL, { Root = { 6, 0, 0, 0, 0, 0 } }), "Out" },
	{ 21, TALL, "InOut" },
	{ 26, STAMPS, "In" },
	{ 31, with(STAMPS, { Root = { -20, 0, 0, 0, -0.85, -0.2 } }), "Out" },
	{ 38, CARRY, "InOut" },
}, { Contact = 26, Faces = { { 0, "Grin" }, { 24, "Shout" }, { 32, "Grin" } } })

-- Sweep: hat off, and round with it at knee height. The knight is the hat.
local HAT_OFF = with(CARRY, {
	Root = { 4, -10, 0, 0, 0, 0 },
	LeftHand = { -0.6, 6.4, -0.5, -1, 0, 0.3 },
	LeftWrist = { -70, 0, 0 },
	RightArm = { 0, 0, 30, 20 },
	Look = { 14, 0, 0 },
})
local WINDS = with(CARRY, {
	Root = { -14, 64, 0, 0, -0.6, 0 },
	Waist = { -14, 40, 0 },
	Look = { 0, -30, 0 },
	LeftHand = { -2.5, 2.4, 1.0, -1, 0, 0.6 },
	LeftWrist = { -60, 0, 0 },
	RightArm = { 50, 0, 40, 30 },
	LeftFoot = { -0.9, 0.7, 0, 0, 40 },
	RightFoot = { 0.9, -0.6, 0, 0, 6 },
})
local ROUND = {
	Root = { -20, -60, 0, 0, -0.75, -0.2 },
	Waist = { -16, -44, 0 },
	Look = { 4, 30, 0 },
	LeftHand = { 1.0, 2.0, -2.5, -0.6, -0.2, -0.3 },
	LeftWrist = { -70, 0, 0 },
	RightArm = { -50, 0, 60, 20 },
	LeftFoot = { -0.9, -0.5, 0, 0, -10 },
	RightFoot = { 0.9, 0.9, 0, -20, -50 },
}
local BigSweep = clip(50, {
	{ 0, CARRY },
	{ 10, HAT_OFF, "Out" },
	{ 14, HAT_OFF },
	{ 26, WINDS, "InOut" },
	{ 30, with(WINDS, { Root = { -14, 72, 0, 0, -0.65, 0 } }), "Out" },
	{ 38, ROUND, "InOut" },
	{ 42, with(ROUND, { Root = { -20, -70, 0, 0, -0.78, -0.2 } }), "Out" },
	{ 50, CARRY, "InOut" },
}, { Contact = 31, Face = "Grin" })

-- Throw Me: arms up like a small child, then the whole of him is the projectile.
local UP_PLEASE = with(CARRY, {
	Root = { 12, 0, 0, 0, 0.1, 0 },
	Look = { 34, 0, 0 },
	LeftHand = { -1.15, 6.7, -0.4, -1, 0, 0.1 },
	LeftWrist = { -80, 0, 0 },
	RightHand = { 1.15, 6.7, -0.4, 1, 0, 0.1 },
	LeftFoot = { -0.5, 0.1, 0.1, -50, 10 },
	RightFoot = { 0.5, 0.1, 0.1, -50, -10 },
})
local BALLED = {
	Root = { -20, 0, 0, 0, 0, 0 },
	Waist = { -34, 0, 0 },
	Look = { 10, 0, 0 },
	LeftHand = { -0.7, 2.7, -1.5, -1, 0, 0 },
	RightHand = { 0.7, 2.7, -1.5, 1, 0, 0 },
	LeftLeg = { 104, 0, -6, -110, 0 },
	RightLeg = { 104, 0, 6, -110, 0 },
}
local FLIES = {
	Root = { -84, 0, 0, 0, 0.2, 0 },
	Waist = { 14, 0, 0 },
	Look = { 48, 0, 0 },
	LeftArm = { 20, 0, -104, 0 },
	RightArm = { 20, 0, 104, 0 },
	LeftLeg = { -8, 0, -20, -10, -40 },
	RightLeg = { -8, 0, 20, -10, -40 },
}
local THRILLED = with(CARRY, {
	Root = { 12, 0, 0, 0, 0.35, 0 },
	Waist = { 12, 0, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { -1.7, 6.3, -0.4, -1, 0, 0.2 },
	LeftWrist = { -70, 0, 0 },
	RightArm = { 10, 0, 146, 0 },
	LeftLeg = { 30, 0, -16, -66, 0 },
	RightLeg = { 10, 0, 16, -60, -20 },
})
local Catch = clip(62, {
	{ 0, CARRY },
	{ 6, UP_PLEASE, "Out" },
	{ 10, UP_PLEASE },
	{ 14, BALLED, "Out" },
	{ 22, with(BALLED, { Root = { 20, 0, 0, 0, 0, 0 } }), "InOut" },
	{ 25, FLIES, "In" },
	{ 32, with(FLIES, { Root = { -84, 0, 14, 0, 0.2, 0 } }), "InOut" },
	{ 40, with(FLIES, { Root = { -84, 0, -14, 0, 0.2, 0 } }), "InOut" },
	{ 48, with(FLIES, { Root = { -70, 0, 0, 0, 0, 0 } }), "InOut" },
	{ 53, THRILLED, "Out" },
	{ 62, CARRY, "In" },
}, { Contact = 25, Faces = { { 0, "Grin" }, { 22, "Shout" }, { 50, "Grin" } } })

-- Castling: heels together, half a turn like a figure on a music box, and he is somewhere else.
local HEELS = with(CARRY, {
	Root = { 0, 0, 0, 0, 0.12, 0 },
	Waist = { 6, 0, 0 },
	RightHand = { 0.85, 5.3, -0.95, 1, 0.1, 0 },
	LeftFoot = { -0.28, 0, 0, -20, 20 },
	RightFoot = { 0.28, 0, 0, -20, -20 },
})
local Castling = turned(
	clip(17, {
		{ 0, CARRY },
		{ 3, HEELS, "Out" },
		{ 6, with(HEELS, { Root = { 0, 0, 0, 0, 0.3, 0 } }), "In" },
		{ 8, with(HEELS, { Root = { 0, 0, 0, 0, 0.3, 0 } }), "Linear" },
		{ 11, HEELS, "Out" },
		{ 17, CARRY, "InOut" },
	}, { Contact = 8, Face = "Grin" }),
	{ 0, 0, 120, 240, 360, 360 }
)

return { BigStomp = BigStomp, BigSweep = BigSweep, Catch = Catch, Castling = Castling }
