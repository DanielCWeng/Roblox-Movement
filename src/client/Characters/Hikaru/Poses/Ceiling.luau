--!nonstrict
--[[
	The two things he does with his head: he calculates on the ceiling, lips moving, until it is won; and he shrugs, because
	he doesn't care, and then he looks. The arrows up there: Ceiling.luau.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")

local clip, with = Clip.new, Posture.with

-- One hand in the side, the other follows the lines with a finger. Nothing in front of his face: the lips are the joke, and
-- the head is only as far back as leaves them to be seen.
local UP = {
	Root = { 7, -10, 0, 0, -0.06, 0.05 },
	Waist = { 14, -4, 0 },
	Look = { 30, 4, 0 },
	LeftHand = { -0.95, 2.6, -0.3, -1, -0.1, 0.6 },
	RightHand = { 1.7, 4.1, -0.75, 0.7, -1, 0.1 },
	LeftWrist = { 0, 0, 0 },
	RightWrist = { 30, 0, 0 },
	LeftFoot = { -0.55, -0.35, 0, 0, 10 },
	RightFoot = { 0.6, 0.3, 0, 0, -16 },
}
local LEFT = with(UP, { Look = { 32, 16, -3 }, RightHand = { 1.35, 4.25, -0.95, 0.7, -1, 0.1 } })
local RIGHT = with(UP, { Look = { 32, -16, 3 }, RightHand = { 2, 4.2, -0.6, 0.7, -1, 0.1 } })
local THERE = with(UP, {
	Root = { 1, -10, 0, 0, -0.1, 0 },
	Waist = { 0, -4, 0 },
	Look = { -2, 6, 0 },
	RightHand = { 1.35, 3.1, -1, 1, -0.6, 0.3 },
})

-- Every seven frames another word nobody hears.
local MUTTERS, WORD = { 26, 132 }, 7
local faces = { { 0, "Calm" }, { 16, "Shut" }, { 20, "Calm" } }
for i = 0, (MUTTERS[2] - MUTTERS[1]) // WORD do
	table.insert(
		faces,
		{ MUTTERS[1] + i * WORD, if i % 5 == 4 then "Shut" elseif i % 2 == 0 then "Mutter" else "Calm" }
	)
end
table.insert(faces, { 146, "Smug" })

local Ceiling = clip(204, {
	{ 0, READY },
	{ 18, UP, "InOut" },
	{ 44, RIGHT, "InOut" },
	{ 52, RIGHT, "Linear" },
	{ 70, LEFT, "InOut" },
	{ 80, LEFT, "Linear" },
	{ 96, with(UP, { Look = { 34, 0, 0 } }), "InOut" },
	{ 134, with(UP, { Look = { 32, 3, 0 } }), "Linear" },
	{ 146, THERE, "InOut" },
	{ 154, with(THERE, { Look = { -18, 6, 0 } }), "In" }, -- yes
	{ 162, with(THERE, { Look = { 3, 6, 0 } }), "Out" },
	{ 170, with(THERE, { Look = { -15, 6, 0 } }), "In" }, -- yes, that wins
	{ 180, THERE, "Out" },
	{ 204, READY, "InOut" },
}, { Faces = faces })

-- "I don't even care."
local STANDS = {
	Root = { 3, 8, 0, 0, -0.05, 0 },
	Waist = { 2, 0, 0 },
	Look = { -4, 0, 0 },
	LeftHand = { -0.55, 2.75, -0.66, -1, 0, 0.6 },
	RightHand = { 0.55, 2.75, -0.66, 1, 0, 0.6 },
	LeftFoot = { -0.5, -0.12, 0, 0, 10 },
	RightFoot = { 0.55, 0.12, 0, 0, -14 },
}
local SHRUGS = with(STANDS, {
	Root = { 5, 8, 0, 0, 0.05, 0 },
	Waist = { 6, 0, -4 },
	Look = { -6, 30, 14 },
	LeftHand = { -1.75, 3.75, -0.95, -0.9, -1, 0.3 },
	RightHand = { 1.75, 3.75, -0.95, 0.9, -1, 0.3 },
	LeftWrist = { -58, 0, 0 },
	RightWrist = { -58, 0, 0 },
})
-- Turned away with folded arms: the back of somebody who doesn't look. The foot has another opinion.
local AWAY = with(STANDS, {
	Root = { 2, 46, 0, 0, -0.06, 0 },
	Waist = { 2, 8, 0 },
	Look = { 8, 34, 0 },
	LeftHand = { 0.45, 3.2, -0.95, -1, -0.8, 0.1 },
	RightHand = { -0.1, 3.4, -1.3, 1, -0.8, 0.1 },
	RightFoot = { 0.5, 0.3, 0, 0, -30 },
})
local TAPS_FROM, TAPS_TO, TAP = 84, 156, 5
local shrug = {
	{ 0, STANDS },
	{ 10, with(STANDS, { Look = { -24, 0, 0 } }), "InOut" },
	{ 22, SHRUGS, "Out" },
	{ 50, with(SHRUGS, { Look = { -4, 34, 16 } }), "Linear" },
	{ 72, AWAY, "InOut" },
}
for i = 0, (TAPS_TO - TAPS_FROM) // TAP do
	local frame = TAPS_FROM + i * TAP
	-- One look over the shoulder at the score, far too quick for somebody who doesn't care.
	local peeks = frame >= 114 and frame < 136
	table.insert(shrug, {
		frame,
		with(AWAY, {
			LeftFoot = { -0.5, -0.12, 0, if i % 2 == 0 then 22 else 0, 10 },
			Look = if peeks then { -4, -46, 0 } else { 8, 34, 0 },
		}),
		"InOut",
	})
end
local Shrug = clip(166, shrug, {
	Faces = { { 0, "Hurt" }, { 14, "Shut" }, { 50, "Calm" }, { 72, "Shut" }, { 112, "Shock" }, { 136, "Shut" } },
})

return { Ceiling = Ceiling, Shrug = Shrug }
