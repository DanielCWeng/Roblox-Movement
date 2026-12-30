--!strict
--[[
	Passing: what goes by outside the windows. Owner: MAP. The riders of the subway stand still (server/World/SubwaySystem), so
	the line moves: a copy of both stations and the tunnel, only for whoever rides, cut into slices that are there while they
	can be seen. Copied a little at a time while one is waiting on the train.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")

type Slice = { X: number, Folder: Folder, Parts: { BasePart }, Homes: { CFrame }, Frames: { CFrame }, Shown: boolean }

local PLAN = Config.Place.Subway
local SLICE = 24 -- studs
local SEEN = 74 -- to both sides: farther along the dark tunnel nobody looks
local PER_FRAME = 60 -- parts copied in one frame
local COPIED = { "Station1", "Station2", "Tunnel" }

local Passing = {}

local slices: { [number]: Slice } = {}
local waiting: { BasePart } = {}
local begun = false
local place: Vector3 = Vector3.new(PLAN.Carriage[1], 0, PLAN.Carriage[2] - PLAN.Line.Z)

local function sliceOf(x: number): Slice
	local index = math.round(x / SLICE)
	local known = slices[index]
	if known then
		return known
	end
	local slice: Slice = {
		X = index * SLICE,
		Folder = Instance.new("Folder"),
		Parts = {},
		Homes = {},
		Frames = {},
		Shown = false,
	}
	slice.Folder.Name = "Passing"
	slices[index] = slice
	return slice
end

local function copy(part: BasePart)
	local double = part:Clone()
	double.Anchored = true
	double.CanCollide, double.CanQuery, double.CanTouch = false, false, false
	double.LocalTransparencyModifier = 0
	for _, item in double:GetDescendants() do
		if item:IsA("Light") or item:IsA("ProximityPrompt") then
			item:Destroy()
		end
	end
	local slice = sliceOf(part.Position.X)
	table.insert(slice.Parts, double)
	table.insert(slice.Homes, part.CFrame)
	double.Parent = slice.Folder
end

-- Call every frame from when the player is on the train. all: no time left, finish it now.
function Passing.prepare(all: boolean)
	if not begun then
		local town = workspace:FindFirstChild("Place")
		local subway = town and town:FindFirstChild("Subway")
		if not subway then
			return
		end
		begun = true
		for _, name in COPIED do
			local model = subway:FindFirstChild(name)
			for _, item in if model then model:GetDescendants() else {} do
				if item:IsA("BasePart") and item.Transparency < 1 then
					table.insert(waiting, item)
				end
			end
		end
	end
	for _ = 1, if all then #waiting else math.min(PER_FRAME, #waiting) do
		copy(table.remove(waiting) :: BasePart)
	end
end

-- x: where on the line the train is.
function Passing.show(x: number)
	local offset = CFrame.new(place - Vector3.new(x, 0, 0))
	for _, slice in slices do
		local seen = math.abs(slice.X - x) < SEEN
		if seen then
			for i, home in slice.Homes do
				slice.Frames[i] = offset * home
			end
			workspace:BulkMoveTo(slice.Parts, slice.Frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
		if seen ~= slice.Shown then
			slice.Shown = seen
			slice.Folder.Parent = if seen then workspace else nil
		end
	end
end

function Passing.hide()
	for _, slice in slices do
		if slice.Shown then
			slice.Shown = false
			slice.Folder.Parent = nil
		end
	end
end

-- Off the train: what has broken or come back meanwhile is copied anew next time.
function Passing.forget()
	if begun then
		Passing.hide()
		for _, slice in slices do
			slice.Folder:Destroy()
		end
		table.clear(slices)
		table.clear(waiting)
		begun = false
	end
end

return Passing
