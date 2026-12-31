--!nonstrict
-- The Pigeon with the whole flock behind it. The poses get smaller: others do the work now.

local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local Skills = require("./Skills")
local Steady = require("./Steady")

local clip, with = Steady.clip, Posture.with

-- Everybody Eats (18, 48, 18): a wing goes up, slowly, and points. Then it watches, nodding along.
local CALLS = with(READY, {
	Root = { 8, -20, 0, 0, -0.1, 0.1 },
	Waist = { 16, -12, 0 },
	Look = { 20, 30, 0 },
	RightArm = { 170, 0, 20, 2 },
	RightWrist = { 0, 0, 0 },
	Neck = { 0, 0.2, 0 },
})
local POINTS = with(READY, {
	Root = { -16, 16, 0, 0, -0.26, -0.3 },
	Waist = { 6, 16, 0 },
	Look = { 0, 0, 0 },
	RightArm = { 92, 0, 6, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.5, -0.5, 0, 0, 10 },
	RightFoot = { 0.5, 0.6, 0, -20, -16 },
	Neck = { 0, 0.2, 0 },
})
local eats = { { 0, READY }, { 9, CALLS, "Out" }, { 14, CALLS, "Linear" }, { 18, POINTS, "In" } }
for i = 1, 6 do
	local nod = if i % 2 == 0 then 6 else -10
	table.insert(eats, { 18 + i * 8, with(POINTS, { Look = { nod, if i < 4 then 0 else 44, 0 } }), "InOut" })
end
table.insert(eats, { 84, READY, "InOut" })
local EverybodyEats = clip(84, eats, { Contact = 18, Faces = { { 0, "Calm" }, { 16, "Shout" }, { 26, "Smug" } } })

-- Every Last Piece (26, 6, 24): both wings, from both sides, and a clap that goes on
local OPEN = with(READY, {
	Root = { 14, 0, 0, 0, -0.1, 0.3 },
	Waist = { 20, 0, 0 },
	Look = { 0, 0, 0 },
	LeftArm = { -40, 0, -100, 2 },
	RightArm = { -40, 0, 100, 2 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.7, -0.2, 0, 0, 16 },
	RightFoot = { 0.7, 0.4, 0, 0, -16 },
	Neck = { 0, 0.2, 0.1 },
})
local CLAPS = with(READY, {
	Root = { -38, 0, 0, 0, -0.6, -0.8 },
	Waist = { -10, 0, 0 },
	Look = { 0, 0, 0 },
	LeftArm = { 104, 0, 4, 0 },
	RightArm = { 104, 0, -4, 0 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.6, -1.1, 0, 0, 8 },
	RightFoot = { 0.6, 0.9, 0, -46, -8 },
	Neck = { 0, 0.4, 0 },
})
local EveryLastPiece = clip(56, {
	{ 0, READY },
	{ 13, OPEN, "Out" },
	{
		22,
		with(OPEN, { Root = { 18, 0, 0, 0, -0.1, 0.4 }, LeftArm = { -50, 0, -106, 2 }, RightArm = { -50, 0, 106, 2 } }),
		"InOut",
	},
	{ 26, CLAPS, "In" },
	{ 32, with(CLAPS, { LeftArm = { 100, 0, 24, 0 }, RightArm = { 100, 0, -24, 0 } }), "Out" },
	{ 42, with(CLAPS, { Root = { -30, 0, 0, 0, -0.5, -0.6 }, Look = { 0, 44, 0 } }), "InOut" },
	{ 56, READY, "InOut" },
}, { Contact = 26, Faces = { { 0, "Smug" }, { 20, "Shout" }, { 40, "Smug" } } })

-- Bread (17, 3, 16): from somewhere under a wing, and it hurts to let go of it.
local HAS_IT = with(READY, {
	Root = { 4, -40, 0, 0, -0.2, 0.2 },
	Waist = { 10, -24, 0 },
	Look = { 0, 10, 0 },
	RightArm = { -40, 0, 70, 60 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.5, -0.5, 0, 0, 10 },
	RightFoot = { 0.5, 0.6, 0, 0, -20 },
})
local LETS_GO = with(READY, {
	Root = { -26, 30, 0, 0, -0.36, -0.5 },
	Waist = { -4, 24, 0 },
	Look = { 0, 0, 0 },
	RightArm = { 100, 0, 10, 4 },
	RightWrist = { 0, 0, 0 },
	LeftFoot = { -0.5, -0.9, 0, 0, 10 },
	RightFoot = { 0.5, 0.9, 0, -44, -10 },
	Neck = { 0, 0.3, 0 },
})
local Bread = clip(36, {
	{ 0, READY },
	{ 9, HAS_IT, "Out" },
	{ 13, with(HAS_IT, { Look = { -20, -30, 0 } }), "InOut" }, -- one last look at it
	{ 17, LETS_GO, "In" },
	{ 22, with(LETS_GO, { Root = { -24, 40, 0, 0, -0.38, -0.5 } }), "Out" },
	{ 36, READY, "InOut" },
}, { Contact = 17, Faces = { { 0, "Calm" }, { 9, "Hurt" }, { 16, "Shout" }, { 24, "Smug" } } })

-- The Sky Is Ours (10, 47, 2): it is carried. It doesn't move a feather.
local CARRIED = {
	Root = { 14, 0, 0, 0, 0, 0 },
	Waist = { 12, 0, 0 },
	Look = { -20, 0, 0 },
	LeftArm = { 0, 0, -96, 0 },
	RightArm = { 0, 0, 96, 0 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 0, 0, 0 },
	LeftLeg = { 12, 0, -4, -10, -40 },
	RightLeg = { 4, 0, 4, -16, -40 },
	Neck = { 0, 0.3, 0 },
}
local TheSky = clip(59, {
	{ 0, READY },
	{ 7, OPEN, "Out" },
	{ 14, CARRIED, "InOut" },
	{ 36, with(CARRIED, { Root = { 14, 0, 6, 0, 0, 0 }, Look = { -20, 30, 0 } }), "InOut" },
	{ 59, CARRIED, "InOut" },
}, { Contact = 10, Face = "Smug" })

return {
	EverybodyEats = EverybodyEats,
	EveryLastPiece = EveryLastPiece,
	Bread = Bread,
	TheSky = TheSky,
	TheSkyFalls = Skills.Swoop,
	VictoryLap = Steady.steps(Skills.Parade, 71, READY, READY, { Contact = 5, Face = "Smug" }),
	Carried = clip(1, { { 0, CARRIED } }, { Face = "Smug" }),
	Opens = clip(1, { { 0, OPEN } }, { Face = "Shout" }),
}
