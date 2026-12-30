--!nonstrict
-- Swapping, and his skills with the Bishop. Frames are those of shared/Characters/Fischer.

local Clip = require("../../../Anim/Clip")
local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")
local STANDS = require("./Stands")

local clip, with, blade, case = Clip.new, Posture.with, Hold.blade, Hold.case

-- Swap Piece: the case comes up flat, one hand goes in with one piece and comes out with the other.
local CASE_UP = case(
	blade({
		Root = { -4, 6, 0, 0, -0.12, 0 },
		Waist = { -10, 0, 0 },
		Look = { -20, 0, 0 },
		LeftHand = { -0.45, 3.25, -1.35, -1, -0.2, 0.2 },
		RightHand = { 1.1, 4.1, -1.1, 1, 0.1, 0.2 },
		LeftFoot = { -0.45, -0.35, 0, 0, 5 },
		RightFoot = { 0.5, 0.35, 0, 0, -14 },
	}, { -0.3, -0.75, -0.4 }),
	{ 0, -0.2, -1 },
	{ 0, 1, -0.2 }
)
local REACHES_IN = blade(
	with(CASE_UP, { RightHand = { 0.15, 3.35, -1.75, 1, 0.2, 0.2 }, Root = { -6, 14, 0, 0, -0.16, 0 } }),
	{ -0.3, -0.85, -0.3 }
)
local DRAWN = blade(
	with(CASE_UP, {
		Root = { 2, -22, 0, 0, -0.14, 0.05 },
		Waist = { 0, -10, 0 },
		Look = { 0, 0, 0 },
		LeftHand = { -0.9, 2.7, -0.7, -1, -0.2, 0.2 },
		RightHand = { 1.75, 3.7, -0.35, 1, 0, 0.3 },
	}),
	{ 0.75, 0.35, -0.55 }
)
local SwapPiece = clip(19, {
	{ 0, STANDS },
	{ 5, CASE_UP, "Out" },
	{ 10, REACHES_IN, "InOut" },
	{ 14, DRAWN, "Out" },
	{ 19, STANDS, "InOut" },
}, { Contact = 14, Face = "Calm" })

-- Best by Test: the body is one straight line, and then the line has moved.
local LINE_BACK = case(
	blade({
		Root = { -24, -58, 0, 0, -0.85, 0.35 },
		Waist = { -4, -10, 0 },
		Look = { 4, 0, 0 },
		LeftHand = { -0.55, 3.35, -1.6, -1, 0, 0 },
		RightHand = { 1.15, 3.5, 1.5, 1, 0.1, 0.3 },
		LeftFoot = { -0.45, -1.3, 0, 0, 0 },
		RightFoot = { 0.6, 1.4, 0, -28, -30 },
	}, { 0.15, -0.12, 1 }),
	{ 0, -1, -0.1 },
	{ 1, 0, 0.4 }
)
local LINE_AHEAD = blade({
	Root = { -34, 72, 0, 0, -0.95, -0.9 },
	Waist = { -6, 14, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.9, 3.6, 1.9, -0.7, 0.4, 0.4 },
	RightHand = { 0.05, 3.7, -3, 1, 0, 0 },
	LeftFoot = { -0.45, 2, 0.1, -60, 20 },
	RightFoot = { 0.4, -1.8, 0.05, 0, 0 },
}, { 0, -0.02, -1 })
-- With his back to them, blade down, as if they weren't there any more.
local TURNED_AWAY = blade({
	Root = { 1, 176, 0, 0, -0.05, -0.4 },
	Waist = { 0, 0, 0 },
	Look = { 0, 176, 0 },
	LeftHand = { 1.2, 2.25, -0.4, 0.8, 0.1, -0.5 },
	RightHand = { -1.45, 2.4, -0.55, -1, 0.1, -0.4 },
	LeftFoot = { 0.42, -0.3, 0, 0, 180 },
	RightFoot = { -0.46, -0.5, 0, 0, 196 },
}, { -0.6, -0.7, -0.25 })
local BestByTest = clip(38, {
	{ 0, STANDS },
	{ 8, LINE_BACK, "Out" },
	{ 11, LINE_BACK, "Linear" },
	{ 14, LINE_AHEAD, "In" },
	{ 22, LINE_AHEAD, "Linear" },
	{ 27, TURNED_AWAY, "Out" },
	{ 32, TURNED_AWAY, "Linear" },
	{ 38, with(STANDS, { Root = { 1, 350, 0, 0, -0.03, 0 } }), "InOut" },
}, { Contact = 13, Faces = { { 0, "Fierce" }, { 25, "Shut" }, { 36, "Calm" } } })

