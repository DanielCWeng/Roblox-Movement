--!strict
--[[
	The sisters' sounds. Everything of the little one is drum and bass, everything of the big one is paper and a small bell,
	and between them is the clap: two dry knocks with nothing under them, the only sound of its kind in the game, because it
	has to be heard in a fight. Their music runs at 120, so a bar of it is as long as four of their beats. Ids: as in
	Sound/Library, free sounds by Pro Sound Effects. Nobody has heard these mixes yet: change them by ear.
]]

local click, wood, bell = { 9119717523 }, { 9126267420 }, { 9113804436 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack = { 9125869797, 9125869504 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local crowd, cheer, riser = { 9120974515 }, { 9112766176 }, { 9113804573 }
local punch = { 9117969584, 9117969687, 9117969717, 9117969878 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end
local function world(layers: { any }): any
	return { Group = "World", Range = 300, PitchSpread = 0, Layers = layers }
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
-- Palms: two knocks so close that they are one.
local function palms(volume: number, pitch: number): { any }
	return {
		{ Ids = wood, Pitch = 2.3 * pitch, Volume = volume },
		{ Ids = click, Pitch = 0.75 * pitch, Volume = volume * 0.8, Delay = 0.012 },
	}
end

local BRIGHT = { 0, 3, 5, 7, 10, 12, 15, 17, 19 }

return {
	Voice = { Ids = wood, Pitch = 1.9, Spread = 0.2 },
	-- Four on the floor, a clap on two and four, a bass that answers it, and a hook of five notes.
	Awakening = {
		Bpm = 120,
		Tracks = {
			{ Id = 9120871244, Volume = 0.6, Pitch = 1, Lines = { "x...x...x...x...", "x...x...x...x.x." } },
			{ Id = 9126267420, Volume = 0.42, Pitch = 2.3, Lines = { "....x.......x...", "....x.......x..x" } },
			{ Id = 9119717523, Volume = 0.2, Pitch = 1.9, Lines = { "..x...x...x...x.", "..x...x...x.x.x." } },
			{
				Id = 9119661508,
				Volume = 0.5,
				Pitch = 0.9,
				Notes = BRIGHT,
				Lines = { "..1..1..1..1..3.", "..1..1..1..1..2.", "..3..3..3..3..4.", "..2..2..2..2..1." },
			},
			{
				Id = 9113804436,
				Volume = 0.18,
				Pitch = 1.2,
				Notes = BRIGHT,
				Lines = { "6..5..6...8..6..", "6..5..4.........", "6..5..6...8..9..", "8..6..5...4....." },
			},
		},
	},

	-- Gloves
	["M1_1:Younger"] = fight({
		{ Ids = swing, Pitch = 1.3, Volume = 0.35, Delay = 0.08 },
		{ Ids = drum, Pitch = 1.9, Volume = 0.16, Delay = 0.14 },
	}),
	["M1_2:Younger"] = fight({
		{ Ids = swing, Pitch = 1.15, Volume = 0.4, Delay = 0.08 },
		{ Ids = drum, Pitch = 1.7, Volume = 0.2, Delay = 0.14 },
	}),
	["M1_3:Younger"] = fight({
		{ Ids = swing, Pitch = 1, Volume = 0.45, Delay = 0.1 },
		{ Ids = drum, Pitch = 1.5, Volume = 0.24, Delay = 0.16 },
	}),
	["M1_4:Younger"] = fight({
		{ Ids = whoosh, Pitch = 1.1, Volume = 0.55, Delay = 0.12 },
		{ Ids = drum, Pitch = 1.1, Volume = 0.36, Delay = 0.22 },
	}),
	-- Heels
	["M1_1:Elder"] = fight({ { Ids = whoosh, Pitch = 1.8, Volume = 0.4, Delay = 0.1 } }),
	["M1_2:Elder"] = fight({ { Ids = whoosh, Pitch = 1.6, Volume = 0.45, Delay = 0.1 } }),
	["M1_3:Elder"] = fight({ { Ids = whoosh, Pitch = 1.4, Volume = 0.5, Delay = 0.1 } }),
	["M1_4:Elder"] = fight({
		{ Ids = whoosh, Pitch = 1.05, Volume = 0.65, Delay = 0.14 },
		{ Ids = wood, Pitch = 1.1, Volume = 0.3, Delay = 0.25 },
	}),
	OnBeat = fight({
		{ Ids = drum, Pitch = 0.9, Volume = 0.6 },
		{ Ids = bell, Pitch = 2, Volume = 0.34, Delay = 0.02 },
	}, 90, 0),

	-- The clap, and who comes in: up for the little one, down for the big one
	Clap = fight(palms(1, 1), 140, 0),
	ClapInTime = fight({
		{ Ids = bell, Pitch = 1.5, Volume = 0.4 },
		{ Ids = bell, Pitch = 2.25, Volume = 0.34, Delay = 0.06 },
	}, 90, 0),
	YoungerIn = fight(run(drum, 2, 0.07, 1.2, 1.7, 0.4), 90, 0),
	ElderIn = fight(run(click, 4, 0.03, 1.9, 1.1, 0.45), 90, 0),
	-- Held: two short knocks that get closer. Everybody in it hears that.
	ClapHeld = fight(with(run(wood, 4, 0.08, 1.4, 2, 0.5), { { Ids = riser, Pitch = 2.4, Volume = 0.3 } }), 120, 0),
	ClapTraded = fight(
		{ { Ids = whoosh, Pitch = 0.9, Volume = 0.8 }, { Ids = drum, Pitch = 0.9, Volume = 0.6 } },
		140,
		0
	),
	ClapMissed = fight(
		{ { Ids = wood, Pitch = 0.7, Volume = 0.6 }, { Ids = whoosh, Pitch = 1.8, Volume = 0.4 } },
		100,
		0
	),

	-- The decks
	DecksUp = fight({
		{ Ids = click, Pitch = 0.8, Volume = 0.5 },
		{ Ids = wood, Pitch = 1.1, Volume = 0.4, Delay = 0.08 },
	}),
	Wave = fight({ { Ids = low, Pitch = 1.5, Volume = 0.7 }, { Ids = drum, Pitch = 1.2, Volume = 0.6 } }, 110, 0),
	WaveLast = fight({
		{ Ids = low, Pitch = 1, Volume = 0.9 },
		{ Ids = drum, Pitch = 0.8, Volume = 0.8 },
		{ Ids = palms(1, 1)[1].Ids, Pitch = 2.3, Volume = 0.5 },
	}, 130, 0),
	-- A tick on the quarter while everything else is quiet, faster at the end.
	DropBuilds = {
		Group = "Scene",
		Range = 90,
		PitchSpread = 0,
		Layers = {
			{ Ids = click, Pitch = 1.2, Volume = 0.35, Delay = 0.05 },
			{ Ids = click, Pitch = 1.3, Volume = 0.4, Delay = 0.2 },
			{ Ids = click, Pitch = 1.45, Volume = 0.45, Delay = 0.33 },
			{ Ids = click, Pitch = 1.6, Volume = 0.5, Delay = 0.42 },
			{ Ids = click, Pitch = 1.8, Volume = 0.55, Delay = 0.49 },
		},
	},
	DropLands = fight({
		{ Ids = low, Pitch = 0.5, Volume = 1.4 },
		{ Ids = drum, Pitch = 0.55, Volume = 1.2 },
		{ Ids = crack, Pitch = 0.8, Volume = 0.5 },
		{ Ids = low, Pitch = 0.75, Volume = 0.7, Delay = 0.16 },
	}, 200, 0),
	RemixBeat = fight({ { Ids = drum, Pitch = 0.75, Volume = 0.9 }, { Ids = low, Pitch = 0.8, Volume = 0.7 } }, 160, 0),
	Jumped = fight({ { Ids = bell, Pitch = 2.4, Volume = 0.3 } }, 60, 0),
	Slip = fight({ { Ids = whoosh, Pitch = 2, Volume = 0.45 } }, 70),
	Hook = fight(
		{ { Ids = punch, Pitch = 0.8, Volume = 0.7 }, { Ids = bell, Pitch = 1.1, Volume = 0.4, Delay = 0.04 } },
		110,
		0
	),

	-- Paper
	CardsFan = fight(run(click, 5, 0.025, 1.6, 2.2, 0.3), 70, 0),
	CardsThrown = fight(
		with(run(swing, 3, 0.03, 1.8, 2.1, 0.4), { { Ids = click, Pitch = 2.2, Volume = 0.4 } }),
		100,
		0
	),
	CardSticks = fight({ { Ids = wood, Pitch = 1.9, Volume = 0.5 } }, 90),
	CardTicks = fight({ { Ids = bell, Pitch = 2.2, Volume = 0.2 } }, 60, 0),
	CardsGoOff = fight({ { Ids = crack, Pitch = 1.5, Volume = 0.6 }, { Ids = drum, Pitch = 1.3, Volume = 0.6 } }, 130),
	DeckThin = fight(run(click, 6, 0.03, 1.5, 1.9, 0.35), 90, 0),
	DeckFull = fight(
		with(
			run(click, 14, 0.022, 1, 2.2, 0.45),
			{ { Ids = low, Pitch = 0.9, Volume = 0.6 }, { Ids = riser, Pitch = 2, Volume = 0.35 } }
		),
		140,
		0
	),
	DeckGoes = fight({
		{ Ids = whoosh, Pitch = 0.8, Volume = 0.9 },
		{ Ids = crack, Pitch = 1.1, Volume = 0.5 },
		{ Ids = click, Pitch = 1.8, Volume = 0.5, Delay = 0.03 },
	}, 140),

	-- The two signs have a note each, a fourth apart, so that one can play against her with closed eyes. A lie is a third.
	SignTower = fight({ { Ids = bell, Pitch = 0.9, Volume = 0.5 }, { Ids = wood, Pitch = 0.8, Volume = 0.5 } }, 110, 0),
	SignHorse = fight(
		{ { Ids = bell, Pitch = 1.35, Volume = 0.5 }, { Ids = wood, Pitch = 1.4, Volume = 0.5 } },
		110,
		0
	),
	BluffTell = fight({ { Ids = bell, Pitch = 2.7, Volume = 0.2 } }, 45, 0),
	SignTurns = fight(
		{ { Ids = click, Pitch = 1.1, Volume = 0.7 }, { Ids = whoosh, Pitch = 2, Volume = 0.4 } },
		110,
		0
	),
	PlaysTower = fight({ { Ids = drum, Pitch = 0.8, Volume = 0.8 }, { Ids = wood, Pitch = 0.6, Volume = 0.6 } }, 120),
	PlaysHorse = fight({
		{ Ids = wood, Pitch = 1, Volume = 0.6 },
		{ Ids = wood, Pitch = 1.2, Volume = 0.6, Delay = 0.06 },
		{ Ids = drum, Pitch = 1, Volume = 0.8, Delay = 0.12 },
	}, 120),
	BluffCalled = fight({
		{ Ids = bell, Pitch = 1.5, Volume = 0.6 },
		{ Ids = bell, Pitch = 1.06, Volume = 0.6, Delay = 0.12 },
		{ Ids = wood, Pitch = 0.6, Volume = 0.7, Delay = 0.12 },
	}, 140, 0),

	-- The queen
	QueenLands = fight(
		{ { Ids = drum, Pitch = 0.8, Volume = 0.8 }, { Ids = wood, Pitch = 0.5, Volume = 0.8 } },
		130,
		0
	),
	QueenGoes = fight({ { Ids = whoosh, Pitch = 0.5, Volume = 1 }, { Ids = drum, Pitch = 1, Volume = 0.6 } }, 160, 0),
	QueenFlies = fight(run(whoosh, 3, 0.28, 0.7, 0.6, 0.4), 90, 0),
	QueenHits = fight({
		{ Ids = drum, Pitch = 0.5, Volume = 1.2 },
		{ Ids = crack, Pitch = 0.7, Volume = 0.8 },
		{ Ids = bell, Pitch = 0.7, Volume = 0.5, Delay = 0.03 },
	}, 200, 0),
	-- Down three steps: nobody needs to look to know who has just lost their queen.
	QueenMisses = fight({
		{ Ids = crack, Pitch = 0.9, Volume = 0.6 },
		{ Ids = bell, Pitch = 1.2, Volume = 0.4, Delay = 0.25 },
		{ Ids = bell, Pitch = 1.01, Volume = 0.4, Delay = 0.43 },
		{ Ids = bell, Pitch = 0.8, Volume = 0.45, Delay = 0.61 },
	}, 160, 0),
	QueenFalls = fight(
		{ { Ids = drum, Pitch = 0.7, Volume = 0.8, Delay = 0.3 }, { Ids = wood, Pitch = 0.45, Delay = 0.32 } },
		140,
		0
	),
	QueenTaken = fight(
		{ { Ids = wood, Pitch = 0.7, Volume = 0.7 }, { Ids = bell, Pitch = 1.8, Volume = 0.4 } },
		120,
		0
	),
	QueenHome = fight({ { Ids = bell, Pitch = 2, Volume = 0.3 }, { Ids = whoosh, Pitch = 1.8, Volume = 0.4 } }, 90, 0),

	-- Both of them
	BothRun = fight(
		{ { Ids = whoosh, Pitch = 1.2, Volume = 0.6 }, { Ids = whoosh, Pitch = 1.6, Volume = 0.6, Delay = 0.1 } },
		120,
		0
	),
	OtherSide = fight({ { Ids = punch, Pitch = 1.2, Volume = 0.7 } }, 110),
	UpSheGoes = fight(
		{ { Ids = riser, Pitch = 2.2, Volume = 0.4 }, { Ids = whoosh, Pitch = 0.9, Volume = 0.8, Delay = 0.34 } },
		130,
		0
	),
	SheLands = fight({ { Ids = punch, Pitch = 0.9, Volume = 0.8 }, { Ids = drum, Pitch = 1, Volume = 0.5 } }, 130),
	SisterFalls = fight(
		{ { Ids = drum, Pitch = 0.8, Volume = 0.6 }, { Ids = bell, Pitch = 0.7, Volume = 0.4, Delay = 0.1 } },
		120,
		0
	),
	SisterUp = fight(
		{ { Ids = bell, Pitch = 1.2, Volume = 0.4 }, { Ids = bell, Pitch = 1.8, Volume = 0.4, Delay = 0.1 } },
		120,
		0
	),
	AirJump = fight({ { Ids = wood, Pitch = 1.6, Volume = 0.5 }, { Ids = whoosh, Pitch = 1.7, Volume = 0.45 } }, 90),

	-- The set
	OnAir = world({ { Ids = low, Pitch = 0.6, Volume = 0.8 }, { Ids = bell, Pitch = 1.2, Volume = 0.5, Delay = 0.1 } }),
	Message = {
		Group = "World",
		Range = 90,
		PitchSpread = 0.12,
		Layers = { { Ids = click, Pitch = 1.9, Volume = 0.25 } },
	},
	VoteOpens = world({
		{ Ids = bell, Pitch = 1.2, Volume = 0.45 },
		{ Ids = bell, Pitch = 1.6, Volume = 0.45, Delay = 0.12 },
	}),
	VoteEnds = world({
		{ Ids = drum, Pitch = 0.9, Volume = 0.7 },
		{ Ids = bell, Pitch = 1.8, Volume = 0.5, Delay = 0.05 },
		{ Ids = cheer, Pitch = 1.1, Volume = 0.35, Delay = 0.1 },
	}),
	FreezeSoon = world(run(click, 4, 0.2, 1.2, 1.2, 0.7)),
	FreezeOver = world({ { Ids = bell, Pitch = 2.2, Volume = 0.5 } }),
	SetBreaks = world({ { Ids = crack, Pitch = 0.7, Volume = 0.7 }, { Ids = low, Pitch = 0.5, Volume = 0.8 } }),

	-- Scenes
	BigClap = scene(with(palms(1.2, 0.85), { { Ids = low, Pitch = 0.5 }, { Ids = drum, Pitch = 0.6 } })),
	SmallClap = scene(palms(1, 1.05)),
	LightsOn = scene({
		{ Ids = wood, Pitch = 0.5, Volume = 0.8 },
		{ Ids = wood, Pitch = 0.55, Volume = 0.8, Delay = 0.22 },
		{ Ids = wood, Pitch = 0.6, Volume = 0.8, Delay = 0.44 },
		{ Ids = crowd, Pitch = 1.1, Volume = 0.3, Delay = 0.3 },
	}),
	OnAirLamp = scene({
		{ Ids = click, Pitch = 0.6, Volume = 0.8 },
		{ Ids = wood, Pitch = 0.5, Volume = 0.6, Delay = 0.02 },
	}),
	Cheer = scene({ { Ids = cheer, Pitch = 1.05, Volume = 0.45 }, { Ids = crowd, Pitch = 1.1, Volume = 0.25 } }),
	Shove = scene({ { Ids = punch, Pitch = 1.3, Volume = 0.4 }, { Ids = whoosh, Pitch = 1.5, Volume = 0.4 } }),
	Rises = scene({ { Ids = riser, Pitch = 1.3, Volume = 0.6 } }),
	QueenAway = scene({ { Ids = whoosh, Pitch = 0.5 }, { Ids = bell, Pitch = 2.2, Volume = 0.4, Delay = 0.5 } }),
	-- Nothing, for a long moment, but a cricket.
	Cricket = scene(run(click, 6, 0.09, 2.3, 2.4, 0.2)),
	QueenBack = scene(run(whoosh, 4, 0.12, 1.3, 0.6, 0.6)),
	QueenLandsOn = scene({
		{ Ids = drum, Pitch = 0.4, Volume = 1.4 },
		{ Ids = crack, Pitch = 0.6, Volume = 0.9 },
		{ Ids = low, Pitch = 0.5, Volume = 1 },
		{ Ids = cheer, Volume = 0.5, Delay = 0.5 },
	}),
	Turn = scene({ { Ids = punch, Pitch = 1, Volume = 0.9 }, { Ids = drum, Pitch = 1.1, Volume = 0.6 } }),
	LastTurn = scene({ { Ids = punch, Pitch = 0.7 }, { Ids = drum, Pitch = 0.6 }, { Ids = low, Pitch = 0.6 } }),
	HighFive = scene(palms(1.1, 1.2)),
	Sad = scene({
		{ Ids = bell, Pitch = 1, Volume = 0.5 },
		{ Ids = bell, Pitch = 0.84, Volume = 0.5, Delay = 0.3 },
		{ Ids = bell, Pitch = 0.67, Volume = 0.5, Delay = 0.6 },
	}),
	Win = scene({
		{ Ids = bell, Pitch = 1.2, Volume = 0.5 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.5, Delay = 0.12 },
		{ Ids = bell, Pitch = 1.8, Volume = 0.6, Delay = 0.24 },
		{ Ids = cheer, Volume = 0.5, Delay = 0.3 },
	}),
	Bell = {
		Group = "World",
		Range = 90,
		PitchSpread = 0,
		Layers = { { Ids = bell, Pitch = 1 }, { Ids = bell, Pitch = 1, Volume = 0.8, Delay = 0.2 } },
	},
	Bicker = { Group = "World", Range = 60, PitchSpread = 0.1, Layers = run(wood, 5, 0.09, 1.7, 2.1, 0.3) },
	Gloves = { Group = "World", Range = 90, PitchSpread = 0.05, Layers = { { Ids = wood, Pitch = 0.8, Volume = 0.6 } } },
	Drawer = { Group = "World", Range = 90, PitchSpread = 0.1, Layers = { { Ids = click, Pitch = 1, Volume = 0.5 } } },
}
