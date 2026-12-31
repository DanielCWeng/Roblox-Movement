--!strict
-- MouseSlip: he is over there, where the stick pointed. What he left behind goes off a moment later.

local Delayed = require("../../Fight/Delayed")
local FightTypes = require("../../Fight/FightTypes")
local Blinks = require("../../Body/Blinks")

return function(cast: FightTypes.Cast)
	local params, fighter = cast.Params, cast.Fighter
	cast:Say("MouseSlip")
	cast:Startup()
	local left, wish = fighter.Root.CFrame, fighter.Aim.Move
	local way = if wish.Magnitude > 0.3 then Vector3.new(wish.X, 0, wish.Z).Unit else cast:Here().LookVector
	Blinks.along(fighter, way, params.Distance)
	cast:Show("MouseSlipGhost", { At = left, Frames = params.GhostFrames })
	Delayed.strike(cast, CFrame.new(left.Position), cast.Move.Hit :: any, params.GhostFrames)
	cast:Recover()
end
