--!strict
--[[
	MeshList: what a character's Meshes module looks like, and whether an uploaded model is what it describes. Pure.
	Size and place of every piece come from the list and not from the model, so only two things can go wrong on the way through Studio's
	importer: a piece is missing, or the whole was imported turned.
]]

export type Entry = {
	Name: string,
	Limb: string,
	Color: string, -- a name; the costume knows the colour
	Metal: boolean?,
	Hangs: boolean?, -- moved by the costume, like the ends of a scarf
	At: { number }, -- its middle, seen from the limb
	Size: { number },
	Stands: { number }, -- its middle in the file
}

local ALIKE = 0.98 -- 1: the pieces lie to each other exactly as in the file, whatever the scale. A quarter turn gives far less.

local MeshList = {}

MeshList.Shelf = "MeshOutfits" -- the folder in ReplicatedStorage

local function standing(entry: Entry): vector
	return vector.create(entry.Stands[1], entry.Stands[2], entry.Stands[3])
end

-- What is wrong, in words for whoever imported it, or nil. places: where each piece of the model is.
function MeshList.fault(list: { Entry }, places: { [string]: vector }): string?
	local missing = {}
	local middleFile, middleModel = vector.zero, vector.zero
	for _, entry in list do
		local place = places[entry.Name]
		if place then
			middleFile += standing(entry) / #list
			middleModel += place / #list
		else
			table.insert(missing, entry.Name)
		end
	end
	if #missing > 0 then
		return `{#missing} of {#list} pieces are missing, {missing[1]} for one. Was "Merge Meshes" on, or is the file an older one?`
	end
	local both, file, model = 0, 0, 0
	for _, entry in list do
		local a = standing(entry) - middleFile
		local b = places[entry.Name] - middleModel
		both += vector.dot(a, b)
		file += vector.dot(a, a)
		model += vector.dot(b, b)
	end
	if model == 0 or both / math.sqrt(file * model) < ALIKE then
		return `the model is turned. In the importer "World Forward" has to be Front and "World Up" Top`
	end
	return nil
end

return MeshList
