--!nonstrict
--[[
	Her emotes, her win and her portrait. In most of them the cow has a part; Emotes.luau puts her where these hands expect her:
	at a brush's length in front, or right beside with her neck where an arm can lie on it.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local STANDS = {
	Root = { 0, 0, 0, 0, -0.05, 0 },
	Waist = { 2, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.35, 2.5, -0.1, -1, 0.1, 0.5 },
	RightHand = { 1.42, 2.55, 0.05, 1, 0.1, 0.5 },
	LeftFoot = { -0.5, -0.1, 0, 0, 10 },
	RightFoot = { 0.52, 0.12, 0, 0, -12 },
}
local function stands(d)
	return with(STANDS, d)
end

-- Her hand, held out. It waits, it gets a little shy, it waits.
local OFFERS = stands({
	Root = { -10, 14, 0, 0, -0.12, -0.1 },
	Waist = { -8, 14, 0 },
	Look = { 0, 0, 6 },
	LeftHand = { -0.15, 3.35, -1.75, -0.9, -0.6, 0.2 },
	LeftWrist = { 10, 0, 0 },
	RightHand = { 1.3, 2.7, 0.75, 1, 0.2, 0.2 },
	LeftFoot = { -0.5, -0.65, 0, 0, 6 },
	RightFoot = { 0.55, 0.6, 0, -18, -20 },
})
local Handshake = clip(210, {
	{ 0, OFFERS, "Spline" },
	{ 40, with(OFFERS, { LeftHand = { -0.15, 3.5, -1.8, -0.9, -0.6, 0.2 }, Look = { 2, 0, -6 } }), "Spline" },
	{ 80, with(OFFERS, { LeftHand = { -0.15, 3.3, -1.75, -0.9, -0.6, 0.2 }, Look = { 2, 24, 0 } }), "Spline" },
	{ 110, with(OFFERS, { Look = { -10, 0, 8 }, Root = { -8, 14, 0, 0, -0.06, -0.1 } }), "Spline" },
	{ 150, with(OFFERS, { LeftHand = { -0.15, 3.5, -1.85, -0.9, -0.6, 0.2 }, Look = { 0, 0, 0 } }), "Spline" },
}, { Looped = true, Faces = { { 0, "Grin" }, { 78, "Calm" }, { 112, "Shut" }, { 148, "Grin" } } })

-- Swing and swing, once round over her head, and a last one that shakes her more than it.
local function swings(x: number, y: number, lean: number, look: number)
	return stands({
		Root = { -3, -lean * 0.7, lean, lean * 0.02, -0.14, 0 },
		Waist = { 4, 0, -lean * 0.5 },
		Look = { 0, look, -lean * 0.4 },
		RightHand = { x, y, -0.9, 1, -0.2, 0.2 },
		RightWrist = { 0, 0, lean * 2 },
		LeftHand = { -1.7, 3.6 - lean * 0.03, -0.4, -1, -0.4, 0.2 },
		LeftFoot = { -0.75, 0, if lean > 0 then 0 else 0.12, if lean > 0 then 0 else -16, 12 },
		RightFoot = { 0.75, 0, if lean < 0 then 0 else 0.12, if lean < 0 then 0 else -16, -12 },
	})
end
local OVER_HEAD = stands({
	Root = { 4, 0, 0, 0, 0.02, 0 },
	Look = { 18, 0, 0 },
	RightHand = { 0.8, 6.6, -0.4, 1, -0.2, 0.2 },
	RightWrist = { -150, 0, 0 },
	LeftHand = { -1.9, 4.6, -0.3, -1, -0.3, 0.2 },
})
local SHAKEN = stands({
	Root = { -16, 0, 0, 0, -0.5, 0.1 },
	Waist = { -10, 0, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.35, 3.6, -1.7, 1, -0.4, 0.2 },
	LeftHand = { -0.3, 3.7, -1.7, -1, -0.4, 0.2 },
	LeftFoot = { -0.9, 0, 0, 0, 18 },
	RightFoot = { 0.9, 0, 0, 0, -18 },
})
local BellSolo = clip(230, {
	{ 0, STANDS },
	{ 16, swings(2.1, 4.2, -10, -10), "InOut" },
	{ 32, swings(-0.2, 4.0, 10, 10), "InOut" },
	{ 48, swings(2.1, 4.2, -10, -10), "InOut" },
	{ 64, swings(-0.2, 4.0, 10, 10), "InOut" },
	{ 76, swings(2.2, 4.6, -14, -10), "InOut" },
	{ 88, swings(-0.4, 4.4, 14, 10), "InOut" },
	{ 100, swings(2.2, 4.6, -14, -10), "InOut" },
	{ 118, OVER_HEAD, "Out" },
	{ 136, with(OVER_HEAD, { RightHand = { -0.2, 6.7, -0.5, 1, -0.2, 0.2 } }), "InOut" },
	{ 146, SHAKEN, "In" },
	{ 150, with(SHAKEN, { Root = { -16, 0, 5, 0.1, -0.5, 0.1 } }), "Linear" },
	{ 154, with(SHAKEN, { Root = { -16, 0, -5, -0.1, -0.5, 0.1 } }), "Linear" },
	{ 158, with(SHAKEN, { Root = { -16, 0, 4, 0.08, -0.5, 0.1 } }), "Linear" },
	{ 162, with(SHAKEN, { Root = { -16, 0, -3, -0.06, -0.5, 0.1 } }), "Linear" },
	{ 168, SHAKEN, "Linear" },
	{
		190,
		stands({
			Root = { -22, 0, 0, 0, -0.2, 0.3 },
			Waist = { -16, 0, 0 },
			Look = { -30, 0, 0 },
			LeftHand = { -1.9, 3.6, 0.4, -1, 0, 0.3 },
			RightHand = { 1.9, 3.6, 0.4, 1, 0, 0.3 },
		}),
		"InOut",
	},
	{ 230, STANDS, "InOut" },
}, { Faces = { { 0, "Calm" }, { 12, "Grin" }, { 110, "Shout" }, { 146, "Shut" }, { 178, "Calm" }, { 210, "Grin" } } })

-- The cow stands across in front of her. Long strokes, from the shoulder to the hip.
local BRUSHES = stands({
	Root = { -8, 10, 0, 0, -0.1, 0 },
	Waist = { -4, 8, 0 },
	Look = { -8, 10, 0 },
	LeftHand = { -1.0, 4.4, -1.7, -1, -0.4, 0.2 },
	RightHand = { -0.6, 4.7, -1.75, 1, -0.2, 0.2 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.55, -0.4, 0, 0, 8 },
	RightFoot = { 0.6, 0.4, 0, -12, -14 },
})
local function stroke(x: number, y: number, z: number, turn: number)
	return with(BRUSHES, {
		RightHand = { x, y, z, 1, -0.2, 0.2 },
		Root = { -8, turn, 0, 0, -0.1, 0 },
		Look = { -8, turn * 1.2, 0 },
	})
end
local GroomTheCow = clip(150, {
	{ 0, stroke(-0.6, 4.8, -1.75, 14) },
	{ 30, stroke(1.6, 4.1, -1.6, -14), "InOut" },
	{ 40, stroke(0.9, 5.0, -1.2, 0), "InOut" },
	{ 50, stroke(-0.6, 4.8, -1.75, 14), "InOut" },
	{ 80, stroke(1.6, 4.1, -1.6, -14), "InOut" },
	{ 90, stroke(0.9, 5.0, -1.2, 0), "InOut" },
	-- And behind the ear, which is what it is all about.
	{ 102, with(BRUSHES, { LeftHand = { -1.7, 5.0, -1.7, -1, -0.4, 0.2 }, Look = { 0, 34, 0 } }), "InOut" },
	{ 110, with(BRUSHES, { LeftHand = { -1.5, 5.3, -1.7, -1, -0.4, 0.2 }, Look = { 0, 34, 6 } }), "InOut" },
	{ 118, with(BRUSHES, { LeftHand = { -1.7, 5.0, -1.7, -1, -0.4, 0.2 }, Look = { 0, 34, 0 } }), "InOut" },
	{ 126, with(BRUSHES, { LeftHand = { -1.5, 5.3, -1.7, -1, -0.4, 0.2 }, Look = { 0, 34, 6 } }), "InOut" },
	{ 150, stroke(-0.6, 4.8, -1.75, 14), "InOut" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 98, "Grin" }, { 134, "Calm" } } })

