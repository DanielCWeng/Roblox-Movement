-- viewer list   every name the other commands know.
local Posing = require("../lib/Posing")
local Stage = require("../lib/Stage")

local function names(t: any): string
	local out = {}
	for key, value in t do
		table.insert(out, if type(key) == "number" then value.name else key)
	end
	table.sort(out)
	return table.concat(out, ", ")
end

return function(args: any)
	print("moves:      " .. names(require("../scenes/moves")))
	print("fights:     " .. names(require("../scenes/fights")))
	print("cameras:    " .. names(require("../scenes/cameras")))
	print("devices:    " .. names(require("../scenes/devices")))
	print("models:     Player, " .. names(require("../scenes/models")) .. ", or anything in Workspace")
	print("views:      player, " .. names(Stage.VIEWS))
	local stage = Stage.new(args:stage())
	local posing = Posing.find(stage, stage:player())
	print("poses:      " .. table.concat(posing.names, ", "))
	print("animations: " .. names(posing.clips))
end
