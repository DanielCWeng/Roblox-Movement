--!strict
-- Strike: the move that most moves are: wind up, move if the data says so, hit, recover.
-- Move.Hits are given one after the other; the runner itself carries out Motion, Armour, IFrames and Facing.
-- Params.MissRecovery: the first of them met nobody, so it ends that many frames later instead of beating the air.

local FightTypes = require("../FightTypes")

return function(cast: FightTypes.Cast)
	cast:Startup()
	local hits = cast.Move.Hits
	if hits then
		local passed = 0
		for _, hit in hits do
			local at = hit.At or 0
			cast:Wait(at - passed)
			passed = at
			cast:Strike(hit)
			if cast.Params.MissRecovery and next(cast.Landed) == nil then
				cast:Wait(cast.Params.MissRecovery)
				cast:Finish()
			end
		end
	else
		cast:Sweep(cast.Move.Active)
	end
	cast:Recover()
end
