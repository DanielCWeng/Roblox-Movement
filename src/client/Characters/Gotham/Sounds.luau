--!strict
--[[
	Gotham's sounds: wood that is too heavy, small soft pops for his viewers, a bell for the rook.
	Ids: as in Sound/Library, free sounds by Pro Sound Effects. Nobody has heard these mixes yet: change them by ear.
]]

local wood, bell, click = { 9126267420 }, { 9113804436 }, { 9119717523 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack = { 9125869797, 9125869504 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local clang = { 9119072660, 9119072674, 9119747138 }
local crowd, cheer = { 9120974515 }, { 9112766176 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end

return {
	-- The knocks under his words: quick and light, he talks fast.
	Voice = { Ids = wood, Pitch = 1.75, Spread = 0.32 },
	-- Four chords on a toy piano, claps, and a drum that has had too much coffee.
	Awakening = {
		Bpm = 128,
		Tracks = {
			{ Id = 9120871244, Volume = 0.5, Pitch = 1.4, Lines = { "x...x...x...x...", "x...x...x...x.x." } },
			{ Id = 9126267420, Volume = 0.35, Pitch = 1.5, Lines = { "....x.......x...", "....x.......x..x" } },
			{ Id = 9119717523, Volume = 0.2, Pitch = 1.8, Lines = { "..x...x...x...x." } },
			{
				Id = 9119661508,
				Volume = 0.4,
				Pitch = 1.5,
				Notes = { 0, 2, 4, 5, 7, 9, 11, 12, 14 },
				Lines = { "1..1..1.1..1..1.", "6..6..6.6..6..6.", "4..4..4.4..4..4.", "5..5..5.5..5..5." },
			},
			{
				Id = 9113804436,
				Volume = 0.2,
				Pitch = 1.5,
				Notes = { 0, 2, 4, 5, 7, 9, 11, 12, 14 },
				Lines = { "5...8.7.5...3...", "6...8.6.5...3...", "4...6.8.6...4...", "5...7.9.7...5..." },
			},
		},
	},

	AirJump = fight({
		{ Ids = wood, Pitch = 0.85, Volume = 0.7 },
		{ Ids = whoosh, Pitch = 1.4, Volume = 0.4 },
	}, 90),
	-- Six knocks and the seventh: a woodpecker with a degree.
	KnightFork = fight({
		{ Ids = whoosh, Volume = 0.5, Pitch = 1.3 },
		{ Ids = wood, Pitch = 1.3, Volume = 0.6, Delay = 0.23 },
		{ Ids = wood, Pitch = 1.15, Volume = 0.55, Delay = 0.32 },
		{ Ids = wood, Pitch = 1.35, Volume = 0.55, Delay = 0.38 },
		{ Ids = wood, Pitch = 1.2, Volume = 0.6, Delay = 0.45 },
		{ Ids = wood, Pitch = 1.4, Volume = 0.6, Delay = 0.52 },
		{ Ids = wood, Pitch = 1.25, Volume = 0.65, Delay = 0.58 },
		{ Ids = wood, Pitch = 0.85, Volume = 0.9, Delay = 0.72 },
	}, nil, 0.02),
	ForkStomp = fight({ { Ids = whoosh, Volume = 0.6, Pitch = 0.9 } }),
	Stomp = fight({ { Ids = drum, Volume = 0.8, Pitch = 1.1 }, { Ids = crack, Volume = 0.6 } }, 130),
	TheRook = fight({
		{ Ids = wood, Pitch = 1.6, Volume = 0.3 },
		{ Ids = wood, Pitch = 1.8, Volume = 0.35, Delay = 0.05 },
		{ Ids = wood, Pitch = 2, Volume = 0.4, Delay = 0.09 },
		{ Ids = wood, Pitch = 1, Volume = 0.7, Delay = 0.16 },
	}, 120, 0.02),
	RookLands = fight({ { Ids = wood, Pitch = 0.6 }, { Ids = drum, Volume = 0.6, Pitch = 1.2 } }, 130),
	RookBell = fight({ { Ids = bell, Pitch = 0.45, Volume = 0.8 }, { Ids = crack, Volume = 0.7 } }, 180, 0.01),
	RookThrow = fight({ { Ids = whoosh, Pitch = 0.6, Volume = 0.9 } }),
	RookTurns = fight({ { Ids = swing, Pitch = 0.6, Volume = 0.5 } }),
	RookBreaks = fight({ { Ids = wood, Pitch = 0.75 }, { Ids = { 9114221862 }, Volume = 0.6 } }),
	EnPassant = fight({ { Ids = whoosh, Pitch = 1.2, Volume = 0.6, Delay = 0.36 } }),
	PawnPasses = fight({ { Ids = whoosh, Pitch = 0.8, Volume = 0.8 }, { Ids = wood, Pitch = 0.6, Delay = 0.13 } }, 110),
	Stunner = fight({ { Ids = whoosh, Pitch = 1.6, Volume = 0.6 } }),
	Glint = fight({ { Ids = bell, Pitch = 2.6, Volume = 0.35 }, { Ids = click, Pitch = 1.8, Volume = 0.4 } }, 60, 0),
	StunnerChord = fight({
		{ Ids = bell, Pitch = 1, Volume = 0.6 },
		{ Ids = bell, Pitch = 1.26, Volume = 0.5 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.5 },
	}, 140, 0),
	CounterGambit = fight({ { Ids = swing, Pitch = 0.7, Volume = 0.4 }, { Ids = click, Volume = 0.5 } }),
	GambitAccepted = fight({ { Ids = whoosh, Pitch = 0.9, Volume = 0.8 } }),
	TakebackUndo = fight({
		{ Ids = swing, Pitch = 2.2, Volume = 0.5 },
		{ Ids = swing, Pitch = 2.7, Volume = 0.4, Delay = 0.05 },
		{ Ids = click, Pitch = 2, Volume = 0.6, Delay = 0.1 },
	}),
	SeenItBefore = fight({ { Ids = click, Pitch = 1.2 }, { Ids = bell, Pitch = 1.8, Volume = 0.25, Delay = 0.08 } }),

	ChatStorm = fight({ { Ids = crowd, Volume = 0.7 }, { Ids = whoosh, Pitch = 0.6, Volume = 0.6, Delay = 0.2 } }, 140),
	ChatPop = fight({ { Ids = click, Pitch = 2.2, Volume = 0.35 } }, 70, 0.3),
	ChatStormLast = fight({ { Ids = cheer, Volume = 0.4 }, { Ids = drum, Volume = 0.6 } }, 140),
	DoubleRook = fight({ { Ids = wood, Pitch = 1 }, { Ids = wood, Pitch = 0.9, Delay = 0.06 } }, 120),
	RookWhistle = fight({ { Ids = whoosh, Pitch = 0.45, Volume = 0.8 } }, 160, 0),
	RookFalls = fight({
		{ Ids = drum, Pitch = 0.8 },
		{ Ids = wood, Pitch = 0.5 },
		{ Ids = crack, Volume = 0.8 },
	}, 220),
	DiscoveredAttack = fight(
		{ { Ids = wood, Pitch = 0.7, Volume = 0.7 }, { Ids = low, Volume = 0.4, Delay = 0.1 } },
		140
	),
	DiscoveredAttackShot = fight(
		{ { Ids = whoosh, Pitch = 0.5 }, { Ids = drum, Volume = 0.8 }, { Ids = crack, Volume = 0.5 } },
		220
	),
	ThePin = fight({
		{ Ids = swing, Pitch = 0.8, Volume = 0.7, Delay = 0.1 },
		{ Ids = whoosh, Pitch = 0.75, Volume = 0.9, Delay = 0.28 },
	}, 110),
	PinRings = fight({ { Ids = clang, Pitch = 0.7 }, { Ids = clang, Pitch = 1.4, Volume = 0.4, Delay = 0.05 } }, 140),

	-- Emotes.
	Sigh = fight({ { Ids = whoosh, Pitch = 0.4, Volume = 0.35 } }, 40),
	Squeak = fight({ { Ids = swing, Pitch = 2.6, Volume = 0.3 } }, 40),
	Snap = fight({ { Ids = click, Pitch = 1 }, { Ids = wood, Pitch = 1.4, Volume = 0.5 } }, 60),
	SignTap = fight({ { Ids = wood, Pitch = 1.5, Volume = 0.7 } }, 60),

	-- His domain.
	RatingFalls = {
		Group = "Fight",
		PitchSpread = 0.02,
		Layers = { { Ids = click, Pitch = 0.9 }, { Ids = bell, Pitch = 0.7, Volume = 0.25, Delay = 0.05 } },
	},
	RatingClimbs = {
		Group = "Fight",
		PitchSpread = 0.02,
		Layers = { { Ids = bell, Pitch = 1.3, Volume = 0.3 }, { Ids = bell, Pitch = 1.7, Volume = 0.3, Delay = 0.08 } },
	},
	CrowdGasp = {
		Group = "World",
		Range = 300,
		Layers = { { Ids = crowd, Pitch = 1.4, Volume = 1 }, { Ids = low, Pitch = 1, Volume = 0.7 } },
	},
	LidShuts = {
		Group = "World",
		Range = 220,
		Layers = { { Ids = wood, Pitch = 0.45, Volume = 1 }, { Ids = drum, Pitch = 1, Volume = 0.7 } },
	},

	-- His scenes.
	SceneCrowd = scene({ { Ids = crowd, Volume = 0.35 } }),
	SceneClack = scene({ { Ids = wood, Pitch = 1, Volume = 0.7 } }),
	SceneClackDeep = scene({ { Ids = wood, Pitch = 0.42 }, { Ids = drum, Volume = 0.8, Pitch = 0.8 } }),
	SceneHum = scene({
		{ Ids = low, Volume = 0.5, Pitch = 1.2 },
		{ Ids = bell, Pitch = 0.5, Volume = 0.4 },
		{ Ids = bell, Pitch = 0.63, Volume = 0.35 },
		{ Ids = bell, Pitch = 0.75, Volume = 0.35 },
	}),
	SceneStudio = scene({
		{ Ids = cheer, Volume = 0.8 },
		{ Ids = whoosh, Pitch = 0.5, Volume = 0.6 },
		{ Ids = drum, Delay = 0.1 },
	}),
	SceneNumber = scene({ { Ids = wood, Pitch = 0.55 }, { Ids = drum }, { Ids = click, Volume = 0.8 } }),
	SceneTrombone = scene({
		{ Ids = low, Pitch = 2.4, Volume = 0.6 },
		{ Ids = low, Pitch = 2.27, Volume = 0.6, Delay = 0.16 },
		{ Ids = low, Pitch = 2.14, Volume = 0.6, Delay = 0.32 },
	}),
	ScenePop = scene({ { Ids = click, Pitch = 1.7, Volume = 0.6 } }),
	SceneRoar = scene({ { Ids = crowd, Volume = 0.8, Pitch = 1.1 }, { Ids = whoosh, Pitch = 0.4, Volume = 0.8 } }),
	SceneCheer = scene({ { Ids = cheer }, { Ids = drum }, { Ids = bell, Pitch = 1, Volume = 0.4 } }),
	SceneStop = scene({ { Ids = swing, Pitch = 0.5 }, { Ids = click, Pitch = 0.6 } }),
	SceneRattle = scene({
		{ Ids = click, Pitch = 1.6, Volume = 0.5 },
		{ Ids = click, Pitch = 1.5, Volume = 0.5, Delay = 0.07 },
		{ Ids = click, Pitch = 1.4, Volume = 0.5, Delay = 0.14 },
		{ Ids = click, Pitch = 1.3, Volume = 0.55, Delay = 0.21 },
		{ Ids = click, Pitch = 1.2, Volume = 0.55, Delay = 0.28 },
		{ Ids = click, Pitch = 1.1, Volume = 0.6, Delay = 0.35 },
	}),
	SceneFalling = scene({ { Ids = whoosh, Pitch = 0.35 }, { Ids = low, Volume = 0.6 } }),
	SceneHouse = scene({ { Ids = wood, Pitch = 0.32 }, { Ids = drum, Pitch = 0.6 }, { Ids = low, Pitch = 0.6 } }),
	SceneLaugh = scene({ { Ids = cheer, Volume = 0.6, Pitch = 1.1 } }),
	SceneBreaks = scene({ { Ids = { 9114221862 } }, { Ids = crack } }),
}
