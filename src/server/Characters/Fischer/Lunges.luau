--!strict
-- Lunges: Best, Best, Best. Each one is a move of its own; the next one starts when the button is pressed again in time.

local FightTypes = require("../../Fight/FightTypes")

return function(cast: FightTypes.Cast)
	cast:Startup()
	cast:Sweep(cast.Move.Active)
	local again = cast.Move.Again
	while again and cast:Frame() <= again.To do
		if cast:Again() then
			cast:Become(again.Move)
			return
		end
		cast:Wait(1)
	end
	cast:Recover()
end
