--[[
	Every screen on every size, as pictures, with what ScreenCheck has to say about each.

		tools/viewer/viewer run tests/screens/gallery.luau --device 1280x720,phone --only Hud,Menu --out out/screens

	--device   as for viewer screen; default: the five sizes of docs/v3/GAME.md, section 11
	--only     names from tests/screens/Scenes.luau
	--colors   "blind" for the second set of colours
	--long     longest names everywhere is the default; there is no switch
]]

local process = require("@lune/process")

local deviceNamed = require("../../tools/viewer/lib/Devices")
local Scenes = require("./Scenes")
local ScreenCheck = require("../../tools/viewer/lib/ScreenCheck")
local Visit = require("./Visit")

local SIZES = { "1280x720", "phone", "portrait", "1024x768touch", "tv" }

return function(Stage, args)
	local devices = args:list("device", SIZES)
	local only = args:list("only", {})
	local folder = args:text("out", "out/screens")
	local total = 0
	for _, device in devices do
		local stage = Stage.new(args:stage({ screen = deviceNamed(device) }))
		local visit = Visit.new(stage, stage:player())
		if args.options.colors == "blind" then
			visit:run(function(game)
				game.Settings.set("ColorBlind", true)
			end)
		end
		for _, scene in Scenes do
			if #only > 0 and not table.find(only, scene.Name) then
				continue
			elseif scene.Skip and scene.Skip(visit) then
				continue
			end
			visit:show(scene)
			local path = `{folder}/{scene.Name}-{device}.png`
			stage:still(path, visit.Player:shot({ core = true, samples = 1, quick = true }))
			local problems = ScreenCheck.run(visit.Player.client)
			total += #problems
			for _, problem in problems do
				print(`{scene.Name} {device}: {problem}`)
			end
		end
		stage:draw()
		stage:report()
	end
	print(`{total} problem(s)`)
	if total > 0 then
		process.exit(1)
	end
end
