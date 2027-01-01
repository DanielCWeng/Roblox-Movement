--!strict
--[[
	Routes: every combo the move list and the training show for a character: the first one to learn, read from the numbers
	(Core/FirstCombo), then the ones written down in shared/Combos. Pure module.
]]

local Combos = require("../Combos")
local FirstCombo = require("./FirstCombo")
local Types = require("../Types")

local LONG =
	"Start with three punches. The next skill stuns your opponent, so you can land three more and finish with the last skill."
local SHORT = "Land three punches, and then finish the combo with the skill."

local Routes = {}

function Routes.of(character: Types.Character): { Combos.Route }
	local steps = FirstCombo.of(character)
	local all: { Combos.Route } = {
		{ Name = "First one to learn", Steps = steps, Travel = nil, Note = if #steps > 5 then LONG else SHORT },
	}
	local written = Combos[character.Id]
	if written then
		table.move(written, 1, #written, #all + 1, all)
	end
	return all
end

return Routes
