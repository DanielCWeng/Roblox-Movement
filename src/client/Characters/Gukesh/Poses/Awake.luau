--!nonstrict
-- The awakened set: the same hands, further out. Frames are those of shared/Characters/Gukesh.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local Skills = require("./Skills")

local clip, with = Clip.new, Posture.with
local makes = Skills.Makes

-- Every Line: both hands come apart, and the lines are between them. Then one hand for each square.
local OPENS = {
	Root = { 6, 0, 0, 0, -0.1, 0.1 },
	Waist = { 8, 0, 0 },
	Look = { 4, 0, 0 },
	LeftHand = { -0.45, 4.4, -1.5, -1, -0.4, 0.2 },
	RightHand = { 0.45, 4.4, -1.5, 1, -0.4, 0.2 },
	LeftWrist = { 60, 0, 0 },
	RightWrist = { 60, 0, 0 },
	LeftFoot = { -0.55, -0.4, 0, 0, 10 },
	RightFoot = { 0.55, 0.45, 0, -16, -18 },
}
local SPREAD = with(OPENS, {
	Root = { -6, 0, 0, 0, -0.35, -0.2 },
	Waist = { 0, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.9, 4.4, -1.6, -1, -0.2, 0.2 },
	RightHand = { 1.9, 4.4, -1.6, 1, -0.2, 0.2 },
})
local everyLine = { { 0, READY }, { 9, OPENS, "Out" }, { 15, SPREAD, "In" } }
for i = 0, 4 do
	local at = 28 + i * 11 -- the squares close here
	local left = i % 2 == 0
	table.insert(everyLine, { at - 6, SPREAD, "InOut" })
	table.insert(everyLine, {
		at,
		with(
			SPREAD,
			if left
				then {
					Root = { -8, -14, 0, 0, -0.4, -0.3 },
					LeftHand = { -0.9, 3.0, -2.3, -1, 0, 0.2 },
					LeftWrist = { 10, 0, 0 },
				}
				else {
					Root = { -8, 14, 0, 0, -0.4, -0.3 },
					RightHand = { 0.9, 3.0, -2.3, 1, 0, 0.2 },
					RightWrist = { 10, 0, 0 },
				}
		),
		"In",
	})
end
table.insert(everyLine, { 91, READY, "InOut" })
local EveryLine = clip(91, everyLine, { Contact = 15, Faces = { { 0, "Shut" }, { 14, "Fierce" }, { 80, "Calm" } } })

return {
	EveryLine = EveryLine,
	ToTheEnd = makes.sits(118, 13),
	SevenBlows = makes.plays(8, 6, 5, 66),
	KingWalksOn = makes.sendsKing(16, 44),
	KingThere = makes.there(6, 24),
	AlreadySeen = makes.eyesClosed(7, 60, 89),
	AllAnswers = makes.answers(10, 29),
	EverybodysThree = makes.lights(28),
}
