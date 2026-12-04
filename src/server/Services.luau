--[[
	Services: a shared table the server modules use to reach each other at call time (avoids require cycles).
	Main.server.luau fills it in at boot.
]]

local Services = {}

return Services :: { [string]: any }
