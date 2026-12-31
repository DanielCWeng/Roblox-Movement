--!strict
--[[
	Speech: somebody says something in the open: the knocks of their voice, and the words as a subtitle. Only who is near
	enough to hear it reads it.
]]

local ClientTypes = require("../ClientTypes")
local Events = require("../Events")
local Outfits = require("../Model/Outfits")
local Sounds = require("../Sound/Sounds")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Body = ClientTypes.Body

local HEARD_WITHIN = 80 -- studs

local Speech = {}

function Speech.say(body: Body, text: Types.Text)
	local words = Outfits.words(body, text)
	Sounds.voice(body, words)
	local eye = workspace.CurrentCamera.CFrame.Position
	if body.IsLocal or (body.Root.Position - eye).Magnitude < HEARD_WITHIN then
		Events.Said:Fire(body, words)
	end
end

-- One of the character's own lines, by its name in the data.
function Speech.line(body: Body, name: string)
	local text = body.Character.Lines[name]
	if text then
		Speech.say(body, text)
	end
end

return Speech
