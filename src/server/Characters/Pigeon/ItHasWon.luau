--!strict
--[[
	ItHasWon: its passive. Every knockdown is a point on a score that only it keeps, and starts a celebration: for some seconds it
	hits harder. One hit on it ends that. The attributes "PigeonScore" and "Celebrates" on its model tell every client.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local SCORE, PARTY = "PigeonScore", "Celebrates"
local SAYS_AT, TITLE_AT = 5, 10

local ItHasWon = {}

function ItHasWon.is(fighter: Fighter): boolean
	return fighter.Memory.CelebratesUntil ~= nil
end

function ItHasWon.stop(fighter: Fighter)
	fighter.Memory.CelebratesUntil = nil
	fighter.Model:SetAttribute(PARTY, nil)
end

-- One point more, and the party begins again.
function ItHasWon.score(fighter: Fighter)
	local rules, memory = fighter.Character.Passive.Params, fighter.Memory
	local points = (memory.PigeonScore or 0) + 1
	memory.PigeonScore = points
	memory.CelebratesUntil = Fighters.time(fighter) + rules.Seconds
	fighter.Model:SetAttribute(SCORE, math.min(points, rules.MostShown))
	fighter.Model:SetAttribute(PARTY, true)
	if points == SAYS_AT then
		Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "ScoreFive" })
	elseif points == TITLE_AT then
		Events.Deed:Fire(fighter, "TenNothing", 1)
	end
end

-- A new life starts at nothing to nothing. It does not remember the old one.
function ItHasWon.ready(fighter: Fighter)
	fighter.Model:SetAttribute(SCORE, nil)
	ItHasWon.stop(fighter)
end

function ItHasWon.step(fighter: Fighter)
	local till = fighter.Memory.CelebratesUntil
	if till and Fighters.time(fighter) >= till then
		ItHasWon.stop(fighter)
	end
end

function ItHasWon.sharpen(fighter: Fighter, blow: Blow)
	if ItHasWon.is(fighter) then
		blow.Damage *= 1 + fighter.Character.Passive.Params.Share
	end
end

function ItHasWon.landed(fighter: Fighter, blow: Blow)
	if blow.Outcome ~= "Hit" then
		return
	elseif blow.Victim == fighter then
		ItHasWon.stop(fighter)
	elseif blow.Killed or (blow.Hit.Down or 0) > 0 then
		ItHasWon.score(fighter)
	end
end

return ItHasWon
