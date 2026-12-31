--!nonstrict
--[[
	He is late, and it is no problem. Strolls: his walk with a paper cup in one hand. Late: he sits down, drinks, puts the cup
	where it doesn't belong, looks up once, moves, and presses the clock. Seated as in Seat, the table as in Slam.
]]

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local Seat = require("./Seat")
local Slouch = require("./Slouch")

local with = Posture.with
local POCKETS, SEAT = Slouch.Pockets, Seat.Sits
local CUP = { 0.95, 3.6, -1.2, 1, -0.7, 0.3 }

local Strolls = Gait.new({
	Stride = 7.6,
	Reach = 0.95,
	Lift = 0.42,
	Lean = -5,
	Height = -0.06,
	Bounce = 0.12,
	Twist = 9,
	Sway = 6,
	Width = 1.1,
	Arms = { 0, 0, 0, 0 },
	Hands = { LeftHand = POCKETS.LeftHand, LeftWrist = POCKETS.LeftWrist, RightHand = CUP },
	Head = 2,
	Look = { 4, 0, 4 },
	Face = "Calm",
})

local STANDS = with(Slouch.Slouch, { Root = { 2, 0, 0, 0, -0.06, 0 }, RightHand = CUP, Look = { -8, 0, 4 } })
local SITS = with(SEAT, {
	Root = { 3, 0, 0, 0, -0.84, 0.7 },
	LeftHand = { -0.9, 2.75, -1.5, -1, 0, 0.3 },
	RightHand = { 0.85, 3.2, -0.75, 1, -0.7, 0.3 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
})
local DRINKS = with(SITS, {
	Waist = { 6, 0, 0 },
	Look = { 16, 0, 0 },
	RightHand = { 0.2, 3.95, -0.8, 1, -0.7, 0.1 },
	RightWrist = { 34, 0, 0 },
})
local PUTS_DOWN =
	with(SITS, { Waist = { -10, -8, 0 }, Look = { -12, -10, 0 }, RightHand = { 1.55, 2.95, -1.75, 1, -0.4, 0.1 } })
-- Leans back, hands where they hide nothing, and looks at whoever has been waiting.
local LOOKS = with(SITS, {
	Waist = { 5, 0, 0 },
	Look = { 3, -8, 3 },
	LeftHand = { -0.85, 2.6, -1.35, -1, 0, 0.3 },
	RightHand = { 0.85, 2.6, -1.35, 1, 0, 0.3 },
})
local MOVES = with(SITS, {
	Waist = { -16, 6, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.35, 3.1, -2.0, 1, -0.5, 0.1 },
	RightWrist = { 30, 0, 0 },
})
local PRESSES = with(SITS, {
	Waist = { -12, 10, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -1.95, 3.5, -2.7, -1, -0.2, 0.1 },
	LeftWrist = { 40, 0, 0 },
})

local Late = Clip.new(150, {
	{ 0, STANDS },
	{ 6, with(STANDS, { Look = { -14, 0, 4 } }), "InOut" },
	{ 17, with(SITS, { Root = { -14, 0, 0, 0, -0.6, 0.5 }, Waist = { -12, 0, 0 } }), "InOut" },
	{ 24, with(SITS, { Root = { 8, 0, 0, 0, -0.92, 0.75 } }), "In" },
	{ 29, SITS, "InOut" },
	{ 36, DRINKS, "InOut" },
	{ 45, with(DRINKS, { Look = { 20, 0, 0 }, RightWrist = { 42, 0, 0 } }), "Linear" },
	{ 54, PUTS_DOWN, "InOut" },
	{ 57, PUTS_DOWN, "Linear" },
	{ 64, LOOKS, "Out" }, -- one look
	{ 91, with(LOOKS, { Look = { 4, -8, 6 } }), "Linear" },
	{ 100, MOVES, "InOut" },
	{ 110, with(MOVES, { RightHand = { 0.35, 3.25, -2.75, 1, -0.5, 0.1 }, Waist = { -22, 6, 0 } }), "InOut" },
	{ 116, with(MOVES, { RightHand = { 0.35, 3.1, -2.8, 1, -0.5, 0.1 }, Waist = { -22, 6, 0 } }), "Out" },
	{ 126, with(PRESSES, { LeftHand = { -1.95, 3.9, -2.6, -1, -0.2, 0.1 } }), "InOut" },
	{ 130, PRESSES, "In" },
	{ 138, with(PRESSES, { LeftHand = { -1.9, 3.8, -2.5, -1, -0.2, 0.1 } }), "Out" },
	{ 150, SITS, "InOut" },
}, {
	Contact = 130,
	Faces = { { 0, "Calm" }, { 33, "Shut" }, { 49, "Calm" }, { 78, "Smug" }, { 98, "Calm" }, { 132, "Smug" } },
})

return { Strolls = Strolls, Late = Late }
