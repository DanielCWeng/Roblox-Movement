--!nonstrict
-- Fischer standing, walking, dashing and behind his briefcase. docs/v3/characters/fischer.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")
local STANDS = require("./Stands")

local clip, with = Clip.new, Posture.with
local blade, case = Hold.blade, Hold.case

-- Eight seconds of nothing. Then he looks up at the lamp and moves half a step out of its light, and back the next time.
local function outOfTheLight(at: number, side: number): { any }
	local away = with(STANDS, {
		Root = { 1, -10, 0, 0.55 * side, -0.03, 0 },
		LeftHand = { -1.24 + 0.55 * side, 2.2, 0.05, -0.7, 0.1, 0.6 },
		RightHand = { 1.3 + 0.55 * side, 2.22, -0.1, 0.7, 0.1, 0.6 },
		LeftFoot = { -0.42 + 0.55 * side, -0.12, 0, 0, 5 },
		RightFoot = { 0.46 + 0.55 * side, 0.16, 0, 0, -14 },
	})
	local from, to = if side > 0 then STANDS else away, if side > 0 then away else STANDS
	if side < 0 then
		from = with(STANDS, {
			Root = { 1, -10, 0, 0.55, -0.03, 0 },
			LeftHand = { -0.69, 2.2, 0.05, -0.7, 0.1, 0.6 },
			RightHand = { 1.85, 2.22, -0.1, 0.7, 0.1, 0.6 },
			LeftFoot = { 0.13, -0.12, 0, 0, 5 },
			RightFoot = { 1.01, 0.16, 0, 0, -14 },
		})
	end
	local looksUp = { 34, -28 * side, 0 }
	local lead = if side > 0 then "RightFoot" else "LeftFoot"
	local stepping = with(from, {
		Root = { 1, -10, -3 * side, from.Root[4] + 0.3 * side, -0.07, 0 },
		Look = { 10, -14 * side, 0 },
		[lead] = { to[lead][1], to[lead][2], 0.22, -12, to[lead][5] },
	})
	return {
		{ at, from, "Linear" },
		{ at + 16, with(from, { Look = looksUp }), "InOut" },
		{ at + 74, with(from, { Look = looksUp }), "Linear" },
		{ at + 92, stepping, "InOut" },
		{ at + 104, with(to, { Look = { 4, -6 * side, 0 } }), "Out" },
		{ at + 122, to, "InOut" },
	}
end
local idle = { { 0, STANDS } }
for _, key in outOfTheLight(420, 1) do
	table.insert(idle, key)
end
for _, key in outOfTheLight(900, -1) do
	table.insert(idle, key)
end
local Idle = clip(1024, idle, { Looped = true })

-- Long even steps; the case hangs still while the other arm swings a little.
local Walk = Hold.steady(
	Gait.new({
		Stride = 9.4,
		Reach = 1.18,
		Lift = 0.34,
		Lean = 1,
		Height = -0.08,
		Bounce = 0.05,
		Twist = 5,
		Sway = 1.5,
		Width = 0.75,
		Arms = { 20, 18, 9, 14 },
		Head = 0.5,
	}),
	{ 0.22, -0.5, 0.84 },
	{ 0, -1, 0 }
)
-- Late for a train.
local Sprint = Hold.steady(
	Gait.new({
		Stride = 17,
		Reach = 1.62,
		Lift = 0.95,
		Lean = 31,
		Height = -0.2,
		Bounce = 0.1,
		Twist = 13,
		Sway = 2,
		Width = 0.8,
		Float = 0.3,
		Arms = { 44, 50, 13, 34 },
		Head = 1,
		Look = { 0, 0, 0 },
		Face = "Fierce",
	}),
	{ 0.35, -0.12, 0.93 },
	{ 0, -0.8, 0.6 }
)

-- As narrow as he can be: he goes through a gap that is about to close.
local function gap(side: number, turn: number)
	return case(
		blade({
			Root = { 0, turn * side, -9 * side, 0, -0.2, 0 },
			Waist = { -4, 6 * side, 0 },
			Look = { 0, 26 * side, 0 },
			LeftHand = { -0.5, 2.6, -0.55 * side, -0.8, 0.2, 0.4 },
			RightHand = { 0.5, 2.6, 0.45 * side, 0.8, 0.2, 0.4 },
			LeftFoot = { -0.75, 0.1, if side > 0 then 0 else 0.18, -10, 70 * side },
			RightFoot = { 0.75, -0.1, if side > 0 then 0.18 else 0, -10, 70 * side },
		}, { 0.1 * side, -0.9, -0.3 }),
		{ 0, -1, 0.1 },
		{ 1, 0, 0 }
	)
end
local function sidestep(side: number)
	return clip(16, {
		{ 0, STANDS },
		{ 2, gap(side, 78), "Out" },
		{ 11, gap(side, 78), "Linear" },
		{ 13, gap(side, 34), "In" },
		{ 16, STANDS, "InOut" },
	}, { Face = "Calm" })
end

