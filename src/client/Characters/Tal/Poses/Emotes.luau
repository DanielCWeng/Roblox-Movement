--!nonstrict
-- Tal's emotes. What he holds is in ../Emotes, which follows these frames.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- Bigger Glasses: somebody has come in dark glasses. He has some as well. And others. And others.
local PUTS_ON = with(READY, {
	Root = { 0, 0, 0, 0, -0.08, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -0.55, 4.6, -1.15, -1, -0.2, 0.2 },
	RightHand = { 0.55, 4.6, -1.15, 1, -0.2, 0.2 },
	LeftWrist = { 20, 0, 0 },
	RightWrist = { 20, 0, 0 },
})
local LOOKS_COOL = with(READY, {
	Root = { 4, -12, 0, 0, -0.08, 0 },
	Waist = { 6, 0, 0 },
	Look = { 6, 0, 8 },
	LeftHand = { -0.9, 2.9, -0.5, -1, 0, 0.5 },
	RightHand = { 0.9, 2.9, -0.5, 1, 0, 0.5 },
})
local FETCHES = with(READY, {
	Root = { -4, 16, 0, 0, -0.1, 0 },
	RightHand = { -0.2, 3.7, -0.85, 1, 0.1, 0.4 },
	Look = { -16, 0, 0 },
})
local glasses = { { 0, READY } }
for i = 0, 2 do
	local from = i * 60
	table.insert(glasses, { from + 12, FETCHES, "InOut" })
	table.insert(glasses, { from + 24, PUTS_ON, "InOut" })
	table.insert(glasses, { from + 30, PUTS_ON, "Linear" })
	table.insert(glasses, { from + 38, LOOKS_COOL, "Out" })
	table.insert(glasses, { from + 54, with(LOOKS_COOL, { Look = { 6, 0, -8 } }), "InOut" })
end
-- The third pair is so heavy that his head goes down with it.
table.insert(glasses, { 186, with(LOOKS_COOL, { Root = { -10, 0, 0, 0, -0.2, 0 }, Look = { -34, 0, 0 } }), "In" })
table.insert(glasses, { 200, with(PUTS_ON, { Look = { 0, 0, 0 } }), "InOut" })
table.insert(glasses, { 226, with(PUTS_ON, { Look = { 0, 0, 0 } }), "Linear" })
table.insert(glasses, { 240, READY, "InOut" })
local BiggerGlasses = clip(240, glasses, {
	Faces = {
		{ 0, "Calm" },
		{ 34, "Smug" },
		{ 72, "Calm" },
		{ 94, "Smug" },
		{ 132, "Calm" },
		{ 154, "Grin" },
		{ 184, "Shock" },
	},
})

-- Pick a Card: a fan of them, one drawn, turned round: it stands up on his hand.
local FAN = with(READY, {
	Root = { 2, 8, 0, 0, -0.08, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.5, 3.9, -1.7, -1, 0, 0.3 },
	RightHand = { 0.5, 3.7, -1.5, 1, 0, 0.3 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 30, 0, 0 },
})
local PickACard = clip(210, {
	{ 0, READY },
	{ 16, FAN, "InOut" },
	{ 26, with(FAN, { RightHand = { 1.2, 3.8, -1.3, 1, 0, 0.3 } }), "Out" },
	{ 66, with(FAN, { RightHand = { 1.2, 3.8, -1.3, 1, 0, 0.3 }, Look = { 0, 0, -10 } }), "InOut" },
	{ 78, with(FAN, { RightHand = { -0.3, 4.5, -1.75, 1, 0, 0.2 } }), "InOut" },
	{ 90, with(FAN, { RightHand = { 0.7, 4.5, -1.7, 1, 0, 0.2 }, Look = { 0, -12, 0 } }), "Out" },
	{
		116,
		with(FAN, { RightHand = { 0.7, 4.5, -1.7, 1, 0, 0.2 }, RightWrist = { 10, 0, 0 }, Look = { 0, 0, 0 } }),
		"InOut",
	},
	{
		126,
		with(FAN, { RightHand = { 0.75, 3.9, -1.8, 1, 0, 0.2 }, RightWrist = { 86, 0, 0 }, Look = { -10, 0, 0 } }),
		"In",
	},
	{
		186,
		with(FAN, { RightHand = { 0.75, 4.0, -1.8, 1, 0, 0.2 }, RightWrist = { 86, 0, 0 }, Look = { 0, 0, -10 } }),
		"InOut",
	},
	{ 210, READY, "InOut" },
}, { Faces = { { 0, "Calm" }, { 20, "Smug" }, { 88, "Calm" }, { 124, "Grin" }, { 200, "Calm" } } })

