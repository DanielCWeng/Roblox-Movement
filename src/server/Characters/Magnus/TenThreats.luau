--!strict
--[[
	TenThreats: Magnus's passive. Every hit on the same person is a threat; ten of them, and their next skill slips out of
	their hands. A parry or a perfect dodge answers them all, and left alone they run out. Numbers: Passive.Params.
]]

local Awakenings = require("../../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Statuses = require("../../Fight/Statuses")
local Tell = require("../../Fight/Tell")
local Threats = require("@game/ReplicatedStorage/Shared/Core/Threats")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local MAGNUS: any = Characters.get("Magnus")
local RULE = MAGNUS.Passive.Params
local AWAKE = MAGNUS.Awakening.Params
local MISFIRE_SECONDS = Config.Fight.Statuses.Misfire.Seconds

local TenThreats = {}

local function own(fighter: Fighter, name: string): { [Fighter]: any }
	fighter.Memory[name] = fighter.Memory[name] or setmetatable({}, { __mode = "k" })
	return fighter.Memory[name]
end

local function show(fighter: Fighter, victim: Fighter, count: number)
	Tell.near(victim, {
		Kind = "Show",
		Fighter = fighter.Id,
		Cast = 0,
		Cue = "Threats",
		Data = { Victim = victim.Id, Count = count },
	})
end

-- What one blow counts. Holding somebody is not yet a hit, and the last small advantage of a Squeeze is a big one.
local function worth(fighter: Fighter, blow: Blow): number
	if blow.Damage <= 0 or not (blow.Outcome == "Hit" or blow.Outcome == "GuardBreak") then
		return 0
	end
	local threats = if Awakenings.isAwake(fighter) then AWAKE.ThreatsPerHit else 1
	local cast, move = blow.Cast, blow.Move
	local extra = move and move.Params and move.Params.LastHitThreats
	if cast and move and extra and cast:Frame() > move.Startup + move.Active - 2 * (move.Every or 0) then
		threats += extra
	end
	return threats
end

function TenThreats.count(fighter: Fighter, blow: Blow)
	local victim, counts = blow.Victim, own(fighter, "Threats")
	if blow.Outcome == "Parried" or blow.Perfect then
		if counts[victim] then
			counts[victim] = nil
			show(fighter, victim, 0)
		end
		return
	end
	local amount = worth(fighter, blow)
	if amount == 0 or blow.Killed then
		return
	end
	local count, full = Threats.add(counts[victim], amount, Fighters.time(victim), RULE)
	counts[victim] = count
	show(fighter, victim, if full then RULE.HitsToFill else count.Value)
	if full then
		Statuses.give(victim, "Misfire", MISFIRE_SECONDS, nil, fighter)
		own(fighter, "Blunders")[victim] = Fighters.time(victim) + MISFIRE_SECONDS
		Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "Misfire" })
	end
end

-- Did somebody's skill really slip? Then the status ended before its time.
function TenThreats.step(fighter: Fighter)
	local blunders = fighter.Memory.Blunders
	if not blunders then
		return
	end
	for victim, ends in blunders do
		if not Statuses.has(victim, "Misfire") then
			blunders[victim] = nil
			if not victim.State.dead and Fighters.time(victim) < ends - 0.05 then
				Events.Deed:Fire(fighter, "TenThreats", 1)
			end
		end
	end
end

return TenThreats
