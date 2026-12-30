--!nonstrict
--[[
	His punches with the Bishop: straight, back, down across, and a lunge through them. Frames are those of Config.Feel.M1.
	With the Rook: Hammer.
]]

local Clip = require("../../../Anim/Clip")
local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local STANDS = require("./Stands")

local clip, with, blade = Clip.new, Posture.with, Hold.blade

local CUT_READY = blade(
	with(READY, {
		Root = { 0, -48, 3, 0, -0.32, 0.2 },
		Waist = { 2, -22, 0 },
		Look = { -2, 0, 0 },
		RightHand = { 1.75, 4, 0.75, 1, 0, 0.6 },
	}),
	{ 0.75, 0.25, 0.75 }
)
local CUT = blade({
	Root = { -10, 28, 0, 0, -0.5, -0.5 },
	Waist = { -4, 14, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -1.35, 2.75, 0.7, -0.9, 0, 0.5 },
	RightHand = { 0.35, 3.85, -2.55, 1, 0, 0 },
	LeftFoot = { -0.55, 0.5, 0, -24, 14 },
	RightFoot = { 0.55, -1.3, 0, 0, 4 },
}, { 0.05, 0.02, -1 })
local CUT_DONE = blade(
	with(CUT, {
		Root = { -10, 46, -2, 0, -0.5, -0.55 },
		Waist = { -4, 26, 0 },
		RightHand = { -1, 3.6, -1.65, 1, 0.1, -0.2 },
	}),
	{ -0.95, -0.12, -0.1 }
)
local M1_1 = clip(24, {
	{ 0, READY },
	{ 7, CUT_READY, "Out" },
	{ 11, CUT, "In" },
	{ 14, CUT_DONE, "Out" },
	{ 24, CUT_DONE, "Out" },
}, { Contact = 11, Face = "Calm" })

local BACK_CUT = blade(
	with(CUT, {
		Root = { -8, 0, 2, 0.05, -0.48, -0.6 },
		Waist = { -4, -6, 0 },
		RightHand = { 0.55, 4.05, -2.4, 1, 0.1, 0 },
		LeftHand = { -1.3, 2.9, 0.2, -1, 0, 0.4 },
	}),
	{ 0.1, 0.06, -1 }
)
local BACK_CUT_DONE = blade(
	with(BACK_CUT, {
		Root = { -4, -30, 3, 0.05, -0.42, -0.5 },
		Waist = { 2, -24, 0 },
		RightHand = { 1.95, 4.45, -0.75, 1, 0.2, 0.3 },
	}),
	{ 0.95, 0.28, 0.15 }
)
local M1_2 = clip(24, {
	{ 0, CUT_DONE },
	{
		6,
		blade(
			with(CUT_DONE, { Root = { -8, 56, -4, 0, -0.55, -0.4 }, RightHand = { -1.1, 3.4, -1.3, 1, 0.1, -0.4 } }),
			{ -0.9, -0.25, 0.4 }
		),
		"Out",
	},
	{ 11, BACK_CUT, "In" },
	{ 14, BACK_CUT_DONE, "Out" },
	{ 24, BACK_CUT_DONE, "Out" },
}, { Contact = 11, Face = "Calm" })

local HIGH = blade(
	with(READY, {
		Root = { 6, -34, 4, 0, -0.2, 0.15 },
		Waist = { 10, -14, 0 },
		RightHand = { 1.15, 5.5, 0.35, 1, 0.4, 0.2 },
		LeftHand = { -0.8, 3.3, -0.9, -1, 0, 0.3 },
	}),
	{ 0.35, 0.8, 0.5 }
)
local DOWN_ACROSS = blade(
	with(CUT, {
		Root = { -16, 24, -4, 0, -0.6, -0.6 },
		Waist = { -12, 10, 0 },
		RightHand = { 0.2, 3.9, -2.5, 1, 0, 0 },
	}),
	{ -0.15, -0.1, -1 }
)
local DOWN_DONE = blade(
	with(DOWN_ACROSS, {
		Root = { -20, 44, -8, 0, -0.75, -0.6 },
		Waist = { -14, 18, 0 },
		RightHand = { -0.75, 2.3, -1.7, 1, 0, 0 },
	}),
	{ -0.7, -0.62, -0.2 }
)
local M1_3 = clip(27, {
	{ 0, BACK_CUT_DONE },
	{ 8, HIGH, "Out" },
	{ 12, DOWN_ACROSS, "In" },
	{ 15, DOWN_DONE, "Out" },
	{ 27, DOWN_DONE, "Out" },
}, { Contact = 12, Face = "Fierce" })

