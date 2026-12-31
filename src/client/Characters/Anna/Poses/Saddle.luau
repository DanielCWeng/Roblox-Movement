--!nonstrict
--[[
	Anna on the cow. Her hips are where the cow's back is: for everything the cow does (Cow/Moves) that place is worked out from the
	cow's own pose, so what is written here is only what she does with the rest of herself. `raise` puts anything that was made for
	somebody on foot into the saddle: hit, helped, waving, winning.
]]

local Clip = require("../../../Anim/Clip")
local Moves = require("../Cow/Moves")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local LIFT = 2.55 -- studs from where hips are when one stands to where they are in the saddle (Seat.Lift)
local PIVOT, BACK = 3, 1.4 -- where the cow's body turns, and how far above that one sits
local LEANS = 0.55 -- of what the cow leans she leans too; the rest is balance
local LEFT_LEG, RIGHT_LEG = { 40, 0, -46, -62, 16 }, { 40, 0, 46, -62, 16 }

local Saddle = {}

local SIT = {
	Root = { 0, 0, 0 },
	Waist = { -3, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.3, 5.45, -1.45, -1, 0, 0.3 },
	LeftWrist = { 0, 0, 0 },
	RightHand = { 1.85, 5.9, -0.35, 1, -0.4, 0.2 },
	RightWrist = { 0, 0, 0 },
	LeftLeg = LEFT_LEG,
	RightLeg = RIGHT_LEG,
}

local function sit(d)
	return with(SIT, d)
end

-- Her hips on this pose of the cow, and what she adds herself: lean, turn, tilt, x, y, z.
local function seated(cow: any, own: { number }?): { number }
	local body, o = (cow and cow.Body) or {}, own or {}
	local lean = math.rad(body[1] or 0)
	return {
		(body[1] or 0) * LEANS + (o[1] or 0),
		o[2] or 0,
		(body[3] or 0) * LEANS + (o[3] or 0),
		(body[4] or 0) + (o[4] or 0),
		LIFT + (body[5] or 0) + BACK * math.cos(lean) - BACK + (o[5] or 0),
		(body[6] or 0) + BACK * math.sin(lean) + (o[6] or 0),
	}
end

-- A clip for something the cow does: Root in it is what she adds.
local function ride(name: string, frames: number, keys: { { any } }, extra: any)
	local list = {}
	for _, key in keys do
		local cow = Moves.sample(name, key[1] / 60)
		table.insert(list, { key[1], with(key[2], { Root = seated(cow, key[2].Root) }), key[3] })
	end
	return clip(frames, list, extra)
end

------------------------------------------------------------------------------------------------
-- Sitting, and going somewhere
------------------------------------------------------------------------------------------------

local function plain(frames: number, keys: { { any } }, extra: any)
	return ride("", frames, keys, extra)
end

