--!strict
-- Domain: the gesture that opens a domain. A hit during the wind-up breaks it off. All of it is in Fight/Domains.

local Domains = require("../Domains")
local FightTypes = require("../FightTypes")

return function(cast: FightTypes.Cast)
	Domains.perform(cast)
end
