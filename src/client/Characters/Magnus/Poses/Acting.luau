--!nonstrict
-- Magnus in his cutscenes. Seated poses fit Chair.luau.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Seat = require("./Seat")
local Stand = require("./Slouch")

local clip, with, pocketed = Clip.new, Posture.with, Stand.pocketed
local SLOUCH = Stand.Slouch
local HIPS, SEAT, seated = Seat.Hips, Seat.Sits, Seat.seated

local FEET = { LeftFoot = { -0.7, -0.1, 0, 0, 14 }, RightFoot = { 0.62, 0.2, 0, 0, -12 } }
local function stands(d)
	return with(with(FEET, pocketed(d.Root)), d)
end

------------------------------------------------------------------------------------------------
-- Standing
------------------------------------------------------------------------------------------------

-- Half turned away, both hands put away. Only the head comes round, late.
local ELSEWHERE = stands({
	Root = { 5, 0, -2, 0.05, -0.08, 0.05 },
	Waist = { -9, 4, -4 },
	Look = { -8, 58, 3 },
})
local Bored = clip(60, {
	{ 0, ELSEWHERE },
	{ 20, with(ELSEWHERE, { Look = { -10, 56, 3 } }), "Linear" },
	{ 28, with(ELSEWHERE, { Look = { -6, -16, 5 } }), "Out" },
	{ 60, with(ELSEWHERE, { Look = { -5, -18, 6 }, Waist = { -7, 2, -4 } }), "Linear" },
}, { Faces = { { 0, "Shut" }, { 22, "Calm" } } })

local WAITS = stands({
	Root = { 4, 0, -2, 0.05, -0.08, 0.05 },
	Waist = { -7, 0, -4 },
	Look = { -3, 0, 4 },
})
-- He has set the board. Now it is somebody else's turn to be nervous.
local Waits = clip(120, {
	{ 0, WAITS, "Spline" },
	{ 60, with(WAITS, { Root = { 4, 0, -3, 0.08, -0.09, 0.05 }, Look = { -2, 0, 6 } }), "Spline" },
}, { Looped = true, Face = "Calm" })

-- "Fine. I'll play.": straight, both hands away, chin up a little.
local STRAIGHT = stands({
	Root = { 1, 0, 0, 0, -0.03, 0 },
	Waist = { 3, 0, 0 },
	Look = { 2, 0, 0 },
	LeftFoot = { -0.66, -0.05, 0, 0, 12 },
	RightFoot = { 0.66, 0.08, 0, 0, -12 },
})
local Fine = clip(60, {
	{ 0, with(STRAIGHT, { Look = { -12, 0, 0 } }) },
	{ 14, STRAIGHT, "InOut" },
	{ 60, with(STRAIGHT, { Look = { 4, 0, 0 } }), "Linear" },
}, { Face = "Calm" })

------------------------------------------------------------------------------------------------
-- Seated
------------------------------------------------------------------------------------------------

-- The thinker: elbow on the armrest, chin on the fist, eyes on the board and not on anybody.
local CHIN = with(
	with(
		SEAT,
		seated({ LeftHand = { -0.6, 2.6, -1.35, -1, -0.1, 0.5 }, RightHand = { 0.34, 3.6, -1.55, 0.8, -1, -0.2 } })
	),
	{
		Root = { -8, -6, 0, 0.1, HIPS[2], 0.7 },
		Waist = { -14, -6, 5 },
		Look = { -16, 4, 6 },
		RightWrist = { 20, 0, 0 },
	}
)
-- There is a chair because he sits down, not the other way round.
local TakesSeat = clip(96, {
	{ 0, WAITS },
	{ 8, with(WAITS, { Look = { -8, 14, 4 } }), "InOut" },
	{
		26,
		with(SEAT, {
			Root = { -16, 0, 0, 0, -0.62, 0.5 },
			Waist = { -14, 0, 0 },
		}),
		"InOut",
	},
	{ 36, with(SEAT, { Root = { 10, 0, 0, 0, HIPS[2] - 0.06, 0.8 } }), "In" },
	{ 44, SEAT, "InOut" },
	{ 62, CHIN, "InOut" },
	{ 96, with(CHIN, { Waist = { -18, -6, 5 } }), "Linear" },
}, { Face = "Calm" })