-- Forty Minutes: chin on his hand, and nobody knows what about.
local THINKS = with(READY, {
	Root = { -4, 0, 0, 0, -0.12, 0 },
	Waist = { -8, 0, 0 },
	Look = { 12, 14, -8 },
	RightHand = { 0.22, 4.1, -0.95, 1, -0.4, 0.2 },
	LeftHand = { 0.3, 3.05, -0.95, -1, 0, 0.2 },
	RightWrist = { 40, 0, -20 },
	LeftWrist = { 0, 0, 60 },
})
local ThinksOfHippo = clip(360, {
	{ 0, THINKS },
	{ 80, with(THINKS, { Look = { 16, 10, -10 } }), "InOut" },
	{ 150, with(THINKS, { Look = { 16, -10, 8 } }), "InOut" },
	{ 230, with(THINKS, { Look = { 10, -14, 8 } }), "InOut" },
	{ 280, with(THINKS, { Look = { 0, 0, 0 }, RightHand = { 0.4, 4.0, -1.2, 1, -0.4, 0.2 } }), "InOut" },
	{ 360, THINKS, "InOut" },
}, {
	Looped = true,
	Faces = { { 0, "Calm" }, { 90, "Mutter" }, { 120, "Calm" }, { 270, "Shock" }, { 300, "Shut" }, { 340, "Calm" } },
})

-- Gone: he covers himself, sinks, and the cape lies on the floor. Then it gets up again.
local COVERS = with(READY, {
	Root = { -6, 0, 0, 0, -0.2, 0 },
	LeftHand = { 0.35, 4.6, -1.05, -1, 0.2, 0 },
	RightHand = { -0.35, 4.4, -1.1, 1, 0.2, 0 },
	LeftWrist = { 0, 0, 50 },
	RightWrist = { 0, 0, -50 },
	Look = { -10, 0, 0 },
})
local FLAT = with(COVERS, {
	Root = { -50, 0, 0, 0, -1.7, 0.2 },
	Waist = { -44, 0, 0 },
	Look = { -60, 0, 0 },
	LeftHand = { -0.3, 0.6, -0.8, -1, 0, 0.2 },
	RightHand = { 0.3, 0.6, -0.8, 1, 0, 0.2 },
})
local WIDE = with(READY, {
	Root = { 6, 0, 0, 0, 0, 0 },
	Waist = { 10, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.2, 4.9, -0.6, -1, 0, 0.3 },
	RightHand = { 2.2, 4.9, -0.6, 1, 0, 0.3 },
	LeftWrist = { 30, 0, 0 },
	RightWrist = { 30, 0, 0 },
})
local Gone = clip(200, {
	{ 0, READY },
	{ 14, WIDE, "Out" },
	{ 26, COVERS, "In" },
	{ 34, FLAT, "In" },
	{ 128, FLAT, "Linear" },
	{ 140, WIDE, "Out" },
	{ 170, with(WIDE, { Look = { 0, 0, -8 } }), "InOut" },
	{ 200, READY, "InOut" },
}, { Faces = { { 0, "Smug" }, { 24, "Shut" }, { 138, "Grin" }, { 190, "Calm" } } })

return {
	BiggerGlasses = BiggerGlasses,
	PickACard = PickACard,
	ThinksOfHippo = ThinksOfHippo,
	Gone = Gone,
}
