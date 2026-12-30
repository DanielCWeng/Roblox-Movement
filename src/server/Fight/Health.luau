--!strict
--[[
	Health: the only place where health changes, and what follows when it is gone: who gets the K.O., who assisted.
	Owner: CORE_KIT. Blows come here through Hits; prices, clocks and statuses come here directly.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Push = require("../Body/Push")
local Rules = require("./Rules")
local SlowMotion = require("../Body/SlowMotion")
local Tell = require("./Tell")

type Fighter = FightTypes.Fighter

type Record = { By: Fighter, Amount: number, At: number }

local RULES = Config.Fight.Knockout
local EVAL = Config.Fight.Eval

local Health = {}

local damageTo: { [Fighter]: { Record } } = {}
local lastFight: { [Fighter]: number } = {}

local function show(fighter: Fighter)
	fighter.Model:SetAttribute("Health", fighter.State.hp)
end

------------------------------------------------------------------------------------------------
-- Who did it
------------------------------------------------------------------------------------------------

local function note(victim: Fighter, by: Fighter, amount: number)
	local now = os.clock()
	lastFight[by] = now
	local records = damageTo[victim]
	if not records then
		records = {}
		damageTo[victim] = records
	end
	while records[1] and now - records[1].At > RULES.CreditSeconds do
		table.remove(records, 1)
	end
	table.insert(records, { By = by, Amount = amount, At = now })
end

-- Seconds since this fighter last gave or took damage.
function Health.secondsOfPeace(fighter: Fighter): number
	return os.clock() - (lastFight[fighter] or -math.huge)
end

-- Whoever did the most in the last seconds gets the K.O.; everybody else who did enough is thanked.
local function credit(victim: Fighter): (Fighter?, { Fighter })
	local now, sums = os.clock(), {} :: { [Fighter]: number }
	for _, record in damageTo[victim] or {} :: { Record } do
		if now - record.At <= RULES.CreditSeconds then
			sums[record.By] = (sums[record.By] or 0) + record.Amount
		end
	end
	local best: Fighter?, most = nil, 0
	for by, sum in sums do
		if sum > most or (sum == most and best and by.Id < best.Id) then
			best, most = by, sum
		end
	end
	local assists = {}
	for by, sum in sums do
		if by ~= best and sum >= RULES.AssistDamage then
			table.insert(assists, by)
		end
	end
	table.sort(assists, function(a, b)
		return a.Id < b.Id
	end)
	return best, assists
end

local function fall(victim: Fighter, by: Fighter?, moveId: string)
	local winner, assists = credit(victim)
	winner = winner or by
	if victim.Cast then
		victim.Cast:Stop("Knockout")
	end
	Push.stop(victim)
	if winner then
		SlowMotion.give({ winner, victim }, RULES.SlowRate, RULES.SlowSeconds)
		Health.heal(winner, Config.Fight.Health.KnockoutHeal)
	end
	local ids = {}
	for _, helper in assists do
		table.insert(ids, helper.Id)
	end
	Tell.near(victim, {
		Kind = "Knockout",
		Victim = victim.Id,
		By = if winner then winner.Id else nil,
		Assists = ids,
		Move = moveId,
	})
	damageTo[victim] = nil
	for key in victim.Memory do
		if string.sub(key, 1, 4) ~= "Keep" then
			victim.Memory[key] = nil
		end
	end
	victim.Maid:Clean()
	if winner and winner.Kit.Knockout then
		winner.Kit.Knockout(winner, victim)
	end
	Events.KnockedOut:Fire(victim, winner, assists)
end

------------------------------------------------------------------------------------------------
-- Up and down
------------------------------------------------------------------------------------------------

local function gainEval(fighter: Fighter, damage: number, gave: boolean)
	if fighter.Character.Meter ~= "Eval" or fighter.Player and fighter.Safe then
		return
	end
	local now = Tell.timeOf(fighter)
	local before = fighter.Eval.value
	if gave then
		EvalBar.onDamageDealt(fighter.Eval, damage * Rules.EvalRate, EVAL, now)
	else
		EvalBar.onDamageTaken(fighter.Eval, damage * Rules.EvalRate, EVAL, now)
	end
	if fighter.Eval.value ~= before then
		fighter.Model:SetAttribute("Eval", fighter.Eval.value)
		Tell.vitals(fighter, { Kind = "Meter", Eval = fighter.Eval.value, Score = fighter.Score })
	end
end

-- Takes health. source: a move id or a word for the K.O. list. Returns what was taken and whether that was the end.
function Health.take(victim: Fighter, amount: number, source: string, mayKill: boolean, by: Fighter?): (number, boolean)
	local taken, killed
	if mayKill then
		taken, killed = FighterState.takeDamage(victim.State, amount)
	else
		taken, killed = FighterState.takeNonLethalDamage(victim.State, amount), false
	end
	if taken > 0 then
		show(victim)
		gainEval(victim, taken, false)
		lastFight[victim] = os.clock()
		if by and by ~= victim then
			note(victim, by, taken)
			gainEval(by, taken, true)
		end
		Events.Hurt:Fire(victim, taken, source, by)
	end
	return taken, killed
end

-- The K.O. itself, apart from Health.take so that the blow can be told first.
function Health.fall(victim: Fighter, by: Fighter?, source: string)
	fall(victim, by, source)
end

function Health.heal(fighter: Fighter, amount: number): number
	local healed = FighterState.heal(fighter.State, amount)
	if healed > 0 then
		show(fighter)
	end
	return healed
end

Events.FighterRemoved:Connect(function(fighter)
	damageTo[fighter], lastFight[fighter] = nil, nil
	for _, records in damageTo do
		for i = #records, 1, -1 do
			if records[i].By == fighter then
				table.remove(records, i)
			end
		end
	end
end)

return Health