local Thinks = clip(150, {
	{ 0, CHIN, "Spline" },
	{ 40, with(CHIN, { Look = { -18, 14, 6 } }), "Spline" },
	{ 80, with(CHIN, { Waist = { -18, -6, 5 }, Look = { -17, -8, 7 } }), "Spline" },
	{ 118, with(CHIN, { Look = { -15, -2, 6 } }), "Spline" },
}, { Looped = true, Face = "Calm" })

-- From the board up to the lens, which is on his left. "Take your time."
local LooksUp = clip(60, {
	{ 0, CHIN },
	{ 12, CHIN, "Linear" },
	{ 19, with(CHIN, { Look = { -1, 24, 5 } }), "Out" },
	{ 60, with(CHIN, { Look = { 0, 26, 6 }, Waist = { -14, -6, 5 } }), "Linear" },
}, { Faces = { { 0, "Shut" }, { 15, "Calm" }, { 30, "Smug" } } })

-- A big man poured into a chair: cheek on the fist, legs anywhere, one hand hanging.
local HANGS = with(
	with(
		SEAT,
		seated({ LeftHand = { -1.7, 2.3, -0.5, -1, -0.3, 0.5 }, RightHand = { 1.12, 3.72, -0.72, 1, -0.7, 0.2 } })
	),
	{
		Root = { 24, 0, 0, 0.06, -0.98, 0.3 },
		Waist = { -10, 6, -10 },
		Look = { -8, 8, -24 },
		RightWrist = { 24, 0, 0 },
		LeftFoot = { -0.85, -1.5, 0, 16, 22 },
		RightFoot = { 0.75, -1.2, 0, 10, -26 },
	}
)
local Hangs = clip(90, {
	{ 0, HANGS, "Spline" },
	{ 45, with(HANGS, { Waist = { -13, 6, -10 }, Look = { -11, 6, -25 } }), "Spline" },
}, { Looped = true, Face = "Shut" })

local UPRIGHT = with(SEAT, {
	Root = { 0, 0, 0, 0, -0.8, 0.75 },
	Waist = { 2, 0, 0 },
	Look = { 0, 0, 0 },
	LeftFoot = { -0.62, -0.95, 0, 0, 8 },
	RightFoot = { 0.62, -0.95, 0, 0, -8 },
})
-- Once, all the way, as if somebody pulled a string at the top of his head.
local SitsUp = clip(54, {
	{ 0, HANGS },
	{ 8, with(HANGS, { Look = { -14, 6, -16 } }), "InOut" },
	{ 24, with(UPRIGHT, { Look = { -20, 0, 0 } }), "InOut" },
	{ 32, UPRIGHT, "Out" },
	{ 54, with(UPRIGHT, { Look = { 2, 0, 0 }, Waist = { 4, 0, 0 } }), "Linear" },
}, { Faces = { { 0, "Shut" }, { 30, "Calm" } } })

------------------------------------------------------------------------------------------------
-- The table (3.6 studs ahead, its top 2.45 up)
------------------------------------------------------------------------------------------------

local OVER_TABLE = {
	Root = { -14, -10, 0, 0, -0.18, 0.05 },
	Waist = { -20, -6, 0 },
	Look = { -26, 0, 0 },
	LeftHand = { -0.9, 2.75, -1.75, -1, -0.2, 0.2 },
	RightHand = { 0.35, 3.05, -2.55, 1, -0.4, 0 },
	RightWrist = { -20, 0, 0 },
	LeftFoot = { -0.75, -0.5, 0, 0, 10 },
	RightFoot = { 0.7, 0.45, 0, -10, -14 },
}
-- The last move. The hand stays on the piece a moment longer than it has to.
local LastMove = clip(40, {
	{ 0, with(OVER_TABLE, { RightHand = { 0.35, 3.5, -2.4, 1, -0.4, 0 } }) },
	{ 8, OVER_TABLE, "In" },
	{ 40, with(OVER_TABLE, { Look = { -8, 0, 0 } }), "InOut" },
}, { Face = "Calm" })

