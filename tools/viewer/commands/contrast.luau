--[[
	viewer contrast [surface ...]   every character in front of every floor and wall (scenes/surfaces.luau), from the player's
	camera, each picture with and without them; lib/contrast.py says how far their colours are from what is behind them, for
	all pictures in the folder: of the surfaces that aren't named the older pictures count.
	--out <folder>
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Export = require("../lib/Export")
local Posing = require("../lib/Posing")
local SURFACES = require("../scenes/surfaces")
local Stage = require("../lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local APART = 4.6
local HIP = 3
local BEHIND, OVER, FOV = 12.5, 7.5, 70 -- client/View/Camera
local WIDE, HIGH = 1120, 630
local HERE = debug.info(1, "s"):match('([^"%[%]]*)/[^/]*$') or "tools/viewer/commands"

return function(args: any)
	local options = args:stage()
	options.set = options.set or {}
	table.insert(options.set, "Place.FarDetail.StudsPerSide=100000")
	local stage = Stage.new(options)
	local player = stage:player()
	stage:advance(1.2)
	local characters, costumes = stage:module("server", "Shared.Characters"), stage:module(player, "Costumes")
	local ids = {}
	for _, character in characters.all() do
		table.insert(ids, character.Id)
	end
	local models = {}
	for i, id in ids do
		player.client.scheduler:spawn(function()
			models[i] = costumes.mannequin(id)
		end)
		local posing = Posing.find(stage, player, id)
		posing.hold(models[i], if posing.clips[`{id}/Idle`] then `{id}/Idle` else "Idle", 0)
	end
	local out = args:text("out", "out/contrast")
	fs.writeDir(out)
	local wanted = args.words
	for _, surface in SURFACES do
		local name, x, z, way, distances = table.unpack(surface)
		if #wanted > 0 and not table.find(wanted, name) then
			continue
		end
		local look = Vector3.new(way[1], 0, way[2])
		local aside = look:Cross(Vector3.yAxis)
		for _, far in distances do
			local middle = Vector3.new(x, 0, z)
			local eye =
				CFrame.lookAt(middle - look * (far + BEHIND) + Vector3.new(0, OVER, 0), middle + Vector3.new(0, 3, 0))
			local file = `{string.gsub(name, " ", "_")}_{far}`
			local focus = HIGH / 2 / math.tan(math.rad(FOV) / 2)
			local spots = {}
			for i in ids do
				local at = middle + aside * (i - (#ids + 1) / 2) * APART
				local own = eye:PointToObjectSpace(at + Vector3.new(0, HIP, 0))
				table.insert(spots, `{ids[i]}:{math.round(WIDE / 2 + own.X / -own.Z * focus)}`)
				models[i]:PivotTo(CFrame.lookAlong(at + Vector3.new(0, HIP, 0), -look))
			end
			for _, there in { true, false } do
				for _, model in models do
					model.Parent = if there then player.client:service("Workspace") else nil
				end
				local frame = Export.frame(
					stage.renderer,
					player.client,
					{ camera = { cf = eye, fov = FOV }, gui = false, width = WIDE, height = HIGH }
				)
				stage:still(`{out}/{file}{if there then "" else "_empty"}.png`, { frame = frame })
			end
			fs.writeFile(`{out}/{file}.txt`, table.concat(spots, " "))
		end
		stage:draw() -- all of them at once are too much for the memory
	end
	local result = process.exec("python3", { `{HERE}/../lib/contrast.py`, out })
	print(result.stdout, result.stderr)
end
