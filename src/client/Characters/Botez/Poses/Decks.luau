--!nonstrict
--[[
	Little Sis's skills: at the decks, the drop, and the ring. The decks stand in front of her at the height of her hips; both
	hands belong on them. Contact frames are the startups in shared/Characters/Botez.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready").Younger

local clip, with = Clip.new, Posture.with

-- One hand on the record, one on the slider.
local AT_DECKS = {
	Root = { -16, 0, 0, 0, -0.3, 0.1 },
	Waist = { -12, 0, 0 },
	Look = { -16, 10, 0 },
	LeftHand = { -0.72, 3.25, -1.62, -1, -0.1, 0.3 },
	RightHand = { 0.72, 3.25, -1.62, 1, -0.1, 0.3 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.62, -0.4, 0, 0, 12 },
	RightFoot = { 0.62, 0.4, 0, -10, -16 },
}
local CUE_UP = with(AT_DECKS, {
	Root = { -8, 10, 0, 0, -0.24, 0.2 },
	Look = { -8, -16, 10 },
	RightHand = { 0.78, 5.0, -0.05, 1, -0.3, 0.2 }, -- at the headset
})
-- A push of the record: hip, chest and hand to one side.
local PUSHES = with(AT_DECKS, {
	Root = { -26, -14, 0, 0, -0.44, -0.34 },
	Waist = { -14, -12, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.5, 3.5, -2.5, -1, -0.1, 0.3 },
	RightHand = { 1.0, 3.3, -1.1, 1, -0.1, 0.4 },
})
local PUSHES_RIGHT = with(AT_DECKS, {
	Root = { -26, 14, 0, 0, -0.44, -0.34 },
	Waist = { -14, 12, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.5, 3.5, -2.5, 1, -0.1, 0.3 },
	LeftHand = { -1.0, 3.3, -1.1, -1, -0.1, 0.4 },
})
local BOTH = with(AT_DECKS, {
	Root = { -32, 0, 0, 0, -0.56, -0.6 },
	Waist = { -12, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.45, 3.8, -2.7, -1, 0, 0.2 },
	RightHand = { 0.45, 3.8, -2.7, 1, 0, 0.2 },
	LeftWrist = { 70, 0, 0 },
	RightWrist = { 70, 0, 0 },
	LeftFoot = { -0.6, -1.2, 0, 0, 8 },
	RightFoot = { 0.62, 0.9, 0, -44, -14 },
})
local SoundCheck = clip(62, {
	{ 0, READY },
	{ 7, CUE_UP, "Out" },
	{ 13, AT_DECKS, "InOut" },
	{ 16, PUSHES, "In" },
	{ 24, AT_DECKS, "Out" },
	{ 31, PUSHES_RIGHT, "In" },
	{
		38,
		with(AT_DECKS, {
			Root = { -2, 0, 0, 0, -0.2, 0.3 },
			LeftHand = { -0.7, 3.7, -1.1, -1, 0, 0.3 },
			RightHand = { 0.7, 3.7, -1.1, 1, 0, 0.3 },
		}),
		"Out",
	},
	{ 46, BOTH, "In" },
	{ 50, with(BOTH, { Root = { -34, 0, 0, 0, -0.6, -0.7 } }), "Out" },
	{ 62, READY, "InOut" },
}, { Contact = 16, Faces = { { 0, "Calm" }, { 14, "Grin" }, { 44, "Shout" } } })

-- One finger up, eyes shut: wait. Then the whole arm comes down, and everybody else goes up.
local WAITS = {
	Root = { 8, -10, 0, 0, -0.1, 0.05 },
	Waist = { 8, -4, 0 },
	Look = { -12, 0, 8 },
	RightHand = { 0.95, 6.35, -0.2, 1, 0, 0.3 },
	RightWrist = { -10, 0, 0 },
	LeftHand = { -0.82, 5.0, -0.1, -1, -0.3, 0.2 },
	LeftFoot = { -0.5, -0.3, 0, 0, 12 },
	RightFoot = { 0.55, 0.4, 0, -20, -20 },
}
local STRETCHES = with(WAITS, {
	Root = { 14, -16, 0, 0, 0.12, 0.05 },
	Look = { 6, 0, 8 },
	RightHand = { 0.8, 6.6, 0.25, 1, 0, 0.3 },
	LeftFoot = { -0.5, -0.3, 0, -34, 12 },
	RightFoot = { 0.55, 0.4, 0, -50, -20 },
})
local DROPS = {
	Root = { -44, 14, 0, 0, -1.15, -0.35 },
	Waist = { -20, 8, 0 },
	Look = { 12, 0, 0 },
	RightHand = { 0.35, 0.6, -1.85, 1, 0.2, 0.3 },
	LeftHand = { -1.8, 3.3, 0.9, -1, 0.2, 0.2 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.75, -1.2, 0, 0, 14 },
	RightFoot = { 0.7, 1.05, 0, -56, -16 },
}
local TheDrop = clip(68, {
	{ 0, READY },
	{ 9, WAITS, "Out" },
	{ 14, with(WAITS, { Look = { -16, 0, 6 } }), "InOut" },
	{ 19, WAITS, "InOut" },
	{ 26, with(WAITS, { Look = { -16, 0, 6 } }), "InOut" },
	{ 32, STRETCHES, "Out" },
	{ 37, DROPS, "In" },
	{ 41, with(DROPS, { Root = { -47, 14, 0, 0, -1.25, -0.35 } }), "Out" },
	{ 52, with(DROPS, { Root = { -40, 10, 0, 0, -1.0, -0.3 }, Look = { 20, 0, 0 } }), "InOut" },
	{ 68, READY, "InOut" },
}, { Contact = 37, Faces = { { 0, "Shut" }, { 31, "Grin" }, { 36, "Shout" }, { 50, "Grin" } } })

-- Slip, left, right, hook: the ring, all of it in half a second.
local SLIPS = with(READY, {
	Root = { -34, 24, 22, -0.45, -0.9, -0.2 },
	Waist = { -8, 14, 6 },
	Look = { 0, 0, 4 },
	LeftHand = { -0.8, 3.3, -1.2, -0.9, -0.7, 0.1 },
	RightHand = { 0.2, 3.2, -1.1, 0.9, -0.7, 0.2 },
	LeftFoot = { -0.9, -0.8, 0, 0, 14 },
	RightFoot = { 0.6, 0.9, 0, -50, -20 },
})
local LEFT = with(READY, {
	Root = { -20, -44, 0, 0, -0.5, -0.6 },
	Waist = { -4, -20, 0 },
	LeftHand = { 0, 4.3, -3.0, -1, -0.5, 0.1 },
	LeftWrist = { 80, 0, 0 },
	LeftFoot = { -0.5, -1.4, 0, 0, 6 },
	RightFoot = { 0.6, 0.8, 0, -52, -26 },
})
local RIGHT = with(READY, {
	Root = { -24, 46, 0, 0, -0.52, -0.75 },
	Waist = { -4, 24, 0 },
	RightHand = { 0, 4.3, -3.0, 1, -0.5, 0.1 },
	RightWrist = { 80, 0, 0 },
	LeftHand = { -0.6, 4.1, -0.6, -0.9, -0.7, 0.1 },
	LeftFoot = { -0.5, -1.3, 0, 0, 14 },
	RightFoot = { 0.55, 1.0, 0, -58, -6 },
})
local WINDS = with(READY, {
	Root = { -18, 62, 14, -0.2, -0.7, 0 },
	Waist = { 0, 34, 6 },
	LeftHand = { -1.9, 3.7, 0.3, -1, 0, 0.6 },
	RightHand = { 0.5, 4.2, -0.8, 0.9, -0.7, 0.2 },
	LeftFoot = { -0.8, -1.1, 0, 0, 24 },
	RightFoot = { 0.6, 0.8, 0, -44, -10 },
})
local HOOKS = with(READY, {
	Root = { -14, -74, -10, 0.1, -0.3, -0.7 },
	Waist = { 2, -36, -6 },
	LeftHand = { 0.8, 4.7, -2.2, -1, 0.3, -0.5 },
	LeftWrist = { 60, 0, 0 },
	RightHand = { 0.6, 4.2, -0.6, 0.9, -0.7, 0.2 },
	LeftFoot = { -0.6, -0.9, 0.1, -60, -44 },
	RightFoot = { 0.7, 0.7, 0, 0, -40 },
})
local RoundOne = clip(53, {
	{ 0, READY },
	{ 5, SLIPS, "Out" },
	{ 10, with(SLIPS, { Root = { -30, -6, -10, 0.25, -0.86, -0.4 } }), "InOut" },
	{ 14, LEFT, "In" },
	{ 18, with(LEFT, { Root = { -20, -30, 0, 0, -0.5, -0.5 }, LeftHand = { -0.4, 4.1, -1.8, -1, -0.5, 0.1 } }), "Out" },
	{ 23, RIGHT, "In" },
	{ 29, WINDS, "Out" },
	{ 34, HOOKS, "In" },
	{
		39,
		with(HOOKS, { Root = { -10, -100, -10, 0.1, -0.24, -0.7 }, LeftHand = { 1.4, 4.7, -1.5, -1, 0.3, -0.5 } }),
		"Out",
	},
	{ 53, READY, "InOut" },
}, { Contact = 14, Faces = { { 0, "Fierce" }, { 32, "Shout" } } })

return { SoundCheck = SoundCheck, TheDrop = TheDrop, RoundOne = RoundOne }
