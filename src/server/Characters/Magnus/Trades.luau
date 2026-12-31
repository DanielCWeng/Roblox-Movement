--!strict
-- Trades: which skill The Endgame takes off somebody. Traded is a status like the others, but its owner has to be told what
-- it is that they lost.

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Statuses = require("../../Fight/Statuses")
local TradeOff = require("@game/ReplicatedStorage/Shared/Core/TradeOff")

type Fighter = FightTypes.Fighter

local Trades = {}

function Trades.choose(victim: Fighter, taken: { number }): number?
	local skills = {}
	for i, id in victim.Slots do
		skills[i] = {
			Cooldown = Characters.move(victim.Character.Id, id).Cooldown or 0,
			ReadyIn = Cooldowns.remaining(victim.Cooldowns, id, Fighters.time(victim)),
		}
	end
	return TradeOff.choose(skills, taken)
end

function Trades.lock(victim: Fighter, slots: { number }, seconds: number, by: Fighter)
	local ids = {}
	for _, slot in slots do
		table.insert(ids, victim.Slots[slot])
	end
	Statuses.give(victim, "Traded", seconds, if #ids == 1 then ids[1] else ids, by)
end

return Trades
