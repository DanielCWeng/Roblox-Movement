--!strict
-- Moon: the cow jumps over it, and comes down again. A shadow on the floor says where, for as long as she is up.

local FightTypes = require("../../Fight/FightTypes")

local LATE_FRAMES = 5 -- a player's own body lands on the server a little after the button that sent it up

return function(cast: FightTypes.Cast)
	local params = cast.Params
	cast:Startup()
	cast:Say("OverTheMoon")
	cast:Wait(params.LandFrames)
	cast:Show("MoonLanding")
	cast:Sweep(LATE_FRAMES)
	cast:Recover()
end
