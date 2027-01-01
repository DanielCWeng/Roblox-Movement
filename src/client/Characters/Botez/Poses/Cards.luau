--!nonstrict
--[[
	Big Sister's skills. Card Trick is one long line of the arm. The Bluff holds a sign up in one hand while the other one stays
	where nobody can see it. Every Card is both hands and no plan B. Contact frames are the startups in shared/Characters/Botez.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready").Elder

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- Card Trick
------------------------------------------------------------------------------------------------

local COCKED = {
	Root = { 6, 48, 0, 0, -0.24, 0.2 },
	Waist = { 4, 34, 0 },
	Look = { 0, 0, 0 },
	RightHand = { -0.72, 4.4, -0.9, 0.9, -0.1, -0.6 }, -- across, at the other shoulder
	LeftHand = { -1.3, 3.0, 0.2, -1, 0, 0.5 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.4, -0.7, 0, 0, 20 },
	RightFoot = { 0.5, 0.6, 0, -10, -20 },
}
local FLICKS = {
	Root = { -6, -46, 0, 0, -0.3, -0.35 },
	Waist = { -2, -30, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 1.3, 4.2, -2.6, 1, 0, 0.2 },
	LeftHand = { -1.4, 2.8, 0.4, -1, 0, 0.6 },
	RightWrist = { -30, 0, 0 },
	LeftFoot = { -0.45, 0.6, 0, -30, 0 },
	RightFoot = { 0.4, -1.3, 0, 0, -14 },
}
local CardTrick = clip(32, {
	{ 0, READY },
	{ 8, COCKED, "Out" },
	{ 13, FLICKS, "In" },
	{ 17, with(FLICKS, { Root = { -7, -56, 0, 0, -0.32, -0.4 }, RightHand = { 1.8, 4.1, -2.0, 1, 0, 0.2 } }), "Out" },
	{ 32, READY, "InOut" },
}, { Contact = 13, Faces = { { 0, "Smug" }, { 12, "Fierce" }, { 22, "Smug" } } })

------------------------------------------------------------------------------------------------
-- The Bluff: until frame 34 both plays look the same; only the sign says which it is
------------------------------------------------------------------------------------------------

local SHOWS = {
	Root = { 4, -30, 0, 0, -0.14, 0.2 },
	Waist = { 2, -10, 0 },
	Look = { 0, 0, -4 },
	LeftHand = { -0.72, 5.9, -0.95, -1, 0, 0.3 }, -- the sign is over this hand
	RightHand = { 0.5, 3.0, 0.85, 1, 0, 0.7 }, -- and this one is nobody's business
	LeftWrist = { -40, 0, 0 },
	LeftFoot = { -0.36, -0.7, 0, 0, 12 },
	RightFoot = { 0.5, 0.6, 0, 0, -36 },
}
local TheBluff = clip(68, {
	{ 0, READY },
	{ 7, SHOWS, "Out" },
	{ 20, with(SHOWS, { Root = { 5, -32, 1, 0.04, -0.18, 0.22 } }), "InOut" },
	{ 31, SHOWS, "InOut" },
	{ 36, with(SHOWS, { Root = { -14, -40, 0, 0, -0.5, 0.1 }, LeftHand = { -1.1, 4.4, -1.0, -1, 0, 0.3 } }), "In" },
	{
		40,
		with(SHOWS, { Root = { -20, -40, 0, 0, -0.5, -0.4 }, LeftHand = { -1.2, 3.8, -0.8, -1, 0, 0.3 } }),
		"Linear",
	},
	{ 68, READY, "InOut" },
}, { Contact = 40, Face = "Smug" })

-- The tower: straight on with the flat of her hand, arm and leg one line.
local TOWER = {
	Root = { -26, 40, 0, 0, -0.56, -0.95 },
	Waist = { -4, 24, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.05, 4.2, -3.05, 1, -0.2, 0.2 },
	RightWrist = { 86, 0, 0 },
	LeftHand = { -1.6, 3.3, 0.8, -1, 0.2, 0.3 },
	LeftFoot = { -0.4, -1.6, 0, 0, 8 },
	RightFoot = { 0.5, 1.5, 0, -58, -10 },
}
local PlaysTower = clip(34, {
	{
		0,
		with(
			TOWER,
			{ Root = { -20, -30, 0, 0, -0.6, -0.1 }, Waist = { 0, -20, 0 }, RightHand = { 1.1, 3.4, 0.6, 1, 0, 0.7 } }
		),
	},
	{ 6, TOWER, "In" },
	{ 10, with(TOWER, { Root = { -28, 48, 0, 0, -0.6, -1.1 } }), "Out" },
	{ 34, READY, "InOut" },
}, { Contact = 6, Face = "Shout" })
-- The horse: over the top and round, hooks an arm behind them and throws.
local GRABS = {
	Root = { -20, -50, 0, 0.1, -0.5, -0.8 },
	Waist = { -8, -26, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.8, 4.6, -2.5, 1, 0.4, -0.2 },
	LeftHand = { -0.4, 3.4, -2.3, -1, -0.2, 0 },
	LeftFoot = { -0.5, 0.8, 0, -40, 0 },
	RightFoot = { 0.5, -1.6, 0, 0, -10 },
}
local HURLS = {
	Root = { -30, 70, 0, 0, -0.6, -0.3 },
	Waist = { -16, 40, 0 },
	Look = { 0, 0, 0 },
	RightHand = { -1.2, 2.6, -1.9, 1, 0.2, 0 },
	LeftHand = { -1.8, 2.6, 0.2, -1, 0.2, 0.4 },
	LeftFoot = { -0.7, 0.5, 0, -30, 40 },
	RightFoot = { 0.6, -1.2, 0, 0, 30 },
}
local PlaysHorse = clip(38, {
	{
		0,
		with(GRABS, {
			Root = { 6, -20, 0, 0, 0.3, 0 },
			LeftLeg = { 84, 0, -4, -110, 0 },
			RightLeg = { 20, 0, 4, -80, -30 },
			RightHand = { 1.4, 5.6, -0.6, 1, 0, 0.3 },
		}),
	},
	{ 6, GRABS, "In" },
	{ 13, HURLS, "In" },
	{ 18, with(HURLS, { Root = { -32, 84, 0, 0, -0.64, -0.3 } }), "Out" },
	{ 38, READY, "InOut" },
}, { Contact = 6, Face = "Smug" })
-- Called. She has nothing in her hand and nowhere to put it.
local CAUGHT = {
	Root = { 14, -6, 0, 0, -0.34, 0.5 },
	Waist = { 10, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -1.4, 3.8, -1.2, -1, -0.4, 0.2 },
	RightHand = { 1.4, 3.9, -1.1, 1, -0.4, 0.2 },
	LeftWrist = { -60, 0, 0 },
	RightWrist = { -60, 0, 0 },
	LeftFoot = { -0.6, -0.6, 0, 20, 14 },
	RightFoot = { 0.6, 0.9, 0, -20, -20 },
}
local BluffCalled = clip(54, {
	{ 0, with(CAUGHT, { Root = { -10, -10, 0, 0, -0.4, 0 } }) },
	{ 6, CAUGHT, "Out" },
	{
		16,
		with(CAUGHT, { Root = { 10, 6, 5, 0.1, -0.36, 0.5 }, LeftHand = { -1.6, 3.6, -0.9, -1, -0.4, 0.2 } }),
		"InOut",
	},
	{
		26,
		with(CAUGHT, { Root = { 12, -10, -5, -0.1, -0.36, 0.5 }, RightHand = { 1.6, 3.6, -0.9, 1, -0.4, 0.2 } }),
		"InOut",
	},
	{
		38,
		with(CAUGHT, {
			Root = { 4, 0, 0, 0, -0.3, 0.3 },
			LeftHand = { -1.4, 3.4, -0.6, -1, -0.2, 0.3 },
			RightHand = { 1.4, 3.4, -0.6, 1, -0.2, 0.3 },
		}),
		"InOut",
	},
	{ 54, READY, "InOut" },
}, { Faces = { { 0, "Shock" }, { 32, "Hurt" }, { 48, "Calm" } } })

------------------------------------------------------------------------------------------------
-- Every Card
------------------------------------------------------------------------------------------------

local GATHERS = {
	Root = { 10, 20, 0, 0, -0.5, 0.45 },
	Waist = { 12, 10, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.5, 2.95, -0.85, -1, -0.3, 0.4 },
	RightHand = { 0.5, 2.95, -0.85, 1, -0.3, 0.4 },
	LeftWrist = { 70, 0, 0 },
	RightWrist = { 70, 0, 0 },
	LeftFoot = { -0.6, -0.5, 0, 0, 14 },
	RightFoot = { 0.6, 1.0, 0, -30, -20 },
}
local ALL_OF_IT = {
	Root = { -34, 0, 0, 0, -0.62, -1.0 },
	Waist = { -8, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.4, 4.2, -2.95, -1, 0, 0.1 },
	RightHand = { 0.4, 4.2, -2.95, 1, 0, 0.1 },
	LeftWrist = { 86, 0, 0 },
	RightWrist = { 86, 0, 0 },
	LeftFoot = { -0.5, -1.7, 0, 0, 6 },
	RightFoot = { 0.5, 1.5, 0, -60, -8 },
}
local EveryCard = clip(58, {
	{ 0, READY },
	{ 10, GATHERS, "Out" },
	{ 19, with(GATHERS, { Root = { 14, 24, 0, 0, -0.62, 0.55 } }), "InOut" },
	{ 24, ALL_OF_IT, "In" },
	{ 30, with(ALL_OF_IT, { Root = { -37, 0, 0, 0, -0.68, -1.15 } }), "Out" },
	{
		42,
		with(ALL_OF_IT, {
			Root = { -26, 0, 0, 0, -0.5, -0.8 },
			Look = { 6, 0, 0 },
			LeftHand = { -1.0, 3.5, -2.3, -1, 0, 0.1 },
			RightHand = { 1.0, 3.5, -2.3, 1, 0, 0.1 },
		}),
		"InOut",
	},
	{ 58, READY, "InOut" },
}, { Contact = 24, Faces = { { 0, "Calm" }, { 16, "Fierce" }, { 23, "Shout" }, { 44, "Smug" } } })

return {
	CardTrick = CardTrick,
	TheBluff = TheBluff,
	BluffOther = TheBluff,
	PlaysTower = PlaysTower,
	PlaysHorse = PlaysHorse,
	BluffCalled = BluffCalled,
	EveryCard = EveryCard,
}
