--[[
	viewer move <name>          a move or cutscene from scenes/moves.luau, as frame strips from one or more cameras
	viewer move "0 One, 0.5 Q+D"   or any timed key presses
	--character Witty --against Magnus   who does it to whom, in a game with several characters;  --meter   Eval bar full
	viewer move Emote --emote Whiteboard    one of the character's own emotes, with its props
	--awake   already awakened, without its cutscene
]]
local roblox = require("@lune/roblox")

local MOVES = require("../scenes/moves")
local Cast = require("../lib/Cast")
local deviceNamed = require("../lib/Devices")
local Stage = require("../lib/Stage")

local Vector3 = roblox.Vector3

local SETTLE_SECONDS = 0.3 -- for a new body to reach every screen and be dressed

return function(args: any)
	local name = args.words[1] or error("which move? e.g. viewer move Rook", 0)
	local recipe = MOVES[name]
		or (args.options.emote and { length = 2.5, target = "none" })
		or (
			if string.match(name, "^%s*[%d%.]+%s")
				then { script = name }
				else error(`no move called {name}; see scenes/moves.luau, or give timed keys`, 0)
		)
	local hitboxes = args.options.hitboxes == true
	local stage = Stage.new(args:stage({
		studio = recipe.studio or hitboxes or args.options.studio,
		ping = args:number("ping", 50) / 1000,
		screen = deviceNamed(args:text("device", "laptop")),
		set = args:list("set", recipe.set),
	}))
	local player = stage:player()
	local distance = args:number("distance", recipe.distance or 8)
	local targetName = args:text("target", recipe.target or "TrainingDummy")
	local target = if targetName ~= "none" then stage:model(targetName) else nil
	local cast = Cast.find(stage)
	if cast then
		local fighter = cast:become(player, args:text("character", recipe.character))
		if not target and targetName ~= "none" then
			local who = args:text("against", recipe.against or fighter.Character.Id)
			target = cast:opponent(cast:feet(fighter), distance, who).Model
		end
		if args.options.meter or recipe.meter then
			cast:fillMeter(fighter)
		end
		if args.options.awake or recipe.awake then
			cast:awaken(fighter)
		end
		stage:advance(SETTLE_SECONDS)
	end
	local function place()
		if target then
			local root = target.HumanoidRootPart
			local side = if cast then root.CFrame.LookVector else Vector3.zAxis
			player:stand(root.Position + side * distance, target)
		end
	end
	place()
	player.client.core.zoom = args:number("zoom", 12.5)
	player:lock(args.options.lock == true)
	if target and args:text("aim", "follow") == "follow" then
		player:follow(target)
	end
	local before = args:text("before", recipe.before)
	if before then
		player:script(before)
	end
	if hitboxes then
		player:script("0 !Dummy:Hitboxes:true" .. (if recipe.studio then "" else ", 0 P"))
	end
	stage:advance(args:number("lead", recipe.lead or 0.5))
	if target and not recipe.lead then
		place()
		stage:advance(0.1)
	end
	if args.options.emote then
		player.client.scheduler:spawn(function()
			stage:module(player, "MovePlayer").emote(stage:module(player, "Client.Bodies").mine(), args.options.emote)
		end)
	else
		player:script(args:text("script", recipe.script))
	end

	local times = args:times(recipe.length or 1.2, recipe.frames or 12)
	local safe = string.gsub(name, "[^%w_%-]+", "_")
	local strips = {}
	local views = args:list("views", { "player", "side" })
	for _, v in views do
		table.insert(strips, {
			view = v,
			cells = player:strip(times, {
				view = v,
				target = target,
				core = args.options.core,
				quick = args.options.quick,
				samples = args:number("samples", if args.options.still then 2 else 1),
			}),
		})
	end
	stage:advance(times[#times] + 0.05)
	for _, s in strips do
		local path = args:text("out", `out/move-{safe}.png`)
		if #views > 1 then
			path = string.gsub(path, "%.png$", "") .. "-" .. s.view .. ".png"
		end
		if args.options.still or #times == 1 then
			stage:still(path, s.cells[1])
		else
			stage:sheet(path, s.cells, {
				columns = args:number("columns", 4),
				cellWidth = args:number("width", 480),
				title = `{name}   ({s.view} view)`,
			})
		end
	end
	stage:draw()
	stage:report()
end
