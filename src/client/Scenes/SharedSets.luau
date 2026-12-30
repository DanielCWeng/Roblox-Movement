--!strict
-- Places for single shots of the scenes that belong to nobody. Owner: CORE_KIT. As ClientTypes.World.Sets.

local Build = require("../Model/Build")
local ClientTypes = require("../ClientTypes")

local FELT, MAPLE = Color3.fromRGB(47, 93, 80), Color3.fromRGB(224, 196, 156)
local STORM, CLOUD = Color3.fromRGB(38, 42, 56), Color3.fromRGB(58, 62, 80)

local function put(folder: Folder, size: Vector3, at: CFrame, color: Color3)
	local part = Build.part("Block", size, at, color, { Anchored = true, Shadow = false })
	part.Parent = folder
end

local function light(color: Color3, brightness: number, hour: number): { [string]: any }
	return { Ambient = color, OutdoorAmbient = color, Brightness = brightness, ClockTime = hour, Atmosphere = false }
end

return {
	-- Nothing but a dark room, with enough light on whoever is in it.
	Spotlight = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			put(folder, Vector3.new(120, 1, 120), origin * CFrame.new(0, -0.5, 0), Color3.fromRGB(30, 28, 36))
			put(folder, Vector3.new(120, 80, 1), origin * CFrame.new(0, 20, 26), Color3.fromRGB(22, 20, 28))
		end,
		Lighting = light(Color3.fromRGB(176, 172, 184), 2.2, 10),
	},
	-- Open ground under a clear sky.
	Open = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			put(folder, Vector3.new(700, 1, 700), origin * CFrame.new(0, -0.7, 0), FELT)
		end,
		Lighting = light(Color3.fromRGB(140, 140, 156), 2.4, 15),
	},
	-- Much too dramatic for two people in cardigans.
	Storm = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			put(folder, Vector3.new(300, 1, 300), origin * CFrame.new(0, -0.5, 0), Color3.fromRGB(52, 54, 66))
			put(folder, Vector3.new(300, 160, 2), origin * CFrame.new(0, 60, 60), STORM)
			local random = Random.new(3)
			for i = 1, 46 do
				local far = 57 - i * 0.1
				put(
					folder,
					Vector3.new(random:NextNumber(14, 40), random:NextNumber(3, 9), 0.5),
					origin * CFrame.new(random:NextNumber(-60, 60), random:NextNumber(6, 44), far),
					CLOUD:Lerp(STORM, random:NextNumber(0, 1))
				)
			end
		end,
		Lighting = light(Color3.fromRGB(150, 154, 176), 1.8, 15),
	},
	-- A sunny bit of board.
	Board = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			put(folder, Vector3.new(700, 1, 700), origin * CFrame.new(0, -0.8, 0), FELT)
			for x = -6, 5 do
				for z = -6, 6 do
					put(
						folder,
						Vector3.new(3.55, 0.4, 3.55),
						origin * CFrame.new((x + 0.5) * 3.6, -0.22, z * 3.6),
						if (x + z) % 2 == 0 then MAPLE else Color3.fromRGB(150, 104, 70)
					)
				end
			end
		end,
		Lighting = light(Color3.fromRGB(176, 168, 158), 2.6, 14),
	},
} :: {
	[string]: { Build: (folder: Folder, origin: CFrame, maid: ClientTypes.Maid) -> (), Lighting: { [string]: any } },
}
