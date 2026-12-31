--!nonstrict
-- Gotham standing, running, dashing, blocking, and his string. docs/v3/characters/gotham.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local PADS = require("./Pads")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local BOUNCE_UP = with(PADS, {
	Root = { -2, -16, 0, 0, -0.14, 0 },
	LeftHand = { -0.94, 3.92, -1.38, -1, -0.5, 0.1 },
	RightHand = { 1.02, 3.78, -1.0, 1, -0.5, 0.1 },
	LeftFoot = { -0.72, -0.55, 0, -14, 10 },
	RightFoot = { 0.8, 0.6, 0, -28, -26 },
})
local BOUNCE_DOWN = with(PADS, { Root = { -5, -16, 0, 0, -0.38, 0 }, Waist = { 0, -4, 0 } })
-- The lesson, held in front of him; then his head goes from side to side.
local READS = with(PADS, {
	Root = { 0, -10, 0, 0, -0.16, 0 },
	Waist = { -4, 0, 0 },
	Look = { -20, 4, 0 },
	LeftHand = { -0.34, 3.45, -1.25, -1, -0.5, 0.1 },
	RightHand = { 0.4, 3.4, -1.2, 1, -0.5, 0.1 },
})

local idle = { { 0, PADS, "Spline" } }
for beat = 0, 7 do
	local at = beat * 30
	table.insert(
		idle,
		{ at + 10, if beat % 2 == 0 then BOUNCE_UP else with(BOUNCE_UP, { Waist = { 4, 4, 2 } }), "InOut" }
	)
	table.insert(
		idle,
		{ at + 26, if beat % 2 == 0 then BOUNCE_DOWN else with(BOUNCE_DOWN, { Waist = { 0, 4, -2 } }), "InOut" }
	)
end
for _, key in
	{
		{ 262, READS, "InOut" },
		{ 280, with(READS, { Look = { -20, 22, 0 } }), "InOut" },
		{ 294, with(READS, { Look = { -20, -20, 0 } }), "InOut" },
		{ 308, with(READS, { Look = { -20, 18, 0 } }), "InOut" },
		{ 322, with(READS, { Look = { -16, 0, 0 } }), "InOut" },
		{ 346, PADS, "InOut" },
	}
do
	table.insert(idle, key)
end
local Idle = clip(360, idle, { Looped = true, Faces = { { 0, "Calm" }, { 264, "Hurt" }, { 330, "Calm" } } })

-- Chest first, elbows wide.
local Walk = Gait.new({
	Stride = 8.5,
	Reach = 0.95,
	Lift = 0.5,
	Lean = -3,
	Height = -0.1,
	Bounce = 0.11,
	Twist = 8,
	Sway = 5,
	Width = 1.35,
	Arms = { 30, 26, 24, 58 },
	Head = 2.5,
})
local Sprint = Gait.new({
	Stride = 15.5,
	Reach = 1.35,
	Lift = 1.2,
	Lean = 20,
	Height = -0.2,
	Bounce = 0.19,
	Twist = 17,
	Sway = 5,
	Width = 1.25,
	Float = 0.28,
	Arms = { 60, 56, 24, 98 },
	Head = 2,
	Look = { -2, 0, 0 },
	Face = "Shout",
})

-- A shoulder barge.
local BARGE = {
	Root = { -30, 58, 0, 0, -0.85, -0.5 },
	Waist = { -14, 12, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -0.45, 2.9, -0.9, -1, 0.1, 0.4 },
	RightHand = { 0.55, 2.7, -0.5, 1, 0.2, 0.4 },
	LeftFoot = { -0.5, 1.9, 0.2, -60, 0 },
	RightFoot = { 0.55, -0.9, 0.12, 0, 0 },
}
local DashFront = clip(20, {
	{ 0, PADS },
	{ 4, BARGE, "Out" },
	{ 20, with(BARGE, { Root = { -34, 66, 0, 0, -0.95, -0.7 }, LeftFoot = { -0.5, 1.6, 0.4, -60, 0 } }), "InOut" },
}, { Face = "Shout" })
local RAMS = {
	Root = { -20, 74, 6, 0, -0.75, -1 },
	Waist = { -8, 8, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.4, 2.7, -0.7, -1, 0.1, 0.4 },
	RightHand = { 0.35, 3.2, -1.5, 1, 0.2, 0.2 },
	LeftFoot = { -0.6, 1.5, 0, -52, 10 },
	RightFoot = { 0.6, -1.5, 0, 0, 0 },
}
local DashStrike = clip(18, {
	{ 0, RAMS },
	{ 4, with(RAMS, { Root = { -26, 84, 8, 0, -0.8, -1.25 } }), "Out" },
	{ 18, PADS, "InOut" },
}, { Contact = 0, Face = "Shout" })

