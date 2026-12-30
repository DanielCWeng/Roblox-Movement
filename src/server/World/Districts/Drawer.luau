--!strict
-- The drawer under the table: a secret room of lost things. Owner: MAP. One gets in and out through the hatch (SecretSystem).

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }

-- Kind, height, x, z.
local LOST: { { any } } =
	{ { "Pawn", 5, 6, 3 }, { "Knight", 7, 3, -5 }, { "Pawn", 5, -2, 5 }, { "Bishop", 6, 7, -4 }, { "Pawn", 4, 8, 1 } }

return function(folder: Instance, at: CFrame)
	local plan = Config.Place.Drawer
	local bench = Bench.new(folder, at * CFrame.new(plan.At[1], plan.At[2], plan.At[3]), Config.Place.Seed)
	local x, z, high = plan.Size[1], plan.Size[3], plan.Size[2]
	bench:stand(x + 4, 1, z + 4, 0, -1, 0, "Maple-", { Material = Enum.Material.WoodPlanks })
	bench:stand(x + 4, 1, z + 4, 0, high, 0, "Walnut--")
	for side = -1, 1, 2 do
		bench:stand(2, high, z + 4, side * (x / 2 + 1), 0, 0, "Walnut")
		bench:stand(x, high, 2, 0, 0, side * (z / 2 + 1), "Walnut-")
	end
	-- One sock.
	local sock = bench:at(-6, 0, -4, 25)
	sock:stand(3, 6, 2.2, 0, 0, 1, "Flag-", { Material = Enum.Material.Fabric })
	sock:stand(3, 2.4, 6, 0, 0, -1.4, "Flag-", { Material = Enum.Material.Fabric })
	sock:stand(3.1, 1.2, 2.3, 0, 4.6, 1, "Ivory", { Drawn = true, Material = Enum.Material.Fabric })
	sock:stand(3.1, 2.44, 1.6, 0, 0, -3.8, "Ivory", { Drawn = true, Material = Enum.Material.Fabric })
	-- And everything that was ever missing when a set was packed up.
	for i, piece in LOST do
		local lies = i % 2 == 0
		Standing.piece(
			bench,
			piece[1],
			piece[2],
			CFrame.new(piece[3], if lies then 1 else 0, piece[4])
				* CFrame.Angles(0, i * 1.3, if lies then math.rad(82) else 0),
			if i % 3 == 0 then "Ebony" else "Ivory",
			{ Detail = 0.3, Solid = not lies }
		)
	end
	Stationery.button(bench:at(-8, 0, 5), 4, "Sky")
	Stationery.clip(bench:at(0, 0, 0, 40), 5, "Brass")
	local note = Signs.board(
		bench,
		9,
		3.4,
		CFrame.new(0, 6, -z / 2 + 0.2) * CFrame.Angles(0, math.pi, 0),
		"So this is where\neverybody went.",
		{ Text = { Lines = 2 } }
	)
	note.Name = "Note"
	local ladder = bench:at(0, 0, z / 2 - 0.4)
	for side = -1, 1, 2 do
		ladder:stand(0.4, high, 0.4, side * 1.4, 0, 0, "Brass", DRAWN)
	end
	for i = 1, 5 do
		ladder:stand(2.8, 0.3, 0.4, 0, i * high / 6, 0, "Brass", DRAWN)
	end
	local out = ladder:stand(3, 6, 0.3, 0, 1, -0.3, "Brass", { Drawn = true, Transparency = 1 })
	out.Name = "Ladder"
	out:AddTag("Interest")
	out:SetAttribute("Kind", "Ladder")
	local lamp = bench:ball(
		1.2,
		CFrame.new(0, high - 1.4, 0),
		"Lamp",
		{ Drawn = true, Shadow = false, Material = Enum.Material.Neon }
	)
	Carpentry.light(lamp, "Lamp", 1.6, 24)
end