local DRAWN = blade({
	Root = { -6, -62, 0, 0, -0.7, 0.35 },
	Waist = { 0, -14, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.45, 3.5, -1.5, -1, 0, 0 },
	RightHand = { 0.85, 3.75, 1.25, 1, 0.1, 0.4 },
	LeftFoot = { -0.5, -0.9, 0, 0, 0 },
	RightFoot = { 0.6, 0.95, 0, -10, -46 },
}, { -0.12, 0.02, -1 })
local LUNGE = blade({
	Root = { -20, 68, 0, 0, -0.95, -1.1 },
	Waist = { -4, 14, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.15, 3.7, 1.6, -0.7, 0.4, 0.4 },
	RightHand = { 0.12, 3.75, -3.1, 1, 0, 0 },
	LeftFoot = { -0.5, 1.75, 0, -44, 20 },
	RightFoot = { 0.45, -2, 0, 0, 0 },
}, { 0, 0, -1 })
local LUNGE_HELD = blade(with(LUNGE, { Root = { -22, 72, 0, 0, -1, -1.35 } }), { 0, 0, -1 })
local M1_4 = clip(43, {
	{ 0, DOWN_DONE },
	{ 9, DRAWN, "Out" },
	{ 12, DRAWN, "Linear" },
	{ 15, LUNGE, "In" },
	{ 26, LUNGE_HELD, "Out" },
	{ 43, STANDS, "InOut" },
}, { Contact = 15, Faces = { { 0, "Fierce" }, { 32, "Calm" } } })

local RISES = blade({
	Root = { 14, 34, 4, 0, 0.1, -0.3 },
	Waist = { 10, 16, 0 },
	Look = { 20, 0, 0 },
	LeftHand = { -1.3, 2.8, 0.5, -1, 0, 0.4 },
	RightHand = { 0.4, 5.3, -1.6, 1, 0.1, 0.2 },
	LeftFoot = { -0.5, 0.5, 0, -40, 8 },
	RightFoot = { 0.5, -0.6, 0, -28, 0 },
}, { 0, 0.92, -0.4 })
local M1_Uppercut = clip(43, {
	{ 0, DOWN_DONE },
	{
		10,
		blade(
			with(READY, {
				Root = { -30, -46, 0, 0, -0.95, 0 },
				Waist = { -12, -16, 0 },
				RightHand = { 1.35, 1.7, 0.35, 0.7, 0.1, 0.8 },
			}),
			{ 0.4, -0.35, 0.85 }
		),
		"Out",
	},
	{ 15, RISES, "In" },
	{
		24,
		blade(
			with(RISES, { Root = { 18, 44, 6, 0, 0.25, -0.2 }, RightHand = { 0.1, 5.5, -0.9, 1, 0.1, 0.2 } }),
			{ -0.25, 0.9, 0.35 }
		),
		"Out",
	},
	{ 43, STANDS, "InOut" },
}, { Contact = 15, Faces = { { 0, "Fierce" }, { 30, "Calm" } } })

local OVERHEAD = blade({
	Root = { 14, 0, 0, 0, 0.2, 0.1 },
	Waist = { 24, 0, 0 },
	Look = { -16, 0, 0 },
	LeftHand = { -0.55, 5.2, 0.3, -1, 0.3, 0 },
	RightHand = { 0.45, 5.6, 0.5, 1, 0.3, 0 },
	LeftFoot = { -0.5, 0.3, 0.95, -60, 0 },
	RightFoot = { 0.5, 0.45, 0.8, -60, 0 },
}, { 0, 0.5, 0.86 })
local DRIVEN = blade({
	Root = { -44, 0, 0, 0, -0.75, -0.2 },
	Waist = { -20, 0, 0 },
	Look = { -24, 0, 0 },
	LeftHand = { -1.3, 3.2, 0.6, -1, 0.2, 0.4 },
	RightHand = { 0.25, 2, -2.2, 1, 0, 0 },
	LeftFoot = { -0.6, 0.7, 0, -40, 6 },
	RightFoot = { 0.6, -0.8, 0, 0, -4 },
}, { 0, -0.8, -0.6 })
local M1_Downslam = clip(43, {
	{ 0, with(READY, { LeftFoot = { -0.5, -0.3, 0.5, -30, 0 }, RightFoot = { 0.5, 0.4, 0.4, -40, 0 } }) },
	{ 10, OVERHEAD, "Out" },
	{ 15, DRIVEN, "In" },
	{ 25, DRIVEN, "Linear" },
	{ 43, STANDS, "InOut" },
}, { Contact = 15, Faces = { { 0, "Fierce" }, { 28, "Calm" } } })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
