--!strict
--[[
	FirstPerson: your own arms stay in the picture when you zoom in all the way. Owner: CORE_FEEL.
	Roblox's camera hides the whole body then; here the arms, and what the costume has fastened to them, are shown again.
]]

local ClientTypes = require("../ClientTypes")

type Body = ClientTypes.Body

local ARMS = { "Hand", "LowerArm", "UpperArm" }

local FirstPerson = {}

local shown: { BasePart } = {}
local active = false

local function add(part: Instance)
	if part:IsA("BasePart") then
		table.insert(shown, part)
	end
end

-- The arms and everything that hangs from them by welds.
local function collect(body: Body)
	table.clear(shown)
	for _, side in { "Left", "Right" } do
		for _, name in ARMS do
			local limb = body.Model:FindFirstChild(side .. name)
			if limb and limb:IsA("BasePart") then
				add(limb)
			end
		end
	end
	local limbs = table.clone(shown)
	for _, item in body.Model:GetDescendants() do
		if item:IsA("Weld") and item.Part0 and item.Part1 and table.find(limbs, item.Part0) then
			local piece = item.Part1.Parent
			if piece and piece ~= body.Model and piece:IsA("Model") then
				for _, part in piece:GetDescendants() do
					add(part)
				end
			else
				add(item.Part1)
			end
		end
	end
end

-- Every frame, after Roblox's camera has hidden them.
function FirstPerson.step(body: Body?, distance: number)
	local now = body ~= nil and distance < 1
	if now and not active and body then
		collect(body)
	elseif active and not now then
		-- Costumes hide small parts by themselves again; the rest Roblox shows when the camera moves out.
		table.clear(shown)
	end
	active = now
	for _, part in shown do
		part.LocalTransparencyModifier = 0
	end
end

return FirstPerson
