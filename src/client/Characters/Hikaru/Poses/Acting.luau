--!nonstrict
-- Hikaru in his cutscenes and emotes, when he has won, and in the character select.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- Upright and loose, both hands in front of him: how he stands when nothing is at stake.
local LOOSE = {
	Root = { 4, 0, 0, 0, -0.03, 0 },
	Waist = { 4, 0, 0 },
	Look = { 6, 0, 0 },
	LeftHand = { -0.55, 2.75, -0.66, -1, 0, 0.6 },
	RightHand = { 0.55, 2.75, -0.66, 1, 0, 0.6 },
	LeftFoot = { -0.5, -0.12, 0, 0, 10 },
	RightFoot = { 0.55, 0.12, 0, 0, -14 },
}
local Waits = clip(60, { { 0, LOOSE } }, { Looped = true, Face = "Shut" })
local function stands(d)
	return with(LOOSE, d)
end

------------------------------------------------------------------------------------------------
-- One Plus Zero
------------------------------------------------------------------------------------------------

-- The headphones go from his ears to his neck; Stage and Win move the pair along with the hand.
local AT_EAR = stands({
	Root = { 0, 0, 0, 0, -0.04, 0 },
	Look = { -26, 0, -4 },
	RightHand = { 1.06, 4.62, -0.2, 0.6, -1, -0.3 },
	RightWrist = { 0, 0, 24 },
})
local AT_NECK = stands({
	Root = { 0, 0, 0, 0, -0.04, 0 },
	Look = { -20, 0, 0 },
	RightHand = { 0.8, 3.85, -0.75, 0.6, -1, 0.3 },
})
local PhonesOff = clip(36, {
	{ 0, AT_EAR },
	{ 8, AT_EAR, "Linear" },
	{ 24, AT_NECK, "InOut" },
	{ 36, with(AT_NECK, { Look = { -4, 0, 0 } }), "Out" },
}, { Faces = { { 0, "Shut" }, { 26, "Calm" } } })

-- A flat palm comes down, slowly at first. The clock stands in front of him at the height of his waist.
local ABOVE = {
	Root = { -4, 12, 0, 0, -0.1, 0 },
	Waist = { -4, 14, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -0.55, 2.75, -0.66, -1, 0, 0.6 },
	RightHand = { 0.55, 5.6, -1.5, 1, -0.2, 0.3 },
	RightWrist = { 50, 0, 0 },
	LeftFoot = { -0.6, 0.1, 0, 0, 10 },
	RightFoot = { 0.6, -0.35, 0, 0, -12 },
}
local ON_IT = with(ABOVE, {
	Root = { -20, 14, 0, 0, -0.22, -0.1 },
	Waist = { -14, 14, 0 },
	RightHand = { 0.35, 3.0, -2.0, 1, 0.2, 0.3 },
	RightWrist = { 62, 0, 0 },
})
local HandFalls = clip(39, {
	{ 0, ABOVE },
	{ 34, with(ABOVE, { RightHand = { 0.45, 4.7, -1.8, 1, 0, 0.3 }, Root = { -9, 13, 0, 0, -0.14, 0 } }), "In" },
	{ 39, ON_IT, "In" },
}, { Face = "Calm" })
local Slapped = clip(12, { { 0, ON_IT } }, { Looped = true, Face = "Calm" })

-- Hands in his pockets, one step after the other, not looking at anybody.
local function strolls(d)
	local left = with(d, {
		Root = { 5, -8, 2, 0, -0.1, 0 },
		LeftFoot = { -0.4, -0.85, 0, 14, 4 },
		RightFoot = { 0.42, 0.7, 0, -36, -6 },
	})
	local right = with(d, {
		Root = { 5, 8, -2, 0, -0.1, 0 },
		LeftFoot = { -0.42, 0.7, 0, -36, 6 },
		RightFoot = { 0.4, -0.85, 0, 14, -4 },
	})
	local passing = { Root = { 5, 0, 0, 0, 0, 0 } }
	local leftLifts =
		with(d, with(passing, { LeftFoot = { -0.4, 0, 0.35, -18, 4 }, RightFoot = { 0.42, 0, 0, 0, -6 } }))
	local rightLifts =
		with(d, with(passing, { LeftFoot = { -0.42, 0, 0, 0, 6 }, RightFoot = { 0.4, 0, 0.35, -18, -4 } }))
	return left, rightLifts, right, leftLifts
