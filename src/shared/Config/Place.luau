--!strict
--[[
	Place: the plan of the map in numbers. The place itself is described in docs/v3/MAP.md and built by server/World.
	Studs. x is east, z is south, so north is negative z. The table top, where people walk, is y = 0.
]]

local Place = {}

local PLATFORM = -85 -- the floor of the subway

Place.Empty = false -- for tests of the fight: true builds nothing but the table and the Board
Place.Seed = 64 -- everything that looks thrown together is thrown the same way on every server

-- The colours of the map: those of Config.Art in a softer tone, so that a fighter is always the strongest thing in the picture
-- (docs/v3/ART.md, section 2; measured by `viewer contrast`). Shades: shared/MapKit/Paint.
Place.Paints = {
	Ivory = { 224, 217, 202 },
	Ebony = { 66, 63, 70 },
	Felt = { 106, 131, 117 },
	Brass = { 192, 165, 112 },
	Walnut = { 136, 114, 99 },
	Maple = { 188, 167, 139 },
	Flag = { 178, 120, 106 },
	Ink = { 104, 111, 130 },
	Mint = { 124, 170, 146 },
	Sky = { 146, 171, 187 },
	-- What one fights on: one ground for streets, one for blocks, and the squares of the Board. Light, and never grey: most
	-- clothes are dark or grey, and in the shade a grey of middle brightness is what they vanish on.
	Street = { 218, 204, 180 },
	Lawn = { 172, 193, 162 },
	Light = { 216, 208, 191 },
	Dark = { 154, 133, 117 },
	Plaster = { 214, 219, 223 }, -- the Cold Room
	Lamp = { 255, 218, 158 }, -- warm light
	ColdLamp = { 214, 234, 255 },
} :: { [string]: { number } }
Place.PaintVary = 0.05 -- how far neighbouring boards may differ, as a share towards Ivory or Ink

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
	HalfSize = 340, -- middle to the rim; the table is a square
	RimHeight = 12, -- a wall to throw people against
	RimWidth = 8,
	WallHeight = 160, -- the invisible wall stands on the rim
	Depth = 6, -- under all the thin squares and mats, so that nobody falls through a floor of half a stud
	FallY = -10, -- below this you are off the map: a K.O.
}

-- The streets lie like the files and ranks of a board: three rings of them around the Board, and every one goes right through from
-- rim to rim. Between them stand blocks one can run around. From, To: studs from the middle, to all four sides.
Place.Street = 32 -- no way between two houses is narrower
Place.Streets = {
	{ Name = "Avenue", From = 72, To = 112 },
	{ Name = "Back Street", From = 192, To = 232 },
	{ Name = "Rim Street", From = 308, To = 340 },
}

