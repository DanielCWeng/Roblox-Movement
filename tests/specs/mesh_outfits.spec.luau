-- The lists that tools/blender/export_outfit.py writes, and how an uploaded model is checked against them.

local fs = require("@lune/fs")
local MeshList = require("../../src/shared/Core/MeshList")
local Meshes = require("../../src/shared/Config/Meshes")

local LIMBS = {}
for _, name in { "Head", "UpperTorso", "LowerTorso" } do
	LIMBS[name] = true
end
for _, side in { "Left", "Right" } do
	for _, name in { "UpperArm", "LowerArm", "Hand", "UpperLeg", "LowerLeg", "Foot" } do
		LIMBS[side .. name] = true
	end
end

local function listOf(id)
	return require("../../src/client/Characters/" .. id .. "/Meshes")
end

-- The model as the importer makes it: larger or smaller, somewhere, and turned if somebody chose the wrong axis.
local function imported(list, turn)
	local places = {}
	for _, entry in list do
		local x, y, z = entry.Stands[1], entry.Stands[2], entry.Stands[3]
		if turn then
			x, y, z = turn(x, y, z)
		end
		places[entry.Name] = vector.create(x, y, z) * 0.01 + vector.create(40, 3, -7)
	end
	return places
end

return function(T)
	for id in Meshes do
		local list = listOf(id)
		T.describe(id .. "'s meshes", function()
			T.it("each has its own name, a limb and a size", function()
				local seen = {}
				for _, entry in list do
					T.falsy(seen[entry.Name], entry.Name)
					seen[entry.Name] = true
					T.truthy(LIMBS[entry.Limb], entry.Limb)
					T.truthy(math.min(entry.Size[1], entry.Size[2], entry.Size[3]) > 0, entry.Name)
				end
			end)
			T.it("the FBX belongs to them", function()
				local file = fs.readFile("assets/blender/export/" .. id .. ".fbx")
				for _, entry in list do
					T.truthy(string.find(file, entry.Name .. "\0\1Model", 1, true), entry.Name)
				end
			end)
			T.it("fit whatever the importer does to the scale", function()
				T.eq(MeshList.fault(list, imported(list)), nil)
			end)
			T.it("are refused if the model is turned", function()
				local turns = {
					function(x, y, z)
						return -x, y, -z
					end,
					function(x, y, z)
						return z, y, -x
					end,
					function(x, y, z)
						return x, -z, y
					end,
				}
				for _, turn in turns do
					T.truthy(MeshList.fault(list, imported(list, turn)))
				end
			end)
			T.it("are refused if a piece is missing", function()
				local places = imported(list)
				places[list[1].Name] = nil
				T.truthy(string.find(MeshList.fault(list, places) or "", list[1].Name, 1, true))
			end)
		end)
	end
end
