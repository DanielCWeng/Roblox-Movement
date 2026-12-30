--!strict
--[[
	DiscoveredAttack: he steps aside, and the bishop that stood behind him all the time goes down the line where he was. The line
	is fixed when he presses: everybody sees it on the floor and has 18 frames to leave it.
]]

local FightTypes = require("../../Fight/FightTypes")

return function(cast: FightTypes.Cast)
	local line = cast:Here()
	cast:Show("DiscoveredAttackLine", { At = line })
	cast:Startup()
	cast:Show("DiscoveredAttackShot", { At = line })
	cast:Strike(nil, line)
	cast:Recover()
end
