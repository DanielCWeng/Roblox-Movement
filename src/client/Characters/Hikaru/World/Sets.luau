--!strict
-- Places that exist only for one shot of his scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")

type Add = (Vector3, CFrame, Color3, boolean?) -> ()

local NIGHT, MINT, PAPER = Look.Night, Look.Mint, Look.Paper
local WALL, FLOOR = Color3.fromRGB(226, 230, 234), Color3.fromRGB(196, 203, 208)
local CLOTH, WOOD = Color3.fromRGB(58, 74, 86), Color3.fromRGB(150, 116, 84)
local CARPET = Color3.fromRGB(92, 160, 156)

local function adder(folder: Folder, origin: CFrame): Add
	return function(size, at, color, glows)
		local part = Build.part("Block", size, origin * at, color, {
			Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = not glows,
		})
		part.Parent = folder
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

-- A game that isn't played: a table with its cloth, a board, a clock, a chair on each side.
local function empty(add: Add, at: CFrame)
	add(Vector3.new(6.4, 0.3, 3.4), at * CFrame.new(0, 2.9, 0), CLOTH)
	add(Vector3.new(5.6, 2.7, 0.2), at * CFrame.new(0, 1.4, 0), CLOTH:Lerp(NIGHT, 0.3))
	add(Vector3.new(2.4, 0.12, 2.4), at * CFrame.new(0, 3.1, 0), Color3.fromRGB(236, 232, 220))
	add(Vector3.new(1.3, 0.6, 0.5), at * CFrame.new(2.2, 3.35, 0) * Build.turn(0, 90, 0), NIGHT)
	for side = -1, 1, 2 do
		add(Vector3.new(2, 0.3, 1.8), at * CFrame.new(0, 1.8, side * 3), WOOD)
		add(Vector3.new(2, 2.6, 0.25), at * CFrame.new(0, 3.2, side * 3.9), WOOD)
		add(Vector3.new(1.7, 1.7, 1.5), at * CFrame.new(0, 0.85, side * 3), WOOD:Lerp(NIGHT, 0.45))
	end
end

