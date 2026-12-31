--!nonstrict
--[[
	The sisters in their scenes. The one who is steered stands on the left of the picture's pair and has the other on her right,
	so every pose that is about the other one looks to the right; the other plays it mirrored (Beat.Mirror).
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Ready = require("./Ready")

local clip, with = Clip.new, Posture.with

local STANDS = Ready.Stands
local function stands(d)
	return with(STANDS, d)
end

-- The gesture of the domain: both arms wide, a breath, and one clap that takes 75 frames to come.
local WIDE = stands({
	Root = { 8, 0, 0, 0, -0.06, 0.1 },
	Waist = { 12, 0, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { -2.3, 4.3, -0.5, -1, -0.5, 0.2 },
	RightHand = { 2.3, 4.3, -0.5, 1, -0.5, 0.2 },
	LeftWrist = { 0, 0, 40 },
	RightWrist = { 0, 0, -40 },
})
local TOGETHER = stands({
	Root = { -12, 0, 0, 0, -0.3, -0.15 },
	Waist = { -8, 0, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -0.17, 3.6, -1.75, -1, -0.5, 0.1 },
	RightHand = { 0.17, 3.6, -1.75, 1, -0.5, 0.1 },
})
local Domain = clip(75, {
	{ 0, stands({ Look = { -4, -30, 0 } }) },
	{ 14, stands({ Look = { 0, -44, 0 } }), "InOut" }, -- ready? ready
	{ 26, stands({ Look = { -10, -44, 0 } }), "InOut" },
	{ 34, stands({ Look = { 0, 0, 0 } }), "InOut" },
	{ 52, WIDE, "InOut" },
	{ 64, with(WIDE, { Root = { 10, 0, 0, 0, -0.02, 0.14 } }), "Linear" },
	{ 69, TOGETHER, "In" },
	{ 75, with(TOGETHER, { Root = { -13, 0, 0, 0, -0.34, -0.18 } }), "Out" },
}, { Contact = 69, Faces = { { 0, "Calm" }, { 20, "Smug" }, { 50, "Grin" }, { 68, "Shout" } } })

-- A step forward, chest out: me. A thumb says so as well.
local ME = Ready.Me
local MeFirst = clip(84, {
	{ 0, STANDS },
	{ 12, with(ME, { Root = { -4, -12, 0, 0, -0.16, -0.1 } }), "InOut" },
	{ 24, ME, "Out" },
	{ 34, with(ME, { RightHand = { 0.45, 3.4, -1.3, 1, -0.6, 0.2 } }), "InOut" },
	{ 42, ME, "In" },
	{ 60, with(ME, { Look = { 0, -40, 0 } }), "InOut" },
	{ 84, with(ME, { Look = { 0, -40, 0 }, Root = { 4, -20, 0, 0, -0.05, -0.3 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 14, "Smug" }, { 56, "Fierce" } } })
-- A hand on her sister's shoulder and past her.
local PUSHES_PAST = stands({
	Root = { -6, 24, 0, 0, -0.1, -0.35 },
	Waist = { 0, 12, 0 },
	Look = { 0, 10, 0 },
	LeftHand = { -1.6, 3.8, -0.8, -0.6, -0.8, 0.3 },
	RightHand = { 0.5, 3.4, -1.0, 0.4, -1, 0.2 },
	LeftFoot = { -0.4, 0.5, 0, -30, 10 },
	RightFoot = { 0.5, -0.8, 0, 0, -10 },
})
local PushesPast = clip(84, {
	{ 0, stands({ Look = { 0, 40, 0 } }) },
	{ 40, stands({ Look = { 0, 40, 0 }, Root = { 2, 14, 0, 0, -0.04, 0 } }), "InOut" },
	{ 52, PUSHES_PAST, "Out" },
	{ 84, with(PUSHES_PAST, { Look = { 2, 0, 0 } }), "InOut" },
}, { Faces = { { 0, "Smug" }, { 36, "Shock" }, { 44, "Fierce" }, { 66, "Smug" } } })

-- Nose to nose with her sister. The body is turned by the scene; both arms talk.
local TALKS = stands({
	Root = { -10, 0, 0, 0, -0.08, -0.15 },
	Waist = { -8, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.2, 3.2, -1.2, -1, -0.2, 0.3 },
	RightHand = { 1, 3.3, -1.4, 0.25, -1, 0.2 },
	LeftFoot = { -0.45, -0.5, 0, 0, 8 },
	RightFoot = { 0.5, 0.5, 0, -20, -10 },
})
local Argues = clip(72, {
	{ 0, TALKS },
	{ 10, with(TALKS, { RightHand = { 0.5, 3.3, -2.1, 0.25, -1, 0.2 }, Look = { -8, 0, 0 } }), "In" },
	{ 18, TALKS, "Out" },
	{ 26, with(TALKS, { RightHand = { 0.5, 3.3, -2.1, 0.25, -1, 0.2 }, Look = { -8, 0, 0 } }), "In" },
	{
		38,
		with(TALKS, { LeftHand = { -1.6, 3.6, -0.9, -0.4, -1, 0.2 }, RightHand = { 1.6, 3.6, -0.9, 0.4, -1, 0.2 } }),
		"InOut",
	},
	{
		50,
		with(TALKS, {
			LeftHand = { -1.7, 3.2, -0.9, -0.4, -1, 0.2 },
			RightHand = { 1.7, 3.2, -0.9, 0.4, -1, 0.2 },
			Look = { 8, 0, 6 },
		}),
		"InOut",
	},
	{ 72, TALKS, "InOut" },
}, { Looped = true, Faces = { { 0, "Shout" }, { 34, "Shock" }, { 52, "Shout" } } })
-- Points at her with the whole arm and looks at you: it was her.
local HER = stands({
	Root = { 2, 0, 0, 0, -0.06, 0 },
	Waist = { 4, 0, 0 },
	Look = { 0, 6, 0 },
	RightHand = { 1.75, 3.85, -0.95, 0.4, -1, 0.2 },
	LeftHand = { -1.36, 2.85, 0.1, -1, 0, 0.5 },
})
local ItWasHer = clip(80, {
	{ 0, STANDS },
	{ 8, with(HER, { RightHand = { 1.3, 3.4, -0.9, 0.25, -1, 0.2 } }), "InOut" },
	{ 14, HER, "In" },
	{ 26, with(HER, { RightHand = { 1.45, 3.8, -1.05, 0.4, -1, 0.2 } }), "InOut" },
	{ 32, HER, "In" },
	{ 80, with(HER, { Look = { 2, 10, 4 } }), "InOut" },
}, { Faces = { { 0, "Shock" }, { 10, "Shout" }, { 40, "Fierce" } } })
-- Arms crossed, shoulder turned to her sister.
local CrossesArms = clip(60, {
	{ 0, STANDS },
	{
		14,
		stands({
			Root = { 4, 26, 0, 0, -0.04, 0.05 },
			Waist = { 6, 10, 0 },
			Look = { 8, 14, 4 },
			LeftHand = { 0.42, 3.05, -0.98, -1, -0.6, 0 },
			RightHand = { -0.42, 3.27, -1.12, 1, -0.6, 0 },
		}),
		"Out",
	},
	{
		60,
		stands({
			Root = { 4, 28, 0, 0, -0.04, 0.05 },
			Waist = { 6, 10, 0 },
			Look = { 10, 18, 6 },
			LeftHand = { 0.42, 3.05, -0.98, -1, -0.6, 0 },
			RightHand = { -0.42, 3.27, -1.12, 1, -0.6, 0 },
		}),
		"InOut",
	},
}, { Faces = { { 0, "Fierce" }, { 12, "Shut" } } })
-- Both hands after something that has just left them, then the head goes up, and up.
local GONE = stands({
	Root = { 6, 0, 0, 0, -0.06, 0.1 },
	Waist = { 12, 0, 0 },
	Look = { 34, 0, 0 },
	LeftHand = { -1.0, 5.6, -1.0, -1, -0.2, 0.2 },
	RightHand = { 1.0, 5.6, -1.0, 1, -0.2, 0.2 },
})
local TooHigh = clip(90, {
	{
		0,
		stands({
			Root = { -30, 0, 0, 0, -0.95, 0 },
			Waist = { -16, 0, 0 },
			LeftHand = { -0.8, 2.4, -1.6, -1, 0, 0.3 },
			RightHand = { 0.8, 2.4, -1.6, 1, 0, 0.3 },
		}),
	},
	{
		16,
		with(GONE, {
			Root = { -4, 0, 0, 0, -0.5, 0 },
			LeftHand = { -0.9, 4.6, -1.4, -1, 0, 0.3 },
			RightHand = { 0.9, 4.6, -1.4, 1, 0, 0.3 },
			Look = { 10, 0, 0 },
		}),
		"InOut",
	},
	{
		34,
		with(GONE, {
			Root = { 12, 0, 0, 0, 0.16, 0.05 },
			LeftHand = { -0.8, 6.6, -0.8, -1, 0, 0 },
			RightHand = { 0.8, 6.6, -0.8, 1, 0, 0 },
		}),
		"In",
	},
	{ 50, GONE, "Out" },
	{
		90,
		with(GONE, { LeftHand = { -1.1, 4.6, -1.0, -1, -0.2, 0.2 }, RightHand = { 1.1, 4.6, -1.0, 1, -0.2, 0.2 } }),
		"InOut",
	},
}, { Faces = { { 0, "Fierce" }, { 30, "Shout" }, { 48, "Shock" } } })
-- Arms fall: oh.
local Shrugs = clip(60, {
	{ 0, STANDS },
	{
		12,
		stands({
			Root = { 0, 0, 0, 0, -0.1, 0 },
			Look = { 2, 0, 8 },
			LeftHand = { -1.7, 3.3, -0.9, -0.25, -1, 0.2 },
			RightHand = { 1.7, 3.3, -0.9, 0.25, -1, 0.2 },
			LeftWrist = { -60, 0, 0 },
			RightWrist = { -60, 0, 0 },
		}),
		"Out",
	},
	{
		34,
		stands({
			Root = { 0, 0, 0, 0, -0.1, 0 },
			Look = { 2, 0, 8 },
			LeftHand = { -1.7, 3.3, -0.9, -0.25, -1, 0.2 },
			RightHand = { 1.7, 3.3, -0.9, 0.25, -1, 0.2 },
			LeftWrist = { -60, 0, 0 },
			RightWrist = { -60, 0, 0 },
		}),
		"Linear",
	},
	{ 60, STANDS, "InOut" },
}, { Face = "Hurt" })
-- What falls behind somebody else: hands over the mouth, a peep through the fingers.
local Peeps = clip(70, {
	{ 0, STANDS },
	{
		8,
		stands({
			Root = { -8, 0, 0, 0, -0.3, 0.2 },
			Waist = { -10, 0, 0 },
			LeftHand = { -0.34, 4.05, -1.05, -1, -0.5, 0.2 },
			RightHand = { 0.34, 4.05, -1.05, 1, -0.5, 0.2 },
		}),
		"Out",
	},
	{
		40,
		stands({
			Root = { -4, 0, 0, 0, -0.2, 0.1 },
			Waist = { -8, 0, 0 },
			LeftHand = { -0.7, 3.9, -1.1, -1, -0.5, 0.2 },
			RightHand = { 0.7, 3.9, -1.1, 1, -0.5, 0.2 },
		}),
		"InOut",
	},
	{ 70, STANDS, "InOut" },
}, { Faces = { { 0, "Shock" }, { 44, "Grin" } } })

-- Side by side and ready: shoulder to shoulder, each in her own guard.
local SHOULDERS = with(Ready.Younger, { Root = { -14, 26, 0, 0, -0.36, -0.1 }, Waist = { -5, 8, 0 } })
local Shoulders = clip(100, {
	{ 0, STANDS },
	{ 26, stands({ Look = { 0, -44, 0 } }), "InOut" },
	{ 38, SHOULDERS, "In" },
	{ 70, with(SHOULDERS, { Root = { -15, 26, 0, 0, -0.42, -0.12 } }), "InOut" },
	{ 100, SHOULDERS, "InOut" },
}, { Faces = { { 0, "Calm" }, { 20, "Smug" }, { 36, "Fierce" } } })

return {
	Domain = Domain,
	MeFirst = MeFirst,
	PushesPast = PushesPast,
	Argues = Argues,
	ItWasHer = ItWasHer,
	CrossesArms = CrossesArms,
	TooHigh = TooHigh,
	Shrugs = Shrugs,
	Peeps = Peeps,
	Shoulders = Shoulders,
}
