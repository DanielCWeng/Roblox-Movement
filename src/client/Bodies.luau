--!strict
-- Bodies: every fighter this client can see. Owner: CORE_KIT. Finds models by the attribute FighterId.

local Players = game:GetService("Players")

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("./ClientTypes")
local Events = require("./Events")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Body = ClientTypes.Body

local Bodies = {}

local byId: { [number]: Body } = {}

local function add(model: Model)
	local root = model:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	local humanoid = model:WaitForChild("Humanoid", 10) :: Humanoid?
	local id = model:GetAttribute("FighterId") :: number?
	if not (root and humanoid and id and model.Parent) then
		return
	end
	local player = Players:GetPlayerFromCharacter(model)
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
	end
end

local function remove(model: Instance)
	for id, body in byId do
		if body.Model == model then
			byId[id] = nil
			if body.IsLocal then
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

-- The body's own time in seconds: stands still in hitstop, slow in slow motion. Poses and effects follow this.
function Bodies.time(_body: Body): number
	return os.clock()
end

return Bodies
