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
	local scenes = {}
	local shared = stage:module(stage:player(), "SharedScenes")
	for name in shared or {} do
		table.insert(scenes, `Shared.{name}`)
	end
	for _, character in stage:children("ReplicatedStorage.Shared.Characters") do
		for name in stage:module(stage:player(), `{character}.Scenes`) or {} do
			table.insert(scenes, `{character}.{name}`)
		end
	end
	if #scenes > 0 then
		table.sort(scenes)
		print("scenes:     " .. table.concat(scenes, ", "))
	end
end
