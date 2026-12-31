--!strict
--[[
	Meadow: the rules inside her domain. A chessboard is mown into the grass. Every few seconds a cow runs along one of its lanes, from
	one edge to the other, through the square where somebody stands; the lane trembles before that, so there is time to step off.
	Whoever is hit flies. She alone can jump on: in the way of a cow she is carried, and comes off it faster and stronger.
]]

local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Pace = require("../../Body/Pace")
local Runs = require("./Runs")
local Tell = require("../../Fight/Tell")

type Domain = FightTypes.Domain
type Fighter = FightTypes.Fighter

local PACE = "Lift"
local ON_LANE = 1.5 -- studs she may stand beside a lane and still get on

local function guests(domain: Domain): { Fighter }
	local list = {}
	for _, guest in domain.Inside do
		if not guest.State.dead and domain:Affects(guest) > 0 then
			table.insert(list, guest)
		end
	end
	return list
end

-- The lane that goes through this place: along z (a file) or along x (a rank).
local function laneThrough(domain: Domain, place: Vector3, file: boolean): number
	local params = domain.Params
	local p = domain.Center:PointToObjectSpace(place)
	local across = if file then p.X else p.Z
	return math.clamp(math.floor(across / params.LaneStuds + params.Lanes / 2) + 1, 1, params.Lanes)
end

local function lineOf(domain: Domain, lane: number, file: boolean, back: boolean): (CFrame, number)
	local params = domain.Params
	local across = (lane - 0.5 - params.Lanes / 2) * params.LaneStuds
	local reach = math.sqrt(math.max(0, params.FloorRadius ^ 2 - across ^ 2)) + 4
	local from = if file then Vector3.new(across, 0, reach) else Vector3.new(reach, 0, across)
	local to = if file then Vector3.new(across, 0, -reach) else Vector3.new(-reach, 0, across)
	if back then
		from, to = to, from
	end
	return domain.Center * CFrame.lookAt(from, to), reach * 2
end

local function send(domain: Domain, lane: number, file: boolean)
	local memory, params, owner = domain.Memory, domain.Params, domain.Owner
	memory.Back = not memory.Back
	local line, length = lineOf(domain, lane, file, memory.Back)
	local wait = params.WarnSeconds * 60
	domain:Show("Lane", { Lane = lane, File = file, Back = memory.Back, Seconds = params.WarnSeconds })
	table.insert(memory.Lines, {
		Line = line,
		Length = length,
		Starts = Fighters.time(owner) + params.WarnSeconds,
		Used = false,
	})
	Runs.start(owner, nil, {
		From = line,
		Length = length,
		Speed = params.CowSpeed,
		Half = params.LaneStuds / 2 - 1.2, -- a little less than what is shown: the edge of a lane is safe
		Look = "Cow",
		Contact = params.Hit,
		Wait = wait,
		Ghost = true,
		Family = "Domain",
		MoveId = "Domain",
		Skips = function(victim)
			return domain:Affects(victim) <= 0
		end,
	})
end

local function stampede(domain: Domain)
	local memory, params = domain.Memory, domain.Params
	local here = guests(domain)
	if #here == 0 then
		return
	end
	memory.Count += 1
	memory.File = not memory.File
	local one = here[(memory.Count - 1) % #here + 1]
	send(domain, laneThrough(domain, one.Root.Position, memory.File), memory.File)
	if memory.Count >= params.TwoFrom then
		-- The second one crosses it, through the next guest or through where the first is running to.
		local other = here[memory.Count % #here + 1]
		local at = other.Root.Position + other.Root.AssemblyLinearVelocity * params.WarnSeconds * 0.5
		send(domain, laneThrough(domain, at, not memory.File), not memory.File)
	end
end

------------------------------------------------------------------------------------------------
-- She gets on
------------------------------------------------------------------------------------------------

local function lift(domain: Domain)
	local memory, params, owner = domain.Memory, domain.Params, domain.Owner
	local now = Fighters.time(owner)
	memory.LiftUntil = now + params.LiftSeconds
	memory.Stronger = true
	Pace.set(owner, PACE, params.LiftSpeed)
	for key in table.clone(owner.Cooldowns.readyAt) do
		local left = Cooldowns.remaining(owner.Cooldowns, key, now)
		if left > 0 then
			Cooldowns.refund(owner.Cooldowns, key, params.LiftCooldown)
			left = math.max(0, left - params.LiftCooldown)
			Tell.vitals(owner, { Kind = "Cooldown", Move = key, EndsAt = Tell.now() + left, Seconds = left })
		end
	end
	domain:Show("Lift", { Fighter = owner.Id, Seconds = params.LiftSeconds })
	Tell.near(owner, { Kind = "Say", Fighter = owner.Id, Line = "Lift" })
end

local function stepLifts(domain: Domain)
	local memory, params, owner = domain.Memory, domain.Params, domain.Owner
	local now = Fighters.time(owner)
	for i = #memory.Lines, 1, -1 do
		local line = memory.Lines[i]
		local gone = (now - line.Starts) * params.CowSpeed
		if gone > line.Length then
			table.remove(memory.Lines, i)
		elseif gone >= 0 and not line.Used then
			local p = (line.Line * CFrame.new(0, 0, -gone)):PointToObjectSpace(owner.Root.Position)
			if math.abs(p.X) <= params.LaneStuds / 2 + ON_LANE and math.abs(p.Z) <= 5 then
				line.Used = true
				lift(domain)
			end
		end
	end
	if memory.LiftUntil and now >= memory.LiftUntil then
		memory.LiftUntil, memory.Stronger = nil, false
		Pace.set(owner, PACE, 1)
	end
end

return {
	Opened = function(domain)
		local params, owner = domain.Params, domain.Owner
		local memory = domain.Memory
		memory.Lines, memory.Count, memory.File, memory.Back = {}, 0, false, false
		memory.NextAt = nil
		for _, fighter in table.clone(domain.Inside) do
			Hits.hurt(fighter, params.OpenDamage * domain:Affects(fighter), "Domain", false, owner)
		end
	end,
	Step = function(domain)
		local memory, params, now = domain.Memory, domain.Params, Fighters.time(domain.Owner)
		memory.NextAt = memory.NextAt or now + params.FirstAfter
		if now >= memory.NextAt then
			memory.NextAt = now + params.EverySeconds
			stampede(domain)
		end
		stepLifts(domain)
	end,
	Hit = function(domain, blow)
		local memory = domain.Memory
		if blow.Attacker == domain.Owner and memory.Stronger and blow.MoveId ~= "Domain" and blow.Outcome == "Hit" then
			memory.Stronger = false
			blow.Damage *= domain.Params.LiftDamage
		end
	end,
	Closed = function(domain)
		Pace.set(domain.Owner, PACE, 1)
	end,
} :: FightTypes.DomainRules
