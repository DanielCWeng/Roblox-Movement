--!strict
-- Bodies: every fighter this client can see. Finds models by the attribute FighterId.

local Players = game:GetService("Players")

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("./ClientTypes")
local Clocks = require("./Control/Clocks")
local Events = require("./Events")
local OwnMail = require("./Control/OwnMail")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Body = ClientTypes.Body

local Bodies = {}

local byId: { [number]: Body } = {}
local lastFigure = 0

local function add(model: Model)
	local root = model:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	local humanoid = model:WaitForChild("Humanoid", 10) :: Humanoid?
	local id = model:GetAttribute("FighterId") :: number?
	if not (root and humanoid and id and model.Parent) then
		return
	end
	local player = Players:GetPlayerByUserId((model:GetAttribute("UserId") or 0) :: number)
	local body: Body = {
		Id = id,
		Model = model,
		Root = root,
		Humanoid = humanoid,
		Character = Characters.get(model:GetAttribute("Character") :: string),
		Player = player,
		IsLocal = player == Players.LocalPlayer,
		Costume = {},
		Maid = Trove.new() :: any,
	}
	byId[id] = body
	Events.BodyAdded:Fire(body)
	if body.IsLocal then
		Events.LocalBodyChanged:Fire(body)
		OwnMail.become(id)
	end
end

local function remove(model: Instance)
	for id, body in byId do
		if body.Model == model then
			byId[id] = nil
			if body.IsLocal then
				OwnMail.become(nil)
				Events.LocalBodyChanged:Fire(nil)
			end
			Events.BodyRemoved:Fire(body)
			body.Maid:Clean()
		end
	end
end

-- Called once, by BodiesSystem.
function Bodies.watch(folder: Instance)
	folder.ChildAdded:Connect(add :: any)
	folder.ChildRemoved:Connect(remove)
	for _, model in folder:GetChildren() do
		task.spawn(add :: any, model)
	end
end

function Bodies.get(id: number): Body?
	return byId[id]
end

-- Whose figure is this? nil for mannequins and doubles, and for a moment after somebody has joined.
function Bodies.of(model: Model): Body?
	for _, body in byId do
		if body.Model == model then
			return body
		end
	end
	return nil
end

function Bodies.mine(): Body?
	for _, body in byId do
		if body.IsLocal then
			return body
		end
	end
	return nil
end

function Bodies.all(): { [number]: Body }
	return byId
end

-- Both in town, or in the same duel or domain.
function Bodies.together(a: Body, b: Body): boolean
	return a.Model:GetAttribute("Arena") == b.Model:GetAttribute("Arena")
end

-- A copy that only this client sees and nobody simulates: for scenes, pictures and the character select.
-- Costume pieces are found again by the name of their instance.
function Bodies.double(body: Body, parent: Instance, maid: ClientTypes.Maid): Body
	local model = body.Model:Clone()
	maid:Add(model)
	local double = table.clone(body)
	double.Model = model
	double.Root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	double.Humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	double.Maid = maid
	double.Costume = {}
	for name, piece in body.Costume do
		double.Costume[name] = model:FindFirstChild(piece.Name, true) :: Instance
	end
	for _, item in model:GetDescendants() do
		if item:IsA("LuaSourceContainer") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.CanCollide = false
			item.CanQuery = false
			item.CanTouch = false
		end
	end
	double.Root.Anchored = true
	double.Humanoid.EvaluateStateMachine = false
	model.Parent = parent
	return double
end

-- A figure that is no fighter: move list, character select. It has its own time and poses like everybody; ids below zero.
function Bodies.figure(model: Model, character: string, maid: ClientTypes.Maid): Body
	lastFigure -= 1
	local body: Body = {
		Id = lastFigure,
		Model = model,
		Root = model:WaitForChild("HumanoidRootPart") :: BasePart,
		Humanoid = model:WaitForChild("Humanoid") :: Humanoid,
		Character = Characters.get(character),
		Player = nil,
		IsLocal = false,
		Costume = {},
		Maid = maid,
	}
	byId[body.Id] = body
	maid:Add(function()
		byId[body.Id] = nil
		Clocks.forget(body.Id)
	end)
	return body
end

-- The body's own time in seconds: stands still in hitstop, slow in slow motion. Poses and effects follow this.
function Bodies.time(body: Body): number
	return Clocks.time(body.Id)
end

return Bodies
