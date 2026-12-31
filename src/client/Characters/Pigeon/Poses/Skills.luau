--!nonstrict
--[[
	The Pigeon's four skills and its strut. Frames as in shared/Characters/Pigeon: startup, active, recovery. It never aims with
	a wing and never looks at what it does. It looks at you.
]]

local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local Steady = require("./Steady")

local clip, with = Steady.clip, Posture.with

------------------------------------------------------------------------------------------------
-- Peck (13, 30, 14): leans back for a look, and then five times forward. The body waits behind the head
------------------------------------------------------------------------------------------------

local ASIDE = with(READY, {
	Root = { 6, 0, 0, 0, -0.2, 0.3 },
	Waist = { 20, 0, 0 },
	Look = { 0, 46, 14 },
	LeftArm = { -40, 0, -26, 20 },
	RightArm = { -40, 0, 26, 20 },
	LeftFoot = { -0.55, -0.6, 0, 0, 10 },
	RightFoot = { 0.55, 0.5, 0, -10, -10 },
	Neck = { 0, 0, 0.3 },
})
local IN = with(READY, {
	Root = { -46, 0, 0, 0, -0.5, -0.7 },
	Waist = { -4, 0, 0 },
	Look = { -18, 0, 0 },
	LeftArm = { -78, 0, -24, 12 },
	RightArm = { -78, 0, 24, 12 },
	LeftFoot = { -0.5, -1, 0, 0, 8 },
	RightFoot = { 0.5, 0.8, 0, -46, -8 },
	Neck = { 0, 0.6, -0.1 },
})
local BACK = with(IN, { Root = { -32, 0, 0, 0, -0.42, -0.5 }, Look = { -4, 0, 0 }, Neck = { 0, -0.2, 0.25 } })
local pecks = { { 0, READY }, { 8, ASIDE, "Out" }, { 13, IN, "In" } }
for i = 1, 4 do
	table.insert(pecks, { 13 + i * 6 - 3, with(BACK, { Look = { -4, 0, if i % 2 == 0 then 9 else -9 } }), "Out" })
	table.insert(pecks, { 13 + i * 6, IN, "In" })
