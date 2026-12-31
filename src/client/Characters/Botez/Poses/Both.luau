--!nonstrict
--[[
	What the two do together: the clap, the queen over their heads, and everything of the awakened kit. Contact frames are
	the startups in the data.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Ready = require("./Ready")

local clip, with = Clip.new, Posture.with
local YOUNGER, ELDER = Ready.Younger, Ready.Elder
local STEPS_IN, STRIKES = Ready.StepsIn, Ready.Strikes

------------------------------------------------------------------------------------------------
-- The clap: wide open, shut, and she who opens her hands again is the other one
------------------------------------------------------------------------------------------------

local OPEN = {
	Root = { 2, 0, 0, 0, -0.2, 0.05 },
	Waist = { 4, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.75, 3.85, -1.2, -1, -0.5, 0.3 },
	RightHand = { 1.75, 3.85, -1.2, 1, -0.5, 0.3 },
	LeftWrist = { 0, 0, 60 },
	RightWrist = { 0, 0, -60 },
	LeftFoot = { -0.6, -0.5, 0, 0, 12 },
	RightFoot = { 0.6, 0.5, 0, -14, -18 },
}
local SHUT = with(OPEN, {
	Root = { -10, 0, 0, 0, -0.36, -0.15 },
	Waist = { -6, 0, 0 },
	LeftHand = { -0.17, 3.5, -1.72, -1, -0.4, 0.1 },
	RightHand = { 0.17, 3.5, -1.72, 1, -0.4, 0.1 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
})
local function clap(ready)
	return clip(16, {
		{
			0,
			with(OPEN, { LeftHand = { -1.2, 3.6, -1.3, -1, -0.5, 0.3 }, RightHand = { 1.2, 3.6, -1.3, 1, -0.5, 0.3 } }),
		},
		{ 2, OPEN, "Out" },
		{ 4, SHUT, "In" },
		{ 9, with(SHUT, { Root = { -11, 0, 0, 0, -0.4, -0.18 } }), "Out" },
		{ 16, ready, "InOut" },
	}, { Contact = 4, Face = "Grin" })
end
-- Held: hands together, looking through them at whoever it is going to be.
local HOLDS = with(SHUT, {
	Root = { -6, 0, 0, 0, -0.44, 0 },
	LeftHand = { -0.17, 3.95, -1.6, -1, -0.4, 0.1 },
	RightHand = { 0.17, 3.95, -1.6, 1, -0.4, 0.1 },
	LeftWrist = { 30, 0, 0 },
	RightWrist = { 30, 0, 0 },
})
local ClapOther = clip(31, {
	{ 0, SHUT },
	{ 6, HOLDS, "Out" },
	{ 14, with(HOLDS, { Root = { -8, 0, 0, 0, -0.52, 0.02 } }), "InOut" },
	{ 17, OPEN, "Out" },
	{ 20, SHUT, "In" },
	{ 31, YOUNGER, "InOut" },
}, { Contact = 20, Faces = { { 0, "Smug" }, { 19, "Grin" } } })

------------------------------------------------------------------------------------------------
-- The Gambit: she is bigger than they are, and she goes over the shoulder
------------------------------------------------------------------------------------------------

local LIFTS = {
	Root = { -30, 0, 0, 0, -0.95, 0.1 },
	Waist = { -16, 0, 0 },
	Look = { 10, 0, 0 },
	LeftHand = { -0.7, 2.6, -1.8, -1, 0, 0.3 },
	RightHand = { 0.7, 2.6, -1.8, 1, 0, 0.3 },
	LeftFoot = { -0.8, -0.5, 0, 0, 20 },
	RightFoot = { 0.8, 0.5, 0, 0, -20 },
}
local OVERHEAD = {
	Root = { 14, 14, 0, 0, -0.4, 0.2 },
	Waist = { 16, 8, 0 },
	Look = { 6, 0, 0 },
	LeftHand = { -0.75, 6.05, 0.3, -1, 0, -0.2 },
	RightHand = { 0.75, 6.05, 0.3, 1, 0, -0.2 },
	LeftWrist = { 80, 0, 0 },
	RightWrist = { 80, 0, 0 },
	LeftFoot = { -0.7, -0.8, 0, 0, 14 },
	RightFoot = { 0.7, 0.9, 0, -20, -24 },
}
local THROWS = {
	Root = { -44, 0, 0, 0, -0.55, -1.0 },
	Waist = { -20, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.7, 3.6, -3.0, -1, 0, 0 },
	RightHand = { 0.7, 3.6, -3.0, 1, 0, 0 },
	LeftWrist = { 60, 0, 0 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.5, -1.8, 0, 0, 6 },
	RightFoot = { 0.55, 1.2, 0.3, -70, -8 },
}
local function gambit(ready)
	return clip(64, {
		{ 0, ready },
		{ 8, LIFTS, "Out" },
		{ 18, OVERHEAD, "InOut" },
		{ 24, with(OVERHEAD, { Root = { 12, 10, 5, 0.12, -0.44, 0.2 } }), "InOut" }, -- she is heavy
		{ 29, with(OVERHEAD, { Root = { 24, 18, -3, 0, -0.5, 0.45 } }), "InOut" },
		{ 34, THROWS, "In" },
		{ 40, with(THROWS, { Root = { -50, 0, 0, 0, -0.6, -1.15 } }), "Out" },
		{ 64, ready, "InOut" },
	}, { Contact = 34, Faces = { { 0, "Fierce" }, { 16, "Hurt" }, { 32, "Shout" } } })
end
-- With somebody else's queen on the shoulders: the arms only, the legs walk.
local Carry = clip(40, {
	{ 0, OVERHEAD },
	{ 20, with(OVERHEAD, { Root = { 12, 10, 3, 0.05, -0.46, 0.2 } }), "InOut" },
	{ 40, OVERHEAD, "InOut" },
}, { Looped = true, Face = "Grin" })

------------------------------------------------------------------------------------------------
-- Awakened
------------------------------------------------------------------------------------------------

-- A long step in with the shoulder, then the pair of them close like a door.
local SCOOPS = {
	Root = { 14, -30, 0, 0, 0.2, -0.45 },
	Waist = { 14, -20, 0 },
	Look = { 18, 0, 0 },
	LeftHand = { -0.1, 5.7, -1.8, -1, -0.5, -0.3 },
	RightHand = { 1.3, 3.4, 0.2, 1, 0, 0.6 },
	LeftFoot = { -0.5, -0.7, 0.1, -44, 10 },
	RightFoot = { 0.6, 0.7, 0.1, -60, -14 },
}
local BothSides = clip(64, {
	{ 0, YOUNGER },
	{ 14, STEPS_IN, "Out" },
	{ 22, STRIKES, "In" },
	{ 27, with(STRIKES, { Root = { -27, 54, 0, 0, -0.54, -0.95 } }), "Out" },
	{
		36,
		with(STEPS_IN, { Root = { -34, 10, 0, 0, -0.95, -0.4 }, LeftHand = { -0.9, 2.3, -0.6, -1, 0, 0.5 } }),
		"InOut",
	},
	{ 42, SCOOPS, "In" },
	{ 48, with(SCOOPS, { Root = { 18, -44, 0, 0, 0.36, -0.4 } }), "Out" },
	{ 64, YOUNGER, "InOut" },
}, { Contact = 22, Faces = { { 0, "Fierce" }, { 40, "Shout" }, { 54, "Grin" } } })

-- Round once with her sister by both hands, and let go.
local HOLDS_HER = {
	Root = { 10, -60, 0, 0, -0.5, 0.2 },
	Waist = { 6, -20, 0 },
	Look = { 0, 30, 0 },
	LeftHand = { -0.4, 3.6, -1.9, -1, -0.1, 0.1 },
	RightHand = { 0.4, 3.6, -1.9, 1, -0.1, 0.1 },
	LeftFoot = { -0.7, -0.5, 0, 0, 20 },
	RightFoot = { 0.7, 0.5, 0, -20, -20 },
}
local LETS_GO = {
	Root = { -24, 20, 0, 0, -0.5, -0.6 },
	Waist = { -8, 10, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.5, 4.8, -2.8, -1, 0, 0 },
	RightHand = { 0.5, 4.8, -2.8, 1, 0, 0 },
	LeftWrist = { 80, 0, 0 },
	RightWrist = { 80, 0, 0 },
	LeftFoot = { -0.5, -1.4, 0, 0, 8 },
	RightFoot = { 0.6, 1.1, 0, -56, -10 },
}
local CatchHer = clip(46, {
	{ 0, YOUNGER },
	{ 6, HOLDS_HER, "Out" },
	{ 16, with(HOLDS_HER, { Spin = { -300 } }), "In" },
	{ 22, LETS_GO, "Out" },
	{ 28, with(LETS_GO, { Root = { -28, 20, 0, 0, -0.55, -0.7 } }), "Out" },
	{ 46, YOUNGER, "InOut" },
}, { Contact = 22, Faces = { { 0, "Grin" }, { 20, "Shout" } } })

-- At the decks again, but with both hands and the whole back: down on every beat.
local PULLS = {
	Root = { 8, 0, 0, 0, -0.1, 0.2 },
	Waist = { 10, 0, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { -1.0, 5.6, -0.9, -1, 0, 0.1 },
	RightHand = { 1.0, 5.6, -0.9, 1, 0, 0.1 },
	LeftFoot = { -0.65, -0.3, 0, 0, 12 },
	RightFoot = { 0.65, 0.3, 0, -10, -14 },
}
local SLAMS = {
	Root = { -30, 0, 0, 0, -0.62, -0.15 },
	Waist = { -20, 0, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { -0.72, 3.0, -1.9, -1, 0.2, 0.2 },
	RightHand = { 0.72, 3.0, -1.9, 1, 0.2, 0.2 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.65, -0.6, 0, 0, 12 },
	RightFoot = { 0.65, 0.6, 0, -30, -14 },
}
local Remix = clip(70, {
	{ 0, YOUNGER },
	{ 10, SLAMS, "Out" },
	{ 21, PULLS, "Out" },
	{ 26, SLAMS, "In" },
	{ 41, with(PULLS, { Root = { 6, 8, 0, 0, -0.12, 0.2 } }), "Out" },
	{ 46, SLAMS, "In" },
	{ 56, with(SLAMS, { Root = { -26, 0, 0, 0, -0.55, -0.1 } }), "InOut" },
	{ 70, YOUNGER, "InOut" },
}, { Contact = 26, Faces = { { 0, "Grin" }, { 24, "Shout" }, { 34, "Grin" } } })

return {
	Clap = clap(YOUNGER),
	["Clap:Elder"] = clap(ELDER),
	YourTurn = clap(YOUNGER),
	["YourTurn:Elder"] = clap(ELDER),
	ClapOther = ClapOther,
	Gambit = gambit(YOUNGER),
	["Gambit:Elder"] = gambit(ELDER),
	DoubleGambit = gambit(YOUNGER),
	CarryQueen = Carry,
	BothSides = BothSides,
	CatchHer = CatchHer,
	Remix = Remix,
}
