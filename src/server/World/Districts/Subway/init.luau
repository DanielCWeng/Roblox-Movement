--!strict
--[[
	The Bishop Line: a subway under the table. Owner: MAP. docs/v3/MAP.md, section 10. Entrance builds what one sees from the
	street and the stairs, Station the platforms, Tunnel the line between them, Hull what is solid about the train, which the
	clients draw (client/World/SubwaySystem). Every file works in the coordinates of the town, with y = 0 on the platforms.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Entrance = require("@self/Entrance")
local Hall = require("@self/Hall")
local Hull = require("@self/Hull")
local LostProperty = require("@self/LostProperty")
local Station = require("@self/Station")
local Tunnel = require("@self/Tunnel")

return function(folder: Instance, at: CFrame)
	local plan = Config.Place.Subway
	local bench = Bench.new(folder, at * CFrame.new(0, plan.Floor, 0), Config.Place.Seed)
	for index, entrance in plan.Entrances do
		Entrance(bench:model(`Entrance{index}`), entrance)
		Hall(bench:model(`Hall{index}`), entrance, index)
	end
	-- Deep: nobody on the table can see it, not even down the stairs (client/World/FarDetailSystem).
	local function deep(name: string): Bench.Bench
		local own = bench:model(name)
		own.Folder:SetAttribute("Deep", true)
		return own
	end
	for index, station in plan.Stations do
		Station(deep(`Station{index}`), station, index)
	end
	Tunnel(deep("Tunnel"))
	LostProperty(deep("LostProperty"))
	Hull(bench:model("Hull"))
end