end
table.insert(pecks, { 43, with(BACK, { Root = { -20, 0, 0, 0, -0.3, -0.3 } }), "Out" })
table.insert(pecks, { 57, READY, "InOut" })
local Peck = clip(57, pecks, { Contact = 13, Faces = { { 0, "Smug" }, { 9, "Fierce" }, { 44, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Knock Them Over (19, 5, 20): one wing far out behind it, and then everything goes. It keeps looking at you
------------------------------------------------------------------------------------------------

local REACHES = with(READY, {
	Root = { -6, -78, 0, 0, -0.3, 0.1 },
	Waist = { 8, -34, 0 },
	Look = { 0, 44, 0 },
	RightArm = { -30, 0, 104, 4 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.4, -0.6, 0, 0, -20 },
	RightFoot = { 0.6, 0.7, 0, -20, -50 },
})
local SWEEPS = with(READY, {
	Root = { -22, 56, 0, 0, -0.46, -0.4 },
	Waist = { -4, 30, 0 },
	Look = { 0, -40, 0 },
	RightArm = { 88, 0, 64, 2 },
	RightWrist = { 0, 0, 0 },
	LeftArm = { -40, 0, -50, 14 },
	LeftFoot = { -0.6, -0.7, 0, 0, 40 },
	RightFoot = { 0.5, 0.9, 0, -44, 10 },
})
local PAST = with(SWEEPS, { Root = { -20, 84, 0, 0, -0.44, -0.4 }, Waist = { -2, 40, 0 }, RightArm = { 84, 0, 20, 6 } })
local KnockThemOver = clip(44, {
	{ 0, READY },
	{ 9, REACHES, "Out" },
	{ 15, with(REACHES, { Root = { -4, -86, 0, 0, -0.34, 0.14 }, RightArm = { -36, 0, 112, 4 } }), "InOut" },
	{ 19, SWEEPS, "In" },
	{ 24, PAST, "Out" },
	{ 32, with(PAST, { Root = { -20, 78, 0, 0, -0.36, -0.3 } }), "InOut" },
	{ 44, READY, "InOut" },
}, { Contact = 19, Faces = { { 0, "Smug" }, { 17, "Fierce" }, { 26, "Smug" } } })

------------------------------------------------------------------------------------------------
-- A Mess on the Board (16, 4, 14): shakes itself. Everything it has eaten today was in there somewhere
------------------------------------------------------------------------------------------------

local FLUFFS = with(READY, {
	Root = { -6, 0, 0, 0, -0.4, 0.1 },
	Waist = { 14, 0, 0 },
	Look = { 0, 0, 0 },
	LeftArm = { 10, 0, -58, 40 },
	RightArm = { 10, 0, 58, 40 },
	Neck = { 0, -0.3, 0.1 },
})
local function shakes(side: number)
	return with(FLUFFS, {
		Root = { -6, 16 * side, 10 * side, 0, -0.42, 0.1 },
		Waist = { 14, 14 * side, 0 },
		Look = { 0, 0, -16 * side },
	})
end
local Mess = clip(34, {
	{ 0, READY },
	{ 5, shakes(1), "Out" },
	{ 8, shakes(-1), "InOut" },
	{ 11, shakes(1), "InOut" },
	{
		16,
		with(FLUFFS, {
			Root = { -34, 0, 0, 0, -0.5, -0.4 },
			Look = { -20, 0, 0 },
			LeftArm = { 70, 0, -36, 10 },
			RightArm = { 70, 0, 36, 10 },
			Neck = { 0, 0.3, 0 },
		}),
		"In",
	},
	{
		21,
		with(
			FLUFFS,
			{
				Root = { -26, 0, 0, 0, -0.4, -0.3 },
				LeftArm = { 60, 0, -70, 6 },
				RightArm = { 60, 0, 70, 6 },
				Look = { 0, 40, 0 },
			}
		),
		"Out",
	},
	{ 34, READY, "InOut" },
}, { Contact = 16, Faces = { { 0, "Shut" }, { 15, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Take Off (9, 45, 2), and down again (7, up to 45), and the landing, which has a clip of its own
------------------------------------------------------------------------------------------------

local CROUCHES = with(READY, {
	Root = { -30, 0, 0, 0, -0.9, 0.1 },
	Waist = { 6, 0, 0 },
	Look = { 14, 0, 0 },
	LeftArm = { -20, 0, -140, 4 },
	RightArm = { -20, 0, 140, 4 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	Neck = { 0, -0.2, 0 },
})
local function climbs(up: number, left: number, right: number)
	return {
		Root = { -6, 0, 0, 0, 0, 0 },
		Waist = { 8, 0, 0 },
		Look = { -16, 0, 0 }, -- looks down at whoever stayed there
		LeftArm = { 6, 0, -up, 6 },
		RightArm = { 6, 0, up, 6 },
		LeftWrist = { 0, 0, 0 },
		RightWrist = { 0, 0, 0 },
		LeftLeg = { left, 0, -6, -56, -24 },
		RightLeg = { right, 0, 6, -56, -24 },
		Neck = { 0, 0.25, 0 },
	}
end
local flaps = { { 0, READY }, { 6, CROUCHES, "Out" }, { 10, climbs(24, 0, 0), "In" } }
for i = 1, 5 do
	table.insert(flaps, { 10 + i * 9 - 5, climbs(150, 52, -6), "InOut" })
	table.insert(flaps, { 10 + i * 9, climbs(26, -6, 52), "In" })
end
table.insert(flaps, { 56, climbs(100, 20, 20), "InOut" })
local TakeOff = clip(56, flaps, { Contact = 9, Faces = { { 0, "Fierce" }, { 14, "Smug" } } })

local DIVES = {
	Root = { -128, 0, 0, 0, 0, 0 },
	Waist = { 6, 0, 0 },
	Look = { -52, 0, 0 },
	LeftArm = { -160, 0, -12, 4 }, -- folded along the body
	RightArm = { -160, 0, 12, 4 },
	LeftWrist = { -10, 0, 0 },
	RightWrist = { -10, 0, 0 },
	LeftLeg = { -10, 0, -3, -14, -50 },
	RightLeg = { -10, 0, 3, -14, -50 },
	Neck = { 0, 0.4, 0 },
}
DIVES.LeftArm, DIVES.RightArm = { -20, 0, 2, 4 }, { -20, 0, -2, 4 }
local Swoop = clip(52, {
	{ 0, climbs(130, 20, 20) },
	{ 4, with(climbs(150, 60, 60), { Root = { -40, 0, 0, 0, 0.3, 0 } }), "Out" },
	{ 8, DIVES, "In" },
	{ 52, with(DIVES, { Root = { -132, 0, 0, 0, 0, 0 } }), "InOut" },
}, { Contact = 7, Face = "Fierce" })
-- It lands like somebody who has never seen this done. Then it was on purpose.
local THUMP = {
	Root = { -78, 0, 0, 0, -1.2, -0.4 },
	Waist = { 4, 0, 0 },
	Look = { -10, 0, 0 },
	LeftArm = { 10, 0, -96, 4 },
	RightArm = { 10, 0, 96, 4 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftLeg = { -24, 0, -14, -30, -50 },
	RightLeg = { 10, 0, 14, -60, -50 },
	Neck = { 0, -0.2, 0 },
}
local SwoopLands = clip(26, {
	{ 0, THUMP },
	{ 5, with(THUMP, { Root = { -66, 0, 8, 0, -1.0, -0.2 }, RightLeg = { 50, 0, 14, -80, -20 } }), "Out" },
	{
		13,
		with(
			READY,
			{
				Root = { -34, 0, 0, 0, -0.8, 0 },
				Look = { 6, 20, 0 },
				LeftArm = { 0, 0, -60, 10 },
				RightArm = { 0, 0, 60, 10 },
			}
		),
		"InOut",
	},
	{ 26, READY, "InOut" },
}, { Faces = { { 0, "Shock" }, { 12, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Strut (5, 45, 6): the walk of somebody who owns the pavement
------------------------------------------------------------------------------------------------

local function parade(stride: number, arms)
	return Steady.walk(
		Gait.new({
			Stride = stride,
			Reach = 0.95,
			Lift = 0.95,
			Lean = -16,
			Height = -0.04,
			Bounce = 0.13,
			Twist = 12,
			Sway = 9,
			Width = 0.9,
			Arms = { 0, 0, 0, 0 },
			Hands = arms,
			Look = { 14, 0, 0 },
		}),
		1
	)
end
local PROUD = with(READY, {
	Root = { 4, 0, 0, 0, -0.04, 0 },
	Waist = { 20, 0, 0 },
	Look = { 16, 40, 0 },
	LeftArm = { -22, 0, -16, 26 },
	RightArm = { -22, 0, 16, 26 },
	Neck = { 0, 0.3, 0 },
})
local HIPS = {
	LeftArm = { -24, 0, -20, 30 },
	RightArm = { -24, 0, 20, 30 },
	LeftWrist = { -40, 0, 0 },
	RightWrist = { -40, 0, 0 },
}
local Parade = parade(8, HIPS)
local Strut = Steady.steps(Parade, 56, READY, PROUD, { Contact = 5, Face = "Smug" })

-- Over whatever it does with its legs, while it celebrates: up and down goes the head.
local Celebrates = clip(28, {
	{ 0, PROUD },
	{ 7, with(PROUD, { Look = { -14, 40, 0 }, Neck = { 0, -0.15, -0.3 }, Waist = { 14, 0, 0 } }), "InOut" },
	{ 14, with(PROUD, { Look = { 18, -40, 0 } }), "InOut" },
	{ 21, with(PROUD, { Look = { -14, -40, 0 }, Neck = { 0, -0.15, -0.3 }, Waist = { 14, 0, 0 } }), "InOut" },
	{ 28, PROUD, "InOut" },
}, { Looped = true, Face = "Smug" })

return {
	Peck = Peck,
	KnockThemOver = KnockThemOver,
	Mess = Mess,
	TakeOff = TakeOff,
	Swoop = Swoop,
	SwoopLands = SwoopLands,
	Strut = Strut,
	Parade = Parade,
	Celebrates = Celebrates,
	Proud = Steady.clip(1, { { 0, PROUD } }, { Face = "Smug" }),
	Dives = Steady.clip(1, { { 0, DIVES } }, { Face = "Fierce" }),
	Thump = Steady.clip(1, { { 0, THUMP } }, { Face = "Shock" }),
}