-- "Wait, wait": skids backwards with both palms up.
local SKID = {
	Root = { 18, -4, 0, 0, -0.75, 0.5 },
	Waist = { -16, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.75, 4.35, -1.75, -1, -0.4, 0 },
	RightHand = { 0.75, 4.35, -1.75, 1, -0.4, 0 },
	LeftWrist = { 78, 0, 0 },
	RightWrist = { 78, 0, 0 },
	LeftFoot = { -0.65, -1.35, 0, 22, 6 },
	RightFoot = { 0.7, -0.95, 0, 18, -8 },
}
local DashBack = clip(16, {
	{ 0, PADS },
	{ 4, SKID, "Out" },
	{
		10,
		with(SKID, { LeftHand = { -0.95, 4.45, -1.7, -1, -0.4, 0 }, RightHand = { 0.6, 4.25, -1.8, 1, -0.4, 0 } }),
		"InOut",
	},
	{ 16, PADS, "InOut" },
}, { Face = "Shock" })

-- The lesson sheet, held up with both hands.
local SHEET_UP = {
	Root = { -8, 0, 0, 0, -0.46, 0.05 },
	Waist = { -4, 0, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -0.78, 4.35, -1.35, -1, -0.6, 0.1 },
	RightHand = { 0.78, 4.35, -1.35, 1, -0.6, 0.1 },
	LeftFoot = { -0.75, -0.6, 0, 0, 10 },
	RightFoot = { 0.82, 0.7, 0, -14, -30 },
}
local Block = clip(60, {
	{ 0, SHEET_UP, "Spline" },
	{ 30, with(SHEET_UP, { Root = { -9, 0, 0, 0, -0.5, 0.05 } }), "Spline" },
}, { Looped = true })
local BlockHit = clip(14, {
	{
		0,
		with(SHEET_UP, {
			Root = { 8, 0, 0, 0, -0.56, 0.35 },
			LeftHand = { -0.7, 4.3, -0.95, -1, -0.6, 0.1 },
			RightHand = { 0.7, 4.3, -0.95, 1, -0.6, 0.1 },
		}),
	},
	{ 14, SHEET_UP, "Out" },
}, { Face = "Hurt" })
-- Snaps it flat.
local Parry = clip(26, {
	{ 0, SHEET_UP },
	{
		3,
		with(SHEET_UP, {
			Root = { 4, 0, 0, 0, -0.4, -0.1 },
			Waist = { 8, 0, 0 },
			LeftHand = { -1.55, 4.2, -1.15, -1, -0.3, 0.3 },
			RightHand = { 1.55, 4.2, -1.15, 1, -0.3, 0.3 },
		}),
		"Out",
	},
	{
		12,
		with(SHEET_UP, {
			Root = { 5, 0, 0, 0, -0.38, -0.1 },
			Waist = { 9, 0, 0 },
			LeftHand = { -1.6, 4.1, -1.05, -1, -0.3, 0.3 },
			RightHand = { 1.6, 4.1, -1.05, 1, -0.3, 0.3 },
		}),
		"Out",
	},
	{ 26, PADS, "InOut" },
}, { Faces = { { 0, "Grin" }, { 20, "Calm" } } })

-- The string: jab, cross, a hook with the rolled sheet, and both hands off the chest (the shared push is that already).
local JAB = with(PADS, {
	Root = { -10, -48, 0, 0, -0.4, -0.42 },
	Waist = { -4, -20, 2 },
	LeftHand = { -0.05, 3.95, -2.65, -0.9, -0.5, 0.1 },
	RightHand = { 0.8, 3.7, -0.4 },
	LeftWrist = { 0, 0, 0 },
	LeftFoot = { -0.62, -1.35, 0, 0, 4 },
	RightFoot = { 0.72, 0.65, 0, -34, -26 },
})
local M1_1 = clip(24, {
	{ 0, PADS },
	{ 7, with(PADS, { Root = { -1, 6, 0, 0, -0.34, 0.22 }, LeftHand = { -1.05, 3.6, -0.3, -0.7, -0.4, 1 } }), "Out" },
	{ 11, JAB, "In" },
	{ 14, with(JAB, { LeftHand = { -0.04, 3.9, -2.72, -0.9, -0.5, 0.1 } }), "Out" },
	{ 24, with(PADS, { Root = { -7, -40, 0, 0, -0.36, -0.2 }, Waist = { -4, -10, 0 } }), "InOut" },
}, { Contact = 11 })