local FIST_UP = {
	Root = { 12, 22, 4, 0.05, -0.08, 0.3 },
	Waist = { 14, 24, 4 },
	Look = { -20, 0, 0 },
	LeftHand = { -1, 2.8, -1.55, -1, -0.2, 0.2 },
	RightHand = { 1.15, 6.25, 0.75, 1, 0.3, 0.4 },
	LeftFoot = { -0.8, -0.65, 0, 0, 8 },
	RightFoot = { 0.75, 0.75, 0, -28, -18 },
}
local FIST_DOWN = {
	Root = { -30, -16, 0, 0, -0.62, -0.35 },
	Waist = { -34, -14, 0 },
	Look = { -8, 0, 0 },
	LeftHand = { -1.25, 3.2, -0.6, -1, 0.2, 0.4 },
	RightHand = { 0.3, 2.62, -3.05, 1, -0.2, 0 },
	LeftFoot = { -0.85, -1, 0, 0, 10 },
	RightFoot = { 0.8, 0.9, 0, -40, -16 },
}
-- All that calm, gone for one second. The fist is down after twelve frames.
local Slams = clip(48, {
	{ 0, FIST_UP },
	{ 8, with(FIST_UP, { RightHand = { 1.2, 6.45, 0.95, 1, 0.3, 0.4 } }), "Out" },
	{ 12, FIST_DOWN, "In" },
	{ 15, with(FIST_DOWN, { Root = { -34, -16, 0, 0, -0.74, -0.35 } }), "Out" },
	{ 48, with(FIST_DOWN, { Waist = { -33, -14, 0 } }), "Linear" },
}, { Contact = 12, Faces = { { 0, "Shout" }, { 14, "Fierce" } } })

-- And then he sees what he has done. The hands go up, away from the table: it wasn't me.
local Regrets = clip(72, {
	{ 0, FIST_DOWN },
	{ 22, with(FIST_DOWN, { Look = { -22, 0, 0 } }), "Linear" },
	{
		44,
		{
			Root = { -2, 0, 0, 0, -0.1, 0.35 },
			Waist = { 2, 0, 0 },
			Look = { -20, 0, 0 },
			LeftHand = { -1.35, 3.45, -1.45, -0.8, -1, 0.2 },
			RightHand = { 1.35, 3.45, -1.45, 0.8, -1, 0.2 },
			LeftWrist = { 64, 0, 0 },
			RightWrist = { 64, 0, 0 },
			LeftFoot = { -0.7, 0.1, 0, 0, 10 },
			RightFoot = { 0.7, 0.45, 0, 0, -12 },
		},
		"InOut",
	},
	{
		72,
		{
			Root = { -2, 0, 0, 0, -0.1, 0.35 },
			Waist = { 0, 0, 0 },
			Look = { -16, 10, 0 },
			LeftHand = { -1.4, 3.3, -1.4, -0.8, -1, 0.2 },
			RightHand = { 1.4, 3.3, -1.4, 0.8, -1, 0.2 },
			LeftWrist = { 64, 0, 0 },
			RightWrist = { 64, 0, 0 },
			LeftFoot = { -0.7, 0.1, 0, 0, 10 },
			RightFoot = { 0.7, 0.45, 0, 0, -12 },
		},
		"Linear",
	},
}, { Faces = { { 0, "Fierce" }, { 20, "Shock" }, { 50, "Calm" } } })

