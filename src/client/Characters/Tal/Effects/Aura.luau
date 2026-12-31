--!strict
--[[
	One Bright Year: the hem of his cape burns. Flat embers come off it, rise, turn over and go out, and the floor round his feet is lit like
	the floor round a candle. It gets less towards the end: he burns down.
]]

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local RunService = game:GetService("RunService")

local EMBERS, FEW = 12, 5
local RISES = 5.5 -- studs
local SECONDS = 1.2 -- of one ember
local GLOW = 4.4 -- studs across

local function aura(cue: ClientTypes.Cue)
	local body = cue.Body
	local parts: { BasePart } = {}
	for i = 1, if cue.Detail < 0.5 then FEW else EMBERS do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 3 == 0 then Look.Paper else Look.Ember,
			Material = Enum.Material.Neon,
		})
	end
	local glow = Pool.take("Cylinder", Vector3.one * 0.05, Pool.Away, {
		Color = Look.Ember,
		Material = Enum.Material.Neon,
		Transparency = 0.72,
	})
	cue.Maid:Add(function()
		for _, part in parts do
			Pool.give(part)
		end
		Pool.give(glow)
	end)
	cue.Maid:Connect(RunService.RenderStepped, function()
		if Doubles.isCovered(body) then
			glow.CFrame = Pool.Away
			for _, part in parts do
				part.CFrame = Pool.Away
			end
			return
		end
		local now = Bodies.time(body)
		local feet = Hands.feet(body)
		local back = body.Root.CFrame
		local floor = Look.onFloor(feet)
		local breath = GLOW + 0.35 * math.sin(now * 9) + 0.2 * math.sin(now * 23)
		-- In the air there is no floor to light.
		glow.CFrame = if feet.Y - floor.Y < 1.5 then CFrame.new(floor) * CFrame.Angles(0, 0, math.pi / 2) else Pool.Away
		glow.Size = Vector3.new(0.06, breath, breath)
		for i, part in parts do
			local t = (now / SECONDS + i * 0.618) % 1
			local side = ((i * 0.37) % 1 - 0.5) * 3.6
			local at = back * CFrame.new(side, -1.6, 1.1).Position
			local size = 0.34 * (1 - t) ^ 0.7
			part.Size = Vector3.new(size, size, 0.05)
			part.CFrame = CFrame.new(
				at + Vector3.new(0.5 * math.sin(now * 3 + i), t * RISES, 0.3 * math.cos(now * 2 + i))
			) * CFrame.Angles(now * 4 + i, now * 3, 0)
		end
	end)
end

return { Aura = aura }
