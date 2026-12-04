--!strict
--[[
	The fake stream chat for Guess the Elo. Pre-written, kid-safe joke messages with made-up handles
	(never real usernames). Edit freely; keep docs/guardrails.md in mind (no cheating jokes, nothing rude).
	"%d" in a reaction is replaced by the enemy's current rating.
]]

return {
	Names = {
		"PawnStormer",
		"KnightRider99",
		"CastleQueue",
		"BishopPairFan",
		"EnPassantEnjoyer",
		"BlunderCheck",
		"RookLift",
		"TempoTiger",
		"OpeningBookworm",
		"ZugzwangZone",
		"SquareOne",
		"CheckmatePending",
	},
	-- Background chatter while the domain is up.
	Idle = {
		"hi from chat!",
		"first time watching, love the rook",
		"guess: 1200",
		"he's going to say 1200 again",
		"no way this is 2000",
		"the horse moves in an L btw",
		"chat is this a london",
		"pawn storm incoming",
		"I'm learning so much",
		"PLEASE throw the rook",
		"this is my game btw",
		"he hasn't castled yet...",
		"guess: 1500",
		"the clock is ticking",
		"GG in advance",
	},
	-- Reactions to a big rating drop.
	BigDrop = {
		"??",
		"he's %d bro",
		"%d?? no way",
		"OUCH",
		"that's a blunder",
		"rating in freefall",
		"he hung everything",
		"chat we're watching history",
		"%d and dropping",
	},
	-- Reactions to a whiffed attack.
	Whiff = {
		"swing and a miss",
		"he missed lol",
		"that was a free move",
		"?!",
		"tempo wasted",
	},
	-- Reactions when the per-second cap holds the rating up.
	Capped = {
		"slow down, the rating can only fall so fast",
		"the cap saved him",
	},
	-- The finisher.
	Finisher = {
		"THREE HUNDRED",
		"I KNEW IT",
		"300!!!",
		"the rook is coming",
		"he's screaming again",
	},
}
