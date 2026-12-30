--!strict
--[[
	Wild Card's sounds: a small show band, bells that go up, wood that claps, photographers, and one well-placed silence.
	Ids: as in Sound/Library, free sounds by Pro Sound Effects. Nobody has heard these mixes yet: change them by ear.
]]

local wood, bell, click = { 9126267420 }, { 9113804436 }, { 9119717523 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack = { 9125869797, 9125869504 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local clang = { 9119072660, 9119072674, 9119747138 }
local crowd, cheer = { 9120974515 }, { 9112766176 }
local breaks, glass = { 9114221862 }, { 9114591515 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function world(layers: { any }, range: number?): any
	return { Group = "World", Range = range or 260, PitchSpread = 0.02, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end
-- So many of the same, each a little later and at another pitch.
local function row(ids: { number }, count: number, step: number, from: number, to: number, volume: number): { any }
	local layers = {}
	for i = 0, count - 1 do
		local share = if count > 1 then i / (count - 1) else 0
		table.insert(layers, { Ids = ids, Pitch = from + (to - from) * share, Volume = volume, Delay = i * step })
	end
	return layers
end

return {
	-- The knocks under his words: few, and in no hurry.
	Voice = { Ids = wood, Pitch = 1.15, Spread = 0.1 },
	-- A walking bass, claps on two and four, and brass that answers itself.
	Awakening = {
		Bpm = 116,
		Swing = 0.3,
		Tracks = {
			{ Id = 9120871244, Volume = 0.55, Pitch = 1.1, Lines = { "x.....x.x.......", "x.....x.x.....x." } },
			{ Id = 9126267420, Volume = 0.45, Pitch = 1.25, Lines = { "....x.......x...", "....x.......x.x." } },
			{ Id = 9119717523, Volume = 0.22, Pitch = 1.6, Lines = { "x..xx..xx..xx..x" } },
			{
				Id = 9119661508,
				Volume = 0.45,
				Pitch = 1,
				Notes = { 0, 2, 3, 5, 7, 9, 10, 12, 14, 15 },
				Lines = { "1...3...4...5...", "7...5...4...3...", "4...6...7...8...", "5...4...3...2..." },
			},
			{
				Id = 9113804436,
				Volume = 0.22,
				Pitch = 1.25,
				Notes = { 0, 2, 3, 5, 7, 9, 10, 12, 14, 15 },
				Lines = { "8..8.7.8........", "....5..7.8......", "8..8.9.8........", "....8..7.5......" },
			},
		},
	},

	FlickedPawn = fight({
		{ Ids = click, Pitch = 1.3, Volume = 0.5 },
		{ Ids = whoosh, Pitch = 1.7, Volume = 0.5, Delay = 0.23 },
	}),
	PawnBounces = fight(
		{ { Ids = bell, Pitch = 1.5, Volume = 0.6 }, { Ids = wood, Pitch = 1.9, Volume = 0.5 } },
		120,
		0.01
	),
	PawnSpins = fight(row(click, 8, 0.09, 2.2, 1.2, 0.25), 50),
	PawnFlies = fight({ { Ids = whoosh, Pitch = 1.8, Volume = 0.45 }, { Ids = click, Pitch = 1.6, Volume = 0.5 } }),
	FoldingBoards = fight({
		{ Ids = swing, Pitch = 0.8, Volume = 0.5 },
		{ Ids = crack, Pitch = 1.3, Volume = 0.5, Delay = 0.33 },
	}),
	BoardsRise = fight(
		{ { Ids = wood, Pitch = 0.7, Volume = 0.6 }, { Ids = whoosh, Pitch = 0.6, Volume = 0.5, Delay = 0.05 } },
		120
	),
	BoardsClap = fight({
		{ Ids = wood, Pitch = 0.55 },
		{ Ids = crack, Volume = 0.9 },
		{ Ids = drum, Pitch = 1.3, Volume = 0.6 },
	}, 170, 0.02),
	BoardsKnock = fight({ { Ids = wood, Pitch = 0.9, Volume = 0.8 } }),
	BoardsBounce = fight({ { Ids = wood, Pitch = 1.4 }, { Ids = bell, Pitch = 0.8, Volume = 0.4 } }, 120),
	BoardsBreak = fight(
		{ { Ids = breaks, Volume = 0.8 }, { Ids = wood, Pitch = 0.6 }, { Ids = bell, Pitch = 1.2, Volume = 0.3 } },
		150
	),
	OneFinger = fight({ { Ids = bell, Pitch = 2.4, Volume = 0.35 } }, 70, 0),
	Boop = fight({ { Ids = click, Pitch = 2.4, Volume = 0.6 }, { Ids = bell, Pitch = 3, Volume = 0.15 } }, 60, 0),
	Speaks = fight({
		{ Ids = drum, Pitch = 0.9 },
		{ Ids = crack, Volume = 0.8 },
		{ Ids = bell, Pitch = 1, Volume = 0.5 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.4, Delay = 0.04 },
	}, 160, 0),
	MicDrop = fight({ { Ids = whoosh, Pitch = 0.9, Volume = 0.6, Delay = 0.12 } }),
	-- The thud, and a howl from the speakers that somebody turns off.
	MicLands = fight({
		{ Ids = drum, Pitch = 1.1 },
		{ Ids = clang, Pitch = 0.8, Volume = 0.4 },
		{ Ids = glass, Pitch = 2.2, Volume = 0.25, Delay = 0.12 },
		{ Ids = clang, Pitch = 1.3, Volume = 0.25, Delay = 0.24 },
		{ Ids = clang, Pitch = 1.5, Volume = 0.15, Delay = 0.5 },
	}, 140),
	GrandEntrance = fight({
		{ Ids = click, Pitch = 0.8, Volume = 0.6, Delay = 0.08 },
		{ Ids = whoosh, Pitch = 0.9, Delay = 0.23 },
	}),
	TaDa = fight(
		{ { Ids = bell, Pitch = 1, Volume = 0.35 }, { Ids = bell, Pitch = 1.5, Volume = 0.4, Delay = 0.11 } },
		90,
		0
	),
	NoComment = fight({
		{ Ids = swing, Pitch = 1.3, Volume = 0.4 },
		{ Ids = wood, Pitch = 1.5, Volume = 0.4, Delay = 0.05 },
	}),
	Shutter = fight(
		{ { Ids = click, Pitch = 1.9, Volume = 0.4 }, { Ids = click, Pitch = 1.4, Volume = 0.35, Delay = 0.05 } },
		60,
		0.12
	),
	Refused = fight({ { Ids = bell, Pitch = 0.7, Volume = 0.6 }, { Ids = wood, Pitch = 1, Volume = 0.8 } }, 120),
	NextQuestion = fight({
		{ Ids = swing, Pitch = 0.7, Volume = 0.7 },
		{ Ids = wood, Pitch = 0.8, Volume = 0.7, Delay = 0.1 },
	}),
	CardFlips = fight(row(click, 6, 0.06, 2, 1.2, 0.4), 60),
	BulbBreaks = fight({ { Ids = glass, Pitch = 1.6, Volume = 0.45 }, { Ids = click, Volume = 0.4 } }, 90, 0.1),

	RapidPawns = fight({ { Ids = swing, Pitch = 1.3, Volume = 0.5 } }),
	CurtainCall = fight({
		{ Ids = swing, Pitch = 0.6, Volume = 0.6, Delay = 0.28 },
		{ Ids = bell, Pitch = 0.8, Volume = 0.3, Delay = 0.33 },
	}),
	CurtainBow = fight({
		{ Ids = drum, Pitch = 0.9 },
		{ Ids = wood, Pitch = 0.5 },
		{ Ids = cheer, Volume = 0.45 },
		{ Ids = whoosh, Pitch = 0.7, Volume = 0.7 },
	}, 170),
	Louder = fight({ { Ids = click, Pitch = 0.6, Volume = 0.7 } }),
	SpeakersRise = fight(
		{ { Ids = low, Pitch = 1.6, Volume = 0.4 }, { Ids = wood, Pitch = 0.6, Volume = 0.6, Delay = 0.22 } },
		100
	),
	Bass = fight(
		{ { Ids = low, Pitch = 0.6, Volume = 1 }, { Ids = drum, Pitch = 0.6 }, { Ids = crack, Volume = 0.7 } },
		220,
		0
	),
	Rollercoaster = fight({ { Ids = swing, Pitch = 0.7, Volume = 0.6 } }),
	BarShuts = fight({ { Ids = clang, Pitch = 0.7, Volume = 0.6, Delay = 0.1 } }, 100),
	ChainClicks = fight(
		{ { Ids = click, Pitch = 0.9, Volume = 0.7 }, { Ids = wood, Pitch = 1.5, Volume = 0.3, Delay = 0.04 } },
		120,
		0.01
	),
	CarRuns = fight(
		{ { Ids = whoosh, Pitch = 0.5 }, { Ids = low, Pitch = 1.2, Volume = 0.8 }, { Ids = cheer, Volume = 0.4 } },
		200
	),
	CarBreaks = fight(
		{ { Ids = breaks }, { Ids = clang, Pitch = 0.6, Volume = 0.6 }, { Ids = drum, Volume = 0.8 } },
		180
	),
	Swagger = fight({ { Ids = bell, Pitch = 1.2, Volume = 0.25 } }),
	Heel = fight({ { Ids = wood, Pitch = 1.3, Volume = 0.6 }, { Ids = click, Pitch = 1, Volume = 0.4 } }, 80, 0.01),

	-- Emotes.
	MicThump = fight({ { Ids = drum, Pitch = 1.7, Volume = 0.5 } }, 60, 0.01),
	PenScribble = fight(row(swing, 5, 0.13, 2.4, 2.9, 0.25), 40),
	PaperTears = fight({ { Ids = swing, Pitch = 1.8, Volume = 0.5 } }, 50),
	Applause = fight({ { Ids = cheer, Volume = 0.35 } }, 70),
	DustOff = fight(
		{ { Ids = swing, Pitch = 1.6, Volume = 0.5 }, { Ids = bell, Pitch = 2.6, Volume = 0.2, Delay = 0.04 } },
		50
	),

	-- His show.
	RoundOpens = world({
		{ Ids = bell, Pitch = 1 },
		{ Ids = bell, Pitch = 1, Delay = 0.16 },
		{ Ids = cheer, Volume = 0.4 },
	}),
	MoveLands = world({ { Ids = bell, Pitch = 1.5, Volume = 0.8 }, { Ids = cheer, Volume = 0.4 } }),
	MoveStops = world({ { Ids = low, Pitch = 2, Volume = 0.7 }, { Ids = crowd, Pitch = 1.2, Volume = 0.6 } }),
	ClockTicks = world({ { Ids = click, Pitch = 1.1, Volume = 0.7 } }),
	RoundWon = world({
		{ Ids = bell, Pitch = 1, Volume = 0.8 },
		{ Ids = bell, Pitch = 1.26, Volume = 0.8, Delay = 0.1 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.8, Delay = 0.2 },
		{ Ids = cheer, Volume = 0.8 },
	}),
	RoundLost = world({
		{ Ids = low, Pitch = 2.4, Volume = 0.7 },
		{ Ids = low, Pitch = 2.1, Volume = 0.7, Delay = 0.2 },
		{ Ids = low, Pitch = 1.7, Volume = 0.8, Delay = 0.4 },
	}),
	LightsOff = world({ { Ids = low, Pitch = 1.4 }, { Ids = click, Pitch = 0.6 } }),
	Flaps = world(row(click, 10, 0.045, 1.5, 1.9, 0.4), 160),

	-- His scenes.
	SceneSnap = scene({ { Ids = click, Pitch = 0.9 }, { Ids = wood, Pitch = 1.7, Volume = 0.8 } }),
	ScenePlate = scene({
		{ Ids = click, Pitch = 1.9, Volume = 0.6 },
		{ Ids = click, Pitch = 1.7, Volume = 0.6, Delay = 0.08 },
		{ Ids = click, Pitch = 1.5, Volume = 0.65, Delay = 0.19 },
		{ Ids = click, Pitch = 1.3, Volume = 0.7, Delay = 0.34 },
		{ Ids = wood, Pitch = 1, Volume = 0.9, Delay = 0.55 },
	}),
	SceneBand = scene({
		{ Ids = drum, Pitch = 0.9 },
		{ Ids = bell, Pitch = 0.5, Volume = 0.8 },
		{ Ids = bell, Pitch = 0.75, Volume = 0.8 },
		{ Ids = crowd, Pitch = 1.4, Volume = 0.8 },
	}),
	SceneShow = scene({
		{ Ids = cheer },
		{ Ids = whoosh, Pitch = 0.5, Volume = 0.7, Delay = 0.35 },
		{ Ids = low, Pitch = 1.2, Volume = 0.5 },
	}),
	SceneHost = scene(row(wood, 14, 0.05, 1.9, 2.5, 0.35)),
	SceneDing = scene({ { Ids = bell, Pitch = 1.5 } }),
	SceneApplause = scene({ { Ids = cheer, Volume = 0.8 }, { Ids = clang, Pitch = 0.7, Volume = 0.4, Delay = 0.1 } }),
	SceneBreath = scene({ { Ids = whoosh, Pitch = 0.5, Volume = 0.3 } }),
	SceneMicFalls = scene({
		{ Ids = drum, Pitch = 1.2 },
		{ Ids = glass, Pitch = 2.2, Volume = 0.35, Delay = 0.08 },
	}),
	SceneRoll = scene(row(drum, 14, 0.045, 1.6, 2, 0.3)),
	SceneChain = scene({
		{ Ids = click, Pitch = 1, Volume = 0.8 },
		{ Ids = click, Pitch = 0.97, Volume = 0.8, Delay = 0.1 },
		{ Ids = click, Pitch = 0.94, Volume = 0.8, Delay = 0.22 },
		{ Ids = click, Pitch = 0.9, Volume = 0.8, Delay = 0.37 },
		{ Ids = click, Pitch = 0.86, Volume = 0.8, Delay = 0.56 },
		{ Ids = click, Pitch = 0.8, Volume = 0.9, Delay = 0.8 },
	}),
	SceneFlaps = scene(row(click, 12, 0.042, 1.4, 1.9, 0.5)),
	SceneGroan = scene({ { Ids = crowd, Pitch = 0.7, Volume = 0.8 } }),
	SceneWon = scene({ { Ids = bell, Pitch = 1.5 }, { Ids = cheer, Delay = 0.05 } }),
	SceneLost = scene({
		{ Ids = low, Pitch = 2.3, Volume = 0.8 },
		{ Ids = low, Pitch = 1.9, Volume = 0.8, Delay = 0.17 },
	}),
	SceneDark = scene({
		{ Ids = low, Pitch = 1.6 },
		{ Ids = click, Pitch = 0.5 },
		{ Ids = crowd, Pitch = 0.6, Volume = 0.4 },
	}),
	SceneStars = scene({
		{ Ids = bell, Pitch = 1, Volume = 0.6 },
		{ Ids = bell, Pitch = 1.19, Volume = 0.6, Delay = 0.1 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.6, Delay = 0.2 },
		{ Ids = bell, Pitch = 2, Volume = 0.8, Delay = 0.32 },
		{ Ids = cheer, Delay = 0.3 },
		{ Ids = drum, Delay = 0.32 },
	}),
	SceneTent = scene({ { Ids = whoosh, Pitch = 0.4 }, { Ids = cheer, Volume = 0.6 }, { Ids = breaks, Volume = 0.3 } }),
	SceneLight = scene({ { Ids = click, Pitch = 0.6 }, { Ids = drum, Pitch = 1.4, Volume = 0.3 } }),
	SceneBoop = scene({ { Ids = bell, Pitch = 2.6, Volume = 0.5 } }),
	SceneSteps = scene({
		{ Ids = wood, Pitch = 1.1, Volume = 0.5, Delay = 0.1 },
		{ Ids = wood, Pitch = 1.15, Volume = 0.5, Delay = 0.38 },
		{ Ids = wood, Pitch = 1.1, Volume = 0.5, Delay = 0.66 },
	}),
	SceneAir = scene({ { Ids = whoosh, Pitch = 0.35, Volume = 0.8 }, { Ids = low, Pitch = 0.9, Volume = 0.4 } }),
	SceneThud = scene({
		{ Ids = drum, Pitch = 0.8 },
		{ Ids = crack },
		{ Ids = glass, Pitch = 2.2, Volume = 0.35, Delay = 0.1 },
		{ Ids = cheer, Volume = 0.7, Delay = 0.3 },
	}),
}