-- Footprints: middle, size, tallest walkable height. Open: nothing but floor and a few things. Turn: degrees by which a house is
-- turned from looking south (+z). The first nine are the old town around the Board; the others stand in the outer ring, one
-- file each in server/World/Districts/Houses, and look at the Back Street.
export type District = {
	Name: string,
	At: { number },
	Size: { number },
	Top: number,
	Open: boolean?,
	Turn: number?,
}
Place.Districts = {
	Board = { Name = "The Board", At = { 0, 0 }, Size = { 144, 144 }, Top = 0, Open = true },
	ClockTower = { Name = "Flagfall Tower", At = { 0, -152 }, Size = { 26, 26 }, Top = 56 },
	TournamentHall = { Name = "The Playing Hall", At = { -152, -142 }, Size = { 80, 60 }, Top = 36 },
	StudioRow = { Name = "Studio Row", At = { 152, -144 }, Size = { 78, 62 }, Top = 40 },
	TrophyHall = { Name = "The Trophy Rotunda", At = { 152, -12 }, Size = { 76, 76 }, Top = 24 },
	BookStacks = { Name = "Opening Theory", At = { -144, -1 }, Size = { 56, 96 }, Top = 36 },
	ColdHall = { Name = "The Cold Room", At = { -144, 142 }, Size = { 64, 60 }, Top = 24 },
	Park = { Name = "Stone Table Park", At = { 0, 152 }, Size = { 144, 80 }, Top = 5, Open = true },
	Training = { Name = "The Practice Bays", At = { 152, 152 }, Size = { 80, 80 }, Top = 0, Open = true },

	CardIndex = { Name = "The Card Index", At = { -270, -270 }, Size = { 76, 76 }, Top = 72 },
	Radio = { Name = "The Radio", At = { -152, -270 }, Size = { 80, 76 }, Top = 40 },
	TeaTin = { Name = "The Tea Tin", At = { -44, -270 }, Size = { 56, 76 }, Top = 56 },
	TissueBox = { Name = "The Tissue Box", At = { 44, -270 }, Size = { 56, 76 }, Top = 24 },
	Typewriter = { Name = "The Typewriter", At = { 152, -270 }, Size = { 80, 76 }, Top = 24 },
	ChessComputer = { Name = "The Chess Computer", At = { 270, -152 }, Size = { 76, 80 }, Top = 32, Turn = -90 },
	TrophyCase = { Name = "The Second Place Case", At = { 270, -44 }, Size = { 76, 56 }, Top = 40, Turn = -90 },
	Globe = { Name = "The Globe", At = { 270, 44 }, Size = { 76, 56 }, Top = 16, Turn = -90 },
	Suitcase = { Name = "The Suitcase", At = { 270, 152 }, Size = { 76, 80 }, Top = 40, Turn = -90 },
	BiscuitTin = { Name = "The Biscuit Tin", At = { 270, 270 }, Size = { 76, 76 }, Top = 32, Turn = 180 },
	Printer = { Name = "The Pairings Printer", At = { 152, 270 }, Size = { 80, 76 }, Top = 40, Turn = 180 },
	ShoeBox = { Name = "The Shoebox", At = { 44, 270 }, Size = { 56, 76 }, Top = 32, Turn = 180 },
	CashBox = { Name = "The Prize Fund", At = { -44, 270 }, Size = { 56, 76 }, Top = 40, Turn = 180 },
	Camera = { Name = "The Fair Play Camera", At = { -152, 270 }, Size = { 80, 76 }, Top = 48, Turn = 180 },
	DigitalClock = { Name = "The Digital Clock", At = { -270, 152 }, Size = { 76, 80 }, Top = 40, Turn = 90 },
	PencilPot = { Name = "The Pencil Pot", At = { -270, -44 }, Size = { 76, 56 }, Top = 48, Turn = 90 },
	Encyclopedia = { Name = "The Encyclopedia", At = { -270, -152 }, Size = { 76, 80 }, Top = 56, Turn = 90 },
	CardHouse = { Name = "The House of Cards", At = { 270, -270 }, Size = { 56, 30 }, Top = 58, Open = true },
} :: { [string]: District }

-- Rulers over the streets, from roof to roof: whoever is up there can stay up there. From and To: x, z; Y: where the feet are.
Place.Spans = {
	Width = 9,
	All = {
		{ From = { -152, -171 }, To = { -152, -233 }, Y = 36 }, -- the Playing Hall, the Radio
		{ From = { -258, -113 }, To = { -258, -67 }, Y = 48 }, -- the Encyclopedia, the Pencil Pot
		{ From = { 71, -262 }, To = { 113, -262 }, Y = 24 }, -- the Tissue Box, the Typewriter
		{ From = { 258, 191 }, To = { 258, 233 }, Y = 32 }, -- the Suitcase, the Biscuit Tin
		{ From = { 233, 262 }, To = { 191, 262 }, Y = 32 }, -- the Biscuit Tin, the Printer
		{ From = { 113, 262 }, To = { 71, 262 }, Y = 32 }, -- the Printer, the Shoebox
		{ From = { 17, 262 }, To = { -17, 262 }, Y = 32 }, -- the Shoebox, the Prize Fund
		{ From = { -71, 262 }, To = { -113, 262 }, Y = 40 }, -- the Prize Fund, the Camera
	},
}

