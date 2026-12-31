--!strict
--[[
	Fischer's sounds: dry and near. Leather on wood, two latches, a door, one bell for the queen, and a good deal of nothing.
	Ids: as in Sound/Library, free sounds by Pro Sound Effects. Nobody has heard these mixes yet: change them by ear.
]]

local wood, bell, click = { 9126267420 }, { 9113804436 }, { 9119717523 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack = { 9125869797, 9125869504 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local clang = { 9119072660, 9119072674, 9119747138 }
local crowd, cheer, breaks = { 9120974515 }, { 9112766176 }, { 9114221862 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end

local LATCH = { { Ids = click, Pitch = 0.8, Volume = 0.8 }, { Ids = clang, Pitch = 2.4, Volume = 0.14 } }

return {
	-- Few words, low, the same length each.
	Voice = { Ids = wood, Pitch = 0.95, Spread = 0.08 },
	-- A clock, a double bass on two notes, and a piano that plays only what is necessary. Quiet: he likes quiet.
	Awakening = {
		Bpm = 92,
		Tracks = {
			{ Id = 9119717523, Volume = 0.32, Pitch = 1.1, Lines = { "x...x...x...x...", "x...x...x...x.x." } },
			{ Id = 9126267420, Volume = 0.3, Pitch = 0.6, Lines = { "x.........x.....", "x.........x..x.." } },
			{
				Id = 9119661508,
				Volume = 0.5,
				Pitch = 0.9,
				Notes = { 0, 2, 3, 5, 7, 8, 10, 12 },
				Lines = { "1.....1...5.....", "1.....1...3.....", "6.....6...5.....", "4.....4...5..5.." },
			},
			{
				Id = 9113804436,
				Volume = 0.22,
				Pitch = 0.75,
				Notes = { 0, 2, 3, 5, 7, 8, 10, 12 },
				Lines = { "....5.......3...", "............2...", "....6.......5...", "....4...3...2..." },
			},
		},
	},

	-- A switch, one step, the switch again.
	AirJump = fight({
		{ Ids = click, Pitch = 0.75, Volume = 0.7 },
		{ Ids = wood, Pitch = 0.62, Volume = 0.55, Delay = 0.02 },
		{ Ids = click, Pitch = 0.62, Volume = 0.45, Delay = 0.15 },
	}, 80, 0.03),
	-- His shoes: heard from everywhere he could be.
	StepLeft = fight(
		{ { Ids = wood, Pitch = 0.62, Volume = 0.42 }, { Ids = click, Pitch = 0.6, Volume = 0.2 } },
		110,
		0.04
	),
	StepRight = fight(
		{ { Ids = wood, Pitch = 0.56, Volume = 0.42 }, { Ids = click, Pitch = 0.55, Volume = 0.2 } },
		110,
		0.04
	),

	-- The case.
	SwapPiece = fight({
		{ Ids = click, Pitch = 0.9, Volume = 0.8, Delay = 0.04 },
		{ Ids = clang, Pitch = 2.4, Volume = 0.12, Delay = 0.04 },
	}, 60),
	Latch = fight(LATCH, 60, 0),
	CaseCatches = fight({
		{ Ids = whoosh, Pitch = 1.5, Volume = 0.4 },
		{ Ids = wood, Pitch = 0.7, Volume = 0.8, Delay = 0.14 },
		{ Ids = click, Pitch = 0.8, Volume = 0.9, Delay = 0.18 },
	}),
	CaseBlocks = fight({ { Ids = wood, Pitch = 0.5, Volume = 0.6 }, { Ids = drum, Pitch = 1.7, Volume = 0.3 } }),
	CaseDown = fight({ { Ids = wood, Pitch = 0.6, Volume = 0.6 }, { Ids = click, Pitch = 0.7, Volume = 0.4 } }, 60),
	Watch = fight({
		{ Ids = click, Pitch = 1.9, Volume = 0.35 },
		{ Ids = click, Pitch = 1.9, Volume = 0.35, Delay = 0.25 },
		{ Ids = click, Pitch = 1.9, Volume = 0.35, Delay = 0.5 },
	}, 70, 0),

	-- With the Bishop.
	BestByTest = fight({
		{ Ids = swing, Pitch = 1.7, Volume = 0.3, Delay = 0.08 },
		{ Ids = whoosh, Pitch = 1.8, Volume = 0.6, Delay = 0.2 },
	}),
	BestByTestHit = fight({
		{ Ids = crack, Pitch = 1.25, Volume = 0.9 },
		{ Ids = click, Pitch = 0.6, Volume = 0.9 },
		{ Ids = clang, Pitch = 2, Volume = 0.2 },
	}),
	LongDiagonal = fight({ { Ids = swing, Pitch = 0.6, Volume = 0.45, Delay = 0.08 } }),
	DiagonalCuts = fight(
		{ { Ids = whoosh, Pitch = 1.6, Volume = 0.7 }, { Ids = clang, Pitch = 2.2, Volume = 0.18 } },
		120
	),

	-- The Poisoned Pawn: a small thing is put down, and then something shuts.
	PawnStands = fight({ { Ids = wood, Pitch = 1.5, Volume = 0.6 } }, 90, 0),
	PoisonedPawn = fight({
		{ Ids = swing, Pitch = 0.5, Volume = 0.5, Delay = 0.06 },
		{ Ids = whoosh, Pitch = 1.1, Volume = 0.9, Delay = 0.35 },
		{ Ids = clang, Pitch = 1.7, Volume = 0.16, Delay = 0.37 },
	}, 120),
	PoisonedPawnHit = fight({
		{ Ids = crack, Pitch = 1 },
		{ Ids = wood, Pitch = 0.5 },
		{ Ids = drum, Pitch = 1.2, Volume = 0.6 },
		{ Ids = clang, Pitch = 1.8, Volume = 0.2 },
	}, 150),
	PawnCloses = fight(
		{ { Ids = wood, Pitch = 0.62, Volume = 0.9 }, { Ids = drum, Pitch = 1.6, Volume = 0.3 } },
		100,
		0
	),
	BladeSticks = fight(
		{ { Ids = clang, Pitch = 1.4, Volume = 0.16 }, { Ids = wood, Pitch = 0.9, Volume = 0.45 } },
		70
	),
	BladeLoose = fight({ { Ids = clang, Pitch = 2, Volume = 0.24 }, { Ids = whoosh, Pitch = 1.5, Volume = 0.5 } }, 80),
	-- The slate.
	ChalkCounts = fight({
		{ Ids = click, Pitch = 2.1, Volume = 0.35 },
		{ Ids = click, Pitch = 2.1, Volume = 0.35, Delay = 0.05 },
		{ Ids = click, Pitch = 2.2, Volume = 0.35, Delay = 0.1 },
		{ Ids = click, Pitch = 2.2, Volume = 0.35, Delay = 0.15 },
		{ Ids = wood, Pitch = 1.9, Volume = 0.35, Delay = 0.21 },
	}, 70, 0),
	ChalkWiped = fight({ { Ids = swing, Pitch = 1.4, Volume = 0.4 } }, 60),

	-- With the Rook.
	BackRank = fight({
		{ Ids = swing, Pitch = 0.5, Volume = 0.5, Delay = 0.1 },
		{ Ids = drum, Volume = 0.6, Delay = 0.24 },
	}),
	Boards = fight({ { Ids = wood, Pitch = 0.8, Volume = 0.55 } }, 100, 0.15),
	WallKnock = fight({ { Ids = wood, Pitch = 0.4 }, { Ids = drum, Pitch = 0.8 }, { Ids = crack, Volume = 0.7 } }, 180),
	CrushTheMind = fight({
		{ Ids = swing, Pitch = 0.6, Volume = 0.5, Delay = 0.08 },
		{ Ids = whoosh, Pitch = 0.7, Volume = 0.8, Delay = 0.34 },
	}),
	CrushTheMindHit = fight({ { Ids = wood, Pitch = 0.48 }, { Ids = drum }, { Ids = crack, Volume = 0.6 } }, 130),
	Splinters = fight({ { Ids = breaks, Pitch = 1.1, Volume = 0.8 }, { Ids = crack, Pitch = 1.3, Volume = 0.5 } }),

	-- The queen: one note, whenever she arrives.
	TheQueen = fight({ { Ids = whoosh, Pitch = 1, Volume = 0.7, Delay = 0.26 } }),
	QueenBell = fight(
		{ { Ids = bell, Pitch = 0.75, Volume = 0.8 }, { Ids = wood, Pitch = 0.7, Volume = 0.7 } },
		160,
		0
	),
	AfterTheQueen = fight({ { Ids = whoosh, Pitch = 1.3, Volume = 0.5, Delay = 0.1 } }),
	Tick = fight({ { Ids = click, Pitch = 1.5, Volume = 0.6 } }, 90, 0),

	-- The back room.
	DoorOpens = fight({ { Ids = click, Pitch = 0.65, Volume = 0.9 }, { Ids = swing, Pitch = 0.4, Volume = 0.3 } }),
	DoorShuts = fight({
		{ Ids = wood, Pitch = 0.42, Volume = 0.9 },
		{ Ids = click, Pitch = 0.6, Volume = 0.7, Delay = 0.03 },
	}),
	CorridorHum = fight({ { Ids = low, Pitch = 0.6, Volume = 0.35 } }, 60, 0),
	Knock = fight({
		{ Ids = wood, Pitch = 0.9, Volume = 1 },
		{ Ids = wood, Pitch = 0.9, Volume = 1, Delay = 0.09 },
	}, 130, 0),
	DoorFalls = fight({ { Ids = wood, Pitch = 0.36, Volume = 0.8 }, { Ids = drum, Pitch = 1.1, Volume = 0.4 } }),

	-- Six-Nil.
	BestAndBest = fight({ { Ids = whoosh, Pitch = 1.8, Volume = 0.6, Delay = 0.14 } }),
	BestAgain = fight({ { Ids = whoosh, Pitch = 1.9, Volume = 0.6, Delay = 0.13 } }),
	BestLast = fight({ { Ids = whoosh, Pitch = 2.1, Volume = 0.7, Delay = 0.14 } }),
	LineCloses = fight(
		{ { Ids = click, Pitch = 0.9, Volume = 0.7 }, { Ids = bell, Pitch = 1.5, Volume = 0.14 } },
		90,
		0
	),
	Drags = fight({ { Ids = low, Pitch = 1.5, Volume = 0.6 }, { Ids = clang, Pitch = 0.5, Volume = 0.25 } }),
	FortressBreaker = fight({ { Ids = whoosh, Pitch = 0.55, Volume = 0.9, Delay = 0.34 } }),
	FortressBreakerHit = fight({
		{ Ids = drum, Pitch = 0.7 },
		{ Ids = breaks, Pitch = 0.7 },
		{ Ids = wood, Pitch = 0.4 },
		{ Ids = crack, Volume = 0.7 },
	}, 180),
	Windmill = fight({ { Ids = whoosh, Pitch = 0.8, Volume = 0.6, Delay = 0.3 } }),
	ClockSlap = fight({ { Ids = click, Pitch = 1, Volume = 0.9 }, { Ids = swing, Pitch = 1.2, Volume = 0.4 } }, 110, 0),
	QueenCaught = fight(
		{ { Ids = wood, Pitch = 1.3, Volume = 0.8 }, { Ids = bell, Pitch = 1.1, Volume = 0.25 } },
		90,
		0
	),
	Shutter = fight({ { Ids = click, Pitch = 1.3, Volume = 0.8 }, { Ids = swing, Pitch = 1.6, Volume = 0.3 } }, 80),
	LampOff = {
		Group = "World",
		Range = 120,
		PitchSpread = 0.12,
		Layers = { { Ids = click, Pitch = 0.6, Volume = 0.8 } },
	},
	LampsBack = fight({ { Ids = click, Pitch = 0.75, Volume = 0.9 }, { Ids = low, Pitch = 1.6, Volume = 0.25 } }, 120),
	ChairTouched = fight({ { Ids = swing, Pitch = 0.5, Volume = 0.5 }, { Ids = wood, Pitch = 0.6, Volume = 0.5 } }, 60),

	-- Under the Blackboard.
	BoardOpens = fight(
		{ { Ids = whoosh, Pitch = 1.2, Volume = 0.35 }, { Ids = wood, Pitch = 0.6, Volume = 0.4, Delay = 0.2 } },
		60,
		0
	),
	SlidesDown = fight({ { Ids = swing, Pitch = 0.45, Volume = 0.4 } }, 40),
	SitsDown = fight({ { Ids = wood, Pitch = 0.5, Volume = 0.45 }, { Ids = drum, Pitch = 1.8, Volume = 0.2 } }, 50),

	-- Win and emotes.
	Glass = fight({ { Ids = bell, Pitch = 2.4, Volume = 0.25 }, { Ids = wood, Pitch = 1.6, Volume = 0.5 } }, 50),
	ChairTurns = fight({ { Ids = swing, Pitch = 0.4, Volume = 0.35 } }, 50),
	CameraMoves = fight({ { Ids = wood, Pitch = 0.7, Volume = 0.5 }, { Ids = low, Pitch = 1.6, Volume = 0.3 } }, 50),

	-- His scenes.
	SceneStep = scene({ { Ids = wood, Pitch = 0.6, Volume = 0.6 }, { Ids = click, Pitch = 0.6, Volume = 0.3 } }),
	SceneLamp = scene({ { Ids = click, Pitch = 0.5 }, { Ids = wood, Pitch = 0.5, Volume = 0.5 } }),
	SceneLampsBack = scene({ { Ids = click, Pitch = 0.75 }, { Ids = low, Pitch = 1.6, Volume = 0.4 } }),
	SceneTick = scene({ { Ids = click, Pitch = 1.6, Volume = 0.45 } }),
	SceneCreak = scene({ { Ids = swing, Pitch = 0.36, Volume = 0.4 }, { Ids = low, Pitch = 2, Volume = 0.2 } }),
	SceneFlag = scene({ { Ids = click, Pitch = 0.7 }, { Ids = wood, Pitch = 0.8, Volume = 0.6 } }),
	SceneOneCrack = scene({
		{ Ids = crack, Pitch = 0.9 },
		{ Ids = wood, Pitch = 0.4 },
		{ Ids = drum, Pitch = 1.2, Volume = 0.6 },
	}),
	SceneFalls = scene({ { Ids = drum, Pitch = 1.3, Volume = 0.5 }, { Ids = wood, Pitch = 0.5, Volume = 0.4 } }),
	SceneRoom = scene({ { Ids = low, Pitch = 0.6, Volume = 0.4 } }),
	ScenePress = scene({ { Ids = crowd, Pitch = 0.9, Volume = 0.5 } }),
	SceneShutter = scene({ { Ids = click, Pitch = 1.5, Volume = 0.7 }, { Ids = swing, Pitch = 2, Volume = 0.2 } }),
	ScenePop = scene({ { Ids = click, Pitch = 0.6 }, { Ids = drum, Pitch = 2, Volume = 0.3 } }),
	SceneCloth = scene({ { Ids = whoosh, Pitch = 1.1, Volume = 0.35 } }),
	SceneKnock = scene({ { Ids = wood, Pitch = 0.75, Volume = 0.9 } }),
	SceneLatch = scene({ { Ids = click, Pitch = 0.65 }, { Ids = clang, Pitch = 2.4, Volume = 0.2 } }),
	SceneHum = scene({ { Ids = low, Pitch = 0.55, Volume = 0.5 } }),
	SceneShut = scene({ { Ids = wood, Pitch = 0.42 }, { Ids = drum, Pitch = 1, Volume = 0.6 } }),
	SceneMuffled = scene({ { Ids = drum, Pitch = 0.5, Volume = 0.35 }, { Ids = low, Pitch = 0.8, Volume = 0.35 } }),
	SceneStop = scene({ { Ids = swing, Pitch = 0.5, Volume = 0.7 }, { Ids = click, Pitch = 0.6 } }),
	SceneAir = scene({ { Ids = whoosh, Pitch = 0.6, Volume = 0.8 } }),
	SceneQueen = scene({
		{ Ids = bell, Pitch = 0.5, Volume = 0.7 },
		{ Ids = wood, Pitch = 0.45 },
		{ Ids = crack, Volume = 0.6 },
	}),
	SceneClap = scene({ { Ids = wood, Pitch = 1.5, Volume = 0.35 } }),
	SceneHall = scene({ { Ids = cheer, Pitch = 0.95, Volume = 0.9 } }),
}
