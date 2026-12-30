--!strict
--[[
	Sounds: plays sounds by name. Owner: CORE_KIT. Names come from Library and from each character's Sounds module.
	Layers, a little random pitch, never the same file twice in a row, volume groups, pooling. A sound that fails to load is
	silent and never an error.
]]

local Library = require("./Library")

export type Options = { Volume: number?, Pitch: number?, Group: string?, Delay: number?, Character: string? }

local Sounds = {}

-- at: a part, a position, or nil for the interface. Groups: Fight, Voice, Music, Interface, World.
function Sounds.play(_name: string, _at: (BasePart | Vector3)?, _options: Options?) end

-- One piece of music at a time per reason; the highest priority is heard, the others wait.
function Sounds.music(_reason: string, _name: string?, _priority: number?) end

-- For the silence before a hit in a scene. Every reason has to be taken back.
function Sounds.hush(_reason: string, _on: boolean) end

function Sounds.exists(name: string): boolean
	return Library[name] ~= nil
end

return Sounds
