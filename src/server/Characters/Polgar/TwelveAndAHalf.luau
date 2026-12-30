--!strict
--[[
	TwelveAndAHalf: the score sheet of her awakening. Every hit is a round played: a big one a point, a small one a half.
	At twelve and a half the next of a few moves that lands is the last game, with a scene of its own. The score is the
	attribute "Rounds" of her model, for everybody to read; it is gone with the awakening.
]]

local Awakenings = require("../../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local ScoreSheet = require("@game/ReplicatedStorage/Shared/Core/ScoreSheet")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local ROUNDS = "Rounds"
local RULES: any = Characters.get("Polgar").Awakening.Params
local THROW = { Distance = 14, Height = 8 }

local TwelveAndAHalf = {}

local function set(fighter: Fighter, score: number?)
	fighter.Memory.Rounds = score
	fighter.Model:SetAttribute(ROUNDS, score)
end

function TwelveAndAHalf.open(fighter: Fighter)
	set(fighter, 0)
end

function TwelveAndAHalf.close(fighter: Fighter)
	set(fighter, nil)
end

-- Before a blow of hers lands: is it the last one?
function TwelveAndAHalf.last(fighter: Fighter, blow: Blow)
	local move, score = blow.Move, fighter.Memory.Rounds
	if not (move and score and blow.Outcome == "Hit") or not ScoreSheet.isFull(RULES, score) then
		return
	elseif not table.find(RULES.LastMoves, blow.MoveId) or not Awakenings.isAwake(fighter) then
		return
	end
	blow.Scene = "Twelve"
	blow.Damage = math.max(blow.Damage, RULES.TwelveDamage)
	blow.Hit.Stun, blow.Hit.Down, blow.Hit.Launch, blow.Hit.Shake = nil, RULES.TwelveDown, THROW, "Heavy"
	set(fighter, 0)
	fighter.Memory.LastRound = true
end

function TwelveAndAHalf.count(fighter: Fighter, blow: Blow)
	local score = fighter.Memory.Rounds
	if not score or (blow.Outcome ~= "Hit" and blow.Outcome ~= "GuardBreak") or blow.Damage <= 0 then
		return
	elseif fighter.Memory.LastRound then
		fighter.Memory.LastRound = nil
		Events.Deed:Fire(fighter, "GoldByHalf", 1)
		return
	end
	local now = ScoreSheet.add(RULES, score, blow.Damage)
	set(fighter, now)
	if ScoreSheet.isFull(RULES, now) and not ScoreSheet.isFull(RULES, score) then
		Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "TwelveReady" })
	end
end

return TwelveAndAHalf
