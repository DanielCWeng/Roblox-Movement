--!nonstrict
-- Versus the World: Chat Storm, THE ROOOOKS!, Discovered Attack, The Pin.

local Clip = require("../../../Anim/Clip")
local PADS = require("./Pads")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local BREATH = {
	Root = { 12, -20, 0, 0, -0.3, 0.25 },
	Waist = { 18, -10, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { -1.1, 3.6, 0.1, -1, 0, 0.6 },
	RightHand = { 1.3, 5.4, 0.2, 1, 0.2, 0.2 },
	LeftFoot = { -0.8, -0.6, 0, 0, 10 },
	RightFoot = { 0.85, 0.7, 0, 0, -30 },
}
local POINT = {
	Root = { -16, 44, 0, 0, -0.6, -0.55 },
	Waist = { -8, 26, 0 },
	Look = { -2, 0, 0 },
	RightHand = { 0.25, 4.45, -3.05, 1, -0.3, 0.1 },
	LeftHand = { -1.4, 3.2, 0.5, -1, 0, 0.6 },
	LeftFoot = { -0.85, -1.25, 0, 0, 14 },
	RightFoot = { 0.8, 1.05, 0, -30, 0 },
}
local storm = { { 0, PADS }, { 11, BREATH, "Out" }, { 17, POINT, "In" } }
for i = 0, 7 do -- the whole man shakes with what goes past him
	local side = if i % 2 == 0 then 1 else -1
	table.insert(storm, {
		22 + i * 5,
		with(POINT, {
			Root = { -16 + side * 1.5, 44 + side * 3, side * 1.5, 0, -0.6 - side * 0.03, -0.5 },
			RightHand = { 0.25, 4.45 + side * 0.1, -3, 1, -0.3, 0.1 },
		}),
		"InOut",
	})
end
table.insert(storm, { 64, with(POINT, { Root = { -26, 56, 0, 0, -0.68, -0.85 } }), "In" })
table.insert(storm, { 78, PADS, "InOut" })
local ChatStorm = clip(78, storm, { Contact = 17, Faces = { { 6, "Shut" }, { 15, "Shout" }, { 66, "Grin" } } })

-- One on each shoulder.
local CARRIES = {
	Root = { -6, 0, 0, 0, -0.75, 0 },
	Waist = { 8, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.25, 4.9, 0.1, -1, -0.4, -0.2 },
	RightHand = { 1.25, 4.9, 0.1, 1, -0.4, -0.2 },
	LeftFoot = { -0.95, -0.4, 0, 0, 16 },
	RightFoot = { 1, 0.5, 0, 0, -22 },
}
local HURL = {
	Root = { -26, 50, 0, 0, -0.7, -0.7 },
	Waist = { -12, 30, 0 },
	Look = { -2, 0, 0 },
	RightHand = { 0.2, 4, -3, 1, 0.1, 0 },
	LeftHand = { -1.35, 4.8, 0.35, -1, -0.4, -0.2 },
	LeftFoot = { -0.85, -1.2, 0, 0, 16 },
	RightFoot = { 0.75, 1.2, 0, -46, 10 },
}
local TOSS = {
	Root = { 14, -30, 0, 0, -0.15, -0.2 },
	Waist = { 20, -10, 0 },
	Look = { 26, 0, 0 },
	LeftHand = { -0.4, 6.2, -0.8, -1, -0.4, 0 },
	RightHand = { 1.1, 3, -0.3 },
	LeftFoot = { -0.8, -0.7, 0, 0, 10 },
	RightFoot = { 0.8, 0.7, 0, -40, -20 },
}
local DoubleRook = clip(72, {
	{ 0, PADS },
	{ 9, CARRIES, "Out" },
	{ 18, with(CARRIES, { Root = { 6, -36, 0, 0, -0.8, 0.3 }, RightHand = { 1.4, 5.1, 0.7, 1, 0, 0.2 } }), "InOut" },
	{ 23, HURL, "In" },
	{ 28, with(HURL, { Root = { -28, 58, 0, 0, -0.74, -0.75 } }), "Out" },
	{
		35,
		with(TOSS, { Root = { -24, -20, 0, 0, -0.9, 0 }, LeftHand = { -1, 3.2, 0.2, -1, 0, 0.4 }, Look = { 6, 0, 0 } }),
		"InOut",
	},
	{ 41, TOSS, "In" },
	{ 56, with(TOSS, { LeftHand = { -0.6, 6, -0.7, -1, -0.4, 0 } }), "Out" },
	{ 72, PADS, "InOut" },
}, { Contact = 23, Faces = { { 6, "Shout" }, { 44, "Smug" }, { 62, "Calm" } } })

-- Steps aside and presents, bowing, what stood behind him.
local BOW = {
	Root = { -24, -34, 0, 0, -0.5, 0.15 },
	Waist = { -22, 0, 0 },
	Look = { 0, 26, 0 },
	LeftHand = { -0.35, 3.1, -0.7, -1, -0.2, 0.3 },
	RightHand = { 2.5, 4.35, -1.1, 0.6, -1, 0.2 },
	RightWrist = { 0, 0, 40 },
	LeftFoot = { -0.55, -0.55, 0, 0, 0 },
	RightFoot = { 0.85, 0.85, 0, 0, -40 },
}
local DiscoveredAttack = clip(42, {
	{ 0, PADS },
	{
		5,
		with(
			PADS,
			{ Root = { -20, -20, -18, 0, -0.85, 0 }, RightHand = { 1.7, 3.6, -0.6 }, LeftHand = { -1.6, 3.4, -0.4 } }
		),
		"Out",
	},
	{ 15, BOW, "InOut" },
	{ 19, with(BOW, { Root = { -28, -34, 0, 0, -0.55, 0.15 }, RightHand = { 2.6, 4.6, -1.2, 0.6, -1, 0.2 } }), "Out" },
	{ 30, with(BOW, { Look = { 4, 30, 0 } }), "InOut" },
	{ 42, PADS, "InOut" },
}, { Contact = 19, Faces = { { 5, "Smug" }, { 18, "Grin" } } })

-- The pointer: wound up like a javelin, then level in front of him like a lance while he runs (19 to 35), and into the floor.
local JAVELIN = {
	Root = { 14, -68, 0, 0, -0.5, 0.2 },
	Waist = { 14, -20, 0 },
	Look = { -4, 0, 0 },
	RightHand = { 1.5, 5.7, 1.0, 1, 0, 0.3 },
	LeftHand = { -0.9, 4.6, -2, -1, -0.4, 0 },
	LeftFoot = { -0.7, -1.2, 0.2, 14, -20 },
	RightFoot = { 0.8, 0.9, 0, 0, -60 },
}
local DRIVEN = {
	Root = { -44, 26, 0, 0, -1, -0.8 },
	Waist = { -26, 16, 0 },
	Look = { -14, 0, 0 },
	RightHand = { 0.2, 1.75, -2.85, 1, 0.3, 0 },
	LeftHand = { -0.15, 2.4, -2.5, -1, 0.2, 0 },
	LeftFoot = { -0.85, -1.45, 0, 0, 10 },
	RightFoot = { 0.8, 1, 0, -46, 6 },
}
local LANCE = {
	Root = { -30, -24, 0, 0, -0.55, -0.4 },
	Waist = { -8, -10, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.95, 3.3, -0.7, 1, 0, 0.8 },
	LeftHand = { 0.35, 3.5, -1.9, -0.8, -0.5, 0.2 },
	LeftLeg = { 84, 0, -4, -78, 10 },
	RightLeg = { -40, 0, 6, -34, -40 },
}
local STRIDE = with(LANCE, {
	Root = { -30, -18, 0, 0, -0.4, -0.4 },
	LeftLeg = { -38, 0, -4, -40, -40 },
	RightLeg = { 82, 0, 6, -80, 10 },
})
local ThePin = clip(49, {
	{ 0, PADS },
	{ 9, JAVELIN, "Out" },
	{ 15, with(JAVELIN, { Root = { 18, -74, 0, 0, -0.4, 0.1 }, RightHand = { 1.4, 6, 1.15, 1, 0, 0.3 } }), "Linear" },
	{ 19, LANCE, "In" },
	{ 23, STRIDE, "InOut" },
	{ 27, LANCE, "InOut" },
	{ 31, STRIDE, "InOut" },
	{ 35, LANCE, "InOut" },
	{ 39, DRIVEN, "In" },
	{ 49, PADS, "InOut" },
}, { Contact = 19, Faces = { { 9, "Smug" }, { 17, "Shout" }, { 42, "Calm" } } })

return {
	ChatStorm = ChatStorm,
	DoubleRook = DoubleRook,
	DiscoveredAttack = DiscoveredAttack,
	ThePin = ThePin,
}
