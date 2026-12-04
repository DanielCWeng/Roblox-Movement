--[[
	Registry: every live fighter, plus per-tick position history for lag compensation.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicsService = game:GetService("PhysicsService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local LagComp = require(Shared.Core.LagComp)

local Fighter = require(script.Parent.Fighter)

local Registry = {}

local byModel: { [Model]: any } = {}
local list: { any } = {}

local GROUP = "Fighters"
local groupReady = false

local function ensureGroup()
	if groupReady then
		return
	end
	groupReady = true
	pcall(function()
		PhysicsService:RegisterCollisionGroup(GROUP)
	end)
	PhysicsService:CollisionGroupSetCollidable(GROUP, GROUP, Config.Fighter.FightersCollideWithEachOther)
end

local function setGroup(model: Model)
	ensureGroup()
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CollisionGroup = GROUP
		end
	end
	model.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then
			d.CollisionGroup = GROUP
		end
	end)
end

function Registry.add(model: Model, characterId: string, player: Player?): any
	local existing = byModel[model]
	if existing then
		return existing
	end
	local f = Fighter.new(model, characterId, player)
	byModel[model] = f
	table.insert(list, f)
	setGroup(model)
	model.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			Registry.remove(model)
		end
	end)
	return f
end

function Registry.remove(model: Model)
	local f = byModel[model]
	if not f then
		return
	end
	byModel[model] = nil
	local i = table.find(list, f)
	if i then
		table.remove(list, i)
	end
end

function Registry.get(model: Instance?): any?
	if model == nil then
		return nil
	end
	return byModel[model :: Model]
end

-- Find the fighter that owns a part (walks up to the character model).
function Registry.fromPart(part: Instance?): any?
	local node = part
	while node do
		local f = byModel[node :: any]
		if f then
			return f
		end
		node = node.Parent
	end
	return nil
end

function Registry.fromPlayer(player: Player): any?
	local c = player.Character
	return c and byModel[c]
end

function Registry.all(): { any }
	return list
end

-- Record every fighter's position for lag compensation. Called once per server tick.
function Registry.record(now: number)
	for _, f in list do
		if f.root.Parent then
			LagComp.push(f.history, now, f.root.Position)
		end
	end
end

return Registry