Place.Board = {
	Squares = 8,
	SquareSize = 16,
	FrameWidth = 8,
	-- Four lamps of the study hang over it: At from the middle, along x and z. Whoever has a cord can swing from them.
	Lamps = { At = 36, Height = 35, Width = 9, CordTo = 150 },
}

-- Flagfall Tower: a terrace around the clock, its roof, the dials. The pendulum hangs in the gate below.
Place.Tower = { Terrace = 40, Roof = 56, DialWidth = 12.6, King = 38 } -- King: the one on top, over the bell
Place.Ribbon = { Height = 36, Width = 8 } -- from the highest book to the roof of the Playing Hall
-- Four rooks as tall as a door is wide look in at the Board from the corners of the houses. The crooked one is a secret; it leans
-- to the south, and from there one has to be able to hit it.
Place.CornerRooks = {
	Height = 12,
	At = { { -34, -118 }, { 34, -118 }, { 122, -64 }, { -120, 58 } },
	Crooked = 4,
}

-- Stone Table Park: the bandstand on its low hill, and the largest stone table, at the rim west of the lawn.
Place.Park = { Stage = { 0, 150 }, StageHeight = 5, StageWidth = 40, Table = { -92, 326 }, TableHeight = 3.8 }

Place.ColdRoom = { Table = -22 } -- where its one table stands: studs from the middle of the room along z

-- The secret room under the largest stone table: middle of its floor, inner size.
Place.Drawer = { At = { -92, -18, 326 }, Size = { 22, 11, 16 } }

-- The Rook Express: a tram shaped like a rook on a straight line along z. It goes along the Back Street in the east, right through the town.
-- A circle line: down the eastern track, back up the western one.
Place.Express = {
	X = 212, -- and -X
	HalfWidth = 6,
	Height = 14,
	Length = 30,
	Tunnel = 40, -- how far it goes on behind the rim
	FromZ = -340,
	ToZ = 340,
	EverySeconds = 45,
	WarnSeconds = 3, -- bell, and the rails light up
	Speed = 90,
	Damage = 25,
	Launch = { Distance = 40, Height = 14 },
	Stations = { { 199, 178 }, { 199, -126 }, { -199, 126 }, { -199, -144 } }, -- on the side nearer to the Board, beside the doors
	Bridge = 32, -- over each stop, from roof to roof: feet up there
}

