--!nonstrict
--[[
	The sisters for the audience: how they come in, how they win, how they lose, and how they stand in the character select.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Ready = require("./Ready")

local clip, with = Clip.new, Posture.with
local ME = Ready.Me

local STANDS = Ready.Stands
local function stands(d)
	return with(STANDS, d)
end

local WAVES = stands({
	Root = { -8, 4, 0, 0, -0.2, -0.2 },
	Waist = { -10, 0, 0 },
	Look = { 2, 0, -8 },
	LeftHand = { -1.36, 5.5, -0.9, -1, -0.4, 0.2 },
	RightHand = { 0.7, 3.0, -0.7, 1, 0, 0.4 },
})
local HiChat = clip(110, {
	{ 0, stands({ Look = { 0, -30, 0 } }) },
	{ 12, WAVES, "Out" },
	{ 20, with(WAVES, { LeftHand = { -1.75, 5.4, -0.8, -1, -0.4, 0.2 } }), "InOut" },
	{ 28, WAVES, "InOut" },
	{ 36, with(WAVES, { LeftHand = { -1.75, 5.4, -0.8, -1, -0.4, 0.2 } }), "InOut" },
	{ 44, WAVES, "InOut" },
	{ 70, with(WAVES, { Look = { 0, -30, 4 }, LeftHand = { -1.3, 4.4, -0.9, -1, -0.4, 0.2 } }), "InOut" },
	{ 110, STANDS, "InOut" },
}, { Faces = { { 0, "Calm" }, { 8, "Grin" }, { 60, "Smug" } } })
-- Both at once through one door: one shoulder stuck behind the other.
local SQUEEZES = stands({
	Root = { -20, 34, -6, -0.1, -0.2, 0 },
	Waist = { -4, 8, 0 },
	Look = { 0, -40, 0 },
	LeftHand = { -0.9, 4.2, -1.9, -1, -0.2, 0.2 },
	RightHand = { 1.3, 4.6, -0.3, 1, -0.4, 0.2 },
	LeftFoot = { -0.4, -1.2, 0, 0, 10 },
	RightFoot = { 0.5, 1.2, 0, -50, -10 },
})
local Entrance = clip(90, {
	{ 0, SQUEEZES },
	{ 10, with(SQUEEZES, { Root = { -26, 40, -8, -0.1, -0.24, -0.1 } }), "InOut" },
	{ 20, SQUEEZES, "InOut" },
	{ 30, with(SQUEEZES, { Root = { -28, 40, -8, -0.1, -0.24, -0.15 } }), "InOut" },
	{
		38,
		stands({
			Root = { -30, 0, 0, 0, -0.6, -0.8 },
			LeftHand = { -1.5, 3.4, -1.4, -1, 0, 0.2 },
			RightHand = { 1.5, 3.4, -1.4, 1, 0, 0.2 },
			LeftFoot = { -0.5, -1.5, 0, 0, 10 },
			RightFoot = { 0.5, 0.6, 0, -40, -10 },
		}),
		"In",
	},
	{
		54,
		stands({
			Root = { 4, 0, 0, 0, -0.04, -0.8 },
			Look = { 0, -30, 0 },
			LeftFoot = { -0.5, -0.9, 0, 0, 10 },
			RightFoot = { 0.5, -0.7, 0, 0, -10 },
		}),
		"InOut",
	},
	{
		66,
		with(ME, {
			Root = { 4, -10, 0, 0, -0.04, -0.8 },
			LeftFoot = { -0.5, -1.2, 0, 0, 10 },
			RightFoot = { 0.5, -0.7, 0, 0, -10 },
		}),
		"InOut",
	},
	{
		90,
		with(ME, {
			Root = { 5, -10, 0, 0, -0.04, -0.8 },
			LeftFoot = { -0.5, -1.2, 0, 0, 10 },
			RightFoot = { 0.5, -0.7, 0, 0, -10 },
		}),
		"InOut",
	},
}, { Faces = { { 0, "Fierce" }, { 36, "Shock" }, { 50, "Fierce" }, { 66, "Smug" } } })

-- I did that. No, I did. Thumb on the chest, a look at the other, and again.
local I_DID = with(
	ME,
	{ Root = { 6, -10, 0, 0, -0.05, 0 }, LeftFoot = { -0.52, -0.1, 0, 0, 10 }, RightFoot = { 0.52, 0.15, 0, 0, -12 } }
)
local NO_WAY = with(I_DID, {
	Look = { 0, -46, 0 },
	RightHand = { 1.7, 4.0, -0.8, 0.4, -1, 0.2 },
	RightWrist = { -50, 0, 0 },
})
local Win = clip(150, {
	{ 0, STANDS },
	{ 14, I_DID, "Out" },
	{ 24, with(I_DID, { RightHand = { 0.45, 3.4, -1.3, 1, -0.6, 0.2 } }), "InOut" },
	{ 32, I_DID, "In" },
	{ 50, NO_WAY, "InOut" },
	{ 80, with(NO_WAY, { Look = { 6, -46, -6 }, RightHand = { 1.7, 3.7, -0.8, 0.4, -1, 0.2 } }), "InOut" },
	{ 94, I_DID, "InOut" },
	{ 104, with(I_DID, { RightHand = { 0.45, 3.4, -1.3, 1, -0.6, 0.2 } }), "InOut" },
	{ 112, I_DID, "In" },
	{ 150, with(I_DID, { Look = { 4, -20, 4 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 10, "Grin" }, { 46, "Shock" }, { 90, "Smug" } } })
-- Lost: sitting back to back would be nicer; they sit side by side and each points at the other.
local SITS = {
	Root = { 6, 0, 0, 0, -1.95, 0.2 },
	Waist = { -16, 0, 0 },
	Look = { -8, 10, 0 },
	LeftHand = { -0.7, 1.4, -1.1, -1, 0.1, 0.3 },
	RightHand = { 1.9, 2.5, -0.7, 0.4, -1, 0.2 },
	LeftLeg = { 118, 0, -14, -104, 0 },
	RightLeg = { 104, 0, 14, -80, 0 },
}
local Defeat = clip(150, {
	{ 0, with(SITS, { Root = { 20, 0, 0, 0, -1.3, 0.2 }, RightHand = { 1.1, 1.6, -0.6, 1, 0, 0.3 } }) },
	{ 10, with(SITS, { RightHand = { 1.0, 1.4, -0.9, 1, 0, 0.3 }, Look = { -30, 0, 0 } }), "In" },
	{ 44, with(SITS, { RightHand = { 1.0, 1.4, -0.9, 1, 0, 0.3 }, Look = { -30, 0, 0 } }), "InOut" },
	{ 56, with(SITS, { Look = { 0, -44, 0 }, RightHand = { 1.0, 1.4, -0.9, 1, 0, 0.3 } }), "InOut" },
	{ 72, SITS, "In" },
	{ 90, with(SITS, { RightHand = { 1.5, 2.6, -0.9, 0.4, -1, 0.2 } }), "InOut" },
	{ 98, SITS, "In" },
	{ 150, with(SITS, { Look = { -4, 14, 6 } }), "InOut" },
}, { Faces = { { 0, "Hurt" }, { 20, "Shut" }, { 52, "Shock" }, { 70, "Shout" }, { 110, "Hurt" } } })

local Portrait = clip(240, {
	{
		0,
		stands({
			Root = { 3, 22, 0, 0, -0.05, 0 },
			Waist = { 5, 10, 0 },
			LeftHand = { 0.42, 3.05, -0.98, -1, -0.6, 0 },
			RightHand = { -0.42, 3.27, -1.12, 1, -0.6, 0 },
			Look = { 2, 0, 5 },
		}),
	},
	{
		80,
		stands({
			Root = { 3, 24, 1, 0, -0.08, 0 },
			Waist = { 5, 10, 0 },
			LeftHand = { 0.42, 3.05, -0.98, -1, -0.6, 0 },
			RightHand = { -0.42, 3.27, -1.12, 1, -0.6, 0 },
			Look = { 2, -50, 0 },
		}),
		"InOut",
	},
	{
		130,
		stands({
			Root = { 3, 24, 1, 0, -0.08, 0 },
			Waist = { 5, 10, 0 },
			LeftHand = { 0.42, 3.05, -0.98, -1, -0.6, 0 },
			RightHand = { -0.42, 3.27, -1.12, 1, -0.6, 0 },
			Look = { 2, -50, 0 },
		}),
		"InOut",
	},
	{
		170,
		stands({
			Root = { 3, 22, 0, 0, -0.05, 0 },
			Waist = { 5, 10, 0 },
			LeftHand = { 0.42, 3.05, -0.98, -1, -0.6, 0 },
			RightHand = { -0.42, 3.27, -1.12, 1, -0.6, 0 },
			Look = { 4, 0, 5 },
		}),
		"InOut",
	},
	{
		240,
		stands({
			Root = { 3, 22, 0, 0, -0.05, 0 },
			Waist = { 5, 10, 0 },
			LeftHand = { 0.42, 3.05, -0.98, -1, -0.6, 0 },
			RightHand = { -0.42, 3.27, -1.12, 1, -0.6, 0 },
			Look = { 2, 0, 5 },
		}),
		"InOut",
	},
}, { Looped = true, Faces = { { 0, "Smug" }, { 74, "Calm" }, { 150, "Grin" }, { 200, "Smug" } } })

return {
	HiChat = HiChat,
	Entrance = Entrance,
	Win = Win,
	Defeat = Defeat,
	Portrait = Portrait,
}
