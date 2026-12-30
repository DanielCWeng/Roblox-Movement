--!strict
-- Characters: finds the server plug-in of a character, server/Characters/<Id>. No list to edit.

local FightTypes = require("./Fight/FightTypes")

local Characters = {}

local EMPTY: FightTypes.Kit = { Moves = {} }

function Characters.kit(id: string): FightTypes.Kit
	local module = script:FindFirstChild(id)
	if not module then
		return EMPTY
	end
	local ok, kit = pcall(require :: any, module)
	if not ok then
		warn(`[Characters] the plug-in of {id} did not load: {kit}`)
		return EMPTY
	end
	return kit
end

return Characters
