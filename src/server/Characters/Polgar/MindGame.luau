--!strict
--[[
	Mind Game: a dive that isn't one. From a certain frame on she watches: whoever blocks or dashes has answered a question
	nobody asked, and she is behind them. Whoever just stands there sees her come to a stop in front of them, wide open.
]]

local Blinks = require("../../Body/Blinks")
local Dashes = require("../../Body/Dashes")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local SIDES = { 0, 40, -40, 90, -90 } -- degrees off straight behind, if there is a wall

local function flinches(victim: Fighter): boolean
	return victim.Guard.blocking or Dashes.isDashing(victim)
end

local function goBehind(cast: Cast, victim: Fighter): boolean
	local feet, chest = Fighters.feet(victim), victim.Root.Position
	local look = Vector3.new(feet.LookVector.X, 0, feet.LookVector.Z).Unit
	for _, side in SIDES do
		local way = CFrame.Angles(0, math.rad(side), 0):VectorToWorldSpace(-look)
		if Blinks.to(cast.Fighter, feet.Position + way * cast.Params.Behind, feet.Position, chest) then
			return true
		end
	end
	return false
end

local function strikeFromBehind(cast: Cast, victim: Fighter)
	local params = cast.Params
	cast:Show("MindGameGone", { Victim = victim.Id })
	if Dashes.isDashing(victim) then
		cast:Wait(params.DashFrames)
	end
	if victim.State.dead or not goBehind(cast, victim) then
		return
	end
	cast:Show("MindGameBehind", { Victim = victim.Id })
	cast:Say("MindGame")
	cast:Wait(params.CutFrames)
	cast:Strike()
end

return function(cast: Cast)
	local victim = cast.Target
	cast:Wait(cast.Params.WatchFrom)
	for _ = cast.Params.WatchFrom, cast.Move.Startup do
		if victim and flinches(victim) then
			strikeFromBehind(cast, victim)
			cast:Wait(cast.Params.AfterCut)
			return
		end
		cast:Wait(1)
	end
	cast:Show("MindGameStill")
	cast:Say("MindGameStill")
	cast:Recover()
end
