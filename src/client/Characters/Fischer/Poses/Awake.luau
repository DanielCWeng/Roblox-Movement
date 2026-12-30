--!nonstrict
-- Awake, with a piece in each hand. The right one is the one he holds now; the left one is the other.

local Clip = require("../../../Anim/Clip")
local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")
local STANDS = require("./Stands")

local clip, with, both = Clip.new, Posture.with, Hold.both

local OPEN_ARMS = both(
	with(STANDS, {
		LeftHand = { -1.35, 2.3, 0, -1, 0, 0.5 },
		RightHand = { 1.35, 2.3, 0, 1, 0, 0.5 },
	}),
	{ 0.4, -0.45, 0.8 },
	{ -0.4, -0.45, 0.8 }
)

-- Best, Best, Best: the lunge again, from the other side, and once with both.
local function lunge(side: number, two: boolean?)
	local right = { 0.1, 3.75, -3, 1, 0, 0 }
	local left = { -1.1, 3.6, 1.7, -0.8, 0.4, 0.4 }
	if side < 0 then
		right, left = { 1.1, 3.6, 1.7, 0.8, 0.4, 0.4 }, { -0.1, 3.75, -3, -1, 0, 0 }
	end
	if two then
		right, left = { 0.45, 3.9, -2.4, 1, 0, 0 }, { -0.45, 3.5, -2.4, -1, 0, 0 }
	end
	local ahead, behind = { 0, -0.02, -1 }, { 0.3 * side, 0.15, 1 }
	return both(
		{
			Root = { -34, if two then 0 else 72 * side, 0, 0, -0.95, -0.9 },
			Waist = { -6, if two then 0 else 14 * side, 0 },
			Look = { 0, 0, 0 },
			LeftHand = left,
			RightHand = right,
			LeftFoot = { -0.45, if side > 0 then 2 else -1.8, 0.05, if side > 0 then -60 else 0, 10 },
			RightFoot = { 0.45, if side > 0 then -1.8 else 2, 0.05, if side > 0 then 0 else -60, -10 },
		},
		if side > 0 or two then (if two then { -0.35, 0.1, -1 } else ahead) else behind,
		if side < 0 or two then (if two then { 0.35, -0.05, -1 } else ahead) else behind
	)
end
local function drawBack(side: number, two: boolean?)
	return both(
		{
			Root = { -20, if two then 0 else -56 * side, 0, 0, -0.8, 0.3 },
			Waist = { if two then 14 else -4, if two then 0 else -10 * side, 0 },
			Look = { 2, 0, 0 },
			LeftHand = if side < 0 or two then { -1.3, 3.6, 1.2, -1, 0.1, 0.3 } else { -0.7, 3.3, -1.5, -1, 0, 0 },
			RightHand = if side > 0 or two then { 1.3, 3.6, 1.2, 1, 0.1, 0.3 } else { 0.7, 3.3, -1.5, 1, 0, 0 },
			LeftFoot = { -0.5, if side > 0 then -1.2 else 1.2, 0, if side > 0 then 0 else -26, 10 },
			RightFoot = { 0.5, if side > 0 then 1.2 else -1.2, 0, if side > 0 then -26 else 0, -10 },
		},
		if side > 0 or two then { 0.2, 0.1, 1 } else { 0.4, 0.2, -1 },
		if side < 0 or two then { -0.2, 0.1, 1 } else { -0.4, 0.2, -1 }
	)
end
local function best(side: number, startup: number, length: number, two: boolean?)
	return clip(length, {
		{ 0, if startup == 10 and side > 0 and not two then OPEN_ARMS else lunge(-side) },
		{ startup - 4, drawBack(side, two), "Out" },
		{ startup, lunge(side, two), "In" },
		{ startup + 8, lunge(side, two), "Linear" },
		{
			startup + 13,
			with(lunge(side, two), { Root = { -20, if two then 0 else 60 * side, 0, 0, -0.7, -0.6 } }),
			"Out",
		},
		{ length, OPEN_ARMS, "InOut" },
	}, { Contact = startup, Face = "Fierce" })
end

