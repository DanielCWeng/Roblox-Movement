--!strict
--[[
	Minions: small things with a will: pawns, knights, the Big King. Owner: CORE_KIT.
	Not Humanoids. The server moves points on the floor; clients draw the body named by Look and play its poses.
]]

local FightTypes = require("./FightTypes")

export type Minion = {
	Id: number,
	Owner: FightTypes.Fighter,
	Look: string, -- a function in the character's World or Effects module that builds the body
	At: CFrame,
	Health: number,
	Radius: number,
	Memory: { [string]: any },
	Say: (Minion, cue: string, data: { [string]: any }?) -> (),
	Remove: (Minion, reason: string) -> (),
}

export type Plan = {
	Look: string,
	At: CFrame,
	Health: number,
	Radius: number,
	Height: number?,
	Seconds: number, -- lives this long at most
	Think: (Minion, dt: number) -> (), -- moves it by setting At; may call Hits.deal
	Hurt: ((Minion, by: FightTypes.Fighter, amount: number) -> ())?, -- default: loses health, gone at 0
}

local Minions = {}

-- Over the limit (Config.Fight.Minions) the owner's oldest one leaves.
function Minions.add(_owner: FightTypes.Fighter, _plan: Plan): Minion?
	return nil
end

function Minions.of(_owner: FightTypes.Fighter): { Minion }
	return {}
end

function Minions.step(_dt: number) end

return Minions
