--!strict
--[[
	BreakSystem: shows what breaks and what bodies do to walls. Owner: MAP.
	When we ourselves fly or dash into something, we don't wait for the server: it gives way on this screen at once, so that
	nothing ever catches a dash. If the server doesn't agree within a second, it stands there again.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local Build = require("../Model/Build")
local Camera = require("../View/Camera")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../Fx/Fx")
local Motion = require("../Control/Motion")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Own = require("../Control/Own")
local Shards = require("./Shards")
local Sounds = require("../Sound/Sounds")

type Known = {
	Model: Model,
	At: CFrame,
	Size: Vector3,
	Strength: number,
	Flimsy: boolean,
	Here: boolean, -- it is in the world, as far as we know
	Solid: { BasePart }?, -- given way ahead of the server: the parts that were solid before
}

local DASH = Config.Place.DashThrough
local THROWN_SPEED = 25 -- a body that flies slower than this is stopped by a crate
local LOOK_AHEAD = 0.07 -- seconds
local ANSWER = 1 -- seconds the server has to agree
local BODY = 1.6

local known: { [string]: Known } = {}

local function giveWay(one: Known)
	local solid: { BasePart } = {}
	for _, part in one.Model:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1
			if part.CanCollide then
				part.CanCollide = false
				table.insert(solid, part)
			end
		end
	end
	one.Solid = solid
end

local function stand(one: Known)
	for _, part in one.Model:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 0
		end
	end
	if one.Solid then
		for _, part in one.Solid do
			part.CanCollide = true
		end
	end
	one.Solid = nil
end

local function added(item: Instance)
	local model = item :: Model
	local at, size = model:GetBoundingBox()
	local old = known[model.Name]
	known[model.Name] = {
		Model = model,
		At = at,
		Size = size,
		Strength = (model:GetAttribute("Strength") :: number?) or 1,
		Flimsy = model:GetAttribute("Flimsy") == true,
		Here = true,
	}
	if old and not old.Here then
		Shards.returned(at.Position)
	end
end

local function removed(item: Instance)
	local one = known[item.Name]
	if one and one.Model == item and one.Solid then
		stand(one)
	end
end

local function broken(message: any)
	for _, id in message.Ids do
		local one = known[id]
		if one then
			one.Here = false
			if not one.Solid then
				Shards.burst(one.Model, message.From, message.Power)
			end
		end
	end
end

local function back(message: any)
	for _, id in message.Ids do
		local one = known[id]
		if one then
			Shards.outline(one.At, one.Size, Config.Place.Breakables.WarnBeforeReturnSeconds)
		end
	end
end

local function wall(message: any)
	local at: CFrame = message.At
	local weight = if message.Power > 1 then "Heavy" else "Medium"
	Sounds.play("Wall", at.Position)
	Camera.shake(weight, at.Position, false)
	Fx.debris(at.Position, 5 * message.Power, 14)
	Fx.squares(at, 4 * message.Power, 12, Build.rgb(Config.Art.Colors.Ivory))
	Fx.ring(at, 5 + 3 * message.Power, 0.2, Build.rgb(Config.Art.Colors.Ivory))
	if at.LookVector.Y < 0.6 then
		-- A crack lies on the floor below: walls keep their paint.
		Fx.crack(at.Position + at.LookVector * 1.5, 2.5 + message.Power)
	end
end

local handlers: { [string]: (any) -> () } = { Break = broken, Return = back, Wall = wall }

local function ahead()
	local body = Bodies.mine()
	if not body then
		return
	end
	local speed = Motion.speed()
	local flat = Vector3.new(speed.X, 0, speed.Z)
	local thrown = Own.isDown() and flat.Magnitude > THROWN_SPEED
	if not thrown and flat.Magnitude < DASH.Speed then
		return
	end
	local at = body.Root.Position + flat * LOOK_AHEAD
	for _, one in known do
		if not one.Here or one.Solid or not (one.Flimsy or (thrown and one.Strength <= 1)) then
			continue
		end
		local own = one.At:PointToObjectSpace(at)
		local half = one.Size / 2
		if (own - own:Max(-half):Min(half)).Magnitude < BODY then
			giveWay(one)
			Shards.burst(one.Model, body.Root.Position - flat.Unit * 2, 1)
			task.delay(ANSWER, function()
				if one.Here and one.Solid then
					stand(one)
				end
			end)
		end
	end
end

return {
	start = function()
		CollectionService:GetInstanceAddedSignal("Breakable"):Connect(added)
		CollectionService:GetInstanceRemovedSignal("Breakable"):Connect(removed)
		for _, item in CollectionService:GetTagged("Breakable") do
			added(item)
		end
		Net.listen("World", function(message: any)
			local handler = handlers[message.Kind]
			if handler then
				handler(message)
			end
		end)
		RunService.PreSimulation:Connect(ahead)
	end,
}
