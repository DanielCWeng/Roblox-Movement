--!strict
-- Places that exist only for one shot of her scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")

type Add = (Vector3, CFrame, Color3, boolean?) -> ()

local NIGHT, WINE = Color3.fromRGB(26, 13, 19), Color3.fromRGB(64, 28, 36)
local WOOD, PLANK = Color3.fromRGB(158, 108, 70), Color3.fromRGB(134, 88, 56)
local WALL, CLOTH = Color3.fromRGB(206, 182, 150), Color3.fromRGB(92, 62, 58)
local LIGHT = Color3.fromRGB(255, 232, 192)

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

local function light(color: Color3, brightness: number, clock: number): { [string]: any }
	return {
		Ambient = color,
		OutdoorAmbient = color,
		Brightness = brightness,
		ClockTime = clock,
		EnvironmentDiffuseScale = 0.3,
		EnvironmentSpecularScale = 0,
		Atmosphere = false,
	}
end

return {
	--[[
		The hall of the team event, 1988: a long wooden floor, tall windows on one side with the evening in them, tables along the
		walls, flags without a country. She stood in it at twelve. The row of kings is put there by the scene, along -z.
	]]
	Olympiad = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			for i = -3, 3 do
				add(Vector3.new(4.9, 1, 96), CFrame.new(i * 5, -0.5, -22), if i % 2 == 0 then WOOD else PLANK)
			end
			add(Vector3.new(2, 34, 96), CFrame.new(-18, 16, -22), WALL)
			add(Vector3.new(2, 34, 96), CFrame.new(18, 16, -22), WALL)
			add(Vector3.new(40, 34, 2), CFrame.new(0, 16, -70), WALL)
			add(Vector3.new(40, 34, 2), CFrame.new(0, 16, 26), WALL)
			add(Vector3.new(40, 2, 98), CFrame.new(0, 33, -22), CLOTH)
			for i = 0, 7 do
				local z = 14 - i * 11
				add(Vector3.new(0.4, 20, 5.4), CFrame.new(-16.9, 14, z), LIGHT, true)
				add(Vector3.new(0.6, 20.4, 0.4), CFrame.new(-16.7, 14, z), CLOTH)
				add(Vector3.new(0.6, 0.4, 5.8), CFrame.new(-16.7, 15, z), CLOTH)
				-- The light of the windows on the floor.
				add(
					Vector3.new(15, 0.04, 4.4),
					CFrame.new(-6, 0.02, z - 2) * Build.turn(0, 14, 0),
					WOOD:Lerp(LIGHT, 0.42)
				)
				-- Tables with a board and a clock, chairs pushed in: everybody has got up to watch.
				local at = CFrame.new(15.4, 0, z)
				add(Vector3.new(3.4, 0.3, 5.6), at * CFrame.new(0, 2.9, 0), CLOTH)
				add(Vector3.new(3, 2.7, 5), at * CFrame.new(0, 1.4, 0), CLOTH:Lerp(NIGHT, 0.3))
				add(Vector3.new(2.2, 0.12, 2.2), at * CFrame.new(0, 3.1, 0), Look.Paper)
				add(Vector3.new(0.5, 0.6, 1.2), at * CFrame.new(0, 3.35, 2), NIGHT)
			end
			for i = -3, 3 do
				add(
					Vector3.new(3, 5.4, 0.2),
					CFrame.new(i * 4.6, 24, -68.6),
					if i % 2 == 0 then Look.Red else Look.Brass
				)
			end
		end,
		Lighting = light(Color3.fromRGB(170, 142, 122), 2.1, 16.4),
	},
	-- Nothing but thread: a dark room for a score sheet, a cut, and gold at the end.
	Loom = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			for _, side in { -1, 1 } do
				add(Vector3.new(400, 2, 400), CFrame.new(0, side * 160 + 40, 0), NIGHT, true)
				add(Vector3.new(2, 400, 400), CFrame.new(side * 160, 0, 0), NIGHT, true)
				add(Vector3.new(400, 400, 2), CFrame.new(0, 0, side * 160), NIGHT, true)
			end
			-- A floor of eight by eight, so that one sees where anybody stands.
			for x = -5, 5 do
				for z = -9, 3 do
					if (x + z) % 2 == 0 then
						add(Vector3.new(5, 0.4, 5), CFrame.new(x * 5, -0.2, z * 5), WINE)
					else
						add(Vector3.new(5, 0.4, 5), CFrame.new(x * 5, -0.2, z * 5), WINE:Lerp(LIGHT, 0.22))
					end
				end
			end
		end,
		Lighting = light(Color3.fromRGB(150, 128, 128), 2, 15),
	},
}
