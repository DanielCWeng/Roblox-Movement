--[[
	Moves and cutscenes for `viewer move <name>`: the keys that produce them. See Stage.luau for the script language.

	script    what the player presses, from time 0
	before    set-up that is over before time 0 (`lead` seconds earlier)
	distance  studs between the player and the target
	length    seconds to show, frames = how many pictures
	studio    true when the set-up needs the game's developer tools
	set       config values to change first (as --set)
	character, against   who does it to whom, meter = true for a full Eval bar, awake = true for the awakened moves

	These are Rookie Coach's, and what everybody has. For another character give the keys: viewer move "0 One" --character Magnus
]]
return {
	M1 = { script = "0 M1:1.6", distance = 4, length = 2, frames = 16 },
	M1_Uppercut = { script = "0 M1:2, 1 Space:0.6", distance = 4, length = 2.4, frames = 16 },
	M1_Downslam = { script = "0 M1:0.98, 1.36 Space, 1.76 M1:0.2", distance = 4, length = 2.6, frames = 16 },
	AirJump = { script = "0 Space, 0.27 Space", distance = 14, length = 0.9 },
	DashSide = { script = "0 Q+D", distance = 10, length = 0.6 },
	DashBack = { script = "0 Q+S", distance = 8, length = 0.6 },
	DashFront = { script = "0 Q+W", distance = 16, length = 0.8 },
	Block = { script = "0 F:0.8", distance = 6, length = 1 },
	KnightFork = { script = "0 One", distance = 12, length = 1.2, frames = 16, character = "Gotham" },
	ForkStomp = { script = "0 Space, 0.3 One", distance = 10, length = 1.4, frames = 16, character = "Gotham" },
	Rook = { script = "0 Two", distance = 4, length = 1.4, frames = 16, character = "Gotham" },
	RookThrow = { script = "0 Two", distance = 30, length = 1.8, frames = 16, character = "Gotham" },
	EnPassant = { script = "0 Three", distance = 8, length = 1.2, frames = 16, character = "Gotham" },
	Stunner = { script = "0 Three, 0.28 Three", distance = 8, length = 1.6, frames = 16, character = "Gotham" },
	CounterGambit = { script = "0 Four", distance = 6, length = 1.2, character = "Gotham" },
	Takeback = { script = "0 One, 0.2 R", distance = 5, length = 1, character = "Gotham" },
	ChatStorm = { script = "0 One", distance = 5, length = 2, frames = 16, character = "Gotham", awake = true },
	DoubleRook = { script = "0 Two", distance = 16, length = 2, frames = 16, character = "Gotham", awake = true },
	DiscoveredAttack = {
		script = "0 Four",
		distance = 16,
		length = 2,
		frames = 16,
		character = "Gotham",
		awake = true,
	},
	ThePin = { script = "0 Three", distance = 24, length = 1.4, character = "Gotham", awake = true },
	Awaken = { script = "0 G", distance = 10, length = 4, frames = 16, character = "Gotham", meter = true },
}
