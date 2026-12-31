--!strict
--[[
	The Pigeon's sounds: real wings, wood under a beak, bread, and a coo that is an owl's, played faster. Ids: free sounds by Pro
	Sound Effects like those in Sound/Library, found in the Creator Store by name; the names are in docs/v3/characters/pigeon.md.
	Nobody has heard these mixes yet: change them by ear.
]]

local click, wood, bell = { 9119717523 }, { 9126267420 }, { 9113804436 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack = { 9125869797, 9125869504 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local crowd, cheer, riser = { 9120974515 }, { 9112766176 }, { 9113804573 }

local flaps = { 9113444620, 9113444618 } -- two pigeons, two seconds
local flap = { 9120778367, 9120779837, 9120778936 } -- one beat
local surge = { 9125739054 } -- a whole flock goes up, five seconds
local squeaks = { 9113444803 } -- wings that have not been oiled
local coo = { 9117181540, 9117181875 } -- several, five seconds; at this pitch about two
local doves = { 9116146941 } -- real ones, seventeen seconds: under a place
local crunch = { 9114224859 }
local gulp = { 9113859745 }
local slide = { 9119197913 }
local page = { 9118835414 }

local COO = 2.05 -- how much faster than the owl

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end
local function world(layers: { any }, range: number): any
	return { Group = "World", Range = range, PitchSpread = 0.04, Layers = layers }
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

local MAJOR = { 0, 2, 4, 5, 7, 9, 11, 12, 14, 16 }

return {
	-- Deep in the throat, and never in a hurry.
	Voice = { Ids = drum, Pitch = 2.3, Spread = 0.22 },
	-- A march for somebody very small who takes it very seriously: tuba, drum, and a triangle that is too loud.
	Awakening = {
		Bpm = 116,
		Tracks = {
			{ Id = 9120871244, Volume = 0.5, Pitch = 1.2, Lines = { "x...x...x...x.xx" } },
			{ Id = 9126267420, Volume = 0.34, Pitch = 1.5, Lines = { "..x...x...x...x.", "..x...x...x.x.x." } },
			{ Id = 9119717523, Volume = 0.2, Pitch = 1.9, Lines = { "....x.......x..." } },
			{
				Id = 9119661508,
				Volume = 0.46,
				Pitch = 1.2,
				Notes = MAJOR,
				Lines = { "1...5...1...5...", "1...5...1...5...", "4...1...4...1...", "5...2...5.6.7..." },
			},
			{
				Id = 9113804436,
				Volume = 0.18,
				Pitch = 1.2,
				Notes = MAJOR,
				Lines = { "3.3.5...3.3.5...", "5.5.8...7.6.5...", "6.6.8...5.5.8...", "7.6.5.4.3.2.1..." },
			},
		},
	},

	M1_1 = fight({
		{ Ids = swing, Pitch = 1.1, Volume = 0.35, Delay = 0.1 },
		{ Ids = flap, Volume = 0.6, Delay = 0.08 },
	}),
	M1_2 = fight({
		{ Ids = swing, Pitch = 1.2, Volume = 0.35, Delay = 0.1 },
		{ Ids = flap, Pitch = 1.1, Volume = 0.6, Delay = 0.08 },
	}),
	M1_3 = fight({ { Ids = whoosh, Pitch = 2, Volume = 0.35, Delay = 0.08 } }),
	M1_3Hit = fight({ { Ids = wood, Pitch = 1.75, Volume = 0.8 }, { Ids = click, Pitch = 0.8, Volume = 0.5 } }),
	M1_4 = fight({
		{ Ids = flap, Pitch = 0.8, Volume = 0.8, Delay = 0.12 },
		{ Ids = swing, Pitch = 0.85, Volume = 0.6, Delay = 0.2 },
	}),
	DashStrike = fight({ { Ids = whoosh, Pitch = 1.8, Volume = 0.4 } }),
	AirJump = fight(run(flap, 4, 0.1, 1.35, 1, 0.75), 90),

	-- Its four, and the strut
	Peck = fight({ { Ids = squeaks, Pitch = 1.3, Volume = 0.2 } }),
	PeckOne = fight({ { Ids = wood, Pitch = 1.9, Volume = 0.55 } }, 80, 0.03),
	KnockThemOver = fight({
		{ Ids = flap, Pitch = 0.7, Volume = 0.6, Delay = 0.1 },
		{ Ids = whoosh, Pitch = 0.7, Volume = 0.7, Delay = 0.26 },
	}),
	WingsOpen = fight({ { Ids = riser, Pitch = 1.7, Volume = 0.35 }, { Ids = flap, Pitch = 0.6, Volume = 0.8 } }, 120),
	PiecesFly = fight({
		{ Ids = wood, Pitch = 0.9 },
		{ Ids = wood, Pitch = 1.25, Delay = 0.05 },
		{ Ids = wood, Pitch = 1.1, Volume = 0.8, Delay = 0.1 },
		{ Ids = wood, Pitch = 1.5, Volume = 0.6, Delay = 0.17 },
		{ Ids = crack, Pitch = 1.3, Volume = 0.35 },
	}, 140),
	PieceLands = fight({ { Ids = wood, Pitch = 1.4, Volume = 0.6 } }),
	Mess = fight({ { Ids = flaps, Pitch = 1.3, Volume = 0.6 } }),
	CrumbsFall = fight({
		{ Ids = crunch, Pitch = 1.6, Volume = 0.35 },
		{ Ids = click, Pitch = 1.8, Volume = 0.3, Delay = 0.12 },
	}),
	Slips = fight({ { Ids = slide, Pitch = 1.1, Volume = 0.6 } }, 110, 0.03),
	TakeOff = fight({ { Ids = flaps, Volume = 0.9, Delay = 0.1 } }, 120),
	Flap = fight({ { Ids = flap, Volume = 0.8 } }, 100, 0.03),
	Swoop = fight({ { Ids = whoosh, Pitch = 0.6, Volume = 0.7 }, { Ids = slide, Pitch = 0.7, Volume = 0.22 } }, 130),
	Lands = fight({ { Ids = drum, Pitch = 1.05, Volume = 0.8 }, { Ids = wood, Pitch = 0.7, Volume = 0.6 } }, 130),
	Step = fight({ { Ids = click, Pitch = 1.1, Volume = 0.4 } }, 60, 0.02),
	ArgumentWon = fight({
		{ Ids = bell, Pitch = 1.5, Volume = 0.35 },
		{ Ids = bell, Pitch = 2, Volume = 0.35, Delay = 0.12 },
		{ Ids = coo, Pitch = COO * 1.1, Volume = 0.5, Delay = 0.1 },
	}, 110, 0),
	-- A point on a score that nobody else keeps
	Point = {
		Group = "Fight",
		Range = 70,
		PitchSpread = 0,
		Layers = { { Ids = bell, Pitch = 1.8, Volume = 0.3 }, { Ids = click, Pitch = 1.3, Volume = 0.4 } },
	},

	-- The flock
	FlockCalled = fight({ { Ids = surge, Pitch = 1.2, Volume = 0.7 } }, 150),
	EveryLastPiece = fight({ { Ids = whoosh, Pitch = 0.5, Volume = 0.8, Delay = 0.36 } }, 120),
	Course = fight({ { Ids = flap, Pitch = 1.2, Volume = 0.6 }, { Ids = wood, Pitch = 1.8, Volume = 0.4 } }, 110),
	FlockLands = fight({
		{ Ids = drum, Pitch = 0.8 },
		{ Ids = crack, Pitch = 0.9, Volume = 0.5 },
		{ Ids = surge, Pitch = 1.1, Volume = 0.8, Delay = 0.08 },
	}, 180),
	Bread = fight({ { Ids = whoosh, Pitch = 1, Volume = 0.5, Delay = 0.26 } }),
	LoafBreaks = fight({ { Ids = crunch, Pitch = 0.9, Volume = 0.8 }, { Ids = drum, Pitch = 1.6, Volume = 0.6 } }, 120),
	TheSky = fight({ { Ids = surge, Volume = 0.8 }, { Ids = squeaks, Volume = 0.3 } }, 150),
	TheSkyFalls = fight(
		{ { Ids = whoosh, Pitch = 0.5, Volume = 0.9 }, { Ids = surge, Pitch = 1.5, Volume = 0.6 } },
		170
	),
	VictoryLap = fight({ { Ids = coo, Pitch = COO, Volume = 0.6 }, { Ids = squeaks, Pitch = 1.1, Volume = 0.3 } }, 120),

	-- Emotes
	CooShort = fight({ { Ids = coo, Pitch = COO * 1.15, Volume = 0.45 } }, 60, 0.05),
	CooLong = fight({ { Ids = coo, Pitch = COO * 0.94, Volume = 0.6 } }, 80, 0.05),
	Egg = fight(
		{ { Ids = wood, Pitch = 1.6, Volume = 0.4 }, { Ids = wood, Pitch = 1.8, Volume = 0.3, Delay = 0.2 } },
		60
	),
	PageOff = fight({ { Ids = page, Pitch = 1.2, Volume = 0.6 } }, 60),
	Mutters = fight(run(drum, 5, 0.1, 2.5, 2.2, 0.22), 50),
	Gulp = fight({ { Ids = gulp, Volume = 0.8 }, { Ids = page, Pitch = 1.8, Volume = 0.4 } }, 70),

	-- The park
	ParkAir = world({ { Ids = doves, Pitch = 0.9, Volume = 0.5 } }, 260),
	FlockPecks = world({ { Ids = wood, Pitch = 1.8, Volume = 0.6 }, { Ids = flap, Pitch = 1.2, Volume = 0.7 } }, 120),
	FlockTurns = world({ { Ids = surge, Pitch = 1.3, Volume = 0.8 } }, 200),
	StoneFalls = world({ { Ids = crack, Pitch = 0.7 }, { Ids = low, Pitch = 0.7, Volume = 0.8 } }, 240),

	-- Scenes
	CrumbDrops = scene({
		{ Ids = click, Pitch = 1.9, Volume = 0.5 },
		{ Ids = click, Pitch = 2.2, Volume = 0.3, Delay = 0.14 },
	}),
	HeadTurns = scene({ { Ids = squeaks, Pitch = 1.6, Volume = 0.3 }, { Ids = click, Pitch = 0.7, Volume = 0.5 } }),
	BigCrumb = scene({ { Ids = whoosh, Pitch = 0.4 }, { Ids = low, Pitch = 0.6, Volume = 0.8, Delay = 0.3 } }),
	ParkOpens = scene({
		{ Ids = doves, Volume = 0.7 },
		{ Ids = surge, Pitch = 0.9, Volume = 0.6 },
		{ Ids = bell, Pitch = 0.5, Volume = 0.5, Delay = 0.3 },
	}),
	EyesOpen = scene(run(click, 14, 0.05, 0.9, 1.7, 0.4)),
	OneCoo = scene({ { Ids = coo, Pitch = COO * 0.9, Volume = 0.9 } }),
	WireTurns = scene({ { Ids = click, Pitch = 0.6, Volume = 0.9 }, { Ids = squeaks, Pitch = 1.4, Volume = 0.4 } }),
	WireLeaves = scene({ { Ids = surge, Volume = 1 }, { Ids = low, Pitch = 1.2, Volume = 0.5 } }),
	Gather = scene({ { Ids = riser, Pitch = 1.3, Volume = 0.5 } }),
	PeckBoard = scene({ { Ids = wood, Pitch = 1.7 }, { Ids = click, Pitch = 0.8, Volume = 0.6 } }),
	RookSlides = scene({ { Ids = wood, Pitch = 0.5, Volume = 0.7 }, { Ids = swing, Pitch = 0.6, Volume = 0.4 } }),
	Mate = scene({
		{ Ids = wood, Pitch = 0.8 },
		{ Ids = bell, Pitch = 0.75, Volume = 0.7, Delay = 0.02 },
		{ Ids = low, Pitch = 0.7, Volume = 0.6 },
	}),
	KingTips = scene({ { Ids = wood, Pitch = 1 }, { Ids = wood, Pitch = 1.2, Volume = 0.5, Delay = 0.18 } }),
	Blink = scene({ { Ids = click, Pitch = 1.4, Volume = 0.6 } }),
	WalksOff = scene(run(click, 7, 0.16, 1.1, 1.1, 0.4)),
	AllFall = scene(run(wood, 12, 0.045, 1.5, 0.8, 0.6)),
	Boing = scene({ { Ids = drum, Pitch = 1.7 }, { Ids = slide, Pitch = 1.4, Volume = 0.4 } }),
	Squash = scene({
		{ Ids = drum, Pitch = 0.7 },
		{ Ids = crack, Pitch = 0.8, Volume = 0.6 },
		{ Ids = squeaks, Volume = 0.4 },
	}),
	SignTurns = scene({ { Ids = wood, Pitch = 1.2, Volume = 0.7 }, { Ids = page, Pitch = 1.3, Volume = 0.5 } }),
	Applause = scene({ { Ids = cheer, Volume = 0.5 }, { Ids = crowd, Volume = 0.3 }, { Ids = flaps, Volume = 0.6 } }),
}
