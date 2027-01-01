--!strict
--[[
	Goods: everything the Pawn Shop sells, in the order it is shown. Looks only.
	Prices are in Pawns. A good evening of play earns about 600. Free things cost 0 and are owned from the start.
]]

export type Good = {
	Id: string, -- saved in profiles: never rename
	Kind: "Emote" | "TitleColor" | "KnockoutEffect" | "WalkTrail" | "CostumeColors",
	Name: string,
	Hint: string,
	Price: number,
	Character: string?, -- for costume colours
	Colors: { { number } }?, -- title colour, or Main, Accent and Ink of a costume
	Earned: string?, -- not for sale: comes with this title
	Outfit: string?, -- more than colours: the costume is cut differently, and the character's Outfits have other words for it
}

local function costume(character: string, name: string, hint: string, main, accent, ink): Good
	return {
		Id = `Colors{character}`,
		Kind = "CostumeColors",
		Name = name,
		Hint = hint,
		Price = 600,
		Character = character,
		Colors = { main, accent, ink },
	}
end

local Goods: { Good } = {
	-- Emotes for everybody. Each character's own four are in its data file.
	{ Id = "Wave", Kind = "Emote", Name = "Wave", Hint = "Say hello to your opponent.", Price = 0 },
	{ Id = "Bow", Kind = "Emote", Name = "Bow", Hint = "Be polite before or after a fight.", Price = 0 },
	{ Id = "Clap", Kind = "Emote", Name = "Polite Clap", Hint = "You clap exactly three times.", Price = 0 },
	{
		Id = "Handshake",
		Kind = "Emote",
		Name = "Handshake",
		Hint = "Hold out your hand, and another player can shake it.",
		Price = 0,
	},
	{
		Id = "Resign",
		Kind = "Emote",
		Name = "I Resign",
		Hint = "You tip over a king and then pick it up again.",
		Price = 300,
	},
	{
		Id = "Think",
		Kind = "Emote",
		Name = "Long Think",
		Hint = "You sit down on nothing and think for a very long time.",
		Price = 300,
	},
	{
		Id = "DrawOffer",
		Kind = "Emote",
		Name = "Draw?",
		Hint = "You hold up a sign, but nobody ever says yes.",
		Price = 300,
	},
	{
		Id = "QueenBlunder",
		Kind = "Emote",
		Name = "The Queen Blunder",
		Hint = "You play a great move until you look at it again.",
		Price = 300,
	},
	{ Id = "Spectator", Kind = "Emote", Name = "Popcorn", Hint = "Eat popcorn while other people fight.", Price = 300 },
	{
		Id = "Statue",
		Kind = "Emote",
		Name = "Just a Pawn",
		Hint = "You stand very still and pretend to be a wooden pawn.",
		Price = 450,
	},
	{
		Id = "CanCan",
		Kind = "Emote",
		Name = "Caro-Can-Can",
		Hint = "You dance a solid opening with high kicks.",
		Price = 450,
	},
	{
		Id = "TrioBow",
		Kind = "Emote",
		Name = "Curtain Call",
		Hint = "You take a bow, and up to four people can join in.",
		Price = 450,
	},

	{ Id = "TitleMint", Kind = "TitleColor", Name = "Mint", Hint = "", Price = 150, Colors = { { 92, 184, 142 } } },
	{ Id = "TitleSky", Kind = "TitleColor", Name = "Sky", Hint = "", Price = 150, Colors = { { 126, 178, 206 } } },
	{
		Id = "TitleRaspberry",
		Kind = "TitleColor",
		Name = "Raspberry",
		Hint = "",
		Price = 150,
		Colors = { { 214, 96, 146 } },
	},
	{ Id = "TitleBrass", Kind = "TitleColor", Name = "Brass", Hint = "", Price = 400, Colors = { { 217, 164, 65 } } },

	{
		Id = "KoTopple",
		Kind = "KnockoutEffect",
		Name = "Topple",
		Hint = "Your opponent turns into a chess piece and falls over.",
		Price = 0,
	},
	{
		Id = "KoBox",
		Kind = "KnockoutEffect",
		Name = "Back in the Box",
		Hint = "Your opponent goes back into the box and the lid closes.",
		Price = 800,
	},
	{
		Id = "KoStamp",
		Kind = "KnockoutEffect",
		Name = "0-1",
		Hint = "The result is stamped on the floor.",
		Price = 800,
	},
	{
		Id = "KoPigeons",
		Kind = "KnockoutEffect",
		Name = "Pigeons",
		Hint = "Your opponent turns into six paper pigeons.",
		Price = 800,
	},
	{
		Id = "KoPromotion",
		Kind = "KnockoutEffect",
		Name = "Fanfare",
		Hint = "A pawn gets a crown, but it isn't your opponent's.",
		Price = 1200,
	},

	{
		Id = "TrailSquares",
		Kind = "WalkTrail",
		Name = "Squares",
		Hint = "You leave squares in two colours behind you.",
		Price = 500,
	},
	{
		Id = "TrailNotes",
		Kind = "WalkTrail",
		Name = "Scoresheet",
		Hint = "You leave your chess moves behind you.",
		Price = 500,
	},
	{
		Id = "TrailHoofs",
		Kind = "WalkTrail",
		Name = "Hoof Prints",
		Hint = "You leave hoof prints that always go two and one.",
		Price = 500,
	},

	costume("Gotham", "Red Pen", "The strict version.", { 224, 96, 72 }, { 240, 214, 170 }, { 52, 24, 28 }),
	{
		Id = "ColorsGothamEvil",
		Kind = "CostumeColors",
		Name = "Evil Coach",
		Hint = "This coach always gives you the worst advice.",
		Price = 0,
		Character = "Gotham",
		Colors = { { 196, 38, 46 }, { 74, 16, 24 }, { 20, 18, 22 } },
		Earned = "OtherCoach",
		Outfit = "Evil",
	},
	costume("Witty", "Moon Shift", "He works nights there.", { 150, 214, 255 }, { 128, 92, 190 }, { 22, 22, 50 }),
	costume("Magnus", "Winter", "Even less interested.", { 206, 222, 232 }, { 120, 146, 170 }, { 20, 28, 40 }),
	costume("Hikaru", "Night Bus", "The late, late stream.", { 255, 170, 90 }, { 120, 220, 255 }, { 26, 16, 34 }),
	costume("Fischer", "Brown Suit", "The other good one.", { 206, 190, 168 }, { 96, 60, 40 }, { 40, 32, 28 }),
	costume("Niemann", "Second Night", "Sold out as well.", { 130, 232, 214 }, { 232, 90, 90 }, { 20, 30, 50 }),
	costume("Polgar", "Blue Thread", "For the long evenings.", { 74, 128, 206 }, { 232, 206, 150 }, { 22, 30, 54 }),
	costume("Tal", "Matinee", "The same trick, by daylight.", { 206, 60, 84 }, { 236, 226, 214 }, { 40, 18, 44 }),
	costume(
		"Gukesh",
		"Evening Session",
		"The lamps are on already.",
		{ 44, 150, 142 },
		{ 240, 196, 120 },
		{ 14, 34, 42 }
	),
	costume(
		"Botez",
		"Swapped Hoodies",
		"They took each other's. Again.",
		{ 60, 190, 214 },
		{ 246, 176, 66 },
		{ 26, 32, 58 }
	),
	costume("Anna", "Red Barn", "Matches the cottage.", { 214, 84, 64 }, { 250, 226, 150 }, { 48, 30, 34 }),
	costume(
		"Pigeon",
		"The Dove",
		"Same bird. Better reputation.",
		{ 236, 238, 244 },
		{ 240, 170, 120 },
		{ 92, 98, 116 }
	),
}

return Goods
