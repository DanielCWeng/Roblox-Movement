--!strict
--[[
	MeshOutfit: clothes modelled in Blender. The server puts the uploaded model into ReplicatedStorage (World/MeshOutfitsSystem); a
	character's Meshes module, written by tools/blender/export_outfit.py, says what each piece is and where it sits.
	Only whole outfits are worn: if a piece is missing or the model was imported turned, the costume stays the one built in code.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Build = require("./Build")
local MeshList = require("@game/ReplicatedStorage/Shared/Core/MeshList")

export type Paint = { [string]: Color3 }

local MeshOutfit = {}

local checked: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function shelf(): Instance?
	return ReplicatedStorage:FindFirstChild(MeshList.Shelf)
end

-- It comes over the network piece by piece.
local function isWhole(model: Instance): boolean
	return #model:GetChildren() == model:GetAttribute("Pieces")
end

-- The model to take the pieces from, or nil: then there is none, or none that fits.
function MeshOutfit.of(character: string, list: { MeshList.Entry }): Instance?
	local folder = shelf()
	local model = folder and folder:FindFirstChild(character)
	if not model or not isWhole(model) then
		return nil
	end
	if checked[model] == nil then
		local places: { [string]: vector } = {}
		for _, item in model:GetChildren() do
			if item:IsA("BasePart") then
				places[item.Name] = vector.create(item.Position.X, item.Position.Y, item.Position.Z)
			end
		end
		local fault = MeshList.fault(list, places)
		if fault then
			warn(`[MeshOutfit] {character} keeps the outfit built in code: {fault}`)
		end
		checked[model] = fault == nil
	end
	return if checked[model] then model else nil
end

-- Puts every piece on its limb. What hangs is only joined to it; who moves it says where it is.
function MeshOutfit.wear(model: Model, from: Instance, list: { MeshList.Entry }, paint: Paint): { [string]: BasePart }
	local pieces = {}
	for _, entry in list do
		local limb = model:FindFirstChild(entry.Limb) :: BasePart
		local part = (from:FindFirstChild(entry.Name) :: BasePart):Clone()
		part.Size = Vector3.new(entry.Size[1], entry.Size[2], entry.Size[3])
		part.CFrame = limb.CFrame * CFrame.new(entry.At[1], entry.At[2], entry.At[3])
		part.Color = paint[entry.Color]
		part.Material = if entry.Metal then Enum.Material.Metal else Enum.Material.SmoothPlastic
		part.Reflectance = if entry.Metal then 0.1 else 0
		part.Anchored = false
		Build.drawnOnly(part)
		part.Parent = model
		Build.weld(limb, part)
		pieces[entry.Name] = part
	end
	return pieces
end

-- Calls back with the character whenever a model has come, also for those that are here already.
function MeshOutfit.whenOneComes(change: (character: string) -> ())
	local function wait(model: Instance)
		while model.Parent and not isWhole(model) do
			model.ChildAdded:Wait()
		end
		change(model.Name)
	end
	local function watch(folder: Instance)
		folder.ChildAdded:Connect(wait)
		for _, model in folder:GetChildren() do
			task.spawn(wait, model)
		end
	end
	local folder = shelf()
	if folder then
		watch(folder)
		return
	end
	local waits: RBXScriptConnection
	waits = ReplicatedStorage.ChildAdded:Connect(function(child)
		if child.Name == MeshList.Shelf then
			waits:Disconnect()
			watch(child)
		end
	end)
end

return MeshOutfit
