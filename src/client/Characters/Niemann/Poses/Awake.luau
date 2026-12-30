--!nonstrict
-- Wild Card still leading: a hand full of pawns, a rope that isn't there, a ride, a walk. Louder is in Skills: the same tap.

local Clip = require("../../../Anim/Clip")
local OPEN = require("./Open")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

-- Rapid Fire: five times from the wrist, one every 5 frames from 12 on, each hand in turn.
local GUNSLINGER = {
	Root = { 2, 0, 0, 0, -0.55, 0 },
	Waist = { 0, 0, 0 },
	Look = { -2, 0, 4 },
	LeftHand = { -0.7, 3.9, -1.7, -1, -0.3, 0.2 },
	RightHand = { 0.7, 3.9, -1.7, 1, -0.3, 0.2 },
	LeftFoot = { -0.85, -0.5, 0, 0, 14 },
	RightFoot = { 0.85, 0.5, 0, 0, -26 },
}
local FIRES_RIGHT = with(GUNSLINGER, {
	Root = { 3, 26, 0, 0, -0.55, 0 },
	RightHand = { 0.5, 4.5, -2.35, 1, -0.3, 0.2 },
	RightWrist = { 56, 0, 0 },
	LeftHand = { -0.9, 3.6, -0.9, -1, -0.3, 0.2 },
})
local FIRES_LEFT = with(GUNSLINGER, {
	Root = { 3, -26, 0, 0, -0.55, 0 },
	LeftHand = { -0.5, 4.5, -2.35, -1, -0.3, 0.2 },
	LeftWrist = { 56, 0, 0 },
	RightHand = { 0.9, 3.6, -0.9, 1, -0.3, 0.2 },
})
local rapid = {
	{ 0, OPEN },
	{
		8,
		with(GUNSLINGER, {
			Root = { 8, 0, 0, 0, -0.3, 0.2 },
			LeftHand = { -1.7, 4.9, -0.4, -0.5, -0.5, 0.4 },
			RightHand = { 1.7, 4.9, -0.4, 0.5, -0.5, 0.4 },
		}),
		"Out",
	},
}
for i = 0, 4 do
	table.insert(rapid, { 12 + i * 5, if i % 2 == 0 then FIRES_RIGHT else FIRES_LEFT, "Out" })
end
table.insert(rapid, { 38, GUNSLINGER, "Out" })
table.insert(rapid, { 47, OPEN, "InOut" })
local RapidPawns = clip(47, rapid, { Contact = 12, Faces = { { 0, "Grin" }, { 10, "Shout" }, { 36, "Smug" } } })

