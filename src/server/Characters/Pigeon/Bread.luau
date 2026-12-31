--!strict
--[[
	Bread: a whole roll, thrown. Whoever it hits is covered in crumbs, and the flock comes and eats off them until they dash or
	the crumbs are gone. A block keeps them clean. The attribute "Crumbs" on their model tells every client.
]]

local Dashes = require("../../Body/Dashes")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Covered = { Cast: Cast, Victim: Fighter, Until: number, Next: number }

local MARK = "Crumbs"

local Bread = {}

local covered: { [Fighter]: { Covered } } = setmetatable({}, { __mode = "k" }) :: any -- by who threw

local function clean(one: Covered, shaken: boolean)
	one.Victim.Model:SetAttribute(MARK, nil)
	one.Cast:Show("CrumbsGone", { Victim = one.Victim.Id, Shaken = shaken })
end

local function cover(cast: Cast, victim: Fighter)
	local fighter, params = cast.Fighter, cast.Params
	local list = covered[fighter] or {}
	covered[fighter] = list
	local now = Fighters.time(fighter)
	for i = #list, 1, -1 do
		if list[i].Victim == victim then
			table.remove(list, i)
		end
	end
	table.insert(list, {
		Cast = cast,
		Victim = victim,
		Until = now + params.ComesAfter + params.Seconds,
		Next = now + params.ComesAfter,
	})
	victim.Model:SetAttribute(MARK, fighter.Id)
	cast:Show("CrumbsOn", { Victim = victim.Id, ComesAfter = params.ComesAfter })
end

function Bread.throw(cast: Cast)
	local shot = cast.Params.Shot
	cast:Startup()
	cast:Say("Bread")
	cast:Shoot({
		From = cast:Muzzle(Vector3.new(0.8, 1.2, -2)),
		Speed = shot.Speed,
		Range = shot.Range,
		Radius = shot.Radius,
		Gravity = shot.Gravity,
		Look = "Loaf",
		Touched = function(victim)
			if victim and cast.Landed[victim] == "Hit" and not victim.State.dead then
				cover(cast, victim)
			end
		end,
	})
	cast:Recover()
end

function Bread.step(fighter: Fighter)
	local list = covered[fighter]
	if not list then
		return
	end
	local now = Fighters.time(fighter)
	for i = #list, 1, -1 do
		local one = list[i]
		local victim, params = one.Victim, (one.Cast.Move.Params or {}) :: any
		local gone = victim.State.dead or Fighters.get(victim.Id) ~= victim or victim.Arena ~= fighter.Arena
		if gone or now >= one.Until or Dashes.isDashing(victim) then
			table.remove(list, i)
			clean(one, not gone and now < one.Until)
		elseif now >= one.Next then
			one.Next += params.PeckEvery
			if Fighters.canHurt(fighter, victim) then
				one.Cast:Show("CrumbPeck", { Victim = victim.Id })
				Hits.hurt(victim, params.PeckDamage, "Bread", true, fighter)
			end
		end
	end
end

return Bread
