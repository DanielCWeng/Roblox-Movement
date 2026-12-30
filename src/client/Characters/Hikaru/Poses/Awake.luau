--!nonstrict
-- Hikaru's awakened moves. Frames are those of shared/Characters/Hikaru.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- Fifteen Arrows: scribbles until 18, waits, and sweeps them off from 42 to 57
------------------------------------------------------------------------------------------------

local DRAWS = {
	Root = { -8, 0, 0, 0, -0.32, -0.1 },
	Waist = { -4, 0, 0 },
	Look = { -6, 0, 0 },
	LeftFoot = { -0.75, -0.4, 0, 0, 12 },
	RightFoot = { 0.8, 0.5, 0, -16, -20 },
}
local STROKES = { { -0.9, 4.9, 0.7, 3.4 }, { -0.2, 3.5, 1.2, 5.0 }, { -1.25, 4.1, 0.3, 4.3 }, { -0.4, 5.2, 1.0, 3.6 } }
local function stroke(i: number)
	local s = STROKES[i % #STROKES + 1]
	return with(DRAWS, {
		LeftHand = { s[1], s[2], -2.1, -1, -0.3, 0.2 },
		RightHand = { s[3], s[4], -2.1, 1, -0.3, 0.2 },
		Waist = { -4, if i % 2 == 0 then 8 else -8, 0 },
	})
end
local SPREAD = with(DRAWS, {
	Root = { -26, 0, 0, 0, -0.7, -0.3 },
	Waist = { -20, 0, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -1.5, 1.9, -1.9, -1, 0, 0.2 },
	RightHand = { 1.5, 1.9, -1.9, 1, 0, 0.2 },
	LeftWrist = { 60, 0, 0 },
	RightWrist = { 60, 0, 0 },
})
local storm = { { 0, READY } }
local at = 4
for i = 0, 5 do -- faster and faster
	table.insert(storm, { at, stroke(i), "InOut" })
	at += math.max(1.6, 4 - i * 0.6)
end
for _, key in
	{
		{ 19, SPREAD, "In" },
		{ 34, with(SPREAD, { Root = { -24, 0, 0, 0, -0.62, -0.25 } }), "Out" },
		{
			40,
			with(DRAWS, {
				Root = { -2, 40, 0, 0, -0.4, 0 },
				Waist = { 4, 34, 0 },
				RightHand = { -1.6, 4.3, -1.3, 1, 0, -0.3 },
				LeftHand = { -1.2, 2.8, 0.2 },
			}),
			"InOut",
		},
		{
			57,
			with(DRAWS, {
				Root = { -6, -46, 0, 0, -0.42, -0.2 },
				Waist = { 0, -34, 0 },
				RightHand = { 2.4, 4.4, -1.1, 0.6, -0.2, 0.8 },
				LeftHand = { -1.0, 2.9, -0.5 },
			}),
			"Linear",
		},
		{ 71, READY, "InOut" },
	}
do
	table.insert(storm, key)
end
local ArrowStorm = clip(71, storm, { Contact = 18, Faces = { { 0, "Smug" }, { 38, "Fierce" }, { 62, "Smug" } } })

------------------------------------------------------------------------------------------------
-- King, Launched: the whole wind-up of a pitcher; it leaves his hand at 22
------------------------------------------------------------------------------------------------

local LEG_UP = {
	Root = { 14, -78, 0, 0, 0, 0.45 },
	Waist = { 8, -10, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { 0.2, 4.4, -1.5, -1, -0.3, 0 },
	RightHand = { 1.35, 5.2, 0.95, 1, 0, 0.4 },
	LeftFoot = { -0.1, -1.0, 2.4, 10, -70 },
	RightFoot = { 0.45, 0.35, 0, 0, -84 },
}
local LETS_GO = {
	Root = { -38, 40, 0, 0, -0.72, -1.05 },
	Waist = { -26, 30, 0 },
	Look = { 4, 0, 0 },
	RightHand = { -0.55, 3.8, -2.9, 1, 0.2, 0 },
	LeftHand = { -1.2, 3.1, 0.3, -1, 0, 0.6 },
	LeftFoot = { -0.45, -1.6, 0, 0, 4 },
	RightFoot = { 0.7, 1.6, 0.9, -74, -10 },
}
local KingLaunch = clip(41, {
	{ 0, READY },
	{ 8, with(LEG_UP, { LeftFoot = { -0.2, -0.6, 0.9, 0, -40 }, RightHand = { 1.0, 4.0, 0.4 } }), "InOut" },
	{ 15, LEG_UP, "Out" },
	{ 18, with(LEG_UP, { Root = { 18, -84, 0, 0, 0.04, 0.4 } }), "Linear" },
	{ 22, LETS_GO, "In" },
	{ 28, with(LETS_GO, { Root = { -44, 48, 0, 0, -0.8, -1.15 }, RightHand = { -0.9, 2.6, -2.3 } }), "Out" },
	{ 41, READY, "InOut" },
}, { Contact = 22, Faces = { { 4, "Smug" }, { 18, "Shout" }, { 32, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Hyperbullet: a runner's start, then nobody. At the end he stands there as if nothing had been
------------------------------------------------------------------------------------------------

local ON_YOUR_MARKS = {
	Root = { -52, 0, 0, 0, -0.98, -0.3 },
	Waist = { -16, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.6, 0.45, -1.9, -1, 0, 0.2 },
	RightHand = { 1.1, 3.3, 1.5, 1, 0.4, 0 },
	LeftFoot = { -0.5, 0.1, 0, -40, 6 },
	RightFoot = { 0.55, 1.7, 0, -56, -6 },
}
local BORED = {
	Root = { 4, -10, 0, 0, -0.04, 0 },
	Waist = { 4, 0, 0 },
	Look = { 0, 40, 0 },
	LeftHand = { -0.55, 2.75, -0.66, -1, 0, 0.6 },
	RightHand = { 1.05, 2.4, -0.1, 1, 0, 0.6 },
	LeftFoot = { -0.5, -0.1, 0, 0, 10 },
	RightFoot = { 0.55, 0.15, 0, 0, -16 },
}
local Hyperbullet = clip(106, {
	{ 0, READY },
	{ 10, ON_YOUR_MARKS, "Out" },
	{ 14, with(ON_YOUR_MARKS, { Root = { -56, 0, 0, 0, -1.04, 0.1 } }), "InOut" },
	{ 16, with(ON_YOUR_MARKS, { Root = { -40, 0, 0, 0, -0.7, -1.4 } }), "In" },
	{ 17, BORED, "Linear" },
	{ 94, BORED, "Linear" },
	{ 106, with(BORED, { Look = { 0, 0, 0 } }), "InOut" },
}, { Contact = 16, Faces = { { 0, "Fierce" }, { 17, "Smug" } } })
-- What is seen of him in between: one kick, frozen.
local FLYING_KICK = {
	Root = { 34, -84, 0, 0, 0.3, -0.4 },
	Waist = { -8, 14, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.4, 4.3, -1.0, -1, 0, 0.3 },
	RightHand = { 0.9, 3.4, 1.0, 1, 0, 0.4 },
	LeftFoot = { 0, -2.5, 3.0, 20, -70 },
	RightFoot = { 0.25, 0.4, 1.4, -40, -80 },
}
local HyperbulletKick = clip(24, {
	{ 0, FLYING_KICK },
	{ 24, with(FLYING_KICK, { Root = { 36, -90, 0, 0, 0.32, -0.6 } }), "Out" },
}, { Face = "Fierce" })

------------------------------------------------------------------------------------------------
-- Mouse Slip: whoops. And a long look at the hand that did it
------------------------------------------------------------------------------------------------

local LOOKS_AT_HAND = {
	Root = { 2, -12, 0, 0, -0.08, 0.05 },
	Waist = { -8, 0, 0 },
	Look = { -22, -8, 0 },
	LeftHand = { -1.0, 2.6, -0.3, -1, 0, 0.6 },
	RightHand = { 0.62, 3.45, -1.65, 1, -0.8, 0.3 },
	RightWrist = { -40, 0, 0 },
	LeftFoot = { -0.55, -0.1, 0, 0, 8 },
	RightFoot = { 0.6, 0.15, 0, 0, -16 },
}
local MouseSlip = clip(32, {
	{ 0, READY },
	{
		6,
		with(READY, {
			Root = { -20, 0, 24, -0.4, -0.5, -0.3 },
			Look = { 0, 0, 0 },
			LeftHand = { -1.9, 4.6, -0.6 },
			RightHand = { 1.7, 5.2, -0.4 },
			RightFoot = { 0.9, 0.6, 0.8, -40, -10 },
		}),
		"In",
	},
	{ 10, with(LOOKS_AT_HAND, { Root = { -14, 0, -10, 0.2, -0.5, 0 } }), "Out" },
	{ 18, LOOKS_AT_HAND, "Out" },
	{ 26, with(LOOKS_AT_HAND, { RightWrist = { -80, 0, 0 } }), "InOut" },
	{ 32, READY, "InOut" },
}, { Contact = 6, Faces = { { 0, "Calm" }, { 4, "Shock" }, { 28, "Calm" } } })

return {
	ArrowStorm = ArrowStorm,
	KingLaunch = KingLaunch,
	Hyperbullet = Hyperbullet,
	HyperbulletKick = HyperbulletKick,
	MouseSlip = MouseSlip,
}
