--!nonstrict
-- Shared poses: awakening, winning, being looked at. How they are written down: Anim/Clip, Anim/Posture.

local Clip = require("../Clip")
local GUARD = require("./Guard")
local Posture = require("../Posture")

local clip = Clip.new
local with = Posture.with

local Awaken = clip(60, {
	{
		0,
		with(GUARD, {
			Root = { -26, 0, 0, 0, -0.8, 0 },
			Waist = { -30, 0, 0 },
			Look = { -30, 0, 0 },
			LeftHand = { -0.7, 2.2, -0.7 },
			RightHand = { 0.7, 2.2, -0.7 },
		}),
	},
	{
		18,
		{
			Root = { 8, 0, 0, 0, -0.1, 0 },
			Waist = { 18, 0, 0 },
			Look = { 18, 0, 0 },
			LeftArm = { 20, 0, -78, 30 },
			RightArm = { 20, 0, 78, 30 },
			LeftFoot = { -0.85, -0.1, 0, 0, 16 },
			RightFoot = { 0.85, 0.1, 0, 0, -16 },
		},
		"In",
	},
	{ 60, GUARD, "InOut" },
}, { Faces = { { 0, "Shut" }, { 16, "Shout" }, { 48, "Calm" } } })

local PROUD = {
	Root = { 2, 0, 0, 0, -0.02, 0 },
	Waist = { 6, -8, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { -1.05, 2.75, -0.25, -1, 0, 0.4 },
	RightHand = { 1.05, 2.75, -0.25, 1, 0, 0.4 },
	LeftFoot = { -0.65, 0, 0, 0, 12 },
	RightFoot = { 0.65, 0.05, 0, 0, -12 },
}

local Win = clip(80, {
	{ 0, GUARD },
	{ 20, with(PROUD, { RightHand = { 0.7, 6, -0.4, 0.8, -0.6, 0 } }), "Over" },
	{ 50, with(PROUD, { RightHand = { 0.72, 5.9, -0.5, 0.8, -0.6, 0 } }), "InOut" },
	{ 80, PROUD, "InOut" },
}, { Face = "Grin" })

local Portrait = clip(120, {
	{ 0, PROUD, "Spline" },
	{ 60, with(PROUD, { Root = { 2, 0, 0, 0, -0.06, 0 }, Waist = { 8, -8, 0 } }), "Spline" },
}, { Looped = true })

-- Nothing at all: straight as a wooden piece.
local Statue = clip(1, {
	{ 0, { LeftArm = { 0, 0, -3, 4 }, RightArm = { 0, 0, 3, 4 } } },
}, { Looped = true, Face = "Shut" })

return {
	Awaken = Awaken,
	Win = Win,
	Portrait = Portrait,
	Statue = Statue,
}