-- Long Diagonal: he draws the line in the air first. Hits at 20 and 30.
local LOW_LEFT = blade({
	Root = { -14, 40, -4, 0, -0.55, -0.1 },
	Waist = { -10, 24, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -1.4, 2.7, 0.5, -1, 0, 0.4 },
	RightHand = { -0.75, 2.5, -1.4, 1, 0, 0 },
	LeftFoot = { -0.6, 0.6, 0, -10, 20 },
	RightFoot = { 0.6, -0.8, 0, 0, 10 },
}, { -0.75, -0.62, -0.2 })
local HIGH_RIGHT = blade({
	Root = { 8, -30, 5, 0, -0.15, 0.1 },
	Waist = { 10, -20, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.9, 3.1, -0.9, -1, 0, 0.2 },
	RightHand = { 1.55, 5.45, 0.2, 1, 0.3, 0.2 },
	LeftFoot = { -0.55, -0.9, 0, 0, 0 },
	RightFoot = { 0.6, 0.8, 0, -10, -30 },
}, { 0.6, 0.72, 0.35 })
local FIRST = blade({
	Root = { -20, 34, -6, 0, -0.75, -0.7 },
	Waist = { -14, 20, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.4, 3, 0.8, -1, 0.1, 0.4 },
	RightHand = { -0.35, 2.7, -2.1, 1, 0, 0 },
	LeftFoot = { -0.6, 1, 0, -30, 16 },
	RightFoot = { 0.6, -1.5, 0, 0, 0 },
}, { -0.6, -0.55, -0.6 })
local HIGH_LEFT = blade({
	Root = { 2, 50, -6, 0, -0.35, -0.4 },
	Waist = { 6, 26, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.4, 3, 0.7, -1, 0, 0.4 },
	RightHand = { -0.75, 4.95, -1.1, 1, 0.4, 0 },
	LeftFoot = { -0.6, 1, 0, -30, 16 },
	RightFoot = { 0.6, -1.4, 0, 0, 0 },
}, { -0.75, 0.6, 0.3 })
local SECOND = blade({
	Root = { -18, -22, 6, 0, -0.8, -0.8 },
	Waist = { -12, -18, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.1, 3.3, -0.9, -1, 0, 0.3 },
	RightHand = { 1.5, 2.6, -1.6, 1, 0, 0.2 },
	LeftFoot = { -0.6, -1.4, 0, 0, 0 },
	RightFoot = { 0.7, 1, 0, -30, -20 },
}, { 0.65, -0.5, -0.55 })
local LongDiagonal = clip(52, {
	{ 0, STANDS },
	{ 5, LOW_LEFT, "Out" },
	{ 14, HIGH_RIGHT, "InOut" },
	{ 17, HIGH_RIGHT, "Linear" },
	{ 20, FIRST, "In" },
	{ 26, HIGH_LEFT, "Out" },
	{ 30, SECOND, "In" },
	{ 40, SECOND, "Out" },
	{ 52, STANDS, "InOut" },
}, { Contact = 20, Faces = { { 0, "Calm" }, { 18, "Fierce" }, { 44, "Calm" } } })

return {
	SwapPiece = SwapPiece,
	BestByTest = BestByTest,
	LongDiagonal = LongDiagonal,
}
