--!strict
--[[
	Cards: the big sister's fan. A card stays where it lands: on somebody, or as a small trap in the floor or a wall. All of
	them go off on the beat after next, and those on one person as a single blow, which a block takes from wherever it looks.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Rhythm = require("./Rhythm")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Stuck = { Cast: Cast, Count: number, Due: number }
type Lying = { Cast: Cast, At: Vector3, Arena: string, Due: number }

local MOVE_ID = "CardTrick"

local Cards = {}

local function stick(cast: Cast, victim: Fighter)
	local fighter, params = cast.Fighter, cast.Params
	if victim.State.dead or cast.Landed[victim] ~= "Hit" then
		return
	end
	local all: { [Fighter]: Stuck } = fighter.Memory.Stuck or {}
	fighter.Memory.Stuck = all
	local on = all[victim]
	if not on then
		on = { Cast = cast, Count = 0, Due = Rhythm.after(fighter, params.Beats) }
		all[victim] = on
	end
	on.Count = math.min(on.Count + 1, params.MostStuck)
	cast:Show("CardSticks", { Victim = victim.Id, Count = on.Count, Due = on.Due })
end

local function lie(cast: Cast, at: CFrame)
	local fighter = cast.Fighter
	local list: { Lying } = fighter.Memory.Lying or {}
	fighter.Memory.Lying = list
	local due = Rhythm.after(fighter, cast.Params.Beats)
	table.insert(list, { Cast = cast, At = at.Position, Arena = fighter.Arena, Due = due })
	cast:Show("CardLies", { At = at, Due = due })
end

function Cards.throw(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	for i = 1, params.Cards do
		local aside = math.rad((i - (params.Cards + 1) / 2) * params.FanDegrees)
		cast:Shoot({
			From = cast:Muzzle(Vector3.new(0.6, 0.8, -2)) * CFrame.Angles(0, -aside, 0),
			Speed = params.Speed,
			Range = params.Range,
			Radius = params.Radius,
			Look = "Card",
			Touched = function(victim, at)
				if Fighters.get(fighter.Id) ~= fighter or fighter.State.dead then
					return
				elseif victim then
					stick(cast, victim)
				else
					lie(cast, at)
				end
			end,
		})
	end
	cast:Recover()
end

local function goOff(cast: Cast, victim: Fighter, count: number)
	local hit = table.clone(cast.Params.Burst)
	hit.Damage = cast.Params.PerCard * count
	local look = victim.Root.CFrame.LookVector
	Hits.deal(cast.Fighter, victim, hit, {
		MoveId = MOVE_ID,
		Family = "Projectile",
		-- They sit on their chest: whichever way a block looks, it is between them.
		From = victim.Root.Position + (if victim.Player then victim.Aim.Look else look) * 2,
	})
end

function Cards.step(fighter: Fighter)
	local now = Tell.now()
	local stuck: { [Fighter]: Stuck } = fighter.Memory.Stuck or {}
	for victim, on in table.clone(stuck) do
		if now >= on.Due then
			stuck[victim] = nil
			if Fighters.get(victim.Id) == victim and Fighters.canHurt(fighter, victim) then
				goOff(on.Cast, victim, on.Count)
			end
		end
	end
	local lying: { Lying } = fighter.Memory.Lying or {}
	local near: { [Fighter]: { Cast: Cast, Count: number } } = {}
	for i = #lying, 1, -1 do
		local card = lying[i]
		if now >= card.Due then
			table.remove(lying, i)
			for _, victim in Fighters.near(card.Arena, card.At, card.Cast.Params.FloorRadius) do
				if Fighters.canHurt(fighter, victim) then
					near[victim] = near[victim] or { Cast = card.Cast, Count = 0 }
					near[victim].Count += 1
				end
			end
		end
	end
	for victim, by in near do
		goOff(by.Cast, victim, by.Count)
	end
end

return Cards
