--!strict
-- Places that exist only for one shot of his scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Glitter = require("../Glitter")
local Marquee = require("../Marquee")

local WALNUT, WALNUT_DARK = Color3.fromRGB(112, 66, 44), Color3.fromRGB(70, 40, 32)
local LAMP = Color3.fromRGB(255, 222, 158)
local GRASS, GRASS_DARK = Color3.fromRGB(122, 178, 104), Color3.fromRGB(98, 154, 92)

local function adder(folder: Folder, origin: CFrame): (Vector3, CFrame, Color3, boolean?, Build.Shape?) -> ()
	return function(size, at, color, neon, shape)
		local part = Build.part(shape or "Block", size, origin * at, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = not neon,
		})
		part.Parent = folder
	end
end

return {
	-- A tournament table in the dark, one warm lamp over it. The plate on it belongs to the shot.
	Table = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(120, 1, 120), CFrame.new(0, -0.5, 0), Color3.fromRGB(20, 13, 34))
			add(Vector3.new(120, 60, 1), CFrame.new(0, 28, -16), Color3.fromRGB(26, 16, 48))
			add(Vector3.new(11, 0.4, 5), CFrame.new(0, 1.9, -0.4), WALNUT)
			add(Vector3.new(11.2, 0.5, 0.2), CFrame.new(0, 1.84, 2.1), WALNUT_DARK)
			for side = -1, 1, 2 do
				add(Vector3.new(0.4, 1.8, 4.4), CFrame.new(4.9 * side, 0.9, -0.4), WALNUT_DARK)
			end
			-- The board behind the plate, and a few men of each side at its ends.
			for x = 0, 7 do
				for z = 0, 3 do
					add(
						Vector3.new(0.6, 0.06, 0.6),
						CFrame.new((x - 3.5) * 0.6, 2.14, -2.4 + z * 0.6),
						if (x + z) % 2 == 0 then Glitter.Ivory else Glitter.Violet
					)
				end
			end
			for i, x in { -3.3, -2.9, 2.9, 3.3 } do
				local color = if x < 0 then Glitter.Ivory else Glitter.Raspberry
				add(
					Vector3.new(0.14, 0.34, 0.34),
					CFrame.new(x, 2.2, -0.9 + i % 2 * 0.5) * Build.turn(0, 0, 90),
					color,
					false,
					"Cylinder"
				)
				add(
					Vector3.new(0.4, 0.2, 0.2),
					CFrame.new(x, 2.4, -0.9 + i % 2 * 0.5) * Build.turn(0, 0, 90),
					color,
					false,
					"Cylinder"
				)
				add(Vector3.one * 0.3, CFrame.new(x, 2.7, -0.9 + i % 2 * 0.5), color, false, "Ball")
			end
			-- The lamp: a shade that hangs in from above, and what it throws on the table.
			add(Vector3.new(0.14, 6, 0.14), CFrame.new(0, 8.6, -1.2), WALNUT_DARK)
			add(
				Vector3.new(0.7, 3.4, 3.4),
				CFrame.new(0, 5.6, -1.2) * Build.turn(0, 0, 90),
				Glitter.Raspberry,
				false,
				"Cylinder"
			)
			add(Vector3.new(0.1, 3, 3), CFrame.new(0, 5.22, -1.2) * Build.turn(0, 0, 90), LAMP, true, "Cylinder")
		end,
		Lighting = {
			Ambient = Color3.fromRGB(118, 96, 120),
			OutdoorAmbient = Color3.fromRGB(104, 84, 116),
			Brightness = 1.8,
			ClockTime = 12,
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0.1,
			Atmosphere = false,
		},
	},
	-- A theatre with nobody in it: velvet all the way round, and one light, which belongs to the shot.
	Spot = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			for x = -5, 5 do
				for z = -5, 5 do
					add(
						Vector3.new(7.94, 0.4, 7.94),
						CFrame.new(x * 8, -0.22, z * 8),
						if (x + z) % 2 == 0 then Color3.fromRGB(58, 38, 104) else Color3.fromRGB(40, 26, 76)
					)
				end
			end
			-- A ceiling, for cameras that look up from the floor. Neon, so that it takes no light from the room.
			add(Vector3.new(100, 1, 100), CFrame.new(0, 44, 0), Color3.fromRGB(20, 10, 36), true)
			for i = 0, 47 do
				local turn = CFrame.Angles(0, i / 48 * math.pi * 2, 0)
				add(
					Vector3.new(5.6, 46, 1 + i % 2 * 1.4),
					turn * CFrame.new(0, 22, 40),
					if i % 2 == 0 then Color3.fromRGB(74, 32, 84) else Color3.fromRGB(52, 24, 74)
				)
				if i % 2 == 0 then
					add(Vector3.one * 0.7, turn * CFrame.new(0, 0.5, 38), Marquee.Lit, true, "Ball")
				end
			end
		end,
		Lighting = {
			Ambient = Color3.fromRGB(134, 114, 158),
			OutdoorAmbient = Color3.fromRGB(128, 108, 160),
			Brightness = 2.2,
			ClockTime = 12.6,
			EnvironmentDiffuseScale = 0.1,
			EnvironmentSpecularScale = 0.1,
			Atmosphere = false,
		},
	},
	-- Outside again: a field in daylight, on which the tent falls open.
	Field = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(700, 1, 700), CFrame.new(0, -0.8, 0), GRASS_DARK)
			for x = -5, 5 do
				for z = -4, 6 do
					if (x + z) % 2 == 0 then
						add(Vector3.new(12, 0.4, 12), CFrame.new(x * 12, -0.22, z * 12), GRASS)
					end
				end
			end
			for i = -3, 3 do
				add(
					Vector3.new(90, 34 + i % 2 * 14, 40),
					CFrame.new(i * 80, -2, 260 + i % 2 * 40),
					Color3.fromRGB(112, 158, 142)
				)
			end
		end,
		Lighting = {
			Ambient = Color3.fromRGB(140, 128, 140),
			OutdoorAmbient = Color3.fromRGB(150, 142, 160),
			Brightness = 2.8,
			ClockTime = 15.5,
			Atmosphere = false,
		},
	},
}