-- The Bishop Line: one hall under the middle of the table, with a track along x through its middle and one train that
-- comes through every once in a while (docs/v3/MAP.md, section 10). Boxes are { from x, from z, to x, to z }. How the
-- stairs run is worked out in Core/WaysDown.
export type Entrance = {
	Street: { number },
	Way: { number },
	Leads: string,
	Walled: boolean?,
	Turn: { number }?,
}
Place.Subway = {
	Name = "The Bishop Line",
	Floor = PLATFORM,
	Ceiling = -6.5, -- the underside of the table
	Hall = { -240, -86, 240, 86 },
	Bay = 40, -- from column to column; walls, vault and floor are cut the same way
	Columns = { Z = 44, Width = 7, Height = 62 }, -- one row on each side of the track, Z from its middle
	-- Of the vault, over the platforms: flat over the track (Crown, from -CrownHalf to CrownHalf), then down to the columns
	-- (Spring); flat again between the columns and the walls (Aisle).
	-- So high that nobody meets it in a fight: a launch, two jumps and the camera over them stay below.
	Vault = { Crown = 76.5, CrownHalf = 18, Spring = 68, Aisle = 71 },
	-- Undersides of the lamps, which hang down from it so far that their light reaches the floor.
	Lamps = { Nave = 52, Aisle = 46 },
	Line = { Z = 0, HalfWidth = 8.4, Bed = PLATFORM - 4 },
	-- The hole in both end walls that the train comes out of. Deep: how far it goes on; Open: how far somebody gets into it.
	Tunnel = { Deep = 58, Open = 5, Height = 15 },
	-- Down from a street, Way: { x, z }. Walled: the stairs come through the wall of the hall. Turn: the second half goes that
	-- way, and on to the hall. On the street each is a matchbox sleeve against the wall of a house, a step to its roof.
	Entrances = {
		{ Street = { -116, -60 }, Way = { -1, 0 }, Leads = "Opening Theory" },
		{ Street = { 116, 62 }, Way = { 1, 0 }, Leads = "Rotunda, Practice Bays" },
		{ Street = { 56, -152 }, Way = { 0, 1 }, Walled = true, Leads = "Studio Row, Flagfall" },
		{ Street = { -116, 182 }, Way = { -1, 0 }, Turn = { 0, -1 }, Leads = "The Cold Room" },
	} :: { Entrance },
	-- Rise and Tread of one step. Open: how much of the run has sky over it; Covered: how far the walls go down with it where
	-- the stairs hang in the hall; Headroom: over the steps, where they run through the table.
	Stairs = {
		Width = 18,
		Apron = 3,
		Wall = 1,
		Rise = 1.25,
		Tread = 1.25,
		Open = 27,
		Covered = 45,
		Headroom = 16,
		Sleeve = { Inside = 7.8, Roof = 8.4 }, -- over the street
	},
	-- Over the track from platform to platform, high enough for the train and low enough to drop onto it. Over: their x.
	Bridges = { Height = 15, Width = 12, Half = 13, Over = { -140, -60, 60, 140 } },
	-- Behind the loose boards of a doorway in the southern wall: { wide, high } of the door, then the room.
	LostProperty = { X = 20, Door = { 9, 11 }, Deep = 6.5, Size = { 16, 14 } },
	Train = { Length = 56, Width = 15, Height = 12.4 },
	EverySeconds = 64, -- not a multiple of the Express: they rarely come together
	WarnSeconds = 5, -- light in the tunnel, bell, rumble, red rails
	Speed = 100,
	Damage = 25,
	Launch = { Distance = 18, Height = 11 },
	-- The light for whoever is down there, from one height of the camera to another. See client/World/Gloom.
	Gloom = { From = -5, To = -26, Steps = 10, Ambient = { 134, 118, 106 }, Air = { 58, 48, 52 }, Density = 0.16 },
}

-- Real light goes along with the eye: of the lamps with this tag (under the table, and in the houses) the nearest shine, the
-- others only glow. Low: how many on a phone. Near: studs. One that hangs lower than FullHeight over the floor shines less, in
-- proportion, but never less than LeastShare.
Place.Lamplight = {
	FadeSeconds = 0.35,
	Under = {
		Tag = "SubwayLamp",
		Most = 7,
		MostLow = 4,
		Brightness = 1.5,
		Range = 60,
		Near = 1000,
		FullHeight = 36,
		LeastShare = 0.25,
	},
	Above = {
		Tag = "RoomLamp",
		Most = 6,
		MostLow = 2,
		Brightness = 1.6,
		Range = 50,
		Near = 110,
		FullHeight = 20,
		LeastShare = 0.25,
	},
}

-- Feet of the spawn points, all looking at the middle.
Place.Spawns = {
	{ -92, -150 },
	{ 92, -150 },
	{ -160, -92 },
	{ 160, -92 },
	{ -150, 88 },
	{ 150, 88 },
	{ 92, 150 },
	{ -92, 150 },
	{ -66, -164 },
	{ 20, 94 },
	{ -104, 20 },
	{ 104, -20 },
}
Place.FirstSpawn = { 0, 60 } -- the very first time: on the first rank, tower straight ahead

Place.Training = {
	-- Four bays with a dummy each; a sparring partner waits in the last one.
	Bays = {
		{ At = { 132, 132 }, Dummy = "Stand" },
		{ At = { 172, 132 }, Dummy = "Block" },
		{ At = { 132, 172 }, Dummy = "Hit back" },
		{ At = { 172, 172 }, Dummy = "Sparring" },
	},
	BaySize = { 38, 38 },
}
Place.BoardDummy = { 8, -56 } -- the lone king that everybody hits first: at home on e8, so that the middle is empty

