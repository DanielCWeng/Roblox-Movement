--[[
	Fighters (client): helpers for finding fighter models and the local player's character.
]]

local Players = game:GetService("Players")

local Fighters = {}

local player = Players.LocalPlayer

function Fighters.me(): Model?
	return player.Character
end

function Fighters.isMe(model: Instance?): boolean
	return model ~= nil and model == player.Character
end

function Fighters.root(model: Model?): BasePart?
	if not model then
		return nil
	end
	return model:FindFirstChild("HumanoidRootPart") :: BasePart?
end

function Fighters.head(model: Model?): BasePart?
	if not model then
		return nil
	end
	local part = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
	return if part and part:IsA("BasePart") then part else nil
end

function Fighters.humanoid(model: Model?): Humanoid?
	if not model then
		return nil
	end
	return model:FindFirstChildOfClass("Humanoid")
end

-- Every model in the workspace that the server registered as a fighter.
function Fighters.all(): { Model }
	local out = {}
	for _, child in workspace:GetChildren() do
		if child:IsA("Model") and child:GetAttribute("FighterId") ~= nil then
			table.insert(out, child)
		end
	end
	return out
end

return Fighters
