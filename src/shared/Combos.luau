--!nonstrict
--[[
	Combos: routes that always work, for the move list and the training lessons; the first one to learn comes on top of them
	(Core/Routes). "P1" to "P4" are punches of the M1 string, everything else a move id. After a skill that hits, the string
	begins at P1. A test walks through each one frame by frame (tests/Combos).
	Travel: frames a move needs to arrive, when it covers ground before it hits.
]]

export type Route = { Name: string, Steps: { string }, Travel: { [string]: number }?, Note: string }

local Combos: { [string]: { Route } } = {
	Gotham = {
		{
			Name = "The donation",
			Steps = { "KnightFork", "P1", "P2", "P3", "TheRook" },
			Note = "Knight Fork stuns your opponent, so your three punches land. They can't block or escape the rook at the end.",
		},
		{
			Name = "Awakened",
			Steps = { "ThePin", "P1", "P2", "P3", "DiscoveredAttack" },
			Note = "Your opponent can't dash while they are pinned, so your three punches land. Finish with Discovered Attack.",
		},
	},
	Witty = {
		{
			Name = "Come here",
			Steps = { "TractorBeam", "P1", "P2", "P3", "P4" },
			Note = "Use this when your opponent is far away. Tractor Beam pulls them close enough for all four punches.",
		},
		{
			Name = "Come back",
			Steps = { "P1", "P2", "P3", "TractorBeam", "P1", "P2", "P3", "P4" },
			Note = "Punch three times, pull your opponent back with Tractor Beam and punch four more times. You do more damage when you are low on health, but every combo ends at 50 damage.",
		},
	},
	Magnus = {
		{
			Name = "Small advantages",
			Steps = { "Squeeze", "P1", "P2", "P3", "TableSlam" },
			Note = "This combo gives you eight of the ten hits for Ten Threats. Hit your opponent twice more and their next skill fails.",
		},
		{
			Name = "Off the board",
			Steps = { "P1", "P2", "P3", "Trade" },
			Note = "Trade is fast enough to hit right after your third punch, and it can't be blocked.",
		},
	},
	Hikaru = {
		{
			Name = "Blitz",
			Steps = { "Increment", "P1", "P2", "P3", "BulletBrawl" },
			Note = "Increment stuns your opponent long enough for three punches. Then finish with Bullet Brawl.",
		},
		{
			Name = "Into the crowd",
			Steps = { "P1", "P2", "P3", "KingToss" },
			Note = "Turn the camera towards other opponents before you throw the king, and the explosion hits them too.",
		},
		{
			Name = "Not coming down",
			Steps = { "P1", "P2", "P3", "Takes" },
			Note = "Takes kicks your opponent into the air. Press R right away to follow them with Premove and kick them down for 7 more damage.",
		},
		{
			Name = "Awakened",
			Steps = { "P1", "P2", "P3", "Hyperbullet" },
			Note = "Your three punches stun your opponent long enough for Hyperbullet to start.",
		},
	},
	Fischer = {
		{
			Name = "Correct",
			Steps = { "BestByTest", "P1", "P2", "P3", "LongDiagonal" },
			Note = "This combo only uses the Bishop, so you don't have to change your weapon.",
		},
		{
			Name = "Change of piece",
			Steps = { "BestByTest", "P1", "P2", "P3", "SwapPiece", "CrushTheMind" },
			Note = "Swap Piece takes almost no time right after a punch. Use Crush the Mind at once, because your opponent is only stunned for a moment.",
		},
	},
	Niemann = {
		{
			Name = "Through the boards",
			Steps = { "FoldingBoards", "GrandEntrance" },
			Travel = { GrandEntrance = 12 },
			Note = "Stand about 20 studs away, hit your opponent with Folding Boards and kick through them with Grand Entrance. Together they do 27 damage.",
		},
		{
			Name = "Long distance",
			Steps = { "FlickedPawn", "GrandEntrance" },
			Travel = { GrandEntrance = 14 },
			Note = "Flick the pawn from more than 12 studs away so that it stuns your opponent. Then follow it with Grand Entrance.",
		},
		{
			Name = "Say it",
			Steps = { "P1", "P2", "P3", "SpeaksForItself" },
			Note = "After the touch, don't attack until the hit comes. This gives you 3 more damage.",
		},
	},
	Polgar = {
		{
			Name = "No quiet moves",
			Steps = { "NoQuietMoves", "P1", "P2", "P3", "CrownOff" },
			Note = "Walk around your opponent while you punch. Off with the Crown does 7 more damage if you hit them from behind.",
		},
		{
			Name = "From far away",
			Steps = { "HookZip", "P1", "P2", "P3", "P4" },
			Note = "Tap 3 to pull yourself to your opponent. Hold jump on the last punch to send them into the air, and then swing after them.",
		},
		{
			Name = "Awakened",
			Steps = { "P1", "P2", "P3", "ThirteenRounds" },
			Note = "All nine hits count, so this gives you about 5 of the 12½ points you need for your last blow.",
		},
	},
	Tal = {
		{
			Name = "There and back",
			Steps = { "P1", "P2", "P3", "SmallPresent", "ComeBack" },
			Travel = { ComeBack = 7 },
			Note = "A Small Present lands behind your opponent. When you call your pieces back, they hit your opponent on the way.",
		},
		{
			Name = "Nobody here",
			Steps = { "P1", "P2", "P3", "Vanish", "P1", "P2", "P3", "P4" },
			Note = "Look at a piece behind your opponent when you use Vanishing Trick. You appear behind them, where they can't block.",
		},
		{
			Name = "Look me in the eye",
			Steps = { "Stare", "P1", "P2", "P3", "SmallPresent", "P1", "P2", "P3", "P4" },
			Note = "This only works if your opponent is looking at you. Walk up to them while they are stunned.",
		},
	},
	Gukesh = {
		{
			Name = "All in one line",
			Steps = { "LongLine", "P1", "P2", "P3", "P4" },
			Note = "Walk up to your opponent while the squares explode, so that you are close enough to punch.",
		},
		{
			Name = "One more move",
			Steps = { "P1", "P2", "P3", "LongLine", "P1", "P2", "P3", "P4" },
			Note = "Hold jump on the last punch to send your opponent up into the air instead of away from you.",
		},
		{
			Name = "The king first",
			Steps = { "KingHere", "P1", "P2", "P3", "LongLine" },
			Note = "Press 4 again as soon as your king has stunned your opponent, and you appear right next to them.",
		},
	},
	Botez = {
		{
			Name = "Little sister alone",
			Steps = { "SoundCheck", "P1", "P2", "P3", "RoundOne" },
			Note = "The third wave stuns your opponent long enough for your first punch. Then finish with Round One.",
		},
		{
			Name = "Change places",
			Steps = { "P1", "P2", "P3", "Clap", "EveryCard" },
			Note = "Clap as soon as your third punch lands. The big sister takes over and throws all her cards at your opponent.",
		},
		{
			Name = "Both of us",
			Steps = { "CatchHer", "P1", "P2", "P3", "BothSides" },
			Note = "A lamp lights up every time the sisters hit in turns. You need eight lamps for your last blow.",
		},
	},
	Anna = {
		{
			Name = "You go ahead",
			Steps = { "HopOff", "P1", "P2", "P3", "P4" },
			Note = "Get off right in front of your opponent. The cow runs into them and stuns them, so your punches land.",
		},
		{
			Name = "Awakened",
			Steps = { "P1", "P2", "P3", "HerdMoo" },
			Note = "The herd moos three times after your punches, and the last ring throws your opponent away.",
		},
	},
	Pigeon = {
		{
			Name = "Off the board",
			Steps = { "Peck", "P1", "P2", "P3", "KnockThemOver" },
			Note = "Knock Them Over knocks your opponent down, so you celebrate and do 15% more damage for 5 seconds.",
		},
		{
			Name = "Awakened",
			Steps = { "P1", "P2", "P3", "EverybodyEats" },
			Note = "Your three punches stun your opponent long enough for the flock to arrive. It pecks them seven times.",
		},
	},
}

return Combos