local SWAT = {
	Root = { -10, 56, -4, 0.05, -0.52, -0.4 },
	Waist = { -6, 36, -6 },
	Look = { -3, 0, 0 },
	RightHand = { -0.75, 4.0, -2.15, 1, 0.2, -0.2 },
	LeftHand = { -0.85, 3.5, -0.4 },
	LeftFoot = { -0.72, 0.6, 0, 0, 24 },
	RightFoot = { 0.7, -0.95, 0, -30, 34 },
}
local M1_3 = clip(27, {
	{ 0, with(PADS, { Root = { -8, 24, 0, 0, -0.4, -0.2 }, Waist = { -4, 10, 0 } }) },
	{
		8,
		with(PADS, {
			Root = { -2, -44, 4, 0.1, -0.5, 0.1 },
			Waist = { 4, -34, 6 },
			RightHand = { 1.9, 4.6, 0.35, 0.7, -0.5, 0.8 },
			LeftHand = { -0.55, 3.8, -1.2 },
		}),
		"Out",
	},
	{ 12, SWAT, "In" },
	{
		15,
		with(SWAT, { Root = { -10, 66, -5, 0.05, -0.52, -0.4 }, RightHand = { -1.05, 3.8, -1.75, 1, 0.2, -0.4 } }),
		"Out",
	},
	{ 27, PADS, "InOut" },
}, { Contact = 12, Faces = { { 8, "Shout" }, { 20, "Calm" } } })

local LEANS = {
	Root = { 4, -10, 0, 0, -0.05, 0 },
	Waist = { 10, -6, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -1.05, 2.75, -0.35, -1, 0, 0.4 },
	RightHand = { 0.95, 4.6, -1.7, 1, -0.4, 0.2 },
	LeftFoot = { -0.75, -0.1, 0, 0, 14 },
	RightFoot = { 0.75, 0.15, 0, 0, -14 },
}
-- Closes an invisible laptop, points at the camera, and then he sees the score.
local FACEPALM = {
	Root = { -10, 0, 0, 0, -0.1, 0 },
	Waist = { -18, 0, 0 },
	Look = { -26, 0, 0 },
	LeftHand = { -0.26, 3.85, -1.55, -1, -0.7, 0.1 },
	RightHand = { 0.26, 3.85, -1.55, 1, -0.7, 0.1 },
	LeftFoot = { -0.65, 0, 0, 0, 8 },
	RightFoot = { 0.65, 0.05, 0, 0, -8 },
}
local Win = clip(150, {
	{ 0, PADS },
	{
		14,
		with(FACEPALM, { Look = { -20, 0, 0 }, LeftHand = { -0.5, 3.9, -1.5 }, RightHand = { 0.5, 3.9, -1.5 } }),
		"InOut",
	},
	{
		24,
		with(FACEPALM, { Look = { -24, 0, 0 }, LeftHand = { -0.5, 2.9, -1.6 }, RightHand = { 0.5, 2.9, -1.6 } }),
		"In",
	},
	{ 46, with(LEANS, { RightHand = { 0.35, 4.5, -2.55, 1, -0.4, 0.2 } }), "Over" },
	{ 92, with(LEANS, { RightHand = { 0.35, 4.55, -2.6, 1, -0.4, 0.2 }, Waist = { 12, -8, 0 } }), "InOut" },
	{ 100, with(LEANS, { Look = { -4, 14, 0 } }), "Out" },
	{ 118, FACEPALM, "InOut" },
	{ 150, with(FACEPALM, { Look = { -30, 0, 0 } }), "Out" },
}, { Faces = { { 0, "Calm" }, { 40, "Grin" }, { 98, "Shock" }, { 116, "Shut" } } })
-- Points at whoever is choosing, below his chin: the glasses and the grin are what one should see.
local Portrait = clip(160, {
	{ 0, with(LEANS, { RightHand = { 1.0, 3.55, -1.95, 1, -0.4, 0.2 } }), "Spline" },
	{
		80,
		with(
			LEANS,
			{ Root = { 4, -10, 0, 0, -0.09, 0 }, Waist = { 12, -4, 0 }, RightHand = { 1.02, 3.7, -1.9, 1, -0.4, 0.2 } }
		),
		"Spline",
	},
}, { Looped = true, Face = "Grin" })

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashBack = DashBack,
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
	M1_1 = M1_1,
	M1_3 = M1_3,
	Win = Win,
	Portrait = Portrait,
	FaceInHands = clip(120, {
		{ 0, FACEPALM, "Spline" },
		{ 40, with(FACEPALM, { Look = { -28, 12, 0 }, Waist = { -22, 4, 0 } }), "Spline" },
		{ 80, with(FACEPALM, { Look = { -28, -12, 0 }, Waist = { -22, -4, 0 } }), "Spline" },
	}, { Looped = true, Face = "Shut" }),
}
