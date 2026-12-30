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
}

--[[
	Badges: our own move annotations. A square tile, never a circle. The way the tile lies says good, neutral or bad;
	the sign says which one; so they can be told apart without seeing colours.
]]
Art.Badges = {
	Stunner = { Sign = "!!", Name = "Stunner", Tile = "Point", Color = "Brass" }, -- a signature hit landed
	Sharp = { Sign = "!", Name = "Sharp", Tile = "Point", Color = "Mint" }, -- parry, perfect dodge
	Check = { Sign = "+", Name = "Check", Tile = "Point", Color = "Ivory" }, -- they are one hit from a K.O.
	Mate = { Sign = "#", Name = "Mate", Tile = "Point", Color = "Flag" }, -- K.O.
	Takes = { Sign = "×", Name = "Takes", Tile = "Flat", Color = "Ivory" }, -- counter, trade, capture
	OnlyMove = { Sign = "□", Name = "Only Move", Tile = "Flat", Color = "Sky" }, -- escape, burst
	Spicy = { Sign = "!?", Name = "Spicy", Tile = "Flat", Color = "Brass" }, -- a full string with a twist
	Shaky = { Sign = "?!", Name = "Shaky", Tile = "Cracked", Color = "Maple" }, -- seen before, armoured, half blocked
	Slip = { Sign = "?", Name = "Slip", Tile = "Cracked", Color = "Walnut" }, -- a big move that hit nothing
	Oops = { Sign = "??", Name = "Oops", Tile = "Cracked", Color = "Flag" }, -- guard broken, countered, own rook
}

-- How long a badge stays over the fighter who earned it, and how many may be on screen.
Art.BadgeShow = { PopSeconds = 0.12, HoldSeconds = 0.7, FadeSeconds = 0.2, HeightAboveHead = 2.6, MaxOnScreen = 6 }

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

-- The town's music gets more instruments with every fighter nearby: at Hat a hi-hat comes in, at Drum the drums.
Art.Music = { NearStuds = 70, Hat = 3, Drum = 6, LookEverySeconds = 1 }

return Art
