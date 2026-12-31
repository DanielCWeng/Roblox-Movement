--!strict
-- Sets: the places that exist only for one shot, far away from the map and from every domain. Only this client has anything there.

local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local SharedSets = require("./SharedSets")

export type Set = {
	Build: (folder: Folder, origin: CFrame, maid: ClientTypes.Maid) -> (),
	Lighting: { [string]: any },
}

local Sets = {}

Sets.Origin = CFrame.new(0, 2600, 2400)

function Sets.of(owner: string, name: string): Set
	local world: ClientTypes.World? = Characters.part(owner, "World")
	local sets: { [string]: any }? = if owner == "Shared" then SharedSets else world and world.Sets
	local set = sets and sets[name]
	return assert(set, `{owner} has no set called {name}`) :: any
end

-- A folder with all of it. It is up to the caller to put that into the world.
function Sets.build(owner: string, name: string, maid: ClientTypes.Maid): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	maid:Add(folder)
	Sets.of(owner, name).Build(folder, Sets.Origin, maid)
	return folder
end

return Sets
