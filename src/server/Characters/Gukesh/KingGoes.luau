--!strict
--[[
	KingGoes: a king of light walks ahead of him, one step after the other, and stops where he meets somebody. The second press puts
	him where his king is. The king flies as a shot (Fight/Projectiles) and goes on when the cast has long been left for something
	else; only the second press needs the cast to be still running.
]]

local Blinks = require("../../Body/Blinks")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

-- The latest king of a fighter. Stopped: where he stands, and until when.
type King = {
	Shot: FightTypes.Shot,
	From: Vector3,
	Look: Vector3,
	Speed: number,
	Since: number,
	Stopped: Vector3?,
	Until: number?,
	Met: Fighter?,
}

local CHEST = 3 -- studs over the floor, as high as a body's middle
local STARTS_AHEAD = 3.4

local KingGoes = {}

local function where(fighter: Fighter, king: King): Vector3
	return king.Stopped or king.From + king.Look * king.Speed * (Fighters.time(fighter) - king.Since)
end

local function stands(fighter: Fighter, king: King): boolean
	return king.Until == nil or Fighters.time(fighter) < king.Until
end

function KingGoes.run(cast: Cast)
	local fighter, params, again = cast.Fighter, cast.Params, cast.Move.Again :: any
	cast:Startup()
	local here = cast:Here()
	local from = Fighters.feet(fighter).Position + Vector3.new(0, CHEST, 0) + here.LookVector * STARTS_AHEAD
	local king: King
	local shot: FightTypes.Shot = {
		From = CFrame.lookAt(from, from + here.LookVector),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Pierces = params.Pierces,
		Look = params.Look,
		Touched = function(victim, at)
			king.Met = king.Met or victim
			if victim and params.Pierces then
				return
			end
			king.Stopped, king.Until = at.Position, Fighters.time(fighter) + params.StandsSeconds
		end,
	}
	king = { Shot = shot, From = from, Look = here.LookVector, Speed = params.Speed, Since = Fighters.time(fighter) }
	fighter.Memory.King = king
	cast:Shoot(shot)
	while stands(fighter, king) and cast:Frame() < again.To do
		cast:Wait(1)
		if cast:Again() then
			cast.Target = king.Met or cast.Target
			cast:Become(again.Move)
			return
		end
	end
end

-- He steps out where the king is, a hand on whoever is there.
function KingGoes.go(cast: Cast)
	local fighter = cast.Fighter
	local king: King? = fighter.Memory.King
	fighter.Memory.King = nil
	if not king then
		return
	end
	cast:Say("KingHere")
	cast:Show("KingCalls", { At = where(fighter, king) })
	cast:Startup()
	local spot = where(fighter, king)
	local floor = Vector3.new(spot.X, spot.Y - CHEST, spot.Z)
	local target = cast.Target
	local toward = if target and not target.State.dead then target.Root.Position else floor + king.Look * 8
	local away = Vector3.new(toward.X - floor.X, 0, toward.Z - floor.Z)
	if target and away.Magnitude < cast.Params.Beside and away.Magnitude > 0.1 then
		floor -= away.Unit * (cast.Params.Beside - away.Magnitude) -- not inside them
	end
	king.Shot.Range = 0 -- he is his king now: nobody walks on without him
	if Blinks.to(fighter, floor, toward, spot) then
		cast:Show("KingBecomes", { At = floor })
	end
	cast:Sweep(cast.Move.Active)
	cast:Recover()
end

return KingGoes
