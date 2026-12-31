--!strict
--[[
	Art: the colours, fonts and badges of the whole game. The look they belong to is described in docs/v3/ART.md.
	Colours are { red, green, blue }, 0 to 255. Characters bring their own in shared/Characters/<Id>.luau.
]]

local Art = {}

Art.Colors = {
	Ivory = { 242, 232, 213 }, -- paper, light squares, white pieces
	Ebony = { 30, 27, 34 }, -- ink, dark pieces, outlines
	Felt = { 47, 93, 80 }, -- table cloth, calm panels
	Brass = { 217, 164, 65 }, -- the one bright metal: frames, focus, rewards
	Walnut = { 107, 68, 48 }, -- dark squares, furniture
	Maple = { 201, 154, 98 }, -- floors, wooden tiles
	Flag = { 217, 72, 59 }, -- danger, low health, a clock running out
	Ink = { 39, 48, 74 }, -- shadows, night, quiet text
	Mint = { 92, 184, 142 }, -- good for you: ready, healed, saved
	Sky = { 126, 178, 206 }, -- far away things, blocked hits
}

-- Status, team and rating colours again for players who mix up red and green. The interface swaps them.
Art.ColorsForColorBlind = {
	Flag = { 213, 94, 0 },
	Mint = { 0, 114, 178 },
}

Art.Fonts = {
	Display = { Family = "rbxasset://fonts/families/DenkOne.json", Weight = "Regular" }, -- titles, names of moves
	Text = { Family = "rbxasset://fonts/families/TitilliumWeb.json", Weight = "Bold" }, -- everything else
	Clock = { Family = "rbxasset://fonts/families/RobotoMono.json", Weight = "Bold" }, -- anything that counts
	Sign = { Family = "rbxasset://fonts/families/BuilderSans.json", Weight = "ExtraBold" }, -- written on the map: Roblox's own
}

