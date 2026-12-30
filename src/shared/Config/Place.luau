--!strict
--[[
	Place: the plan of the map in numbers. The place itself is described in docs/v3/MAP.md and built by server/World.
	Studs. x is east, z is south, so north is negative z. The table top, where people walk, is y = 0.
]]

local Place = {}

Place.Empty = false -- for tests of the fight: true builds nothing but the table and the Board
Place.Seed = 64 -- everything that looks thrown together is thrown the same way on every server

-- Colours only the map has. The others are those of Config.Art; how they are shaded: shared/MapKit/Paint.
Place.Paints = {
	Plaster = { 226, 232, 236 }, -- the Cold Room
	Lamp = { 255, 218, 158 }, -- warm light
	ColdLamp = { 214, 234, 255 },
	Vary = 0.08, -- how far neighbouring boards may differ, as a share towards Ivory or Ink
}

-- Where the dots of a domino are, from the middle of its half: -1 to 1.
Place.Pips = {
	[0] = {},
	{ { 0, 0 } },
	{ { -1, -1 }, { 1, 1 } },
	{ { -1, -1 }, { 0, 0 }, { 1, 1 } },
	{ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } },
	{ { -1, -1 }, { 1, -1 }, { 0, 0 }, { -1, 1 }, { 1, 1 } },
	{ { -1, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 1, 1 } },
}

Place.Table = {
	HalfSize = 204, -- middle to the rim; the table is a square
	RimHeight = 6,
	RimWidth = 8,
	WallHeight = 160, -- the invisible wall stands on the rim
	Depth = 6, -- under all the thin squares and mats, so that nobody falls through a floor of half a stud
	FallY = -10, -- below this you are off the map: a K.O.
}

-- Footprints: middle, size, tallest walkable height. Roads between them are at least 14 wide.
export type District = { Name: string, At: { number }, Size: { number }, Top: number }
Place.Districts = {
	Board = { Name = "The Board", At = { 0, 0 }, Size = { 112, 112 }, Top = 0 },
	ClockTower = { Name = "Flagfall Tower", At = { 0, -96 }, Size = { 26, 26 }, Top = 56 },
	TournamentHall = { Name = "The Playing Hall", At = { -118, -116 }, Size = { 80, 60 }, Top = 22 },
	StudioRow = { Name = "Studio Row", At = { 142, -118 }, Size = { 104, 44 }, Top = 30 },
	TrophyHall = { Name = "The Trophy Rotunda", At = { 146, -14 }, Size = { 56, 56 }, Top = 18 },
	BookStacks = { Name = "Opening Theory", At = { -146, 0 }, Size = { 60, 96 }, Top = 26 },
	ColdHall = { Name = "The Cold Room", At = { -138, 126 }, Size = { 56, 44 }, Top = 16 },
	Park = { Name = "Stone Table Park", At = { -8, 134 }, Size = { 124, 100 }, Top = 9 },
	Training = { Name = "The Practice Bays", At = { 142, 116 }, Size = { 108, 84 }, Top = 0 },
} :: { [string]: District }

Place.Board = { Squares = 8, SquareSize = 12, FrameWidth = 8 }

-- Flagfall Tower: a terrace around the clock, its roof, the dials. The pendulum hangs in the gate below.
Place.Tower = { Terrace = 40, Roof = 56, DialWidth = 12.6 }
Place.Ribbon = { Height = 26 } -- from the highest book towards the roof of the Playing Hall

-- The secret room under the largest stone table: middle of its floor, inner size.
Place.Drawer = { At = { -51, -18, 147 }, Size = { 22, 11, 16 } }

