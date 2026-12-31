--!strict
--[[
	Anna's sounds: a real cow, a real cow bell and real hooves; the rest is wood. Everything friendly goes up, and the cow has the last
	word. Ids: free sounds by Pro Sound Effects (Roblox user 7462895450), looked up in the public Creator Store on 31-12-2026:
	the cow is "Bull Bellows" (tagged Moo; "complaining, uneasy"), the bell "Giant Cow Bell Bursts Of Thin Tin Rattling" and "Shop Door
	Bell Big Cowbell- Like Deeper Tone", the hooves "Donkey Footsteps", then "Whistle Calling", "Water Splash Floor", "Plastic Water
	Jug Glugs", "Birds Peaceful". The others: as in Sound/Library. Nobody has heard these mixes yet: change them by ear.
]]

local moo = { 9113626093, 9113626094, 9113625914 }
local shortMoo = { 9113628042, 9113628670 }
local longMoo = { 9113628205 }
local rattle = { 9114575782, 9114575812, 9114575950 }
local dong = { 9125934750 }
local hooves = { 9114127036, 9114127151, 9114128509 }
local whistle = { 9120675904, 9120675895, 9120676127 }
local splash, glug, birds = { 9120588875 }, { 9117642432 }, { 9113444532 }

local click, wood, bell = { 9119717523 }, { 9126267420 }, { 9113804436 }
local drum, low, riser = { 9120871244 }, { 9119661508 }, { 9113804573 }
local crack = { 9125869797, 9125869504 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local cheer = { 9112766176 }
local punch = { 9117969584, 9117969687, 9117969717, 9117969878 }

local function fight(layers: { any }, range: number?, spread: number?): any
	return { Group = "Fight", Range = range, PitchSpread = spread, Layers = layers }
end
local function scene(layers: { any }): any
	return { Group = "Scene", Range = 300, PitchSpread = 0, Layers = layers }
end
local function world(layers: { any }, range: number?): any
	return { Group = "World", Range = range or 300, PitchSpread = 0, Layers = layers }
end
-- A swing of the bell: air, and the clapper that comes late.
local function rings(pitch: number, delay: number): any
	return fight({
		{ Ids = swing, Pitch = pitch, Volume = 0.4, Delay = delay },
		{ Ids = rattle, Pitch = pitch * 1.2, Volume = 0.12, Delay = delay + 0.03 },
	})
end
-- And what it says when it has met somebody.
local function dongs(pitch: number, volume: number): any
	return fight(
		{ { Ids = dong, Pitch = pitch, Volume = volume }, { Ids = wood, Pitch = 0.9, Volume = 0.4 } },
		110,
		0.06
	)
end
local function heads(pitch: number, delay: number): any
	return fight({
		{ Ids = whoosh, Pitch = pitch, Volume = 0.45, Delay = delay },
		{ Ids = rattle, Pitch = 1.1, Volume = 0.12, Delay = delay },
	})
end

local NOTES = { 0, 2, 4, 7, 9, 12, 14, 16, 19 }

return {
	Voice = { Ids = wood, Pitch = 2, Spread = 0.24 },
	-- A tune to walk behind cows to: a bell has it, wood keeps the step, and the bass has four stomachs.
	Awakening = {
		Bpm = 126,
		Tracks = {
			{ Id = 9120871244, Volume = 0.5, Pitch = 1, Lines = { "x.....x.x.....x.", "x.....x.x...x.x." } },
			{ Id = 9126267420, Volume = 0.34, Pitch = 1.8, Lines = { "..x.x...x.x.x...", "..x.x...x.x.x.xx" } },
			{ Id = 9119717523, Volume = 0.16, Pitch = 1.6, Lines = { "x.xxx.xxx.xxx.xx" } },
			{
				Id = 9119661508,
				Volume = 0.45,
				Pitch = 0.9,
				Notes = NOTES,
				Lines = { "1.....1.4.....4.", "2.....2.4.....4.", "1.....1.5.....5.", "4.....4.1...1..." },
			},
			{
				Id = 9113804436,
				Volume = 0.2,
				Pitch = 1,
				Notes = NOTES,
				Lines = { "6.5.4.5.6.6.6...", "5.5.5...6.8.8...", "6.5.4.5.6.6.6.6.", "5.5.6.5.4......." },
			},
		},
	},

	-- The bell
	M1_1 = rings(1.15, 0.08),
	M1_2 = rings(1.05, 0.08),
	M1_3 = rings(0.95, 0.1),
	M1_4 = rings(0.8, 0.14),
	M1_Uppercut = rings(1, 0.12),
	M1_Downslam = rings(0.8, 0.14),
	M1_1Hit = dongs(1.3, 0.4),
	M1_2Hit = dongs(1.2, 0.4),
	M1_3Hit = dongs(1.1, 0.5),
	M1_4Hit = dongs(0.85, 0.8),
	M1_UppercutHit = dongs(1, 0.6),
	M1_DownslamHit = dongs(0.8, 0.7),
	-- The cow
	["M1_1:Riding"] = heads(1.3, 0.12),
	["M1_2:Riding"] = heads(1.2, 0.12),
	["M1_3:Riding"] = heads(1, 0.16),
	["M1_4:Riding"] = heads(0.8, 0.2),
	["M1_1:RidingHit"] = fight({ { Ids = drum, Pitch = 1.4, Volume = 0.5 } }),
	["M1_2:RidingHit"] = fight({ { Ids = drum, Pitch = 1.3, Volume = 0.5 } }),
	["M1_3:RidingHit"] = fight({ { Ids = drum, Pitch = 1.1, Volume = 0.6 } }),
	["M1_4:RidingHit"] = fight(
		{ { Ids = drum, Pitch = 0.8, Volume = 0.9 }, { Ids = shortMoo, Pitch = 1.2, Volume = 0.35 } },
		130
	),
	["M1_Uppercut:RidingHit"] = fight({ { Ids = drum, Pitch = 1, Volume = 0.7 } }),

	-- The Cow
	Whistle = fight({ { Ids = whistle, Volume = 0.7 } }, 140, 0.03),
	Gallop = fight({
		{ Ids = hooves, Pitch = 1.7, Volume = 0.8 },
		{ Ids = rattle, Pitch = 1, Volume = 0.3 },
		{ Ids = low, Pitch = 0.8, Volume = 0.4 },
	}, 120),
	TheCowHit = fight(
		{ { Ids = punch, Pitch = 0.7 }, { Ids = shortMoo, Pitch = 1.1, Volume = 0.5, Delay = 0.05 } },
		130
	),
	RunWall = fight({
		{ Ids = crack, Pitch = 0.7, Volume = 0.9 },
		{ Ids = drum, Pitch = 0.6, Volume = 0.9 },
		{ Ids = dong, Pitch = 0.7, Volume = 0.5, Delay = 0.03 },
	}, 160),
	Jumped = fight({ { Ids = bell, Pitch = 2.2, Volume = 0.3 } }, 60, 0),
	Snort = fight({ { Ids = whoosh, Pitch = 0.6, Volume = 0.5 }, { Ids = shortMoo, Pitch = 0.8, Volume = 0.35 } }, 100),
	HeadbuttHit = fight({
		{ Ids = drum, Pitch = 0.6 },
		{ Ids = dong, Pitch = 0.75, Volume = 0.7 },
		{ Ids = crack, Pitch = 0.9, Volume = 0.5 },
	}, 170, 0),

	-- What she has to say
	BreathIn = fight({ { Ids = riser, Pitch = 2.4, Volume = 0.35 } }, 80, 0),
	Moo = fight({ { Ids = moo, Volume = 1.3 }, { Ids = low, Pitch = 0.7, Volume = 0.6 } }, 200, 0.05),

	-- Knights
	KnightsCall = fight({
		{ Ids = wood, Pitch = 1.3, Volume = 0.5 },
		{ Ids = wood, Pitch = 1.6, Volume = 0.5, Delay = 0.09 },
	}, 90, 0),
	KnightsOut = fight(
		{ { Ids = whoosh, Pitch = 0.9, Volume = 0.7 }, { Ids = hooves, Pitch = 1.5, Volume = 0.6, Delay = 0.2 } },
		130
	),
	KnightLands = fight({ { Ids = wood, Pitch = 0.6, Volume = 0.8 }, { Ids = drum, Pitch = 1.2, Volume = 0.4 } }, 110),
	TwoKnightsHit = fight({ { Ids = wood, Pitch = 0.5 }, { Ids = drum, Pitch = 0.9, Volume = 0.6 } }, 130),
	FourKnightsHit = fight({ { Ids = wood, Pitch = 0.45 }, { Ids = drum, Pitch = 0.8, Volume = 0.6 } }, 140),

	-- Milk
	BucketUp = fight({ { Ids = glug, Pitch = 1.4, Volume = 0.4 } }, 60),
	BucketDown = fight(
		{ { Ids = wood, Pitch = 0.8, Volume = 0.6 }, { Ids = glug, Pitch = 1.2, Volume = 0.3, Delay = 0.05 } },
		80
	),
	Sip = fight({ { Ids = glug, Pitch = 1.7, Volume = 0.35 } }, 60, 0),
	Splash = fight({ { Ids = splash, Volume = 0.8 }, { Ids = wood, Pitch = 0.7, Volume = 0.4 } }, 110),
	ChurnLands = fight({ { Ids = dong, Pitch = 0.6, Volume = 0.8 }, { Ids = drum, Pitch = 0.7, Volume = 0.7 } }, 140),
	ChurnFalls = fight(
		{ { Ids = dong, Pitch = 0.5, Volume = 0.7 }, { Ids = splash, Pitch = 0.8, Volume = 0.9, Delay = 0.05 } },
		150
	),
	Wave = fight({ { Ids = splash, Pitch = 0.6 }, { Ids = whoosh, Pitch = 0.6, Volume = 0.8 } }, 150),
	MilkRoundHit = fight({ { Ids = splash, Pitch = 1.1, Volume = 0.8 } }, 110),

	-- The saddle
	HopOn = fight(
		{ { Ids = hooves, Pitch = 1.6, Volume = 0.6 }, { Ids = whoosh, Pitch = 1.5, Volume = 0.4, Delay = 0.12 } },
		90
	),
	Mounted = fight({
		{ Ids = dong, Pitch = 1.2, Volume = 0.5 },
		{ Ids = shortMoo, Pitch = 1.25, Volume = 0.35, Delay = 0.05 },
	}, 90, 0),
	HopOff = fight(
		{ { Ids = whoosh, Pitch = 1.6, Volume = 0.4 }, { Ids = wood, Pitch = 1, Volume = 0.4, Delay = 0.22 } },
		80
	),
	Thrown = fight({ { Ids = moo, Pitch = 1.15, Volume = 0.6 }, { Ids = rattle, Pitch = 1.3, Volume = 0.4 } }, 120),
	AirJump = fight(
		{ { Ids = bell, Pitch = 1.7, Volume = 0.35 }, { Ids = whoosh, Pitch = 1.6, Volume = 0.35 } },
		80,
		0.02
	),

	-- The hand
	Offer = fight(
		{ { Ids = bell, Pitch = 1.2, Volume = 0.3 }, { Ids = bell, Pitch = 1.5, Volume = 0.3, Delay = 0.1 } },
		70,
		0
	),
	OfferTaken = fight({ { Ids = bell, Pitch = 1.8, Volume = 0.35 } }, 70, 0),
	Claps = fight({ { Ids = wood, Pitch = 2.2, Volume = 0.35 } }, 60),
	HandsMeet = fight({
		{ Ids = wood, Pitch = 1.9, Volume = 0.6 },
		{ Ids = bell, Pitch = 1.2, Volume = 0.45, Delay = 0.05 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.45, Delay = 0.13 },
		{ Ids = bell, Pitch = 1.8, Volume = 0.5, Delay = 0.21 },
	}, 100, 0),

	-- The herd
	HerdBell = fight({ { Ids = rattle, Pitch = 1.1, Volume = 0.2 } }, 70),
	HerdComes = fight({
		{ Ids = low, Pitch = 0.5, Volume = 0.8 },
		{ Ids = hooves, Pitch = 1.2, Volume = 0.5, Delay = 0.1 },
		{ Ids = moo, Pitch = 0.9, Volume = 0.5, Delay = 0.1 },
	}, 170),
	Stampede = fight({
		{ Ids = hooves, Pitch = 1.9 },
		{ Ids = hooves, Pitch = 1.5, Delay = 0.07 },
		{ Ids = rattle, Pitch = 0.8, Volume = 0.6 },
		{ Ids = low, Pitch = 0.6 },
		{ Ids = drum, Pitch = 0.5, Volume = 0.7 },
	}, 220),
	StampedeHit = fight({ { Ids = punch, Pitch = 0.6 }, { Ids = drum, Pitch = 0.7, Volume = 0.8 } }, 150),
	MoonJump = fight({
		{ Ids = whoosh, Pitch = 0.5 },
		{ Ids = longMoo, Pitch = 1.4, Volume = 0.6 },
		{ Ids = bell, Pitch = 2, Volume = 0.3, Delay = 0.3 },
	}, 180, 0),
	MoonLands = fight({
		{ Ids = drum, Pitch = 0.45, Volume = 1.3 },
		{ Ids = crack, Pitch = 0.6, Volume = 0.8 },
		{ Ids = low, Pitch = 0.5 },
		{ Ids = dong, Pitch = 0.6, Volume = 0.6, Delay = 0.04 },
	}, 220, 0),

	-- The meadow
	Birds = { Group = "World", Range = 120, PitchSpread = 0, Layers = { { Ids = birds, Volume = 0.5 } } },
	LaneTrembles = world({
		{ Ids = rattle, Pitch = 1, Volume = 0.7 },
		{ Ids = low, Pitch = 0.6, Volume = 0.8 },
		{ Ids = hooves, Pitch = 1, Volume = 0.4, Delay = 0.3 },
	}),
	Lift = world({ { Ids = shortMoo, Pitch = 1.3, Volume = 0.5 }, { Ids = bell, Pitch = 1.8, Volume = 0.5 } }, 120),
	MeadowBreaks = world({ { Ids = crack, Pitch = 0.7, Volume = 0.6 }, { Ids = longMoo, Pitch = 0.8, Volume = 0.5 } }),

	-- Scenes
	SceneMoo = scene({ { Ids = longMoo, Volume = 1.2 }, { Ids = low, Pitch = 0.6, Volume = 0.6 } }),
	SceneShortMoo = scene({ { Ids = shortMoo, Pitch = 1.1, Volume = 0.8 } }),
	SceneHooves = scene({
		{ Ids = hooves, Pitch = 1.8 },
		{ Ids = hooves, Pitch = 1.5, Delay = 0.08 },
		{ Ids = low, Pitch = 0.6 },
	}),
	SceneBell = scene({ { Ids = dong, Pitch = 1, Volume = 0.8 } }),
	SceneBellBig = scene({ { Ids = dong, Pitch = 0.6, Volume = 1.2 }, { Ids = bell, Pitch = 0.5, Volume = 0.6 } }),
	Rises = scene({ { Ids = riser, Pitch = 1.2, Volume = 0.5 }, { Ids = low, Pitch = 0.6, Volume = 0.5 } }),
	PieceDown = scene({ { Ids = wood, Pitch = 0.7 }, { Ids = click, Pitch = 1, Volume = 0.6 } }),
	Hands = scene({ { Ids = wood, Pitch = 1.7, Volume = 0.7 } }),
	-- The heaviest thing in the game sits down.
	SitsDown = scene({
		{ Ids = drum, Pitch = 0.35, Volume = 1.4 },
		{ Ids = low, Pitch = 0.4 },
		{ Ids = crack, Pitch = 0.6, Volume = 0.7 },
		{ Ids = dong, Pitch = 0.6, Volume = 0.6, Delay = 0.06 },
		{ Ids = shortMoo, Pitch = 0.9, Volume = 0.6, Delay = 0.7 },
	}),
	Swings = scene({ { Ids = whoosh, Pitch = 0.7 }, { Ids = rattle, Pitch = 1, Volume = 0.4 } }),
	SceneSplash = scene({ { Ids = splash, Volume = 0.8 } }),
	Meadow = scene({ { Ids = birds, Volume = 0.7 } }),
	Win = scene({
		{ Ids = bell, Pitch = 1, Volume = 0.5 },
		{ Ids = bell, Pitch = 1.26, Volume = 0.5, Delay = 0.12 },
		{ Ids = bell, Pitch = 1.5, Volume = 0.6, Delay = 0.24 },
		{ Ids = shortMoo, Pitch = 1.1, Volume = 0.5, Delay = 0.5 },
		{ Ids = cheer, Volume = 0.35, Delay = 0.4 },
	}),

	-- Emotes
	BellNote = {
		Group = "World",
		Range = 90,
		PitchSpread = 0,
		Layers = { { Ids = dong, Pitch = 1.2, Volume = 0.6 }, { Ids = bell, Pitch = 1.2, Volume = 0.4 } },
	},
	Brush = { Group = "World", Range = 60, PitchSpread = 0.1, Layers = { { Ids = swing, Pitch = 0.7, Volume = 0.3 } } },
	Munch = { Group = "World", Range = 60, PitchSpread = 0.15, Layers = { { Ids = click, Pitch = 0.7, Volume = 0.4 } } },
	SmallMoo = {
		Group = "World",
		Range = 90,
		PitchSpread = 0.05,
		Layers = { { Ids = shortMoo, Pitch = 1.2, Volume = 0.6 } },
	},
}
