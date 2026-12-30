--!strict
-- SlowMotion: slows single fighters, never the server. Owner: CORE_FEEL. Fighters.time follows it.

local FightTypes = require("../Fight/FightTypes")

local SlowMotion = {}

-- Everything they do runs at this rate for that many real seconds. The world and everybody else go on as normal.
function SlowMotion.give(_fighters: { FightTypes.Fighter }, _rate: number, _seconds: number) end

-- How fast this fighter's time runs now: 1 normally, 0 in hitstop. Fighters.step reads it.
function SlowMotion.rateOf(_fighter: FightTypes.Fighter): number
	return 1
end

-- Hitstop: a rate of zero for a few frames.
function SlowMotion.freeze(_fighters: { FightTypes.Fighter }, _frames: number) end

return SlowMotion
