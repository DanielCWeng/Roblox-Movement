--!nonstrict
-- Table Slam, Trade, King Walk, Squeeze, Matter of Principle; and what those do who are held by him.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Slouch = require("./Slouch")

local clip, with = Clip.new, Posture.with
local SLOUCH, POCKETS, pocketed = Slouch.Slouch, Slouch.Pockets, Slouch.pocketed

-- Table Slam. Nothing for a long time: he looks at the table, breathes out, lifts one fist. Then all of it at once.
local SIGHS = with(SLOUCH, {
	Root = { 2, 4, 0, 0, -0.12, 0.1 },
	Waist = { -10, 0, -3 },
	Look = { -28, 0, 0 },
	RightHand = { 1.2, 3.3, -1.0, 0.8, -0.6, 0.3 },
	LeftFoot = { -0.72, -0.35, 0, 0, 14 },
	RightFoot = { 0.72, 0.4, 0, 0, -16 },
})
local FIST_UP = with(SIGHS, {
	Root = { 12, -14, 0, 0, 0.02, 0.2 },
	Waist = { 16, -12, 6 },
	Look = { -14, 0, 0 },
	RightHand = { 0.95, 6.35, 0.15, 1, 0.1, 0.4 },
	RightFoot = { 0.75, 0.5, 0, -24, -16 },
})
local LANDS = with(SIGHS, {
	Root = { -26, 20, 0, 0, -0.62, -0.55 },
	Waist = { -22, 16, 0 },
	Look = { -6, 0, 0 },
	LeftHand = { -1.3, 2.7, 0.7, -1, 0.3, 0.4 },
	RightHand = { 0.3, 2.75, -2.75, 1, 0.2, 0.2 },
	LeftFoot = { -0.72, 0.9, 0, -36, 14 },
	RightFoot = { 0.72, -0.85, 0, 0, -10 },
})
local SORRY = with(SLOUCH, {
	Waist = { -4, -4, -4 },
	Look = { -6, 24, 8 },
	RightHand = { 1.35, 4.35, -0.9, 0.9, -0.7, 0.2 },
	RightWrist = { 40, 0, 30 },
})
local TableSlam = clip(56, {
	{ 0, SLOUCH },
	{ 9, SIGHS, "InOut" },
	{ 18, FIST_UP, "InOut" },
	{ 22, with(FIST_UP, { RightHand = { 0.95, 6.45, 0.35, 1, 0.1, 0.4 } }), "Out" },
	{ 24, LANDS, "In" },
	{ 27, with(LANDS, { Root = { -28, 20, 0, 0, -0.7, -0.55 } }), "Out" },
	{ 38, with(LANDS, { Root = { -24, 20, 0, 0, -0.58, -0.5 } }), "InOut" },
	{ 48, SORRY, "InOut" },
	{ 56, SLOUCH, "InOut" },
}, {
	Contact = 24,
	Faces = { { 0, "Calm" }, { 8, "Shut" }, { 20, "Fierce" }, { 25, "Shout" }, { 38, "Shock" }, { 46, "Smug" } },
})

