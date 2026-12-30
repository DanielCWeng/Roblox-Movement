--!nonstrict
-- Hikaru's four skills, their follow-ups, Premove and King Walk. Frames are those of shared/Characters/Hikaru.

local Clip = require("../../../Anim/Clip")
local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- Takes: points at 16, yanks, and kicks them up at 34 while he looks at the other screen
------------------------------------------------------------------------------------------------

local POINTS = {
	Root = { -6, 58, 0, 0, -0.26, -0.3 },
	Waist = { 0, 22, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.05, 4.4, -2.85, 1, -0.4, 0 },
	LeftHand = { -0.95, 2.8, -0.2, -1, 0, 0.6 },
	LeftFoot = { -0.5, 0.55, 0, 0, 30 },
	RightFoot = { 0.45, -0.95, 0, 0, 6 },
}
local YANKS = {
	Root = { 14, -8, 0, 0, -0.5, 0.3 },
	Waist = { 8, -20, 0 },
	Look = { 2, 0, 0 },
	RightHand = { 1.35, 3.0, 0.35, 1, 0.1, 0.8 },
	LeftHand = { -0.9, 3.6, -0.9, -1, -0.2, 0.3 },
	LeftFoot = { -0.5, -0.9, 0, 0, 6 },
	RightFoot = { 0.6, 0.75, 0, -20, -20 },
}
local KICKS_UP = {
	Root = { 24, 14, 0, 0, -0.1, -0.1 },
	Waist = { -12, 0, 0 },
	Look = { 0, 46, 0 },
	LeftHand = { -1.3, 3.2, 0.2, -1, 0, 0.5 },
	RightHand = { 1.25, 2.9, 0.4, 1, 0, 0.5 },
	LeftFoot = { -0.4, 0.05, 0, -20, 10 },
	RightFoot = { 0.2, -1.65, 3.7, 66, 0 },
}
local Takes = clip(48, {
	{ 0, READY },
	{ 6, with(POINTS, { RightHand = { 0.35, 4.7, -1.7, 1, -0.4, 0 } }), "Out" },
	{ 9, POINTS, "Out" },
	{ 14, with(POINTS, { RightHand = { 0.02, 4.55, -2.8, 1, -0.4, 0 }, RightWrist = { 24, 0, 0 } }), "InOut" },
	{ 16, with(POINTS, { RightWrist = { -14, 0, 0 } }), "In" },
	{ 21, YANKS, "Out" },
	{ 28, with(YANKS, { Look = { 0, 30, 0 }, RightFoot = { 0.6, 1.0, 0.2, -50, -10 } }), "InOut" },
	{ 34, KICKS_UP, "In" },
	{ 38, with(KICKS_UP, { Root = { 26, 16, 0, 0, -0.05, -0.05 } }), "Out" },
	{ 48, READY, "InOut" },
}, { Contact = 16, Faces = { { 4, "Fierce" }, { 18, "Smug" }, { 44, "Calm" } } })

-- He was never over there. A chop to the neck, from behind.
local TakesBehind = clip(28, {
	{ 0, POINTS },
	{
		6,
		with(READY, {
			Root = { 6, -58, 0, 0, -0.12, 0.1 },
			Waist = { 8, -34, 0 },
			RightHand = { 1.2, 5.7, 0.5, 1, -0.2, 0.4 },
			LeftHand = { -0.4, 3.9, -1.7 },
		}),
		"Out",
	},
	{
		10,
		{
			Root = { -22, 52, 0, 0, -0.46, -0.8 },
			Waist = { -12, 26, 0 },
			Look = { -4, 0, 0 },
			RightHand = { -0.35, 3.75, -2.75, 1, 0.2, 0 },
			LeftHand = { -1.05, 2.9, 0.1, -1, 0, 0.7 },
			LeftFoot = { -0.5, 0.95, 0, -40, 20 },
			RightFoot = { 0.5, -1.2, 0, 0, 6 },
		},
		"In",
	},
	{ 28, READY, "InOut" },
}, { Contact = 10, Faces = { { 0, "Smug" }, { 8, "Fierce" }, { 22, "Calm" } } })

