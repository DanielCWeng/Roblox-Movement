--!strict
-- Costumes: dresses bodies on this client, from the character's Costume module. Owner: CORE_KIT.

local ClientTypes = require("../ClientTypes")

local Costumes = {}

function Costumes.dress(_body: ClientTypes.Body) end

-- A standard body with a costume and no fighter behind it: character select, scenes, shop.
function Costumes.mannequin(_character: string): Model
	return Instance.new("Model")
end

return Costumes
