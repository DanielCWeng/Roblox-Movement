--[[
	viewer model <name>   a model from several angles.
	<name> is something in Workspace (TrainingDummy, Arena.Rook ...), "Player" for a joining player's character, or an
	entry in scenes/models.luau, or a character's id (the game's own Costumes.mannequin).
	--faces shows the head of a character with every expression there is.
	--call Module.function --args "1, Color3.new(1, 0, 0)" shows whatever a function builds.
]]
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Export = require("../lib/Export")
local Instances = require("../lib/Instances")
local Parts = require("../lib/Parts")
local MODELS = require("../scenes/models")
local Stage = require("../lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local FOV = 30
local FILL = 0.92 -- how much of the picture the model may take

-- name -> turn around the model, height of the camera (degrees)
local ANGLES: { [string]: { number } } = {
	front = { 0, 6 },
	["three-quarter"] = { 35, 14 },
	side = { 90, 6 },
	back = { 180, 6 },
	["back-quarter"] = { 215, 14 },
	top = { 0, 80 },
	low = { 25, -20 },
}

local function build(stage: any, machine: any, call: string, args: string): any
	local moduleName, functionName = string.match(call, "^(.+)[%.:]([%w_]+)$")
	local module = stage:module(stage:player(), moduleName) or stage:module("server", moduleName)
	if not module or type(module[functionName]) ~= "function" then
		error(`no function {call}`, 0)
	end
	local environment = table.clone(machine.globals)
	local values = table.pack(luau.load("return " .. args, { environment = environment, injectGlobals = false })())
	local made
	machine.scheduler:spawn(function()
		made = module[functionName](table.unpack(values, 1, values.n))
	end)
	if not Instances.isInstance(made) then
		error(`{call} did not return an instance`, 0)
	end
	return made
end

local function find(stage: any, name: string): any
	local node = stage:player().client:service("Workspace")
	local whole = node:FindFirstChild(name, true)
	if whole then
		return whole
	end
	for piece in string.gmatch(name, "[^%.]+") do
		node = node and node:FindFirstChild(piece)
	end
	return node
end

-- A dressed character, once the game has costumes.
local function mannequin(stage: any, name: string): any
	local costumes = stage:module(stage:player(), "Costumes")
	local made
	if costumes and costumes.mannequin and stage:module("server", "Shared.Characters." .. name) then
		stage:player().client.scheduler:spawn(function()
			made = costumes.mannequin(name)
		end)
	end
	return if made and made:FindFirstChildWhichIsA("BasePart", true) then made else nil
end

-- The box around a model along the world's axes: a chess piece's own axes follow its first cylinder.
local function box(item: any): (any, any)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	local function take(d: any)
		if Instances.isA(d, "BasePart") and d.Transparency < 1 then
			local b = Parts.bounds(d)
			lo, hi = lo:Min(Vector3.new(b[1], b[2], b[3])), hi:Max(Vector3.new(b[4], b[5], b[6]))
		end
	end
	take(item)
	for _, d in item:GetDescendants() do
		take(d)
	end
	return (lo + hi) / 2, hi - lo
end

-- The camera's rotation; yaw 0 looks at the model's front (its -Z side).
local function lookFrom(facing: any, yaw: number, pitch: number): any
	local a, b = math.rad(pitch), math.rad(yaw)
	local out = facing * Vector3.new(-math.sin(b) * math.cos(a), math.sin(a), -math.cos(b) * math.cos(a))
	return CFrame.lookAt(Vector3.zero, -out, if math.abs(pitch) > 75 then facing * -Vector3.zAxis else Vector3.yAxis)
end

local function distanceToFit(rotation: any, size: any): number
	local slope = math.tan(math.rad(FOV / 2)) * FILL
	local distance = 0
	for corner = 0, 7 do
		local at = Vector3.new(corner % 2 - 0.5, corner // 2 % 2 - 0.5, corner // 4 - 0.5) * size
		local p = rotation:PointToObjectSpace(at)
		distance = math.max(distance, math.max(math.abs(p.X), math.abs(p.Y)) / slope + p.Z)
	end
	return distance
end

-- One big picture of the head for every expression.
local function faces(args: any, stage: any, machine: any, item: any, name: string)
	local face = stage:module(stage:player(), "Model.Face")
	local head = item:FindFirstChild("Head")
	local side = args:number("size", 300)
	local names = table.clone(face.Names)
	table.sort(names)
	local cells = {}
	for _, expression in names do
		machine.scheduler:spawn(function()
			face.show(item, expression)
		end)
		for _, place in item:GetDescendants() do -- nothing moves a mannequin's welds
			if Instances.isA(place, "JointInstance") and place.Part0 == head and place.Part1 then
				place.Part1.CFrame = head.CFrame * place.C0 * place.C1:Inverse()
			end
		end
		local at = head.CFrame * CFrame.Angles(0, math.rad(args:number("yaw", 18)), 0) * CFrame.new(0, 0.1, -4.4)
		local frame = Export.frame(stage.renderer, machine, {
			camera = { cf = CFrame.lookAt(at.Position, head.Position), fov = FOV },
			only = { item },
			gui = false,
			width = side,
			height = side,
			samples = 3,
		})
		table.insert(cells, { frame = frame, label = expression })
	end
	stage:sheet(args:text("out", `out/faces-{name}.png`), cells, {
		columns = args:number("columns", 4),
		cellWidth = side,
		title = `{name}, every expression`,
	})
	stage:draw()
	stage:report()
end

return function(args: any)
	local name = args.words[1] or error("which model? e.g. viewer model TrainingDummy", 0)
	local stage = Stage.new(args:stage())
	local machine = stage:player().client
	local recipe = if args.options.call
		then { call = args.options.call, args = args:text("args", "") }
		else MODELS[name]
	local item
	if name == "Player" then
		item = stage:player():character()
	elseif recipe then
		item = build(stage, machine, recipe.call, recipe.args)
	else
		-- A character comes first: there are pigeons on the map as well.
		item = mannequin(stage, name)
			or find(stage, name)
			or error(`no model called {name} in Workspace, scenes/models.luau or the characters`, 0)
	end
	if args.options.faces then
		return faces(args, stage, machine, item, name)
	end
	local center, size = box(item)
	-- Characters are looked at from their own front; everything else from the world's -Z side.
	local root = item:FindFirstChild("HumanoidRootPart")
	local facing = if root then root.CFrame.Rotation else CFrame.identity
	local turn = args:number("turn", nil)
	local views = {}
	if turn then
		for i = 0, turn - 1 do
			table.insert(views, { label = `{math.round(i * 360 / turn)} degrees`, yaw = i * 360 / turn, pitch = 10 })
		end
	else
		for _, v in args:list("views", { "front", "three-quarter", "side", "back", "top", "low" }) do
			local angle = ANGLES[v] or error(`unknown angle "{v}"`, 0)
			table.insert(views, { label = v, yaw = angle[1], pitch = angle[2] })
		end
	end
	local side = args:number("size", 512)
	-- One distance for every view, so that sizes compare: the nearest one from which no view cuts anything off.
	local distance = 0
	for _, v in views do
		v.rotation = lookFrom(facing, v.yaw, v.pitch)
		distance = math.max(distance, distanceToFit(v.rotation, size))
	end
	distance *= args:number("fit", 1)
	local cells = {}
	for _, v in views do
		local cf = CFrame.new(center) * v.rotation * CFrame.new(0, 0, distance)
		local frame = Export.frame(
			stage.renderer,
			machine,
			{ camera = { cf = cf, fov = FOV }, only = { item }, gui = false, width = side, height = side, samples = 3 }
		)
		table.insert(cells, { frame = frame, label = v.label })
	end
	local path = args:text("out", `out/model-{name}.png`)
	stage:sheet(path, cells, {
		columns = args:number("columns", 3),
		cellWidth = side,
		title = string.format("%s   %.1f x %.1f x %.1f studs", name, size.X, size.Y, size.Z),
	})
	stage:draw()
	stage:report()
end
