--!strict
--[[
	Spots: two big lamps high over the seats. Their beams meet on whoever leads: on him, nearly always. A scene can point them
	where it likes.
]]

local Build = require("../../../Model/Build")
local Glitter = require("../Glitter")
local Pool = require("../../../Fx/Pool")

export type Spots = { Beams: { { From: Vector3, Layers: { BasePart }, Lamp: BasePart } }, Pool: BasePart, On: Vector3? }

local FROM = { Vector3.new(-52, 48, 30), Vector3.new(52, 48, 30) }
local WARM = Color3.fromRGB(255, 232, 170)
-- A beam is three pieces, each wider and clearer than the one before.
local THIN, WIDE = { 0.955, 0.982, 0.994 }, { 2.4, 3.6, 5 }
local WIDTH = 7 -- studs on the floor

local OVER_HEADS = 11 -- studs from the feet: the beam may not lie like fog on whoever stands in it

local Spots = {}

function Spots.new(folder: Instance, center: CFrame): Spots
	local function add(shape: Build.Shape, size: Vector3, color: Color3): BasePart
		local part = Build.part(shape, size, Pool.Away, color, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		return part
	end
	local spots: Spots = { Beams = {}, Pool = add("Cylinder", Vector3.one, Glitter.Gold), On = nil }
	for _, from in FROM do
		local lamp = add("Block", Vector3.new(4, 4, 4), WARM)
		lamp.CFrame = center * CFrame.lookAt(from, Vector3.zero)
		table.insert(spots.Beams, {
			From = (center * CFrame.new(from)).Position,
			Layers = {
				add("Cylinder", Vector3.one, WARM),
				add("Cylinder", Vector3.one, WARM),
				add("Cylinder", Vector3.one, WARM),
			},
			Lamp = lamp,
		})
	end
	return spots
end

-- feet nil: off. power 0 to 1.
function Spots.point(spots: Spots, feet: Vector3?, power: number?)
	spots.On = feet
	local on = if feet then power or 1 else 0
	for _, beam in spots.Beams do
		for i, layer in beam.Layers do
			if not feet or on <= 0.01 then
				layer.CFrame = Pool.Away
				continue
			end
			local ends = feet + (beam.From - feet).Unit * OVER_HEADS
			local from, to = beam.From:Lerp(ends, (i - 1) / #THIN), beam.From:Lerp(ends, i / #THIN)
			layer.Size = Vector3.new((to - from).Magnitude, WIDE[i], WIDE[i])
			layer.CFrame = CFrame.lookAt(from:Lerp(to, 0.5), to) * CFrame.Angles(0, math.pi / 2, 0)
			layer.Transparency = 1 - (1 - THIN[i]) * on
		end
	end
	if feet and on > 0.01 then
		spots.Pool.Size = Vector3.new(0.06, WIDTH, WIDTH)
		spots.Pool.CFrame = CFrame.new(feet + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		spots.Pool.Transparency = 1 - 0.28 * on
	else
		spots.Pool.CFrame = Pool.Away
	end
end

return Spots
