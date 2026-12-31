--!strict
-- Places that exist only for one shot of his scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Court = require("./Court")
local Look = require("../Look")
local Quality = require("../../../Fx/Quality")

type Add = (Vector3, CFrame, Color3, boolean?) -> ()

local NIGHT, SEAT = Color3.fromRGB(16, 18, 34), Color3.fromRGB(52, 38, 66)
local FLOOR = Color3.fromRGB(44, 40, 62)
local LIGHT, WARM = Color3.fromRGB(255, 236, 196), Color3.fromRGB(232, 176, 116)
local WOOD = Color3.fromRGB(150, 92, 58)
local HEADS = { Color3.fromRGB(58, 50, 78), Color3.fromRGB(74, 58, 82), Color3.fromRGB(50, 48, 74) }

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

-- The well from above. Each level is a square walk, and between two of them pairs of short stairs that meet, bay beside bay.
local LEVELS, DEEP, WALK, BOTTOM = 9, 5, 4.4, 8 -- how many, how high one is, how wide, half of the floor
local function well(folder: Folder, origin: CFrame)
	local add = adder(folder, origin)
	local detailed = Quality.limits().Detail >= 0.6
	for file = 0, 7 do
		for rank = 0, 7 do
			local color = if (file + rank) % 2 == 0 then Court.Sandstone else Court.Marble
			add(Vector3.new(1.84, 0.4, 1.84), CFrame.new((file - 3.5) * 2, 0, (rank - 3.5) * 2), color)
		end
	end
	for level = 1, LEVELS do
		local half = BOTTOM + (level - 1) * WALK
		local color = Court.Shade:Lerp(Court.Honey, 0.25 + 0.75 * level / LEVELS)
		local bays = if detailed then 1 + level // 2 else 1 + level // 4
		for side = 0, 3 do
			local turned = CFrame.Angles(0, math.rad(90 * side), 0)
			local wall = turned * CFrame.new(0, (level - 0.5) * DEEP, -half - WALK / 2)
			add(Vector3.new(2 * half + WALK * 2, DEEP, WALK), wall, color)
			add(
				Vector3.new(2 * half, 0.3, 0.5),
				wall * CFrame.new(0, DEEP / 2, WALK / 2 - 0.2),
				color:Lerp(Court.Marble, 0.5)
			)
			for bay = 1, bays do
				local x = ((bay - 0.5) / bays - 0.5) * 2 * half
				for flight = -1, 1, 2 do
					-- A stair seen from above: a slab that leans against the wall.
					local slab = CFrame.new(x + flight * 1.5, 0, WALK / 2 + 0.6)
						* CFrame.Angles(0, 0, math.rad(-50 * flight))
					add(Vector3.new(4.4, 0.4, 1.2), wall * slab, color:Lerp(Court.Marble, 0.28))
				end
				if (bay + level + side) % 2 == 0 then
					add(
						Vector3.new(0.7, 0.7, 0.7),
						wall * CFrame.new(x, DEEP / 2 + 0.4, WALK / 2 - 0.5),
						Court.Lamp,
						true
					)
				end
			end
		end
	end
end

local function light(color: Color3, brightness: number): { [string]: any }
	return {
		Ambient = color,
		OutdoorAmbient = color,
		Brightness = brightness,
		ClockTime = 14,
		EnvironmentDiffuseScale = 0.2,
		EnvironmentSpecularScale = 0,
		Atmosphere = false,
	}
end

