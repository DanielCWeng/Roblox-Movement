--!strict
--[[
	MeshOutfitsSystem: fetches the outfits from Blender whose ids stand in Config.Meshes and puts them where every client finds them.
	If one can't be had, nothing happens: the character goes on wearing the outfit built in code.
]]

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local MeshList = require("@game/ReplicatedStorage/Shared/Core/MeshList")

local TRIES, WAIT = 3, 5 -- seconds, longer each time

local function fetch(id: number): Instance?
	local message: any
	for try = 1, TRIES do
		local ok, result = pcall(AssetService.LoadAssetAsync, AssetService, id)
		if ok then
			return result
		end
		message = result
		task.wait(WAIT * try)
	end
	warn(`[MeshOutfits] {id} could not be loaded: {message}`)
	return nil
end

-- Only its meshes, side by side: whatever else is in an uploaded model has no business here.
local function unpack(asset: Instance, character: string): Instance
	local model = Instance.new("Folder")
	model.Name = character
	for _, item in asset:GetDescendants() do
		if item:IsA("MeshPart") then
			item:ClearAllChildren()
			item.Anchored = true
			item.Parent = model
		end
	end
	asset:Destroy()
	model:SetAttribute("Pieces", #model:GetChildren())
	return model
end

return {
	start = function()
		local shelf = Instance.new("Folder")
		shelf.Name = MeshList.Shelf
		shelf.Parent = ReplicatedStorage
		for character, id in Config.Meshes do
			if id > 0 then
				task.spawn(function()
					local asset = fetch(id)
					if asset then
						unpack(asset, character).Parent = shelf
					end
				end)
			end
		end
	end,
}
