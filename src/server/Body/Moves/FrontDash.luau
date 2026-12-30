--!strict
--[[
	FrontDash: the strike at the end of a front dash. Owner: CORE_FEEL. Body/Dashes starts it when the dasher has arrived.
	A hit opens a string, a blocked one leaves the dasher open the longest, a miss somewhere in between.
]]

local FightTypes = require("../../Fight/FightTypes")

return function(cast: FightTypes.Cast)
	local params = cast.Move.Params :: { [string]: any }
	cast:Startup()
	local struck = cast:Sweep(cast.Move.Active)
	local open = params.WhiffRecovery
	if #struck > 0 then
		open = cast.Move.Recovery
	elseif next(cast.Landed) ~= nil then
		open = params.BlockedStun
	end
	cast:Recover()
	cast:Wait(open - cast.Move.Recovery)
end
