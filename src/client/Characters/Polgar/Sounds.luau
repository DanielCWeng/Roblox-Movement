--!strict
--[[
	Polgar's sounds: thread that whips and tightens, thin steel, paper. A cord has two sounds, going out and catching, so that
	one hears with closed eyes whether it holds. Ids: as in Sound/Library, free sounds by Pro Sound Effects.
	Nobody has heard these mixes yet: change them by ear.
]]

local click, wood, bell = { 9119717523 }, { 9126267420 }, { 9113804436 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack = { 9125869797, 9125869504 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local clang = { 9119072660, 9119072674, 9119747138 }
local crowd, cheer, riser = { 9120974515 }, { 9112766176 }, { 9113804573 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end
-- The same short sound several times, from one pitch to another.
local function run(ids: { number }, count: number, seconds: number, from: number, to: number, volume: number): { any }
	local layers: { any } = {}
	for i = 0, count - 1 do
		local share = i / math.max(1, count - 1)
		table.insert(layers, { Ids = ids, Pitch = from + (to - from) * share, Volume = volume, Delay = i * seconds })
	end
	return layers
end
local function with(layers: { any }, more: { any }): { any }
	table.move(more, 1, #more, #layers + 1, layers)
	return layers
end

local HARMONIC = { 0, 2, 3, 7, 8, 12, 14, 15, 19 }

return {
	Voice = { Ids = wood, Pitch = 1.7, Spread = 0.16 },
	-- A quick dance in a minor key: the drum on every beat, the bell always a step ahead of it.
	Awakening = {
		Bpm = 152,
		Tracks = {
			{ Id = 9120871244, Volume = 0.5, Pitch = 1.3, Lines = { "x..x..x.x..x..x.", "x..x..x.x.x.x.x." } },
			{ Id = 9126267420, Volume = 0.4, Pitch = 1.4, Lines = { "..x..x....x..x..", "..x..x....x.xxx." } },
			{ Id = 9119717523, Volume = 0.18, Pitch = 1.7, Lines = { "x.x.x.x.x.x.x.x." } },
			{
				Id = 9119661508,
				Volume = 0.42,
				Pitch = 1.1,
				Notes = HARMONIC,
				Lines = { "1.....1...4.....", "1.....1...5.....", "3.....3...4.....", "5.....4...1....." },
			},
			{
				Id = 9113804436,
				Volume = 0.17,
				Pitch = 1.5,
				Notes = HARMONIC,
				Lines = { "6..7..8...7..6..", "5..6..7...6.....", "8..7..6...5..4..", "5..............." },
			},
		},
	},

	M1_1 = fight({
		{ Ids = swing, Pitch = 1.45, Volume = 0.4, Delay = 0.1 },
		{ Ids = clang, Pitch = 2.4, Volume = 0.1, Delay = 0.15 },
	}),
	M1_2 = fight({
		{ Ids = swing, Pitch = 1.6, Volume = 0.4, Delay = 0.1 },
		{ Ids = clang, Pitch = 2.6, Volume = 0.1, Delay = 0.15 },
	}),
	M1_3 = fight({
		{ Ids = swing, Pitch = 1.3, Volume = 0.5, Delay = 0.12 },
		{ Ids = clang, Pitch = 2.2, Volume = 0.12, Delay = 0.17 },
	}),
	M1_4 = fight({
		{ Ids = swing, Pitch = 1.05, Volume = 0.65, Delay = 0.16 },
		{ Ids = clang, Pitch = 2, Volume = 0.16, Delay = 0.22 },
	}),
	Parry = fight({ { Ids = clang, Pitch = 1.3 }, { Ids = wood, Pitch = 1.2, Volume = 0.6 } }, 140, 0),
	Block = fight({ { Ids = clang, Pitch = 1.9, Volume = 0.25 } }),

	-- The cord
	CordOut = fight({ { Ids = whoosh, Pitch = 2.1, Volume = 0.4 }, { Ids = click, Pitch = 2.2, Volume = 0.4 } }, 90),
	CordHolds = fight(
		{ { Ids = wood, Pitch = 0.9, Volume = 0.7 }, { Ids = clang, Pitch = 0.7, Volume = 0.16 } },
		110,
		0.04
	),
	CordLets = fight({ { Ids = click, Pitch = 1.5, Volume = 0.5 }, { Ids = whoosh, Pitch = 1.5, Volume = 0.4 } }, 90),
	-- A cord that goes out, holds for one pull and lets go.
	AirJump = fight({
		{ Ids = whoosh, Pitch = 2.1, Volume = 0.4 },
		{ Ids = click, Pitch = 2.2, Volume = 0.4 },
		{ Ids = click, Pitch = 1.5, Volume = 0.5, Delay = 0.15 },
		{ Ids = whoosh, Pitch = 1.5, Volume = 0.4, Delay = 0.15 },
	}, 90),
	CordMissed = fight({
		{ Ids = whoosh, Pitch = 1.2, Volume = 0.35, Delay = 0.05 },
		{ Ids = wood, Pitch = 0.6, Volume = 0.35, Delay = 0.3 },
	}),
	Rush = fight({ { Ids = whoosh, Pitch = 0.75, Volume = 0.7 } }, 120),
	Reel = fight(run(click, 6, 0.035, 1.2, 2, 0.35), 60, 0),

	NoQuietMoves = fight({
		{ Ids = swing, Pitch = 1.3, Volume = 0.6, Delay = 0.21 },
		{ Ids = swing, Pitch = 1.05, Volume = 0.7, Delay = 0.4 },
	}),
	WallBreaker = fight(
		with(run(click, 8, 0.045, 0.8, 1.5, 0.4), { { Ids = whoosh, Pitch = 0.6, Delay = 0.42 } }),
		140,
		0
	),
	EveryWall = fight(
		with(run(click, 8, 0.04, 0.8, 1.6, 0.4), { { Ids = whoosh, Pitch = 0.5, Delay = 0.38 } }),
		160,
		0
	),
	EveryWallBurst = fight(
		{ { Ids = drum, Pitch = 0.8 }, { Ids = crack, Volume = 0.7 }, { Ids = clang, Pitch = 0.9, Volume = 0.4 } },
		180
	),
	-- Two notes, up: what everybody hears before the dive that isn't one.
	MindGame = fight({
		{ Ids = bell, Pitch = 1.5, Volume = 0.35, Delay = 0.12 },
		{ Ids = bell, Pitch = 1.9, Volume = 0.3, Delay = 0.24 },
	}, 120, 0),
	MindGameGone = fight({ { Ids = whoosh, Pitch = 1.9, Volume = 0.6 }, { Ids = click, Pitch = 1.8 } }),
	MindGameStill = fight({ { Ids = wood, Pitch = 0.7, Volume = 0.6 } }, nil, 0),
	CrownOff = fight({
		{ Ids = swing, Pitch = 1.3, Volume = 0.6, Delay = 0.22 },
		{ Ids = swing, Pitch = 1.5, Volume = 0.7, Delay = 0.39 },
	}),
	CrownsOff = fight(run(swing, 4, 0.13, 1.2, 1.7, 0.7)),
	CrownFall = fight(run(swing, 5, 0.12, 1.1, 1.7, 0.45)),
	CrownFallLand = fight({ { Ids = drum, Pitch = 1.1, Volume = 0.8 }, { Ids = crack, Volume = 0.5 } }, 120),
	CrownGone = fight({ { Ids = bell, Pitch = 2.4, Volume = 0.4 }, { Ids = click, Pitch = 1.1, Volume = 0.5 } }, 90, 0),

	StreetPull = fight({ { Ids = wood, Pitch = 0.8, Volume = 0.8 }, { Ids = whoosh, Pitch = 0.8, Volume = 0.8 } }, 140),
	Web = fight(with(run(click, 10, 0.03, 1.6, 0.9, 0.35), { { Ids = low, Pitch = 1.2, Volume = 0.35 } }), 130, 0),
	WebSnap = fight(
		{ { Ids = clang, Pitch = 0.8, Volume = 0.6 }, { Ids = drum, Pitch = 0.9 }, { Ids = swing, Pitch = 1.6 } },
		180
	),
	RoundCut = fight({ { Ids = swing, Pitch = 1.8, Volume = 0.6 }, { Ids = clang, Pitch = 2.2, Volume = 0.2 } }, 120),

	-- A pencil on the score sheet: half a point, a whole one, and the last one.
	ScoreHalf = { Group = "Interface", PitchSpread = 0, Layers = { { Ids = click, Volume = 0.4, Pitch = 1.3 } } },
	ScoreOne = {
		Group = "Interface",
		PitchSpread = 0,
		Layers = { { Ids = click, Volume = 0.5 }, { Ids = wood, Volume = 0.3, Pitch = 1.5 } },
	},
	ScoreFull = {
		Group = "Interface",
		PitchSpread = 0,
		Layers = { { Ids = bell, Volume = 0.5, Pitch = 1.5 }, { Ids = bell, Volume = 0.4, Pitch = 2, Delay = 0.12 } },
	},

	-- The hall
	KingFalls = {
		Group = "World",
		Range = 300,
		PitchSpread = 0.05,
		Layers = {
			{ Ids = low, Pitch = 0.6 },
			{ Ids = drum, Pitch = 0.6, Delay = 0.9 },
			{ Ids = crack, Pitch = 0.7, Delay = 0.92 },
		},
	},
	KingRises = {
		Group = "World",
		Range = 300,
		PitchSpread = 0,
		Layers = { { Ids = low, Pitch = 0.8, Volume = 0.8 }, { Ids = wood, Pitch = 0.5, Volume = 1, Delay = 0.7 } },
	},
	FloorBreaks = {
		Group = "World",
		Range = 200,
		Layers = { { Ids = crack, Pitch = 0.8, Volume = 0.7 }, { Ids = drum, Pitch = 0.8, Volume = 0.6 } },
	},

	-- Scenes
	ReelWinds = scene(run(click, 9, 0.05, 1, 1.9, 0.6)),
	PulledUp = scene({ { Ids = wood, Pitch = 0.8 }, { Ids = whoosh, Pitch = 0.7, Delay = 0.05 } }),
	HallOpens = scene({
		{ Ids = low, Pitch = 0.5 },
		{ Ids = crowd, Pitch = 0.6, Volume = 0.3 },
		{ Ids = bell, Pitch = 0.5, Volume = 0.6, Delay = 0.5 },
	}),
	Gather = scene({ { Ids = riser, Pitch = 1.1, Volume = 0.6 } }),
	TwelveCuts = scene(run(swing, 12, 0.075, 1, 2, 0.75)),
	HalfCut = scene({
		{ Ids = clang, Pitch = 1.2, Volume = 0.7 },
		{ Ids = bell, Pitch = 1, Volume = 0.8, Delay = 0.04 },
	}),
	LineCut = scene({
		{ Ids = clang, Pitch = 0.8 },
		{ Ids = swing, Pitch = 0.7 },
		{ Ids = drum, Pitch = 0.8, Delay = 0.02 },
	}),
	Pencil = scene(run(click, 12, 0.075, 1.2, 1.9, 0.5)),
	CrownLands = scene({ { Ids = bell, Pitch = 1.8, Volume = 0.6 }, { Ids = click, Pitch = 1.2, Volume = 0.6 } }),
	ScarfFlies = scene({ { Ids = whoosh, Pitch = 1.3, Volume = 0.6 } }),
	BootsLand = scene({ { Ids = drum, Pitch = 1.1 }, { Ids = wood, Pitch = 0.7, Volume = 0.6 } }),
	Gold = scene({
		{ Ids = bell, Pitch = 1.5 },
		{ Ids = bell, Pitch = 1.9, Delay = 0.1, Volume = 0.8 },
		{ Ids = bell, Pitch = 2.25, Delay = 0.2, Volume = 0.7 },
		{ Ids = cheer, Volume = 0.5, Delay = 0.25 },
	}),
}
