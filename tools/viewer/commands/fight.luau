--[[
	viewer fight [name]    two clients fight a script from scenes/fights.luau, or --a "..." --b "..." of your own
	--ping 120             round trip in milliseconds for both (--pingA, --pingB for each);  --jitter 20;  --loss 5 (percent)
	--lock                 both with shift lock
	--characterA Gotham --characterB Hikaru   who they are, in a game with several characters
	Writes a strip of what each player saw at the same moments, a chart, trace.csv and a readable summary.
]]
local FIGHTS = require("../scenes/fights")
local Cast = require("../lib/Cast")
local deviceNamed = require("../lib/Devices")
local Stage = require("../lib/Stage")
local Trace = require("../lib/Trace")
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local OWN = { distance = 8, length = 3, a = "", b = "" } -- filled in by --a and --b

return function(args: any)
	local name = args.words[1] or (if args.options.a or args.options.b then "own" else "trade")
	local fight = if name == "own" then OWN else FIGHTS[name]
	if not fight then
		error(`no fight called {name}; see scenes/fights.luau`, 0)
	end
	local ping = args:number("ping", 80)
	local stage = Stage.new(args:stage({
		screen = deviceNamed("laptop"),
		jitter = args:number("jitter", 0) / 1000,
		loss = args:number("loss", 0) / 100,
		players = {
			{ name = "A", ping = args:number("pingA", ping) / 1000 },
			{ name = "B", ping = args:number("pingB", ping) / 1000 },
		},
	}))
	local a, b = stage:player("A"), stage:player("B")
	local gap = args:number("distance", fight.distance)
	local cast = Cast.find(stage)
	if cast then
		local feet = cast:feet(cast:become(a, args:text("characterA", fight.characterA)))
		local across = feet * CFrame.new(0, 0, -gap) * CFrame.Angles(0, math.pi, 0)
		cast:become(b, args:text("characterB", fight.characterB), across)
		stage:advance(0.3)
	else
		local middle = Vector3.new(0, 3, 20)
		a:stand(middle + Vector3.new(0, 0, gap / 2), middle)
		b:stand(middle - Vector3.new(0, 0, gap / 2), middle)
		-- The training menu would cover a third of each picture.
		a:script("0 M")
		b:script("0 M")
		stage:advance(0.4)
	end
	local ma, mb = a.client.serverPlayer.Character, b.client.serverPlayer.Character
	a:follow(mb)
	b:follow(ma)
	stage:advance(0.05)
	a.client.core.shiftLock, b.client.core.shiftLock = args.options.lock == true, args.options.lock == true
	local trace = Trace.start(stage, { A = ma, B = mb })
	a:script(args:text("a", fight.a))
	b:script(args:text("b", fight.b))
	local times = args:times(fight.length, 10)
	local seenA, seenB =
		a:strip(times, { samples = 1, quick = args.options.quick, label = "A sees" }),
		b:strip(times, { samples = 1, quick = args.options.quick, label = "B sees" })
	stage:advance(math.max(times[#times], args:number("length", fight.length)) + 0.05)
	trace:stop()
	local cells = {}
	for i = 1, #times do
		table.insert(cells, seenA[i])
		table.insert(cells, seenB[i])
	end
	local base = string.gsub(args:text("out", `out/fight-{name}.png`), "%.png$", "")
	stage:sheet(base .. ".png", cells, {
		columns = args:number("columns", 4),
		cellWidth = args:number("width", 480),
		title = `{name}   ping {ping} ms   {fight.about or ""}`,
	})
	stage:still(base .. "-chart.png", { frame = trace:chart("A", "B") })
	stage:draw()
	trace:write(base .. "-trace.csv")
	local summary = trace:summary()
	fs.writeFile(base .. "-summary.txt", summary)
	print("wrote " .. base .. "-summary.txt\n")
	print(summary)
	stage:report()
end
