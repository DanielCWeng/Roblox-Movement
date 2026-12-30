--[[
	viewer smoke   two players mash every key (also the training-dummy commands) and every script error is listed.
	--seconds 60  --players 3  --seed 7  --ping 150  --jitter 40  --loss 5
]]
local process = require("@lune/process")

local Smoke = require("../lib/Smoke")

local REMOTES = {
	{ "Dummy", "SetMode", "DashSpam" },
	{ "Dummy", "SetMode", "Repeat" },
	{ "Dummy", "SetMode", "Projectile" },
	{ "Dummy", "SetMode", "Counter" },
	{ "Dummy", "SetMode", "Block" },
	{ "Dummy", "Reset" },
	{ "Dummy", "FillEval" },
	{ "Dummy", "FillEval" },
	{ "Dummy", "FillEval" },
	{ "Dummy", "EmptyClock" },
	{ "Dummy", "DoubleKO" },
	{ "Dummy", "Hitboxes", true },
	{ "Dummy", "SlowMo", false },
}

return function(args: any)
	local began = os.clock()
	local seconds = args:number("seconds", 60)
	local errors, world = Smoke.run({
		project = args:text("project"),
		seconds = seconds,
		seed = args:number("seed", 1),
		players = args:number("players", 2),
		ping = args:number("ping", 80) / 1000,
		jitter = args:number("jitter", 0) / 1000,
		loss = args:number("loss", 0) / 100,
		studio = true,
		remotes = REMOTES,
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
	if #world.unmodelledList > 0 then
		print("used but not modelled: " .. table.concat(world.unmodelledList, "; "))
	end
	if #errors > 0 then
		process.exit(1)
	end
end
