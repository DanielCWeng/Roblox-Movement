--!strict
-- The Chess Computer: it has beaten everybody in the club, on level one. Its lid is a board.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 78,
	Deep = 60,
	High = 32,
	Paint = "Ebony++",
	Lid = "Ebony+",
	Look = "Metal",
	Material = Enum.Material.SmoothPlastic,
	Doors = { { Side = "Front" }, { Side = "Left" }, { Side = "Right" } },
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room
local BOARD = 54

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls, lid = House.shell(bench, PLAN)
	local board = lid:slab(BOARD, BOARD, -10, 0, PLAN.High + 0.03, "Ivory--", DRAWN)
	Carpentry.checks(board, 8, "Walnut")
	House.label(walls, 64, 10, 0, 18.6, FACE, "I SEE A MATE IN 9.\nTAKE YOUR TIME.", {
		Paper = "Felt--",
		Text = { Lines = 2, Font = "Clock", Color = "Felt++", Glow = true, Fill = 0.8 },
	})
	for i = 0, 3 do
		lid:slab(12, 10, 28, i * 13 - 20, PLAN.High + 0.05, if i == 3 then "Flag-" else "Ivory--", DRAWN)
	end
	-- What it thinks with.
	local card = walls:stand(70, 14, 0.3, 0, 14, INNER + 0.1, "Felt", DRAWN)
	for i = -3, 3 do
		walls:stand(5, 5, 0.8, i * 9.4, 16 + i % 2 * 5, INNER + 0.5, "Ebony", DRAWN)
	end
	card.Name = "Card"
	House.label(
		walls,
		24,
		5,
		0,
		7.6,
		INNER,
		"LEVEL 1",
		{ Paper = "Ebony", Text = { Font = "Clock", Color = "Flag+", Glow = true } }
	)
	House.ramp(bench:at(0, 0, BACK), 78, PLAN.High, 14, "Ebony+", "Ivory--")
end
