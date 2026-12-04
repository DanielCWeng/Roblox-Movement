--[[
	FighterWatcher: looping state animations driven by replicated attributes, for every fighter on screen:
	the fighting-stance idle when standing still, the block pose while blocking, and clearing animations
	when a fighter ragdolls.
]]

local RunService = game:GetService("RunService")

local Fighters = require(script.Parent.Fighters)
local AnimPlayer = require(script.Parent.Animation.AnimPlayer)

local FighterWatcher = {}

local IDLE_SPEED = 0.5

local function step()
	for _, model in Fighters.all() do
		local hum = Fighters.humanoid(model)
		local root = Fighters.root(model)
		if not hum or not root then
			continue
		end
		local ragdolled = model:GetAttribute("Ragdolled") == true
		if ragdolled then
			if AnimPlayer.isPlaying(model, "Idle") or AnimPlayer.isPlaying(model, "Block") then
				AnimPlayer.stopPriority(model, 0, 0.05)
			end
			continue
		end
		-- Block pose.
		local blocking = model:GetAttribute("Blocking") == true
		local playingBlock = AnimPlayer.isPlaying(model, "Block")
		if blocking and not playingBlock then
			AnimPlayer.play(model, "Block", { Priority = AnimPlayer.Priority.Block, Looped = true })
		elseif not blocking and playingBlock and not Fighters.isMe(model) then
			AnimPlayer.stop(model, "Block")
		elseif not blocking and playingBlock and Fighters.isMe(model) then
			-- Your own block is predicted on key press; drop it once the server says you're not blocking
			-- and the key isn't being held (ActionController stops it on release).
			if (model:GetAttribute("Stunned") or "") ~= "" then
				AnimPlayer.stop(model, "Block")
			end
		end
		-- Stance idle when standing still on the ground.
		local moving = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude > IDLE_SPEED
			or hum.FloorMaterial == Enum.Material.Air
		local idle = AnimPlayer.isPlaying(model, "Idle")
		if not moving and not idle then
			AnimPlayer.play(model, "Idle", { Priority = AnimPlayer.Priority.Idle, Looped = true, FadeIn = 0.2 })
		elseif moving and idle then
			AnimPlayer.stop(model, "Idle", 0.15)
		end
	end
end

function FighterWatcher.init()
	RunService.Heartbeat:Connect(step)
end

return FighterWatcher
