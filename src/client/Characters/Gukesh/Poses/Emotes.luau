--!nonstrict
-- Gukesh's emotes. The things he holds and sits on are in ../Emotes, which follows these frames.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Acting = require("./Acting")
local READY = require("./Ready")
local SEAT = require("./Seat")

local clip, with = Clip.new, Posture.with

-- Long Think: sits down and is gone. One eye opens, looks round, and closes again. Goes on until somebody ends it.
local SitsAndThinks = clip(420, {
	{ 0, SEAT },
	{ 90, with(SEAT, { Look = { -11, 0, 0 } }), "InOut" },
	{ 200, SEAT, "InOut" },
	{ 214, with(SEAT, { Look = { 0, 26, 0 } }), "InOut" },
	{ 236, with(SEAT, { Look = { 0, 26, 0 } }), "Linear" },
	{ 250, with(SEAT, { Look = { 0, -22, 0 } }), "InOut" },
	{ 268, with(SEAT, { Look = { 0, -22, 0 } }), "Linear" },
	{ 286, SEAT, "InOut" },
	{ 420, SEAT, "InOut" },
}, { Looped = true, Faces = { { 0, "Shut" }, { 210, "Calm" }, { 276, "Shut" } } })

-- Can't Believe It: sits, and then he doesn't sit any more. Hand over the mouth, three steps one way, and back.
local MOUTH = with(READY, {
	Root = { 4, -8, 0, 0, 0, 0.1 },
	Waist = { 6, 4, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.12, 4.42, -0.95, 1, -0.7, 0.1 },
	RightWrist = { 60, 0, -60 },
	LeftHand = { -0.95, 2.5, -0.2, -1, 0, 0.5 },
	LeftWrist = { 0, 0, 0 },
})
-- side: which way he walks; ahead: studs from where he sat; step: which foot is in front.
local function walks(side: number, ahead: number, step: number)
	return with(MOUTH, {
		Root = { -5, 0, 0, ahead, -0.06, 0.1 },
		Look = { -8, 0, 0 },
		RightHand = { ahead + 0.12, 4.36, -0.95, 1, -0.7, 0.1 },
		LeftHand = { ahead - 0.95, 2.5, -0.2, -1, 0, 0.5 },
		LeftFoot = { ahead - 0.4, -0.75 * step, if step > 0 then 0 else 0.12, 0, 4 },
		RightFoot = { ahead + 0.4, 0.75 * step, if step > 0 then 0.12 else 0, 0, -4 },
		Spin = { -90 * side },
	})
end
local CantBelieveIt = clip(230, {
	{ 0, SEAT },
	{ 16, with(SEAT, { Look = { 4, 0, 0 }, Root = { 2, 0, 0, 0, -1.02, 0.35 } }), "Out" },
	{ 34, with(SEAT, { Look = { 0, 0, 0 } }), "Linear" },
	{ 46, MOUTH, "InOut" },
	{ 70, with(MOUTH, { Look = { 0, -14, 0 } }), "InOut" },
	{ 84, walks(1, 0.8, 1), "InOut" },
	{ 96, walks(1, 1.9, -1), "Linear" },
	{ 108, walks(1, 3, 1), "Linear" },
	{ 124, with(walks(1, 3.2, 1), { Look = { -4, 0, 0 } }), "InOut" },
	{ 142, with(walks(1, 3.2, 1), { Look = { -4, 0, 0 } }), "Linear" },
	{ 156, walks(-1, 2.4, 1), "InOut" },
	{ 168, walks(-1, 1.2, -1), "Linear" },
	{ 180, walks(-1, 0.3, 1), "Linear" },
	{ 196, with(MOUTH, { Look = { -8, 0, 0 } }), "InOut" },
	{
		214,
		with(READY, { LeftHand = { -0.95, 2.6, -0.4 }, RightHand = { 0.95, 2.6, -0.4 }, Look = { 6, 0, 0 } }),
		"InOut",
	},
	{ 230, READY, "InOut" },
}, { Faces = { { 0, "Calm" }, { 12, "Shock" }, { 112, "Shut" }, { 122, "Shock" }, { 188, "Shut" }, { 208, "Grin" } } })

-- One Breath: in, out. The dust round his feet does what he does.
local OneBreath = clip(150, {
	{ 0, READY },
	{
		14,
		with(READY, { LeftHand = { -0.9, 2.5, -0.5 }, RightHand = { 0.9, 2.5, -0.5 }, Look = { -8, 0, 0 } }),
		"InOut",
	},
	{
		60,
		with(READY, {
			Root = { 5, -8, 0, 0, 0.02, 0 },
			Waist = { 10, 4, 0 },
			Look = { 8, 0, 0 },
			LeftHand = { -0.75, 3.75, -1.1, -1, -0.1, 0.3 },
			RightHand = { 0.75, 3.75, -1.1, 1, -0.1, 0.3 },
			LeftWrist = { -30, 0, 0 },
			RightWrist = { -30, 0, 0 },
		}),
		"InOut",
	},
	{
		72,
		with(READY, {
			Root = { 5, -8, 0, 0, 0.02, 0 },
			Waist = { 10, 4, 0 },
			Look = { 8, 0, 0 },
			LeftHand = { -0.75, 3.8, -1.1, -1, -0.1, 0.3 },
			RightHand = { 0.75, 3.8, -1.1, 1, -0.1, 0.3 },
			LeftWrist = { 40, 0, 0 },
			RightWrist = { 40, 0, 0 },
		}),
		"InOut",
	},
	{
		122,
		with(READY, {
			Root = { -2, -8, 0, 0, -0.12, 0 },
			Waist = { -2, 4, 0 },
			Look = { -10, 0, 0 },
			LeftHand = { -0.85, 2.4, -0.8, -1, 0, 0.3 },
			RightHand = { 0.85, 2.4, -0.8, 1, 0, 0.3 },
			LeftWrist = { 60, 0, 0 },
			RightWrist = { 60, 0, 0 },
		}),
		"InOut",
	},
	{ 150, READY, "InOut" },
}, { Faces = { { 0, "Calm" }, { 14, "Shut" }, { 132, "Calm" } } })

return {
	SitsAndThinks = SitsAndThinks,
	SetsItUp = Acting.Win, -- what he does when he has won, for whoever wants to see it again
	CantBelieveIt = CantBelieveIt,
	OneBreath = OneBreath,
}
