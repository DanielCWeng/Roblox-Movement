--!strict
-- The Encyclopedia in five volumes. One is on loan: that is the way in.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 78,
	Deep = 60,
	High = 56,
	Paint = "Flag--",
	Lid = "Flag--",
	Look = "Paper",
	Material = Enum.Material.SmoothPlastic,
	Doors = {
		{ Side = "Front", At = 15.6, Wide = 26, High = 20 },
		{ Side = "Left" },
		{ Side = "Right" },
		{ Side = "Back", At = 6.5, Wide = 12, Y = 24 },
	},
	Floors = { 24 },
	Hatch = true,
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room
local VOLUMES = { "A - Bb5", "Bc4 - Draw", "Elo - Excuse", "", "Time - Zug" }
local EACH = PLAN.Wide / 5

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls = House.shell(bench, PLAN)
	for i, words in VOLUMES do
		local x = (i - 3) * EACH
		if i < 5 then
			walls:stand(0.8, 55, 0.3, x + EACH / 2, 0, FACE + 0.1, "Ebony", DRAWN)
		end
		for _, y in { 24, 49 } do
			walls:stand(EACH - 1.4, 1.4, 0.3, x, y, FACE + 0.1, "Brass-", DRAWN)
		end
		if words == "" then
			House.label(walls, 12, 5, x, 32, FACE, "ON LOAN", { Paper = "Ivory-" })
		else
			House.label(
				walls,
				EACH - 2,
				11,
				x,
				32,
				FACE,
				words,
				{ Paper = "Flag--", Text = { Color = "Ivory-", Lines = 2 } }
			)
		end
	end
	House.label(walls, 60, 15, 0, 4, INNER, "ENDGAME: see REGRET.\nREGRET: see OPENING.", { Text = { Lines = 2 } })
	House.stairs(bench:at(0, 0, BACK), 78, PLAN.High, 14, { "Ink+", "Felt-" }, "Ivory--") -- what nobody has put back
end