Place.DuelBoards = { First = { 2600, 60, 0 }, Apart = 260, Size = 96, WallHeight = 60, StartApart = 36 }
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
	HallFront = { Least = 2 },
	Bandstand = { Least = 3 },
	CafeRoof = { Least = 2 },
	CardHouse = { Least = 4 },
	CreakSeconds = 0.8,
} :: { [string]: any }
-- Radius: of a body that lands, of a big skill, of a domain. Only drawn: the floor stays flat to walk on.
Place.Craters = { Seconds = 18, Most = 14, Apart = 6, Radius = { 4, 7.5, 12 } }
-- Pawns that stand about to be thrown. At the corners of the houses, three on the platforms of the subway.
-- x, z, and the height of the floor if it isn't the table.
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
		{ -66, -118 },
		{ -30, -186 },
		{ 70, -186 },
		{ 118, -46 },
		{ 118, 30 },
		{ -176, -62 },
		{ -100, 206 },
		{ -66, 118 },
		{ 66, 118 },
		{ -240, 24 },
		{ -300, 64 },
		{ 240, -240 },
		{ 300, -300 },
		{ -240, 240 },
		{ -300, 240 },
		{ -100, -26, PLATFORM },
		{ 20, 27, PLATFORM },
		{ 120, -26, PLATFORM },
	},
}

-- Somebody hits a table so hard that everybody's pieces notice. Reach: studs from the blow; Near: from where the pieces on
-- boards are there at all, for they are small. Afterwards somebody has to put them up again, one after the other.
Place.Shaken = {
	Near = 45,
	Reach = 60, -- TableShook may say another one
	WakesCat = 80, -- a reach from which the cat of the study hears it, however far away it is
	WaveSpeed = 150, -- studs per second: what is further away jumps later
	Rise = { 0.7, 1.7 }, -- studs, from the edge of the reach to the blow itself
	Slide = 0.5, -- studs a piece may lie from its square
	KingRolls = 2.4, -- seconds the one king rolls on
	LiesSeconds = 5,
	NextSeconds = 0.35, -- from one piece that is put up again to the next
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

-- Off the map: OutsideStuds behind the rim (inside the wall nobody sees), or below Table.FallY and in no room under the table.
Place.Rescue = {
	EverySeconds = 0.1,
	GoneSeconds = 0.5, -- so long somebody has to be off the map; longer than the way home from a domain takes with a bad line
	OutsideStuds = 3,
	SearchStep = 6,
	SearchRings = 9,
	Slack = 2.5, -- studs outside the rooms under the table that are still inside
	RoomWithin = 24, -- whoever slips out of a room and is this near to it comes back into it, without a K.O.
	AstraySeconds = 0.5, -- so long after they were last seen inside
	FromWall = 3,
}

Place.CrookedRook = { Hits = 4, StraightSeconds = 60 }
Place.ColdLight = { ReadSeconds = 6 } -- how long one has to look at the writing: long enough to have come for it

-- A pawn's walk over the Board: from one edge to the other in one file, no faster than a pawn.
Place.Promotion = { LeastSeconds = 5, MostSeconds = 40 }
-- Small scenes in quiet corners. BackSeconds: how long what was done to them lasts.
Place.Riddles = { MateInOne = { -326, -324 }, Stalemate = { 92, 326 }, Resigned = { -324, 324 }, BackSeconds = 20 }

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
	StudsPerSide = 90,
	Steps = { 40, 55, 75, 100, 135, 180, 240, 320, 440, 600, 800 },
	Always = 960, -- what may be seen from farther than this is never switched
	Cell = 32, -- studs: the cubes whose parts come and go together
	Slack = 10,
	Below = 50, -- from how far one looks down the stairs of the subway, or up them
	EverySeconds = 0.15,
	PerFrame = 400, -- parts that go; what comes near comes at once
}

Place.Streaming = { MinRadius = 192, TargetRadius = 960 }

return Place