--[[
	Badges: how good a move was. Names, signs and colours are the ones every player knows from Chess.com's game review
	(Daniel's wish): a round disc with a white sign. The signs are drawn by us (Core/BadgeIcons). The last four are ours.
	Who gets which and when: client/Moves/Blows and Grades; a move's own data may name one in Hit.Badge.
]]
Art.Badges = {
	Brilliant = { Name = "Brilliant", Sign = "!!", Color = { 38, 194, 163 } }, -- teal: a signature hit landed, a perfect dodge
	Great = { Name = "Great", Sign = "!", Color = { 116, 155, 191 } }, -- blue: a parry
	Best = { Name = "Best", Icon = "Star", Color = { 129, 182, 76 } }, -- green: all four punches of a string landed
	Excellent = { Name = "Excellent", Icon = "ThumbsUp", Color = { 129, 182, 76 } }, -- green: one skill hit two people
	Good = { Name = "Good", Icon = "Tick", Color = { 149, 183, 118 } }, -- soft green: a skill blocked
	Book = { Name = "Book", Icon = "Book", Color = { 213, 164, 125 } }, -- tan: the first hit of a fight, the opening
	Inaccuracy = { Name = "Inaccuracy", Sign = "?!", Color = { 247, 198, 49 } }, -- yellow: seen before, armoured
	Mistake = { Name = "Mistake", Sign = "?", Color = { 255, 164, 89 } }, -- orange: parried or countered
	Miss = { Name = "Miss", Icon = "Cross", Color = { 255, 119, 105 } }, -- pink: a skill up close that hit nobody
	Blunder = { Name = "Blunder", Sign = "??", Color = { 250, 65, 45 } }, -- red: guard broken
	Check = { Name = "Check", Sign = "+", Color = { 242, 232, 213 }, Ink = { 30, 27, 34 } }, -- they are one hit from a K.O.
	Mate = { Name = "Mate", Sign = "#", Color = { 30, 27, 34 } }, -- K.O.
	Takes = { Name = "Takes", Sign = "×", Color = { 242, 232, 213 }, Ink = { 30, 27, 34 } }, -- counter, trade, capture
	OnlyMove = { Name = "Only move", Sign = "□", Color = { 107, 68, 48 } }, -- escape, burst
}

-- How long a badge stays over the fighter who earned it, and how many may be on screen.
Art.BadgeShow = {
	PopSeconds = 0.12,
	HoldSeconds = 0.7,
	FadeSeconds = 0.2,
	HeightAboveHead = 2.6,
	Size = 2.6, -- studs
	OwnSize = 2.1, -- over one's own head, and how far to the left of it, in its own widths
	OwnAside = 0.9,
	MaxOnScreen = 6,
	IconRows = 24, -- strips an icon is drawn from
	Ink = { 255, 255, 255 }, -- the sign, and the ring round the disc
	Edge = { 22, 21, 18 }, -- outside the ring, so that it reads against bright effects
	FightOverAfterSeconds = 12, -- without a hit between two people: the next one is an opening again
}

-- How much may be drawn at once, by the Effects setting. Parts: of effects; from there on every new one is drawn small. Auto picks Low on phones and Medium or High elsewhere.
Art.Limits = {
	Low = { Emitters = 10, LooseSquares = 120, Parts = 300, Detail = 0.4, Rubble = 40, Scars = 60 },
	Medium = { Emitters = 18, LooseSquares = 260, Parts = 600, Detail = 0.7, Rubble = 90, Scars = 130 },
	High = { Emitters = 24, LooseSquares = 400, Parts = 1000, Detail = 1, Rubble = 150, Scars = 240 },
	-- Rubble: pieces of the map in the air or on the floor. Scars: parts of cracks, broken edges and craters.
	SmallEffectsWithin = 150, -- studs
	TinyEffectsWithin = 60,
	CrowdFrom = 8, -- with more fighters than this within TinyEffectsWithin everything is drawn smaller,
	CrowdLeast = 0.45, -- but never less than this share
	CostumeWithin = 80, -- farther away only the largest parts stay
	CostumeFarParts = 8,
	FlashesPerSecond = 2,
	FlashStrength = 0.7,
	FlashStrengthReduced = 0.2, -- with "Bright flashes" off
	Sounds = 24,
}

--[[
	ClearView: at every moment one sees oneself, the opponent and what is coming at one. Whatever stands between the camera
	and a fighter is thinned out until no more than MostHidden of them is behind it; docs/v3/FEEL.md, section 8b.
]]
Art.ClearView = {
	MostHidden = 0.18, -- of a fighter, aimed at; the promise (and the test) is a third
	LeastOpacity = 0.015, -- but nothing gets thinner than this. A tower is five parts one behind the other, a herd of cows twenty-five
	FreeSeconds = 0.04, -- so long anything may hide somebody: a blow lands with its whole picture
	FreeAgain = 0.12, -- seconds of that won back in a second of clear view
	InSeconds = 0.008, -- how fast it thins out after that (at once, all but), and comes back
	OutSeconds = 0.16,
	Watched = { High = 4, Medium = 3, Low = 2 }, -- fighters, by the Effects setting: oneself, the opponent, then the nearest
	WatchStuds = 90, -- from the lens; whoever is carried off by a herd is still looked at
	LeastStuds = 0.2, -- narrower than this in its second longest side it hides nobody
	LensStuds = 6, -- nearer to the lens than this everything large thins out, whoever is behind it
	LensLeast = 1.2, -- studs: large, for that
	NeonInk = 0.12, -- so much ink is mixed into every light an effect draws: a shape, not a lamp in one's eyes
	Ribbon = 0.62, -- opacity of a ribbon behind a hand or a shot: the one thing that ClearView can't thin out
	SpeedLines = 0.55, -- opacity of the lines at the edges of the picture, at their strongest
	OthersOpacity = 0.6, -- of what belongs to a fight between other people
	OthersDetail = 0.6, -- and how much there is of it
	RivalSeconds = 6, -- so long after the last blow between two people they count as fighting
	RivalStuds = 60,
	ElsewhereStuds = 50, -- farther away nobody is fighting me
	Rim = { Opacity = 0.55, FadeSeconds = 0.25 }, -- the line round one's own opponent
}

-- The town's music gets more instruments with every fighter nearby: at Hat a hi-hat comes in, at Drum the drums.
Art.Music = { NearStuds = 70, Hat = 3, Drum = 6, LookEverySeconds = 1 }

return Art
