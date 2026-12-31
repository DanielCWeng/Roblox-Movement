--!strict
--[[
	Ahead: what only he sees on the First Board: where the next three turns will strike, with a number in the middle of each. Thin lines in the
	colour of his ghosts, so that nobody mistakes them for the warning on the floor, which is for everybody.
]]

local Bodies = require("../../../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Digits = require("../../../Model/Digits")
local Doubles = require("../../../Scenes/Doubles")
local FourArms = require("@game/ReplicatedStorage/Shared/Core/FourArms")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local RunService = game:GetService("RunService")

local RULES: any = (Characters.get("Gukesh").Domain :: any).Params
local NEON = Enum.Material.Neon
local WIDE = { 0.7, 0.42, 0.24 } -- studs: the further ahead, the thinner
local CLEAR = { 0, 0.35, 0.6 }
local TALL, OVER = 2.4, 7.5 -- of the numbers, and how high they stand over the floor
local INSET = 0.8

local Ahead = {}

-- Draws these turns until it is told to stop.
function Ahead.show(folder: Instance, center: CFrame, turns: { FourArms.Turn }): () -> ()
	local bars: { { Part: BasePart, At: CFrame } } = {}
	local numbers: { { Digits: Digits.Digits, At: Vector3 } } = {}
	for i, turn in turns do
		local wide = WIDE[i] or WIDE[#WIDE]
		for n, area in FourArms.rects(RULES, turn) do
			local x, z = area.Width / 2 - INSET * i, area.Depth / 2 - INSET * i
			for _, bar in
				{ { 0, z, 2 * x, wide }, { 0, -z, 2 * x, wide }, { x, 0, wide, 2 * z }, { -x, 0, wide, 2 * z } }
			do
				local part = Pool.take("Block", Vector3.new(bar[3], 0.05, bar[4]), Pool.Away, {
					Color = Look.Ghost,
					Material = NEON,
					Transparency = CLEAR[i],
				})
				table.insert(bars, { Part = part, At = center * CFrame.new(area.X + bar[1], 0.07, area.Z + bar[2]) })
			end
			if n == 1 then
				local digits = Digits.new(1, TALL * (1.15 - 0.15 * i), Look.Ghost, folder)
				table.insert(numbers, { Digits = digits, At = (center * CFrame.new(area.X, OVER, area.Z)).Position })
			end
		end
	end
	-- Read from wherever he looks, and not in the picture of a cutscene.
	local link = RunService.RenderStepped:Connect(function()
		local mine, camera = Bodies.mine(), workspace.CurrentCamera
		local hidden = mine ~= nil and Doubles.isCovered(mine)
		for _, bar in bars do
			bar.Part.CFrame = if hidden then Pool.Away else bar.At
		end
		for i, number in numbers do
			local way = if camera then Look.flat(camera.CFrame.Position - number.At) else Vector3.zAxis
			number.Digits:Show(i, if hidden then nil else CFrame.lookAlong(number.At, way))
		end
	end)
	return function()
		link:Disconnect()
		for _, bar in bars do
			Pool.give(bar.Part)
		end
		for _, number in numbers do
			number.Digits.Model:Destroy()
		end
	end
end

return Ahead
