--!strict
-- Out: which of the two is the fighter's body right now. It decides the punches (fighter.Style) and the skills on 1 to 3.

local Awakenings = require("../../Fight/Awakenings")
local FightTypes = require("../../Fight/FightTypes")

type Fighter = FightTypes.Fighter

local OTHER: { [string]: string } = { Younger = "Elder", Elder = "Younger" }

local Out = { First = "Younger", Both = { "Younger", "Elder" } }

-- The four buttons as they are now.
function Out.arrange(fighter: Fighter)
	local character = fighter.Character
	fighter.Slots = table.clone(
		if Awakenings.isAwake(fighter)
			then character.Awakening.Slots
			else (character.Styles :: any)[fighter.Style or Out.First].Slots
	)
end

function Out.hold(fighter: Fighter, who: string)
	fighter.Style = who
	fighter.Model:SetAttribute("Style", who) -- the costume shows it, and who stands beside her
	Out.arrange(fighter)
end

function Out.resting(fighter: Fighter): string
	return OTHER[fighter.Style or Out.First]
end

return Out