return {
	--[[
		A playing hall as somebody in the last row sees it: dark, all heads in front of him, and far away a box of glass with light in it, a
		board on a table and two chairs. One of them has been pushed back: whoever sat there has lost and gone.
	]]
	LastRow = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(80, 1, 80), CFrame.new(0, -0.5, -14), FLOOR)
			add(Vector3.new(80, 40, 1), CFrame.new(0, 18, -40), NIGHT)
			add(Vector3.new(1, 40, 80), CFrame.new(-24, 18, -14), NIGHT)
			add(Vector3.new(1, 40, 80), CFrame.new(24, 18, -14), NIGHT)
			add(Vector3.new(80, 1, 80), CFrame.new(0, 20, -14), NIGHT)
			-- The box: a stage, a lid of light, posts, and a back wall that glows.
			local box = CFrame.new(0, 0, -27)
			add(Vector3.new(17, 1.4, 9), box * CFrame.new(0, 0.7, 0), WOOD)
			add(Vector3.new(17, 0.6, 9), box * CFrame.new(0, 10.6, 0), WOOD)
			add(Vector3.new(15, 0.3, 0.5), box * CFrame.new(0, 10.1, 4), LIGHT, true)
			add(Vector3.new(17, 9, 0.4), box * CFrame.new(0, 6, -4.4), WARM)
			for x = -1, 1, 2 do
				for z = -1, 1, 2 do
					add(Vector3.new(0.3, 9.4, 0.3), box * CFrame.new(x * 8.4, 6, z * 4.4), Look.Gold)
				end
			end
			add(Vector3.new(4, 0.3, 2.6), box * CFrame.new(0, 4.2, 0), Look.Ink)
			add(Vector3.new(0.5, 2.8, 2), box * CFrame.new(-1.5, 2.8, 0), Look.Ink)
			add(Vector3.new(0.5, 2.8, 2), box * CFrame.new(1.5, 2.8, 0), Look.Ink)
			add(Vector3.new(2.2, 0.16, 2.2), box * CFrame.new(0, 4.44, 0), Look.Paper)
			for i = 0, 5 do
				add(
					Vector3.new(0.24, 0.6, 0.24),
					box * CFrame.new(-0.85 + i * 0.34, 4.8, if i % 2 == 0 then 0.5 else -0.4),
					Look.Ink
				)
			end
			add(Vector3.new(1.6, 0.3, 1.7), box * CFrame.new(-3.6, 3, 0), Look.Ink)
			add(Vector3.new(0.3, 2.6, 1.7), box * CFrame.new(-4.4, 4.2, 0), Look.Ink)
			local pushed = box * CFrame.new(4.8, 0, 0.9) * CFrame.Angles(0, math.rad(-38), 0)
			add(Vector3.new(1.6, 0.3, 1.7), pushed * CFrame.new(0, 3, 0), Look.Ink)
			add(Vector3.new(0.3, 2.6, 1.7), pushed * CFrame.new(0.8, 4.2, 0), Look.Ink)
			-- The light of the box down the aisle.
			add(Vector3.new(5, 0.06, 26), CFrame.new(0, 0.03, -10), FLOOR:Lerp(WARM, 0.35))
			-- Rows of backs. Nobody turns round.
			for row = 0, 4 do
				local z = -3.4 - row * 3.6
				for i = -4, 4 do
					if i ~= 0 then
						local x = i * 3 + (if row % 2 == 0 then 0.5 else -0.5)
						add(Vector3.new(2.3, 2.6, 0.4), CFrame.new(x, 1.5, z + 0.8), SEAT)
						if (i * 3 + row) % 7 ~= 0 then
							local color = HEADS[(i + row) % #HEADS + 1]
							add(Vector3.new(2, 1.6, 1), CFrame.new(x, 3, z), color)
							add(Vector3.new(1.05, 1.2, 1.05), CFrame.new(x, 4.3, z), color:Lerp(WARM, 0.08))
						end
					end
				end
			end
		end,
		Lighting = light(Color3.fromRGB(150, 138, 160), 1.4),
	},
	-- What he falls into when he lays his hand down.
	Well = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			well(folder, origin)
		end,
		Lighting = light(Color3.fromRGB(150, 118, 118), 1.6),
	},
	-- A wall with the light on it, for a shadow.
	Shadow = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add(Vector3.new(120, 1, 60), CFrame.new(0, -0.5, 0), FLOOR:Lerp(WARM, 0.25))
			add(Vector3.new(120, 60, 1), CFrame.new(0, 29, -12), WARM)
			add(Vector3.new(120, 1.2, 0.4), CFrame.new(0, 0.6, -11.4), WOOD)
			add(Vector3.new(1, 60, 60), CFrame.new(-50, 29, 0), NIGHT)
			add(Vector3.new(1, 60, 60), CFrame.new(50, 29, 0), NIGHT)
			add(Vector3.new(120, 60, 1), CFrame.new(0, 29, 28), NIGHT)
			-- Squares of light, as a window throws them.
			for x = -2, 2 do
				for y = 0, 3 do
					add(Vector3.new(4.4, 4.4, 0.1), CFrame.new(x * 5, 3 + y * 5, -11.45), LIGHT:Lerp(WARM, 0.35))
				end
			end
		end,
		Lighting = light(Color3.fromRGB(150, 128, 122), 1.8),
	},
}