-- On the blanket, legs out. The bun goes up to her mouth and doesn't get there.
local ON_BLANKET = {
	Root = { 12, 0, 0, 0, -1.55, 0.3 },
	Waist = { -8, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.3, 0.5, 1.1, -1, 0, 0.4 },
	RightHand = { 0.6, 2.0, -0.95, 1, -0.5, 0.2 },
	RightWrist = { 30, 0, 0 },
	LeftFoot = { -0.45, -1.75, 0.1, 40, 14 },
	RightFoot = { 0.4, -1.6, 0.1, 40, -14 },
}
local function sits(d)
	return with(ON_BLANKET, d)
end
local Picnic = clip(300, {
	{ 0, ON_BLANKET },
	{ 30, sits({ Look = { 14, 20, 0 } }), "InOut" },
	{ 60, sits({ RightHand = { 0.35, 2.85, -0.85, 1, -0.5, 0.2 }, Look = { 0, 0, 0 } }), "InOut" },
	{ 80, sits({ RightHand = { 0.35, 2.85, -0.85, 1, -0.5, 0.2 }, Look = { 4, 34, 0 } }), "InOut" }, -- what was that?
	{ 100, sits({ RightHand = { 1.0, 2.4, -0.9, 1, -0.5, 0.2 }, Look = { 4, 34, 0 } }), "InOut" },
	{ 124, sits({ RightHand = { 1.0, 2.4, -0.9, 1, -0.5, 0.2 }, Look = { 4, 30, 0 } }), "InOut" },
	{ 140, sits({ RightHand = { 0.35, 2.8, -0.85, 1, -0.5, 0.2 }, Look = { -4, 0, 0 } }), "InOut" },
	{ 150, sits({ RightHand = { 0.5, 2.6, -0.95, 1, -0.5, 0.2 }, Look = { -24, -10, 0 } }), "InOut" }, -- nothing in it
	{ 176, sits({ RightHand = { 0.5, 2.6, -0.95, 1, -0.5, 0.2 }, Look = { 10, -44, 0 } }), "InOut" },
	{ 210, sits({ RightHand = { 1.4, 2.5, -0.3, 1, -0.4, 0.3 }, Look = { 14, -44, 8 } }), "InOut" },
	{ 226, sits({ RightHand = { 1.5, 2.9, -0.2, 1, -0.4, 0.3 }, Look = { 14, -44, 8 } }), "InOut" },
	{ 242, sits({ RightHand = { 1.4, 2.5, -0.3, 1, -0.4, 0.3 }, Look = { 14, -44, 8 } }), "InOut" },
	{ 300, ON_BLANKET, "InOut" },
}, {
	Looped = true,
	Faces = {
		{ 0, "Calm" },
		{ 54, "Grin" },
		{ 78, "Calm" },
		{ 138, "Grin" },
		{ 150, "Shock" },
		{ 200, "Shut" },
		{ 240, "Calm" },
	},
})

