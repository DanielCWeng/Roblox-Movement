--!strict
-- Places that exist only for one shot of his scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")

local INK, PURPLE = Color3.fromRGB(24, 16, 42), Color3.fromRGB(96, 68, 160)
local LILAC, CREAM = Color3.fromRGB(202, 180, 255), Color3.fromRGB(255, 236, 210)
local WALNUT, BRASS = Color3.fromRGB(107, 68, 48), Color3.fromRGB(217, 164, 65)

local function adder(folder: Folder, origin: CFrame): (Vector3, CFrame, Color3, boolean?) -> ()
	return function(size, at, color, neon)
		local part = Build.part("Block", size, origin * at, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = not neon,
		})
		part.Parent = folder
	end
end

local function checkers(add: any, half: number, cell: number, light: Color3, dark: Color3, middle: number)
	for x = -half, half do
		for z = -half, half do
			add(
				Vector3.new(cell - 0.1, 0.4, cell - 0.1),
				CFrame.new(x * cell, -0.22, z * cell + middle),
				if (x + z) % 2 == 0 then light else dark
			)
		end
	end
end

local function flatLight(color: Color3, brightness: number): { [string]: any }
	return {
		Ambient = color,
		OutdoorAmbient = color,
		Brightness = brightness,
		ClockTime = 14,
		EnvironmentDiffuseScale = 0.3,
		EnvironmentSpecularScale = 0,
		Atmosphere = false,
	}
end

return {
	-- Under the open sky, for as long as there is one: the lid closes over it.
	Lid = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(600, 1, 600), CFrame.new(0, -1, -8), Color3.fromRGB(47, 93, 80))
			checkers(add, 4, 8, PURPLE, INK, -8)
		end,
		Lighting = {
			Ambient = Color3.fromRGB(120, 112, 140),
			OutdoorAmbient = Color3.fromRGB(140, 136, 160),
			Brightness = 2.4,
			ClockTime = 15,
			Atmosphere = false,
		},
	},
	-- The frozen moment: cream paper, and strokes that all point at the hit.
	Paper = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(400, 1, 400), CFrame.new(0, -0.5, 0), CREAM, true)
			add(Vector3.new(2, 300, 400), CFrame.new(-26, 0, 0), CREAM, true)
			local random = Random.new(7)
			for i = 1, 34 do
				local turn = i / 34 * math.pi * 2 + random:NextNumber(-0.06, 0.06)
				local long = random:NextNumber(9, 15)
				local from = random:NextNumber(8.5, 11)
				add(
					Vector3.new(0.2, long, random:NextNumber(0.12, 0.6)),
					CFrame.new(-24.6, 4, -2.5) * CFrame.Angles(turn, 0, 0) * CFrame.new(0, from + long / 2, 0),
					if i % 3 == 0 then PURPLE else INK
				)
			end
		end,
		Lighting = flatLight(Color3.fromRGB(190, 180, 200), 1.4),
	},
	-- Where he sits when he streams: shelves, a clock, a lamp.
	Room = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(40, 1, 40), CFrame.new(0, -0.5, 0), Color3.fromRGB(38, 28, 60))
			add(Vector3.new(40, 24, 1), CFrame.new(0, 11, 9), Color3.fromRGB(62, 46, 104))
			for i = -5, 5 do
				add(Vector3.new(0.14, 24, 0.2), CFrame.new(i * 2.2, 11, 8.45), Color3.fromRGB(48, 35, 84))
			end
			for shelf = 0, 1 do
				local y = 3.6 + shelf * 3.4
				for side = -1, 1, 2 do
					add(Vector3.new(4.4, 0.25, 1.4), CFrame.new(side * 5.2, y, 7.9), WALNUT)
					for i = 0, 6 do
						local tall = 1.5 + (i * 7 + shelf * 3) % 5 * 0.16
						add(
							Vector3.new(0.42, tall, 1),
							CFrame.new(side * 5.2 - 1.7 + i * 0.52, y + 0.13 + tall / 2, 7.9)
								* Build.turn(0, 0, if i == 6 then 14 else 0),
							({ PURPLE, BRASS, CREAM, Color3.fromRGB(47, 93, 80), LILAC })[(i + shelf) % 5 + 1]
						)
					end
				end
			end
			-- Two lines of light, and the lamp behind the camera that he always sits in front of.
			add(Vector3.new(0.3, 14, 0.3), CFrame.new(-8.6, 8, 8), LILAC, true)
			add(Vector3.new(0.3, 14, 0.3), CFrame.new(8.6, 8, 8), CREAM, true)
		end,
		Lighting = flatLight(Color3.fromRGB(150, 132, 178), 1.1),
	},
}
