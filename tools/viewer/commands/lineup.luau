--[[
	viewer lineup        every character beside the others: from the front, from behind (which is what one sees of oneself all
	evening), and small and black from as far away as in docs/v3/ART.md, section 6. Says how many parts each of them is drawn with.
	--pose Sprint --at 0.2   another pose than Idle
	--only Gotham,Magnus     some of them
]]
local roblox = require("@lune/roblox")

local Export = require("../lib/Export")
local Instances = require("../lib/Instances")
local Posing = require("../lib/Posing")
local Stage = require("../lib/Stage")

local Vector3, CFrame, Color3 = roblox.Vector3, roblox.CFrame, roblox.Color3
local APART = 200 -- studs between two of them, so that nobody throws a shadow on somebody else
local HEIGHT = 1000 -- over the map
local FAR = 60

local CAMERAS = {
	front = { From = Vector3.new(-3.4, 1, -9.2), To = Vector3.new(0, -0.1, 0), Fov = 42 },
	back = { From = Vector3.new(2.2, 2.6, 9.6), To = Vector3.new(0, -0.1, 0), Fov = 42 },
	far = { From = Vector3.new(-12, 5, -FAR), To = Vector3.new(0, 0, 0), Fov = 9 },
}

local function drawn(model: any): { any }
	local parts = {}
	for _, part in model:GetDescendants() do
		if Instances.isA(part, "BasePart") and part.Transparency < 1 then
			table.insert(parts, part)
		end
	end
	return parts
end

return function(args: any)
	local stage = Stage.new(args:stage())
	local player = stage:player()
	local characters = stage:module("server", "Shared.Characters")
	local costumes = stage:module(player, "Costumes")
	local ids = args:list("only", {})
	if #ids == 0 then
		for _, name in stage:children("ReplicatedStorage.Shared.Characters") do
			if characters.has(name) and characters.get(name).Order then
				table.insert(ids, name)
			end
		end
		table.sort(ids, function(a, b)
			return characters.get(a).Order < characters.get(b).Order
		end)
	end
	local cells = {}
	local rows = { front = {}, back = {}, far = {} }
	for i, id in ids do
		local model
		player.client.scheduler:spawn(function()
			model = costumes.mannequin(id)
		end)
		model:PivotTo(CFrame.new(APART * i, HEIGHT, 0))
		model.Parent = player.client:service("Workspace")
		local pose = args:text("pose", "Idle")
		local posing = Posing.find(stage, player, id)
		posing.hold(model, if posing.clips[`{id}/{pose}`] then `{id}/{pose}` else pose, args:number("at", 0))
		local parts = drawn(model)
		print(`{id}: {#parts} parts`)
		local function picture(view: string, label: string)
			local camera = CAMERAS[view]
			local middle = model.HumanoidRootPart.CFrame
			table.insert(rows[view], {
				label = label,
				frame = Export.frame(stage.renderer, player.client, {
					camera = { cf = CFrame.lookAt(middle * camera.From, middle * camera.To), fov = camera.Fov },
					only = { model },
					gui = false,
					width = 300,
					height = 340,
				}),
			})
		end
		picture("front", id)
		picture("back", `{#parts} parts`)
		for _, part in parts do
			part.Color, part.Material = Color3.new(), roblox.Enum.Material.SmoothPlastic
		end
		picture("far", `{FAR} studs`)
	end
	for _, view in { "front", "back", "far" } do
		table.move(rows[view], 1, #rows[view], #cells + 1, cells)
	end
	stage:sheet(args:text("out", "out/lineup.png"), cells, {
		columns = #ids,
		cellWidth = args:number("width", 260),
		title = "Everybody",
	})
	stage:draw()
	stage:report()
end
