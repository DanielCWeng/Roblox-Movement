--[[
	Meshes: outfits from Blender, for --meshes <character>. tools/blender/export_outfit.py leaves their triangles beside the FBX; here
	they become what Roblox would hand out for an uploaded model, and shapes for the renderer.
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Instances = require("./Instances")

local PROPS = Instances.Fields.props
local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local FOLDER = "assets/blender/export/"

local Meshes = {}

local read: { [string]: any } = {}

-- Before the world runs: reading a file lets go of the thread, and the world's clock wouldn't wait for it.
function Meshes.read(character: string)
	local path = FOLDER .. character .. ".json"
	if not fs.isFile(path) then
		error(`--meshes {character}: there is no {path}`, 0)
	end
	read[character] = serde.decode("json", fs.readFile(path))
	for name, shape in read[character] do
		shape.name = `{character}/{name}`
	end
end

-- As the importer uploads it: every piece in its place, in grey.
function Meshes.model(machine: any, character: string): any
	local model = machine.Instance.new("Model")
	model.Name = character
	for name, shape in read[character] do
		local part = machine.Instance.new("MeshPart")
		part.Name = name
		part[PROPS].MeshId = shape.name -- scripts may only read it
		part.Size = Vector3.new(table.unpack(shape.Size))
		part.CFrame = CFrame.new(table.unpack(shape.At))
		part.Parent = model
	end
	return model
end

-- For the renderer; nil if this id is none of ours.
function Meshes.shape(id: string): any
	local character, name = string.match(id, "^(%w+)/(%w+)$")
	local shapes = character and read[character]
	return shapes and shapes[name]
end

return Meshes
