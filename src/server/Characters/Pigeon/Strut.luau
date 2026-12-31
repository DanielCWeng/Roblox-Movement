--!strict
--[[
	Strut and Victory Lap: it walks past, chest out. A blink of it can't be touched; the rest is an open invitation. If it gets to
	the end with somebody near who didn't hit it, it has won the argument: a point, and the bar fills a little.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local ItHasWon = require("./ItHasWon")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local Strut = {}

local function hasWitness(fighter: Fighter, studs: number): boolean
	for _, other in Fighters.near(fighter.Arena, fighter.Root.Position, studs) do
		if other ~= fighter and Fighters.canHurt(fighter, other) then
			return true
		end
	end
	return false
end

local function fill(fighter: Fighter, damage: number)
	EvalBar.onDamageDealt(fighter.Eval, damage, Config.Fight.Eval, Fighters.time(fighter))
	fighter.Model:SetAttribute("Eval", fighter.Eval.value)
	Tell.vitals(fighter, { Kind = "Meter", Eval = fighter.Eval.value, Score = fighter.Score })
end

function Strut.run(cast: Cast)
	local fighter, move, params = cast.Fighter, cast.Move, cast.Params
	cast:Startup()
	if move.Hit then
		cast:Sweep(move.Active)
	else
		cast:Wait(move.Active)
	end
	if hasWitness(fighter, params.WitnessStuds) then
		fill(fighter, params.MeterDamage)
		ItHasWon.score(fighter)
		cast:Show("ArgumentWon")
		cast:Say("StrutWon")
		Events.Deed:Fire(fighter, "WonTheArgument", 1)
	end
	cast:Recover()
end

-- Somebody did object.
function Strut.objected(fighter: Fighter, blow: FightTypes.Blow)
	local cast = fighter.Cast
	if cast and cast.Move.Kind == "Strut" and blow.Outcome == "Hit" and blow.Damage > 0 then
		Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "StrutLost" })
	end
end

return Strut
