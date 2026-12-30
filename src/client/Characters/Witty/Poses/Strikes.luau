--!nonstrict
-- The M1 string: the knight does the work. Contact frames are the shared ones (Config.Fight.M1).

local CARRY = require("./Carry")
local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- One: he pushes the horse's head at them, as you'd offer a microphone.
local LOADS = with(CARRY, {
	Root = { 4, 30, 0, 0, -0.22, 0.25 },
	Waist = { 2, 24, 0 },
	LeftHand = { -1.55, 3.1, 0.35, -1, 0, 0.9 },
	LeftWrist = { -40, 0, 0 },
	RightArm = { 38, 0, 40, 24 },
	LeftFoot = { -0.65, 0.75, 0, -22, 14 },
	RightFoot = { 0.65, -0.55, 0, 0, -6 },
})
local BUTTS = {
	Root = { -12, -32, 0, 0, -0.34, -0.75 },
	Waist = { -8, -22, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.2, 3.9, -4.4, -1, -0.4, 0.1 },
	LeftWrist = { -66, 0, 0 },
	RightArm = { -44, 0, 44, 30 },
	LeftFoot = { -0.6, -1.35, 0, 0, 8 },
	RightFoot = { 0.62, 1.1, 0, -46, -12 },
}
local M1_1 = clip(24, {
	{ 0, CARRY },
	{ 6, LOADS, "Out" },
	{ 11, BUTTS, "In" },
	{ 15, with(BUTTS, { Root = { -13, -36, 0, 0, -0.36, -0.85 } }), "Out" },
	{ 24, CARRY, "InOut" },
}, { Contact = 11, Face = "Grin" })

-- Two: a moon boot. He keeps the knight well out of it.
local KNEE_UP = with(CARRY, {
	Root = { 8, 18, 0, 0, 0.05, 0.2 },
	RightLeg = { 88, 0, 8, -96, 0 },
	RightArm = { 20, 0, 60, 24 },
	LeftHand = { -1.7, 3.6, -0.3, -1, -0.4, 0.6 },
	LeftFoot = { -0.4, 0.2, 0, 0, 10 },
})
local BOOTS = with(KNEE_UP, {
	Root = { 30, 12, 0, 0, -0.05, -0.45 },
	Waist = { -12, -8, 0 },
	RightLeg = { 112, 0, 4, -2, 34 },
	RightArm = { -10, 0, 86, 14 },
	LeftHand = { -1.9, 3.9, 0.1, -1, -0.4, 0.6 },
	LeftFoot = { -0.4, 0.1, 0, -24, 14 },
})
local M1_2 = clip(24, {
	{ 0, CARRY },
	{ 6, KNEE_UP, "Out" },
	{ 11, BOOTS, "In" },
	{ 15, with(BOOTS, { Root = { 33, 12, 0, 0, -0.05, -0.55 } }), "Out" },
	{ 24, CARRY, "InOut" },
}, { Contact = 11, Face = "Shock" })

-- Three: the horse from the other side, round the front of him in one swing.
local CROSSES = with(CARRY, {
	Root = { 2, -44, 0, 0, -0.3, 0.2 },
	Waist = { 0, -40, 0 },
	Look = { 0, 20, 0 },
	LeftHand = { 0.95, 3.1, -1.25, -0.8, -0.6, 0.2 },
	LeftWrist = { -30, 40, 0 },
	RightArm = { -30, 0, 60, 30 },
	LeftFoot = { -0.6, -0.7, 0, 0, 0 },
	RightFoot = { 0.7, 0.7, 0, -20, -20 },
})
local SWINGS = {
	Root = { -10, 6, 0, 0, -0.34, -0.7 },
	Waist = { -6, 2, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.1, 3.9, -4.4, -1, -0.3, 0.1 },
	LeftWrist = { -66, 0, 0 },
	RightArm = { -30, 0, 70, 40 },
	LeftFoot = { -0.7, 0.9, 0, -30, 20 },
	RightFoot = { 0.55, -1.15, 0, 0, -4 },
}
local FOLLOWS = with(SWINGS, {
	Root = { -8, 40, 0, 0, -0.34, -0.75 },
	Waist = { -4, 34, 0 },
	LeftHand = { -3.6, 4.1, -1.4, -1, -0.3, 0.3 },
	LeftWrist = { -60, 0, 0 },
})
local M1_3 = clip(27, {
	{ 0, CARRY },
	{ 7, CROSSES, "Out" },
	{ 12, SWINGS, "In" },
	{ 17, FOLLOWS, "Out" },
	{ 27, CARRY, "InOut" },
}, { Contact = 12, Face = "Grin" })

