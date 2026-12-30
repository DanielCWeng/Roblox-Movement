--!strict
--[[
	Domains: opens, runs and closes them, the clash and Fischer's way in. Owner: CORE_KIT.
	The rules of one domain are in the character's Kit.Domain; its looks are in client/Characters/<Id>/World.
]]

local FightTypes = require("./FightTypes")

type Fighter = FightTypes.Fighter

local Domains = {}

function Domains.open(_owner: Fighter) end

function Domains.of(_fighter: Fighter): FightTypes.Domain?
	return nil
end

-- Fischer reached the shell of this domain.
function Domains.enter(_domain: FightTypes.Domain, _intruder: Fighter) end

function Domains.step(_dt: number) end

return Domains
