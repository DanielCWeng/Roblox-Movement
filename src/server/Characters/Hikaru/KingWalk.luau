--!strict
-- KingWalk: hands in the pockets, king first, three tiny blinks. Another King Walk on the way is a scene of its own.

local FightTypes = require("../../Fight/FightTypes")
local KingWalks = require("../../Fight/KingWalks")
local Blinks = require("../../Body/Blinks")

return function(cast: FightTypes.Cast)
	local params = cast.Params
	cast:Startup()
	for step = 1, params.Steps do
		cast:Show("KingWalkStep", { At = cast.Fighter.Root.CFrame, Step = step })
		Blinks.along(cast.Fighter, cast:Here().LookVector, params.StepStuds)
		for _ = 1, params.StepFrames do
			if KingWalks.meet(cast) then
				return
			end
			cast:Wait(1)
		end
	end
	cast:Recover()
end
