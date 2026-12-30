--!strict
--[[
	PlainWorld: the inside of a domain whose character has no World module: a checkered floor in their colours under a dark
	sky. So a domain can always be played in, and nobody ever stands in empty air. Owner: CORE_KIT.
]]

local Build = require("../Model/Build")
local CharacterData = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dome = require("../Model/Dome")

local CELL = 8
local REACH = Config.Fight.Domain.FloorRadius + 4

local PlainWorld = {}

local function floor(folder: Folder, center: CFrame, side: number?, colors: any): { { Part: BasePart, Z: number } }
	local main, ink = Build.rgb(colors.Main), Build.rgb(colors.Ink)
	local squares = {}
	local many = math.ceil(REACH / CELL)
	for x = -many, many do
		for z = -many, many do
			local at = Vector3.new(x * CELL, -0.2, z * CELL)
			if at.Magnitude <= REACH and not (side and z * side < 0) then
				local part = Build.part(
					"Block",
					Vector3.new(CELL - 0.1, 0.4, CELL - 0.1),
					center * CFrame.new(at),
					if (x + z) % 2 == 0 then main:Lerp(ink, 0.35) else ink,
					{ Anchored = true, Shadow = false }
				)
				part.Parent = folder
				table.insert(squares, { Part = part, Z = at.Z })
			end
		end
		task.wait()
	end
	return squares
end

function PlainWorld.of(character: string): ClientTypes.World
	local colors = CharacterData.get(character).Colors
	local main, ink = Build.rgb(colors.Main), Build.rgb(colors.Ink)
	return {
		Build = function(folder, center)
			local ground =
				Build.part("Cylinder", Vector3.new(1, 236, 236), CFrame.identity, ink:Lerp(Color3.new(), 0.4), {
					Anchored = true,
					Shadow = false,
				})
			ground.CFrame = center * CFrame.new(0, -1.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			ground.Parent = folder
			floor(folder, center, nil, colors)
			Dome.new({ Radius = 110, Rows = 5, Around = 20, Colors = { ink, ink:Lerp(main, 0.14) }, Thick = 2 }, folder)
				.Draw(center * CFrame.new(0, -4, 0), 1)
		end,
		Lighting = {
			Ambient = Color3.fromRGB(150, 146, 158),
			OutdoorAmbient = Color3.fromRGB(150, 146, 158),
			Brightness = 1.8,
			ClockTime = 14,
			Atmosphere = false,
		},
		Cues = {},
		Shell = function(folder, at, radius)
			local dome =
				Dome.new({ Radius = radius, Rows = 5, Around = 20, Colors = { main, ink }, Gap = 0.02 }, folder)
			dome.Draw(at, 1)
			return function(share)
				dome.Draw(at, 1, 0.25 + 0.75 * share)
			end
		end,
		Side = function(folder, center, side, _)
			local squares = floor(folder, center, side, colors)
			return function(seam)
				for _, one in squares do
					one.Part.Transparency = if (one.Z - seam) * side > -CELL / 2 then 0 else 1
				end
			end
		end,
	}
end

return PlainWorld
