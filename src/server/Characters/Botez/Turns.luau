--!strict
--[[
	Turns: eight lamps for hitting in turns while both are out. Every blow by the other one than the last lights the next
	(attribute "TurnsLit"). All eight burn: the next of a few moves that lands is the double team, with a scene of its own.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Out = require("./Out")
local Sister = require("./Sister")
local TakingTurns = require("@game/ReplicatedStorage/Shared/Core/TakingTurns")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local RULES: any = Characters.get("Botez").Awakening.Params
local THROW = { Distance = 10, Height = 10 }

local Turns = {}

local function set(fighter: Fighter, row: TakingTurns.Row?)
	fighter.Memory.Turns = row
	fighter.Model:SetAttribute("TurnsLit", row and row.Lit)
end

function Turns.open(fighter: Fighter)
	set(fighter, TakingTurns.new())
end

function Turns.close(fighter: Fighter)
	set(fighter, nil)
end

-- Before a blow lands: is it the one?
function Turns.last(fighter: Fighter, blow: Blow)
	local row: TakingTurns.Row? = fighter.Memory.Turns
	if not (row and blow.Move and blow.Outcome == "Hit") or not TakingTurns.isFull(row, RULES.Turns) then
		return
	elseif not table.find(RULES.LastMoves, blow.MoveId) then
		return
	end
	blow.Scene = "InTurns"
	blow.Damage = math.max(blow.Damage, RULES.TurnsDamage)
	blow.Hit.Stun, blow.Hit.Down, blow.Hit.Launch, blow.Hit.Shake = nil, RULES.TurnsDown, THROW, "Heavy"
	set(fighter, TakingTurns.new())
	fighter.Memory.InTurns = true
end

function Turns.count(fighter: Fighter, blow: Blow)
	local row: TakingTurns.Row? = fighter.Memory.Turns
	if not row or (blow.Outcome ~= "Hit" and blow.Outcome ~= "GuardBreak") or blow.Damage <= 0 then
		return
	elseif fighter.Memory.InTurns then
		fighter.Memory.InTurns = nil
		Events.Deed:Fire(fighter, "PerfectTurns", 1)
		return
	end
	local who = if Sister.isStriking(fighter) or blow.MoveId == "SisterHit"
		then Out.resting(fighter)
		else fighter.Style or Out.First
	if TakingTurns.hit(row, who, RULES.Turns) then
		set(fighter, row)
		if TakingTurns.isFull(row, RULES.Turns) then
			Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "TurnsReady" })
		end
	end
end

return Turns
