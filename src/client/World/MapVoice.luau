--!strict
-- MapVoice: plays the single sounds of MapSounds. Owner: MAP.

local MapSounds = require("./MapSounds")
local Speakers = require("../Sound/Speakers")

local random = Random.new()

local MapVoice = {}

-- share: of its usual volume.
function MapVoice.once(name: string, at: (BasePart | Vector3)?, share: number?, pitch: number?)
	local sound = MapSounds.Once[name]
	Speakers.play({
		Id = sound.Id,
		Volume = sound.Volume * (share or 1),
		Pitch = sound.Pitch * (pitch or 1) * random:NextNumber(0.97, 1.03),
		Group = "World",
		Range = sound.Range,
		At = at,
	})
end

return MapVoice
