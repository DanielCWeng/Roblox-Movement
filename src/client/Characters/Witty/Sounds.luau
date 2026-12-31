--!strict
--[[
	Knight Visitor's sounds: hoofs of wood, small bells that slide upwards, and one very large friend.
	Ids: as in Sound/Library, free sounds by Pro Sound Effects. Nobody has heard these mixes yet: change them by ear.
]]

local wood, bell, click = { 9126267420 }, { 9113804436 }, { 9119717523 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack, chips = { 9125869797, 9125869504 }, { 9114221862 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local clang, glass = { 9119072660, 9119072674, 9119747138 }, { 9114591515 }
local cheer = { 9112766176 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end

-- A bell that wavers its way up or down: as near to a theremin as wood and brass get.
local function slide(from: number, to: number, steps: number, seconds: number, volume: number): { any }
	local layers = {}
	for i = 0, steps - 1 do
		local u = i / (steps - 1)
		table.insert(layers, {
			Ids = bell,
			Pitch = (from + (to - from) * u) * (1 + 0.035 * (if i % 2 == 0 then 1 else -1)),
			Volume = volume * (1 - 0.4 * u),
			Delay = seconds * u,
		})
	end
	return layers
end

local function both(a: { any }, b: { any }): { any }
	local all = table.clone(a)
	table.move(b, 1, #b, #all + 1, all)
	return all
end

local function gallop(pitch: number, volume: number): { any }
	return {
		{ Ids = wood, Pitch = pitch, Volume = volume },
		{ Ids = wood, Pitch = pitch * 1.12, Volume = volume * 0.8, Delay = 0.07 },
		{ Ids = wood, Pitch = pitch * 0.94, Volume = volume, Delay = 0.19 },
	}
end

return {
	-- High, quick and round: he is delighted by every word.
	Voice = { Ids = bell, Pitch = 1.9, Spread = 0.3 },
	-- A waltz for theremin and tuba. The tuba is the big one.
	Awakening = {
		Bpm = 104,
		Tracks = {
			{ Id = 9120871244, Volume = 0.55, Pitch = 0.8, Lines = { "x.......x.......", "x.......x...x..." } },
			{
				Id = 9119661508,
				Volume = 0.6,
				Pitch = 0.8,
				Notes = { 0, 2, 3, 5, 7, 8, 11, 12 },
				Lines = { "1.......5.......", "1.......5.......", "4.......1.......", "5.......5...7..." },
			},
			{ Id = 9126267420, Volume = 0.3, Pitch = 1.3, Lines = { "....x..x....x...", "....x..x....x.xx" } },
			{ Id = 9119717523, Volume = 0.18, Pitch = 1.5, Lines = { "..x...x...x...x." } },
			{
				Id = 9113804436,
				Volume = 0.24,
				Pitch = 2,
				Notes = { 0, 2, 3, 5, 7, 8, 11, 12 },
				Lines = { "5...6.5...4.3...", "2...3.2...1.....", "4...5.4...3.1...", "2.3.4.5...7.8..." },
			},
		},
	},

	-- His hands, and what is in them.
	AirJump = fight(slide(1.1, 2.3, 6, 0.26, 0.32), 90, 0.04),
	KnightCaught = fight({ { Ids = wood, Pitch = 1.7, Volume = 0.6 } }, 60),
	Kiss = fight({ { Ids = click, Pitch = 2.4, Volume = 0.5 }, { Ids = swing, Pitch = 2.8, Volume = 0.2 } }, 60),
	Hoof = fight({
		{ Ids = wood, Pitch = 0.95, Volume = 0.8 },
		{ Ids = wood, Pitch = 1.1, Volume = 0.5, Delay = 0.04 },
	}),
	Neigh = fight(both(slide(2.4, 1.5, 6, 0.34, 0.28), gallop(1.2, 0.4)), 110),
	Whistle = fight({
		{ Ids = bell, Pitch = 2.6, Volume = 0.3 },
		{ Ids = bell, Pitch = 3.4, Volume = 0.34, Delay = 0.09 },
	}, 90, 0.01),

	-- Skills.
	PawnStorm = fight({
		{ Ids = low, Pitch = 2.6, Volume = 0.5, Delay = 0.25 },
		{ Ids = low, Pitch = 3.4, Volume = 0.6, Delay = 0.33 },
		{ Ids = whoosh, Pitch = 1.4, Volume = 0.3, Delay = 0.2 },
	}, 130, 0.02),
	PawnJump = fight({ { Ids = swing, Pitch = 2.2, Volume = 0.35 } }, 60, 0.15),
	PawnPops = fight(
		{ { Ids = wood, Pitch = 2, Volume = 0.6 }, { Ids = chips, Pitch = 1.8, Volume = 0.25 } },
		80,
		0.12
	),
	StormSurf = fight(
		both(gallop(1.8, 0.4), {
			{ Ids = whoosh, Pitch = 0.8, Volume = 0.8, Delay = 0.1 },
			{ Ids = drum, Pitch = 1.3, Volume = 0.5, Delay = 0.13 },
		}),
		130
	),
	AlienGambit = fight({ { Ids = swing, Pitch = 1.1, Volume = 0.5, Delay = 0.27 } }),
	Tick = fight({ { Ids = click, Pitch = 1.5, Volume = 0.8 }, { Ids = wood, Pitch = 2.2, Volume = 0.3 } }, 90, 0),
	Whump = fight({
		{ Ids = drum, Pitch = 0.75, Volume = 0.9 },
		{ Ids = whoosh, Pitch = 0.5, Volume = 0.7 },
		{ Ids = bell, Pitch = 0.6, Volume = 0.3 },
		{ Ids = clang, Pitch = 1.6, Volume = 0.14, Delay = 0.34 },
	}, 160),
	RideTheKnight = fight(both(gallop(1, 0.7), { { Ids = whoosh, Pitch = 0.9, Volume = 0.5 } })),
	TractorBeam = fight(slide(0.8, 1.5, 6, 0.28, 0.3), 120, 0.01),
	BeamMark = fight({ { Ids = bell, Pitch = 2.2, Volume = 0.3 } }, 90, 0),
	BeamOn = fight(both(slide(0.9, 2.2, 9, 0.42, 0.3), { { Ids = low, Pitch = 1.6, Volume = 0.6 } }), 140, 0.01),
	MartianGambit = fight(slide(1.2, 0.7, 5, 0.24, 0.3), 120, 0.01),
	SecondIdea = fight({
		{ Ids = crack, Volume = 0.7 },
		{ Ids = glass, Pitch = 1.3, Volume = 0.4 },
		{ Ids = bell, Pitch = 0.45, Volume = 0.5 },
	}, 200),
	LoyalKnight = fight({ { Ids = click, Pitch = 1.2, Volume = 0.2 } }, 40),
	KnightGiven = fight({
		{ Ids = bell, Pitch = 1.5, Volume = 0.35, Delay = 0.3 },
		{ Ids = bell, Pitch = 1.2, Volume = 0.35, Delay = 0.5 },
		{ Ids = bell, Pitch = 1, Volume = 0.4, Delay = 0.7 },
	}, 110, 0),
	Bonjour = fight(both(slide(1.6, 0.6, 6, 0.2, 0.26), { { Ids = whoosh, Pitch = 0.5, Volume = 0.4 } }), 80),
	ComeUp = fight(both(slide(0.8, 1.9, 5, 0.12, 0.26), { { Ids = whoosh, Pitch = 1.3, Volume = 0.5 } }), 90),

	-- The Big King.
	KingPops = fight({ { Ids = wood, Pitch = 0.6 }, { Ids = drum, Pitch = 1.6, Volume = 0.7 } }, 200),
	KingStep = fight({ { Ids = drum, Pitch = 0.62, Volume = 0.7 }, { Ids = wood, Pitch = 0.4, Volume = 0.5 } }, 130),
	KingCreaks = fight({ { Ids = wood, Pitch = 0.3, Volume = 0.6 }, { Ids = low, Pitch = 1.2, Volume = 0.4 } }, 130),
	KingThud = fight({
		{ Ids = drum, Pitch = 0.45 },
		{ Ids = low, Pitch = 0.7, Volume = 0.9 },
		{ Ids = crack, Pitch = 0.7, Volume = 0.8 },
		{ Ids = wood, Pitch = 0.35, Volume = 0.8 },
	}, 260),
	PlatesJump = fight({
		{ Ids = glass, Pitch = 1.6, Volume = 0.3, Delay = 0.12 },
		{ Ids = clang, Pitch = 1.8, Volume = 0.25, Delay = 0.2 },
		{ Ids = glass, Pitch = 1.9, Volume = 0.2, Delay = 0.3 },
	}, 260),
	KingHat = fight({
		{ Ids = clang, Pitch = 0.8, Volume = 0.5, Delay = 0.15 },
		{ Ids = whoosh, Pitch = 0.35, Volume = 1, Delay = 0.36 },
		{ Ids = clang, Pitch = 0.6, Volume = 0.4, Delay = 0.95 },
	}, 200),
	KingHurt = fight({ { Ids = wood, Pitch = 0.55, Volume = 0.7 } }, 110),
	KingClonk = fight({ { Ids = wood, Pitch = 1.3, Volume = 0.4 }, { Ids = clang, Pitch = 1.9, Volume = 0.2 } }, 90),
	KingFalls = fight({ { Ids = wood, Pitch = 0.25 }, { Ids = low, Pitch = 0.8, Volume = 0.8, Delay = 0.2 } }, 260),
	KingSinks = fight(slide(0.9, 0.35, 7, 0.7, 0.4), 200),
	ThrowMeLands = fight({ { Ids = drum, Pitch = 0.9 }, { Ids = crack }, { Ids = glass, Volume = 0.4 } }, 200),
	CastlingTock = fight({ { Ids = wood, Pitch = 0.8 } }, 160, 0),
	CastlingTack = fight({ { Ids = wood, Pitch = 1.05, Delay = 0.11 } }, 160, 0),

	-- Emotes.
	Munch = fight({ { Ids = click, Pitch = 0.9, Volume = 0.5 }, { Ids = chips, Pitch = 2.4, Volume = 0.2 } }, 40, 0.2),
	Present = fight(slide(1.2, 2, 4, 0.3, 0.3), 60, 0),

	-- His domain.
	ShipBeam = {
		Group = "Fight",
		Range = 260,
		Layers = both(slide(0.5, 1.3, 7, 0.5, 0.4), { { Ids = low, Pitch = 1.1 } }),
	},
	ShipBig = {
		Group = "World",
		Range = 400,
		Layers = both(slide(0.4, 1.8, 12, 1.4, 0.4), { { Ids = low, Pitch = 0.6 } }),
	},
	ShipKnight = fight(slide(1.9, 0.9, 6, 0.6, 0.22), 160),
	ShipClonk = fight({ { Ids = wood, Pitch = 0.5 }, { Ids = drum, Pitch = 1.2, Volume = 0.6 } }, 200),
	ShellCrackles = {
		Group = "World",
		Range = 220,
		Layers = { { Ids = glass, Pitch = 1.4 }, { Ids = bell, Pitch = 0.5 } },
	},

	-- His scenes.
	SceneGiggle = scene({
		{ Ids = swing, Pitch = 0.5, Volume = 0.4 },
		{ Ids = swing, Pitch = 0.55, Volume = 0.4, Delay = 0.16 },
		{ Ids = bell, Pitch = 1.9, Volume = 0.2, Delay = 0.36 },
		{ Ids = bell, Pitch = 2.1, Volume = 0.24, Delay = 0.44 },
		{ Ids = bell, Pitch = 1.9, Volume = 0.24, Delay = 0.52 },
		{ Ids = bell, Pitch = 2.3, Volume = 0.28, Delay = 0.6 },
	}),
	SceneGift = scene({ { Ids = wood, Pitch = 1.1 }, { Ids = bell, Pitch = 1.5, Volume = 0.3, Delay = 0.02 } }),
	SceneRises = scene(slide(0.7, 2.6, 14, 0.66, 0.36)),
	ScenePressure = scene({ { Ids = low, Pitch = 0.45 }, { Ids = low, Pitch = 0.6, Volume = 0.7, Delay = 0.3 } }),
	SceneLamps = scene({ { Ids = low, Pitch = 1.2, Volume = 0.7 }, { Ids = bell, Pitch = 0.6, Volume = 0.4 } }),
	SceneBurns = scene({ { Ids = chips, Pitch = 1.7, Volume = 0.6 }, { Ids = whoosh, Pitch = 0.6, Volume = 0.6 } }),
	SceneBeam = scene({ { Ids = drum, Pitch = 0.5 }, { Ids = whoosh, Pitch = 0.3 }, { Ids = low, Pitch = 0.9 } }),
	SceneHoof = scene({ { Ids = wood, Pitch = 0.6 }, { Ids = drum, Pitch = 1.1, Volume = 0.8 } }),
	SceneInhale = scene({ { Ids = whoosh, Pitch = 0.3 }, { Ids = whoosh, Pitch = 0.42, Volume = 0.8, Delay = 0.12 } }),
	SceneFarScream = scene(both(slide(1.4, 1.9, 9, 0.9, 0.14), {
		{ Ids = low, Pitch = 0.4 },
		{ Ids = wood, Pitch = 0.2, Volume = 0.8, Delay = 0.2 },
		{ Ids = wood, Pitch = 0.23, Volume = 0.8, Delay = 0.6 },
	})),
	SceneCloth = scene({ { Ids = whoosh, Pitch = 0.36 }, { Ids = low, Pitch = 0.5, Volume = 0.9, Delay = 0.36 } }),
	SceneChoir = scene({
		{ Ids = bell, Pitch = 0.5, Volume = 0.7 },
		{ Ids = bell, Pitch = 0.64, Volume = 0.6 },
		{ Ids = bell, Pitch = 0.77, Volume = 0.6 },
		{ Ids = cheer, Pitch = 0.6, Volume = 0.5 },
		{ Ids = drum },
	}),
	SceneChime = scene({
		{ Ids = bell, Pitch = 1.5, Volume = 0.5 },
		{ Ids = bell, Pitch = 2, Volume = 0.5, Delay = 0.09 },
		{ Ids = bell, Pitch = 2.5, Volume = 0.5, Delay = 0.18 },
	}),
	SceneLift = scene({
		{ Ids = bell, Pitch = 1.2, Volume = 0.6 },
		{ Ids = bell, Pitch = 0.95, Volume = 0.5, Delay = 0.3 },
	}),
	SceneSlidesDown = scene(slide(2.6, 0.6, 10, 0.4, 0.36)),
	SceneLands = scene({
		{ Ids = drum, Pitch = 0.6 },
		{ Ids = crack },
		{ Ids = glass, Pitch = 1.4, Volume = 0.4 },
		{ Ids = cheer, Pitch = 1.3, Volume = 0.5, Delay = 0.28 },
	}),
	SceneShipDies = scene(both(slide(0.9, 0.25, 8, 0.5, 0.5), { { Ids = drum, Pitch = 0.4, Delay = 0.5 } })),
}
