--!strict
--[[
	Magnus's sounds: felt, dry wood, a clock, one low string. Nothing rings longer than it has to, and before the loud ones
	there is a hole. Ids: as in Sound/Library, free sounds by Pro Sound Effects. Nobody has heard these mixes yet: change
	them by ear.
]]

local wood, bell, click = { 9126267420 }, { 9113804436 }, { 9119717523 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack = { 9125869797, 9125869504 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local breaks = { 9114221862 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end
-- So many knocks at these seconds, each a little lower than the one before.
local function row(ids: { number }, pitch: number, volume: number, ...: number): { any }
	local layers = {}
	for i, delay in { ... } do
		table.insert(layers, { Ids = ids, Pitch = pitch * 0.97 ^ i, Volume = volume, Delay = delay })
	end
	return layers
end

return {
	-- The knocks under his words: slow, low, bored.
	Voice = { Ids = wood, Pitch = 0.82, Spread = 0.08 },
	-- One string and a clock. It doesn't get any faster because of you.
	Awakening = {
		Bpm = 60,
		Tracks = {
			{ Id = 9119717523, Volume = 0.35, Pitch = 1.3, Lines = { "x...x...x...x..." } },
			{ Id = 9119717523, Volume = 0.22, Pitch = 1.05, Lines = { "..x...x...x...x." } },
			{
				Id = 9119661508,
				Volume = 0.7,
				Pitch = 0.8,
				Notes = { 0, 3, 5, 7, 8 },
				Lines = { "1.......1.......", "1.......2.......", "1.......1.......", "3.......2......." },
			},
			{
				Id = 9113804436,
				Volume = 0.14,
				Pitch = 0.5,
				Notes = { 0, 3, 5, 7, 8 },
				Lines = { "................", "4...............", "................", "5.......4......." },
			},
			{ Id = 9120871244, Volume = 0.4, Pitch = 0.6, Lines = { "x...............", "................" } },
		},
	},

	Piece = fight({ { Ids = wood, Pitch = 0.8, Volume = 0.6 } }, 80, 0.02),
	AirJump = fight({
		{ Ids = wood, Pitch = 0.7, Volume = 0.65 },
		{ Ids = wood, Pitch = 0.79, Volume = 0.5, Delay = 0.23 },
	}, 80, 0.02),
	Click = fight({ { Ids = click, Pitch = 0.8, Volume = 0.8 } }, 80, 0),
	Tick = fight({ { Ids = click, Pitch = 1.3, Volume = 0.5 } }, 90, 0),
	Threat = fight({ { Ids = click, Pitch = 1.6, Volume = 0.25 } }, 50, 0),
	Blunder = fight({
		{ Ids = wood, Pitch = 0.55, Volume = 0.9 },
		{ Ids = low, Pitch = 1.1, Volume = 0.6, Delay = 0.05 },
		{ Ids = wood, Pitch = 1.3, Volume = 0.35, Delay = 0.16 },
		{ Ids = wood, Pitch = 1.2, Volume = 0.35, Delay = 0.23 },
		{ Ids = wood, Pitch = 1.1, Volume = 0.35, Delay = 0.29 },
	}, 120, 0),
	Glass = fight({ { Ids = bell, Pitch = 3.2, Volume = 0.3 }, { Ids = click, Pitch = 2.2, Volume = 0.4 } }, 90, 0.02),
	Beat = fight({ { Ids = bell, Pitch = 0.6, Volume = 0.45 }, { Ids = wood, Pitch = 0.7, Volume = 0.5 } }, 90, 0),

	TableSlam = fight({ { Ids = whoosh, Pitch = 0.5, Volume = 0.35, Delay = 0.28 } }),
	TableBreaks = fight({
		{ Ids = drum, Pitch = 0.7 },
		{ Ids = wood, Pitch = 0.42 },
		{ Ids = crack, Volume = 0.9, Delay = 0.02 },
		{ Ids = breaks, Volume = 0.6, Delay = 0.05 },
		{ Ids = low, Pitch = 0.7, Volume = 0.8 },
		{ Ids = wood, Pitch = 1.3, Volume = 0.4, Delay = 0.6 },
		{ Ids = wood, Pitch = 1.1, Volume = 0.35, Delay = 0.72 },
		{ Ids = wood, Pitch = 1.5, Volume = 0.3, Delay = 0.8 },
	}, 200, 0.02),
	TablesBreak = fight({
		{ Ids = drum, Pitch = 0.55 },
		{ Ids = drum, Pitch = 0.75, Delay = 0.03 },
		{ Ids = wood, Pitch = 0.36 },
		{ Ids = crack, Volume = 1 },
		{ Ids = breaks, Volume = 0.7, Delay = 0.04 },
		{ Ids = low, Pitch = 0.55 },
	}, 240, 0.02),
	Trade = fight({ { Ids = swing, Pitch = 0.6, Volume = 0.25, Delay = 0.2 } }),
	PieceLifted = fight(
		{ { Ids = swing, Pitch = 2.2, Volume = 0.25 }, { Ids = wood, Pitch = 1.6, Volume = 0.3 } },
		60,
		0
	),
	PieceFalls = fight({
		{ Ids = wood, Pitch = 1, Volume = 0.6, Delay = 0.3 },
		{ Ids = wood, Pitch = 1.2, Volume = 0.3, Delay = 0.42 },
	}),
	DivingTrade = fight({ { Ids = whoosh, Pitch = 0.7, Volume = 0.6, Delay = 0.12 } }),
	Thud = fight({ { Ids = drum, Pitch = 0.8, Volume = 0.9 }, { Ids = crack, Volume = 0.5 } }, 130),
	-- In three-four time: one heavy, two light.
	WaltzOne = fight(
		{ { Ids = wood, Pitch = 0.5, Volume = 0.7 }, { Ids = drum, Pitch = 1.3, Volume = 0.25 } },
		110,
		0.01
	),
	WaltzTwo = fight({ { Ids = wood, Pitch = 0.75, Volume = 0.35 } }, 90, 0.01),
	KingFalls = fight({ { Ids = whoosh, Pitch = 0.5, Volume = 0.8 } }, 140),
	KingBump = fight({
		{ Ids = swing, Pitch = 0.6, Volume = 0.6, Delay = 0.03 },
		{ Ids = drum, Pitch = 1.1, Volume = 0.5, Delay = 0.09 },
	}),
	Chalk = fight({ { Ids = swing, Pitch = 2.8, Volume = 0.2 } }, 60, 0),
	Squeeze = fight(row(wood, 1.25, 0.5, 0.3, 0.467, 0.633, 0.8), 80, 0),
	Simplify = fight(row(click, 1.2, 0.4, 0.1, 0.14, 0.18, 0.22, 0.26), 70, 0),
	SimplifyClick = fight(
		{ { Ids = wood, Pitch = 0.9 }, { Ids = click, Volume = 0.6 }, { Ids = drum, Pitch = 1.3, Volume = 0.35 } },
		140,
		0
	),
	QueenTrade = fight({ { Ids = whoosh, Pitch = 0.55, Volume = 0.9, Delay = 0.33 } }, 140),
	Collar = fight({ { Ids = swing, Pitch = 1.3, Volume = 0.4 }, { Ids = click, Volume = 0.4 } }, 70),
	QueenFalls = fight({
		{ Ids = drum, Pitch = 0.65 },
		{ Ids = wood, Pitch = 0.5 },
		{ Ids = crack, Volume = 0.6 },
		{ Ids = wood, Pitch = 0.8, Volume = 0.6, Delay = 0.45 },
	}, 180),
	ZugzwangBell = fight(
		{ { Ids = bell, Pitch = 0.35, Volume = 0.6 }, { Ids = low, Pitch = 0.9, Volume = 0.6 } },
		200,
		0
	),

	-- Emotes.
	Yawn = fight(
		{ { Ids = low, Pitch = 2.1, Volume = 0.25 }, { Ids = whoosh, Pitch = 0.35, Volume = 0.3, Delay = 0.2 } },
		40
	),
	BoardFlips = fight({
		{ Ids = whoosh, Pitch = 0.9 },
		{ Ids = breaks, Volume = 0.7, Delay = 0.3 },
		{ Ids = wood, Pitch = 1.4, Volume = 0.6, Delay = 0.35 },
	}, 90),
	Shush = fight({ { Ids = whoosh, Pitch = 2.4, Volume = 0.25 } }, 50, 0),

	-- His domain.
	WorldTick = {
		Group = "World",
		Range = 260,
		PitchSpread = 0,
		Layers = { { Ids = click, Pitch = 0.7, Volume = 0.6 } },
	},
	WorldTaken = {
		Group = "World",
		Range = 260,
		PitchSpread = 0,
		Layers = {
			{ Ids = wood, Pitch = 0.6 },
			{ Ids = click, Pitch = 0.7 },
			{ Ids = wood, Pitch = 0.9, Volume = 0.5, Delay = 0.4 },
		},
	},
	WorldBack = {
		Group = "World",
		Range = 260,
		PitchSpread = 0,
		Layers = { { Ids = wood, Pitch = 1.2 }, { Ids = bell, Pitch = 1.2, Volume = 0.3, Delay = 0.05 } },
	},
	WorldFloor = {
		Group = "World",
		Range = 300,
		Layers = {
			{ Ids = low, Pitch = 0.5 },
			{ Ids = breaks, Pitch = 0.6, Volume = 0.5 },
			{ Ids = drum, Pitch = 0.5, Volume = 0.6 },
		},
	},

	-- His scenes.
	SceneWind = scene({ { Ids = whoosh, Pitch = 0.3, Volume = 0.4 } }),
	SceneSet = scene({
		{ Ids = wood, Pitch = 0.8, Volume = 0.9 },
		{ Ids = swing, Pitch = 3, Volume = 0.2, Delay = 0.22 },
	}),
	SceneClick = scene({ { Ids = click, Pitch = 0.75 }, { Ids = wood, Pitch = 1, Volume = 0.6 } }),
	SceneTakes = scene({
		{ Ids = click, Pitch = 0.6 },
		{ Ids = wood, Pitch = 0.6, Volume = 0.9 },
		{ Ids = low, Pitch = 1, Volume = 0.6 },
	}),
	SceneTower = scene({
		{ Ids = low, Pitch = 0.6 },
		{ Ids = low, Pitch = 0.9, Volume = 0.7 },
		{ Ids = breaks, Pitch = 0.45, Volume = 0.6 },
		{ Ids = breaks, Pitch = 0.35, Volume = 0.6, Delay = 0.5 },
		{ Ids = drum, Pitch = 0.5, Volume = 0.8 },
	}),
	SceneLift = scene({ { Ids = swing, Pitch = 1.8, Volume = 0.35 } }),
	SceneBox = scene({
		{ Ids = wood, Pitch = 0.9 },
		{ Ids = wood, Pitch = 1.3, Volume = 0.5, Delay = 0.06 },
		{ Ids = wood, Pitch = 0.5, Volume = 0.8, Delay = 0.2 },
	}),
	SceneStep = scene({ { Ids = wood, Pitch = 0.62, Volume = 0.3 } }),
	SceneKnock = scene({ { Ids = wood, Pitch = 1.25, Volume = 0.6 } }),
	SceneFingers = scene(row(wood, 1.3, 0.6, 0, 0.055, 0.11, 0.165, 0.27, 0.325)),
	SceneString = scene({
		{ Ids = low, Pitch = 1, Volume = 1 },
		{ Ids = low, Pitch = 0.67, Volume = 0.8, Delay = 0.2 },
		{ Ids = bell, Pitch = 0.4, Volume = 0.3 },
	}),
	SceneThump = scene({
		{ Ids = drum, Pitch = 0.8 },
		{ Ids = wood, Pitch = 0.45 },
		{ Ids = wood, Pitch = 0.6, Delay = 0.02 },
		{ Ids = wood, Pitch = 0.52, Delay = 0.04 },
	}),
	SceneSlam = scene({
		{ Ids = drum, Pitch = 0.5 },
		{ Ids = wood, Pitch = 0.33 },
		{ Ids = crack },
		{ Ids = breaks, Pitch = 0.8 },
		{ Ids = low, Pitch = 0.5 },
	}),
	SceneGlass = scene({
		{ Ids = bell, Pitch = 2.4, Volume = 0.35 },
		{ Ids = bell, Pitch = 2.42, Volume = 0.35, Delay = 0.3 },
	}),
	SceneRain = scene(row(wood, 1.5, 0.55, 0, 0.04, 0.09, 0.12, 0.17, 0.2, 0.26, 0.31)),
	SceneTok = scene({ { Ids = wood, Pitch = 0.9 }, { Ids = swing, Pitch = 0.5, Volume = 0.3, Delay = 0.1 } }),
	SceneCough = scene({
		{ Ids = low, Pitch = 2.6, Volume = 0.3 },
		{ Ids = low, Pitch = 2.4, Volume = 0.3, Delay = 0.14 },
	}),
}
