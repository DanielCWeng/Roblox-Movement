--!nonstrict
--[[
	Everything he does with the Rook on its chain. The arm is long and late: it goes first, and the weight at the far end
	(Characters/Fischer/Chain) follows. Wind-ups are two frames longer than usual (Styles in shared/Characters/Fischer).
]]

local Clip = require("../../../Anim/Clip")
local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local STANDS = require("./Stands")

local clip, with, blade = Clip.new, Posture.with, Hold.blade

local FAR_RIGHT = blade(
	with(READY, {
		Root = { -4, -58, 0, 0, -0.45, 0.25 },
		Waist = { 2, -26, 0 },
		RightHand = { 2, 3.9, 0.7, 1, -0.3, 0.3 },
	}),
	{ 0.8, 0.2, 0.6 }
)
local ACROSS = blade({
	Root = { -12, 34, -4, 0, -0.6, -0.55 },
	Waist = { -4, 22, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -1.45, 2.8, 0.6, -0.9, 0, 0.5 },
	RightHand = { 0.35, 4, -2.45, 1, 0, -0.2 },
	LeftFoot = { -0.6, 0.7, 0, -24, 16 },
	RightFoot = { 0.6, -1.3, 0, 0, 4 },
}, { -0.15, 0.05, -1 })
local FAR_LEFT = blade(
	with(ACROSS, {
		Root = { -10, 66, -4, 0, -0.6, -0.6 },
		Waist = { -4, 32, 0 },
		RightHand = { -1.25, 3.9, -1.55, 1, 0.2, -0.4 },
	}),
	{ -0.95, 0.1, -0.1 }
)
local M1_1 = clip(26, {
	{ 0, READY },
	{ 9, FAR_RIGHT, "Out" },
	{ 13, ACROSS, "In" },
	{ 18, FAR_LEFT, "Out" },
	{ 26, FAR_LEFT, "Linear" },
}, { Contact = 13, Face = "Fierce" })

-- And back again, with the back of the hand.
local BACKHAND = blade({
	Root = { -8, -12, 4, 0, -0.6, -0.5 },
	Waist = { 0, -8, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -1.3, 3, 0.7, -1, 0, 0.5 },
	RightHand = { 0.95, 4.1, -2.4, 1, 0.3, 0 },
	LeftFoot = { -0.6, -1.2, 0, 0, 0 },
	RightFoot = { 0.6, 0.8, 0, -26, -14 },
}, { 0.2, 0.05, -1 })
local WIDE_OPEN = blade(
	with(BACKHAND, {
		Root = { -4, -48, 4, 0, -0.55, -0.45 },
		Waist = { 2, -22, 0 },
		RightHand = { 2.15, 4, -0.2, 0.8, -0.4, 0.4 },
	}),
	{ 1, 0.1, 0.15 }
)
local M1_2 = clip(26, {
	{ 0, FAR_LEFT },
	{ 9, with(FAR_LEFT, { Root = { -6, 74, 0, 0, -0.6, -0.3 } }), "Out" },
	{ 13, BACKHAND, "In" },
	{ 18, WIDE_OPEN, "Out" },
	{ 26, WIDE_OPEN, "Linear" },
}, { Contact = 13, Face = "Fierce" })

-- Over the shoulder, like a line cast into water.
local CAST_BACK = blade({
	Root = { 8, -30, 0, 0, -0.4, 0.35 },
	Waist = { 12, -14, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.7, 4, -1.6, -1, 0, 0 },
	RightHand = { 0.9, 5.4, 0.8, 1, 0, 0.3 },
	LeftFoot = { -0.55, -1.1, 0, 0, 0 },
	RightFoot = { 0.6, 0.9, 0, -14, -30 },
}, { 0, 0.4, 1 })
local CAST_OUT = blade({
	Root = { -26, 24, 0, 0, -0.75, -0.7 },
	Waist = { -10, 12, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.3, 2.7, 0.9, -1, 0.1, 0.4 },
	RightHand = { 0.2, 3.7, -2.75, 1, 0.1, 0 },
	LeftFoot = { -0.6, 1.1, 0, -36, 16 },
	RightFoot = { 0.55, -1.45, 0, 0, 0 },
}, { 0, -0.05, -1 })
local M1_3 = clip(29, {
	{ 0, WIDE_OPEN },
	{ 10, CAST_BACK, "Out" },
	{ 14, CAST_OUT, "In" },
	{ 29, with(CAST_OUT, { RightHand = { 0.2, 3.2, -2.5, 1, 0.1, 0 } }), "Out" },
}, { Contact = 14, Face = "Fierce" })

-- All the way round: he turns, and the chain with him.
local ROUND = blade({
	Root = { -6, 0, -5, 0, -0.5, 0 },
	Waist = { 0, 14, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.9, 3.9, 0.2, -1, 0.2, 0.2 },
	RightHand = { 1.5, 4.1, -1.7, 1, 0.1, 0 },
	LeftFoot = { -0.7, 0.4, 0, -20, 20 },
	RightFoot = { 0.7, -0.5, 0, -14, -8 },
}, { 0.6, 0.05, -0.8 })
local function turned(degrees: number)
	return with(ROUND, { Spin = { degrees, 0 }, Look = { 0, degrees, 0 } })
end
local M1_4 = clip(45, {
	{ 0, CAST_OUT },
	{ 10, FAR_RIGHT, "Out" },
	{ 13, turned(40), "In" },
	{ 17, turned(170), "Linear" },
	{ 23, turned(330), "Linear" },
	{ 27, turned(360), "Out" },
	{ 45, with(STANDS, { Spin = { 360, 0 }, Look = { 0, 360, 0 } }), "InOut" },
}, { Contact = 17, Faces = { { 0, "Fierce" }, { 12, "Shout" }, { 34, "Calm" } } })

