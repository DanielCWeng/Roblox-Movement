--!strict
--[[
	OnePlusZero: the rules inside Hikaru's domain. Everybody has a minute, six times too fast. Whoever acts stops their own
	clock and starts the other side's; whoever dawdles on their turn freezes; an empty clock is the flag. Core/BulletClock counts.
	Two attributes of the model tell every client: "BulletClock", the seconds left, and "BulletRuns", whether it runs.
]]

local BulletClock = require("@game/ReplicatedStorage/Shared/Core/BulletClock")
local Domains = require("../../Fight/Domains")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Tell = require("../../Fight/Tell")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
type Domain = FightTypes.Domain

local LEFT, RUNS = "BulletClock", "BulletRuns"
local WALKING = 4 -- studs per second from which somebody counts as doing something

local OnePlusZero = {}

local function clocks(domain: Domain): { [Fighter]: BulletClock.Clock }
	domain.Memory.Clocks = domain.Memory.Clocks or {}
	return domain.Memory.Clocks
end

local function tell(fighter: Fighter, clock: BulletClock.Clock)
	fighter.Model:SetAttribute(LEFT, math.ceil(clock.Left))
	fighter.Model:SetAttribute(RUNS, clock.Runs)
end

-- The guests begin with a running clock, he doesn't: it is their move.
local function clockOf(domain: Domain, fighter: Fighter): BulletClock.Clock
	local known: BulletClock.Clock? = clocks(domain)[fighter]
	if known then
		return known
	end
	local clock = BulletClock.new(domain.Params :: any, fighter ~= domain.Owner)
	clocks(domain)[fighter] = clock
	tell(fighter, clock)
	return clock
end

local function freeze(domain: Domain, fighter: Fighter, seconds: number, cue: string)
	local lasts = seconds * domain:Affects(fighter)
	if fighter.Cast then
		fighter.Cast:Stop("Hit")
	end
	FighterState.applyStun(fighter.State, Fighters.time(fighter), lasts, "Stun")
	Tell.body(fighter, { Kind = "Stun", Frames = math.round(lasts * 60), Reason = "Stagger" })
	domain:Show(cue, { Fighter = fighter.Id, Seconds = lasts })
end

local function flag(domain: Domain, fighter: Fighter)
	local owner, params = domain.Owner, domain.Params
	freeze(domain, fighter, params.FlagFreezeSeconds, "Flag")
	Tell.near(owner, { Kind = "Say", Fighter = owner.Id, Line = "Flagged" })
	-- Losing on time is losing; only he himself never falls to his own clock.
	local isOwner = fighter == owner
	Hits.hurt(
		fighter,
		params.FlagDamage * domain:Affects(fighter),
		"Domain",
		not isOwner,
		if isOwner then nil else owner
	)
end

local function isBusy(fighter: Fighter): boolean
	local can = FighterState.canAct(fighter.State, Fighters.time(fighter))
	local speed = fighter.Root.AssemblyLinearVelocity
	return not can or fighter.Cast ~= nil or Vector3.new(speed.X, 0, speed.Z).Magnitude > WALKING
end

local function stepOne(domain: Domain, fighter: Fighter, dt: number)
	local clock = clockOf(domain, fighter)
	local news = BulletClock.step(clock, dt, domain:Affects(fighter), isBusy(fighter), domain.Params :: any)
	tell(fighter, clock)
	if news == "Flag" then
		flag(domain, fighter)
	elseif news == "Idle" then
		freeze(domain, fighter, domain.Params.IdleFreezeSeconds, "Idle")
	end
end

OnePlusZero.rules = {
	Opened = function(domain)
		clockOf(domain, domain.Owner)
		for _, fighter in domain.Inside do
			clockOf(domain, fighter)
		end
	end,
	Step = function(domain, dt)
		stepOne(domain, domain.Owner, dt)
		for _, fighter in table.clone(domain.Inside) do
			stepOne(domain, fighter, dt)
		end
	end,
	Acted = function(domain, fighter)
		local others = {}
		if fighter == domain.Owner then
			for _, guest in domain.Inside do
				table.insert(others, clockOf(domain, guest))
			end
		else
			table.insert(others, clockOf(domain, domain.Owner))
		end
		local mine = clockOf(domain, fighter)
		if mine.Runs then
			domain:Show("Press", { Fighter = fighter.Id })
		end
		BulletClock.press(mine, others, domain.Params :: any)
	end,
	Closed = function(domain)
		for fighter in clocks(domain) do
			fighter.Model:SetAttribute(LEFT, nil)
			fighter.Model:SetAttribute(RUNS, nil)
		end
	end,
} :: FightTypes.DomainRules

-- In his own domain he is ahead of the clock: every wind-up is shorter.
function OnePlusZero.hurry(fighter: Fighter, move: Types.Move)
	local domain = Domains.of(fighter)
	if domain and domain.Owner == fighter and move.Kind ~= "Domain" then
		move.Startup = math.max(1, math.round(move.Startup * domain.Params.OwnerStartup))
	end
end

return OnePlusZero