end
local function walk(d, frames: number, steps: number, looped: boolean, faces)
	local keys = {}
	local cycle = { strolls(d) }
	local each = frames / (steps * 2)
	for i = 0, steps * 2 - (if looped then 1 else 0) do
		table.insert(keys, { i * each, cycle[i % 4 + 1], "Linear" })
	end
	return clip(frames, keys, { Looped = looped, Faces = faces })
end
local StrollsIn = walk(LOOSE, 64, 2, true, { { 0, "Smug" } })

-- Past them, one finger up to the clock over their head, and on.
local FLICKS = {
	Root = { 4, -10, 0, 0, 0, 0 },
	Waist = { 8, 0, -6 },
	Look = { 10, 40, 0 },
	RightHand = { 0.55, 2.75, -0.66, 1, 0, 0.6 },
	LeftHand = { -0.95, 6.15, -0.35, -1, -0.5, 0 },
	LeftWrist = { 30, 0, 0 },
	LeftFoot = { -0.5, -0.3, 0, 0, 8 },
	RightFoot = { 0.5, 0.35, 0, -20, -10 },
}
local FlicksClock = clip(69, {
	{ 0, (strolls(LOOSE)) },
	{ 10, (select(2, strolls(LOOSE))), "Linear" },
	{ 20, (select(3, strolls(LOOSE))), "Linear" },
	{ 32, with(FLICKS, { LeftHand = { -0.9, 5.7, -0.55, -1, -0.5, 0 }, LeftWrist = { -20, 0, 0 } }), "InOut" },
	{ 38, FLICKS, "In" },
	{ 46, FLICKS, "Out" },
	{ 69, stands({ Look = { 6, -30, 0 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 40, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Half an Hour Late
------------------------------------------------------------------------------------------------

local WITH_CAN = with(LOOSE, { RightHand = { 0.95, 3.15, -1.2, 1, -0.4, 0.4 } })
local SIPS =
	with(LOOSE, { RightHand = { 0.4, 4.4, -1.25, 0.6, -1, 0.1 }, RightWrist = { 30, 0, 0 }, Look = { 16, 0, 0 } })
local HereHeComes = clip(54, {
	{ 0, with((strolls(WITH_CAN)), { RightHand = SIPS.RightHand, RightWrist = SIPS.RightWrist, Look = SIPS.Look }) },
	{ 14, (select(2, strolls(SIPS))), "Linear" },
	{ 27, (select(3, strolls(WITH_CAN))), "Linear" },
	{ 41, with((select(4, strolls(WITH_CAN))), { Look = { 6, -24, 0 } }), "Linear" },
	{ 54, with((strolls(WITH_CAN)), { Look = { 6, -24, 0 } }), "Linear" },
}, { Faces = { { 0, "Shut" }, { 16, "Smug" } } })

-- One lazy sweep of the arm, from his left to his right.
local SWEEP = {
	Root = { -6, 40, 0, 0, -0.2, 0 },
	Waist = { -4, 30, 0 },
	Look = { -14, 24, 0 },
	LeftHand = { -0.55, 2.75, -0.66, -1, 0, 0.6 },
	RightHand = { -0.75, 3.7, -2.1, 1, -0.4, 0 },
	RightWrist = { 24, 0, 0 },
	LeftFoot = { -0.6, -0.3, 0, 0, 14 },
	RightFoot = { 0.65, 0.35, 0, -12, -20 },
}
local Sweeps = clip(42, {
	{ 0, SWEEP },
	{
		30,
		with(SWEEP, {
			Root = { 0, -30, 0, 0, -0.14, 0 },
			Waist = { 4, -26, 0 },
			Look = { -8, -20, 0 },
			RightHand = { 2.35, 4.0, -1.0, 0.4, -0.8, 0.4 },
		}),
		"InOut",
	},
	{ 42, stands({ Look = { 0, -10, 0 }, RightHand = { 1.7, 3.2, -0.7, 1, -0.4, 0.4 } }), "Out" },
}, { Face = "Smug" })

------------------------------------------------------------------------------------------------
-- King Toss, the finisher
------------------------------------------------------------------------------------------------

-- Leans over the little table and takes the king off it.
local TAKES = {
	Root = { -22, 18, 0, 0, -0.35, 0.2 },
	Waist = { -16, 18, 0 },
	Look = { -26, 0, 0 },
	LeftHand = { -0.75, 2.75, -0.9, -1, 0, 0.6 },
	RightHand = { 0.35, 3.0, -2.3, 0.6, -0.8, 0.3 },
	RightWrist = { 40, 0, 0 },
	LeftFoot = { -0.6, 0.35, 0, -10, 10 },
	RightFoot = { 0.6, -0.4, 0, 0, -10 },
}
local TakesKing = clip(48, {
	{ 0, with(TAKES, { RightHand = { 0.8, 3.7, -1.6, 0.6, -0.9, 0.3 }, Root = { -8, 10, 0, 0, -0.16, 0.1 } }) },
	{ 18, TAKES, "InOut" },
	{ 26, TAKES, "Linear" },
	{
		48,
		with(TAKES, {
			Root = { 0, 6, 0, 0, -0.08, 0 },
			Waist = { 2, 6, 0 },
			Look = { -6, 0, 0 },
			RightHand = { 0.55, 4.0, -1.6, 0.5, -1, 0.1 },
			RightWrist = { 0, 0, 0 },
		}),
		"InOut",
	},
}, { Faces = { { 0, "Calm" }, { 30, "Smug" } } })
-- Without looking: over the shoulder with it.
local OverShoulder = clip(45, {
	{ 0, stands({ RightHand = { 0.7, 3.5, -1.6, 1, -0.4, 0.2 }, Look = { 2, 0, 0 } }) },
	{ 6, stands({ RightHand = { 0.85, 2.8, -1.5, 1, -0.2, 0.4 }, Root = { -4, 0, 0, 0, -0.2, 0 } }), "InOut" },
	{
		13,
		stands({
			Root = { 10, -10, 0, 0, 0, 0 },
			Waist = { 10, -8, 0 },
			Look = { 0, 0, 0 },
			RightHand = { 1.05, 6.1, 0.5, 1, -0.4, -0.2 },
			RightWrist = { -30, 0, 0 },
		}),
		"In",
	},
	{
		30,
		stands({
			Root = { 6, -6, 0, 0, -0.02, 0 },
			Look = { 2, 0, 4 },
			RightHand = { 1.3, 5.0, 0.1, 1, -0.6, 0 },
		}),
		"Out",
	},
	{ 45, stands({ Look = { 4, 0, 5 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 14, "Smug" } } })

------------------------------------------------------------------------------------------------
-- His signature cuts
------------------------------------------------------------------------------------------------

-- Drinks and looks at something else. The other hand happens to be where the fist arrives.
local ELSEWHERE = stands({
	Root = { 4, -14, 0, 0, -0.05, 0.1 },
	Waist = { 4, -10, 0 },
	Look = { 10, -52, 0 },
	LeftHand = { -0.45, 4.35, -1.25, -0.6, -1, 0.1 },
	LeftWrist = { 30, 0, 0 },
	RightHand = { 0.6, 2.9, -0.8, 1, 0, 0.6 },
})
local CAUGHT = with(ELSEWHERE, {
	RightHand = { 0.3, 4.1, -1.85, 1, -0.4, 0.2 },
	RightWrist = { -80, 0, 0 },
	RightFoot = { 0.6, 0.6, 0, 0, -20 },
})
-- The fist is put down like something he doesn't need.
local PUSHED = with(CAUGHT, {
	LeftHand = { -0.85, 3.2, -1.2, -1, -0.4, 0.4 },
	RightHand = { 0.7, 2.7, -1.5, 1, -0.2, 0.4 },
	RightWrist = { -40, 0, 0 },
})
local CatchesFist = clip(66, {
	{ 0, ELSEWHERE },
	{ 12, ELSEWHERE, "Linear" },
	{ 15, CAUGHT, "In" },
	{ 19, with(CAUGHT, { Root = { 6, -14, 0, 0, -0.1, 0.35 } }), "Out" },
	{ 32, with(PUSHED, { Look = { 6, -40, 0 } }), "InOut" },
	{ 44, with(PUSHED, { Look = { 0, -26, 5 } }), "InOut" },
	{ 66, with(PUSHED, { Look = { 0, -34, 8 } }), "Out" },
}, { Contact = 15, Faces = { { 0, "Shut" }, { 24, "Calm" }, { 46, "Smug" } } })

------------------------------------------------------------------------------------------------
-- When he has won, and when he is looked at
------------------------------------------------------------------------------------------------

-- To his left: the other screen.
local OTHER_SCREEN = stands({
	Root = { 2, 40, 0, 0, -0.06, 0 },
	Waist = { 2, 12, 0 },
	Look = { -4, 46, 0 },
	RightHand = { 0.55, 2.9, -1.1, 1, -0.2, 0.4 },
	LeftHand = { -0.75, 3.1, -1.25, -1, -0.2, 0.4 },
})
local SALUTE = stands({
	Root = { 4, -10, 0, 0, -0.02, 0 },
	Waist = { 6, -4, 0 },
	Look = { 0, 0, -6 },
	RightHand = { 0.82, 5.1, -0.95, 0.8, -0.8, -0.2 },
	RightWrist = { 0, 0, 30 },
})
local Win = clip(170, {
	{ 0, READY },
	{ 16, OTHER_SCREEN, "InOut" },
	{ 34, with(OTHER_SCREEN, { Look = { -8, 48, 4 }, LeftHand = { -0.95, 3.9, -1.7, -1, -0.5, 0.2 } }), "Out" },
	{ 46, with(OTHER_SCREEN, { Look = { 0, 44, -4 }, LeftHand = { -0.85, 3.4, -1.5, -1, -0.5, 0.2 } }), "InOut" },
	{ 58, with(OTHER_SCREEN, { Look = { -6, 48, 3 }, LeftHand = { -0.95, 3.8, -1.7, -1, -0.5, 0.2 } }), "InOut" },
	{ 84, OTHER_SCREEN, "InOut" },
	{ 91, with(OTHER_SCREEN, { Look = { 0, 0, 0 } }), "Out" },
	{ 102, with(OTHER_SCREEN, { Look = { 0, 0, 0 } }), "Linear" },
	{ 114, SALUTE, "Over" },
	{ 126, SALUTE, "Linear" },
	{ 132, with(SALUTE, { RightHand = { 1.15, 5.55, -1.75, 1, -0.5, 0 }, RightWrist = { 0, 0, 0 } }), "Out" },
	{ 144, with(SALUTE, { RightHand = { 1.15, 5.45, -1.7, 1, -0.5, 0 }, RightWrist = { 0, 0, 0 } }), "Linear" },
	{ 170, stands({ Look = { 4, 0, 5 } }), "InOut" },
}, {
	Faces = {
		{ 0, "Calm" },
		{ 28, "Shout" },
		{ 38, "Calm" },
		{ 48, "Shout" },
		{ 62, "Smug" },
		{ 91, "Shock" },
		{ 104, "Smug" },
	},
})

-- One hand on the headphones, nodding to something only he can hear.
local LISTENS = stands({
	Root = { 3, -16, 0, 0, -0.06, 0 },
	Waist = { 4, -8, 0 },
	Look = { 0, 4, 6 },
	RightHand = { 1.45, 4.35, 0, 1, -0.4, -0.6 },
	RightWrist = { 0, 0, 24 },
})
local nods = {}
for i = 0, 4 do
	table.insert(nods, { i * 40, LISTENS, "InOut" })
	if i < 4 then
		table.insert(
			nods,
			{ i * 40 + 20, with(LISTENS, { Look = { -7, 4, 6 }, Root = { 2, -16, 0, 0, -0.1, 0 } }), "InOut" }
		)
	end
end
local Portrait = clip(160, nods, { Looped = true, Face = "Smug" })

------------------------------------------------------------------------------------------------
-- Emotes
------------------------------------------------------------------------------------------------

-- One arrow with the finger, looks at it, one more, and then his hand can't stop.
local DRAWS = stands({
	Root = { -4, -8, 0, 0, -0.12, 0 },
	Waist = { -4, -6, 0 },
	Look = { -8, 0, 0 },
	RightHand = { 0.2, 3.9, -2.2, 1, -0.4, 0 },
})
local doodle = {
	{ 0, READY },
	{ 14, with(DRAWS, { RightHand = { 0.7, 3.1, -1.9, 1, -0.4, 0 } }), "InOut" },
	{ 28, with(DRAWS, { RightHand = { 0.5, 4.6, -2.0, 1, -0.4, 0 } }), "InOut" },
	{ 44, stands({ Look = { -4, 0, 10 }, RightHand = { 0.75, 4.15, -1.0, 1, -0.7, 0 } }), "InOut" },
	{ 62, stands({ Look = { -4, 0, 10 }, RightHand = { 0.75, 4.15, -1.0, 1, -0.7, 0 } }), "Linear" },
}
for i = 0, 13 do
	local side = if i % 2 == 0 then -1 else 1
	table.insert(doodle, {
		68 + i * 4,
		with(DRAWS, {
			Waist = { -4, -8 * side, 0 },
			RightHand = { 0.55 + 0.95 * side, 3.3 + (i * 5 % 4) * 0.45, -1.9, 1, -0.4, 0 },
		}),
		"InOut",
	})
end
table.insert(doodle, {
	136,
	stands({
		Root = { 6, 0, 0, 0, 0, 0 },
		LeftHand = { -1.7, 3.5, -1.1, -1, -0.5, 0 },
		RightHand = { 1.7, 3.5, -1.1, 1, -0.5, 0 },
		LeftWrist = { -40, 0, 0 },
		RightWrist = { -40, 0, 0 },
	}),
	"Over",
})
table.insert(doodle, { 160, READY, "InOut" })
local ArrowDoodle = clip(160, doodle, { Faces = { { 0, "Calm" }, { 46, "Smug" }, { 66, "Shout" }, { 130, "Smug" } } })

-- The can out of the breast pocket, a sip, a look at the can, a nod.
local SipTempo = clip(130, {
	{ 0, LOOSE },
	{ 16, stands({ RightHand = { 0.6, 2.95, -1.0, 1, 0, 0.6 }, Look = { -14, 0, 0 } }), "InOut" },
	{ 24, stands({ RightHand = { 0.75, 3.6, -1.5, 1, -0.4, 0.2 } }), "InOut" },
	{ 40, with(SIPS, { Look = { 20, 0, 0 }, Waist = { 10, 0, 0 } }), "InOut" },
	{ 70, with(SIPS, { Look = { 26, 0, 0 }, Waist = { 12, 0, 0 }, RightWrist = { 50, 0, 0 } }), "Linear" },
	{ 84, stands({ RightHand = { 0.6, 4.0, -1.75, 1, -0.4, 0.2 }, Look = { -8, 0, -6 } }), "InOut" },
	{ 96, stands({ RightHand = { 0.6, 4.0, -1.75, 1, -0.4, 0.2 }, Look = { -14, 0, -6 } }), "InOut" },
	{ 104, stands({ RightHand = { 0.6, 4.0, -1.75, 1, -0.4, 0.2 }, Look = { -6, 0, -6 } }), "InOut" },
	{ 118, stands({ RightHand = { 0.6, 2.95, -1.0, 1, 0, 0.6 } }), "InOut" },
	{ 130, LOOSE, "InOut" },
}, { Faces = { { 0, "Calm" }, { 36, "Shut" }, { 82, "Smug" } } })

-- Two games at once: this one, that one, this one.
local function plays(turn: number, hand: number)
	return stands({
		Root = { -4, turn * 0.35, 0, 0, -0.16, 0 },
		Waist = { -8, turn * 0.35, 0 },
		Look = { -6, turn, 0 },
		LeftHand = { -0.7, 3.15 + hand * 0.16, -1.65, -1, -0.2, 0.3 },
		RightHand = { 0.7, 3.15 - hand * 0.16, -1.65, 1, -0.2, 0.3 },
		LeftWrist = { 20, 0, 0 },
		RightWrist = { 20, 0, 0 },
	})
end
local screens = {}
for i = 0, 16 do
	local turn = if i % 16 < 6 then 34 elseif i % 16 < 12 then -34 else (if i % 2 == 0 then 34 else -34)
	table.insert(screens, { i * 12, plays(turn, if i % 2 == 0 then 1 else -1), "InOut" })
end
local TwoScreens = clip(192, screens, { Looped = true, Faces = { { 0, "Calm" }, { 144, "Fierce" }, { 180, "Smug" } } })

local PALM_UP = stands({ RightHand = { 0.75, 3.35, -1.55, 1, -0.3, 0.3 }, Look = { -10, 0, 0 } })
local KingFlip = clip(110, {
	{ 0, LOOSE },
	{ 14, PALM_UP, "InOut" },
	{ 24, with(PALM_UP, { RightHand = { 0.75, 2.95, -1.45, 1, -0.3, 0.3 } }), "InOut" },
	{ 29, with(PALM_UP, { RightHand = { 0.75, 4.1, -1.5, 1, -0.4, 0.2 }, Look = { 14, 0, 0 } }), "In" },
	{ 44, with(PALM_UP, { Look = { 30, 0, 0 } }), "Out" },
	{ 66, with(PALM_UP, { Look = { 8, 0, 0 } }), "InOut" },
	{ 70, with(PALM_UP, { RightHand = { 0.75, 3.05, -1.5, 1, -0.3, 0.3 }, Look = { -14, 0, 0 } }), "Out" },
	{ 82, with(PALM_UP, { RightHand = { 0.7, 3.9, -1.55, 1, -0.5, 0.2 }, Look = { 0, 0, 6 } }), "InOut" },
	{ 110, LOOSE, "InOut" },
}, { Faces = { { 0, "Calm" }, { 78, "Smug" } } })

return {
	Domain = HandFalls,
	HandFalls = HandFalls,
	Slapped = Slapped,
	Waits = Waits,
	PhonesOff = PhonesOff,
	StrollsIn = StrollsIn,
	FlicksClock = FlicksClock,
	HereHeComes = HereHeComes,
	Sweeps = Sweeps,
	TakesKing = TakesKing,
	OverShoulder = OverShoulder,
	CatchesFist = CatchesFist,
	Win = Win,
	Portrait = Portrait,
	ArrowDoodle = ArrowDoodle,
	SipTempo = SipTempo,
	TwoScreens = TwoScreens,
	KingFlip = KingFlip,
}
