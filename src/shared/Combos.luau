--!nonstrict
--[[
	Combos: routes that always work, for the move list and the training lessons. "P1" to "P4" are punches of the M1
	string, everything else a move id. A test walks through each one frame by frame (tests/Combos).
	Travel: frames a move needs to arrive, when it covers ground before it hits.
]]

export type Route = { Name: string, Steps: { string }, Travel: { [string]: number }?, Note: string }

local Combos: { [string]: { Route } } = {
	Gotham = {
		{
			Name = "First one to learn",
			Steps = { "P1", "P2", "P3", "KnightFork", "P4" },
			Note = "The fork keeps your count, so the fourth punch is still there. Hold jump for the uppercut.",
		},
		{
			Name = "The donation",
			Steps = { "KnightFork", "P1", "P2", "P3", "TheRook" },
			Note = "The rook can't be blocked and can't be escaped.",
		},
		{
			Name = "Awakened",
			Steps = { "ThePin", "P1", "P2", "P3", "DiscoveredAttack" },
			Note = "Pinned, they can't dash out between the punches.",
		},
	},
	Witty = {
		{
			Name = "Come here",
			Steps = { "TractorBeam", "P1", "P2", "P3", "P4" },
			Note = "The only sure way from far away into a string.",
		},
		{
			Name = "Come back",
			Steps = { "P1", "P2", "P3", "TractorBeam", "P1", "P2", "P3", "P4" },
			Note = "The beam starts your count again. Close to the fifty-point rule when you are nearly down yourself.",
		},
	},
	Magnus = {
		{
			Name = "Small advantages",
			Steps = { "Squeeze", "P1", "P2", "P3", "TableSlam" },
			Note = "Two taps short of ten: after that their next skill fails.",
		},
		{
			Name = "Off the board",
			Steps = { "P1", "P2", "P3", "Trade" },
			Note = "Quick enough to follow the third punch, and no block helps.",
		},
	},
	Hikaru = {
		{
			Name = "Blitz",
			Steps = { "Increment", "P1", "P2", "P3", "BulletBrawl" },
			Note = "Kick, kick, and the count is still yours.",
		},
		{
			Name = "Into the crowd",
			Steps = { "P1", "P2", "P3", "KingToss" },
			Note = "Aim the camera at their friends: it goes off over all of them.",
		},
		{
			Name = "Not coming down",
			Steps = { "P1", "P2", "P3", "Takes" },
			Note = "They fly. Press R now: the Premove comes out above them, heel first, for 7 more.",
		},
		{
			Name = "Awakened",
			Steps = { "P1", "P2", "P3", "Hyperbullet" },
			Note = "The string holds them until he is gone.",
		},
	},
	Fischer = {
		{ Name = "Correct", Steps = { "BestByTest", "P1", "P2", "P3", "LongDiagonal" }, Note = "Bishop all the way." },
		{
			Name = "Change of piece",
			Steps = { "BestByTest", "P1", "P2", "P3", "SwapPiece", "CrushTheMind" },
			Note = "The swap takes two frames right after a hit. The slam needs every one that is left.",
		},
	},
	Niemann = {
		{
			Name = "Through the boards",
			Steps = { "FoldingBoards", "GrandEntrance" },
			Travel = { GrandEntrance = 12 },
			Note = "Boards at 20 studs, then kick through them: 27 in all with the bonus.",
		},
		{
			Name = "Long distance",
			Steps = { "FlickedPawn", "GrandEntrance" },
			Travel = { GrandEntrance = 14 },
			Note = "Only when the pawn hits from more than 12 studs.",
		},
		{
			Name = "Say it",
			Steps = { "P1", "P2", "P3", "SpeaksForItself" },
			Note = "Then walk away. The bonus is for not attacking.",
		},
	},
	Polgar = {
		{
			Name = "No quiet moves",
			Steps = { "NoQuietMoves", "P1", "P2", "P3", "CrownOff" },
			Note = "Get round them on the third punch: from behind the R takes seven more.",
		},
		{
			Name = "From far away",
			Steps = { "HookZip", "P1", "P2", "P3", "P4" },
			Note = "Hook, tapped. Hold jump on the last punch and swing after them.",
		},
		{
			Name = "Awakened",
			Steps = { "P1", "P2", "P3", "ThirteenRounds" },
			Note = "Ten hits for the sheet in one go.",
		},
	},
	Tal = {
		{
			Name = "There and back",
			Steps = { "P1", "P2", "P3", "SmallPresent", "ComeBack" },
			Travel = { ComeBack = 7 },
			Note = "The present lands behind them. Home is through them.",
		},
		{
			Name = "Nobody here",
			Steps = { "P1", "P2", "P3", "Vanish", "P4" },
			Note = "Look at a piece behind them. They still guard the side you were on.",
		},
		{
			Name = "Look me in the eye",
			Steps = { "Stare", "P1", "P2", "P3", "SmallPresent", "P4" },
			Note = "Only if they looked. Walk in while they are held.",
		},
	},
	Gukesh = {
		{
			Name = "All in one line",
			Steps = { "LongLine", "P1", "P2", "P3", "P4" },
			Note = "The line keeps your count. Walk in while the squares go off.",
		},
		{
			Name = "One more move",
			Steps = { "P1", "P2", "P3", "LongLine", "P4" },
			Note = "Hold jump on the last punch: it goes up instead of away.",
		},
		{
			Name = "The king first",
			Steps = { "KingHere", "P1", "P2", "P3", "LongLine" },
			Note = "Press 3 again the moment he meets somebody.",
		},
	},
	Botez = {
		{
			Name = "Little sister alone",
			Steps = { "SoundCheck", "P1", "P2", "P3", "RoundOne" },
			Note = "The third wave holds them until your first punch is there.",
		},
		{
			Name = "Change places",
			Steps = { "P1", "P2", "P3", "Clap", "EveryCard" },
			Note = "Clap the moment the third punch lands. The big one goes on, from where they were standing.",
		},
		{
			Name = "Both of us",
			Steps = { "CatchHer", "P1", "P2", "P3", "BothSides" },
			Note = "Every hit by the other one of the two lights a lamp.",
		},
	},
	Anna = {
		{
			Name = "First one to learn",
			Steps = { "P1", "P2", "P3", "TheCow" },
			Note = "She comes from behind you, so whistle the moment the third punch lands. A wall makes it better.",
		},
		{
			Name = "You go ahead",
			Steps = { "HopOff", "P1", "P2", "P3", "P4" },
			Note = "Get off right in front of them. The cow holds them for you.",
		},
		{
			Name = "Awakened",
			Steps = { "P1", "P2", "P3", "HerdMoo" },
			Note = "They all moo three times, and the last one is the one they'll remember.",
		},
	},
	Pigeon = {
		{
			Name = "First one to learn",
			Steps = { "P1", "P2", "P3", "Peck", "P4" },
			Note = "The pecks keep your count. Hold jump on the last one and it goes up with them.",
		},
		{
			Name = "Off the board",
			Steps = { "Peck", "P1", "P2", "P3", "KnockThemOver" },
			Note = "They are down, so it celebrates: the next one hits harder.",
		},
		{
			Name = "Awakened",
			Steps = { "P1", "P2", "P3", "EverybodyEats" },
			Note = "Point first, then count the courses.",
		},
	},
}

return Combos
