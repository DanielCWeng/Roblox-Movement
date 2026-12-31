--!strict
--[[
	Mothership: the rules inside his domain. A beam wanders over the board; the squares it will cross glow a moment before. It
	lifts and burns whoever it finds, him too. Where it has been, knights come down. Every knight that finds somebody, and
	every wreath he brought along, brings the big one closer.
]]

local Aiming = require("./Aiming")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Push = require("../../Body/Push")
local Summons = require("./Summons")

type Fighter = FightTypes.Fighter
type Domain = FightTypes.Domain

-- One stretch of the beam's way. It is told a moment before the beam gets there.
type Leg = { From: Vector3, To: Vector3, Start: number, Seconds: number }
type Fall = { At: Vector3, Due: number, Last: Fighter? }
type Memory = {
	Legs: { Leg },
	Falls: { Fall },
	NextKnight: number,
	Given: number, -- towards the finisher
	Tick: { [Fighter]: number }, -- when the beam bites next
	Lifted: { [Fighter]: number },
}

local EDGE = 44 -- how far from the middle the beam goes
local BITE_EVERY = 0.5 -- seconds between two bites of the beam
local ID = "Domain"

local Mothership = {}

local function now(domain: Domain): number
	return Fighters.time(domain.Owner)
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function everybody(domain: Domain): { Fighter }
	local list = table.clone(domain.Inside)
	table.insert(list, domain.Owner)
	return list
end

------------------------------------------------------------------------------------------------
-- The beam
------------------------------------------------------------------------------------------------

