--!nonstrict
--[[
	The Training Dummy: a wooden figure in the practice bays and on the Board. It has no Order, so nobody can
	choose it. It punches like everybody else and owns one move, for learning to dodge what flies.
]]
local Types = require("../Types")

local TOSS = { "PawnToss", "PawnToss", "PawnToss", "PawnToss" }

return Types.character({
	Id = "Dummy",
	Name = "Training Dummy",
	Role = "Furniture",
	Tagline = "I'm made of wood, and I never resign.",
	Difficulty = 1,
	Health = 100,
	Colors = { Main = { 200, 160, 112 }, Accent = { 47, 93, 80 }, Ink = { 107, 68, 48 } },
	Meter = "Eval",
	Passive = { Name = "Patience", Hint = "The dummy always stands up again.", Params = {} },
	Slots = TOSS,
	Special = "PawnToss",
	Awakening = {
		Name = "Still a Dummy",
		Hint = "Nothing happens, because it is still a dummy.",
		Slots = TOSS,
	},
	Moves = {
		PawnToss = {
			Name = "Pawn Toss",
			Hint = "The dummy throws a pawn at you. Dash to the side or block it.",
			Kind = "Projectile",
			Family = "Projectile",
			Startup = 24,
			Active = 1,
			Recovery = 24,
			Hit = { Damage = 8, Stun = 30, Stop = 5, Guard = 15, Push = { Distance = 4, Frames = 10 } },
			Params = { Speed = 70, Range = 90, Radius = 1.5 },
		},
	},
	Scenes = {},
	Lines = {},
	Emotes = {},
	Titles = {},
	Sparring = { Range = 5, Openers = { "PawnToss" }, Punishes = {}, Finishers = {} },
})