local Idle = plain(200, {
	{ 0, SIT },
	{ 40, sit({ Root = { 1, 0, 0, 0, 0.05, 0 }, RightHand = { 1.85, 6.0, -0.35, 1, -0.4, 0.2 } }), "InOut" },
	{ 80, SIT, "InOut" },
	-- A pat on the neck.
	{ 96, sit({ Root = { -10, 8, 0 }, LeftHand = { -0.5, 5.6, -1.75, -1, 0, 0.3 }, Look = { -20, 10, 0 } }), "InOut" },
	{ 104, sit({ Root = { -10, 8, 0 }, LeftHand = { -0.5, 5.2, -1.7, -1, 0, 0.3 }, Look = { -20, 10, 0 } }), "In" },
	{ 112, sit({ Root = { -10, 8, 0 }, LeftHand = { -0.5, 5.6, -1.75, -1, 0, 0.3 }, Look = { -20, 10, 0 } }), "Out" },
	{ 120, sit({ Root = { -10, 8, 0 }, LeftHand = { -0.5, 5.2, -1.7, -1, 0, 0.3 }, Look = { -20, 10, 0 } }), "In" },
	{ 144, SIT, "InOut" },
	{ 200, SIT, "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 90, "Grin" }, { 140, "Calm" } } })

-- One round of the cow's legs in 32 frames. sway: from side to side; up: out of the saddle; back: how far she lags behind it.
local function goes(stride: number, lean: number, up: number, sway: number, look: number, face: string)
	local keys = {}
	for i = 0, 8 do
		local a = i / 8 * math.pi * 2
		table.insert(keys, {
			i * 4,
			sit({
				Root = { lean + up * 12 * math.sin(a + 0.6), 0, sway * math.sin(a), 0, up * math.sin(a + 1), -up * 0.4 },
				Waist = { -4 - up * 16 * math.sin(a - 0.3), 0, -sway * 0.8 * math.sin(a) },
				Look = { look, 0, 0 },
				LeftHand = { -0.3, 5.3 + up * 0.5 * math.sin(a), -1.55, -1, 0, 0.3 },
				RightHand = { 1.85, 5.85 + up * 1.2 * math.sin(a - 0.8), -0.35, 1, -0.4, 0.2 },
				RightWrist = { 20 * math.sin(a), 0, 0 },
			}),
			"Spline",
		})
	end
	return plain(32, keys, { Looped = true, Stride = stride, Face = face })
end
local Walk = goes(6.2, -2, 0.06, 3, 0, "Calm")
local Sprint = goes(15, -16, 0.3, 1, 2, "Grin")

local UP_IN_THE_AIR = sit({
	Root = { -8, 0, 0, 0, 0.35, 0 },
	RightHand = { 1.5, 7.8, -0.4, 1, -0.2, 0.2 },
	Look = { 6, 0, 0 },
})
local DOWN_AGAIN = sit({
	Root = { 12, 0, 0, 0, 0.45, 0.2 },
	RightHand = { 2.2, 7.0, 0, 1, -0.2, 0.2 },
	LeftHand = { -0.3, 5.6, -1.5, -1, 0, 0.3 },
	Look = { -14, 0, 0 },
})
local Jump = plain(20, { { 0, SIT }, { 7, UP_IN_THE_AIR, "Out" }, { 20, UP_IN_THE_AIR } }, { Face = "Grin" })
local Fall = plain(24, {
	{ 0, DOWN_AGAIN },
	{ 12, with(DOWN_AGAIN, { Root = { 10, 0, 0, 0, 0.36, 0.2 } }), "InOut" },
	{ 24, DOWN_AGAIN, "InOut" },
}, { Looped = true, Face = "Shock" })

------------------------------------------------------------------------------------------------
-- What the cow does, and she with it
------------------------------------------------------------------------------------------------

local HOLDS_ON = sit({
	LeftHand = { -0.35, 5.3, -1.6, -1, 0, 0.3 },
	RightHand = { 0.35, 5.3, -1.6, 1, 0, 0.3 },
	RightWrist = { -30, 0, 0 },
})
local FORWARD = sit({
	Root = { -20, 0, 0, 0, 0, -0.15 },
	Waist = { -10, 0, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.7, 6.1, -2.3, 1, -0.2, 0.2 },
})
local LEANS_BACK = sit({
	Root = { 8, 0, 0 },
	Waist = { -16, 0, 0 },
	Look = { -8, 0, 0 },
	RightHand = { 1.3, 7.7, 0.4, 1, -0.2, 0.2 },
})

local function strike(side: number)
	return ride(if side < 0 then "M1_1" else "M1_2", 26, {
		{ 0, SIT },
		{ 7, sit({ Root = { -4, 10 * side, -10 * side }, RightHand = { 1.7, 6.8, 0.3, 1, -0.2, 0.3 } }), "Out" },
		{ 13, with(FORWARD, { Root = { -14, -10 * side, 10 * side, 0, 0.05, -0.1 } }), "In" },
		{ 26, SIT, "InOut" },
	}, { Contact = 13, Face = "Shout" })
end

local Awaken = ride("Awaken", 60, {
	{ 0, SIT },
	{ 16, LEANS_BACK, "Out" },
	{ 44, LEANS_BACK },
	{ 60, SIT, "InOut" },
}, { Face = "Grin" })

Saddle.Poses = {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	Jump = Jump,
	Fall = Fall,
	Awaken = Awaken,
	M1_1 = strike(-1),
	M1_2 = strike(1),
	M1_3 = ride("M1_3", 30, {
		{ 0, SIT },
		{ 9, LEANS_BACK, "Out" },
		{ 14, FORWARD, "In" },
		{ 30, SIT, "InOut" },
	}, { Contact = 14, Face = "Shout" }),
	M1_4 = ride("M1_4", 46, {
		{ 0, SIT },
		{ 11, with(HOLDS_ON, { Root = { -4, 0, 0 } }), "Out" },
		{ 17, FORWARD, "In" },
		{ 24, LEANS_BACK, "Out" },
		{ 46, SIT, "InOut" },
	}, { Contact = 17, Faces = { { 0, "Fierce" }, { 16, "Shout" }, { 26, "Grin" } } }),
	M1_Uppercut = ride("M1_Uppercut", 42, {
		{ 0, SIT },
		{ 10, HOLDS_ON, "Out" },
		{ 17, LEANS_BACK, "In" },
		{ 28, LEANS_BACK },
		{ 42, SIT, "InOut" },
	}, { Contact = 17, Face = "Grin" }),
	M1_Downslam = ride("M1_Downslam", 42, {
		{ 0, UP_IN_THE_AIR },
		{ 10, LEANS_BACK, "Out" },
		{ 17, FORWARD, "In" },
		{ 42, SIT, "InOut" },
	}, { Contact = 17, Face = "Shout" }),
	DashFront = ride("DashFront", 20, {
		{ 0, SIT },
		{ 4, FORWARD, "Out" },
		{ 14, FORWARD },
		{ 20, HOLDS_ON, "InOut" },
	}, { Face = "Grin" }),
	DashStrike = ride("DashStrike", 18, {
		{ 0, FORWARD },
		{ 6, FORWARD },
		{ 18, SIT, "InOut" },
	}, { Contact = 0, Face = "Shout" }),
	DashBack = ride("DashBack", 16, { { 0, SIT }, { 4, LEANS_BACK, "Out" }, { 16, SIT, "InOut" } }, { Face = "Shock" }),
	DashSide = ride("DashSide", 18, {
		{ 0, SIT },
		{ 4, with(UP_IN_THE_AIR, { Root = { -4, 0, 12, 0, 0.1, 0 } }), "Out" },
		{ 12, with(UP_IN_THE_AIR, { Root = { -4, 0, 6, 0, 0.1, 0 } }) },
		{ 18, SIT, "InOut" },
	}, { Face = "Grin" }),
	DashSideRight = ride("DashSideRight", 18, {
		{ 0, SIT },
		{ 4, with(UP_IN_THE_AIR, { Root = { -4, 0, -12, 0, 0.1, 0 } }), "Out" },
		{ 12, with(UP_IN_THE_AIR, { Root = { -4, 0, -6, 0, 0.1, 0 } }) },
		{ 18, SIT, "InOut" },
	}, { Face = "Grin" }),
	AirJump = ride("AirJump", 30, {
		{ 0, HOLDS_ON },
		{ 6, LEANS_BACK, "Out" },
		{ 16, UP_IN_THE_AIR, "InOut" },
		{ 30, DOWN_AGAIN, "InOut" },
	}, { Face = "Grin" }),
	-- She thinks the cow is going to. The cow thinks so, too. A moment later they are right.
	Headbutt = ride("Headbutt", 52, {
		{ 0, SIT },
		{ 7, sit({ Root = { 4, 0, 0 }, RightHand = { 1.5, 7.4, -0.3, 1, -0.2, 0.2 }, Look = { 0, 0, 0 } }), "Out" },
		{ 15, with(HOLDS_ON, { Root = { -14, 0, 0 }, Look = { -6, 0, 0 } }), "InOut" },
		{ 19, with(HOLDS_ON, { Root = { -18, 0, 0 }, Look = { -6, 0, 0 } }) },
		{ 21, with(HOLDS_ON, { Root = { -26, 0, 0, 0, 0.1, 0 }, Look = { 6, 0, 0 } }), "In" },
		{ 32, with(HOLDS_ON, { Root = { -26, 0, 0, 0, 0.1, 0 }, Look = { 6, 0, 0 } }) },
		{ 38, with(HOLDS_ON, { Root = { -34, 0, 0, 0, 0.3, -0.4 }, Look = { -10, 0, 0 } }), "Out" },
		{ 52, SIT, "InOut" },
	}, { Contact = 21, Faces = { { 0, "Calm" }, { 12, "Fierce" }, { 20, "Shout" }, { 40, "Shock" }, { 48, "Grin" } } }),
	Moo = ride("Moo", 39, {
		{ 0, SIT },
		{
			11,
			sit({
				Root = { -4, 0, 0 },
				LeftHand = { -0.9, 6.3, -0.8, -1, 0, 0 },
				RightHand = { 1.0, 6.3, -0.8, 1, 0, 0 },
			}),
			"Out",
		},
		{
			15,
			sit({
				Root = { 2, 0, 0 },
				Waist = { -12, 0, 0 },
				Look = { -14, 0, 0 },
				LeftHand = { -0.86, 6.95, -0.5, -1, 0.1, 0 },
				RightHand = { 0.86, 6.95, -0.5, 1, 0.1, 0 },
				RightWrist = { -30, 0, -20 },
			}),
			"In",
		},
		{
			28,
			sit({
				Root = { 2, 0, 3 },
				Waist = { -12, 0, 0 },
				Look = { -14, 0, 0 },
				LeftHand = { -0.86, 6.95, -0.5, -1, 0.1, 0 },
				RightHand = { 0.86, 6.95, -0.5, 1, 0.1, 0 },
				RightWrist = { -30, 0, -20 },
			}),
		},
		{ 39, SIT, "InOut" },
	}, { Contact = 15, Faces = { { 0, "Calm" }, { 12, "Shut" }, { 32, "Grin" } } }),
}

------------------------------------------------------------------------------------------------
-- The two knights, the bucket, getting off: the same signs as on foot, from higher up
------------------------------------------------------------------------------------------------

local WIDE = sit({
	Root = { 4, 0, 0, 0, 0.15, 0 },
	Waist = { 8, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.35, 7.0, -0.35, -0.4, -1, 0.1 },
	RightHand = { 2.35, 7.0, -0.35, 0.4, -1, 0.1 },
})
local TOGETHER = sit({
	Root = { -10, 0, 0 },
	Waist = { -10, 0, 0 },
	Look = { -6, 0, 0 },
	LeftHand = { -0.35, 6.5, -1.3, -1, -0.3, 0.1 },
	RightHand = { 0.35, 6.5, -1.3, 1, -0.3, 0.1 },
	RightWrist = { 40, 0, -40 },
})
local function knights(name: string, frames: number, contact: number, back: number)
	return ride(name, frames, {
		{ 0, SIT },
		{ contact // 2, TOGETHER, "Out" },
		{ contact, WIDE, "In" },
		{ back - 13, with(WIDE, { Root = { 7, 0, 0, 0, 0.2, 0 } }), "InOut" },
		{ back, TOGETHER, "In" },
		{ frames, SIT, "InOut" },
	}, {
		Contact = contact,
		Faces = { { 0, "Calm" }, { contact - 2, "Grin" }, { back - 8, "Shout" }, { back + 4, "Grin" } },
	})
end
Saddle.Poses.TwoKnights = knights("TwoKnights", 60, 14, 51)
Saddle.Poses.FourKnights = knights("FourKnights", 62, 16, 52)

-- From up there one lets it down by its handle.
local LETS_DOWN = sit({
	Root = { -16, 20, 22, 0, 0, 0 },
	Waist = { -10, 14, 12 },
	Look = { -30, 30, 0 },
	LeftHand = { -2.2, 3.9, -1.9, -1, 0, 0.3 },
	RightHand = { 1.6, 6.3, -0.2, 1, -0.2, 0.2 },
})
Saddle.Poses.MilkBreak = ride("MilkBreak", 36, {
	{ 0, SIT },
	{ 8, sit({ LeftHand = { -1.0, 5.9, -1.5, -1, 0, 0.3 }, Look = { -12, 14, 0 } }), "InOut" },
	{ 19, LETS_DOWN, "InOut" },
	{ 23, LETS_DOWN },
	{ 36, SIT, "InOut" },
}, { Contact = 20, Faces = { { 0, "Calm" }, { 24, "Grin" } } })

-- A leg over, a pat on the back of the one who goes on, and two feet on the floor.
Saddle.Poses.HopOff = clip(24, {
	{ 0, with(SIT, { Root = seated(nil) }) },
	{
		5,
		with(SIT, {
			Root = { -10, -30, 0, 0.2, 2.9, 0.2 },
			LeftLeg = { 40, 0, -60, -40, -10 },
			RightLeg = { 20, 0, 10, -60, -20 },
			LeftHand = { -0.3, 5.5, -1.2, -1, 0, 0.3 },
		}),
		"Out",
	},
	{
		10,
		{
			Root = { 6, -40, 0, 0.4, 1.3, 0.3 },
			Waist = { 6, -8, 0 },
			Look = { -10, 0, 0 },
			LeftHand = { -1.7, 5.9, -0.6, -1, 0, 0.3 },
			RightHand = { 2.1, 5.9, 0.2, 1, 0, 0.3 },
			LeftLeg = { 40, 0, -8, -60, -20 },
			RightLeg = { 10, 0, 8, -40, -30 },
		},
		"InOut",
	},
	{
		16,
		{
			Root = { -30, -20, 0, 0, -0.75, 0 },
			Waist = { -4, -4, 0 },
			Look = { 0, 0, 0 },
			LeftHand = { -1.6, 3.2, -1.0, -1, 0, 0.3 },
			RightHand = { 1.8, 3.0, 0.3, 1, 0, 0.3 },
			LeftFoot = { -0.6, -0.6, 0, 0, 8 },
			RightFoot = { 0.7, 0.6, 0, -30, -20 },
		},
		"In",
	},
	{ 24, require("./Ready"), "InOut" },
}, { Contact = 9, Faces = { { 0, "Calm" }, { 6, "Grin" } } })

------------------------------------------------------------------------------------------------
-- Awakened
------------------------------------------------------------------------------------------------

local CALLS = sit({
	Root = { 4, 0, 0, 0, 0.2, 0 },
	Waist = { 6, 0, 0 },
	Look = { 14, 0, 0 },
	RightHand = { 0.9, 8.6, -0.3, 1, -0.2, 0.2 },
	LeftHand = { -0.4, 5.6, -1.5, -1, 0, 0.3 },
})
Saddle.Poses.Stampede = ride("Stampede", 90, {
	{ 0, SIT },
	{ 12, with(CALLS, { RightWrist = { -30, 0, 0 } }), "Out" },
	{ 19, with(CALLS, { RightWrist = { 34, 0, 0 } }), "InOut" },
	{ 26, with(CALLS, { RightWrist = { -30, 0, 0 } }), "InOut" },
	{ 32, FORWARD, "In" },
	{ 44, with(FORWARD, { Root = { -16, 0, 0, 0, 0.15, 0 } }), "InOut" },
	{ 54, with(FORWARD, { Root = { -22, 0, 0, 0, 0.35, 0 } }), "InOut" },
	{ 64, with(FORWARD, { Root = { -16, 0, 0, 0, 0.15, 0 } }), "InOut" },
	{ 74, with(FORWARD, { Root = { -22, 0, 0, 0, 0.35, 0 } }), "InOut" },
	{ 90, SIT, "InOut" },
}, { Contact = 32, Faces = { { 0, "Grin" }, { 30, "Shout" }, { 76, "Grin" } } })

-- A conductor: the cows, the cows again, and now all of you.
local function beat(up: boolean, big: number)
	return sit({
		Root = { if up then 4 else -8, 0, 0, 0, 0.1, 0 },
		Waist = { if up then 8 else -6, 0, 0 },
		Look = { if up then 6 else -2, 0, 0 },
		LeftHand = if up then { -1.4, 7.6 + big, -0.6, -1, 0, 0.2 } else { -1.5 - big, 5.8, -1.5, -1, 0, 0.2 },
		RightHand = if up then { 1.4, 7.6 + big, -0.6, 1, 0, 0.2 } else { 1.5 + big, 5.8, -1.5, 1, 0, 0.2 },
	})
end
Saddle.Poses.HerdMoo = ride("HerdMoo", 80, {
	{ 0, SIT },
	{ 14, beat(true, 0), "Out" },
	{ 20, beat(false, 0), "In" },
	{ 32, beat(true, 0.2), "InOut" },
	{ 38, beat(false, 0.2), "In" },
	{ 52, beat(true, 0.7), "InOut" },
	{ 56, beat(true, 0.8), "InOut" },
	{ 60, beat(false, 0.7), "In" },
	{ 70, beat(false, 0.7) },
	{ 80, SIT, "InOut" },
}, { Contact = 20, Faces = { { 0, "Calm" }, { 12, "Grin" }, { 58, "Shout" }, { 72, "Grin" } } })

-- Drinks first. Then the cow gives it a push.
Saddle.Poses.MilkRound = ride("MilkRound", 50, {
	{ 0, SIT },
	{ 12, sit({ Root = { 2, 0, 0 }, LeftHand = { -0.2, 7.2, -0.95, -1, -0.4, 0.1 }, Look = { 16, 0, 0 } }), "InOut" },
	{ 20, with(HOLDS_ON, { Look = { 0, 30, 0 } }), "InOut" },
	{ 26, with(HOLDS_ON, { Root = { -24, 0, 0 }, Look = { 4, 0, 0 } }), "In" },
	{ 34, with(HOLDS_ON, { Root = { -20, 0, 0 }, Look = { 4, 0, 0 } }) },
	{ 50, SIT, "InOut" },
}, { Contact = 26, Faces = { { 0, "Calm" }, { 8, "Shut" }, { 18, "Grin" }, { 25, "Shout" }, { 40, "Grin" } } })

Saddle.Poses.OverTheMoon = ride("OverTheMoon", 90, {
	{ 0, SIT },
	{ 14, with(HOLDS_ON, { Root = { -10, 0, 0 }, Look = { 10, 0, 0 } }), "Out" },
	{ 19, with(HOLDS_ON, { Root = { -10, 0, 0 }, Look = { 16, 0, 0 } }), "In" },
	{ 30, with(UP_IN_THE_AIR, { LeftHand = { -1.8, 7.6, -0.4, -1, -0.2, 0.2 } }), "InOut" },
	{ 46, with(UP_IN_THE_AIR, { LeftHand = { -1.8, 7.8, -0.4, -1, -0.2, 0.2 }, Look = { -16, 0, 0 } }), "InOut" },
	{ 58, with(HOLDS_ON, { Root = { 14, 0, 0, 0, 0.4, 0.2 }, Look = { -26, 0, 0 } }), "InOut" },
	{ 64, with(HOLDS_ON, { Root = { -22, 0, 0 }, Waist = { -14, 0, 0 } }), "In" },
	{ 72, with(HOLDS_ON, { Root = { -18, 0, 0 }, Waist = { -10, 0, 0 } }), "Out" },
	{ 90, SIT, "InOut" },
}, { Contact = 64, Faces = { { 0, "Calm" }, { 18, "Shock" }, { 28, "Grin" }, { 56, "Shut" }, { 70, "Grin" } } })

-- The gesture of the domain: she stands up in the stirrups and rings for the whole valley.
Saddle.Poses.Domain = clip(75, {
	{ 0, with(SIT, { Root = seated(nil) }) },
	{
		20,
		with(
			SIT,
			{ Root = seated(nil, { -6, -14, 0 }), RightHand = { 1.9, 5.4, 0.6, 1, 0, 0.4 }, Look = { -6, 0, 0 } }
		),
		"InOut",
	},
	{ 40, with(CALLS, { Root = seated(nil, { 6, 0, 0, 0, 0.45, 0 }), RightWrist = { -40, 0, 0 } }), "InOut" },
	{ 50, with(CALLS, { Root = seated(nil, { 6, 0, 0, 0, 0.45, 0 }), RightWrist = { 40, 0, 0 } }), "InOut" },
	{ 60, with(CALLS, { Root = seated(nil, { 6, 0, 0, 0, 0.45, 0 }), RightWrist = { -40, 0, 0 } }), "InOut" },
	{
		75,
		with(CALLS, { Root = seated(nil, { 8, 0, 0, 0, 0.5, 0 }), LeftHand = { -1.9, 7.6, -0.4, -1, -0.2, 0.2 } }),
		"InOut",
	},
}, { Contact = 69, Faces = { { 0, "Calm" }, { 30, "Grin" }, { 66, "Shout" } } })

------------------------------------------------------------------------------------------------
-- Everything else
------------------------------------------------------------------------------------------------

-- The same animation, sitting: hips on the cow, legs round her, and all turning done from the waist up.
function Saddle.raise(anim)
	local legs = Posture.new({ Root = { 0, 0, 0, 0, LIFT, 0 }, LeftLeg = LEFT_LEG, RightLeg = RIGHT_LEG })
	local out = table.clone(anim)
	out.Keyframes = {}
	for i, key in anim.Keyframes do
		local pose = table.clone(key.Pose)
		local root, waist = pose.Root or {}, pose.Waist or {}
		for _, side in { "Left", "Right" } do
			for _, joint in { "Hip", "Knee", "Ankle" } do
				pose[side .. joint] = legs[side .. joint]
			end
		end
		local lean, turn = root[1] or 0, ((root[2] or 0) + 180) % 360 - 180
		pose.Root = { lean * 0.4, 0, (root[3] or 0) * 0.4, 0, LIFT + math.clamp((root[5] or 0) * 0.3, -0.12, 0.3), 0 }
		pose.Waist = {
			(waist[1] or 0) + lean * 0.6,
			math.clamp((waist[2] or 0) + turn, -80, 80),
			(waist[3] or 0) + (root[3] or 0) * 0.6,
			waist[4],
			waist[5],
			waist[6],
		}
		out.Keyframes[i] = { T = key.T, Pose = pose, Ease = key.Ease }
	end
	return out
end

return Saddle
