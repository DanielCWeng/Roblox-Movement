--!strict
--[[
	InputIntake: buttons from clients become moves, dashes, blocks and escapes. Owner: CORE_FEEL.
	Holds the one input buffer (Config.Feel.Buffer) and fighter.Aim. Skills go to Fight/Moves.start, G to Awakenings.press.
]]

local FightTypes = require("../Fight/FightTypes")

local InputIntake = {}

-- The sparring brain and tests press buttons through here too, exactly like a player.
function InputIntake.press(_fighter: FightTypes.Fighter, _button: string, _down: boolean, _aim: FightTypes.Aim?) end

function InputIntake.step(_dt: number) end

return InputIntake
