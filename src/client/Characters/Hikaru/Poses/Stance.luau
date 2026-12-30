--!nonstrict
-- Hikaru standing, walking, dashing, blocking. docs/v3/characters/hikaru.md, "Body language"

local Clip = require("../../../Anim/Clip")
local Gait = require("../../../Anim/Gait")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- Standing: a foot in double time, a finger that never stops clicking, two screens
------------------------------------------------------------------------------------------------

local IDLE_FRAMES, TAP_FRAMES = 288, 8

-- Where his head is: at you, at the other screen, back at you.
local function lookAt(frame: number): { number }
	if frame >= 128 and frame < 200 then
		return { -10, 44, 0 }
	elseif frame >= 200 and frame < 224 then
		return { -4, 38, 0 }
	end
	return { -3, 0, 0 }
end

local idle = {}
for tap = 0, IDLE_FRAMES / TAP_FRAMES do
	local frame = tap * TAP_FRAMES
	local up = tap % 2 == 0
	local breath = math.sin(frame / IDLE_FRAMES * math.pi * 6)
	table.insert(idle, {
		frame,
		with(READY, {
			Root = { -7 + breath, -26, 0, 0, -0.24 + 0.03 * breath, -0.14 },
			Look = lookAt(frame % IDLE_FRAMES),
			LeftFoot = { -0.5, -0.75, 0, if up then 17 else 0, 8 },
			RightWrist = { if tap % 3 == 0 then 66 else 50, 0, 0 },
		}),
		"InOut",
	})
end
local Idle = clip(IDLE_FRAMES, idle, { Looped = true, Faces = { { 0, "Calm" }, { 132, "Smug" }, { 206, "Calm" } } })

-- Quick short steps, hands low.
local Walk = Gait.new({
	Stride = 7,
	Reach = 0.82,
	Lift = 0.42,
	Lean = 7,
	Height = -0.12,
	Bounce = 0.07,
	Twist = 7,
	Sway = 2,
	Width = 0.9,
	Arms = { 20, 24, 12, 46 },
	Head = 1.5,
})
-- Low and long, the arms trail behind like the lines he drags.
local Sprint = Gait.new({
	Stride = 14,
	Reach = 1.35,
	Lift = 1.3,
	Lean = 44,
	Height = -0.36,
	Bounce = 0.1,
	Twist = 13,
	Sway = 2,
	Width = 0.8,
	Float = 0.3,
	Arms = { 60, 60, 10, 92 },
	Hands = {
		LeftHand = { -1.25, 2.75, 1.05, -1, 0.4, 0.4 },
		RightHand = { 1.25, 2.75, 1.05, 1, 0.4, 0.4 },
	},
	Head = 1,
	Look = { -4, 0, 0 },
	Face = "Fierce",
})

------------------------------------------------------------------------------------------------
-- Dashes: he is a thin line, and then he is there
------------------------------------------------------------------------------------------------

local LINE = {
	Root = { -64, 0, 0, 0, -0.75, -0.5 },
	Waist = { -14, 0, 0 },
	Look = { 0, 0, 0 },
	LeftArm = { -26, 0, -8, 4 },
	RightArm = { -26, 0, 8, 4 },
	LeftFoot = { -0.3, 1.1, 0.35, -70, 0 },
	RightFoot = { 0.32, 1.95, 0.5, -76, 0 },
}
local DashFront = clip(20, {
	{ 0, READY },
	{ 3, LINE, "Out" },
	{ 20, with(LINE, { Root = { -68, 0, 0, 0, -0.85, -0.6 } }), "InOut" },
}, { Face = "Fierce" })
-- Arrives with a straight right.
local ARRIVES = {
	Root = { -20, 62, 0, 0, -0.55, -0.9 },
	Waist = { -8, 20, 0 },
	Look = { 0, 0, 0 },
	RightHand = { -0.05, 4.05, -2.95, 1, 0.1, 0.2 },
	LeftHand = { -0.75, 3.1, -0.2, -1, 0, 0.8 },
	LeftFoot = { -0.5, 1.45, 0, -56, 12 },
	RightFoot = { 0.45, -1.45, 0, 0, 4 },
}
local DashStrike = clip(18, {
	{ 0, ARRIVES },
	{ 4, with(ARRIVES, { Root = { -22, 68, 0, 0, -0.58, -1.05 } }), "Out" },
	{ 18, READY, "InOut" },
}, { Contact = 0, Face = "Fierce" })

