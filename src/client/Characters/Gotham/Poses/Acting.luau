--!nonstrict
-- Gotham in his cutscenes and emotes.

local Clip = require("../../../Anim/Clip")
local PADS = require("./Pads")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local FEET = { LeftFoot = { -0.75, -0.05, 0, 0, 12 }, RightFoot = { 0.75, 0.1, 0, 0, -12 } }
local function stands(d)
	return with(FEET, d)
end

-- A square frame of both hands, and he looks through it. The gesture of his domain.
local FRAMED = stands({
	Root = { -4, 0, 0, 0, -0.1, 0 },
	Waist = { -2, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.62, 4.75, -1.85, -1, -0.7, 0 },
	RightHand = { 0.62, 5.25, -1.85, 1, -0.7, 0 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
})
local Frame = clip(75, {
	{ 0, stands({ LeftHand = { -1.1, 2.9, -0.6 }, RightHand = { 1.1, 2.9, -0.6 }, Look = { -6, 0, 0 } }) },
	{ 16, stands({ Waist = { 6, 0, 0 }, LeftHand = { -1.6, 4.8, -1.3 }, RightHand = { 1.6, 5.2, -1.3 } }), "InOut" },
	{ 26, FRAMED, "Over" },
	{ 75, with(FRAMED, { Root = { -7, 0, 0, 0, -0.14, -0.1 } }), "Linear" },
}, { Faces = { { 0, "Shut" }, { 20, "Smug" } } })

local ARMS_LOW = stands({
	Root = { -4, 0, 0, 0, -0.1, 0 },
	Waist = { -10, 0, 0 },
	Look = { -16, 0, 0 },
	LeftHand = { -0.9, 3, -1, -1, -0.2, 0.2 },
	RightHand = { 0.9, 3, -1, 1, -0.2, 0.2 },
})
local SHOW = stands({
	Root = { 6, 0, 0, 0, -0.04, 0 },
	Waist = { 14, 0, 0 },
	Look = { 10, 0, 0 },
	LeftHand = { -2.3, 5.4, -0.6, -0.5, -1, 0.2 },
	RightHand = { 2.3, 5.4, -0.6, 0.5, -1, 0.2 },
	LeftWrist = { 0, 0, -24 },
	RightWrist = { 0, 0, 24 },
})
-- Arms open like a show host.
local Host = clip(54, {
	{ 0, ARMS_LOW },
	{ 10, ARMS_LOW, "Linear" },
	{ 24, SHOW, "Over" },
	{ 54, with(SHOW, { Waist = { 16, 0, 0 } }), "Out" },
}, { Faces = { { 0, "Shut" }, { 16, "Grin" } } })
local HostRests = clip(60, {
	{ 0, SHOW },
	{
		40,
		stands({
			Root = { 2, 0, 0, 0, -0.04, 0 },
			Waist = { 6, 0, 0 },
			LeftHand = { -1.25, 2.6, -0.2 },
			RightHand = { 1.25, 2.6, -0.2 },
		}),
		"InOut",
	},
}, { Face = "Grin" })

local PRESENTS = stands({
	Root = { 0, -14, 0, 0, -0.12, 0 },
	Waist = { 4, -10, 0 },
	Look = { 4, 4, 0 },
	RightHand = { 0.7, 5.35, -2.35, 1, -0.5, 0 },
	LeftHand = { -1.1, 2.75, -0.35, -1, 0, 0.4 },
})
-- Points at the number over somebody's head, twice.
local PointsUp = clip(54, {
	{ 0, stands({ LeftHand = { -1.1, 2.75, -0.35, -1, 0, 0.4 }, RightHand = { 1.1, 3.1, -0.6 } }) },
	{ 10, PRESENTS, "Over" },
	{ 20, with(PRESENTS, { RightHand = { 0.75, 4.9, -2.3, 1, -0.5, 0 } }), "InOut" },
	{ 27, with(PRESENTS, { RightHand = { 0.68, 5.5, -2.35, 1, -0.5, 0 } }), "Out" },
	{ 54, PRESENTS, "InOut" },
}, { Faces = { { 0, "Calm" }, { 8, "Shout" }, { 40, "Smug" } } })

-- Head in hands, like after a blunder.
local BLUNDER = {
	Root = { -34, 0, 0, 0, -0.75, 0.2 },
	Waist = { -38, 0, 0 },
	Look = { -52, 0, 0 },
	LeftHand = { -0.34, 3.55, -1.75, -1, -0.5, 0.2 },
	RightHand = { 0.34, 3.55, -1.75, 1, -0.5, 0.2 },
	LeftFoot = { -0.7, -0.5, 0, 0, 8 },
	RightFoot = { 0.75, 0.5, 0, 0, -20 },
}
local Blunder = clip(90, {
	{ 0, BLUNDER, "Spline" },
	{ 45, with(BLUNDER, { Root = { -36, 0, 0, 0, -0.82, 0.2 }, Look = { -56, 6, 0 } }), "Spline" },
}, { Looped = true, Face = "Shut" })
-- The hands come down, he looks up, and is lifted off his feet.
local FLOATS = {
	Root = { 14, 0, 0, 0, 0.1, 0 },
	Waist = { 16, 0, 0 },
	Look = { 30, 0, 0 },
	LeftArm = { 24, 0, -38, 24 },
	RightArm = { 24, 0, 38, 24 },
	LeftLeg = { 6, 0, -4, -22, -40 },
	RightLeg = { -10, 0, 4, -36, -46 },
}
local Lifted = clip(60, {
	{ 0, BLUNDER },
	{
		14,
		with(BLUNDER, { Look = { -8, 0, 0 }, LeftHand = { -0.75, 2.9, -1.5 }, RightHand = { 0.75, 2.9, -1.5 } }),
		"InOut",
	},
	{ 38, FLOATS, "InOut" },
	{
		60,
		with(FLOATS, { Root = { 18, 0, 0, 0, 0.1, 0 }, LeftArm = { 30, 0, -60, 20 }, RightArm = { 30, 0, 60, 20 } }),
		"Linear",
	},
}, { Faces = { { 0, "Shut" }, { 10, "Shock" }, { 34, "Shut" } } })
local LANDS = {
	Root = { -26, 0, 0, 0, -1.05, 0 },
	Waist = { -16, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -1.6, 2.8, 0.2, -1, 0, 0.4 },
	RightHand = { 1.6, 2.8, 0.2, 1, 0, 0.4 },
	LeftFoot = { -0.95, -0.4, 0, 0, 16 },
	RightFoot = { 0.95, 0.35, 0, 0, -20 },
}
local LandsWide = clip(48, {
	{ 0, FLOATS },
	{ 7, LANDS, "In" },
	{ 18, with(SHOW, { LeftFoot = { -0.95, -0.3, 0, 0, 16 }, RightFoot = { 0.95, 0.3, 0, 0, -18 } }), "Over" },
	{
		48,
		with(
			SHOW,
			{ LeftFoot = { -0.95, -0.3, 0, 0, 16 }, RightFoot = { 0.95, 0.3, 0, 0, -18 }, Waist = { 17, 0, 0 } }
		),
		"Out",
	},
}, { Faces = { { 0, "Shut" }, { 6, "Shout" }, { 22, "Grin" } } })

-- The reveal: leans in to read, hands to the face, then they fly up.
local READS = stands({
	Root = { -14, 0, 0, 0, -0.2, 0 },
	Waist = { -20, 0, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -0.75, 3.1, -1.2, -1, -0.3, 0.3 },
	RightHand = { 0.5, 4.2, -1.55, 1, -0.6, 0.2 },
})
local STUNNED = stands({
	Root = { 4, 0, 0, 0, -0.05, 0.1 },
	Waist = { 4, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.72, 4.75, -1.15, -1, -0.5, 0.2 },
	RightHand = { 0.72, 4.75, -1.15, 1, -0.5, 0.2 },
	LeftWrist = { 0, 0, -20 },
	RightWrist = { 0, 0, 20 },
})
local HANDS_UP = stands({
	Root = { 12, 0, 0, 0, 0.05, 0.1 },
	Waist = { 18, 0, 0 },
	Look = { 8, 0, 0 },
	LeftHand = { -1.6, 6.3, -0.3, -1, -0.5, 0 },
	RightHand = { 1.6, 6.3, -0.3, 1, -0.5, 0 },
	LeftWrist = { 0, 0, -20 },
	RightWrist = { 0, 0, 20 },
	LeftFoot = { -0.8, -0.05, 0, -20, 12 },
	RightFoot = { 0.8, 0.1, 0, -20, -12 },
})
local Reveal = clip(84, {
	{ 0, stands({ LeftHand = { -1.1, 2.9, -0.6 }, RightHand = { 1.1, 2.9, -0.6 } }) },
	{ 14, READS, "InOut" },
	{ 40, with(READS, { Root = { -18, 0, 0, 0, -0.24, -0.15 } }), "Linear" },
	{ 46, STUNNED, "Out" },
	{ 56, with(STUNNED, { Look = { 0, 8, 0 } }), "Linear" },
	{ 62, HANDS_UP, "Over" },
	{
		84,
		with(HANDS_UP, { LeftHand = { -1.7, 6.1, -0.4, -1, -0.5, 0 }, RightHand = { 1.7, 6.1, -0.4, 1, -0.5, 0 } }),
		"Out",
	},
}, { Faces = { { 0, "Calm" }, { 44, "Shock" }, { 60, "Shout" } } })

local CAN_NOT_LOOK = {
	Root = { -10, 34, 0, 0, -0.35, 0.2 },
	Waist = { -14, 26, 0 },
	Look = { -20, 48, 8 },
	LeftHand = { -0.5, 4.7, -1.25, -1, -0.4, 0.2 },
	RightHand = { 0.55, 5.2, -1.05, 1, -0.4, 0.2 },
	LeftFoot = { -0.7, -0.4, 0, 0, 10 },
	RightFoot = { 0.7, 0.55, 0, -14, -10 },
}
local Winces = clip(48, {
	{ 0, stands({ LeftHand = { -1.1, 3.4, -0.8 }, RightHand = { 1.1, 3.4, -0.8 }, Look = { 6, 0, 0 } }) },
	{ 16, CAN_NOT_LOOK, "Out" },
	{ 21, with(CAN_NOT_LOOK, { Root = { -20, 38, 0, 0, -0.7, 0.3 }, Waist = { -24, 26, 0 } }), "In" },
	{ 32, CAN_NOT_LOOK, "InOut" },
	{ 48, with(CAN_NOT_LOOK, { Look = { -10, 20, 4 } }), "InOut" },
}, { Faces = { { 0, "Shock" }, { 12, "Hurt" }, { 38, "Shock" } } })

-- Dusts off his hands; thumb over the shoulder.
local DUST_A = stands({
	Waist = { 4, 0, 0 },
	LeftHand = { -0.05, 4.0, -1.5, -1, -0.5, 0 },
	RightHand = { 0.15, 3.6, -1.5, 1, -0.5, 0 },
})
local DUST_B = stands({
	Waist = { 4, 0, 0 },
	LeftHand = { -0.15, 3.6, -1.5, -1, -0.5, 0 },
	RightHand = { 0.05, 4.0, -1.5, 1, -0.5, 0 },
})
local THUMB = stands({
	Root = { 0, 14, 0, 0, -0.08, 0 },
	Waist = { 6, 10, 0 },
	Look = { 2, 0, -5 },
	RightHand = { 1.35, 4.75, 0.15, 1, -0.7, 0.2 },
	LeftHand = { -1.1, 2.75, -0.35, -1, 0, 0.4 },
})
local GetOut = clip(42, {
	{ 0, DUST_A },
	{ 5, DUST_B, "InOut" },
	{ 10, DUST_A, "InOut" },
	{ 15, DUST_B, "InOut" },
	{ 23, THUMB, "Over" },
	{ 29, with(THUMB, { RightHand = { 1.45, 4.85, 0.4, 1, -0.7, 0.2 } }), "InOut" },
	{ 42, THUMB, "InOut" },
}, { Faces = { { 0, "Calm" }, { 16, "Grin" } } })

-- Emotes. A board, one arrow, underlined twice.
local AT_BOARD = stands({
	Root = { 0, -30, 0, 0, -0.06, 0 },
	Waist = { 2, -14, 0 },
	Look = { 0, 30, 0 },
	LeftHand = { -1.1, 2.75, -0.35, -1, 0, 0.4 },
	RightHand = { 1.15, 5.1, -2.05, 1, -0.6, 0 },
})
local Whiteboard = clip(150, {
	{ 0, PADS },
	{ 24, AT_BOARD, "InOut" },
	{ 48, with(AT_BOARD, { RightHand = { 2.2, 4.3, -1.6, 1, -0.6, 0 } }), "InOut" },
	{ 60, with(AT_BOARD, { RightHand = { 1.05, 3.5, -2.05, 1, -0.6, 0 } }), "InOut" },
	{ 70, with(AT_BOARD, { RightHand = { 2.2, 3.5, -1.6, 1, -0.6, 0 } }), "In" },
	{ 80, with(AT_BOARD, { RightHand = { 1.05, 3.3, -2.05, 1, -0.6, 0 } }), "InOut" },
	{ 90, with(AT_BOARD, { RightHand = { 2.2, 3.3, -1.6, 1, -0.6, 0 } }), "In" },
	{
		108,
		stands({
			Look = { 0, 0, 0 },
			LeftHand = { -1.6, 3.6, -1.1, -1, -0.5, 0 },
			RightHand = { 1.6, 4.1, -1.2, 1, -0.5, 0 },
		}),
		"Over",
	},
	{ 150, PADS, "InOut" },
}, { Faces = { { 0, "Calm" }, { 100, "Smug" }, { 140, "Calm" } } })
local HeadsetThrow = clip(110, {
	{ 0, PADS },
	{ 14, stands({ Look = { -4, 0, 0 }, LeftHand = { -0.5, 4.5, -0.6 }, RightHand = { 0.5, 4.5, -0.6 } }), "InOut" },
	{
		26,
		stands({
			Root = { 6, -30, 0, 0, -0.2, 0.2 },
			Waist = { 10, -30, 0 },
			RightHand = { 1.7, 5.4, 0.9, 1, 0, 0.4 },
			LeftHand = { -0.8, 4, -1.6 },
		}),
		"InOut",
	},
	{
		34,
		stands({
			Root = { -20, 40, 0, 0, -0.4, -0.4 },
			Waist = { -14, 26, 0 },
			RightHand = { 0.2, 3.3, -2.8, 1, 0, 0 },
			LeftHand = { -1.3, 3, 0.2 },
		}),
		"In",
	},
	{
		62,
		stands({
			Root = { -14, 30, 0, 0, -0.3, -0.3 },
			Look = { 0, 0, 0 },
			RightHand = { 0.7, 3.2, -2.2 },
			LeftHand = { -1.1, 2.75, -0.35, -1, 0, 0.4 },
		}),
		"InOut",
	},
	{
		70,
		stands({
			Root = { 12, 0, 0, 0, -0.2, 0.3 },
			Waist = { 10, 0, 0 },
			Look = { 10, 0, 0 },
			LeftHand = { -1.4, 4.6, -0.8 },
			RightHand = { 1.4, 4.6, -0.8 },
		}),
		"Out",
	},
	{ 110, PADS, "InOut" },
}, { Faces = { { 0, "Hurt" }, { 28, "Shout" }, { 50, "Smug" }, { 68, "Shock" }, { 96, "Calm" } } })
local TAPS = stands({
	Root = { -2, 0, 0, 0, -0.08, 0 },
	Waist = { 2, 6, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.62, 4.1, -1.6, -1, -0.5, 0.1 },
	RightHand = { 0.35, 4.6, -1.95, 1, -0.4, 0.1 },
})
local Pointer = clip(100, {
	{ 0, PADS },
	{ 16, with(TAPS, { RightHand = { 1.2, 4.6, -1.3, 1, -0.4, 0.1 } }), "InOut" },
	{ 24, TAPS, "In" },
	{ 32, with(TAPS, { RightHand = { 0.7, 4.8, -1.7, 1, -0.4, 0.1 } }), "Out" },
	{ 38, TAPS, "In" },
	{ 46, with(TAPS, { RightHand = { 0.7, 4.8, -1.7, 1, -0.4, 0.1 } }), "Out" },
	{ 52, TAPS, "In" },
	{ 80, with(TAPS, { Look = { 0, -8, 6 }, RightHand = { 1.3, 3.4, -0.9 } }), "InOut" },
	{ 100, PADS, "InOut" },
}, { Faces = { { 0, "Calm" }, { 20, "Shout" }, { 66, "Smug" }, { 92, "Calm" } } })

return {
	Domain = Frame,
	Frame = Frame,
	Host = Host,
	HostRests = HostRests,
	PointsUp = PointsUp,
	Blunder = Blunder,
	Lifted = Lifted,
	LandsWide = LandsWide,
	Reveal = Reveal,
	Winces = Winces,
	GetOut = GetOut,
	Whiteboard = Whiteboard,
	HeadsetThrow = HeadsetThrow,
	Pointer = Pointer,
}
