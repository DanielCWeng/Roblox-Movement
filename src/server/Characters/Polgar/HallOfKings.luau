--!strict
--[[
	HallOfKings: the rules inside her domain. Seven giant kings; a cord catches on every crown, and only she has cords. Each hit
	of hers fells one, and the floor gets smaller. Whoever parries her puts one back. The last one falls into the middle, on
	everybody who doesn't block, and then it is over.
	The attribute "KingsFallen" on her model tells every client how many are down.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Grips = require("@game/ReplicatedStorage/Shared/Grips")
local Hits = require("../../Fight/Hits")
local KingRing = require("@game/ReplicatedStorage/Shared/Core/KingRing")
local Swings = require("./Swings")
local Tell = require("../../Fight/Tell")

type Domain = FightTypes.Domain
type Fighter = FightTypes.Fighter

local FALLEN = "KingsFallen"
local BODY = Vector3.new(6, 24, 6) -- what one can't walk through
local LAST_FALLS = 1.1 -- seconds from the last hit until it lies there

local function put(domain: Domain, name: string, size: Vector3, at: CFrame, solid: boolean): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Size, part.CFrame = size, at
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, solid, false, solid
	part.Transparency = 1
	part:SetAttribute("Arena", domain.Owner.Arena)
	domain.Maid:Add(part)
	return part
end

-- The crown for the cords and the trunk to stand behind. What one sees of it is built by the client.
local function raise(domain: Domain, index: number)
	local params = domain.Params
	local x, z = KingRing.place(params :: any, index)
	local foot = domain.Center * CFrame.new(x, 0, z)
	local trunk = put(domain, "KingTrunk", BODY, foot * CFrame.new(0, BODY.Y / 2, 0), true)
	local crown =
		put(domain, "KingCrown", Vector3.one * 3, foot * CFrame.new(0, params.KingHeight * params.CrownShare, 0), false)
	crown:AddTag(Grips.Tag)
	trunk.Parent, crown.Parent = workspace, workspace
	domain.Memory.Kings[index] = { trunk, crown }
end

local function strikeDown(domain: Domain, index: number)
	for _, part in domain.Memory.Kings[index] or {} do
		domain.Maid:Remove(part)
	end
	domain.Memory.Kings[index] = nil
end

local function setFallen(domain: Domain, fallen: number)
	domain.Memory.Fallen = fallen
	domain.Owner.Model:SetAttribute(FALLEN, fallen)
	domain:SetFloor(KingRing.floor(domain.Params :: any, fallen))
end

local function lastOne(domain: Domain)
	local owner, params = domain.Owner, domain.Params
	domain:Show("LastKing", { Seconds = LAST_FALLS })
	Tell.near(owner, { Kind = "Say", Fighter = owner.Id, Line = "LastKing" })
	domain.Memory.Ends = Fighters.time(owner) + LAST_FALLS
	domain.Memory.LastBlow = {
		Damage = params.LastDamage,
		Down = 50,
		Stop = 10,
		Guard = 40,
		Launch = { Distance = 10, Height = 6 },
		Grounded = true,
		NonLethal = false,
		Parryable = false,
		Shake = "Heavy",
	}
end

local function fell(domain: Domain, victim: Fighter?)
	local memory, params = domain.Memory, domain.Params
	local index = memory.Fallen + 1
	if index > params.Kings then
		return
	end
	memory.FellAt = Fighters.time(domain.Owner)
	strikeDown(domain, index)
	domain:Show("KingFalls", { Index = index, On = if victim then victim.Id else nil })
	setFallen(domain, index)
	if index == params.Kings then
		lastOne(domain)
	end
end

local function standUp(domain: Domain)
	local memory = domain.Memory
	for _ = 1, domain.Params.StandsUpAgain do
		-- The first one fell for the opening and stays down; after the last one nothing helps.
		if memory.Fallen > 1 and not memory.Ends then
			raise(domain, memory.Fallen)
			domain:Show("KingRises", { Index = memory.Fallen })
			setFallen(domain, memory.Fallen - 1)
		end
	end
end

return {
	Opened = function(domain)
		local params, owner = domain.Params, domain.Owner
		domain.Memory.Kings, domain.Memory.Fallen, domain.Memory.FellAt = {}, 0, -math.huge
		for index = 1, params.Kings do
			raise(domain, index)
		end
		Swings.free(owner, params.SwingCooldown)
		fell(domain, nil)
		domain.Memory.FellAt = -math.huge -- her first hit always fells one
		for _, fighter in table.clone(domain.Inside) do
			Hits.hurt(fighter, params.OpenDamage * domain:Affects(fighter), "Domain", false, owner)
		end
	end,
	Step = function(domain)
		local memory, owner = domain.Memory, domain.Owner
		if memory.Ends and Fighters.time(owner) >= memory.Ends then
			memory.Ends = math.huge
			for _, fighter in table.clone(domain.Inside) do
				if domain:Affects(fighter) > 0 then
					Hits.deal(owner, fighter, memory.LastBlow, {
						MoveId = "Domain",
						Family = "Domain",
						From = domain.Center.Position,
					})
				end
			end
			domain:Close("Empty")
		end
	end,
	Hit = function(domain, blow)
		local memory = domain.Memory
		if blow.Attacker ~= domain.Owner or blow.MoveId == "Domain" then
			return
		elseif blow.Outcome == "Parried" then
			standUp(domain)
		elseif blow.Outcome == "Hit" or blow.Outcome == "GuardBreak" then
			if memory.Ends or Fighters.time(domain.Owner) - memory.FellAt < domain.Params.BetweenSeconds then
				return
			end
			blow.Damage += domain.Params.FallDamage * domain:Affects(blow.Victim)
			fell(domain, blow.Victim)
		end
	end,
	Closed = function(domain)
		Swings.free(domain.Owner, nil)
		domain.Owner.Model:SetAttribute(FALLEN, nil)
	end,
} :: FightTypes.DomainRules
