--!nonstrict
--[[
	The slam everybody has seen. He looks at the board, breathes out, and the fist comes down. Then he watches a king roll
	until it lies still, waits, looks whether anybody saw it, and puts one piece straight. Sorry.
	The table, the pieces and the frames all of it follows: Slam.luau.
]]

local Clip = require("../../../Anim/Clip")
local Fist = require("./Fist")
local Posture = require("../../../Anim/Posture")
local Slouch = require("./Slouch")

local with = Posture.with
local SLOUCH = Slouch.Slouch

local SEES = with(SLOUCH, { Waist = { -14, -6, -5 }, Look = { -30, 4, 2 } })
local SIGHS = with(SLOUCH, {
	Root = { 2, 4, 0, 0, -0.18, 0.1 },
	Waist = { -20, 0, -3 },
	Look = { -34, 0, 0 },
	RightHand = { 1.2, 3.1, -1.0, 0.8, -0.6, 0.3 },
	LeftFoot = { -0.78, -0.5, 0, 0, 14 },
	RightFoot = { 0.72, 0.4, 0, 0, -16 },
})
local WATCHES = with(Fist.Innocent, { Look = { -26, 8, 0 } })
-- The king lies on the right, close to the edge. He bends over it as if it were asleep.
local TAKES = with(Fist.Innocent, {
	Root = { -16, 6, 0, 0.1, -0.3, 0.05 },
	Waist = { -24, 6, 0 },
	Look = { -24, -6, 4 },
	LeftHand = { -1.1, 2.9, -0.7, -1, -0.2, 0.4 },
	LeftWrist = { 0, 0, 0 },
	RightHand = { 0.95, 3.1, -2.15, 1, -0.4, 0.2 },
	RightWrist = { 30, 0, 0 },
	LeftFoot = { -0.72, -0.4, 0, 0, 10 },
})
local SORRY = with(SLOUCH, {
	Root = { 2, 0, 0, 0, -0.1, 0.2 },
	Waist = { -4, 0, 0 },
	Look = { 4, 0, 10 },
	LeftHand = { -1.3, 3.3, -1.35, -0.8, -1, 0.2 },
	RightHand = { 1.3, 3.5, -1.35, 0.8, -1, 0.2 },
	LeftWrist = { 64, 0, 0 },
	RightWrist = { 64, 0, 0 },
})

return {
	Slam = Clip.new(248, {
		{ 0, SLOUCH },
		{ 12, SEES, "InOut" },
		{ 26, SIGHS, "InOut" },
		{ 38, Fist.Up, "InOut" },
		{ 42, with(Fist.Up, { RightHand = { 1.2, 6.45, 0.95, 1, 0.3, 0.4 } }), "Out" },
		{ 44, Fist.Down, "In" },
		{ 47, with(Fist.Down, { Root = { -34, -16, 0, 0, -0.74, -0.35 } }), "Out" },
		{ 74, with(Fist.Down, { Look = { -18, 0, 0 } }), "Linear" },
		{ 88, with(WATCHES, { Look = { -26, -12, 0 } }), "InOut" },
		{ 140, WATCHES, "InOut" }, -- after the king
		{ 170, WATCHES, "Linear" }, -- half a second in which nothing at all happens
		{ 177, with(WATCHES, { Look = { -4, 44, 0 } }), "Out" },
		{ 182, with(WATCHES, { Look = { -4, 44, 0 } }), "Linear" },
		{ 190, with(WATCHES, { Look = { -4, -44, 0 } }), "InOut" },
		{ 194, with(WATCHES, { Look = { -4, -44, 0 } }), "Linear" },
		{ 203, TAKES, "InOut" },
		{ 212, with(TAKES, { RightHand = { 0.9, 3.65, -2.1, 1, -0.4, 0.2 } }), "InOut" },
		{ 217, with(TAKES, { RightHand = { 0.9, 3.55, -2.1, 1, -0.4, 0.2 }, RightWrist = { 30, 14, 0 } }), "InOut" },
		{ 228, SORRY, "InOut" },
		{ 240, with(SORRY, { Look = { 2, 0, 12 } }), "Linear" },
		{ 248, SLOUCH, "InOut" },
	}, {
		Contact = 44,
		Faces = {
			{ 0, "Calm" },
			{ 16, "Shut" },
			{ 34, "Fierce" },
			{ 43, "Shout" },
			{ 60, "Fierce" },
			{ 76, "Shock" },
			{ 172, "Calm" },
			{ 222, "Grin" },
			{ 246, "Calm" },
		},
	}),
}
