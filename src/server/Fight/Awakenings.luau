--!strict
-- Awakenings: the meter, the second kit, Fischer's score. Owner: CORE_KIT. Pure rules: Core/EvalBar.

local FightTypes = require("./FightTypes")

local Awakenings = {}

-- G was pressed. Decides between awakening, domain, ultimate and "not yet".
function Awakenings.press(_fighter: FightTypes.Fighter) end

function Awakenings.isAwake(_fighter: FightTypes.Fighter): boolean
	return false
end

-- For kits whose awakening comes from somewhere else (Niemann's rounds). share scales the time.
function Awakenings.give(_fighter: FightTypes.Fighter, _share: number?) end

function Awakenings.stop(_fighter: FightTypes.Fighter) end

return Awakenings
