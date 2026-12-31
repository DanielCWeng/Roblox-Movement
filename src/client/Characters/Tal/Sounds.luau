--!strict
--[[
	Tal's sounds: cloth, wood, one snap of the fingers, a music box that is a little too slow, and something large in the mud. Ids: as in
	Sound/Library, free sounds by Pro Sound Effects. Nobody has heard these mixes yet: change them by ear.
]]

local click, wood, bell = { 9119717523 }, { 9126267420 }, { 9113804436 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack = { 9125869797, 9125869504 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local crowd, cheer, riser = { 9120974515 }, { 9112766176 }, { 9113804573 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function world(layers: { any }): any
	return { Group = "World", Range = 300, PitchSpread = 0.04, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end
-- One sound at several pitches, one after the other. notes: half tones.
local function tune(ids: { number }, notes: { number }, seconds: number, pitch: number, volume: number): { any }
	local layers: { any } = {}
	for i, note in notes do
		table.insert(layers, { Ids = ids, Pitch = pitch * 2 ^ (note / 12), Volume = volume, Delay = (i - 1) * seconds })
	end
	return layers
end

local MINOR = { 0, 3, 5, 7, 10, 12, 15, 17, 19 } -- the forest has its own scale

return {
	Voice = { Ids = wood, Pitch = 0.92, Spread = 0.16 },
	-- Three in a bar and always a little ahead of itself, like somebody who is already laughing at the next line.
	Awakening = {
		Bpm = 156,
		Tracks = {
			{ Id = 9120871244, Volume = 0.6, Pitch = 1, Lines = { "x..x..x..x.xx..x", "x..x..x..xx.x.xx" } },
			{ Id = 9119717523, Volume = 0.22, Pitch = 1.5, Lines = { "x.xx.xx.xx.xx.xx" } },
			{ Id = 9126267420, Volume = 0.4, Pitch = 1.3, Lines = { "......x.......x.", "......x.....x.xx" } },
			{
				Id = 9119661508,
				Volume = 0.5,
				Pitch = 0.8,
				Notes = MINOR,
				Lines = { "1.....1..4......", "5.....5..4...3..", "1.....1..6......", "5..4..3..2......" },
			},
			{
				Id = 9113804436,
				Volume = 0.24,
				Pitch = 1,
				Notes = MINOR,
				Lines = { "1..3..5..6..5..3", "4..6..8..9..8...", "5..4..3..6..5..4", "9..8..6..5......" },
			},
		},
	},

	M1_1 = fight({
		{ Ids = click, Pitch = 1.9, Volume = 0.5, Delay = 0.14 },
		{ Ids = whoosh, Pitch = 2, Volume = 0.25, Delay = 0.1 },
	}),
	M1_2 = fight({
		{ Ids = whoosh, Pitch = 1.5, Volume = 0.42, Delay = 0.08 },
		{ Ids = crack, Pitch = 1.9, Volume = 0.2, Delay = 0.18 },
	}),
	M1_3 = fight({
		{ Ids = whoosh, Pitch = 1.2, Volume = 0.5, Delay = 0.1 },
		{ Ids = wood, Pitch = 1.1, Volume = 0.3, Delay = 0.19 },
	}),
	M1_4 = fight({
		{ Ids = whoosh, Pitch = 0.85, Volume = 0.75, Delay = 0.08 },
		{ Ids = crack, Pitch = 1.5, Volume = 0.4, Delay = 0.24 },
	}),
	Parry = fight({ { Ids = whoosh, Pitch = 1.1, Volume = 0.7 }, { Ids = bell, Pitch = 1.6, Volume = 0.4 } }, 140, 0),
	-- A foot on wood, and a small surprised squeak of it going down.
	AirJump = fight({
		{ Ids = wood, Pitch = 1.3, Volume = 0.6 },
		{ Ids = whoosh, Pitch = 1.2, Volume = 0.35 },
		{ Ids = click, Pitch = 2, Volume = 0.5, Delay = 0.16 },
		{ Ids = click, Pitch = 1.5, Volume = 0.35, Delay = 0.26 },
	}, 90),

	OffTheChain = fight(
		{ { Ids = click, Pitch = 1.4, Volume = 0.6 }, { Ids = bell, Pitch = 2, Volume = 0.2, Delay = 0.03 } },
		90,
		0
	),
	BackOnTheChain = fight(
		{ { Ids = click, Pitch = 1.1, Volume = 0.7 }, { Ids = bell, Pitch = 1.5, Volume = 0.25 } },
		100,
		0.03
	),
	Please = fight({ { Ids = whoosh, Pitch = 1.3, Volume = 0.5 }, { Ids = bell, Pitch = 1.2, Volume = 0.3 } }, 110),
	Unwrapped = fight(
		{ { Ids = crack, Pitch = 1.8, Volume = 0.35 }, { Ids = wood, Pitch = 1.2, Volume = 0.8, Delay = 0.05 } },
		130
	),
	Accepted = fight(tune(bell, { 0, 4, 7 }, 0.06, 1.2, 0.35), 120, 0),
	QueenLeaves = fight({
		{ Ids = whoosh, Pitch = 0.6 },
		{ Ids = low, Pitch = 1.1, Volume = 0.6 },
		{ Ids = bell, Pitch = 0.7, Volume = 0.5 },
	}, 170),
	QueenLands = fight(
		{ { Ids = drum, Pitch = 0.6 }, { Ids = wood, Pitch = 0.5 }, { Ids = crack, Pitch = 0.8, Volume = 0.5 } },
		170
	),

	RollsUpSleeves = fight(
		{ { Ids = whoosh, Pitch = 1.9, Volume = 0.2 }, { Ids = whoosh, Pitch = 2.1, Volume = 0.2, Delay = 0.12 } },
		80
	),
	Bubbles = fight(tune(drum, { 14, 17, 12, 19, 15, 21, 17 }, 0.075, 1, 0.34), 120, 0.06),
	Hippo = fight({
		{ Ids = low, Pitch = 0.42 },
		{ Ids = drum, Pitch = 0.45 },
		{ Ids = whoosh, Pitch = 0.5, Volume = 0.8 },
		{ Ids = wood, Pitch = 0.45, Volume = 0.8, Delay = 0.14 },
		{ Ids = wood, Pitch = 0.5, Volume = 0.4, Delay = 0.3 },
	}, 180),
	LittleHippo = fight({
		{ Ids = low, Pitch = 1.1, Volume = 0.7 },
		{ Ids = drum, Pitch = 0.9, Volume = 0.8 },
		{ Ids = wood, Pitch = 0.9, Volume = 0.7, Delay = 0.12 },
	}, 150),

	Swirl = fight(
		{ { Ids = whoosh, Pitch = 0.95, Volume = 0.6 }, { Ids = whoosh, Pitch = 1.3, Volume = 0.4, Delay = 0.09 } },
		110
	),
	Gone = fight({ { Ids = drum, Pitch = 1.5, Volume = 0.7 }, { Ids = crack, Pitch = 2, Volume = 0.25 } }, 120),
	Voila = fight({ { Ids = whoosh, Pitch = 0.8, Volume = 0.7 }, { Ids = bell, Pitch = 1.4, Volume = 0.35 } }, 130, 0),
	CapeBites = fight(
		{ { Ids = whoosh, Pitch = 0.6, Volume = 0.8 }, { Ids = drum, Pitch = 0.7 }, { Ids = crack, Volume = 0.4 } },
		150
	),

	EyesClosed = fight(
		{ { Ids = bell, Pitch = 0.5, Volume = 0.6 }, { Ids = riser, Pitch = 0.9, Volume = 0.35 } },
		160,
		0
	),
	EyesOpen = fight(
		{ { Ids = low, Pitch = 0.6 }, { Ids = bell, Pitch = 0.75 }, { Ids = crack, Pitch = 1.4, Volume = 0.3 } },
		180,
		0
	),
	Caught = fight(tune(bell, { 12, 11, 12, 11 }, 0.09, 0.8, 0.35), 120, 0),
	NiceGlasses = fight(
		{ { Ids = click, Pitch = 1.6 }, { Ids = bell, Pitch = 2, Volume = 0.3, Delay = 0.04 } },
		110,
		0
	),

	Snap = fight({ { Ids = click, Pitch = 0.8, Volume = 1 }, { Ids = crack, Pitch = 2, Volume = 0.3 } }, 150, 0),
	FliesHome = fight({ { Ids = whoosh, Pitch = 1.5, Volume = 0.45 } }, 120),
	BoardRises = fight(tune(wood, { 0, 2, 3, 5, 7, 8, 10, 12 }, 0.04, 0.7, 0.4), 170, 0),

	-- The forest.
	Owl = world({
		{ Ids = bell, Pitch = 0.42, Volume = 0.5 },
		{ Ids = bell, Pitch = 0.38, Volume = 0.6, Delay = 0.32 },
	}),
	Trunk = world({ { Ids = wood, Pitch = 0.4 }, { Ids = low, Pitch = 0.6, Volume = 0.5 } }),
	WrongSum = world(tune(bell, { 0, 4, 6 }, 0.12, 0.7, 0.4)),
	PathOpens = world({
		{ Ids = riser, Pitch = 1.3, Volume = 0.5 },
		{ Ids = bell, Pitch = 1.2, Volume = 0.6, Delay = 0.1 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.5, Delay = 0.22 },
	}),
	PathShuts = world({ { Ids = wood, Pitch = 0.5 }, { Ids = low, Pitch = 0.5, Volume = 0.6 } }),
	OutOfTheWood = world(tune(bell, { 0, 4, 7, 12 }, 0.09, 1, 0.5)),

	-- Scenes.
	SceneCloth = scene({ { Ids = whoosh, Pitch = 0.7, Volume = 0.7 } }),
	SceneSnap = scene({ { Ids = click, Pitch = 0.7, Volume = 1 }, { Ids = crack, Pitch = 2, Volume = 0.3 } }),
	SceneLaugh = scene(tune(wood, { 12, 10, 12, 9, 12, 10, 7 }, 0.12, 0.9, 0.5)),
	SceneTheme = scene(tune(bell, { 0, 3, 7, 5, 3, 2 }, 0.16, 0.8, 0.45)),
	SceneBlow = scene({
		{ Ids = drum, Pitch = 0.5 },
		{ Ids = crack, Pitch = 0.7 },
		{ Ids = low, Pitch = 0.5 },
		{ Ids = wood, Pitch = 0.4 },
	}),
	SceneBurns = scene({
		{ Ids = whoosh, Pitch = 0.45 },
		{ Ids = low, Pitch = 0.7, Volume = 0.8 },
		{ Ids = riser, Pitch = 1.2, Volume = 0.4 },
	}),
	SceneApplause = scene({ { Ids = crowd, Volume = 0.4 }, { Ids = cheer, Volume = 0.35, Delay = 0.2 } }),
	ScenePiece = scene({ { Ids = wood, Pitch = 1.1, Volume = 0.8 } }),
	SceneSwing = scene({ { Ids = swing, Pitch = 0.7 }, { Ids = whoosh, Pitch = 0.6, Volume = 0.7 } }),
}
