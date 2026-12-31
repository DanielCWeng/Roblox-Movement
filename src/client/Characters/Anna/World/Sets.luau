--!strict
-- The place that exists only for the two of them: a table in the garden, with a game on it that somebody else sees better.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")

local RED, WHITE = Color3.fromRGB(176, 58, 44), Color3.fromRGB(250, 246, 238)
local LAWN, HEDGE = Color3.fromRGB(150, 196, 96), Color3.fromRGB(94, 142, 74)
local SKY_LOW, SKY_HIGH = Color3.fromRGB(255, 226, 176), Color3.fromRGB(158, 190, 226)
local NEON, GRASS, FABRIC = Enum.Material.Neon, Enum.Material.Grass, Enum.Material.Fabric

local v, at, turn = Vector3.new, CFrame.new, Build.turn

local function garden(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
	local function add(size: Vector3, where: CFrame, color: Color3, material: Enum.Material?, shape: Build.Shape?)
		local part = Build.part(shape or "Block", size, origin * where, color, {
			Material = material,
			Anchored = true,
			Shadow = size.Y > 1 and size.X < 60,
		})
		part.Parent = folder
	end
	local function flower(where: CFrame, i: number)
		add(v(0.8, 0.8, 0.8), where, if i % 3 == 0 then Look.Brass elseif i % 3 == 1 then WHITE else Look.Pink)
	end
	add(v(200, 2, 200), at(0, -1, 0), LAWN, GRASS)
	-- The wall of the house behind them: boards, white corners, a window with flowers in it.
	for i = -7, 7 do
		local color = if i % 2 == 0 then RED else Build.darker(RED, 0.08)
		add(v(1.9, 16, 0.5), at(-9 + i * 2, 8, 13 + i % 2 * 0.1), color)
	end
	add(v(1.2, 16, 1), at(6.6, 8, 12.8), WHITE)
	add(v(7, 6.4, 0.6), at(-10, 8.4, 12.6), WHITE)
	add(v(6, 5.4, 0.7), at(-10, 8.4, 12.5), Look.Sky:Lerp(WHITE, 0.5))
	add(v(6, 0.3, 0.8), at(-10, 8.4, 12.45), WHITE)
	add(v(0.3, 5.4, 0.8), at(-10, 8.4, 12.45), WHITE)
	add(v(7.4, 1, 1.2), at(-10, 4.8, 12.2), WHITE)
	for i = -3, 3 do
		flower(at(-10 + i, 5.6 + i % 2 * 0.3, 12) * turn(20, i * 30, 10), i)
	end
	-- A hedge, somebody's washing, the evening.
	for i = -1, 8 do
		add(v(7, 6 + i % 3, 5), at(14 + i * 6, 3, 22 - i * 2) * turn(0, i * 9, 0), HEDGE, GRASS)
	end
	for i = 0, 2 do
		add(v(0.3, 11, 0.3), at(9 + i * 8, 5.5, 15), WHITE)
	end
	add(v(16, 0.1, 0.1), at(17, 10, 15), WHITE)
	for i, color in { Look.Sky, Look.Milk, Look.Pink, Look.Milk } do
		add(v(2.8, 3.4, 0.1), at(8.4 + i * 3.4, 8.2, 15) * turn(4 * (i % 2), 0, 0), color, FABRIC)
	end
	for i = 0, 3 do
		add(v(300, 30, 1), at(0, 12 + i * 30, 90), SKY_LOW:Lerp(SKY_HIGH, i / 3), NEON)
	end
	local rest = SKY_LOW:Lerp(SKY_HIGH, 0.4)
	for side = -1, 1, 2 do
		add(v(1, 120, 220), at(110 * side, 50, 0), rest, NEON)
	end
	add(v(300, 120, 1), at(0, 50, -100), rest, NEON)
	add(v(24, 24, 1), at(46, 22, 88), Look.Moon, NEON, "Ball")
	for i = 1, 30 do
		local a = i * 2.4
		flower(at(math.cos(a) * (8 + i), 0.2, math.sin(a) * (8 + i) * 0.6) * turn(14, i * 30, 0), i)
	end
end

return {
	Garden = {
		Build = garden,
		Lighting = {
			Ambient = Color3.fromRGB(176, 160, 150),
			OutdoorAmbient = Color3.fromRGB(176, 160, 150),
			Brightness = 2.2,
			ClockTime = 15.4,
			EnvironmentDiffuseScale = 0.2,
			EnvironmentSpecularScale = 0,
			Atmosphere = false,
		},
	},
}
