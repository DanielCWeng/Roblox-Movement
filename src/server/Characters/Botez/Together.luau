--!strict
--[[
	Together: the two awakened moves that need both of them. From both sides at once, where a block only looks one way; and
	one sister thrown by the other, who lands on her feet beside whoever she has hit.
]]

local Blinks = require("../../Body/Blinks")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local Hitbox = require("../../Fight/Hitbox")
local Lives = require("./Lives")
local Minions = require("../../Fight/Minions")
local Sister = require("./Sister")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Minion = Minions.Minion

local CHEST = Vector3.new(0, 3, 0)
local NEEDS: { [string]: boolean } = { BothSides = true, CatchHer = true, DoubleGambit = true }

local Together = {}

function Together.closed(fighter: Fighter, moveId: string): string?
	return if NEEDS[moveId] and Lives.isSisterDown(fighter) then "SisterDown" else nil
end

local function busy(sister: Minion, frames: number)
	sister.Memory.Act = nil
	sister.Memory.BusyUntil = Fighters.time(sister.Owner) + frames / 60
end

-- To the far side of them, as seen from the one who is steered. No room there: as far as there is.
local function behind(cast: Cast, sister: Minion, victim: Fighter)
	local at = victim.Root.Position
	local way = at - cast.Fighter.Root.Position
	way = Vector3.new(way.X, 0, way.Z)
	local side = if way.Magnitude > 0.1 then way.Unit else cast:Here().LookVector
	local studs = cast.Params.Apart
	while studs > 1 and not Hitbox.clear(at, at + side * (studs + 1)) do
		studs -= 1
	end
	Sister.stand(sister, Blinks.settle(Fighters.feet(victim).Position + side * studs), -side)
end

local function landed(outcome: string): boolean
	return outcome == "Hit" or outcome == "GuardBreak"
end

function Together.bothSides(cast: Cast)
	local fighter, params, hits = cast.Fighter, cast.Params, cast.Move.Hits :: any
	local sister, victim = Sister.of(fighter), cast.Target
	cast:Say("BothSides")
	if sister then
		busy(sister, cast.Move.Startup + cast.Move.Active + cast.Move.Recovery)
		sister:Say("SisterRuns", { Frames = cast.Move.Startup })
	end
	cast:Startup()
	if not (sister and victim) or not Fighters.canHurt(fighter, victim) then
		cast:Recover()
		return
	end
	local near = (victim.Root.Position - fighter.Root.Position).Magnitude <= hits[1].Shape.Radius + 1
	if near then
		behind(cast, sister, victim)
		cast:Give(victim, hits[1])
	end
	cast:Wait(params.SecondAfter)
	-- Hers comes from the other side, so a block that stopped the first one looks the wrong way.
	local apart = (victim.Root.Position - sister.At.Position).Magnitude <= hits[1].Shape.Radius + 1
	if near and apart and Fighters.canHurt(fighter, victim) then
		sister:Say("SisterStrikes", { Victim = victim.Id })
		local outcome = Sister.deal(sister, victim, hits[2], { MoveId = cast.MoveId, Cast = cast })
		cast:Wait(params.LastAfter)
		if landed(outcome) then
			cast:Give(victim, hits[3])
		end
	end
	cast:Recover()
end

function Together.catchHer(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	local sister = Sister.of(fighter)
	cast:Say("CatchHer")
	if sister then
		busy(sister, cast.Move.Startup + cast.Move.Active + cast.Move.Recovery)
		sister:Say("SisterClimbs", { Frames = cast.Move.Startup })
		-- Into her sister's hands.
		Sister.stand(
			sister,
			(Fighters.feet(fighter) * CFrame.new(1.6, 0, 0.6)).Position,
			fighter.Root.CFrame.LookVector
		)
	end
	cast:Startup()
	if not sister then
		cast:Recover()
		return
	end
	sister.Memory.Flying = true
	sister:Say("SisterFlies")
	local from = cast:Muzzle(Vector3.new(0, 1.8, -2))
	cast:Shoot({
		From = from * CFrame.Angles(math.rad(params.Lift), 0, 0),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Gravity = params.Gravity,
		Look = "ThrownSister",
		Touched = function(victim, at)
			sister.Memory.Flying = nil
			local way = Vector3.new(at.LookVector.X, 0, at.LookVector.Z)
			way = if way.Magnitude > 0.01 then way.Unit else -Vector3.zAxis
			local spot = (if victim then victim.Root.Position else at.Position) - way * params.Beside
			local floor = Ground.under(spot + CHEST, 60)
			Sister.stand(sister, floor or Fighters.feet(fighter).Position, way)
			sister:Say("SisterLands")
		end,
	})
	cast:Recover()
end

return Together
