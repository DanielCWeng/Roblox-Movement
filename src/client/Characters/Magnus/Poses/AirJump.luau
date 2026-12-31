--!nonstrict
-- Magnus's second jump: a flight of stairs that only he knows about. Two steps, hands in his pockets, eyes somewhere else.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Slouch = require("./Slouch")

local clip, with = Clip.new, Posture.with

local function climbs(root: { number }, more: { [string]: any }): any
	return with(with(Slouch.pocketed(root), { Root = root }), more)
end

local FIRST = climbs({ 2, 10, -4, 0, -0.1, 0 }, {
	Waist = { -6, -4, -4 },
	Look = { 2, 20, 6 },
	LeftLeg = { 0, 0, -2, -14, -10 },
	RightLeg = { 74, 0, 2, -78, 4 },
})
-- His whole weight on the right foot, the knee straight, the other one already on its way.
local ON_IT = climbs({ 5, 8, 5, 0.1, 0.2, 0 }, {
	Waist = { -2, -4, 4 },
	Look = { 6, 34, 6 },
	LeftLeg = { 60, 0, -4, -84, 0 },
	RightLeg = { 0, 0, 3, -2, 0 },
})
local SECOND = climbs({ 5, 16, -5, -0.1, 0.2, 0 }, {
	Waist = { -2, -6, -4 },
	Look = { 4, 38, 4 },
	LeftLeg = { 6, 0, -3, -4, 0 },
	RightLeg = { 30, 0, 4, -58, -6 },
})
-- Lets himself be lowered: heels together, hands where they were.
local COMES_DOWN = climbs({ 6, 12, -2, 0, 0.1, 0 }, {
	Waist = { -8, -4, -4 },
	Look = { -10, 10, 4 },
	LeftLeg = { 16, 0, -6, -28, 2 },
	RightLeg = { 0, 0, 6, -18, -10 },
})

return {
	AirJump = clip(36, {
		{ 0, FIRST },
		{ 5, ON_IT, "Out" },
		{ 9, ON_IT, "Linear" },
		{ 16, SECOND, "InOut" },
		{ 21, SECOND, "Linear" },
		{ 36, COMES_DOWN, "InOut" },
	}, { Faces = { { 0, "Calm" }, { 6, "Smug" }, { 36, "Calm" } } }),
}
