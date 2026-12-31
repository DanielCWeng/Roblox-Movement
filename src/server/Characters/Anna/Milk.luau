--!strict
--[[
	Milk: a bucket that heals her while it stands, and what happens when it doesn't. Spilt milk lies there for a few seconds: whoever
	runs or dashes over it sits down. Walking is safe. Awakened, a whole churn runs along the floor as a wave.
]]

local Dashes = require("../../Body/Dashes")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local Hits = require("../../Fight/Hits")
local Minions = require("../../Fight/Minions")
local Runs = require("./Runs")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Puddle = {
	At: Vector3,
	Arena: string,
	Radius: number,
	Until: number,
	Rule: any,
	Slipped: { [Fighter]: boolean },
}

local SIP_EVERY = 0.5 -- seconds
local BUCKET = "Bucket"
local SAME_FLOOR = 4

local Milk = {}

local function flat(v: Vector3): number
	return Vector3.new(v.X, 0, v.Z).Magnitude
end

------------------------------------------------------------------------------------------------
-- On the floor
------------------------------------------------------------------------------------------------

-- rule: the numbers of Milk Break: who slips, and what slipping does.
function Milk.spill(fighter: Fighter, at: Vector3, radius: number, seconds: number)
	local puddles: { Puddle } = fighter.Memory.Puddles or {}
	fighter.Memory.Puddles = puddles
	table.insert(puddles, {
		At = at,
		Arena = fighter.Arena,
		Radius = radius,
		Until = Fighters.time(fighter) + seconds,
		Rule = fighter.Character.Moves.MilkBreak.Params,
		Slipped = {},
	})
	Tell.near(fighter, {
		Kind = "Show",
		Fighter = fighter.Id,
		Cast = 0,
		Cue = "Spilt",
		Data = { At = at, Radius = radius, Seconds = seconds },
	})
end

local function runs(victim: Fighter, from: number): boolean
	return Dashes.isDashing(victim) or flat(victim.Root.AssemblyLinearVelocity) >= from
end

local function slip(fighter: Fighter, puddle: Puddle)
	for _, victim in Fighters.near(puddle.Arena, puddle.At, puddle.Radius + SAME_FLOOR) do
		local way = victim.Root.Position - puddle.At
		if
			not puddle.Slipped[victim]
			and flat(way) <= puddle.Radius
			and math.abs(way.Y) <= SAME_FLOOR
			and not Ground.isAirborne(victim)
			and Stature.of(victim.Character, victim.Style).TurnDegrees == nil -- four hooves
			and runs(victim, puddle.Rule.RunsFrom)
			and Fighters.canHurt(fighter, victim)
		then
			puddle.Slipped[victim] = true
			-- They fall the way they were going.
			local pace = victim.Root.AssemblyLinearVelocity
			local ahead = if flat(pace) > 1 then Vector3.new(pace.X, 0, pace.Z).Unit else victim.Root.CFrame.LookVector
			local outcome = Hits.deal(fighter, victim, puddle.Rule.Slip, {
				MoveId = "MilkBreak",
				Family = "Area",
				From = victim.Root.Position - ahead * 4,
			})
			if outcome == "Hit" then
				Events.Deed:Fire(fighter, "SpiltMilk", 1)
			end
		end
	end
end

function Milk.step(fighter: Fighter)
	local puddles: { Puddle }? = fighter.Memory.Puddles
	if not puddles then
		return
	end
	local now = Fighters.time(fighter)
	for i = #puddles, 1, -1 do
		local puddle = puddles[i]
		if now >= puddle.Until or puddle.Arena ~= fighter.Arena then
			table.remove(puddles, i)
		else
			slip(fighter, puddle)
		end
	end
end

------------------------------------------------------------------------------------------------
-- In the bucket
------------------------------------------------------------------------------------------------

local function bucketOf(fighter: Fighter): Minions.Minion?
	for _, minion in Minions.of(fighter) do
		if minion.Look == BUCKET then
			return minion
		end
	end
	return nil
end

function Milk.breakTime(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	local old = bucketOf(fighter)
	if old then
		old:Remove("Replaced")
	end
	local at = cast:Here() * CFrame.new(0, 0, -params.Ahead)
	local floor = Ground.under(at.Position) or Fighters.feet(fighter).Position
	Hits.heal(fighter, params.Sip)
	local sipAt = 0
	Minions.add(fighter, {
		Look = BUCKET,
		At = CFrame.new(floor),
		Health = 1,
		Radius = params.Radius,
		Height = 3,
		Seconds = params.Seconds,
		Think = function(minion, dt)
			sipAt += dt
			if sipAt < SIP_EVERY then
				return
			end
			sipAt -= SIP_EVERY
			if not fighter.State.dead and (fighter.Root.Position - minion.At.Position).Magnitude <= params.Near then
				Hits.heal(fighter, params.PerSecond * SIP_EVERY)
				minion:Say("Sip")
			end
		end,
		Hurt = function(minion, by)
			minion:Say("Spill", { By = by.Id })
			minion:Remove("Beaten")
			Milk.spill(fighter, minion.At.Position, params.PuddleRadius, params.PuddleSeconds)
			Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "Spilt" })
		end,
	})
	cast:Say("Bucket")
	cast:Recover()
end

------------------------------------------------------------------------------------------------
-- As a wave
------------------------------------------------------------------------------------------------

function Milk.round(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Say("MilkRound")
	cast:Startup()
	Hits.heal(fighter, params.Heal)
	local look = cast:Here().LookVector
	local from = Fighters.feet(fighter).Position + look * params.From
	Runs.start(fighter, cast, {
		From = CFrame.lookAt(from, from + look),
		Length = params.Length,
		Speed = params.Speed,
		Half = params.Half,
		Look = "Wave",
		Contact = cast.Move.Hit :: any,
		Jump = true,
		Tall = 1.5,
		Ended = function(at)
			Milk.spill(fighter, at.Position, params.PuddleRadius, params.PuddleSeconds)
		end,
	})
	cast:Recover()
end

return Milk
