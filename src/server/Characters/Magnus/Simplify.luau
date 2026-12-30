--!strict
-- Simplify: five trades in a straight line, one step after the other. The line is fixed when the first of them falls, and
-- nobody is traded twice.

local FightTypes = require("../../Fight/FightTypes")
local Hitbox = require("../../Fight/Hitbox")

return function(cast: FightTypes.Cast)
	local params, hit = cast.Params, cast.Move.Hit :: any
	cast:Startup()
	local line = cast:Here()
	local step = table.clone(hit.Shape)
	step.Length = hit.Shape.Length / params.Steps
	for i = 1, params.Steps do
		local at = line * CFrame.new(0, 0, -(i - 1) * step.Length)
		cast:Show("SimplifyStep", { Step = i, At = at, Length = step.Length })
		for _, victim in Hitbox.find(cast.Fighter, step, at) do
			if not cast.Landed[victim] then
				cast:Give(victim)
			end
			if cast.Fighter.Cast ~= cast then
				return -- somebody had an answer to it
			end
		end
		cast:Wait(params.StepFrames)
	end
	cast:Recover()
end
