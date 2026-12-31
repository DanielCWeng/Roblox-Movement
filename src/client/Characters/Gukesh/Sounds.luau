--!strict
--[[
	Gukesh's sounds: wood on wood, one bell, breath. Between them it is quiet, more than with anybody else. Ids: as in Sound/Library, free
	sounds by Pro Sound Effects. Nobody has heard these mixes yet: change them by ear.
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
local function world(layers: { any }): any
	return { Group = "World", Range = 300, PitchSpread = 0.04, Layers = layers }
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

local FIVE_NOTES = { 0, 2, 4, 7, 9, 12, 14, 16, 19 }

return {
	Voice = { Ids = wood, Pitch = 1.05, Spread = 0.08 },
	-- Slow, and it doesn't get faster. Every four bars one more thing plays: he has found one more move.
	Awakening = {
		Bpm = 104,
		Tracks = {
			{ Id = 9120871244, Volume = 0.55, Pitch = 0.9, Lines = { "x.......x...x...", "x.......x.x.x..." } },
			{ Id = 9126267420, Volume = 0.34, Pitch = 1.1, Lines = { "....x.......x..x", "....x..x....x..." } },
			{ Id = 9119717523, Volume = 0.16, Pitch = 1.2, Lines = { "x...x...x...x...", "x...x...x...x.x." } },
			{
				Id = 9119661508,
				Volume = 0.42,
				Pitch = 0.9,
				Notes = FIVE_NOTES,
				Lines = { "1...............", "4...............", "5...............", "1.......2......." },
			},
			{
				Id = 9113804436,
				Volume = 0.2,
				Pitch = 1,
				Notes = FIVE_NOTES,
				Lines = { "1...2...4...5...", "6.......5.......", "4...5...7...6...", "8..............." },
			},
		},
	},

	M1_1 = fight({
		{ Ids = whoosh, Pitch = 1.8, Volume = 0.3, Delay = 0.08 },
		{ Ids = wood, Pitch = 1.5, Volume = 0.22, Delay = 0.17 },
	}),
	M1_2 = fight({
		{ Ids = whoosh, Pitch = 1.7, Volume = 0.3, Delay = 0.08 },
		{ Ids = wood, Pitch = 1.3, Volume = 0.25, Delay = 0.17 },
	}),
	M1_3 = fight({
		{ Ids = whoosh, Pitch = 1.5, Volume = 0.4, Delay = 0.1 },
		{ Ids = wood, Pitch = 1.15, Volume = 0.3, Delay = 0.19 },
	}),
	M1_4 = fight({
		{ Ids = whoosh, Pitch = 1.1, Volume = 0.6, Delay = 0.14 },
		{ Ids = wood, Pitch = 0.8, Volume = 0.5, Delay = 0.24 },
	}),
	Parry = fight({ { Ids = wood, Pitch = 1.3 }, { Ids = bell, Pitch = 1.5, Volume = 0.4 } }, 140, 0),
	-- Almost nothing: air, and a piece set down one square higher.
	AirJump = fight({
		{ Ids = whoosh, Pitch = 0.8, Volume = 0.3 },
		{ Ids = wood, Pitch = 1.6, Volume = 0.45, Delay = 0.18 },
	}, 90),

	-- A line that runs, and a square that comes true: one always follows the other.
	LineRuns = fight(run(click, 5, 0.03, 1.1, 1.6, 0.3), 90, 0),
	Closes = fight({ { Ids = wood, Pitch = 0.7 }, { Ids = drum, Pitch = 1.2, Volume = 0.6 } }, 130, 0),
	SquareWarns = fight(
		{ { Ids = low, Pitch = 1.4, Volume = 0.5 }, { Ids = bell, Pitch = 0.75, Volume = 0.5 } },
		130,
		0
	),

	SitsDown = fight({ { Ids = wood, Pitch = 0.6, Volume = 0.6 } }, 90),
	Counts = fight({ { Ids = wood, Pitch = 1.1, Volume = 0.6 }, { Ids = bell, Pitch = 1.1, Volume = 0.16 } }, 110, 0),
	CountsFull = fight({
		{ Ids = wood, Pitch = 1.1, Volume = 0.6 },
		{ Ids = bell, Pitch = 1.1, Volume = 0.6 },
		{ Ids = bell, Pitch = 1.65, Volume = 0.4, Delay = 0.08 },
	}, 140, 0),
	FiveBlows = fight(run(wood, 5, 0.1, 1, 1.5, 0.35)),
	SevenBlows = fight(run(wood, 7, 0.083, 0.9, 1.6, 0.35)),
	Rush = fight({ { Ids = whoosh, Pitch = 0.9, Volume = 0.6 } }, 120),
	LastBlow = fight({ { Ids = drum, Pitch = 0.9 }, { Ids = wood, Pitch = 0.6 }, { Ids = crack, Volume = 0.4 } }, 150),

	SetsDown = fight({ { Ids = wood, Pitch = 0.85, Volume = 0.8 } }, 110, 0),
	KingSteps = fight({ { Ids = wood, Pitch = 0.7, Volume = 0.5 } }, 90),
	KingMeets = fight({ { Ids = drum, Pitch = 1, Volume = 0.8 }, { Ids = bell, Pitch = 0.9, Volume = 0.4 } }, 130, 0),
	Room = fight({ { Ids = whoosh, Pitch = 0.8, Volume = 0.6 }, { Ids = drum, Pitch = 1.1, Volume = 0.6 } }, 120),

	Breath = fight({ { Ids = whoosh, Pitch = 0.5, Volume = 0.3 } }, 80, 0),
	Quiet = fight({ { Ids = bell, Pitch = 0.6, Volume = 0.55 } }, 120, 0),
	SeenIt = fight({ { Ids = bell, Pitch = 1.8, Volume = 0.6 }, { Ids = wood, Pitch = 1.4, Volume = 0.6 } }, 150, 0),
	Answer = fight(
		{ { Ids = drum, Pitch = 0.85 }, { Ids = swing, Pitch = 0.8, Volume = 0.6 }, { Ids = wood, Pitch = 0.6 } },
		160
	),

	LightsOn = fight({
		{ Ids = bell, Pitch = 1, Volume = 0.35 },
		{ Ids = bell, Pitch = 1.25, Volume = 0.3, Delay = 0.07 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.3, Delay = 0.14 },
	}, 130, 0),
	LightOut = fight({ { Ids = bell, Volume = 0.5 }, { Ids = click, Pitch = 0.8, Volume = 0.6 } }, 130, 0),
	Waited = fight(
		{ { Ids = bell, Pitch = 1.5, Volume = 0.35 }, { Ids = bell, Pitch = 1.1, Volume = 0.3, Delay = 0.12 } },
		120,
		0
	),

	-- The first board: one voice for each of the four, so that one hears who is next.
	FootMarch = world(run(drum, 4, 0.22, 1.3, 1.3, 0.5)),
	HorseComes = world(run(wood, 6, 0.11, 1, 1.25, 0.6)),
	ElephantComes = world({
		{ Ids = low, Pitch = 0.55 },
		{ Ids = drum, Pitch = 0.5, Volume = 0.9, Delay = 0.35 },
		{ Ids = drum, Pitch = 0.5, Volume = 1, Delay = 1 },
	}),
	ChariotComes = world({
		{ Ids = low, Pitch = 1.1, Volume = 0.6 },
		{ Ids = clang, Pitch = 0.6, Volume = 0.35 },
		{ Ids = clang, Pitch = 0.7, Volume = 0.3, Delay = 0.4 },
	}),
	FootStrikes = world({ { Ids = wood, Pitch = 0.8 }, { Ids = drum, Pitch = 1.1, Volume = 0.7 } }),
	HorseStrikes = world({ { Ids = drum, Pitch = 0.9 }, { Ids = wood, Pitch = 0.6 } }),
	ElephantStrikes = world({
		{ Ids = drum, Pitch = 0.42 },
		{ Ids = crack, Pitch = 0.6 },
		{ Ids = low, Pitch = 0.45, Delay = 0.05 },
	}),
	ChariotStrikes = world({
		{ Ids = whoosh, Pitch = 0.5 },
		{ Ids = clang, Pitch = 0.5, Volume = 0.6 },
		{ Ids = crack, Pitch = 0.9, Volume = 0.5 },
	}),
	Stays = world({ { Ids = wood, Pitch = 0.5, Volume = 0.4 } }),

	-- Scenes
	Hush = scene({ { Ids = low, Pitch = 0.4, Volume = 0.5 } }),
	Inhale = scene({ { Ids = riser, Pitch = 0.8, Volume = 0.45 } }),
	HandLaid = scene({ { Ids = wood, Pitch = 0.55 }, { Ids = bell, Pitch = 0.5, Volume = 0.8, Delay = 0.03 } }),
	CourtOpens = scene({
		{ Ids = low, Pitch = 0.5 },
		{ Ids = bell, Pitch = 0.5, Volume = 0.7, Delay = 0.3 },
		{ Ids = bell, Pitch = 0.75, Volume = 0.5, Delay = 0.9 },
		{ Ids = drum, Pitch = 0.5, Volume = 0.8, Delay = 1.4 },
	}),
	StepsPass = scene(run(wood, 9, 0.1, 0.6, 1.2, 0.6)),
	ArmsStand = scene({ { Ids = drum, Pitch = 0.7 }, { Ids = low, Pitch = 0.7, Volume = 0.6 } }),
	HallMurmurs = scene({
		{ Ids = crowd, Pitch = 0.6, Volume = 0.3 },
		{ Ids = click, Pitch = 0.8, Volume = 0.5, Delay = 0.5 },
		{ Ids = click, Pitch = 0.8, Volume = 0.5, Delay = 1 },
	}),
	EyesOpen = scene({
		{ Ids = bell, Pitch = 1 },
		{ Ids = drum, Pitch = 0.6, Delay = 0.02 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.7, Delay = 0.12 },
		{ Ids = cheer, Volume = 0.35, Delay = 0.3 },
	}),
	LinesAll = scene(run(click, 14, 0.09, 0.8, 1.8, 0.5)),
	OnePiece = scene({ { Ids = wood, Pitch = 1, Volume = 0.9 } }),
	QuietBlow = scene({
		{ Ids = drum, Pitch = 0.5 },
		{ Ids = crack, Pitch = 0.8, Volume = 0.8 },
		{ Ids = bell, Pitch = 0.75, Volume = 0.6, Delay = 0.05 },
	}),
	PieceBack = scene({ { Ids = wood, Pitch = 1.3, Volume = 0.6 } }),
	Seventh = scene({ { Ids = drum, Pitch = 0.6 }, { Ids = whoosh, Pitch = 0.6 }, { Ids = crack, Volume = 0.6 } }),
	Seen = scene({ { Ids = bell, Pitch = 1.8, Volume = 0.7 }, { Ids = whoosh, Pitch = 1.3, Volume = 0.6 } }),
	KingLaid = scene({
		{ Ids = wood, Pitch = 0.75, Volume = 0.9 },
		{ Ids = wood, Pitch = 0.9, Volume = 0.4, Delay = 0.12 },
	}),
}
