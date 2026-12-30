--!strict
--[[
	Grab: catches the nearest one in the shape, holds them, then does the damage.
	Data: Params.HoldFrames; Params.HoldOffset { x, y, z } from the holder's root; Params.HoldPose, played on the victim.
]]

local FightTypes = require("../FightTypes")
local Grabs = require("../Grabs")

local SPARE_FRAMES = 12 -- of stun beyond the hold, so that letting go never lets them escape

return function(cast: FightTypes.Cast)
	local move, params = cast.Move, cast.Params
	local hit = move.Hit :: any
	local hold = params.HoldFrames or 20
	local catch = table.clone(hit)
	catch.Damage, catch.Down, catch.Launch, catch.Push = 0, nil, nil, nil
	catch.Stun = hold + SPARE_FRAMES
	catch.Status, catch.Badge, catch.Shake = nil, nil, "Light"
	cast.Params = table.clone(params)
	cast.Params.MaxTargets = 1

	cast:Startup()
	local victim = cast:Sweep(move.Active, catch)[1]
	if victim then
		local at = params.HoldOffset or { 0, 0, -3 }
		local offset = CFrame.new(at[1], at[2], at[3]) * CFrame.Angles(0, math.pi, 0)
		cast:Show(cast.MoveId .. "Hold", { Victim = victim.Id })
		if Grabs.hold(cast, victim, offset, params.HoldPose) then
			cast:Wait(hold)
			Grabs.release(cast, victim)
			cast:Give(victim, hit)
		end
	end
	cast:Recover()
end
