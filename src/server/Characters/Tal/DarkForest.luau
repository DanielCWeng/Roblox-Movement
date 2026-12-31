--!strict
--[[
	DarkForest: the rules inside his domain. Two and two are five: every blow in there does more than it should, his and theirs. After
	a while one path is lit, and whoever stands in its light alone for long enough is out: one person, once. If that is he,
	everybody he leaves behind is lost in there, and it is over.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Tell = require("../../Fight/Tell")

type Domain = FightTypes.Domain
type Fighter = FightTypes.Fighter

local TURNS = { 90, 210 } -- degrees from one path to the next: never the same trees twice

local random = Random.new()

local function say(domain: Domain, line: string)
	Tell.near(domain.Owner, { Kind = "Say", Fighter = domain.Owner.Id, Line = line })
end

local function spotOf(domain: Domain): Vector3
	local memory = domain.Memory
	return (domain.Center * CFrame.Angles(0, memory.Angle, 0) * CFrame.new(0, 0, -domain.Params.Path.Studs)).Position
end

local function everybody(domain: Domain): { Fighter }
	local list = table.clone(domain.Inside)
	table.insert(list, domain.Owner)
	return list
end

-- He knows the way a moment before anybody else.
local function warn(domain: Domain)
	local memory = domain.Memory
	memory.Angle += math.rad(random:NextNumber(TURNS[1], TURNS[2]))
	memory.State, memory.Left = "Warned", domain.Params.Path.WarnSeconds
	if domain.Owner.Player then
		Net.tell("Scene", { domain.Owner.Player }, {
			Kind = "DomainShow",
			Slot = domain.Slot,
			Cue = "PathSoon",
			Data = { Angle = memory.Angle, Seconds = memory.Left },
		})
	end
end

local function light(domain: Domain)
	local memory, rules = domain.Memory, domain.Params.Path
	memory.State, memory.Left = "Open", rules.StaysSeconds
	memory.By, memory.Held = nil, 0
	domain:Show("Path", { Angle = memory.Angle, Seconds = rules.StaysSeconds })
	if not memory.SaidPath then
		memory.SaidPath = true
		say(domain, "PathOpen")
	end
end

local function darken(domain: Domain)
	local memory, rules = domain.Memory, domain.Params.Path
	memory.State, memory.Left = "Dark", rules.PauseSeconds
	domain:Show("PathGone")
end

-- Whoever could walk out now: alone in the light, on their feet.
local function alone(domain: Domain): Fighter?
	local spot, radius = spotOf(domain), domain.Params.Path.Radius
	local found: Fighter? = nil
	for _, fighter in everybody(domain) do
		local way = fighter.Root.Position - spot
		if fighter.State.dead or Vector3.new(way.X, 0, way.Z).Magnitude > radius then
			continue
		elseif found then
			return nil -- it is wide enough for one
		end
		found = fighter
	end
	local now = if found then Fighters.time(found) else 0
	if found and (FighterState.isRagdolled(found.State, now) or FighterState.isStunned(found.State, now)) then
		return nil
	end
	return found
end

local function leave(domain: Domain, fighter: Fighter)
	local memory, rules = domain.Memory, domain.Params.Path
	memory.State = "Used"
	domain:Show("PathUsed", { Fighter = fighter.Id })
	if fighter ~= domain.Owner then
		say(domain, "PathTheirs")
		Hits.heal(fighter, rules.HealsOut)
		domain:LetOut(fighter)
		return
	end
	say(domain, "PathMine")
	Events.Deed:Fire(fighter, "WideEnoughForOne", 1)
	for _, other in table.clone(domain.Inside) do
		Hits.hurt(other, rules.LeftBehind * domain:Affects(other), "Domain", true, fighter)
	end
	domain:Close("WalkedOut")
end

local function watchPath(domain: Domain, dt: number)
	local memory = domain.Memory
	local by = alone(domain)
	if by ~= memory.By then
		memory.By, memory.Held = by, 0
		domain:Show("PathHeld", { Fighter = if by then by.Id else nil, Seconds = domain.Params.Path.HoldSeconds })
	elseif by then
		memory.Held += dt
		if memory.Held >= domain.Params.Path.HoldSeconds then
			leave(domain, by)
		end
	end
end

return {
	Opened = function(domain)
		local memory, rules = domain.Memory, domain.Params
		memory.State, memory.Left = "Dark", rules.Path.FirstAfterSeconds - rules.Path.WarnSeconds
		memory.Angle = random:NextNumber(0, 2 * math.pi)
		domain.Owner.Memory.InForest = true
		for _, fighter in table.clone(domain.Inside) do
			Hits.hurt(fighter, rules.OpenDamage * domain:Affects(fighter), "Domain", false, domain.Owner)
		end
	end,
	Step = function(domain, dt)
		local memory = domain.Memory
		if memory.State == "Used" then
			return
		elseif memory.State == "Open" then
			watchPath(domain, dt)
		end
		memory.Left -= dt
		if memory.Left > 0 or memory.State == "Used" then
			return
		elseif memory.State == "Dark" then
			warn(domain)
		elseif memory.State == "Warned" then
			light(domain)
		elseif not memory.By then -- nobody is thrown out of the light in the last moment
			darken(domain)
		end
	end,
	Hit = function(domain, blow)
		local victim = blow.Victim
		local share = if victim == domain.Owner then 1 else domain:Affects(victim)
		blow.Damage *= 1 + (domain.Params.Wrong - 1) * share
	end,
	Closed = function(domain)
		domain.Owner.Memory.InForest = nil
	end,
} :: FightTypes.DomainRules
