--!strict
--[[
	Half an Hour Late, for as long as it lasts: lines from his hands and feet, a second hand that ticks round him, and what
	only he himself has: his speed, and the moves of the others on the floor before they land.
]]

local Bodies = require("../../../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Foresight = require("../Foresight")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Own = require("../../../Control/Own")
local RunService = game:GetService("RunService")

local AWAKE: any = Characters.get("Hikaru").Awakening.Params
local LIMBS = { "LeftHand", "RightHand", "LeftFoot", "RightFoot" }
local DIAL = 2.7 -- studs
local TICK_SECONDS = 0.5 -- his second hand goes twice as fast as anybody else's

local function aura(cue: ClientTypes.Cue)
	local body = cue.Body
	for i, name in LIMBS do
		local half = Vector3.new(0, 0.16, 0)
		Fx.trail(Hands.limb(body, name), -half, half, if i % 2 == 0 then Look.Amber else Look.Mint, 0.38, cue.Maid)
	end
	local dial = Look.dial(Look.Mint, cue.Maid, if cue.Detail < 0.5 then 4 else 12)
	local began = Bodies.time(body)
	cue.Maid:Connect(RunService.RenderStepped, function()
		local age = (Bodies.time(body) - began) / TICK_SECONDS
		-- Jumps on, and shakes a little where it stops.
		local since = age % 1
		local turn = (math.floor(age) + math.min(1, since * 8) + math.sin(since * 50) * 0.12 * math.exp(-since * 9))
			/ 12
		local power = if Doubles.isCovered(body) then 0 else math.min(1, age)
		dial(CFrame.new(Hands.feet(body) + Vector3.new(0, 0.1, 0)), DIAL, turn * math.pi * 2, power)
	end)
	if cue.Mine then
		Own.Slows.Awakened = AWAKE.SpeedMultiplier
		cue.Maid:Add(function()
			Own.Slows.Awakened = nil :: any
		end)
		Foresight.run(body, AWAKE.ArrowsShowFrames, cue.Maid)
	end
end

return { Aura = aura }
