--!strict
--[[
	Park: a corner of the town as it always is: a lamp, a bench, trees, houses, clouds. The Endgame trades it off, one thing
	after the other, and what is left is the bare board that was under it the whole time.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Marble = require("../Marble")

type Thing = { Parts: { BasePart }, At: Vector3 }
export type Park = { Origin: CFrame, Things: { Thing }, Ground: { BasePart }, Board: { BasePart }, Sky: { BasePart } }

local WALNUT, DARK_WOOD = Color3.fromRGB(107, 68, 48), Color3.fromRGB(72, 47, 36)
local IRON, GLOW = Color3.fromRGB(40, 44, 52), Color3.fromRGB(255, 222, 160)
local LEAF, LEAF_LIGHT = Color3.fromRGB(78, 128, 78), Color3.fromRGB(112, 158, 88)
local GRASS, PATH = Color3.fromRGB(88, 138, 86), Color3.fromRGB(204, 192, 168)
local PLASTER, ROSE, ROOF = Color3.fromRGB(232, 216, 188), Color3.fromRGB(214, 160, 136), Color3.fromRGB(150, 74, 58)
local SKY = Color3.fromRGB(142, 186, 232)
local CELL = 10

local Park = {}

local parks: { [Instance]: Park } = {}

local function part(
	folder: Instance,
	shape: Build.Shape,
	size: Vector3,
	at: CFrame,
	color: Color3,
	material: Enum.Material?
): BasePart
	local one = Build.part(shape, size, at, color, {
		Anchored = true,
		Material = material,
		Shadow = material ~= Enum.Material.Neon,
	})
	one.Parent = folder
	return one
end

local function thing(park: Park, folder: Instance, foot: CFrame, build: (any) -> ())
	local own: Thing = { Parts = {}, At = foot.Position }
	build(function(shape: any, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?)
		table.insert(own.Parts, part(folder, shape, size, park.Origin * foot * at, color, material))
	end)
	table.insert(park.Things, own)
end

local function lamp(add: any)
	add("Block", Vector3.new(1.4, 0.8, 1.4), CFrame.new(0, 0.4, 0), IRON)
	add("Block", Vector3.new(0.5, 11, 0.5), CFrame.new(0, 6, 0), IRON)
	add("Block", Vector3.new(2, 0.4, 2), CFrame.new(0, 13.4, 0), IRON)
	add("Block", Vector3.new(1.4, 1.8, 1.4), CFrame.new(0, 12.3, 0), GLOW, Enum.Material.Neon)
end

local function bench(add: any)
	for i = -1, 1 do
		add("Block", Vector3.new(6.4, 0.25, 0.6), CFrame.new(0, 1.7, i * 0.7), WALNUT, Enum.Material.Wood)
	end
	for i = 0, 1 do
		add(
			"Block",
			Vector3.new(6.4, 0.6, 0.25),
			CFrame.new(0, 2.7 + i * 0.85, 1.15) * Build.turn(-8, 0, 0),
			WALNUT,
			Enum.Material.Wood
		)
	end
	for side = -1, 1, 2 do
		add("Block", Vector3.new(0.35, 1.7, 2.2), CFrame.new(side * 2.6, 0.85, 0), IRON)
	end
end

local function tree(size: number, light: boolean): (any) -> ()
	return function(add)
		add("Block", Vector3.new(1.4, 8, 1.4) * size, CFrame.new(0, 4 * size, 0), DARK_WOOD, Enum.Material.Wood)
		local a, b = if light then LEAF_LIGHT else LEAF, if light then LEAF else LEAF_LIGHT
		add("Block", Vector3.new(9, 5, 9) * size, CFrame.new(0, 10 * size, 0) * Build.turn(0, 20, 4), a)
		add(
			"Block",
			Vector3.new(6.6, 4.4, 6.6) * size,
			CFrame.new(0.8 * size, 13.6 * size, 0.4) * Build.turn(4, 50, 0),
			b
		)
		add("Block", Vector3.new(4, 3.4, 4) * size, CFrame.new(-0.6 * size, 16.6 * size, 0) * Build.turn(0, 10, 8), a)
	end
end

local function house(wide: number, tall: number, color: Color3): (any) -> ()
	return function(add)
		local deep = 14
		add("Block", Vector3.new(wide, tall, deep), CFrame.new(0, tall / 2, 0), color)
		for side = -1, 1, 2 do
			add(
				"Block",
				Vector3.new(wide + 2, 1, 10.4),
				CFrame.new(0, tall + 2.7, side * 4) * Build.turn(side * 38, 0, 0),
				ROOF
			)
		end
		add("Block", Vector3.new(2, 6, 2), CFrame.new(wide * 0.3, tall + 5, 1), Color3.fromRGB(120, 92, 80))
		add("Block", Vector3.new(3, 5.4, 0.4), CFrame.new(-wide * 0.28, 2.7, deep / 2 + 0.1), DARK_WOOD)
		for x = 0, 1 do
			for y = 0, math.floor(tall / 8) - 1 do
				add(
					"Block",
					Vector3.new(2.8, 3.4, 0.4),
					CFrame.new(-wide * 0.05 + x * wide * 0.3, 5.5 + y * 7.4, deep / 2 + 0.1),
					Color3.fromRGB(96, 128, 156)
				)
			end
		end
	end
end

local function cloud(add: any)
	add("Block", Vector3.new(26, 5, 10), CFrame.identity, Color3.fromRGB(250, 248, 244), Enum.Material.Neon)
	add("Block", Vector3.new(14, 5, 8), CFrame.new(-3, 4, 0), Color3.fromRGB(250, 248, 244), Enum.Material.Neon)
end

-- The camera stands at +x and looks to -x: the houses are the far side, the fighters stand between.
function Park.build(folder: Folder, origin: CFrame, maid: ClientTypes.Maid): Park
	local park: Park = { Origin = origin, Things = {}, Ground = {}, Board = {}, Sky = {} }
	local function facing(x: number, z: number, turn: number?): CFrame
		return CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(90 + (turn or 0)), 0)
	end
	-- In the order in which they go: 1, 1, 2, 2, and everything that is left.
	thing(park, folder, facing(-7, 5), lamp)
	thing(park, folder, facing(-8, -8, 180), bench)
	thing(park, folder, facing(-13, -27), tree(1, true))
	thing(park, folder, facing(-16, 16), tree(1.15, false))
	thing(park, folder, facing(-38, -28), house(20, 17, PLASTER))
	thing(park, folder, facing(-40, 12), house(24, 21, ROSE))
	thing(park, folder, facing(-44, -8), house(17, 26, Color3.fromRGB(188, 196, 176)))
	thing(park, folder, facing(-34, -54), tree(1.5, false))
	thing(park, folder, facing(-36, 38), tree(1.4, true))
	thing(park, folder, CFrame.new(-150, 58, -60) * CFrame.Angles(0, math.rad(90), 0), cloud)
	thing(park, folder, CFrame.new(-150, 74, 24) * CFrame.Angles(0, math.rad(90), 0), cloud)
	local slabs: { { any } } = {
		{ Vector3.new(260, 1, 300), CFrame.new(-50, -0.5, 0), GRASS },
		{ Vector3.new(12, 1.1, 300), CFrame.new(0, -0.5, 0), PATH },
	}
	for _, place in slabs do
		table.insert(park.Ground, part(folder, "Block", place[1], origin * place[2], place[3]))
	end
	local sky: { { any } } = {
		{ Vector3.new(4, 260, 420), CFrame.new(-190, 60, 0) },
		{ Vector3.new(400, 260, 4), CFrame.new(0, 60, -190) },
		{ Vector3.new(400, 260, 4), CFrame.new(0, 60, 190) },
		{ Vector3.new(400, 4, 420), CFrame.new(0, 180, 0) },
	}
	for _, wall in sky do
		table.insert(park.Sky, part(folder, "Block", wall[1], origin * wall[2], SKY, Enum.Material.Neon))
	end
	-- What was under it the whole time.
	for x = -12, 1 do
		for z = -9, 7 do
			local square = part(
				folder,
				"Block",
				Vector3.new(CELL - 0.16, 1, CELL - 0.16),
				origin * CFrame.new(x * CELL, -1.7, z * CELL + 2),
				if (x + z) % 2 == 0 then Marble.Ivory else Marble.Lacquer,
				Enum.Material.Marble
			)
			table.insert(park.Board, square)
		end
	end
	parks[folder] = park
	maid:Add(function()
		parks[folder] = nil
	end)
	return park
end

function Park.of(under: Instance): Park?
	for folder, park in parks do
		if folder:IsDescendantOf(under) or folder == under then
			return park
		end
	end
	return nil
end

-- One thing off the board, from one picture to the next.
function Park.take(park: Park, index: number): Vector3?
	local one = park.Things[index]
	if not one or #one.Parts == 0 then
		return nil
	end
	for _, piece in one.Parts do
		piece:Destroy()
	end
	table.clear(one.Parts)
	return (park.Origin * CFrame.new(one.At)).Position
end

-- The colour goes first, then the ground and the sky with it.
function Park.pale(park: Park, share: number)
	for _, wall in park.Sky do
		wall.Color = SKY:Lerp(Color3.fromRGB(150, 148, 144), share)
	end
	park.Ground[1].Color = GRASS:Lerp(Color3.fromRGB(116, 114, 108), share)
	park.Ground[2].Color = PATH:Lerp(Color3.fromRGB(176, 170, 158), share)
end

function Park.bare(park: Park)
	for i in park.Things do
		Park.take(park, i)
	end
	for _, slab in park.Ground do
		slab:Destroy()
	end
	table.clear(park.Ground)
	for _, square in park.Board do
		square.CFrame += Vector3.new(0, 1.2, 0)
	end
	table.clear(park.Board)
	for i, wall in park.Sky do
		wall.Color = if i == 1 then Color3.fromRGB(34, 33, 34) else Color3.fromRGB(20, 21, 26)
	end
end

return Park