local GLIDES = {
	Root = { 14, -20, 0, 0, -0.55, 0.45 },
	Waist = { -10, -8, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.95, 3.0, -0.7, -1, 0, 0.4 },
	RightHand = { 1.05, 2.9, -0.5, 1, 0, 0.4 },
	LeftFoot = { -0.42, -1.5, 0, 16, 4 },
	RightFoot = { 0.5, 0.35, 0, -20, -20 },
}
local DashBack = clip(16, {
	{ 0, READY },
	{ 3, GLIDES, "Out" },
	{ 11, with(GLIDES, { Root = { 12, -22, 0, 0, -0.5, 0.35 } }), "InOut" },
	{ 16, READY, "InOut" },
}, { Face = "Calm" })
-- Sideways like a cursor: the body tips over, the hands stay where they were.
local SLIPS = {
	Root = { -8, 0, 32, -0.45, -0.72, 0 },
	Waist = { -4, 0, -16 },
	Look = { 0, 0, 6 },
	LeftHand = { -1.35, 2.55, -0.55, -1, 0, 0.3 },
	RightHand = { 0.45, 3.4, -0.95, 1, 0, 0.3 },
	LeftFoot = { -1.25, -0.15, 0, 0, 24 },
	RightFoot = { 0.75, 0.2, 0.15, -40, 10 },
}
local function slip(side: Posture.Description)
	return clip(18, {
		{ 0, READY },
		{ 3, side, "Out" },
		{ 11, with(side, {}), "Linear" },
		{ 18, READY, "InOut" },
	}, { Face = "Calm" })
end
local DashSide, DashSideRight = slip(SLIPS), slip(Posture.mirror(SLIPS))

------------------------------------------------------------------------------------------------
-- One hand blocks, the other one is busy
------------------------------------------------------------------------------------------------

local GUARDS = with(READY, {
	Root = { -6, -34, 0, 0, -0.34, 0 },
	Waist = { 0, -10, 0 },
	LeftHand = { -0.3, 4.35, -1.55, -1, -0.5, 0 },
	LeftWrist = { 64, 0, 0 },
	RightHand = { 1.02, 2.85, -0.75, 1, -0.1, 0.5 },
})
local Block = clip(48, {
	{ 0, GUARDS, "Linear" },
	{ 12, with(GUARDS, { RightWrist = { 68, 0, 0 } }), "InOut" },
	{ 20, with(GUARDS, { RightWrist = { 50, 0, 0 } }), "InOut" },
	{ 28, with(GUARDS, { RightWrist = { 68, 0, 0 }, Root = { -7, -34, 0, 0, -0.37, 0 } }), "InOut" },
}, { Looped = true, Face = "Smug" })
local BlockHit = clip(14, {
	{
		0,
		with(GUARDS, {
			Root = { 5, -36, 0, 0, -0.44, 0.3 },
			LeftHand = { -0.34, 4.3, -1.1, -1, -0.5, 0 },
		}),
	},
	{ 14, GUARDS, "Out" },
}, { Face = "Fierce" })
-- Taps the clock.
local Parry = clip(26, {
	{ 0, with(GUARDS, { LeftHand = { -0.2, 5.1, -1.6, -1, -0.4, 0 } }) },
	{
		4,
		with(GUARDS, {
			Root = { -16, -44, 0, 0, -0.5, -0.3 },
			Waist = { -10, -12, 0 },
			LeftHand = { 0, 3.25, -2.35, -1, -0.2, 0 },
			LeftWrist = { 4, 0, 0 },
		}),
		"In",
	},
	{
		12,
		with(GUARDS, {
			Root = { -12, -40, 0, 0, -0.42, -0.2 },
			LeftHand = { -0.1, 3.9, -2.1, -1, -0.2, 0 },
			LeftWrist = { 30, 0, 0 },
		}),
		"Out",
	},
	{ 26, READY, "InOut" },
}, { Contact = 4, Face = "Smug" })

return {
	Idle = Idle,
	Walk = Walk,
	Sprint = Sprint,
	DashFront = DashFront,
	DashStrike = DashStrike,
	DashBack = DashBack,
	DashSide = DashSide,
	DashSideRight = DashSideRight,
	Block = Block,
	BlockHit = BlockHit,
	Parry = Parry,
}
