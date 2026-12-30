--!strict
--[[
	BreakSounds: what it sounds like when a piece of a house gives way, by material. Owner: MAP.

	Ids: free sounds by Pro Sound Effects (Roblox user 7462895450) from the public Creator Store search, by title, on 30
	December 2026 (page: create.roblox.com/store/asset/<id>). Nobody has heard them yet: choose by ear, change freely.
]]

local Speakers = require("../Sound/Speakers")

type Layer = { Ids: { number }, Volume: number, Pitch: number }

local DOOR = { 9120805690, 9120805470 } -- "Wood Break Breaking Open Wood Door Cracks"
local CRASH = { 9120829141, 9120829080, 9120829267, 9120829387 } -- "Wood Crash"
local SNAP = { 9120803389, 9120801590 } -- "Wood Break"
local ROCK = { 9118588165, 9118587973, 9118587494 } -- "Rock Drop On Concrete Drops Breaks"
local PILE = { 9118589474, 9118590685 } -- "Rock Drops 10 Ft High Onto Rocks Dirt"
local BOX = { 9114054425, 9114054266 } -- "Department Store Box"
local RIP = { 9125407250 } -- "Bow Stretches Wood Creaking Ripping Tearing"
local PIPE = { 9116747211, 9116747726, 9116747537 } -- "Metal Pipe Drop"
local GLASS = { 9114591515 }

local LAYERS: { [string]: { Layer } } = {
	Wood = { { Ids = DOOR, Volume = 0.9, Pitch = 0.9 }, { Ids = CRASH, Volume = 0.6, Pitch = 1 } },
	Paper = { { Ids = BOX, Volume = 1, Pitch = 0.75 }, { Ids = RIP, Volume = 0.5, Pitch = 1.2 } },
	Stone = { { Ids = ROCK, Volume = 1, Pitch = 0.8 }, { Ids = PILE, Volume = 0.7, Pitch = 0.9 } },
	Glass = { { Ids = GLASS, Volume = 0.8, Pitch = 1 } },
	Metal = { { Ids = PIPE, Volume = 0.8, Pitch = 0.9 } },

	-- It holds, for now.
	WoodCracks = { { Ids = SNAP, Volume = 0.7, Pitch = 0.9 } },
	PaperCracks = { { Ids = BOX, Volume = 0.7, Pitch = 1.1 } },
	StoneCracks = { { Ids = { 9119050286 }, Volume = 0.9, Pitch = 1 } }, -- "Shale Break Low End Crackling Rock"
	MetalCracks = { { Ids = PIPE, Volume = 0.5, Pitch = 1.3 } },
	GlassCracks = { { Ids = GLASS, Volume = 0.4, Pitch = 1.4 } },

	Creak = { { Ids = { 9126239755 }, Volume = 1, Pitch = 0.8 } }, -- "Wood Crack Thick Splintering Bursts Creaking"
	Fall = {
		{ Ids = { 9120957463, 9120957469 }, Volume = 1, Pitch = 0.8 },
		{ Ids = { 9120479801 }, Volume = 0.8, Pitch = 0.9 },
	}, -- "Wood Roof Crash", "Wall Crash"
}
local RANGE = { Creak = 160, Fall = 260 } :: { [string]: number }
local USUAL = 130
local ECHO = 0.05 -- seconds: two walls that break together are one sound

local random = Random.new()
local lastAt: { [string]: number } = {}

-- name: a look ("Wood"), or one of the names above.
return function(name: string, at: Vector3, share: number?)
	local now = os.clock()
	if now - (lastAt[name] or -1) < ECHO then
		return
	end
	lastAt[name] = now
	for _, layer in LAYERS[name] or LAYERS.Wood do
		Speakers.play({
			Id = layer.Ids[random:NextInteger(1, #layer.Ids)],
			Volume = layer.Volume * (share or 1),
			Pitch = layer.Pitch * random:NextNumber(0.93, 1.07),
			Group = "World",
			Range = RANGE[name] or USUAL,
			At = at,
		})
	end
end
