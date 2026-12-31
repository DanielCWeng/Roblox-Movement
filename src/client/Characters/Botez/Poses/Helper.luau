--!nonstrict
--[[
	Whoever isn't steered: her plain blows with their long wind-ups, her flight, and how she goes down and gets up again. The
	same for either of them.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Ready = require("./Ready")

local clip, with = Clip.new, Posture.with
local YOUNGER, ELDER = Ready.Younger, Ready.Elder
local STEPS_IN, STRIKES = Ready.StepsIn, Ready.Strikes

local SisterPunch = clip(40, {
	{ 0, YOUNGER },
	{ 16, with(STEPS_IN, { Root = { -10, -58, 0, 0, -0.5, 0.25 }, RightHand = { 1.5, 3.9, 1.0, 1, 0, 0.7 } }), "Out" },
	{ 24, STRIKES, "In" },
	{ 28, with(STRIKES, { Root = { -28, 54, 0, 0, -0.54, -0.95 } }), "Out" },
	{ 40, YOUNGER, "InOut" },
}, { Contact = 24, Face = "Fierce" })
local SisterKick = clip(42, {
	{ 0, ELDER },
	{
		16,
		with(ELDER, {
			Root = { 10, 30, 0, 0, -0.2, 0.2 },
			Waist = { 0, 20, 0 },
			RightLeg = { 40, 0, 10, -110, 0 },
			LeftFoot = { -0.2, 0, 0, 0, 20 },
		}),
		"Out",
	},
	{
		24,
		{
			Root = { 14, -36, 0, 0, -0.12, -0.3 },
			Waist = { -10, 14, 0 },
			LeftHand = { -1.4, 3.2, 0, -1, 0, 0.5 },
			RightHand = { 1.4, 3.8, 0.2, 1, 0, 0.4 },
			RightLeg = { 96, 0, 16, -4, 10 },
			LeftFoot = { -0.2, 0.1, 0, 0, 40 },
		},
		"In",
	},
	{ 42, ELDER, "InOut" },
}, { Contact = 24, Face = "Fierce" })
local SisterCard = clip(40, {
	{ 0, ELDER },
	{
		16,
		with(
			ELDER,
			{ Root = { 4, 40, 0, 0, -0.2, 0.2 }, Waist = { 0, 30, 0 }, RightHand = { -0.6, 4.6, -0.9, 0.9, 0, -0.5 } }
		),
		"Out",
	},
	{
		24,
		with(
			ELDER,
			{ Root = { -8, -44, 0, 0, -0.26, -0.3 }, Waist = { 0, -26, 0 }, RightHand = { 1.3, 4.2, -2.6, 1, 0, 0.2 } }
		),
		"In",
	},
	{ 40, ELDER, "InOut" },
}, { Contact = 24, Face = "Smug" })
-- Through the air, feet first by the time she is there.
local SisterFlies = clip(48, {
	{
		0,
		{
			Root = { -84, 0, 0, 0, 0, 0 },
			Waist = { 6, 0, 0 },
			Look = { 50, 0, 0 },
			LeftArm = { 172, 0, 10, 4 },
			RightArm = { 172, 0, -10, 4 },
			LeftLeg = { -6, 0, -4, -10, -40 },
			RightLeg = { -14, 0, 4, -20, -40 },
		},
	},
	{
		14,
		{
			Root = { -40, 0, 0, 0, 0, 0 },
			Spin = { 0, -360 },
			Waist = { -20, 0, 0 },
			Look = { 10, 0, 0 },
			LeftArm = { 60, 0, -30, 100 },
			RightArm = { 60, 0, 30, 100 },
			LeftLeg = { 110, 0, -4, -120, 0 },
			RightLeg = { 110, 0, 4, -120, 0 },
		},
		"Linear",
	},
	{
		20,
		{
			Root = { 30, 0, 0, 0, 0, 0 },
			Waist = { -20, 0, 0 },
			Look = { -10, 0, 0 },
			LeftArm = { 0, 0, -70, 20 },
			RightArm = { 0, 0, 70, 20 },
			LeftLeg = { 90, 0, -4, -6, 10 },
			RightLeg = { 84, 0, 4, -20, 10 },
		},
		"Out",
	},
	{
		48,
		{
			Root = { 26, 0, 0, 0, 0, 0 },
			Waist = { -20, 0, 0 },
			Look = { -10, 0, 0 },
			LeftArm = { 0, 0, -80, 20 },
			RightArm = { 0, 0, 80, 20 },
			LeftLeg = { 90, 0, -4, -6, 10 },
			RightLeg = { 80, 0, 4, -24, 10 },
		},
		"InOut",
	},
}, { Face = "Shout" })
local LANDED = {
	Root = { -40, 0, 0, 0, -1.2, 0 },
	Waist = { -10, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.9, 0.5, -1.2, -1, 0.2, 0.2 },
	RightHand = { 1.7, 3.0, 0.8, 1, 0.2, 0.2 },
	LeftFoot = { -0.8, -0.7, 0, 0, 20 },
	RightFoot = { 0.8, 0.7, 0, -40, -20 },
}
local SisterLands = clip(26, { { 0, LANDED }, { 8, LANDED, "Out" }, { 26, YOUNGER, "InOut" } }, { Face = "Grin" })
-- Out for six seconds: sits down hard, stays down, one hand up to say she is fine.
local SITS = {
	Root = { 16, 0, 0, 0, -1.95, 0.3 },
	Waist = { -22, 0, 0 },
	Look = { -18, 0, 10 },
	LeftHand = { -1.1, 0.5, 0.9, -1, 0.2, 0.3 },
	RightHand = { 0.6, 1.9, -0.9, 1, 0, 0.3 },
	LeftLeg = { 96, 0, -14, -10, 0 },
	RightLeg = { 112, 0, 16, -70, 0 },
}
local SisterDown = clip(120, {
	{ 0, with(SITS, { Root = { 40, 0, 0, 0, -0.8, 0.2 } }) },
	{ 12, SITS, "In" },
	{ 50, with(SITS, { Look = { -30, 0, -10 }, Root = { 10, 0, 0, 0, -1.98, 0.3 } }), "InOut" },
	{ 80, with(SITS, { RightHand = { 1.0, 4.0, -0.9, 1, 0, 0.3 }, Look = { 0, 0, 0 } }), "InOut" },
	{ 120, with(SITS, { Look = { -30, 0, 8 } }), "InOut" },
}, { Faces = { { 0, "Hurt" }, { 40, "Shut" }, { 76, "Hurt" } } })
local SisterGetsUp = clip(30, {
	{ 0, SITS },
	{ 12, LANDED, "InOut" },
	{ 22, with(YOUNGER, { Root = { 4, -26, 0, 0, 0.1, 0 } }), "Out" },
	{ 30, YOUNGER, "InOut" },
}, { Face = "Fierce" })
-- Up the ladder of two hands: she climbs onto her sister's for a throw.
local SisterClimbs = clip(22, {
	{ 0, YOUNGER },
	{
		22,
		{
			Root = { -10, 0, 0, 0, -0.4, 0 },
			Waist = { -10, 0, 0 },
			LeftArm = { 100, 0, -10, 40 },
			RightArm = { 100, 0, 10, 40 },
			LeftLeg = { 70, 0, -4, -96, 0 },
			RightLeg = { 70, 0, 4, -96, 0 },
		},
		"InOut",
	},
}, { Face = "Grin" })

return {
	SisterPunch = SisterPunch,
	SisterKick = SisterKick,
	SisterCard = SisterCard,
	SisterFlies = SisterFlies,
	SisterLands = SisterLands,
	SisterDown = SisterDown,
	SisterGetsUp = SisterGetsUp,
	SisterClimbs = SisterClimbs,
}
