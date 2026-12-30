--!strict
-- Trades: which skill is taken off somebody, and for how long. Traded is a status like the others, but its owner has to be
-- told what it is that they lost, and inside The Endgame it is lost for good.

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Statuses = require("../../Fight/Statuses")
local TradeOff = require("@game/ReplicatedStorage/Shared/Core/TradeOff")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow
type Pending = { Cast: FightTypes.Cast?, Slot: number? }

local Trades = {}

-- The button of the skill somebody is using right now.
function Trades.using(victim: Fighter): number?
	local cast = victim.Cast
	return cast and table.find(victim.Slots, MoveClass.cooldownKey(victim.Character, cast.MoveId))
end

function Trades.choose(victim: Fighter, taken: { number }, using: number?): number?
	local skills = {}
	for i, id in victim.Slots do
		skills[i] = {
			Cooldown = Characters.move(victim.Character.Id, id).Cooldown or 0,
			ReadyIn = Cooldowns.remaining(victim.Cooldowns, id, Fighters.time(victim)),
		}
	end
	return TradeOff.choose(skills, taken, using)
end

local pending: { [Fighter]: Pending } = setmetatable({}, { __mode = "k" }) :: any

-- Before the blow: it is going to stop them, so this is the last moment to see what they were doing. The plain status is
-- taken off the blow; `after` gives the real one.
function Trades.before(blow: Blow)
	local status = blow.Hit.Status
	local using = Trades.using(blow.Victim)
	local known = pending[blow.Victim]
	if using then
		pending[blow.Victim] = { Cast = blow.Cast, Slot = using }
	elseif known and known.Cast ~= blow.Cast then
		pending[blow.Victim] = nil
	end
	if status and status.Id == "Traded" then
		blow.Hit.Status = nil
	end
end

-- After it: the slot that is gone, or nil if this blow trades nothing.
function Trades.after(blow: Blow, taken: { number }): number?
	local status = blow.Move and blow.Move.Hit and blow.Move.Hit.Status
	local connected = blow.Outcome == "Hit" or blow.Outcome == "GuardBreak"
	if not (status and status.Id == "Traded") or not connected or blow.Damage <= 0 or blow.Victim.State.dead then
		return nil
	end
	local known = pending[blow.Victim]
	pending[blow.Victim] = nil
	local using = if known and known.Cast == blow.Cast then known.Slot else nil
	return Trades.choose(blow.Victim, taken, using)
end

function Trades.lock(victim: Fighter, slots: { number }, seconds: number, by: Fighter)
	local ids = {}
	for _, slot in slots do
		table.insert(ids, victim.Slots[slot])
	end
	Statuses.give(victim, "Traded", seconds, if #ids == 1 then ids[1] else ids, by)
end

return Trades
