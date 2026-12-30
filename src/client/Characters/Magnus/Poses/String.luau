--!nonstrict
-- His string: one hand, the other stays in the pocket. The back of the hand, the palm, the same palm without looking, and
-- one finger. Then the two other ways it can end: by the collar, and a flat hand from above.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Slouch = require("./Slouch")

local clip, with = Clip.new, Posture.with
local SLOUCH = Slouch.Slouch

-- 1: from the left shoulder outwards, as if a fly had come by.
local GATHERS = with(SLOUCH, {
	Root = { 2, 30, 0, 0.05, -0.16, 0.1 },
	Waist = { -4, 30, -2 },
	Look = { 0, 0, 4 },
	RightHand = { -0.78, 4.3, -0.95, 0.9, 0.1, -0.6 },
	LeftFoot = { -0.72, -0.5, 0, 0, 16 },
	RightFoot = { 0.6, 0.3, 0, 0, -10 },
})
local BACKHAND = with(SLOUCH, {
	Root = { -4, -26, 0, 0, -0.26, -0.35 },
	Waist = { 2, -34, 4 },
	Look = { -2, 0, 6 },
	RightHand = { 1.35, 4.05, -2.2, 0.8, -0.6, 0.4 },
	RightWrist = { 0, -20, 0 },
	LeftFoot = { -0.62, 0.7, 0, -24, 14 },
	RightFoot = { 0.66, -1.05, 0, 0, -14 },
})
local M1_1 = clip(24, {
	{ 0, SLOUCH },
	{ 9, GATHERS, "Out" },
	{ 14, BACKHAND, "In" },
	{
		17,
		with(BACKHAND, { Waist = { 2, -48, 5 }, RightHand = { 1.95, 3.85, -1.55, 0.6, -0.7, 0.6 } }),
		"Out",
	},
	{ 24, with(BACKHAND, { Waist = { 0, -34, 2 }, RightHand = { 1.5, 3.4, -0.9, 0.8, -0.4, 0.6 } }), "InOut" },
}, { Contact = 14, Face = "Calm" })

-- 2: a palm, straight ahead, with the weight of somebody who moves a wardrobe.
local PALM = with(SLOUCH, {
	Root = { -14, 22, 0, 0, -0.36, -0.55 },
	Waist = { -4, 16, 0 },
	Look = { 2, 0, 0 },
	RightHand = { 0.15, 3.95, -3.0, 1, -0.5, 0.1 },
	RightWrist = { 74, 0, 0 },
	LeftFoot = { -0.66, 1.0, 0, -38, 20 },
	RightFoot = { 0.6, -1.15, 0, 0, 0 },
})
local PALM_BACK = with(SLOUCH, {
	Root = { 2, -34, 0, 0, -0.24, 0.12 },
	Waist = { 0, -28, 0 },
	Look = { 0, 0, 2 },
	RightHand = { 1.3, 3.8, 0.1, 0.6, -0.2, 0.9 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.66, 0.4, 0, 0, 16 },
	RightFoot = { 0.66, -0.6, 0, 0, -10 },
})
local M1_2 = clip(24, {
	{ 0, with(BACKHAND, { Waist = { 0, -34, 2 }, RightHand = { 1.5, 3.4, -0.9, 0.8, -0.4, 0.6 } }) },
	{ 8, PALM_BACK, "Out" },
	{ 14, PALM, "In" },
	{ 17, with(PALM, { Root = { -15, 26, 0, 0, -0.38, -0.7 } }), "Out" },
	{ 24, with(PALM, { Root = { -8, 24, 0, 0, -0.26, -0.3 }, RightHand = { 0.2, 3.7, -1.9, 1, -0.5, 0.1 } }), "InOut" },
}, { Contact = 14, Face = "Calm" })

-- 3: again. He is looking at something else by now.
local ELSEWHERE = { 8, 62, 6 }
local M1_3 = clip(27, {
	{ 0, with(PALM, { Root = { -8, 24, 0, 0, -0.26, -0.3 }, RightHand = { 0.2, 3.7, -1.9, 1, -0.5, 0.1 } }) },
	{ 9, with(PALM_BACK, { Look = ELSEWHERE }), "Out" },
	{ 15, with(PALM, { Look = ELSEWHERE, Root = { -8, 20, 0, 0, -0.3, -0.6 }, Waist = { 2, 18, 0 } }), "In" },
	{ 19, with(PALM, { Look = ELSEWHERE, Root = { -8, 24, 0, 0, -0.32, -0.72 }, Waist = { 2, 20, 0 } }), "Out" },
	{ 27, with(SLOUCH, { Look = { 4, 30, 4 } }), "InOut" },
}, { Contact = 15, Face = "Smug" })

