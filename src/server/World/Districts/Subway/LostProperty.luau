--!strict
--[[
	Lost property: behind the loose boards of a niche in the tunnel. Owner: MAP. The drawer under the table has one sock
	(Districts/Drawer); this is where the other one is. What happens when somebody takes it: server/World/SecretSystem.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Sock = require("../../Sock")
local Standing = require("../../Standing")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

local PLAN = Config.Place.Subway
local LINE = PLAN.Line
local HIGH = PLAN.NicheHeight
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAIN: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }

-- Kind, height, x: on the shelf.
local SHELF: { { any } } =
	{ { "Pawn", 2.2, -5.6 }, { "Knight", 2.6, -3.4 }, { "Bishop", 2.6, 3.2 }, { "Pawn", 2, 5.8 } }

return function(bench: Bench.Bench)
	local spot = PLAN.Niches[PLAN.LostProperty.Niche]
	local wide, deep = PLAN.LostProperty.Size[1], PLAN.LostProperty.Size[2]
	local door = PLAN.NicheSize[1]
	-- The bench stands in the opening at the back of the niche, on the bed, and the room goes away from it to +z.
	local own = bench:at(
		spot.X,
		LINE.Bed - PLAN.Floor,
		LINE.Z + spot.Side * (LINE.HalfWidth + PLAN.NicheSize[2]),
		if spot.Side < 0 then 180 else 0
	)
	local boards = own:breakable({ Id = "LooseBoards", Strength = 1, Flimsy = true, Look = "Wood" })
	for i = 0, 3 do
		boards:block(
			Vector3.new(door + 1, 2.6, 0.5),
			CFrame.new(0, 1.5 + i * 2.75, 0.3 + (i % 2) * 0.1)
				* CFrame.Angles(0, 0, math.rad(({ 2, -3, 1.5, -2 })[i + 1])),
			"Maple-",
			{ Vary = true, Shadow = false }
		)
	end
	local notice = boards:block(
		Vector3.new(4.4, 1.7, 0.1),
		CFrame.new(-0.6, 6.2, -0.1) * CFrame.Angles(0, 0, math.rad(-5)),
		"Ivory",
		DRAWN
	)
	Signs.write(notice, Enum.NormalId.Front, "Nothing here.\nStop knocking.", { Lines = 2, Fill = 0.8 })

	own:slab(wide, deep, 0, deep / 2, 0.1, "Maple", { Shadow = false, Material = Enum.Material.WoodPlanks })
	own:stand(wide, 1, deep, 0, HIGH, deep / 2, "Walnut--", { Shadow = true })
	own:stand(wide + 2, HIGH, 1, 0, 0, deep + 0.5, "Felt-", PLAIN)
	for side = -1, 1, 2 do
		own:stand(1, HIGH, deep, side * (wide / 2 + 0.5), 0, deep / 2, "Felt-", PLAIN)
		own:stand((wide - door) / 2, HIGH, 0.6, side * (wide + door) / 4, 0, 0.3, "Felt-", PLAIN)
	end
	-- The counter's lamp, a shelf of what nobody has come back for.
	own:stand(
		5,
		0.4,
		0.8,
		0,
		HIGH - 0.9,
		deep / 2,
		"Lamp",
		{ Drawn = true, Shadow = false, Material = Enum.Material.Neon }
	)
	for level = 0, 1 do
		own:stand(wide - 1, 0.4, 2.4, 0, 3.4 + level * 3.4, deep - 1.3, "Walnut", { Drawn = true, Shadow = false })
	end
	for i, piece in SHELF do
		Standing.piece(
			own,
			piece[1],
			piece[2],
			CFrame.new(piece[3], 3.8 + (i % 2) * 3.4, deep - 1.3),
			if i % 2 == 0 then "Ebony" else "Ivory",
			{ Detail = 0.3, Solid = false }
		)
	end
	Stationery.button(own:at(-5.4, 0.1, 3.4), 3.4, "Sky")
	Stationery.clip(own:at(5, 0.1, 4, 30), 4, "Brass")
	local sign = own:stand(9, 1.7, 0.2, 0, HIGH - 2.4, deep - 0.1, "Ivory", DRAWN)
	Signs.write(sign, Enum.NormalId.Front, "LOST PROPERTY", { Fill = 0.8 })

	local shelf = own:at(0, 3.8, deep - 1.2, 90):model("OtherSock")
	shelf.Folder:AddTag("OtherSock")
	local sock = Sock(shelf, 0.42)
	sock:AddTag("Interest")
	sock:SetAttribute("Kind", "Sock")
end
