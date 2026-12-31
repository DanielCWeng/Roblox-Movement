--!strict
-- The Typewriter: where the letters to the arbiter are written. Its keys are the floor of the roof, its paper a wall on it.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 78,
	Deep = 60,
	High = 24,
	Paint = "Ink+",
	Lid = "Ink++",
	Look = "Metal",
	Material = Enum.Material.SmoothPlastic,
	Doors = { { Side = "Front" }, { Side = "Left" }, { Side = "Right" } },
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room
local ROWS = { "QWERTY", "ASDFGH", "ZXCVBN" }

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local _, lid = House.shell(bench, PLAN)
	for row, letters in ROWS do
		for i = 1, 6 do
			local x, z = (i - 3.5) * 11 + row * 3 - 6, (row - 1) * 9 + 4
			lid:disc(8, 0.2, CFrame.new(x, PLAN.High + 0.05, z), "Ivory-", DRAWN)
			local cap = lid:slab(5, 5, x, z, PLAN.High + 0.2, "Ivory-", DRAWN)
			Signs.write(cap, Enum.NormalId.Top, string.sub(letters, i, i), { Fill = 0.9 })
		end
	end
	-- The carriage, and the letter that is still in it.
	bench:stand(78, 8, 10, 0, PLAN.High, -22, "Ink")
	lid:rod(5, Vector3.new(-38, PLAN.High + 8, -20), Vector3.new(38, PLAN.High + 8, -20), "Ebony+", DRAWN)
	local paper = bench:brittle({ Look = "Paper", Strength = 1 })
	for side = -1, 1, 2 do
		paper:stand(26, 26, 1, side * 13, PLAN.High + 8, -24, "Ivory-")
	end
	for turn = 0, 180, 180 do
		local own = paper:at(0, 0, -24, turn)
		local words = own:stand(48, 16, 0.1, 0, PLAN.High + 14, 0.55, "Ivory-", DRAWN)
		Signs.write(
			words,
			Enum.NormalId.Back,
			"Dear Arbiter,\nit was my elbow.",
			{ Lines = 2, Font = "Clock", Fill = 0.8 }
		)
	end
	-- Under the ceiling its type hammers, all pointing at the one place where the letter was hit.
	for i = -4, 4 do
		local a = math.rad(i * 17)
		lid:rod(
			1.2,
			Vector3.new(math.sin(a) * 34, PLAN.High - 2, INNER + 2 + math.cos(a) * 40),
			Vector3.new(math.sin(a) * 7, PLAN.High - 5, INNER + 2 + math.cos(a) * 7),
			"Ivory--",
			DRAWN
		)
	end
	House.ramp(bench:at(0, 0, BACK), 78, PLAN.High, 14, "Ink", "Ivory--")
end
