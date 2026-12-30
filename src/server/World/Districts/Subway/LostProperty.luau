--!strict
--[[
	Lost property: behind the loose boards of a doorway in the wall of the hall. The drawer under the table has one sock
	(Districts/Drawer); this is where the other one is. What happens when somebody takes it: server/World/SecretSystem.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Sock = require("../../Sock")
local Standing = require("../../Standing")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

local PLAN = Config.Place.Subway
local LOST = PLAN.LostProperty
local RECESS = 0.3 -- studs: so far behind the face of the wall the niche begins
local DOOR, HIGH = LOST.Door[1], LOST.Door[2]
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local PLAIN: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }

-- Kind, height, x: on the shelf.
local SHELF: { { any } } = { { "Knight", 2.6, -4 }, { "Pawn", 2.2, 4.6 } }

-- What one sees of it from the hall: a doorway that somebody has boarded up, and lamps that nobody has switched off.
local function niche(bench: Bench.Bench)
	local deep = LOST.Deep
	bench:slab(DOOR, deep, 0, deep / 2, 0.05, "Ivory--", PLAIN)
	bench:stand(DOOR + 2, 1, deep - RECESS, 0, HIGH, (deep + RECESS) / 2, "Ink-", { Shadow = false })
	for side = -1, 1, 2 do
		bench:stand(1, HIGH, deep - RECESS, side * (DOOR + 1) / 2, 0, (deep + RECESS) / 2, "Ink", PLAIN)
		bench:stand(0.4, HIGH - 0.6, 0.4, side * (DOOR / 2 - 0.2), 0.1, 1.7, "Lamp", GLOW)
	end
end

return function(bench: Bench.Bench)
	local wide, deep = LOST.Size[1], LOST.Size[2]
	-- The bench stands in the doorway at the back of the niche, and the room goes away from it to +z.
	local own = bench:at(LOST.X, 0, PLAN.Hall[4] + LOST.Deep)
	niche(bench:at(LOST.X, 0, PLAN.Hall[4]))
	local boards = own:breakable({ Id = "LooseBoards", Strength = 1, Flimsy = true, Look = "Wood" })
	for i = 0, 3 do
		boards:block(
			Vector3.new(DOOR + 1, 2.6, 0.5),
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
		own:stand((wide - DOOR) / 2, HIGH, 0.6, side * (wide + DOOR) / 4, 0, 0.3, "Felt-", PLAIN)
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
			CFrame.new(piece[3], 3.8 + (i - 1) * 3.4, deep - 1.3),
			if i % 2 == 0 then "Ebony" else "Ivory",
			{ Detail = 0.3, Solid = false }
		)
	end
	Stationery.button(own:at(-5.4, 0.1, 3.4), 3.4, "Sky")
	local sign = own:stand(9, 1.7, 0.2, 0, HIGH - 2.4, deep - 0.1, "Ivory", DRAWN)
	Signs.write(sign, Enum.NormalId.Front, "LOST PROPERTY", { Fill = 0.8 })

	local shelf = own:at(0, 3.8, deep - 1.2, 90):model("OtherSock")
	shelf.Folder:AddTag("OtherSock")
	local sock = Sock(shelf, 0.42)
	sock:AddTag("Interest")
	sock:SetAttribute("Kind", "Sock")
end