-- A small, stiff nod, and he is already leaving.
local Sorry = clip(42, {
	{ 0, WAITS },
	{ 9, with(WAITS, { Look = { -24, 0, 0 }, Waist = { -14, 0, 0 } }), "InOut" },
	{ 15, with(WAITS, { Look = { -24, 0, 0 }, Waist = { -14, 0, 0 } }), "Linear" },
	{ 24, with(WAITS, { Look = { 0, 6, 2 } }), "InOut" },
	{ 42, stands({ Root = { 3, 38, -2, 0.05, -0.08, 0.05 }, Waist = { -6, 22, -2 }, Look = { -4, 52, 2 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 6, "Shut" }, { 18, "Calm" } } })

------------------------------------------------------------------------------------------------
-- After the fight, and before it
------------------------------------------------------------------------------------------------

-- Facing `yaw`, feet and all. No further than a quarter turn: joints are blended by their angles, and those flip there.
local AWAY = 78
local function away(yaw, d)
	local turn = math.rad(yaw)
	local function foot(from)
		local x, z = from[1], from[2]
		return {
			x * math.cos(turn) + z * math.sin(turn),
			z * math.cos(turn) - x * math.sin(turn),
			0,
			0,
			from[5] + yaw,
		}
	end
	local pose =
		stands(with({ Root = { 2, yaw, -2, 0, -0.08, 0 }, Waist = { -6, 0, -3 }, Look = { -4, yaw, 0 } }, d or {}))
	pose.LeftFoot, pose.RightFoot = foot(FEET.LeftFoot), foot(FEET.RightFoot)
	return pose
end
local BENDS = {
	Root = { -40, 0, 0, 0, -0.75, 0.5 },
	Waist = { -40, 0, 0 },
	Look = { -50, 0, 0 },
	LeftHand = { -0.8, 2.3, -0.6, -1, 0, 0.4 },
	RightHand = { 0.25, 0.9, -2.0, 1, 0, 0.2 },
	LeftFoot = { -0.75, -0.6, 0, 0, 8 },
	RightFoot = { 0.75, 0.55, 0, -24, -16 },
}
-- Already on his way out. Stops, comes back, stands a fallen king on its feet, looks whether it is straight, and goes.
local Win = clip(210, {
	{ 0, away(AWAY) },
	{ 26, away(AWAY, { Root = { 1, AWAY, 3, 0, -0.12, 0 } }), "InOut" },
	{ 44, away(AWAY, { Look = { -4, 20, 0 } }), "InOut" },
	{ 66, away(0, { Look = { -30, 0, 0 } }), "InOut" },
	{ 88, BENDS, "InOut" },
	{ 108, with(BENDS, { RightHand = { 0.2, 1.35, -2.1, 1, 0, 0.2 } }), "InOut" },
	{ 120, with(BENDS, { Look = { -46, 0, 14 } }), "InOut" },
	{ 134, with(BENDS, { Look = { -46, 0, 14 }, RightWrist = { 0, 22, 0 } }), "InOut" },
	{ 160, away(0, { Look = { -26, 0, 4 } }), "InOut" },
	{ 188, away(AWAY - 14, { Look = { -4, AWAY, 0 } }), "InOut" },
	{ 210, away(AWAY), "Out" },
}, { Face = "Calm" })

-- He holds the king upright in front of him and looks past it.
local PORTRAIT = with(SLOUCH, {
	Root = { 3, 22, -3, 0.12, -0.08, 0.08 },
	Waist = { -5, -8, -6 },
	Look = { -3, 0, 7 },
	RightHand = { 1.45, 3.3, -1.05, 1, -0.4, 0.4 },
	RightWrist = { 0, 0, 0 },
})
local Portrait = clip(150, {
	{ 0, PORTRAIT, "Spline" },
	{ 50, with(PORTRAIT, { RightWrist = { -12, 0, 0 }, Root = { 3, 22, -4, 0.14, -0.1, 0.08 } }), "Spline" },
	{ 100, with(PORTRAIT, { RightWrist = { 10, 0, 0 }, Look = { -5, -4, 9 } }), "Spline" },
}, { Looped = true, Face = "Calm" })

return {
	Bored = Bored,
	Waits = Waits,
	Fine = Fine,
	TakesSeat = TakesSeat,
	Thinks = Thinks,
	LooksUp = LooksUp,
	Hangs = Hangs,
	SitsUp = SitsUp,
	LastMove = LastMove,
	Slams = Slams,
	Regrets = Regrets,
	Sorry = Sorry,
	Win = Win,
	Portrait = Portrait,
}
