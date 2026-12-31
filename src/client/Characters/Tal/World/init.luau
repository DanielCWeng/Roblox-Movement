--!strict
-- The Deep Dark Forest: what its rules look like. From outside it is a cape as big as a house, and nobody in it. docs/v3/scenes/tal.md

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Forest = require("@self/Forest")
local Look = require("./Look")
local Nobody = require("@self/Nobody")
local Sets = require("@self/Sets")
local Way = require("@self/Way")

type Maid = ClientTypes.Maid

local SEAM = 4 -- studs between two squares of the hem in a clash

-- Its side of a clash ends in the ember hem of a cape that somebody has laid over the board.
local function half(folder: Folder, origin: CFrame, side: number, maid: Maid): (number) -> ()
	local forest = Forest.build(folder, origin, maid, side)
	local hem: { { Part: BasePart, X: number } } = {}
	for i = -14, 14 do
		local isEmber = i % 2 == 0
		local part =
			Build.part("Block", Vector3.new(SEAM - 0.2, 0.6, 1.1), origin, if isEmber then Look.Ember else Look.Ink, {
				Anchored = true,
				Shadow = false,
				Material = if isEmber then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			})
		part.Parent = folder
		table.insert(hem, { Part = part, X = i * SEAM })
	end
	return function(seam)
		Forest.cut(forest, seam)
		for _, bit in hem do
			bit.Part.CFrame = origin * CFrame.new(bit.X, 0.25, seam + side * 0.6)
		end
	end
end

return {
	Build = function(folder: Folder, center: CFrame, maid: Maid)
		maid:Add(function()
			Way.clear(folder)
		end)
		Forest.build(folder, center, maid)
		Look.sound("Owl", center.Position)
	end,
	Lighting = {
		Ambient = Color3.fromRGB(112, 134, 130),
		OutdoorAmbient = Color3.fromRGB(112, 134, 130),
		Brightness = 1.7,
		ClockTime = 9.4,
		EnvironmentDiffuseScale = 0.1,
		EnvironmentSpecularScale = 0.1,
		Atmosphere = false,
		Bloom = { Intensity = 0.45, Size = 22, Threshold = 1.4 },
		ColorCorrection = { Contrast = 0.14, Saturation = 0.04, TintColor = Color3.fromRGB(226, 244, 236) },
	},
	Cues = {
		PathSoon = function(center, folder, data)
			Way.soon(folder, center, data.Angle)
		end,
		Path = function(center, folder, data)
			Way.open(folder, center, data.Angle)
		end,
		PathHeld = function(_, folder, data)
			Way.held(folder, if data.Fighter then data.Seconds else nil)
		end,
		PathGone = function(_, folder)
			Way.shut(folder)
		end,
		PathUsed = function(_, folder)
			Way.used(folder)
		end,
	},
	Shell = Nobody.build,
	Break = function(folder: Folder)
		Way.clear(folder)
		local forest = Forest.of(folder)
		if forest then
			Forest.fall(forest)
			Look.sound("Trunk", forest.Center.Position)
		end
	end,
	Side = half,
	Sets = Sets,
} :: ClientTypes.World