-- Four: both hands, from the hip. The knight comes back by itself, and he is delighted every time.
local FROM_HIP = {
	Root = { -6, -56, 0, 0, -0.62, 0.3 },
	Waist = { -10, -36, 0 },
	Look = { 4, 20, 0 },
	LeftHand = { 0.75, 2.1, 0.1, -0.7, -0.4, -0.4 },
	LeftWrist = { -20, 0, 0 },
	RightHand = { 1.7, 2.1, 0.75, 1, 0, 0.6 },
	LeftFoot = { -0.65, -0.95, 0, 0, -8 },
	RightFoot = { 0.75, 0.95, 0, 0, -46 },
}
local THROWS = {
	Root = { -20, 22, 0, 0, -0.4, -0.7 },
	Waist = { -12, 18, 0 },
	Look = { 10, 0, 0 },
	LeftHand = { -0.75, 4.1, -2.8, -1, -0.3, 0 },
	LeftWrist = { -60, 0, 0 },
	RightHand = { 0.7, 4.1, -2.8, 1, -0.3, 0 },
	LeftFoot = { -0.65, 0.5, 0, 0, 16 },
	RightFoot = { 0.7, -1.2, 0, 0, -4 },
}
local WAITS = with(CARRY, {
	Root = { 2, 0, 0, 0, -0.1, 0 },
	LeftHand = { -1.0, 4.4, -1.8, -1, -0.4, 0.2 },
	RightHand = { 1.0, 4.4, -1.8, 1, -0.4, 0.2 },
	Look = { 14, 0, 0 },
})
local M1_4 = clip(43, {
	{ 0, CARRY },
	{ 8, FROM_HIP, "Out" },
	{ 11, with(FROM_HIP, { Root = { -6, -64, 0, 0, -0.68, 0.35 } }), "Out" },
	{ 15, THROWS, "In" },
	{ 21, with(THROWS, { Root = { -24, 26, 0, 0, -0.42, -0.8 } }), "Out" },
	{ 29, WAITS, "InOut" },
	{ 34, with(WAITS, { Root = { 10, 0, 0, 0, -0.2, 0.3 }, LeftHand = { -0.9, 4.1, -1.3, -1, -0.4, 0.2 } }), "Out" },
	{ 43, CARRY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Shut" }, { 14, "Shout" }, { 24, "Grin" } } })

-- Up: a green ring takes both of them off the floor, the knight first.
local SQUATS = with(CARRY, {
	Root = { -16, 10, 0, 0, -1.0, 0 },
	Waist = { -14, 0, 0 },
	LeftHand = { -0.5, 1.5, -1.5, -1, 0, 0.4 },
	RightArm = { -46, 0, 34, 20 },
	LeftFoot = { -0.72, -0.2, 0, 0, 16 },
	RightFoot = { 0.72, 0.3, 0, -22, -16 },
})
local RISES = {
	Root = { 8, -20, 0, 0, 0.85, -0.3 },
	Waist = { 12, -10, 0 },
	Look = { 24, 0, 0 },
	LeftHand = { -0.45, 7.1, -1.5, -1, -0.2, 0.1 },
	LeftWrist = { -30, 0, 0 },
	RightArm = { -14, 0, 62, 16 },
	LeftLeg = { 40, 0, -6, -70, -20 },
	RightLeg = { -6, 0, 8, -26, -36 },
}
local Uppercut = clip(43, {
	{ 0, CARRY },
	{ 9, SQUATS, "Out" },
	{ 15, RISES, "In" },
	{ 25, with(RISES, { Root = { 12, -30, 0, 0, 1.15, -0.2 } }), "Out" },
	{ 43, CARRY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Shut" }, { 13, "Grin" } } })

-- Down: he sits on them. Knees up, arms up, both boots off the ground.
local TUCKS = {
	Root = { -10, 0, 0, 0, 0.9, 0 },
	Waist = { -20, 0, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -1.1, 6.6, -0.5, -1, 0, 0.2 },
	RightHand = { 1.1, 6.6, -0.5, 1, 0, 0.2 },
	LeftWrist = { -60, 0, 0 },
	LeftLeg = { 112, 0, -12, -104, 0 },
	RightLeg = { 112, 0, 12, -104, 0 },
}
local SITS = {
	Root = { 16, 0, 0, 0, -1.55, 0 },
	Waist = { -10, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.9, 4.6, -0.4, -1, 0, 0.2 },
	RightHand = { 1.9, 4.6, -0.4, 1, 0, 0.2 },
	LeftWrist = { -80, 0, 0 },
	LeftLeg = { 88, 0, -20, 0, 14 },
	RightLeg = { 88, 0, 20, 0, 14 },
}
local Downslam = clip(43, {
	{ 0, CARRY },
	{ 9, TUCKS, "Out" },
	{ 15, SITS, "In" },
	{ 18, with(SITS, { Root = { 12, 0, 0, 0, -1.7, 0 }, Waist = { -18, 0, 0 } }), "Out" },
	{ 24, SITS, "Out" },
	{ 43, CARRY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Shock" }, { 17, "Grin" } } })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = Uppercut,
	M1_Downslam = Downslam,
}