-- Fortress Breaker: puts the hammer on the floor, drags it along, and brings it through whatever is there.
local ON_THE_FLOOR = both({
	Root = { -14, -70, 0, 0, -0.75, 0.3 },
	Waist = { -8, -16, 0 },
	Look = { 0, 8, 0 },
	LeftHand = { -0.35, 3.6, -1.4, -1, 0, 0 },
	RightHand = { 1.05, 2.15, 1.45, 0.8, 0.2, 0.3 },
	LeftFoot = { -0.5, -1.3, 0, 0, 0 },
	RightFoot = { 0.6, 1.2, 0, -20, -40 },
}, { 0.3, -0.45, 1 }, { 0.2, 0.5, -0.8 })
local DRAGS = both(
	with(ON_THE_FLOOR, {
		Root = { -34, -50, 0, 0, -0.9, -0.2 },
		LeftFoot = { -0.5, 1.4, 0.4, -60, 0 },
		RightFoot = { 0.5, -1.2, 0, 0, -10 },
	}),
	{ 0.2, -0.3, 1 },
	{ 0.2, 0.5, -0.8 }
)
local THROUGH = both({
	Root = { -10, 50, 0, 0, -0.75, -0.9 },
	Waist = { 0, 24, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.5, 3.2, 0.7, -1, 0, 0.4 },
	RightHand = { 0.05, 3.9, -2.6, 1, 0, 0 },
	LeftFoot = { -0.7, 1.2, 0, -40, 20 },
	RightFoot = { 0.6, -1.7, 0, 0, 0 },
}, { -0.1, 0.12, -1 }, { -0.4, 0, 0.9 })
local AND_OUT = both(
	with(THROUGH, {
		Root = { 6, 86, 0, 0, -0.55, -0.7 },
		Waist = { 8, 30, 0 },
		RightHand = { -1.05, 5.1, -1.1, 1, 0.3, 0 },
	}),
	{ -0.7, 0.7, 0.2 },
	{ -0.4, -0.2, 0.9 }
)
local FortressBreaker = clip(52, {
	{ 0, OPEN_ARMS },
	{ 8, ON_THE_FLOOR, "Out" },
	{ 13, ON_THE_FLOOR, "Linear" },
	{ 19, DRAGS, "Out" },
	{ 24, THROUGH, "In" },
	{ 29, AND_OUT, "Out" },
	{ 40, AND_OUT, "Linear" },
	{ 52, OPEN_ARMS, "InOut" },
}, { Contact = 24, Faces = { { 0, "Calm" }, { 20, "Shout" }, { 40, "Calm" } } })

-- Windmill: the queen goes over his shoulder, both pieces turn round him, and he catches her without looking.
local OVER_THE_SHOULDER = both(
	with(OPEN_ARMS, {
		Root = { 8, 0, 0, 0, -0.1, 0 },
		Waist = { 8, 0, 0 },
		Look = { 0, 0, 0 },
		RightHand = { 1.0, 5.3, 0.5, 1, 0, 0.2 },
	}),
	{ 0.2, 0.6, 0.8 },
	{ -0.4, -0.45, 0.8 }
)
local CROSS = both({
	Root = { -6, 0, 0, 0, -0.5, 0 },
	Waist = { 0, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -2.45, 3.9, 0, -0.3, -1, 0 },
	RightHand = { 2.45, 3.9, 0, 0.3, -1, 0 },
	LeftFoot = { -0.7, 0.25, 0, -30, 0 },
	RightFoot = { 0.7, -0.25, 0, -30, 0 },
}, { 1, 0.05, -0.15 }, { -1, 0.05, 0.15 })
local CATCHES = both(
	with(OPEN_ARMS, {
		Root = { 6, -20, 0, 0, -0.06, 0 },
		Waist = { 4, -8, 0 },
		RightHand = { 1.0, 5.25, -0.35, 1, 0, 0.2 },
	}),
	{ 0.5, 0.8, 0.2 },
	{ -0.4, -0.45, 0.8 }
)
local mill = {
	{ 0, OPEN_ARMS },
	{
		7,
		with(OVER_THE_SHOULDER, { Root = { -8, 10, 0, 0, -0.3, 0 }, RightHand = { 0.7, 2.9, -1, 1, 0, 0.2 } }),
		"Out",
	},
	{ 12, OVER_THE_SHOULDER, "Out" },
	{ 17, with(CROSS, { Root = { -4, -70, 0, 0, -0.55, 0 } }), "InOut" },
	{ 20, CROSS, "In" },
}
local SPIN = 4 -- whole turns, eight blades past everybody: seven checks and the last
for quarter = 1, SPIN * 4 do
	table.insert(
		mill,
		{ 20 + quarter * 3.5, with(CROSS, { Spin = { quarter * 90, 0 }, Look = { -4, quarter * 90, 0 } }), "Linear" }
	)
end
table.insert(mill, { 82, with(CATCHES, { Spin = { SPIN * 360, 0 }, Look = { 0, SPIN * 360, 0 } }), "Out" })
table.insert(mill, { 94, with(OPEN_ARMS, { Spin = { SPIN * 360, 0 }, Look = { -2, SPIN * 360, 0 } }), "InOut" })
local Windmill =
	clip(94, mill, { Contact = 20, Faces = { { 0, "Calm" }, { 18, "Fierce" }, { 78, "Smug" }, { 90, "Calm" } } })

-- No Cameras: a flat hand over the lens.
local OVER_THE_LENS = both(
	with(STANDS, {
		Root = { -4, 30, 0, 0, -0.1, -0.2 },
		Waist = { -2, 12, 0 },
		RightHand = { 0.25, 4.55, -2.3, 1, -0.3, 0 },
		LeftHand = { -1.35, 2.3, 0.2, -1, 0, 0.5 },
	}),
	{ 0.5, -0.85, 0 },
	{ -0.4, -0.45, 0.8 }
)
local NoCameras = clip(21, {
	{ 0, OPEN_ARMS },
	{ 8, OVER_THE_LENS, "Out" },
	{ 14, OVER_THE_LENS, "Linear" },
	{ 21, OPEN_ARMS, "InOut" },
}, { Face = "Calm" })

return {
	BestAndBest = best(1, 10, 34),
	BestAgain = best(-1, 9, 33),
	BestLast = best(1, 10, 36, true),
	FortressBreaker = FortressBreaker,
	Windmill = Windmill,
	NoCameras = NoCameras,
}
