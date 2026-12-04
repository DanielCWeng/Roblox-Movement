--[[
	SlowMoFx: what slow motion looks and sounds like on this client: desaturated colours, and for the perfect
	dodge, "whoosh, then silence" (combat sounds muted for the slow-mo).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)

local Sound = require(script.Parent.Sound)

local SlowMoFx = {}

local cc: ColorCorrectionEffect

local function onScale(scale: number)
	local debugOnly = workspace:GetAttribute("DebugSlowMo") == true and scale == Config.SlowMo.DebugScale
	local target = if scale < 1 and not debugOnly then Config.SlowMo.ColorSaturation else 0
	TweenService:Create(cc, TweenInfo.new(0.08), { Saturation = target }):Play()
end

-- "Whoosh, then silence".
function SlowMoFx.silence(realSeconds: number)
	local g = Sound.group()
	if not g then
		return
	end
	g.Volume = 0
	task.delay(realSeconds, function()
		g.Volume = 1
	end)
end

function SlowMoFx.init()
	cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "CombatSlowMo"
	cc.Parent = Lighting
	CombatClock.Changed:Connect(onScale)
end

return SlowMoFx
