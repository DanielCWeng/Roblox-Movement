--!strict
--[[
	WallBook: one record for every wall this client has seen, made from the attributes of what stands for it: a part with the
	tag "Wall" while it is whole, a model with the tag "Holes" once something is missing. Owner: MAP.
]]

local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local Shards = require("./Shards")

export type Wall = {
	Id: number,
	Carrier: Instance?, -- the part or the model that stands for it now; nil: not here
	At: CFrame,
	Size: Vector3,
	Color: Color3,
	Material: Enum.Material,
	Look: string,
	Cut: Panels.Cut,
	Gone: Panels.Set,
	Coming: Panels.Set, -- on their way back
	Cracks: Panels.Set,
	Opened: { Panels: Panels.Set, Pieces: { BasePart }, Solid: { BasePart }, Until: number }?,
	Burst: Panels.Set?, -- have already flown on this screen
}

local WallBook = {}

local walls: { [number]: Wall } = {}

local function lookOf(carrier: Instance): string
	local group = carrier.Parent
	return (group and group:GetAttribute("Look") :: string?) or "Wood"
end

-- The world box of a panel, with the looks of its wall.
function WallBook.panel(wall: Wall, index: number): Shards.Panel
	local box = wall.Cut.Panels[index].Box
	return {
		At = wall.At * CFrame.new(box.X, box.Y, box.Z),
		Size = Vector3.new(box.SizeX, box.SizeY, box.SizeZ),
		Color = wall.Color,
		Material = wall.Material,
	}
end

function WallBook.get(id: number): Wall?
	return walls[id]
end

local function setOf(carrier: Instance, name: string): Panels.Set
	return Panels.read((carrier:GetAttribute(name) :: string?) or "")
end

local function enter(
	carrier: Instance,
	at: CFrame,
	size: Vector3,
	shape: string,
	color: Color3,
	material: Enum.Material
)
	local id = carrier:GetAttribute("Wall") :: number
	local round = shape == "Cylinder"
	walls[id] = {
		Id = id,
		Carrier = carrier,
		At = at,
		Size = size,
		Color = color,
		Material = material,
		Look = lookOf(carrier),
		Cut = Panels.cut(size.X, size.Y, size.Z, id, round, not round and shape ~= "Block"),
		Gone = {},
		Coming = {},
		Cracks = {},
		Opened = nil,
		Burst = nil,
	}
end

-- The record of what stands for a wall now. nil: that is no wall.
function WallBook.of(carrier: Instance): Wall?
	local id = carrier:GetAttribute("Wall") :: number?
	if id and not walls[id] then
		if carrier:IsA("BasePart") then
			local shape = if carrier:IsA("Part") then carrier.Shape.Name else "Other"
			enter(carrier, carrier.CFrame, carrier.Size, shape, carrier.Color, carrier.Material)
		else
			enter(
				carrier,
				carrier:GetAttribute("At") :: CFrame,
				carrier:GetAttribute("Size") :: Vector3,
				carrier:GetAttribute("Shape") :: string,
				carrier:GetAttribute("Color") :: Color3,
				(Enum.Material :: any)[carrier:GetAttribute("Material") :: string]
			)
		end
	end
	return if id then walls[id] else nil
end

-- What it says is missing, coming and cracked.
function WallBook.read(wall: Wall, carrier: Instance)
	local holes = carrier:IsA("Model")
	wall.Carrier = carrier
	wall.Gone = if holes then setOf(carrier, "Gone") else {}
	wall.Coming = if holes then setOf(carrier, "Coming") else {}
	wall.Cracks = setOf(carrier, "Cracks")
end

return WallBook