-- The Rook Express: a tram shaped like a rook on a straight line along z. Its line is the one dangerous street.
Place.Express = {
	X = 74,
	HalfWidth = 6,
	Height = 14,
	Length = 30,
	Tunnel = 40, -- how far it goes on behind the rim
	FromZ = -204,
	ToZ = 204,
	EverySeconds = 45,
	WarnSeconds = 3, -- bell, and the rails light up
	Speed = 90,
	Damage = 25,
	Launch = { Distance = 40, Height = 14 },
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

Place.Breakables = { ReturnSeconds = 25, WarnBeforeReturnSeconds = 1.5 }

-- Walls, columns, roofs, rails: whatever stands on a brittle bench (MapKit/Bench). Cut into panels by Core/Panels.
Place.Walls = {
	Strength = 2, -- blows: 1 from a skill or a slow body, 2 from a big skill or a fast body. A cracked panel needs one less
	HardThrow = { Speed = 42, Distance = 18 }, -- studs per second or studs: from either on a body goes through
	BigSkill = { Damage = 14, Launch = 18 }, -- a skill that hurts or throws this much counts as 2 as well
	BodyHole = { Wide = 4.6, Over = 2.6, Under = 2.4 }, -- what a body takes along, from its middle
	Bite = { 3.5, 4.8, 7 }, -- radius of what a blow of 1, 2 or 3 (a domain) takes
	Through = 3, -- walls one throw can go through
	CrackSeconds = 18,
	ReturnSeconds = 24, -- after the last blow
	QuietSeconds = 9, -- instead, when nobody is within Quiet studs
	Quiet = 70,
	GrowEvery = 0.3, -- seconds between two panels of the same wall
	WarnSeconds = 0.9, -- a panel is seen coming this long
	Margin = 1.2, -- studs around a panel that must be free of people
	Foresee = 0.35, -- seconds: where people will be by then must be free as well
	MostExtraParts = 300,
}
-- What comes down when fewer than Least of its supports stand (server/World/Collapse).
Place.Sections = {
	HallFront = { Least = 3 },
	Bandstand = { Least = 4 },
	CafeRoof = { Least = 2 },
	CreakSeconds = 0.8,
} :: { [string]: any }
Place.Craters = { Seconds = 16, Most = 14, Apart = 5, Radius = { 3.2, 5.5, 9 } }
-- Pawns that stand about to be thrown. Eight guard the streets to the Board.
Place.Throwables = {
	Damage = 10,
	Speed = 85,
	Range = 70,
	Stun = 40,
	PickUpRange = 6,
	NoEnemyWithin = 5,
	CarrySpeed = 0.5, -- of the usual: a slow walk, no sprint
	Height = 4,
	At = {
		{ -14, -61 },
		{ 14, -61 },
		{ -14, 61 },
		{ 14, 61 },
		{ -61, -14 },
		{ -61, 14 },
		{ 61, -14 },
		{ 61, 14 },
		{ -80, -90 },
		{ 86, -98 },
		{ 113, 2 },
		{ -106, 116 },
		{ -60, 78 },
		{ 84, 120 },
	},
}

-- A launched fighter hits something: once per launch.
Place.WallHit = { Damage = 3, ExtraDownFrames = 12, ThroughDamage = 4 }
Place.PunchThrough = { Reach = 3, Radius = 2 } -- studs in front of the body where a fist breaks what is flimsy
Place.DashThrough = { Speed = 45, Reach = 2.6 } -- studs per second from which flimsy things give way

-- In the arch under the Tower. Pivot and Length: studs above the street; Reach: of the bob, from its middle.
Place.Pendulum = {
	EverySeconds = 4,
	Degrees = 8.6,
	Pivot = 38,
	Length = 33.4,
	Reach = 3,
	Damage = 8,
	Push = { Distance = 14, Frames = 22 },
	AgainSeconds = 1,
}

-- The weights of the clock. Every Express sets one going: whoever stands on it rides up into the tower.
Place.TowerWeights =
	{ Size = { 5.6, 1, 3.4 }, At = { 0, 5.6 }, Low = 0.5, High = 18.5, UpSeconds = 5, StaySeconds = 8, DownSeconds = 5 }

-- Off the map: OutsideStuds behind the rim (inside the wall nobody sees), or below Table.FallY and not in the drawer.
Place.Rescue = { EverySeconds = 0.1, OutsideStuds = 3, DrawerSlack = 5, SearchStep = 6, SearchRings = 9 }

Place.CrookedRook = { Hits = 4, StraightSeconds = 60 }
Place.ColdLight = { ReadSeconds = 6 } -- how long one has to look at the writing: long enough to have come for it

-- A pawn's walk over the Board: from one edge to the other in one file, no faster than a pawn.
Place.Promotion = { LeastSeconds = 5, MostSeconds = 40 }
-- Small scenes in quiet corners. BackSeconds: how long what was done to them lasts.
Place.Riddles = { MateInOne = { -4, -178 }, Stalemate = { 178, -156 }, Resigned = { -146, 172 }, BackSeconds = 20 }

Place.Secrets = {
	"UnderTheTable",
	"TowerWeights",
	"WrongRook",
	"ColdLight",
	"LastPage",
	"Promotion",
	"MateInOne",
	"Stalemate",
	"Resigned",
}

Place.Budget = { Parts = 6000, InView = 2500, Lights = 24, ShadowLights = 2, Emitters = 30 }

-- What is too small to be missed isn't drawn from afar: at Effects "High" a cube is drawn up to StudsPerSide studs away
-- for each stud of its side, on "Low" (phones) four tenths of that (Art.Limits, Detail).
Place.FarDetail = {
	StudsPerSide = 125,
	Steps = { 40, 55, 75, 100, 135, 180, 240, 320 },
	Always = 420, -- what may be seen from farther than this is never switched
	Cell = 32, -- studs: the cubes whose parts come and go together
	Slack = 10,
	EverySeconds = 0.15,
	PerFrame = 250, -- parts
}

Place.Streaming = { MinRadius = 192, TargetRadius = 640 }

return Place
