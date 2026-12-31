--!nonstrict
--[[
	Under the Blackboard: his back finds the wall, he slides down it, and there he stays, his head just under the ledge, one leg
	a little bent, the cup beside him, looking at nobody. The room and the cup: Characters/Fischer/Blackboard.
]]

local Clip = require("../../../Anim/Clip")
local Plain = require("./Plain")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with
local STANDS = Plain.Stands

-- How he sits. Legs by their angles: the hip as seen from his back, the knee.
local SITS = {
	Root = { 13, 0, 0, 0, -1.54, -0.2 },
	Waist = { -5, 0, 0 },
	Look = { -7, 62, 5 },
	LeftHand = { -0.3, 1.0, -0.95, -0.7, -0.75, 0.3 },
	RightHand = { 1.5, 0.72, -0.25, 0.5, -0.2, 0.9 },
	LeftLeg = { 74, 15, 0, 0, -16 },
	RightLeg = { 101, -14, 0, -44, -12 },
}
local function sits(d)
	return with(SITS, d)
end

local CUP_UP = { 0.35, 3.0, -1.35, 1, -0.4, 0.2 }

-- Down the wall. Frame 104 is how he sits.
local AGAINST_IT = with(STANDS, {
	Root = { 5, 0, 0, 0, -0.1, 0.3 },
	Waist = { 3, 0, 0 },
	Look = { 16, 0, 0 },
	LeftFoot = { -0.42, -0.45, 0, 0, 6 },
	RightFoot = { 0.42, -0.6, 0, 0, -8 },
	RightHand = { 1.2, 2.3, -0.5, 1, 0, 0.3 },
})
local HALFWAY = {
	Root = { 7, 0, 0, 0, -0.85, 0.15 },
	Waist = { 0, 0, 0 },
	Look = { -4, 12, 0 },
	LeftHand = { -1.35, 1.9, -0.2, -1, 0, 0.4 },
	RightHand = { 1.35, 1.95, -0.55, 1, 0, 0.4 },
	LeftFoot = { -0.45, -1.15, 0, 0, 6 },
	RightFoot = { 0.45, -1.3, 0, 0, -8 },
}
local LANDS = {
	Root = { 4, 0, 0, 0, -1.56, 0 },
	Waist = { -9, 0, 0 },
	Look = { -18, 6, 0 },
	LeftHand = { -1.4, 0.75, 0.05, -1, 0.2, 0.4 },
	RightHand = { 1.45, 0.8, -0.35, 1, 0.2, 0.4 },
	LeftFoot = { -0.45, -1.4, 0, 0, 6 },
	RightFoot = { 0.45, -1.5, 0, 0, -8 },
}
local Blackboard = clip(110, {
	{ 0, STANDS },
	{ 16, AGAINST_IT, "InOut" },
	{ 28, with(AGAINST_IT, { Look = { 20, 0, 0 } }), "Linear" },
	{ 52, HALFWAY, "InOut" },
	{ 66, LANDS, "In" },
	{ 74, with(LANDS, { Waist = { -4, 0, 0 }, Look = { -10, 10, 0 } }), "Out" },
	{ 96, sits({ Look = { -12, 14, 0 } }), "InOut" },
	{ 110, SITS, "InOut" },
}, { Faces = { { 0, "Calm" }, { 18, "Shut" }, { 60, "Calm" } } })

-- And there he sits: a sip, a long look at nothing, a breath, the toe of one shoe; and the same again.
local SIPS = sits({
	Root = { 12, 0, 0, 0, -1.54, -0.2 },
	Waist = { -2, 4, 0 },
	Look = { 14, 8, 0 },
	RightHand = CUP_UP,
	RightWrist = { 10, 0, 0 },
})
local SIGHS = sits({ Root = { 14, 0, 0, 0, -1.54, -0.2 }, Waist = { 1, 0, 0 }, Look = { 4, 58, 5 } })
local SINKS = sits({ Waist = { -9, 0, 0 }, Look = { -14, 60, 8 } })
local UnderTheBoard = clip(660, {
	{ 0, SITS },
	{ 40, sits({ Look = { -12, 20, 2 } }), "InOut" },
	{ 66, with(SIPS, { Look = { -2, 10, 0 } }), "InOut" },
	{ 80, SIPS, "InOut" },
	{ 112, with(SIPS, { Look = { 18, 8, 0 } }), "Linear" },
	{ 126, with(SIPS, { Look = { -4, 14, 0 } }), "InOut" },
	{ 156, sits({ Look = { -10, 30, 2 } }), "InOut" },
	{ 190, SITS, "InOut" },
	{ 270, sits({ Look = { -7, 66, 5 } }), "Linear" },
	{ 300, SIGHS, "InOut" },
	{ 346, SINKS, "InOut" },
	{ 420, with(SINKS, { Waist = { -8, 0, 0 } }), "Linear" },
	{ 436, with(SINKS, { RightLeg = { 101, -14, 0, -44, 10 } }), "InOut" },
	{ 452, with(SINKS, { RightLeg = { 101, -14, 0, -44, -14 } }), "InOut" },
	{ 468, with(SINKS, { RightLeg = { 101, -14, 0, -44, 8 } }), "InOut" },
	{ 486, SINKS, "InOut" },
	{ 560, sits({ Look = { -26, 18, 0 } }), "InOut" }, -- into his lap
	{ 612, sits({ Look = { -24, 16, 0 } }), "Linear" },
	{ 660, SITS, "InOut" },
}, {
	Looped = true,
	Faces = {
		{ 0, "Calm" },
		{ 78, "Shut" },
		{ 124, "Calm" },
		{ 296, "Shut" },
		{ 350, "Calm" },
		{ 560, "Shut" },
		{ 640, "Calm" },
	},
})

return { Blackboard = Blackboard, UnderTheBoard = UnderTheBoard }
