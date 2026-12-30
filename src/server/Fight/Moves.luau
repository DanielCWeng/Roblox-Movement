--!strict
--[[
	Moves: starts, runs and stops moves. Owner: CORE_KIT.
	A behaviour is looked up by Move.Kind: first in the character's Kit.Moves, then in the shared ones (Behaviours/).
]]

local FightTypes = require("./FightTypes")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local Moves = {}

-- Slot buttons to move ids for this fighter now: awakening kits, Fischer's two pieces and air versions included.
function Moves.onButton(_fighter: Fighter, _button: string): string?
	return nil
end

-- Refusals are short codes the interface turns into a hint: "Cooldown", "Stunned", "NoTarget", "Traded", "Meter" ...
function Moves.start(_fighter: Fighter, _moveId: string, _aim: FightTypes.Aim): (boolean, string?)
	return false, "Stunned"
end

-- Stops the current move. reason: "Hit", "Dash", "Takeback", "Scene", "Knockout", "Removed".
function Moves.interrupt(_fighter: Fighter, _reason: string) end

-- Adds a shared behaviour. Body/ uses it for the M1s and the front dash strike.
function Moves.register(_kind: string, _behaviour: FightTypes.Behaviour) end

function Moves.step(_dt: number) end

return Moves
