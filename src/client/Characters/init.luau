--!strict
-- Characters: finds the client plug-in of a character, client/Characters/<Id>. No list to edit; a missing part is fine.

local Characters = {}

local loaded: { [string]: any } = {}

function Characters.folder(): Instance
	return script
end

-- part: Costume, Poses, Effects, Scenes, Stage, World, Emotes, Sounds. Returns nil if the character has no such module.
function Characters.part(id: string, part: string): any?
	local key = `{id}/{part}`
	if loaded[key] == nil then
		local folder = script:FindFirstChild(id)
		local module = folder and folder:FindFirstChild(part)
		loaded[key] = false
		if module then
			local ok, result = pcall(require :: any, module)
			if ok then
				loaded[key] = result
			else
				warn(`[Characters] {key} did not load: {result}`)
			end
		end
	end
	return loaded[key] or nil
end

return Characters
