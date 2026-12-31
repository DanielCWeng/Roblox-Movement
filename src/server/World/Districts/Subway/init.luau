--!strict
--[[
	The Bishop Line: a hall under the whole table. docs/v3/MAP.md, section 10. Entrance builds the ways down from the street,
	Track, Walls and Vault the hall itself, Bridge what leads over the track, Fittings what stands around. The train is drawn by
	the clients (client/World/SubwaySystem). Every file works in the coordinates of the town.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Bridge = require("@self/Bridge")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Entrance = require("@self/Entrance")
local Fittings = require("@self/Fittings")
local LostProperty = require("@self/LostProperty")
local Track = require("@self/Track")
local Vault = require("@self/Vault")
local Walls = require("@self/Walls")
local WaysDown = require("@game/ReplicatedStorage/Shared/Core/WaysDown")

return function(folder: Instance, at: CFrame)
	local plan = Config.Place.Subway
	local town = Bench.new(folder, at, Config.Place.Seed)
	-- Nobody on the table can see it, not even down the stairs (client/World/FarDetailSystem).
	local function deep(name: string): Bench.Bench
		local own = town:model(name)
		own.Folder:SetAttribute("Deep", true)
		return own
	end
	for index, way in WaysDown.all() do
		Entrance(town:model(`Entrance{index}`), deep(`Corridor{index}`), way)
	end
	-- y = 0 is the platform from here on.
	local function place(name: string): Bench.Bench
		return deep(name):at(0, plan.Floor, 0)
	end
	Track(place("Track"))
	Walls(place("Walls"))
	Vault(place("Vault"))
	Fittings(place("Fittings"))
	LostProperty(place("LostProperty"))
	local bridges = place("Bridges")
	for _, x in plan.Bridges.Over do
		Bridge.over(bridges, x)
	end
end