return {
	-- A tournament hall before the round, all of it pale and flat: everybody else hasn't come yet either.
	Round = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(110, 1, 110), CFrame.new(0, -0.5, 10), FLOOR)
			add(Vector3.new(7, 0.06, 70), CFrame.new(0, 0.02, 8), CARPET)
			for side = -1, 1, 2 do
				add(Vector3.new(0.3, 0.07, 70), CFrame.new(side * 3.7, 0.03, 8), PAPER)
				add(Vector3.new(2, 34, 90), CFrame.new(side * 34, 16, 10), WALL)
				for row = 0, 3 do
					empty(add, CFrame.new(side * 11, 0, -4 + row * 11) * Build.turn(0, 90, 0))
				end
				-- Tall windows: strips of plain light.
				for i = 0, 3 do
					add(Vector3.new(0.3, 16, 4.6), CFrame.new(side * 32.8, 13, -4 + i * 11), Color3.new(1, 1, 1), true)
				end
			end
			add(Vector3.new(80, 34, 2), CFrame.new(0, 16, 41), WALL)
			add(Vector3.new(80, 2, 90), CFrame.new(0, 32, 10), WALL)
			-- The door he comes through, and the lights in rows over the lane.
			add(Vector3.new(10.4, 12.6, 0.4), CFrame.new(0, 6.3, 39.9), NIGHT)
			add(Vector3.new(9.4, 12, 0.5), CFrame.new(0, 6, 39.8), Color3.new(1, 1, 1), true)
			for i = -1, 4 do
				add(Vector3.new(14, 0.4, 1.2), CFrame.new(0, 24, i * 9), Color3.new(1, 1, 1), true)
			end
			-- Pairings on the end wall, in lines too small to read.
			for side = -1, 1, 2 do
				add(Vector3.new(13, 9, 0.4), CFrame.new(side * 16, 12, 39.8), NIGHT)
				for i = 0, 6 do
					add(
						Vector3.new(9 - (i * 5 + side) % 4, 0.34, 0.2),
						CFrame.new(side * 16 + 1, 15.2 - i * 1.05, 39.5),
						if i == 2 and side == 1 then MINT else Color3.fromRGB(120, 132, 142),
						true
					)
				end
			end
		end,
		Lighting = flatLight(Color3.fromRGB(196, 200, 206), 1.7),
	},
	-- The frozen moment, inverted: everything is mint, and dark strokes point at the hit.
	Negative = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(400, 1, 400), CFrame.new(0, -0.5, 0), MINT, true)
			add(Vector3.new(2, 300, 400), CFrame.new(-26, 0, 0), MINT, true)
			local random = Random.new(15)
			for i = 1, 40 do
				local turn = i / 40 * math.pi * 2 + random:NextNumber(-0.05, 0.05)
				local long, from = random:NextNumber(9, 16), random:NextNumber(8, 11)
				add(
					Vector3.new(0.2, long, random:NextNumber(0.1, 0.55)),
					CFrame.new(-24.6, 4, -2.5) * CFrame.Angles(turn, 0, 0) * CFrame.new(0, from + long / 2, 0),
					if i % 4 == 0 then PAPER else NIGHT,
					true
				)
			end
		end,
		Lighting = flatLight(Color3.fromRGB(120, 150, 150), 0.8),
	},
	-- Nothing at all, but with enough light to see what is held into it.
	Dark = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			for _, side in { -1, 1 } do
				add(Vector3.new(400, 2, 400), CFrame.new(0, side * 200, 0), NIGHT, true)
				add(Vector3.new(2, 400, 400), CFrame.new(side * 200, 0, 0), NIGHT, true)
				add(Vector3.new(400, 400, 2), CFrame.new(0, 0, side * 200), NIGHT, true)
			end
		end,
		Lighting = flatLight(Color3.fromRGB(104, 124, 132), 1.5),
	},
	-- One small table in a pool of light, and nothing round it.
	Table = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(300, 1, 300), CFrame.new(0, -0.5, 0), NIGHT, true)
			add(Vector3.new(300, 300, 2), CFrame.new(0, 0, 60), NIGHT, true)
			local function disc(wide: number, high: number, y: number, color: Color3, glows: boolean)
				local part = Build.disc(wide, high, origin * CFrame.new(0, y, 0), color, {
					Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic,
					Anchored = true,
					Shadow = false,
				})
				part.Parent = folder
			end
			for i = 1, 3 do
				disc(9 + i * 5, 0.05, 0.08 - i * 0.02, Color3.fromRGB(52, 78, 84):Lerp(NIGHT, i * 0.26), true)
			end
			disc(7.6, 0.24, 2.4, Color3.fromRGB(36, 58, 64), false)
			disc(7.8, 0.1, 2.34, MINT, true)
			disc(0.7, 2.3, 1.15, Color3.fromRGB(30, 40, 50), false)
		end,
		Lighting = flatLight(Color3.fromRGB(168, 176, 184), 2),
	},
	-- Bright day and a stand full of people: where his king comes down.
	Stand = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(700, 1, 700), CFrame.new(0, -0.8, 0), Color3.fromRGB(78, 150, 142))
			for x = -5, 5 do
				for z = -5, 3 do
					if (x + z) % 2 == 0 then
						add(Vector3.new(6, 0.4, 6), CFrame.new(x * 6, -0.2, z * 6), Color3.fromRGB(232, 236, 230))
					else
						add(Vector3.new(6, 0.4, 6), CFrame.new(x * 6, -0.2, z * 6), Color3.fromRGB(94, 176, 166))
					end
				end
			end
			-- Two steps and the wall behind them, with flags along the top.
			add(Vector3.new(66, 1.6, 5), CFrame.new(0, 0.8, -33), WALL)
			add(Vector3.new(66, 3.4, 5), CFrame.new(0, 1.7, -38), FLOOR)
			add(Vector3.new(66, 11, 1.2), CFrame.new(0, 5.5, -41), CLOTH)
			add(Vector3.new(66, 0.5, 1.6), CFrame.new(0, 11.2, -41), PAPER)
			for i = -5, 5 do
				add(Vector3.new(0.25, 6, 0.25), CFrame.new(i * 6, 13.6, -41), PAPER)
				add(
					Vector3.new(3, 1.7, 0.1),
					CFrame.new(i * 6 + 1.6, 15.6, -41),
					if i % 3 == 0 then Look.Amber elseif i % 2 == 0 then MINT else NIGHT
				)
			end
		end,
		Lighting = {
			Ambient = Color3.fromRGB(150, 158, 168),
			OutdoorAmbient = Color3.fromRGB(160, 168, 178),
			Brightness = 2.6,
			ClockTime = 13.4,
			Atmosphere = false,
		},
	},
}
