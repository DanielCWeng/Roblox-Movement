--[[
	viewer map [camera ...]   the arena from the named cameras in scenes/cameras.luau (all of them when none is named)
	--from "x,y,z" --to "x,y,z" looks from anywhere;  --clock 18 changes the time of day
]]
local roblox = require("@lune/roblox")

local CAMERAS = require("../scenes/cameras")
local Cast = require("../lib/Cast")
local Export = require("../lib/Export")
local Stage = require("../lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local HOME = { 0, 0, 62 }
local SETTLES = 1.2 -- seconds until light and far detail have followed

local function point(list: any): any
	return Vector3.new(tonumber(list[1]) :: number, tonumber(list[2]) :: number, tonumber(list[3]) :: number)
end

return function(args: any)
	local options = args:stage()
	options.set = options.set or {}
	-- These cameras are nobody's eyes: what is small and far from the player is drawn all the same.
	table.insert(options.set, "Place.FarDetail.StudsPerSide=100000")
	local stage = Stage.new(options)
	local client = stage:player().client
	if args.options.clock then
		client:service("Lighting").ClockTime = args:number("clock")
	end
	local wanted = {}
	if args.options.from then
		table.insert(wanted, {
			name = "custom",
			from = args:list("from"),
			to = args:list("to", { "0", "0", "0" }),
			fov = args:number("fov", 70),
		})
	end
	local all = #args.words == 0 and #wanted == 0
	for _, c in CAMERAS do
		if all or table.find(args.words, c.name) then
			table.insert(wanted, c)
		end
	end
	if #wanted == 0 then
		error("no such camera; see scenes/cameras.luau", 0)
	end
	-- Some places only look right while the player is there. Afterwards they go back to where most cameras expect them.
	local cast, away = Cast.find(stage), false
	local function stand(at: any?)
		if cast and (at or away) then
			local feet = point(at or HOME)
			cast:become(stage:player(), nil, CFrame.new(feet))
			stage:advance(SETTLES)
			away = at ~= nil
		end
	end
	local width = args:number("width", 1280)
	-- A few cameras get a picture each, unless one file is named for all of them.
	local each = #wanted == 1 or (#wanted <= 3 and args.options.out == nil)
	local cells = {}
	for _, c in wanted do
		stand(c.stand)
		local cf = CFrame.lookAt(point(c.from), point(c.to))
		local frame = Export.frame(stage.renderer, client, {
			camera = { cf = cf, fov = c.fov or 70 },
			gui = if args.options.gui then "world" else false,
			width = width,
			height = math.round(width * 9 / 16),
		})
		table.insert(cells, { frame = frame, label = c.name })
		if each then
			stage:still(args:text("out", `out/map-{c.name}.png`), cells[#cells])
		end
	end
	if not each then
		stage:sheet(
			args:text("out", "out/map.png"),
			cells,
			{ columns = args:number("columns", 3), cellWidth = args:number("cell", 640), title = "Arena" }
		)
	end
	stage:draw()
	stage:report()
end
