--[[
	viewer smoke   two players mash every key and every script error is listed. How: lib/Smoke.luau
	--seconds 60  --players 3  --characters Gotham,Magnus  --seed 7  --ping 150  --jitter 40  --loss 5  --fps 20  --bay (the first one practises)  --empty (without the town)
]]
local process = require("@lune/process")

local Smoke = require("../lib/Smoke")

return function(args: any)
	local began = os.clock()
	local seconds = args:number("seconds", 60)
	local errors, world, met = Smoke.run({
		project = args:text("project"),
		seconds = seconds,
		seed = args:number("seed", 1),
		players = args:number("players", 2),
		ping = args:number("ping", 80) / 1000,
		jitter = args:number("jitter", 0) / 1000,
		loss = args:number("loss", 0) / 100,
		characters = string.split(args:text("characters") or "Gotham", ","),
		bay = args.options.bay ~= nil,
		fps = args:number("fps", 60),
		empty = args.options.empty ~= nil,
	})
	local seen, unique = {}, 0
	for _, e in errors do
		local key = string.match(e, "%] ([^\n]+)") or e
		if not seen[key] then
			seen[key] = true
			unique += 1
			print(e)
		end
	end
	print(
		string.format(
			"%d errors (%d different) in %d game seconds, %.1f s of computing",
			#errors,
			unique,
			seconds,
			os.clock() - began
		)
	)
	print(`{met.Knockouts} knockouts, {met.Domains} domains; somebody was in a scene {met.Scenes} times`)
	if args.options.bay then
		print(`{met.BayDomains} of them opened in the practice bay, {met.BayReturns} ended there, still awakened`)
	end
	if #world.unmodelledList > 0 then
		print("used but not modelled: " .. table.concat(world.unmodelledList, "; "))
	end
	if #errors > 0 then
		process.exit(1)
	end
end
