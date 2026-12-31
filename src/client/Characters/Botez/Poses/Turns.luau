--!nonstrict
--[[
	The eight turns as a scene: one sends them up, the other is already there. Mirrored like the rest of the acting (Acting).
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Ready = require("./Ready")

local clip, with = Clip.new, Posture.with

local STANDS = Ready.Stands
local function stands(d)
	return with(STANDS, d)
end

local COIL = with(Ready.Younger, {
	Root = { -36, -50, 8, 0, -1.1, 0 },
	Waist = { -8, -30, 0 },
	RightHand = { 1.0, 2.0, -0.2, 1, 0, 0.7 },
})
local Launches = clip(60, {
	{ 0, COIL },
	{ 14, with(COIL, { Root = { -38, -56, 8, 0, -1.2, 0 } }), "InOut" },
	{
		20,
		{
			Root = { 14, 40, 0, 0, 0.2, -0.6 },
			Waist = { 16, 26, 0 },
			Look = { 24, 0, 0 },
			RightHand = { 0.05, 5.9, -1.8, 1, -0.6, -0.4 },
			LeftHand = { -1.0, 3.4, 0, -1, -0.4, 0.3 },
			LeftFoot = { -0.5, -0.9, 0.1, -36, 14 },
			RightFoot = { 0.5, 0.6, 0.2, -66, -6 },
		},
		"In",
	},
	{
		60,
		{
			Root = { 18, 50, 0, 0, 0.1, -0.5 },
			Waist = { 18, 26, 0 },
			Look = { 40, 0, 0 },
			RightHand = { -0.2, 6.3, -1.2, 1, -0.6, -0.4 },
			LeftHand = { -1.0, 3.2, 0.2, -1, -0.4, 0.3 },
			LeftFoot = { -0.5, -0.9, 0, -20, 14 },
			RightFoot = { 0.5, 0.6, 0, -56, -6 },
		},
		"Out",
	},
}, { Contact = 20, Faces = { { 0, "Fierce" }, { 19, "Shout" }, { 40, "Grin" } } })
-- In the air already when they get there: a heel that turns the way up into a way across.
local AirKick = clip(50, {
	{
		0,
		{
			Root = { 10, 60, 0, 0, 0, 0 },
			Waist = { 0, 20, 0 },
			Look = { 0, -40, 0 },
			LeftArm = { 40, 0, -60, 40 },
			RightArm = { 40, 0, 60, 40 },
			LeftLeg = { 70, 0, 0, -100, 0 },
			RightLeg = { 90, 0, 10, -120, 0 },
		},
	},
	{
		18,
		{
			Root = { 10, -70, -24, 0, 0, 0 },
			Waist = { 0, 24, 8 },
			Look = { 0, 30, 0 },
			LeftArm = { 10, 0, -70, 30 },
			RightArm = { -30, 0, 70, 30 },
			LeftLeg = { 14, 0, -70, -4, 20 },
			RightLeg = { 30, 0, 4, -100, -20 },
		},
		"In",
	},
	{
		50,
		{
			Root = { 6, -130, -18, 0, 0, 0 },
			Waist = { 0, 24, 8 },
			Look = { 0, 40, 0 },
			LeftArm = { 0, 0, -80, 30 },
			RightArm = { -30, 0, 70, 30 },
			LeftLeg = { 10, 0, -50, -20, 0 },
			RightLeg = { 20, 0, 4, -80, -20 },
		},
		"Out",
	},
}, { Contact = 18, Faces = { { 0, "Fierce" }, { 17, "Shout" } } })
-- One foot each, straight down.
local STOMP = {
	Root = { -16, 0, 0, 0, 0, 0 },
	Waist = { -10, 0, 0 },
	Look = { -24, 0, 0 },
	LeftArm = { -20, 0, -80, 20 },
	RightArm = { -20, 0, 80, 20 },
	LeftLeg = { 60, 0, -4, -110, 0 },
	RightLeg = { 20, 0, 4, -4, 10 },
}
local StompsDown = clip(80, {
	{
		0,
		{
			Root = { 8, 0, 0, 0, 0, 0 },
			Waist = { 10, 0, 0 },
			Look = { -20, 0, 0 },
			LeftArm = { 160, 0, -20, 30 },
			RightArm = { 160, 0, 20, 30 },
			LeftLeg = { 80, 0, -4, -120, 0 },
			RightLeg = { 80, 0, 4, -120, 0 },
		},
	},
	{ 30, with(STOMP, { RightLeg = { 80, 0, 4, -110, 10 } }), "InOut" },
	{ 38, STOMP, "In" },
	{ 80, STOMP, "Linear" },
}, { Face = "Shout" })
-- Back on the floor, a hand up without looking, and the slap of the other one in it.
local FIVE = stands({
	Root = { 2, 0, 0, 0, -0.06, 0 },
	Waist = { 4, 0, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 1.3, 5.4, -0.45, 1, -0.4, 0.2 },
	LeftHand = { -1.36, 2.85, 0.1, -1, 0, 0.5 },
})
local TurnedAway = clip(60, {
	{ 0, STANDS },
	{ 16, with(FIVE, { RightHand = { 1.0, 5.0, -0.7, 1, -0.4, 0.2 } }), "InOut" },
	{ 22, FIVE, "In" },
	{ 30, with(FIVE, { RightHand = { 1.05, 5.2, -0.6, 1, -0.4, 0.2 } }), "Out" },
	{ 60, stands({ Look = { 2, -12, 4 } }), "InOut" },
}, { Contact = 22, Faces = { { 0, "Calm" }, { 18, "Grin" } } })

return {
	Launches = Launches,
	AirKick = AirKick,
	StompsDown = StompsDown,
	TurnedAway = TurnedAway,
}
