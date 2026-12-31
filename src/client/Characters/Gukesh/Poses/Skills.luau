--!nonstrict
--[[
	Gukesh's four moves and the lights. He does as little as he can: a line is two fingers, a trap is a hand put out. Frames are those of
	shared/Characters/Gukesh.
]]

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local SEAT = require("./Seat")

local clip, with = Clip.new, Posture.with

------------------------------------------------------------------------------------------------
-- The Long Line: two fingers drawn along the floor in front of him, away from him
------------------------------------------------------------------------------------------------

local DRAWS_BACK = with(READY, {
	Root = { 4, -34, 0, 0, -0.5, 0.2 },
	Waist = { -8, -26, 0 },
	RightHand = { 1.2, 2.0, 0.55, 1, 0.2, 0.4 },
	LeftHand = { -0.35, 3.0, -1.1, -1, -0.2, 0.4 },
	LeftFoot = { -0.5, -0.7, 0, 0, 8 },
	RightFoot = { 0.55, 0.7, 0, -20, -18 },
})
local LINE_OUT = {
	Root = { -30, 26, 0, 0, -0.75, -0.55 },
	Waist = { -10, 18, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.25, 2.9, -2.75, 1, 0, 0.1 },
	LeftHand = { -0.6, 2.4, 0.5, -1, 0.1, 0.6 },
	RightWrist = { -10, 0, 0 },
	LeftWrist = { 0, 0, 14 },
	LeftFoot = { -0.5, 1.0, 0, -44, 16 },
	RightFoot = { 0.45, -1.5, 0, 0, -4 },
}
local function line(startup: number, holds: number, frames: number)
	return clip(frames, {
		{ 0, READY },
		{ startup - 5, DRAWS_BACK, "Out" },
		{ startup, LINE_OUT, "In" },
		{
			startup + holds,
			with(LINE_OUT, { RightHand = { 0.25, 3.7, -2.8, 1, 0, 0.1 }, Root = { -26, 28, 0, 0, -0.65, -0.55 } }),
			"Out",
		},
		{ frames, READY, "InOut" },
	}, { Contact = startup, Faces = { { 0, "Calm" }, { startup - 5, "Fierce" }, { startup + holds, "Calm" } } })
end

------------------------------------------------------------------------------------------------
-- Five Moves Deep: sits down, closes his eyes and nods at every move he has seen. Then he gets up and plays them
------------------------------------------------------------------------------------------------

local function sits(frames: number, every: number)
	local keys = {
		{ 0, READY },
		{ 5, with(READY, { Root = { -24, 0, 0, 0, -0.5, 0.2 }, Waist = { -8, 0, 0 } }), "InOut" },
		{ 12, SEAT, "InOut" },
	}
	-- A small nod for every move; nothing else moves.
	for at = 14 + every, frames - 6, every do
		table.insert(keys, { at - 4, SEAT, "InOut" })
		table.insert(keys, { at, with(SEAT, { Look = { -16, 0, 0 } }), "Out" })
	end
	table.insert(keys, { frames, SEAT, "InOut" })
	return clip(frames, keys, { Faces = { { 0, "Calm" }, { 9, "Shut" } } })
end