-- One arm over the cow's neck, the bell up with the other.
local TOGETHER = stands({
	Root = { 2, 10, 5, -0.15, -0.04, 0.05 },
	Waist = { 4, 0, 2 },
	Look = { 4, -4, 8 },
	LeftHand = { -2.1, 5.0, -0.6, -1, -0.2, 0.4 },
	RightHand = { 1.7, 6.4, -0.5, 1, -0.3, 0.2 },
	RightWrist = { -160, 0, 0 },
	LeftFoot = { -0.4, 0, 0, 0, 6 },
	RightFoot = { 0.6, -0.3, 0.08, -18, -18 },
})
local Win = clip(200, {
	{ 0, STANDS },
	{
		14,
		stands({
			Root = { -14, 0, 0, 0, -0.55, 0.1 },
			Waist = { -8, 0, 0 },
			RightHand = { 1.4, 2.4, -0.9, 1, 0, 0.3 },
			LeftHand = { -1.4, 2.4, -0.9, -1, 0, 0.3 },
		}),
		"InOut",
	},
	{
		24,
		with(TOGETHER, {
			Root = { 6, 10, 5, -0.15, 0.7, 0 },
			LeftFoot = { -0.5, 0.2, 0.7, -40, 6 },
			RightFoot = { 0.6, 0.5, 0.9, -50, -18 },
		}),
		"Out",
	},
	{ 36, with(TOGETHER, { Root = { 0, 10, 5, -0.15, -0.3, 0.05 } }), "In" },
	{ 48, TOGETHER, "Out" },
	{ 66, with(TOGETHER, { RightHand = { 2.0, 6.2, -0.4, 1, -0.3, 0.2 } }), "InOut" },
	{ 84, with(TOGETHER, { RightHand = { 1.4, 6.5, -0.5, 1, -0.3, 0.2 } }), "InOut" },
	{ 102, with(TOGETHER, { RightHand = { 2.0, 6.2, -0.4, 1, -0.3, 0.2 } }), "InOut" },
	{ 124, with(TOGETHER, { Look = { 2, 40, 10 } }), "InOut" },
	{ 160, with(TOGETHER, { Look = { 4, -4, 10 } }), "InOut" },
	{ 200, TOGETHER, "InOut" },
}, { Faces = { { 0, "Calm" }, { 20, "Shout" }, { 46, "Grin" } } })

