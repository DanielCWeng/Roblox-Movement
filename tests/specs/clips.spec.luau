-- What tools/blender/export_poses.py wrote must be something the animator can play, with the hit where the move has it.

local fs = require("@lune/fs")
local KeyframeSampler = require("../../src/shared/Core/KeyframeSampler")

local CHARACTERS = "src/client/Characters"

local function folderOf(id)
	return CHARACTERS .. "/" .. id .. "/Poses/Clips"
end

-- Asking for a folder inside a file is an error, so the way there is walked step by step.
local function hasClips(id)
	local path = CHARACTERS
	for _, step in { id, "Poses", "Clips" } do
		path ..= "/" .. step
		if not fs.isDir(path) then
			return false
		end
	end
	return true
end

return function(T)
	for _, id in fs.readDir(CHARACTERS) do
		if not hasClips(id) then
			continue
		end
		T.describe(id .. "'s clips from Blender", function()
			local character = require("../../src/shared/Characters/" .. id)
			for _, file in fs.readDir(folderOf(id)) do
				local name = file:match("^(.+)%.luau$")
				if not name or name == "init" then
					continue
				end
				local clip = require("../../" .. folderOf(id) .. "/" .. name)

				T.it(name .. " runs from its first frame to its last", function()
					T.eq(clip.Name:gsub(":", "_"), name)
					T.near(clip.Keyframes[1].T, 0)
					T.near(clip.Keyframes[#clip.Keyframes].T, clip.Length)
					for i = 2, #clip.Keyframes do
						T.truthy(clip.Keyframes[i].T > clip.Keyframes[i - 1].T)
					end
					T.truthy(KeyframeSampler.sample(clip, clip.Length / 2).Root)
				end)

				local hit = tonumber(name:match("^M1_(%d)$"))
				if hit then
					T.it(name .. " hits on the frame on which the punch does", function()
						T.near(clip.Contact * 60, character.M1.Hits[hit].Startup)
					end)
				end
			end
		end)
	end
end
