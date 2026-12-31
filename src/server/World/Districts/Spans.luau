--!strict
-- Spans: rulers that lie from roof to roof over the streets (Config.Place.Spans).

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")

local PLAN = Config.Place.Spans
local THICK = 0.8
local PIECE = 36

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	for _, plan in PLAN.All do
		local from = Vector3.new(plan.From[1], 0, plan.From[2])
		local to = Vector3.new(plan.To[1], 0, plan.To[2])
		local long = (to - from).Magnitude
		local own = bench:on(CFrame.lookAt((from + to) / 2, to))
		Cut.even(-long / 2, long / 2, PIECE, function(z, deep)
			own:stand(PLAN.Width, THICK, deep, 0, plan.Y - THICK, z, "Maple", { Shadow = true })
		end)
		for side = -1, 1, 2 do
			own:stand(
				0.5,
				0.1,
				long,
				side * (PLAN.Width / 2 - 0.3),
				plan.Y,
				0,
				"Walnut",
				{ Drawn = true, Shadow = false }
			)
		end
	end
end
