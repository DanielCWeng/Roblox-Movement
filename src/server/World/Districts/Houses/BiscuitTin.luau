--!strict
-- The Biscuit Tin. There are no biscuits in it, there never are.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 60,
	Deep = 60,
	High = 32,
	Paint = "Flag",
	Lid = "Flag-",
	Look = "Metal",
	Material = Enum.Material.SmoothPlastic,
	Doors = { { Side = "Front" }, { Side = "Left" }, { Side = "Right" } },
	Eaves = 1.6,
	Hatch = true,
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(7, 0, 7)
	local walls = House.shell(bench, PLAN)
	House.band(walls, PLAN, 27, 1, "Brass-")
	for turn = 0, 270, 90 do
		local words = if turn % 180 == 0 then "BISCUITS" else "BUTTONS"
		House.label(walls:at(0, 0, 0, turn), 40, 8, 0, 17.6, FACE, words, { Text = { Color = "Flag--" } })
	end
	-- What is in it instead.
	local flat = CFrame.Angles(math.rad(90), 0, 0)
	for i, paint in { "Sky-", "Brass-", "Ivory-", "Felt+", "Ink++" } do
		walls:disc(6 + i % 3 * 2, 0.8, CFrame.new(i * 10.6 - 31.8, 17 + i % 2 * 6, INNER + 0.5) * flat, paint, DRAWN)
	end
	House.ramp(bench:at(-7, 0, BACK), 74, PLAN.High, 14, "Maple", "Maple+") -- butter biscuits, leaning
end
