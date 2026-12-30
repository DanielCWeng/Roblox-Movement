--!strict
-- Places that exist only for one shot of his scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Floor = require("./Floor")
local Marquee = require("../Marquee")
local Quality = require("../../../Fx/Quality")

local function noRest() end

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
	-- His stage among the stars, for a scene on the map: only the floor. Board and stars belong to the shots.
	Stage = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			Floor.new(folder, origin, Quality.limits().Detail < 0.6, nil, noRest)
		end,
		Lighting = {
			Ambient = Color3.fromRGB(162, 140, 194),
			OutdoorAmbient = Color3.fromRGB(158, 136, 196),
			Brightness = 2.1,
			ClockTime = 14,
			EnvironmentDiffuseScale = 0.2,
			EnvironmentSpecularScale = 0.2,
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
}
