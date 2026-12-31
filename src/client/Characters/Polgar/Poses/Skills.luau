--!nonstrict
-- Polgar's four moves and the spinning cut. Frames are those of shared/Characters/Polgar.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- No Quiet Moves: first cut on 14, second on 25
------------------------------------------------------------------------------------------------

local PULLED_IN = {
	Root = { -54, -30, 0, 0, -0.3, -0.4 },
	Waist = { 6, -20, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { 0.7, 3.5, -1.1, -1, 0.3, 0 },
	RightHand = { 1.7, 3.6, 0.9, 1, 0.4, 0 },
	LeftWrist = { 10, 0, 0 },
	RightWrist = { -72, 0, 0 },
	LeftFoot = { -0.4, -0.5, 0.6, -10, 0 },
	RightFoot = { 0.4, 2.0, 0.7, -70, 0 },
}
local FIRST = {
	Root = { -24, 48, 0, 0, -0.4, -0.7 },
	Waist = { -4, 30, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.0, 4.3, -1.4, -1, 0, 0.4 },
	RightHand = { 1.3, 3.6, 0.4, 1, 0.2, 0.6 },
	LeftWrist = { -78, 0, 0 },
	RightWrist = { -72, 0, 0 },
	LeftFoot = { -0.45, -1.4, 0, 0, 10 },
	RightFoot = { 0.5, 1.5, 0, -56, -10 },
}
local SECOND = {
	Root = { -22, 30, 0, 0, -0.5, -0.9 },
	Spin = { -360 },
	Waist = { -8, 24, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.3, 3.0, 0.4, -1, 0, 0.6 },
	RightHand = { -0.5, 3.6, -2.4, 1, 0, 0 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -74, 0, 0 },
	LeftFoot = { -0.5, 1.2, 0, -50, 16 },
	RightFoot = { 0.45, -1.45, 0, 0, -4 },
}
local NoQuietMoves = clip(49, {
	{ 0, READY },
	{
		6,
		with(READY, {
			Root = { -20, -40, 0, 0, -0.55, 0 },
			Waist = { -6, -20, 0 },
			LeftHand = { -0.2, 4.5, -2.1, -1, -0.2, 0.2 },
			RightHand = { 1.4, 2.8, 0.7, 1, 0.2, 0.6 },
		}),
		"Out",
	},
	{ 9, PULLED_IN, "In" },
	{ 14, FIRST, "In" },
	{ 19, with(FIRST, { Root = { -20, -120, 0, 0, -0.45, -0.7 }, Look = { -4, 30, 0 } }), "Linear" },
	{ 25, SECOND, "In" },
	{ 31, with(SECOND, { Root = { -22, 44, 0, 0, -0.55, -0.95 }, Spin = { 0 } }), "Out" },
	{ 49, READY, "InOut" },
}, { Contact = 14, Faces = { { 0, "Smug" }, { 9, "Fierce" }, { 40, "Calm" } } })

------------------------------------------------------------------------------------------------
-- Wall Breaker: both cords out, both arms drawn back like a bow, and at 26 she is the arrow
------------------------------------------------------------------------------------------------

local BOTH_OUT = {
	Root = { -6, 0, 0, 0, -0.3, -0.1 },
	Waist = { 4, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.0, 4.6, -2.4, -1, 0, 0.2 },
	RightHand = { 1.0, 4.6, -2.4, 1, 0, 0.2 },
	LeftWrist = { -40, 0, 0 },
	RightWrist = { -40, 0, 0 },
	LeftFoot = { -0.5, -1.0, 0, 0, 8 },
	RightFoot = { 0.55, 1.0, 0, -36, -18 },
}
local BOW = {
	Root = { 6, 0, 0, 0, -0.85, 0.75 },
	Waist = { -22, 0, 0 },
	Look = { 2, 0, 0 },
	LeftHand = { -1.25, 3.2, -1.2, -1, 0.3, 0.7 },
	RightHand = { 1.25, 3.2, -1.2, 1, 0.3, 0.7 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.55, -1.5, 0, 22, 8 },
	RightFoot = { 0.6, 1.1, 0, -20, -22 },
}
local ARROW = {
	Root = { -78, 0, 0, 0, -0.1, -0.5 },
	Waist = { 10, 0, 0 },
	Look = { 6, 0, 0 },
	LeftArm = { 160, 0, 4, 6 },
	RightArm = { 160, 0, -4, 6 },
	LeftWrist = { -76, 0, 0 },
	RightWrist = { -76, 0, 0 },
	LeftLeg = { -6, 0, -2, -12, -50 },
	RightLeg = { 4, 0, 2, -22, -50 },
}
local LANDS_LOW = with(READY, {
	Root = { -30, -30, 0, 0, -0.95, 0 },
	Waist = { -6, -10, 0 },
	LeftHand = { -1.2, 1.9, -1.4, -1, 0.1, 0.3 },
	RightHand = { 1.8, 3.4, 0.7, 1, 0.3, 0.3 },
	RightWrist = { -72, 0, 0 },
	LeftFoot = { -0.6, -1.2, 0, 0, 10 },
	RightFoot = { 0.7, 1.3, 0, -46, -20 },
})
-- frames: until she is let go, how long she flies, how long all of it takes.
local function breaks(from: number, flight: number, frames: number)
	return clip(frames, {
		{ 0, READY },
		{ 8, BOTH_OUT, "In" },
		{ from - 5, BOW, "Out" },
		{ from - 1, with(BOW, { Root = { 4, 0, 0, 0, -0.92, 0.85 } }), "Linear" },
		{ from + 2, ARROW, "In" },
		{
			from + flight - 4,
			with(ARROW, { Root = { -82, 0, 0, 0, 0, -0.5 }, Look = { 8, 0, 0 }, Spin = { 360 } }),
			"Linear",
		},
		{ from + flight + 3, LANDS_LOW, "Out" },
		{ frames, READY, "InOut" },
	}, {
		Contact = from + 2,
		Faces = { { 0, "Calm" }, { from - 8, "Smug" }, { from, "Shout" }, { from + flight + 4, "Calm" } },
	})
end
local WallBreaker = breaks(26, 26, 72)

------------------------------------------------------------------------------------------------
-- Mind Game: the whole dive is there, only the last step isn't. Both arms up is the tell
------------------------------------------------------------------------------------------------

local FEINTS = {
	Root = { 4, -20, 0, 0, 0.05, 0.1 },
	Waist = { 10, -10, 0 },
	Look = { -6, 0, 0 },
	LeftHand = { -1.0, 6.0, -0.5, -1, -0.1, -0.3 },
	RightHand = { 1.0, 6.2, -0.4, 1, -0.1, -0.3 },
	LeftWrist = { 0, 0, 24 },
	RightWrist = { 0, 0, -24 },
	LeftFoot = { -0.45, -0.7, 0.9, 10, 0 },
	RightFoot = { 0.5, 0.5, 0, -44, -14 },
}
local DIVES = {
	Root = { -30, 10, 0, 0, -0.3, -0.7 },
	Waist = { -8, 8, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.8, 4.6, -2.3, -1, 0, 0 },
	RightHand = { 0.9, 5.1, -2.0, 1, 0, 0 },
	LeftWrist = { -30, 0, 0 },
	RightWrist = { -20, 0, 0 },
	LeftFoot = { -0.45, -1.5, 0.1, 10, 0 },
	RightFoot = { 0.5, 1.3, 0, -56, -10 },
}
-- Nobody moved. She stands there with both blades up, and lowers them.
local MindGame = clip(60, {
	{ 0, READY },
	{ 8, with(READY, { Root = { -26, -30, 0, 0, -0.7, 0.1 }, Waist = { -8, -10, 0 } }), "Out" },
	{ 14, FEINTS, "Out" },
	{ 17, FEINTS, "Linear" },
	{ 24, DIVES, "In" },
	{ 30, with(DIVES, { Root = { -22, 10, 0, 0, -0.32, -0.5 } }), "Out" },
	{
		44,
		with(READY, {
			Root = { 0, -14, 0, 0, -0.1, 0 },
			Look = { -4, 0, 9 },
			LeftHand = { -1.3, 3.0, -0.9, -1, 0, 0.4 },
			RightHand = { 1.3, 2.9, -0.7, 1, 0, 0.4 },
		}),
		"InOut",
	},
	{ 60, READY, "InOut" },
}, { Contact = 24, Faces = { { 0, "Smug" }, { 14, "Shout" }, { 28, "Shock" }, { 42, "Smug" } } })
-- Behind them: back to back for a moment, then round.
local BACK_TO_BACK = {
	Root = { -6, 150, 0, 0, -0.35, -0.2 },
	Waist = { 0, 24, 0 },
	Look = { -4, -64, 0 },
	LeftHand = { -1.3, 3.4, -0.6, -1, 0.2, 0.4 },
	RightHand = { -0.6, 3.4, -1.4, 1, 0.2, 0.2 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.6, -0.5, 0, 0, 20 },
	RightFoot = { 0.6, 0.6, 0, -34, -30 },
}
local ROUND = {
	Root = { -20, -30, 0, 0, -0.55, -0.8 },
	Waist = { -6, -28, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.4, 3.2, 0.3, -1, 0, 0.6 },
	RightHand = { 2.0, 3.9, -1.5, 1, 0, 0.3 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { -80, 0, 0 },
	LeftFoot = { -0.6, 1.0, 0, -44, 20 },
	RightFoot = { 0.55, -1.3, 0, 0, -10 },
}
local MindGameBehind = clip(27, {
	{ 0, BACK_TO_BACK },
	{ 5, with(BACK_TO_BACK, { Look = { -4, -70, 0 } }), "Linear" },
	{ 9, ROUND, "In" },
	{ 14, with(ROUND, { Root = { -20, -50, 0, 0, -0.6, -0.85 } }), "Out" },
	{ 27, READY, "InOut" },
}, { Contact = 9, Faces = { { 0, "Calm" }, { 7, "Fierce" }, { 16, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Off with the Crown: head first in a drill of two blades
------------------------------------------------------------------------------------------------

local COILS = with(READY, {
	Root = { -20, 60, 0, 0, -0.7, 0 },
	Waist = { -10, 40, 0 },
	Look = { -2, -20, 0 },
	LeftHand = { -1.3, 3.2, 0.6, -1, 0, 0.6 },
	RightHand = { -0.9, 3.1, -1.0, 1, 0.3, 0 },
	LeftWrist = { -72, 0, 0 },
	RightWrist = { 10, 0, 0 },
})
local SPINS = {
	Root = { -20, 30, 14, 0, 0.1, -0.2 },
	Waist = { -4, 0, 6 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.25, 4.6, -0.5, -1, 0, 0.3 },
	RightHand = { 2.25, 4.1, -0.5, 1, 0, 0.3 },
	LeftWrist = { -80, 0, 0 },
	RightWrist = { -80, 0, 0 },
	LeftLeg = { 60, 0, -4, -84, -30 },
	RightLeg = { -6, 0, 4, -34, -46 },
}
-- cuts: at which frames a blade comes past the front.
local function crown(cuts: { number }, frames: number)
	local keys = { { 0, READY }, { 8, COILS, "Out" } }
	for i, cut in cuts do
		local last = i == #cuts
		table.insert(keys, {
			cut,
			with(SPINS, {
				Root = if last then { -30, 30, -10, 0, 0.1, -0.5 } else SPINS.Root,
				Spin = { -360 },
			}),
			if i == 1 then "In" else "Linear",
		})
	end
	local last = cuts[#cuts]
	table.insert(keys, { last + 7, with(LANDS_LOW, { Root = { -26, -40, 0, 0, -0.8, 0 } }), "Out" })
	table.insert(keys, { frames, READY, "InOut" })
	return clip(frames, keys, {
		Contact = cuts[1],
		Faces = { { 0, "Calm" }, { 9, "Fierce" }, { last + 8, "Smug" }, { frames - 6, "Calm" } },
	})
end
local CrownOff = crown({ 15, 25 }, 48)

-- From above: a wheel, the blades are its rim. Loops for as long as she falls.
local WHEEL = {
	Root = { -40, 0, 0, 0, 0, 0 },
	Waist = { -24, 0, 0 },
	Look = { -10, 0, 0 },
	LeftArm = { 96, 0, -14, 10 },
	RightArm = { 96, 0, 14, 10 },
	LeftWrist = { -80, 0, 0 },
	RightWrist = { -80, 0, 0 },
	LeftLeg = { 78, 0, -4, -110, -30 },
	RightLeg = { 60, 0, 4, -104, -30 },
}
local wheel = { { 0, with(READY, { Root = { 10, 0, 0, 0, 0, 0 } }) } }
for i = 0, 4 do
	table.insert(wheel, {
		8 + i * 10,
		with(WHEEL, { Spin = { 0, if i == 0 then 0 else -360 } }),
		if i == 0 then "Out" else "Linear",
	})
end
table.insert(wheel, { 64, with(WHEEL, { Spin = { 0, -360 } }), "Linear" })
local CrownFall = clip(64, wheel, { Contact = 8, Face = "Fierce" })
local CrownFallLand = clip(24, {
	{ 0, with(LANDS_LOW, { LeftHand = { -0.7, 1.5, -2.2, -1, 0, 0.3 }, LeftWrist = { -50, 0, 0 } }) },
	{ 8, LANDS_LOW, "Out" },
	{ 24, READY, "InOut" },
}, { Contact = 0, Faces = { { 0, "Fierce" }, { 14, "Calm" } } })

return {
	NoQuietMoves = NoQuietMoves,
	WallBreaker = WallBreaker,
	EveryWall = breaks(24, 38, 82),
	MindGame = MindGame,
	MindGameBehind = MindGameBehind,
	CrownOff = CrownOff,
	CrownsOff = crown({ 15, 25, 36 }, 60),
	CrownFall = CrownFall,
	CrownsFall = CrownFall,
	CrownFallLand = CrownFallLand,
}
