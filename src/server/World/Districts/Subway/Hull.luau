--!strict
--[[
	Hull: the train as something to stand in and to bump into. Owner: MAP. Nobody sees it: the clients draw the train around
	it. One stands at each station, solid only while the train is there (server/World/SubwaySystem); the third is the carriage
	in which its riders are on the way.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carriage = require("@game/ReplicatedStorage/Shared/MapKit/Carriage")
local Config = require("@game/ReplicatedStorage/Shared/Config")

local PLAN = Config.Place.Subway

return function(bench: Bench.Bench)
	local function hull(name: string, x: number, z: number, there: boolean)
		local own = bench:at(x, 0, z):model(name)
		own.Folder:AddTag("SubwayHull")
		for _, solid in Carriage.solids() do
			local part =
				own:block(solid.Size, CFrame.new(solid.At), "Ink", { Hidden = true, Shadow = false, Name = solid.Kind })
			part:SetAttribute("Side", solid.Side)
			part.CanCollide, part.CanQuery = there, there
		end
	end
	for index, station in PLAN.Stations do
		hull(`Dock{index}`, station.X, PLAN.Line.Z, false)
	end
	hull("Carriage", PLAN.Carriage[1], PLAN.Carriage[2], true)
end
