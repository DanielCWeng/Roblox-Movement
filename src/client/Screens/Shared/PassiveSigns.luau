--!strict
--[[
	PassiveSigns: what a character's always-on trick looks like in the HUD: a few signs with a word beside them. The server
	tells it with attributes on the model or with Vitals.Passive; a character who shows nothing has nothing here.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ScoreSheet = require("@game/ReplicatedStorage/Shared/Core/ScoreSheet")
local Signs = require("../Signs")

-- Sheet: a row of fields, one for each round, filled up to a score with halves in it.
export type PassiveSign = {
	Drawing: string,
	Count: number,
	Text: string?,
	Sheet: { Rounds: number, Score: number }?,
}

local READ: { [string]: (model: Instance, passive: { [string]: any }) -> PassiveSign? } = {
	Anna = function(model)
		return if model:GetAttribute("Style") == "Riding"
			then { Drawing = Signs.find("Anna", "HopOn") :: string, Count = 1, Text = "No block" }
			else nil
	end,
	Botez = function(model)
		local style = model:GetAttribute("Style") :: string?
		local who = (Characters.get("Botez").Styles :: any)[style or "Younger"]
		return { Drawing = Signs.find("Botez", who.Slots[1]) :: string, Count = 1, Text = who.Name }
	end,
	Fischer = function(model)
		local style = model:GetAttribute("Style") :: string?
		return if style then { Drawing = Signs.button(style), Count = 1, Text = style } else nil
	end,
	Witty = function(model)
		local wreaths = (model:GetAttribute("Legacy") :: number?) or 0
		return if wreaths > 0 then { Drawing = Signs.button("Knight"), Count = wreaths } else nil
	end,
	Niemann = function(model, passive)
		local bulbs = model:GetAttribute("Bulbs") :: number?
		if passive.Name then
			return { Drawing = Signs.button("Crown"), Count = 1, Text = passive.Name }
		end
		return if bulbs then { Drawing = Signs.button("Awaken"), Count = bulbs } else nil
	end,
	Gukesh = function(model)
		local lamps = model:GetAttribute("Lamps") :: number?
		return if lamps and lamps > 0 then { Drawing = Signs.button("Lamp"), Count = lamps } else nil
	end,
	Pigeon = function(model)
		local score = (model:GetAttribute("PigeonScore") :: number?) or 0
		local celebrates = model:GetAttribute("Celebrates") == true
		return if score > 0
			then {
				Drawing = Signs.button("Crown"),
				Count = 1,
				Text = if celebrates then `{score}–0  WINNING` else `{score}–0`,
			}
			else nil
	end,
	Polgar = function(model)
		local score = model:GetAttribute("Rounds") :: number?
		return if score
			then {
				Drawing = Signs.button("Queen"),
				Count = 1,
				Text = ScoreSheet.text(score),
				Sheet = { Rounds = math.ceil((Characters.get("Polgar").Awakening.Params :: any).Goal), Score = score },
			}
			else nil
	end,
	-- One present for each piece he has given away, and what that is worth to him.
	Tal = function(model)
		local row = (model:GetAttribute("Row") :: string?) or ""
		local _, given = string.gsub(row, "0", "")
		local share = Characters.get("Tal").Passive.Params.PerPiece
		return if given > 0
			then {
				Drawing = Signs.button("Present"),
				Count = given,
				Text = `+{math.floor(given * share * 100 + 0.5)}%`,
			}
			else nil
	end,
}

-- nil: nothing to show.
return function(character: string, model: Instance, passive: { [string]: any }): PassiveSign?
	local read = READ[character]
	return if read then read(model, passive) else nil
end