-- Trade. A calm hand on the shoulder.
local REACHES = with(SLOUCH, {
	Root = { -6, 20, 0, 0, -0.16, -0.3 },
	Waist = { -4, 14, 0 },
	Look = { 0, 0, 5 },
	RightHand = { 0.35, 4.55, -2.75, 1, -0.5, 0.1 },
	RightWrist = { 20, 0, 0 },
	LeftFoot = { -0.66, 0.75, 0, -14, 18 },
	RightFoot = { 0.62, -0.8, 0, 0, -4 },
})
local Trade = clip(42, {
	{ 0, SLOUCH },
	{ 9, with(REACHES, { Root = { 0, 8, 0, 0, -0.12, 0 }, RightHand = { 0.9, 4.3, -1.5, 1, -0.5, 0.2 } }), "InOut" },
	{ 16, REACHES, "InOut" },
	{ 24, with(REACHES, { Root = { -7, 22, 0, 0, -0.18, -0.35 } }), "Out" },
	{ 42, SLOUCH, "InOut" },
}, { Contact = 16, Face = "Calm" })
-- The other hand takes the piece out of their chest, holds it up to the light, and puts it into the breast pocket.
local TAKES = with(REACHES, { LeftHand = { -0.15, 3.75, -2.35, -1, -0.4, 0.1 }, LeftWrist = { 0, 0, 0 } })
local LOOKS = with(REACHES, {
	Waist = { 0, 4, 0 },
	Look = { 6, 16, 8 },
	LeftHand = { -0.7, 5.0, -1.55, -1, -0.5, 0.1 },
	LeftWrist = { 0, 0, 0 },
})
local TradeHeld = clip(34, {
	{ 0, REACHES },
	{ 3, TAKES, "InOut" },
	{ 9, LOOKS, "Out" },
	{
		13, -- and lets go of them, with a small push
		with(LOOKS, {
			Root = { -10, 26, 0, 0, -0.18, -0.4 },
			RightHand = { 0.2, 4.4, -3.1, 1, -0.5, 0.1 },
			RightWrist = { 60, 0, 0 },
		}),
		"In",
	},
	{
		24,
		with(
			SLOUCH,
			{ Look = { -16, 8, 4 }, LeftHand = { -0.45, 3.9, -0.95, -1, -0.4, 0.3 }, LeftWrist = { 0, 0, 0 } }
		),
		"InOut",
	},
	{ 34, SLOUCH, "InOut" },
}, { Faces = { { 0, "Calm" }, { 8, "Smug" }, { 26, "Calm" } } })
-- From above: the same hand, and they are on the floor.
local FALLS_ON = with(SLOUCH, {
	Root = { -18, 10, 0, 0, 0.05, 0 },
	Waist = { -10, 6, 0 },
	Look = { -26, 0, 0 },
	RightHand = { 0.5, 3.0, -2.5, 1, -0.3, 0.1 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.6, 0.7, 0.8, -50, 10 },
	RightFoot = { 0.6, -0.3, 1.2, -20, 0 },
})
local PRESSED = with(SLOUCH, {
	Root = { -20, 12, 0, 0, -1.0, -0.2 },
	Waist = { -16, 8, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -1.1, 1.9, 0.2, -1, 0, 0.6 },
	RightHand = { 0.35, 1.4, -2.3, 1, 0, 0.1 },
	RightWrist = { 70, 0, 0 },
	LeftFoot = { -0.75, 0.9, 0, -44, 12 },
	RightFoot = { 0.75, -0.9, 0, 0, -8 },
})
local DivingTrade = clip(48, {
	{ 0, with(FALLS_ON, { RightHand = { 1.1, 5.4, -0.6, 1, -0.2, 0.2 }, Root = { 4, 0, 0, 0, 0.05, 0 } }) },
	{ 10, with(FALLS_ON, { RightHand = { 1.0, 5.7, -0.4, 1, -0.2, 0.2 }, Root = { 6, -4, 0, 0, 0.05, 0 } }), "Out" },
	{ 14, FALLS_ON, "In" },
	{ 22, PRESSED, "Out" },
	{ 34, with(PRESSED, { Root = { -18, 12, 0, 0, -0.95, -0.2 } }), "InOut" },
	{ 48, SLOUCH, "InOut" },
}, { Contact = 14, Face = "Calm" })

-- King Walk: he stands there with his hands in his pockets, leans back a little, and the floor does the rest (21 to 44).
-- His hands stay in his pockets whichever way his hips turn.
local function strolls(root: { number }, rest: { [string]: any }): { [string]: any }
	rest.Root = root
	return with(pocketed(root), rest)
