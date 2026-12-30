--!strict
--[[
	Names: one switch between the parody cast and the real names. The public default is "Parody".
	Any text shown to a player that has two versions goes through Names.text. Ids like "Magnus" are for code only
	and must never be shown. See docs/guardrails.md, section 1.
]]

local Types = require("./Types")

local Names = {}

Names.Mode = "Parody" :: "Parody" | "Real"

function Names.text(text: Types.Text): string
	if type(text) == "string" then
		return text
	end
	return if Names.Mode == "Real" then text.Real else text.Parody
end

return Names