------------------------------------------------------------------------------------------------
-- King Toss: an open hand at 16; caught: up, once round, away. Not caught: the pocket
------------------------------------------------------------------------------------------------

local REACHES = {
	Root = { -20, 60, 0, 0, -0.42, -0.8 },
	Waist = { -8, 22, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0, 4.35, -3.0, 1, -0.2, 0.1 },
	LeftHand = { -0.95, 3.0, 0, -1, 0, 0.7 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.5, 0.95, 0, -40, 20 },
	RightFoot = { 0.45, -1.35, 0, 0, 4 },
}
local KingToss = clip(40, {
	{ 0, READY },
	{
		9,
		with(READY, {
			Root = { 4, -52, 0, 0, -0.42, 0.25 },
			Waist = { 4, -24, 0 },
			RightHand = { 1.5, 4.4, 0.3, 1, -0.2, 0.6 },
			RightWrist = { 70, 0, 0 },
			LeftHand = { -0.45, 3.9, -1.7 },
		}),
		"Out",
	},
	{ 16, REACHES, "In" },
	{ 22, with(REACHES, { RightWrist = { 10, 0, 0 } }), "Out" },
	{ 40, READY, "InOut" },
}, { Contact = 16, Faces = { { 8, "Fierce" }, { 34, "Calm" } } })

