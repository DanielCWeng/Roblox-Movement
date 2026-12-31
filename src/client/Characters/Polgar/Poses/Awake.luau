--!nonstrict
-- Polgar's awakened moves that aren't a longer version of a normal one. Frames are those of shared/Characters/Polgar.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- Thirteen Rounds: off on a cord at 9, six cuts from 16 to 61. Each one is another pose, there at once
------------------------------------------------------------------------------------------------

local GOES = {
	Root = { -60, -20, 0, 0, -0.2, -0.4 },
	Waist = { 10, -10, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { -1.6, 3.6, 0.9, -1, 0.4, 0 },
	RightHand = { 1.7, 3.6, 0.9, 1, 0.4, 0 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -72, 0, 0 },
	LeftFoot = { -0.4, -0.3, 0.6, -20, 0 },
	RightFoot = { 0.4, 2.0, 0.7, -70, 0 },
}
local CUTS = {
	{ -- low, from the left
		Root = { -30, 70, 0, 0, -0.8, -0.6 },
		Waist = { -8, 26, 0 },
		LeftHand = { -2.1, 2.6, -1.0, -1, 0, 0.3 },
		RightHand = { 0.9, 3.2, -0.6, 1, 0, 0.6 },
		LeftFoot = { -0.6, -1.3, 0, 0, 20 },
		RightFoot = { 0.6, 1.3, 0, -50, -10 },
	},
	{ -- high, turning away
		Root = { 10, -80, 0, 0, 0.3, -0.4 },
		Waist = { 12, -30, 0 },
		LeftHand = { -0.8, 3.6, -1.0, -1, 0, 0.4 },
		RightHand = { 1.7, 5.9, -0.9, 1, 0, 0 },
		LeftLeg = { 60, 0, -2, -90, -30 },
		RightLeg = { -10, 0, 2, -20, -46 },
	},
	{ -- both, straight down
		Root = { -40, 0, 0, 0, -0.5, -0.9 },
		Waist = { -14, 0, 0 },
		LeftHand = { -0.5, 2.7, -2.4, -1, 0, 0.3 },
		RightHand = { 0.5, 2.7, -2.4, 1, 0, 0.3 },
		LeftFoot = { -0.5, -1.5, 0, 0, 6 },
		RightFoot = { 0.5, 1.2, 0, -52, -8 },
	},
}
local rounds = {
	{ 0, READY },
	{ 7, with(READY, { Root = { -26, -40, 0, 0, -0.7, 0.1 }, Waist = { -8, -20, 0 }, Look = { 0, 0, 0 } }), "Out" },
	{ 10, GOES, "In" },
}
for i = 0, 5 do
	local cut = with(CUTS[i % 3 + 1], {
		Look = { 0, 0, 0 },
		LeftWrist = { -76, 0, 0 },
		RightWrist = { -76, 0, 0 },
	})
	if i >= 3 then
		cut = Posture.mirror(cut)
	end
	table.insert(rounds, { 16 + i * 9, cut, if i == 0 then "In" else "Out" })
	table.insert(rounds, { 22 + i * 9, cut, "Linear" })
end
table.insert(rounds, { 85, READY, "InOut" })
local ThirteenRounds =
	clip(85, rounds, { Contact = 16, Faces = { { 0, "Smug" }, { 10, "Fierce" }, { 58, "Shout" }, { 72, "Calm" } } })

------------------------------------------------------------------------------------------------
-- The Whole Street: four cords at 15, and at 31 all of them come home
------------------------------------------------------------------------------------------------

local FAN = {
	Root = { -14, 0, 0, 0, -0.35, -0.5 },
	Waist = { 8, 0, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -1.7, 4.6, -1.9, -1, -0.1, 0.2 },
	RightHand = { 1.7, 4.6, -1.9, 1, -0.1, 0.2 },
	LeftWrist = { -30, 0, 0 },
	RightWrist = { -30, 0, 0 },
	LeftFoot = { -0.7, -1.0, 0, 0, 12 },
	RightFoot = { 0.75, 0.9, 0, -30, -20 },
}
local CROSSED = with(FAN, {
	Root = { -30, 0, 0, 0, -0.9, 0.5 },
	Waist = { -16, 0, 0 },
	LeftHand = { 0.9, 2.9, -1.0, -1, 0.1, -0.3 },
	RightHand = { -0.9, 3.2, -1.2, 1, 0.1, -0.3 },
	LeftWrist = { 30, 0, 0 },
	RightWrist = { 30, 0, 0 },
})
local OPENS = with(FAN, {
	Root = { -16, 0, 0, 0, -0.5, -0.5 },
	Waist = { 10, 0, 0 },
	LeftHand = { -2.3, 4.3, -0.6, -1, 0, 0.2 },
	RightHand = { 2.3, 4.3, -0.6, 1, 0, 0.2 },
	LeftWrist = { -80, 0, 0 },
	RightWrist = { -80, 0, 0 },
})
local WholeStreet = clip(50, {
	{ 0, READY },
	{ 8, with(CROSSED, { Root = { -16, 0, 0, 0, -0.6, 0.2 } }), "Out" },
	{ 15, FAN, "In" },
	{ 19, FAN, "Linear" },
	{ 27, CROSSED, "InOut" },
	{ 31, OPENS, "In" },
	{ 36, with(OPENS, { Root = { -12, 0, 0, 0, -0.52, -0.55 } }), "Out" },
	{ 50, READY, "InOut" },
}, { Contact = 15, Faces = { { 0, "Smug" }, { 14, "Calm" }, { 27, "Shout" }, { 42, "Calm" } } })

------------------------------------------------------------------------------------------------
-- Everything Is a Threat: lays the threads at 20, holds them like reins, and closes both fists at 60
------------------------------------------------------------------------------------------------

local SOWS = {
	Root = { -36, 0, 0, 0, -1.05, 0 },
	Waist = { -16, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.7, 1.1, -1.5, -1, 0.2, 0.2 },
	RightHand = { 1.7, 1.1, -1.5, 1, 0.2, 0.2 },
	LeftWrist = { 30, 0, 0 },
	RightWrist = { 30, 0, 0 },
	LeftFoot = { -0.7, -0.8, 0, 0, 14 },
	RightFoot = { 0.75, 0.8, 0, -40, -18 },
}
local REINS = {
	Root = { -6, 0, 0, 0, -0.45, 0.2 },
	Waist = { 0, 0, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -1.3, 3.3, -1.5, -1, 0, 0.3 },
	RightHand = { 1.3, 3.3, -1.5, 1, 0, 0.3 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.7, -0.8, 0, 0, 14 },
	RightFoot = { 0.75, 0.8, 0, -20, -18 },
}
local SNAPS = with(REINS, {
	Root = { 6, 0, 0, 0, -0.7, 0.5 },
	Waist = { 6, 0, 0 },
	LeftHand = { -0.75, 4.7, -0.9, -1, -0.2, 0.3 },
	RightHand = { 0.75, 4.7, -0.9, 1, -0.2, 0.3 },
	LeftWrist = { 40, 0, 0 },
	RightWrist = { 40, 0, 0 },
})
local WebOfThreats = clip(82, {
	{ 0, READY },
	{
		12,
		with(REINS, { Root = { 6, 0, 0, 0, -0.1, 0 }, LeftHand = { -1.6, 5.6, -0.8 }, RightHand = { 1.6, 5.6, -0.8 } }),
		"Out",
	},
	{ 20, SOWS, "In" },
	{ 30, REINS, "InOut" },
	{ 44, with(REINS, { Root = { -7, 0, 0, 0, -0.5, 0.24 } }), "InOut" },
	{
		56,
		with(REINS, {
			Root = { -10, 0, 0, 0, -0.55, 0.1 },
			LeftHand = { -1.45, 3.1, -1.9, -1, 0, 0.3 },
			RightHand = { 1.45, 3.1, -1.9, 1, 0, 0.3 },
		}),
		"InOut",
	},
	{ 60, SNAPS, "In" },
	{ 66, with(SNAPS, { Root = { 8, 0, 0, 0, -0.66, 0.55 } }), "Out" },
	{ 82, READY, "InOut" },
}, { Contact = 20, Faces = { { 0, "Calm" }, { 18, "Fierce" }, { 30, "Smug" }, { 59, "Shout" }, { 72, "Calm" } } })

return { ThirteenRounds = ThirteenRounds, WholeStreet = WholeStreet, WebOfThreats = WebOfThreats }
