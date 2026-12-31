--!strict
--[[
	FirstBoard: the rules inside his domain. The four arms of the old game take their turns, always in the same order (Core/FourArms).
	The floor shows everybody where the next one strikes, in time to walk away from it; he alone is also told the turns after
	that, so he can fight people into them. Whoever parries him makes the arm whose turn it is stay where it is.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local FourArms = require("@game/ReplicatedStorage/Shared/Core/FourArms")
local Hits = require("../../Fight/Hits")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Tell = require("../../Fight/Tell")

type Domain = FightTypes.Domain
type Fighter = FightTypes.Fighter

local BODY = 1.3 -- studs from the middle of a body to its side

local random = Random.new()

local function placeOf(domain: Domain, fighter: Fighter): Vector3
	return domain.Center:PointToObjectSpace(Fighters.feet(fighter).Position)
end

-- The square a turn is laid for: often one somebody stands on, otherwise any.
local function aimed(domain: Domain): (number, number)
	local rules, inside = domain.Params, domain.Inside
	if #inside > 0 and random:NextNumber() < rules.PerPersonFrom then
		local at = placeOf(domain, inside[random:NextInteger(1, #inside)])
		return FourArms.square(rules :: any, at.X, at.Z)
	end
	return random:NextInteger(1, rules.Squares), random:NextInteger(1, rules.Squares)
end

-- Keeps the plan as long as he sees ahead, and tells him alone.
local function think(domain: Domain)
	local memory, rules = domain.Memory, domain.Params
	while #memory.Turns < rules.SeesAhead do
		memory.Planned += 1
		local file, rank = aimed(domain)
		local turned = random:NextNumber() < 0.5
		table.insert(memory.Turns, FourArms.plan(rules :: any, memory.Planned, file, rank, turned))
	end
	local player = domain.Owner.Player
	if player then
		Net.tell("Scene", { player }, {
			Kind = "DomainShow",
			Slot = domain.Slot,
			Cue = "Ahead",
			Data = { Turns = table.clone(memory.Turns) },
		})
	end
end

local function armOf(domain: Domain, turn: FourArms.Turn): any
	return domain.Params.Arms[turn.Arm]
end

local function warn(domain: Domain)
	local memory = domain.Memory
	local turn: FourArms.Turn = memory.Turns[1]
	local seconds = armOf(domain, turn).WarnSeconds
	memory.State, memory.Left = "Warned", seconds
	domain:Show("ArmWarns", { Turn = turn, Seconds = seconds })
	if FourArms.Names[turn.Arm] == "Elephant" and not memory.SaidElephant then
		memory.SaidElephant = true
		Tell.near(domain.Owner, { Kind = "Say", Fighter = domain.Owner.Id, Line = "Elephant" })
	end
end

local function strike(domain: Domain)
	local memory, owner = domain.Memory, domain.Owner
	local turn: FourArms.Turn = table.remove(memory.Turns, 1) :: any
	memory.State, memory.Left = "Pause", domain.Params.PauseSeconds
	domain:Show("ArmStrikes", { Turn = turn })
	local x, z = FourArms.middle(domain.Params :: any, turn.File, turn.Rank)
	for _, fighter in table.clone(domain.Inside) do
		local at, share = placeOf(domain, fighter), domain:Affects(fighter)
		if share > 0 and FourArms.strikes(domain.Params :: any, turn, at.X, at.Z, BODY) then
			local hit: any = table.clone(armOf(domain, turn).Hit)
			hit.Damage *= share
			hit.Parryable = false
			Hits.deal(owner, fighter, hit, {
				MoveId = "Domain",
				Family = "Domain",
				From = (domain.Center * CFrame.new(x, 3, z)).Position,
			})
		end
	end
	think(domain)
end

return {
	Opened = function(domain)
		local memory, rules = domain.Memory, domain.Params
		memory.Turns, memory.Planned = {}, 0
		memory.State, memory.Left = "Pause", rules.FirstAfterSeconds
		think(domain)
		for _, fighter in table.clone(domain.Inside) do
			Hits.hurt(fighter, rules.OpenDamage * domain:Affects(fighter), "Domain", false, domain.Owner)
		end
	end,
	Step = function(domain, dt)
		local memory = domain.Memory
		memory.Left -= dt
		if memory.Left > 0 then
			return
		elseif memory.State == "Pause" then
			warn(domain)
		else
			strike(domain)
		end
	end,
	Hit = function(domain, blow)
		local memory = domain.Memory
		if blow.Attacker ~= domain.Owner or blow.Outcome ~= "Parried" or blow.MoveId == "Domain" then
			return
		elseif memory.State == "Warned" then
			local turn = table.remove(memory.Turns, 1)
			memory.State, memory.Left = "Pause", domain.Params.PauseSeconds
			domain:Show("ArmStays", { Turn = turn })
			think(domain)
		end
	end,
} :: FightTypes.DomainRules
