--!nonstrict
-- Shared poses: dashes, blocking, parrying. How they are written down: Anim/Clip, Anim/Posture.

local Clip = require("../Clip")
local GUARD = require("./Guard")
local Posture = require("../Posture")

local clip = Clip.new
local with = Posture.with

local DashFront = clip(20, {
	{ 0, GUARD },
	{
		4,
		{
			Root = { -42, -16, 0, 0, -0.85, -0.3 },
			Waist = { -8, -8, 0 },
			Look = { 6, 0, 0 },
			LeftHand = { -0.75, 3.1, -1.5 },
			RightArm = { -72, 0, 20, 24 },
			LeftFoot = { -0.45, -0.9, 0.15, -10, 0 },
			RightFoot = { 0.5, 1.95, 0.25, -64, 0 },
		},
		"Out",
	},
	{
		20,
		{
			Root = { -36, 10, 0, 0, -0.7, -0.2 },
			Waist = { -8, 8, 0 },
			Look = { 4, 0, 0 },
			LeftArm = { -58, 0, -20, 30 },
			RightHand = { 0.7, 3.0, -1.4 },
			LeftFoot = { -0.45, 1.6, 0.45, -64, 0 },
			RightFoot = { 0.5, -0.9, 0.25, 4, 0 },
		},
		"InOut",
	},
})

local STRIKE = {
	Root = { -22, 48, 0, 0, -0.72, -0.8 },
	Waist = { -10, 30, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.1, 3.35, -3, 0.9, -0.4, 0.2 },
	LeftArm = { -46, 0, -30, 50 },
	LeftFoot = { -0.6, -1.4, 0, 0, 8 },
	RightFoot = { 0.6, 1.35, 0, -56, 14 },
}

local DashStrike = clip(18, {
	{ 0, STRIKE },
	{ 4, with(STRIKE, { Root = { -24, 56, 0, 0, -0.76, -0.9 } }), "Out" },
	{ 18, GUARD, "InOut" },
}, { Contact = 0 })

-- To the left; the right one is its mirror image.
local DashSide = clip(18, {
	{ 0, GUARD },
	{
		4,
		{
			Root = { -14, -10, 22, 0.1, -0.78, 0 },
			Waist = { -6, 6, -10 },
			Look = { -2, 0, 4 },
			LeftHand = { -0.55, 3.2, -1.2 },
			RightHand = { 0.95, 3.0, -0.6 },
			LeftFoot = { -1.35, -0.2, 0, 0, 20 },
			RightFoot = { 1.2, 0.35, 0.12, -30, 4 },
		},
		"Out",
	},
	{
		11,
		{
			Root = { -10, -14, 9, 0, -0.52, 0 },
			Waist = { -5, 4, -4 },
			Look = { -2, 0, 0 },
			LeftHand = { -0.5, 3.4, -1.35 },
			RightHand = { 0.7, 3.3, -0.85 },
			LeftFoot = { -0.45, -0.35, 0.1, -10, 10 },
			RightFoot = { 0.45, 0.55, 0.35, -30, -10 },
		},
		"InOut",
	},
	{ 18, GUARD, "Out" },
})

local DashBack = clip(16, {
	{ 0, GUARD },
	{
		4,
		{
			Root = { 16, -20, 0, 0, -0.72, 0.4 },
			Waist = { -14, -4, 0 },
			Look = { -2, 0, 0 },
			LeftHand = { -0.6, 3.5, -1.6 },
			RightHand = { 0.8, 3.3, -1.1 },
			LeftFoot = { -0.5, -1.5, 0.1, 22, 4 },
			RightFoot = { 0.65, 0.55, 0, -14, -30 },
		},
		"Out",
	},
	{ 16, GUARD, "InOut" },
})

local BLOCK = {
	Root = { -8, -14, 0, 0, -0.46, 0.05 },
	Waist = { -8, -2, 0 },
	Look = { -6, 0, 0 },
	LeftHand = { -0.28, 4.45, -1.3, -0.6, -1, 0.1 },
	RightHand = { 0.3, 4.3, -1.05, 0.6, -1, 0.1 },
	LeftFoot = { -0.6, -0.65, 0, 0, 6 },
	RightFoot = { 0.72, 0.75, 0, -14, -34 },
}

local Block = clip(60, {
	{ 0, BLOCK, "Spline" },
	{ 30, with(BLOCK, { Root = { -9, -14, 0, 0, -0.5, 0.05 } }), "Spline" },
}, { Looped = true })

local BlockHit = clip(14, {
	{
		0,
		with(BLOCK, {
			Root = { 8, -12, 0, 0, -0.56, 0.32 },
			Waist = { 4, -2, 0 },
			LeftHand = { -0.26, 4.35, -0.95, -0.6, -1, 0.1 },
			RightHand = { 0.3, 4.2, -0.72, 0.6, -1, 0.1 },
		}),
	},
	{ 14, BLOCK, "Out" },
}, { Face = "Hurt" })

local Parry = clip(26, {
	{ 0, BLOCK },
	{
		3,
		{
			Root = { -4, 26, 0, 0, -0.44, -0.2 },
			Waist = { -2, 26, 0 },
			Look = { -2, 0, 0 },
			LeftHand = { -1.15, 3.1, -0.5 },
			RightHand = { -0.35, 4.3, -2.1, 0.8, -0.7, 0.2 },
			LeftFoot = { -0.6, -0.85, 0, 0, 8 },
			RightFoot = { 0.7, 0.75, 0, -34, 0 },
		},
		"Out",
	},
	{
		10,
		with(GUARD, {
			Root = { -4, 34, 0, 0, -0.42, -0.2 },
			Waist = { 0, 30, 0 },
			RightHand = { -0.75, 4.35, -1.9, 0.8, -0.7, 0.2 },
			LeftHand = { -1.15, 3.1, -0.5 },
		}),
		"Out",
	},
	{ 26, GUARD, "InOut" },
}, { Faces = { { 0, "Grin" }, { 20, "Calm" } } })

local DashSideRight = clip(18, {
	{ 0, GUARD },
	{
		4,
		Posture.mirror({
			Root = { -14, 10, 22, 0.1, -0.78, 0 },
			Waist = { -6, -6, -10 },
			Look = { -2, 0, 4 },
			LeftHand = { -0.75, 3.2, -1.1 },
			RightHand = { 0.6, 3.2, -0.9 },
			LeftFoot = { -1.35, -0.2, 0, 0, 20 },
			RightFoot = { 1.2, 0.35, 0.12, -30, 4 },
		}),
		"Out",
	},
	{ 11, with(GUARD, { Root = { -10, -20, -9, 0, -0.52, 0 } }), "InOut" },
	{ 18, GUARD, "Out" },
})

return {
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashSide = DashSide,
	DashBack = DashBack,
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
	DashSideRight = DashSideRight,
}
