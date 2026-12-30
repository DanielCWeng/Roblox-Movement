--!strict
-- Statuses: Zugzwang, Pinned, Tilted, Slowed, Misfire, Traded. Owner: CORE_KIT. Numbers: Config.Fight.Statuses.

local FightTypes = require("./FightTypes")

type Fighter = FightTypes.Fighter

local Statuses = {}

-- A second one of the same kind only refreshes the time. info says which slot a Traded status locks.
function Statuses.give(_fighter: Fighter, _id: string, _seconds: number?, _info: any?, _by: Fighter?) end

function Statuses.has(_fighter: Fighter, _id: string): boolean
	return false
end

function Statuses.clear(_fighter: Fighter, _id: string?) end

-- What all statuses together do to the walking speed. Body/ sends it to the owner.
function Statuses.speed(_fighter: Fighter): number
	return 1
end

return Statuses