-- A duel lost: she claps for whoever has won it, and means it. Then an arm on the cow, who has sat down with her back to all this.
local OPEN = stands({
	Root = { -3, 0, 0, 0, -0.05, 0 },
	Waist = { 2, 0, 0 },
	Look = { 4, 0, 5 },
	LeftHand = { -0.75, 4.1, -1.35, -0.9, -0.6, 0.2 },
	RightHand = { 0.75, 4.1, -1.35, 0.9, -0.6, 0.2 },
})
local MEET = with(OPEN, {
	LeftHand = { -0.16, 4.05, -1.5, -0.9, -0.6, 0.2 },
	RightHand = { 0.16, 4.15, -1.5, 0.9, -0.6, 0.2 },
})
local ON_HER = stands({
	Root = { 0, 12, 7, -0.2, -0.06, 0 },
	Waist = { 2, 0, 3 },
	Look = { 0, -10, -6 },
	LeftHand = { -1.9, 4.5, -0.35, -1, -0.2, 0.4 },
	RightHand = { 0.95, 3.1, 0.1, 1, 0.1, 0.6 },
	LeftFoot = { -0.4, 0, 0, 0, 6 },
	RightFoot = { 0.35, -0.5, 0.05, -16, 24 },
})
local GoodSport = clip(260, {
	{ 0, STANDS },
	{ 10, OPEN, "InOut" },
	{ 16, MEET, "In" },
	{ 24, OPEN, "Out" },
	{ 30, MEET, "In" },
	{ 38, OPEN, "Out" },
	{ 44, MEET, "In" },
	{ 52, OPEN, "Out" },
	{ 58, MEET, "In" },
	{ 68, OPEN, "Out" },
	{ 96, ON_HER, "InOut" },
	{ 130, with(ON_HER, { Look = { -4, 38, -4 } }), "InOut" }, -- never mind, Rosa
	{ 176, with(ON_HER, { Look = { -4, 38, 6 } }), "InOut" },
	{ 206, ON_HER, "InOut" },
	{ 260, ON_HER },
}, { Faces = { { 0, "Grin" }, { 124, "Calm" }, { 200, "Grin" } } })

-- For the card: the bell over her shoulder, and a hand that says hi.
local Portrait = clip(60, {
	{
		0,
		stands({
			Root = { 0, -20, 0, 0, -0.05, 0 },
			Waist = { 2, -6, 2 },
			Look = { 2, 6, -7 },
			LeftHand = { -1.5, 5.4, -0.95, -1, -0.6, 0.2 },
			LeftWrist = { 0, 0, 16 },
			RightHand = { 1.25, 4.5, -0.35, 1, -0.8, 0.1 },
			RightWrist = { -170, 0, 0 },
		}),
	},
}, { Face = "Grin" })

return {
	Handshake = Handshake,
	BellSolo = BellSolo,
	GroomTheCow = GroomTheCow,
	Picnic = Picnic,
	Win = Win,
	GoodSport = GoodSport,
	Portrait = Portrait,
}
