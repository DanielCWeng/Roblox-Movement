--!strict
-- Places that exist only for one shot of their scenes, and the red lamp that is in two of them.

local Build = require("../../../Model/Build")
local Chat = require("./Chat")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")

local NIGHT, PLUM = Color3.fromRGB(26, 17, 40), Color3.fromRGB(58, 40, 86)
local CASE = Color3.fromRGB(34, 24, 50)
local RED = Color3.fromRGB(226, 52, 60)

local Sets = {}

-- ON AIR. Its writing looks along -z. Returns the face, which is what goes on and off.
function Sets.sign(parent: Instance, at: CFrame, scale: number): BasePart
	local case = Build.part("Block", Vector3.new(11, 4.6, 1) * scale, at, CASE, { Anchored = true, Shadow = false })
	local face = Build.part("Block", Vector3.new(10, 3.6, 0.5) * scale, at * CFrame.new(0, 0, -0.4 * scale), RED, {
		Material = Enum.Material.Neon,
		Anchored = true,
		Shadow = false,
	})
	case.Parent, face.Parent = parent, parent
	Chat.label(
		Chat.surface(face, 36 / scale),
		UDim2.fromScale(0.06, 0.1),
		UDim2.fromScale(0.88, 0.8),
		"ON AIR",
		Look.Paper
	)
	return face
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

Sets.All = {
	-- Two colours and nothing else, half pink, half teal, with a row of bars where they meet: for whatever is about the two.
	Halves = {
		Build = function(folder: Folder, origin: CFrame, _: ClientTypes.Maid)
			local function add(size: Vector3, at: CFrame, color: Color3, glows: boolean?)
				local part = Build.part("Block", size, origin * at, color, {
					Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic,
					Anchored = true,
					Shadow = false,
				})
				part.Parent = folder
			end
			for side = -1, 1, 2 do
				local color = if side < 0 then Look.Pink else Look.Teal
				local middle = 1.3 -- between the two of them
				add(Vector3.new(120, 2, 160), CFrame.new(middle + side * 60, -1, 0), color:Lerp(NIGHT, 0.72))
				for _, z in { -46, 46 } do
					add(Vector3.new(90, 110, 2), CFrame.new(middle + side * 45, 40, z), color:Lerp(NIGHT, 0.56), true)
				end
				add(Vector3.new(2, 110, 94), CFrame.new(middle + side * 60, 40, 0), color:Lerp(NIGHT, 0.6), true)
			end
			for _, z in { -44, 44 } do
				for i = -9, 9 do
					local high = 10 + 26 * math.abs(math.sin(i * 1.7)) * (1 - math.abs(i) / 12)
					add(
						Vector3.new(3, high, 1),
						CFrame.new(1.3 + i * 4.4, high / 2, z),
						if i < 0 then Look.Pink elseif i > 0 then Look.Teal else Look.Paper,
						true
					)
				end
			end
			add(Vector3.new(130, 2, 100), CFrame.new(0, 94, 0), PLUM, true)
		end,
		Lighting = light(Color3.fromRGB(170, 156, 184), 2.2),
	},
}

return Sets
