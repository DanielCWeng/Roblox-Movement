--!nonstrict
-- Shared poses: standing, walking, sprinting, jumping, falling. How they are written down: Anim/Clip, Anim/Posture.

local Clip = require("../Clip")
local GUARD = require("./Guard")
local Gait = require("../Gait")
local Posture = require("../Posture")

local clip = Clip.new
local with = Posture.with

local IDLE_UP = with(GUARD, {
	Root = { -4, -24, 0, 0, -0.22, 0 },
	Waist = { -2, -6, 1 },
	LeftHand = { -0.46, 3.66, -1.44 },
	RightHand = { 0.64, 3.52, -0.9 },
})

local Idle = clip(96, {
	{ 0, GUARD, "Spline" },
	{ 24, IDLE_UP, "Spline" },
	{ 48, with(GUARD, { Root = { -6, -22, 0, 0.05, -0.33, 0 } }), "Spline" },
	{ 72, with(IDLE_UP, { Waist = { -3, -8, -1 } }), "Spline" },
}, { Looped = true })

local Walk = Gait.new({
	Stride = 8.5,
	Reach = 0.95,
	Lift = 0.45,
	Lean = 7,
	Height = -0.14,
	Bounce = 0.07,
	Twist = 9,
	Sway = 2,
	Arms = { 34, 30, 8, 42 },
	Head = 1.5,
})

local Sprint = Gait.new({
	Stride = 15.5,
	Reach = 1.35,
	Lift = 1.25,
	Lean = 32,
	Height = -0.22,
	Bounce = 0.15,
	Twist = 15,
	Sway = 2,
	Float = 0.28,
	Arms = { 62, 62, 10, 92 },
	Head = 2,
	Look = { -4, 0, 0 },
})

local Jump = clip(20, {
	{
		0,
		{
			Root = { -4, -12, 0, 0, 0.1, 0 },
			Waist = { 6, -4, 0 },
			LeftArm = { 120, 0, -24, 40 },
			RightArm = { -30, 0, 26, 40 },
			LeftLeg = { 62, 0, -4, -92, 20 },
			RightLeg = { -14, 0, 4, -26, -34 },
		},
	},
	{
		20,
		{
			Root = { -8, -12, 0, 0, 0.1, 0 },
			Waist = { 2, -4, 0 },
			LeftArm = { 80, 0, -42, 50 },
			RightArm = { -10, 0, 44, 50 },
			LeftLeg = { 50, 0, -4, -84, 10 },
			RightLeg = { -8, 0, 4, -44, -30 },
		},
		"Out",
	},
})

local Fall = clip(24, {
	{
		0,
		{
			Root = { -4, -8, 0, 0, 0.1, 0 },
			Waist = { -4, 0, 0 },
			LeftArm = { 60, 0, -70, 40 },
			RightArm = { 40, 0, 72, 40 },
			LeftLeg = { 36, 0, -6, -58, 10 },
			RightLeg = { 4, 0, 6, -40, -20 },
		},
	},
	{
		24,
		{
			Root = { -8, -8, 0, 0, 0.1, 0 },
			Waist = { -8, 0, 0 },
			LeftArm = { 50, 0, -112, 30 },
			RightArm = { 40, 0, 114, 30 },
			LeftLeg = { 26, 0, -8, -30, 4 },
			RightLeg = { -6, 0, 8, -30, -10 },
		},
		"Out",
	},
})

-- The second jump of whoever has none of their own: steps on something that isn't there, knee up, and stretches off it.
local AirJump = clip(30, {
	{
		0,
		{
			Root = { -20, -10, 0, 0, -0.3, 0 },
			Waist = { -14, -6, 0 },
			Look = { -4, 0, 0 },
			LeftArm = { -44, 0, -30, 30 },
			RightArm = { -44, 0, 30, 30 },
			LeftLeg = { 96, 0, -6, -112, 10 },
			RightLeg = { 58, 0, 6, -96, 20 },
		},
	},
	{
		5,
		{
			Root = { 2, -14, 0, 0, 0.25, 0 },
			Waist = { 8, -6, 0 },
			Look = { 10, 0, 0 },
			LeftArm = { 168, 0, -16, 14 },
			RightArm = { 120, 0, 30, 30 },
			LeftLeg = { 82, 0, -6, -100, 10 },
			RightLeg = { -16, 0, 4, -4, -46 },
		},
		"Out",
	},
	{
		16,
		{
			Root = { -8, -10, 0, 0, 0.1, 0 },
			Waist = { 0, -4, 0 },
			LeftArm = { 96, 0, -56, 40 },
			RightArm = { 40, 0, 60, 40 },
			LeftLeg = { 54, 0, -6, -76, 10 },
			RightLeg = { -4, 0, 6, -48, -26 },
		},
		"InOut",
	},
	{
		30,
		{
			Root = { -8, -8, 0, 0, 0.1, 0 },
			Waist = { -8, 0, 0 },
			LeftArm = { 50, 0, -112, 30 },
			RightArm = { 40, 0, 114, 30 },
			LeftLeg = { 26, 0, -8, -30, 4 },
			RightLeg = { -6, 0, 8, -30, -10 },
		},
		"InOut",
	},
})

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	Jump = Jump,
	Fall = Fall,
	AirJump = AirJump,
}
