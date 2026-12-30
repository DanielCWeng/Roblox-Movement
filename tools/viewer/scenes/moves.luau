--[[
	Moves and cutscenes for `viewer move <name>`: the keys that produce them. See Stage.luau for the script language.

	script    what the player presses, from time 0
	before    set-up that is over before time 0 (`lead` seconds earlier)
	distance  studs between the player and the target
	length    seconds to show, frames = how many pictures
	studio    true when the set-up needs the game's developer tools
	set       config values to change first (as --set)
	character, against   who does it to whom (v3), meter = true for a full Eval bar
]]
local QUIET = "0 M" -- closes the training menu that covers the left of the screen
local STUDIO = "0 M, 0 P" -- and the developer overlay

return {
	M1 = { script = "0 M1:1.6", distance = 5, length = 2, frames = 16, before = QUIET },
	M1_Uppercut = { script = "0 M1:0.8, 1.08 Space, 1.14 M1", distance = 5, length = 2, frames = 16, before = QUIET },
	M1_Downslam = {
		script = "0 M1:0.55, 0.76 Space, 0.8 M1:0.6",
		distance = 5,
		length = 2.2,
		frames = 16,
		before = QUIET,
	},
	DashSide = { script = "0 Q+D", distance = 10, length = 0.6, before = QUIET },
	DashBack = { script = "0 Q+S", distance = 8, length = 0.6, before = QUIET },
	DashFront = { script = "0 Q+W", distance = 16, length = 0.8, before = QUIET },
	Block = { script = "0 F:0.8", distance = 6, length = 1, before = QUIET .. ", 0 !Dummy:SetMode:Repeat", lead = 1.4 },
	Rook = { script = "0 One", distance = 14, length = 1.4, frames = 16, before = QUIET },
	EnPassant = { script = "0 Two", distance = 8, length = 0.7, before = QUIET },
	EnPassantCapture = {
		script = "0 Two",
		distance = 14,
		length = 1.6,
		frames = 16,
		before = QUIET .. ", 0 !Dummy:SetMode:DashSpam",
		lead = 1.45,
	},
	KnightFork = { script = "0 Three", distance = 14, length = 1.4, frames = 16, before = QUIET },
	Counter = { script = "0 Four", distance = 6, length = 1.4, before = QUIET },
	CounterStrike = {
		script = "0 Four",
		distance = 6,
		length = 1.4,
		frames = 16,
		before = QUIET .. ", 0 !Dummy:SetMode:Repeat",
		lead = 1.5,
	},
	Takeback = { script = "0 One, 0.15 R", distance = 12, length = 1, before = QUIET },
	Awaken = {
		script = "0 G",
		distance = 10,
		length = 1.6,
		frames = 16,
		before = STUDIO .. ", 0.1 !Dummy:FillEval",
		studio = true,
	},
	Domain = {
		script = "0 G",
		distance = 12,
		length = 3,
		frames = 20,
		before = STUDIO .. ", 0.1 !Dummy:FillEval, 0.4 G",
		lead = 2,
		studio = true,
	},
	-- Guess the Elo with a rating that one M1 string empties: the cutscene at 300.
	Finisher = {
		script = "0 M1:1.6",
		distance = 5,
		length = 6,
		frames = 28,
		studio = true,
		before = STUDIO .. ", 0.1 !Dummy:FillEval, 0.4 G, 0.9 G",
		lead = 2.6,
		set = { "Characters.Gotham.Domain.StartRating=430" },
	},
	Knockout = {
		script = "0 M1:1.4",
		distance = 5,
		length = 3.6,
		frames = 20,
		before = QUIET,
		set = { "Dummy.MaxHealth=14" },
	},
	Stalemate = { script = "0 !Dummy:DoubleKO", distance = 10, length = 2.4, before = STUDIO, studio = true },
}
