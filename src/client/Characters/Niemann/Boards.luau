--!strict
--[[
	Boards: his folding demonstration boards, as high as a door. A pair is two halves; everything that uses them says where the
	halves are: standing like a book, lying like petals, clapping shut.
]]

local Build = require("../../Model/Build")
local Glitter = require("./Glitter")
local Pool = require("../../Fx/Pool")

export type Half = { Model: Model, Width: number, Height: number }

local WOOD = Color3.fromRGB(122, 70, 44)
local DARK, LIGHT = Color3.fromRGB(88, 44, 124), Color3.fromRGB(248, 232, 196)
local DEPTH = 0.4

local Boards = {}

Boards.Width, Boards.Height = 5, 6.4 -- of one half; the server's solid parts are as big (server/Characters/Niemann/Boards)
Boards.Open = 26 -- degrees each half is turned towards him when they stand

-- One half. Its root is the middle of the lower edge; the playing side looks to -z.
function Boards.half(parent: Instance?, wide: number?, high: number?): Half
	local width, height = wide or Boards.Width, high or Boards.Height
	local parts = {
		Build.part(
			"Block",
			Vector3.new(width, height, DEPTH),
			CFrame.new(0, height / 2, 0),
			WOOD,
			{ Material = Enum.Material.Wood }
		),
		Build.part("Block", Vector3.new(width - 0.5, height - 0.5, DEPTH + 0.08), CFrame.new(0, height / 2, 0), LIGHT),
	}
	local columns, rows = 3, 4
	local side = Vector2.new((width - 0.5) / columns, (height - 0.5) / rows)
	for x = 1, columns do
		for y = 1, rows do
			if (x + y) % 2 == 0 then
				local where = CFrame.new((x - (columns + 1) / 2) * side.X, 0.25 + (y - 0.5) * side.Y, 0)
				table.insert(
					parts,
					Build.part("Block", Vector3.new(side.X, side.Y, DEPTH + 0.14), where, DARK, { Shadow = false })
				)
			end
		end
	end
	for y = -1, 1, 2 do
		local bar = CFrame.new(0, height / 2 + y * (height / 2 - 0.05), 0)
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(width + 0.16, 0.22, DEPTH + 0.2),
				bar,
				Glitter.Gold,
				{ Material = Enum.Material.Metal }
			)
		)
	end
	local model = Build.model("BoardHalf", parts)
	model:PivotTo(Pool.Away)
	model.Parent = parent or workspace:FindFirstChild("Effects")
	return { Model = model, Width = width, Height = height }
end

-- Where the halves of an open book are that stands on its edge at `hinge`. open: degrees each is turned towards +z.
function Boards.book(hinge: CFrame, open: number, width: number?): { CFrame }
	local places = {}
	for side = -1, 1, 2 do
		local half = CFrame.Angles(0, math.rad(-side * open), 0) * CFrame.new(side * (width or Boards.Width) / 2, 0, 0)
		table.insert(places, hinge * half)
	end
	return places
end

-- Two walls left and right of `at`, looking at each other. apart: studs between them; up: 0 lying outwards, 1 standing.
function Boards.jaws(at: CFrame, apart: number, up: number): { CFrame }
	local places = {}
	for side = -1, 1, 2 do
		local wall = at * CFrame.new(side * apart / 2, 0, 0) * CFrame.Angles(0, math.rad(90 * side), 0)
		table.insert(places, wall * CFrame.Angles(math.rad(90 * (1 - up)), 0, 0))
	end
	return places
end

-- Puts each half where the list says, or a share of the way to where the second list says.
function Boards.place(halves: { Half }, places: { CFrame }, towards: { CFrame }?, share: number?)
	for i, half in halves do
		half.Model:PivotTo(if towards then places[i]:Lerp(towards[i], share or 0) else places[i])
	end
end

function Boards.pair(): { Half }
	return { Boards.half(), Boards.half() }
end

function Boards.destroy(halves: { Half })
	for _, half in halves do
		half.Model:Destroy()
	end
end

return Boards