end
local WAITS = strolls({ 4, 10, 0, 0, -0.16, 0.1 }, {
	Waist = { 6, -4, 0 },
	Look = { 6, 0, 8 },
	LeftFoot = { -0.6, -0.5, 0, 0, 10 },
	RightFoot = { 0.62, 0.5, 0, 0, -12 },
})
local GLIDES = strolls({ 16, 24, 4, 0, -0.24, 0.5 }, {
	Waist = { 4, -10, 0 },
	Look = { 0, 0, 10 },
	LeftFoot = { -0.45, -1.35, 0, 16, 14 },
	RightFoot = { 0.6, 0.75, 0, 0, -20 },
})
local KingWalk = clip(64, {
	{ 0, SLOUCH },
	{ 8, WAITS, "InOut" },
	{ 17, with(WAITS, { Root = { -8, 4, 0, 0, -0.34, 0 }, LeftFoot = { -0.6, -0.6, 0, 26, 10 } }), "InOut" },
	{ 21, GLIDES, "Out" },
	{ 43, with(GLIDES, { Root = { 20, 26, 5, 0, -0.26, 0.6 } }), "Linear" },
	{ 50, with(WAITS, { Root = { -6, 6, 0, 0, -0.3, -0.2 } }), "Out" },
	{ 64, SLOUCH, "InOut" },
}, { Contact = 21, Faces = { { 0, "Smug" }, { 58, "Calm" } } })
local KNOCKS = with(pocketed({ 6, 58, 10, 0, -0.32, -0.75 }), {
	Root = { 6, 58, 10, 0, -0.32, -0.75 },
	Waist = { 6, 14, 6 },
	Look = { 6, 6, 4 },
	LeftFoot = { -0.55, 0.9, 0, -30, 20 },
	RightFoot = { 0.6, -1.0, 0, 0, 0 },
})
-- The shoulder at 3, a knee under them at 23, and then one finger: down, at 47. The king does the rest.
local KNEES = strolls({ 14, 14, 0, 0, -0.02, -0.4 }, {
	Waist = { 2, 0, 0 },
	Look = { 16, 0, 6 },
	LeftFoot = { -0.5, 0.35, 0, 0, 6 },
	RightLeg = { 104, 0, 6, -96, 10 },
})
local POINTS_UP = with(POCKETS, {
	Root = { 6, 10, 0, 0, -0.1, 0.1 },
	Waist = { 8, 0, 0 },
	Look = { 30, 0, 4 },
	RightHand = { 0.7, 6.3, -1.0, 1, -0.2, 0.2 },
	LeftFoot = { -0.6, -0.4, 0, 0, 10 },
	RightFoot = { 0.62, 0.45, 0, 0, -12 },
})
local POINTS_DOWN = with(POINTS_UP, {
	Root = { -10, 14, 0, 0, -0.22, -0.15 },
	Waist = { -8, 6, 0 },
	Look = { -12, 0, 4 },
	RightHand = { 0.55, 2.7, -2.3, 1, -0.2, 0.1 },
})
local KingBump = clip(67, {
	{ 0, GLIDES },
	{ 3, KNOCKS, "In" },
	{ 8, with(KNOCKS, { Root = { 8, 64, 12, 0, -0.34, -0.95 } }), "Out" },
	{ 17, with(GLIDES, { Root = { -4, 12, 0, 0, -0.3, 0 } }), "InOut" },
	{ 23, KNEES, "In" },
	{ 29, with(KNEES, { Root = { 18, 16, 0, 0, 0.02, -0.4 } }), "Out" },
	{ 38, POINTS_UP, "InOut" },
	{ 43, with(POINTS_UP, { RightHand = { 0.75, 6.45, -0.9, 1, -0.2, 0.2 } }), "Linear" },
	{ 47, POINTS_DOWN, "In" },
	{ 54, with(POINTS_DOWN, { Look = { -8, 0, 10 } }), "Out" },
	{ 67, SLOUCH, "InOut" },
}, { Contact = 3, Faces = { { 0, "Smug" }, { 24, "Calm" }, { 46, "Smug" }, { 60, "Calm" } } })

-- Squeeze: one finger draws the plan; then four small pushes, each a little further.
local DRAWS = with(SLOUCH, {
	Root = { -2, 8, 0, 0, -0.16, -0.1 },
	Look = { -8, 0, 4 },
	RightHand = { 1.5, 3.7, -2.0, 1, -0.6, 0.1 },
})
local function pushed(share: number): { [string]: any }
	return with(DRAWS, {
		Root = { -5 - 7 * share, 18 + 6 * share, 0, 0, -0.2 - 0.06 * share, -0.35 * share },
		Waist = { -4, 8, 0 },
		Look = { -2, 0, 5 },
		RightHand = { 0.35, 4.0, -2.0 - 1.0 * share, 1, -0.6, 0.1 },
		LeftFoot = { -0.66, 0.7, 0, -12, 18 },
		RightFoot = { 0.62, -0.7, 0, 0, -6 },
	})
