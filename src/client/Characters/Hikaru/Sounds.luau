--!strict
--[[
	Hikaru's sounds: mouse clicks, the ticks and the knock of a chess clock, thin air. No big whooshes: he is quiet.
	Ids: as in Sound/Library, free sounds by Pro Sound Effects. Nobody has heard these mixes yet: change them by ear.
]]

local click, wood, bell = { 9119717523 }, { 9126267420 }, { 9113804436 }
local drum, low = { 9120871244 }, { 9119661508 }
local crack, glass = { 9125869797, 9125869504 }, { 9114591515 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local clang = { 9119072660, 9119072674, 9119747138 }
local punch = { 9117969584, 9117969687, 9117969717, 9117969878 }
local crowd, cheer, riser = { 9120974515 }, { 9112766176 }, { 9113804573 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end
-- The same short sound several times, each a little higher.
local function run(ids: { number }, count: number, seconds: number, from: number, to: number, volume: number): { any }
	local layers: { any } = {}
	for i = 0, count - 1 do
		local share = i / math.max(1, count - 1)
		table.insert(layers, { Ids = ids, Pitch = from + (to - from) * share, Volume = volume, Delay = i * seconds })
	end
	return layers
end

local MINOR = { 0, 3, 5, 7, 10, 12, 15, 17, 19 }

return {
	-- Clicks under his words, and nobody else's come as fast.
	Voice = { Ids = click, Pitch = 1.25, Spread = 0.25 },
	-- Bass and drums at the speed of a last minute; the bell is the increment.
	Awakening = {
		Bpm = 172,
		Tracks = {
			{ Id = 9120871244, Volume = 0.5, Pitch = 1.6, Lines = { "x.........x.....", "x.........x..x.." } },
			{ Id = 9126267420, Volume = 0.42, Pitch = 1.25, Lines = { "....x.......x...", "....x..x....x..x" } },
			{ Id = 9119717523, Volume = 0.22, Pitch = 2, Lines = { "x.xxx.xxx.xxx.xx" } },
			{
				Id = 9119661508,
				Volume = 0.45,
				Pitch = 1.2,
				Notes = MINOR,
				Lines = { "1.....1..1......", "1.....1..3......", "4.....4..4......", "3.....2..1......" },
			},
			{
				Id = 9113804436,
				Volume = 0.16,
				Pitch = 1.8,
				Notes = MINOR,
				Lines = { "5..6..8...6.....", "................", "4..6..7...6..5..", "................" },
			},
		},
	},

	Click = fight({ { Ids = click, Pitch = 1.6, Volume = 0.6 } }, 40, 0.1),
	M1_1 = fight({ { Ids = swing, Pitch = 1.7, Volume = 0.35, Delay = 0.09 } }),
	M1_2 = fight({ { Ids = swing, Pitch = 1.85, Volume = 0.35, Delay = 0.09 } }),
	M1_3 = fight({ { Ids = swing, Pitch = 1.5, Volume = 0.4, Delay = 0.1 } }),
	M1_4 = fight({ { Ids = swing, Pitch = 1.2, Volume = 0.6, Delay = 0.14 } }),
	Parry = fight({ { Ids = wood, Pitch = 1.4 }, { Ids = clang, Pitch = 1.5, Volume = 0.7 }, { Ids = click } }, 140, 0),
	TimeEdge = fight(
		{ { Ids = click, Pitch = 2.1 }, { Ids = swing, Pitch = 2.3, Volume = 0.5, Delay = 0.02 } },
		nil,
		0
	),

	-- Takes, takes, takes.
	Takes = fight({
		{ Ids = click, Pitch = 1.1, Delay = 0.02 },
		{ Ids = click, Pitch = 1.3, Delay = 0.12 },
		{ Ids = click, Pitch = 1.5, Delay = 0.22 },
	}, 110, 0),
	TakesPull = fight({ { Ids = wood, Pitch = 1.1, Volume = 0.9 }, { Ids = whoosh, Pitch = 1.7, Volume = 0.45 } }, 110),
	TakesBehind = fight({ { Ids = click, Pitch = 1.1 }, { Ids = click, Pitch = 0.9, Delay = 0.1 } }, 90, 0),
	KingToss = fight({ { Ids = swing, Pitch = 0.9, Volume = 0.6, Delay = 0.2 } }),
	KingTossHold = fight({ { Ids = wood, Pitch = 0.9 } }),
	KingTossThrow = fight({ { Ids = whoosh, Pitch = 0.75, Volume = 0.9 } }, 130),
	SpareKing = fight({
		{ Ids = bell, Pitch = 2.8, Volume = 0.3 },
		{ Ids = swing, Pitch = 1.4, Volume = 0.5, Delay = 0.08 },
	}),
	CoinRolls = fight(run(bell, 7, 0.07, 2.4, 3.1, 0.16), 60, 0),
	BulletBrawl = fight({
		{ Ids = wood, Pitch = 1.7, Volume = 0.5, Delay = 0.06 }, -- his neck
		{ Ids = wood, Pitch = 1.5, Volume = 0.5, Delay = 0.15 },
	}, 110),
	BrawlTick = fight({ { Ids = click, Volume = 0.7 }, { Ids = punch, Volume = 0.4, Pitch = 1.4 } }, 100, 0.02),
	BrawlLast = fight({ { Ids = drum }, { Ids = swing, Pitch = 0.8 }, { Ids = bell, Pitch = 2, Volume = 0.3 } }, 150),
	Increment = fight(
		{ { Ids = bell, Pitch = 1.5, Volume = 0.5 }, { Ids = bell, Pitch = 2, Volume = 0.5, Delay = 0.09 } },
		90,
		0
	),
	-- Two clicks, eight frames apart. The first is all the warning there is.
	Premove = fight({ { Ids = click, Pitch = 1.5 }, { Ids = click, Pitch = 1.9, Delay = 0.133 } }, 110, 0),
	PremoveKick = fight({ { Ids = swing, Pitch = 1, Volume = 0.8, Delay = 0.05 } }),
	-- One bar of a lounge waltz: his three steps are its three beats.
	KingWalk = fight({
		{ Ids = low, Pitch = 1.2, Volume = 0.5, Delay = 0.1 },
		{ Ids = bell, Pitch = 1, Volume = 0.3, Delay = 0.27 },
		{ Ids = bell, Pitch = 1.26, Volume = 0.25, Delay = 0.27 },
		{ Ids = bell, Pitch = 1, Volume = 0.3, Delay = 0.43 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.25, Delay = 0.43 },
		{ Ids = bell, Pitch = 2, Volume = 0.2, Delay = 0.6 },
	}, 90, 0),
	KingWalkStep = fight({ { Ids = click, Pitch = 1.8, Volume = 0.7 } }, 80),

	ArrowStorm = fight({ { Ids = whoosh, Pitch = 1.5, Volume = 0.3 } }, 110),
	Scribble = fight({ { Ids = swing, Pitch = 2.4, Volume = 0.35 } }, 80),
	ArrowStormFan = fight(run(swing, 8, 0.03, 1.9, 2.8, 0.22), 120, 0),
	ArrowZip = fight({ { Ids = whoosh, Pitch = 2, Volume = 0.5 }, { Ids = click, Pitch = 1.4, Volume = 0.4 } }, 160, 0),
	KingLaunch = fight({ { Ids = riser, Pitch = 1.8, Volume = 0.45 } }, 140),
	KingWhistle = fight(
		{ { Ids = bell, Pitch = 2.2, Volume = 0.22 }, { Ids = whoosh, Pitch = 1.5, Volume = 0.3 } },
		180,
		0
	),
	KingBursts = fight({
		{ Ids = drum, Pitch = 0.8 },
		{ Ids = glass, Pitch = 0.8, Volume = 0.6 },
		{ Ids = crack, Volume = 0.8 },
		{ Ids = bell, Pitch = 0.7, Volume = 0.5 },
	}, 240),
	Hyperbullet = fight({ { Ids = click, Pitch = 0.8 }, { Ids = low, Pitch = 1.3, Volume = 0.5 } }, 140),
	HyperTick = fight({ { Ids = click, Volume = 0.7 }, { Ids = punch, Pitch = 1.3, Volume = 0.5 } }, 130, 0.02),
	HyperLast = fight({ { Ids = drum, Pitch = 0.9 }, { Ids = crack }, { Ids = bell, Pitch = 1, Volume = 0.4 } }, 200),
	MouseSlip = fight({ { Ids = click, Pitch = 1.2 }, { Ids = low, Pitch = 2.2, Volume = 0.4, Delay = 0.06 } }, 100, 0),
	SlipPop = fight({
		{ Ids = wood, Pitch = 1.9 },
		{ Ids = drum, Pitch = 1.4, Volume = 0.6 },
		{ Ids = glass, Pitch = 1.6, Volume = 0.3 },
	}, 140),

	-- Emotes.
	Can = fight(
		{ { Ids = clang, Pitch = 2.4, Volume = 0.25 }, { Ids = swing, Pitch = 2.8, Volume = 0.3, Delay = 0.05 } },
		50
	),
	Sip = fight(
		{ { Ids = swing, Pitch = 3, Volume = 0.25 }, { Ids = swing, Pitch = 3.3, Volume = 0.25, Delay = 0.2 } },
		40
	),
	Catch = fight({ { Ids = wood, Pitch = 1.8, Volume = 0.6 } }, 60),
	Drops = fight(
		{ { Ids = wood, Pitch = 1.3, Volume = 0.6 }, { Ids = wood, Pitch = 1.6, Volume = 0.4, Delay = 0.14 } },
		60
	),

	-- His domain.
	ClockPress = {
		Group = "World",
		Range = 200,
		PitchSpread = 0.03,
		Layers = { { Ids = wood, Pitch = 1.2 }, { Ids = click, Pitch = 1 } },
	},
	ClockIdle = {
		Group = "World",
		Range = 200,
		PitchSpread = 0,
		Layers = { { Ids = clang, Pitch = 0.6, Volume = 0.5 }, { Ids = low, Pitch = 1.6, Volume = 0.6 } },
	},
	FlagFalls = {
		Group = "World",
		Range = 260,
		PitchSpread = 0,
		Layers = {
			{ Ids = bell, Pitch = 0.6, Volume = 0.8 },
			{ Ids = wood, Pitch = 0.6, Volume = 1 },
			{ Ids = low, Pitch = 0.8, Volume = 0.8, Delay = 0.06 },
		},
	},
	ClockTick = {
		Group = "World",
		Range = 220,
		PitchSpread = 0,
		Layers = { { Ids = click, Pitch = 0.8, Volume = 0.4 } },
	},
	DomeShuts = {
		Group = "World",
		Range = 240,
		PitchSpread = 0,
		Layers = {
			{ Ids = wood, Pitch = 0.5 },
			{ Ids = glass, Pitch = 0.6, Volume = 0.5 },
			{ Ids = drum, Pitch = 1, Volume = 0.6 },
		},
	},

	-- His scenes.
	ScenePhones = scene({
		{ Ids = swing, Pitch = 1.1, Volume = 0.35 },
		{ Ids = click, Pitch = 0.7, Volume = 0.5, Delay = 0.3 },
	}),
	SceneHeart = scene({ { Ids = wood, Pitch = 0.5, Volume = 0.6 }, { Ids = low, Pitch = 1, Volume = 0.6 } }),
	SceneSlap = scene({ { Ids = wood, Pitch = 0.8 }, { Ids = clang, Pitch = 0.7, Volume = 0.7 }, { Ids = drum } }),
	SceneTick = scene({ { Ids = click, Pitch = 0.9 }, { Ids = wood, Pitch = 1.5, Volume = 0.3 } }),
	SceneRush = scene({ { Ids = riser, Pitch = 1.3, Volume = 0.8 }, { Ids = whoosh, Pitch = 0.5, Volume = 0.6 } }),
	SceneWhisper = scene(run(swing, 14, 0.07, 1.4, 3.2, 0.2)),
	SceneOrgan = scene({
		{ Ids = low, Pitch = 0.75, Volume = 1 },
		{ Ids = bell, Pitch = 0.375, Volume = 0.55 },
		{ Ids = bell, Pitch = 0.56, Volume = 0.35 },
	}),
	SceneTicks = scene(run(click, 24, 0.047, 0.8, 1.9, 0.4)),
	SceneBeat = scene({
		{ Ids = wood, Pitch = 1 },
		{ Ids = bell, Pitch = 1, Volume = 0.5 },
		{ Ids = drum, Volume = 0.7 },
	}),
	SceneRoom = scene({ { Ids = crowd, Pitch = 0.7, Volume = 0.12 } }),
	SceneSip = scene({
		{ Ids = swing, Pitch = 2.9, Volume = 0.4 },
		{ Ids = swing, Pitch = 3.2, Volume = 0.4, Delay = 0.16 },
	}),
	SceneStep = scene({ { Ids = wood, Pitch = 0.6, Volume = 0.5 } }),
	SceneSqueaks = scene(run(swing, 15, 0.03, 2, 3.2, 0.3)),
	SceneDrop = scene({
		{ Ids = drum, Pitch = 0.7 },
		{ Ids = low, Pitch = 0.75 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.35 },
	}),
	SceneTakesKing = scene({
		{ Ids = wood, Pitch = 1.1, Volume = 0.7 },
		{ Ids = wood, Pitch = 1.3, Volume = 0.4, Delay = 0.08 },
	}),
	SceneTurns = scene({
		{ Ids = whoosh, Pitch = 1.1, Volume = 0.8 },
		{ Ids = whoosh, Pitch = 0.9, Volume = 0.65, Delay = 0.18 },
		{ Ids = whoosh, Pitch = 0.7, Volume = 0.5, Delay = 0.42 },
	}),
	SceneCatch = scene({ { Ids = wood, Pitch = 0.8 }, { Ids = drum, Pitch = 1.1, Volume = 0.7 } }),
	SceneCheer = scene({ { Ids = cheer, Pitch = 1 }, { Ids = crowd, Pitch = 1, Volume = 0.7 } }),
}
