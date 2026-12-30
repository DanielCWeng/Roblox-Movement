--!strict
-- Places that exist only for one shot of his scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Marble = require("../Marble")
local Park = require("./Park")

local function light(color: Color3, brightness: number): { [string]: any }
	return {
		Ambient = color,
		OutdoorAmbient = color,
		Brightness = brightness,
		ClockTime = 14,
		EnvironmentDiffuseScale = 0.1,
		EnvironmentSpecularScale = 0.1,
		Atmosphere = false,
	}
end

local function walls(folder: Folder, origin: CFrame, color: Color3, floor: Color3)
	local slabs: { { any } } = {
		{ Vector3.new(300, 2, 300), CFrame.new(0, -1, 0), floor },
		{ Vector3.new(300, 300, 2), CFrame.new(0, 0, 120), color },
		{ Vector3.new(300, 300, 2), CFrame.new(0, 0, -120), color },
		{ Vector3.new(2, 300, 300), CFrame.new(120, 0, 0), color },
		{ Vector3.new(2, 300, 300), CFrame.new(-120, 0, 0), color },
		{ Vector3.new(300, 2, 300), CFrame.new(0, 120, 0), color },
	}
	for _, wall in slabs do
		local part = Build.part("Block", wall[1], origin * wall[2], wall[3], {
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
	end
end

return {
	-- The piece of town that is about to be traded off.
	Park = {
		Build = function(folder: Folder, origin: CFrame, maid: ClientTypes.Maid)
			Park.build(folder, origin, maid)
		end,
		Lighting = {
			Ambient = Color3.fromRGB(150, 150, 156),
			OutdoorAmbient = Color3.fromRGB(160, 162, 172),
			Brightness = 2.6,
			ClockTime = 14.6,
			Atmosphere = false,
		},
	},
	-- One hand, one king, and nothing that could take one's mind off them.
	Grey = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			walls(folder, origin, Color3.fromRGB(66, 67, 74), Color3.fromRGB(44, 45, 52))
		end,
		Lighting = light(Color3.fromRGB(176, 173, 172), 2.6),
	},
	-- Behind the fist, and behind the chair he hangs in: nothing at all, but one can see him in it.
	Dark = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			walls(folder, origin, Color3.fromRGB(16, 16, 19), Color3.fromRGB(34, 33, 36))
			local square =
				Build.part("Block", Vector3.new(10, 0.2, 10), origin * CFrame.new(0, 0.02, 0), Marble.Ivory, {
					Anchored = true,
					Shadow = false,
					Material = Enum.Material.Marble,
				})
			square.Parent = folder
		end,
		Lighting = light(Color3.fromRGB(168, 163, 156), 2.7),
	},
}
