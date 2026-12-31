--!strict
-- The place that exists only for his scenes: a small stage with a curtain all round it, a chessboard for a floor and one light on it.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")

local FOLDS, OUT, TALL = 44, 25, 30
local SQUARES, SQUARE = 12, 4
local CLOTH = { Color3.fromRGB(20, 58, 52), Color3.fromRGB(12, 38, 36), Color3.fromRGB(28, 74, 66) }
local WOOD, WOOD_LIGHT = Color3.fromRGB(30, 46, 42), Color3.fromRGB(96, 116, 98)
local LIGHT = Color3.fromRGB(214, 214, 178)

return {
	Show = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local function add(
				kind: Build.Shape,
				size: Vector3,
				at: CFrame,
				color: Color3,
				glows: boolean?,
				clear: number?
			)
				local part = Build.part(kind, size, origin * at, color, {
					Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic,
					Transparency = clear,
					Anchored = true,
					Shadow = false,
				})
				part.Parent = folder
			end
			for i = 1, FOLDS do
				local turn = CFrame.Angles(0, i / FOLDS * math.pi * 2, 0)
				local at = turn * CFrame.new(0, TALL / 2, -OUT - (i % 2) * 1.1)
				add("Block", Vector3.new(4, TALL, 1.4), at, CLOTH[i % 3 + 1])
				add(
					"Block",
					Vector3.new(4, 0.7, 1.5),
					turn * CFrame.new(0, 0.5, -OUT - (i % 2) * 1.1 + 0.1),
					Look.Ember,
					true
				)
			end
			add("Block", Vector3.new(80, 1, 80), CFrame.new(0, TALL, 0), Look.Ink)
			add("Block", Vector3.new(80, 1, 80), CFrame.new(0, -1.7, 0), Look.Ink)
			for x = 1, SQUARES do
				for z = 1, SQUARES do
					local at = Vector3.new((x - 0.5 - SQUARES / 2) * SQUARE, 0, (z - 0.5 - SQUARES / 2) * SQUARE)
					if at.Magnitude < OUT + 1 then
						local isLight = (x + z) % 2 == 0
						local color = if isLight then WOOD_LIGHT else WOOD
						-- In the middle, where the light is, it is another pair of colours.
						if at.Magnitude < 8 then
							color = if isLight then LIGHT else WOOD:Lerp(LIGHT, 0.22)
						end
						add("Block", Vector3.new(SQUARE - 0.1, 1, SQUARE - 0.1), CFrame.new(at.X, -0.5, at.Z), color)
					end
				end
			end
		end,
		Lighting = {
			Ambient = Color3.fromRGB(122, 126, 118),
			OutdoorAmbient = Color3.fromRGB(122, 126, 118),
			Brightness = 1.9,
			ClockTime = 12.6,
			EnvironmentDiffuseScale = 0.1,
			EnvironmentSpecularScale = 0,
			Atmosphere = false,
		},
	},
}
