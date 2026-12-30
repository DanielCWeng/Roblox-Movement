--!strict
--[[
	Place: the plan of the map in numbers. The place itself is described in docs/v3/MAP.md and built by server/World.
	Studs. x is east, z is south, so north is negative z. The table top, where people walk, is y = 0.
]]

local Place = {}

Place.Table = {
	HalfSize = 204, -- middle to the rim; the table is a square
	RimHeight = 6,
	RimWidth = 8,
	WallHeight = 160, -- the invisible wall stands on the rim
	FallY = -40, -- below this you are put back on the table
}

-- Footprints: middle, size, tallest walkable height. Roads between them are at least 14 wide.
export type District = { Name: string, At: { number }, Size: { number }, Top: number }
Place.Districts = {
	Board = { Name = "The Board", At = { 0, 0 }, Size = { 112, 112 }, Top = 0 },
	ClockTower = { Name = "Flagfall Tower", At = { 0, -96 }, Size = { 26, 26 }, Top = 62 },
	TournamentHall = { Name = "The Playing Hall", At = { -118, -116 }, Size = { 80, 60 }, Top = 22 },
	StudioRow = { Name = "Studio Row", At = { 142, -118 }, Size = { 104, 44 }, Top = 30 },
	TrophyHall = { Name = "The Trophy Rotunda", At = { 146, -14 }, Size = { 56, 56 }, Top = 18 },
	BookStacks = { Name = "Opening Theory", At = { -146, 0 }, Size = { 60, 96 }, Top = 26 },
	ColdHall = { Name = "The Cold Room", At = { -138, 126 }, Size = { 56, 44 }, Top = 16 },
	Park = { Name = "Stone Table Park", At = { -8, 134 }, Size = { 124, 100 }, Top = 9 },
	Training = { Name = "The Practice Bays", At = { 142, 116 }, Size = { 108, 84 }, Top = 0 },
} :: { [string]: District }

Place.Board = { Squares = 8, SquareSize = 12, FrameWidth = 8 }

-- The Rook Express: a tram shaped like a rook on a straight line along z. Its line is the one dangerous street.
Place.Express = {
	X = 74,
	HalfWidth = 6,
	FromZ = -204,
	ToZ = 204,
	EverySeconds = 45,
	WarnSeconds = 3, -- bell, and the rails light up
	Speed = 90,
	Damage = 25,
	Launch = { Distance = 40, Height = 14 },
	CreditSeconds = 5, -- whoever hit you last this recently gets the K.O.
	Stations = { { 62, 34 }, { 62, -52 } },
}

-- Feet of the spawn points, all looking at the middle.
Place.Spawns = {
	{ -40, -180 },
	{ 40, -180 },
	{ 100, -62 },
	{ 192, -60 },
	{ 192, 40 },
	{ 100, 56 },
	{ 50, 194 },
	{ -82, 190 },
	{ -190, 84 },
	{ -190, -70 },
	{ -96, -66 },
	{ -96, 70 },
}
Place.FirstSpawn = { 0, 62 } -- the very first time: on the edge of the board, tower straight ahead

Place.Training = {
	-- Four bays with a dummy each; a sparring partner waits in the last one.
	Bays = {
		{ At = { 116, 96 }, Dummy = "Stand" },
		{ At = { 168, 96 }, Dummy = "Block" },
		{ At = { 116, 138 }, Dummy = "Hit back" },
		{ At = { 168, 138 }, Dummy = "Sparring" },
	},
	BaySize = { 44, 34 },
}
Place.BoardDummy = { 0, -34 } -- the lone king on the Board that everybody hits first

Place.DuelBoards = { First = { 1500, 60, 0 }, Apart = 260, Size = 96, WallHeight = 60, StartApart = 36 }
Place.DomainSlots = { First = { -900, 1200, 0 }, Apart = 600, FloorRadius = 60, WallHeight = 80 }

Place.Breakables = { ReturnSeconds = 25, DebrisSeconds = 4, MaxFlyingPieces = 40, WarnBeforeReturnSeconds = 1.5 }
Place.Throwables =
	{ Damage = 10, Speed = 85, Range = 70, Stun = 40, PickUpRange = 6, NoEnemyWithin = 5, CarrySpeed = 0.8, Count = 14 }

-- A launched fighter hits something: once per launch.
Place.WallHit = { Damage = 3, ExtraDownFrames = 12, ThroughDamage = 4 }

-- In the arch under the Tower.
Place.Pendulum = { EverySeconds = 4, Damage = 8, Push = 14 }

Place.Secrets = { "UnderTheTable", "TowerWeights", "WrongRook", "ColdLight", "LastPage" }

Place.Budget = { Parts = 6000, InView = 2500, Lights = 24, ShadowLights = 2, Emitters = 30 }

Place.Streaming = { MinRadius = 192, TargetRadius = 640 }

return Place
