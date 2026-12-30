--!strict
--[[
	Walls: what this client knows about the walls that can break (server/World/Walls), and what gives way here before the
	server's change arrives. Owner: MAP.

	A wall is one part with the tag "Wall" while it is whole, and a model with the tag "Holes" that says in attributes what
	is missing. Both carry its number. When our own body is about to fly through one, `open` takes the panels away on this
	screen; the server's version replaces ours as soon as it is here. What appears where our body stands lets it pass until
	it is out.
]]

local CollectionService = game:GetService("CollectionService")

local Hidden = require("./Hidden")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local Shards = require("./Shards")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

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

local WHY = "Opened"
local ANSWER = 1.2 -- seconds the server has to say the same
local BODY = Vector3.new(1.3, 2.6, 1.3) -- half of ours

local Walls = {
	Changed = Signal.new() :: Signal.Signal<Wall>,
}

local walls: { [number]: Wall } = {}
local opened: { [Wall]: true } = {}
local passing: { [BasePart]: true } = {}
local watches: { [Instance]: { RBXScriptConnection } } = {}

local function setOf(carrier: Instance, name: string): Panels.Set
	return Panels.read((carrier:GetAttribute(name) :: string?) or "")
end

local function lookOf(carrier: Instance): string
	local group = carrier.Parent
	return (group and group:GetAttribute("Look") :: string?) or "Wood"
end

-- The world box of a panel, with the looks of its wall.
function Walls.panel(wall: Wall, index: number): Shards.Panel
	local box = wall.Cut.Panels[index].Box
	return {
		At = wall.At * CFrame.new(box.X, box.Y, box.Z),
		Size = Vector3.new(box.SizeX, box.SizeY, box.SizeZ),
		Color = wall.Color,
		Material = wall.Material,
	}
end

function Walls.get(id: number): Wall?
	return walls[id]
end

function Walls.all(): { [number]: Wall }
	return walls
end

------------------------------------------------------------------------------------------------
-- Our own body and what grows around it
------------------------------------------------------------------------------------------------

local function touches(part: BasePart, body: Vector3): boolean
	local own = part.CFrame:PointToObjectSpace(body)
	local half = part.Size / 2
	return math.abs(own.X) < half.X + BODY.X and math.abs(own.Y) < half.Y + BODY.Y and math.abs(own.Z) < half.Z + BODY.Z
end

local own: Vector3? = nil

local function letPass(part: BasePart)
	if own and part.CanCollide and touches(part, own) then
		-- Standing on it isn't standing in it.
		local top = part.CFrame:PointToObjectSpace(own - Vector3.new(0, BODY.Y, 0))
		if math.abs(part.CFrame.UpVector.Y) > 0.9 and top.Y > part.Size.Y / 2 - 0.4 then
			return
		end
		part.CanCollide = false
		passing[part] = true
	end
end

------------------------------------------------------------------------------------------------
-- Ahead of the server
------------------------------------------------------------------------------------------------

local function shut(wall: Wall)
	local open = wall.Opened
	if not open then
		return
	end
	wall.Opened = nil
	opened[wall] = nil
	for _, piece in open.Pieces do
		piece:Destroy()
	end
	for _, part in open.Solid do
		Hidden.set(part, WHY, false)
		if part.Parent then
			part.CanCollide = true
			part.CanQuery = true
			letPass(part)
		end
	end
end

local function solids(carrier: Instance): { BasePart }
	if carrier:IsA("BasePart") then
		return { carrier }
	end
	local list = {}
	for _, part in carrier:GetChildren() do
		if part:IsA("BasePart") and part:GetAttribute("Wall") then
			table.insert(list, part)
		end
	end
	return list
end

-- These panels give way now, on this screen.
function Walls.open(wall: Wall, panels: Panels.Set, from: Vector3)
	local carrier = wall.Carrier
	if not carrier then
		return
	end
	local fresh: { Shards.Panel } = {}
	local gone = table.clone(wall.Gone)
	local burst = wall.Burst or {}
	for index in panels do
		if not gone[index] then
			gone[index] = true
			burst[index] = true
			table.insert(fresh, Walls.panel(wall, index))
		end
	end
	if #fresh == 0 then
		return
	end
	shut(wall)
	local solid = solids(carrier)
	local pieces: { BasePart } = {}
	local pattern = solid[1]
	local boxes: { Panels.Box } = if pattern then Panels.left(wall.Cut, gone) else {}
	for _, box in boxes do
		local piece = pattern:Clone()
		piece:ClearAllChildren()
		for _, tag in CollectionService:GetTags(piece) do
			CollectionService:RemoveTag(piece, tag)
		end
		piece.Size = Vector3.new(box.SizeX, box.SizeY, box.SizeZ)
		piece.CFrame = wall.At * CFrame.new(box.X, box.Y, box.Z)
		piece.Parent = workspace
		table.insert(pieces, piece)
	end
	for _, part in solid do
		Hidden.set(part, WHY, true)
		part.CanCollide = false
		part.CanQuery = false
	end
	wall.Opened = { Panels = panels, Pieces = pieces, Solid = solid, Until = os.clock() + ANSWER }
	wall.Burst = burst
	opened[wall] = true
	Shards.panels(fresh, wall.Look, from, 2)
end

