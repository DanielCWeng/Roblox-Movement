--!strict
--[[
	ThePark: the rules inside its domain. Somebody has the bread, and the flock runs after them: faster than walking, slower than
	sprinting. Landing a hit, or a parry, hands the bread to the other one. It pecks nobody who is being hit or lying down: a
	flock has manners. The Pigeon can get the bread too, and is pecked half as hard.
	Clients run the same flock with Core/Crumbs; "Bread" says who has it now, "Pecked" sets it right again.
]]

local Crumbs = require("@game/ReplicatedStorage/Shared/Core/Crumbs")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Tell = require("../../Fight/Tell")

type Domain = FightTypes.Domain
type Fighter = FightTypes.Fighter
type Bread = { Index: number, Holder: Fighter, Since: number, X: number, Z: number, NextPeck: number }

local FLOOR_STEP = 1 -- studs: the floor shrinks in steps, a message each

local function isThere(domain: Domain, fighter: Fighter): boolean
	return not fighter.State.dead
		and Fighters.get(fighter.Id) == fighter
		and (fighter == domain.Owner or table.find(domain.Inside, fighter) ~= nil)
end

local function hand(domain: Domain, bread: Bread, to: Fighter, from: Fighter?)
	bread.Holder, bread.Since = to, Fighters.time(domain.Owner)
	domain:Show("Bread", {
		Index = bread.Index,
		To = to.Id,
		From = if from then from.Id else nil,
		At = Vector3.new(bread.X, 0, bread.Z),
	})
end

local function breadOf(domain: Domain, fighter: Fighter): Bread?
	for _, bread in domain.Memory.Breads :: { Bread } do
		if bread.Holder == fighter then
			return bread
		end
	end
	return nil
end

-- Somebody without one: an opponent if there is one, or the Pigeon itself.
local function anybody(domain: Domain): Fighter
	for _, fighter in domain.Inside do
		if isThere(domain, fighter) and not breadOf(domain, fighter) then
			return fighter
		end
	end
	return domain.Owner
end

local function place(domain: Domain, fighter: Fighter): (number, number)
	local at = domain.Center:PointToObjectSpace(fighter.Root.Position)
	return at.X, at.Z
end

local function peck(domain: Domain, bread: Bread)
	local owner, holder, params = domain.Owner, bread.Holder, domain.Params
	local share = if holder == owner then params.OwnerShare else domain:Affects(holder)
	if share <= 0 then
		return
	end
	domain:Show("Pecked", { Index = bread.Index, Victim = holder.Id, At = Vector3.new(bread.X, 0, bread.Z) })
	Hits.hurt(holder, params.PeckDamage * share, "Domain", holder ~= owner, if holder == owner then nil else owner)
end

local function run(domain: Domain, bread: Bread, now: number, dt: number)
	if not isThere(domain, bread.Holder) then
		hand(domain, bread, anybody(domain), nil)
	end
	local holder = bread.Holder
	local x, z = place(domain, holder)
	local near
	bread.X, bread.Z, near = Crumbs.follow(domain.Params :: any, bread.X, bread.Z, x, z, now - bread.Since, dt)
	local state, own = holder.State, Fighters.time(holder)
	local open = not FighterState.isStunned(state, own) and not FighterState.isRagdolled(state, own)
	if near and open and now >= bread.NextPeck and not FighterState.isInvulnerable(state, own) then
		bread.NextPeck = now + domain.Params.PeckEvery
		peck(domain, bread)
	end
end

return {
	Opened = function(domain)
		local params, owner = domain.Params, domain.Owner
		local breads: { Bread } = {}
		domain.Memory.Breads, domain.Memory.OpenedAt = breads, nil
		domain:SetFloor(params.FloorFrom)
		domain.Memory.Floor = params.FloorFrom
		local victims = table.clone(domain.Inside)
		for index = 1, math.min(#victims, Crumbs.breads(params :: any, #victims)) do
			local angle = index * 2.4
			local bread: Bread = {
				Index = index,
				Holder = victims[index],
				Since = Fighters.time(owner),
				X = math.sin(angle) * params.FlockStart,
				Z = math.cos(angle) * params.FlockStart,
				NextPeck = 0,
			}
			breads[index] = bread
			hand(domain, bread, victims[index], nil)
		end
		for _, fighter in victims do
			Hits.hurt(fighter, params.OpenDamage * domain:Affects(fighter), "Domain", false, owner)
		end
	end,
	Step = function(domain, dt)
		local memory, params, now = domain.Memory, domain.Params, Fighters.time(domain.Owner)
		if not memory.OpenedAt then
			memory.OpenedAt = now
			for _, bread in memory.Breads :: { Bread } do
				bread.Since = now -- the scene doesn't count
			end
		end
		for _, bread in memory.Breads :: { Bread } do
			run(domain, bread, now, dt)
		end
		local share = (now - memory.OpenedAt) / math.max(1, domain.EndsAt - memory.OpenedAt)
		local floor = math.ceil(Crumbs.floor(params :: any, share) / FLOOR_STEP) * FLOOR_STEP
		if floor < memory.Floor then
			memory.Floor = floor
			domain:SetFloor(floor)
		end
	end,
	Hit = function(domain, blow)
		if blow.MoveId == "Domain" or not domain.Memory.Breads then
			return
		end
		local from, to = blow.Attacker, blow.Victim
		if blow.Outcome == "Parried" then
			from, to = to, from
		elseif blow.Outcome ~= "Hit" and blow.Outcome ~= "GuardBreak" then
			return
		end
		local bread = breadOf(domain, from)
		if not bread or breadOf(domain, to) then
			return
		end
		if Fighters.time(domain.Owner) - bread.Since >= domain.Params.HoldSeconds then
			hand(domain, bread, to, from)
			if to == domain.Owner then
				Tell.near(to, { Kind = "Say", Fighter = to.Id, Line = "BreadBack" })
			end
		end
	end,
} :: FightTypes.DomainRules