local RUSHES = blade({
	Root = { -34, 34, 0, 0, -0.7, -0.4 },
	Waist = { -10, 10, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.1, 2.7, 0.9, -0.8, 0, 0.6 },
	RightHand = { 0.9, 3.2, -1.2, 1, -0.2, 0.3 },
	LeftFoot = { -0.4, 1.8, 0.2, -60, 0 },
	RightFoot = { 0.45, -1.05, 0.08, 0, 0 },
}, { -0.1, -0.15, -1 })
local DashFront = clip(20, {
	{ 0, STANDS },
	{ 4, RUSHES, "Out" },
	{ 20, with(RUSHES, { Root = { -38, 40, 0, 0, -0.8, -0.6 }, LeftFoot = { -0.4, 1.5, 0.4, -60, 0 } }), "InOut" },
}, { Face = "Fierce" })
local THRUSTS = blade(
	with(RUSHES, {
		Root = { -22, 66, 0, 0, -0.75, -0.9 },
		Waist = { -6, 12, 0 },
		RightHand = { 0.3, 3.8, -2.9, 1, -0.2, 0.2 },
		LeftHand = { -1.0, 3.0, 1.0, -0.8, 0, 0.6 },
		LeftFoot = { -0.5, 1.6, 0, -50, 20 },
		RightFoot = { 0.5, -1.7, 0, 0, 0 },
	}),
	{ 0, 0.02, -1 }
)
local DashStrike = clip(18, {
	{ 0, THRUSTS },
	{ 4, blade(with(THRUSTS, { Root = { -26, 74, 0, 0, -0.85, -1.15 } }), { 0, 0, -1 }), "Out" },
	{ 18, STANDS, "InOut" },
}, { Contact = 0, Face = "Fierce" })
local DashStrikeRook = clip(18, {
	{
		0,
		blade(
			with(THRUSTS, { Root = { -24, 70, 0, 0, -0.8, -1 }, RightHand = { 0.2, 3.9, -2.4, 1, 0, 0 } }),
			{ -0.5, 0.2, -1 }
		),
	},
	{
		5,
		blade(
			with(THRUSTS, { Root = { -28, 88, 0, 0, -0.85, -1.1 }, RightHand = { -0.9, 3.5, -1.9, 1, 0, 0 } }),
			{ -1, -0.2, -0.4 }
		),
		"Out",
	},
	{ 18, STANDS, "InOut" },
}, { Contact = 0, Face = "Fierce" })

-- Two steps back, upright, as if somebody had come too near.
local BACKS = case(
	blade({
		Root = { 7, -18, 0, 0, -0.3, 0.3 },
		Waist = { 4, 0, 0 },
		Look = { -6, 0, 0 },
		LeftHand = { -0.75, 3.1, -1.1, -1, 0, 0.3 },
		RightHand = { 1.45, 2.5, 0.35, 0.8, 0, 0.6 },
		LeftFoot = { -0.45, -1.15, 0, 16, 0 },
		RightFoot = { 0.5, 0.95, 0, -20, -10 },
	}, { 0.5, -0.6, -0.4 }),
	{ 0, -1, 0 },
	{ 0.2, 0, 1 }
)
local DashBack = clip(16, { { 0, STANDS }, { 4, BACKS, "Out" }, { 10, BACKS, "Linear" }, { 16, STANDS, "InOut" } })

-- The briefcase, held up flat between him and the world.
local BEHIND_CASE = case(
	blade({
		Root = { -5, -8, 0, 0, -0.3, 0.1 },
		Waist = { -4, 0, 0 },
		Look = { -4, 0, 0 },
		LeftHand = { -0.05, 4.75, -1.35, -1, -0.2, 0.2 },
		RightHand = { 1.25, 2.9, 0.1, 1, -0.2, 0.5 },
		LeftFoot = { -0.55, -0.55, 0, 0, 8 },
		RightFoot = { 0.6, 0.65, 0, -10, -24 },
	}, { 0.6, 0.35, -0.7 }),
	{ 0, -1, -0.12 },
	{ 0, 0, 1 }
)
local function hides(changes)
	return case(with(BEHIND_CASE, changes), { 0, -1, -0.12 }, { 0, 0, 1 })
end
local Block = clip(60, { { 0, BEHIND_CASE }, { 30, BEHIND_CASE, "Linear" } }, { Looped = true })
local BlockHit = clip(14, {
	{ 0, hides({ Root = { 5, -8, 0, 0, -0.4, 0.4 }, LeftHand = { -0.05, 4.65, -0.9, -1, -0.2, 0.2 } }) },
	{ 14, BEHIND_CASE, "Out" },
}, { Face = "Shut" })
-- He opens it towards them, the blow goes in, he shuts it and looks at them over the edge.
local OPENS = hides({ Root = { -8, 10, 0, 0, -0.32, -0.1 }, LeftHand = { 0.05, 4.7, -1.75, -1, -0.2, 0.2 } })
local Parry = clip(26, {
	{ 0, BEHIND_CASE },
	{ 3, OPENS, "Out" },
	{ 8, OPENS, "Linear" },
	{ 11, hides({ Root = { 2, -16, 0, 0, -0.25, 0.15 }, LeftHand = { -0.4, 4.3, -0.95, -1, -0.2, 0.2 } }), "In" },
	{
		18,
		hides({
			Root = { 2, -16, 0, 0, -0.2, 0.15 },
			LeftHand = { -0.4, 4.25, -0.95, -1, -0.2, 0.2 },
			Look = { 0, 0, 0 },
		}),
		"Out",
	},
	{ 26, STANDS, "InOut" },
}, { Faces = { { 0, "Calm" }, { 11, "Smug" }, { 24, "Calm" } } })

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	DashFront = DashFront,
	DashStrike = DashStrike,
	["DashStrike:Rook"] = DashStrikeRook,
	DashBack = DashBack,
	DashSide = sidestep(1),
	DashSideRight = sidestep(-1),
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
}