-- What the server says has broken: without what has already flown here.
function Walls.broken(id: number, panels: Panels.Set, from: Vector3, power: number)
	local wall = walls[id]
	if not wall or not wall.Carrier then
		return
	end
	local burst = wall.Burst
	local fresh = {}
	for index in panels do
		if not (burst and burst[index]) and wall.Cut.Panels[index] then
			table.insert(fresh, Walls.panel(wall, index))
		end
	end
	wall.Burst = nil
	Shards.panels(fresh, wall.Look, from, power)
end

-- Before each physics step. body: where the middle of ours is, nil without one.
function Walls.step(body: Vector3?)
	own = body
	local now = os.clock()
	for wall in opened do
		local open = wall.Opened
		if open and now > open.Until then
			wall.Burst = nil
			shut(wall) -- the server saw it otherwise
		end
	end
	for part in passing do
		if not part.Parent then
			passing[part] = nil
		elseif not body or not touches(part, body) then
			passing[part] = nil
			part.CanCollide = true
		end
	end
end

------------------------------------------------------------------------------------------------
-- What the server has put there
------------------------------------------------------------------------------------------------

local function read(wall: Wall, carrier: Instance)
	wall.Carrier = carrier
	wall.Gone = if carrier:IsA("Model") then setOf(carrier, "Gone") else {}
	wall.Coming = if carrier:IsA("Model") then setOf(carrier, "Coming") else {}
	wall.Cracks = setOf(carrier, "Cracks")
	Walls.Changed:Fire(wall)
end

local function watch(item: Instance, connections: { RBXScriptConnection })
	watches[item] = connections
end

local function partAdded(item: Instance)
	local part = item :: BasePart
	local id = part:GetAttribute("Wall") :: number?
	if not id then
		return
	end
	local size = part.Size
	local shape = if part:IsA("Part") then part.Shape else nil
	local round = shape == Enum.PartType.Cylinder
	local wall: Wall = walls[id]
		or {
			Id = id,
			Carrier = part,
			At = part.CFrame,
			Size = size,
			Color = part.Color,
			Material = part.Material,
			Look = lookOf(part),
			Cut = Panels.cut(size.X, size.Y, size.Z, id, round, not round and shape ~= Enum.PartType.Block),
			Gone = {},
			Coming = {},
			Cracks = {},
			Opened = nil,
			Burst = nil,
		}
	walls[id] = wall
	shut(wall)
	letPass(part)
	read(wall, part)
	watch(part, {
		part:GetAttributeChangedSignal("Cracks"):Connect(function()
			if wall.Carrier == part then
				read(wall, part)
			end
		end),
	})
end

local function holesAdded(item: Instance)
	local id = item:GetAttribute("Wall") :: number
	local size = item:GetAttribute("Size") :: Vector3
	local shape = item:GetAttribute("Shape") :: string
	local wall: Wall = walls[id]
		or {
			Id = id,
			Carrier = item,
			At = item:GetAttribute("At") :: CFrame,
			Size = size,
			Color = item:GetAttribute("Color") :: Color3,
			Material = (Enum.Material :: any)[item:GetAttribute("Material") :: string],
			Look = lookOf(item),
			Cut = Panels.cut(size.X, size.Y, size.Z, id, shape == "Cylinder", shape ~= "Cylinder" and shape ~= "Block"),
			Gone = {},
			Coming = {},
			Cracks = {},
			Opened = nil,
			Burst = nil,
		}
	walls[id] = wall
	-- Not yet what it says, if the part it replaces is still there: that goes in the same moment.
	shut(wall)
	read(wall, item)
	for _, part in solids(item) do
		letPass(part)
	end
	local function again()
		if wall.Carrier == item then
			read(wall, item)
		end
	end
	watch(item, {
		item.ChildAdded:Connect(function(child)
			if child:IsA("BasePart") then
				letPass(child)
			end
		end),
		item:GetAttributeChangedSignal("Gone"):Connect(function()
			shut(wall)
			again()
		end),
		item:GetAttributeChangedSignal("Coming"):Connect(again),
		item:GetAttributeChangedSignal("Cracks"):Connect(again),
	})
end

local function removed(item: Instance)
	local connections = watches[item]
	if connections then
		for _, connection in connections do
			connection:Disconnect()
		end
	end
	watches[item] = nil
	local id = item:GetAttribute("Wall") :: number?
	local wall = id and walls[id]
	if not wall then
		return
	end
	if item:IsA("BasePart") then
		-- It comes back as it was.
		if passing[item] then
			passing[item] = nil
			item.CanCollide = true
		end
		local open = wall.Opened
		local index = if open then table.find(open.Solid, item) else nil
		if open and index then
			table.remove(open.Solid, index)
			Hidden.set(item, WHY, false)
			item.CanCollide = true
			item.CanQuery = true
		end
	end
	if wall.Carrier == item then
		wall.Carrier = nil
		wall.Coming, wall.Cracks = {}, {}
		if item:IsA("Model") then
			wall.Gone = {}
		end
		Walls.Changed:Fire(wall)
	end
end

local function follow(tag: string, added: (Instance) -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(added)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(removed)
	for _, item in CollectionService:GetTagged(tag) do
		added(item)
	end
end

-- Called once, by BreakSystem.
function Walls.start()
	follow("Wall", partAdded)
	follow("Holes", holesAdded)
end

return Walls
