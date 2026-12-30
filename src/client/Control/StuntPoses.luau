--!nonstrict
-- StuntPoses: rolling off a landing, hopping over a ledge, pulling oneself up. Owner: CORE_FEEL. Written with Anim/Clip.

local Clip = require("../Anim/Clip")

local clip = Clip.new

-- A ball: chin on the chest, hands on the shins.
local TUCKED = {
	Waist = { -42, 0, 0 },
	LeftArm = { 74, 0, 12, 62 },
	RightArm = { 74, 0, -12, 62 },
	LeftLeg = { 122, 0, -4, -128, 18 },
	RightLeg = { 114, 0, 4, -134, 18 },
}

-- The ball turns around its middle, which is above the hips and in front of them.
local MIDDLE, BALL_HEIGHT, HIP_HEIGHT = Vector3.new(0, 0.6, -0.3), 1.35, 2
local function rolled(degrees: number)
	local middle = CFrame.Angles(math.rad(degrees), 0, 0) * MIDDLE
	local pose = table.clone(TUCKED)
	pose.Root = { degrees, 0, 0, 0, BALL_HEIGHT - middle.Y - HIP_HEIGHT, -middle.Z }
	return pose
end

-- Lands low on one foot, goes over the shoulder once, and comes up running.
local Roll = clip(24, {
	{
		0,
		{
			Root = { -34, 8, 0, 0, -0.85, 0 },
			Waist = { -30, 10, 0 },
			LeftArm = { 96, 0, -8, 24 },
			RightArm = { 104, 0, 10, 24 },
			LeftLeg = { 96, 0, -4, -104, 14 },
			RightLeg = { 44, 0, 4, -92, -10 },
		},
	},
	{ 5, rolled(-110), "In" },
	{ 10, rolled(-200) },
	{ 15, rolled(-300) },
	{
		19,
		{
			Root = { -30, 0, 0, 0, -0.75, 0 },
			Waist = { -14, -8, 0 },
			LeftArm = { 50, 0, -14, 60 },
			RightArm = { -30, 0, 16, 60 },
			LeftLeg = { 34, 0, -4, -96, 0 },
			RightLeg = { 92, 0, 4, -84, 10 },
		},
	},
	{
		24,
		{
			Root = { -24, 0, 0, 0, -0.25, 0 },
			Waist = { -8, 8, 0 },
			LeftArm = { -40, 0, -12, 80 },
			RightArm = { 56, 0, 12, 80 },
			LeftLeg = { 74, 0, -4, -76, 8 },
			RightLeg = { -16, 0, 4, -44, -24 },
		},
		"Out",
	},
})

-- One hand on the edge, both legs through beside it.
local OVER = {
	Root = { -30, 12, -34, 0.15, -0.55, 0 },
	Waist = { -10, -12, 16 },
	Look = { -8, 0, 0 },
	RightHand = { 1.35, 0.35, -0.85, 1, 0.1, 0.6 },
	LeftArm = { 28, 0, -96, 30 },
	LeftLeg = { 108, 0, -30, -84, -10 },
	RightLeg = { 92, 0, -34, -66, -14 },
}
local Hop = clip(16, {
	{
		0,
		{
			Root = { -16, 6, -4, 0, -0.1, 0 },
			Waist = { -16, -6, 0 },
			RightHand = { 1.1, 2.2, -1.7 },
			LeftArm = { -34, 0, -22, 50 },
			LeftLeg = { 88, 0, -6, -86, 10 },
			RightLeg = { -12, 0, 4, -30, -30 },
		},
	},
	{ 4, OVER, "Out" },
	{
		9,
		{
			Root = { -12, 4, -24, 0.1, -0.35, 0 },
			Waist = { -6, -4, 12 },
			RightHand = { 1.55, 0.7, 0.75, 1, 0.2, 0.4 },
			LeftArm = { 44, 0, -72, 40 },
			LeftLeg = { 84, 0, -16, -42, -10 },
			RightLeg = { 74, 0, -18, -74, -6 },
		},
	},
	{
		16,
		{
			Root = { -20, 0, 0, 0, -0.2, 0 },
			Waist = { -8, 0, 0 },
			LeftArm = { -34, 0, -14, 76 },
			RightArm = { 40, 0, 14, 76 },
			LeftLeg = { 46, 0, -4, -34, 4 },
			RightLeg = { -10, 0, 4, -58, -20 },
		},
		"InOut",
	},
})

-- The edge comes down past the body: over the head, at the chest, under the hands, under a knee.
local Climb = clip(28, {
	{
		0,
		{
			Root = { -4, 0, 0, 0, 0.05, 0.1 },
			Waist = { 6, 0, 0 },
			Look = { 34, 0, 0 },
			LeftHand = { -0.75, 5.7, -1.0 },
			RightHand = { 0.75, 5.8, -1.0 },
			LeftLeg = { 74, 0, -6, -96, 20 },
			RightLeg = { -6, 0, 6, -30, -34 },
		},
	},
	{
		7,
		{
			Root = { -8, 0, 0, 0, 0, 0.1 },
			Waist = { -4, 0, 0 },
			Look = { 14, 0, 0 },
			LeftHand = { -0.8, 4.1, -1.25, -1, 0.2, 0.5 },
			RightHand = { 0.8, 4.1, -1.25, 1, 0.2, 0.5 },
			LeftLeg = { 8, 0, -6, -50, -20 },
			RightLeg = { 66, 0, 6, -92, 20 },
		},
	},
	{
		13,
		{
			Root = { -24, 0, 0, 0, 0, 0 },
			Waist = { -26, 0, 0 },
			Look = { 0, 0, 0 },
			LeftHand = { -0.85, 1.9, -1.35, -1, 0.5, 0.4 },
			RightHand = { 0.85, 1.9, -1.35, 1, 0.5, 0.4 },
			LeftLeg = { 40, 0, -6, -70, -10 },
			RightLeg = { 104, 0, 14, -112, 10 },
		},
	},
	{
		18,
		{
			Root = { -36, 8, 0, 0, -1.0, 0 },
			Waist = { -24, -4, 0 },
			Look = { 0, 0, 0 },
			LeftHand = { -0.8, 0.35, -1.5, -1, 0.5, 0.4 },
			RightHand = { 0.95, 0.6, -1.4, 1, 0.5, 0.4 },
			LeftFoot = { -0.5, 0.9, 0, -40 },
			RightFoot = { 0.6, -0.55 },
		},
		"Out",
	},
	{
		28,
		{
			Root = { -16, 0, 0, 0, -0.2, 0 },
			Waist = { -8, 0, 0 },
			LeftArm = { 36, 0, -14, 70 },
			RightArm = { -26, 0, 14, 70 },
			LeftFoot = { -0.45, -0.7 },
			RightFoot = { 0.5, 0.65, 0, -30 },
		},
		"InOut",
	},
})

return { Roll = Roll, Hop = Hop, Climb = Climb }
