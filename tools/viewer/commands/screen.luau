--[[
	viewer screen                    what a player sees right after spawning, on a laptop-sized screen
	--device phone,tablet,desktop    one picture per device (scenes/devices.luau); "all" for every one;
	                                 also a size, 1024x768 or 1024x768touch
	--script "0 M"  --at 0.5         press things first, and when to take the picture
	--core                           also draw Roblox's own buttons, to check that nothing hides under them
	Lists what the picture shows to be wrong: things cut off, overlapping, unreadable, under Roblox's buttons or too
	small for a finger.
]]
local roblox = require("@lune/roblox")

local DEVICES = require("../scenes/devices")
local deviceNamed = require("../lib/Devices")
local ScreenCheck = require("../lib/ScreenCheck")
local Stage = require("../lib/Stage")

return function(args: any)
	local names = args:list("device", { "laptop" })
	if names[1] == "all" then
		names = {}
		for n in DEVICES do
			table.insert(names, n)
		end
		table.sort(names)
	end
	for _, name in names do
		local stage = Stage.new(args:stage({ screen = deviceNamed(name) }))
		local player = stage:player()
		if args.options.target then
			local target = stage:model(args.options.target)
			player:stand(
				target.HumanoidRootPart.Position + roblox.Vector3.new(0, 0, args:number("distance", 10)),
				target
			)
		end
		player:script(args:text("script", ""))
		stage:advance(args:number("at", 0.3))
		local suffix = if #names > 1 then "-" .. name else ""
		local path = string.gsub(args:text("out", "out/screen.png"), "%.png$", "") .. suffix .. ".png"
		stage:still(path, player:shot({ core = args.options.core }))
		stage:draw()
		local problems = ScreenCheck.run(player.client)
		print(`{name}: {#problems} problem(s)`)
		for _, problem in problems do
			print("  " .. problem)
		end
		stage:report()
	end
end
