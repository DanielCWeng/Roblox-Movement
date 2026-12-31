--!nonstrict
-- The Pigeon in its cutscenes, when it has won, and when it hasn't, which it cannot tell apart.

local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local Steady = require("./Steady")

local clip, with = Steady.clip, Posture.with

local EATS = with(READY, {
	Root = { -78, 0, 0, 0, -0.62, -0.2 },
	Waist = { -16, 0, 0 },
	Look = { -86, 0, 0 },
	LeftFoot = { -0.5, -0.5, 0, 0, 14 },
	RightFoot = { 0.5, 0.2, 0, 0, -14 },
	Neck = { 0, 0.55, 0 },
})
local OVER_IT = with(EATS, { Root = { -62, 0, 0, 0, -0.5, 0 }, Look = { -70, 0, 0 }, Neck = { 0, 0.1, 0 } })
local UP =
	with(READY, { Root = { -4, 0, 0, 0, -0.06, 0 }, Waist = { 12, 0, 0 }, Look = { 0, 0, 0 }, Neck = { 0, 0.55, 0 } })
local WIDE = with(READY, {
	Root = { 6, 0, 0, 0, -0.04, -0.1 },
	Waist = { 22, 0, 0 },
	Look = { 18, 0, 0 },
	LeftArm = { 6, 0, -112, 0 },
	RightArm = { 6, 0, 112, 0 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.7, -0.2, 0, 0, 18 },
	RightFoot = { 0.7, 0.2, 0, 0, -18 },
	Neck = { 0, 0.4, 0 },
})

-- The Park (75): one crumb, twice. Then it notices that the light has changed.
local Domain = clip(75, {
	{ 0, READY },
	{ 10, OVER_IT, "InOut" },
	{ 15, EATS, "In" },
	{ 21, OVER_IT, "Out" },
	{ 26, EATS, "In" },
	{ 32, OVER_IT, "Out" },
	{ 37, UP, "Out" },
	{ 44, with(UP, { Look = { 34, 0, 0 } }), "InOut" },
	{ 58, with(UP, { Look = { 38, 0, 0 } }), "InOut" },
	{ 66, WIDE, "Out" },
	{ 75, WIDE, "InOut" },
}, { Faces = { { 0, "Calm" }, { 38, "Shock" }, { 62, "Grin" } } })

-- One coo (54): the throat fills, and the whole bird is behind it.
local FILLS = with(READY, {
	Root = { 4, 0, 0, 0, -0.1, 0.1 },
	Waist = { 20, 0, 0 },
	Look = { -26, 0, 0 },
	Neck = { 0, -0.35, -0.2 },
})
local Coo = clip(54, {
	{ 0, READY },
	{ 14, FILLS, "InOut" },
	{ 20, with(FILLS, { Root = { -26, 0, 0, 0, -0.3, -0.2 }, Look = { -8, 0, 0 }, Neck = { 0, 0.3, -0.2 } }), "InOut" },
	{ 28, with(FILLS, { Look = { -20, 0, 0 } }), "InOut" },
	{
		36,
		with(FILLS, { Root = { -28, 0, 0, 0, -0.34, -0.24 }, Look = { -6, 0, 0 }, Neck = { 0, 0.35, -0.2 } }),
		"InOut",
	},
	{ 54, READY, "InOut" },
}, { Faces = { { 0, "Shut" }, { 16, "Mutter" }, { 26, "Shut" }, { 32, "Shout" }, { 46, "Calm" } } })
local Stares = clip(60, { { 0, UP } }, { Looped = true, Face = "Shock" })
local Summons = clip(30, { { 0, READY }, { 10, WIDE, "Over" }, { 30, WIDE, "Linear" } }, { Face = "Shout" })

-- The finisher: goes down for the crumb (peck at 21), comes up chewing.
local PecksCrumb = clip(60, {
	{ 0, with(READY, { Look = { -40, 30, 0 } }) },
	{ 12, OVER_IT, "InOut" },
	{ 21, EATS, "In" },
	{ 27, OVER_IT, "Out" },
	{ 38, with(UP, { Look = { -10, 0, 0 } }), "InOut" },
	{ 60, UP, "InOut" },
}, { Faces = { { 0, "Calm" }, { 28, "Mutter" }, { 36, "Calm" }, { 42, "Shock" } } })

-- The answer to a parry: the fist arrives, and the breast doesn't move. It breathes in.
local ChestOut = clip(80, {
	{ 0, with(READY, { Look = { 0, 40, 0 } }) },
	{ 24, with(READY, { Look = { 0, 40, 0 } }), "Linear" },
	{
		32,
		with(READY, {
			Root = { 12, 0, 0, 0, 0, -0.3 },
			Waist = { 26, 0, 0 },
			Look = { -6, 0, 0 },
			LeftArm = { -34, 0, -40, 20 },
			RightArm = { -34, 0, 40, 20 },
			Neck = { 0, 0.4, 0.1 },
		}),
		"Over",
	},
	{
		80,
		with(
			READY,
			{
				Root = { 12, 0, 0, 0, 0, -0.3 },
				Waist = { 26, 0, 0 },
				Look = { -10, 0, 12 },
				Neck = { 0, 0.4, 0.1 },
				LeftArm = { -34, 0, -40, 20 },
				RightArm = { -34, 0, 40, 20 },
			}
		),
		"InOut",
	},
}, { Faces = { { 0, "Calm" }, { 26, "Smug" } } })

