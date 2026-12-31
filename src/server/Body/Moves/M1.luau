--!strict
--[[
	M1: one punch of the string. Which punch it is has been decided before (Core/ComboChain, M1Variant);
	the numbers are in Core/Punches. What it adds to a plain Strike: the string goes on, a landed punch keeps the victim at
	punching distance, a blocked one leaves the attacker open, and an uppercut takes the attacker along.
]]

local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Push = require("../Push")

type Fighter = FightTypes.Fighter

local M1: any = Config.Feel.M1
local FPS = Config.Feel.FPS
local PULL_FRAMES = 6

-- Towards the distance at which the next punch lands best, but never more than a little.
local function pull(attacker: Fighter, victim: Fighter)
	local way = victim.Root.Position - attacker.Root.Position
	way = Vector3.new(way.X, 0, way.Z)
	local distance = way.Magnitude
	if distance > 0.5 then
		local studs = math.clamp(M1.IdealDistance - distance, -M1.PullStuds, M1.PullStuds)
		if math.abs(studs) > 0.1 then
			Push.slide(victim, way / distance, studs, PULL_FRAMES)
		end
	end
end

return function(cast: FightTypes.Cast)
	local fighter, params = cast.Fighter, cast.Move.Params :: { [string]: any }
	local index = params.Index
	ComboChain.onSwingStart(fighter.Chain, index, Fighters.time(fighter), MovePhase.length(cast.Move) / FPS, M1, FPS)
	cast:Startup()
	local struck = cast:Sweep(cast.Move.Active)
	ComboChain.onActiveEnd(fighter.Chain, Fighters.time(fighter), M1, FPS)
	for _, victim in struck do
		ComboChain.onHitLanded(fighter.Chain, index, victim, M1)
		-- Not if the blow has been taken back meanwhile (LateDefence).
		if FighterState.isStunned(victim.State, Fighters.time(victim)) and cast.Move.Hit and cast.Move.Hit.Stun then
			pull(fighter, victim)
		end
	end
	if params.Rise and #struck > 0 then
		Push.launch(fighter, cast:Here().LookVector, { Distance = 1, Height = params.Rise }, 0)
	end
	cast:Recover()
	local blocked = false
	for _, outcome in cast.Landed do
		blocked = blocked or outcome == "Blocked"
	end
	if blocked and #struck == 0 then
		cast:Wait(cast.Move.Recovery * (M1.BlockedRecoveryMultiplier - 1))
	elseif next(cast.Landed) == nil then
		cast:Wait(M1.MissedFrames)
	end
end
