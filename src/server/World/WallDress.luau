--!strict
--[[
	WallDress: puts into the world what the book says of a wall. Owner: MAP. While all of it stands it is one part. Once
	panels are missing, that part leaves the world and a model with the tag "Holes" stands in for it: a few blocks that fill
	what is left. The model carries the whole truth as attributes, so whoever comes later or gets it streamed in sees the
	same. What only decorates a wall goes with it.
]]

local CollectionService = game:GetService("CollectionService")

local Nearby = require("./Nearby")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local WallBook = require("./WallBook")

type Wall = WallBook.Wall
type Trim = WallBook.Trim

local SCRAP = 0.7

local WallDress = {
	Extra = 0, -- parts there are now beyond those of the whole town
	Broken = {} :: { [Wall]: true }, -- those with holes
	Grown = Signal.new() :: Signal.Signal<Wall>, -- whole again
}

local function copy(part: BasePart, at: CFrame, size: Vector3): BasePart
	local piece = part:Clone()
	piece:ClearAllChildren()
	for _, tag in CollectionService:GetTags(piece) do
		CollectionService:RemoveTag(piece, tag)
	end
	piece.Size = size
	piece.CFrame = at
	return piece
end

local function dressTrim(trim: Trim)
	local lost, all = 0, 0
	for _, one in trim.On do
		all += #one.Panels
		for _, panel in one.Panels do
			lost += if one.Wall.Gone[panel] then 1 else 0
		end
	end
	for _, piece in trim.Pieces do
		piece:Destroy()
	end
	WallDress.Extra -= #trim.Pieces
	table.clear(trim.Pieces)
	local long = trim.Long
	local whole = lost == 0 or (long == nil and lost * 2 < all)
	if whole ~= trim.Whole then
		trim.Whole = whole
		trim.Part.Parent = if whole then trim.Home else nil
		WallDress.Extra += if whole then 1 else -1
	end
	if whole or not long or lost == all then
		return
	end
	-- The holes as seen along the strip.
	local part = trim.Part
	local holes = {}
	for _, one in trim.On do
		for _, panel in one.Panels do
			if one.Wall.Gone[panel] then
				local at, half = WallBook.placeOf(one.Wall, panel)
				local own = part.CFrame:ToObjectSpace(at)
				local middle, reach = own.Position:Dot(long), Nearby.reach(own, half):Dot(long)
				table.insert(holes, { middle - reach, middle + reach })
			end
		end
	end
	local length = part.Size:Dot(long)
	for _, rest in Panels.rest(-length / 2, length / 2, holes, SCRAP) do
		local size = part.Size + long * (rest[2] - rest[1] - length)
		local piece = copy(part, part.CFrame * CFrame.new(long * (rest[1] + rest[2]) / 2), size)
		piece.Parent = trim.Home
		table.insert(trim.Pieces, piece)
	end
	WallDress.Extra += #trim.Pieces
end

function WallDress.tellState(wall: Wall)
	local coming: Panels.Set = {}
	for panel in wall.Coming do
		coming[panel] = true
	end
	local holes = wall.Holes
	if holes then
		holes:SetAttribute("Coming", Panels.write(coming))
		holes:SetAttribute("Gone", Panels.write(wall.Gone))
	end
	local cracks = Panels.write(wall.Hurt)
	local carrier: Instance = holes or wall.Part
	carrier:SetAttribute("Cracks", if cracks ~= "" then cracks else nil)
end

local function same(piece: BasePart, at: CFrame, size: Vector3): boolean
	return (piece.Size - size).Magnitude < 0.001 and (piece.Position - at.Position).Magnitude < 0.001
end

local function makeHoles(wall: Wall): Model
	local made = Instance.new("Model")
	made.Name = `Holes{wall.Id}`
	made:SetAttribute("Wall", wall.Id)
	made:SetAttribute("At", wall.At)
	made:SetAttribute("Size", wall.Half * 2)
	made:SetAttribute("Shape", if wall.Part:IsA("Part") then wall.Part.Shape.Name else "Other")
	made:SetAttribute("Color", wall.Part.Color)
	made:SetAttribute("Material", wall.Part.Material.Name)
	CollectionService:AddTag(made, "Holes")
	return made
end

local function becomeWhole(wall: Wall, holes: Model)
	WallDress.Extra -= #wall.Pieces - 1
	for _, piece in wall.Pieces do
		WallBook.belongs(piece, nil)
	end
	table.clear(wall.Pieces)
	for _, trim in wall.Trims do
		dressTrim(trim)
	end
	wall.Part.Parent = wall.Home
	holes:Destroy()
	wall.Holes = nil
	WallDress.Broken[wall] = nil
	WallDress.tellState(wall)
	WallDress.Grown:Fire(wall)
end

-- Puts into the world what `Gone` says. Pieces that stay as they are aren't touched.
function WallDress.dress(wall: Wall)
	if next(wall.Gone) == nil then
		if wall.Holes then
			becomeWhole(wall, wall.Holes)
		end
		return
	end
	local holes: Model = wall.Holes or makeHoles(wall)
	if not wall.Holes then
		wall.Holes = holes
		WallDress.Broken[wall] = true
		WallDress.Extra -= 1
	end
	local old = wall.Pieces
	local fresh: { BasePart } = {}
	WallDress.Extra -= #old
	for _, box in Panels.left(wall.Cut, wall.Gone) do
		local at = wall.At * CFrame.new(box.X, box.Y, box.Z)
		local size = Vector3.new(box.SizeX, box.SizeY, box.SizeZ)
		local kept: BasePart? = nil
		for i, one in old do
			if same(one, at, size) then
				kept = table.remove(old, i)
				break
			end
		end
		local piece = kept or copy(wall.Part, at, size)
		if not kept then
			WallBook.belongs(piece, wall)
			piece.Parent = holes
		end
		table.insert(fresh, piece)
	end
	for _, piece in old do
		WallBook.belongs(piece, nil)
		piece:Destroy()
	end
	wall.Pieces = fresh
	WallDress.Extra += #fresh
	for _, trim in wall.Trims do
		dressTrim(trim)
	end
	WallDress.tellState(wall)
	if not holes.Parent then
		holes.Parent = wall.Home
		wall.Part.Parent = nil
	end
end

return WallDress