-- Back Rank: it circles over his head, goes out, and is hauled in with both hands; the shoe is the last word.
local function circling(x: number, z: number)
	return blade({
		Root = { 4, -26, 0, 0, -0.3, 0.2 },
		Waist = { 6, -10, 0 },
		Look = { 0, 0, 0 },
		LeftHand = { -0.8, 3.8, -1.6, -1, 0, 0 },
		RightHand = { 0.8 + x, 5.6, 0.1 + z, 1, 0, 0.3 },
		LeftFoot = { -0.55, -0.9, 0, 0, 0 },
		RightFoot = { 0.6, 0.8, 0, -8, -34 },
	}, { 3 * x, 0.35, 3 * z })
end
local HAULS = blade({
	Root = { 16, -58, 0, 0, -0.7, 0.75 },
	Waist = { 8, -20, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.1, 3.5, -1.5, -1, 0, 0 },
	RightHand = { 1.5, 3.1, 1.2, 1, 0.1, 0.4 },
	LeftFoot = { -0.5, -1.5, 0.1, 18, 0 },
	RightFoot = { 0.65, 1, 0, 0, -44 },
}, { 0, 0.15, -1 })
local KNEE_UP = blade({
	Root = { 8, -20, 0, 0, -0.1, 0.1 },
	Waist = { 6, -10, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.4, 3.5, -0.6, -1, 0, 0.3 },
	RightHand = { 1.5, 3.2, 0.6, 1, 0, 0.4 },
	LeftFoot = { -0.4, 0.2, 0, 0, 24 },
	RightFoot = { 0.3, -0.8, 1.8, -10, 0 },
}, { 0.5, 0.3, 0.8 })
local KICKS = blade({
	Root = { 34, -26, 0, 0, -0.15, -0.25 },
	Waist = { -8, -8, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -1.7, 3.6, 0.5, -1, 0, 0.4 },
	RightHand = { 1.8, 3.5, 0.6, 1, 0, 0.4 },
	LeftFoot = { -0.4, 0.25, 0, 0, 30 },
	RightFoot = { 0.1, -2.5, 2.9, 64, 0 },
}, { 0.6, 0.2, 0.8 })
local BackRank = clip(58, {
	{ 0, STANDS },
	{ 5, circling(0.3, 0), "Out" },
	{ 8, circling(0, 0.3), "Linear" },
	{ 11, circling(-0.3, 0), "Linear" },
	{ 14, circling(0, 0.4), "Linear" },
	{ 16, CAST_BACK, "Out" },
	{ 20, CAST_OUT, "In" },
	{ 23, CAST_OUT, "Linear" },
	{ 28, HAULS, "In" },
	{ 34, with(HAULS, { Root = { 20, -66, 0, 0, -0.75, 0.9 } }), "Linear" },
	{ 37, KNEE_UP, "InOut" },
	{ 40, KICKS, "In" },
	{ 46, KICKS, "Linear" },
	{ 58, STANDS, "InOut" },
}, { Contact = 20, Faces = { { 0, "Fierce" }, { 38, "Shout" }, { 48, "Calm" } } })

-- Crush the Mind: straight up on its chain, a long pause, and the whole length of it comes down.
local HELD_UP = blade({
	Root = { 12, 0, 0, 0, 0.08, 0.1 },
	Waist = { 20, 0, 0 },
	Look = { -12, 0, 0 },
	LeftHand = { -0.3, 5.3, 0.3, -1, 0.3, 0 },
	RightHand = { 0.3, 5.55, 0.3, 1, 0.3, 0 },
	LeftFoot = { -0.65, -0.35, 0, 0, 8 },
	RightFoot = { 0.65, 0.55, 0, -26, -10 },
}, { 0, 1, 0.1 })
local BROUGHT_DOWN = blade({
	Root = { -42, 0, 0, 0, -0.95, -0.35 },
	Waist = { -26, 0, 0 },
	Look = { -14, 0, 0 },
	LeftHand = { -0.25, 2, -2.2, -1, 0.1, 0 },
	RightHand = { 0.25, 1.9, -2.35, 1, 0.1, 0 },
	LeftFoot = { -0.7, 0.9, 0, -30, 10 },
	RightFoot = { 0.7, -1, 0, 0, -4 },
}, { 0, -0.1, -1 })
local CrushTheMind = clip(51, {
	{ 0, STANDS },
	{
		6,
		blade(
			with(HELD_UP, {
				Root = { -14, -20, 0, 0, -0.6, 0.1 },
				RightHand = { 1.2, 2.2, -0.6 },
				LeftHand = { -0.2, 2.4, -1.2 },
			}),
			{ 0.2, -0.8, -0.4 }
		),
		"Out",
	},
	{ 14, HELD_UP, "Out" },
	{ 22, with(HELD_UP, { Root = { 16, 0, 0, 0, 0.14, 0.14 } }), "Linear" },
	{ 26, BROUGHT_DOWN, "In" },
	{ 36, BROUGHT_DOWN, "Linear" },
	{ 51, STANDS, "InOut" },
}, { Contact = 26, Faces = { { 0, "Fierce" }, { 23, "Shout" }, { 36, "Shut" }, { 46, "Calm" } } })

return {
	["M1_1:Rook"] = M1_1,
	["M1_2:Rook"] = M1_2,
	["M1_3:Rook"] = M1_3,
	["M1_4:Rook"] = M1_4,
	BackRank = BackRank,
	CrushTheMind = CrushTheMind,
}
