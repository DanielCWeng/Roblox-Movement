--!strict
-- The Park: what its rules look like. From outside one sees a pigeon as big as a house that sits on them. docs/v3/scenes/pigeon.md

local Bread = require("@self/Bread")
local Build = require("../../Model/Build")
local Brooding = require("@self/Brooding")
local ClientTypes = require("../../ClientTypes")
local Look = require("./Look")
local Park = require("@self/Park")
local Sets = require("@self/Sets")

type Maid = ClientTypes.Maid

local SEAM = 4 -- studs between two pieces of the seam in a clash

local function half(folder: Folder, origin: CFrame, side: number, maid: Maid): (number) -> ()
	local park = Park.build(folder, origin, maid, side)
	-- Its side of the seam is a line of bread. Nobody crosses it without thinking twice.
	local bits: { { Part: BasePart, X: number } } = {}
	for i = -12, 12 do
		local size = Vector3.new(SEAM * 0.8, 1.1 + (i % 3) * 0.3, 1.2)
		local part = Build.part("Block", size, origin, if i % 2 == 0 then Look.Crust else Look.Crumb, {
			Anchored = true,
			Shadow = false,
			Material = Enum.Material.Neon,
		})
		part.Parent = folder
		table.insert(bits, { Part = part, X = i * SEAM })
	end
	return function(seam)
		Park.cut(park, seam)
		for i, bit in bits do
			bit.Part.CFrame = origin * CFrame.new(bit.X, 0.5, seam + side * 0.7) * CFrame.Angles(0, i * 0.7, 0)
		end
	end
end

return {
	Build = function(folder: Folder, center: CFrame, maid: Maid)
		maid:Add(function()
			Bread.clear(folder)
		end)
		Park.build(folder, center, maid)
		Look.sound("ParkAir", center.Position)
	end,
	Lighting = {
		Ambient = Color3.fromRGB(158, 156, 152),
		OutdoorAmbient = Color3.fromRGB(158, 156, 152),
		Brightness = 2.4,
		ClockTime = 14.2,
		EnvironmentDiffuseScale = 0.1,
		EnvironmentSpecularScale = 0.1,
		Atmosphere = false,
		Bloom = { Intensity = 0.3, Size = 20, Threshold = 1.6 },
		ColorCorrection = { Contrast = 0.1, Saturation = 0.08, TintColor = Color3.fromRGB(255, 250, 238) },
	},
	Cues = {
		Bread = function(_, folder, data)
			Bread.cue(folder, data)
		end,
		Pecked = function(_, folder, data)
			Bread.pecked(folder, data)
		end,
		-- The floor gets smaller, because everybody has come one step closer.
		Floor = function(_, folder, data)
			local park = Park.of(folder)
			if park and park.Radius ~= data.Radius then
				park.Radius = data.Radius
				Look.sound("FlockTurns", park.Center.Position, { Volume = 0.5, Pitch = 1.3 })
			end
		end,
	},
	Shell = Brooding.build,
	Break = function(folder: Folder)
		local park = Park.of(folder)
		if park then
			Bread.clear(folder)
			Park.leave(park)
			Look.sound("FlockLands", park.Center.Position)
		end
	end,
	Side = half,
	Sets = Sets,
} :: ClientTypes.World