-- Towards one of the guests, but past them: it wanders, it doesn't hunt.
local function nextGoal(domain: Domain, from: Vector3): Vector3
	local center = domain.Center.Position
	local guests = domain.Inside
	local aim = center
	if #guests > 0 then
		aim = guests[math.random(#guests)].Root.Position
	end
	local miss = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * domain.Params.BeamMiss * 2
	local to = Vector3.new(aim.X, center.Y, aim.Z) + miss
	local past = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if past.Magnitude > 1 then
		to += past.Unit * domain.Params.BeamPast
	end
	local off = to - center
	return if off.Magnitude > EDGE then center + off.Unit * EDGE else to
end

local function addLeg(domain: Domain, memory: Memory, from: Vector3, start: number)
	local to = nextGoal(domain, from)
	local leg: Leg = {
		From = from,
		To = to,
		Start = start,
		Seconds = math.max(0.4, flatDistance(from, to) / domain.Params.BeamSpeed),
	}
	table.insert(memory.Legs, leg)
	-- Times are his; clients get how long it is from now.
	domain:Show("Beam", {
		From = leg.From,
		To = leg.To,
		In = start - now(domain),
		Seconds = leg.Seconds,
		Warn = domain.Params.BeamWarnSeconds,
		Radius = domain.Params.BeamRadius,
	})
end

local function moveBeam(domain: Domain, memory: Memory): Vector3
	local time, legs = now(domain), memory.Legs
	local last = legs[#legs]
	if last.Start + last.Seconds - time <= domain.Params.BeamWarnSeconds + 0.1 then
		addLeg(domain, memory, last.To, last.Start + last.Seconds)
	end
	while #legs > 1 and time >= legs[1].Start + legs[1].Seconds do
		table.remove(legs, 1)
	end
	local leg = legs[1]
	return leg.From:Lerp(leg.To, math.clamp((time - leg.Start) / leg.Seconds, 0, 1))
end

local function burn(domain: Domain, memory: Memory, at: Vector3)
	local params, time = domain.Params, now(domain)
	for _, fighter in everybody(domain) do
		local share = domain:Affects(fighter) * (if fighter == domain.Owner then params.OwnerShare else 1)
		if fighter.State.dead or share <= 0 or flatDistance(fighter.Root.Position, at) > params.BeamRadius then
			continue
		end
		if time >= (memory.Tick[fighter] or 0) then
			memory.Tick[fighter] = time + BITE_EVERY
			Hits.hurt(fighter, params.BeamDamagePerSecond * BITE_EVERY * share, ID, false, domain.Owner)
		end
		if time >= (memory.Lifted[fighter] or 0) then
			memory.Lifted[fighter] = time + params.LiftEvery
			local toMiddle = Aiming.flat(at - fighter.Root.Position, fighter.Root.CFrame.LookVector)
			Push.launch(fighter, toMiddle, { Distance = 1.5, Height = params.LiftStuds * share }, 0)
			domain:Show("Lifted", { Fighter = fighter.Id })
		end
	end
end

------------------------------------------------------------------------------------------------
-- The knights
------------------------------------------------------------------------------------------------

local function given(domain: Domain, memory: Memory)
	memory.Given += 1
	domain:Show("Given", { Count = memory.Given, Of = domain.Params.LegacyForFinisher })
end

local function strikeWith(domain: Domain, fall: Fall, radius: number, hit: any): boolean
	local owner, struck = domain.Owner, false
	for _, victim in table.clone(domain.Inside) do
		if flatDistance(victim.Root.Position, fall.At) <= radius and Fighters.canHurt(owner, victim) then
			local outcome = Hits.deal(owner, victim, hit, { MoveId = ID, Family = "Domain", From = fall.At })
			struck = struck or Summons.connected(outcome)
		end
	end
	return struck
end

-- All of them together, on whoever was hit last.
local function theBigOne(domain: Domain, memory: Memory, victim: Fighter)
	local params = domain.Params
	memory.Given = 0
	Summons.setLegacy(domain.Owner, 0)
	table.insert(memory.Falls, { At = victim.Root.Position, Due = now(domain) + params.FinisherSeconds, Last = victim })
	domain:Show("BigOne", { Fighter = victim.Id, Seconds = params.FinisherSeconds, Follows = params.FinisherFollows })
end

local function land(domain: Domain, memory: Memory, fall: Fall)
	local params = domain.Params
	if fall.Last then
		domain:Show("BigOneLands", { At = fall.At })
		strikeWith(domain, fall, params.FinisherRadius, {
			Damage = params.FinisherDamage,
			Down = 60,
			Stop = 13,
			Guard = 60,
			Parryable = false,
			NonLethal = true,
			Launch = { Distance = 12, Height = 9 },
			Shake = "Heavy",
			Badge = "Brilliant",
		})
		return
	end
	local struck = strikeWith(domain, fall, params.KnightRadius, {
		Damage = params.KnightDamage,
		Stun = 22,
		Stop = 5,
		Guard = 14,
		Parryable = false,
		Shake = "Medium",
	})
	if struck then
		given(domain, memory)
	end
	if memory.Given >= params.LegacyForFinisher then
		local victim = Aiming.nearest(domain.Owner, fall.At, 200)
		if victim then
			theBigOne(domain, memory, victim)
		end
	end
end

local function dropKnights(domain: Domain, memory: Memory, beam: Vector3)
	local params, time = domain.Params, now(domain)
	if time >= memory.NextKnight then
		memory.NextKnight = time + params.KnightEvery
		table.insert(memory.Falls, { At = beam, Due = time + params.KnightSeconds, Last = nil })
		domain:Show("Knight", { At = beam, Seconds = params.KnightSeconds, Radius = params.KnightRadius })
	end
	for i = #memory.Falls, 1, -1 do
		local fall = memory.Falls[i]
		if fall.Last and fall.Due - time > params.FinisherSeconds - params.FinisherFollows then
			local at = fall.Last.Root.Position
			fall.At = Vector3.new(at.X, domain.Center.Position.Y, at.Z)
		end
		if time >= fall.Due then
			table.remove(memory.Falls, i)
			land(domain, memory, fall)
		end
	end
end

------------------------------------------------------------------------------------------------
-- What Fight/Domains calls
------------------------------------------------------------------------------------------------

local function memoryOf(domain: Domain): Memory
	return domain.Memory :: any
end

Mothership.Rules = {
	-- The snap of the beam in the scene. Never deadly.
	Opened = function(domain)
		for _, fighter in domain.Inside do
			Hits.hurt(fighter, domain.Params.SnapDamage * domain:Affects(fighter), ID, false, domain.Owner)
		end
	end,
	Step = function(domain, _dt)
		local memory = memoryOf(domain)
		if not memory.Legs then
			local start = now(domain)
			memory.Legs, memory.Falls, memory.Tick, memory.Lifted = {}, {}, {}, {}
			memory.NextKnight = start + domain.Params.KnightEvery
			memory.Given = domain.Owner.Memory.Legacy or 0
			domain:Show("Given", { Count = memory.Given, Of = domain.Params.LegacyForFinisher })
			addLeg(domain, memory, domain.Center.Position, start + domain.Params.BeamWarnSeconds)
		end
		local beam = moveBeam(domain, memory)
		if now(domain) >= memory.Legs[1].Start then
			burn(domain, memory, beam)
			dropKnights(domain, memory, beam)
		end
	end,
	Hit = function(domain, blow)
		if blow.MoveId == ID then
			blow.Damage *= domain:Affects(blow.Victim)
			if blow.Damage <= 0 then
				blow.Outcome = "Dodged"
			end
		end
	end,
} :: FightTypes.DomainRules

return Mothership