-- Comes down on somebody's king (24), wobbles, and has always been here.
local Entrance = clip(81, {
	{
		0,
		with(
			WIDE,
			{
				Root = { -30, 0, 0, 0, 0.2, 0 },
				LeftArm = { 0, 0, -150, 0 },
				RightArm = { 0, 0, 150, 0 },
				LeftLeg = { 50, 0, -8, -30, 20 },
				RightLeg = { 50, 0, 8, -30, 20 },
			}
		),
	},
	{
		12,
		with(WIDE, { Root = { 6, 0, 0, 0, 0.2, 0 }, LeftArm = { 0, 0, -60, 0 }, RightArm = { 0, 0, 60, 0 } }),
		"InOut",
	},
	{
		18,
		with(WIDE, { Root = { 6, 0, 0, 0, 0.2, 0 }, LeftArm = { 0, 0, -150, 0 }, RightArm = { 0, 0, 150, 0 } }),
		"InOut",
	},
	{
		24,
		with(
			READY,
			{
				Root = { -40, 0, 0, 0, -0.9, 0 },
				LeftArm = { 0, 0, -80, 0 },
				RightArm = { 0, 0, 80, 0 },
				Look = { 0, 0, 0 },
			}
		),
		"In",
	},
	{
		34,
		with(
			READY,
			{
				Root = { -10, 0, 7, 0, -0.1, 0 },
				LeftArm = { 0, 0, -70, 0 },
				RightArm = { 0, 0, 30, 0 },
				Look = { 0, 0, -7 },
			}
		),
		"Out",
	},
	{ 44, with(READY, { Look = { 0, 0, 0 }, Neck = { 0, 0.3, 0 } }), "InOut" },
	{ 50, with(READY, { Look = { 0, 40, 10 }, Neck = { 0, 0.3, 0 } }), "Out" },
	{ 81, with(READY, { Look = { 0, 40, 10 }, Neck = { 0, 0.3, 0 } }), "InOut" },
}, { Faces = { { 0, "Shock" }, { 42, "Calm" }, { 50, "Smug" } } })

-- Won: wings out, up on its toes, the head going round to every side of the park. (90, looped)
local function bows(yaw: number, up: boolean)
	return with(WIDE, {
		Root = { if up then 8 else -12, 0, 0, 0, if up then 0.06 else -0.3, 0 },
		Look = { if up then 24 else -10, yaw, 0 },
		LeftArm = { 6, 0, if up then -128 else -70, 0 },
		RightArm = { 6, 0, if up then 128 else 70, 0 },
		Neck = { 0, if up then 0.4 else -0.2, 0 },
	})
end
local Win = clip(
	96,
	{
		{ 0, bows(0, true) },
		{ 12, bows(-40, false), "InOut" },
		{ 24, bows(-40, true), "Over" },
		{ 44, bows(-40, true), "Linear" },
		{ 56, bows(40, false), "InOut" },
		{ 68, bows(40, true), "Over" },
		{ 88, bows(40, true), "Linear" },
		{ 96, bows(0, true), "InOut" },
	},
	{
		Looped = true,
		Faces = {
			{ 0, "Grin" },
			{ 12, "Shut" },
			{ 22, "Shout" },
			{ 40, "Grin" },
			{ 56, "Shut" },
			{ 66, "Shout" },
			{ 84, "Grin" },
		},
	}
)

-- Lost (207): the board beside it says so. A look at it. A wing behind the board, and now it says something else.
local AT_BOARD = with(READY, { Look = { -8, -62, 0 } })
local Defeat = clip(
	207,
	{
		{ 0, with(READY, { Look = { 0, 0, 0 } }) },
		{ 20, with(READY, { Look = { 0, 0, 0 } }), "Linear" },
		{ 25, AT_BOARD, "Out" }, -- the board
		{ 46, AT_BOARD, "Linear" },
		{ 50, with(READY, { Look = { 0, 6, 0 }, Neck = { 0, 0.2, 0 } }), "Out" }, -- you
		{ 62, with(READY, { Look = { 0, 6, 0 }, Neck = { 0, 0.2, 0 } }), "Linear" },
		{ 68, with(AT_BOARD, { RightArm = { 66, 0, 50, 10 }, RightWrist = { 0, 0, 0 } }), "InOut" },
		{
			78,
			with(
				AT_BOARD,
				{ Root = { -20, 14, 0, 0, -0.16, 0 }, RightArm = { 80, 0, 10, 14 }, RightWrist = { 0, 0, 0 } }
			),
			"In",
		},
		{ 92, with(READY, { Look = { 0, 6, 0 } }), "InOut" },
		{ 104, bows(0, true), "Over" },
		{ 130, bows(0, true), "Linear" },
		{ 142, bows(-36, false), "InOut" },
		{ 154, bows(-36, true), "Over" },
		{ 172, bows(-36, true), "Linear" },
		{ 184, bows(36, false), "InOut" },
		{ 196, bows(36, true), "Over" },
		{ 207, bows(36, true), "Linear" },
	},
	{
		Faces = {
			{ 0, "Calm" },
			{ 24, "Thin" },
			{ 48, "Shock" },
			{ 62, "Thin" },
			{ 80, "Smug" },
			{ 98, "Grin" },
			{ 150, "Shout" },
			{ 176, "Grin" },
		},
	}
)

return {
	Domain = Domain,
	Coo = Coo,
	Stares = Stares,
	Summons = Summons,
	PecksCrumb = PecksCrumb,
	ChestOut = ChestOut,
	Entrance = Entrance,
	Win = Win,
	Lose = Win, -- there is no difference that it knows of
	Defeat = Defeat,
	Wide = clip(1, { { 0, WIDE } }, { Face = "Grin" }),
}