end
local squeeze = {
	{ 0, SLOUCH },
	{ 6, DRAWS, "InOut" },
	{ 13, with(DRAWS, { RightHand = { -0.5, 3.9, -2.4, 1, -0.6, 0.1 }, Waist = { -4, 14, 0 } }), "InOut" },
}
for i = 0, 3 do
	table.insert(squeeze, { 18 + i * 10, pushed(0.55 + i * 0.15), "In" })
	table.insert(squeeze, { 25 + i * 10, pushed(0.1 + i * 0.1), "InOut" })
end
table.insert(squeeze, { 69, SLOUCH, "InOut" })
local Squeeze = clip(69, squeeze, { Contact = 18, Face = "Calm" })

-- Matter of Principle: arms folded, chin up, one foot tapping. He can do this all day.
local FOLDED = {
	Root = { 6, -14, 0, 0, -0.06, 0.1 },
	Waist = { 6, -4, 0 },
	Look = { 8, 10, 4 },
	LeftHand = { 0.5, 3.12, -0.95, -1, -0.8, 0.1 },
	RightHand = { -0.55, 3.3, -1.2, 1, -0.8, 0.1 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { -60, 0, 0 },
	LeftFoot = { -0.72, -0.4, 0, 0, 16 },
	RightFoot = { 0.62, 0.3, 0, 0, -14 },
}
local principle = { { 0, SLOUCH }, { 6, FOLDED, "Out" } }
for beat = 1, 3 do
	local at = 6 + (beat - 1) * 40
	table.insert(principle, { at + 20, with(FOLDED, { LeftFoot = { -0.72, -0.4, 0, 22, 16 } }), "InOut" })
	table.insert(principle, { at + 32, with(FOLDED, { LeftFoot = { -0.72, -0.4, 0, 22, 16 } }), "Linear" })
	table.insert(principle, {
		at + 40,
		with(FOLDED, {
			Root = { 6 + beat, -14, 0, 0, -0.1, 0.1 },
			Waist = { 6 + 3 * beat, -4, 0 },
			Look = { 8 + 2 * beat, 10, 4 },
		}),
		"In",
	})
end
table.insert(principle, { 132, SLOUCH, "InOut" })
local MatterOfPrinciple = clip(
	132,
	principle,
	{ Contact = 6, Faces = { { 0, "Calm" }, { 5, "Shut" }, { 46, "Smug" }, { 86, "Fierce" }, { 128, "Calm" } } }
)

-- Being held. The shoulder goes down under his hand, and then something is missing.
local STARTLED = {
	Root = { 6, 0, 0, 0, -0.18, 0.1 },
	Waist = { 6, 0, -8 },
	Look = { -14, 0, 6 },
	LeftHand = { -1.5, 3.7, -0.6, -1, -0.3, 0.4 },
	RightHand = { 1.35, 2.7, -0.2, 1, -0.2, 0.5 },
	LeftFoot = { -0.7, -0.5, 0, 0, 12 },
	RightFoot = { 0.7, 0.5, 0, -12, -14 },
}
local HeldByShoulder = clip(40, {
	{ 0, with(STARTLED, { Look = { 4, 0, 0 } }) },
	{ 6, STARTLED, "Out" },
	{ 12, with(STARTLED, { Root = { 14, 0, 0, 0, -0.22, 0.05 }, Waist = { 14, 0, -6 }, Look = { -30, 0, 0 } }), "In" },
	{ 26, with(STARTLED, { LeftHand = { -0.35, 3.8, -0.95, -1, -0.4, 0.2 }, Look = { -30, 0, 0 } }), "InOut" },
	{ 40, with(STARTLED, { LeftHand = { -0.35, 3.8, -0.95, -1, -0.4, 0.2 }, Look = { -26, 0, 0 } }), "Linear" },
}, { Face = "Shock" })

return {
	TableSlam = TableSlam,
	Trade = Trade,
	TradeHeld = TradeHeld,
	DivingTrade = DivingTrade,
	KingWalk = KingWalk,
	KingBump = KingBump,
	Squeeze = Squeeze,
	MatterOfPrinciple = MatterOfPrinciple,
	HeldByShoulder = HeldByShoulder,
}
