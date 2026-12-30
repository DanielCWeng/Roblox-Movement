--!strict
--[[
	Fischer has no domain, so there is no Build here: only the places of single shots in his scenes. All of them are what is
	left when he has had everything else removed: black, one lamp, some boards.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")

local NIGHT = Color3.fromRGB(7, 8, 11)
local HALF = 90 -- studs from the middle of a room to its walls

type Add = (size: Vector3, at: CFrame, color: Color3, neon: boolean?) -> BasePart

local function adder(folder: Folder, origin: CFrame): Add
	return function(size, at, color, neon)
		local part = Build.part("Block", size, origin * at, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		return part
	end
end

local function shell(add: Add, color: Color3)
	for side = -1, 1, 2 do
		add(Vector3.new(2, HALF, HALF * 2), CFrame.new(side * HALF, HALF / 2 - 1, 0), color)
		add(Vector3.new(HALF * 2, HALF, 2), CFrame.new(0, HALF / 2 - 1, side * HALF), color)
	end
	add(Vector3.new(HALF * 2, 2, HALF * 2), CFrame.new(0, HALF - 2, 0), color)
end

-- Boards that are only just there: they show where the light ends.
local function boards(add: Add, wide: number, count: number, long: number, middle: number, light: Color3, dark: Color3)
	for i = -count, count do
		local tone = light:Lerp(dark, (i * 7 % 5) / 5)
		add(Vector3.new(wide - 0.06, 0.4, long), CFrame.new(i * wide, -0.21, middle), tone)
	end
end

local function light(ambient: Color3, brightness: number): { [string]: any }
	return {
		Ambient = ambient,
		OutdoorAmbient = ambient,
		Brightness = brightness,
		ClockTime = 13,
		EnvironmentDiffuseScale = 0,
		EnvironmentSpecularScale = 0,
		Atmosphere = false,
	}
end

return {
	Sets = {
		-- Nothing. What can be seen in it is lit by a lamp that belongs to the shot.
		Black = {
			Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
				local add = adder(folder, origin)
				shell(add, NIGHT)
				add(Vector3.new(HALF * 2, 1, HALF * 2), CFrame.new(0, -0.9, 0), NIGHT)
				boards(add, 2, 12, 60, -8, Color3.fromRGB(30, 32, 40), Color3.fromRGB(21, 23, 29))
			end,
			Lighting = light(Color3.fromRGB(112, 116, 128), 0),
		},
		-- The hall of 1972 on an old photograph: boards, a pale back wall, and later people in front of it.
		Hall = {
			Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
				local add = adder(folder, origin)
				add(Vector3.new(HALF * 2, 1, HALF * 2), CFrame.new(0, -0.9, 0), Color3.fromRGB(70, 66, 60))
				boards(add, 2.4, 26, 120, 0, Color3.fromRGB(116, 108, 97), Color3.fromRGB(92, 85, 76))
				shell(add, Color3.fromRGB(46, 43, 40))
				for side = -1, 1, 2 do
					-- Folds of a curtain, lit from below.
					for i = -13, 13 do
						local deep = if i % 2 == 0 then 0 else 0.7
						local pale = 1 - math.abs(i) / 16
						add(
							Vector3.new(3.1, 26, 1),
							CFrame.new(i * 2.9, 12, side * (34 + deep)),
							Color3.fromRGB(104, 97, 88)
								:Lerp(Color3.fromRGB(214, 205, 190), pale * (if i % 2 == 0 then 0.9 else 0.62))
						)
					end
				end
			end,
			Lighting = light(Color3.fromRGB(150, 143, 134), 0),
		},
	},
}
