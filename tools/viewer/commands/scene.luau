--[[
	viewer scene Gotham.Finisher    every shot of a cutscene: its first, middle and last picture
	--as Victim                     through whose eyes: Caster (default), Victim or Watcher
	--victims 5                     how many people it happens to;  --against Witty   who they are
	--shots "The lid,Ring light"    only these;  --frames 12   more pictures of each
	--fps 10                        the scene as a moving picture: so many pictures a second, in sheets of four seconds
	--short                         the short version;  --direct   only the clients' half, without the server's
	Shared scenes are called Shared.<name>.
]]
local roblox = require("@lune/roblox")

local Cast = require("../lib/Cast")
local deviceNamed = require("../lib/Devices")
local Stage = require("../lib/Stage")

local CFrame = roblox.CFrame

local EDGE_SECONDS = 0.03 -- the first and last picture are this far inside the shot
local CIRCLE_STUDS = 16
local STRIP_COLUMNS, STRIP_ROWS, STRIP_WIDTH = 6, 7, 320
local STRIP_LATE = 0.01 -- just inside the shot, not on its first tick

-- { name, from, to } of every shot, in seconds from the start of the scene.
local function timeline(scene: any, short: boolean): { any }
	local list, at = {}, 0
	local function add(shot: any, seconds: number)
		table.insert(list, { name = shot.Name, from = at, to = at + seconds })
		at += seconds
	end
	if short then
		for _, entry in scene.Short do
			add(scene.Shots[entry.Shot], entry.Seconds)
		end
	else
		for _, shot in scene.Shots do
			add(shot, shot.Seconds)
		end
	end
	return list
end

-- The whole scene (or the wanted shots) at an even rate, small, because what counts here is the rhythm.
local function filmStrip(stage: any, player: any, args: any, shots: { any }, passed: number)
	local wanted = args:list("shots")
	local rate, columns = args:number("fps", 10), args:number("columns", STRIP_COLUMNS)
	local width = args:number("width", STRIP_WIDTH)
	local screen = player.client.screen
	local height = math.round(width * screen.height / screen.width)
	local sheets, last, t = { {} }, 0, 0
	local index = 1
	while shots[index] do
		local shot = shots[index]
		if t >= shot.to then
			index += 1
			continue
		end
		if not wanted or table.find(wanted, shot.name) then
			if #sheets[#sheets] == columns * STRIP_ROWS then
				table.insert(sheets, {})
			end
			last = math.max(0, t + STRIP_LATE - passed)
			local label = string.format("%.1f  %d %s", t, index, shot.name)
			local strip = player:strip({ last }, {
				view = "player",
				gui = "world", -- the letterbox and the words belong to a screen of full size
				samples = 1,
				quick = args.options.quick,
				width = width,
				height = height,
				label = label,
			})
			table.insert(sheets[#sheets], { Strip = strip, Label = label })
		end
		t += 1 / rate
	end
	stage:advance(last + 0.05)
	local base = string.gsub(args:text("out", `out/strip-{args.words[1]}.png`), "%.png$", "")
	for i, sheet in sheets do
		local cells = {}
		for k, one in sheet do
			cells[k] = one.Strip[1]
			cells[k].label = one.Label
		end
		stage:sheet(`{base}-{i}.png`, cells, { columns = columns, cellWidth = width })
	end
	stage:draw()
	stage:report()
end

return function(args: any)
	local owner, name = string.match(args.words[1] or "", "^(%w+)%.(%w+)$")
	if not owner then
		error("which scene? e.g. viewer scene Gotham.Domain", 0)
	end
	local viewer = args:text("as", "Caster")
	if not table.find({ "Caster", "Victim", "Watcher" }, viewer) then
		error("--as is Caster, Victim or Watcher", 0)
	end
	local stage = Stage.new(args:stage({ ping = 0, screen = deviceNamed(args:text("device", "laptop")) }))
	local cast = Cast.find(stage)
		or error("this game has no Fighters module; scenes work from v3 on (use viewer move)", 0)
	local player = stage:player()
	local data = stage:module(player, if owner == "Shared" then "SharedScenes" else `{owner}.Scenes`)
	local scene = data and data[name] or error(`no scene {owner}.{name}`, 0)

	local character = args:text("character", if owner == "Shared" then "Gotham" else owner)
	local against = args:text("against", character)
	local victims = args:number("victims", 1)
	local own = cast:become(player, if viewer == "Victim" then against else character)
	local feet = cast:feet(own)
	local people = {}
	if viewer == "Caster" then
		people[1] = own
	else
		-- The caster stands where the first victim looks; a watcher sees them both from the side.
		local middle = if viewer == "Victim"
			then feet * CFrame.new(0, 0, -CIRCLE_STUDS) * CFrame.Angles(0, math.pi, 0)
			else feet * CFrame.new(CIRCLE_STUDS / 2, 0, -CIRCLE_STUDS * 1.5) * CFrame.Angles(0, math.pi / 2, 0)
		people[1] = cast:spawn({ Character = character, Name = "Caster", At = middle })
		feet = middle
	end
	for i = 1, victims do
		if i == 1 and viewer == "Victim" then
			table.insert(people, own)
		else
			table.insert(
				people,
				cast:spawn({ Character = against, Name = `Victim {i}`, At = Cast.mark(feet, i, victims, CIRCLE_STUDS) })
			)
		end
	end
	stage:advance(args:number("lead", 0.5))

	local short = args.options.short == true
	local wanted = args:list("shots")
	local frames = args:number("frames", 3)
	local began = cast:play(player, {
		Owner = owner,
		Name = name,
		Fighters = people,
		Viewer = viewer,
		Short = short,
		direct = args.options.direct == true or short,
	})
	local passed = stage:now() - began
	if args.options.fps then
		filmStrip(stage, player, args, timeline(scene, short), passed)
		return
	end
	local cells = {}
	local last = 0
	for index, shot in timeline(scene, short) do
		if wanted and not table.find(wanted, shot.name) then
			continue
		end
		local times = {}
		local from, to = shot.from + EDGE_SECONDS, shot.to - EDGE_SECONDS
		for i = 0, frames - 1 do
			times[i + 1] = math.max(0, from + (to - from) * i / math.max(1, frames - 1) - passed)
		end
		last = math.max(last, times[frames])
		table.insert(
			cells,
			player:strip(times, { view = "player", quick = args.options.quick, label = `{index} {shot.name}` })
		)
	end
	if #cells == 0 then
		error("none of those shots is in this scene", 0)
	end
	stage:advance(last + 0.05)
	local all = {}
	for _, row in cells do
		table.move(row, 1, #row, #all + 1, all)
	end
	stage:sheet(args:text("out", `out/scene-{owner}-{name}.png`), all, {
		columns = args:number("columns", if frames <= 6 then frames else 4),
		cellWidth = args:number("width", 560),
		title = `{owner}.{name}   seen by the {string.lower(viewer)}{if short then ", short version" else ""}`,
	})
	stage:draw()
	stage:report()
end
