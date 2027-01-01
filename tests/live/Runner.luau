--[[
	Runner: one player's own body, alone on their machine, for tests that need thousands of runs at walls and edges.
	The real Control code, Mover and the stand-in for the physics run as in Stage; the server, the interface and the effects
	stand still, which makes it some fifty times as fast. What the server would say to a run it therefore doesn't tell.
]]

local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")
local Humanoids = require("../../tools/viewer/lib/Humanoids")
local Instances = require("../../tools/viewer/lib/Instances")
local Parts = require("../../tools/viewer/lib/Parts")
local Stage = require("../../tools/viewer/lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local DATA = Instances.Fields.data
local FEET = 3 -- the middle of a standing body is this high
local AIR = roblox.Enum.Material.Air
local NEAR = 70 -- studs around the start of a run in which there are walls at all

local Runner = {}
Runner.__index = Runner

-- options: what Stage takes, for one player called Ann. box: with the corners of a real body (tools/viewer/lib/BodyBox).
function Runner.new(options: { [string]: any }): any
	options.players = { { name = "Ann", ping = options.ping } }
	local stage = Stage.new(options)
	stage:advance(1)
	local ann = stage:player("Ann")
	Cast.find(stage):become(ann, "Gotham", CFrame.new(0, 0, 0))
	stage:advance(0.5)
	local self = setmetatable({
		stage = stage,
		player = ann,
		client = ann.client,
		blocks = {},
		fps = 60,
		motion = stage:module(ann, "Control.Motion"),
		movement = stage:module(ann, "Control.Movement"),
		own = stage:module(ann, "Control.Own"),
		paths = stage:module(ann, "Shared.Core.Paths"),
	}, Runner)
	for _, step in ann.client.renderSteps do
		if step.name == "Control" then
			self.control = step.fn
		end
	end
	stage:module(ann, "View.Camera").look = function()
		return self.look
	end
	self.look = -Vector3.zAxis
	self.root = ann:root()
	self.big = ann.client.space.big
	self:strip()
	self:alone()
	self.humanoid = ann:humanoid()
	self.humanoid[DATA].box = options.box
	return self
end

-- Something solid, only on the player's machine.
function Runner:block(size: any, at: any): any
	local part = self.client.globals.Instance.new("Part")
	part.Anchored = true
	part.Size = size
	part.CFrame = at
	part.Parent = self.client:service("Workspace")
	table.insert(self.blocks, part)
	return part
end

function Runner:clear()
	for _, part in self.blocks do
		part:Destroy()
	end
	self.blocks = {}
end

function Runner:feet(): any
	return self.root.CFrame.Position - Vector3.new(0, FEET, 0)
end

function Runner:hasFloor(): boolean
	return self.humanoid.FloorMaterial ~= AIR
end

-- Nobody looks: without the others, and without arms, legs and costume, every step and every ray is much cheaper.
function Runner:strip()
	for _, model in self.root.Parent.Parent:GetChildren() do
		if model ~= self.root.Parent then
			model:Destroy()
		end
	end
	for _, part in self.root.Parent:GetDescendants() do
		if part:IsA("BasePart") and part ~= self.root then
			part:Destroy()
		end
	end
end

-- What else moves in town stands still from now on.
function Runner:alone()
	local space = self.client.space
	for part in table.clone(space.moving) do
		if part ~= self.root then
			Parts.leaveOut(space, part)
		end
	end
end

-- The game as it is, server and all, for so long: something is broken, or built.
function Runner:advance(seconds: number)
	self.client.space.big = self.big
	-- What the others missed while they stood still isn't made up for.
	local world = self.stage.world
	world.serverNext = world.time
	self.client.schedule.nextAt = world.time
	self.stage:advance(seconds)
	self:alone()
end

-- For looking at places all over the map instead of running at one.
function Runner:everywhere()
	self.client.space.big = self.big
end

-- What Vault.find wants to know of a body, as if it stood here.
function Runner:bodyAt(feet: any): any
	local body = self.own.Body
	return {
		Model = body.Model,
		Humanoid = body.Humanoid,
		Root = { Position = feet + Vector3.new(0, FEET, 0), Size = self.root.Size },
	}
end

-- Large parts are looked at by every ray, wherever they are: leave only those one can get to.
function Runner:around(at: any)
	local near = {}
	for part in self.big do
		local reach = part.Size.Magnitude / 2 + NEAR
		if (part.CFrame.Position - at).Magnitude < reach then
			near[part] = true
		end
	end
	self.client.space.big = near
end

function Runner:frame()
	local client, dt = self.client, 1 / self.fps
	self.stage.world.time += dt
	self.player:frame()
	local inputs = client.pendingInput or {}
	client.pendingInput = {}
	for _, input in inputs do
		input()
	end
	client.scheduler:spawn(self.control, dt)
	client.scheduler:flush()
	self.motion.step(dt, self.movement.walking())
	Humanoids.step(client, dt, function(root)
		return root == self.root
	end)
	client.scheduler:step()
	client.scheduler:flush()
end

-- Stands still here, looking that way, as if just come.
function Runner:start(feet: any, look: any)
	for key in table.clone(self.client.keys) do
		self.client:input(key, false)
	end
	self.player.plans = {}
	self.motion.stop()
	self.movement.become(self.own.Body)
	self.own.Dash, self.own.Cast, self.own.AirDashes = nil, nil, 0
	table.clear(self.own.Cooldowns.readyAt)
	self:around(feet)
	local at = feet + Vector3.new(0, FEET, 0)
	Parts.move(self.root, CFrame.lookAt(at, at + look))
	Parts.assembly(self.root).velocity = Vector3.zero
	self.humanoid[DATA].grounded = false
	self.look = look
	for _ = 1, 4 do
		self:frame()
	end
end

function Runner:script(text: string)
	self.player:script(text)
end

-- Thrown as a heavy blow does it.
function Runner:launch(direction: any, distance: number, height: number)
	local gravity = self.client:service("Workspace").Gravity
	self.motion.carry(self.paths.throw({ Distance = distance, Height = height }, gravity), direction)
end

return Runner
