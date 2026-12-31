--!strict
-- The Card Index: every opening somebody meant to learn. Three floors of it; its pulled-out drawers are the stairs, once around two sides.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 60,
	Deep = 60,
	High = 72,
	Paint = "Maple",
	Lid = "Maple-",
	Look = "Wood",
	Material = Enum.Material.SmoothPlastic,
	Doors = {
		{ Side = "Front" },
		{ Side = "Right" },
		{ Side = "Back", At = 1, Wide = 12, Y = 24 },
		{ Side = "Left", At = -23.8, Wide = 12, High = 12, Y = 56 },
	},
	Floors = { 24, 56 },
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room

local LETTERS = { "A - B", "C - D", "E4", "F - G", "H4 ??", "I - K", "L", "M - Q", "R - Z" }
local EACH = 12.4 -- studs of one open drawer

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(8, 0, 8)
	local walls = House.shell(bench, PLAN)
	-- Closed ones, on the two sides one sees from the streets.
	for turn = 0, 90, 90 do
		local own = walls:at(0, 0, 0, turn)
		for row = 0, 2 do
			for column = -1, 1 do
				local x, y = column * 19, 20 + row * 17
				own:stand(17.4, 15.4, 0.4, x, y, FACE + 0.1, "Maple+", DRAWN)
				House.label(own, 11, 4, x, y + 7, FACE + 0.3, LETTERS[row * 3 + column + 2])
				own:stand(5, 1, 0.8, x, y + 4, FACE + 0.6, "Brass-", DRAWN)
			end
		end
	end
	House.label(walls, 44, 13, 0, 6, INNER, "1. e4 e5\n2. see other card", { Text = { Lines = 2 } })
	-- Open ones: along the back to the corner, then along the side.
	for i = 1, 8 do
		local high = i * 8
		if i <= 5 then
			House.step(bench, 30 - (i - 0.5) * EACH, BACK, EACH, high, 14, "Maple+", "Maple++")
		else
			House.step(bench, BACK, -30 + (i - 5.5) * EACH - EACH, 14, high, EACH, "Maple+", "Maple++")
		end
	end
end