local LEFT = {
	Root = { -14, -34, 0, 0, -0.3, -0.6 },
	Waist = { -4, -26, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { 0.05, 4.1, -2.65, -1, -0.4, 0.2 },
	RightHand = { 0.8, 3.3, -0.5, 1, -0.1, 0.5 },
	LeftWrist = { 76, 0, 0 },
	RightWrist = { 40, 0, 0 },
	LeftFoot = { -0.45, -1.35, 0, 0, 6 },
	RightFoot = { 0.5, 1.0, 0, -46, -16 },
}
local RIGHT = with(Posture.mirror(LEFT), { RightHand = { -0.05, 3.5, -2.7, 1, -0.4, 0.2 } })
local DOWN = with(RIGHT, {
	Root = { -22, 30, 0, 0, -0.5, -0.7 },
	Waist = { -12, 20, 0 },
	RightHand = { 0.15, 2.9, -2.45, 1, 0.4, 0.1 },
	RightWrist = { -30, 0, 0 },
})
local UP = with(LEFT, {
	Root = { -4, -26, 0, 0, -0.05, -0.55 },
	Waist = { 4, -20, 0 },
	LeftHand = { -0.05, 5.1, -2.1, -1, -0.4, 0.1 },
})
local STRING = { LEFT, RIGHT, UP, DOWN, LEFT, RIGHT }

-- blows: before the last one, `every` frames apart; the last one has a pose of its own (DeepLast), because a short count comes to it sooner.
local function plays(startup: number, blows: number, every: number, frames: number)
	local keys = {
		{ 0, with(SEAT, { Root = { -26, 0, 0, 0, -0.8, 0 } }) },
		{ 4, with(RIGHT, { Root = { -30, 20, 0, 0, -0.5, -0.4 }, RightHand = { 0.9, 3.4, -0.4, 1, 0, 0.5 } }), "Out" },
	}
	for i = 1, blows do
		local at = startup + (i - 1) * every
		table.insert(keys, { at, STRING[i], if i == 1 then "In" else "InOut" })
		table.insert(keys, { at + 2, STRING[i], "Linear" })
	end
	table.insert(keys, { frames, READY, "InOut" })
	return clip(
		frames,
		keys,
		{ Contact = startup, Faces = { { 0, "Calm" }, { 4, "Fierce" }, { frames - 12, "Calm" } } }
	)
end
local LAST = {
	Root = { -18, 50, 0, 0, -0.45, -1.0 },
	Waist = { -6, 30, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.05, 4.1, -3.1, 1, -0.2, 0.2 },
	LeftHand = { -0.8, 2.8, 0.8, -1, 0.1, 0.6 },
	RightWrist = { 80, 0, 0 },
	LeftWrist = { 0, 0, 14 },
	LeftFoot = { -0.5, 1.35, 0, -54, 16 },
	RightFoot = { 0.45, -1.6, 0, 0, -4 },
}
local DeepLast = clip(30, {
	{ 0, LAST },
	{ 5, with(LAST, { Root = { -21, 56, 0, 0, -0.5, -1.12 } }), "Out" },
	{ 14, with(LAST, { Root = { -17, 52, 0, 0, -0.44, -1.0 } }), "InOut" },
	{ 30, READY, "InOut" },
}, { Contact = 0, Faces = { { 0, "Fierce" }, { 14, "Calm" } } })

------------------------------------------------------------------------------------------------
-- The King Goes First: a piece set down on the floor in front of him and let go
------------------------------------------------------------------------------------------------

local LIFTS_IT = with(READY, {
	Root = { 6, -14, 0, 0, -0.05, 0.1 },
	Waist = { 8, -10, 0 },
	RightHand = { 0.7, 4.9, -1.2, 1, 0, 0.2 },
	RightWrist = { -20, 0, 0 },
	LeftHand = { -0.4, 2.8, 0.85, -1, 0.1, 0.6 },
})
local SETS_IT = {
	Root = { -40, 20, 0, 0, -1.0, -0.2 },
	Waist = { -16, 10, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.3, 1.5, -2.25, 1, 0.2, 0.2 },
	LeftHand = { -0.7, 1.9, 0.6, -1, 0.2, 0.6 },
	RightWrist = { 10, 0, 0 },
	LeftWrist = { 0, 0, 10 },
	LeftFoot = { -0.5, 0.95, 0, -48, 14 },
	RightFoot = { 0.5, -1.0, 0, 0, -6 },
}
local SENDS = with(READY, {
	Root = { -4, 12, 0, 0, -0.14, -0.15 },
	RightHand = { 0.55, 3.7, -2.1, 1, 0, 0.2 },
	RightWrist = { 40, 0, 0 },
	LeftHand = { -0.4, 2.8, 0.85, -1, 0.1, 0.6 },
})
local function sendsKing(startup: number, frames: number)
	return clip(frames, {
		{ 0, READY },
		{ startup - 10, LIFTS_IT, "Out" },
		{ startup, SETS_IT, "In" },
		{ startup + 4, SETS_IT, "Linear" },
		{ startup + 14, SENDS, "InOut" },
		{ frames, READY, "InOut" },
	}, { Contact = startup, Face = "Calm" })
end
-- Where he was he sinks in; where he comes out his hands come apart, and there is room around him.
local SMALL = with(READY, {
	Root = { -22, 0, 0, 0, -1.0, 0 },
	Waist = { -20, 0, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { 0.3, 2.3, -0.9, -1, 0, 0.3 },
	RightHand = { -0.3, 2.5, -0.95, 1, 0, 0.3 },
})
local ROOM = {
	Root = { 4, 0, 0, 0, -0.35, 0 },
	Waist = { 8, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -2.15, 3.5, -0.6, -1, -0.2, 0.2 },
	RightHand = { 2.15, 3.5, -0.6, 1, -0.2, 0.2 },
	LeftWrist = { 70, 0, 0 },
	RightWrist = { 70, 0, 0 },
	LeftFoot = { -0.8, -0.3, 0, 0, 16 },
	RightFoot = { 0.8, 0.3, 0, -10, -20 },
}
local function there(startup: number, frames: number)
	return clip(frames, {
		{ 0, SMALL },
		{ startup - 4, SMALL, "Linear" },
		{ startup, ROOM, "In" },
		{
			startup + 5,
			with(
				ROOM,
				{ Root = { 6, 0, 0, 0, -0.3, 0 }, LeftHand = { -2.2, 3.8, -0.4 }, RightHand = { 2.2, 3.8, -0.4 } }
			),
			"Out",
		},
		{ frames, READY, "InOut" },
	}, { Contact = startup, Faces = { { 0, "Shut" }, { startup - 2, "Fierce" }, { startup + 8, "Calm" } } })
end

------------------------------------------------------------------------------------------------
-- Eyes Closed: heels together, hands behind his back, his face up to whatever comes. The answer is one step and one hand
------------------------------------------------------------------------------------------------

local SEES = with(READY, {
	Root = { 6, 0, 0, 0, 0, 0 },
	Waist = { 6, 0, 0 },
	Look = { 9, 0, 0 },
	LeftHand = { -0.16, 2.78, 0.92, -1, 0.1, 0.6 },
	RightHand = { 0.2, 2.62, 0.96, 1, 0.1, 0.6 },
	LeftWrist = { 0, 0, 20 },
	RightWrist = { 0, 0, -20 },
	LeftFoot = { -0.3, 0, 0, 0, 4 },
	RightFoot = { 0.3, 0, 0, 0, -4 },
})
local function eyesClosed(startup: number, active: number, frames: number)
	local over = startup + active
	return clip(frames, {
		{ 0, READY },
		{ startup, SEES, "Out" },
		{ over, SEES, "Linear" },
		-- Nobody came. He opens them again, and is a moment late.
		{ over + 8, with(SEES, { Root = { -6, 0, 0, 0, -0.08, 0 }, Look = { 0, 14, 6 } }), "Out" },
		{ frames, READY, "InOut" },
	}, { Faces = { { 0, "Calm" }, { startup - 5, "Shut" }, { over + 2, "Shock" }, { frames - 8, "Calm" } } })
end
local PASSES = {
	Root = { -14, -70, -6, 0, -0.45, -0.3 },
	Waist = { 0, -26, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 1.2, 3.4, 0.7, 1, 0, 0.5 },
	LeftHand = { 0.2, 3.3, -1.3, -1, -0.2, 0.2 },
	RightWrist = { 60, 0, 0 },
	LeftWrist = { 40, 0, 0 },
	LeftFoot = { -0.4, -1.2, 0, 0, 0 },
	RightFoot = { 0.4, 1.1, 0, -40, -20 },
}
local function answers(startup: number, frames: number)
	return clip(frames, {
		{ 0, with(SEES, { Root = { -4, -30, 0, 0, -0.25, 0 } }) },
		{ 4, PASSES, "Out" },
		{ startup, LAST, "In" },
		{ startup + 5, with(LAST, { Root = { -21, 56, 0, 0, -0.5, -1.12 } }), "Out" },
		{ frames, READY, "InOut" },
	}, { Contact = startup, Faces = { { 0, "Shut" }, { startup, "Fierce" }, { frames - 8, "Calm" } } })
end

------------------------------------------------------------------------------------------------
-- Three Moves Ahead: one, two, three, set in the air with two fingers
------------------------------------------------------------------------------------------------

local POINTS = with(READY, {
	Root = { -4, 14, 0, 0, -0.12, -0.1 },
	Waist = { 0, 14, 0 },
	LeftHand = { -0.4, 2.8, 0.85, -1, 0.1, 0.6 },
	RightHand = { -0.45, 5.0, -2.0, 1, -0.4, 0.2 },
	RightWrist = { 30, 0, 0 },
})
local function lights(frames: number)
	return clip(frames, {
		{ 0, READY },
		{ 6, POINTS, "Out" },
		{ 8, with(POINTS, { RightHand = { -0.4, 4.8, -2.2, 1, -0.4, 0.2 } }), "In" },
		{ 11, with(POINTS, { RightHand = { 0.35, 5.25, -2.1, 1, -0.4, 0.2 } }), "InOut" },
		{ 14, with(POINTS, { RightHand = { 1.1, 4.9, -2.25, 1, -0.4, 0.2 } }), "InOut" },
		{ 18, with(POINTS, { RightHand = { 1.1, 4.8, -2.3, 1, -0.4, 0.2 }, RightWrist = { 76, 0, 0 } }), "Out" },
		{ frames, READY, "InOut" },
	}, { Contact = 14, Face = "Calm" })
end

------------------------------------------------------------------------------------------------
-- The table that slammed: he gets up, a hand over his mouth, and has to walk away from it
------------------------------------------------------------------------------------------------

local MOUTH = with(READY, {
	Root = { 4, -8, 0, 0, 0, 0.1 },
	Waist = { 6, 4, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.12, 4.42, -0.95, 1, -0.7, 0.1 },
	RightWrist = { 60, 0, -60 },
	LeftHand = { -0.9, 2.5, -0.2, -1, 0, 0.5 },
	LeftWrist = { 0, 0, 0 },
})
-- Spin turns him round, feet and all.
local function away(pitch: number, turn: number)
	return with(MOUTH, { Root = { -4, 0, 0, 0, -0.06, 0.2 }, Look = { pitch, turn, 0 }, Spin = { 150 } })
end
local Disbelief = clip(110, {
	{ 0, READY },
	{ 8, with(READY, { Look = { 0, 0, 0 }, LeftHand = { -0.9, 3.0, -0.9 }, RightHand = { 0.9, 3.0, -0.9 } }), "Out" },
	{ 24, MOUTH, "InOut" },
	{ 44, with(MOUTH, { Look = { 0, -14, 0 } }), "InOut" },
	{ 62, away(-10, 0), "InOut" },
	{ 78, away(-4, -60), "InOut" },
	{ 92, away(-14, 0), "InOut" },
	{ 110, READY, "InOut" },
}, { Faces = { { 0, "Shock" }, { 64, "Shut" }, { 76, "Shock" }, { 96, "Calm" } } })

return {
	Last = LAST,
	Makes = {
		line = line,
		sits = sits,
		plays = plays,
		sendsKing = sendsKing,
		there = there,
		eyesClosed = eyesClosed,
		answers = answers,
		lights = lights,
	},
	Clips = {
		LongLine = line(16, 10, 42),
		FiveDeep = sits(110, 15),
		FiveBlows = plays(9, 4, 6, 61),
		DeepLast = DeepLast,
		KingGoes = sendsKing(18, 46),
		KingHere = there(7, 25),
		EyesClosed = eyesClosed(9, 42, 75),
		TheAnswer = answers(9, 28),
		ThreeAhead = lights(28),
		Disbelief = Disbelief,
	},
}
