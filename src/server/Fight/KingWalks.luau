--!strict
--[[
	KingWalks: two people who walk at each other with their hands in their pockets. Owner: CORE_KIT.
	Called by the King Walk behaviours of Magnus and Hikaru while they walk. Numbers: Config.Fight.KingWalk.
]]

local FightTypes = require("./FightTypes")

local KingWalks = {}

-- True if somebody else's King Walk is close enough in place and time. Then the shared scene DoubleKingWalk runs and
-- both casts are already over: the caller only has to return.
function KingWalks.meet(_cast: FightTypes.Cast): boolean
	return false
end

return KingWalks
