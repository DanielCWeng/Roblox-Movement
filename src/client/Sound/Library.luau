--!strict
--[[
	Library: the shared sounds by name. Characters add their own in client/Characters/<Id>/Sounds.luau.

	Ids: free sounds by Pro Sound Effects (Roblox user 7462895450), each looked up on its public page
	create.roblox.com/store/asset/<id> in December 2026. Nobody has heard them yet: choose by ear, change freely.
	Several ids: one is picked at random, never the same twice in a row. Layers play together.
]]

export type Layer = { Ids: { number }, Volume: number?, Pitch: number?, Delay: number? }
export type Sound = { Group: string, Range: number?, PitchSpread: number?, Rank: string?, Layers: { Layer } }

local punch = { 9117969584, 9117969687, 9117969717, 9117969878 }
local swing = { 9120728815, 9120728883, 9120729007 }
local whoosh = { 9120704978, 9120704709, 9126229255 }
local clang = { 9119072660, 9119072674, 9119747138 }
local crack = { 9125869797, 9125869504 }
local click = { 9119717523 }
local wood = { 9126267420 }

local Library: { [string]: Sound } = {
	-- Hits: a crack you notice, a body you feel, wood because everything here is a chess piece.
	HitTiny = {
		Group = "Fight",
		Layers = { { Ids = punch, Volume = 0.6 }, { Ids = wood, Volume = 0.35, Pitch = 1.3 } },
	},
	HitLight = {
		Group = "Fight",
		Layers = { { Ids = punch, Volume = 0.8 }, { Ids = wood, Volume = 0.45, Pitch = 1.1 } },
	},
	HitMedium = {
		Group = "Fight",
		Layers = { { Ids = punch }, { Ids = { 9118612665 }, Volume = 0.5 }, { Ids = wood, Volume = 0.5, Pitch = 0.9 } },
	},
	HitHeavy = {
		Group = "Fight",
		Range = 160,
		Layers = {
			{ Ids = crack, Volume = 0.8 },
			{ Ids = { 9119661508 }, Volume = 0.8, Delay = 0.02 },
			{ Ids = { 9120871244 }, Volume = 0.6 },
		},
	},
	Blocked = {
		Group = "Fight",
		Layers = { { Ids = wood, Volume = 0.8, Pitch = 0.8 }, { Ids = clang, Volume = 0.25 } },
	},
	Parry = {
		Group = "Fight",
		Range = 140,
		PitchSpread = 0.02,
		Layers = { { Ids = clang, Pitch = 1.25 }, { Ids = click } },
	},
	GuardBreak = { Group = "Fight", Range = 140, Layers = { { Ids = { 9114591515 } }, { Ids = crack, Volume = 0.6 } } },

	Swing = { Group = "Fight", Layers = { { Ids = swing, Volume = 0.45 } } },
	SwingHeavy = { Group = "Fight", Layers = { { Ids = swing, Volume = 0.7, Pitch = 0.8 } } },
	Dash = { Group = "Fight", Layers = { { Ids = whoosh, Volume = 0.55 } } },
	AirJump = {
		Group = "Fight",
		Layers = { { Ids = whoosh, Volume = 0.4, Pitch = 1.4 }, { Ids = wood, Volume = 0.35, Pitch = 1.5 } },
	},
	PerfectDodge = { Group = "Fight", Layers = { { Ids = whoosh, Pitch = 0.6 }, { Ids = click, Volume = 0.8 } } },
	BodyFall = { Group = "Fight", Layers = { { Ids = { 9113480915 }, Volume = 0.7 } } },
	Wall = { Group = "Fight", Layers = { { Ids = { 9113502506 } }, { Ids = crack, Volume = 0.5 } } },

	KnockOut = {
		Group = "Fight",
		Rank = "Decisive",
		Range = 200,
		PitchSpread = 0,
		Layers = {
			{ Ids = { 9120871244 } },
			{ Ids = click, Delay = 0.12 },
			{ Ids = { 9113804436 }, Volume = 0.4, Delay = 0.12 },
		},
	},
	-- For whoever did it, on top: three notes that go up.
	Triumph = {
		Group = "Interface",
		Rank = "Decisive",
		PitchSpread = 0,
		Layers = {
			{ Ids = { 9113804436 }, Volume = 0.35, Pitch = 1, Delay = 0.1 },
			{ Ids = { 9113804436 }, Volume = 0.4, Pitch = 1.26, Delay = 0.2 },
			{ Ids = { 9113804436 }, Volume = 0.5, Pitch = 1.5, Delay = 0.3 },
		},
	},
	-- A whole combo has landed: two of them, quicker.
	ComboDone = {
		Group = "Interface",
		PitchSpread = 0,
		Layers = {
			{ Ids = { 9113804436 }, Volume = 0.4, Pitch = 1.26 },
			{ Ids = { 9113804436 }, Volume = 0.5, Pitch = 1.68, Delay = 0.09 },
		},
	},
	Awaken = {
		Group = "Fight",
		Range = 250,
		Layers = { { Ids = { 9119661508 } }, { Ids = { 9113804573 }, Volume = 0.6 } },
	},

	WoodFall = {
		Group = "Fight",
		Layers = { { Ids = wood, Pitch = 0.6 }, { Ids = { 9120871244 }, Volume = 0.4, Pitch = 1.3 } },
	},
	Rumble = { Group = "Fight", Range = 160, Layers = { { Ids = { 9119661508 }, Volume = 0.8, Pitch = 0.6 } } },

	-- For scenes.
	Relay = { Group = "Scene", PitchSpread = 0, Layers = { { Ids = click, Volume = 0.9, Pitch = 0.7 } } },
	Shutter = {
		Group = "Scene",
		PitchSpread = 0,
		Layers = { { Ids = click, Pitch = 1.3 }, { Ids = click, Pitch = 0.9, Delay = 0.06 } },
	},
	ClockSlap = {
		Group = "Scene",
		Range = 300,
		PitchSpread = 0,
		Layers = { { Ids = wood, Pitch = 0.7 }, { Ids = click, Pitch = 0.9 }, { Ids = { 9120871244 }, Volume = 0.5 } },
	},
	SceneImpact = {
		Group = "Scene",
		Range = 400,
		PitchSpread = 0,
		Layers = {
			{ Ids = { 9120871244 }, Pitch = 0.7 },
			{ Ids = { 9119661508 }, Pitch = 0.7 },
			{ Ids = wood, Pitch = 0.45 },
			{ Ids = crack, Volume = 0.7, Delay = 0.02 },
		},
	},
	Riser = {
		Group = "Scene",
		PitchSpread = 0,
		Layers = { { Ids = { 9113804573 }, Volume = 0.5, Pitch = 0.6 }, { Ids = whoosh, Volume = 0.4, Pitch = 0.5 } },
	},
	-- The three parts of a big moment, for Stage.Swell: what builds, and what is left of the blow.
	SwellBeat = {
		Group = "Scene",
		PitchSpread = 0,
		Layers = {
			{ Ids = { 9119661508 }, Volume = 0.5, Pitch = 0.8 },
			{ Ids = whoosh, Volume = 0.3, Pitch = 0.6 },
		},
	},
	SceneTail = {
		Group = "Scene",
		Range = 300,
		PitchSpread = 0,
		Layers = {
			{ Ids = { 9119661508 }, Volume = 0.8, Pitch = 0.45 },
			{ Ids = { 9114221862 }, Volume = 0.35, Pitch = 0.7, Delay = 0.25 },
			{ Ids = { 9120871244 }, Volume = 0.3, Pitch = 0.5, Delay = 0.45 },
		},
	},
	BoardClack = { Group = "Scene", PitchSpread = 0.05, Layers = { { Ids = wood, Volume = 0.8, Pitch = 0.9 } } },
	BoardGroan = {
		Group = "Scene",
		PitchSpread = 0,
		Layers = { { Ids = { 9119661508 }, Pitch = 0.5 }, { Ids = wood, Pitch = 0.3 }, { Ids = crack, Volume = 0.4 } },
	},
	Footstep = { Group = "Scene", Layers = { { Ids = wood, Volume = 0.4, Pitch = 0.7 } } },
	Laughter = { Group = "Scene", Range = 120, Layers = { { Ids = { 9112766176 }, Volume = 0.7, Pitch = 1.15 } } },
	SoftThump = { Group = "Scene", Range = 160, Layers = { { Ids = { 9120871244 }, Pitch = 1.1 } } },
	TaDa = {
		Group = "Scene",
		Range = 160,
		PitchSpread = 0,
		Layers = {
			{ Ids = { 9113804436 }, Volume = 0.5, Pitch = 1 },
			{ Ids = { 9113804436 }, Volume = 0.6, Pitch = 1.33, Delay = 0.12 },
			{ Ids = { 9113804436 }, Volume = 0.5, Pitch = 1.68, Delay = 0.12 },
		},
	},
	SceneNote = { Group = "Scene", PitchSpread = 0, Layers = { { Ids = { 9113804436 }, Volume = 0.5, Pitch = 0.5 } } },

	Debris = { Group = "World", Layers = { { Ids = { 9114221862 }, Volume = 0.6 } } },
	WoodBreak = { Group = "World", Layers = { { Ids = { 9120871244 }, Volume = 0.8 }, { Ids = crack, Volume = 0.4 } } },
	GlassBreak = { Group = "World", Layers = { { Ids = { 9114591515 }, Volume = 0.8 } } },
	Bell = { Group = "World", Range = 400, PitchSpread = 0, Layers = { { Ids = { 9113804436 } } } },

	-- Interface: small wooden and paper things. The clock's click is the signature sound of the game.
	Press = { Group = "Interface", Layers = { { Ids = click, Volume = 0.5 } } },
	Choose = { Group = "Interface", Layers = { { Ids = wood, Volume = 0.6 }, { Ids = click, Volume = 0.4 } } },
	Refused = { Group = "Interface", PitchSpread = 0, Layers = { { Ids = wood, Volume = 0.4, Pitch = 0.6 } } },
	-- Four pieces put down in another order, and put back.
	Shuffled = {
		Group = "Interface",
		PitchSpread = 0,
		Layers = {
			{ Ids = whoosh, Volume = 0.3, Pitch = 1.2 },
			{ Ids = wood, Volume = 0.7, Pitch = 0.9, Delay = 0.36 },
			{ Ids = wood, Volume = 0.7, Pitch = 1.2, Delay = 0.41 },
			{ Ids = wood, Volume = 0.7, Pitch = 1, Delay = 0.46 },
			{ Ids = wood, Volume = 0.7, Pitch = 1.35, Delay = 0.51 },
		},
	},
	Sorted = {
		Group = "Interface",
		PitchSpread = 0,
		Layers = {
			{ Ids = wood, Volume = 0.45, Pitch = 1.1, Delay = 0.36 },
			{ Ids = click, Volume = 0.35, Pitch = 1.2, Delay = 0.5 },
		},
	},
	Ready = { Group = "Interface", PitchSpread = 0, Layers = { { Ids = click, Volume = 0.35, Pitch = 1.4 } } },
	Cheer = { Group = "World", Range = 200, Layers = { { Ids = { 9112766176 }, Volume = 0.6 } } },
	Crowd = { Group = "World", Range = 90, Layers = { { Ids = { 9120974515 }, Volume = 0.3 } } },
}

return Library