-- Curtain Call: hangs himself on a rope that isn't there. The boards shut at 20, the box bows at 46 and he bows with it.
local REACHES = {
	Root = { 8, 0, 0, 0, 0.1, 0 },
	Waist = { 8, 0, 0 },
	Look = { 26, 0, 0 },
	LeftHand = { 0.3, 5.7, -0.75, -1, -0.2, 0.2 },
	RightHand = { 0.45, 6.05, -0.75, 1, -0.2, 0.2 },
	LeftFoot = { -0.5, -0.1, 0, -40, 6 },
	RightFoot = { 0.5, 0.1, 0, -40, -6 },
}
local PULLS = {
	Root = { -16, 0, 0, 0, -0.95, -0.1 },
	Waist = { -14, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { 0.15, 2.1, -1.15, -1, 0, 0.3 },
	RightHand = { 0.35, 2.45, -1.15, 1, 0, 0.3 },
	LeftFoot = { -0.85, -0.3, 0, 0, 14 },
	RightFoot = { 0.85, 0.3, 0, 0, -14 },
}
local BOWS = {
	Root = { -40, 0, 0, 0, -0.42, 0.2 },
	Waist = { -34, 0, 0 },
	Look = { -64, 0, 0 },
	LeftHand = { -1.75, 2.9, 0.5, -0.4, 0.2, 0.9 },
	RightHand = { 0.15, 2.7, -0.95, 1, 0, 0.1 },
	LeftFoot = { -0.4, -0.65, 0, 0, 0 },
	RightFoot = { 0.6, 0.5, 0, -30, -20 },
}
local CurtainCall = clip(62, {
	{ 0, OPEN },
	{ 12, REACHES, "Out" },
	{ 16, with(REACHES, { Root = { 10, 0, 0, 0, 0.16, 0 } }), "InOut" },
	{ 20, PULLS, "In" },
	{ 30, with(PULLS, { Root = { -14, 0, 0, 0, -0.9, -0.1 } }), "InOut" },
	{ 45, BOWS, "InOut" },
	{ 52, BOWS, "Linear" },
	{ 62, OPEN, "InOut" },
}, { Contact = 20, Faces = { { 0, "Grin" }, { 18, "Shout" }, { 30, "Smug" }, { 42, "Shut" }, { 54, "Smug" } } })

-- Rollercoaster: sits down in thin air, the bar comes down, and on the way down both arms go up.
local SITS = {
	Root = { 10, 0, 0, 0, -0.75, 0.2 },
	Waist = { -4, 0, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { -0.55, 2.75, -1.35, -1, -0.2, 0.3 },
	RightHand = { 0.55, 2.75, -1.35, 1, -0.2, 0.3 },
	LeftLeg = { 84, 0, -5, -74, 0 },
	RightLeg = { 84, 0, 5, -74, 0 },
}
local HANDS_UP = with(SITS, {
	Root = { 16, 0, 0, 0, -0.7, 0.25 },
	Waist = { 6, 0, 0 },
	Look = { 8, 0, 0 },
	LeftHand = { -1.3, 5.2, -0.3, -0.6, -0.4, 0.3 },
	RightHand = { 1.3, 5.2, -0.3, 0.6, -0.4, 0.3 },
})
local Rollercoaster = clip(70, {
	{ 0, OPEN },
	{ 7, SITS, "Out" },
	{ 14, with(SITS, { Root = { 14, 0, 0, 0, -0.75, 0.2 }, Look = { 8, -30, 6 } }), "InOut" }, -- waves at the seats
	{ 24, with(SITS, { Look = { -10, 0, 0 }, Waist = { -10, 0, 0 } }), "InOut" },
	{ 29, with(SITS, { Look = { -30, 0, 0 }, Waist = { -14, 0, 0 } }), "Out" },
	{ 33, HANDS_UP, "Out" },
	{ 54, HANDS_UP, "Linear" },
	{
		60,
		{
			Root = { 6, -10, 0, 0, -0.5, 0 },
			Waist = { 10, 0, 0 },
			Look = { 8, 0, 6 },
			LeftHand = { -1.75, 5.0, -0.7, -0.5, -0.6, 0.3 },
			RightHand = { 1.9, 3.1, -0.95, 0.5, -0.7, 0.3 },
			LeftFoot = { -0.7, -1.1, 0, 0, 8 },
			RightFoot = { 0.75, 0.9, 0, -40, -34 },
		},
		"Out",
	},
	{ 70, OPEN, "InOut" },
}, { Contact = 24, Faces = { { 0, "Smug" }, { 24, "Shock" }, { 32, "Shout" }, { 56, "Grin" } } })

-- Swagger: three steps with nowhere to be. The legs belong to the walk while he moves.
local function step(side: number)
	return {
		Root = { 7, -16 * side, 7 * side, 0.12 * side, -0.14, 0 },
		Waist = { 9, 26 * side, -9 * side },
		Look = { 8, 8 * side, 9 * side },
		LeftHand = { -1.5 - 0.3 * side, 3.1 + 0.9 * side, -0.6 * side, -0.6, -0.6, 0.4 },
		RightHand = { 1.5 - 0.3 * side, 3.1 - 0.9 * side, 0.6 * side, 0.6, -0.6, 0.4 },
		LeftFoot = { -0.35, -0.75 * side, 0, 0, 0 },
		RightFoot = { 0.35, 0.75 * side, 0, 0, 0 },
	}
end
local Swagger = clip(48, {
	{ 0, OPEN },
	{ 8, step(1), "Out" },
	{ 14, step(1), "Linear" },
	{ 22, step(-1), "InOut" },
	{ 28, step(-1), "Linear" },
	{ 36, step(1), "InOut" },
	{ 41, step(1), "Linear" },
	{ 48, OPEN, "InOut" },
}, { Contact = 4, Face = "Smug" })

return {
	RapidPawns = RapidPawns,
	CurtainCall = CurtainCall,
	Rollercoaster = Rollercoaster,
	Swagger = Swagger,
	RidesUp = clip(60, { { 0, SITS, "Spline" }, { 30, with(SITS, { Look = { 8, -14, 6 } }), "Spline" } }, {
		Looped = true,
		Face = "Grin",
	}),
	RidesDown = clip(60, { { 0, HANDS_UP, "Spline" }, { 30, with(HANDS_UP, { Look = { 14, 0, 0 } }), "Spline" } }, {
		Looped = true,
		Face = "Shout",
	}),
}