local LIFTS = {
	Root = { 12, 0, 0, 0, -0.3, 0.3 },
	Waist = { 10, 0, 0 },
	Look = { 10, 0, 0 },
	RightHand = { 0.25, 4.75, -1.9, 1, -0.2, 0.1 },
	LeftHand = { -0.25, 4.75, -1.9, -1, -0.2, 0.1 },
	LeftFoot = { -0.75, -0.5, 0, 0, 14 },
	RightFoot = { 0.8, 0.4, 0, 0, -20 },
}
local THROWN = {
	Root = { -34, 30, 0, 0, -0.6, -0.9 },
	Waist = { -20, 16, 0 },
	Look = { 0, 0, 0 },
	RightHand = { -0.1, 4.2, -2.75, 1, -0.1, 0 },
	LeftHand = { -1.6, 3.2, 0.6, -1, 0, 0.5 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.5, 1.4, 0.5, -60, 10 },
	RightFoot = { 0.5, -1.25, 0, 0, 6 },
}
-- From the catch on: 22 frames of holding, then the throw. Spin comes on top of the short way from the key before, so two
-- thirds of the turn have to be said and the last one doesn't.
local TURNS = with(LIFTS, { Root = { 6, 0, -12, 0, -0.45, 0.1 }, LeftFoot = { -0.8, 0, 0, -20, 30 } })
local KingTossHold = clip(42, {
	{ 0, REACHES },
	{ 6, LIFTS, "Out" },
	{ 11, with(TURNS, { Spin = { -120 } }), "In" },
	{ 16, with(TURNS, { Spin = { -240 } }), "Linear" },
	{ 20, with(LIFTS, { Root = { 10, 10, 0, 0, -0.4, 0.3 } }), "Linear" },
	{ 23, THROWN, "In" },
	{ 29, with(THROWN, { Root = { -36, 34, 0, 0, -0.64, -1 } }), "Out" },
	-- Dusts his hands off.
	{
		35,
		with(READY, {
			LeftHand = { -0.12, 3.5, -1.5, -1, -0.3, 0.2 },
			RightHand = { 0.14, 3.7, -1.5, 1, -0.3, 0.2 },
		}),
		"InOut",
	},
	{
		38,
		with(READY, {
			LeftHand = { -0.12, 3.75, -1.5, -1, -0.3, 0.2 },
			RightHand = { 0.14, 3.45, -1.5, 1, -0.3, 0.2 },
		}),
		"InOut",
	},
	{ 42, READY, "InOut" },
}, { Contact = 22, Faces = { { 0, "Fierce" }, { 26, "Smug" }, { 40, "Calm" } } })
-- The other end of it: hanging from his hands, once round him. Their root stays where he holds it, three studs in front,
-- and only the picture goes round; so this pose has to know where his hips have turned to.
local HANGS = {
	Waist = { -18, 0, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { -0.3, 4.5, -1.1, -1, -0.4, 0 },
	RightHand = { 0.3, 4.5, -1.1, 1, -0.4, 0 },
	LeftLeg = { 38, 0, -8, -50, -20 },
	RightLeg = { 4, 0, 8, -26, -30 },
}
local HOLD_FRAMES = 22
local HELD_AT = CFrame.new(0, 0, -3) * CFrame.Angles(0, math.pi, 0) -- as in the move's HoldOffset
local round = {}
local turned = 0
for frame = 0, HOLD_FRAMES do
	local hips = KeyframeSampler.sample(KingTossHold, frame / 60).Root or { 0, 0, 0 }
	local look = CFrame.Angles(math.rad(hips[1]), math.rad(hips[2]), math.rad(hips[3])).LookVector
	local now = math.deg(math.atan2(-look.X, -look.Z))
	turned += (now - turned + 180) % 360 - 180 -- goes on past half a turn
	local way = HELD_AT:Inverse() * CFrame.Angles(0, math.rad(turned), 0) * HELD_AT
	table.insert(round, { frame, with(HANGS, { Root = { 0, turned, 0, way.X, 0.25, way.Z } }), "Linear" })
end
local KingTossHeld = clip(HOLD_FRAMES, round, { Face = "Shock" })

-- Out of the pocket, and away like a coin.
local SpareKing = clip(25, {
	{
		0,
		with(READY, { Root = { -6, -46, 0, 0, -0.34, 0.1 }, RightHand = { 0.45, 2.7, -0.75, 1, 0, 0.6 } }),
	},
	{
		6,
		{
			Root = { -16, 40, 0, 0, -0.4, -0.7 },
			Waist = { -8, 26, 0 },
			Look = { 0, 0, 0 },
			RightHand = { -0.35, 4.2, -2.7, 1, 0, 0 },
			LeftHand = { -1.1, 3.0, 0.1, -1, 0, 0.6 },
			RightWrist = { 50, 0, 0 },
			LeftFoot = { -0.5, 0.8, 0, -36, 20 },
			RightFoot = { 0.5, -1.15, 0, 0, 6 },
		},
		"In",
	},
	{ 25, READY, "InOut" },
}, { Contact = 6, Faces = { { 0, "Smug" }, { 20, "Calm" } } })

------------------------------------------------------------------------------------------------
-- Bullet Brawl: neck, neck, then only the arms move; at 92 a full kick
------------------------------------------------------------------------------------------------

local PLANTED = {
	Root = { -16, 0, 0, 0, -0.52, -0.3 },
	Waist = { -6, 0, 0 },
	Look = { 2, 0, 0 },
	LeftFoot = { -0.72, -0.8, 0, 0, 10 },
	RightFoot = { 0.75, 0.75, 0, -24, -20 },
}
-- Where the fists land, in turns: a fan in front of him.
local FAN = { { 0.15, 3.7 }, { -0.55, 2.7 }, { 0.75, 3.3 }, { -0.2, 2.4 }, { 0.5, 4.0 }, { -0.75, 3.4 } }
local function blow(count: number): Posture.Description
	local spot = FAN[count % #FAN + 1]
	local left = count % 2 == 0
	local near = { -0.95, 2.75, -0.45, -1, -0.1, 0.7 }
	local far = { if left then spot[1] - 0.2 else spot[1] + 0.2, spot[2], -2.75, if left then -1 else 1, 0, 0.2 }
	local side = if left then -1 else 1
	return with(PLANTED, {
		Waist = { -8, 26 * side, 0 },
		LeftHand = if left then far else near,
		RightHand = if left then { 0.95, near[2], near[3], 1, -0.1, 0.7 } else far,
	})
end
local brawl = {
	{ 0, READY },
	{ 5, with(READY, { Look = { 0, 0, 34 }, Root = { -4, -10, 0, 0, -0.3, 0 } }), "Out" },
	{ 10, with(READY, { Look = { 0, 0, -34 }, Root = { -4, -4, 0, 0, -0.36, 0 } }), "InOut" },
}
for count = 0, 25 do
	table.insert(brawl, { 14 + count * 3, blow(count), "Out" })
end
local LAST = {
	Root = { 30, -86, 0, 0, -0.12, -0.7 },
	Waist = { -10, 14, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.4, 3.9, -1.0, -1, 0, 0.3 },
	RightHand = { 0.9, 3.0, 0.9, 1, 0, 0.4 },
	LeftFoot = { -0.1, -2.75, 2.7, 20, -70 },
	RightFoot = { 0.2, 0.2, 0, -10, -80 },
}
for _, key in
	{
		{ 92, LAST, "In" },
		{ 97, with(LAST, { Root = { 32, -90, 0, 0, -0.1, -0.85 } }), "Out" },
		{ 108, READY, "InOut" },
	}
do
	table.insert(brawl, key)
end
local BulletBrawl =
	clip(108, brawl, { Contact = 14, Faces = { { 0, "Smug" }, { 14, "Shout" }, { 88, "Fierce" }, { 102, "Calm" } } })

------------------------------------------------------------------------------------------------
-- Increment: a hop, a kick at 13, nothing, a kick at 33
------------------------------------------------------------------------------------------------

local KICK = {
	Root = { 22, -74, 0, 0, -0.02, -0.5 },
	Waist = { -6, 16, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.2, 3.8, -1.1, -1, 0, 0.3 },
	RightHand = { 0.8, 3.0, 0.8, 1, 0, 0.4 },
	LeftFoot = { 0, -2.6, 2.9, 24, -64 },
	RightFoot = { 0.2, 0.15, 0, -30, -70 },
}
local CHAMBER = with(KICK, {
	Root = { 14, -64, 0, 0, 0.02, -0.2 },
	LeftFoot = { 0, -1.0, 2.1, 10, -60 },
})
-- The other leg, once round and higher.
local HIGH = with(Posture.mirror(KICK), {
	Root = { 30, 80, 0, 0, 0.12, -0.45 },
	RightFoot = { 0, -2.4, 3.9, 40, 60 },
})
local Increment = clip(51, {
	{ 0, READY },
	{ 5, with(READY, { Root = { -14, -30, 0, 0, -0.6, 0 } }), "Out" },
	{ 9, CHAMBER, "Out" },
	{ 13, KICK, "In" },
	{ 17, with(KICK, { Root = { 24, -78, 0, 0, 0, -0.6 } }), "Out" },
	-- A beat of nothing.
	{ 24, with(READY, { Root = { -10, 10, 0, 0, -0.44, -0.2 }, Waist = { 0, 20, 0 } }), "InOut" },
	{ 29, with(READY, { Root = { -4, 60, 0, 0, -0.2, -0.2 }, Spin = { 170 }, Look = { 0, 50, 0 } }), "In" },
	{ 33, with(HIGH, { Spin = { 360 } }), "Linear" },
	{ 37, with(HIGH, { Root = { 32, 86, 0, 0, 0.12, -0.55 } }), "Out" },
	{ 51, READY, "InOut" },
}, { Contact = 13, Faces = { { 8, "Fierce" }, { 18, "Calm" }, { 28, "Fierce" }, { 44, "Calm" } } })

------------------------------------------------------------------------------------------------
-- Premove, the kick from above, King Walk
------------------------------------------------------------------------------------------------

local THINKS = {
	Root = { 2, -14, 0, 0, -0.06, 0 },
	Waist = { -4, 0, 0 },
	Look = { -8, 0, 4 },
	LeftHand = { 0.3, 3.35, -0.95, -1, -0.3, 0.2 },
	RightHand = { 0.12, 4.45, -1.0, 1, -0.6, 0 },
	LeftFoot = { -0.5, -0.1, 0, 0, 8 },
	RightFoot = { 0.55, 0.15, 0, 0, -18 },
}
local Premove = clip(18, {
	{ 0, THINKS },
	{ 8, with(THINKS, { Look = { -4, 0, 0 } }), "Linear" },
	{ 9, with(READY, { Root = { -20, -40, 0, 0, -0.7, 0.1 }, LeftHand = { -0.9, 2.6, -1.3 } }), "Linear" },
	{ 18, READY, "Out" },
}, { Contact = 8, Faces = { { 0, "Calm" }, { 9, "Smug" } } })

local AXE_UP = {
	Root = { 18, 0, 0, 0, 0.3, 0 },
	Waist = { -16, 0, 0 },
	Look = { -34, 0, 0 },
	LeftArm = { 20, 0, -80, 30 },
	RightArm = { 20, 0, 80, 30 },
	LeftLeg = { -10, 0, -4, -50, -20 },
	RightLeg = { 150, 0, 4, -14, 10 },
}
local PremoveKick = clip(24, {
	{ 0, AXE_UP },
	{ 3, with(AXE_UP, { RightLeg = { 158, 0, 4, -6, 10 } }), "Out" },
	{
		6,
		{
			Root = { -34, 0, 0, 0, 0.1, 0 },
			Waist = { -20, 0, 0 },
			Look = { -30, 0, 0 },
			LeftArm = { -40, 0, -60, 20 },
			RightArm = { -40, 0, 60, 20 },
			LeftLeg = { 70, 0, -4, -120, -20 },
			RightLeg = { 46, 0, 4, -2, 20 },
		},
		"In",
	},
	{
		12,
		{
			Root = { -30, 0, 0, 0, -0.7, 0 },
			Waist = { -16, 0, 0 },
			Look = { -12, 0, 0 },
			LeftHand = { -1.4, 2.6, 0.4 },
			RightHand = { 1.4, 2.6, 0.4 },
			LeftFoot = { -0.6, 0.6, 0, -40, 10 },
			RightFoot = { 0.6, -0.9, 0, 0, -4 },
		},
		"Out",
	},
	{ 24, READY, "InOut" },
}, { Contact = 6, Faces = { { 0, "Fierce" }, { 16, "Smug" } } })

-- Hands in front of him, chin up. A step for every blink.
local POCKETS = {
	Root = { 5, 0, 0, 0, -0.02, 0 },
	Waist = { 5, 0, 0 },
	Look = { 9, 0, 0 },
	LeftHand = { -0.55, 2.75, -0.66, -1, 0, 0.6 },
	RightHand = { 0.55, 2.75, -0.66, 1, 0, 0.6 },
	LeftFoot = { -0.42, -0.1, 0, 0, 8 },
	RightFoot = { 0.42, 0.1, 0, 0, -8 },
}
local LEFT_STEP = with(POCKETS, {
	Root = { 6, -8, 2, 0, -0.1, 0 },
	Look = { 9, 14, 0 },
	LeftFoot = { -0.4, -0.85, 0, 14, 4 },
	RightFoot = { 0.42, 0.7, 0, -36, -6 },
})
local RIGHT_STEP = with(Posture.mirror(LEFT_STEP), {})
local KingWalk = clip(42, {
	{ 0, READY },
	{ 5, POCKETS, "Out" },
	{ 7, LEFT_STEP, "In" },
	{ 15, with(LEFT_STEP, { Root = { 6, -4, 1, 0, -0.04, 0 } }), "Out" },
	{ 17, RIGHT_STEP, "In" },
	{ 25, with(RIGHT_STEP, { Root = { 6, 4, -1, 0, -0.04, 0 } }), "Out" },
	{ 27, LEFT_STEP, "In" },
	{ 36, POCKETS, "Out" },
	{ 42, READY, "InOut" },
}, { Face = "Smug" })

return {
	Takes = Takes,
	TakesBehind = TakesBehind,
	KingToss = KingToss,
	KingTossHold = KingTossHold,
	KingTossHeld = KingTossHeld,
	SpareKing = SpareKing,
	BulletBrawl = BulletBrawl,
	Increment = Increment,
	Premove = Premove,
	PremoveKick = PremoveKick,
	KingWalk = KingWalk,
	Pockets = clip(
		60,
		{ { 0, POCKETS, "Spline" }, { 30, with(POCKETS, { Root = { 5, 0, 0, 0, -0.06, 0 } }), "Spline" } },
		{
			Looped = true,
			Face = "Smug",
		}
	),
}
