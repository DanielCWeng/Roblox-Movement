--!strict
-- Places that exist only for one shot of his scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Ship = require("./Ship")

type Add = (shape: Build.Shape, size: Vector3, at: CFrame, color: Color3, neon: boolean?) -> BasePart

local function adder(folder: Folder, origin: CFrame): Add
	return function(shape, size, at, color, neon)
		local part = Build.part(shape, size, origin * at, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		return part
	end
end

-- A painted sky: flat bands round the horizon, and a lid. bands: { from, to, color }, from below.
local function backdrop(add: Add, bands: { { any } }, far: number)
	for i = 1, 16 do
		local turn = CFrame.Angles(0, i / 16 * math.pi * 2, 0)
		for _, band in bands do
			local size = Vector3.new(2 * far * math.tan(math.pi / 16) + 1, band[2] - band[1], 1)
			add("Block", size, turn * CFrame.new(0, (band[1] + band[2]) / 2, -far), band[3], true)
		end
	end
	local last = bands[#bands]
	add("Block", Vector3.new(far * 2.1, 1, far * 2.1), CFrame.new(0, last[2], 0), last[3], true)
end

local LYING = Build.turn(0, 0, 90)

return {
	-- The last seconds of daylight over a pale field. The shadow that slides over it is staged by the shot.
	Field = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add("Cylinder", Vector3.new(1, 460, 460), CFrame.new(0, -0.5, -10) * LYING, Color3.fromRGB(158, 186, 164))
			backdrop(add, {
				{ -10, 16, Color3.fromRGB(232, 238, 214) },
				{ 16, 40, Color3.fromRGB(198, 222, 214) },
				{ 40, 150, Color3.fromRGB(150, 190, 204) },
			}, 220)
			local random = Random.new(12)
			for _ = 1, 9 do
				local turn = CFrame.Angles(0, random:NextNumber(0, 6.3), 0)
				local size = Vector3.new(random:NextNumber(60, 110), random:NextNumber(14, 30), 30)
				add("Ball", size, turn * CFrame.new(0, -2, -random:NextNumber(150, 200)), Color3.fromRGB(122, 158, 146))
			end
			for _ = 1, 150 do
				local at = CFrame.new(random:NextNumber(-34, 34), 0, random:NextNumber(-46, 22))
				local tall = random:NextNumber(0.7, 1.7)
				add(
					"Wedge",
					Vector3.new(0.16, tall, 0.4),
					at
						* Build.turn(random:NextNumber(-12, 12), random:NextNumber(0, 360), 0)
						* CFrame.new(0, tall / 2, 0),
					if random:NextNumber() < 0.5 then Color3.fromRGB(126, 160, 138) else Color3.fromRGB(196, 214, 190)
				)
			end
		end,
		Lighting = {
			Ambient = Color3.fromRGB(150, 158, 150),
			OutdoorAmbient = Color3.fromRGB(156, 166, 158),
			Brightness = 2,
			ClockTime = 14,
			EnvironmentDiffuseScale = 0.3,
			EnvironmentSpecularScale = 0,
			Atmosphere = false,
		},
	},
	-- Night round one man: for a thing that wants no background.
	Night = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add("Cylinder", Vector3.new(1, 300, 300), CFrame.new(0, -0.5, 0) * LYING, Color3.fromRGB(28, 48, 62))
			backdrop(add, {
				{ -10, 14, Color3.fromRGB(38, 72, 88) },
				{ 14, 34, Color3.fromRGB(28, 50, 78) },
				{ 34, 66, Color3.fromRGB(20, 34, 62) },
				{ 66, 150, Color3.fromRGB(13, 20, 42) },
			}, 140)
			local random = Random.new(3)
			for _ = 1, 40 do
				local turn = CFrame.Angles(0, random:NextNumber(0, 6.3), 0)
				local at = turn * CFrame.new(0, random:NextNumber(20, 110), -138) * Build.turn(0, 0, 45)
				local size = Vector3.new(1, 1, 0.2) * random:NextNumber(0.4, 1)
				add("Block", size, at, Color3.fromRGB(220, 255, 190), true)
			end
		end,
		Lighting = {
			Ambient = Color3.fromRGB(126, 142, 156),
			OutdoorAmbient = Color3.fromRGB(126, 142, 156),
			Brightness = 1.7,
			ClockTime = 14,
			EnvironmentDiffuseScale = 0.2,
			EnvironmentSpecularScale = 0,
			Atmosphere = false,
		},
	},
	-- Over the clouds, close under the ship.
	High = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			backdrop(add, {
				{ -30, 26, Color3.fromRGB(64, 112, 116) },
				{ 26, 46, Color3.fromRGB(40, 76, 96) },
				{ 46, 78, Color3.fromRGB(26, 46, 76) },
				{ 78, 160, Color3.fromRGB(16, 24, 50) },
			}, 230)
			add("Block", Vector3.new(480, 1, 480), CFrame.new(0, -30, 0), Color3.fromRGB(38, 62, 84), true)
			local random = Random.new(5)
			for i = 1, 46 do
				local turn = CFrame.Angles(0, random:NextNumber(0, 6.3), 0)
				local wide = random:NextNumber(26, 60)
				add(
					"Ball",
					Vector3.new(wide, wide * 0.32, wide * 0.7),
					turn * CFrame.new(0, random:NextNumber(4, 13), -random:NextNumber(26, 200)),
					if i % 3 == 0 then Color3.fromRGB(150, 186, 190) else Color3.fromRGB(106, 142, 160)
				)
			end
			Ship.build(folder, origin * CFrame.new(0, 2, 0), nil, true).Light(8)
		end,
		Lighting = {
			Ambient = Color3.fromRGB(120, 144, 156),
			OutdoorAmbient = Color3.fromRGB(120, 144, 156),
			Brightness = 1.4,
			ClockTime = 14,
			EnvironmentDiffuseScale = 0.3,
			EnvironmentSpecularScale = 0,
			Atmosphere = false,
		},
	},
}
