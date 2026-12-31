--!strict
-- Places that exist only for one shot of its scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")

type Add = (Build.Shape, Vector3, CFrame, Color3, boolean?) -> ()

local SAND, PEBBLE = Color3.fromRGB(222, 206, 174), Color3.fromRGB(168, 158, 148)
local SKY, LOW = Color3.fromRGB(150, 196, 228), Color3.fromRGB(222, 232, 234)
local EVENING, GLOW, DUSK = Color3.fromRGB(246, 166, 112), Color3.fromRGB(255, 208, 150), Color3.fromRGB(116, 94, 132)
local ROOF, WALL, POLE = Color3.fromRGB(76, 62, 84), Color3.fromRGB(104, 82, 100), Color3.fromRGB(52, 42, 54)

local function adder(folder: Folder, origin: CFrame): Add
	return function(kind, size, at, color, glows)
		local part = Build.part(kind, size, origin * at, color, {
			Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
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
		EnvironmentDiffuseScale = 0.2,
		EnvironmentSpecularScale = 0,
		Atmosphere = false,
	}
end

return {
	-- The ground, from as near as a crumb sees it: every grain is a rock, and the sky is very far up.
	Underfoot = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add("Block", Vector3.new(420, 2, 420), CFrame.new(0, -1, 0), SAND)
			for _, side in { -1, 1 } do
				add("Block", Vector3.new(2, 260, 420), CFrame.new(side * 200, 120, 0), SKY, true)
				add("Block", Vector3.new(420, 260, 2), CFrame.new(0, 120, side * 200), SKY, true)
				add("Block", Vector3.new(2, 36, 420), CFrame.new(side * 198, 16, 0), LOW, true)
				add("Block", Vector3.new(420, 36, 2), CFrame.new(0, 16, side * 198), LOW, true)
			end
			add("Block", Vector3.new(420, 2, 420), CFrame.new(0, 250, 0), SKY, true)
			local random = Random.new(3)
			for i = 1, 46 do
				local turn, out = i * 2.4, 9 + i * 1.7
				local size = random:NextNumber(1.6, 6.4)
				local place = CFrame.new(math.sin(turn) * out, size * 0.16, math.cos(turn) * out)
				add(
					"Ball",
					Vector3.new(size * 1.3, size, size),
					place * CFrame.Angles(0, i, 0),
					if i % 3 == 0 then Look.Pale else PEBBLE:Lerp(SAND, random:NextNumber(0, 0.6))
				)
			end
		end,
		Lighting = light(Color3.fromRGB(166, 160, 150), 2.3, 14),
	},
	-- Over the roofs, in the evening. The birds on the wires are put there by the scene.
	Wires = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local add = adder(folder, origin)
			add("Block", Vector3.new(460, 90, 2), CFrame.new(0, 10, -120), GLOW, true)
			add("Block", Vector3.new(460, 60, 2), CFrame.new(0, 74, -121), EVENING, true)
			add("Block", Vector3.new(460, 190, 2), CFrame.new(0, 196, -122), DUSK, true)
			add("Ball", Vector3.new(34, 34, 4), CFrame.new(22, 22, -116), Look.Paper, true)
			for i = -7, 7 do
				local tall = 14 + (i * 7) % 11
				local at = CFrame.new(i * 21, -14 + tall / 2, -78 - (i * 5) % 17)
				add("Block", Vector3.new(19, tall, 16), at, if i % 2 == 0 then WALL else ROOF)
				add("Wedge", Vector3.new(20, 7, 9), at * CFrame.new(0, tall / 2 + 3.5, -4), ROOF)
				add(
					"Wedge",
					Vector3.new(20, 7, 9),
					at * CFrame.new(0, tall / 2 + 3.5, 4.5) * Build.turn(0, 180, 0),
					ROOF
				)
				add("Block", Vector3.new(2.4, 6, 2.4), at * CFrame.new(5, tall / 2 + 6, 2), POLE)
				if i % 3 ~= 0 then
					add("Block", Vector3.new(3, 3.6, 0.4), at * CFrame.new(-4, 1, 8.2), GLOW, true)
				end
			end
			for _, x in { -34, 30 } do
				add("Cylinder", Vector3.new(60, 1.2, 1.2), CFrame.new(x, -8, -27) * Build.turn(0, 0, 90), POLE)
				add("Block", Vector3.new(1, 1, 9), CFrame.new(x, 18.6, -27), POLE)
				add("Block", Vector3.new(1, 1, 9), CFrame.new(x, 14.2, -27), POLE)
			end
		end,
		Lighting = light(Color3.fromRGB(172, 136, 128), 1.9, 17.4),
	},
}
