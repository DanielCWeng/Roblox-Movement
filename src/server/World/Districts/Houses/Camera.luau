--!strict
-- The Fair Play Camera: it has seen everything and says nothing.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 78,
	Deep = 60,
	High = 48,
	Paint = "Brass++",
	Lid = "Ivory--",
	Look = "Metal",
	Material = Enum.Material.SmoothPlastic,
	Doors = { { Side = "Front", At = -24 }, { Side = "Left" }, { Side = "Right" } },
	Hatch = true,
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls, lid = House.shell(bench, PLAN)
	House.band(walls, PLAN, 36, 7, "Ivory--")
	-- The lens, over the heads.
	local face = CFrame.Angles(math.rad(90), 0, 0)
	local round: { { any } } = { { 27, 0, "Ebony+" }, { 23, 0.4, "Ivory--" }, { 20, 0.8, "Ink" }, { 12, 1.2, "Ink+" } }
	for _, ring in round do
		walls:disc(ring[1], 1, CFrame.new(12, 20, FACE + 0.3 + ring[2]) * face, ring[3], DRAWN)
	end
	walls:disc(5, 0.4, CFrame.new(7, 25, FACE + 2.2) * face, "Sky+", DRAWN)
	House.label(walls, 18, 5, -24, 37, FACE + 0.2, "FAIR PLAY", { Paper = "Flag-", Text = { Color = "Ivory" } })
	-- The film, along the wall. Every picture is of somebody who looks at the ceiling.
	walls:stand(74, 13, 0.3, 0, 19, INNER + 0.1, "Ebony", DRAWN)
	for i = -2, 2 do
		walls:stand(11.6, 8.6, 0.2, i * 14.4, 21.2, INNER + 0.4, if i == 1 then "Lamp" else "Ivory--", DRAWN)
	end
	-- The finder on top, and the button.
	bench:stand(24, 8, 12, 0, PLAN.High, -22, "Ebony+")
	lid:disc(8, 0.4, CFrame.new(-28, PLAN.High + 0.1, 18), "Flag-", DRAWN)
	House.stairs(bench:at(0, 0, BACK), 78, PLAN.High, 14, { "Brass--", "Ebony++" }, "Ivory--") -- rolls of film
end