-- 4: comes close, and pushes with one finger. The finger hardly moves; they do.
local POINT_BLANK = with(SLOUCH, {
	Root = { -2, 28, 0, 0, -0.14, -0.1 },
	Waist = { -4, 14, 0 },
	Look = { -2, 0, 5 },
	RightHand = { 0.22, 4.35, -1.75, 1, -0.6, 0.1 },
	RightWrist = { 8, 0, 0 },
	LeftFoot = { -0.66, 0.6, 0, 0, 20 },
	RightFoot = { 0.6, -0.55, 0, 0, -4 },
})
local POKE = with(POINT_BLANK, {
	Root = { -9, 26, 0, 0, -0.2, -0.45 },
	Waist = { -4, 16, 0 },
	RightHand = { 0.1, 4.3, -3.0, 1, -0.6, 0.1 },
	LeftFoot = { -0.66, 0.9, 0, -20, 20 },
})
local M1_4 = clip(43, {
	{ 0, SLOUCH },
	{ 8, POINT_BLANK, "Out" },
	{ 15, with(POINT_BLANK, { RightHand = { 0.26, 4.36, -1.5, 1, -0.6, 0.1 } }), "InOut" },
	{ 18, POKE, "In" },
	{ 28, with(POKE, { Root = { -9, 28, 0, 0, -0.2, -0.5 } }), "Out" },
	{ 43, SLOUCH, "InOut" },
}, { Contact = 18, Faces = { { 0, "Calm" }, { 20, "Smug" }, { 36, "Calm" } } })

-- By the collar, and up.
local COLLAR = with(SLOUCH, {
	Root = { -10, 26, 0, 0, -0.42, -0.4 },
	Waist = { -8, 16, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.05, 3.6, -2.4, 1, -0.4, 0.1 },
	LeftFoot = { -0.66, 0.9, 0, -20, 20 },
	RightFoot = { 0.6, -0.9, 0, 0, 0 },
})
local LIFTED = with(SLOUCH, {
	Root = { 8, 34, 0, 0, 0.02, -0.2 },
	Waist = { 10, 16, 6 },
	Look = { 24, 0, 0 },
	RightHand = { 0.35, 6.15, -1.3, 1, 0.1, 0.2 },
	LeftFoot = { -0.66, 0.6, 0, -12, 20 },
	RightFoot = { 0.6, -0.6, 0, -16, 0 },
})
local M1_Uppercut = clip(43, {
	{ 0, SLOUCH },
	{ 11, COLLAR, "InOut" },
	{ 18, LIFTED, "In" },
	{ 27, with(LIFTED, { RightHand = { 0.45, 6.25, -1.0, 1, 0.1, 0.2 } }), "Out" },
	{ 43, SLOUCH, "InOut" },
}, { Contact = 18, Face = "Calm" })

-- A flat hand from above, the way one closes a lid.
local RAISED = with(SLOUCH, {
	Root = { 10, 12, 0, 0, 0.05, 0 },
	Waist = { 12, 10, 4 },
	Look = { -22, 0, 0 },
	RightHand = { 0.7, 6.1, 0.1, 1, 0.2, 0.3 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.6, 0.6, 0.5, -30, 12 },
	RightFoot = { 0.6, -0.4, 0.8, -20, 0 },
})
local LID = with(SLOUCH, {
	Root = { -24, 20, 0, 0, -1.05, -0.4 },
	Waist = { -20, 12, 0 },
	Look = { -26, 0, 0 },
	RightHand = { 0.35, 1.45, -2.35, 1, 0.3, 0.2 },
	RightWrist = { 78, 0, 0 },
	LeftFoot = { -0.75, 1.1, 0, -44, 14 },
	RightFoot = { 0.75, -0.95, 0, 0, -6 },
})
local M1_Downslam = clip(43, {
	{ 0, RAISED },
	{ 13, with(RAISED, { RightHand = { 0.7, 6.2, 0.3, 1, 0.2, 0.3 } }), "Out" },
	{ 18, LID, "In" },
	{ 28, with(LID, { Root = { -25, 20, 0, 0, -1.1, -0.4 } }), "Out" },
	{ 43, SLOUCH, "InOut" },
}, { Contact = 18, Face = "Calm" })

return {
	M1_1 = M1_1,
	M1_2 = M1_2,
	M1_3 = M1_3,
	M1_4 = M1_4,
	M1_Uppercut = M1_Uppercut,
	M1_Downslam = M1_Downslam,
}
