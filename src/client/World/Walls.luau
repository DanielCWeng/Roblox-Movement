--!strict
--[[
	Walls: what this client knows about the walls that can break (server/World/Walls), and what gives way here before the
	server's change arrives. Owner: MAP.

	A wall is one part with the tag "Wall" while it is whole, and a model with the tag "Holes" that says in attributes what
	is missing. Both carry its number. When our own body is about to fly through one, `open` takes the panels away on this
	screen; the server's version replaces ours as soon as it is here. What appears where our body stands lets it pass until
	it is out (LetThrough).
]]

local CollectionService = game:GetService("CollectionService")

local Hidden = require("./Hidden")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local LetThrough = require("./LetThrough")
local Shards = require("./Shards")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local WallBook = require("./WallBook")

export type Wall = WallBook.Wall

local WHY = "Opened"
local ANSWER = 1.2 -- seconds the server has to say the same

local Walls = {
	Changed = Signal.new() :: Signal.Signal<Wall>,
	get = WallBook.get,
	panel = WallBook.panel,
}

local opened: { [Wall]: true } = {}
local watches: { [Instance]: { RBXScriptConnection } } = {}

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
			LetThrough.check(part)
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
	local wall = WallBook.get(id)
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
	local now = os.clock()
	for wall in opened do
		local open = wall.Opened
		if open and now > open.Until then
			wall.Burst = nil
			shut(wall) -- the server saw it otherwise
		end
	end
	LetThrough.step(body)
end

------------------------------------------------------------------------------------------------
-- What the server has put there
------------------------------------------------------------------------------------------------

local function read(wall: Wall, carrier: Instance)
	WallBook.read(wall, carrier)
	Walls.Changed:Fire(wall)
end

local function partAdded(item: Instance)
	local wall = WallBook.of(item)
	if not wall then
		return
	end
	shut(wall)
	LetThrough.check(item :: BasePart)
	read(wall, item)
	watches[item] = {
		item:GetAttributeChangedSignal("Cracks"):Connect(function()
			if wall.Carrier == item then
				read(wall, item)
			end
		end),
	}
end

local function holesAdded(item: Instance)
	local wall = WallBook.of(item)
	if not wall then
		return
	end
	-- Not yet what it says, if the part it replaces is still there: that goes in the same moment.
	shut(wall)
	read(wall, item)
	for _, part in solids(item) do
		LetThrough.check(part)
	end
	local function again()
		if wall.Carrier == item then
			read(wall, item)
		end
	end
	watches[item] = {
		item.ChildAdded:Connect(function(child)
			if child:IsA("BasePart") then
				LetThrough.check(child)
			end
		end),
		item:GetAttributeChangedSignal("Gone"):Connect(function()
			shut(wall)
			again()
		end),
		item:GetAttributeChangedSignal("Coming"):Connect(again),
		item:GetAttributeChangedSignal("Cracks"):Connect(again),
	}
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
	local wall = if id then WallBook.get(id) else nil
	if not wall then
		return
	end
	if item:IsA("BasePart") then
		LetThrough.forget(item)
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
