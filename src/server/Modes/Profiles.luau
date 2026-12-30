--!strict
--[[
	Profiles: saved data, with session locking, through server/Vendor/ProfileStore. Owner: MODES.
	Anything that gives a player something goes through here, on the server, and nowhere else.
]]

local Profiles = {}

-- nil while it is loading. Never write to it from outside server/Modes.
function Profiles.of(_player: Player): { [string]: any }?
	return nil
end

return Profiles
